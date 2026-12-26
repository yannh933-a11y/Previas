--!strict
-- Ataques e poderes do jogador. O cliente só pede; alcance, tempo e dano são decididos aqui.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Mapa = require(RS.Shared.Mapa)
local Rede = require(RS.Shared.Rede)
local Fichas = require(script.Parent.Fichas)
local Inimigos = require(script.Parent.Inimigos)

local Combate = {}
type Tempo = { golpe: number, combo: number, ultimo: number, esquiva: number, pocao: number, poder: { [string]: number } }
local tempos: { [Player]: Tempo } = {}
local rng = Random.new()

-- impacto de cada golpe da sequência; igual ao quadro de impacto da animação no cliente
local IMPACTO = { 0.17, 0.17, 0.27 }
local CADENCIA = { 0.36, 0.36, 0.66 }

local function tempo(j: Player): Tempo
	local t = tempos[j]
	if not t then
		t = { golpe = 0, combo = 0, ultimo = 0, esquiva = 0, pocao = 0, poder = {} }
		tempos[j] = t
	end
	return t
end
function Combate.sair(j: Player)
	tempos[j] = nil
end
local function plano(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function direcao(r: BasePart): Vector3
	local v = plano(r.CFrame.LookVector)
	return if v.Magnitude > 0.01 then v.Unit else Vector3.new(0, 0, -1)
end
local function preso(j: Player): boolean
	return (Fichas.preso[j] or 0) > os.clock()
end

type Area = { centro: Vector3, raio: number, frente: Vector3?, cone: number?, comp: number? }
local function dentro(e: Inimigos.Inimigo, a: Area): boolean
	local corpo = e.def.escala * 1.8
	local d = plano(e.pos - a.centro)
	if math.abs(e.pos.Y - a.centro.Y) > 20 then return false end
	local f = a.frente
	if a.comp and f then -- faixa reta
		local ao = d:Dot(f)
		return ao > -corpo and ao < a.comp + corpo and (d - f * ao).Magnitude < a.raio + corpo
	end
	if d.Magnitude > a.raio + corpo then return false end
	return not f or d.Magnitude < corpo + 2 or d.Unit:Dot(f) > (a.cone or 0)
end

local function acertar(j: Player, f: Fichas.Ficha, a: Area, mult: number, p: Config.Poder?): number
	local raca = Fichas.raca(f)
	local base = Fichas.ataque(f) * mult * (1 + Fichas.bonus(j, "dano"))
	local total = 0
	for _, e in table.clone(Inimigos.vivos) do
		if not dentro(e, a) then continue end
		local crit = rng:NextNumber() < raca.critico
		local dano = base * (if crit then 1.8 else 1)
		if p and p.contra ~= "" and Inimigos.tem(e, p.contra) then dano *= 1.4 end
		total += math.min(dano, math.max(0, e.vida))
		if p then
			if p.puxa then Inimigos.puxar(e, a.centro, 13) end
			Inimigos.estado(e, p.status, p.dura, j, Fichas.ataque(f) * 0.35)
		end
		Inimigos.ferir(e, j, dano, crit)
	end
	local roubo = raca.roubo + Fichas.bonus(j, "roubo") + (if p and p.forma ~= "buff" then p.roubo else 0)
	if total > 0 and roubo > 0 then
		local h = Fichas.humanoide(j)
		-- limite por golpe: roubo de vida forte não vira imortalidade
		if h then h.Health = math.min(h.MaxHealth, h.Health + math.min(total * roubo, h.MaxHealth * 0.3)) end
	end
	return total
end

function Combate.atacar(j: Player)
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not f or not h or not r or agora < t.golpe or preso(j) then return end
	t.combo = if agora - t.ultimo < 1.25 then t.combo % 3 + 1 else 1
	t.ultimo = agora
	local n = t.combo
	t.golpe = agora + CADENCIA[n]
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "ataque" .. n })
	task.delay(IMPACTO[n], function()
		local _, r2 = Fichas.humanoide(j)
		local f2 = Fichas.de(j)
		if r2 and f2 then acertar(j, f2, { centro = r2.Position, raio = if n == 3 then 12.5 else 10.5, frente = direcao(r2), cone = 0.05 }, if n == 3 then 2.35 else 1.25) end
	end)
end

function Combate.habilidade(j: Player, slot: number)
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not f or f.raca == "" or not h or not r or preso(j) then return end
	local raca: any = f.raca
	local i = Regras.barra(f.slots, raca)[slot]
	local p = i and Config.Poderes[raca][i]
	if not p or f.nivel < p.nivel then return end
	local id = raca .. i
	if agora < (t.poder[id] or 0) then return end
	local teste = Fichas.testando(j)
	local recarga = if teste and teste.semRecarga then 0.4 else p.recarga
	t.poder[id] = agora + recarga - 0.12
	t.golpe = math.max(t.golpe, agora + p.trava)
	-- risco: parado e sem esquiva até o golpe sair
	Fichas.travar(j, p.trava)
	local dir = direcao(r)
	local origem = r.Position
	local centro = origem
	if p.forma == "frente" or p.forma == "chuva" then
		-- cai sobre o inimigo mais próximo à frente; sem alvo, no alcance máximo
		centro = origem + dir * p.alcance
		local md = p.alcance + 6
		for _, e in Inimigos.vivos do
			local d = plano(e.pos - origem)
			if d.Magnitude < md and (d.Magnitude < 5 or d.Unit:Dot(dir) > 0.4) then
				md = d.Magnitude
				centro = origem + (if d.Magnitude > p.alcance then d.Unit * p.alcance else d)
			end
		end
	end
	local pontos: { Vector3 } = {}
	if p.forma == "chuva" then
		for k = 1, p.golpes do
			local a, d = k * 2.4 + rng:NextNumber(0, 0.5), p.raio * math.sqrt((k - 0.5) / p.golpes) * 0.8
			pontos[k] = Mapa.chao(centro.X + math.cos(a) * d, centro.Z + math.sin(a) * d)
		end
	end
	Inimigos.avisarPerto(origem, 280, "poder", { quem = j.UserId, raca = f.raca, i = i, pos = Mapa.chao(centro.X, centro.Z), dir = dir, pts = pontos })
	Rede.Efeito:FireClient(j, "recarga", { i = slot, t = recarga })

	task.delay(p.atraso, function()
		local h2, r2 = Fichas.humanoide(j)
		local f2 = Fichas.de(j)
		if not h2 or not r2 or not f2 or f2.raca ~= f.raca then return end
		if p.intocavel > 0 then Fichas.invencivel[j] = math.max(Fichas.invencivel[j] or 0, os.clock() + p.intocavel) end
		if p.cura > 0 then h2.Health = math.min(h2.MaxHealth, h2.Health + h2.MaxHealth * p.cura) end
		if p.bDano + p.bVel + p.bEscudo + p.bRegen > 0 or p.forma == "buff" then
			local dura = math.max(p.dura, 5)
			Fichas.reforco[j] = { fim = os.clock() + dura, dano = p.bDano, vel = p.bVel, escudo = p.bEscudo, regen = p.bRegen, roubo = if p.forma == "buff" then p.roubo else 0 }
			Fichas.velocidade(j)
			task.delay(dura + 0.05, Fichas.velocidade, j)
			Rede.Efeito:FireClient(j, "reforco", { icone = p.icone, nome = p.nome, t = dura })
		end
		if p.forma == "buff" then return end
		local d2 = direcao(r2)
		if p.forma == "chuva" then
			for k, q in pontos do
				task.delay((k - 1) * 0.11, function()
					local f3 = Fichas.de(j)
					if f3 then acertar(j, f3, { centro = q, raio = math.max(6, p.raio * 0.42) }, p.mult, p) end
				end)
			end
			return
		end
		for k = 1, p.golpes do
			task.delay((k - 1) * 0.16, function()
				local f3 = Fichas.de(j)
				local _, r3 = Fichas.humanoide(j)
				if not f3 or not r3 then return end
				local cresce = if p.golpes > 1 and p.forma == "area" then 0.6 + 0.4 * k / p.golpes else 1
				if p.forma == "cone" then
					acertar(j, f3, { centro = r3.Position, raio = p.raio, frente = direcao(r3), cone = 0.2 }, p.mult, p)
				elseif p.forma == "area" then
					acertar(j, f3, { centro = r3.Position, raio = p.raio * cresce }, p.mult, p)
				elseif p.forma == "frente" then
					acertar(j, f3, { centro = centro, raio = p.raio }, p.mult, p)
				else -- avanço, linha e projétil: faixa reta a partir do jogador
					acertar(j, f3, { centro = r2.Position, raio = p.raio, frente = d2, comp = p.alcance }, p.mult, p)
				end
			end)
		end
	end)
end

function Combate.esquivar(j: Player)
	local t = tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not h or not r or agora < t.esquiva or preso(j) then return end
	t.esquiva = agora + 1.1
	Fichas.invencivel[j] = math.max(Fichas.invencivel[j] or 0, agora + 0.42)
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "esquiva" })
end

function Combate.pocao(j: Player)
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not f or not h or not r or agora < t.pocao or f.pocoes <= 0 or h.Health >= h.MaxHealth then return end
	t.pocao = agora + 5
	f.pocoes -= 1
	h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.4)
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "pocao" })
	Fichas.marcar(j)
end

return Combate
