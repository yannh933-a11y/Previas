--!strict
-- Ataques do jogador. O cliente só pede; alcance, tempo e dano são decididos aqui.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Mapa = require(RS.Shared.Mapa)
local Rede = require(RS.Shared.Rede)
local Fichas = require(script.Parent.Fichas)
local Inimigos = require(script.Parent.Inimigos)

local Combate = {}
type Tempo = { golpe: number, combo: number, ultimo: number, esquiva: number, pocao: number, hab: { number } }
local tempos: { [Player]: Tempo } = {}
local rng = Random.new()

local function tempo(j: Player): Tempo
	local t = tempos[j]
	if not t then
		t = { golpe = 0, combo = 0, ultimo = 0, esquiva = 0, pocao = 0, hab = { 0, 0, 0 } }
		tempos[j] = t
	end
	return t
end
function Combate.sair(j: Player)
	tempos[j] = nil
end

local function acertar(j: Player, f: Fichas.Ficha, centro: Vector3, raio: number, mult: number, frente: Vector3?): number
	local raca = Fichas.raca(f)
	local total = 0
	for _, e in table.clone(Inimigos.vivos) do
		local d = Vector3.new(e.pos.X - centro.X, 0, e.pos.Z - centro.Z)
		local corpo = e.def.escala * 1.8
		if d.Magnitude > raio + corpo or math.abs(e.pos.Y - centro.Y) > 18 then continue end
		if frente and d.Magnitude > corpo + 2 and d.Unit:Dot(frente) < 0.05 then continue end
		local crit = rng:NextNumber() < raca.critico
		local dano = Fichas.ataque(f) * mult * (if crit then 1.8 else 1)
		total += math.min(dano, math.max(0, e.vida))
		Inimigos.ferir(e, j, dano, crit)
	end
	if total > 0 and raca.roubo > 0 then
		local h = Fichas.humanoide(j)
		if h then h.Health = math.min(h.MaxHealth, h.Health + total * raca.roubo) end
	end
	return total
end

local function direcao(r: BasePart): Vector3
	local l = r.CFrame.LookVector
	local v = Vector3.new(l.X, 0, l.Z)
	return if v.Magnitude > 0.01 then v.Unit else Vector3.new(0, 0, -1)
end

function Combate.atacar(j: Player)
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not f or not h or not r or agora < t.golpe then return end
	t.combo = if agora - t.ultimo < 1.1 then t.combo % 3 + 1 else 1
	t.ultimo = agora
	t.golpe = agora + (if t.combo == 3 then 0.52 else 0.3)
	local forte = t.combo == 3
	local mult = if t.combo == 3 then 1.6 else 1
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "ataque" .. t.combo })
	task.delay(if t.combo == 3 then 0.17 else 0.11, function()
		local _, r2 = Fichas.humanoide(j)
		local f2 = Fichas.de(j)
		if r2 and f2 then acertar(j, f2, r2.Position, if forte then 11.5 else 10, mult, direcao(r2)) end
	end)
end

function Combate.habilidade(j: Player, i: number)
	local hab = Config.Habilidades[i]
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not hab or not f or not h or not r or f.nivel < hab.nivel or agora < t.hab[i] then return end
	t.hab[i] = agora + hab.recarga - 0.15
	local raca = Fichas.raca(f)
	local mult, raio, cura = hab.mult, hab.raio, 0
	if hab.id == "ult" then
		mult, raio, cura = raca.ultMult, raca.ultRaio, raca.ultCura
		Fichas.invencivel[j] = math.max(Fichas.invencivel[j] or 0, agora + 1.1)
	end
	local c = r.Position + direcao(r) * hab.frente
	local alvo = if hab.frente > 0 then Mapa.chao(c.X, c.Z) else r.Position
	Inimigos.avisarPerto(r.Position, 260, "hab", { quem = j.UserId, hab = hab.id, pos = Mapa.chao(alvo.X, alvo.Z), raio = raio, raca = raca.id, t = hab.atraso })
	Rede.Efeito:FireClient(j, "recarga", { i = i, t = hab.recarga })
	task.delay(hab.atraso, function()
		local h2, r2 = Fichas.humanoide(j)
		local f2 = Fichas.de(j)
		if not h2 or not r2 or not f2 then return end
		acertar(j, f2, if hab.frente > 0 then alvo else r2.Position, raio, mult, nil)
		if cura > 0 then h2.Health = math.min(h2.MaxHealth, h2.Health + h2.MaxHealth * cura) end
	end)
end

function Combate.esquivar(j: Player)
	local t = tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not h or not r or agora < t.esquiva then return end
	t.esquiva = agora + 1.1
	Fichas.invencivel[j] = math.max(Fichas.invencivel[j] or 0, agora + 0.45)
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "esquiva" })
end

function Combate.pocao(j: Player)
	local f, t = Fichas.de(j), tempo(j)
	local h, r = Fichas.humanoide(j)
	local agora = os.clock()
	if not f or not h or not r or agora < t.pocao or f.pocoes <= 0 or h.Health >= h.MaxHealth then return end
	t.pocao = agora + 4
	f.pocoes -= 1
	h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.45)
	Inimigos.avisarPerto(r.Position, 200, "anim", { quem = j.UserId, clipe = "pocao" })
	Fichas.marcar(j)
end

return Combate
