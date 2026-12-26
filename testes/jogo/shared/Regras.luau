--!strict
-- Contas puras do jogo: sem peças do Roblox, por isso dá para testar fora dele.
local Config = require(script.Parent.Config)
local Regras = {}

function Regras.sortearRaca(aleatorio: number): Config.Raca -- aleatorio entre 0 e 1
	local alvo = aleatorio * 100
	local soma = 0
	for _, r in Config.Racas do
		soma += r.chance
		if alvo < soma then return r end
	end
	return Config.Racas[1]
end

function Regras.xpProximo(nivel: number): number
	return math.floor(85 * nivel ^ 1.38)
end

function Regras.somarXp(nivel: number, xp: number, ganho: number): (number, number, number)
	local subiu = 0
	xp += ganho
	while nivel < Config.NIVEL_MAX and xp >= Regras.xpProximo(nivel) do
		xp -= Regras.xpProximo(nivel)
		nivel += 1
		subiu += 1
	end
	if nivel >= Config.NIVEL_MAX then xp = 0 end
	return nivel, xp, subiu
end

function Regras.vidaMax(nivel: number, raca: Config.Raca, rank: number): number
	return math.floor((100 + 18 * (nivel - 1)) * raca.vida * (1 + rank * raca.evo))
end

function Regras.ataque(nivel: number, raca: Config.Raca, rank: number, arma: Config.Arma): number
	return (10 + 2.2 * (nivel - 1) + arma.dano) * raca.dano * (1 + rank * raca.evo)
end

function Regras.vidaInimigo(def: Config.Inimigo): number
	local base = 22 + def.nivel * 28 + def.nivel ^ 2 * 1.1
	return if def.chefe then base * (11.5 + def.nivel * 0.24) else base
end

function Regras.danoInimigo(def: Config.Inimigo): number
	local base = (3.5 + def.nivel * 2.1 + def.nivel ^ 2 * 0.03) * (1.1 + def.nivel * 0.013) -- aperta aos poucos
	return if def.chefe then base * 1.15 else base
end

function Regras.xpInimigo(def: Config.Inimigo): number
	local base = 12 + def.nivel * 6
	return if def.chefe then base * 8 else base
end

function Regras.ouroInimigo(def: Config.Inimigo): number
	local base = 4 + def.nivel * 2
	return if def.chefe then base * 12 else base
end

function Regras.custoDespertar(rank: number): (number, number) -- essências, ouro
	return 2 + rank * 2, 300 * (rank + 1)
end

function Regras.contratoPara(nivel: number): number
	local melhor = 1
	for i, c in Config.Contratos do
		if nivel >= c.nivel then melhor = i end
	end
	return melhor
end

function Regras.recompensaContrato(i: number): (number, number)
	local c = Config.Contratos[i]
	local def = Config.Inimigos[c.alvo]
	return Regras.xpInimigo(def) * c.qtd, Regras.ouroInimigo(def) * c.qtd
end

-- os três poderes na barra (índices de Config.Poderes; 0 é vazio)
function Regras.barra(slots: any, raca: string): { number }
	local s = if type(slots) == "table" then slots[raca] else nil
	local r = { 1, 2, 3 }
	if type(s) == "table" then
		for i = 1, Config.SLOTS do
			local v = s[i]
			r[i] = if type(v) == "number" and v >= 0 and v <= 6 and v % 1 == 0 then v else 0
		end
	end
	return r
end

return Regras
