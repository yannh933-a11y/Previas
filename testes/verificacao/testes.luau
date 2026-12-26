-- Contas do jogo, depois um robô que joga a campanha inteira com servidor e cliente ligados.
local F = falso
local P = F.pastas
local passou, falhou = 0, 0
local function teste(nome, ok, extra)
	if ok then passou += 1 else falhou += 1 end
	print((if ok then "ok    " else "FALHA ") .. nome .. (if extra then "  (" .. tostring(extra) .. ")" else ""))
end

local Config, Regras, Mapa = F.reqS(P.shared.Config), F.reqS(P.shared.Regras), F.reqS(P.shared.Mapa)
do
	local s = 0
	for _, r in Config.Racas do s += r.chance end
	teste("chances das raças somam 100", math.abs(s - 100) < 1e-9, s)
	local cont, N = {}, 200000
	local rng = Random.new(9)
	for _ = 1, N do local id = Regras.sortearRaca(rng:NextNumber()).id cont[id] = (cont[id] or 0) + 1 end
	local pior = 0
	for _, r in Config.Racas do pior = math.max(pior, math.abs((cont[r.id] or 0) / N * 100 - r.chance)) end
	teste("sorteio segue as chances anunciadas", pior < 0.5, string.format("maior desvio %.2f ponto", pior))
	teste("extremos do sorteio", Regras.sortearRaca(0).id == "goblin" and Regras.sortearRaca(0.999999).id == "celestial")
	local n, x, sub = Regras.somarXp(1, 0, 1e9)
	teste("nível para no máximo", n == Config.NIVEL_MAX and x == 0 and sub == n - 1)
	local forte = true
	for i = 2, #Config.Racas do
		local a, b = Config.Racas[i - 1], Config.Racas[i]
		if a.chance < b.chance or a.vida * a.dano > b.vida * b.dano then forte = false end
	end
	teste("raça mais rara é sempre mais forte", forte)
	local ok = true
	for _, m in Config.Missoes do
		local achou = m.tipo == "visitar" or (m.tipo == "coletar" and Config.Coletas[m.alvo] and Config.Coletas[m.alvo].n >= m.qtd) or (m.tipo == "defender" and #Config.Defesas[m.alvo].ondas == m.qtd)
		for _, a in Config.Acampamentos do if m.tipo == "matar" and a.tipo == m.alvo and math.abs(a.x - m.x) < 5 and math.abs(a.z - m.z) < 5 then achou = true end end
		if not achou then ok = false print("  alvo sem lugar: " .. m.id) end
	end
	teste("toda missão tem alvo no mapa, no ponto marcado", ok)
	local seco = true
	for _, a in Config.Acampamentos do if Mapa.altura(a.x, a.z) < 5 then seco = false end end
	teste("acampamentos fora da água", seco)
	local ing = 0
	for r = 0, 620, 4 do for _, d in { { 0, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 } } do
		local a, b = Mapa.altura(d[1] * r, d[2] * r), Mapa.altura(d[1] * (r + 4), d[2] * (r + 4))
		ing = math.max(ing, math.abs(a - b) / 4)
	end end
	teste("estradas dão para subir andando", ing < 1.6, string.format("maior inclinação %.2f", ing))
	local R = F.reqC(P.client.Roleta)
	local certo = true
	for i = 1, 20 do for _, f in { -1, 0, 1 } do if R.fatiaNoTopo(R.anguloFinal(i, f, 7)) ~= i then certo = false end end end
	local por = {}
	for _, k in R.ORDEM do por[k] = (por[k] or 0) + 1 end
	for i = 1, 10 do if por[i] ~= 2 then certo = false end end
	teste("roda para na raça sorteada", certo)
end

---------------------------------------------------------------- servidor e cliente ligados
local dtCli = 1 / 20
local function andar(seg, cli)
	local ate = F.tempo() + seg
	while F.tempo() < ate do
		F.passo(0.05)
		if cli ~= false then F.quadro(dtCli) end
	end
end
local base = F.quantas()
task.spawn(function() F.reqS(P.server.Main) end)
andar(3, false)
teste("mundo construído", workspace:GetAttribute("Pronto") == true, `{F.quantas() - base} objetos, {math.floor(F.voxels / 1e5) / 10} milhões de voxels`)
local Fichas, Inimigos = F.reqS(P.server.Fichas), F.reqS(P.server.Inimigos)

F.dsFalha = 1 -- a primeira leitura falha de propósito
local bot = F.entrar(1)
task.spawn(function() F.reqC(P.client.Main) end)
andar(9)
local f = Fichas.de(bot)
teste("ficha carrega mesmo com uma falha do DataStore", f ~= nil and bot.Character ~= nil)
teste("nasce sem raça e vê a roleta", f.raca == "")

local function textos(o, r) r = r or {} for _, c in o._f do if (c.ClassName == "TextButton") then table.insert(r, c) end textos(c, r) end return r end
local function clicar(parte)
	for _, b in textos(bot.PlayerGui) do
		if string.find(b.Text, parte, 1, true) and b.Parent then b.Activated:Fire() return true end
	end
	return false
end
workspace.NPCs.kael.ProximityPrompt.Triggered:Fire(bot)
andar(0.3)
teste("NPC não derruba a tela da roleta e o botão de girar aparece", clicar("Girar a roleta"))
andar(9)
teste("ganhou uma raça", Config.RacaPorId[f.raca] ~= nil, f.raca)
teste("tela de resultado aparece e fecha", clicar("Começar a aventura"))
andar(1)

local raca = RACA or "humano"
f.raca = raca
Fichas.aplicar(bot, true)
local mortes, falso_npc = 0, 0
local Rede = F.reqC(P.shared.Rede)
local function corpo() local c = bot.Character if not c then return nil end local h = c.Humanoid if h.Health <= 0 then return nil end return c.HumanoidRootPart, h end
local function mandar(...) Rede.Acao:FireServer(...) end
local function ir(x, z)
	local r = corpo()
	while not r do andar(0.5, false) r = corpo() end
	-- tempo de viagem na velocidade de corrida
	local d = math.sqrt((r.Position.X - x) ^ 2 + (r.Position.Z - z) ^ 2)
	r.CFrame = CFrame.new(0, 17, -58)
	andar(math.min(40, d / 27), false)
	r = corpo()
	while not r do andar(0.5, false) r = corpo() end
	if r then r.CFrame = CFrame.new(Mapa.chao(x, z, 3)) end
end
local function falar(id)
	for _, n in Config.NPCs do if n.id == id then
		ir(n.x, n.z + 4)
		workspace.NPCs[id].ProximityPrompt.Triggered:Fire(bot)
		andar(0.3)
	end end
end
local avisos = {}
Rede.Efeito.OnClientEvent:Connect(function(t, d)
	if t == "aviso" then table.insert(avisos, { p = d.pos, r = d.raio, t = F.tempo() + d.t }) end
end)
-- luta como um jogador mediano: chega perto, bate, às vezes sai do círculo vermelho, bebe poção
local rng = Random.new(5)
local morto = false
local function lutar(tipo, ate, x, z)
	local lim = F.tempo() + 900
	local passo = 0
	while not ate() and F.tempo() < lim do
		local r, h = corpo()
		if not r then
			if not morto then mortes += 1 morto = true end
			andar(1, false)
			if corpo() then
				morto = false
				if f.pocoes < 6 then falar("kael") for _ = 1, 10 do mandar("comprarPocao") end end
				ir(x, z)
				if not next(Inimigos.vivos) then break end
			end
			if tipo == nil and mortes > 60 then break end
			continue
		end
		passo += 1
		local alvo, md = nil, 200
		for _, e in Inimigos.vivos do
			local d = (e.pos - r.Position).Magnitude
			if (if tipo then e.def.id == tipo else e.onda ~= nil) and d < md then alvo, md = e, d end
		end
		if alvo then
			local d = (alvo.pos - r.Position) * Vector3.new(1, 0, 1)
			local passoMax = h.WalkSpeed * 0.1
			local quer = alvo.def.alcance * 0.4 + 3
			if d.Magnitude > quer then
				local q = r.Position + d.Unit * math.min(passoMax, d.Magnitude - quer)
				r.CFrame = CFrame.lookAt(Mapa.chao(q.X, q.Z, 3), Mapa.chao(q.X, q.Z, 3) + d)
			elseif d.Magnitude > 0.2 then r.CFrame = CFrame.lookAt(r.Position, r.Position + d) end
			mandar("ataque")
			if md < 16 then for i = 1, 3 do if passo % 10 == i then mandar("habilidade", i) end end end
			for i = #avisos, 1, -1 do
				local a = avisos[i]
				if a.t < F.tempo() then table.remove(avisos, i)
				elseif a.t - F.tempo() < 0.3 and (a.p - r.Position).Magnitude < a.r + 2 then
					table.remove(avisos, i)
					if rng:NextNumber() < 0.6 then mandar("esquiva") end
				end
			end
		end
		if h.Health < h.MaxHealth * 0.4 and f.pocoes > 0 then mandar("pocao") end
		andar(0.1, passo % 12 == 0)
	end
	return ate()
end
local function loja()
	falar("kael")
	for _, a in Config.Armas do if not f.armas[a.id] and f.nivel >= a.nivel and f.ouro >= a.preco then mandar("arma", a.id) andar(0.1, false) end end
	while f.pocoes < 8 and f.ouro >= 60 do local n = f.pocoes mandar("comprarPocao") andar(0.05, false) if f.pocoes == n then break end end
	falar("mira")
	while (f.ranks[f.raca] or 0) < 5 do
		local r0 = f.ranks[f.raca] or 0
		mandar("despertar") andar(0.1, false)
		if (f.ranks[f.raca] or 0) == r0 then break end
	end
end

local inicio = F.tempo()
local completa, contratos = true, 0
for i, m in Config.Missoes do
	loja()
	while f.nivel < m.nivel and contratos < 60 do
		falar("orin") mandar("contrato") andar(0.2, false)
		local c = Config.Contratos[f.contrato]
		if not c then teste("contrato aceito", false) break end
		ir(c.x, c.z)
		if not lutar(c.alvo, function() return f.cProg >= c.qtd end, c.x, c.z) then teste("contrato " .. c.alvo, false) break end
		falar("orin") mandar("contrato") andar(0.3)
		contratos += 1
		loja()
	end
	falar(m.npc)
	if not clicar("Aceitar") then mandar("aceitar", m.npc) end
	andar(0.3)
	if f.mEstado ~= "ativa" then teste("aceitar " .. m.id, false, f.mEstado) completa = false break end
	ir(m.x, m.z)
	local antes, m0 = F.tempo(), mortes
	if m.tipo == "matar" then
		lutar(m.alvo, function() return f.mEstado == "pronta" end, m.x, m.z)
	elseif m.tipo == "visitar" then
		andar(2)
	elseif m.tipo == "coletar" then
		for _, c in workspace.Coletas:GetChildren() do
			if c.Name == m.alvo and f.mEstado == "ativa" then ir(c.Position.X, c.Position.Z) c.ProximityPrompt.Triggered:Fire(bot) andar(0.4) end
		end
	else
		for tent = 1, 6 do
			if f.mEstado == "pronta" then break end
			ir(m.x, m.z + 5)
			andar(8, false)
			for _, d in workspace.Cenario:GetChildren() do
				local g = d:FindFirstChildOfClass("ProximityPrompt")
				if g and g.ObjectText == Config.Defesas[m.alvo].nome then g.Triggered:Fire(bot) end
			end
			local fim = F.tempo() + 260
			lutar(nil, function() return f.mEstado == "pronta" or F.tempo() > fim or corpo() == nil end, m.x, m.z)
			andar(5, false)
		end
	end
	teste(`{m.id} {m.titulo}`, f.mEstado == "pronta", `nível {f.nivel}, {math.floor(F.tempo() - antes)}s, mortes {mortes - m0}`)
	if f.mEstado ~= "pronta" then completa = false break end
	falar(m.npc)
	if not clicar("Receber") then mandar("entregar", m.npc) end
	andar(0.5)
	if f.missao ~= i + 1 then teste("entregar " .. m.id, false, `{f.missao} {f.mEstado} contrato {f.contrato} {f.cProg} vida {corpo() ~= nil}`) completa = false break end
end
teste("campanha inteira concluída como " .. raca, completa, `{math.floor((F.tempo() - inicio) / 60)} min, nível {f.nivel}, {mortes} mortes, {contratos} contratos, {f.ouro} ouro`)

---------------------------------------------------------------- giros, segurança e salvamento
if completa then
	falar("mira")
	local g0, r0 = f.giros, f.raca
	mandar("girar")
	mandar("girar") -- pedido repetido
	andar(9)
	teste("giro repetido não gasta duas vezes", f.giros == g0 - 1 and f.pendente ~= "")
	teste("raça antiga fica até escolher", f.raca == r0)
	teste("recusar mantém a raça", clicar("Continuar") and (andar(0.5) or true) and f.raca == r0 and f.pendente == "")
	local o = f.ouro
	ir(300, -300)
	mandar("arma", "ignea") mandar("comprarPocao") mandar("girar") mandar("despertar") mandar("aceitar", {}) mandar("habilidade", "x") mandar({}, 1) mandar("arma", 0 / 0)
	andar(0.3)
	teste("comprar ou girar de longe não funciona", f.ouro == o and f.pendente == "")
end
Fichas.aplicar(bot, true)
local antes = { f.nivel, f.missao, f.ouro }
F.sair(bot)
andar(2, false)
local salvo = F.banco["j_1"]
teste("progresso salvo ao sair e trava liberada", salvo and salvo.d.nivel == antes[1] and salvo.d.missao == antes[2] and salvo.d.ouro == antes[3] and salvo.trava == nil)
local bot2 = F.entrar(1)
andar(4)
local f2 = Fichas.de(bot2)
teste("progresso volta ao entrar de novo", f2 ~= nil and f2.nivel == antes[1])
F.sair(bot2)
andar(1, false)
F.banco["j_1"].trava = { id = "outro-servidor", t = os.time() }
F.expulso = nil
F.entrar(1)
andar(70, false)
teste("trava de outro servidor protege o progresso", F.expulso ~= nil and F.banco["j_1"].d.nivel == antes[1])

-- último jogador sai e o servidor desliga na mesma hora, com o DataStore falhando uma vez
F.banco["j_1"].trava = nil
local bot3 = F.entrar(1)
andar(5, false)
Fichas.de(bot3).ouro = 987654
F.dsFalha = 1
local desligou = false
F.sair(bot3)
task.spawn(function() F.fechar() desligou = true end)
teste("desligar espera o salvamento em andamento", desligou == false)
andar(4, false)
teste("salvou antes de desligar", desligou and F.banco["j_1"].d.ouro == 987654)

local n0 = F.quantas()
andar(20)
teste("sem vazamento de objetos", F.quantas() <= n0 + 30, `{n0} e {F.quantas()}`)
teste("nenhum erro durante a simulação", #F.erros == 2 and string.find(F.erros[1], "erro ao carregar") ~= nil and string.find(F.erros[2], "erro ao salvar") ~= nil, #F.erros)
for i, e in F.erros do if i <= 6 then print("  " .. string.sub(e, 1, 700)) end end
print(`\n{passou} passaram, {falhou} falharam`)
if falhou > 0 then error("testes falharam") end
