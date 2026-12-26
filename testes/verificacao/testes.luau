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
	for r = 0, 1090, 4 do for _, d in { { 0, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 } } do
		local function p(q) local c = Mapa.curva(q) return if d[1] == 0 then Mapa.altura(c, d[2] * q) else Mapa.altura(d[1] * q, c) end
		local a, b = p(r), p(r + 4)
		ing = math.max(ing, math.abs(a - b) / 4)
	end end
	teste("estradas dão para subir andando", ing < 1.6, string.format("maior inclinação %.2f", ing))
	teste("mapa pelo menos 3 vezes maior que o primeiro", (Mapa.RAIO / 860) ^ 2 >= 3, string.format("%.2fx a área", (Mapa.RAIO / 860) ^ 2))
	local bons, total = true, 0
	local FORMAS = { cone = 1, area = 1, frente = 1, linha = 1, avanco = 1, projetil = 1, chuva = 1, buff = 1 }
	local CL = F.reqC(P.client.Personagem).CLIPES
	for _, r in Config.Racas do
		local l = Config.Poderes[r.id]
		if #l < 6 or l[6].nome ~= r.ult then bons = false print("  poderes de " .. r.id) end
		for i, p in l do
			total += 1
			local impacto = false
			for _, q in CL[p.clipe].q do if q.e == "rapido" and math.abs(q.t - p.atraso) < 0.03 then impacto = true end end
			if p.clipe == "giro" then impacto = true end
			if not FORMAS[p.forma] or p.nivel ~= Config.NIVEIS_PODER[i] or p.trava < 0.25 or p.trava > 0.45 or not impacto or (p.contra ~= "" and not Config.STATUS[p.contra]) then bons = false print("  poder ruim: " .. r.id .. " " .. p.nome) end
		end
	end
	teste("6 poderes por raça, trava de 0,25 a 0,45 s e dano no quadro de impacto", bons and total == 60, total)
	local secos = true
	for _, l in { Config.Pedras, Config.Baus } do for _, q in l do if Mapa.altura(q.x, q.z) < 4 then secos = false print("  na água", q.x, q.z) end end end
	teste("pedras de viagem e baús em terra firme", secos)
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
do
	local menor, quem = math.huge, ""
	for a, x in Inimigos.vivos do for b, y in Inimigos.vivos do
		local d = (x.pos - y.pos).Magnitude
		if a < b and d < menor then menor, quem = d, x.def.nome end
	end end
	teste("monstros nascem espaçados", menor > 32, string.format("mais próximos: %.0f studs (%s)", menor, quem))
end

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
	-- trava de lançamento: parado, sem esquiva, e depois solta
	F.Players.LocalPlayer.Character.Humanoid.Health = 1e9
	local r, h = corpo()
	andar(8, false)
	mandar("habilidade", 1)
	andar(0.05, false)
	local parado, inv0 = h.WalkSpeed, Fichas.invencivel[bot] or 0
	mandar("esquiva")
	andar(0.05, false)
	teste("poder prende o jogador e bloqueia a esquiva", parado == 0 and (Fichas.invencivel[bot] or 0) == inv0)
	andar(0.6, false)
	teste("jogador é solto depois da trava", h.WalkSpeed > 10, h.WalkSpeed)
	-- barra
	mandar("equipar", { slot = 1, i = 6 }) andar(0.2)
	local b = Regras.barra(f.slots, f.raca)
	teste("equipar troca o poder da barra", b[1] == 6 and f.nivel >= 24)
	mandar("equipar", { slot = 9, i = 1 }) mandar("equipar", { slot = 1, i = 99 }) mandar("equipar", { slot = 1.5, i = 1 }) mandar("equipar", "x") andar(0.2)
	teste("barra recusa pedido inválido", Regras.barra(f.slots, f.raca)[1] == 6)
	-- os 60 poderes, com efeitos no cliente
	local antesErros, raca0, usados = #F.erros, f.raca, 0
	for _, rc in Config.Racas do
		f.raca = rc.id
		Fichas.aplicar(bot, true)
		andar(0.3)
		ir(0, -418)
		for i = 1, 6 do
			mandar("equipar", { slot = 1 + i % 3, i = i })
			andar(0.1)
			local e = nil
			while not e do
				for _, x in Inimigos.vivos do if x.def.id == "gosma" then e = x end end
				if not e then andar(1, false) end
			end
			local v0 = if e then e.vida else 0
			corpo().CFrame = CFrame.lookAt(e.pos + Vector3.new(0, 3, 7), e.pos + Vector3.new(0, 3, 0))
			mandar("habilidade", 1 + i % 3)
			andar(2.2)
			local p = Config.Poderes[rc.id][i]
			if e.morto or e.vida < v0 or p.forma == "buff" then usados += 1 else print("  sem dano: " .. rc.id .. " " .. p.nome) end
		end
	end
	teste("os 60 poderes funcionam, com efeitos", usados == 60 and #F.erros == antesErros, usados)
	f.raca = raca0
	Fichas.aplicar(bot, true)
	F.reqC(P.client.Interface).npc("poderes") andar(0.3)
	teste("menu de poderes abre", F.reqC(P.client.Interface).npcAberto == "poderes")
	F.reqC(P.client.Interface).fechar()
	-- viagem
	mandar("viajar", "gelo") andar(0.3)
	local longe = corpo().Position
	ir(22, -52)
	mandar("viajar", "gelo") andar(0.3)
	teste("só viaja para pedra liberada", (corpo().Position - Mapa.chao(22, -52)).Magnitude < 30)
	f.pedras.gelo = true
	mandar("viajar", "gelo") andar(0.3)
	teste("viagem rápida funciona", (corpo().Position - Mapa.chao(-640, 40)).Magnitude < 30)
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

-- painel do dono (conta 777); a conta 1 é um jogador comum
do
	local function pede(j, op, v) F.reqS(P.shared.Rede).Acao.OnServerEvent:Fire(j, "dono", { op = op, v = v }) andar(0.2, false) end
	F.banco["j_1"].trava = nil
	local comum = F.entrar(1)
	andar(4, false)
	local fc = Fichas.de(comum)
	local rc, nc = fc.raca, fc.nivel
	comum:SetAttribute("Dono", true) -- tentativa de fingir pelo celular
	pede(comum, "modo", true) pede(comum, "raca", "celestial") pede(comum, "nivel", 40) pede(comum, "arma", "ignea")
	fc = Fichas.de(comum)
	teste("jogador comum não usa o painel do dono", fc.raca == rc and fc.nivel == nc and not fc.teste and Fichas.testando(comum) == nil)
	F.sair(comum) andar(1, false)
	F.banco["j_777"] = { d = { nivel = 3, raca = "goblin", ouro = 77 } }
	local dono = F.entrar(777)
	andar(4, false)
	pede(dono, "raca", "celestial")
	teste("painel só age com o modo ligado", Fichas.de(dono).raca == "goblin")
	pede(dono, "modo", true)
	local t = Fichas.de(dono)
	local armas = 0
	for _ in t.armas do armas += 1 end
	teste("modo de teste: nível máximo e todas as armas", t.nivel == Config.NIVEL_MAX and armas == #Config.Armas)
	local todas = true
	for _, r in Config.Racas do pede(dono, "raca", r.id) if Fichas.de(dono).raca ~= r.id or dono:GetAttribute("Raca") ~= r.id then todas = false end end
	teste("dono vira qualquer raça", todas)
	local h = dono.Character.Humanoid
	Inimigos.ferirJogador(dono, 1e6, Vector3.new(0, 0, 0))
	teste("vida infinita", h.Health > 0)
	pede(dono, "lugar", 14)
	teste("dono vai direto ao chefe", (dono.Character.HumanoidRootPart.Position - Mapa.chao(-850, -862)).Magnitude < 60)
	pede(dono, "nivel", 1e9) pede(dono, "missao", 99) pede(dono, "raca", {})
	teste("painel recusa valor inválido", Fichas.de(dono).nivel == Config.NIVEL_MAX)
	andar(62, false) -- passa por um salvamento automático
	local g1 = F.banco["j_777"].d
	F.sair(dono) andar(1, false)
	local g2 = F.banco["j_777"].d
	teste("teste nunca é salvo: progresso real intacto", g1.nivel == 3 and g2.nivel == 3 and g2.raca == "goblin" and g2.ouro == 77 and g2.teste == nil and F.banco["j_777"].trava == nil)
	dono = F.entrar(777) andar(4, false)
	pede(dono, "modo", true) pede(dono, "modo", false)
	teste("desligar devolve a ficha real", Fichas.de(dono).nivel == 3 and Fichas.de(dono).raca == "goblin")
	F.sair(dono) andar(1, false)
end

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
