--!strict
-- Desenha inimigos e NPCs: interpola a posição do servidor e aplica as poses.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Mapa = require(RS.Shared.Mapa)
local Esqueleto = require(script.Parent.Esqueleto)
local Movimento = require(script.Parent.Movimento)
local Efeitos = require(script.Parent.Efeitos)
local Criaturas = {}

local V3 = Vector3.new
type Bicho = {
	id: number, def: Config.Inimigo, part: BasePart, corpo: Esqueleto.Corpo, cf: CFrame, vel: number, passo: number, fase: number,
	acao: string, acaoT: number, dor: number, bate: number, sopra: number, clarao: number, claro: boolean, congela: number, nasce: number, visivel: boolean,
	barra: BillboardGui, enche: Frame, vistoEm: number, relogio: number,
}
local bichos: { [number]: Bicho } = {}
Criaturas.bichos = bichos
local mortos: { { b: Bicho, t0: number, fase2: boolean } } = {}
local npcs: { { corpo: Esqueleto.Corpo, cf: CFrame, base: CFrame, fase: number, ligado: boolean, marca: TextLabel, id: string } } = {}
local pasta = Instance.new("Folder")
pasta.Name = "Criaturas"
pasta.Parent = workspace

local TEMPO: { [string]: number } = { pisao = 1.15, meteoros = 1.2, investida = 0.9, sopro = 1.05 }

local function rotulo(pai: Instance, tam: UDim2, pos: UDim2, texto: string, tamLetra: number, cor: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = tam
	l.Position = pos
	l.Text = texto
	l.Font = Enum.Font.GothamBold
	l.TextSize = tamLetra
	l.TextColor3 = cor
	l.TextStrokeTransparency = 0.4
	l.Parent = pai
	return l
end

local SIMBOLO: { [string]: { any } } = {
	sangra = { "🩸", Color3.fromRGB(255, 70, 90) }, queima = { "🔥", Color3.fromRGB(255, 140, 50) }, lento = { "❄️", Color3.fromRGB(140, 210, 255) },
	atordoa = { "💫", Color3.fromRGB(255, 230, 120) }, fraco = { "🎯", Color3.fromRGB(230, 170, 255) },
}

local function novo(p: BasePart)
	local id = tonumber(p.Name)
	local tipo = p:GetAttribute("Tipo")
	local def = if type(tipo) == "string" then Config.Inimigos[tipo] else nil
	if not id or not def or bichos[id] then return end
	local corpo = Esqueleto.criar(def.rig, def.cor, def.cor2, def.escala, def.extra)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(110, 30)
	g.StudsOffset = V3(0, if def.rig == "humanoide" then 6.6 * def.escala else 4.6 * def.escala, 0)
	g.MaxDistance = 75
	g.Enabled = false
	g.Adornee = p
	rotulo(g, UDim2.new(1, 60, 0, 15), UDim2.fromOffset(-30, 0), `{def.nome}  Nv {def.nivel}`, 13, Color3.new(1, 1, 1))
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 8)
	f.Position = UDim2.fromOffset(0, 18)
	f.BackgroundColor3 = Color3.fromRGB(24, 20, 26)
	f.BorderSizePixel = 0
	f.Parent = g
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(1, 0)
	canto.Parent = f
	local e = Instance.new("Frame")
	e.Size = UDim2.fromScale(1, 1)
	e.BackgroundColor3 = Color3.fromRGB(235, 70, 70)
	e.BorderSizePixel = 0
	e.Parent = f
	canto:Clone().Parent = e
	g.Parent = p
	local b: Bicho = {
		id = id, def = def, part = p, corpo = corpo, cf = p.CFrame, vel = 0, passo = 0, fase = id * 1.7, acao = "", acaoT = 0, dor = 0, bate = 0, sopra = 0,
		clarao = 0, claro = false, congela = 0, nasce = os.clock(), visivel = false, barra = g, enche = e, vistoEm = 0, relogio = id * 0.37,
	}
	bichos[id] = b
	p:GetAttributeChangedSignal("Acao"):Connect(function()
		local a = p:GetAttribute("Acao")
		if type(a) ~= "string" then return end
		b.acao = string.split(a, ":")[1]
		b.acaoT = b.relogio
		if b.visivel and b.acao == "golpe" then
			-- brilho curto avisa o golpe comum
			local g = Efeitos.peca(V3(1, 1, 1) * 0.5 * def.escala, CFrame.new(b.cf.Position + V3(0, (if def.rig == "humanoide" then 5 else 3.4) * def.escala, 0) + b.cf.LookVector * def.escala), Color3.fromRGB(255, 240, 190), 0, 0.25, Enum.PartType.Ball)
			Efeitos.anima(g, 0.2, { Size = V3(0.05, 2.6 * def.escala, 0.05), Transparency = 1 })
		elseif b.visivel then
			Efeitos.som("grave", 0.7, p.Position)
			Efeitos.clarao(p.Position + V3(0, 3 * def.escala, 0), 3 * def.escala, def.cor2, 0.4)
		end
	end)
	-- estado: símbolo acima do monstro
	local simb = rotulo(g, UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, -22), "", 18, Color3.new(1, 1, 1))
	local vez = 0
	p:GetAttributeChangedSignal("Estado"):Connect(function()
		local a = p:GetAttribute("Estado")
		if type(a) ~= "string" then return end
		local q = string.split(a, ":")
		local S = SIMBOLO[q[1]]
		if not S then return end
		vez += 1
		local minha = vez
		simb.Text = S[1]
		if b.visivel and q[1] == "atordoa" then Efeitos.numero(b.cf.Position + V3(0, 5 * def.escala, 0), "Atordoado", S[2], false) end
		task.delay(tonumber(q[2]) or 1, function()
			if vez == minha then simb.Text = "" end
		end)
	end)
	p:GetAttributeChangedSignal("Vida"):Connect(function()
		local v, m = p:GetAttribute("Vida") :: number, p:GetAttribute("VidaMax") :: number
		Efeitos.anima(e, 0.15, { Size = UDim2.fromScale(math.clamp(v / m, 0, 1), 1) })
		b.vistoEm = if v < m then os.clock() else 0
	end)
end

local function pintar(c: Esqueleto.Corpo, branco: boolean)
	for i, p in c.pecas do
		p.Color = if branco then Color3.new(1, 1, 1) else c.cores[i]
		p.Material = if branco then Enum.Material.Neon else c.mats[i]
	end
end

function Criaturas.golpe(id: number, crit: boolean, seu: boolean): Vector3?
	local b = bichos[id]
	if not b then return nil end
	b.dor = if crit then 1.3 else 1
	b.clarao = 0.09
	-- pequena pausa no impacto dá peso ao golpe
	-- (nunca durante o golpe do monstro, para a pose não atrasar em relação ao dano)
	local prep = TEMPO[b.acao] or b.def.preparo
	if seu and (b.acao == "" or b.relogio - b.acaoT > prep) then b.congela = if crit then 0.1 else 0.055 end
	return b.cf.Position + V3(0, 2.2 * b.def.escala, 0)
end
function Criaturas.maisPerto(pos: Vector3, raio: number): (Vector3?, Bicho?)
	local melhor: Bicho?, md = nil, raio
	for _, b in bichos do
		local d = (b.cf.Position - pos).Magnitude - b.def.escala * 1.8
		if d < md then melhor, md = b, d end
	end
	return if melhor then melhor.cf.Position else nil, melhor
end

local function saiu(p: Instance)
	local id = tonumber(p.Name)
	local b = id and bichos[id]
	if not id or not b then return end
	bichos[id] = nil
	if b.visivel then
		if b.claro then pintar(b.corpo, false) end
		table.insert(mortos, { b = b, t0 = os.clock(), fase2 = false })
	else
		b.corpo.modelo:Destroy()
	end
end

local function esticar(c: Esqueleto.Corpo, k: number)
	local p = c.elastica
	if p then
		local lado = 1 / math.sqrt(math.max(0.3, k))
		p.Size = V3(c.elasticaTam.X * lado, c.elasticaTam.Y * k, c.elasticaTam.Z * lado)
	end
end

local function quadro(dt: number)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local olho = cam.CFrame.Position
	local agora = os.clock()
	for _, b in bichos do
		local alvo = b.part.CFrame
		local longe = (alvo.Position - olho).Magnitude
		local ver = longe < (if b.def.chefe then 420 else 230)
		if ver ~= b.visivel then
			b.visivel = ver
			b.corpo.modelo.Parent = if ver then pasta else nil
			b.cf = alvo
		end
		if not ver then continue end
		if b.congela > 0 then
			b.congela -= dt
		else
			b.relogio += dt
		end
		local antes = b.cf.Position
		if (antes - alvo.Position).Magnitude > 40 then b.cf = alvo end
		b.cf = b.cf:Lerp(alvo, 1 - math.exp(-11 * dt))
		local anda = (b.cf.Position - antes) * V3(1, 0, 1)
		local vel = anda.Magnitude / math.max(dt, 0.001)
		b.vel += (vel / (b.def.vel * 0.8) - b.vel) * math.min(1, dt * 9)
		b.bate += dt * (1 + math.min(1, b.vel) * 1.8)
		b.passo += anda.Magnitude / b.def.escala * 1.05
		b.dor = math.max(0, b.dor - dt * 5.5)
		b.clarao -= dt
		if (b.clarao > 0) ~= b.claro then
			b.claro = b.clarao > 0
			pintar(b.corpo, b.claro)
		end
		b.barra.Enabled = not b.def.chefe and (agora - b.vistoEm < 6 or longe < 45)
		-- longe da câmera, anima com menos quadros
		if longe > 120 and (math.floor(agora * 60) + b.id) % 3 ~= 0 then continue end
		local ritmo = b.part:GetAttribute("Ritmo")
		local prep = (TEMPO[b.acao] or b.def.preparo) * (if type(ritmo) == "number" then ritmo else 1)
		local p = if b.acao == "" then 9 else (b.relogio - b.acaoT) / prep
		local pose, k = Movimento.pose(b.def.rig, b.def.extra, { t = b.relogio, vel = math.min(1.2, b.vel), passo = b.passo, acao = b.acao, bate = b.bate, p = p, dor = b.dor, fase = b.fase })
		local q = math.clamp((agora - b.nasce) / 0.7, 0, 1)
		local sobe = (1 - (1 - q) ^ 3 - 1) * 5 * b.def.escala
		esticar(b.corpo, k)
		Esqueleto.mover(b.corpo, b.cf * CFrame.new(0, sobe, 0), pose)
		-- fogo saindo da boca durante o sopro
		if b.acao == "sopro" and p > 0.98 and p < 1.85 and agora > b.sopra then
			b.sopra = agora + 0.08
			local boca = b.corpo.mundo[b.corpo.indice.boca] * CFrame.new(0, 0, -2 * b.def.escala)
			local frente = b.cf.LookVector + V3(0, -0.22, 0)
			Efeitos.jato(boca.Position, { cor = Color3.fromRGB(255, 225, 130), cor2 = b.def.cor2, n = 9, tam = 5, vel = 95, vida = 0.75, abre = 12, tex = "fogo", grav = 2 }, frente)
		end
	end
	for i = #mortos, 1, -1 do
		local m = mortos[i]
		local q = (agora - m.t0) / 1.25
		local c = m.b.corpo
		if q >= 1 then
			c.modelo:Destroy()
			table.remove(mortos, i)
			continue
		end
		if q > 0.42 and not m.fase2 then
			m.fase2 = true
			for _, p in c.pecas do
				p.Material = Enum.Material.Neon
				p.Color = m.b.def.cor2
			end
			Efeitos.jato(m.b.cf.Position + V3(0, m.b.def.escala, 0), { cor = m.b.def.cor2, n = if m.b.def.chefe then 90 else 22, tam = 0.8 * math.sqrt(m.b.def.escala), vel = 12 * m.b.def.escala, vida = 1.3, grav = 14 })
		end
		if q > 0.42 then
			local s = (q - 0.42) / 0.58
			for n, p in c.pecas do p.Transparency = math.max(c.transp[n], s) end
		end
		if m.b.def.rig == "gosma" then esticar(c, math.max(0.12, 1 - q * 2.2)) end
		Esqueleto.mover(c, m.b.cf, Movimento.queda(m.b.def.rig, math.min(1, q * 1.9)))
	end
	for _, n in npcs do
		local longe = (n.base.Position - olho).Magnitude
		local ver = longe < 170
		if ver ~= n.ligado then
			n.ligado = ver
			n.corpo.modelo.Parent = if ver then pasta else nil
		end
		if not ver then continue end
		-- vira para quem chega perto
		local alvo = n.base
		local eu = Players.LocalPlayer.Character
		local r = eu and eu:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			local d = (r.Position - n.base.Position) * V3(1, 0, 1)
			if d.Magnitude < 22 and d.Magnitude > 1 then alvo = CFrame.lookAt(n.base.Position, n.base.Position + d) end
		end
		n.cf = n.cf:Lerp(alvo, 1 - math.exp(-5 * dt))
		local pose = Movimento.pose("humanoide", "", { t = agora, vel = 0, passo = 0, acao = "", bate = agora, p = 9, dor = 0, fase = n.fase })
		if n.id == "kael" then -- martelando
			local g = Movimento.curva(agora % 1.5, { 0, 0, 0.7, 1, 0.92, -0.15, 1.1, 0, 1.5, 0 })
			pose.bracoD = CFrame.Angles(math.rad(38 + g * 95), 0, 0)
			pose.anteD = CFrame.Angles(math.rad(30 + g * 40), 0, 0)
			pose.tronco = CFrame.Angles(math.rad(-12 + g * 16), math.rad(-g * 12), 0)
		elseif n.id == "mira" then
			pose.quadril = CFrame.new(0, 0.9 + math.sin(agora * 1.4) * 0.25, 0)
			pose.bracoD = CFrame.Angles(math.rad(62 + math.sin(agora * 1.4) * 9), 0, math.rad(24))
			pose.bracoE = CFrame.Angles(math.rad(62 - math.sin(agora * 1.4) * 9), 0, math.rad(-24))
		elseif n.id == "bren" then
			pose.bracoD = CFrame.Angles(math.rad(34), 0, math.rad(-32))
			pose.anteD = CFrame.Angles(math.rad(74), 0, 0)
			pose.bracoE = CFrame.Angles(math.rad(34), 0, math.rad(32))
			pose.anteE = CFrame.Angles(math.rad(74), 0, 0)
		elseif n.id == "lyra" then
			pose.bracoD = CFrame.Angles(math.rad(28), 0, math.rad(14))
			pose.anteD = CFrame.Angles(math.rad(62), 0, 0)
		end
		Esqueleto.mover(n.corpo, n.cf, pose)
	end
end

-- marca: "!" missão nova, "?" pronta para entregar
function Criaturas.marcas(f: { [string]: any })
	local m = Config.Missoes[f.missao]
	for _, n in npcs do
		local t, cor = "", Color3.fromRGB(255, 214, 70)
		if m and m.npc == n.id then
			if f.mEstado == "nova" then t = "!" elseif f.mEstado == "pronta" then t = "?" end
		end
		if n.id == "orin" and t == "" then
			local c = Config.Contratos[f.contrato]
			if c and f.cProg >= c.qtd then t = "?"; cor = Color3.fromRGB(120, 220, 255) end
		end
		n.marca.Text = t
		n.marca.TextColor3 = cor
	end
end

function Criaturas.iniciar()
	local ini = workspace:WaitForChild("Inimigos")
	ini.ChildAdded:Connect(function(p)
		if p:IsA("BasePart") then novo(p) end
	end)
	ini.ChildRemoved:Connect(saiu)
	for _, p in ini:GetChildren() do
		if p:IsA("BasePart") then novo(p) end
	end
	for i, n in Config.NPCs do
		local corpo = Esqueleto.criar("humanoide", n.cor, n.cor2, 1.12, n.id)
		local base = CFrame.new(Mapa.chao(n.x, n.z)) * CFrame.Angles(0, math.rad(n.rot), 0)
		local ancora = Instance.new("Part")
		ancora.Anchored, ancora.CanCollide, ancora.CanQuery, ancora.CanTouch, ancora.Transparency = true, false, false, false, 1
		ancora.Size = V3(1, 1, 1)
		ancora.CFrame = base * CFrame.new(0, 7.4, 0)
		ancora.Parent = pasta
		local g = Instance.new("BillboardGui")
		g.Size = UDim2.fromOffset(200, 90)
		g.MaxDistance = 90
		g.Adornee = ancora
		g.Parent = ancora
		local marca = rotulo(g, UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, 0), "", 46, Color3.fromRGB(255, 214, 70))
		rotulo(g, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 48), n.nome, 17, Color3.new(1, 1, 1))
		rotulo(g, UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 68), n.papel, 13, n.cor2)
		table.insert(npcs, { corpo = corpo, cf = base, base = base, fase = i * 2.1, ligado = false, marca = marca, id = n.id })
	end
	RunService.RenderStepped:Connect(quadro)
end

return Criaturas
