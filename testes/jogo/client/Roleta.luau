--!strict
-- A roleta de raças: uma roda 3D no céu. O resultado já veio decidido do servidor; aqui é só o espetáculo.
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Efeitos = require(script.Parent.Efeitos)
local Roleta = {}
Roleta.girando = false

local V3 = Vector3.new
local CENTRO = V3(0, 3000, 0)
local R = 23
local FATIAS = #Config.Racas * 2
local PASSO = math.pi * 2 / FATIAS
-- posição de cada raça na roda, alternando fortes e fracas
local ORDEM: { number } = {}
do
	local n = #Config.Racas
	for i = 1, n do ORDEM[i] = if i % 2 == 1 then (i + 1) // 2 else n + 1 - i // 2 end
	for i = 1, n do ORDEM[n + i] = ORDEM[i] end
end
Roleta.ORDEM = ORDEM

-- ângulo final para a fatia parar embaixo do ponteiro (topo da roda)
function Roleta.anguloFinal(fatia: number, folga: number, voltas: number): number
	return math.pi / 2 - (fatia - 0.5) * PASSO + folga * PASSO * 0.36 - voltas * math.pi * 2
end
function Roleta.fatiaNoTopo(angulo: number): number
	return math.floor(((math.pi / 2 - angulo) % (math.pi * 2)) / PASSO) + 1
end

function Roleta.girar(racaId: string, aoFim: () -> ())
	local cam = workspace.CurrentCamera
	if not cam or Roleta.girando then
		aoFim()
		return
	end
	Roleta.girando = true
	local pasta = Instance.new("Folder")
	pasta.Name = "Roleta"
	local pecas: { BasePart }, locais: { CFrame }, destino: { CFrame } = {}, {}, {}
	local function por(classe: string, tam: Vector3, cf: CFrame, cor: Color3, mat: Enum.Material, gira: boolean): BasePart
		local p = Instance.new(classe) :: BasePart
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = tam
		p.Color = cor
		p.Material = mat
		p.CFrame = CFrame.new(CENTRO) * cf
		p.Parent = pasta
		if gira then
			table.insert(pecas, p)
			table.insert(locais, cf)
		end
		return p
	end
	por("Part", V3(420, 300, 2), CFrame.new(0, 0, -34), Color3.fromRGB(13, 10, 28), Enum.Material.Neon, false)
	local rng = Random.new()
	for _ = 1, 70 do
		local s = rng:NextNumber(0.15, 0.55)
		por("Part", V3(s, s, 0.1), CFrame.new(rng:NextNumber(-70, 70), rng:NextNumber(-38, 38), -32), Color3.fromRGB(190, 180, 255), Enum.Material.Neon, false).Transparency = rng:NextNumber(0.1, 0.7)
	end
	local meio = PASSO / 2
	local h, w = R * math.cos(meio), R * math.sin(meio)
	for i = 1, FATIAS do
		local r = Config.Racas[ORDEM[i]]
		local a = (i - 0.5) * PASSO
		local fora = V3(math.cos(a), math.sin(a), 0)
		local lado = V3(-math.sin(a), math.cos(a), 0)
		local cor = if i > #Config.Racas then r.cor:Lerp(Color3.new(), 0.48) else r.cor:Lerp(Color3.new(), 0.32)
		for s = -1, 1, 2 do
			local sobe = lado * s
			-- triângulo retângulo: ângulo reto no meio da borda, ponta no centro
			local cf = CFrame.fromMatrix(sobe * w / 2 + fora * h / 2, sobe:Cross(fora), sobe, fora)
			por("WedgePart", V3(1, w, h), cf, cor, Enum.Material.Neon, true)
		end
		local div = CFrame.fromMatrix(V3(math.cos(a + meio), math.sin(a + meio), 0) * R / 2 + V3(0, 0, 0.55), V3(math.cos(a + meio), math.sin(a + meio), 0), V3(-math.sin(a + meio), math.cos(a + meio), 0))
		por("Part", V3(R, 0.28, 0.3), div, Color3.fromRGB(255, 214, 110), Enum.Material.Neon, true)
		local pino = por("Part", V3(1.1, 1.1, 1.1), CFrame.new(V3(math.cos(a + meio), math.sin(a + meio), 0) * (R + 0.7)), Color3.fromRGB(255, 240, 190), Enum.Material.Neon, true) :: Part
		pino.Shape = Enum.PartType.Ball
		local alca = por("Part", V3(0.2, 0.2, 0.2), CFrame.new(fora * R * 0.74 + V3(0, 0, 1)), cor, Enum.Material.SmoothPlastic, true)
		alca.Transparency = 1
		local g = Instance.new("BillboardGui")
		g.Size = UDim2.fromScale(5, 1.5)
		g.LightInfluence = 0
		g.Adornee = alca
		g.Parent = alca
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 1)
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.Text = r.nome
		l.TextColor3 = Color3.new(1, 1, 1)
		l.TextStrokeTransparency = 0.1
		l.Parent = g
	end
	local cubo = por("Part", V3(7, 7, 7), CFrame.new(0, 0, 0), Color3.fromRGB(255, 205, 90), Enum.Material.Neon, false) :: Part
	cubo.Shape = Enum.PartType.Ball
	local pontBase = CFrame.new(0, R + 3.4, 1.4)
	local pont = por("Part", V3(2.6, 2.6, 1.2), pontBase * CFrame.Angles(0, 0, math.pi / 4), Color3.fromRGB(255, 70, 70), Enum.Material.Neon, false)
	pasta.Parent = Efeitos.pasta

	local fatias = {}
	for i, k in ORDEM do
		if Config.Racas[k].id == racaId then table.insert(fatias, i) end
	end
	local fatia = fatias[rng:NextInteger(1, #fatias)]
	local fim = Roleta.anguloFinal(fatia, rng:NextNumber(0.55, 1) * (if rng:NextNumber() < 0.5 then -1 else 1), 7)
	local raca = Config.RacaPorId[racaId]
	local tipo, fov = cam.CameraType, cam.FieldOfView
	cam.CameraType = Enum.CameraType.Scriptable
	local dur, t0 = 6.2, os.clock()
	local ultima, chute, acabou = 0, 0, false
	local liga: RBXScriptConnection
	liga = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - t0
		local q = math.clamp((t - 0.35) / dur, 0, 1)
		-- recua um pouco, dispara e freia devagar
		local puxa = math.sin(math.clamp(t / 0.35, 0, 1) * math.pi / 2) * 0.22 * (1 - math.clamp((t - 0.35) * 5, 0, 1))
		local ang = fim * (1 - (1 - q) ^ 3) + puxa
		local giro = CFrame.new(CENTRO) * CFrame.Angles(0, 0, ang)
		for i, l in locais do destino[i] = giro * l end
		workspace:BulkMoveTo(pecas, destino, Enum.BulkMoveMode.FireCFrameChanged)
		local agora = Roleta.fatiaNoTopo(ang)
		if agora ~= ultima then
			ultima = agora
			chute = 1
			Efeitos.som("tique", 0.9 + q * 0.5)
		end
		chute = math.max(0, chute - dt * 9)
		pont.CFrame = CFrame.new(CENTRO) * pontBase * CFrame.Angles(0, 0, math.pi / 4 + chute * 0.5)
		local perto = q * q * (3 - 2 * q)
		local dist = 82 - perto * 30
		local alvo = CENTRO + V3(0, perto * 12, 0)
		local balanco = V3(math.sin(t * 0.8) * 1.5, math.cos(t * 0.6), 0)
		local v = cam.ViewportSize
		-- em tela estreita (celular em pé) afasta a câmera para a roda caber
		dist *= math.max(1, 1.05 * v.Y / math.max(1, v.X))
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 50
		cam.CFrame = CFrame.lookAt(alvo + V3(0, 0, dist) + balanco, alvo)
		if q >= 1 and not acabou then
			acabou = true
			local onde = CENTRO + V3(0, R * 0.74, 3)
			Efeitos.som("vitoria")
			Efeitos.clarao(onde, 34, raca.cor, 0.9)
			local forte = raca.chance <= 6
			for i = 1, if forte then 4 else 1 do
				task.delay((i - 1) * 0.28, function()
					Efeitos.jato(onde, { cor = raca.cor, cor2 = raca.cor2, n = if forte then 90 else 45, tam = 1.6, vel = 60, vida = 1.6, grav = -20 })
				end)
			end
			task.delay(1.9, function()
				liga:Disconnect()
				pasta:Destroy()
				cam.FieldOfView = fov
				cam.CameraType = if tipo == Enum.CameraType.Scriptable then Enum.CameraType.Custom else tipo
				Roleta.girando = false
			end)
			task.delay(0.7, aoFim)
		end
	end)
end

return Roleta
