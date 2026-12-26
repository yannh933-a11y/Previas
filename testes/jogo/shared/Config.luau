--!strict
-- Todos os números do jogo ficam aqui. Para balancear, mexa só neste arquivo.
local Config = {}

export type Raca = {
	id: string, nome: string, chance: number, vida: number, dano: number, vel: number, evo: number,
	cor: Color3, cor2: Color3, tier: string, passiva: string, roubo: number, critico: number, regen: number,
	ult: string,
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
	{ id = "goblin", nome = "Goblin", chance = 24, vida = 0.78, dano = 0.74, vel = 1.08, evo = 0.32, tier = "Fraquíssima",
		cor = rgb(118, 178, 72), cor2 = rgb(70, 110, 45), passiva = "Ganha 25% mais ouro", roubo = 0, critico = 0.05, regen = 0,
		ult = "Bomba Clandestina" },
	{ id = "humano", nome = "Humano", chance = 24, vida = 0.9, dano = 0.9, vel = 1, evo = 0.24, tier = "Fraca",
		cor = rgb(230, 200, 160), cor2 = rgb(90, 140, 220), passiva = "Ganha 15% mais experiência", roubo = 0, critico = 0.05, regen = 0,
		ult = "Vontade Inabalável" },
	{ id = "elfo", nome = "Elfo", chance = 16, vida = 0.95, dano = 1.1, vel = 1.14, evo = 0.18, tier = "Comum",
		cor = rgb(120, 230, 170), cor2 = rgb(225, 255, 210), passiva = "15% de chance de crítico", roubo = 0, critico = 0.15, regen = 0,
		ult = "Tempestade de Folhas" },
	{ id = "anao", nome = "Anão", chance = 14, vida = 1.35, dano = 1.05, vel = 0.95, evo = 0.17, tier = "Comum",
		cor = rgb(225, 145, 65), cor2 = rgb(255, 205, 110), passiva = "Pele de pedra: muita vida", roubo = 0, critico = 0.05, regen = 0,
		ult = "Martelo da Montanha" },
	{ id = "orc", nome = "Orc", chance = 10, vida = 1.45, dano = 1.3, vel = 1, evo = 0.14, tier = "Rara",
		cor = rgb(85, 150, 90), cor2 = rgb(200, 60, 50), passiva = "Golpes brutais", roubo = 0, critico = 0.08, regen = 0,
		ult = "Fúria do Clã" },
	{ id = "vampiro", nome = "Vampiro", chance = 6, vida = 1.35, dano = 1.5, vel = 1.15, evo = 0.12, tier = "Rara",
		cor = rgb(200, 25, 60), cor2 = rgb(90, 0, 40), passiva = "Rouba 8% do dano como vida", roubo = 0.08, critico = 0.1, regen = 0,
		ult = "Eclipse de Sangue" },
	{ id = "lobisomem", nome = "Lobisomem", chance = 3.5, vida = 1.7, dano = 1.7, vel = 1.25, evo = 0.1, tier = "Épica",
		cor = rgb(120, 130, 160), cor2 = rgb(255, 210, 90), passiva = "Veloz, regenera vida sempre", roubo = 0, critico = 0.15, regen = 0.01,
		ult = "Uivo da Lua Cheia" },
	{ id = "demonio", nome = "Demônio", chance = 1.6, vida = 2, dano = 2.1, vel = 1.15, evo = 0.08, tier = "Lendária",
		cor = rgb(255, 70, 30), cor2 = rgb(80, 10, 20), passiva = "Chamas do abismo", roubo = 0.03, critico = 0.15, regen = 0,
		ult = "Portão do Abismo" },
	{ id = "dragao", nome = "Dragônico", chance = 0.7, vida = 2.6, dano = 2.6, vel = 1.15, evo = 0.07, tier = "Mítica",
		cor = rgb(255, 165, 30), cor2 = rgb(190, 40, 20), passiva = "Escamas ancestrais", roubo = 0, critico = 0.18, regen = 0.01,
		ult = "Sopro do Fim" },
	{ id = "celestial", nome = "Celestial", chance = 0.2, vida = 3.4, dano = 3.4, vel = 1.3, evo = 0.06, tier = "Divina",
		cor = rgb(255, 240, 170), cor2 = rgb(140, 210, 255), passiva = "Poder absoluto e regeneração", roubo = 0.05, critico = 0.25, regen = 0.02,
		ult = "Julgamento dos Céus" },
} :: { Raca }

Config.Armas = {
	{ id = "madeira", nome = "Espada de Treino", dano = 4, preco = 0, nivel = 1, cor = rgb(150, 105, 65), tam = 3.4, neon = false },
	{ id = "ferro", nome = "Lâmina de Ferro", dano = 10, preco = 150, nivel = 3, cor = rgb(190, 195, 205), tam = 3.8, neon = false },
	{ id = "bosque", nome = "Presa do Bosque", dano = 18, preco = 500, nivel = 7, cor = rgb(80, 220, 120), tam = 4.1, neon = true },
	{ id = "solar", nome = "Cimitarra Solar", dano = 30, preco = 1300, nivel = 12, cor = rgb(255, 200, 70), tam = 4.4, neon = true },
	{ id = "gelida", nome = "Lamento Gélido", dano = 46, preco = 3000, nivel = 18, cor = rgb(110, 210, 255), tam = 4.7, neon = true },
	{ id = "ignea", nome = "Ruína Ígnea", dano = 70, preco = 6500, nivel = 25, cor = rgb(255, 90, 35), tam = 5.2, neon = true },
} :: { Arma }

-- Habilidades: 6 por raça, até 3 na barra. "trava" prende o jogador no lugar ao lançar.
export type Poder = {
	nome: string, icone: string, desc: string, nivel: number, forma: string, clipe: string, mult: number, recarga: number,
	raio: number, alcance: number, atraso: number, trava: number, golpes: number, cura: number, roubo: number, intocavel: number,
	status: string, dura: number, contra: string, puxa: boolean, vis: string,
	bDano: number, bVel: number, bEscudo: number, bRegen: number,
}
Config.NIVEIS_PODER = { 1, 4, 8, 13, 18, 24 }
Config.SLOTS = 3
Config.STATUS = {
	sangra = "Sangramento", queima = "Queimadura", lento = "Lentidão", atordoa = "Atordoamento", fraco = "Marca",
} :: { [string]: string }
-- momento do impacto e trava de cada animação de lançamento
local CLIPE: { [string]: { number } } = {
	garra = { 0.3, 0.28 }, estocada = { 0.34, 0.3 }, impacto = { 0.46, 0.38 }, giro = { 0.32, 0.3 },
	invocar = { 0.56, 0.4 }, avanco = { 0.28, 0.25 }, concentrar = { 0.32, 0.3 }, ult = { 0.78, 0.45 },
}
local function P(nivel: number, icone: string, nome: string, forma: string, clipe: string, mult: number, recarga: number, raio: number, desc: string, o: { [string]: any }?): Poder
	local r: any = {
		nome = nome, icone = icone, desc = desc, nivel = nivel, forma = forma, clipe = clipe, mult = mult, recarga = recarga, raio = raio, alcance = 0,
		atraso = CLIPE[clipe][1], trava = CLIPE[clipe][2], golpes = 1, cura = 0, roubo = 0, intocavel = 0, status = "", dura = 0, contra = "",
		puxa = false, vis = "", bDano = 0, bVel = 0, bEscudo = 0, bRegen = 0,
	}
	for k, v in o or {} do r[k] = v end
	return r
end

Config.Poderes = {
	goblin = {
		P(1, "🗡️", "Facada Suja", "cone", "garra", 2.1, 6, 12, "Corte traiçoeiro que faz sangrar", { status = "sangra", dura = 4 }),
		P(4, "💨", "Fuga Covarde", "avanco", "avanco", 1.4, 8, 6, "Corre entre os inimigos sem ser atingido", { alcance = 30, intocavel = 0.5 }),
		P(8, "🧨", "Bombinha", "projetil", "estocada", 2.8, 9, 9, "Explode e atordoa por um instante", { alcance = 42, status = "atordoa", dura = 0.9, vis = "explode" }),
		P(13, "🪤", "Armadilha de Ferro", "frente", "invocar", 2.6, 14, 14, "Prende e puxa todos para o centro", { alcance = 18, puxa = true, status = "lento", dura = 4 }),
		P(18, "💰", "Ganância", "buff", "concentrar", 0, 26, 12, "Fica rápido e bate mais forte por 8 segundos", { dura = 8, bDano = 0.4, bVel = 0.3 }),
		P(24, "💣", "Bomba Clandestina", "frente", "ult", 7, 36, 26, "A maior bomba que um goblin já roubou", { alcance = 16, status = "queima", dura = 5, vis = "explode" }),
	},
	humano = {
		P(1, "⚔️", "Corte Firme", "cone", "garra", 2.2, 6, 13, "Golpe amplo e confiável"),
		P(4, "🛡️", "Postura de Guarda", "buff", "concentrar", 0, 16, 10, "Reduz o dano recebido por 5 segundos", { dura = 5, bEscudo = 0.45 }),
		P(8, "🏃", "Investida Heroica", "avanco", "avanco", 2.5, 10, 7, "Atravessa o campo e atordoa quem estiver no caminho", { alcance = 34, status = "atordoa", dura = 0.8 }),
		P(13, "🚩", "Estandarte", "buff", "invocar", 0, 24, 16, "Mais dano e cura contínua por 8 segundos", { dura = 8, bDano = 0.3, bRegen = 0.03 }),
		P(18, "🌟", "Golpe Julgador", "frente", "impacto", 4.2, 16, 15, "Dano muito maior em alvos atordoados", { alcance = 12, contra = "atordoa", vis = "pilar" }),
		P(24, "🔥", "Vontade Inabalável", "area", "ult", 6.5, 36, 24, "Explode em força e recupera um terço da vida", { cura = 0.33, vis = "pilar" }),
	},
	elfo = {
		P(1, "🍃", "Lâmina de Folha", "projetil", "estocada", 2, 5, 6, "Projétil rápido que marca o alvo", { alcance = 55, status = "fraco", dura = 5 }),
		P(4, "🌬️", "Passo do Vento", "avanco", "avanco", 1.5, 7, 6, "Deslize longo e intocável", { alcance = 40, intocavel = 0.55 }),
		P(8, "🌿", "Raízes Vivas", "frente", "invocar", 2.4, 12, 16, "Raízes prendem quem estiver na área", { alcance = 24, status = "atordoa", dura = 1.5, vis = "erupcao" }),
		P(13, "🏹", "Chuva de Flechas", "chuva", "invocar", 1, 14, 18, "Sete saraivadas sobre a área", { alcance = 26, golpes = 7, contra = "fraco" }),
		P(18, "🌸", "Bênção do Bosque", "buff", "concentrar", 0, 24, 14, "Velocidade e cura por 8 segundos", { dura = 8, bVel = 0.25, bRegen = 0.045 }),
		P(24, "🌪️", "Tempestade de Folhas", "area", "ult", 1.5, 35, 27, "Um furacão que corta seis vezes", { golpes = 6, puxa = true, contra = "fraco", vis = "furacao" }),
	},
	anao = {
		P(1, "🔨", "Martelada", "frente", "impacto", 2.6, 7, 11, "Racha o chão e deixa lentos os inimigos", { alcance = 8, status = "lento", dura = 3, vis = "erupcao" }),
		P(4, "🪨", "Pele de Granito", "buff", "concentrar", 0, 16, 10, "Reduz muito o dano por 6 segundos", { dura = 6, bEscudo = 0.55 }),
		P(8, "🌋", "Fenda", "linha", "impacto", 3, 10, 8, "Uma rachadura que corre em linha reta", { alcance = 48, vis = "erupcao" }),
		P(13, "🌀", "Giro do Machado", "area", "giro", 1.2, 13, 15, "Três voltas esmagadoras", { golpes = 3 }),
		P(18, "🍺", "Última Rodada", "buff", "concentrar", 0, 26, 12, "Cura na hora e bate mais forte", { dura = 7, bDano = 0.35, cura = 0.3 }),
		P(24, "⛰️", "Martelo da Montanha", "area", "ult", 7.2, 37, 28, "Terremoto que atordoa tudo em volta", { status = "atordoa", dura = 1.8, vis = "erupcao" }),
	},
	orc = {
		P(1, "🪓", "Machadada", "cone", "garra", 2.4, 6, 14, "Golpe pesado que faz sangrar", { status = "sangra", dura = 4 }),
		P(4, "🐗", "Investida Brutal", "avanco", "avanco", 2.2, 9, 8, "Derruba quem estiver no caminho", { alcance = 32, status = "atordoa", dura = 0.7 }),
		P(8, "📢", "Grito de Guerra", "area", "invocar", 1.4, 14, 20, "Inimigos recebem mais dano; você bate mais", { status = "fraco", dura = 6, bDano = 0.25 }),
		P(13, "💢", "Esmagar", "frente", "impacto", 3.8, 12, 13, "Dano extra em quem sangra", { alcance = 10, contra = "sangra", vis = "erupcao" }),
		P(18, "🩸", "Sede de Sangue", "buff", "concentrar", 0, 25, 12, "Rouba vida a cada golpe por 8 segundos", { dura = 8, roubo = 0.12, bVel = 0.15 }),
		P(24, "👹", "Fúria do Clã", "area", "ult", 1.9, 36, 24, "Quatro impactos cada vez maiores", { golpes = 4, vis = "erupcao" }),
	},
	vampiro = {
		P(1, "🩸", "Garra Carmesim", "cone", "garra", 2.2, 5.5, 13, "Três rasgos que abrem sangramento", { status = "sangra", dura = 5, roubo = 0.1 }),
		P(4, "🌫️", "Forma de Névoa", "avanco", "avanco", 1.4, 8, 6, "Vira névoa: atravessa tudo sem ser atingido", { alcance = 38, intocavel = 0.6, status = "lento", dura = 2 }),
		P(8, "🔱", "Lança de Sangue", "projetil", "estocada", 3, 9, 7, "Perfura em linha. Dano extra em quem sangra", { alcance = 58, contra = "sangra", vis = "lanca" }),
		P(13, "🍷", "Festim", "area", "invocar", 2.8, 14, 18, "Puxa o sangue ao redor e cura você", { puxa = true, roubo = 0.35, contra = "sangra" }),
		P(18, "🦇", "Enxame Noturno", "chuva", "invocar", 1.1, 17, 20, "Morcegos mergulham sobre a área", { alcance = 24, golpes = 8, status = "sangra", dura = 4, vis = "morcego" }),
		P(24, "🌑", "Eclipse de Sangue", "area", "ult", 7.5, 35, 28, "A lua sangra. Dano enorme e muita cura", { roubo = 0.2, contra = "sangra", vis = "eclipse" }),
	},
	lobisomem = {
		P(1, "🐾", "Rasgo Feral", "cone", "garra", 2.2, 5, 13, "Garras velozes que fazem sangrar", { status = "sangra", dura = 4 }),
		P(4, "🐺", "Bote", "avanco", "avanco", 2, 6.5, 7, "Salta sobre a presa", { alcance = 36, contra = "sangra" }),
		P(8, "🌕", "Uivo", "area", "invocar", 1.2, 14, 22, "Assusta os inimigos e acelera você", { status = "lento", dura = 4, bVel = 0.3, bDano = 0.15 }),
		P(13, "💥", "Frenesi", "cone", "garra", 0.95, 11, 14, "Cinco golpes em sequência", { golpes = 5, contra = "sangra" }),
		P(18, "❤️‍🔥", "Instinto Selvagem", "buff", "concentrar", 0, 24, 12, "Regeneração brutal por 7 segundos", { dura = 7, bRegen = 0.06, bVel = 0.2 }),
		P(24, "🌝", "Uivo da Lua Cheia", "area", "ult", 7.6, 34, 28, "A lua cheia cai sobre os inimigos", { status = "atordoa", dura = 1.2, vis = "pilar" }),
	},
	demonio = {
		P(1, "🔥", "Garra Infernal", "cone", "garra", 2.3, 5.5, 14, "Rasgo em chamas", { status = "queima", dura = 5 }),
		P(4, "☄️", "Bola de Fogo", "projetil", "estocada", 2.6, 7, 10, "Explode no primeiro alvo", { alcance = 60, status = "queima", dura = 4, vis = "explode" }),
		P(8, "👁️", "Salto Sombrio", "avanco", "avanco", 2.2, 8, 8, "Atravessa as sombras deixando fogo", { alcance = 42, intocavel = 0.5, status = "queima", dura = 3 }),
		P(13, "⛓️", "Correntes do Abismo", "frente", "invocar", 3, 13, 18, "Arrasta todos para o centro", { alcance = 22, puxa = true, status = "atordoa", dura = 0.9 }),
		P(18, "🌋", "Erupção", "chuva", "impacto", 1.3, 16, 20, "Colunas de fogo brotam do chão", { alcance = 22, golpes = 7, contra = "queima", vis = "erupcao" }),
		P(24, "🚪", "Portão do Abismo", "area", "ult", 8, 35, 30, "Abre o inferno sob os inimigos", { status = "queima", dura = 6, contra = "queima", vis = "eclipse" }),
	},
	dragao = {
		P(1, "🐉", "Garra Dracônica", "cone", "garra", 2.4, 5.5, 15, "Golpe largo e pesado", { status = "queima", dura = 3 }),
		P(4, "🔥", "Baforada", "cone", "estocada", 0.8, 8, 22, "Quatro ondas de fogo à frente", { golpes = 4, status = "queima", dura = 5, vis = "sopro" }),
		P(8, "🪽", "Mergulho Alado", "avanco", "avanco", 2.8, 9, 9, "Voo rasante que atordoa", { alcance = 46, intocavel = 0.45, status = "atordoa", dura = 0.8 }),
		P(13, "🛡️", "Escamas Ancestrais", "buff", "concentrar", 0, 20, 12, "Quase indestrutível por 6 segundos", { dura = 6, bEscudo = 0.6, bRegen = 0.02 }),
		P(18, "☄️", "Chuva de Meteoros", "chuva", "invocar", 1.6, 17, 24, "O céu desaba sobre a área", { alcance = 28, golpes = 7, contra = "queima", vis = "meteoro" }),
		P(24, "💫", "Sopro do Fim", "linha", "ult", 9, 36, 16, "Um raio que apaga tudo à frente", { alcance = 80, contra = "queima", vis = "raio" }),
	},
	celestial = {
		P(1, "✨", "Corte de Luz", "projetil", "garra", 2.4, 5, 8, "Lâmina de luz que voa longe", { alcance = 50, status = "fraco", dura = 5 }),
		P(4, "🕊️", "Ascensão", "avanco", "avanco", 1.8, 7, 7, "Deslize de luz intocável", { alcance = 44, intocavel = 0.6 }),
		P(8, "☀️", "Raio Solar", "frente", "invocar", 3.2, 10, 15, "Coluna de luz no alvo", { alcance = 26, contra = "fraco", vis = "pilar" }),
		P(13, "🙏", "Graça Divina", "buff", "concentrar", 0, 20, 14, "Cura, escudo e força por 7 segundos", { dura = 7, cura = 0.3, bEscudo = 0.35, bDano = 0.25 }),
		P(18, "⚡", "Espadas do Céu", "chuva", "invocar", 1.7, 16, 24, "Oito lâminas caem do céu", { alcance = 26, golpes = 8, contra = "fraco", vis = "espada" }),
		P(24, "👼", "Julgamento dos Céus", "area", "ult", 10, 36, 36, "A sentença final", { cura = 0.4, contra = "fraco", vis = "pilar" }),
	},
} :: { [string]: { Poder } }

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
	guarda = { id = "guarda", nome = "Guarda Carmesim", nivel = 27, rig = "humanoide", cor = rgb(54, 20, 30), cor2 = rgb(255, 50, 75), escala = 1.3,
		vel = 17, visao = 46, alcance = 9, preparo = 0.55, chefe = false, extra = "guarda", essencia = 0 },
	conde = { id = "conde", nome = "Conde Valdren, o Primeiro Vampiro", nivel = 32, rig = "humanoide", cor = rgb(38, 14, 24), cor2 = rgb(255, 40, 70), escala = 2.4,
		vel = 18, visao = 85, alcance = 13, preparo = 0.62, chefe = true, extra = "conde", essencia = 8 },
} :: { [string]: Inimigo }

Config.NPCs = {
	{ id = "lyra", nome = "Anciã Lyra", papel = "Missões", x = 0, z = -34, rot = 180, cor = rgb(120, 80, 190), cor2 = rgb(255, 225, 140) },
	{ id = "bren", nome = "Capitão Bren", papel = "Missões", x = 36, z = -22, rot = 130, cor = rgb(70, 100, 160), cor2 = rgb(220, 60, 60) },
	{ id = "kael", nome = "Kael, o Ferreiro", papel = "Armas e poções", x = -40, z = -10, rot = -100, cor = rgb(130, 75, 45), cor2 = rgb(255, 150, 60) },
	{ id = "mira", nome = "Mira das Sinas", papel = "Roleta e despertar", x = -24, z = 34, rot = -35, cor = rgb(40, 60, 120), cor2 = rgb(130, 240, 255) },
	{ id = "orin", nome = "Orin, o Caçador", papel = "Contratos", x = 32, z = 28, rot = 45, cor = rgb(60, 95, 60), cor2 = rgb(230, 200, 120) },
}

Config.Missoes = {
	{ id = "m1", npc = "lyra", titulo = "Gosma no Portão", tipo = "matar", alvo = "gosma", qtd = 8, texto = "Derrote gosmas", nivel = 1, xp = 120, ouro = 60, giros = 0, x = 0, z = -418,
		fala = "A roleta escolheu sua raça, mas quem escolhe seu destino é você. Gosmas cercam o portão norte. Limpe o caminho.", fim = "Nem todos voltam da primeira luta. Você voltou." },
	{ id = "m2", npc = "bren", titulo = "Uivos na Mata", tipo = "matar", alvo = "lobo", qtd = 10, texto = "Derrote lobos sombrios", nivel = 2, xp = 260, ouro = 110, giros = 0, x = -191, z = -713,
		fala = "Três patrulhas entraram na floresta. Só o cavalo voltou. Os lobos não caçam por fome: algo os controla.", fim = "Os olhos deles brilhavam? Então é pior do que eu pensava." },
	{ id = "m3", npc = "lyra", titulo = "Flores de Luar", tipo = "coletar", alvo = "flor", qtd = 5, texto = "Colha flores de luar", nivel = 4, xp = 420, ouro = 140, giros = 1, x = 226, z = -748,
		fala = "O Ent que protegia a floresta apodreceu por dentro. Traga flores de luar e eu quebro a casca que o protege.", fim = "Sinta o perfume. É a última coisa boa que restou naquela mata." },
	{ id = "m4", npc = "bren", titulo = "O Coração da Floresta", tipo = "matar", alvo = "ent", qtd = 1, texto = "Derrote Raizgard", nivel = 5, xp = 800, ouro = 300, giros = 1, x = 0, z = -1114,
		fala = "Raizgard acordou. Quando o chão ficar vermelho, saia de perto. Quem ficou parado não voltou para contar.", fim = "Você derrubou uma lenda. No peito dele havia um selo real do deserto." },
	{ id = "m5", npc = "kael", titulo = "Rumo às Areias", tipo = "visitar", alvo = "oasis", qtd = 1, texto = "Encontre o oásis", nivel = 6, xp = 500, ouro = 150, giros = 0, x = 522, z = 104,
		fala = "Conheço esse selo: é de Amenhur, o rei que mandou apagar o próprio nome. Siga para o leste até o oásis.", fim = "Então o oásis ainda existe. Meu irmão dizia a verdade." },
	{ id = "m6", npc = "kael", titulo = "Ossos Inquietos", tipo = "matar", alvo = "esqueleto", qtd = 14, texto = "Derrote esqueletos do areal", nivel = 7, xp = 1100, ouro = 280, giros = 1, x = 748, z = -122,
		fala = "Os soldados do faraó se levantaram. Um deles usa o elmo do meu irmão. Dê descanso a eles.", fim = "Obrigado. Agora ele pode dormir." },
	{ id = "m7", npc = "lyra", titulo = "Cerco ao Obelisco", tipo = "defender", alvo = "obelisco", qtd = 3, texto = "Vença as ondas no obelisco", nivel = 9, xp = 1900, ouro = 450, giros = 1, x = 974, z = 191,
		fala = "O obelisco mantém Amenhur preso. Toque nele e resista a três ondas. Se você cair, o deserto cai junto.", fim = "O selo aguentou, mas ele viu você. Agora ele sabe seu nome." },
	{ id = "m8", npc = "bren", titulo = "O Rei Sem Nome", tipo = "matar", alvo = "farao", qtd = 1, texto = "Derrote Amenhur", nivel = 11, xp = 3000, ouro = 800, giros = 2, x = 1218, z = 0,
		fala = "Chega de defender. Entre na arena dele e termine isso.", fim = "Antes de virar pó, ele riu e apontou para o oeste. O gelo está rachando." },
	{ id = "m9", npc = "lyra", titulo = "Lágrimas de Gelo", tipo = "coletar", alvo = "cristal", qtd = 6, texto = "Recolha cristais eternos", nivel = 13, xp = 3200, ouro = 600, giros = 1, x = -783, z = -209,
		fala = "Os Picos Gelados choram cristais quando o Titã sonha. Recolha seis antes que ele acorde.", fim = "Estão quentes. Cristais de gelo não deveriam ser quentes." },
	{ id = "m10", npc = "orin", titulo = "A Caçada Branca", tipo = "matar", alvo = "yeti", qtd = 14, texto = "Derrote yetis", nivel = 15, xp = 4300, ouro = 900, giros = 1, x = -940, z = 209,
		fala = "Passei vinte invernos caçando yetis. Nunca vi todos descendo a montanha ao mesmo tempo. Estão fugindo de alguma coisa.", fim = "Boa caçada. Agora vá atrás do que assustou os monstros." },
	{ id = "m11", npc = "bren", titulo = "O Titã Desperto", tipo = "matar", alvo = "tita", qtd = 1, texto = "Derrote Hrimor", nivel = 18, xp = 6500, ouro = 1600, giros = 2, x = -1218, z = 0,
		fala = "Hrimor era o cadeado, não o monstro. Alguém o enlouqueceu. Não temos escolha: derrube-o.", fim = "O cadeado quebrou. Olhe para o sul. O céu está pegando fogo." },
	{ id = "m12", npc = "orin", titulo = "Portões de Cinza", tipo = "matar", alvo = "algoz", qtd = 18, texto = "Derrote algozes", nivel = 21, xp = 8000, ouro = 1800, giros = 1, x = -174, z = 818,
		fala = "Os Algozes abrem caminho para algo enorme. Corte dezoito deles e o exército perde o rumo.", fim = "Eles recuaram para a cratera. Estão esperando o mestre." },
	{ id = "m13", npc = "lyra", titulo = "A Última Fenda", tipo = "defender", alvo = "fenda", qtd = 3, texto = "Feche a fenda vencendo as ondas", nivel = 23, xp = 10000, ouro = 2200, giros = 2, x = 226, z = 905,
		fala = "A fenda alimenta o dragão. Vou fechá-la daqui, mas preciso que você segure três ondas.", fim = "Fechada. Agora Ignaroth está sozinho e furioso." },
	{ id = "m14", npc = "lyra", titulo = "O Fim dos Dias", tipo = "matar", alvo = "dragao", qtd = 1, texto = "Derrote Ignaroth", nivel = 25, xp = 20000, ouro = 6000, giros = 5, x = 0, z = 1201,
		fala = "A roleta girou para todos nós. Você nasceu para esta luta, não importa a raça que caiu. Vá.", fim = "O céu está azul de novo. Vão cantar seu nome por mil anos." },
} :: { Missao }

-- Contratos repetíveis do Orin, escolhidos pelo nível do jogador.
Config.Contratos = {
	{ alvo = "gosma", nivel = 1, qtd = 8, x = 0, z = -418 },
	{ alvo = "lobo", nivel = 3, qtd = 8, x = -191, z = -713 },
	{ alvo = "esqueleto", nivel = 7, qtd = 10, x = 748, z = -122 },
	{ alvo = "escorpiao", nivel = 9, qtd = 10, x = 731, z = 296 },
	{ alvo = "loboGelo", nivel = 13, qtd = 10, x = -592, z = 122 },
	{ alvo = "yeti", nivel = 16, qtd = 10, x = -940, z = 209 },
	{ alvo = "diabrete", nivel = 20, qtd = 12, x = 122, z = 592 },
	{ alvo = "algoz", nivel = 23, qtd = 12, x = -174, z = 818 },
	{ alvo = "guarda", nivel = 27, qtd = 12, x = -690, z = -700 },
	{ alvo = "conde", nivel = 31, qtd = 1, x = -850, z = -862 },
}

Config.Acampamentos = {
	{ tipo = "gosma", x = 0, z = -418, r = 78, n = 8 },
	{ tipo = "lobo", x = -191, z = -713, r = 78, n = 7 },
	{ tipo = "ent", x = 0, z = -1114, r = 4, n = 1 },
	{ tipo = "esqueleto", x = 748, z = -122, r = 78, n = 8 },
	{ tipo = "escorpiao", x = 731, z = 296, r = 78, n = 6 },
	{ tipo = "farao", x = 1218, z = 0, r = 4, n = 1 },
	{ tipo = "loboGelo", x = -592, z = 122, r = 78, n = 7 },
	{ tipo = "yeti", x = -940, z = 209, r = 78, n = 7 },
	{ tipo = "tita", x = -1218, z = 0, r = 4, n = 1 },
	{ tipo = "diabrete", x = 122, z = 592, r = 78, n = 7 },
	{ tipo = "algoz", x = -174, z = 818, r = 78, n = 8 },
	{ tipo = "dragao", x = 0, z = 1201, r = 4, n = 1 },
	{ tipo = "guarda", x = -690, z = -700, r = 82, n = 7 },
	{ tipo = "conde", x = -850, z = -862, r = 4, n = 1 },
}

Config.Coletas = {
	flor = { nome = "Flor de Luar", x = 226, z = -748, r = 85, n = 10, cor = rgb(190, 140, 255) },
	cristal = { nome = "Cristal Eterno", x = -783, z = -209, r = 85, n = 11, cor = rgb(130, 230, 255) },
} :: { [string]: any }

Config.Defesas = {
	obelisco = { nome = "Obelisco Selado", x = 974, z = 191, cor = rgb(255, 200, 80), ondas = { { "esqueleto", 4 }, { "escorpiao", 5 }, { "esqueleto", 7 } } },
	fenda = { nome = "Fenda Infernal", x = 226, z = 905, cor = rgb(255, 80, 40), ondas = { { "diabrete", 5 }, { "algoz", 5 }, { "algoz", 7 } } },
} :: { [string]: any }

-- pedras de viagem: toque uma vez para liberar
Config.Pedras = {
	{ id = "vila", nome = "Vila Aurora", x = 22, z = -52 },
	{ id = "floresta", nome = "Clareira da Árvore-Mãe", x = 40, z = -720 },
	{ id = "deserto", nome = "Oásis Esquecido", x = 520, z = 60 },
	{ id = "gelo", nome = "Passo da Espinha", x = -640, z = 40 },
	{ id = "vulcao", nome = "Portão de Cinzas", x = 40, z = 760 },
	{ id = "castelo", nome = "Castelo Carmesim", x = -585, z = -590 },
}
-- baús escondidos fora das estradas
Config.Baus = {
	{ x = 400, z = -600 }, { x = -330, z = -1010 }, { x = 420, z = -960 }, { x = 640, z = -380 }, { x = 980, z = -250 },
	{ x = 1010, z = 330 }, { x = 560, z = 520 }, { x = -480, z = 420 }, { x = -930, z = 330 }, { x = -1010, z = -330 },
	{ x = -350, z = 760 }, { x = 420, z = 900 }, { x = -300, z = 1040 }, { x = -770, z = -905 },
}

Config.Regioes = {
	castelo = { nome = "Castelo Carmesim", sub = "Níveis 26 a 32", ceu = rgb(150, 60, 80), nevoa = rgb(70, 18, 32), densidade = 0.5, tinta = rgb(255, 218, 222) },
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
