#!/usr/bin/env python3
"""Junta o código da pasta jogo/ em um arquivo de lugar do Roblox (rpg.rbxlx).

Uso: python3 ferramentas/montar.py [saida.rbxlx]
Não precisa instalar nada.
"""
import json
import pathlib
import re
import sys
from xml.sax.saxutils import escape

RAIZ = pathlib.Path(__file__).resolve().parent.parent
JOGO = RAIZ / "jogo"
contador = 0
# Trava pedida pelo dono: nada que cobre Robux ou ponha a conta em risco pode ser publicado.
PROIBIDO = re.compile(r"MarketplaceService|Prompt\w*Purchase|InsertService|HttpService|TeleportService|AdService|loadstring|require\(\s*\d", re.I)


def item(classe, nome, props="", filhos=""):
    global contador
    contador += 1
    return (f'<Item class="{classe}" referent="RBX{contador}"><Properties>'
            f'<string name="Name">{escape(nome)}</string>{props}</Properties>{filhos}</Item>\n')


def pasta(origem, nome):
    filhos, mapa = "", []
    for arq in sorted((JOGO / origem).glob("*.luau")):
        base = arq.name[: -len(".luau")]
        classe = "ModuleScript"
        for sufixo, c in ((".server", "Script"), (".client", "LocalScript")):
            if base.endswith(sufixo):
                base, classe = base[: -len(sufixo)], c
        codigo = arq.read_text(encoding="utf-8")
        achado = PROIBIDO.search(codigo)
        if achado:
            sys.exit(f"Bloqueado: {arq.name} usa {achado.group(0)}. Este jogo nao vende nada nem carrega codigo de fora.")
        filhos += item(classe, base, f'<ProtectedString name="Source">{escape(codigo)}</ProtectedString>')
        mapa.append({"name": base, "className": classe, "filePaths": [str(arq.relative_to(RAIZ))]})
    return item("Folder", nome, "", filhos), {"name": nome, "className": "Folder", "children": mapa}


def main():
    saida = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "rpg.rbxlx"
    shared, m1 = pasta("shared", "Shared")
    server, m2 = pasta("server", "Server")
    client, m3 = pasta("client", "Client")
    corpo = "".join([
        item("Workspace", "Workspace", '<bool name="StreamingEnabled">false</bool><float name="FallenPartsDestroyHeight">-200</float>'),
        item("Players", "Players", '<bool name="CharacterAutoLoads">false</bool>'),
        item("Lighting", "Lighting", '<token name="Technology">3</token><bool name="GlobalShadows">true</bool><float name="ClockTime">9</float>'),
        item("ReplicatedStorage", "ReplicatedStorage", "", shared),
        item("ServerScriptService", "ServerScriptService", "", server),
        item("StarterPlayer", "StarterPlayer", '<token name="GameSettingsAvatar">1</token><float name="CameraMaxZoomDistance">45</float>',
             item("StarterPlayerScripts", "StarterPlayerScripts", "", client)),
    ])
    saida.write_text(f'<roblox version="4">\n{corpo}</roblox>\n', encoding="utf-8")
    mapa = {"name": "RPG", "className": "DataModel", "children": [
        {"name": "ReplicatedStorage", "className": "ReplicatedStorage", "children": [m1]},
        {"name": "ServerScriptService", "className": "ServerScriptService", "children": [m2]},
        {"name": "StarterPlayer", "className": "StarterPlayer", "children": [
            {"name": "StarterPlayerScripts", "className": "StarterPlayerScripts", "children": [m3]}]},
    ]}
    (RAIZ / "sourcemap.json").write_text(json.dumps(mapa), encoding="utf-8")
    print(f"{saida} pronto, {saida.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
