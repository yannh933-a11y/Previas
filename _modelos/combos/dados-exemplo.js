/* =====================================================================
   MARMITAS FIT BH · arquivo de dados
   Tudo o que muda no site (preços, sabores da semana, horários, WhatsApp)
   fica aqui. Preços em CENTAVOS: R$ 16,80 = 1680.
   "aConfirmar" marca o que ainda depende de resposta da Carol.
   ===================================================================== */
window.DADOS = {
  previa: "Prévia feita para Marmitas Fit BH", // "" esconde a faixa no site final

  loja: {
    nome: "Marmitas Fit BH",
    responsavel: "Carol",            // nome usado na mensagem ("Olá, Carol!"); null usa o nome da loja
    cidade: "Belo Horizonte",
    complemento: "Combos Semanais",
    frase: "Resolva sua semana com marmitas prontas",
    descricao: "Marmitas saudáveis e caseiras em BH, facilitando sua dieta diária.",
    selos: ["+100 mil marmitinhas vendidas", "Belo Horizonte"],
    aPartirDe: "Combos a partir de R$ 15,00",
    status: "Agende seu pedido",          // texto a confirmar com a Carol
    whatsapp: "5531995501837",            // número divulgado nos posts · a confirmar
    instagram: "marmitasfitbh.carol",     // a confirmar
    rodape: "Mais que marmitas, entregamos cuidado!"
  },

  banner: { linha1: "Procurando por", destaque: "marmitas saudáveis", linha2: "em BH?" },
  // tema: { "green-900": "#0B2E1F", ... }  // opcional: troca as cores do modelo
  depoimentosSub: "Feedbacks reais de quem já experimentou a Marmitas Fit BH.",
  depoimentosFrase: "Por trás de cada marmita, existe muito carinho.",
  // avulsos: [{ nome: "Lanches", itens: [{ id: "x", nome: "...", preco: 1100, medida: "200g", variacoes: [{ nome: "500g", preco: 2300 }] }] }],

  /* Combos: valor de referência por marmita e preço real de cada tamanho */
  linhas: [
    {
      id: "equilibrio", nome: "Fit Equilíbrio", gramas: 300, referencia: 1700, foto: "fotos/frango-desfiado.jpg",
      descricao: "Marmitas de 300g, para quem quer uma refeição leve e equilibrada.",
      combos: { 5: 8500, 10: 16500, 15: 24000, 20: 31000, 30: 45000 }
    },
    {
      id: "completa", nome: "Fit Completa", gramas: 350, referencia: 1900, foto: "fotos/carne-moida-legumes.jpg",
      descricao: "Marmitas de 350g, o tamanho do meio para o dia a dia.",
      combos: { 5: 9500, 10: 18500, 15: 27000, 20: 35000, 30: 51000 }
    },
    {
      id: "reforcada", nome: "Fit Reforçada", gramas: 400, referencia: 2100, foto: "fotos/sobrecoxa.jpg",
      descricao: "Marmitas de 400g, para quem precisa de uma refeição mais farta.",
      combos: { 5: 10500, 10: 20500, 15: 30000, 20: 39000, 30: 57000 }
    }
  ],
  selosCombo: { 15: "Combo mais pedido", 30: "Combo mais econômico" },
  avisoPix: "Preços promocionais válidos para pagamento no Pix. Crédito e débito com acréscimo da maquininha.",

  /* Cardápio da semana: troque toda semana. Aqui, pratos dos posts da Carol como exemplo. */
  semana: {
    titulo: "O cardápio da semana chegou!",
    nota: "Exemplo montado com pratos dos seus posts. Você troca os sabores toda semana.",
    carolEscolhe: true, // mostra a opção "A Carol escolhe os sabores para mim" · a confirmar
    sabores: [
      { id: "frango-desfiado", nome: "Frango desfiado", acomp: "Arroz colorido + feijão preto", foto: "fotos/frango-desfiado.jpg" },
      { id: "feijoada-light", nome: "Feijoada light", acomp: "Arroz com açafrão + couve", foto: "fotos/feijoada-light.jpg" },
      { id: "carne-legumes", nome: "Carne moída com legumes", acomp: "Arroz integral + feijão preto", foto: "fotos/carne-moida-legumes.jpg" },
      { id: "carne-vagem", nome: "Carne moída com vagem", acomp: "Arroz integral + feijão", foto: "fotos/carne-moida-vagem.jpg" },
      { id: "sobrecoxa", nome: "Sobrecoxa assada", acomp: "Arroz, feijão e cenoura", foto: "fotos/sobrecoxa.jpg" },
      { id: "penne-bolonhesa", nome: "Penne à bolonhesa", acomp: "Molho de carne com cenoura", foto: "fotos/penne-bolonhesa.jpg" },
      { id: "macarrao-presunto", nome: "Macarrão ao molho branco", acomp: "Presunto, ervilha e queijo", foto: "fotos/macarrao-presunto.jpg" },
      { id: "medalhao", nome: "Medalhão com bacon", acomp: "Purê cremoso", foto: "fotos/medalhao-bacon.jpg" }
    ]
  },

  caldos: { // omitir para esconder a seção
    titulo: "Caldos artesanais",
    gramas: 350,
    preco: 1680,
    minimoPorSabor: null, // a arte diz 4 e o catálogo diz 3 · a confirmar com a Carol
    avisoMinimo: "Pedido mínimo por sabor: a confirmar (3 ou 4 unidades)",
    sabores: [
      "Caldo de Mandioca com Músculo", "Caldo de Feijão com Bacon", "Caldo de Batata com Bacon",
      "Caldo Verde com Calabresa", "Canjiquinha com Lombo", "Caldo de Abóbora com Calabresa",
      "Caldo de Legumes com Frango", "Caldo de Pinto"
    ]
  },

  /* Depoimentos: sem nomes até as clientes autorizarem */
  depoimentos: [
    "Delícia essa galinhada! Super temperadinha e com bastante proteína!",
    "Hoje comi a primeira marmita! Que maravilhosa. Tempero incrível, amei, amei, amei. Muito obrigado pelo capricho.",
    "Muito boa a comida! Nossa, mulher, muito bom mesmo. Virei cliente.",
    "Pode sim! Adoro suas misturas! Confio de olhos fechados."
  ],

  pagamentos: [
    { id: "pix", nome: "Pix", nota: "Preço promocional dos combos" },
    { id: "cartao", nome: "Crédito ou débito", nota: "Acréscimo da maquininha (a confirmar)" },
    { id: "flash", nome: "Cartão Flash", nota: "" },
    { id: "caju", nome: "Cartão Caju", nota: "" }
  ],

  entrega: {
    retirada: true,          // a confirmar se existe retirada
    taxa: null,              // null = "a confirmar" no WhatsApp
    antecedenciaDias: 1,     // a confirmar
    area: "Belo Horizonte e região · bairros e taxa a confirmar"
  },

  info: [
    { t: "Entrega", d: "Belo Horizonte e região. Dias, horários e taxa por bairro: a confirmar." },
    { t: "Validade e congelamento", d: "Prazos na geladeira e no congelador e modo de aquecer: a confirmar." },
    { t: "Confirmação", d: "Seu pedido só está confirmado depois que a Carol responder no WhatsApp com disponibilidade, taxa e horário." }
  ],

  fotosCarrossel: ["fotos/feijoada-light.jpg", "fotos/penne-bolonhesa.jpg", "fotos/medalhao-bacon.jpg", "fotos/macarrao-presunto.jpg", "fotos/carne-moida-vagem.jpg"]
};
