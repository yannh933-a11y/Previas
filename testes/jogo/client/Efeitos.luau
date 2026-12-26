--!strict
-- Partículas, cortes de luz, ondas de choque, avisos no chão, números de dano e tremor de câmera.
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local RS = game:GetService("ReplicatedStorage")
local Mapa = require(RS.Shared.Mapa)
local Efeitos = {}

local V3 = Vector3.new
local pasta = Instance.new("Folder")
pasta.Name = "Efeitos"
pasta.Parent = workspace
Efeitos.pasta = pasta
local rng = Random.new()
local BRANCO = Color3.new(1, 1, 1)

local TEX = {
	brilho = "rbxasset://textures/particles/sparkles_main.dds",
	fumaca = "rbxasset://textures/particles/smoke_main.dds",
	fogo = "rbxasset://textures/particles/fire_main.dds",
}
Efeitos.TEX = TEX

-- sons que já vêm dentro do Roblox, sem upload
local SONS = {
	corte = { "rbxasset://sounds/swordslash.wav", 0.35 }, golpe = { "rbxasset://sounds/swordlunge.wav", 0.35 },
	saca = { "rbxasset://sounds/unsheath.wav", 0.4 }, tique = { "rbxasset://sounds/clickfast.wav", 0.5 },
	aviso = { "rbxasset://sounds/electronicpingshort.wav", 0.4 }, grave = { "rbxasset://sounds/bass.wav", 0.5 },
	vitoria = { "rbxasset://sounds/victory.wav", 0.45 }, estalo = { "rbxasset://sounds/snap.mp3", 0.5 },
	explode = { "rbxasset://sounds/collide.wav", 0.6 }, gosma = { "rbxasset://sounds/splat.wav", 0.4 },
} :: { [string]: { any } }
local tocados: { [string]: number } = {}
function Efeitos.som(nome: string, tom: number?, onde: Vector3?)
	local d = SONS[nome]
	local agora = os.clock()
	if not d or agora - (tocados[nome] or 0) < 0.04 then return end
	tocados[nome] = agora
	local s = Instance.new("Sound")
	s.SoundId = d[1]
	s.Volume = d[2]
	s.PlaybackSpeed = (tom or 1) * rng:NextNumber(0.94, 1.06)
	if onde then
		local a = Instance.new("Attachment")
		a.Parent = workspace.Terrain
		a.WorldPosition = onde
		s.RollOffMaxDistance = 160
		s.Parent = a
		Debris:AddItem(a, 4)
	else
		s.Parent = SoundService
		Debris:AddItem(s, 4)
	end
	s:Play()
end

local function anima(o: Instance, t: number, props: { [string]: any }, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
Efeitos.anima = anima

local function peca(tam: Vector3, cf: CFrame, cor: Color3, transp: number, vida: number, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Size = tam
	p.Color = cor
	p.Transparency = transp
	if forma then p.Shape = forma end
	p.CFrame = cf
	p.Parent = pasta
	if vida < 1000 then Debris:AddItem(p, vida) end
	return p
end
Efeitos.peca = peca

export type Jato = { cor: Color3, cor2: Color3?, n: number, tam: number, vel: number, vida: number, tex: string?, grav: number?, abre: number?, brilho: number? }
function Efeitos.jato(pos: Vector3, d: Jato, dir: Vector3?)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = pos
	if dir and dir.Magnitude > 0.01 then a.WorldCFrame = CFrame.lookAt(pos, pos + dir) end
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Texture = TEX[d.tex or "brilho"]
	e.Color = ColorSequence.new(d.cor, d.cor2 or d.cor)
	e.LightEmission = d.brilho or 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, d.tam), NumberSequenceKeypoint.new(0.3, d.tam * 0.8), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 1) })
	e.Speed = NumberRange.new(d.vel * 0.4, d.vel)
	e.Lifetime = NumberRange.new(d.vida * 0.5, d.vida)
	e.SpreadAngle = Vector2.new(d.abre or 180, d.abre or 180)
	e.Acceleration = V3(0, d.grav or -18, 0)
	e.Drag = 3
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-180, 180)
	e.EmissionDirection = Enum.NormalId.Front
	e.Parent = a
	e:Emit(d.n)
	Debris:AddItem(a, d.vida + 0.3)
end

---------------------------------------------------------------- câmera
local tremor = 0
function Efeitos.tremer(forca: number, onde: Vector3?)
	local cam = workspace.CurrentCamera
	if onde and cam then forca *= math.clamp(1 - (cam.CFrame.Position - onde).Magnitude / 130, 0, 1) end
	tremor = math.min(1.6, math.max(tremor, forca))
end
RunService:BindToRenderStep("TremorCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if tremor < 0.01 then return end
	local cam = workspace.CurrentCamera
	local t = os.clock() * 28
	local f = tremor * tremor
	if cam and cam.CameraType == Enum.CameraType.Custom then
		cam.CFrame *= CFrame.new(math.noise(t, 1) * f, math.noise(t, 7) * f, 0) * CFrame.Angles(math.noise(t, 3) * f * 0.03, math.noise(t, 5) * f * 0.03, math.noise(t, 9) * f * 0.05)
	end
	tremor = math.max(0, tremor - dt * 2.6)
end)

---------------------------------------------------------------- golpes
-- lua crescente de luz que varre junto com a espada
function Efeitos.corte(cf: CFrame, cor: Color3, raio: number, giro: number, sentido: number)
	local p = peca(V3(0.1, 0.1, 0.1), cf * CFrame.Angles(0, 0, math.rad(giro)), cor, 1, 0.4)
	local function feixe(r: number, larg: number, c: Color3): Beam
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		-- a curva sai para a frente (-Z) nas duas pontas
		a0.CFrame = CFrame.fromMatrix(V3(-r, 0, 0), V3(0, 0, -1), V3(0, 1, 0))
		a1.CFrame = CFrame.fromMatrix(V3(r, 0, 0), V3(0, 0, 1), V3(0, 1, 0))
		a0.Parent = p
		a1.Parent = p
		local b = Instance.new("Beam")
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.CurveSize0 = r * 1.33
		b.CurveSize1 = r * 1.33
		b.Width0 = if sentido > 0 then 0 else larg
		b.Width1 = if sentido > 0 then larg else 0
		b.Segments = 18
		b.Color = ColorSequence.new(c)
		b.LightEmission = 1
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Transparency = NumberSequence.new(0)
		b.Parent = p
		return b
	end
	local fora = feixe(raio, raio * 0.5, cor)
	local dentro = feixe(raio * 0.94, raio * 0.2, cor:Lerp(BRANCO, 0.75))
	local t0 = os.clock()
	local liga: RBXScriptConnection
	liga = RunService.Heartbeat:Connect(function()
		local q = (os.clock() - t0) / 0.22
		if q >= 1 or not p.Parent then
			liga:Disconnect()
			p:Destroy()
			return
		end
		-- a luz corre de uma ponta à outra e some
		local cabeca = math.clamp(q * 1.9, 0.02, 0.98)
		local cauda = math.clamp(q * 1.9 - 0.9, 0.01, 0.97)
		local k = { NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(cauda, 1), NumberSequenceKeypoint.new(math.max(cauda + 0.005, cabeca), q * q * 0.9), NumberSequenceKeypoint.new(1, 1) }
		local s = NumberSequence.new(k)
		if sentido < 0 then
			s = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1 - math.max(cauda + 0.005, cabeca), q * q * 0.9), NumberSequenceKeypoint.new(1 - cauda, 1), NumberSequenceKeypoint.new(1, 1) })
		end
		fora.Transparency = s
		dentro.Transparency = s
	end)
end

function Efeitos.onda(pos: Vector3, raio: number, cor: Color3, t: number)
	-- anel de estilhaços de luz subindo e abrindo
	local n = math.clamp(math.floor(raio * 1.1), 12, 30)
	for i = 1, n do
		local a = i / n * math.pi * 2
		local d = V3(math.cos(a), 0, math.sin(a))
		local p = peca(V3(raio * 0.24, 0.5, 0.7), CFrame.lookAt(pos + d + V3(0, 0.4, 0), pos + d * 2 + V3(0, 0.4, 0)), cor, 0.05, t + 0.1)
		local fim = pos + d * raio
		anima(p, t, { CFrame = CFrame.lookAt(fim, fim + d) * CFrame.Angles(0.5, 0, 0), Size = V3(raio * 0.2, 0.05, 0.05), Transparency = 1 }, Enum.EasingStyle.Quart)
	end
	local disco = peca(V3(0.25, 2, 2), CFrame.new(pos + V3(0, 0.25, 0)) * CFrame.Angles(0, 0, math.pi / 2), cor, 0.35, t + 0.1, Enum.PartType.Cylinder)
	anima(disco, t * 0.8, { Size = V3(0.05, raio * 2, raio * 2), Transparency = 1 }, Enum.EasingStyle.Quart)
end

function Efeitos.clarao(pos: Vector3, tam: number, cor: Color3, t: number)
	local p = peca(V3(1, 1, 1) * tam * 0.25, CFrame.new(pos), cor:Lerp(BRANCO, 0.5), 0.1, t + 0.1, Enum.PartType.Ball)
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Range = math.min(50, tam * 3)
	l.Brightness = 5
	l.Parent = p
	anima(p, t, { Size = V3(1, 1, 1) * tam, Transparency = 1 }, Enum.EasingStyle.Quart)
	anima(l, t, { Brightness = 0 })
end

function Efeitos.pilar(pos: Vector3, raio: number, alt: number, cor: Color3, t: number)
	for i = 1, 2 do
		local r = raio * (if i == 1 then 1 else 0.5)
		local p = peca(V3(alt, r * 0.2, r * 0.2), CFrame.new(pos + V3(0, alt / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), if i == 1 then cor else BRANCO, if i == 1 then 0.45 else 0.15, t + 0.2, Enum.PartType.Cylinder)
		anima(p, t * 0.25, { Size = V3(alt, r * 2, r * 2) }, Enum.EasingStyle.Back)
		task.delay(t * 0.45, function()
			anima(p, t * 0.55, { Size = V3(alt, 0.05, 0.05), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end)
	end
end

function Efeitos.pedras(pos: Vector3, raio: number, cor: Color3, n: number)
	for i = 1, n do
		local a = i / n * math.pi * 2 + rng:NextNumber(0, 0.4)
		local d = V3(math.cos(a), 0, math.sin(a))
		local s = rng:NextNumber(0.8, 2.2)
		local p = peca(V3(s, s, s), CFrame.new(pos + d * raio * 0.35), cor, 0, 1.4)
		p.Material = Enum.Material.Slate
		p.Anchored = false
		p.AssemblyLinearVelocity = d * raio * rng:NextNumber(1, 2.2) + V3(0, rng:NextNumber(28, 55), 0)
		p.AssemblyAngularVelocity = V3(rng:NextNumber(-20, 20), rng:NextNumber(-20, 20), rng:NextNumber(-20, 20))
		anima(p, 1.3, { Size = V3(0.1, 0.1, 0.1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
end

function Efeitos.acerto(pos: Vector3, cor: Color3, forte: boolean)
	Efeitos.jato(pos, { cor = BRANCO, cor2 = cor, n = if forte then 22 else 10, tam = if forte then 1.1 else 0.7, vel = if forte then 42 else 28, vida = 0.35 })
	for i = 1, if forte then 5 else 3 do
		local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-0.4, 1), rng:NextNumber(-1, 1)).Unit
		local p = peca(V3(0.18, 0.18, 1.6), CFrame.lookAt(pos, pos + d), cor:Lerp(BRANCO, 0.6), 0, 0.3)
		anima(p, 0.2, { CFrame = CFrame.lookAt(pos + d * 5, pos + d * 6), Size = V3(0.03, 0.03, 3.4), Transparency = 1 })
	end
	if forte then Efeitos.clarao(pos, 6, cor, 0.25) end
end

---------------------------------------------------------------- avisos de ataque
function Efeitos.aviso(pos: Vector3, raio: number, t: number, cor: Color3)
	local perigo = Color3.fromRGB(255, 45, 40)
	local base = CFrame.new(pos + V3(0, 0.35, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	local fundo = peca(V3(0.2, raio * 2, raio * 2), base, perigo, 0.78, t + 0.4, Enum.PartType.Cylinder)
	local enche = peca(V3(0.3, 0.5, 0.5), base, perigo, 0.5, t + 0.4, Enum.PartType.Cylinder)
	anima(enche, t, { Size = V3(0.3, raio * 2, raio * 2) }, Enum.EasingStyle.Linear)
	local leve = raio <= 12 -- vários círculos pequenos ao mesmo tempo: poupa o celular
	local n = if leve then 8 else 16
	for i = 1, n do
		local a = i / n * math.pi * 2
		local q = pos + V3(math.cos(a) * raio, 0.5, math.sin(a) * raio)
		peca(V3(raio * 0.3, 0.3, 0.35), CFrame.lookAt(q, V3(pos.X, q.Y, pos.Z)), perigo, 0.1, t)
	end
	task.delay(t, function()
		fundo.Transparency = 1
		enche.Transparency = 1
		Efeitos.onda(pos, raio * 1.15, cor, 0.5)
		if not leve then Efeitos.clarao(pos + V3(0, 2, 0), raio * 1.3, cor, 0.35) end
		Efeitos.jato(pos + V3(0, 1, 0), { cor = cor, cor2 = Color3.fromRGB(60, 40, 40), n = if leve then 10 else 26, tam = raio * 0.28, vel = raio * 3, vida = 0.8, tex = "fogo" })
		if not leve then Efeitos.pedras(pos, raio, Color3.fromRGB(80, 70, 66), 7) end
		Efeitos.tremer(0.95, pos)
		Efeitos.som("explode", 0.8, pos)
	end)
end

function Efeitos.meteoro(pos: Vector3, raio: number, t: number, cor: Color3)
	local de = pos + V3(26, 70, 18)
	local p = peca(V3(1, 1, 1) * raio * 0.32, CFrame.new(de), cor:Lerp(BRANCO, 0.4), 0, t + 0.1, Enum.PartType.Ball)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V3(0, raio * 0.2, 0), V3(0, -raio * 0.2, 0)
	a0.Parent, a1.Parent = p, p
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Color = ColorSequence.new(BRANCO, cor)
	tr.LightEmission = 1
	tr.Lifetime = 0.35
	tr.Transparency = NumberSequence.new(0, 1)
	tr.WidthScale = NumberSequence.new(1, 0)
	tr.FaceCamera = true
	tr.Parent = p
	anima(p, t, { CFrame = CFrame.new(pos) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end

function Efeitos.linha(de: Vector3, dir: Vector3, comp: number, larg: number, t: number)
	local perigo = Color3.fromRGB(255, 45, 40)
	local n = 8
	for i = 1, n do
		local d = (i - 0.5) / n * comp
		local q = Mapa.chao(de.X + dir.X * d, de.Z + dir.Z * d, 0.4)
		local p = peca(V3(larg, 0.2, comp / n * 0.86), CFrame.lookAt(q, q + dir), perigo, 1, t + 0.35)
		task.delay(i / n * t * 0.5, function() anima(p, 0.12, { Transparency = 0.5 }) end)
		task.delay(t, function() anima(p, 0.3, { Transparency = 1 }) end)
	end
end

---------------------------------------------------------------- números
function Efeitos.numero(pos: Vector3, texto: string, cor: Color3, grande: boolean)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = pos + V3(rng:NextNumber(-1.6, 1.6), rng:NextNumber(0, 1.2), rng:NextNumber(-1.6, 1.6))
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(150, 46)
	g.AlwaysOnTop = true
	g.MaxDistance = 150
	g.Adornee = a
	g.Parent = a
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextSize = if grande then 34 else 23
	l.TextColor3 = cor
	l.TextStrokeTransparency = 0.25
	l.Text = texto
	l.Parent = g
	local e = Instance.new("UIScale")
	e.Scale = 0.3
	e.Parent = l
	anima(e, 0.16, { Scale = if grande then 1.25 else 1 }, Enum.EasingStyle.Back)
	anima(g, 0.8, { StudsOffsetWorldSpace = V3(0, 4.5, 0) })
	task.delay(0.42, function() anima(l, 0.35, { TextTransparency = 1, TextStrokeTransparency = 1 }) end)
	Debris:AddItem(a, 0.95)
end

return Efeitos
