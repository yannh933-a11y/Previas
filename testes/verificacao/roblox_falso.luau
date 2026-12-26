-- Imitação mínima do Roblox para rodar o jogo inteiro fora dele, com relógio simulado.
local falso = {}
local agora = 1000
local floor, sqrt, sin, cos = math.floor, math.sqrt, math.sin, math.cos
local NAN = function(n) return n ~= n or n == math.huge or n == -math.huge end

---------------------------------------------------------------- Vector3
local V = {}
local vm = {}
local function v3(x, y, z)
	if NAN(x or 0) or NAN(y or 0) or NAN(z or 0) then error("Vector3 com NaN/inf", 2) end
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, vm)
end
vm.__index = function(t, k)
	if k == "Magnitude" then return sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2) end
	if k == "Unit" then
		local m = sqrt(t.X ^ 2 + t.Y ^ 2 + t.Z ^ 2)
		if m == 0 then error("Unit de vetor zero", 2) end
		return v3(t.X / m, t.Y / m, t.Z / m)
	end
	local f = V[k]
	if f == nil then error("Vector3." .. tostring(k), 2) end
	return f
end
function V.Dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
function V.Cross(a, b) return v3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
function V.Lerp(a, b, t) return a + (b - a) * t end
vm.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
vm.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
vm.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
vm.__mul = function(a, b)
	if type(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
vm.__div = function(a, b) return v3(a.X / b, a.Y / b, a.Z / b) end
vm.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
Vector3 = { new = v3, zero = v3(0, 0, 0), one = v3(1, 1, 1) }

---------------------------------------------------------------- CFrame
local cm = {}
local function cf(p, r) return setmetatable({ p = p, r = r }, cm) end
local ID = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mm(a, b)
	return {
		a[1] * b[1] + a[2] * b[4] + a[3] * b[7], a[1] * b[2] + a[2] * b[5] + a[3] * b[8], a[1] * b[3] + a[2] * b[6] + a[3] * b[9],
		a[4] * b[1] + a[5] * b[4] + a[6] * b[7], a[4] * b[2] + a[5] * b[5] + a[6] * b[8], a[4] * b[3] + a[5] * b[6] + a[6] * b[9],
		a[7] * b[1] + a[8] * b[4] + a[9] * b[7], a[7] * b[2] + a[8] * b[5] + a[9] * b[8], a[7] * b[3] + a[8] * b[6] + a[9] * b[9],
	}
end
local function mv(r, v) return v3(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
local function dir(x, y, z) return { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z } end
local C = {}
function C.Lerp(a, b, t)
	local x = v3(a.r[1], a.r[4], a.r[7]):Lerp(v3(b.r[1], b.r[4], b.r[7]), t)
	local y = v3(a.r[2], a.r[5], a.r[8]):Lerp(v3(b.r[2], b.r[5], b.r[8]), t)
	if x.Magnitude < 1e-3 or y.Magnitude < 1e-3 then return b end
	x = x.Unit
	local z = x:Cross(y)
	if z.Magnitude < 1e-3 then return b end
	z = z.Unit
	return cf(a.p:Lerp(b.p, t), dir(x, z:Cross(x), z))
end
function C.Inverse(a)
	local r = a.r
	local t = { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] }
	return cf(-mv(t, a.p), t)
end
cm.__index = function(t, k)
	if k == "Position" then return t.p end
	if k == "Rotation" then return cf(v3(), t.r) end
	local r = t.r
	if k == "LookVector" then return v3(-r[3], -r[6], -r[9]) end
	if k == "RightVector" then return v3(r[1], r[4], r[7]) end
	if k == "UpVector" then return v3(r[2], r[5], r[8]) end
	if C[k] then return C[k] end
	error("CFrame." .. tostring(k), 2)
end
cm.__mul = function(a, b)
	if getmetatable(b) == vm then return mv(a.r, b) + a.p end
	return cf(mv(a.r, b.p) + a.p, mm(a.r, b.r))
end
cm.__add = function(a, b) return cf(a.p + b, a.r) end
CFrame = { identity = cf(v3(), ID) }
function CFrame.new(x, y, z)
	if type(x) == "table" then return cf(x, ID) end
	return cf(v3(x, y, z), ID)
end
function CFrame.Angles(x, y, z)
	if NAN(x) or NAN(y) or NAN(z) then error("ângulo NaN", 2) end
	local cx, sx, cy, sy, cz, sz = cos(x), sin(x), cos(y), sin(y), cos(z), sin(z)
	return cf(v3(), mm(mm({ 1, 0, 0, 0, cx, -sx, 0, sx, cx }, { cy, 0, sy, 0, 1, 0, -sy, 0, cy }), { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }))
end
function CFrame.fromMatrix(p, x, y, z)
	z = z or x:Cross(y)
	assert(math.abs(x:Cross(y):Dot(z) - 1) < 0.01, "matriz não é rotação válida")
	return cf(p, dir(x, y, z))
end
function CFrame.lookAt(a, b)
	local d = b - a
	if d.Magnitude < 1e-6 then error("lookAt no mesmo ponto", 2) end
	local z = -d.Unit
	local x = v3(0, 1, 0):Cross(z)
	x = if x.Magnitude < 1e-4 then v3(1, 0, 0) else x.Unit
	return cf(a, dir(x, z:Cross(x), z))
end

---------------------------------------------------------------- outros tipos
local km = {}
km.__index = { Lerp = function(a, b, t) return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end, ToHex = function() return "FFFFFF" end }
Color3 = { new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, km) end, fromHSV = function(h, s, v) return Color3.new(v, v * (1 - s), h) end }
Color3.fromRGB = function(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end
UDim = { new = function(s, o) return { Scale = s, Offset = o } end }
local um = { __index = { Lerp = function(a, b, t) return b end } }
UDim2 = { new = function(a, b, c, d) return setmetatable({ a or 0, b or 0, c or 0, d or 0 }, um) end }
UDim2.fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end
UDim2.fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end
Vector2 = { new = function(x, y) return setmetatable({ X = x, Y = y }, { __mul = function(a, b) return Vector2.new(a.X * b, a.Y * b) end }) end }
Vector2.zero = Vector2.new(0, 0)
NumberRange = { new = function(a, b) assert(a <= (b or a), "NumberRange invertido") return { Min = a, Max = b or a } end }
NumberSequenceKeypoint = { new = function(t, v) assert(t >= 0 and t <= 1, "tempo de NumberSequence fora") return { Time = t, Value = v } end }
NumberSequence = { new = function(a, b)
	if type(a) == "table" then
		assert(#a >= 2 and a[1].Time == 0 and a[#a].Time == 1, "NumberSequence precisa ir de 0 a 1")
		for i = 2, #a do assert(a[i].Time >= a[i - 1].Time, "NumberSequence fora de ordem") end
	end
	return { a, b }
end }
ColorSequence = { new = function(a, b) assert(a) return { a, b } end }
TweenInfo = { new = function(...) return { ... } end }
Region3 = { new = function(a, b) return { a = a, b = b } end }
Enum = setmetatable({}, { __index = function(t, k)
	local e = setmetatable({}, { __index = function(q, n) local i = { Name = n, Value = 100, EnumType = k } rawset(q, n, i) return i end })
	rawset(t, k, e)
	return e
end })
local semente = 12345
Random = { new = function(s)
	local x = s or semente
	semente += 7919
	local function prox() x = (x * 16807 + 11) % 2147483647 return x / 2147483647 end
	return { NextNumber = function(_, a, b) return if a then a + (b - a) * prox() else prox() end, NextInteger = function(_, a, b) return floor(a + prox() * (b - a + 0.999999)) end }
end }

---------------------------------------------------------------- tarefas
local fila = {}
falso.erros = {}
local function rodar(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then
		local m = tostring(e) .. "\n" .. debug.traceback(co)
		if not falso.erros[m] then falso.erros[m] = 0; table.insert(falso.erros, m) print("  erro: " .. string.sub(m, 1, 600)) end
		falso.erros[m] += 1
	end
end
local relogio = os.time
os = { clock = function() return agora end, time = function() return floor(agora) + 1.7e9 end }
task = {
	spawn = function(f, ...) local co = if type(f) == "function" then coroutine.create(f) else f rodar(co, ...) return co end,
	delay = function(t, f, ...) table.insert(fila, { t = agora + (t or 0), co = coroutine.create(f), a = { ... } }) end,
	wait = function(t) local co = coroutine.running() table.insert(fila, { t = agora + math.max(t or 0, 0.016), co = co, a = { t } }) return coroutine.yield() end,
}
task.defer = function(f, ...) task.delay(0, f, ...) end
function falso.tempo() return agora end
function falso.passo(dt)
	agora += dt
	local vai, fica = {}, {}
	for _, x in fila do table.insert(if x.t <= agora then vai else fica, x) end
	fila = fica
	table.sort(vai, function(a, b) return a.t < b.t end)
	for _, x in vai do rodar(x.co, unpack(x.a)) end
end
function warn(...) print("[warn]", ...) table.insert(falso.erros, "warn: " .. tostring((...))) end

---------------------------------------------------------------- instâncias
local function sinal()
	local s = { l = {} }
	function s:Connect(f)
		local c = { Connected = true }
		function c.Disconnect(x) x.Connected = false; local i = table.find(s.l, c) if i then table.remove(s.l, i) end end
		c.f = f
		table.insert(s.l, c)
		return c
	end
	function s:Once(f) local c c = s:Connect(function(...) c:Disconnect() f(...) end) return c end
	function s:Wait() local co = coroutine.running() s:Once(function(...) rodar(co, ...) end) return coroutine.yield() end
	function s:Fire(...) for _, c in table.clone(s.l) do if c.Connected then task.spawn(c.f, ...) end end end
	return s
end
falso.sinal = sinal
local EVENTOS = {}
for e in string.gmatch("ChildAdded ChildRemoved Triggered Activated InputBegan InputEnded OnServerEvent OnClientEvent PlayerAdded PlayerRemoving CharacterAdded Died RenderStepped Heartbeat PreSimulation Loaded Changed", "%S+") do EVENTOS[e] = true end
local HERDA = { Part = "BasePart", WedgePart = "BasePart", SpawnLocation = "BasePart", Folder = "Folder", TextLabel = "GuiObject", TextButton = "GuiObject", Frame = "GuiObject", ScrollingFrame = "GuiObject" }
local im, metodos = {}, {}
local todas = 0
local function novo(classe)
	todas += 1
	local o = { ClassName = classe, Name = classe, _f = {}, _p = {}, _a = {}, _s = {}, _as = {}, _morto = false }
	if HERDA[classe] == "BasePart" then
		o._p = { CFrame = CFrame.identity, Size = v3(4, 1, 2), Transparency = 0, Color = Color3.new(), Material = Enum.Material.Plastic, AssemblyLinearVelocity = v3(), Orientation = v3(), Anchored = false }
	end
	return setmetatable(o, im)
end
local PADRAO = { Contrast = 0, Saturation = 0, Cover = 0.5, TextSize = 14, TintColor = Color3.new(), TextTransparency = 0, TextStrokeTransparency = 0, TextSize = 14, StudsOffsetWorldSpace = v3(), Transparency = 0, Enabled = true, Visible = true, LayoutOrder = 0, Text = "", Size = UDim2.new(), Scale = 1, BackgroundTransparency = 0, Transform = CFrame.identity, C0 = CFrame.identity, FieldOfView = 70, Brightness = 1, Volume = 1 }
im.__index = function(o, k)
	if k == "Parent" then return rawget(o, "_pai") end
	local p = rawget(o, "_p")[k]
	if p ~= nil then return p end
	if metodos[k] then return metodos[k] end
	if EVENTOS[k] then local s = o._s[k] if not s then s = sinal() o._s[k] = s end return s end
	if k == "Position" and HERDA[o.ClassName] == "BasePart" then return o._p.CFrame.Position end
	for _, f in o._f do if f.Name == k then return f end end
	if PADRAO[k] ~= nil then return PADRAO[k] end
	if k == "Character" then return nil end
	error(`{o.ClassName} "{o.Name}" sem "{tostring(k)}"`, 2)
end
im.__newindex = function(o, k, v)
	if k == "Parent" then
		local velho = rawget(o, "_pai")
		if velho == v then return end
		if o._morto and v then error("Parent travado: " .. o.ClassName, 2) end
		if velho then local i = table.find(velho._f, o) if i then table.remove(velho._f, i) end end
		rawset(o, "_pai", v)
		if velho and velho._s.ChildRemoved then velho._s.ChildRemoved:Fire(o) end
		if v then table.insert(v._f, o) if v._s.ChildAdded then v._s.ChildAdded:Fire(o) end end
		return
	end
	if v == nil then o._p[k] = nil return end
	if type(v) == "number" and v ~= v then error(k .. " NaN", 2) end
	if k == "WorldPosition" or k == "WorldCFrame" then o._p.WorldPosition = v end
	if k == "Health" and o.ClassName == "Humanoid" then
		local vivo = (o._p.Health or 100) > 0
		o._p.Health = math.clamp(v, 0, o._p.MaxHealth or 100)
		if vivo and o._p.Health <= 0 then o.Died:Fire() end
		return
	end
	o._p[k] = v
end
function metodos.IsA(o, c) return o.ClassName == c or HERDA[o.ClassName] == c end
function metodos.GetChildren(o) return table.clone(o._f) end
function metodos.GetDescendants(o) local r = {} local function vai(x) for _, f in x._f do table.insert(r, f) vai(f) end end vai(o) return r end
function metodos.FindFirstChild(o, n) for _, f in o._f do if f.Name == n then return f end end return nil end
function metodos.FindFirstChildOfClass(o, n) for _, f in o._f do if f.ClassName == n then return f end end return nil end
function metodos.WaitForChild(o, n, t)
	local ate = agora + (t or 30)
	while true do
		local f = metodos.FindFirstChild(o, n)
		if f then return f end
		if agora > ate then if t then return nil end error("WaitForChild infinito: " .. n) end
		task.wait(0.05)
	end
end
function metodos.Destroy(o)
	if o._morto then return end
	o.Parent = nil
	rawset(o, "_morto", true)
	for _, f in table.clone(o._f) do metodos.Destroy(f) end
	todas -= 1
end
function metodos.ClearAllChildren(o) for _, f in table.clone(o._f) do f:Destroy() end end
function metodos.Clone(o) local n = novo(o.ClassName) for k, v in o._p do n._p[k] = v end n.Name = o.Name for _, f in o._f do metodos.Clone(f).Parent = n end return n end
function metodos.SetAttribute(o, k, v)
	if o._a[k] == v then return end
	o._a[k] = v
	if o._as[k] then o._as[k]:Fire() end
end
function metodos.GetAttribute(o, k) return o._a[k] end
function metodos.GetAttributeChangedSignal(o, k) o._as[k] = o._as[k] or sinal() return o._as[k] end
function metodos.GetPropertyChangedSignal() return sinal() end
function metodos.Emit() end
function metodos.Play() end
function metodos.TakeDamage(o, d) o.Health = o.Health - d end
Instance = { new = function(c, p) local o = novo(c) if p then o.Parent = p end return o end }
function falso.quantas() return todas end

---------------------------------------------------------------- serviços
local jogo = novo("DataModel")
local function servico(n) local s = novo(n) s.Parent = jogo return s end
local W, RS, SSS, SP, Players, Lighting = servico("Workspace"), servico("ReplicatedStorage"), servico("ServerScriptService"), servico("StarterPlayer"), servico("Players"), servico("Lighting")
workspace = W
falso.workspace, falso.Players = W, Players
W.Terrain = novo("Terrain")
W.Terrain.Parent = W
W._p.CurrentCamera = novo("Camera")
W.CurrentCamera.CFrame = CFrame.new(0, 50, 0)
W.CurrentCamera.ViewportSize = Vector2.new(844, 390)
W.CurrentCamera.CameraType = Enum.CameraType.Custom
function metodos.BulkMoveTo(_, pecas, cfs) assert(#pecas == #cfs, "BulkMoveTo com listas diferentes") for i, p in pecas do assert(not p._morto) p._p.CFrame = cfs[i] end end
falso.voxels = 0
function metodos.WriteVoxels(_, reg, res, m, o)
	local s = reg.b - reg.a
	assert(#m == s.X / res and #m[1] == s.Y / res and #m[1][1] == s.Z / res, "tamanho dos voxels")
	assert(reg.a.X % res == 0 and reg.a.Y % res == 0 and reg.a.Z % res == 0, "voxel fora da grade")
	for i = 1, #m, 8 do for j = 1, #m[1] do for k = 1, #m[1][1], 8 do local x = o[i][j][k] assert(x >= 0 and x <= 1 and m[i][j][k].EnumType == "Material") end end end
	falso.voxels += #m * #m[1] * #m[1][1]
end
function metodos.Clear() end
function metodos.FillBlock() end
function metodos.RequestStreamAroundAsync() end
function metodos.SetMaterialColor() end
Lighting.ClockTime = 9
Lighting._p.GlobalShadows = true

local banco = {}
falso.banco = banco
local function dsCopia(t) if type(t) ~= "table" then assert(type(t) ~= "function" and type(t) ~= "userdata") return t end local c = {} for k, v in t do assert(type(k) == "string" or type(k) == "number") c[k] = dsCopia(v) end return c end
falso.dsFalha = 0
local DSS = { GetDataStore = function() return { UpdateAsync = function(_, k, f)
	if falso.dsFalha > 0 then falso.dsFalha -= 1 error("DataStore caiu") end
	local n = f(dsCopia(banco[k]))
	if n ~= nil then banco[k] = dsCopia(n) end
	return n
end } end }

function metodos.GetPlayers(o) local r = {} for _, f in o._f do if f.ClassName == "Player" then table.insert(r, f) end end return r end
function metodos.GetPlayerByUserId(o, id) for _, p in metodos.GetPlayers(o) do if p.UserId == id then return p end end return nil end
function metodos.Kick(o, m) falso.expulso = m falso.sair(o) end
local JUNTAS = { "Root", "Waist", "Neck", "RightShoulder", "RightElbow", "LeftShoulder", "LeftElbow", "RightHip", "RightKnee", "LeftHip", "LeftKnee" }
function metodos.LoadCharacterAsync(o)
	if o.Character then o.Character:Destroy() end
	local m = novo("Model")
	for _, n in { "HumanoidRootPart", "Head", "UpperTorso", "LowerTorso", "RightHand", "LeftHand" } do
		local p = novo("Part") p.Name = n p.CFrame = CFrame.new(0, 17, -58) p.Parent = m
	end
	for _, n in JUNTAS do local j = novo("Motor6D") j.Name = n j.Parent = m.UpperTorso end
	local h = novo("Humanoid")
	h._p.MaxHealth, h._p.Health, h._p.MoveDirection, h._p.WalkSpeed = 100, 100, v3(), 16
	h.Parent = m
	m.Parent = W
	o._p.Character = m
	o.CharacterAdded:Fire(m)
end
function falso.entrar(id)
	local p = novo("Player")
	p.UserId, p.DisplayName, p.Name = id, "Bot" .. id, "Bot" .. id
	local g = novo("PlayerGui") g.Parent = p
	p.Parent = Players
	Players._p.LocalPlayer = p
	Players.PlayerAdded:Fire(p)
	return p
end
function falso.sair(p)
	p.Parent = nil
	if p.Character then p.Character:Destroy() p._p.Character = nil end
	Players.PlayerRemoving:Fire(p)
end

-- rede: copia os dados como o Roblox faz e recusa o que ele não envia
local function copia(t, onde)
	if type(t) == "function" then error("função enviada pela rede em " .. onde) end
	if type(t) ~= "table" or getmetatable(t) or t.EnumType then return t end
	local c, num, txt = {}, false, false
	for k, v in t do
		if type(k) == "number" then num = true else txt = true end
		c[k] = copia(v, onde)
	end
	if num and txt then error("tabela mista na rede: " .. onde) end
	return c
end
falso.enviados = 0
function metodos.FireClient(o, j, ...) assert(j and j.ClassName == "Player") falso.enviados += 1 local a = { ... } for i = 1, select("#", ...) do a[i] = copia(a[i], o.Name) end if j.Parent then o.OnClientEvent:Fire(unpack(a)) end end
function metodos.FireAllClients(o, ...) if #Players:GetPlayers() > 0 then metodos.FireClient(o, Players:GetPlayers()[1], ...) end end
function metodos.FireServer(o, ...) if Players.LocalPlayer.Parent then o.OnServerEvent:Fire(Players.LocalPlayer, ...) end end

local RunC = novo("RunService")
falso.RunC = RunC
local quadros = {}
function falso.quadro(dt)
	RunC.PreSimulation:Fire(dt)
	for _, f in quadros do task.spawn(f, dt) end
	RunC.RenderStepped:Fire(dt)
	RunC.Heartbeat:Fire(dt)
end
rawset(RunC, "BindToRenderStep", function(_, _, _, f) table.insert(quadros, f) end)
local RunS = novo("RunService")
falso.studio = false
for _, r in { RunC, RunS } do rawset(r, "IsStudio", function() return falso.studio end) end
rawset(RunC, "IsServer", function() return false end)
rawset(RunS, "IsServer", function() return true end)

local Tween = { Create = function(_, o, info, props)
	for k in props do local _ = o[k] end
	return { Play = function() task.delay(info[1], function() if not o._morto then for k, v in props do if k ~= "StudsOffsetWorldSpace" then o[k] = v end end end end) end }
end }
local Debris = { AddItem = function(_, o, t) task.delay(t, function() o:Destroy() end) end }
local UIS = novo("UserInputService")
UIS._p.KeyboardEnabled, UIS._p.TouchEnabled = false, true
falso.UIS = UIS
local SG = { SetCoreGuiEnabled = function() end }

local function lado(run)
	local g = { JobId = "servidor-1", CreatorId = 777, CreatorType = Enum.CreatorType.User, IsLoaded = function() return true end, BindToClose = function(_, f) falso.fechar = f end }
	local s = { Players = Players, RunService = run, ReplicatedStorage = RS, Lighting = Lighting, DataStoreService = DSS, TweenService = Tween, Debris = Debris, SoundService = novo("SoundService"), UserInputService = UIS, StarterGui = SG }
	function g.GetService(_, n) return s[n] or error("serviço " .. n) end
	return g
end
falso.servidor, falso.cliente = lado(RunS), lado(RunC)

-- monta a árvore de scripts e um require por lado
function falso.montar(fontes)
	local pastas = { shared = novo("Folder"), server = novo("Folder"), client = novo("Folder") }
	pastas.shared.Name, pastas.shared.Parent = "Shared", RS
	pastas.server.Name, pastas.server.Parent = "Server", SSS
	pastas.client.Name, pastas.client.Parent = "Client", SP
	local dono = {}
	for _, f in fontes do
		local m = novo("ModuleScript")
		m.Name = f.nome
		m.Parent = pastas[f.pasta]
		dono[m] = f
	end
	local function maquina(g)
		local cache = {}
		local req
		req = function(m)
			if cache[m] == nil then
				assert(cache[m] ~= false, "require circular")
				cache[m] = false
				cache[m] = dono[m].f(m, g, req)
			end
			return cache[m]
		end
		return req
	end
	falso.reqS, falso.reqC = maquina(falso.servidor), maquina(falso.cliente)
	falso.pastas = pastas
end
return falso
