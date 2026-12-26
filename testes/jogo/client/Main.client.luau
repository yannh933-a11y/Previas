--!strict
-- Ponto de partida do cliente: controles, efeitos recebidos e guia de missão.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
if not game:IsLoaded() then game.Loaded:Wait() end
local Config = require(RS.Shared.Config) :: any
local Mapa = require(RS.Shared.Mapa)
local Rede = require(RS.Shared.Rede)
local Efeitos = require(script.Parent.Efeitos)
local Interface = require(script.Parent.Interface)
local Personagem = require(script.Parent.Personagem)
local Criaturas = require(script.Parent.Criaturas)
local Ambiente = require(script.Parent.Ambiente)
local Roleta = require(script.Parent.Roleta)

local eu = Players.LocalPlayer
local V3 = Vector3.new
local ficha: { [string]: any }? = nil
local BRANCO = Color3.new(1, 1, 1)

local function enviar(nome: string, valor: any?)
	Rede.Acao:FireServer(nome, valor)
end
local function corpo(j: Player?): (Humanoid?, BasePart?)
	local c = j and j.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and h.Health > 0 and r and r:IsA("BasePart") then return h, r end
	return nil, nil
end
local function corDe(j: Player?): Color3
	local r = j and Config.RacaPorId[j:GetAttribute("Raca") or ""]
	return if r then r.cor else BRANCO
end

---------------------------------------------------------------- combate
local combo, ultimoGolpe, proximoGolpe, ultimaEsquiva = 0, 0, 0, 0
local segurando = false

local function mirar(r: BasePart, raio: number)
	local alvo = Criaturas.maisPerto(r.Position, raio)
	if alvo then
		local d = (alvo - r.Position) * V3(1, 0, 1)
		if d.Magnitude > 0.5 then r.CFrame = CFrame.lookAt(r.Position, r.Position + d) end
	end
end
local function efeitoGolpe(r: BasePart, n: number, cor: Color3)
	local base = r.CFrame
	if n == 1 then
		Efeitos.corte(base * CFrame.new(0, 0.4, -1), cor, 5.4, 14, 1)
	elseif n == 2 then
		Efeitos.corte(base * CFrame.new(0, 0.3, -1), cor, 5.4, -16, -1)
	else
		Efeitos.corte(base * CFrame.new(0, 0.6, -1), cor, 6.6, 82, 1)
		task.delay(0.1, function()
			local p = (base * CFrame.new(0, 0, -6)).Position
			local chao = V3(p.X, base.Position.Y - 2.8, p.Z)
			Efeitos.onda(chao, 8, cor, 0.35)
			Efeitos.pedras(chao, 6, Color3.fromRGB(96, 86, 78), 4)
			Efeitos.tremer(0.5, chao)
		end)
	end
	Efeitos.som("corte", if n == 3 then 0.8 else 1 + n * 0.08, r.Position)
end

local function atacar()
	local h, r = corpo(eu)
	local agora = os.clock()
	if not h or not r or not ficha or agora < proximoGolpe or Roleta.girando then return end
	combo = if agora - ultimoGolpe < 1.05 then combo % 3 + 1 else 1
	ultimoGolpe = agora
	proximoGolpe = agora + (if combo == 3 then 0.55 else 0.33)
	mirar(r, 15)
	enviar("ataque")
	Personagem.tocar(eu, "ataque" .. combo)
	r.AssemblyLinearVelocity += r.CFrame.LookVector * (if combo == 3 then 30 else 17) -- passo à frente
	local n, cor = combo, corDe(eu)
	task.delay(if combo == 3 then 0.12 else 0.07, function() efeitoGolpe(r, n, cor) end)
end
local function esquivar()
	local h, r = corpo(eu)
	local agora = os.clock()
	if not h or not r or agora - ultimaEsquiva < 1.15 then return end
	ultimaEsquiva = agora
	enviar("esquiva")
	Interface.recarga("esquiva", 1.15)
	Personagem.tocar(eu, "esquiva")
	local d = if h.MoveDirection.Magnitude > 0.1 then h.MoveDirection.Unit else r.CFrame.LookVector
	r.CFrame = CFrame.lookAt(r.Position, r.Position + V3(d.X, 0, d.Z))
	local a = Instance.new("Attachment")
	a.Parent = r
	local v = Instance.new("LinearVelocity")
	v.Attachment0 = a
	v.MaxForce = 1e6
	v.ForceLimitsEnabled = true
	v.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	v.PrimaryTangentAxis = V3(1, 0, 0)
	v.SecondaryTangentAxis = V3(0, 0, 1)
	v.PlaneVelocity = Vector2.new(d.X, d.Z) * 66
	v.Parent = r
	task.delay(0.26, function() v:Destroy(); a:Destroy() end)
	Efeitos.jato(r.Position - V3(0, 2, 0), { cor = Color3.fromRGB(220, 215, 205), n = 12, tam = 1.8, vel = 12, vida = 0.6, tex = "fumaca", brilho = 0.1, grav = 3 })
	Efeitos.som("golpe", 1.3, r.Position)
end
local function usar(id: string)
	if id == "ataque" then
		segurando = true -- segurar o botão continua a sequência
		atacar()
	elseif id == "esquiva" then
		esquivar()
	elseif id == "pocao" then
		if ficha and ficha.pocoes > 0 and Interface.pronto("pocao") then
			local h = corpo(eu)
			if h and h.Health < h.MaxHealth then enviar("pocao"); Interface.recarga("pocao", 4) end
		elseif ficha and ficha.pocoes <= 0 then
			Interface.aviso("Sem poções. Compre com o Kael na vila")
		end
	else
		local i = tonumber(string.sub(id, 2)) or 1
		local _, r = corpo(eu)
		if r and Interface.pronto(id) and not Roleta.girando then
			if i == 2 then mirar(r, 34) else mirar(r, 18) end
			enviar("habilidade", i)
		end
	end
end

local TECLAS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.Q] = "esquiva", [Enum.KeyCode.E] = "h1", [Enum.KeyCode.R] = "h2", [Enum.KeyCode.F] = "h3", [Enum.KeyCode.G] = "pocao",
	[Enum.KeyCode.ButtonX] = "ataque", [Enum.KeyCode.ButtonB] = "esquiva", [Enum.KeyCode.ButtonL1] = "h1", [Enum.KeyCode.ButtonR1] = "h2", [Enum.KeyCode.ButtonY] = "h3", [Enum.KeyCode.DPadUp] = "pocao",
}
UIS.InputBegan:Connect(function(i, usado)
	if usado then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		segurando = true
		atacar()
	elseif TECLAS[i.KeyCode] then
		usar(TECLAS[i.KeyCode])
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then segurando = false end
end)

---------------------------------------------------------------- efeitos vindos do servidor
local fx: { [string]: (any) -> () } = {}

function fx.anim(d)
	if d.quem == eu.UserId and d.clipe ~= "pocao" then return end -- os meus já tocaram na hora
	local j = Players:GetPlayerByUserId(d.quem)
	if not j then return end
	Personagem.tocar(j, d.clipe)
	local _, r = corpo(j)
	if not r then return end
	if d.clipe == "pocao" then
		Efeitos.jato(r.Position, { cor = Color3.fromRGB(110, 255, 150), n = 26, tam = 0.9, vel = 10, vida = 1, grav = 12 })
		Efeitos.som("estalo", 1.4, r.Position)
	else
		local n = tonumber(string.sub(d.clipe, -1))
		if n then efeitoGolpe(r, n, corDe(j)) end
	end
end
function fx.golpe(d)
	local seu = d.quem == eu.UserId
	local p = Criaturas.golpe(d.id, d.crit, seu)
	if not p then return end
	Efeitos.acerto(p, corDe(Players:GetPlayerByUserId(d.quem)), d.crit)
	if seu then
		Efeitos.numero(p + V3(0, 1.5, 0), if d.crit then d.dano .. "!" else tostring(d.dano), if d.crit then Color3.fromRGB(255, 205, 60) else BRANCO, d.crit)
		Efeitos.tremer(if d.crit then 0.6 else 0.32)
		Efeitos.som("golpe", if d.crit then 0.75 else 1.05, p)
	end
end
function fx.morte(d)
	local def = Config.Inimigos[d.tipo]
	local p = d.pos + V3(0, 2 * def.escala, 0)
	Efeitos.jato(p, { cor = def.cor, cor2 = def.cor2, n = 20, tam = 1.1, vel = 26, vida = 0.6 })
	Efeitos.som(if def.rig == "gosma" then "gosma" else "estalo", 0.8, p)
	if def.chefe then
		Efeitos.tremer(1.5, p)
		Efeitos.som("vitoria")
		for i = 0, 3 do
			task.delay(i * 0.25, function()
				Efeitos.onda(d.pos, 18 + i * 9, def.cor2, 0.7)
				Efeitos.clarao(p, 22, def.cor2, 0.5)
			end)
		end
		Interface.faixa("Chefe derrotado", def.nome, def.cor2, 3.5)
	end
end
function fx.hab(d)
	local j = Players:GetPlayerByUserId(d.quem)
	local raca = Config.RacaPorId[d.raca]
	local _, r = corpo(j)
	if not j or not raca or not r then return end
	local cor = raca.cor
	Personagem.tocar(j, d.hab)
	if d.hab == "giro" then
		for i = 0, 3 do
			task.delay(0.08 + i * 0.09, function()
				if r.Parent then Efeitos.corte(r.CFrame * CFrame.new(0, 0.3 + i * 0.35, 0) * CFrame.Angles(0, i * math.pi * 0.7, 0), cor, 9 + i * 1.6, 8 - i * 5, 1) end
			end)
		end
		task.delay(d.t, function()
			Efeitos.onda(d.pos, d.raio, cor, 0.5)
			Efeitos.jato(d.pos + V3(0, 1, 0), { cor = cor, cor2 = raca.cor2, n = 34, tam = 1.2, vel = 44, vida = 0.6 })
			Efeitos.tremer(0.6, d.pos)
			Efeitos.som("corte", 0.7, d.pos)
		end)
	elseif d.hab == "meteoro" then
		Efeitos.meteoro(d.pos, d.raio, d.t, cor)
		Efeitos.jato(r.Position + V3(0, 5, 0), { cor = cor, n = 20, tam = 0.9, vel = 14, vida = 0.6 })
		for i = 1, 10 do -- marca dourada: ataque do jogador, não perigo
			local a = i / 10 * math.pi * 2
			local q = d.pos + V3(math.cos(a) * d.raio, 0.4, math.sin(a) * d.raio)
			Efeitos.peca(V3(d.raio * 0.36, 0.2, 0.35), CFrame.lookAt(q, V3(d.pos.X, q.Y, d.pos.Z)), Color3.fromRGB(255, 215, 120), 0.25, d.t)
		end
		task.delay(d.t, function()
			Efeitos.onda(d.pos, d.raio * 1.15, cor, 0.6)
			Efeitos.clarao(d.pos + V3(0, 3, 0), d.raio * 1.7, cor, 0.45)
			Efeitos.jato(d.pos + V3(0, 1, 0), { cor = BRANCO, cor2 = cor, n = 44, tam = 3, vel = 50, vida = 0.9, tex = "fogo" })
			Efeitos.pedras(d.pos, d.raio, Color3.fromRGB(96, 86, 78), 12)
			Efeitos.tremer(1.15, d.pos)
			Efeitos.som("explode", 0.75, d.pos)
		end)
	else
		-- poder da raça: junta energia, explode e deixa marca própria
		for i = 1, 14 do
			local a = i / 14 * math.pi * 2
			local q = d.pos + V3(math.cos(a) * d.raio * 0.8, 1 + i % 4 * 2, math.sin(a) * d.raio * 0.8)
			local p = Efeitos.peca(V3(0.3, 0.3, 3), CFrame.lookAt(q, d.pos), cor, 0.1, d.t + 0.1)
			Efeitos.anima(p, d.t, { CFrame = CFrame.lookAt(d.pos + V3(0, 3, 0), d.pos), Size = V3(0.1, 0.1, 5) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		end
		Efeitos.som("grave", 1.2, d.pos)
		if j == eu then Interface.faixa(raca.ult, raca.nome, cor, 1.2) end
		task.delay(d.t, function()
			Efeitos.pilar(d.pos, d.raio * 0.3, 90, cor, 1)
			Efeitos.clarao(d.pos + V3(0, 4, 0), d.raio * 1.6, cor, 0.6)
			Efeitos.onda(d.pos, d.raio, cor, 0.6)
			Efeitos.tremer(1.5, d.pos)
			Efeitos.som("explode", 0.55, d.pos)
			task.delay(0.16, function() Efeitos.onda(d.pos, d.raio * 1.25, raca.cor2, 0.7) end)
			local id = raca.id
			if id == "demonio" or id == "dragao" or id == "goblin" then
				for i = 1, 8 do
					local a = i / 8 * math.pi * 2
					Efeitos.jato(d.pos + V3(math.cos(a), 0.15, math.sin(a)) * d.raio * 0.55, { cor = cor, cor2 = raca.cor2, n = 14, tam = 4, vel = 34, vida = 1, tex = "fogo", grav = 16 })
				end
			elseif id == "elfo" or id == "lobisomem" or id == "vampiro" then
				for i = 0, 5 do
					task.delay(i * 0.07, function() Efeitos.corte(CFrame.new(d.pos + V3(0, 2 + i * 0.6, 0)) * CFrame.Angles(0, i * 1.1, 0), if i % 2 == 0 then cor else raca.cor2, d.raio * (0.5 + i * 0.08), i * 11 - 27, 1) end)
				end
			elseif id == "celestial" or id == "humano" then
				for i = 1, 7 do
					local a = i / 7 * math.pi * 2
					task.delay(i * 0.06, function()
						local q = d.pos + V3(math.cos(a), 0, math.sin(a)) * d.raio * 0.7
						Efeitos.pilar(q, 2.4, 60, raca.cor2, 0.7)
					end)
				end
			else
				Efeitos.pedras(d.pos, d.raio, Color3.fromRGB(104, 90, 78), 18)
			end
			Efeitos.jato(d.pos + V3(0, 2, 0), { cor = BRANCO, cor2 = cor, n = 80, tam = 1.6, vel = 80, vida = 1.1 })
		end)
	end
end
function fx.recarga(d) Interface.recarga("h" .. d.i, d.t) end
function fx.aviso(d)
	Efeitos.aviso(d.pos, d.raio, d.t, d.cor)
	Efeitos.som("aviso", 0.7, d.pos)
end
function fx.linha(d)
	Efeitos.linha(d.de, d.dir, d.comp, d.larg, d.t)
	Efeitos.som("aviso", 0.6, d.de)
end
function fx.dano(d)
	local h, r = corpo(eu)
	Interface.dor(d.dano / (if h then h.MaxHealth else 100) * 2.2)
	Efeitos.tremer(0.85)
	if r then
		Efeitos.numero(r.Position + V3(0, 3, 0), "-" .. d.dano, Color3.fromRGB(255, 90, 90), false)
		Efeitos.jato(r.Position + V3(0, 1, 0), { cor = Color3.fromRGB(255, 90, 80), n = 10, tam = 0.7, vel = 22, vida = 0.4 }, r.Position - d.de)
	end
end
function fx.esquivou()
	local _, r = corpo(eu)
	if not r then return end
	Efeitos.numero(r.Position + V3(0, 3, 0), "Esquivou!", Color3.fromRGB(130, 220, 255), true)
	Efeitos.som("saca", 1.4)
end
function fx.nivel(d)
	local j = Players:GetPlayerByUserId(d.quem)
	local _, r = corpo(j)
	if j == eu then
		Interface.faixa("Nível " .. d.nivel, "Vida e dano aumentaram", Color3.fromRGB(255, 214, 90))
		Efeitos.som("vitoria", 1.15)
		for _, h in Config.Habilidades do
			if h.nivel == d.nivel then task.delay(2.4, function() Interface.faixa("Habilidade nova", h.nome, Color3.fromRGB(130, 220, 255)) end) end
		end
	end
	if not r or not j then return end
	Personagem.tocar(j, "vitoria")
	local chao = r.Position - V3(0, 2.8, 0)
	Efeitos.pilar(chao, 4, 50, Color3.fromRGB(255, 214, 90), 1.1)
	Efeitos.onda(chao, 14, Color3.fromRGB(255, 224, 130), 0.7)
	Efeitos.jato(r.Position, { cor = Color3.fromRGB(255, 236, 160), n = 50, tam = 0.9, vel = 30, vida = 1.4, grav = 6 })
end
function fx.despertar(d)
	local j = Players:GetPlayerByUserId(d.quem)
	local raca = Config.RacaPorId[d.raca]
	local _, r = corpo(j)
	if j == eu then
		Interface.fechar()
		Interface.faixa("Raça despertada", raca.nome .. " " .. string.rep("★", d.rank), raca.cor, 3)
		Efeitos.som("vitoria", 0.9)
	end
	if not r or not j then return end
	Personagem.tocar(j, "ult")
	local chao = r.Position - V3(0, 2.8, 0)
	for i = 0, 2 do
		task.delay(0.7 + i * 0.2, function()
			Efeitos.onda(chao, 12 + i * 8, if i % 2 == 0 then raca.cor else raca.cor2, 0.7)
			Efeitos.pilar(chao, 6 - i, 80, raca.cor, 1)
			Efeitos.tremer(0.8, chao)
		end)
	end
end
function fx.ganho(d)
	Interface.aviso(`+{d.xp} XP   +{d.ouro} ouro`, Color3.fromRGB(255, 220, 130))
end
function fx.msg(d) Interface.aviso(d.texto) end
function fx.missao(d) Interface.faixa(d.titulo, d.texto, Color3.fromRGB(255, 205, 90)); Efeitos.som("saca") end
function fx.pronta(d) Interface.faixa("Objetivo cumprido", d.titulo, Color3.fromRGB(120, 235, 150)); Efeitos.som("vitoria", 1.2) end
function fx.concluida(d)
	Interface.fechar()
	if d.fimDeJogo then
		Interface.faixa("Aurora está salva", "Seu nome virou lenda", Color3.fromRGB(255, 225, 120), 6)
	else
		Interface.faixa("Missão completa", d.titulo .. (if d.giros > 0 then `  +{d.giros} giro na roleta` else ""), Color3.fromRGB(255, 205, 90), 2.8)
	end
	Efeitos.som("vitoria")
	local _, r = corpo(eu)
	if r then
		Personagem.tocar(eu, "vitoria")
		for i = 1, 4 do
			local c = Color3.fromHSV(i / 4, 0.7, 1)
			Efeitos.jato(r.Position + V3(0, 6, 0), { cor = c, n = 16, tam = 0.7, vel = 26, vida = 1.6, grav = -14 })
		end
	end
end
function fx.onda(d) Interface.faixa(`Onda {d.n} de {d.total}`, d.nome, Color3.fromRGB(255, 120, 90)); Efeitos.som("grave") end
function fx.coleta(d) Efeitos.jato(d.pos, { cor = d.cor, n = 30, tam = 0.9, vel = 18, vida = 0.9, grav = 10 }); Efeitos.som("estalo", 1.5, d.pos) end
function fx.npc(d)
	if not Roleta.girando then Interface.npc(d.id) end
end

local function chegada()
	Interface.mostrarHud(true)
	local _, r = corpo(eu)
	if r then
		local chao = r.Position - V3(0, 2.8, 0)
		Efeitos.pilar(chao, 6, 90, corDe(eu), 1.3)
		Efeitos.onda(chao, 18, corDe(eu), 0.8)
		Personagem.tocar(eu, "vitoria")
	end
	Interface.faixa("Vila Aurora", "Fale com a Anciã Lyra", Color3.fromRGB(255, 225, 150), 3)
end
function fx.roleta(d)
	Interface.fechar()
	Interface.mostrarHud(false)
	Roleta.girar(d.raca, function()
		Interface.resultado(d.raca, d.primeira, function(ficar)
			if d.primeira then
				chegada()
			else
				enviar("escolher", ficar)
				Interface.mostrarHud(true)
			end
		end)
	end)
end
Rede.Efeito.OnClientEvent:Connect(function(tipo: string, d: any)
	local f = fx[tipo]
	if f then f(d) end
end)

---------------------------------------------------------------- guia da missão
local ancora = Instance.new("Attachment")
ancora.Parent = workspace.Terrain
local guia = Instance.new("BillboardGui")
guia.Size = UDim2.fromOffset(90, 54)
guia.AlwaysOnTop = true
guia.LightInfluence = 0
guia.Adornee = ancora
local tGuia = Instance.new("TextLabel")
tGuia.BackgroundTransparency = 1
tGuia.Size = UDim2.fromScale(1, 1)
tGuia.Font = Enum.Font.FredokaOne
tGuia.TextSize = 17
tGuia.TextColor3 = Color3.fromRGB(255, 214, 90)
tGuia.TextStrokeTransparency = 0.3
tGuia.Parent = guia
guia.ResetOnSpawn = false

local function destino(): Vector3?
	local f = ficha
	if not f or f.raca == "" then return nil end
	local m = Config.Missoes[f.missao]
	if m then
		if f.mEstado == "ativa" then return Mapa.chao(m.x, m.z, 9) end
		for _, n in Config.NPCs do
			if n.id == m.npc then return Mapa.chao(n.x, n.z, 11) end
		end
	end
	local c = Config.Contratos[f.contrato]
	if c then return if f.cProg < c.qtd then Mapa.chao(c.x, c.z, 9) else Mapa.chao(32, 28, 11) end
	return nil
end

local movendo, correndo = 0, false
RunService.RenderStepped:Connect(function(dt)
	Interface.quadro()
	if segurando then atacar() end
	local h, r = corpo(eu)
	local cam = workspace.CurrentCamera
	if not h or not r or not cam then return end
	-- corrida automática: andou um pouco sem lutar, corre
	if h.MoveDirection.Magnitude > 0.5 then movendo += dt else movendo = 0 end
	local quer = movendo > 0.7 and os.clock() - ultimoGolpe > 1.2
	if quer ~= correndo then
		correndo = quer
		enviar("correr", quer)
	end
	if cam.CameraType == Enum.CameraType.Custom then
		cam.FieldOfView += ((if correndo then 77 else 70) - cam.FieldOfView) * math.min(1, dt * 5)
	end
	local alvo = destino()
	guia.Enabled = alvo ~= nil and not Roleta.girando
	if alvo then
		ancora.WorldPosition = alvo
		local d = alvo - r.Position
		local dist = (d * V3(1, 0, 1)).Magnitude
		tGuia.Text = `▼\n{math.floor(dist)} m`
		tGuia.TextTransparency = math.clamp((14 - dist) / 8, 0, 1)
		local l = cam.CFrame.LookVector
		Interface.bussola(math.deg(math.atan2(d.X, -d.Z) - math.atan2(l.X, -l.Z)), dist)
	else
		Interface.bussola(nil, 0)
	end
	-- barra do chefe mais próximo
	local chefe, md = nil, 95
	for _, b in Criaturas.bichos do
		if b.def.chefe then
			local dd = (b.cf.Position - r.Position).Magnitude
			if dd < md then chefe, md = b, dd end
		end
	end
	if chefe then
		Interface.chefe(chefe.def.nome, (chefe.part:GetAttribute("Vida") :: number) / (chefe.part:GetAttribute("VidaMax") :: number))
	else
		Interface.chefe(nil, 0)
	end
end)

---------------------------------------------------------------- começo
local ultimaRegiao = 0
Ambiente.aoMudar = function(reg)
	local r = Config.Regioes[reg]
	if ficha and ficha.raca ~= "" and not Roleta.girando and os.clock() - ultimaRegiao > 4 then
		ultimaRegiao = os.clock()
		Interface.faixa(r.nome, r.sub, r.ceu:Lerp(BRANCO, 0.3))
	end
end
Interface.iniciar(enviar)
Interface.ligarBotoes(usar)
guia.Parent = eu:WaitForChild("PlayerGui")

local comecou = false
Rede.Estado.OnClientEvent:Connect(function(f)
	ficha = f
	Interface.estado(f)
	Criaturas.marcas(f)
	if comecou then return end
	if f.raca == "" then
		if not corpo(eu) then return end
		comecou = true
		Interface.primeira(function() enviar("girar") end)
	elseif f.pendente ~= "" then
		comecou = true
		fx.roleta({ raca = f.pendente, primeira = false })
	else
		comecou = true
		Interface.mostrarHud(true)
	end
end)
task.spawn(function()
	while not comecou do
		enviar("pronto")
		task.wait(1)
	end
end)
Personagem.iniciar()
Criaturas.iniciar()
Ambiente.iniciar()
