#!/usr/bin/env bash
# Uso: ferramentas/novo.sh combos|cardapio nome-da-loja
set -euo pipefail
tipo="$1"; slug="$2"; raiz="$(cd "$(dirname "$0")/.." && pwd)"
[[ "$slug" =~ ^[a-z0-9-]+$ ]] || { echo "slug: só minúsculas, números e hífen"; exit 1; }
[ -e "$raiz/$slug" ] && { echo "$slug já existe"; exit 1; }
mkdir -p "$raiz/$slug/fotos"
cp "$raiz/_modelos/$tipo/"{index.html,styles.css,app.js} "$raiz/$slug/"
if [ "$tipo" = combos ]; then cp "$raiz/_modelos/combos/dados-exemplo.js" "$raiz/$slug/dados.js"; else cp "$raiz/_modelos/cardapio/config.js" "$raiz/$slug/config.js"; fi
echo "criado: $slug/ (edite o arquivo de dados e coloque as fotos em $slug/fotos/)"
