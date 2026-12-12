/* =====================================================================
   CONFIGURAÇÃO DO CLIENTE
   Este é o ÚNICO arquivo que muda de um cliente para outro.
   Preços sempre em CENTAVOS (R$ 7,50 = 750). Isso evita erros de arredondamento.
   ===================================================================== */
window.CARDAPIO = {
  /* true mostra a faixa "Demonstração" no topo. Use false no site real. */
  demo: true,

  loja: {
    nome: "Ateliê Amora",
    descricao: "Doces de encomenda feitos em casa, em pequenas fornadas.",
    cidade: "Bairro Jardim · Sua Cidade",
    /* Só números, com 55 + DDD. Ex.: "5531988887777".
       Vazio: o botão abre o WhatsApp para a pessoa escolher o contato (bom para prévias). */
    whatsapp: "",
    instagram: "", // sem @. Vazio esconde o link.
    aviso: "Encomendas de bolos com 2 dias de antecedência."
  },

  /* Tema: escolha um preset ("confeitaria", "marmita", "noite") e,
     se quiser, sobrescreva cores específicas em "cores". */
  tema: {
    preset: "confeitaria",
    cores: {}
  },

  /* Horário de funcionamento. Dia sem horário = fechado.
     dom, seg, ter, qua, qui, sex, sab. Formato "HH:MM". */
  horarios: {
    dom: null,
    seg: null,
    ter: ["10:00", "19:00"],
    qua: ["10:00", "19:00"],
    qui: ["10:00", "19:00"],
    sex: ["10:00", "21:00"],
    sab: ["09:00", "21:00"]
  },
  /* Se false, o botão de enviar fica bloqueado fora do horário. */
  aceitarForaDoHorario: true,

  entrega: {
    retirada: true,          // permite retirar no local
    delivery: true,          // permite entrega
    taxa: 600,               // taxa de entrega em centavos (0 = grátis)
    pedidoMinimo: 2000,      // valor mínimo do pedido em centavos (0 = sem mínimo)
    enderecoRetirada: "Rua Exemplo, 123 · combinar pelo WhatsApp"
  },

  pagamentos: ["Pix", "Dinheiro", "Cartão na entrega"],

  /* Cardápio. "variacoes" substitui "preco" quando o item tem tamanhos.
     "foto" é opcional (caminho da imagem, ex.: "fotos/brigadeiro.jpg").
     "destaque" aparece como etiqueta. "esgotado": true bloqueia o item. */
  categorias: [
    {
      nome: "Docinhos",
      nota: "Vendidos por unidade",
      itens: [
        { id: "brig-tradicional", nome: "Brigadeiro tradicional", descricao: "Chocolate meio amargo e granulado belga.", preco: 350, destaque: "Mais pedido" },
        { id: "brig-pistache", nome: "Brigadeiro de pistache", descricao: "Pistache de verdade, sem corante.", preco: 550 },
        { id: "beijinho", nome: "Beijinho", descricao: "Coco fresco ralado na hora.", preco: 350 },
        { id: "camafeu", nome: "Camafeu de nozes", descricao: "Fondant artesanal e nozes inteiras.", preco: 600, esgotado: true }
      ]
    },
    {
      nome: "Bolos",
      nota: "Encomenda com 2 dias de antecedência",
      itens: [
        {
          id: "bolo-cenoura", nome: "Bolo de cenoura", descricao: "Cobertura de brigadeiro que escorre.",
          variacoes: [ { nome: "Fatia", preco: 1200 }, { nome: "Inteiro (20 cm)", preco: 7500 } ]
        },
        {
          id: "bolo-limao", nome: "Bolo de limão siciliano", descricao: "Massa úmida e glacê de raspas.",
          variacoes: [ { nome: "Fatia", preco: 1300 }, { nome: "Inteiro (20 cm)", preco: 8200 } ]
        }
      ]
    },
    {
      nome: "Para presentear",
      nota: "",
      itens: [
        { id: "caixa-6", nome: "Caixa com 6 docinhos", descricao: "Sabores à escolha. Diga quais na observação.", preco: 2400, destaque: "Presente" },
        { id: "caixa-12", nome: "Caixa com 12 docinhos", descricao: "Sabores à escolha. Diga quais na observação.", preco: 4500 }
      ]
    }
  ]
};
