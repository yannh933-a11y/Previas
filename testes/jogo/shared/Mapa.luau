--!strict
-- Relevo do mundo como função pura: servidor e cliente chegam à mesma altura sem raycast.
local Mapa = {}

Mapa.RAIO = 1500 -- a primeira versão tinha 860: a área agora é 3 vezes maior
Mapa.AGUA = 0
Mapa.CASTELO = { x = -850, z = -862 }

-- Áreas planas: vila, acampamentos, arenas e marcos. {x, z, raio, altura}
local PLANOS = {
	{ 0, 0, 125, 14 }, { 0, -418, 84, 18 }, { -191, -713, 84, 26 }, { 226, -748, 88, 30 }, { 0, -1114, 78, 34 },
	{ 748, -122, 84, 20 }, { 731, 296, 84, 18 }, { 974, 191, 62, 32 }, { 1218, 0, 78, 36 },
	{ -592, 122, 84, 32 }, { -940, 209, 84, 58 }, { -783, -209, 88, 46 }, { -1218, 0, 78, 74 },
	{ 122, 592, 84, 24 }, { -174, 818, 84, 34 }, { 226, 905, 60, 42 }, { 0, 1201, 84, 56 },
	{ -690, -700, 88, 70 }, { -850, -862, 92, 96 }, { 40, -720, 22, 26 },
}

local function suave(a: number, b: number, v: number): number
	local t = math.clamp((v - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
Mapa.suave = suave

local function pesos(x: number, z: number): (number, number, number, number)
	local r = math.sqrt(x * x + z * z)
	if r < 1 then return 0.25, 0.25, 0.25, 0.25 end -- no centro não há direção
	local nx, nz = x / r, z / r
	local f = math.max(0, -nz) ^ 4
	local d = math.max(0, nx) ^ 4
	local g = math.max(0, -nx) ^ 4
	local v = math.max(0, nz) ^ 4
	local s = f + d + g + v
	return f / s, d / s, g / s, v / s
end

function Mapa.regiao(x: number, z: number): string
	if x * x + z * z < 165 * 165 then return "vila" end
	if (x + 770) ^ 2 + (z + 780) ^ 2 < 290 * 290 then return "castelo" end
	if math.abs(x) > math.abs(z) then
		return if x > 0 then "deserto" else "gelo"
	end
	return if z > 0 then "vulcao" else "floresta"
end

-- desvio lateral das quatro estradas principais a uma distância r da vila
function Mapa.curva(r: number): number
	return math.sin(r / 130) * math.min(46, r / 14)
end
local function segmento(x: number, z: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((x - ax - dx * t) ^ 2 + (z - az - dz * t) ^ 2)
end
-- distância até o caminho mais próximo: 4 estradas, o anel que liga as regiões e a trilha do castelo
function Mapa.caminho(x: number, z: number): number
	local r = math.sqrt(x * x + z * z)
	local d = math.huge
	if r < 1130 then
		d = if math.abs(z) > math.abs(x) then math.abs(x - Mapa.curva(r)) else math.abs(z - Mapa.curva(r))
	end
	if r > 640 and r < 1000 then
		d = math.min(d, math.abs(r - 810 - math.sin(math.atan2(z, x) * 7) * 36) + 1.5)
	end
	if x < -400 and z < -400 then d = math.min(d, segmento(x, z, -560, -575, -835, -835)) end
	return d
end

function Mapa.altura(x: number, z: number): number
	local n1 = math.noise(x / 210, z / 210, 3.3)
	local n2 = math.noise(x / 60, z / 60, 9.1)
	local f, d, g, v = pesos(x, z)
	local r = math.sqrt(x * x + z * z)
	local longe = suave(150, 800, r)
	-- perto dos caminhos as montanhas baixam e dá para andar
	local livre = 0.12 + 0.88 * suave(12, 85, Mapa.caminho(x, z))
	-- platôs: degraus largos que criam penhascos e mirantes
	local pl = math.max(0, math.noise(x / 150, z / 150, 55.5) - 0.08)
	local plato = (suave(0.02, 0.07, pl) * 20 + suave(0.18, 0.24, pl) * 22) * longe * livre
	local floresta = 20 + n1 * 24 + n2 * 6 + plato
	local duna = 1 - math.abs(math.noise(x / 105, z / 160, 21.7)) * 2
	local deserto = 15 + duna * 18 * livre + n1 * 8 + plato * 0.9
	local pico = math.max(0, math.noise(x / 140, z / 140, 40.2) + 0.14)
	local gelo = 24 + longe * 22 + pico * 185 * longe * livre + n2 * 5
	local crista = math.max(0, math.noise(x / 105, z / 105, 71.5) + 0.05)
	local vulcao = 19 + longe * 16 + crista * 120 * longe * livre + n2 * 6
	local h = floresta * f + deserto * d + gelo * g + vulcao * v

	-- planalto do castelo
	local dc = math.sqrt((x + 800) ^ 2 + (z + 810) ^ 2)
	h = h + (72 + n1 * 14 - h) * (1 - suave(170, 330, dc))

	-- borda da cratera do dragão, com abertura virada para a vila
	local dx, dz = x, z - 1201
	local dk = math.sqrt(dx * dx + dz * dz)
	if dk < 215 and dk > 86 then
		local aberto = suave(0.55, 0.9, -dz / dk)
		h += math.sin((dk - 86) / 129 * math.pi) * 85 * (1 - aberto)
	end

	-- lagos: oásis, floresta e gelo
	for _, l in { { 566, 148, 20, 58 }, { 300, -520, 34, 88 }, { -560, 330, 36, 92 } } do
		local px, pz = x - l[1], z - l[2]
		local q = px * px + pz * pz
		if q < l[4] * l[4] then h = h + (-9 - h) * (1 - suave(l[3], l[4], math.sqrt(q))) end
	end

	for _, p in PLANOS do
		local px, pz = x - p[1], z - p[2]
		local q = px * px + pz * pz
		local fora = p[3] * 1.75
		if q < fora * fora then
			h = h + (p[4] - h) * (1 - suave(p[3], fora, math.sqrt(q)))
		end
	end
	-- o mundo é uma ilha
	return h + (-30 - h) * suave(Mapa.RAIO - 130, Mapa.RAIO, r)
end

function Mapa.chao(x: number, z: number, acima: number?): Vector3
	return Vector3.new(x, Mapa.altura(x, z) + (acima or 0), z)
end

return Mapa
