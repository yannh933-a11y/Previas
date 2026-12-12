/* SABORES FIT · dados da prévia. Preços em centavos. "a confirmar" = perguntar à loja. */
window.DADOS = {
  previa: "Prévia feita para Sabores Fit",

  loja: {
    nome: "Sabores Fit",
    responsavel: null, // nome da dona: a confirmar
    complemento: "Marmitas fit congeladas",
    descricao: "Alimentação saudável com praticidade e muito sabor.",
    selos: ["Marmitas congeladas", "Contagem · MG"],
    cidade: "Contagem · MG",
    aPartirDe: "Combos a partir de R$ 18,00 por marmita",
    status: "Peça pelo WhatsApp",
    whatsapp: "5531997363839",
    instagram: "saboress_fit",
    rodape: "Comida saudável, sabor de verdade!"
  },

  banner: { linha1: "Comida saudável,", destaque: "sabor de verdade!", linha2: "" },

  tema: {
    "green-900": "#26211A", "green-700": "#4B6B1E", "green-500": "#5C8A23", "green-100": "#F6EFCF",
    "cream": "#FFFBEE", "line": "#EFE4C0", "orange": "#D9822B", "orange-ink": "#A85A0D", "yellow": "#F5C518"
  },

  /* Referência R$ 20,00 = preço por marmita no combo de 10 (R$ 200,00) */
  linhas: [
    {
      id: "congeladas", nome: "Marmitas fit congeladas", gramas: null, referencia: 2000, padrao: 10,
      foto: "fotos/marmitas.jpg",
      descricao: "Escolha até 3 sabores diferentes a cada 10 marmitas. Exceto frutos do mar.",
      combos: { 10: 20000, 20: 38000, 30: 54000 }
    }
  ],
  selosCombo: {},
  avisoPix: "Frutos do mar (tilápia e salmão) são vendidos à parte, na seção Especiais.",

  semana: {
    titulo: "Sabores das marmitas",
    aba: "Sabores",
    nota: "Low carb e vegetarianas (320 a 350g) com arroz branco ou integral: informe na observação. Se entram nos combos: a confirmar.",
    maxSaboresPor10: 3,
    carolEscolhe: false,
    sabores: [
      { id: "t1", grupo: "Tradicionais", nome: "Frango em iscas", acomp: "Arroz e mix de legumes" },
      { id: "t2", grupo: "Tradicionais", nome: "Patinho em iscas acebolado", acomp: "Arroz e mix de legumes" },
      { id: "t3", grupo: "Tradicionais", nome: "Escondidinho", acomp: "Batata ou mandioca, com frango ou patinho desfiado" },
      { id: "t4", grupo: "Tradicionais", nome: "Frango xadrez", acomp: "Com arroz" },
      { id: "t5", grupo: "Tradicionais", nome: "Galinhada Fit", acomp: "" },
      { id: "t6", grupo: "Tradicionais", nome: "Feijoada Fit", acomp: "Arroz, carnes magras (lombo, linguicinha e bacon) e couve" },
      { id: "t7", grupo: "Tradicionais", nome: "Patinho moído", acomp: "Arroz, feijão e mix de legumes", foto: "fotos/carne-moida.jpg" },
      { id: "t8", grupo: "Tradicionais", nome: "Lombo em iscas acebolado", acomp: "Arroz, feijão e mix de legumes" },
      { id: "t9", grupo: "Tradicionais", nome: "Almôndegas", acomp: "Arroz, feijão e mix de legumes" },
      { id: "t10", grupo: "Tradicionais", nome: "Espaguete integral", acomp: "Molho à bolonhesa ou frango" },
      { id: "t11", grupo: "Tradicionais", nome: "Strogonoff de frango", acomp: "Com arroz" },
      { id: "l1", grupo: "Low carb", nome: "Suíno ao molho de laranja", acomp: "Filé em cubos e mix de legumes na manteiga" },
      { id: "l2", grupo: "Low carb", nome: "Escondidinho de moranga cabotiá", acomp: "Com patinho ou frango desfiado" },
      { id: "l3", grupo: "Low carb", nome: "Espaguete de legumes", acomp: "Abobrinha e cenoura, à bolonhesa ou com frango desfiado" },
      { id: "l4", grupo: "Low carb", nome: "Frango ao molho de laranja", acomp: "Filé em cubos e mix de legumes na manteiga" },
      { id: "l5", grupo: "Low carb", nome: "Bife à rolê", acomp: "Com purê de moranga cabotiá" },
      { id: "l6", grupo: "Low carb", nome: "Lasanha de abobrinha", acomp: "À bolonhesa ou com frango desfiado" },
      { id: "l7", grupo: "Low carb", nome: "Lasanha de berinjela", acomp: "À bolonhesa ou com frango desfiado" },
      { id: "v1", grupo: "Vegetarianas", nome: "Espaguete integral 4 queijos", acomp: "" },
      { id: "v2", grupo: "Vegetarianas", nome: "Arroz integral e feijão", acomp: "Com legumes na manteiga" },
      { id: "v3", grupo: "Vegetarianas", nome: "Espaguete integral com legumes salteados", acomp: "" },
      { id: "v4", grupo: "Vegetarianas", nome: "Mexidinho mineiro", acomp: "Arroz integral, feijão, ovo, repolho, milho, vagem, cenoura e couve" }
    ]
  },

  caldos: null, // os caldos desta loja estão em "avulsos"

  avulsos: [
    { nome: "Especiais", aba: "Especiais", nota: "Frutos do mar, vendidos por unidade.", itens: [
      { id: "e1", nome: "Tilápia grelhada", descricao: "Com arroz à grega", preco: 2600 },
      { id: "e2", nome: "Tilápia grelhada com gergelim", descricao: "Com purê de batata", preco: 2600 },
      { id: "e3", nome: "Salmão grelhado", descricao: "Com arroz com brócolis", preco: 3000 },
      { id: "e4", nome: "Espaguete ao molho branco com salmão", preco: 3000 }
    ] },
    { nome: "Lanches", aba: "Lanches", itens: [
      { id: "pf", nome: "Panqueca de frango cremoso", variacoes: [{ nome: "Tradicional", preco: 2200 }, { nome: "Espinafre", preco: 2200 }, { nome: "Cenoura", preco: 2200 }, { nome: "Beterraba", preco: 2200 }] },
      { id: "pp", nome: "Panqueca de patinho moído", variacoes: [{ nome: "Tradicional", preco: 2200 }, { nome: "Espinafre", preco: 2200 }, { nome: "Cenoura", preco: 2200 }, { nome: "Beterraba", preco: 2200 }] },
      { id: "sf", nome: "Sanduíche natural de frango", descricao: "Pão integral, alface, cenoura, milho e patê de frango", preco: 1100 },
      { id: "sa", nome: "Sanduíche natural de atum", descricao: "Pão integral, alface, cenoura, milho e patê de atum", preco: 1400 },
      { id: "tf", nome: "Torta de frango", variacoes: [{ nome: "200g", preco: 1300 }, { nome: "500g", preco: 2300 }] },
      { id: "tl", nome: "Torta de legumes", variacoes: [{ nome: "200g", preco: 1300 }, { nome: "500g", preco: 2300 }] },
      { id: "tfl", nome: "Torta de frango com legumes", variacoes: [{ nome: "200g", preco: 1300 }, { nome: "500g", preco: 2300 }] },
      { id: "qc", nome: "Quibe assado de carne", descricao: "Recheio de mussarela light", medida: "200g", preco: 1800 },
      { id: "qf", nome: "Quibe assado de frango", descricao: "Recheio de creme de queijo", medida: "200g", preco: 1800 },
      { id: "patf", nome: "Patê de frango", descricao: "Frango, cenoura, milho e creme de ricota", medida: "500g", preco: 3100 },
      { id: "pata", nome: "Patê de atum", descricao: "Atum, cenoura, milho e creme de ricota", medida: "500g", preco: 4100 }
    ] },
    { nome: "Saladas no pote", aba: "Saladas", itens: [
      { id: "sc", nome: "Salada clássica", descricao: "Alface, cenoura, cebola, tomate-cereja, milho, manga e molho", medida: "500 ml", preco: 1400 },
      { id: "sp", nome: "Salada proteica 750 ml", descricao: "Mix de folhas, cenoura, tomate-cereja, milho, manga, macarrão integral e molho", variacoes: [{ nome: "Com frango grelhado", preco: 2400 }, { nome: "Com atum", preco: 2400 }, { nome: "Com ovo de codorna", preco: 2400 }] }
    ] },
    { nome: "Caldos", aba: "Caldos", itens: [
      { id: "c1", nome: "Caldo de feijão", medida: "500 ml", preco: 2000 },
      { id: "c2", nome: "Caldo de mandioca", medida: "500 ml", preco: 2000 },
      { id: "c3", nome: "Caldo de legumes", medida: "500 ml", preco: 2000 },
      { id: "c4", nome: "Sopa de legumes com iscas de patinho", medida: "500 ml", preco: 2000 }
    ] },
    { nome: "Sucos detox", aba: "Sucos", itens: [
      { id: "s1", nome: "Detox verde", descricao: "Couve, limão e gengibre", medida: "300 ml", preco: 1000 },
      { id: "s2", nome: "Detox vermelho", descricao: "Beterraba, limão, maçã e gengibre", medida: "300 ml", preco: 1000 },
      { id: "s3", nome: "Detox laranja", descricao: "Laranja, cenoura e gengibre", medida: "300 ml", preco: 1000 }
    ] }
  ],

  depoimentos: [],

  pagamentos: [{ id: "combinar", nome: "Combinar no WhatsApp", nota: "Formas de pagamento: a confirmar com a loja" }],

  entrega: { retirada: false, taxa: null, antecedenciaDias: 1 },

  info: [
    { t: "Entrega", d: "Área atendida, dias, horários e taxa: a confirmar." },
    { t: "Dietas personalizadas", d: "Disponíveis. Consulte as taxas pelo WhatsApp." },
    { t: "Validade e congelamento", d: "Prazos e modo de aquecer: a confirmar." },
    { t: "Confirmação", d: "O pedido só está confirmado depois da resposta da loja no WhatsApp." }
  ],

  fotosCarrossel: ["fotos/salmao.jpg", "fotos/tilapia.jpg", "fotos/espaguete-carne.jpg", "fotos/carne-moida.jpg", "fotos/marmitas.jpg"]
};
