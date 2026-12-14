# Prospecção semanal, 5 estilos de site e animações

Público-alvo: marmitas congeladas, marmitas fit, docerias e confeiteiras que vendem pelo Instagram e WhatsApp.
Produto que vendemos: site próprio com cardápio, carrinho e pedido pronto enviado pelo WhatsApp (o modelo de `marmitasfitbh/` e `cardapio/`).

---

## Parte 1. Como encontrar clientes durante a semana

### Antes de tudo: o filtro "não tem site" está incompleto

Quase nenhuma marmitaria pequena sente falta de "site". Ela sente falta de:

1. Parar de responder 40 mensagens perguntando "qual o cardápio dessa semana?".
2. Receber pedidos já organizados (sabor, quantidade, endereço, pagamento).
3. Vender sem pagar a comissão do iFood em cada pedido.

O concorrente real não é outro web designer. São o PDF de cardápio no Story, o link do Linktree e ferramentas prontas de cardápio digital (Anota AI, Goomer, Cardápio Web e similares), que cobram mensalidade. Se o negócio já usa uma delas, a sua proposta precisa ser melhor no visual e na marca, não só "eu faço um site".

Por isso, o critério de qualificação bom é este:

| Sinal | Peso |
|---|---|
| Instagram ativo (postou na última semana) | obrigatório |
| Pedido feito por DM ou WhatsApp com cardápio em foto/PDF | forte (é exatamente a dor que resolvemos) |
| Fotos de produto razoáveis | forte (sem foto boa, o site fica feio) |
| Mais de ~1.000 seguidores ou avaliações boas no Google/iFood | médio (indica volume de pedidos) |
| Site antigo, sem carrinho, ou só link para o WhatsApp | médio |
| Nenhuma presença online | fraco (geralmente não tem volume nem dinheiro) |

Negócio sem Instagram nenhum costuma ser o pior lead, não o melhor. Um artigo da DEV Community faz o mesmo alerta: perguntar só "quem não tem site?" não basta.

### Onde procurar (tudo gratuito)

1. **Google Maps.** Busque "marmita fit", "marmita congelada", "doceria", "bolo de pote", "brigadeiro gourmet", "confeitaria" + nome da cidade ou bairro. Abra cada ficha e veja se há site, se o site tem carrinho e se o Instagram está linkado. Ferramentas de extração (Outscraper, Scrap.io) automatizam isso, mas são pagas e quem divulga números como "7 em cada 10 empresas não têm site" é quem vende a ferramenta. Faça na mão no começo: 30 leads por semana é suficiente para a sua capacidade.
2. **Instagram.** Pesquise hashtags e locais: `#marmitafit[cidade]`, `#marmitacongelada[cidade]`, `#docesgourmet[cidade]`, `#bolodepote`. Abra os perfis e procure "pedidos pelo direct" ou "cardápio nos destaques". Esse é o lead ideal.
3. **iFood.** Lojas de marmita e doces com nota alta já têm volume e pagam comissão. São as que mais têm motivo para querer um canal próprio. A loja do iFood normalmente mostra o nome e às vezes o Instagram.
4. **Grupos de bairro no Facebook e WhatsApp.** Muita confeiteira caseira divulga ali. Bom para negócios menores e mais baratos.
5. **Indicação.** Depois do primeiro cliente, peça indicação explicitamente. Confeiteiras e marmiteiras se conhecem (compram dos mesmos fornecedores, fazem os mesmos cursos).

### Rotina semanal (cabe em cerca de 1 hora por dia)

| Dia | Tarefa |
|---|---|
| Segunda | Montar a lista: 30 leads numa planilha (nome, cidade, Instagram, WhatsApp, como recebe pedido hoje, nota de 1 a 3). |
| Terça a quinta | Contatar 10 por dia, cada um com uma prévia ou print personalizado. |
| Sexta | Follow-up de quem visualizou e não respondeu. Uma única vez, curto. |
| Sábado e domingo | Nada de prospecção. Use para produzir prévias e estudar. |

Sobre horário (hipótese de bom senso, não dado medido): marmiteiras costumam cozinhar e entregar no fim de semana e início da semana, e restaurantes ficam travados entre 11h e 14h. Terça a quinta, entre 14h e 17h, tende a ser o momento mais tranquilo. Teste e anote na planilha quem responde e quando; em 3 ou 4 semanas você terá seu próprio dado.

Sua decisão de não prospectar no fim de semana faz sentido para quem trabalha com comida. Só não conclua que "ninguém responde no fim de semana": muitos donos leem o WhatsApp no domingo à noite planejando a semana. Não vale gastar seu tempo de descanso nisso, mas é uma hipótese, não um fato.

### A abordagem que mais tem chance de funcionar

Mensagem genérica ("faço sites, tem interesse?") vai ser ignorada. A melhor arma que vocês já têm é a prévia com as fotos e o cardápio do próprio negócio, como a da Marmitas Fit BH. Dá trabalho, então faça prévia só para os leads nota 3.

Modelo de primeira mensagem (adapte, nunca envie igual para todos):

> Oi, [nome], tudo bem? Vi no Instagram que vocês recebem os pedidos da semana pelo direct. Montei uma prévia de como ficaria o cardápio de vocês num site próprio, onde o cliente escolhe as marmitas e o pedido chega pronto no WhatsApp: [link]. Fiz só para mostrar, sem compromisso. Se quiser, te explico como funciona em 5 minutos.

Cuidados importantes:

- **Não dispare em massa.** O WhatsApp bane números que mandam muitas mensagens iguais para desconhecidos, e isso também incomoda o cliente. Volume baixo, mensagem personalizada.
- **Use fotos do cliente só na prévia privada.** Não publique a prévia em lugar público nem use como portfólio sem autorização.
- **Menor de idade:** contrato, recebimento por Pix e nota fiscal precisam passar por um responsável. Resolva isso antes de fechar o primeiro cliente, não depois.

---

## Parte 2. Prompt para o ChatGPT gerar um prompt base

Uma observação sincera: passar pelo ChatGPT para gerar um prompt, e depois usar esse prompt para gerar o site, é um passo extra que não garante ganho. Os 5 prompts da Parte 3 já estão prontos para usar direto aqui comigo ou em qualquer outra IA. Se mesmo assim quiser o prompt base do ChatGPT, use este:

```
Você é um diretor de arte e engenheiro frontend sênior especializado em sites de pedidos para pequenos negócios de comida no Brasil (marmitas congeladas, marmitas fit, docerias e confeiteiras).

Escreva para mim um PROMPT BASE profissional e reutilizável, que eu vou enviar a uma IA de programação para criar o site de um cliente. O prompt base deve ter campos entre colchetes que eu preencho para cada cliente, e deve cobrir:

1. Dados do negócio: [nome], [cidade], [segmento], [público], [tom da marca], [Instagram], [WhatsApp no formato 55DDDNÚMERO], [formas de pagamento], [taxa e regiões de entrega], [horário de pedidos], [pedido mínimo].
2. Cardápio: estrutura de dados com categorias, produtos, foto, descrição, preço, variações (tamanho/gramatura), adicionais e combos.
3. Funcionalidades obrigatórias e reais: cardápio filtrável, carrinho persistente (localStorage), edição de quantidade, cálculo de subtotal e entrega, campos de nome/endereço/observação com validação, e envio do pedido formatado para o WhatsApp via link wa.me com texto codificado. Nada de botão falso ou formulário que finge enviar.
4. Direção de arte: um campo [estilo] onde eu escolho uma direção visual, com instruções de tipografia, paleta, grid, ritmo entre seções e tratamento de fotos. Proibir explicitamente a estética genérica de IA: gradiente roxo/azul sem motivo, cards arredondados repetidos, ícones decorativos, textos comerciais vazios.
5. Animações: lista de animações permitidas (GSAP + ScrollTrigger, máscaras com clip-path, texto dividido em palavras, animação do item indo para o carrinho), com regras de performance (só transform e opacity), suporte a prefers-reduced-motion e comportamento correto ao rolar para cima e para baixo.
6. Técnico: HTML, CSS e JS puros ou estrutura simples; mobile-first (a maioria dos pedidos vem do celular); acessibilidade (contraste, foco visível, navegação por teclado, alt nas imagens); SEO básico local (title, description, dados estruturados de Restaurant/Bakery); hospedagem gratuita (Vercel, Netlify ou GitHub Pages); zero chaves de API no frontend.
7. Critérios de entrega: checklist de testes que a IA deve fazer antes de dizer que terminou (celular de 360px, carrinho vazio, item sem foto, recarregar a página com carrinho cheio, mensagem do WhatsApp com acentos e quebras de linha).

Entregue só o prompt base final, em português, organizado em seções curtas. Não invente dados do cliente.
```

---

## Parte 3. Os 5 estilos de site (um prompt para cada)

Cada prompt pressupõe o mesmo núcleo funcional (cardápio + carrinho + pedido no WhatsApp). O que muda é a direção de arte e o tipo de movimento, porque cada segmento compra por um motivo diferente.

Como usar: cole o prompt, preencha os colchetes e anexe as fotos reais do cliente. Sem foto real, nenhum estilo salva o site.

### Estilo 1. "Feira Fresca" (marmita fit e saudável)

Quem compra marmita fit quer sentir que é comida de verdade, leve e calculada. Referências de linguagem: Mosaic Foods, Daily Harvest, Sakara e, no Brasil, Liv Up (conheço esses sites, mas não os revisei hoje; abra e confira).

```
Crie o site de pedidos da [nome], marmitaria fit em [cidade].

Direção de arte "Feira Fresca": editorial e limpo, como uma revista de alimentação saudável, não como app de academia.
- Paleta: fundo creme quente (#F4EFE6 ou próximo), verde sálvia/oliva escuro para texto e botões, um acento de cor tirado da própria comida (laranja da cenoura, vermelho do tomate). Sem verde-limão neon.
- Tipografia: títulos numa serifada contemporânea (ex.: Fraunces ou Instrument Serif), textos numa sans neutra (ex.: Inter ou Manrope). Títulos grandes com entrelinha apertada.
- Fotos: produto de cima (flat lay) em fundo neutro, recortes generosos, sem filtros saturados.
- Composição: hero com uma frase curta sobre a promessa ("comida de verdade, pronta em 5 minutos") e uma foto grande; seção de "como funciona" em 3 passos com números grandes em vez de ícones; cardápio em grid de 2 colunas no celular com gramatura e macros (proteína, kcal) bem legíveis; filtros por objetivo (emagrecer, ganhar massa, low carb) que filtram de verdade.
- Animações: números de macros contando ao entrar na tela; fotos revelando com máscara (clip-path) ao rolar; ao adicionar ao carrinho, a miniatura voa até o ícone do carrinho (GSAP Flip ou cálculo de posição); barra do carrinho fixa no rodapé no celular.
- Respeitar prefers-reduced-motion e manter 60fps em celular intermediário.

Dados: [cardápio], [preços], [WhatsApp], [entrega], [pagamento].
```

### Estilo 2. "Cozinha de Casa" (marmita congelada tradicional)

Marmita congelada compra-se por confiança e praticidade: "comida de mãe no freezer". O visual deve ser acolhedor, não fitness. Referência de clima: sites de padarias artesanais com ilustração, como o Wildwood Bakery listado no Awwwards.

```
Crie o site de pedidos da [nome], que vende marmitas congeladas caseiras em [cidade].

Direção de arte "Cozinha de Casa": acolhedor, artesanal e organizado.
- Paleta: terracota, mostarda queimada, creme e marrom café. Textura sutil de papel no fundo (imagem leve, otimizada).
- Tipografia: serifada com personalidade para títulos (ex.: DM Serif Display ou Recoleta-like gratuita), sans legível para texto, e no máximo um detalhe em letra manuscrita (ex.: Caveat) para anotações como "a favorita da semana".
- Composição: hero com foto da marmita servida no prato (não na embalagem) e selo com "pedidos até [dia]"; seção sobre a cozinheira com foto real e texto curto em primeira pessoa; cardápio por categorias (carnes, frango, vegetariano, caldos) com "kit da semana" em destaque; bloco "como congelar e esquentar" com instruções reais; perguntas frequentes em acordeão acessível.
- Animações: traços SVG desenhando à mão sublinhados e setas ao entrar na tela; vapor em SVG animado discreto sobre a foto do hero; cards do cardápio entrando com leve atraso escalonado (stagger) só na primeira vez; troca de categoria com transição suave (View Transitions API com fallback).
- Montador de kit: o cliente escolhe a quantidade (ex.: 10 marmitas) e distribui os sabores; o contador mostra quanto falta escolher.

Dados: [cardápio], [preços por kit], [WhatsApp], [dias de entrega], [pagamento].
```

### Estilo 3. "Pâtisserie Editorial" (doceria premium, bolos e encomendas)

Doce premium vende pela foto e pela sensação de exclusividade. Referências: Dominique Ansel Bakery, Lady M, Janjou Patisserie (citada pela Sitebuilderreport pelo uso de fotos em tela cheia) e Sapori e Natura no Awwwards.

```
Crie o site da [nome], doceria/confeitaria premium em [cidade], com cardápio de doces e encomenda de bolos.

Direção de arte "Pâtisserie Editorial": muito espaço em branco, fotografia como protagonista, ritmo de revista.
- Paleta: off-white, preto suave (#1A1A1A), e uma única cor da marca tirada do produto (rosa framboesa, pistache ou caramelo). Nada de dourado genérico.
- Tipografia: serifada de alto contraste para títulos (ex.: Playfair Display, Cormorant ou Bodoni Moda), sans fina para textos; títulos enormes alternando com textos pequenos e bem espaçados.
- Composição: grid editorial assimétrico (fotos de tamanhos diferentes), legendas pequenas ao lado das fotos como numa revista, produto em close (macro) mostrando textura.
- Encomenda de bolo funcional: escolha de tamanho, massa, recheio e data (bloquear datas com menos de [X] dias de antecedência), resumo com preço e envio pelo WhatsApp.
- Animações: título do hero revelado palavra por palavra (SplitText do GSAP); fotos com parallax leve e lento; na lista de doces no desktop, a foto do produto segue o cursor ao passar o mouse sobre o nome (desativar no toque); transição de entrada da página com uma cortina de cor.
- Tudo funcionando no celular, onde o hover vira toque.

Dados: [doces], [bolos e opções], [prazos], [WhatsApp], [retirada/entrega].
```

### Estilo 4. "Doce Pop" (brigadeiro, bolo de pote, cookies, público jovem)

Para quem vende para jovens e por impulso, o site precisa ter energia e personalidade, não elegância. Referências: Milk Bar, Crumbl e o site da Spylt (estudo de caso da Tubik, destacado pela equipe do GSAP como exemplo de scroll interativo).

```
Crie o site de pedidos da [nome], que vende [brigadeiros/bolos de pote/cookies] em [cidade] para um público jovem.

Direção de arte "Doce Pop": divertido, gráfico, ousado, mas organizado.
- Paleta: 2 cores fortes da marca (ex.: rosa chiclete e marrom chocolate) sobre creme; blocos de cor chapada, sem gradiente.
- Tipografia: display grossa e arredondada para títulos (ex.: Bricolage Grotesque ou Rubik em peso alto), sans simples para texto. Títulos em maiúsculas curtas.
- Composição: produtos recortados (fundo removido) flutuando sobre blocos de cor; faixa de texto correndo infinitamente (marquee) com sabores; seção "sabor da semana" em destaque; contornos grossos e cantos retos ou muito arredondados, escolha um e mantenha.
- Animações: produto do hero girando levemente e subindo conforme a rolagem (GSAP ScrollTrigger com scrub); botões com efeito magnético no desktop; ao adicionar ao carrinho, o contador "pula" com easing elástico; marquee que acelera com a velocidade do scroll.
- Combos e caixas: o cliente monta uma caixa (ex.: 6, 12 ou 25 brigadeiros) escolhendo os sabores.

Dados: [sabores], [caixas e preços], [WhatsApp], [entrega], [pagamento].
```

### Estilo 5. "Pedido Rápido" (restaurante ou marmitaria de alto volume)

Para quem já vende muito e quer tirar pedidos do iFood, a prioridade é velocidade: abrir, escolher e pedir em menos de um minuto. Visual de app, mas com a marca do cliente. Referência: Sweetgreen e o padrão que vocês já seguiram na prévia da Marmitas Fit BH.

```
Crie o site de pedidos da [nome], [restaurante/marmitaria] em [cidade], focado em pedidos rápidos pelo celular.

Direção de arte "Pedido Rápido": interface de app nativo com identidade da marca.
- Paleta: cor principal da marca em áreas grandes, fundo claro, alto contraste nos preços e botões.
- Tipografia: uma sans geométrica forte (ex.: Sora ou Plus Jakarta Sans) para tudo, hierarquia por peso e tamanho.
- Composição: cabeçalho compacto com status "aberto agora/fechado" calculado pelo horário real; barra de categorias fixa no topo que acompanha a rolagem e destaca a categoria visível; itens em lista com foto à direita; carrinho fixo no rodapé com total; tela de checkout com endereço, bairro (taxa calculada por bairro), pagamento e troco.
- Animações: microinterações apenas, rápidas (150 a 250ms): botão "+" que vira seletor de quantidade, folha inferior (bottom sheet) para detalhes do produto com arrastar para fechar, skeleton enquanto as imagens carregam.
- Performance acima de tudo: imagens em WebP com lazy loading, nada de biblioteca pesada, carregamento abaixo de 2 segundos em 4G.
- Fora do horário: mostrar o site, mas permitir só agendamento ou bloquear o envio com aviso claro.

Dados: [cardápio], [horários], [taxas por bairro], [WhatsApp], [pagamento].
```

---

## Parte 4. Catálogo de animações para estes sites

Todas as técnicas abaixo são gratuitas. O GSAP, incluindo plugins como SplitText, ScrollTrigger e Flip, passou a ser gratuito depois da compra pela Webflow (até onde sei, em 2025; confirme a licença em gsap.com antes de usar em projeto pago).

| Animação | Para que serve | Ferramenta | Melhor estilo | Cuidado |
|---|---|---|---|---|
| Revelação por máscara (clip-path) | Fotos aparecem como se uma cortina abrisse | CSS + GSAP ScrollTrigger | 1, 3 | Leve e funciona bem no celular |
| Texto por palavra ou letra | Títulos com entrada cinematográfica | GSAP SplitText | 3, 4 | Usar só em títulos; não em parágrafos |
| Pin + scrub (seção presa enquanto anima) | Contar uma história: "como montamos sua marmita" | GSAP ScrollTrigger | 1, 4 | Testar rolando para cima e no celular |
| Sequência de imagens no scroll | Produto girando ou bolo sendo cortado conforme a rolagem | Canvas + ScrollTrigger | 3, 4 | Exige gravar o produto girando (celular + prato giratório) e extrair 60 a 120 quadros; pesa no carregamento |
| Item voando para o carrinho | Confirma visualmente que o pedido entrou | GSAP Flip ou cálculo de posição | 1, 4, 5 | É a animação que mais ajuda a vender; prioridade alta |
| Contador de números | Macros, quantidade de pedidos, avaliações | GSAP ou JS puro | 1 | Só com números reais |
| Marquee infinito | Sabores, avisos ("pedidos até quinta") | CSS animation | 4 | Pausar com prefers-reduced-motion |
| Parallax em camadas | Ingredientes flutuando em profundidade | GSAP ScrollTrigger | 3, 4 | Exige PNGs recortados de boa qualidade |
| Traço SVG desenhando | Sublinhados, setas, vapor | SVG + stroke-dashoffset | 2 | Muito leve; ótimo custo-benefício |
| Imagem seguindo o cursor | Lista de doces com prévia flutuante | GSAP quickTo | 3 | Só desktop; no toque, mostrar a foto normal |
| Botão magnético | Detalhe premium nos botões principais | GSAP | 3, 4 | Só desktop |
| Rolagem suave com inércia | Sensação "de agência" | Lenis | 3, 4 | Pode irritar no celular e atrapalhar âncoras; use com moderação ou só no desktop |
| Transição entre categorias/páginas | Troca suave do cardápio | View Transitions API | 2, 5 | Suporte ainda irregular em alguns navegadores; ter fallback |
| Bottom sheet arrastável | Detalhe do produto no celular | JS + pointer events | 5 | Precisa funcionar com teclado e botão fechar |
| Objeto 3D (Three.js) | Bolo ou pote girando em 3D | Three.js + modelo .glb | 4 | Normalmente exagero para esse público: exige modelo 3D (fotogrametria ou modelagem), pesa no celular e não aumenta pedidos. Use sequência de imagens no lugar |

Regra de prioridade honesta: o dono da marmitaria compra pedido, não animação. A animação vende a prévia na primeira impressão; o que mantém o cliente pagando é o carrinho ser rápido e o pedido chegar organizado. Em todo projeto, faça primeiro o fluxo de pedido perfeito e depois adicione no máximo 3 ou 4 animações bem feitas.

---

## Parte 5. Sites de referência

Verificados nas buscas de hoje (links abaixo):

- Wildwood Bakery (Awwwards, e-commerce ilustrado com animação)
- Sapori e Natura (Awwwards, nota geral 8,10)
- For the Love of Bread (Awwwards)
- Welling / Creative Crumbs (Awwwards)
- Spylt (estudo de caso da Tubik; scroll interativo destacado pelo GSAP)
- Janjou Patisserie e Balthazar Bakery (Sitebuilderreport)
- Categoria Food & Drink do Awwwards (filtre por Site of the Day; aparecem, por exemplo, Delta Cafés e Agrumea Farm em 2026)
- Lista de sites de meal prep da Colorlib (mostra em que plataforma cada um foi feito)

Conhecidos, mas não conferidos hoje (abra antes de usar como referência para cliente):

- Mosaic Foods, Daily Harvest, Sakara (refeições saudáveis)
- Liv Up (marmitas saudáveis, Brasil)
- Dominique Ansel Bakery, Lady M (confeitaria premium)
- Milk Bar, Crumbl (doces com marca jovem)
- Sweetgreen (pedido rápido)

Como estudar uma referência em 10 minutos: anote a fonte dos títulos, as 3 cores principais, o tamanho do espaço entre seções, como as fotos foram tiradas e qual é o caminho até o botão de pedido. Copie os princípios, não o layout.

## Fontes

- https://www.awwwards.com/inspiration/wildwood-bakery-illustrated-e-commerce-website
- https://www.awwwards.com/sites/sapori-e-natura
- https://awwwards.com/sites/for-the-love-of-bread
- https://awwwards.com/sites/welling-creative-crumbs
- https://www.awwwards.com/inspiration_search/food-drink/
- https://sitebuilderreport.com/inspiration/bakery-websites
- https://colorlib.com/wp/meal-prep-website-examples/
- https://tubikstudio.com/blog/spylt-case-study/
- https://contra.com/p/vQkALM6v-puple-co-premium-food-and
- https://gsap.com/docs/v3/Plugins/ScrollTrigger/
- https://dev.to/webdevamin/the-web-design-client-trap-stop-chasing-businesses-without-websites-254l
- https://scrap.io/pt/empresas-sem-site
- https://outscraper.com/pt/web-design-new-clients/
