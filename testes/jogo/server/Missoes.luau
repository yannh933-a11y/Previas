--!strict
-- Campanha, contratos e defesas em ondas.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS.Shared.Config)
local Regras = require(RS.Shared.Regras)
local Mapa = require(RS.Shared.Mapa)
local Rede = require(RS.Shared.Rede)
local Fichas = require(script.Parent.Fichas)
local Inimigos = require(script.Parent.Inimigos)

local Missoes = {}

local function atual(f: Fichas.Ficha): Config.Missao?
	return Config.Missoes[f.missao]
end

local function avancar(j: Player, tipo: string, alvo: string, quanto: number)
	local f = Fichas.de(j)
	if not f then return end
	local m = atual(f)
	if m and f.mEstado == "ativa" and m.tipo == tipo and m.alvo == alvo then
		f.mProg = math.min(m.qtd, f.mProg + quanto)
		if f.mProg >= m.qtd then
			f.mEstado = "pronta"
			Rede.Efeito:FireClient(j, "pronta", { titulo = m.titulo, npc = m.npc })
		end
		Fichas.marcar(j)
	end
	local c = Config.Contratos[f.contrato]
	if c and tipo == "matar" and c.alvo == alvo and f.cProg < c.qtd then
		f.cProg = math.min(c.qtd, f.cProg + quanto)
		if f.cProg >= c.qtd then Rede.Efeito:FireClient(j, "pronta", { titulo = "Contrato cumprido", npc = "orin" }) end
		Fichas.marcar(j)
	end
end

function Missoes.aceitar(j: Player, npc: string)
	local f = Fichas.de(j)
	local m = f and atual(f)
	if not f or not m or m.npc ~= npc or f.mEstado ~= "nova" then return end
	f.mEstado = "ativa"
	f.mProg = 0
	Rede.Efeito:FireClient(j, "missao", { titulo = m.titulo, texto = m.texto })
	Fichas.marcar(j)
end

function Missoes.entregar(j: Player, npc: string)
	local f = Fichas.de(j)
	local m = f and atual(f)
	if not f or not m or m.npc ~= npc or f.mEstado ~= "pronta" then return end
	f.missao += 1
	f.mEstado = "nova"
	f.mProg = 0
	f.giros += m.giros
	Fichas.premiar(j, m.xp, m.ouro)
	Rede.Efeito:FireClient(j, "concluida", { titulo = m.titulo, xp = m.xp, ouro = m.ouro, giros = m.giros, fimDeJogo = Config.Missoes[f.missao] == nil })
end

function Missoes.contrato(j: Player)
	local f = Fichas.de(j)
	if not f then return end
	local c = Config.Contratos[f.contrato]
	if not c then
		f.contrato = Regras.contratoPara(f.nivel)
		f.cProg = 0
	elseif f.cProg >= c.qtd then
		local xp, ouro = Regras.recompensaContrato(f.contrato)
		f.contrato, f.cProg = 0, 0
		Fichas.premiar(j, xp, ouro)
		Rede.Efeito:FireClient(j, "concluida", { titulo = "Contrato cumprido", xp = xp, ouro = ouro, giros = 0 })
	end
	Fichas.marcar(j)
end

function Missoes.coletar(j: Player, tipo: string): boolean
	local f = Fichas.de(j)
	local m = f and atual(f)
	if not f or not m or f.mEstado ~= "ativa" or m.tipo ~= "coletar" or m.alvo ~= tipo then
		Rede.Efeito:FireClient(j, "msg", { texto = "Você ainda não precisa disso" })
		return false
	end
	local _, r = Fichas.humanoide(j)
	if r then Inimigos.avisarPerto(r.Position, 150, "coleta", { pos = r.Position, cor = Config.Coletas[tipo].cor }) end
	avancar(j, "coletar", tipo, 1)
	return true
end

---------------------------------------------------------------- defesas
local rodando: { [string]: boolean } = {}
function Missoes.defender(j: Player, tipo: string)
	local def = Config.Defesas[tipo]
	local f = Fichas.de(j)
	local m = f and atual(f)
	if rodando[tipo] then return end
	if not f or not m or f.mEstado ~= "ativa" or m.tipo ~= "defender" or m.alvo ~= tipo then
		Rede.Efeito:FireClient(j, "msg", { texto = "O selo está adormecido" })
		return
	end
	rodando[tipo] = true
	local centro = Mapa.chao(def.x, def.z)
	local function presentes(): { Player }
		local l = {}
		for _, p in Players:GetPlayers() do
			local _, r = Fichas.humanoide(p)
			if r and (r.Position - centro).Magnitude < 130 then table.insert(l, p) end
		end
		return l
	end
	task.spawn(function()
		local venceu = true
		-- quem começou esta defesa; as ondas de tentativas antigas não contam
		for _, p in presentes() do
			local fp = Fichas.de(p)
			local mp = fp and atual(fp)
			if fp and mp and mp.tipo == "defender" and mp.alvo == tipo and fp.mEstado == "ativa" then
				fp.mProg = 0
				Fichas.marcar(p)
			end
		end
		for n, onda in def.ondas do
			Inimigos.avisarPerto(centro, 200, "onda", { n = n, total = #def.ondas, nome = def.nome })
			task.wait(2.5)
			local grupo: { any } = {}
			for i = 1, onda[2] :: number do
				local a = i / (onda[2] :: number) * math.pi * 2 + n
				Inimigos.criar(onda[1] :: string, def.x + math.cos(a) * 42, def.z + math.sin(a) * 42, centro, 60, grupo, tipo)
			end
			local vazio, limite = 0, os.clock() + 150
			while #grupo > 0 do
				task.wait(0.5)
				vazio = if #presentes() == 0 then vazio + 0.5 else 0
				if vazio > 6 or os.clock() > limite then venceu = false; break end
			end
			if not venceu then
				for _, e in table.clone(grupo) do Inimigos.remover(e) end
				for _, p in Players:GetPlayers() do
					local fp = Fichas.de(p)
					local mp = fp and atual(fp)
					if fp and mp and mp.tipo == "defender" and mp.alvo == tipo and fp.mEstado == "ativa" then
						fp.mProg = 0
						Fichas.marcar(p)
						Rede.Efeito:FireClient(p, "msg", { texto = "A defesa falhou. Toque no selo para tentar de novo" })
					end
				end
				break
			end
			for _, p in presentes() do avancar(p, "defender", tipo, 1) end
		end
		rodando[tipo] = nil
	end)
end

function Missoes.iniciar()
	Inimigos.aoMorrer = function(e, ajudaram)
		for _, j in ajudaram do
			local f = Fichas.de(j)
			if f then
				f.abates += 1
				if e.def.essencia > 0 then
					f.essencias += e.def.essencia
					Rede.Efeito:FireClient(j, "msg", { texto = "+" .. e.def.essencia .. " essências de despertar" })
				end
				Fichas.premiar(j, Regras.xpInimigo(e.def), Regras.ouroInimigo(e.def))
				avancar(j, "matar", e.def.id, 1)
			end
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.7)
			for j, f in Fichas.todas() do
				local m = atual(f)
				if m and m.tipo == "visitar" and f.mEstado == "ativa" then
					local _, r = Fichas.humanoide(j)
					if r and Vector3.new(r.Position.X - m.x, 0, r.Position.Z - m.z).Magnitude < 40 then avancar(j, "visitar", m.alvo, 1) end
				end
			end
		end
	end)
end

return Missoes
