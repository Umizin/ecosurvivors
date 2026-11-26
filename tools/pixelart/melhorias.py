"""2ª versão da pixel art (2026-11-24): grava os arquivos melhorados com os
MESMOS nomes, tamanhos e número de quadros da 1ª versão, e guarda a versão
anterior em `docs/arte/antigos/<caminho>` (só na 1ª vez, para a comparação).

Uso: python tools/pixelart/melhorias.py
(`gerar_tudo.py` chama este script no fim, para a 1ª versão não sobrescrever a 2ª.)

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import os
import shutil
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))

import marica_v2
import marica_props
import marica_fundo

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ANTIGOS = os.path.join(RAIZ, "docs", "arte", "antigos")


def _arquivos():
    """caminho relativo -> função que devolve a imagem (ou texto, para .txt)."""
    mar = "assets/cenario/marica/"
    arqs = {
        mar + "tileset_marica.png": marica_v2.atlas,
        mar + "tileset_marica.txt": marica_v2.atlas_txt,
        mar + "lagoa_anim.png": marica_v2.lagoa_anim,
        mar + "lagoa_var_anim.png": marica_v2.lagoa_var_anim,   # NOVO
        mar + "beira_lagoa_anim.png": marica_v2.beira_lagoa_anim,
        mar + "letreiro_marica.png": marica_fundo.letreiro,
        mar + "montanhas_fundo.png": marica_fundo.montanhas_fundo,
        mar + "poste_bandeira_anim.png": marica_props.poste_bandeira_anim,
        mar + "rede_volei.png": marica_props.rede_volei,
        mar + "amendoeira.png": marica_props.amendoeira,
        mar + "banco.png": marica_props.banco,
        mar + "quiosque_marica.png": marica_props.quiosque_marica,
        mar + "lixeira_orla.png": marica_props.lixeira_orla,
        mar + "bicicletario.png": marica_props.bicicletario,
        mar + "barco_pesca.png": marica_props.barco_pesca,
    }
    for mod in ("itens_v2", "ui_v2", "mapa_v2", "efeitos_v2"):
        try:
            m = __import__(mod)
        except ImportError:
            continue
        arqs.update(m.ARQUIVOS)
    return arqs


def gravar(rel, conteudo):
    destino = os.path.join(RAIZ, rel)
    if os.path.exists(destino):
        copia = os.path.join(ANTIGOS, rel)
        if not os.path.exists(copia):
            os.makedirs(os.path.dirname(copia), exist_ok=True)
            shutil.copy2(destino, copia)
        if rel.endswith(".png") and isinstance(conteudo, Image.Image):
            antigo = Image.open(destino).size
            if antigo != conteudo.size:
                raise ValueError(f"{rel}: tamanho mudou {antigo} -> {conteudo.size} (não pode)")
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    if isinstance(conteudo, str):
        with open(destino, "w", encoding="utf-8", newline="\n") as f:
            f.write(conteudo)
    else:
        conteudo.save(destino)


def main(filtro=None):
    for rel, func in _arquivos().items():
        if filtro and filtro not in rel:
            continue
        gravar(rel, func())
        print("ok", rel)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
