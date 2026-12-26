--!strict
-- Direção de animação dos monstros e NPCs: antecipação, golpe, recuperação e peso.
local Movimento = {}
type Pose = { [string]: CFrame }

local function A(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

-- curva por chaves {tempo, valor, tempo, valor...} com entrada e saída suaves
local function curva(p: number, k: { number }): number
	if p <= k[1] then return k[2] end
	for i = 3, #k, 2 do
		if p <= k[i] then
			local t = (p - k[i - 2]) / (k[i] - k[i - 2])
			t = t * t * (3 - 2 * t)
			return k[i - 1] + (k[i + 1] - k[i - 1]) * t
		end
	end
	return k[#k]
end
Movimento.curva = curva

-- 0 a 1 é a preparação; no 1 acontece o impacto
local GOLPE = { 0, 0, 0.62, 1, 0.8, 1.12, 1, -1.1, 1.2, -0.95, 1.75, 0 }
local SEGURA = { 0, 0, 0.3, 1, 0.92, 1.08, 1, 0, 1.4, 0 }
local SOCO = { 0, 0, 0.92, 0, 1, 1.15, 1.15, 1, 1.6, 0 }

export type Entrada = { t: number, vel: number, passo: number, acao: string, bate: number, p: number, dor: number, fase: number }

local function humano(e: Entrada): Pose
	local s, c = math.sin(e.passo), math.cos(e.passo)
	local v = math.min(1, e.vel)
	local resp = math.sin(e.t * 1.9 + e.fase)
	local pose: Pose = {
		quadril = CFrame.new(0, math.abs(c) * 0.16 * v - 0.05 + resp * 0.02, 0) * A(-7 * v, s * 7 * v, 0),
		tronco = A(resp * 1.6 - 6 * v + e.dor * 24, -s * 13 * v + e.dor * 14, 0),
		cabeca = A(-resp * 1.5 + 5 * v + e.dor * 18, math.sin(e.t * 0.6 + e.fase) * 11 * (1 - v), 0),
		bracoD = A(-s * 42 * v + 6, 0, 7 + resp * 2),
		bracoE = A(s * 42 * v + 6, 0, -7 - resp * 2),
		anteD = A(20 + 28 * v),
		anteE = A(20 + 28 * v),
		pernaD = A(s * 44 * v),
		pernaE = A(-s * 44 * v),
		canelaD = A(-math.max(0, -c) * 58 * v - 3),
		canelaE = A(-math.max(0, c) * 58 * v - 3),
	}
	local p = e.p
	if e.acao == "golpe" and p < 1.75 then
		local g = curva(p, GOLPE)
		local arma, tras = math.max(0, g), math.max(0, -g)
		pose.tronco = A(arma * 14 - tras * 30, -arma * 32 + tras * 36, 0)
		pose.bracoD = A(arma * 165 + tras * 48, 0, 18 * arma)
		pose.anteD = A(arma * 55 + tras * 8)
		pose.bracoE = A(-arma * 25 - tras * 35, 0, -16)
		pose.pernaD = A(-arma * 16 + tras * 34)
		pose.pernaE = A(arma * 18 - tras * 26)
		pose.canelaE = A(-tras * 22 - 6)
		pose.quadril = CFrame.new(0, -tras * 0.3, -tras * 0.75 + arma * 0.2)
	elseif e.acao == "pisao" and p < 1.6 then
		local sobe, bate = curva(p, SEGURA), curva(p, SOCO)
		pose.quadril = CFrame.new(0, sobe * 1.3 - bate * 0.55, 0) * A(sobe * 6 - bate * 10)
		pose.tronco = A(sobe * 20 - bate * 42)
		pose.bracoD = A(sobe * 178 + bate * 55, 0, sobe * 14)
		pose.bracoE = A(sobe * 178 + bate * 55, 0, -sobe * 14)
		pose.anteD, pose.anteE = A(sobe * 30), A(sobe * 30)
		pose.pernaD, pose.pernaE = A(sobe * 38 + bate * 32), A(sobe * 20 + bate * 32)
		pose.canelaD, pose.canelaE = A(-sobe * 62 - bate * 52), A(-sobe * 40 - bate * 52)
		pose.cabeca = A(sobe * 20 - bate * 12)
	elseif e.acao == "meteoros" and p < 1.6 then
		local sobe = curva(p, { 0, 0, 0.25, 1, 1.15, 1, 1.6, 0 })
		local treme = math.sin(e.t * 44) * 2.5 * sobe
		pose.tronco = A(sobe * 22 + treme)
		pose.cabeca = A(sobe * 34, treme)
		pose.bracoD = A(sobe * 135, 0, sobe * 42 + treme)
		pose.bracoE = A(sobe * 135, 0, -sobe * 42 + treme)
	elseif e.acao == "investida" and p < 1.9 then
		local arma = curva(p, { 0, 0, 0.6, 1, 0.98, 1, 1.05, 0 })
		local vai = curva(p, { 0, 0, 0.98, 0, 1.05, 1, 1.6, 1, 1.9, 0 })
		pose.quadril = CFrame.new(0, -arma * 0.45 - vai * 0.25, arma * 0.7) * A(-arma * 12 - vai * 30)
		pose.tronco = A(-arma * 24 - vai * 18, arma * 28)
		pose.bracoD = A(-arma * 58 - vai * 65, 0, 20)
		pose.bracoE = A(arma * 55 + vai * 80, 0, -12)
		local corre = math.sin(e.t * 26) * 60 * vai
		pose.pernaD, pose.pernaE = A(arma * 34 + corre), A(-arma * 26 - corre)
	end
	return pose
end

local function fera(e: Entrada, ferrao: boolean): Pose
	local s = math.sin(e.passo)
	local v = math.min(1, e.vel)
	local resp = math.sin(e.t * 2.4 + e.fase)
	local abana = math.sin(e.bate * 3 + e.fase)
	local pose: Pose = {
		corpo = CFrame.new(0, math.abs(math.cos(e.passo)) * 0.28 * v + resp * 0.03, 0) * A(math.cos(e.passo) * 7 * v + e.dor * 14, e.dor * 12, 0),
		pescoco = A(8 * (1 - v) - 8 * v + e.dor * 20, math.sin(e.t * 0.7 + e.fase) * 16 * (1 - v), 0),
		cabeca = A(-math.cos(e.passo) * 6 * v + resp * 2),
		boca = A(-6 - math.max(0, resp) * 6),
		pernaFD = A(s * 48 * v), pernaFE = A(math.sin(e.passo + 0.5) * 48 * v),
		pernaTD = A(-s * 48 * v + 8), pernaTE = A(-math.sin(e.passo + 0.5) * 48 * v + 8),
		canelaFD = A(-math.max(0, -math.cos(e.passo)) * 48 * v), canelaFE = A(-math.max(0, -math.cos(e.passo + 0.5)) * 48 * v),
		canelaTD = A(-math.max(0, math.cos(e.passo)) * 48 * v - 14), canelaTE = A(-math.max(0, math.cos(e.passo + 0.5)) * 48 * v - 14),
	}
	local g = if e.acao == "golpe" and e.p < 1.75 then curva(e.p, GOLPE) else 0
	local arma, tras = math.max(0, g), math.max(0, -g)
	for i = 1, 4 do
		pose["cauda" .. i] = if ferrao
			then A((if i == 1 then -48 else -40) - arma * 10 + tras * 4, abana * 5, 0) -- ferrão curvado sobre o corpo
			else A((if i == 1 then 24 else -8) - v * 10, abana * (9 + i * 3), 0)
	end
	if g ~= 0 then
		pose.corpo = CFrame.new(0, -arma * 0.45 + tras * 0.3, arma * 0.75 - tras * 1.7) * A(-arma * 7 + tras * 13)
		pose.pescoco = A(arma * 28 - tras * 22)
		pose.cabeca = A(arma * 8 - tras * 8)
		pose.boca = A(-arma * 38 - tras * 5)
		pose.pernaFD, pose.pernaFE = A(-arma * 22 + tras * 58), A(-arma * 22 + tras * 48)
		pose.pernaTD, pose.pernaTE = A(arma * 30 - tras * 38), A(arma * 30 - tras * 38)
		if ferrao then
			pose.cauda1 = A(-48 - arma * 18 - tras * 28)
			pose.cauda3 = A(-40 + arma * 20 - tras * 12)
		end
	end
	return pose
end

local function gosma(e: Entrada): (Pose, number)
	-- pula ao andar: achata no chão, estica no ar
	local v = math.min(1, e.vel)
	local ciclo = e.t * 7 + e.fase
	local pulo = math.max(0, math.sin(ciclo)) * v
	local estica = 1 + math.sin(e.t * 2.6 + e.fase) * 0.05 + pulo * 0.24 - math.max(0, -math.sin(ciclo)) * 0.24 * v
	local z = 0
	if e.acao == "golpe" and e.p < 1.75 then
		local g = curva(e.p, GOLPE)
		estica = 1 - math.max(0, g) * 0.42 + math.max(0, -g) * 0.32
		z = math.max(0, g) * 0.4 - math.max(0, -g) * 1.9
		pulo = math.max(0, math.sin(math.clamp((e.p - 0.8) / 0.4, 0, 1) * math.pi)) * 1.2
	end
	estica -= e.dor * 0.35
	return {
		corpo = CFrame.new(0, pulo * 1.5, z),
		rosto = CFrame.new(0, (estica - 1) * 1.2, 0) * A(-pulo * 9),
	}, estica
end

local function dragao(e: Entrada): Pose
	local s, c = math.sin(e.passo), math.cos(e.passo)
	local v = math.min(1, e.vel)
	local t = e.t
	local resp = math.sin(t * 1.3)
	local bate = math.sin(e.bate * 1.6)
	local pose: Pose = {
		corpo = CFrame.new(0, resp * 0.09 + math.abs(c) * 0.14 * v, 0) * A(resp * 1.2 + e.dor * 6, s * 4 * v, s * 3 * v),
		boca = A(-7 - math.max(0, resp) * 6),
		asaD = A(0, -14, 26 + bate * (9 + v * 20)), asaE = A(0, 14, -26 - bate * (9 + v * 20)),
		pontaD = A(0, -28, -34 + math.sin(t * 1.6 - 0.8) * 14), pontaE = A(0, 28, 34 - math.sin(t * 1.6 - 0.8) * 14),
		pernaFD = A(s * 32 * v), pernaFE = A(-s * 32 * v), pernaTD = A(-s * 32 * v), pernaTE = A(s * 32 * v),
		canelaFD = A(-math.max(0, -c) * 40 * v), canelaFE = A(-math.max(0, c) * 40 * v),
		canelaTD = A(-math.max(0, c) * 40 * v), canelaTE = A(-math.max(0, -c) * 40 * v),
	}
	-- pescoço em S: sobe na base e abaixa perto da cabeça
	local nx = { 42, 16, -18, -26 } :: { number }
	local soma: number = 0
	local arma: number, bico: number, abre: number, asa: number = 0, 0, 0, 0
	local p = e.p
	if e.acao == "golpe" and p < 1.75 then
		local g = curva(p, GOLPE)
		arma, bico = math.max(0, g), math.max(0, -g)
		abre = arma * 34
	elseif e.acao == "sopro" and p < 2.4 then
		arma = curva(p, { 0, 0, 0.7, 1.35, 0.9, 1.35, 1.05, 0 })
		bico = curva(p, { 0, 0, 0.9, 0, 1.05, 0.85, 1.9, 0.7, 2.4, 0 })
		abre = curva(p, { 0, 0, 0.88, 8, 1, 44, 1.9, 44, 2.4, 0 })
		asa = arma * 0.8
	elseif (e.acao == "pisao" or e.acao == "meteoros") and p < 1.6 then
		local sobe, soco = curva(p, SEGURA), curva(p, SOCO)
		pose.corpo = CFrame.new(0, sobe * 1.7 - soco * 0.7, 0) * A(sobe * 26 - soco * 8)
		pose.pernaFD, pose.pernaFE = A(sobe * 58), A(sobe * 48)
		pose.pernaTD, pose.pernaTE = A(-sobe * 24), A(-sobe * 24)
		asa, abre = sobe * 1.2 - soco * 0.6, sobe * 38
		bico = soco * 0.6
	elseif e.acao == "investida" and p < 1.9 then
		arma = curva(p, { 0, 0, 0.6, 1, 0.98, 1, 1.05, 0 })
		bico = curva(p, { 0, 0, 0.98, 0, 1.05, 1.2, 1.6, 1.2, 1.9, 0 })
		asa = arma - bico * 0.8
		pose.corpo = CFrame.new(0, -arma * 0.5, arma * 0.8) * A(-arma * 7)
	end
	if asa ~= 0 then
		pose.asaD, pose.asaE = A(0, -8, 26 + asa * 48), A(0, 8, -26 - asa * 48)
		pose.pontaD, pose.pontaE = A(0, -10, -20 + asa * 24), A(0, 10, 20 - asa * 24)
	end
	local ar, bi = arma :: number, bico :: number
	for i = 1, 4 do
		local a: number = nx[i] + math.sin(t * 1.3 - i * 0.6) * 3 + ar * (if i <= 2 then 17 else -10) - bi * (if i <= 2 then 30 else -12) + e.dor * 8
		soma += a
		pose["pesc" .. i] = A(a, math.sin(t * 0.7 - i * 0.4) * 6 * (1 - math.min(1, bi + ar)), 0)
	end
	pose.cabeca = A(-soma * 0.95 - bi * 12, 0, 0)
	if abre > 0 then pose.boca = A(-abre) end
	for i = 1, 6 do pose["cauda" .. i] = A(-4 + i * 1.6, math.sin(t * 1.7 - i * 0.55) * (8 + v * 6), 0) end
	return pose
end

function Movimento.pose(rig: string, extra: string, e: Entrada): (Pose, number)
	if rig == "gosma" then return gosma(e) end
	if rig == "fera" then return fera(e, extra == "ferrao"), 1 end
	if rig == "dragao" then return dragao(e), 1 end
	return humano(e), 1
end

-- queda ao morrer, q de 0 a 1
function Movimento.queda(rig: string, q: number): Pose
	local k = curva(q, { 0, 0, 0.55, 1, 0.7, 0.94, 1, 1 })
	if rig == "humanoide" then
		return {
			quadril = CFrame.new(0, -k * 1.65, k * 1.2) * A(k * 88, 0, k * 8), cabeca = A(k * 22, k * 25),
			bracoD = A(k * 60, 0, k * 70), bracoE = A(k * 45, 0, -k * 60), pernaD = A(k * 14), pernaE = A(-k * 8), canelaD = A(-k * 34),
		}
	end
	return {
		corpo = CFrame.new(0, -k * 1.1, 0) * A(0, k * 12, k * 74), pescoco = A(-k * 34), cabeca = A(-k * 16), pesc1 = A(-k * 26), pesc3 = A(-k * 20),
		pernaFD = A(k * 34), pernaTD = A(-k * 32), asaD = A(0, 0, -k * 30), asaE = A(0, 0, k * 24), boca = A(-k * 26),
	}
end

return Movimento
