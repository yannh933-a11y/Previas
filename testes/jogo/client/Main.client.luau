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
local travado = 0 -- até quando o lançamento prende o personagem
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
		task.delay(0.06, function()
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
	if not h or not r or not ficha or agora < proximoGolpe or agora < travado or Roleta.girando then return end
	combo = if agora - ultimoGolpe < 1.2 then combo % 3 + 1 else 1
	ultimoGolpe = agora
	proximoGolpe = agora + (if combo == 3 then 0.69 else 0.38)
	mirar(r, 15)
	enviar("ataque")
	Personagem.tocar(eu, "ataque" .. combo)
	local n, cor = combo, corDe(eu)
	-- o passo à frente sai junto com o quadro de impacto
	task.delay(if n == 3 then 0.2 else 0.11, function()
		if r.Parent and os.clock() >= travado then r.AssemblyLinearVelocity += r.CFrame.LookVector * (if n == 3 then 34 else 20) end
	end)
	task.delay(if n == 3 then 0.21 else 0.12, function()
		if r.Parent then efeitoGolpe(r, n, cor) end
	end)
end
local function impulso(r: BasePart, d: Vector3, vel: number, t: number)
	local a = Instance.new("Attachment")
	a.Parent = r
	local v = Instance.new("LinearVelocity")
	v.Attachment0 = a
	v.MaxForce = 1e6
	v.ForceLimitsEnabled = true
	v.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	v.PrimaryTangentAxis = V3(1, 0, 0)
	v.SecondaryTangentAxis = V3(0, 0, 1)
	v.PlaneVelocity = Vector2.new(d.X, d.Z) * vel
	v.Parent = r
	task.delay(t, function()
		v:Destroy()
		a:Destroy()
		if r.Parent then r.AssemblyLinearVelocity = r.AssemblyLinearVelocity * V3(0.25, 1, 0.25) end
	end)
end
local function esquivar()
	local h, r = corpo(eu)
	local agora = os.clock()
	if not h or not r or agora - ultimaEsquiva < 1.15 or agora < travado then return end
	ultimaEsquiva = agora
	enviar("esquiva")
	Interface.recarga("esquiva", 1.15)
	Personagem.tocar(eu, "esquiva")
	local d = if h.MoveDirection.Magnitude > 0.1 then h.MoveDirection.Unit else r.CFrame.LookVector
	r.CFrame = CFrame.lookAt(r.Position, r.Position + V3(d.X, 0, d.Z))
	impulso(r, d, 66, 0.26)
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
	elseif id == "poderes" then
		Interface.npc("poderes")
	else
		local slot = tonumber(string.sub(id, 2)) or 1
		local h, r = corpo(eu)
		local p = Interface.poder(slot)
		if not h or not r or not p or Roleta.girando or os.clock() < travado then return end
		if not Interface.pronto(id) then return end
		mirar(r, if p.alcance > 0 then p.alcance + 8 else p.raio + 6)
		-- sem saída até o golpe: é o risco de usar o poder
		travado = os.clock() + p.trava
		proximoGolpe = math.max(proximoGolpe, travado)
		ultimoGolpe = os.clock()
		Personagem.tocar(eu, p.clipe)
		Efeitos.som("grave", 1.5, r.Position)
		enviar("habilidade", slot)
		if p.forma == "avanco" then
			local d = (r.CFrame.LookVector * V3(1, 0, 1)).Unit
			task.delay(p.atraso, function()
				if not r.Parent or h.Health <= 0 then return end
				impulso(r, d, p.alcance / 0.24, 0.24)
				local cor = corDe(eu)
				for k = 0, 4 do task.delay(k * 0.05, function() if r.Parent and r.Parent:IsA("Model") then Efeitos.fantasma(r.Parent, cor) end end) end
			end)
		end
	end
end

local TECLAS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.Q] = "esquiva", [Enum.KeyCode.E] = "h1", [Enum.KeyCode.R] = "h2", [Enum.KeyCode.F] = "h3", [Enum.KeyCode.One] = "h1", [Enum.KeyCode.Two] = "h2", [Enum.KeyCode.Three] = "h3", [Enum.KeyCode.K] = "poderes", [Enum.KeyCode.G] = "pocao",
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
		Efeitos.tremer(if d.crit then 0.65 else 0.36)
		Personagem.pausar(eu, if d.crit then 0.09 else 0.05)
		Interface.sequencia(d.dano)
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
-- marca final própria de cada raça
local function assinatura(raca: any, pos: Vector3, raio: number, forca: number)
	local id = raca.id
	if id == "demonio" or id == "dragao" or id == "goblin" then
		for i = 1, 6 do
			local a = i / 6 * math.pi * 2
			Efeitos.jato(pos + V3(math.cos(a), 0.15, math.sin(a)) * raio * 0.5, { cor = raca.cor, cor2 = raca.cor2, n = math.floor(9 * forca), tam = 3.4 * forca, vel = 30, vida = 0.9, tex = "fogo", grav = 16 })
		end
	elseif id == "vampiro" or id == "lobisomem" then
		Efeitos.jato(pos + V3(0, 1, 0), { cor = Color3.fromRGB(140, 0, 24), cor2 = raca.cor, n = math.floor(30 * forca), tam = 1.2, vel = 46, vida = 0.8, grav = -60, brilho = 0.3 })
	elseif id == "elfo" then
		Efeitos.jato(pos + V3(0, 2, 0), { cor = raca.cor, cor2 = raca.cor2, n = math.floor(34 * forca), tam = 0.9, vel = 38, vida = 1.2, grav = 6 })
	elseif id == "celestial" or id == "humano" then
		Efeitos.pilar(pos, raio * 0.16, 46 * forca, raca.cor2, 0.6)
	else
		Efeitos.pedras(pos, raio, Color3.fromRGB(104, 90, 78), math.floor(8 * forca))
	end
end

local function explosao(raca: any, pos: Vector3, raio: number, vis: string, forca: number)
	local cor = raca.cor
	Efeitos.onda(pos, raio, cor, 0.5)
	if vis == "erupcao" then
		Efeitos.espinhos(pos, raio, if raca.id == "elfo" then Color3.fromRGB(86, 120, 60) elseif raca.id == "demonio" then cor else Color3.fromRGB(92, 82, 76), if raca.id == "demonio" then Enum.Material.Neon elseif raca.id == "elfo" then Enum.Material.Wood else Enum.Material.Slate, math.clamp(math.floor(raio * 0.8), 6, 18))
	elseif vis == "pilar" then
		Efeitos.pilar(pos, raio * 0.34, 80, cor, 0.8)
	elseif vis == "explode" then
		Efeitos.jato(pos + V3(0, 1, 0), { cor = Color3.fromRGB(255, 220, 130), cor2 = Color3.fromRGB(255, 80, 30), n = math.floor(26 * forca), tam = raio * 0.3, vel = raio * 3.4, vida = 0.7, tex = "fogo", grav = 8 })
		Efeitos.jato(pos + V3(0, 2, 0), { cor = Color3.fromRGB(60, 54, 54), n = 12, tam = raio * 0.4, vel = 14, vida = 1.4, tex = "fumaca", grav = 10, brilho = 0 })
	end
	Efeitos.clarao(pos + V3(0, 3, 0), raio * 1.4, cor, 0.35)
	assinatura(raca, pos, raio, forca)
	Efeitos.tremer(0.75 * forca, pos)
	Efeitos.som("explode", 0.9 / forca, pos)
end

function fx.poder(d)
	local j = Players:GetPlayerByUserId(d.quem)
	local raca, p = Config.RacaPorId[d.raca], Config.Poderes[d.raca][d.i]
	local _, r = corpo(j)
	if not j or not raca or not p or not r then return end
	local cor, cor2, ult = raca.cor, raca.cor2, d.i == 6
	if j ~= eu then Personagem.tocar(j, p.clipe) end
	local pe = r.Position - V3(0, 2.8, 0)
	-- preparo: runa no chão e energia sugada para o corpo
	Efeitos.runa(if p.forma == "frente" or p.forma == "chuva" then d.pos else pe, if p.forma == "area" or p.forma == "frente" or p.forma == "chuva" then p.raio else 5, cor, p.atraso)
	for i = 1, if ult then 16 else 7 do
		local a = i * 2.4
		local de = r.Position + V3(math.cos(a) * 9, (i % 4) * 1.6 - 1, math.sin(a) * 9)
		local s = Efeitos.peca(V3(0.16, 0.16, 2), CFrame.lookAt(de, r.Position), cor, 0.1, p.atraso + 0.1)
		Efeitos.anima(s, p.atraso, { CFrame = CFrame.lookAt(r.Position, r.Position + V3(0, 1, 0.1)), Size = V3(0.05, 0.05, 3.4) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
	end
	if ult then
		if j == eu then
			Interface.faixa(p.nome, raca.nome, cor, 1.1)
			Efeitos.zoom(-12)
		end
		if p.vis == "eclipse" then Efeitos.eclipse(d.pos, p.raio, cor, p.atraso) end
	end
	task.delay(p.atraso, function()
		if not r.Parent then return end
		if j == eu then
			Efeitos.zoom(if ult then 16 else 7)
			if ult then Efeitos.quadroImpacto(cor, 1) end
		end
		if p.forma == "cone" then
			for k = 0, p.golpes - 1 do
				task.delay(k * 0.16, function()
					if not r.Parent then return end
					local b = CFrame.lookAt(r.Position, r.Position + r.CFrame.LookVector * V3(1, 0, 1))
					if p.vis == "sopro" then
						Efeitos.jato((b * CFrame.new(0, 1, -2)).Position, { cor = Color3.fromRGB(255, 230, 140), cor2 = cor2, n = 20, tam = 4.4, vel = p.raio * 4.4, vida = 0.6, abre = 24, tex = "fogo", grav = 6 }, b.LookVector)
						Efeitos.som("explode", 1.4, r.Position)
					else -- três garras paralelas
						for g = -1, 1 do Efeitos.corte(b * CFrame.new(g * 0.5, g * 1.1 + 0.4, -1.4), if g == 0 then cor else cor2:Lerp(cor, 0.5), p.raio * (0.56 + k % 2 * 0.06), (if k % 2 == 0 then 22 else -22) + g * 5, if k % 2 == 0 then 1 else -1) end
						Efeitos.jato((b * CFrame.new(0, 0.5, -p.raio * 0.5)).Position, { cor = cor, cor2 = cor2, n = 16, tam = 1, vel = 40, vida = 0.4 }, b.LookVector)
						Efeitos.som("corte", 0.8 + k * 0.06, r.Position)
					end
					Efeitos.tremer(0.5, r.Position)
				end)
			end
		elseif p.forma == "area" then
			for k = 1, p.golpes do
				task.delay((k - 1) * 0.16, function()
					if r.Parent then explosao(raca, r.Position - V3(0, 2.8, 0), p.raio * (if p.golpes > 1 then 0.6 + 0.4 * k / p.golpes else 1), if k == p.golpes or p.vis == "erupcao" then p.vis else "", if ult then 1.5 else 1) end
				end)
			end
			if p.vis == "furacao" then Efeitos.furacao(pe, p.raio, cor, cor2, 1.25) end
			if p.clipe == "giro" then
				for k = 0, 2 do task.delay(k * 0.14, function() if r.Parent then Efeitos.corte(r.CFrame * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, k * 2.1, 0), cor, p.raio * 0.7, 6, 1) end end) end
			end
		elseif p.forma == "frente" then
			explosao(raca, d.pos, p.raio, if p.vis == "" then "pilar" else p.vis, if ult then 1.6 else 1.1)
		elseif p.forma == "projetil" then
			local t = p.alcance / 230
			Efeitos.orbe(r.Position + d.dir * 3, d.dir, p.alcance - 3, if p.vis == "lanca" then 1.6 else 2.6, t, cor, cor2, p.vis == "lanca" or p.vis == "")
			Efeitos.som("golpe", 0.8, r.Position)
			for k = 1, 5 do
				local q = Mapa.chao(r.Position.X + d.dir.X * p.alcance * k / 5, r.Position.Z + d.dir.Z * p.alcance * k / 5, 2.4)
				task.delay(t * k / 5, function() Efeitos.jato(q, { cor = cor, cor2 = cor2, n = 7, tam = 1, vel = 16, vida = 0.4 }) end)
				if k == 5 then task.delay(t, function() explosao(raca, q - V3(0, 2.4, 0), p.raio, p.vis, 0.9) end) end
			end
		elseif p.forma == "linha" then
			if p.vis == "raio" then
				Efeitos.raio(r.Position + d.dir * 3 + V3(0, 1, 0), d.dir, p.alcance, p.raio * 1.2, cor)
				Efeitos.quadroImpacto(cor, 0.8)
			end
			for k = 1, 6 do
				local q = Mapa.chao(r.Position.X + d.dir.X * p.alcance * k / 6, r.Position.Z + d.dir.Z * p.alcance * k / 6)
				task.delay(k * 0.045, function()
					if p.vis == "raio" then Efeitos.onda(q, p.raio * 0.8, cor, 0.4) else Efeitos.espinhos(q, p.raio * 0.8, Color3.fromRGB(92, 82, 76), Enum.Material.Slate, 5) end
					Efeitos.tremer(0.7, q)
				end)
			end
			Efeitos.som("explode", 0.7, r.Position)
		elseif p.forma == "avanco" then
			local fim = r.Position + d.dir * p.alcance
			Efeitos.raio(r.Position, d.dir, p.alcance, 2.2, cor)
			Efeitos.onda(pe, 8, cor, 0.35)
			Efeitos.som("saca", 0.9, r.Position)
			task.delay(0.2, function()
				Efeitos.corte(CFrame.lookAt(fim, fim + d.dir), cor, 7, 12, 1)
				assinatura(raca, Mapa.chao(fim.X, fim.Z), 8, 0.7)
			end)
		elseif p.forma == "chuva" then
			for k, q in d.pts do
				task.delay((k - 1) * 0.11, function()
					if p.vis == "morcego" then Efeitos.morcego(q, cor, k) elseif p.vis == "espada" or p.vis == "" then Efeitos.laminaCaindo(q, cor) elseif p.vis == "meteoro" then Efeitos.meteoro(q, 11, 0.12, cor) end
					Efeitos.onda(q, p.raio * 0.36, cor, 0.35)
					if p.vis == "erupcao" then Efeitos.pilar(q, 2.4, 26, cor, 0.5) end
					Efeitos.jato(q + V3(0, 1, 0), { cor = cor, cor2 = cor2, n = 9, tam = 1.5, vel = 26, vida = 0.5, tex = if p.vis == "meteoro" or p.vis == "erupcao" then "fogo" else "brilho" })
					Efeitos.tremer(0.4, q)
					Efeitos.som("estalo", 0.8 + k * 0.04, q)
				end)
			end
		else -- reforço: espiral que sobe e fica brilhando no corpo
			Efeitos.pilar(pe, 5, 34, cor, 0.7)
			Efeitos.onda(pe, 11, cor2, 0.5)
			Efeitos.som("saca", 0.7, r.Position)
			local e = Instance.new("ParticleEmitter")
			e.Texture = Efeitos.TEX.brilho
			e.Color = ColorSequence.new(cor, cor2)
			e.LightEmission = 1
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.9), NumberSequenceKeypoint.new(1, 0) })
			e.Lifetime = NumberRange.new(0.6, 1)
			e.Speed = NumberRange.new(2, 5)
			e.Acceleration = V3(0, 9, 0)
			e.Rate = 22
			e.Parent = r
			task.delay(math.max(5, p.dura), function() e.Enabled = false; task.wait(1.1); e:Destroy() end)
		end
	end)
end
function fx.recarga(d) Interface.recarga("h" .. d.i, d.t) end
function fx.reforco(d) Interface.reforco(d.icone, d.nome, d.t) end
function fx.pedra(d) if not Roleta.girando then Interface.npc("pedra:" .. d.id) end end
function fx.viagem(d)
	Interface.fechar()
	local _, r = corpo(eu)
	if r then Efeitos.pilar(r.Position - V3(0, 2.8, 0), 5, 70, Color3.fromRGB(150, 220, 255), 1.1) end
	Interface.faixa(d.nome, "Viagem concluída", Color3.fromRGB(170, 225, 255), 1.8)
end
function fx.bau(d)
	Efeitos.jato(d.pos, { cor = Color3.fromRGB(255, 220, 120), n = 40, tam = 0.9, vel = 26, vida = 1.2, grav = -10 })
	Efeitos.pilar(d.pos, 2.4, 26, Color3.fromRGB(255, 205, 100), 0.8)
	Efeitos.som("vitoria", 1.3, d.pos)
end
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
		local lista = ficha and Config.Poderes[ficha.raca]
		for _, h in lista or {} do
			if h.nivel == d.nivel then
				task.delay(2.4, function() Interface.faixa(h.icone .. " " .. h.nome, "Poder novo. Equipe em Poderes", corDe(eu)) end)
			end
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
tGuia.Font = Enum.Font.GothamBold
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

local movendo, correndo, base = 0, false, 70
RunService.RenderStepped:Connect(function(dt)
	Interface.quadro()
	if segurando then atacar() end
	local h, r = corpo(eu)
	local cam = workspace.CurrentCamera
	if not h or not r or not cam then return end
	if os.clock() < travado then r.AssemblyLinearVelocity *= V3(0, 1, 0) end
	-- corrida automática: andou um pouco sem lutar, corre
	if h.MoveDirection.Magnitude > 0.5 then movendo += dt else movendo = 0 end
	local quer = movendo > 0.7 and os.clock() - ultimoGolpe > 1.2
	if quer ~= correndo then
		correndo = quer
		enviar("correr", quer)
	end
	if cam.CameraType == Enum.CameraType.Custom then
		base += ((if correndo then 77 else 70) - base) * math.min(1, dt * 5)
		cam.FieldOfView = base + Efeitos.zoomAtual(dt)
	end
	local alvo = destino()
	guia.Enabled = alvo ~= nil and not Roleta.girando
	if alvo then
		ancora.WorldPosition = alvo
		local d = alvo - r.Position
		local dist = (d * V3(1, 0, 1)).Magnitude
		tGuia.Text = `▼\n{math.floor(dist / 3)} m`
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
Interface.faixa("Aurora desperta", "Construindo o mundo", Color3.fromRGB(222, 184, 112), 60)
Rede.Estado.OnClientEvent:Connect(function(f)
	ficha = f
	Interface.estado(f)
	Criaturas.marcas(f)
	if comecou then return end
	if f.raca == "" then
		if not corpo(eu) then return end
		comecou = true
		Interface.faixa("", "", BRANCO, 0)
		Interface.primeira(function() enviar("girar") end)
	elseif f.pendente ~= "" then
		comecou = true
		fx.roleta({ raca = f.pendente, primeira = false })
	else
		if not corpo(eu) then return end
		comecou = true
		Interface.faixa("Bem-vindo de volta", "Seus poderes ficam no botão à esquerda", BRANCO, 2.5)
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
