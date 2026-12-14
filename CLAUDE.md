# Prévias de sites para clientes

Repositório de prévias de sites de pedido pelo WhatsApp para pequenos negócios de comida.
O dono trabalha pelo celular e quer gastar poucos tokens: seja econômico.

## Estrutura
- Cada cliente é uma pasta na raiz (`marmitas-fit-bh/`), publicada na Vercel em `/<pasta>/`.
- `_modelos/combos/`: marmitas em combos com gramaturas, distribuição de sabores e caldos (modelo do site da Marmitas Fit BH). Dados em `dados.js`; `dados-exemplo.js` mostra todos os campos.
- Campos opcionais do modelo combos (ver `dados-exemplo.js`): `tema` (cores), `banner`, `avulsos` (itens por unidade, com variações), `caldos`, `depoimentos`, `semana.maxSaboresPor10`, `semana.sabores[].grupo`, `loja.responsavel`.
- `_modelos/cardapio/`: cardápio simples com itens, variações (tamanhos) e pedido mínimo (doces, salgados, lanches). Dados em `config.js`.
- `ferramentas/`: `novo.sh`, `recortar.py`, `testar.js`, `prints.js`. `_modelos`, `ferramentas` e este arquivo não vão para a Vercel (`.vercelignore`).
- Tudo tem `noindex`: prévias não aparecem no Google.

## Fluxo de uma prévia nova (siga nesta ordem, sem rever o código dos modelos)
1. Escolha o modelo pelo tipo de negócio e rode `ferramentas/novo.sh combos|cardapio <slug>` (slug em minúsculas com hífen).
2. Preencha só o arquivo de dados com o que o usuário mandou. Preços em centavos. Nunca invente preço, sabor, prazo ou regra: o que faltar fica "a confirmar". Deixe `previa: "Prévia feita para <Loja>"`.
3. Fotos: use os arquivos enviados; de prints, recorte com `python3 ferramentas/recortar.py ENTRADA x1 y1 x2 y2 <slug>/fotos/nome.jpg` (frações 0 a 1), sem barras, ícones ou textos do Instagram. Logo: saída `logo.png`. Capa e banner com largura 1200.
4. Teste: `node ferramentas/testar.js <slug> /tmp/claude-0/s/<sessão>/scratchpad/p.png` (modelo combos). Olhe no máximo esse print. Para qualquer modelo, inclusive cardápio: `node ferramentas/prints.js <slug> /tmp/prints` (sem instalar nada; usa o Chrome do ambiente). Gera prints em 390, 768 e 1440 px e lista erro de console, imagem quebrada e rolagem lateral. Olhe só `<slug>-celular.jpg`. O aviso de fontes do Google não carregadas é limite da rede do ambiente: a tipografia real só aparece no site publicado. Use `--completa` só se precisar da página inteira.
5. Commit e push em `main`. A Vercel publica sozinha.
6. Responda curto: link `https://<domínio do projeto na Vercel>/<slug>/`, o que ficou "a confirmar" e a mensagem pronta para o cliente.

## Regras de negócio que já valem
- O número de WhatsApp no site é o do cliente: avise o usuário para não enviar pedido de teste até o fim.
- Não copiar marca, fotos ou textos de outras empresas. Fotos de produto só do próprio cliente.
- Plano Hobby da Vercel é só para uso não comercial: serve para prévia. Site final de cliente pagante vai para hospedagem que permita uso comercial (verificar antes).
- Cliente ideal: vende pelo WhatsApp, posta com frequência, não tem iFood/99Food nem site com carrinho no link da bio.
