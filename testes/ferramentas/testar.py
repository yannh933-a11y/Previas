#!/usr/bin/env python3
"""Roda os testes. Precisa do executável `luau` (github.com/luau-lang/luau).

Uso: python3 ferramentas/testar.py [caminho/do/luau] [raça do robô]
"""
import pathlib
import subprocess
import sys
import tempfile

RAIZ = pathlib.Path(__file__).resolve().parent.parent
luau = sys.argv[1] if len(sys.argv) > 1 else "luau"
raca = sys.argv[2] if len(sys.argv) > 2 else "humano"

partes = ["falso = (function()\n" + (RAIZ / "verificacao/roblox_falso.luau").read_text("utf-8") + "\nend)()\n", "local fontes = {}\n"]
for pasta in ("shared", "server", "client"):
    for arq in sorted((RAIZ / "jogo" / pasta).glob("*.luau")):
        nome = arq.name.split(".")[0]
        fonte = arq.read_text("utf-8")
        if nome == "Main":
            fonte += "\nreturn true"
        partes.append(f'table.insert(fontes, {{ pasta = "{pasta}", nome = "{nome}", f = function(script, game, require)\n{fonte}\nend }})\n')
partes.append(f'falso.montar(fontes)\nRACA = "{raca}"\n')
partes.append("do\n" + (RAIZ / "verificacao/testes.luau").read_text("utf-8") + "\nend\n")
with tempfile.TemporaryDirectory() as d:
    arq = pathlib.Path(d) / "tudo.luau"
    arq.write_text("".join(partes), "utf-8")
    sys.exit(subprocess.run([luau, "-O2", str(arq)]).returncode)
