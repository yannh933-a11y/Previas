--!strict
-- Luz, névoa, clima por região, orbes da praça e brilho dos itens de coleta.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Mapa = require(RS.Shared.Mapa)
local Efeitos = require(script.Parent.Efeitos)
local Ambiente = {}
Ambiente.regiao = ""
Ambiente.aoMudar = nil :: ((string) -> ())?

local function novo(classe: string, props: { [string]: any }): any
	local o = Instance.new(classe) :: any
	for k, v in props do o[k] = v end
	o.Parent = Lighting
	return o
end

local CLIMA = {
	vila = { tex = "brilho", cor = Color3.fromRGB(255, 240, 190), taxa = 5, tam = 0.22, grav = Vector3.new(0.6, 0.4, 0), vida = 6 },
	floresta = { tex = "brilho", cor = Color3.fromRGB(170, 255, 160), taxa = 16, tam = 0.3, grav = Vector3.new(0.8, -0.5, 0.5), vida = 6 },
	deserto = { tex = "fumaca", cor = Color3.fromRGB(235, 200, 140), taxa = 12, tam = 5, grav = Vector3.new(16, 0, 4), vida = 4 },
	gelo = { tex = "brilho", cor = Color3.fromRGB(255, 255, 255), taxa = 70, tam = 0.38, grav = Vector3.new(3, -8, 1), vida = 5 },
	castelo = { tex = "fumaca", cor = Color3.fromRGB(120, 30, 50), taxa = 9, tam = 7, grav = Vector3.new(3, 0.4, 1), vida = 6 },
	vulcao = { tex = "fogo", cor = Color3.fromRGB(255, 130, 50), taxa = 26, tam = 0.42, grav = Vector3.new(1.5, 3.5, 0), vida = 5 },
} :: { [string]: any }

function Ambiente.iniciar()
	Lighting.Brightness = 2.4
	Lighting.EnvironmentDiffuseScale = 0.7
	Lighting.EnvironmentSpecularScale = 0.8
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.25
	Lighting.OutdoorAmbient = Color3.fromRGB(96, 88, 112)
	Lighting.Ambient = Color3.fromRGB(44, 36, 54)
	local at = novo("Atmosphere", { Density = 0.3, Offset = 0.15, Haze = 1.4, Glare = 0.25, Color = Color3.fromRGB(200, 220, 255), Decay = Color3.fromRGB(110, 120, 150) })
	novo("BloomEffect", { Intensity = 0.55, Size = 26, Threshold = 1.15 })
	novo("DepthOfFieldEffect", { FarIntensity = 0.14, NearIntensity = 0, FocusDistance = 60, InFocusRadius = 90 })
	local nuvens = Instance.new("Clouds")
	nuvens.Cover, nuvens.Density, nuvens.Color = 0.58, 0.62, Color3.fromRGB(236, 224, 236)
	nuvens.Parent = workspace.Terrain
	novo("SunRaysEffect", { Intensity = 0.09, Spread = 0.75 })
	local cc = novo("ColorCorrectionEffect", { Saturation = 0.14, Contrast = 0.09, Brightness = 0.01 })

	local nuvem = Instance.new("Part")
	nuvem.Anchored, nuvem.CanCollide, nuvem.CanQuery, nuvem.CanTouch, nuvem.Transparency = true, false, false, false, 1
	nuvem.Size = Vector3.new(90, 34, 90)
	nuvem.Parent = Efeitos.pasta
	local clima: ParticleEmitter? = nil

	-- orbes com as cores das raças girando no monumento
	local orbes = {}
	local centro = Mapa.chao(0, 0, 15)
	for i, r in Config.Racas do
		local p = Efeitos.peca(Vector3.new(1.7, 1.7, 1.7), CFrame.new(centro), r.cor, 0, 1e9, Enum.PartType.Ball)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(0, 0.5, 0), Vector3.new(0, -0.5, 0)
		a0.Parent, a1.Parent = p, p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Color = ColorSequence.new(r.cor)
		t.Transparency = NumberSequence.new(0.35, 1)
		t.LightEmission = 1
		t.Lifetime = 0.7
		t.Parent = p
		orbes[i] = p
	end

	local coletas = workspace:WaitForChild("Coletas")
	local nucleo = workspace:WaitForChild("Cenario"):WaitForChild("NucleoRoleta", 20)
	local acumulado = 1
	RunService.RenderStepped:Connect(function(dt)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local p = cam.CFrame.Position
		local t = os.clock()
		nuvem.CFrame = CFrame.new(p + cam.CFrame.LookVector * 18 + Vector3.new(0, 6, 0))
		if (p - centro).Magnitude < 260 then
			for i, o in orbes do
				local a = t * 0.8 + i / #orbes * math.pi * 2
				o.CFrame = CFrame.new(centro) * CFrame.Angles(math.rad(18), 0, math.rad(12)) * CFrame.new(math.cos(a) * 7.5, math.sin(t * 1.5 + i) * 0.4, math.sin(a) * 7.5)
			end
			if nucleo and nucleo:IsA("BasePart") then
				local s = 4.5 + math.sin(t * 2) * 0.35
				nucleo.Size = Vector3.new(s, s, s)
			end
		end
		acumulado += dt
		if acumulado < 0.5 then return end
		acumulado = 0
		for _, c in coletas:GetChildren() do
			if c:IsA("BasePart") and not c:GetAttribute("Vazio") and (c.Position - p).Magnitude < 110 then
				Efeitos.jato(c.Position, { cor = c.Color, n = 3, tam = 0.5, vel = 4, vida = 1, grav = 4 })
				Efeitos.anima(c, 0.5, { Orientation = c.Orientation + Vector3.new(0, 45, 0) }, Enum.EasingStyle.Linear)
			end
		end
		if p.Y > 1500 then return end -- câmera na roleta
		local reg = Mapa.regiao(p.X, p.Z)
		if reg ~= Ambiente.regiao then
			Ambiente.regiao = reg
			local r = Config.Regioes[reg]
			Efeitos.anima(at, 3, { Color = r.ceu, Decay = r.nevoa, Density = r.densidade })
			Efeitos.anima(cc, 3, { TintColor = r.tinta })
			Efeitos.anima(nuvens, 5, { Cover = if reg == "castelo" or reg == "vulcao" then 0.86 else 0.58, Color = r.ceu:Lerp(Color3.new(1, 1, 1), 0.55) })
			if clima then
				local velho = clima
				velho.Enabled = false
				task.delay(6, function() velho:Destroy() end)
			end
			local d = CLIMA[reg]
			local e = Instance.new("ParticleEmitter")
			e.Texture = Efeitos.TEX[d.tex]
			e.Color = ColorSequence.new(d.cor :: Color3)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, d.tam), NumberSequenceKeypoint.new(1, d.tam * 0.6) })
			e.Transparency = if d.tex == "fumaca" then NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.86), NumberSequenceKeypoint.new(1, 1) }) else NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.2), NumberSequenceKeypoint.new(1, 1) })
			e.LightEmission = if d.tex == "fumaca" then 0.2 else 0.8
			e.Lifetime = NumberRange.new(d.vida * 0.6, d.vida)
			e.Rate = d.taxa
			e.Speed = NumberRange.new(0.3, 1.5)
			e.SpreadAngle = Vector2.new(180, 180)
			e.Acceleration = d.grav
			e.Drag = 0.6
			e.RotSpeed = NumberRange.new(-60, 60)
			e.Parent = nuvem
			clima = e
			if Ambiente.aoMudar then Ambiente.aoMudar(reg) end
		end
	end)
end

return Ambiente
