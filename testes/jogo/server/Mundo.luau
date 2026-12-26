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
	return x * x + z * z < 900 or Mapa.caminho(x, z) < 6.5
end

local function material(x: number, z: number, h: number, inclin: number): Enum.Material
	local reg = Mapa.regiao(x + math.noise(x / 22, z / 22) * 45, z + math.noise(z / 22, x / 22, 5) * 45)
	if h < 3.5 then return M.Sand end
	if estrada(x, z) and inclin < 1.1 then
		if reg == "vila" then return M.Cobblestone end
		return if reg == "deserto" then M.Sandstone elseif reg == "vulcao" then M.Pavement elseif reg == "castelo" then M.Cobblestone else M.Ground
	end
	local n = math.noise(x / 28, z / 28, 60)
	if reg == "vila" then return M.Grass end
	if reg == "floresta" then
		if inclin > 1.05 then return M.Rock end
		return if n > 0.28 then M.LeafyGrass elseif n < -0.42 then M.Mud else M.Grass
	elseif reg == "deserto" then
		return if inclin > 0.95 then M.Sandstone else M.Sand
	elseif reg == "castelo" then
		if inclin > 1 then return M.Slate end
		return if n > 0.2 then M.Mud else M.LeafyGrass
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
	local lado = 1536
	local FUNDO = -36
	for bx = -lado, lado - 1, BL * RES do
		for bz = -lado, lado - 1, BL * RES do
			local meio = BL * RES / 2
			if math.sqrt((bx + meio) ^ 2 + (bz + meio) ^ 2) > Mapa.RAIO + 95 then -- só mar
				T:FillBlock(CFrame.new(bx + meio, -18, bz + meio), V3(BL * RES, 36, BL * RES), M.Water)
				continue
			end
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
		peca(V3(s, s, s) * 1.15, CFrame.new(q), verde:Lerp(Color3.new(1, 1, 0.6), i * 0.06), M.LeafyGrass, solto({ Shape = Enum.PartType.Ball, CastShadow = i == 3 }))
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
	if x * x + z * z < 150 * 150 or x * x + z * z > 1370 * 1370 then return false end
	if Mapa.caminho(x, z) < 15 then return false end
	for _, r in reservas do
		if (x - r[1]) ^ 2 + (z - r[2]) ^ 2 < r[3] * r[3] then return false end
	end
	return Mapa.altura(x, z) > 5
end

local function vegetacao()
	for _, a in Config.Acampamentos do table.insert(reservas, { a.x, a.z, if a.n == 1 then 88 else a.r * 0.72 }) end
	for _, c in Config.Coletas do table.insert(reservas, { c.x, c.z, 40 }) end
	for _, d in Config.Defesas do table.insert(reservas, { d.x, d.z, 46 }) end
	for _, q in { { 566, 148, 66 }, { 40, -720, 46 }, { 860, -330, 60 }, { -640, 40, 60 }, { -470, -330, 40 }, { 430, 330, 40 }, { -560, 330, 80 }, { 300, -520, 80 } } do table.insert(reservas, q) end
	for _, q in Config.Baus do table.insert(reservas, { q.x, q.z, 13 }) end
	for _, q in Config.Pedras do table.insert(reservas, { q.x, q.z, 18 }) end
	local cont = { floresta = 0, deserto = 0, gelo = 0, vulcao = 0, castelo = 0 } :: { [string]: number }
	local limite = { floresta = 400, deserto = 170, gelo = 230, vulcao = 210, castelo = 110 } :: { [string]: number }
	for tent = 1, 5200 do
		if tent % 400 == 0 then task.wait() end
		local x, z = rng:NextNumber(-1360, 1360), rng:NextNumber(-1360, 1360)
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
		elseif reg == "castelo" then
			if k < 0.7 then morta(p, e * 1.25) else cristais(p, e * 0.8, rgb(255, 40, 70), M.Neon) end
		else
			if k < 0.4 then morta(p, e) elseif k < 0.75 then cristais(p, e, rgb(44, 34, 42), M.Basalt) else cristais(p, e * 0.7, rgb(255, 90, 30), M.Neon) end
		end
	end
	for r = 170, 1090, 84 do
		local o = Mapa.curva(r) + 10
		tocha(Mapa.chao(o, -r), rgb(120, 255, 170))
		tocha(Mapa.chao(r, o), rgb(255, 190, 80))
		tocha(Mapa.chao(-r, o), rgb(110, 200, 255))
		tocha(Mapa.chao(o, r), rgb(255, 95, 45))
	end
	for i = 0, 6 do
		local t = i / 6
		tocha(Mapa.chao(-560 - 225 * t + 9, -575 - 215 * t - 9), rgb(255, 50, 80))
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
		{ 0, -1114, rgb(88, 78, 62), M.Wood, rgb(120, 255, 110) }, { 1218, 0, rgb(206, 166, 110), M.Sandstone, rgb(60, 220, 255) },
		{ -1218, 0, rgb(150, 210, 240), M.Glacier, rgb(200, 245, 255) }, { 0, 1201, rgb(46, 36, 42), M.Basalt, rgb(255, 100, 30) },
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
		peca(V3(s, 8, s), CFrame.new(1200, 26 + i * 8, -190) * CFrame.Angles(0, 0.4, 0), rgb(214, 174, 112), M.Sandstone)
	end
	peca(V3(9, 9, 9), CFrame.new(1200, 104, -190) * CFrame.Angles(0.6, 0.8, 0.6), rgb(60, 220, 255), M.Neon)
	-- oásis
	for i = 1, 9 do
		local a = i * 0.72
		local p = Mapa.chao(566 + math.cos(a) * 62, 148 + math.sin(a) * 62)
		peca(V3(1.6, 17, 1.6), CFrame.new(p + V3(0, 7, 0)) * CFrame.Angles(0, a, 0.14), rgb(130, 96, 62), M.Wood)
		for j = 1, 5 do
			peca(V3(9, 0.4, 2.2), CFrame.new(p + V3(-2, 15.6, 0)) * CFrame.Angles(0, j * 1.26, 0) * CFrame.Angles(0, 0, -0.35) * CFrame.new(4, 0, 0), rgb(74, 150, 70), M.Grass, solto({ CastShadow = false }))
		end
	end
end

---------------------------------------------------------------- marcos do mundo
local function colunaTorta(p: Vector3, h: number, cor: Color3, mat: Enum.Material)
	peca(V3(5, h, 5), CFrame.new(p + V3(0, h * 0.42, 0)) * CFrame.Angles(math.rad(rng:NextNumber(-7, 7)), rng:NextNumber(0, 3), math.rad(rng:NextNumber(-7, 7))), cor, mat)
end

-- copa oval: esfera achatada, sem quinas
local function copaOval(tam: Vector3, cf: CFrame, cor: Color3)
	local p = peca(tam, cf, cor, M.LeafyGrass, solto())
	local me = Instance.new("SpecialMesh")
	me.MeshType = Enum.MeshType.Sphere
	me.Parent = p
end
local function arvoreMae()
	local p = Mapa.chao(76, -756)
	local casca, copa = rgb(92, 66, 48), rgb(58, 118, 72)
	peca(V3(22, 120, 22), CFrame.new(p + V3(0, 52, 0)) * CFrame.Angles(0, 0.4, 0), casca, M.Wood)
	peca(V3(18, 122, 18), CFrame.new(p + V3(0, 53, 0)) * CFrame.Angles(0, 1.18, 0), casca:Lerp(Color3.new(), 0.12), M.Wood)
	for i = 0, 7 do -- raízes e galhos
		local a = i / 8 * math.pi * 2
		local cf = CFrame.new(p) * CFrame.Angles(0, a, 0)
		peca(V3(6, 6, 30), cf * CFrame.new(0, 3, -20) * CFrame.Angles(math.rad(-16), 0, 0), casca, M.Wood)
		peca(V3(5, 5, 44), cf * CFrame.new(0, 92 + i % 3 * 8, -26) * CFrame.Angles(math.rad(24), 0, 0), casca, M.Wood)
		copaOval(V3(58, 36, 58), cf * CFrame.new(0, 110 + i % 3 * 8, -40), copa:Lerp(rgb(150, 220, 140), i % 3 * 0.12))
		copaOval(V3(34, 22, 34), cf * CFrame.Angles(0, 0.4, 0) * CFrame.new(0, 98 + i % 2 * 14, -60), copa:Lerp(rgb(190, 235, 150), 0.1 + i % 2 * 0.12))
	end
	copaOval(V3(96, 54, 96), CFrame.new(p + V3(0, 134, 0)), copa:Lerp(rgb(150, 220, 140), 0.18))
	for i = 1, 14 do -- lanternas penduradas
		local a = i * 2.4
		local q = p + V3(math.cos(a) * (18 + i * 2), 74 - i % 5 * 9, math.sin(a) * (18 + i * 2))
		local l = peca(V3(1.6, 2.2, 1.6), CFrame.new(q), rgb(190, 255, 170), M.Neon, solto())
		peca(V3(0.15, 26, 0.15), CFrame.new(q + V3(0, 14, 0)), rgb(60, 50, 44), M.Fabric, solto({ CastShadow = false }))
		if i % 3 == 0 then luz(l, rgb(170, 255, 160), 30, 1.4) end
	end
end

local function colosso() -- estátua de um rei, enterrada até o peito
	local p = Mapa.chao(860, -330)
	local cor = rgb(206, 166, 110)
	local cf = CFrame.new(p) * CFrame.Angles(math.rad(-9), 2.3, math.rad(7))
	peca(V3(58, 40, 34), cf * CFrame.new(0, 8, 0), cor, M.Sandstone)
	peca(V3(30, 34, 28), cf * CFrame.new(0, 46, 0), cor, M.Sandstone)
	peca(V3(40, 20, 34), cf * CFrame.new(0, 62, 3), rgb(190, 140, 70), M.Sandstone)
	for s = -1, 1, 2 do
		peca(V3(9, 36, 24), cf * CFrame.new(s * 19, 42, 4) * CFrame.Angles(0, 0, math.rad(s * 9)), rgb(190, 140, 70), M.Sandstone)
		peca(V3(5, 2.5, 1), cf * CFrame.new(s * 7, 50, -14.3), rgb(60, 220, 255), M.Neon)
	end
	peca(V3(5, 12, 5), cf * CFrame.new(0, 43, -15), cor, M.Sandstone)
	peca(V3(14, 60, 14), CFrame.new(p + V3(52, 20, 30)) * CFrame.Angles(0.5, 0.3, 0.35), cor, M.Sandstone) -- mão erguida
	for i = 0, 3 do peca(V3(4.5, 20, 5), CFrame.new(p + V3(52, 20, 30)) * CFrame.Angles(0.5, 0.3, 0.35) * CFrame.new(-6 + i * 4, 37 - math.abs(i - 1.5) * 2, 0), cor, M.Sandstone) end
	for i = 1, 9 do colunaTorta(Mapa.chao(860 + math.cos(i * 0.7) * 76, -330 + math.sin(i * 0.7) * 76), 14 + i % 4 * 9, rgb(196, 150, 96), M.Sandstone) end
	-- arcos de pedra sobre a estrada do anel
	for _, q in { { 430, 330 }, { 640, 520 } } do
		local b = Mapa.chao(q[1], q[2])
		for i = 0, 8 do
			local a = i / 8 * math.pi
			peca(V3(11, 17, 15), CFrame.new(b + V3(math.cos(a) * 34, math.sin(a) * 44 - 2, 0)) * CFrame.Angles(0, 0, a), rgb(190, 130, 80), M.Sandstone)
		end
	end
end

local function espinha() -- ossada de um dragão ancestral atravessando o passo
	local osso = rgb(226, 226, 214)
	for i = 0, 11 do
		local x = -560 - i * 17
		local h = 44 - math.abs(i - 5) * 3.4
		local b = Mapa.chao(x, 40)
		for s = -1, 1, 2 do
			peca(V3(4, h, 5), CFrame.new(b + V3(0, h * 0.36, s * h * 0.46)) * CFrame.Angles(math.rad(-s * 16), 0, 0), osso, M.Limestone)
			peca(V3(3.4, h * 0.62, 4.2), CFrame.new(b + V3(0, h * 0.94, s * h * 0.27)) * CFrame.Angles(math.rad(-s * 58), 0, 0), osso, M.Limestone)
		end
		peca(V3(12, 9, 9), CFrame.new(b + V3(0, h * 1.1, 0)) * CFrame.Angles(0, 0, 0.1), osso, M.Limestone)
		peca(V3(3, 13, 3), CFrame.new(b + V3(0, h * 1.1 + 9, 0)) * CFrame.Angles(0, 0, 0.4), osso, M.Limestone)
	end
	local c = Mapa.chao(-530, 40)
	peca(V3(40, 20, 26), CFrame.new(c + V3(6, 9, 0)) * CFrame.Angles(0, 0, -0.14), osso, M.Limestone)
	peca(V3(34, 8, 18), CFrame.new(c + V3(24, 2, 0)), osso, M.Limestone)
	for s = -1, 1, 2 do
		peca(V3(7, 7, 2), CFrame.new(c + V3(4, 13, s * 13)), rgb(110, 210, 255), M.Neon)
		peca(V3(34, 5, 5), CFrame.new(c + V3(-22, 24, s * 11)) * CFrame.Angles(0, s * 0.3, 0.5), rgb(120, 116, 110), M.Slate)
	end
end

local function fortaleza() -- torres negras guardando a entrada do vulcão
	for _, q in { { -46, 740, 64 }, { 118, 748, 78 }, { -84, 1010, 90 }, { 96, 1012, 70 } } do
		local p, h = Mapa.chao(q[1], q[2]), q[3]
		peca(V3(18, h, 18), CFrame.new(p + V3(0, h * 0.42, 0)), rgb(44, 36, 42), M.Basalt)
		peca(V3(24, 7, 24), CFrame.new(p + V3(0, h * 0.92, 0)), rgb(34, 28, 34), M.Basalt)
		for i = 0, 3 do
			local a = i * math.pi / 2 + math.pi / 4
			peca(V3(4, 22, 4), CFrame.new(p + V3(math.cos(a) * 14, h * 0.92 + 10, math.sin(a) * 14)) * CFrame.Angles(math.sin(a) * 0.22, 0, -math.cos(a) * 0.22), rgb(30, 24, 30), M.Basalt)
			peca(V3(3, 12, 0.6), CFrame.new(p + V3(0, h * 0.55, 0)) * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, -9.2), rgb(255, 96, 36), M.Neon, solto())
		end
		local b = peca(V3(6, 6, 6), CFrame.new(p + V3(0, h * 0.92 + 9, 0)) * CFrame.Angles(0.6, 0.5, 0.6), rgb(255, 110, 40), M.Neon, solto())
		luz(b, rgb(255, 100, 40), 60, 3)
		fogo(b, rgb(255, 80, 30), 7)
	end
end

local function castelo()
	local C = Mapa.CASTELO
	local base = CFrame.lookAt(Mapa.chao(C.x, C.z), Mapa.chao(-690, -700) * V3(1, 0, 1) + V3(0, Mapa.altura(C.x, C.z), 0))
	local pedraC, telha, sangue = rgb(66, 58, 68), rgb(74, 20, 32), rgb(255, 40, 70)
	local function torre(cf: CFrame, l: number, h: number)
		peca(V3(l, h, l), cf * CFrame.new(0, h / 2 - 4, 0), pedraC, M.Brick)
		peca(V3(l + 5, 5, l + 5), cf * CFrame.new(0, h - 4, 0), pedraC:Lerp(Color3.new(), 0.25), M.Slate)
		for i = 0, 4 do -- telhado pontudo em camadas
			local s = (l + 3) * (1 - i * 0.2)
			peca(V3(s, 9, s), cf * CFrame.new(0, h + 2 + i * 8, 0) * CFrame.Angles(0, i * 0.12, 0), telha, M.RoofShingles)
		end
		peca(V3(1, 14, 1), cf * CFrame.new(0, h + 46, 0), rgb(200, 170, 90), M.Metal, solto())
		for i = 0, 3 do
			for k = 0, 1 do peca(V3(3, 9, 0.6), cf * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, h * (0.42 + k * 0.34), -l / 2 - 0.2), sangue, M.Neon, solto()) end
		end
	end
	-- corpo principal atrás da arena do Conde
	local fundo = base * CFrame.new(0, 0, 104)
	peca(V3(116, 62, 46), fundo * CFrame.new(0, 26, 0), pedraC, M.Brick)
	peca(V3(122, 6, 52), fundo * CFrame.new(0, 58, 0), pedraC:Lerp(Color3.new(), 0.3), M.Slate)
	for i = -4, 4 do
		if i ~= 0 then peca(V3(5, 22, 0.8), fundo * CFrame.new(i * 12, 30, -23.3), sangue, M.Neon, solto()) end
		peca(V3(5, 7, 5), fundo * CFrame.new(i * 13, 64, -23), pedraC, M.Brick)
	end
	local ros = peca(V3(1, 20, 20), fundo * CFrame.new(0, 42, -23.5) * CFrame.Angles(0, math.pi / 2, 0), sangue, M.Neon, solto({ Shape = Enum.PartType.Cylinder }))
	luz(ros, sangue, 60, 4)
	peca(V3(16, 24, 1.6), fundo * CFrame.new(0, 8, -23.6), rgb(40, 24, 24), M.WoodPlanks)
	torre(fundo * CFrame.new(-64, 0, 0), 26, 104)
	torre(fundo * CFrame.new(64, 0, 0), 26, 96)
	torre(fundo * CFrame.new(0, 0, 26), 32, 136)
	-- muralha aberta em volta da arena
	for i = 0, 13 do
		local a = math.rad(28 + i * (304 / 13))
		local cf = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -88)
		if i % 4 == 0 and i > 0 and i < 13 then torre(cf, 13, 44) else
			peca(V3(37, 30, 7), cf * CFrame.new(0, 9, 0), pedraC, M.Brick)
			for k = -2, 2 do peca(V3(4, 5, 7), cf * CFrame.new(k * 8, 26, 0), pedraC, M.Brick) end
		end
	end
	for s = -1, 1, 2 do
		torre(base * CFrame.new(s * 22, 0, -88), 13, 52)
		for i = 0, 3 do -- alameda de estátuas e chamas
			local cf = base * CFrame.new(s * 17, 0, -112 - i * 26)
			local q = Mapa.chao(cf.Position.X, cf.Position.Z)
			peca(V3(5, 6, 5), CFrame.new(q + V3(0, 2, 0)) * base.Rotation, pedraC, M.Marble)
			peca(V3(3.4, 9, 2.4), CFrame.new(q + V3(0, 9, 0)) * base.Rotation, rgb(110, 104, 116), M.Marble)
			for k = -1, 1, 2 do peca(V3(6, 8, 0.8), CFrame.new(q + V3(0, 11, 0)) * base.Rotation * CFrame.new(k * 4, 0, 1) * CFrame.Angles(0, k * 0.5, k * 0.4), rgb(110, 104, 116), M.Marble) end
			local b = peca(V3(1.4, 1.4, 1.4), CFrame.new(q + V3(0, 14.6, 0)), sangue, M.Neon, solto())
			luz(b, sangue, 26, 2)
		end
	end
end

-- pedras de viagem e baús. aoPedra(jogador, id), aoBau(jogador, indice)
function Mundo.pontos(aoPedra: (Player, string) -> (), aoBau: (Player, number) -> ())
	for _, d in Config.Pedras do
		local p = Mapa.chao(d.x, d.z)
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			peca(V3(3, 1.2, 4), CFrame.new(p + V3(math.cos(a) * 5.4, 0.3, math.sin(a) * 5.4)) * CFrame.Angles(0, -a, 0), rgb(96, 92, 104), M.Slate)
		end
		peca(V3(3.6, 13, 2.2), CFrame.new(p + V3(0, 5.6, 0)) * CFrame.Angles(0, 0.6, 0.05), rgb(80, 76, 92), M.Slate)
		local n = peca(V3(1.3, 7, 2.5), CFrame.new(p + V3(0, 6.6, 0)) * CFrame.Angles(0, 0.6, 0.05), rgb(150, 220, 255), M.Neon, solto())
		luz(n, rgb(150, 220, 255), 26, 2)
		local g = Mundo.gatilho(n, "Viajar", d.nome, 0)
		g.Triggered:Connect(function(j) aoPedra(j, d.id) end)
	end
	for i, d in Config.Baus do
		local p = Mapa.chao(d.x, d.z)
		local cf = CFrame.new(p) * CFrame.Angles(0, i * 1.3, 0)
		peca(V3(5, 2.6, 3.2), cf * CFrame.new(0, 1.2, 0), rgb(104, 66, 42), M.WoodPlanks)
		peca(V3(5.2, 1.4, 3.4), cf * CFrame.new(0, 3, 0), rgb(84, 50, 34), M.WoodPlanks)
		for s = -1, 1, 2 do peca(V3(0.6, 4.1, 3.6), cf * CFrame.new(s * 1.7, 1.8, 0), rgb(214, 172, 80), M.Metal, solto()) end
		local l = peca(V3(1, 1.2, 0.5), cf * CFrame.new(0, 2.3, -1.8), rgb(255, 214, 110), M.Neon, solto())
		luz(l, rgb(255, 205, 100), 16, 2)
		Mundo.gatilho(l, "Abrir", "Tesouro escondido", 0.7).Triggered:Connect(function(j) aoBau(j, i) end)
		for k = 1, 3 do colunaTorta(p + V3(math.cos(k * 2.1) * 9, 0, math.sin(k * 2.1) * 9), 7 + k * 3, rgb(120, 114, 118), M.Slate) end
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
Mundo.gatilho = gatilho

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
	arvoreMae()
	colosso()
	espinha()
	fortaleza()
	castelo()
	-- parede invisível no mar
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		peca(V3(280, 420, 6), CFrame.lookAt(V3(math.cos(a) * 1525, 60, math.sin(a) * 1525), V3(0, 60, 0)), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CanQuery = false })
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
