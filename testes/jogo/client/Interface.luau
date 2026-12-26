--!strict
-- Telas do jogo, pensadas primeiro para o celular deitado.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Efeitos = require(script.Parent.Efeitos)
local Interface = {}

local rgb = Color3.fromRGB
local FUNDO, OURO, CLARO, FRACO = rgb(20, 13, 19), rgb(222, 184, 112), rgb(242, 234, 226), rgb(176, 160, 168)
local CARTAO, APAGADO, SANGUE = rgb(38, 24, 34), rgb(72, 58, 68), rgb(178, 30, 52)
local GOTICO = Enum.Font.GrenzeGotisch
local VERDE, VERMELHO, AZUL = rgb(74, 150, 96), rgb(206, 44, 62), rgb(86, 122, 190)
local TITULO, TEXTO = Enum.Font.GothamBold, Enum.Font.GothamMedium

local gui = Instance.new("ScreenGui")
gui.Name = "RPG"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
Interface.gui = gui
local ficha: { [string]: any } = {}
local enviar: (string, any?) -> () = function() end

type P = { [string]: any }
local function criar(classe: string, pai: Instance?, props: P): any
	local o = Instance.new(classe) :: any
	for k, v in props do o[k] = v end
	o.Parent = pai
	return o
end
local function canto(o: Instance, r: number) criar("UICorner", o, { CornerRadius = UDim.new(0, r) }) end
local function borda(o: Instance, cor: Color3, g: number, t: number?): UIStroke
	return criar("UIStroke", o, { Color = cor, Thickness = g, Transparency = t or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function painel(pai: Instance?, tam: UDim2, pos: UDim2, ancora: Vector2, props: P?): Frame
	local f = criar("Frame", nil, { Size = tam, Position = pos, AnchorPoint = ancora, BackgroundColor3 = FUNDO, BackgroundTransparency = 0.18, BorderSizePixel = 0 })
	for k, v in props or {} do f[k] = v end
	canto(f, 8)
	f.Parent = pai
	return f
end
local function texto(pai: Instance?, t: string, tam: UDim2, pos: UDim2, letra: number, cor: Color3?, props: P?): TextLabel
	local l = criar("TextLabel", nil, { Text = t, Size = tam, Position = pos, TextSize = letra, TextColor3 = cor or CLARO, BackgroundTransparency = 1, Font = TEXTO, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, RichText = true })
	for k, v in props or {} do l[k] = v end
	l.Parent = pai
	return l
end
local function apertar(b: GuiObject)
	local e = b:FindFirstChildOfClass("UIScale") or criar("UIScale", b, {})
	e.Scale = 0.88
	Efeitos.anima(e, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end
local function botao(pai: Instance?, t: string, tam: UDim2, pos: UDim2, cor: Color3, ao: () -> ()): TextButton
	local b = criar("TextButton", nil, { Text = t, Size = tam, Position = pos, BackgroundColor3 = cor, Font = TITULO, TextSize = 17, TextColor3 = CLARO, AutoButtonColor = true, BorderSizePixel = 0, TextWrapped = true })
	canto(b, 6)
	borda(b, CLARO, 1, 0.8)
	criar("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(CLARO, rgb(196, 190, 210)) })
	b.Activated:Connect(function()
		apertar(b)
		Efeitos.som("tique")
		ao()
	end)
	b.Parent = pai
	return b
end
local function barra(pai: Instance, tam: UDim2, pos: UDim2, cor: Color3): (Frame, Frame)
	local f = criar("Frame", pai, { Size = tam, Position = pos, BackgroundColor3 = rgb(12, 10, 20), BorderSizePixel = 0 })
	canto(f, 8)
	local e = criar("Frame", f, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor, BorderSizePixel = 0 })
	canto(e, 8)
	criar("UIGradient", e, { Rotation = 90, Color = ColorSequence.new(CLARO, rgb(170, 165, 185)) })
	return f, e
end
local function milhar(n: number): string
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (r:gsub("^%.", ""))
end

local escala = criar("UIScale", gui, {})
local raiz = gui -- UIScale direto no ScreenGui não funciona em todos os aparelhos; os grupos abaixo usam a própria escala
escala:Destroy()
local grupos: { UIScale } = {}
local function grupo(tam: UDim2, pos: UDim2, ancora: Vector2): Frame
	local f = criar("Frame", raiz, { Size = tam, Position = pos, AnchorPoint = ancora, BackgroundTransparency = 1 })
	table.insert(grupos, criar("UIScale", f, {}))
	return f
end
local gAcao: Frame
local gMenu: Frame
local function ajustar()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	local e = math.clamp(math.min(v.X / 860, v.Y / 400), 0.68, 1.4)
	for _, g in grupos do g.Scale = e end
	if gMenu then gMenu.Position = UDim2.fromOffset(8, 12 + 96 * e) end
	-- desvia do botão de pular do Roblox (70 px no celular, 120 px no tablet)
	if gAcao and UIS.TouchEnabled then
		local grande = math.min(v.X, v.Y) > 500
		local lado, topo = if grande then 176 else 101, if grande then 216 else 96
		gAcao.Position = UDim2.new(1, -8 - math.max(0, lado - 8 - 105 * e), 1, -8 - math.max(0, topo - 8 - 139 * e))
	end
end

---------------------------------------------------------------- status
local gStatus = grupo(UDim2.fromOffset(250, 96), UDim2.fromOffset(8, 6), Vector2.zero)
local pStatus = painel(gStatus, UDim2.fromScale(1, 1), UDim2.new(), Vector2.zero)
local corRaca = borda(pStatus, OURO, 2)
local tNivel = texto(pStatus, "1", UDim2.fromOffset(44, 44), UDim2.fromOffset(8, 8), 22, OURO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = CARTAO })
canto(tNivel, 22)
local tRaca = texto(pStatus, "Sem raça", UDim2.fromOffset(186, 20), UDim2.fromOffset(60, 6), 16, CLARO, { Font = TITULO, TextTruncate = Enum.TextTruncate.AtEnd })
local fVida, eVida = barra(pStatus, UDim2.fromOffset(180, 16), UDim2.fromOffset(60, 28), VERMELHO)
local tVida = texto(fVida, "", UDim2.fromScale(1, 1), UDim2.new(), 12, CLARO, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
local _, eXp = barra(pStatus, UDim2.fromOffset(180, 7), UDim2.fromOffset(60, 48), AZUL)
local tOuro = texto(pStatus, "", UDim2.fromOffset(234, 28), UDim2.fromOffset(10, 62), 14, OURO)

gMenu = grupo(UDim2.fromOffset(150, 38), UDim2.fromOffset(8, 110), Vector2.zero)
local bPod = botao(gMenu, "📖 Poderes", UDim2.fromOffset(130, 36), UDim2.new(), CARTAO, function() Interface.npc("poderes") end)
bPod.TextSize = 15
local bDono = botao(gMenu, "🛠️ Testes", UDim2.fromOffset(130, 36), UDim2.fromOffset(136, 0), CARTAO, function() Interface.npc("dono") end)
bDono.TextSize = 15
bDono.Visible = false
local novidade = criar("Frame", bPod, { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(1, -8, 0, -4), BackgroundColor3 = SANGUE, BorderSizePixel = 0, Visible = false })
canto(novidade, 6)
local vistoNivel = 0

---------------------------------------------------------------- missão
local gMissao = grupo(UDim2.fromOffset(236, 96), UDim2.new(1, -8, 0, 6), Vector2.new(1, 0))
local pMissao = painel(gMissao, UDim2.fromScale(1, 1), UDim2.new(), Vector2.zero)
borda(pMissao, OURO, 1, 0.5)
local tMTit = texto(pMissao, "", UDim2.fromOffset(190, 20), UDim2.fromOffset(12, 6), 15, OURO, { Font = TITULO, TextTruncate = Enum.TextTruncate.AtEnd })
local tMObj = texto(pMissao, "", UDim2.fromOffset(212, 34), UDim2.fromOffset(12, 26), 13, CLARO, { TextWrapped = true })
local _, eMis = barra(pMissao, UDim2.fromOffset(212, 6), UDim2.fromOffset(12, 63), OURO)
local tCont = texto(pMissao, "", UDim2.fromOffset(212, 18), UDim2.fromOffset(12, 73), 12, FRACO, { TextTruncate = Enum.TextTruncate.AtEnd })
local seta = texto(pMissao, "▲", UDim2.fromOffset(24, 24), UDim2.new(1, -30, 0, 5), 18, OURO, { TextXAlignment = Enum.TextXAlignment.Center })

function Interface.bussola(graus: number?, metros: number)
	seta.Visible = graus ~= nil
	if graus then seta.Rotation = graus end
	Interface.distancia = metros
end
Interface.distancia = 0

---------------------------------------------------------------- chefe, região e avisos
local gChefe = grupo(UDim2.fromOffset(340, 44), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0))
gChefe.Visible = false
local tChefe = texto(gChefe, "", UDim2.new(1, 0, 0, 20), UDim2.new(), 16, CLARO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4 })
local fChefe, eChefe = barra(gChefe, UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 24), rgb(200, 50, 200))
borda(fChefe, OURO, 1.5)
function Interface.chefe(nome: string?, fracao: number)
	gChefe.Visible = nome ~= nil
	if nome then
		tChefe.Text = nome
		eChefe.Size = eChefe.Size:Lerp(UDim2.fromScale(math.clamp(fracao, 0, 1), 1), 0.25)
	end
end

local gFaixa = grupo(UDim2.fromOffset(520, 100), UDim2.fromScale(0.5, 0.3), Vector2.new(0.5, 0.5))
local tFaixa = texto(gFaixa, "", UDim2.new(1, 0, 0, 48), UDim2.new(), 40, CLARO, { Font = GOTICO, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, TextStrokeTransparency = 1 })
local tSub = texto(gFaixa, "", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 48), 18, OURO, { TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, TextStrokeTransparency = 1 })
local vezFaixa = 0
function Interface.faixa(a: string, b: string, cor: Color3, dur: number?)
	vezFaixa += 1
	local minha = vezFaixa
	tFaixa.Text, tSub.Text, tFaixa.TextColor3 = a, b, cor
	tFaixa.TextSize = 76
	Efeitos.anima(tFaixa, 0.35, { TextSize = 54, TextTransparency = 0, TextStrokeTransparency = 0.4 }, Enum.EasingStyle.Back)
	Efeitos.anima(tSub, 0.5, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
	task.delay(dur or 2.2, function()
		if minha ~= vezFaixa then return end
		Efeitos.anima(tFaixa, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 })
		Efeitos.anima(tSub, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 })
	end)
end

local gAvisos = grupo(UDim2.fromOffset(330, 130), UDim2.new(0.5, 0, 0, 62), Vector2.new(0.5, 0))
criar("UIListLayout", gAvisos, { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
local ordemAviso = 0
function Interface.aviso(t: string, cor: Color3?)
	ordemAviso += 1
	local l = texto(gAvisos, t, UDim2.fromOffset(330, 24), UDim2.new(), 14, cor or CLARO, { TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0.25, BackgroundColor3 = FUNDO, LayoutOrder = ordemAviso, Font = TITULO, TextWrapped = true })
	canto(l, 8)
	local todos: { TextLabel } = {}
	for _, c in gAvisos:GetChildren() do if c:IsA("TextLabel") then table.insert(todos, c) end end
	if #todos > 4 then
		table.sort(todos, function(a: TextLabel, b: TextLabel) return a.LayoutOrder < b.LayoutOrder end)
		todos[1]:Destroy()
	end
	task.delay(2.6, function()
		if not l.Parent then return end
		Efeitos.anima(l, 0.3, { TextTransparency = 1, BackgroundTransparency = 1 })
		task.wait(0.32)
		l:Destroy()
	end)
end

local dorTela = criar("Frame", gui, { Size = UDim2.new(1, 0, 1, 120), Position = UDim2.fromOffset(0, -60), BackgroundColor3 = rgb(200, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 0, Active = false })
function Interface.dor(forca: number)
	dorTela.BackgroundTransparency = 1 - math.clamp(forca, 0.12, 0.42)
	Efeitos.anima(dorTela, 0.45, { BackgroundTransparency = 1 })
end

---------------------------------------------------------------- botões de ação
gAcao = grupo(UDim2.fromOffset(350, 240), UDim2.new(1, -8, 1, -8), Vector2.new(1, 1))
type Btn = { b: TextButton, icone: TextLabel, sombra: Frame, corte: UIGradient, tempo: TextLabel, aro: UIStroke, ate: number, dur: number, preso: string }
local btns: { [string]: Btn } = {}
local function redondo(id: string, t: string, tecla: string, d: number, x: number, y: number, cor: Color3)
	local b = criar("TextButton", gAcao, { Name = id, Text = "", Size = UDim2.fromOffset(d, d), Position = UDim2.new(1, -x, 1, -y), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = cor, BackgroundTransparency = 0.08, AutoButtonColor = false, BorderSizePixel = 0 })
	criar("UICorner", b, { CornerRadius = UDim.new(1, 0) })
	criar("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(110, 92, 108)) })
	local aro = borda(b, OURO, 2, 0.15)
	local ic = texto(b, t, UDim2.fromScale(1, 1), UDim2.new(), math.floor(d * 0.46), CLARO, { Name = "Icone", Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center })
	-- a sombra desce como um relógio de areia e revela o botão
	local s = criar("Frame", b, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(8, 4, 8), BorderSizePixel = 0, Visible = false, ZIndex = 2 })
	criar("UICorner", s, { CornerRadius = UDim.new(1, 0) })
	local g = criar("UIGradient", s, { Rotation = 90 })
	local tp = texto(b, "", UDim2.fromScale(1, 1), UDim2.new(), math.floor(d * 0.32), CLARO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, TextStrokeTransparency = 0.4 })
	if UIS.KeyboardEnabled and tecla ~= "" then
		local k = texto(b, tecla, UDim2.fromOffset(20, 16), UDim2.new(0.5, -10, 1, -9), 11, FUNDO, { TextXAlignment = Enum.TextXAlignment.Center, Font = TITULO, BackgroundTransparency = 0, BackgroundColor3 = OURO, ZIndex = 4 })
		canto(k, 4)
	end
	btns[id] = { b = b, icone = ic, sombra = s, corte = g, tempo = tp, aro = aro, ate = 0, dur = 1, preso = "" }
end
-- arco de combate: ataque grande, três poderes em volta. O canto do pulo fica livre
redondo("ataque", "⚔️", "", 90, 150, 53, SANGUE)
redondo("h1", "", "E", 66, 240, 112, CARTAO)
redondo("h2", "", "R", 66, 168, 156, CARTAO)
redondo("h3", "", "F", 66, 82, 172, CARTAO)
redondo("esquiva", "💨", "Q", 52, 240, 34, rgb(58, 66, 96))
redondo("pocao", "🧪", "G", 46, 312, 78, rgb(48, 86, 62))
local qtdPocao = texto(btns.pocao.b, "", UDim2.fromOffset(20, 18), UDim2.new(1, -14, 0, -4), 12, CLARO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = SANGUE, ZIndex = 4 })
canto(qtdPocao, 9)

function Interface.poder(slot: number): any
	if not ficha.raca or ficha.raca == "" then return nil end
	local i = Regras.barra(ficha.slots, ficha.raca)[slot]
	local p = Config.Poderes[ficha.raca][i]
	return if p and ficha.nivel >= p.nivel then p else nil
end
local prontoEm: { [string]: number } = {} -- recarga segue o poder, mesmo se mudar de espaço
function Interface.recarga(id: string, t: number)
	local b = btns[id]
	if not b then return end
	b.ate, b.dur = os.clock() + t, t
	local n = tonumber(string.sub(id, 2))
	local p = if n then Interface.poder(n) else nil
	if p then prontoEm[p.nome] = b.ate end
end
function Interface.pronto(id: string): boolean
	local b = btns[id]
	return b ~= nil and os.clock() >= b.ate and b.preso == ""
end
local function atualizarBarra()
	local barraP = Regras.barra(ficha.slots, ficha.raca)
	local lista = Config.Poderes[ficha.raca]
	local r = Config.RacaPorId[ficha.raca]
	for n = 1, Config.SLOTS do
		local b = btns["h" .. n]
		local p = lista and lista[barraP[n]]
		if p then
			b.icone.Text = p.icone
			b.preso = if ficha.nivel >= p.nivel then "" else "Nv " .. p.nivel
			b.ate, b.dur = prontoEm[p.nome] or 0, p.recarga
			b.aro.Color = if r then r.cor:Lerp(OURO, 0.3) else OURO
		else
			b.icone.Text, b.preso, b.ate = "＋", "", 0
			b.aro.Color = APAGADO
		end
	end
	qtdPocao.Text = tostring(ficha.pocoes)
end
function Interface.ligarBotoes(ao: (string) -> ())
	for id, b in btns do
		-- toque responde no aperto, sem esperar soltar
		b.b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				apertar(b.b)
				ao(id)
			end
		end)
	end
end
local function atualizarBotoes()
	local agora = os.clock()
	for _, b in btns do
		local falta = b.ate - agora
		local preso = b.preso ~= ""
		b.sombra.Visible = falta > 0 or preso
		if preso then
			b.corte.Transparency = NumberSequence.new(0.25)
			b.tempo.Text = b.preso
		elseif falta > 0 then
			local q = math.clamp(1 - falta / b.dur, 0.001, 0.989)
			b.corte.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(q, 1), NumberSequenceKeypoint.new(q + 0.01, 0.28), NumberSequenceKeypoint.new(1, 0.28) })
			b.tempo.Text = if falta < 1 then string.format("%.1f", falta) else tostring(math.ceil(falta))
		else
			if b.tempo.Text ~= "" then apertar(b.b) end -- pulso quando o poder volta
			b.tempo.Text = ""
		end
	end
end

-- contador de sequência e reforço ativo
local gSeq = grupo(UDim2.fromOffset(150, 74), UDim2.new(1, -16, 0.36, 0), Vector2.new(1, 0.5))
local tSeq = texto(gSeq, "", UDim2.new(1, 0, 0, 46), UDim2.new(), 46, OURO, { Font = GOTICO, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.5 })
local tSoma = texto(gSeq, "", UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 46), 14, CLARO, { TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.5 })
local seqN, seqSoma, seqEm = 0, 0, 0
function Interface.sequencia(dano: number)
	local agora = os.clock()
	if agora - seqEm > 2.2 then seqN, seqSoma = 0, 0 end
	seqN += 1
	seqSoma += dano
	seqEm = agora
	if seqN < 3 then return end
	tSeq.Text, tSoma.Text = seqN .. " golpes", milhar(seqSoma) .. " de dano"
	tSeq.TextSize = 56
	Efeitos.anima(tSeq, 0.14, { TextSize = 42 })
end
local pRef = painel(gui, UDim2.fromOffset(170, 26), UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1), { Visible = false })
borda(pRef, OURO, 1, 0.4)
local tRef = texto(pRef, "", UDim2.fromScale(1, 1), UDim2.new(), 13, CLARO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
local eRef = criar("Frame", pRef, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = SANGUE, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 1 })
canto(eRef, 8)
local refFim = 0
function Interface.reforco(icone: string, nome: string, t: number)
	refFim = os.clock() + t
	tRef.Text = icone .. " " .. nome
	pRef.Visible = true
	eRef.Size = UDim2.fromScale(1, 1)
	Efeitos.anima(eRef, t, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
end

---------------------------------------------------------------- janela central
local fundoJanela = criar("TextButton", gui, { Size = UDim2.new(1, 0, 1, 120), Position = UDim2.fromOffset(0, -60), BackgroundColor3 = rgb(6, 4, 14), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 20 })
local gJanela = grupo(UDim2.fromOffset(540, 330), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
gJanela.ZIndex = 21
gJanela.Visible = false
local pJanela = painel(gJanela, UDim2.fromScale(1, 1), UDim2.new(), Vector2.zero, { BackgroundTransparency = 0.04 })
local bordaJanela = borda(pJanela, OURO, 2)
local corpoJanela = criar("Frame", pJanela, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
Interface.npcAberto = ""
local podeFechar = true

local function fechar()
	podeFechar = true
	Interface.npcAberto = ""
	gJanela.Visible = false
	fundoJanela.Visible = false
end
-- pedidos de fora não derrubam a janela da roleta, que exige uma resposta
function Interface.fechar()
	if podeFechar then fechar() end
end
fundoJanela.Activated:Connect(function() if podeFechar then fechar() end end)

local function abrir(titulo: string, cor: Color3, comX: boolean): Frame
	local nova = not gJanela.Visible
	corpoJanela:ClearAllChildren()
	podeFechar = comX
	bordaJanela.Color = cor
	texto(corpoJanela, titulo, UDim2.new(1, -80, 0, 36), UDim2.fromOffset(20, 8), 34, cor, { Font = GOTICO, TextTruncate = Enum.TextTruncate.AtEnd })
	if comX then botao(corpoJanela, "X", UDim2.fromOffset(40, 36), UDim2.new(1, -50, 0, 10), rgb(110, 60, 80), fechar) end
	gJanela.Visible, fundoJanela.Visible = true, true
	if nova then
		pJanela.Position = UDim2.fromOffset(0, 46)
		Efeitos.anima(pJanela, 0.28, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	end
	return corpoJanela
end

local function nomeNpc(id: string): string
	for _, n in Config.NPCs do if n.id == id then return n.nome end end
	return id
end

local function blocoMissao(c: Frame, npc: string, y: number): boolean
	local m = Config.Missoes[ficha.missao]
	if not m or m.npc ~= npc or ficha.mEstado == "ativa" then return false end
	local nova = ficha.mEstado == "nova"
	local p = painel(c, UDim2.fromOffset(500, 168), UDim2.fromOffset(20, y), Vector2.zero, { BackgroundColor3 = CARTAO, BackgroundTransparency = 0 })
	texto(p, m.titulo, UDim2.fromOffset(330, 24), UDim2.fromOffset(14, 8), 18, OURO, { Font = TITULO })
	texto(p, `Nível indicado: {m.nivel}`, UDim2.fromOffset(140, 24), UDim2.fromOffset(346, 8), 13, if ficha.nivel >= m.nivel then VERDE else VERMELHO, { TextXAlignment = Enum.TextXAlignment.Right })
	texto(p, if nova then m.fala else m.fim, UDim2.fromOffset(472, 74), UDim2.fromOffset(14, 34), 15, CLARO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	texto(p, `+{milhar(m.xp)} XP   +{milhar(m.ouro)} ouro{if m.giros > 0 then `   +{m.giros} giro{if m.giros > 1 then "s" else ""}` else ""}`, UDim2.fromOffset(300, 40), UDim2.fromOffset(14, 118), 14, OURO)
	botao(p, if nova then "Aceitar" else "Receber", UDim2.fromOffset(150, 42), UDim2.fromOffset(336, 116), if nova then VERDE else AZUL, function()
		enviar(if nova then "aceitar" else "entregar", npc)
		fechar()
	end)
	return true
end

local PAPO: { [string]: string } = {
	lyra = "O vento mudou de lado hoje. Fique atento ao marcador dourado: ele mostra seu caminho.",
	bren = "Se o chão ficar vermelho, use a esquiva. Coragem não para meteoro.",
}

local rolagem = Vector2.zero -- a lista não volta ao topo a cada compra
local function lojaArmas(c: Frame, y: number)
	local l = criar("ScrollingFrame", c, { Size = UDim2.fromOffset(504, 316 - y), Position = UDim2.fromOffset(20, y), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, CanvasSize = UDim2.fromOffset(0, (#Config.Armas + 1) * 54), CanvasPosition = rolagem })
	l:GetPropertyChangedSignal("CanvasPosition"):Connect(function() if l.Parent then rolagem = l.CanvasPosition end end)
	criar("UIListLayout", l, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local function linha(ordem: number, nome: string, det: string, cor: Color3, bt: string, corB: Color3, ao: (() -> ())?)
		local p = painel(l, UDim2.new(1, -10, 0, 48), UDim2.new(), Vector2.zero, { BackgroundColor3 = CARTAO, BackgroundTransparency = 0, LayoutOrder = ordem })
		local s = criar("Frame", p, { Size = UDim2.fromOffset(6, 32), Position = UDim2.fromOffset(10, 8), BackgroundColor3 = cor, BorderSizePixel = 0 })
		canto(s, 3)
		texto(p, nome, UDim2.fromOffset(300, 22), UDim2.fromOffset(26, 4), 16, CLARO, { Font = TITULO })
		texto(p, det, UDim2.fromOffset(300, 18), UDim2.fromOffset(26, 25), 13, FRACO)
		botao(p, bt, UDim2.fromOffset(128, 36), UDim2.new(1, -136, 0, 6), corB, ao or function() end).TextSize = 14
	end
	linha(0, "Poção de vida", `Cura 45%. Você tem {ficha.pocoes} de {Config.MAX_POCOES}`, VERDE, `{Config.PRECO_POCAO} ouro`, if ficha.ouro >= Config.PRECO_POCAO then VERDE else APAGADO, function() enviar("comprarPocao") end)
	for i, a in Config.Armas do
		local tem = ficha.armas[a.id]
		local usa = ficha.arma == a.id
		local da = ficha.nivel >= a.nivel and ficha.ouro >= a.preco
		linha(i, a.nome, `Dano +{a.dano}   Nível {a.nivel}`, a.cor, if usa then "Em uso" elseif tem then "Equipar" else `{milhar(a.preco)} ouro`,
			if usa then APAGADO elseif tem then AZUL elseif da then VERDE else APAGADO, function() if not usa then enviar("arma", a.id) end end)
	end
end

local function telaMira(c: Frame)
	local r = Config.RacaPorId[ficha.raca]
	if not r then return end
	local rank = ficha.ranks[r.id] or 0
	texto(c, `{r.nome} {string.rep("★", rank)}`, UDim2.fromOffset(250, 26), UDim2.fromOffset(20, 48), 20, r.cor, { Font = TITULO })
	texto(c, `{r.tier}. {r.passiva}\nVida x{string.format("%.2f", r.vida * (1 + rank * r.evo))}   Dano x{string.format("%.2f", r.dano * (1 + rank * r.evo))}\n6 poderes. O maior: {r.ult}`, UDim2.fromOffset(250, 66), UDim2.fromOffset(20, 76), 13, CLARO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	if rank < Config.RANK_MAX then
		local ess, ouro = Regras.custoDespertar(rank)
		local da = ficha.essencias >= ess and ficha.ouro >= ouro
		texto(c, `Despertar: +{math.floor(r.evo * 100 + 0.5)}% de vida e dano\nCusta {ess} essências (tem {ficha.essencias}) e {milhar(ouro)} ouro`, UDim2.fromOffset(250, 40), UDim2.fromOffset(20, 150), 13, FRACO, { TextWrapped = true })
		botao(c, "Despertar raça", UDim2.fromOffset(240, 42), UDim2.fromOffset(20, 194), if da then rgb(120, 58, 150) else APAGADO, function() enviar("despertar") end)
	else
		texto(c, "Despertar máximo alcançado", UDim2.fromOffset(250, 40), UDim2.fromOffset(20, 170), 15, OURO, { Font = TITULO })
	end
	local gratis = ficha.giros > 0
	botao(c, if gratis then `Girar roleta ({ficha.giros})` else `Girar por {Config.PRECO_GIRO} ouro`, UDim2.fromOffset(240, 50), UDim2.fromOffset(20, 250), if gratis or ficha.ouro >= Config.PRECO_GIRO then rgb(176, 122, 44) else APAGADO, function()
		if ficha.giros > 0 or ficha.ouro >= Config.PRECO_GIRO then fechar() end
		enviar("girar")
	end)
	texto(c, "Você escolhe se fica com a raça nova", UDim2.fromOffset(240, 18), UDim2.fromOffset(20, 302), 12, FRACO, { TextXAlignment = Enum.TextXAlignment.Center })
	local p = painel(c, UDim2.fromOffset(244, 264), UDim2.fromOffset(278, 52), Vector2.zero, { BackgroundColor3 = CARTAO, BackgroundTransparency = 0 })
	texto(p, "Chances reais", UDim2.fromOffset(200, 22), UDim2.fromOffset(12, 6), 15, OURO, { Font = TITULO })
	for i, x in Config.Racas do
		texto(p, x.nome, UDim2.fromOffset(150, 22), UDim2.fromOffset(12, 10 + i * 23), 14, x.cor:Lerp(CLARO, 0.25), { Font = TITULO })
		texto(p, (tostring(x.chance):gsub("%.", ",")) .. "%", UDim2.fromOffset(70, 22), UDim2.fromOffset(160, 10 + i * 23), 14, CLARO, { TextXAlignment = Enum.TextXAlignment.Right })
	end
end

local function telaContrato(c: Frame, y: number)
	local i = ficha.contrato
	local ct = Config.Contratos[i]
	local aceito = ct ~= nil
	if not ct then i = Regras.contratoPara(ficha.nivel); ct = Config.Contratos[i] end
	local xp, ouro = Regras.recompensaContrato(i)
	local feito = aceito and ficha.cProg >= ct.qtd
	texto(c, `Contrato: {ct.qtd}x {Config.Inimigos[ct.alvo].nome}{if aceito then `  ({ficha.cProg}/{ct.qtd})` else ""}`, UDim2.fromOffset(330, 24), UDim2.fromOffset(20, y), 15, CLARO, { Font = TITULO, TextTruncate = Enum.TextTruncate.AtEnd })
	texto(c, `+{milhar(xp)} XP   +{milhar(ouro)} ouro. Pode repetir quantas vezes quiser`, UDim2.fromOffset(340, 34), UDim2.fromOffset(20, y + 22), 13, OURO, { TextWrapped = true })
	botao(c, if feito then "Receber" elseif aceito then "Em andamento" else "Aceitar", UDim2.fromOffset(150, 42), UDim2.fromOffset(370, y + 6), if feito then AZUL elseif aceito then APAGADO else VERDE, function()
		if feito or not aceito then enviar("contrato") end
	end)
end

local selPoder = 1
local function telaPoderes(c: Frame)
	local lista = Config.Poderes[ficha.raca]
	local r = Config.RacaPorId[ficha.raca]
	if not lista or not r then return end
	local barraP = Regras.barra(ficha.slots, ficha.raca)
	for i, p in lista do
		local livre = ficha.nivel >= p.nivel
		local y = 50 + (i - 1) * 45
		local b = botao(c, "", UDim2.fromOffset(226, 40), UDim2.fromOffset(20, y), if i == selPoder then r.cor:Lerp(FUNDO, 0.55) else CARTAO, function()
			selPoder = i
			Interface.npc("poderes")
		end)
		texto(b, p.icone, UDim2.fromOffset(34, 40), UDim2.fromOffset(4, 0), 22, CLARO, { TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = if livre then 0 else 0.5 })
		texto(b, p.nome, UDim2.fromOffset(140, 22), UDim2.fromOffset(42, 3), 14, if livre then CLARO else FRACO, { Font = TITULO, TextTruncate = Enum.TextTruncate.AtEnd })
		texto(b, if livre then "Liberado" else "Nível " .. p.nivel, UDim2.fromOffset(120, 14), UDim2.fromOffset(42, 22), 11, if livre then OURO else FRACO)
		local onde = table.find(barraP, i)
		if onde and livre then
			local m = texto(b, tostring(onde), UDim2.fromOffset(22, 22), UDim2.new(1, -30, 0.5, -11), 13, FUNDO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = OURO })
			canto(m, 11)
		end
	end
	local p = lista[selPoder]
	local livre = ficha.nivel >= p.nivel
	local d = painel(c, UDim2.fromOffset(264, 266), UDim2.fromOffset(258, 50), Vector2.zero, { BackgroundColor3 = CARTAO, BackgroundTransparency = 0 })
	borda(d, r.cor, 1, 0.4)
	texto(d, p.icone, UDim2.fromOffset(52, 52), UDim2.fromOffset(10, 8), 38, CLARO, { TextXAlignment = Enum.TextXAlignment.Center })
	texto(d, p.nome, UDim2.fromOffset(186, 30), UDim2.fromOffset(68, 6), 24, r.cor:Lerp(CLARO, 0.4), { Font = GOTICO, TextScaled = false, TextTruncate = Enum.TextTruncate.AtEnd })
	texto(d, `Recarga {(tostring(p.recarga):gsub("%.", ","))} s{if p.mult > 0 then `   Dano {math.floor(p.mult * p.golpes * 100 + 0.5)}%` else ""}`, UDim2.fromOffset(186, 18), UDim2.fromOffset(68, 36), 12, FRACO)
	texto(d, p.desc, UDim2.fromOffset(240, 38), UDim2.fromOffset(12, 66), 14, CLARO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	local extra = {}
	if p.status ~= "" then table.insert(extra, Config.STATUS[p.status] .. " por " .. (tostring(p.dura):gsub("%.", ",")) .. " s") end
	if p.contra ~= "" then table.insert(extra, "+40% contra " .. string.lower(Config.STATUS[p.contra])) end
	if p.roubo > 0 then table.insert(extra, "Rouba " .. math.floor(p.roubo * 100 + 0.5) .. "% do dano em vida") end
	if p.intocavel > 0 then table.insert(extra, "Intocável durante o avanço") end
	texto(d, table.concat(extra, "\n"), UDim2.fromOffset(240, 50), UDim2.fromOffset(12, 108), 12, OURO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	texto(d, if livre then "Colocar na barra:" else `Libera no nível {p.nivel}`, UDim2.fromOffset(240, 18), UDim2.fromOffset(12, 164), 13, if livre then CLARO else SANGUE:Lerp(CLARO, 0.35), { Font = TITULO })
	for n = 1, Config.SLOTS do
		local q = lista[barraP[n]]
		local aqui = barraP[n] == selPoder
		local b = botao(d, "", UDim2.fromOffset(74, 68), UDim2.fromOffset(12 + (n - 1) * 82, 188), if aqui then rgb(150, 112, 50) elseif livre then SANGUE else APAGADO, function()
			if livre and not aqui then enviar("equipar", { slot = n, i = selPoder }) end
		end)
		texto(b, if q then q.icone else "＋", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 4), 26, CLARO, { TextXAlignment = Enum.TextXAlignment.Center })
		texto(b, "Espaço " .. n, UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 46), 11, CLARO, { TextXAlignment = Enum.TextXAlignment.Center })
	end
end

local function telaViagem(c: Frame, aqui: string)
	texto(c, "Toque nas pedras espalhadas pelo mundo para liberar novos destinos", UDim2.fromOffset(500, 22), UDim2.fromOffset(20, 46), 13, FRACO)
	for i, p in Config.Pedras do
		local tem, eu = ficha.pedras[p.id], p.id == aqui
		local x, y = (i - 1) % 2, (i - 1) // 2
		botao(c, if eu then p.nome .. "\n(você está aqui)" elseif tem then p.nome else "Ainda não encontrada", UDim2.fromOffset(244, 70), UDim2.fromOffset(20 + x * 256, 78 + y * 80), if eu then rgb(150, 112, 50) elseif tem then AZUL else APAGADO, function()
			if tem and not eu then enviar("viajar", p.id) end
		end).TextSize = 15
	end
end

-- painel de testes: o servidor recusa estes pedidos de qualquer conta que não seja a do dono
local abaDono = 1
local ABAS = { "Raça", "Nível e armas", "Lugares", "Missões" }
local function telaDono(c: Frame)
	local t = ficha.teste
	local function pedir(op: string, v: any)
		return function() enviar("dono", { op = op, v = v }) end
	end
	if not t then
		texto(c, "Liga uma ficha separada, com nível 40, todas as armas, todos os poderes, vida infinita e sem recarga.\n\nSeu progresso de verdade fica guardado e volta igual quando você desligar ou sair.", UDim2.fromOffset(500, 130), UDim2.fromOffset(20, 56), 16, CLARO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		botao(c, "Ligar modo de teste", UDim2.fromOffset(280, 56), UDim2.fromOffset(130, 220), VERDE, pedir("modo", true)).TextSize = 20
		return
	end
	for i, nome in ABAS do
		botao(c, nome, UDim2.fromOffset(120, 34), UDim2.fromOffset(20 + (i - 1) * 126, 50), if i == abaDono then SANGUE else CARTAO, function()
			abaDono = i
			Interface.npc("dono")
		end).TextSize = 14
	end
	local function grade(i: number, colunas: number, larg: number, alt: number, y: number): (UDim2, UDim2)
		return UDim2.fromOffset(larg, alt), UDim2.fromOffset(20 + ((i - 1) % colunas) * (larg + 6), y + ((i - 1) // colunas) * (alt + 6))
	end
	if abaDono == 1 then
		for i, r in Config.Racas do
			local tam, pos = grade(i, 5, 95, 52, 94)
			botao(c, r.nome, tam, pos, if ficha.raca == r.id then rgb(150, 112, 50) else r.cor:Lerp(FUNDO, 0.6), pedir("raca", r.id)).TextSize = 14
		end
		texto(c, "Despertar", UDim2.fromOffset(120, 24), UDim2.fromOffset(20, 214), 15, OURO, { Font = TITULO })
		for n = 0, Config.RANK_MAX do
			local tam, pos = grade(n + 1, 6, 78, 40, 240)
			botao(c, tostring(n), tam, pos, if (ficha.ranks[ficha.raca] or 0) == n then rgb(150, 112, 50) else CARTAO, pedir("rank", n))
		end
	elseif abaDono == 2 then
		for i, n in { 1, 4, 8, 13, 18, 24, 40 } do
			local tam, pos = grade(i, 7, 66, 38, 94)
			botao(c, "Nv " .. n, tam, pos, if ficha.nivel == n then rgb(150, 112, 50) else CARTAO, pedir("nivel", n)).TextSize = 14
		end
		for i, a in Config.Armas do
			local tam, pos = grade(i, 3, 163, 44, 142)
			botao(c, a.nome, tam, pos, if ficha.arma == a.id then rgb(150, 112, 50) else CARTAO, pedir("arma", a.id)).TextSize = 14
		end
		botao(c, if t.imortal then "Vida infinita: sim" else "Vida infinita: não", UDim2.fromOffset(247, 40), UDim2.fromOffset(20, 246), if t.imortal then VERDE else APAGADO, pedir("imortal", not t.imortal)).TextSize = 15
		botao(c, if t.semRecarga then "Sem recarga: sim" else "Sem recarga: não", UDim2.fromOffset(247, 40), UDim2.fromOffset(273, 246), if t.semRecarga then VERDE else APAGADO, pedir("semRecarga", not t.semRecarga)).TextSize = 15
	elseif abaDono == 3 then
		for i, a in Config.Acampamentos do
			local d = Config.Inimigos[a.tipo]
			local tam, pos = grade(i, 3, 163, 32, 94)
			botao(c, string.split(d.nome, ",")[1], tam, pos, if d.chefe then SANGUE else CARTAO, pedir("lugar", i)).TextSize = 13
		end
		local tam, pos = grade(15, 3, 163, 32, 94)
		botao(c, "Vila Aurora", tam, pos, AZUL, pedir("vila", true)).TextSize = 13
	else
		for i, m in Config.Missoes do
			local tam, pos = grade(i, 3, 163, 32, 94)
			botao(c, i .. ". " .. m.titulo, tam, pos, if ficha.missao == i then rgb(150, 112, 50) else CARTAO, pedir("missao", i)).TextSize = 12
		end
	end
	botao(c, "Desligar e voltar ao meu progresso", UDim2.fromOffset(500, 30), UDim2.fromOffset(20, 292), APAGADO, pedir("modo", false)).TextSize = 14
end

local verLoja = false
function Interface.npc(id: string)
	if not ficha.missao or not podeFechar then return end
	if id == "dono" then
		if ficha.raca == "" then return end
		Interface.npcAberto = id
		telaDono(abrir("Painel do Dono", OURO, true))
		return
	end
	if id == "poderes" or string.sub(id, 1, 6) == "pedra:" then
		if ficha.raca == "" then return end
		Interface.npcAberto = id
		if id == "poderes" then telaPoderes(abrir("Poderes", Config.RacaPorId[ficha.raca].cor:Lerp(CLARO, 0.35), true)) else telaViagem(abrir("Pedra de Viagem", rgb(160, 215, 245), true), string.sub(id, 7)) end
		return
	end
	if Interface.npcAberto ~= id then verLoja = false end
	Interface.npcAberto = id
	local c = abrir(nomeNpc(id), OURO, true)
	if id == "mira" then
		telaMira(c)
	elseif id == "kael" then
		if not verLoja and blocoMissao(c, id, 52) then
			botao(c, "Ver armas e poções", UDim2.fromOffset(240, 46), UDim2.fromOffset(20, 250), APAGADO, function()
				verLoja = true
				Interface.npc(id)
			end)
		else
			lojaArmas(c, 54)
		end
	elseif id == "orin" then
		if not blocoMissao(c, id, 52) then
			texto(c, "Monstro não falta. O que falta é gente com coragem. Quer trabalho?", UDim2.fromOffset(500, 60), UDim2.fromOffset(20, 60), 16, CLARO, { TextWrapped = true })
		end
		telaContrato(c, 246)
	elseif not blocoMissao(c, id, 52) then
		local m = Config.Missoes[ficha.missao]
		local t = if not m then "Você salvou Aurora. Descanse, ou peça mais trabalho ao Orin." elseif m.npc == id then `Ainda falta: {m.texto} ({ficha.mProg}/{m.qtd}).` else PAPO[id] or ""
		texto(c, t, UDim2.fromOffset(500, 90), UDim2.fromOffset(20, 60), 17, CLARO, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		botao(c, "Até logo", UDim2.fromOffset(160, 44), UDim2.fromOffset(360, 270), APAGADO, fechar)
	end
end

function Interface.primeira(aoGirar: () -> ())
	local c = abrir("Quem você vai ser?", OURO, false)
	texto(c, "Todo mundo que nasce em Aurora gira a roleta. Ela decide sua raça: pode sair um Goblin fraquinho ou um Celestial.", UDim2.fromOffset(500, 48), UDim2.fromOffset(20, 46), 15, CLARO, { TextWrapped = true })
	for i, r in Config.Racas do
		local x, y = (i - 1) % 5, (i - 1) // 5
		local p = painel(c, UDim2.fromOffset(94, 62), UDim2.fromOffset(20 + x * 101, 104 + y * 70), Vector2.zero, { BackgroundColor3 = r.cor:Lerp(FUNDO, 0.62), BackgroundTransparency = 0 })
		borda(p, r.cor, 1.5)
		texto(p, r.nome, UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 8), 14, CLARO, { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center })
		texto(p, (tostring(r.chance):gsub("%.", ",")) .. "%", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 32), 14, OURO, { TextXAlignment = Enum.TextXAlignment.Center })
	end
	botao(c, "Girar a roleta", UDim2.fromOffset(260, 56), UDim2.fromOffset(140, 256), rgb(176, 122, 44), function()
		fechar()
		aoGirar()
	end).TextSize = 22
end

function Interface.resultado(id: string, primeira: boolean, aoDecidir: (boolean) -> ())
	local r = Config.RacaPorId[id]
	local c = abrir(`{r.nome}!`, r.cor:Lerp(CLARO, 0.2), false)
	texto(c, `Raça {r.tier:lower()}, chance de {(tostring(r.chance):gsub("%.", ","))}%`, UDim2.fromOffset(500, 24), UDim2.fromOffset(20, 46), 16, OURO, { Font = TITULO })
	local rank = (ficha.ranks and ficha.ranks[id]) or 0
	local function medida(y: number, nome: string, v: number)
		texto(c, nome, UDim2.fromOffset(100, 22), UDim2.fromOffset(20, y), 15, CLARO, { Font = TITULO })
		local _, e = barra(c, UDim2.fromOffset(300, 14), UDim2.fromOffset(120, y + 4), r.cor)
		e.Size = UDim2.fromScale(0, 1)
		Efeitos.anima(e, 0.9, { Size = UDim2.fromScale(math.clamp(v / 3.6, 0.04, 1), 1) }, Enum.EasingStyle.Back)
		texto(c, `x{string.format("%.2f", v)}`, UDim2.fromOffset(80, 22), UDim2.fromOffset(434, y), 15, OURO, { Font = TITULO })
	end
	medida(82, "Vida", r.vida * (1 + rank * r.evo))
	medida(110, "Dano", r.dano * (1 + rank * r.evo))
	medida(138, "Velocidade", r.vel)
	texto(c, `{r.passiva}\n6 poderes próprios. O maior: {r.ult} (nível 24)\nCada despertar soma {math.floor(r.evo * 100 + 0.5)}% de vida e dano`, UDim2.fromOffset(500, 70), UDim2.fromOffset(20, 170), 15, CLARO, { TextWrapped = true })
	if primeira then
		botao(c, "Começar a aventura", UDim2.fromOffset(280, 54), UDim2.fromOffset(130, 258), VERDE, function() fechar(); aoDecidir(true) end).TextSize = 20
	else
		local velha = Config.RacaPorId[ficha.raca]
		botao(c, `Virar {r.nome}`, UDim2.fromOffset(235, 54), UDim2.fromOffset(20, 258), VERDE, function() fechar(); aoDecidir(true) end)
		botao(c, `Continuar {if velha then velha.nome else ""}`, UDim2.fromOffset(235, 54), UDim2.fromOffset(285, 258), APAGADO, function() fechar(); aoDecidir(false) end)
	end
end

function Interface.mostrarHud(sim: boolean)
	gStatus.Visible, gMissao.Visible, gAcao.Visible, gAvisos.Visible = sim, sim, sim, sim
	gMenu.Visible = sim
end

---------------------------------------------------------------- atualização
function Interface.estado(f: { [string]: any })
	ficha = f
	bDono.Visible = Players.LocalPlayer:GetAttribute("Dono") == true
	bDono.Text = if f.teste then "🛠️ Teste ligado" else "🛠️ Testes"
	bDono.BackgroundColor3 = if f.teste then rgb(150, 112, 50) else CARTAO
	local r = Config.RacaPorId[f.raca]
	tNivel.Text = tostring(f.nivel)
	if r then
		tRaca.Text = `{r.nome} {string.rep("★", f.ranks[r.id] or 0)}`
		tRaca.TextColor3 = r.cor:Lerp(CLARO, 0.35)
		corRaca.Color = r.cor
		atualizarBarra()
		for _, p in Config.Poderes[f.raca] do
			if vistoNivel > 0 and p.nivel > vistoNivel and p.nivel <= f.nivel then novidade.Visible = true end
		end
		vistoNivel = f.nivel
	end
	Efeitos.anima(eXp, 0.3, { Size = UDim2.fromScale(if f.nivel >= Config.NIVEL_MAX then 1 else math.clamp(f.xp / Regras.xpProximo(f.nivel), 0, 1), 1) })
	tOuro.Text = `{milhar(f.ouro)} ouro   <font color="#8CF0FF">{f.giros} giros</font>   <font color="#D7A0FF">{f.essencias} ess.</font>`
	local m = Config.Missoes[f.missao]
	if not m then
		tMTit.Text, tMObj.Text = "Lenda de Aurora", "Campanha completa. Faça contratos com Orin"
		eMis.Size = UDim2.fromScale(1, 1)
	else
		tMTit.Text = m.titulo
		tMObj.Text = if f.mEstado == "nova" then `Fale com {nomeNpc(m.npc)}` elseif f.mEstado == "pronta" then `Volte para {nomeNpc(m.npc)}` else `{m.texto} ({f.mProg}/{m.qtd})`
		Efeitos.anima(eMis, 0.25, { Size = UDim2.fromScale(if f.mEstado == "pronta" then 1 else f.mProg / m.qtd, 1) })
	end
	local ct = Config.Contratos[f.contrato]
	tCont.Text = if ct then `Contrato: {Config.Inimigos[ct.alvo].nome} {f.cProg}/{ct.qtd}` else ""
	-- loja e despertar abertos acompanham a ficha
	if gJanela.Visible and Interface.npcAberto ~= "" then Interface.npc(Interface.npcAberto) end
end

function Interface.quadro()
	atualizarBotoes()
	local agora = os.clock()
	if agora - seqEm > 2.2 and tSeq.Text ~= "" then tSeq.Text, tSoma.Text = "", "" end
	if pRef.Visible and agora > refFim then pRef.Visible = false end
	if Interface.npcAberto == "poderes" then novidade.Visible = false end
	local c = Players.LocalPlayer.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		eVida.Size = eVida.Size:Lerp(UDim2.fromScale(math.clamp(h.Health / math.max(1, h.MaxHealth), 0, 1), 1), 0.2)
		tVida.Text = `{milhar(math.max(0, h.Health))} / {milhar(h.MaxHealth)}`
	end
end

function Interface.iniciar(mandar: (string, any?) -> ())
	enviar = mandar
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, t in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.EmotesMenu } do
		pcall(function() StarterGui:SetCoreGuiEnabled(t, false) end)
	end
	ajustar()
	local cam = workspace.CurrentCamera
	if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar) end
	Interface.mostrarHud(false)
end

return Interface
