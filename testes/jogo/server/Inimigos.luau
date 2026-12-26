--!strict
-- Inimigos simulados no servidor. O cliente desenha e anima; aqui só existem posição, vida e decisões.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Mapa = require(RS.Shared.Mapa)
local Rede = require(RS.Shared.Rede)
local Fichas = require(script.Parent.Fichas)

local Inimigos = {}
export type Inimigo = {
	id: number, def: Config.Inimigo, part: Part, pos: Vector3, dir: Vector3, vida: number, vidaMax: number,
	casa: Vector3, raio: number, estado: string, alvo: Player?, ocupado: number, prox: number, especial: number,
	lento: number, tonto: number, fraco: number, dot: { por: Player, dano: number, ate: number, prox: number, tipo: string }?, tipos: { [string]: number }, vaga: number,
	danos: { [Player]: number }, onda: string?, grupo: { Inimigo }, passeio: Vector3?, golpes: number, morto: boolean,
	investida: { dir: Vector3, ate: number, atingidos: { [Player]: boolean } }?,
}
local vivos: { [number]: Inimigo } = {}
Inimigos.vivos = vivos
local proximoId = 0
local pasta = Instance.new("Folder")
pasta.Name = "Inimigos"
pasta.Parent = workspace
local rng = Random.new()

-- chamado com (inimigo, { jogadores que ajudaram })
Inimigos.aoMorrer = nil :: ((Inimigo, { Player }) -> ())?

local function plano(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function perto(pos: Vector3, raio: number, tipo: string, dados: any)
	for _, j in Players:GetPlayers() do
		local _, r = Fichas.humanoide(j)
		if r and (r.Position - pos).Magnitude < raio then Rede.Efeito:FireClient(j, tipo, dados) end
	end
end
Inimigos.avisarPerto = perto

function Inimigos.criar(tipo: string, x: number, z: number, casa: Vector3, raio: number, grupo: { Inimigo }, onda: string?): Inimigo
	local def = Config.Inimigos[tipo]
	proximoId += 1
	local pos = Mapa.chao(x, z)
	local vida = Regras.vidaInimigo(def)
	local p = Instance.new("Part")
	p.Name = tostring(proximoId)
	p.Size = Vector3.new(4, 5, 4) * def.escala
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CFrame = CFrame.new(pos)
	p:SetAttribute("Tipo", tipo)
	p:SetAttribute("Vida", vida)
	p:SetAttribute("VidaMax", vida)
	p.Parent = pasta
	local e: Inimigo = {
		id = proximoId, def = def, part = p, pos = pos, dir = Vector3.new(0, 0, 1), vida = vida, vidaMax = vida,
		casa = casa, raio = raio, estado = "parado", alvo = nil, ocupado = 0, prox = 0, especial = os.clock() + 5,
		lento = 0, tonto = 0, fraco = 0, dot = nil, tipos = {}, vaga = 0,
		danos = {}, onda = onda, grupo = grupo, passeio = nil, golpes = 0, morto = false, investida = nil,
	}
	vivos[e.id] = e
	table.insert(grupo, e)
	return e
end

function Inimigos.remover(e: Inimigo)
	if e.morto then return end
	e.morto = true
	vivos[e.id] = nil
	local i = table.find(e.grupo, e)
	if i then table.remove(e.grupo, i) end
	e.part:Destroy()
end

-- aplica um estado; chefes resistem a atordoamento e lentidão
function Inimigos.estado(e: Inimigo, tipo: string, dura: number, por: Player, dano: number)
	if e.morto or tipo == "" then return end
	local agora = os.clock()
	if e.def.chefe and (tipo == "atordoa" or tipo == "lento") then dura *= 0.35 end
	e.tipos[tipo] = agora + dura
	if tipo == "atordoa" then
		if not e.def.chefe or not e.investida then e.tonto = math.max(e.tonto, agora + dura) end
	elseif tipo == "lento" then
		e.lento = agora + dura
	elseif tipo == "fraco" then
		e.fraco = agora + dura
	else
		e.dot = { por = por, dano = dano, ate = agora + dura, prox = agora + 1, tipo = tipo }
	end
	e.part:SetAttribute("Estado", tipo .. ":" .. string.format("%.1f", dura) .. ":" .. string.format("%.2f", agora % 1000))
end
function Inimigos.tem(e: Inimigo, tipo: string): boolean
	return (e.tipos[tipo] or 0) > os.clock()
end
function Inimigos.puxar(e: Inimigo, para: Vector3, quanto: number)
	if e.morto or e.def.chefe then return end
	local d = plano(para - e.pos)
	if d.Magnitude < 3 then return end
	local q = e.pos + d.Unit * math.min(quanto, d.Magnitude - 2.5)
	e.pos = Mapa.chao(q.X, q.Z)
end

function Inimigos.ferir(e: Inimigo, j: Player, dano: number, critico: boolean)
	if e.morto then return end
	dano = math.max(1, math.floor(dano * rng:NextNumber(0.92, 1.08) * (if e.fraco > os.clock() then 1.2 else 1)))
	e.vida -= dano
	e.danos[j] = (e.danos[j] or 0) + dano
	if not e.alvo then e.alvo = j end
	e.part:SetAttribute("Vida", math.max(0, e.vida))
	perto(e.pos, 160, "golpe", { id = e.id, dano = dano, crit = critico, quem = j.UserId })
	if not e.def.chefe then
		local _, r = Fichas.humanoide(j)
		if r then
			local empurra = plano(e.pos - r.Position)
			if empurra.Magnitude > 0.1 then
				local q = e.pos + empurra.Unit * 1.6
				e.pos = Mapa.chao(q.X, q.Z)
			end
		end
	end
	if e.vida <= 0 then
		local ajudaram = {}
		for quem, d in e.danos do
			if quem.Parent == Players and d >= e.vidaMax * 0.04 then table.insert(ajudaram, quem) end
		end
		perto(e.pos, 260, "morte", { id = e.id, tipo = e.def.id, pos = e.pos, dir = e.dir })
		Inimigos.remover(e)
		if Inimigos.aoMorrer then Inimigos.aoMorrer(e, ajudaram) end
	end
end

-- dano em um jogador, respeitando esquiva e zona segura
function Inimigos.ferirJogador(j: Player, dano: number, de: Vector3)
	local h, r = Fichas.humanoide(j)
	if not h or not r then return end
	local t = Fichas.testando(j)
	if t and t.imortal then return end
	if (Fichas.invencivel[j] or 0) > os.clock() then
		Rede.Efeito:FireClient(j, "esquivou", {})
		return
	end
	dano *= 1 - Fichas.bonus(j, "escudo")
	h:TakeDamage(dano)
	Rede.Efeito:FireClient(j, "dano", { dano = math.floor(dano), de = de })
end

local function ferirCirculo(pos: Vector3, raio: number, dano: number)
	for _, j in Players:GetPlayers() do
		local _, r = Fichas.humanoide(j)
		if r and plano(r.Position - pos).Magnitude <= raio and math.abs(r.Position.Y - pos.Y) < 14 then
			Inimigos.ferirJogador(j, dano, pos)
		end
	end
end

local function circulo(e: Inimigo, pos: Vector3, raio: number, atraso: number, mult: number)
	pos = Mapa.chao(pos.X, pos.Z)
	perto(pos, 260, "aviso", { pos = pos, raio = raio, t = atraso, cor = e.def.cor2 })
	task.delay(atraso, function()
		if e.morto then return end
		ferirCirculo(pos, raio, Regras.danoInimigo(e.def) * mult)
	end)
end

local function acao(e: Inimigo, nome: string, ritmo: number?)
	e.part:SetAttribute("Ritmo", ritmo or 1) -- o cliente acelera a animação junto
	e.golpes += 1
	e.part:SetAttribute("Acao", nome .. ":" .. e.golpes)
end

local function especial(e: Inimigo, alvoPos: Vector3)
	local agora = os.clock()
	local furia = e.vida < e.vidaMax * 0.4
	local ritmo = if furia then 0.75 else 1
	local opcoes = { "pisao", "meteoros", "investida" }
	if e.def.id == "dragao" then table.insert(opcoes, "sopro"); table.insert(opcoes, "sopro") end
	local qual = opcoes[rng:NextInteger(1, #opcoes)]
	local para = plano(alvoPos - e.pos)
	para = if para.Magnitude > 0.1 then para.Unit else e.dir
	e.dir = para
	acao(e, qual, ritmo)
	if qual == "pisao" then
		circulo(e, e.pos, 24, 1.15 * ritmo, 1.5)
		if furia then
			task.delay(0.5, function() if not e.morto then circulo(e, e.pos, 36, 1.1, 1.1) end end)
		end
		e.ocupado = agora + 1.7 * ritmo
	elseif qual == "meteoros" then
		for _, j in Players:GetPlayers() do
			local _, r = Fichas.humanoide(j)
			if r and (r.Position - e.pos).Magnitude < 90 then
				circulo(e, r.Position, 11, 1.2 * ritmo, 1.3)
				for i = 1, if furia then 5 else 3 do
					local a = rng:NextNumber(0, math.pi * 2)
					circulo(e, r.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(12, 26), 10, (1.2 + i * 0.2) * ritmo, 1.3)
				end
			end
		end
		e.ocupado = agora + 1.9 * ritmo
	elseif qual == "sopro" then
		for i = 1, 5 do
			circulo(e, e.pos + para * (10 + i * 11), 6 + i * 2, (0.9 + i * 0.14) * ritmo, 1.6)
		end
		e.ocupado = agora + 2.1 * ritmo
	else
		perto(e.pos, 260, "linha", { de = e.pos, dir = para, comp = 64, larg = 17, t = 0.9 * ritmo, cor = e.def.cor2 })
		e.ocupado = agora + 1.6 * ritmo
		task.delay(0.9 * ritmo, function()
			if not e.morto then e.investida = { dir = para, ate = os.clock() + 0.58, atingidos = {} } end
		end)
	end
	e.especial = agora + rng:NextNumber(4.5, 6.5) * ritmo
end

local function bater(e: Inimigo, alvo: Player)
	local def = e.def
	acao(e, "golpe")
	e.ocupado = os.clock() + def.preparo + 0.35
	e.prox = os.clock() + def.preparo + (if def.chefe then rng:NextNumber(1.5, 2.3) else rng:NextNumber(0.8, 1.3))
	task.delay(def.preparo, function()
		if e.morto or e.tonto > os.clock() then return end -- atordoar interrompe o golpe
		local _, r = Fichas.humanoide(alvo)
		if r and plano(r.Position - e.pos).Magnitude <= def.alcance + 2.5 and math.abs(r.Position.Y - e.pos.Y) < 9 + def.escala * 3 then
			Inimigos.ferirJogador(alvo, Regras.danoInimigo(def), e.pos)
		end
	end)
end

-- no máximo dois do grupo batem no mesmo jogador ao mesmo tempo; os outros cercam e esperam
local function vezDeBater(e: Inimigo, alvo: Player): boolean
	local n = 0
	for _, o in e.grupo do
		if o ~= e and o.alvo == alvo and o.ocupado > os.clock() then n += 1 end
	end
	return n < 2
end

local function escolherAlvo(e: Inimigo, jogadores: { { j: Player, pos: Vector3 } }): (Player?, Vector3?, number)
	local visao = if e.onda then 220 elseif e.alvo then e.def.visao * 1.7 else e.def.visao
	local melhor, mpos, md = nil :: Player?, nil :: Vector3?, visao
	for _, a in jogadores do
		local d = plano(a.pos - e.pos).Magnitude
		if a.j == e.alvo then d *= 0.7 end
		if d < md and plano(a.pos).Magnitude > 138 then
			melhor, mpos, md = a.j, a.pos, d
		end
	end
	return melhor, mpos, md
end

local function andar(e: Inimigo, destino: Vector3, vel: number, dt: number)
	local d = plano(destino - e.pos)
	if d.Magnitude < 0.3 then return end
	local passo = d.Unit
	for _, o in e.grupo do
		if o ~= e then
			local s = plano(e.pos - o.pos)
			local min = 2.6 * (e.def.escala + o.def.escala)
			if s.Magnitude < min then
				passo += (if s.Magnitude > 0.05 then s.Unit else Vector3.new(1, 0, 0)) * (1 - s.Magnitude / min) * 1.4
			end
		end
	end
	if passo.Magnitude < 0.05 then return end
	local q = e.pos + passo.Unit * math.min(vel * dt, d.Magnitude)
	if Mapa.altura(q.X, q.Z) < 1 then return end
	e.dir = d.Unit
	e.pos = Mapa.chao(q.X, q.Z)
end

function Inimigos.passo(dt: number)
	local agora = os.clock()
	local jogadores = {}
	for _, j in Players:GetPlayers() do
		local _, r = Fichas.humanoide(j)
		if r and Fichas.de(j) then table.insert(jogadores, { j = j, pos = r.Position }) end
	end
	for _, e in table.clone(vivos) do
		if e.morto then continue end
		local acordado = e.onda ~= nil
		if not acordado then
			for _, a in jogadores do
				if plano(a.pos - e.casa).Magnitude < 190 then acordado = true; break end
			end
		end
		if not acordado then
			if e.vida < e.vidaMax then
				e.vida = e.vidaMax
				table.clear(e.danos)
				e.part:SetAttribute("Vida", e.vida)
			end
			e.alvo = nil
			continue
		end
		local def = e.def
		local dot = e.dot
		if dot then
			if agora > dot.ate + 0.05 or dot.por.Parent ~= Players then
				e.dot = nil
			elseif agora >= dot.prox then
				dot.prox += 1
				Inimigos.ferir(e, dot.por, dot.dano, false)
				if e.morto then continue end
			end
		end
		if e.tonto > agora then
			e.part.CFrame = CFrame.lookAt(e.pos, e.pos + e.dir)
			continue
		end
		local freio = if e.lento > agora then 0.5 else 1
		local inv = e.investida
		if inv then
			local q = e.pos + inv.dir * 95 * dt
			if plano(q - e.casa).Magnitude < 85 then e.pos = Mapa.chao(q.X, q.Z) end
			for _, a in jogadores do
				if not inv.atingidos[a.j] and plano(a.pos - e.pos).Magnitude < 8.5 then
					inv.atingidos[a.j] = true
					Inimigos.ferirJogador(a.j, Regras.danoInimigo(def) * 1.6, e.pos)
				end
			end
			if agora > inv.ate then e.investida = nil end
		elseif agora >= e.ocupado then
			local alvo, apos, dist = escolherAlvo(e, jogadores)
			local limite = if e.onda then math.huge elseif def.chefe then 85 else 80
			if alvo and apos and plano(e.pos - e.casa).Magnitude < limite and e.estado ~= "voltando" then
				e.alvo = alvo
				if def.chefe and agora > e.especial then
					especial(e, apos)
				elseif dist <= def.alcance * 0.85 + 0.5 then
					e.dir = if plano(apos - e.pos).Magnitude > 0.2 then plano(apos - e.pos).Unit else e.dir
					if agora > e.prox and vezDeBater(e, alvo) then bater(e, alvo) end
				else
					andar(e, apos, def.vel * freio * (if def.chefe and e.vida < e.vidaMax * 0.4 then 1.3 else 1), dt)
				end
			else
				e.alvo = nil
				if plano(e.pos - e.casa).Magnitude > e.raio + 8 then
					e.estado = "voltando"
					andar(e, e.casa, def.vel * 1.6, dt)
					if e.vida < e.vidaMax then
						e.vida = math.min(e.vidaMax, e.vida + e.vidaMax * dt * 0.5)
						e.part:SetAttribute("Vida", math.floor(e.vida))
					end
				else
					e.estado = "parado"
					if not e.passeio and rng:NextNumber() < 0.02 then
						local a = rng:NextNumber(0, math.pi * 2)
						e.passeio = e.casa + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(0, e.raio)
					end
					local pas = e.passeio
					if pas then
						andar(e, pas, def.vel * 0.4, dt)
						if plano(pas - e.pos).Magnitude < 2 or rng:NextNumber() < 0.01 then e.passeio = nil end
					end
				end
			end
		end
		local cf = CFrame.lookAt(e.pos, e.pos + e.dir)
		if (cf.Position - e.part.Position).Magnitude > 0.05 or cf.LookVector:Dot(e.part.CFrame.LookVector) < 0.999 then
			e.part.CFrame = cf
		end
	end
end

function Inimigos.iniciar()
	for _, c in Config.Acampamentos do
		local casa = Mapa.chao(c.x, c.z)
		local grupo: { Inimigo } = {}
		local def = Config.Inimigos[c.tipo]
		-- cada monstro tem sua vaga, em espiral, longe das outras: ninguém nasce amontoado
		local function nascer()
			local livre = 1
			for i = 1, c.n do
				local usada = false
				for _, o in grupo do if o.vaga == i then usada = true end end
				if not usada then livre = i; break end
			end
			local a, d = livre * 2.4, if c.n == 1 then 0 else c.r * math.sqrt((livre - 0.35) / c.n)
			local x, z = c.x + math.cos(a) * d, c.z + math.sin(a) * d
			local e = Inimigos.criar(c.tipo, x, z, if c.n == 1 then casa else Mapa.chao(x, z), if c.n == 1 then c.r else 9, grupo)
			e.vaga = livre
		end
		for _ = 1, c.n do nascer() end
		task.spawn(function()
			while true do
				task.wait(if def.chefe then 45 else 9)
				if #grupo < c.n then
					if def.chefe then task.wait(15) end
					nascer()
				end
			end
		end)
	end
	task.spawn(function()
		local antes = os.clock()
		while true do
			task.wait(0.1)
			local agora = os.clock()
			local ok, erro = pcall(Inimigos.passo, math.min(0.25, agora - antes))
			if not ok then warn("[Inimigos] " .. tostring(erro)) end
			antes = agora
		end
	end)
end

return Inimigos
