--!strict
-- Ficha de cada jogador: salvar, carregar, atributos, ouro e experiência.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Rede = require(RS.Shared.Rede)

local Fichas = {}
export type Ficha = { [string]: any }
local ativas: { [Player]: Ficha } = {}
local sujas: { [Player]: boolean } = {}
Fichas.invencivel = {} :: { [Player]: number }
-- efeitos temporários de poderes: { fim, dano, vel, escudo, regen, roubo }
Fichas.reforco = {} :: { [Player]: { fim: number, dano: number, vel: number, escudo: number, regen: number, roubo: number } }
Fichas.preso = {} :: { [Player]: number }

local PADRAO = {
	v = 1, nivel = 1, xp = 0, ouro = 50, giros = 0, raca = "", pendente = "", ranks = {}, essencias = 0,
	arma = "madeira", armas = { madeira = true }, pocoes = 3, missao = 1, mEstado = "nova", mProg = 0, contrato = 0, cProg = 0, abates = 0, slots = {}, pedras = { vila = true },
}
local TRAVA = 150 -- segundos até uma trava de outro servidor ser considerada morta

local loja: any = nil
local semLoja = false
do
	local ok, r = pcall(function() return DSS:GetDataStore("RPG_v1") end)
	if ok then loja = r else semLoja = true; warn("[Fichas] sem DataStore: " .. tostring(r)) end
end

local function copiar(t: any): any
	if type(t) ~= "table" then return t end
	local c = {}
	for k, v in t do c[k] = copiar(v) end
	return c
end

local function completar(d: any): Ficha
	local f = if type(d) == "table" then d else {}
	for k, v in PADRAO :: any do
		if type(f[k]) ~= type(v) then f[k] = copiar(v) end
	end
	if f.raca ~= "" and not Config.RacaPorId[f.raca] then f.raca = "" end
	if f.pendente ~= "" and not Config.RacaPorId[f.pendente] then f.pendente = "" end
	if not Config.ArmaPorId[f.arma] then f.arma = "madeira" end
	return f
end

local function chave(j: Player): string
	return "j_" .. j.UserId
end

-- devolve a ficha, ou nil se não deu para carregar com segurança
function Fichas.carregar(j: Player): Ficha?
	local dados: any = nil
	if semLoja then
		if not RunService:IsStudio() then return nil end
	else
		local pronto = false
		for tentativa = 1, 6 do
			local ocupado = false
			local ok, erro = pcall(function()
				loja:UpdateAsync(chave(j), function(antigo: any)
					ocupado = false
					local reg = if type(antigo) == "table" then antigo else {}
					local t = reg.trava
					if t and t.id ~= game.JobId and os.time() - t.t < TRAVA then
						ocupado = true
						return nil
					end
					reg.trava = { id = game.JobId, t = os.time() }
					dados = reg.d
					return reg
				end)
			end)
			if ok and not ocupado then pronto = true; break end
			if not ok then
				warn("[Fichas] erro ao carregar: " .. tostring(erro))
				if RunService:IsStudio() then semLoja = true; pronto = true; break end
			end
			if j.Parent ~= Players then return nil end
			task.wait(3 + tentativa * 2)
		end
		if not pronto then return nil end
	end
	if j.Parent ~= Players then
		if not semLoja then Fichas.gravar(j, dados, true) end
		return nil
	end
	local f = completar(dados)
	ativas[j] = f
	return f
end

-- modo de teste do dono: enquanto ligado, "ativas" guarda uma cópia e a ficha real fica aqui, intocada
local reais: { [Player]: Ficha } = {}

local gravando = 0
function Fichas.pendentes(): number
	return gravando
end

local function gravarJa(j: Player, f: any, soltar: boolean)
	for tentativa = 1, 3 do
		-- quem já saiu é salvo por outro pedido; este não pode recolocar a trava
		if not soltar and (reais[j] or ativas[j]) ~= f then return end
		local ok, erro = pcall(function()
			loja:UpdateAsync(chave(j), function(antigo: any)
				local reg = if type(antigo) == "table" then antigo else {}
				if reg.trava and reg.trava.id ~= game.JobId then return nil end -- outro servidor assumiu
				if f then reg.d = f end
				reg.trava = if soltar then nil else { id = game.JobId, t = os.time() }
				return reg
			end)
		end)
		if ok then return end
		warn("[Fichas] erro ao salvar: " .. tostring(erro))
		task.wait(tentativa)
	end
end

function Fichas.gravar(j: Player, f: any, soltar: boolean)
	if semLoja then return end
	gravando += 1
	pcall(gravarJa, j, f, soltar)
	gravando -= 1
end

function Fichas.sair(j: Player)
	local f = reais[j] or ativas[j] -- o que se faz no modo de teste nunca é salvo
	ativas[j] = nil
	reais[j] = nil
	sujas[j] = nil
	Fichas.invencivel[j] = nil
	Fichas.reforco[j] = nil
	Fichas.preso[j] = nil
	if f then Fichas.gravar(j, f, true) end
end

function Fichas.de(j: Player): Ficha?
	return ativas[j]
end
-- só a conta que criou o jogo. A conferência é do servidor: o celular não tem como fingir
function Fichas.dono(j: Player): boolean
	return game.CreatorType == Enum.CreatorType.User and game.CreatorId > 0 and j.UserId == game.CreatorId
end
function Fichas.testando(j: Player): { imortal: boolean, semRecarga: boolean }?
	return if reais[j] then ativas[j].teste else nil
end
function Fichas.modoTeste(j: Player, ligar: boolean)
	local f = ativas[j]
	if not f or not Fichas.dono(j) or ligar == (reais[j] ~= nil) then return end
	if ligar then
		if f.raca == "" or f.pendente ~= "" then return end
		reais[j] = f
		local t = copiar(f)
		t.teste = { imortal = true, semRecarga = true }
		t.nivel, t.xp, t.ouro, t.giros, t.essencias, t.pocoes = Config.NIVEL_MAX, 0, 999999, 99, 99, Config.MAX_POCOES
		for _, a in Config.Armas do t.armas[a.id] = true end
		for _, p in Config.Pedras do t.pedras[p.id] = true end
		ativas[j] = t
	else
		ativas[j] = reais[j]
		reais[j] = nil
	end
	Fichas.reforco[j] = nil
	Fichas.aplicar(j, true)
end
function Fichas.todas(): { [Player]: Ficha }
	return ativas
end

function Fichas.raca(f: Ficha): Config.Raca
	local id: any = if f.raca == "" then "humano" else f.raca
	return Config.RacaPorId[id]
end
function Fichas.rank(f: Ficha): number
	return f.ranks[f.raca] or 0
end
function Fichas.ataque(f: Ficha): number
	return Regras.ataque(f.nivel, Fichas.raca(f), Fichas.rank(f), Config.ArmaPorId[f.arma])
end

function Fichas.humanoide(j: Player): (Humanoid?, BasePart?)
	local c = j.Character
	if not c then return nil, nil end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if not h or h.Health <= 0 or not r or not r:IsA("BasePart") then return nil, nil end
	return h, r
end

function Fichas.marcar(j: Player)
	sujas[j] = true
end

function Fichas.bonus(j: Player, campo: string): number
	local r = Fichas.reforco[j]
	return if r and r.fim > os.clock() then (r :: any)[campo] else 0
end
-- velocidade única para corrida, raça, reforço e trava de lançamento
function Fichas.velocidade(j: Player)
	local f, h = ativas[j], (Fichas.humanoide(j))
	if not f or not h then return end
	local preso = (Fichas.preso[j] or 0) > os.clock()
	h.WalkSpeed = if preso then 0 else (if j:GetAttribute("Correndo") then 30 else 19) * Fichas.raca(f).vel * (1 + Fichas.bonus(j, "vel"))
end
function Fichas.travar(j: Player, t: number)
	Fichas.preso[j] = os.clock() + t
	Fichas.velocidade(j)
	task.delay(t + 0.02, Fichas.velocidade, j)
end

-- recalcula vida e velocidade; curar enche a vida
function Fichas.aplicar(j: Player, curar: boolean?)
	local f = ativas[j]
	if not f then return end
	local raca = Fichas.raca(f)
	j:SetAttribute("Raca", f.raca)
	j:SetAttribute("Nivel", f.nivel)
	j:SetAttribute("Rank", Fichas.rank(f))
	j:SetAttribute("Arma", f.arma)
	local h = Fichas.humanoide(j)
	if h then
		local fracao = h.Health / math.max(1, h.MaxHealth)
		h.MaxHealth = Regras.vidaMax(f.nivel, raca, Fichas.rank(f))
		h.Health = if curar then h.MaxHealth else math.max(1, h.MaxHealth * fracao)
		Fichas.velocidade(j)
	end
	Fichas.marcar(j)
end

function Fichas.premiar(j: Player, xp: number, ouro: number)
	local f = ativas[j]
	if not f then return end
	if f.raca == "humano" then xp *= 1.15 end
	if f.raca == "goblin" then ouro *= 1.25 end
	xp, ouro = math.floor(xp), math.floor(ouro)
	f.ouro += ouro
	local nivel, novo, subiu = Regras.somarXp(f.nivel, f.xp, xp)
	f.nivel, f.xp = nivel, novo
	Rede.Efeito:FireClient(j, "ganho", { xp = xp, ouro = ouro })
	if subiu > 0 then
		Fichas.aplicar(j, true)
		Rede.Efeito:FireAllClients("nivel", { quem = j.UserId, nivel = nivel })
	end
	Fichas.marcar(j)
end

task.spawn(function()
	while true do
		task.wait(0.15)
		for j in sujas do
			local f = ativas[j]
			if f then Rede.Estado:FireClient(j, f) end
		end
		table.clear(sujas)
	end
end)
task.spawn(function()
	while true do
		task.wait(60)
		for j, f in table.clone(ativas) do
			task.spawn(Fichas.gravar, j, reais[j] or f, false)
		end
	end
end)

return Fichas
