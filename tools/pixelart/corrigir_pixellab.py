"""Correção de cor dos monstrinhos gerados no PixelLab (sem gastar geração).

Por que existe: dois sprites saíram com a cor do MATERIAL errada, e reconhecer o
material é justamente o que o jogo treina (ESCOPO §1):
  - copo_isopor: saiu bege/pêssego, parecendo barro. Isopor real é branco-fosco.
  - pote_vidro: saiu azul-claro, igual à garrafa PET. Vidro comum é transparente
    com reflexo esverdeado; o azul confundia os dois materiais.

Como funciona: troca só o MATIZ/saturação da rampa de cores do corpo, mantendo a
luminosidade de cada pixel. Assim sombras, brilhos, contorno e rosto (olhos e
boca) continuam no mesmo lugar, só que na cor certa.

Idempotente: sempre lê os ORIGINAIS de assets/residuos/monstros_pixellab/originais/
(guardados na 1ª execução; a pasta tem .gdignore para o Godot não importar) e
regrava o arquivo usado pelo jogo. Rode de novo quantas vezes quiser:
    python -I tools/pixelart/corrigir_pixellab.py

Gera também a prancha antes/depois em docs/arte/piloto_pixellab/correcoes_cor.png.

Código escrito pelo agent programador-gameplay (Claude, Anthropic), 2026-11-24.
"""
import colorsys
import os
import shutil

from PIL import Image

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PASTA = os.path.join(RAIZ, "assets", "residuos", "monstros_pixellab")
PASTA_ORIGINAIS = os.path.join(PASTA, "originais")
PRANCHA = os.path.join(RAIZ, "docs", "arte", "piloto_pixellab", "correcoes_cor.png")
DIRECOES = ["south", "east", "north", "west"]

# --- copo_isopor: rampa pêssego -> branco-fosco / cinza muito claro ---
# Luminosidade do tom mais escuro e do mais claro do corpo no original (medido) e
# para onde cada um vai. Isopor é FOSCO: a sombra é cinza-claro, nunca marrom.
ISOPOR_V_ORIGINAL = (0.69, 0.97)
ISOPOR_V_NOVO = (0.66, 0.97)
# Leve tom frio (azulado) no cinza: branco puro com contorno quente voltava a parecer creme
ISOPOR_TINTA = (0.97, 0.985, 1.0)
# O contorno marrom-avermelhado (também usado nos olhos e na boca) vira cinza-ardósia escuro
ISOPOR_CONTORNO_ORIGINAL = (94, 34, 28)
ISOPOR_CONTORNO_NOVO = (64, 62, 72)
# Acima deste valor de saturação+escuro, o pixel é contorno/rosto (não corpo)
ISOPOR_V_MAX_CONTORNO = 0.45

# --- pote_vidro: azul-claro -> verde-água bem claro (vidro transparente) ---
VIDRO_MATIZ_NOVO = 150.0 / 360.0
VIDRO_FATOR_SATURACAO = 0.6
# Separa vidro (azul saturado) da tampa metálica (azul-acinzentado pouco saturado)
VIDRO_S_MIN = 0.24
VIDRO_H_MAX_TAMPA = 204.0 / 360.0
VIDRO_S_MIN_ESCURO = 0.45
VIDRO_H_FAIXA = (180.0 / 360.0, 210.0 / 360.0)


def _hsv(p):
    return colorsys.rgb_to_hsv(p[0] / 255.0, p[1] / 255.0, p[2] / 255.0)


def _rgb(h, s, v):
    r, g, b = colorsys.hsv_to_rgb(h, s, v)
    return (round(r * 255), round(g * 255), round(b * 255))


def corrigir_isopor(p):
    r, g, b, a = p
    if a == 0:
        return p
    h, s, v = _hsv(p)
    if v <= ISOPOR_V_MAX_CONTORNO:
        # Contorno e rosto: mesma escuridão relativa, sem o vermelho de barro
        return ISOPOR_CONTORNO_NOVO + (a,)
    # Corpo: mapeia a luminosidade original para a rampa cinza-clara do isopor
    v0, v1 = ISOPOR_V_ORIGINAL
    n0, n1 = ISOPOR_V_NOVO
    t = min(1.0, max(0.0, (v - v0) / (v1 - v0)))
    nv = n0 + (n1 - n0) * t
    cor = tuple(round(255 * nv * c) for c in ISOPOR_TINTA)
    return cor + (a,)


def _e_vidro(h, s):
    if not (VIDRO_H_FAIXA[0] <= h <= VIDRO_H_FAIXA[1]):
        return False
    if s < VIDRO_S_MIN:
        return False
    # Tons da tampa têm matiz mais "roxo-azulado" e pouca saturação
    return h < VIDRO_H_MAX_TAMPA or s >= VIDRO_S_MIN_ESCURO


def corrigir_vidro(p):
    r, g, b, a = p
    if a == 0:
        return p
    h, s, v = _hsv(p)
    if not _e_vidro(h, s):
        return p # tampa metálica, preto do contorno, bochechas e brilhos brancos ficam
    return _rgb(VIDRO_MATIZ_NOVO, s * VIDRO_FATOR_SATURACAO, v) + (a,)


CORRECOES = {
    "copo_isopor": corrigir_isopor,
    "pote_vidro": corrigir_vidro,
}


def _guardar_original(nome):
    os.makedirs(PASTA_ORIGINAIS, exist_ok=True)
    gdignore = os.path.join(PASTA_ORIGINAIS, ".gdignore")
    if not os.path.exists(gdignore):
        open(gdignore, "w").close()
    destino = os.path.join(PASTA_ORIGINAIS, nome)
    if not os.path.exists(destino):
        shutil.copy2(os.path.join(PASTA, nome), destino)
    return destino


def corrigir_tudo():
    pares = []
    for id_item, funcao in CORRECOES.items():
        for d in DIRECOES:
            nome = "%s_%s.png" % (id_item, d)
            if not os.path.exists(os.path.join(PASTA, nome)):
                continue
            original = Image.open(_guardar_original(nome)).convert("RGBA")
            novo = original.copy()
            # get_flattened_data no Pillow novo; getdata nos antigos
            pixels = getattr(original, "get_flattened_data", original.getdata)()
            novo.putdata([funcao(p) for p in pixels])
            novo.save(os.path.join(PASTA, nome))
            pares.append((original, novo))
    return pares


def prancha(pares, escala=4, fundo=(214, 196, 150, 255)):
    """Linha de cima: antes; linha de baixo: depois. Fundo cor de areia (onde aparecem)."""
    if not pares:
        return
    lado = pares[0][0].width * escala
    img = Image.new("RGBA", (lado * len(pares), lado * 2), fundo)
    for i, (antes, depois) in enumerate(pares):
        for linha, im in enumerate((antes, depois)):
            g = im.resize((lado, lado), Image.NEAREST)
            img.paste(g, (i * lado, linha * lado), g)
    os.makedirs(os.path.dirname(PRANCHA), exist_ok=True)
    img.save(PRANCHA)


if __name__ == "__main__":
    pares = corrigir_tudo()
    prancha(pares)
    print("corrigidos: %d sprites; prancha em %s" % (len(pares), PRANCHA))
