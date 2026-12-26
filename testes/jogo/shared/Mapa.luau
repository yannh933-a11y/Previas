--!strict
-- Relevo do mundo como função pura: servidor e cliente chegam à mesma altura sem raycast.
local Mapa = {}

Mapa.RAIO = 860
Mapa.AGUA = 0

-- Áreas planas: vila, acampamentos e arenas. {x, z, raio, altura}
local PLANOS = {
	{ 0, 0, 125, 14 }, { 0, -240, 45, 16 }, { -110, -410, 48, 20 }, { 130, -430, 50, 22 }, { 0, -640, 75, 26 },
	{ 430, -70, 50, 18 }, { 420, 170, 45, 16 }, { 560, 110, 48, 24 }, { 700, 0, 75, 28 },
	{ -340, 70, 46, 26 }, { -540, 120, 50, 40 }, { -450, -120, 50, 34 }, { -700, 0, 75, 52 },
	{ 70, 340, 45, 20 }, { -100, 470, 48, 26 }, { 130, 520, 46, 30 }, { 0, 690, 80, 46 },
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
	if math.abs(x) > math.abs(z) then
		return if x > 0 then "deserto" else "gelo"
	end
	return if z > 0 then "vulcao" else "floresta"
end

function Mapa.altura(x: number, z: number): number
	local n1 = math.noise(x / 170, z / 170, 3.3)
	local n2 = math.noise(x / 60, z / 60, 9.1)
	local f, d, g, v = pesos(x, z)
	local r = math.sqrt(x * x + z * z)
	local longe = suave(150, 520, r)
	local floresta = 18 + n1 * 20 + n2 * 6
	local duna = 1 - math.abs(math.noise(x / 95, z / 140, 21.7)) * 2
	local deserto = 14 + duna * 15 + n1 * 6
	local pico = math.max(0, math.noise(x / 105, z / 105, 40.2) + 0.12)
	local gelo = 22 + longe * 12 + pico * 120 * longe + n2 * 5
	local crista = math.max(0, math.noise(x / 85, z / 85, 71.5))
	local vulcao = 18 + longe * 10 + crista * 75 * longe + n2 * 6
	local h = floresta * f + deserto * d + gelo * g + vulcao * v

	-- borda da cratera do dragão, com abertura virada para a vila
	local dx, dz = x, z - 690
	local dc = math.sqrt(dx * dx + dz * dz)
	if dc < 190 and dc > 80 then
		local aberto = suave(0.55, 0.9, -dz / dc)
		h += math.sin((dc - 80) / 110 * math.pi) * 62 * (1 - aberto)
	end

	-- lago do oásis
	local ox, oz = x - 325, z - 85
	local dl = math.sqrt(ox * ox + oz * oz)
	h = h + (-9 - h) * (1 - suave(16, 46, dl))

	for _, p in PLANOS do
		local px, pz = x - p[1], z - p[2]
		local q = px * px + pz * pz
		local fora = p[3] * 1.8
		if q < fora * fora then
			h = h + (p[4] - h) * (1 - suave(p[3], fora, math.sqrt(q)))
		end
	end
	-- o mundo é uma ilha
	return h + (-30 - h) * suave(Mapa.RAIO - 85, Mapa.RAIO, r)
end

function Mapa.chao(x: number, z: number, acima: number?): Vector3
	return Vector3.new(x, Mapa.altura(x, z) + (acima or 0), z)
end

return Mapa
