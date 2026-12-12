"""Recorta foto de um print. Uso:
python3 ferramentas/recortar.py ENTRADA X1 Y1 X2 Y2 SAIDA [LARGURA]
Coordenadas em fração da imagem (0 a 1). Ex.: 0 0.25 1 0.7 = faixa do meio.
SAIDA .png com 'logo' no nome vira círculo transparente."""
import sys
from PIL import Image, ImageDraw
src, x1, y1, x2, y2, out = sys.argv[1], *map(float, sys.argv[2:6]), sys.argv[6]
w = int(sys.argv[7]) if len(sys.argv) > 7 else 720
im = Image.open(src).convert("RGB"); W, H = im.size
c = im.crop((int(x1*W), int(y1*H), int(x2*W), int(y2*H)))
c = c.resize((w, int(c.height*w/c.width)), Image.LANCZOS)
if out.endswith(".png") and "logo" in out:
    m = Image.new("L", (c.width*4, c.height*4), 0); ImageDraw.Draw(m).ellipse((4, 4, c.width*4-4, c.height*4-4), fill=255)
    c.putalpha(m.resize(c.size, Image.LANCZOS)); c.save(out, optimize=True)
else:
    c.save(out, quality=82, optimize=True, progressive=True)
print(out, c.size)
