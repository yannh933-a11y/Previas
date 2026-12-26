--!strict
-- Constrói a ilha: relevo, estradas, vila, biomas, arenas, NPCs e coletas.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Mapa = require(RS.Shared.Mapa)
local Mundo = {}

local rng = Random.new(77)
local V3 = Vector3.new
local M = Enum.Material
local pasta = Instance.new("Folder")
pasta.Name = "Cenario"

type Op = { [string]: any }
local function peca(tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material, op: Op?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = tam
	p.Color = cor
	p.Material = mat
	p.CanCollide = true
	if op then
		for k, v in op do (p :: any)[k] = v end
	end
	p.CFrame = cf
	if not p.Parent then p.Parent = pasta end
	return p
end
Mundo.peca = peca

local SEM = { CanCollide = false, CanQuery = false, CanTouch = false }
local function solto(extra: Op?): Op
	local t = table.clone(SEM) :: Op
	if extra then for k, v in extra do t[k] = v end end
	return t
end
local function cunha(tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material)
	local w = Instance.new("WedgePart")
	w.Anchored = true
	w.Size = tam
	w.Color = cor
	w.Material = mat
	w.CFrame = cf
	w.Parent = pasta
end
local rgb = Color3.fromRGB

local function luz(p: BasePart, cor: Color3, alcance: number, brilho: number)
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Range = alcance
	l.Brightness = brilho
	l.Parent = p
end
local function fogo(p: BasePart, cor: Color3, tam: number)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Color = ColorSequence.new(Color3.new(1, 0.95, 0.7), cor)
	e.LightEmission = 0.9
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, tam), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.2, 1)
	e.Lifetime = NumberRange.new(0.5, 0.9)
	e.Speed = NumberRange.new(2, 4)
	e.Rate = 14
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Rotation = NumberRange.new(0, 360)
	e.Parent = p
end

---------------------------------------------------------------- relevo
local function estrada(x: number, z: number): boolean
	local r = math.sqrt(x * x + z * z)
	if r < 30 then return true end
	if r > 640 then return false end
	local onda = math.sin(r / 55) * math.min(12, r / 20)
	if math.abs(z) > math.abs(x) then return math.abs(x - onda) < 6.5 end
	return math.abs(z - onda) < 6.5
end

local function material(x: number, z: number, h: number, inclin: number): Enum.Material
	local reg = Mapa.regiao(x + math.noise(x / 22, z / 22) * 45, z + math.noise(z / 22, x / 22, 5) * 45)
	if h < 3.5 then return M.Sand end
	if estrada(x, z) and inclin < 1.1 then
		if reg == "vila" then return M.Cobblestone end
		return if reg == "deserto" then M.Sandstone elseif reg == "vulcao" then M.Pavement else M.Ground
	end
	local n = math.noise(x / 28, z / 28, 60)
	if reg == "vila" then return M.Grass end
	if reg == "floresta" then
		if inclin > 1.05 then return M.Rock end
		return if n > 0.28 then M.LeafyGrass elseif n < -0.42 then M.Mud else M.Grass
	elseif reg == "deserto" then
		return if inclin > 0.95 then M.Sandstone else M.Sand
	elseif reg == "gelo" then
		if inclin > 1.15 then return M.Glacier end
		return if n > 0.4 then M.Ice else M.Snow
	end
	if inclin > 1.2 then return M.Slate end
	return if math.abs(math.noise(x / 34, z / 34, 88)) < 0.035 then M.CrackedLava else M.Basalt
end

function Mundo.relevo()
	local T = workspace.Terrain
	T:Clear()
	T.WaterColor = rgb(40, 130, 165)
	T.WaterTransparency = 0.55
	T.WaterReflectance = 0.6
	T.WaterWaveSize = 0.18
	T.WaterWaveSpeed = 9
	T:SetMaterialColor(M.Grass, rgb(92, 142, 66))
	T:SetMaterialColor(M.LeafyGrass, rgb(70, 122, 58))
	T:SetMaterialColor(M.Sand, rgb(226, 194, 132))
	T:SetMaterialColor(M.Sandstone, rgb(196, 146, 92))
	T:SetMaterialColor(M.Basalt, rgb(48, 42, 46))
	T:SetMaterialColor(M.CrackedLava, rgb(255, 96, 30))
	T:SetMaterialColor(M.Snow, rgb(238, 246, 255))
	T:SetMaterialColor(M.Glacier, rgb(150, 205, 235))

	local RES, BL = 4, 32
	local lado = 900
	local FUNDO = -36
	for bx = -lado, lado - 1, BL * RES do
		for bz = -lado, lado - 1, BL * RES do
			local alt: { { number } } = {}
			local topo = Mapa.AGUA
			for i = 1, BL + 1 do
				alt[i] = {}
				for k = 1, BL + 1 do
					local h = Mapa.altura(bx + (i - 0.5) * RES, bz + (k - 0.5) * RES)
					alt[i][k] = h
					if h > topo then topo = h end
				end
			end
			local ny = math.ceil((topo + 4 - FUNDO) / RES)
			local mats: { any }, ocs: { any } = table.create(BL), table.create(BL)
			for i = 1, BL do
				local mi: any, oi: any = table.create(ny), table.create(ny)
				for j = 1, ny do
					mi[j] = table.create(BL, M.Air)
					oi[j] = table.create(BL, 0)
				end
				for k = 1, BL do
					local h = alt[i][k]
					local inc = math.max(math.abs(alt[i + 1][k] - h), math.abs(alt[i][k + 1] - h)) / RES
					local mat = material(bx + (i - 0.5) * RES, bz + (k - 0.5) * RES, h, inc)
					for j = 1, ny do
						local base = FUNDO + (j - 1) * RES
						local oc = math.clamp((h - base) / RES, 0, 1)
						if base < Mapa.AGUA and oc < 0.5 then
							mi[j][k] = M.Water
							oi[j][k] = 1
						elseif oc > 0 then
							mi[j][k] = mat
							oi[j][k] = oc
						end
					end
				end
				mats[i] = mi
				ocs[i] = oi
			end
			local regiao = Region3.new(V3(bx, FUNDO, bz), V3(bx + BL * RES, FUNDO + ny * RES, bz + BL * RES))
			T:WriteVoxels(regiao, RES, mats, ocs)
		end
		task.wait()
	end
end

---------------------------------------------------------------- enfeites
local function arvore(p: Vector3, e: number)
	local tronco = rgb(96, 68, 46)
	local giro = CFrame.Angles(0, rng:NextNumber(0, 6), math.rad(rng:NextNumber(-5, 5)))
	peca(V3(1.6 * e, 13 * e, 1.6 * e), CFrame.new(p + V3(0, 5.5 * e, 0)) * giro, tronco, M.Wood)
	local verde = Color3.fromHSV(rng:NextNumber(0.25, 0.36), rng:NextNumber(0.45, 0.65), rng:NextNumber(0.42, 0.62))
	for i = 1, 3 do
		local a = i * 2.1 + rng:NextNumber(0, 1)
		local s = rng:NextNumber(7, 10) * e
		local q = p + V3(math.cos(a) * 2.6 * e, (11 + i * 1.8) * e, math.sin(a) * 2.6 * e)
		peca(V3(s, s, s), CFrame.new(q), verde:Lerp(Color3.new(1, 1, 0.6), i * 0.05), M.Grass, solto({ Shape = Enum.PartType.Ball, CastShadow = i == 3 }))
	end
end
local function pinheiro(p: Vector3, e: number, neve: boolean)
	peca(V3(1.4 * e, 8 * e, 1.4 * e), CFrame.new(p + V3(0, 3 * e, 0)), rgb(80, 58, 44), M.Wood)
	local cor = if neve then rgb(196, 220, 226) else rgb(44, 92, 62)
	for i = 0, 3 do
		local s = (9 - i * 2.1) * e
		peca(V3(s, 2.6 * e, s), CFrame.new(p + V3(0, (6 + i * 3) * e, 0)) * CFrame.Angles(0, i * 0.7, 0), cor:Lerp(Color3.new(1, 1, 1), if neve then i * 0.2 else i * 0.06), if neve then M.Snow else M.Grass, solto({ CastShadow = i == 0 }))
	end
end
local function cacto(p: Vector3, e: number)
	local v = rgb(86, 132, 74)
	peca(V3(1.8 * e, 9 * e, 1.8 * e), CFrame.new(p + V3(0, 4 * e, 0)), v, M.Grass)
	for s = -1, 1, 2 do
		local y = 4 + s
		peca(V3(2.6 * e, 1.2 * e, 1.2 * e), CFrame.new(p + V3(s * 2 * e, y * e, 0)), v, M.Grass, solto())
		peca(V3(1.2 * e, 3.4 * e, 1.2 * e), CFrame.new(p + V3(s * 3 * e, (y + 1.5) * e, 0)), v, M.Grass, solto())
	end
	peca(V3(1, 1, 1) * e, CFrame.new(p + V3(0, 8.8 * e, 0)), rgb(255, 120, 170), M.Neon, solto({ Shape = Enum.PartType.Ball }))
end
local function pedra(p: Vector3, e: number, cor: Color3, mat: Enum.Material)
	local s = V3(rng:NextNumber(3, 6), rng:NextNumber(2.5, 5), rng:NextNumber(3, 6)) * e
	peca(s, CFrame.new(p + V3(0, s.Y * 0.25, 0)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)), cor, mat)
end
local function cristais(p: Vector3, e: number, cor: Color3, mat: Enum.Material)
	for i = 1, 3 do
		local h = rng:NextNumber(5, 11) * e
		peca(V3(1.5 * e, h, 1.5 * e), CFrame.new(p + V3(rng:NextNumber(-1.5, 1.5), h * 0.3, rng:NextNumber(-1.5, 1.5)) * e)
			* CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 3), rng:NextNumber(-0.5, 0.5)), cor, mat, { Transparency = if mat == M.Neon then 0.1 else 0.25, CanCollide = i == 1 })
	end
end
local function morta(p: Vector3, e: number)
	local c = rgb(38, 30, 32)
	peca(V3(1.3, 11, 1.3) * e, CFrame.new(p + V3(0, 4.5 * e, 0)), c, M.Wood)
	for i = 1, 4 do
		local cf = CFrame.new(p + V3(0, (4 + i * 1.5) * e, 0)) * CFrame.Angles(0, i * 1.9, 0) * CFrame.Angles(0, 0, 0.8) * CFrame.new(0, 2.4 * e, 0)
		peca(V3(0.5, 5, 0.5) * e, cf, c, M.Wood, solto())
	end
end
local function tocha(p: Vector3, cor: Color3)
	peca(V3(0.8, 7, 0.8), CFrame.new(p + V3(0, 3, 0)), rgb(70, 52, 40), M.Wood)
	local f = peca(V3(1.3, 1.3, 1.3), CFrame.new(p + V3(0, 7, 0)) * CFrame.Angles(0.6, 0.6, 0), cor, M.Neon, solto())
	luz(f, cor, 26, 1.5)
	fogo(f, cor, 1.8)
end

-- não deixa enfeite cair em estrada, arena, acampamento ou água
local reservas: { { number } } = {}
local function livre(x: number, z: number): boolean
	if x * x + z * z < 150 * 150 or x * x + z * z > 775 * 775 then return false end
	for dx = -8, 8, 8 do
		for dz = -8, 8, 8 do
			if estrada(x + dx, z + dz) then return false end
		end
	end
	for _, r in reservas do
		if (x - r[1]) ^ 2 + (z - r[2]) ^ 2 < r[3] * r[3] then return false end
	end
	return Mapa.altura(x, z) > 5
end

local function vegetacao()
	for _, a in Config.Acampamentos do table.insert(reservas, { a.x, a.z, if a.n == 1 then 82 else a.r + 6 }) end
	for _, c in Config.Coletas do table.insert(reservas, { c.x, c.z, 30 }) end
	for _, d in Config.Defesas do table.insert(reservas, { d.x, d.z, 46 }) end
	table.insert(reservas, { 325, 85, 52 })
	local cont = { floresta = 0, deserto = 0, gelo = 0, vulcao = 0 } :: { [string]: number }
	local limite = { floresta = 190, deserto = 90, gelo = 120, vulcao = 110 } :: { [string]: number }
	for _ = 1, 2600 do
		local x, z = rng:NextNumber(-780, 780), rng:NextNumber(-780, 780)
		if not livre(x, z) then continue end
		local reg = Mapa.regiao(x, z)
		if not limite[reg] or cont[reg] >= limite[reg] then continue end
		cont[reg] += 1
		local p = Mapa.chao(x, z)
		local e = rng:NextNumber(0.85, 1.6)
		local k = rng:NextNumber()
		if reg == "floresta" then
			if k < 0.62 then arvore(p, e) elseif k < 0.86 then pinheiro(p, e * 1.2, false) else pedra(p, e, rgb(120, 125, 118), M.Rock) end
		elseif reg == "deserto" then
			if k < 0.55 then cacto(p, e) else pedra(p, e * 1.3, rgb(190, 145, 95), M.Sandstone) end
		elseif reg == "gelo" then
			if k < 0.5 then pinheiro(p, e * 1.2, true) elseif k < 0.8 then cristais(p, e, rgb(150, 220, 255), M.Glass) else pedra(p, e, rgb(200, 215, 230), M.Slate) end
		else
			if k < 0.4 then morta(p, e) elseif k < 0.75 then cristais(p, e, rgb(44, 34, 42), M.Basalt) else cristais(p, e * 0.7, rgb(255, 90, 30), M.Neon) end
		end
	end
	for r = 170, 620, 75 do
		local onda = math.sin(r / 55) * math.min(12, r / 20) + 10
		tocha(Mapa.chao(onda, -r), rgb(120, 255, 170))
		tocha(Mapa.chao(r, onda), rgb(255, 190, 80))
		tocha(Mapa.chao(-r, onda), rgb(110, 200, 255))
		tocha(Mapa.chao(onda, r), rgb(255, 95, 45))
	end
end

---------------------------------------------------------------- vila e marcos
local function casa(x: number, z: number, cor: Color3)
	local cf = CFrame.lookAt(Mapa.chao(x, z), V3(0, Mapa.altura(x, z), 0))
	local mad = rgb(84, 58, 42)
	peca(V3(22, 2, 18), cf * CFrame.new(0, 0.4, 0), rgb(120, 118, 116), M.Cobblestone)
	peca(V3(19, 11, 15), cf * CFrame.new(0, 6.5, 0), rgb(232, 218, 190), M.Plaster)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			peca(V3(1.2, 11.4, 1.2), cf * CFrame.new(sx * 9.4, 6.6, sz * 7.4), mad, M.Wood)
		end
		-- telhado de duas águas
		cunha(V3(21.5, 8, 9.5), cf * CFrame.new(0, 16, sx * 4.75) * CFrame.Angles(0, if sx > 0 then math.pi else 0, 0), cor, M.RoofShingles)
		local jan = peca(V3(3, 3.4, 0.4), cf * CFrame.new(sx * 5.6, 7, -7.6), rgb(255, 214, 130), M.Neon, solto({ Transparency = 0.15 }))
		luz(jan, rgb(255, 200, 120), 14, 0.8)
		peca(V3(3.8, 0.6, 1.2), cf * CFrame.new(sx * 5.6, 5, -7.9), mad, M.Wood, solto())
	end
	peca(V3(4, 7.5, 0.6), cf * CFrame.new(0, 5, -7.6), rgb(98, 60, 38), M.WoodPlanks, solto())
	peca(V3(2.4, 9, 2.4), cf * CFrame.new(6, 18, 3), rgb(120, 92, 82), M.Brick)
end

local function vila()
	local telhas = { rgb(156, 70, 58), rgb(70, 96, 140), rgb(96, 120, 76), rgb(150, 104, 60) }
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * math.pi * 2
		casa(math.cos(a) * 88, math.sin(a) * 88, telhas[i % 4 + 1])
	end
	-- monumento da roleta no centro da praça (o cliente faz os orbes girarem)
	local c = Mapa.chao(0, 0)
	local cil = { Shape = Enum.PartType.Cylinder }
	peca(V3(1.6, 26, 26), CFrame.new(c + V3(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(150, 148, 156), M.Marble, cil)
	peca(V3(1.6, 19, 19), CFrame.new(c + V3(0, 1.7, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(190, 188, 198), M.Marble, cil)
	peca(V3(3, 10, 3), CFrame.new(c + V3(0, 7, 0)), rgb(70, 66, 92), M.Marble)
	local nucleo = peca(V3(4.5, 4.5, 4.5), CFrame.new(c + V3(0, 15, 0)), rgb(255, 236, 170), M.Neon, solto({ Shape = Enum.PartType.Ball, Name = "NucleoRoleta" }))
	luz(nucleo, rgb(255, 226, 150), 50, 2)
	-- portões nas quatro estradas
	for i = 0, 3 do
		local giro = CFrame.Angles(0, i * math.pi / 2, 0)
		local chao = (giro * CFrame.new(0, 0, -132)).Position
		local cf = CFrame.new(Mapa.chao(chao.X, chao.Z)) * giro
		local fita = ({ rgb(90, 220, 140), rgb(110, 200, 255), rgb(255, 95, 45), rgb(255, 200, 80) })[i + 1]
		for s = -1, 1, 2 do
			peca(V3(6, 24, 6), cf * CFrame.new(s * 14, 10, 0), rgb(134, 132, 138), M.Brick)
			peca(V3(7.5, 2, 7.5), cf * CFrame.new(s * 14, 23, 0), rgb(98, 96, 104), M.Slate)
			peca(V3(3.4, 11, 0.4), cf * CFrame.new(s * 14, 13, -3.3), fita, M.Fabric, solto())
			for j = 1, 3 do
				local q = (cf * CFrame.new(s * (14 + j * 15), 0, j * j * 1.6)).Position
				peca(V3(15.5, 13, 3.4), CFrame.lookAt(Mapa.chao(q.X, q.Z, 4), V3(0, Mapa.altura(q.X, q.Z) + 4, 0)), rgb(142, 140, 146), M.Brick)
			end
			tocha((cf * CFrame.new(s * 9, 0, 7)).Position, fita)
		end
		peca(V3(34, 4.5, 5), cf * CFrame.new(0, 21, 0), rgb(112, 110, 118), M.Brick)
	end
	-- forja do Kael
	local f = CFrame.lookAt(Mapa.chao(-50, -14), V3(0, Mapa.altura(-50, -14), 0))
	peca(V3(7, 5, 5), f * CFrame.new(6, 2, 4), rgb(86, 80, 82), M.Cobblestone)
	local brasa = peca(V3(4, 0.8, 3), f * CFrame.new(6, 4.6, 4), rgb(255, 110, 40), M.Neon, solto())
	luz(brasa, rgb(255, 120, 50), 24, 2)
	fogo(brasa, rgb(255, 90, 30), 3)
	peca(V3(3.6, 1.4, 1.8), f * CFrame.new(-1, 2.8, 3), rgb(74, 76, 84), M.Metal)
	peca(V3(1.6, 2.4, 1.4), f * CFrame.new(-1, 1, 3), rgb(60, 60, 68), M.Metal)
	-- mesa da Mira
	local mp = Mapa.chao(-30, 41)
	peca(V3(6, 3, 4), CFrame.new(mp + V3(0, 1.4, 0)), rgb(60, 44, 90), M.Fabric)
	local bola = peca(V3(2.4, 2.4, 2.4), CFrame.new(mp + V3(0, 4, 0)), rgb(130, 240, 255), M.Neon, solto({ Shape = Enum.PartType.Ball }))
	luz(bola, rgb(130, 240, 255), 20, 2)
end

-- vida na praça: barracas, lampiões, canteiros, bancos e caixotes
local function enfeitarVila()
	local madeira = rgb(112, 78, 52)
	for i = 0, 3 do
		local a = (i + 0.5) / 4 * math.pi * 2
		local p = Mapa.chao(math.cos(a) * 58, math.sin(a) * 58)
		local cf = CFrame.lookAt(p, V3(0, p.Y, 0))
		local pano = ({ rgb(214, 84, 84), rgb(84, 140, 214), rgb(230, 180, 80), rgb(110, 180, 110) })[i + 1]
		peca(V3(11, 3, 3), cf * CFrame.new(0, 1.4, 0), madeira, M.WoodPlanks)
		for s = -1, 1, 2 do
			peca(V3(0.6, 9, 0.6), cf * CFrame.new(s * 5.3, 4, 2.4), madeira, M.Wood)
			peca(V3(0.6, 8, 0.6), cf * CFrame.new(s * 5.3, 3.6, -2.4), madeira, M.Wood)
		end
		for j = 0, 5 do
			peca(V3(2, 0.35, 7), cf * CFrame.new(-5 + j * 2, 8.2, 0) * CFrame.Angles(0.14, 0, 0), if j % 2 == 0 then pano else rgb(244, 238, 224), M.Fabric, solto())
		end
		for j = 0, 4 do
			peca(V3(1.2, 1, 1.2), cf * CFrame.new(-4 + j * 2, 3.3, 0), Color3.fromHSV((i * 0.2 + j * 0.13) % 1, 0.65, 0.9), M.SmoothPlastic, solto({ Shape = Enum.PartType.Ball, CastShadow = false }))
		end
		for j = 0, 2 do
			peca(V3(2.6, 2.6, 2.6), cf * CFrame.new(8.5, 1.2 + (if j == 2 then 2.6 else 0), -1.4 + (j % 2) * 2.8) * CFrame.Angles(0, j * 0.3, 0), madeira, M.WoodPlanks)
		end
	end
	for i = 0, 11 do
		local a = (i + 0.25) / 12 * math.pi * 2
		local r = if i % 2 == 0 then 32 else 74
		local p = Mapa.chao(math.cos(a) * r, math.sin(a) * r)
		peca(V3(0.5, 9, 0.5), CFrame.new(p + V3(0, 4, 0)), rgb(44, 42, 52), M.Metal)
		local l = peca(V3(1.2, 1.5, 1.2), CFrame.new(p + V3(0, 9, 0)), rgb(255, 214, 140), M.Neon, solto())
		peca(V3(1.8, 0.4, 1.8), CFrame.new(p + V3(0, 10, 0)), rgb(44, 42, 52), M.Metal, solto())
		luz(l, rgb(255, 200, 120), 26, 1.3)
	end
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2 + 0.2
		local p = Mapa.chao(math.cos(a) * 19, math.sin(a) * 19)
		local cf = CFrame.lookAt(p, V3(0, p.Y, 0))
		if i % 2 == 0 then
			peca(V3(6, 0.5, 1.8), cf * CFrame.new(0, 1.6, 0), madeira, M.WoodPlanks)
			for s = -1, 1, 2 do peca(V3(0.6, 1.6, 1.6), cf * CFrame.new(s * 2.4, 0.8, 0), rgb(120, 118, 124), M.Slate) end
		else
			peca(V3(6, 1.4, 3), cf * CFrame.new(0, 0.6, 0), rgb(130, 126, 132), M.Cobblestone)
			for j = 0, 6 do
				peca(V3(0.9, 0.9, 0.9), cf * CFrame.new(-2.4 + j * 0.8, 1.7 + (j % 2) * 0.35, (j % 3 - 1) * 0.8), Color3.fromHSV((0.85 + j * 0.05 + i * 0.1) % 1, 0.55, 1), M.Grass, solto({ Shape = Enum.PartType.Ball, CastShadow = false }))
			end
		end
	end
	for i = 0, 9 do
		local a = (i + 0.1) / 10 * math.pi * 2
		local x, z = math.cos(a) * 110, math.sin(a) * 110
		if math.abs(x) > 24 and math.abs(z) > 24 then arvore(Mapa.chao(x, z), 1.15) end
	end
end

local function arenas()
	local estilos = {
		{ 0, -640, rgb(88, 78, 62), M.Wood, rgb(120, 255, 110) }, { 700, 0, rgb(206, 166, 110), M.Sandstone, rgb(60, 220, 255) },
		{ -700, 0, rgb(150, 210, 240), M.Glacier, rgb(200, 245, 255) }, { 0, 690, rgb(46, 36, 42), M.Basalt, rgb(255, 100, 30) },
	} :: { { any } }
	for _, e in estilos :: any do
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			local p = Mapa.chao(e[1] + math.cos(a) * 70, e[2] + math.sin(a) * 70)
			local h = 16 + (i % 3) * 7
			peca(V3(6, h, 6), CFrame.new(p + V3(0, h * 0.4, 0)) * CFrame.Angles(0, -a, math.rad(6)), e[3], e[4])
			peca(V3(1.2, h * 0.5, 0.5), CFrame.new(p + V3(0, h * 0.4, 0)) * CFrame.Angles(0, -a, math.rad(6)) * CFrame.new(-3.1, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), e[5], M.Neon, solto())
		end
	end
	-- pirâmide atrás do faraó
	for i = 0, 8 do
		local s = 90 - i * 10
		peca(V3(s, 8, s), CFrame.new(740, 24 + i * 8, -130) * CFrame.Angles(0, 0.4, 0), rgb(214, 174, 112), M.Sandstone)
	end
	peca(V3(9, 9, 9), CFrame.new(740, 102, -130) * CFrame.Angles(0.6, 0.8, 0.6), rgb(60, 220, 255), M.Neon)
	-- oásis
	for i = 1, 9 do
		local a = i * 0.72
		local p = Mapa.chao(325 + math.cos(a) * 50, 85 + math.sin(a) * 50)
		peca(V3(1.6, 17, 1.6), CFrame.new(p + V3(0, 7, 0)) * CFrame.Angles(0, a, 0.14), rgb(130, 96, 62), M.Wood)
		for j = 1, 5 do
			peca(V3(9, 0.4, 2.2), CFrame.new(p + V3(-2, 15.6, 0)) * CFrame.Angles(0, j * 1.26, 0) * CFrame.Angles(0, 0, -0.35) * CFrame.new(4, 0, 0), rgb(74, 150, 70), M.Grass, solto({ CastShadow = false }))
		end
	end
end

---------------------------------------------------------------- interações
local function gatilho(p: BasePart, acao: string, objeto: string, segura: number): ProximityPrompt
	local g = Instance.new("ProximityPrompt")
	g.ActionText = acao
	g.ObjectText = objeto
	g.HoldDuration = segura
	g.MaxActivationDistance = 13
	g.KeyboardKeyCode = Enum.KeyCode.T -- E e X são golpes
	g.GamepadKeyCode = Enum.KeyCode.DPadDown
	g.RequiresLineOfSight = false
	g.Parent = p
	return g
end

-- aoFalar(jogador, npc), aoColetar(jogador, tipo) -> pegou?, aoDefender(jogador, tipo)
function Mundo.interacoes(aoFalar: (Player, string) -> (), aoColetar: (Player, string) -> boolean, aoDefender: (Player, string) -> ())
	local npcs = Instance.new("Folder")
	npcs.Name = "NPCs"
	npcs.Parent = workspace
	for _, n in Config.NPCs do
		local p = peca(V3(3, 6, 3), CFrame.new(Mapa.chao(n.x, n.z, 3)) * CFrame.Angles(0, math.rad(n.rot), 0), n.cor, M.Plastic, { Transparency = 1, Name = n.id, Parent = npcs })
		gatilho(p, "Conversar", n.nome, 0).Triggered:Connect(function(j) aoFalar(j, n.id) end)
	end
	local coletas = Instance.new("Folder")
	coletas.Name = "Coletas"
	coletas.Parent = workspace
	for tipo, c in Config.Coletas do
		for i = 1, c.n do
			local a, d = i / c.n * math.pi * 2, rng:NextNumber(12, c.r)
			local p = peca(V3(1.6, 1.6, 1.6), CFrame.new(Mapa.chao(c.x + math.cos(a) * d, c.z + math.sin(a) * d, 2.2)), c.cor, M.Neon, solto({ Name = tipo, Parent = coletas }))
			luz(p, c.cor, 14, 2)
			local g = gatilho(p, "Pegar", c.nome, 0.5)
			g.Triggered:Connect(function(j)
				if not g.Enabled or not aoColetar(j, tipo) then return end
				g.Enabled = false
				p.Transparency = 1
				p:SetAttribute("Vazio", true)
				task.delay(15, function()
					p.Transparency = 0
					p:SetAttribute("Vazio", nil)
					g.Enabled = true
				end)
			end)
		end
	end
	for tipo, d in Config.Defesas do
		local base = Mapa.chao(d.x, d.z)
		peca(V3(12, 2, 12), CFrame.new(base + V3(0, 0.6, 0)), rgb(90, 84, 92), M.Slate)
		local p = peca(V3(4.5, 22, 4.5), CFrame.new(base + V3(0, 12, 0)) * CFrame.Angles(0, 0.78, 0), if tipo == "fenda" then rgb(50, 30, 40) else rgb(214, 174, 112), if tipo == "fenda" then M.Basalt else M.Sandstone)
		local topo = peca(V3(3.4, 3.4, 3.4), CFrame.new(base + V3(0, 26, 0)) * CFrame.Angles(0.6, 0, 0.6), d.cor, M.Neon, solto())
		luz(topo, d.cor, 40, 3)
		local toque = peca(V3(2, 2, 2), CFrame.new(base + V3(0, 4, 0)), d.cor, M.Neon, solto({ Transparency = 1 }))
		gatilho(toque, "Iniciar a defesa", d.nome, 0.8).Triggered:Connect(function(j) aoDefender(j, tipo) end)
		p.Name = tipo
	end
end

function Mundo.construir()
	pasta.Parent = workspace
	Mundo.relevo()
	vegetacao()
	vila()
	enfeitarVila()
	arenas()
	-- parede invisível no mar
	for i = 0, 23 do
		local a = i / 24 * math.pi * 2
		peca(V3(240, 300, 6), CFrame.lookAt(V3(math.cos(a) * 880, 60, math.sin(a) * 880), V3(0, 60, 0)), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CanQuery = false })
	end
	local s = Instance.new("SpawnLocation")
	s.Size = V3(16, 1, 16)
	s.CFrame = CFrame.new(Mapa.chao(0, -58, 0.2)) * CFrame.Angles(0, math.pi, 0)
	s.Anchored = true
	s.Transparency = 1
	s.CanCollide = false
	s.Duration = 2
	s.Neutral = true
	s.Parent = workspace
end

return Mundo
