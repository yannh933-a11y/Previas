--!strict
-- Corpos articulados feitos de peças. Cada osso guarda peças; a pose gira os ossos.
local Esqueleto = {}

export type Osso = { nome: string, pai: number, off: CFrame }
export type Corpo = {
	modelo: Model, ossos: { Osso }, indice: { [string]: number }, pecas: { BasePart }, donos: { number },
	locais: { CFrame }, cores: { Color3 }, mats: { Enum.Material }, transp: { number }, mundo: { CFrame }, destino: { CFrame }, escala: number,
	elastica: BasePart?, elasticaTam: Vector3,
}
export type Pose = { [string]: CFrame }

local V3 = Vector3.new
local M = Enum.Material
local rgb = Color3.fromRGB
local I = CFrame.identity

function Esqueleto.novo(escala: number): Corpo
	local m = Instance.new("Model")
	return { modelo = m, ossos = {}, indice = {}, pecas = {}, donos = {}, locais = {}, cores = {}, mats = {}, transp = {}, mundo = {}, destino = {}, escala = escala, elastica = nil, elasticaTam = Vector3.one }
end

local function osso(c: Corpo, nome: string, pai: string?, x: number, y: number, z: number)
	table.insert(c.ossos, { nome = nome, pai = if pai then c.indice[pai] else 0, off = CFrame.new(V3(x, y, z) * c.escala) })
	c.indice[nome] = #c.ossos
end

local function peca(c: Corpo, dono: string, tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material?, forma: string?, transp: number?): BasePart
	local p: BasePart
	if forma == "cunha" then
		p = Instance.new("WedgePart")
	else
		local q = Instance.new("Part")
		if forma == "cilindro" then q.Shape = Enum.PartType.Cylinder end
		p = q
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = tam * c.escala
	p.Color = cor
	p.Material = mat or M.SmoothPlastic
	p.Transparency = transp or 0
	p.CastShadow = tam.X * tam.Y * tam.Z * c.escala > 0.8
	if forma == "esfera" then
		local me = Instance.new("SpecialMesh")
		me.MeshType = Enum.MeshType.Sphere
		me.Parent = p
	end
	p.Parent = c.modelo
	local n = #c.pecas + 1
	c.pecas[n] = p
	c.donos[n] = c.indice[dono]
	c.locais[n] = CFrame.new(cf.Position * c.escala) * cf.Rotation
	c.cores[n] = cor
	c.mats[n] = p.Material
	c.transp[n] = p.Transparency
	return p
end
Esqueleto.peca = peca

local function pos(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end
local function ang(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

function Esqueleto.mover(c: Corpo, raiz: CFrame, pose: Pose)
	for i, o in c.ossos do
		local base = if o.pai == 0 then raiz else c.mundo[o.pai]
		local giro = pose[o.nome]
		c.mundo[i] = if giro then base * o.off * giro else base * o.off
	end
	for i, l in c.locais do
		c.destino[i] = c.mundo[c.donos[i]] * l
	end
	workspace:BulkMoveTo(c.pecas, c.destino, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- humanoide
local function membros(c: Corpo, cor: Color3, cor2: Color3, mat: Enum.Material)
	osso(c, "quadril", nil, 0, 2.15, 0)
	osso(c, "tronco", "quadril", 0, 0.25, 0)
	osso(c, "cabeca", "tronco", 0, 1.95, 0)
	for _, l in { { "D", 1 }, { "E", -1 } } :: { { any } } do
		local s, x = l[1], l[2]
		osso(c, "braco" .. s, "tronco", 1.32 * x, 1.6, 0)
		osso(c, "ante" .. s, "braco" .. s, 0, -1, 0)
		osso(c, "perna" .. s, "quadril", 0.5 * x, 0, 0)
		osso(c, "canela" .. s, "perna" .. s, 0, -1.05, 0)
		peca(c, "braco" .. s, V3(0.7, 1.15, 0.75), pos(0, -0.45, 0), cor, mat)
		peca(c, "braco" .. s, V3(0.95, 0.7, 0.95), pos(0.05 * x, 0.05, 0), cor2, mat, "esfera")
		peca(c, "ante" .. s, V3(0.62, 1.05, 0.66), pos(0, -0.45, 0), cor, mat)
		peca(c, "ante" .. s, V3(0.7, 0.55, 0.72), pos(0, -1.05, 0), cor2, mat, "esfera")
		peca(c, "perna" .. s, V3(0.82, 1.2, 0.86), pos(0, -0.45, 0), cor, mat)
		peca(c, "canela" .. s, V3(0.74, 0.95, 0.78), pos(0, -0.45, 0), cor, mat)
		peca(c, "canela" .. s, V3(0.84, 0.4, 1.25), pos(0, -0.92, -0.2), cor2, mat)
	end
	peca(c, "quadril", V3(1.75, 0.6, 1), pos(0, 0.05, 0), cor2, mat)
	peca(c, "tronco", V3(1.95, 1.75, 1.05), pos(0, 0.95, 0), cor, mat)
end
local function olhos(c: Corpo, cor: Color3, y: number, z: number, t: number)
	for s = -1, 1, 2 do peca(c, "cabeca", V3(t, t, 0.12), pos(s * 0.27, y, z), cor, M.Neon) end
end

local EXTRAS: { [string]: (Corpo, Color3, Color3) -> () } = {}
function EXTRAS.espada(c, cor, cor2)
	peca(c, "cabeca", V3(1.05, 1, 1.05), pos(0, 0.65, 0), cor, M.Limestone)
	peca(c, "cabeca", V3(0.75, 0.32, 0.7), pos(0, 0.12, -0.12), cor:Lerp(Color3.new(), 0.15), M.Limestone)
	olhos(c, cor2, 0.68, -0.52, 0.24)
	for i = 0, 2 do peca(c, "tronco", V3(1.7, 0.16, 1.12), pos(0, 0.55 + i * 0.42, 0), cor:Lerp(Color3.new(), 0.45), M.Limestone) end
	peca(c, "anteD", V3(0.2, 3.4, 0.55), pos(0, -1.2, -1.75) * ang(-80, 0, 0), rgb(170, 160, 140), M.Metal)
	peca(c, "anteD", V3(0.9, 0.2, 0.5), pos(0, -1.1, -0.35) * ang(-80, 0, 0), cor2, M.Metal)
	peca(c, "cabeca", V3(1.2, 0.35, 1.2), pos(0, 1.15, 0), rgb(150, 120, 60), M.Metal)
end
function EXTRAS.chifres(c, cor, cor2)
	peca(c, "cabeca", V3(1.2, 1.15, 1.15), pos(0, 0.65, 0), cor, M.Fabric)
	peca(c, "cabeca", V3(0.9, 0.42, 0.4), pos(0, 0.35, -0.6), cor:Lerp(Color3.new(), 0.3), M.SmoothPlastic)
	olhos(c, cor2, 0.75, -0.58, 0.25)
	for s = -1, 1, 2 do
		peca(c, "cabeca", V3(0.32, 0.95, 0.32), pos(s * 0.65, 1.25, 0) * ang(0, 0, -s * 35), rgb(60, 52, 50), M.Slate)
		peca(c, "cabeca", V3(0.2, 0.7, 0.2), pos(s * 0.85, 1.8, 0) * ang(0, 0, s * 18), rgb(240, 230, 210), M.Slate)
		peca(c, "cabeca", V3(0.13, 0.35, 0.13), pos(s * 0.28, 0.2, -0.78), rgb(245, 240, 225))
	end
	peca(c, "tronco", V3(2.35, 0.8, 1.35), pos(0, 1.65, 0.05), cor:Lerp(Color3.new(1, 1, 1), 0.2), M.Fabric, "esfera")
end
function EXTRAS.algoz(c, cor, cor2)
	EXTRAS.chifres(c, cor, cor2)
	peca(c, "tronco", V3(0.7, 0.9, 0.12), pos(0, 1.05, -0.56), cor2, M.Neon)
	for s = -1, 1, 2 do
		peca(c, "tronco", V3(1.1, 0.5, 1.3), pos(s * 1.35, 1.95, 0) * ang(0, 0, -s * 16), rgb(34, 28, 32), M.Metal)
		peca(c, "tronco", V3(0.28, 0.9, 0.28), pos(s * 1.55, 2.4, 0) * ang(0, 0, -s * 25), cor2, M.Neon)
	end
	peca(c, "anteD", V3(0.24, 5, 0.24), pos(0, -1.1, -1) * ang(-85, 0, 0), rgb(50, 36, 32), M.Wood)
	peca(c, "anteD", V3(0.24, 1.5, 2), pos(0, -0.6, -3) * ang(-85, 0, 0), rgb(70, 66, 76), M.Metal)
	peca(c, "anteD", V3(0.28, 1.6, 0.3), pos(0, 0.35, -2.95) * ang(-85, 0, 0), cor2, M.Neon)
end
function EXTRAS.ent(c, cor, cor2)
	peca(c, "cabeca", V3(1.3, 1.35, 1.1), pos(0, 0.65, 0), cor, M.Wood)
	olhos(c, cor2, 0.72, -0.56, 0.28)
	peca(c, "cabeca", V3(0.75, 0.16, 0.12), pos(0, 0.25, -0.56), cor2, M.Neon)
	for i = 1, 6 do
		local a = i * 60
		peca(c, "cabeca", V3(0.22, 1.5, 0.22), pos(0, 1.3, 0) * ang(0, a, 0) * ang(0, 0, 42) * pos(0, 0.55, 0), cor, M.Wood)
		peca(c, "cabeca", V3(1, 0.75, 1), pos(0, 1.4, 0) * ang(0, a, 0) * ang(0, 0, 42) * pos(0, 1.3, 0), rgb(68, 108, 52), M.LeafyGrass, "esfera")
	end
	peca(c, "tronco", V3(0.75, 0.95, 0.14), pos(0, 1, -0.55) * ang(0, 0, 45), cor2, M.Neon)
	for s = -1, 1, 2 do
		peca(c, "tronco", V3(1.5, 0.9, 1.5), pos(s * 1.25, 1.95, 0), rgb(74, 116, 56), M.LeafyGrass, "esfera")
		for j = -1, 1 do peca(c, if s > 0 then "anteD" else "anteE", V3(0.2, 0.95, 0.2), pos(j * 0.25, -1.55, -0.1) * ang(j * 10, 0, j * 14), cor, M.Wood) end
	end
end
function EXTRAS.farao(c, cor, cor2)
	local ouro, azul = rgb(255, 200, 70), rgb(40, 70, 150)
	peca(c, "cabeca", V3(1.05, 1.15, 1), pos(0, 0.62, 0), cor, M.Fabric)
	olhos(c, cor2, 0.68, -0.51, 0.24)
	peca(c, "cabeca", V3(1.45, 0.7, 1.3), pos(0, 1.15, 0.08), ouro, M.Metal)
	for s = -1, 1, 2 do
		peca(c, "cabeca", V3(0.4, 1.5, 1.05), pos(s * 0.72, 0.35, 0.12) * ang(0, 0, s * 9), azul, M.Fabric)
		peca(c, "cabeca", V3(0.43, 0.2, 1.08), pos(s * 0.7, 0.5, 0.12) * ang(0, 0, s * 9), ouro, M.Metal)
		peca(c, "tronco", V3(1.2, 0.4, 1.35), pos(s * 1.2, 1.95, 0) * ang(0, 0, -s * 14), ouro, M.Metal)
	end
	peca(c, "cabeca", V3(0.2, 0.6, 0.25), pos(0, 1.65, -0.55), cor2, M.Neon)
	peca(c, "cabeca", V3(0.3, 0.9, 0.3), pos(0, -0.1, -0.45), ouro, M.Metal)
	peca(c, "tronco", V3(2.05, 0.45, 1.2), pos(0, 1.62, 0), ouro, M.Metal)
	peca(c, "tronco", V3(0.6, 0.6, 0.15), pos(0, 1.2, -0.56) * ang(0, 0, 45), cor2, M.Neon)
	peca(c, "quadril", V3(0.8, 1.7, 0.14), pos(0, -0.75, -0.55), azul, M.Fabric)
	peca(c, "anteD", V3(0.2, 5.6, 0.2), pos(0, -1.1, -0.6) * ang(-85, 0, 0), ouro, M.Metal)
	peca(c, "anteD", V3(0.85, 0.85, 0.85), pos(0, -0.85, -3.5), cor2, M.Neon, "esfera")
end
function EXTRAS.gelo(c, cor, cor2)
	peca(c, "cabeca", V3(1.25, 1.1, 1.15), pos(0, 0.6, 0), cor, M.Glacier)
	olhos(c, cor2, 0.68, -0.58, 0.28)
	for i = -2, 2 do peca(c, "cabeca", V3(0.3, 1.2 - math.abs(i) * 0.2, 0.3), pos(i * 0.27, 1.45, 0) * ang(-8, 0, -i * 11), cor2, M.Glass, nil, 0.15) end
	peca(c, "cabeca", V3(0.9, 0.9, 0.4), pos(0, -0.05, -0.5), cor2, M.Ice)
	for s = -1, 1, 2 do
		peca(c, "tronco", V3(1.3, 0.9, 1.4), pos(s * 1.3, 1.9, 0) * ang(0, 0, -s * 15), cor, M.Glacier)
		for j = 0, 2 do peca(c, "tronco", V3(0.35, 1.5 - j * 0.3, 0.35), pos(s * (1.05 + j * 0.42), 2.6 - j * 0.2, 0.1) * ang(0, 0, -s * (12 + j * 18)), cor2, M.Glass, nil, 0.15) end
		peca(c, if s > 0 then "anteD" else "anteE", V3(1.15, 1.3, 1.15), pos(0, -0.8, 0), cor, M.Glacier)
	end
	peca(c, "tronco", V3(0.9, 0.9, 0.2), pos(0, 1.05, -0.55) * ang(0, 0, 45), cor2, M.Neon)
end
function EXTRAS.guarda(c, cor, cor2)
	local aco = rgb(70, 62, 74)
	peca(c, "cabeca", V3(1.15, 1.2, 1.15), pos(0, 0.62, 0), aco, M.Metal)
	peca(c, "cabeca", V3(0.95, 0.16, 0.12), pos(0, 0.68, -0.58), cor2, M.Neon)
	peca(c, "cabeca", V3(0.18, 0.9, 1.4), pos(0, 1.45, 0.1), cor2:Lerp(Color3.new(), 0.35), M.Fabric)
	peca(c, "tronco", V3(2.15, 1.7, 1.25), pos(0, 1, 0), aco, M.Metal)
	peca(c, "tronco", V3(0.5, 0.8, 0.12), pos(0, 1.15, -0.66) * ang(0, 0, 45), cor2, M.Neon)
	peca(c, "tronco", V3(2.1, 3.7, 0.14), pos(0, 0, 0.74) * ang(7, 0, 0), cor, M.Fabric)
	for s = -1, 1, 2 do peca(c, "tronco", V3(1.15, 0.6, 1.4), pos(s * 1.35, 1.95, 0) * ang(0, 0, -s * 15), aco, M.Metal) end
	peca(c, "anteD", V3(0.22, 6, 0.22), pos(0, -1.1, -1.2) * ang(-85, 0, 0), rgb(40, 28, 30), M.Wood)
	peca(c, "anteD", V3(0.2, 1.8, 0.7), pos(0, -0.75, -5) * ang(-85, 0, 0), cor2, M.Neon)
	peca(c, "anteE", V3(0.3, 2.6, 2), pos(-0.5, -0.7, 0), aco, M.Metal)
end
function EXTRAS.conde(c, cor, cor2)
	local pele, ouro = rgb(214, 204, 210), rgb(212, 175, 105)
	peca(c, "cabeca", V3(1, 1.2, 1), pos(0, 0.65, 0), pele)
	olhos(c, cor2, 0.72, -0.51, 0.2)
	peca(c, "cabeca", V3(1.1, 0.5, 1.15), pos(0, 1.2, 0.08), rgb(24, 16, 22), M.Fabric)
	peca(c, "cabeca", V3(0.3, 0.42, 0.2), pos(0, 0.98, -0.52) * ang(0, 0, 45), rgb(24, 16, 22), M.Fabric)
	for s = -1, 1, 2 do
		peca(c, "cabeca", V3(0.1, 0.26, 0.1), pos(s * 0.16, 0.2, -0.54), Color3.new(1, 1, 1), M.Neon)
		peca(c, "tronco", V3(0.95, 1.7, 0.16), pos(s * 0.72, 2.5, 0.42) * ang(-10, s * 30, -s * 16), cor2:Lerp(Color3.new(), 0.45), M.Fabric)
		peca(c, "tronco", V3(1.4, 4.6, 0.14), pos(s * 0.85, -0.3, 0.8) * ang(10, s * 16, s * 7), cor, M.Fabric)
		peca(c, "tronco", V3(1.36, 4.5, 0.08), pos(s * 0.85, -0.3, 0.7) * ang(10, s * 16, s * 7), cor2:Lerp(Color3.new(), 0.4), M.Fabric)
		peca(c, "tronco", V3(1, 0.5, 1.2), pos(s * 1.3, 1.95, 0) * ang(0, 0, -s * 18), ouro, M.Metal)
		for j = -1, 1 do peca(c, if s > 0 then "anteD" else "anteE", V3(0.12, 0.9, 0.16), pos(j * 0.2, -1.65, -0.1) * ang(j * 8, 0, j * 10), cor2, M.Neon) end
	end
	peca(c, "tronco", V3(1.1, 1.5, 0.12), pos(0, 1, -0.55), rgb(120, 20, 36), M.Fabric)
	peca(c, "tronco", V3(0.42, 0.42, 0.14), pos(0, 1.62, -0.62) * ang(0, 0, 45), cor2, M.Neon)
	peca(c, "quadril", V3(1.85, 0.3, 1.1), pos(0, 0.25, 0), ouro, M.Metal)
	for i = 0, 6 do peca(c, "cabeca", V3(0.16, 0.55 + (i % 2) * 0.25, 0.16), pos(math.cos(i * 0.9) * 0.52, 1.6, math.sin(i * 0.9) * 0.52), ouro, M.Metal) end
end
-- roupas dos NPCs
function EXTRAS.lyra(c, cor, cor2)
	local pele = rgb(214, 170, 140)
	peca(c, "cabeca", V3(1, 1.05, 1), pos(0, 0.6, 0), pele)
	olhos(c, rgb(120, 90, 200), 0.65, -0.5, 0.13)
	peca(c, "cabeca", V3(1.2, 0.7, 1.2), pos(0, 1.05, 0.1), rgb(235, 235, 245), M.Fabric, "esfera")
	peca(c, "cabeca", V3(1.1, 1.8, 0.35), pos(0, 0.1, 0.55), rgb(235, 235, 245), M.Fabric)
	peca(c, "quadril", V3(2.1, 2, 1.5), pos(0, -1.1, 0), cor, M.Fabric)
	peca(c, "tronco", V3(0.35, 1.8, 0.1), pos(0, 0.9, -0.55), cor2, M.Fabric)
	peca(c, "anteD", V3(0.2, 5.4, 0.2), pos(0, -1.05, -0.2) * ang(-90, 0, 0), rgb(96, 70, 50), M.Wood)
	peca(c, "anteD", V3(0.7, 0.7, 0.7), pos(0, -1.05, -3), cor2, M.Neon, "esfera")
end
function EXTRAS.bren(c, cor, cor2)
	peca(c, "cabeca", V3(1, 1.05, 1), pos(0, 0.6, 0), rgb(196, 144, 110))
	olhos(c, rgb(40, 40, 50), 0.62, -0.5, 0.13)
	peca(c, "cabeca", V3(1.15, 0.6, 1.15), pos(0, 1.05, 0), rgb(160, 165, 178), M.Metal)
	peca(c, "cabeca", V3(0.2, 0.7, 1.3), pos(0, 1.5, 0.1), cor2, M.Fabric)
	peca(c, "tronco", V3(2.1, 1.4, 1.2), pos(0, 1.15, 0), rgb(160, 165, 178), M.Metal)
	peca(c, "tronco", V3(1.9, 3.2, 0.15), pos(0, 0.2, 0.68) * ang(5, 0, 0), cor2, M.Fabric)
	peca(c, "tronco", V3(0.25, 3.8, 0.5), pos(0.2, 0.9, 0.95) * ang(0, 0, 32), rgb(200, 205, 215), M.Metal)
end
function EXTRAS.kael(c, cor, cor2)
	peca(c, "cabeca", V3(1, 1.05, 1), pos(0, 0.6, 0), rgb(150, 100, 74))
	olhos(c, rgb(40, 30, 30), 0.65, -0.5, 0.13)
	peca(c, "cabeca", V3(1.05, 0.8, 0.5), pos(0, 0.1, -0.35), rgb(70, 40, 28), M.Fabric, "esfera")
	peca(c, "tronco", V3(1.6, 2.4, 0.15), pos(0, 0.5, -0.58), rgb(84, 58, 40), M.Leather)
	peca(c, "anteD", V3(0.22, 2.4, 0.22), pos(0, -1.05, -0.8) * ang(-90, 0, 0), rgb(96, 70, 50), M.Wood)
	peca(c, "anteD", V3(0.7, 0.7, 1.3), pos(0, -1.05, -2), rgb(90, 92, 102), M.Metal)
end
function EXTRAS.mira(c, cor, cor2)
	peca(c, "cabeca", V3(1, 1.05, 1), pos(0, 0.6, 0), rgb(112, 76, 60))
	olhos(c, cor2, 0.65, -0.5, 0.15)
	peca(c, "cabeca", V3(1.35, 1.35, 1.3), pos(0, 0.75, 0.2), cor, M.Fabric, "esfera")
	peca(c, "quadril", V3(2.1, 2, 1.5), pos(0, -1.1, 0), cor, M.Fabric)
	for i = 0, 4 do peca(c, "tronco", V3(0.3, 0.3, 0.3), pos(math.cos(i * 1.257) * 1.8, 2.8, math.sin(i * 1.257) * 1.8), cor2, M.Neon, "esfera") end
end
function EXTRAS.orin(c, cor, cor2)
	peca(c, "cabeca", V3(1, 1.05, 1), pos(0, 0.6, 0), rgb(206, 160, 128))
	olhos(c, rgb(50, 70, 50), 0.65, -0.5, 0.13)
	peca(c, "cabeca", V3(1.8, 0.15, 1.8), pos(0, 1.1, 0), cor, M.Fabric)
	peca(c, "cabeca", V3(1.05, 0.55, 1.05), pos(0, 1.35, 0), cor, M.Fabric)
	peca(c, "tronco", V3(2.3, 0.7, 1.4), pos(0, 1.65, 0), rgb(150, 126, 96), M.Fabric, "esfera")
	peca(c, "tronco", V3(0.2, 3.6, 0.2), pos(-0.3, 1, 0.75) * ang(0, 0, -30), cor2, M.Wood)
end

---------------------------------------------------------------- fera
local function fera(c: Corpo, cor: Color3, cor2: Color3, ferrao: boolean)
	local mat = if ferrao then M.Slate else M.Fabric
	osso(c, "corpo", nil, 0, 2, 0)
	osso(c, "pescoco", "corpo", 0, 0.35, -1.55)
	osso(c, "cabeca", "pescoco", 0, 0.3, -0.55)
	osso(c, "boca", "cabeca", 0, -0.25, -0.35)
	peca(c, "corpo", V3(1.5, 1.35, 3.3), pos(0, 0, 0.1), cor, mat)
	peca(c, "corpo", V3(1.85, 1.75, 1.7), pos(0, 0.12, -0.95), cor:Lerp(Color3.new(1, 1, 1), 0.08), mat, "esfera")
	peca(c, "pescoco", V3(1.05, 1.05, 1.1), pos(0, 0.05, -0.15), cor, mat)
	peca(c, "cabeca", V3(1.15, 0.95, 1.1), pos(0, 0.1, -0.3), cor, mat)
	peca(c, "cabeca", V3(0.62, 0.45, 0.85), pos(0, 0, -1.05), cor:Lerp(Color3.new(), 0.2), mat)
	peca(c, "boca", V3(0.55, 0.2, 0.85), pos(0, 0, -0.65), cor:Lerp(Color3.new(), 0.35), mat)
	olhos(c, cor2, 0.28, -0.86, 0.2)
	for s = -1, 1, 2 do
		peca(c, "cabeca", V3(0.13, 0.25, 0.13), pos(s * 0.2, -0.27, -1.35), rgb(245, 240, 225))
		if ferrao then
			peca(c, "cabeca", V3(0.4, 0.4, 1.7), pos(s * 1.1, -0.2, -0.9) * ang(0, s * 14, 0), cor, mat)
			peca(c, "cabeca", V3(0.8, 0.5, 1.1), pos(s * 1, -0.2, -2.1) * ang(0, s * -8, 0), cor2, mat)
		else
			peca(c, "cabeca", V3(0.32, 0.65, 0.16), pos(s * 0.38, 0.8, 0) * ang(-10, 0, -s * 12), cor, mat, "cunha")
		end
	end
	for i = 0, 3 do
		peca(c, "corpo", V3(0.24, 0.7 - i * 0.08, 0.5), pos(0, 0.95 - i * 0.08, -1 + i * 0.75) * ang(28, 0, 0), if ferrao then cor2 else cor:Lerp(Color3.new(), 0.3), mat)
	end
	for _, l in { { "FD", 0.62, -1.1 }, { "FE", -0.62, -1.1 }, { "TD", 0.6, 1.4 }, { "TE", -0.6, 1.4 } } :: { { any } } do
		local s = l[1]
		osso(c, "perna" .. s, "corpo", l[2], -0.35, l[3])
		osso(c, "canela" .. s, "perna" .. s, 0, -0.8, 0)
		peca(c, "perna" .. s, V3(0.55, 1, 0.7), pos(0, -0.35, 0), cor, mat)
		peca(c, "canela" .. s, V3(0.4, 0.85, 0.42), pos(0, -0.35, 0), cor:Lerp(Color3.new(), 0.2), mat)
		peca(c, "canela" .. s, V3(0.5, 0.22, 0.65), pos(0, -0.74, -0.12), cor:Lerp(Color3.new(), 0.35), mat)
	end
	local pai = "corpo"
	for i = 1, 4 do
		if i == 1 then osso(c, "cauda1", "corpo", 0, 0.3, 1.7) else osso(c, "cauda" .. i, pai, 0, 0, 0.85) end
		pai = "cauda" .. i
		local g = if ferrao then 0.6 - i * 0.06 else 0.5 - i * 0.07
		peca(c, pai, V3(g, g, 0.95), pos(0, 0, 0.42), if i % 2 == 0 and ferrao then cor2 else cor, mat)
	end
	if ferrao then peca(c, "cauda4", V3(0.3, 0.3, 0.9), pos(0, -0.15, 1.1) * ang(-35, 0, 0), rgb(255, 230, 120), M.Neon) end
end

---------------------------------------------------------------- gosma
local function gosma(c: Corpo, cor: Color3, cor2: Color3)
	osso(c, "corpo", nil, 0, 0, 0)
	osso(c, "rosto", "corpo", 0, 1.25, 0)
	c.elasticaTam = V3(3.4, 2.7, 3.4) * c.escala
	c.elastica = peca(c, "corpo", V3(3.4, 2.7, 3.4), pos(0, 1.3, 0), cor, M.Glass, "esfera", 0.25)
	peca(c, "rosto", V3(1.2, 1.1, 1.2), pos(0, -0.1, 0.2), cor2, M.Neon, "esfera", 0.2)
	for s = -1, 1, 2 do
		peca(c, "rosto", V3(0.42, 0.6, 0.3), pos(s * 0.55, 0.35, -1.42), rgb(24, 40, 34), M.SmoothPlastic, "esfera")
		peca(c, "rosto", V3(0.16, 0.2, 0.12), pos(s * 0.55 + 0.08, 0.48, -1.58), Color3.new(1, 1, 1), M.Neon, "esfera")
	end
	peca(c, "rosto", V3(0.5, 0.14, 0.2), pos(0, -0.05, -1.55), rgb(24, 40, 34), M.SmoothPlastic, "esfera")
end

---------------------------------------------------------------- dragão
local function dragao(c: Corpo, cor: Color3, cor2: Color3)
	local esc = cor:Lerp(Color3.new(), 0.35)
	osso(c, "corpo", nil, 0, 3, 0)
	peca(c, "corpo", V3(2.3, 2, 4.4), pos(0, 0, 0), cor, M.Slate)
	peca(c, "corpo", V3(2.8, 2.6, 2.4), pos(0, 0.1, -1.4), cor, M.Slate, "esfera")
	peca(c, "corpo", V3(1.5, 0.3, 4.2), pos(0, -1, 0), cor2, M.Neon, nil, 0.25)
	for i = 0, 4 do peca(c, "corpo", V3(0.26, 1.1, 0.7), pos(0, 1.4, -1.8 + i * 0.95) * ang(30, 0, 0), cor2, M.Neon) end
	local pai = "corpo"
	for i = 1, 4 do
		if i == 1 then osso(c, "pesc1", "corpo", 0, 0.5, -2.1) else osso(c, "pesc" .. i, pai, 0, 0, -1.05) end
		pai = "pesc" .. i
		local g = 1.45 - i * 0.14
		peca(c, pai, V3(g, g, 1.3), pos(0, 0, -0.5), if i % 2 == 0 then esc else cor, M.Slate)
		peca(c, pai, V3(0.2, 0.7, 0.5), pos(0, g * 0.62, -0.4) * ang(30, 0, 0), cor2, M.Neon)
	end
	osso(c, "cabeca", "pesc4", 0, 0.05, -1)
	osso(c, "boca", "cabeca", 0, -0.25, -0.3)
	peca(c, "cabeca", V3(1.35, 0.95, 1.4), pos(0, 0.1, -0.5), cor, M.Slate)
	peca(c, "cabeca", V3(0.95, 0.5, 1.5), pos(0, 0.02, -1.75), cor, M.Slate)
	peca(c, "boca", V3(0.85, 0.28, 2), pos(0, -0.1, -1.1), esc, M.Slate)
	peca(c, "boca", V3(0.5, 0.1, 1.6), pos(0, 0.08, -1), cor2, M.Neon)
	for s = -1, 1, 2 do
		peca(c, "cabeca", V3(0.14, 0.24, 0.42), pos(s * 0.69, 0.3, -0.75), rgb(255, 230, 90), M.Neon)
		peca(c, "cabeca", V3(0.3, 0.3, 1.7), pos(s * 0.45, 0.75, 0.7) * ang(28, s * 14, 0), rgb(40, 32, 34), M.Slate)
		for j = 0, 2 do peca(c, "cabeca", V3(0.12, 0.35, 0.12), pos(s * 0.4, -0.3, -1.3 - j * 0.42), rgb(245, 238, 220)) end
		local l = if s > 0 then "D" else "E"
		osso(c, "asa" .. l, "corpo", s * 1.1, 1, -0.9)
		osso(c, "ponta" .. l, "asa" .. l, s * 4.2, 0, 0)
		peca(c, "asa" .. l, V3(4.4, 0.4, 0.45), pos(s * 2.1, 0, 0), esc, M.Slate)
		peca(c, "asa" .. l, V3(4.2, 0.12, 3.6), pos(s * 2.1, -0.05, 1.8), cor2:Lerp(cor, 0.55), M.Fabric, nil, 0.05)
		peca(c, "ponta" .. l, V3(5, 0.3, 0.35), pos(s * 2.3, 0, 0.35) * ang(0, -s * 9, 0), esc, M.Slate)
		for j = 0, 2 do peca(c, "ponta" .. l, V3(1.6, 0.1, 3.4 - j * 0.9), pos(s * (0.8 + j * 1.55), -0.05, 2 - j * 0.2), cor2:Lerp(cor, 0.5), M.Fabric, nil, 0.05) end
	end
	for _, l in { { "FD", 1.15, -1.3 }, { "FE", -1.15, -1.3 }, { "TD", 1.15, 1.5 }, { "TE", -1.15, 1.5 } } :: { { any } } do
		local s = l[1]
		osso(c, "perna" .. s, "corpo", l[2], -0.4, l[3])
		osso(c, "canela" .. s, "perna" .. s, 0, -1.25, 0)
		peca(c, "perna" .. s, V3(0.95, 1.6, 1.2), pos(0, -0.5, 0), cor, M.Slate)
		peca(c, "canela" .. s, V3(0.7, 1.3, 0.75), pos(0, -0.55, 0), esc, M.Slate)
		peca(c, "canela" .. s, V3(0.95, 0.35, 1.4), pos(0, -1.18, -0.3), rgb(40, 32, 34), M.Slate)
	end
	pai = "corpo"
	for i = 1, 6 do
		if i == 1 then osso(c, "cauda1", "corpo", 0, 0.1, 2.1) else osso(c, "cauda" .. i, pai, 0, 0, 1.2) end
		pai = "cauda" .. i
		local g = 1.45 - i * 0.18
		peca(c, pai, V3(g, g, 1.4), pos(0, 0, 0.6), if i % 2 == 0 then esc else cor, M.Slate)
		peca(c, pai, V3(0.18, 0.55, 0.45), pos(0, g * 0.6, 0.6) * ang(-30, 0, 0), cor2, M.Neon)
	end
	peca(c, "cauda6", V3(1.5, 0.2, 1.5), pos(0, 0, 1.6) * ang(0, 45, 0), cor2, M.Neon)
end

function Esqueleto.criar(rig: string, cor: Color3, cor2: Color3, escala: number, extra: string): Corpo
	local c = Esqueleto.novo(escala)
	if rig == "gosma" then
		gosma(c, cor, cor2)
	elseif rig == "fera" then
		fera(c, cor, cor2, extra == "ferrao")
	elseif rig == "dragao" then
		dragao(c, cor, cor2)
	else
		local mat = if extra == "ent" then M.Wood elseif extra == "gelo" then M.Glacier elseif extra == "espada" then M.Limestone else M.Fabric
		membros(c, cor, if extra == "ent" or extra == "gelo" then cor:Lerp(Color3.new(), 0.25) else cor:Lerp(cor2, 0.25), mat)
		local f = EXTRAS[extra]
		if f then f(c, cor, cor2) end
	end
	for i = 1, #c.pecas do c.destino[i] = I end
	return c
end

return Esqueleto
