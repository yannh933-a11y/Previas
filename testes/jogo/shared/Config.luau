--!strict
-- Todos os números do jogo ficam aqui. Para balancear, mexa só neste arquivo.
local Config = {}

export type Raca = {
	id: string, nome: string, chance: number, vida: number, dano: number, vel: number, evo: number,
	cor: Color3, cor2: Color3, tier: string, passiva: string, roubo: number, critico: number, regen: number,
	ult: string, ultMult: number, ultRaio: number, ultCura: number,
}
export type Arma = { id: string, nome: string, dano: number, preco: number, nivel: number, cor: Color3, tam: number, neon: boolean }
export type Inimigo = {
	id: string, nome: string, nivel: number, rig: string, cor: Color3, cor2: Color3, escala: number,
	vel: number, visao: number, alcance: number, preparo: number, chefe: boolean, extra: string,
	essencia: number,
}
export type Missao = {
	id: string, npc: string, titulo: string, fala: string, fim: string, tipo: string, alvo: string,
	qtd: number, texto: string, nivel: number, xp: number, ouro: number, giros: number, x: number, z: number,
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Config.NIVEL_MAX = 40
Config.RANK_MAX = 5
Config.PRECO_GIRO = 400
Config.PRECO_POCAO = 30
Config.MAX_POCOES = 10

-- A soma das chances é 100. Raça fraca evolui mais a cada despertar (campo evo).
Config.Racas = {
	{ id = "goblin", nome = "Goblin", chance = 24, vida = 0.72, dano = 0.72, vel = 1.08, evo = 0.32, tier = "Fraquíssima",
		cor = rgb(118, 178, 72), cor2 = rgb(70, 110, 45), passiva = "Ganha 25% mais ouro", roubo = 0, critico = 0.05, regen = 0,
		ult = "Bomba Clandestina", ultMult = 5, ultRaio = 22, ultCura = 0 },
	{ id = "humano", nome = "Humano", chance = 24, vida = 0.9, dano = 0.9, vel = 1, evo = 0.24, tier = "Fraca",
		cor = rgb(230, 200, 160), cor2 = rgb(90, 140, 220), passiva = "Ganha 15% mais experiência", roubo = 0, critico = 0.05, regen = 0,
		ult = "Vontade Inabalável", ultMult = 5, ultRaio = 22, ultCura = 0.25 },
	{ id = "elfo", nome = "Elfo", chance = 16, vida = 0.95, dano = 1.1, vel = 1.14, evo = 0.18, tier = "Comum",
		cor = rgb(120, 230, 170), cor2 = rgb(225, 255, 210), passiva = "15% de chance de crítico", roubo = 0, critico = 0.15, regen = 0,
		ult = "Tempestade de Folhas", ultMult = 5.5, ultRaio = 26, ultCura = 0 },
	{ id = "anao", nome = "Anão", chance = 14, vida = 1.35, dano = 1.05, vel = 0.95, evo = 0.17, tier = "Comum",
		cor = rgb(225, 145, 65), cor2 = rgb(255, 205, 110), passiva = "Pele de pedra: muita vida", roubo = 0, critico = 0.05, regen = 0,
		ult = "Martelo da Montanha", ultMult = 5.5, ultRaio = 24, ultCura = 0 },
	{ id = "orc", nome = "Orc", chance = 10, vida = 1.45, dano = 1.3, vel = 1, evo = 0.14, tier = "Rara",
		cor = rgb(85, 150, 90), cor2 = rgb(200, 60, 50), passiva = "Golpes brutais", roubo = 0, critico = 0.08, regen = 0,
		ult = "Fúria do Clã", ultMult = 6, ultRaio = 24, ultCura = 0 },
	{ id = "vampiro", nome = "Vampiro", chance = 6, vida = 1.35, dano = 1.5, vel = 1.15, evo = 0.12, tier = "Rara",
		cor = rgb(200, 25, 60), cor2 = rgb(90, 0, 40), passiva = "Rouba 8% do dano como vida", roubo = 0.08, critico = 0.1, regen = 0,
		ult = "Eclipse de Sangue", ultMult = 6, ultRaio = 26, ultCura = 0.4 },
	{ id = "lobisomem", nome = "Lobisomem", chance = 3.5, vida = 1.7, dano = 1.7, vel = 1.25, evo = 0.1, tier = "Épica",
		cor = rgb(120, 130, 160), cor2 = rgb(255, 210, 90), passiva = "Veloz, regenera vida sempre", roubo = 0, critico = 0.15, regen = 0.01,
		ult = "Uivo da Lua Cheia", ultMult = 6.5, ultRaio = 28, ultCura = 0.15 },
	{ id = "demonio", nome = "Demônio", chance = 1.6, vida = 2, dano = 2.1, vel = 1.15, evo = 0.08, tier = "Lendária",
		cor = rgb(255, 70, 30), cor2 = rgb(80, 10, 20), passiva = "Chamas do abismo", roubo = 0.03, critico = 0.15, regen = 0,
		ult = "Portão do Abismo", ultMult = 7, ultRaio = 30, ultCura = 0 },
	{ id = "dragao", nome = "Dragônico", chance = 0.7, vida = 2.6, dano = 2.6, vel = 1.15, evo = 0.07, tier = "Mítica",
		cor = rgb(255, 165, 30), cor2 = rgb(190, 40, 20), passiva = "Escamas ancestrais", roubo = 0, critico = 0.18, regen = 0.01,
		ult = "Sopro do Fim", ultMult = 8, ultRaio = 32, ultCura = 0 },
	{ id = "celestial", nome = "Celestial", chance = 0.2, vida = 3.4, dano = 3.4, vel = 1.3, evo = 0.06, tier = "Divina",
		cor = rgb(255, 240, 170), cor2 = rgb(140, 210, 255), passiva = "Poder absoluto e regeneração", roubo = 0.05, critico = 0.25, regen = 0.02,
		ult = "Julgamento dos Céus", ultMult = 10, ultRaio = 38, ultCura = 0.5 },
} :: { Raca }

Config.Armas = {
	{ id = "madeira", nome = "Espada de Treino", dano = 4, preco = 0, nivel = 1, cor = rgb(150, 105, 65), tam = 3.4, neon = false },
	{ id = "ferro", nome = "Lâmina de Ferro", dano = 10, preco = 150, nivel = 3, cor = rgb(190, 195, 205), tam = 3.8, neon = false },
	{ id = "bosque", nome = "Presa do Bosque", dano = 18, preco = 500, nivel = 7, cor = rgb(80, 220, 120), tam = 4.1, neon = true },
	{ id = "solar", nome = "Cimitarra Solar", dano = 30, preco = 1300, nivel = 12, cor = rgb(255, 200, 70), tam = 4.4, neon = true },
	{ id = "gelida", nome = "Lamento Gélido", dano = 46, preco = 3000, nivel = 18, cor = rgb(110, 210, 255), tam = 4.7, neon = true },
	{ id = "ignea", nome = "Ruína Ígnea", dano = 70, preco = 6500, nivel = 25, cor = rgb(255, 90, 35), tam = 5.2, neon = true },
} :: { Arma }

Config.Habilidades = {
	{ id = "giro", nome = "Corte Giratório", nivel = 2, recarga = 6, mult = 2.2, raio = 15, frente = 0, atraso = 0.18 },
	{ id = "meteoro", nome = "Queda Estelar", nivel = 6, recarga = 12, mult = 3.4, raio = 17, frente = 22, atraso = 0.7 },
	{ id = "ult", nome = "Poder da Raça", nivel = 10, recarga = 30, mult = 6, raio = 26, frente = 0, atraso = 0.75 },
}

Config.Inimigos = {
	gosma = { id = "gosma", nome = "Gosma", nivel = 1, rig = "gosma", cor = rgb(95, 215, 120), cor2 = rgb(200, 255, 210), escala = 1,
		vel = 9, visao = 28, alcance = 5.5, preparo = 0.55, chefe = false, extra = "", essencia = 0 },
	lobo = { id = "lobo", nome = "Lobo Sombrio", nivel = 3, rig = "fera", cor = rgb(72, 76, 92), cor2 = rgb(255, 200, 70), escala = 1,
		vel = 17, visao = 42, alcance = 6.5, preparo = 0.45, chefe = false, extra = "", essencia = 0 },
	ent = { id = "ent", nome = "Raizgard, o Ent Corrompido", nivel = 6, rig = "humanoide", cor = rgb(92, 66, 44), cor2 = rgb(120, 255, 110), escala = 3,
		vel = 11, visao = 70, alcance = 13, preparo = 0.8, chefe = true, extra = "ent", essencia = 2 },
	esqueleto = { id = "esqueleto", nome = "Esqueleto do Areal", nivel = 8, rig = "humanoide", cor = rgb(225, 215, 190), cor2 = rgb(255, 170, 50), escala = 1.05,
		vel = 14, visao = 42, alcance = 7, preparo = 0.5, chefe = false, extra = "espada", essencia = 0 },
	escorpiao = { id = "escorpiao", nome = "Escorpião Rubro", nivel = 10, rig = "fera", cor = rgb(150, 55, 40), cor2 = rgb(255, 120, 60), escala = 1.25,
		vel = 15, visao = 40, alcance = 7.5, preparo = 0.5, chefe = false, extra = "ferrao", essencia = 0 },
	farao = { id = "farao", nome = "Amenhur, o Faraó Esquecido", nivel = 13, rig = "humanoide", cor = rgb(214, 184, 120), cor2 = rgb(60, 220, 255), escala = 2.7,
		vel = 13, visao = 75, alcance = 13, preparo = 0.75, chefe = true, extra = "farao", essencia = 3 },
	loboGelo = { id = "loboGelo", nome = "Lobo da Nevasca", nivel = 14, rig = "fera", cor = rgb(200, 225, 245), cor2 = rgb(80, 200, 255), escala = 1.2,
		vel = 19, visao = 46, alcance = 7, preparo = 0.42, chefe = false, extra = "", essencia = 0 },
	yeti = { id = "yeti", nome = "Yeti", nivel = 17, rig = "humanoide", cor = rgb(225, 238, 250), cor2 = rgb(90, 170, 255), escala = 1.6,
		vel = 14, visao = 44, alcance = 9, preparo = 0.6, chefe = false, extra = "chifres", essencia = 0 },
	tita = { id = "tita", nome = "Hrimor, o Titã de Gelo", nivel = 20, rig = "humanoide", cor = rgb(120, 190, 235), cor2 = rgb(210, 250, 255), escala = 3.6,
		vel = 12, visao = 80, alcance = 15, preparo = 0.8, chefe = true, extra = "gelo", essencia = 4 },
	diabrete = { id = "diabrete", nome = "Diabrete", nivel = 21, rig = "humanoide", cor = rgb(190, 50, 40), cor2 = rgb(255, 190, 60), escala = 0.85,
		vel = 18, visao = 44, alcance = 6.5, preparo = 0.42, chefe = false, extra = "chifres", essencia = 0 },
	algoz = { id = "algoz", nome = "Algoz das Cinzas", nivel = 24, rig = "humanoide", cor = rgb(58, 44, 50), cor2 = rgb(255, 95, 30), escala = 1.45,
		vel = 16, visao = 46, alcance = 9, preparo = 0.55, chefe = false, extra = "algoz", essencia = 0 },
	dragao = { id = "dragao", nome = "Ignaroth, o Fim dos Dias", nivel = 28, rig = "dragao", cor = rgb(120, 25, 25), cor2 = rgb(255, 140, 30), escala = 2.6,
		vel = 15, visao = 95, alcance = 20, preparo = 0.8, chefe = true, extra = "", essencia = 6 },
} :: { [string]: Inimigo }

Config.NPCs = {
	{ id = "lyra", nome = "Anciã Lyra", papel = "Missões", x = 0, z = -34, rot = 180, cor = rgb(120, 80, 190), cor2 = rgb(255, 225, 140) },
	{ id = "bren", nome = "Capitão Bren", papel = "Missões", x = 36, z = -22, rot = 130, cor = rgb(70, 100, 160), cor2 = rgb(220, 60, 60) },
	{ id = "kael", nome = "Kael, o Ferreiro", papel = "Armas e poções", x = -40, z = -10, rot = -100, cor = rgb(130, 75, 45), cor2 = rgb(255, 150, 60) },
	{ id = "mira", nome = "Mira das Sinas", papel = "Roleta e despertar", x = -24, z = 34, rot = -35, cor = rgb(40, 60, 120), cor2 = rgb(130, 240, 255) },
	{ id = "orin", nome = "Orin, o Caçador", papel = "Contratos", x = 32, z = 28, rot = 45, cor = rgb(60, 95, 60), cor2 = rgb(230, 200, 120) },
}

Config.Missoes = {
	{ id = "m1", npc = "lyra", titulo = "Gosma no Portão", tipo = "matar", alvo = "gosma", qtd = 8, texto = "Derrote gosmas", nivel = 1, xp = 120, ouro = 60, giros = 0, x = 0, z = -240,
		fala = "A roleta escolheu sua raça, mas quem escolhe seu destino é você. Gosmas cercam o portão norte. Limpe o caminho.", fim = "Nem todos voltam da primeira luta. Você voltou." },
	{ id = "m2", npc = "bren", titulo = "Uivos na Mata", tipo = "matar", alvo = "lobo", qtd = 10, texto = "Derrote lobos sombrios", nivel = 2, xp = 260, ouro = 110, giros = 0, x = -110, z = -410,
		fala = "Três patrulhas entraram na floresta. Só o cavalo voltou. Os lobos não caçam por fome: algo os controla.", fim = "Os olhos deles brilhavam? Então é pior do que eu pensava." },
	{ id = "m3", npc = "lyra", titulo = "Flores de Luar", tipo = "coletar", alvo = "flor", qtd = 5, texto = "Colha flores de luar", nivel = 4, xp = 420, ouro = 140, giros = 1, x = 130, z = -430,
		fala = "O Ent que protegia a floresta apodreceu por dentro. Traga flores de luar e eu quebro a casca que o protege.", fim = "Sinta o perfume. É a última coisa boa que restou naquela mata." },
	{ id = "m4", npc = "bren", titulo = "O Coração da Floresta", tipo = "matar", alvo = "ent", qtd = 1, texto = "Derrote Raizgard", nivel = 5, xp = 800, ouro = 300, giros = 1, x = 0, z = -640,
		fala = "Raizgard acordou. Quando o chão ficar vermelho, saia de perto. Quem ficou parado não voltou para contar.", fim = "Você derrubou uma lenda. No peito dele havia um selo real do deserto." },
	{ id = "m5", npc = "kael", titulo = "Rumo às Areias", tipo = "visitar", alvo = "oasis", qtd = 1, texto = "Encontre o oásis", nivel = 6, xp = 500, ouro = 150, giros = 0, x = 300, z = 60,
		fala = "Conheço esse selo: é de Amenhur, o rei que mandou apagar o próprio nome. Siga para o leste até o oásis.", fim = "Então o oásis ainda existe. Meu irmão dizia a verdade." },
	{ id = "m6", npc = "kael", titulo = "Ossos Inquietos", tipo = "matar", alvo = "esqueleto", qtd = 14, texto = "Derrote esqueletos do areal", nivel = 7, xp = 1100, ouro = 280, giros = 1, x = 430, z = -70,
		fala = "Os soldados do faraó se levantaram. Um deles usa o elmo do meu irmão. Dê descanso a eles.", fim = "Obrigado. Agora ele pode dormir." },
	{ id = "m7", npc = "lyra", titulo = "Cerco ao Obelisco", tipo = "defender", alvo = "obelisco", qtd = 3, texto = "Vença as ondas no obelisco", nivel = 9, xp = 1900, ouro = 450, giros = 1, x = 560, z = 110,
		fala = "O obelisco mantém Amenhur preso. Toque nele e resista a três ondas. Se você cair, o deserto cai junto.", fim = "O selo aguentou, mas ele viu você. Agora ele sabe seu nome." },
	{ id = "m8", npc = "bren", titulo = "O Rei Sem Nome", tipo = "matar", alvo = "farao", qtd = 1, texto = "Derrote Amenhur", nivel = 11, xp = 3000, ouro = 800, giros = 2, x = 700, z = 0,
		fala = "Chega de defender. Entre na arena dele e termine isso.", fim = "Antes de virar pó, ele riu e apontou para o oeste. O gelo está rachando." },
	{ id = "m9", npc = "lyra", titulo = "Lágrimas de Gelo", tipo = "coletar", alvo = "cristal", qtd = 6, texto = "Recolha cristais eternos", nivel = 13, xp = 3200, ouro = 600, giros = 1, x = -450, z = -120,
		fala = "Os Picos Gelados choram cristais quando o Titã sonha. Recolha seis antes que ele acorde.", fim = "Estão quentes. Cristais de gelo não deveriam ser quentes." },
	{ id = "m10", npc = "orin", titulo = "A Caçada Branca", tipo = "matar", alvo = "yeti", qtd = 14, texto = "Derrote yetis", nivel = 15, xp = 4300, ouro = 900, giros = 1, x = -540, z = 120,
		fala = "Passei vinte invernos caçando yetis. Nunca vi todos descendo a montanha ao mesmo tempo. Estão fugindo de alguma coisa.", fim = "Boa caçada. Agora vá atrás do que assustou os monstros." },
	{ id = "m11", npc = "bren", titulo = "O Titã Desperto", tipo = "matar", alvo = "tita", qtd = 1, texto = "Derrote Hrimor", nivel = 18, xp = 6500, ouro = 1600, giros = 2, x = -700, z = 0,
		fala = "Hrimor era o cadeado, não o monstro. Alguém o enlouqueceu. Não temos escolha: derrube-o.", fim = "O cadeado quebrou. Olhe para o sul. O céu está pegando fogo." },
	{ id = "m12", npc = "orin", titulo = "Portões de Cinza", tipo = "matar", alvo = "algoz", qtd = 18, texto = "Derrote algozes", nivel = 21, xp = 8000, ouro = 1800, giros = 1, x = -100, z = 470,
		fala = "Os Algozes abrem caminho para algo enorme. Corte dezoito deles e o exército perde o rumo.", fim = "Eles recuaram para a cratera. Estão esperando o mestre." },
	{ id = "m13", npc = "lyra", titulo = "A Última Fenda", tipo = "defender", alvo = "fenda", qtd = 3, texto = "Feche a fenda vencendo as ondas", nivel = 23, xp = 10000, ouro = 2200, giros = 2, x = 130, z = 520,
		fala = "A fenda alimenta o dragão. Vou fechá-la daqui, mas preciso que você segure três ondas.", fim = "Fechada. Agora Ignaroth está sozinho e furioso." },
	{ id = "m14", npc = "lyra", titulo = "O Fim dos Dias", tipo = "matar", alvo = "dragao", qtd = 1, texto = "Derrote Ignaroth", nivel = 25, xp = 20000, ouro = 6000, giros = 5, x = 0, z = 690,
		fala = "A roleta girou para todos nós. Você nasceu para esta luta, não importa a raça que caiu. Vá.", fim = "O céu está azul de novo. Vão cantar seu nome por mil anos." },
} :: { Missao }

-- Contratos repetíveis do Orin, escolhidos pelo nível do jogador.
Config.Contratos = {
	{ alvo = "gosma", nivel = 1, qtd = 8, x = 0, z = -240 },
	{ alvo = "lobo", nivel = 3, qtd = 8, x = -110, z = -410 },
	{ alvo = "esqueleto", nivel = 7, qtd = 10, x = 430, z = -70 },
	{ alvo = "escorpiao", nivel = 9, qtd = 10, x = 420, z = 170 },
	{ alvo = "loboGelo", nivel = 13, qtd = 10, x = -340, z = 70 },
	{ alvo = "yeti", nivel = 16, qtd = 10, x = -540, z = 120 },
	{ alvo = "diabrete", nivel = 20, qtd = 12, x = 70, z = 340 },
	{ alvo = "algoz", nivel = 23, qtd = 12, x = -100, z = 470 },
}

Config.Acampamentos = {
	{ tipo = "gosma", x = 0, z = -240, r = 42, n = 8 },
	{ tipo = "lobo", x = -110, z = -410, r = 45, n = 7 },
	{ tipo = "ent", x = 0, z = -640, r = 4, n = 1 },
	{ tipo = "esqueleto", x = 430, z = -70, r = 45, n = 8 },
	{ tipo = "escorpiao", x = 420, z = 170, r = 40, n = 6 },
	{ tipo = "farao", x = 700, z = 0, r = 4, n = 1 },
	{ tipo = "loboGelo", x = -340, z = 70, r = 42, n = 7 },
	{ tipo = "yeti", x = -540, z = 120, r = 45, n = 7 },
	{ tipo = "tita", x = -700, z = 0, r = 4, n = 1 },
	{ tipo = "diabrete", x = 70, z = 340, r = 42, n = 7 },
	{ tipo = "algoz", x = -100, z = 470, r = 45, n = 8 },
	{ tipo = "dragao", x = 0, z = 690, r = 4, n = 1 },
}

Config.Coletas = {
	flor = { nome = "Flor de Luar", x = 130, z = -430, r = 48, n = 9, cor = rgb(190, 140, 255) },
	cristal = { nome = "Cristal Eterno", x = -450, z = -120, r = 48, n = 10, cor = rgb(130, 230, 255) },
} :: { [string]: any }

Config.Defesas = {
	obelisco = { nome = "Obelisco Selado", x = 560, z = 110, cor = rgb(255, 200, 80), ondas = { { "esqueleto", 4 }, { "escorpiao", 5 }, { "esqueleto", 7 } } },
	fenda = { nome = "Fenda Infernal", x = 130, z = 520, cor = rgb(255, 80, 40), ondas = { { "diabrete", 5 }, { "algoz", 5 }, { "algoz", 7 } } },
} :: { [string]: any }

Config.Regioes = {
	vila = { nome = "Vila Aurora", sub = "Zona segura", ceu = rgb(200, 220, 255), nevoa = rgb(190, 210, 235), densidade = 0.28, tinta = rgb(255, 250, 240) },
	floresta = { nome = "Floresta Sussurrante", sub = "Níveis 1 a 6", ceu = rgb(150, 215, 175), nevoa = rgb(120, 175, 140), densidade = 0.36, tinta = rgb(235, 255, 238) },
	deserto = { nome = "Areias de Amenhur", sub = "Níveis 7 a 13", ceu = rgb(255, 215, 150), nevoa = rgb(235, 190, 120), densidade = 0.38, tinta = rgb(255, 244, 222) },
	gelo = { nome = "Picos Gelados", sub = "Níveis 14 a 20", ceu = rgb(200, 230, 255), nevoa = rgb(215, 232, 250), densidade = 0.42, tinta = rgb(228, 242, 255) },
	vulcao = { nome = "Terras de Cinza", sub = "Níveis 21 a 28", ceu = rgb(255, 120, 80), nevoa = rgb(110, 50, 45), densidade = 0.46, tinta = rgb(255, 226, 212) },
} :: { [string]: { nome: string, sub: string, ceu: Color3, nevoa: Color3, densidade: number, tinta: Color3 } }

local porId: { [string]: Raca } = {}
for _, r in Config.Racas do porId[r.id] = r end
Config.RacaPorId = porId
local armas: { [string]: Arma } = {}
for _, a in Config.Armas do armas[a.id] = a end
Config.ArmaPorId = armas

return Config
