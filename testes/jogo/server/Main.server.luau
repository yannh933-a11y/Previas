--!strict
-- Ponto de partida do servidor.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
Players.CharacterAutoLoads = false

local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Rede = require(RS.Shared.Rede)
local Mapa = require(RS.Shared.Mapa)
local Mundo = require(script.Parent.Mundo)
local Fichas = require(script.Parent.Fichas)
local Inimigos = require(script.Parent.Inimigos)
local Combate = require(script.Parent.Combate)
local Missoes = require(script.Parent.Missoes)

local rng = Random.new()
local mundoPronto = false

local function pertoDe(j: Player, id: string): boolean
	local _, r = Fichas.humanoide(j)
	if not r then return false end
	for _, n in Config.NPCs do
		if n.id == id then return Vector3.new(r.Position.X - n.x, 0, r.Position.Z - n.z).Magnitude < 28 end
	end
	return false
end
local function msg(j: Player, texto: string)
	Rede.Efeito:FireClient(j, "msg", { texto = texto })
end

---------------------------------------------------------------- pedidos do cliente
local acoes: { [string]: (Player, any) -> () } = {}

function acoes.ataque(j) Combate.atacar(j) end
function acoes.esquiva(j) Combate.esquivar(j) end
function acoes.pocao(j) Combate.pocao(j) end
function acoes.habilidade(j, i)
	if type(i) == "number" then Combate.habilidade(j, i) end
end
function acoes.correr(j, sim)
	local novo = sim == true
	if j:GetAttribute("Correndo") == novo then return end
	j:SetAttribute("Correndo", novo)
	Fichas.velocidade(j)
end

-- Primeiro giro é grátis e vale na hora. Os outros custam giro ou ouro e o jogador escolhe se fica.
function acoes.girar(j)
	local f = Fichas.de(j)
	if not f or f.pendente ~= "" then return end
	local r = Regras.sortearRaca(rng:NextNumber())
	if f.raca == "" then
		f.raca = r.id
		Rede.Efeito:FireClient(j, "roleta", { raca = r.id, primeira = true })
	else
		if not pertoDe(j, "mira") then return end
		if f.giros > 0 then
			f.giros -= 1
		elseif f.ouro >= Config.PRECO_GIRO then
			f.ouro -= Config.PRECO_GIRO
		else
			msg(j, "Faltam giros ou ouro")
			return
		end
		f.pendente = r.id
		Rede.Efeito:FireClient(j, "roleta", { raca = r.id, primeira = false })
	end
	Fichas.aplicar(j, f.pendente == "")
end
function acoes.escolher(j, ficar)
	local f = Fichas.de(j)
	if not f or f.pendente == "" then return end
	local nova = f.pendente
	f.pendente = ""
	if ficar == true then
		f.raca = nova
		Fichas.aplicar(j, true)
	else
		Fichas.marcar(j)
	end
end
-- põe um poder num espaço da barra; se ele já estava em outro, os dois trocam
function acoes.equipar(j, v)
	local f = Fichas.de(j)
	if not f or type(v) ~= "table" or f.raca == "" then return end
	local slot, i = v.slot, v.i
	if type(slot) ~= "number" or type(i) ~= "number" or slot % 1 ~= 0 or i % 1 ~= 0 or slot < 1 or slot > Config.SLOTS or i < 1 or i > 6 then return end
	local raca: any = f.raca
	if f.nivel < Config.Poderes[raca][i].nivel then return end
	local b = Regras.barra(f.slots, raca)
	local antes = table.find(b, i)
	if antes then b[antes] = b[slot] end
	b[slot] = i
	f.slots[f.raca] = b
	Fichas.marcar(j)
end
local function levar(j: Player, x: number, z: number, nome: string)
	local alvo = Mapa.chao(x, z, 4)
	Fichas.invencivel[j] = os.clock() + 3
	pcall(function() j:RequestStreamAroundAsync(alvo, 4) end)
	local _, r = Fichas.humanoide(j)
	if r then r.CFrame = CFrame.new(alvo) end
	Rede.Efeito:FireClient(j, "viagem", { nome = nome })
end

-- painel do dono. Todo pedido passa por Fichas.dono antes de qualquer coisa
function acoes.dono(j, v)
	if not Fichas.dono(j) or type(v) ~= "table" then return end
	local op, x = v.op, v.v
	if op == "modo" then
		Fichas.modoTeste(j, x == true)
		return
	end
	local f, t = Fichas.de(j), Fichas.testando(j)
	if not f or not t then return end
	if op == "raca" and type(x) == "string" and Config.RacaPorId[x] then
		f.raca, f.pendente = x, ""
	elseif op == "nivel" and type(x) == "number" and x % 1 == 0 and x >= 1 and x <= Config.NIVEL_MAX then
		f.nivel, f.xp = x, 0
	elseif op == "rank" and type(x) == "number" and x % 1 == 0 and x >= 0 and x <= Config.RANK_MAX then
		f.ranks[f.raca] = x
	elseif op == "arma" and type(x) == "string" and Config.ArmaPorId[x] then
		f.arma = x
	elseif op == "imortal" then
		t.imortal = x == true
	elseif op == "semRecarga" then
		t.semRecarga = x == true
	elseif op == "missao" and type(x) == "number" and Config.Missoes[x] then
		f.missao, f.mEstado, f.mProg = x, "ativa", 0
	elseif op == "lugar" and type(x) == "number" and Config.Acampamentos[x] then
		local c = Config.Acampamentos[x]
		levar(j, c.x + (if c.n == 1 then 44 else 0), c.z + (if c.n == 1 then 20 else 0), Config.Inimigos[c.tipo].nome)
	elseif op == "vila" then
		levar(j, 0, -58, "Vila Aurora")
	else
		return
	end
	Fichas.aplicar(j, true)
end

function acoes.viajar(j, id)
	local f = Fichas.de(j)
	local h, r = Fichas.humanoide(j)
	if not f or not h or not r or type(id) ~= "string" or not f.pedras[id] then return end
	local perto = false
	for _, p in Config.Pedras do
		if Vector3.new(r.Position.X - p.x, 0, r.Position.Z - p.z).Magnitude < 26 then perto = true end
	end
	if not perto then return end
	for _, p in Config.Pedras do
		if p.id == id then
			levar(j, p.x + 7, p.z + 7, p.nome)
		end
	end
end
function acoes.despertar(j)
	local f = Fichas.de(j)
	if not f or f.raca == "" or not pertoDe(j, "mira") then return end
	local rank = Fichas.rank(f)
	if rank >= Config.RANK_MAX then return end
	local ess, ouro = Regras.custoDespertar(rank)
	if f.essencias < ess or f.ouro < ouro then
		msg(j, "Faltam essências ou ouro")
		return
	end
	f.essencias -= ess
	f.ouro -= ouro
	f.ranks[f.raca] = rank + 1
	Fichas.aplicar(j, true)
	Rede.Efeito:FireAllClients("despertar", { quem = j.UserId, raca = f.raca, rank = rank + 1 })
end
function acoes.arma(j, id)
	local f = Fichas.de(j)
	local a = type(id) == "string" and Config.ArmaPorId[id]
	if not f or not a then return end
	if not f.armas[a.id] then
		if not pertoDe(j, "kael") then return end
		if f.nivel < a.nivel then return msg(j, "Precisa do nível " .. a.nivel) end
		if f.ouro < a.preco then return msg(j, "Falta ouro") end
		f.ouro -= a.preco
		f.armas[a.id] = true
	end
	f.arma = a.id
	Fichas.aplicar(j)
end
function acoes.comprarPocao(j)
	local f = Fichas.de(j)
	if not f or not pertoDe(j, "kael") then return end
	if f.pocoes >= Config.MAX_POCOES then return msg(j, "Bolsa de poções cheia") end
	if f.ouro < Config.PRECO_POCAO then return msg(j, "Falta ouro") end
	f.ouro -= Config.PRECO_POCAO
	f.pocoes += 1
	Fichas.marcar(j)
end
function acoes.aceitar(j, npc)
	if type(npc) == "string" and pertoDe(j, npc) then Missoes.aceitar(j, npc) end
end
function acoes.entregar(j, npc)
	if type(npc) == "string" and pertoDe(j, npc) then Missoes.entregar(j, npc) end
end
function acoes.contrato(j)
	if pertoDe(j, "orin") then Missoes.contrato(j) end
end
function acoes.pronto(j)
	Fichas.marcar(j)
end

local balde: { [Player]: { n: number, t: number } } = {}
Rede.Acao.OnServerEvent:Connect(function(j: Player, nome: any, valor: any)
	local b = balde[j]
	if not b then
		b = { n = 0, t = os.clock() }
		balde[j] = b
	end
	if os.clock() - b.t > 1 then b.n, b.t = 0, os.clock() end
	b.n += 1
	if b.n > 25 or type(nome) ~= "string" then return end
	local a = acoes[nome]
	if a then a(j, valor) end
end)

---------------------------------------------------------------- jogadores
local function aoNascer(j: Player, c: Model)
	local h = c:WaitForChild("Humanoid", 10)
	if not h or not h:IsA("Humanoid") then return end
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	Fichas.aplicar(j, true)
	h.Died:Once(function()
		task.wait(3.5)
		if j.Parent == Players and Fichas.de(j) then j:LoadCharacterAsync() end
	end)
end

local entrou: { [Player]: boolean } = {}
local function entrar(j: Player)
	if entrou[j] then return end
	entrou[j] = true
	j.CharacterAdded:Connect(function(c) aoNascer(j, c) end)
	local f = Fichas.carregar(j)
	if not f then
		if j.Parent == Players then j:Kick("Não consegui carregar seu progresso agora. Entre de novo em um minuto.") end
		return
	end
	while not mundoPronto do task.wait(0.2) end
	if j.Parent ~= Players then return end
	if Fichas.dono(j) then j:SetAttribute("Dono", true) end -- só mostra o botão; não dá permissão
	Fichas.aplicar(j)
	j:LoadCharacterAsync()
end
Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(function(j)
	entrou[j] = nil
	balde[j] = nil
	Combate.sair(j)
	Fichas.sair(j)
end)
game:BindToClose(function()
	for _, j in Players:GetPlayers() do task.spawn(Fichas.sair, j) end
	-- espera também quem acabou de sair e ainda está sendo salvo
	local fim = os.clock() + 25
	while Fichas.pendentes() > 0 and os.clock() < fim do task.wait(0.1) end
end)

---------------------------------------------------------------- mundo
Lighting.ClockTime = 9
Mundo.construir()
Mundo.interacoes(function(j, npc)
	if Fichas.de(j) then Rede.Efeito:FireClient(j, "npc", { id = npc }) end
end, Missoes.coletar, Missoes.defender)
-- pedras de viagem e baús
local abertos: { [Player]: { [number]: number } } = {}
Players.PlayerRemoving:Connect(function(j) abertos[j] = nil end)
Mundo.pontos(function(j, id)
	local f = Fichas.de(j)
	if not f then return end
	if not f.pedras[id] then
		f.pedras[id] = true
		Fichas.premiar(j, 40 * f.nivel, 0)
		Rede.Efeito:FireClient(j, "msg", { texto = "Pedra de viagem liberada" })
	end
	Fichas.marcar(j)
	Rede.Efeito:FireClient(j, "pedra", { id = id })
end, function(j, i)
	local f = Fichas.de(j)
	if not f then return end
	local a = abertos[j] or {}
	abertos[j] = a
	if os.clock() < (a[i] or 0) then
		msg(j, "Você já pegou este tesouro. Volte mais tarde")
		return
	end
	a[i] = os.clock() + 900
	Fichas.premiar(j, 30 * f.nivel, 60 + 25 * f.nivel)
	local b = Config.Baus[i]
	Inimigos.avisarPerto(Mapa.chao(b.x, b.z), 120, "bau", { pos = Mapa.chao(b.x, b.z, 2) })
end)
Missoes.iniciar()
Inimigos.iniciar()
mundoPronto = true
workspace:SetAttribute("Pronto", true)
for _, j in Players:GetPlayers() do task.spawn(entrar, j) end

task.spawn(function()
	while true do
		task.wait(1)
		Lighting.ClockTime = (Lighting.ClockTime + 24 / (20 * 60)) % 24 -- um dia dura 20 minutos
		for j, f in Fichas.todas() do
			local h, r = Fichas.humanoide(j)
			if h and r then
				local cura = Fichas.raca(f).regen + Fichas.bonus(j, "regen")
				if Vector3.new(r.Position.X, 0, r.Position.Z).Magnitude < 138 then cura += 0.08 end
				if cura > 0 and h.Health < h.MaxHealth then h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * cura) end
			end
		end
	end
end)
