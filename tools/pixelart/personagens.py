"""Personagens jogáveis da loja (ESCOPO §5, Etapa 1.5): salva-vidas e catadora.

Mesmo layout de assets/jogador/jogador_folha.png (160×128): 5 colunas
(parado + 4 de andar) × 4 linhas (baixo, esquerda, direita, cima). As pernas
e o ciclo de andar são os do protagonista (personagem.py), assim os três
andam igual e o código de animação serve para todos.

- Salva-vidas: jovem guarda-vidas, regata vermelho-coral com a cruz branca
  (símbolo de salvamento), viseira, rabo de cavalo, apito no cordão e o
  flutuador de resgate laranja nas costas. O vermelho é coral e mais escuro que
  o vermelho da lixeira (a lixeira continua sendo a cor mais forte da tela).
- Catadora: profissional da reciclagem. Lenço na cabeça, colete de trabalho
  com faixa refletiva e crachá da cooperativa, luvas, calça e botina, e o
  bag de ráfia nas costas. Postura ereta e sorriso: retratada com orgulho do
  ofício, não como figura de pena.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-22.
"""
from PIL import Image, ImageDraw, ImageOps
from base import hexcor, matriz_para_imagem, sombra_elipse, TRANSP
import personagem as gari

CONTORNO = gari.CONTORNO
CICLO = gari.CICLO


def _pal(d):
    return {k: ("c", v) for k, v in d.items()}


def _pernas(base, troca):
    """Copia as pernas do gari trocando caracteres (ex.: perna à mostra -> calça)."""
    tab = str.maketrans(troca)
    return {k: [l.translate(tab) for l in v] for k, v in base.items()}


def _quadro(cabeca, tronco, pernas, paleta):
    sprite = matriz_para_imagem(cabeca + tronco + pernas, paleta, contorno=CONTORNO)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, 29, 16, 5)
    x = (32 - sprite.width) // 2
    y = 31 - sprite.height
    q.alpha_composite(sprite, (x, max(0, y)))
    return q


class Personagem:
    def __init__(self, paleta, frente, costas, lado, pernas_frente, pernas_lado):
        self.paleta = paleta
        self.frente, self.costas, self.lado = frente, costas, lado
        self.pf, self.pl = pernas_frente, pernas_lado

    def quadros(self, direcao):
        if direcao == "baixo":
            return [_quadro(*self.frente, self.pf[p], self.paleta) for p in CICLO]
        if direcao == "cima":
            return [_quadro(*self.costas, self.pf[p], self.paleta) for p in CICLO]
        lado = [_quadro(*self.lado, self.pl[p], self.paleta) for p in CICLO]
        return lado if direcao == "direita" else [ImageOps.mirror(q) for q in lado]

    def folha(self):
        folha = Image.new("RGBA", (160, 128), TRANSP)
        for lin, d in enumerate(gari.DIRECOES):
            qs = self.quadros(d)
            folha.alpha_composite(qs[0], (0, lin * 32))
            for col, q in enumerate(qs):
                folha.alpha_composite(q, ((col + 1) * 32, lin * 32))
        return folha


# =============================== SALVA-VIDAS ===============================

PAL_SV = _pal({
    "V": "#f4f1ea", "v": "#c9cfd6",                                  # viseira
    "H": "#2a1712", "h": "#5a3424",                                  # cabelo
    "S": "#d49a6a", "s": "#a86e44", "l": "#ecb88a", "c": "#e58c78",  # pele
    "E": "#1c1424", "w": "#ffffff", "M": "#b0443c",                  # olhos, boca
    "O": "#d9463e", "o": "#a8302c", "p": "#ee7468",                  # regata coral
    "X": "#ffffff",                                                  # cruz
    "g": "#f4f1ea", "A": "#c9d3dc",                                  # cordão e apito
    "B": "#f07a2a", "b": "#b8521a", "k": "#ffb070",                  # flutuador de resgate
    "N": "#26385e", "n": "#1a284a", "m": "#3d5590",                  # short
    "D": "#3fa4a8", "d": "#d49a6a",                                  # chinelo, pé
})

SV_FRENTE_CABECA = [
    "......HHHHHH......",
    "....HHhhhhHHHH....",
    "...HhhhHHHHHHHH...",
    "...VVVVVVVVVVVV...",
    "..vvvvvvvvvvvvvv..",
    "..HHhSSSSSSSShHH..",
    "..HSlSSSSSSSSSsH..",
    "..HSlwESSSSwESsH..",
    "..HSlEESSSSEESsH..",
    "..HScSSSSSSSScSH..",
    "..HHSSSSMMSSSSHH..",
    "...HHsSSSSSSsHH...",
    ".......ssss.......",
]
SV_FRENTE_TRONCO = [
    "....SOOOggOOOS....",
    "...SpOOOggOOOoS...",
    "..SSpOOgOOOXOoSS..",
    "..SSpOOAOOXXXoSS..",
    "..SlpOOOOOOXOosS..",
    "..lsoOOOOOOOOosl..",
]
SV_COSTAS_CABECA = [
    "......HHHHHH......",
    "....HHhhhhHHHH....",
    "...HhhhHHHHHHHH...",
    "...VVVVVVVVVVVV...",
    "..HHHHHHHHHHHHHH..",
    "..HhHHHHhHHHHHHH..",
    "..HhhHHHhHHHHHHH..",
    "..HHHHHHhhHHHHHH..",
    "..HHHHHHHHHHHHHH..",
    "...HHHHHhHHHHHH...",
    "....HHHHHHHHHH....",
    "....sSSShhSSSs....",
    ".......hHh........",
]
SV_COSTAS_TRONCO = [
    "....SOOOhHOOOS....",
    "...SbBBBBHBOOoS...",
    "..SSpOOkBBBBOoSS..",
    "..SSpOOOXOBBBBSS..",
    "..SlpOXXXXXOBBbS..",
    "..lsoOOOXOOOOosl..",
]
SV_LADO_CABECA = [
    ".....HHHHHH.......",
    "...HhhhhHHHH......",
    "..HhhhHHHHHHH.....",
    "..VVVVVVVVVVVv....",
    "..HHHHHHHVvvvvvvv.",
    "HHHHHHHSSSSSSS....",
    "HhHHhHSSSSSwES....",
    ".HHHHsSlSSSEES....",
    "..HHHHSSSSSSSSS...",
    "...HHHSScSSSSS....",
    "....HSSSSSSMSs....",
    ".....sSSSSSSs.....",
    ".......sss........",
]
SV_LADO_TRONCO = [
    "...Bk.oOOOOg......",
    "..BkBbOOOOOgo.....",
    "..BkBbOOpSOAo.....",
    "..BkBbOOpSOOo.....",
    "..BkBbOOOSOOo.....",
    "..bBbbOOOlOOo.....",
]

SALVA_VIDAS = Personagem(
    PAL_SV,
    (SV_FRENTE_CABECA, SV_FRENTE_TRONCO),
    (SV_COSTAS_CABECA, SV_COSTAS_TRONCO),
    (SV_LADO_CABECA, SV_LADO_TRONCO),
    gari.PERNAS_FRENTE, gari.PERNAS_LADO,
)


# ================================ CATADORA ================================

PAL_CAT = _pal({
    "K": "#c2407e", "k": "#e070a6", "q": "#8a2458", "y": "#ffd36a",  # lenço (com bolinhas)
    "H": "#1e120e", "h": "#3e2618",                                  # cabelo crespo
    "S": "#8a5634", "s": "#64391f", "l": "#a86e46", "c": "#9c5a40",  # pele
    "E": "#1c1424", "w": "#ffffff", "M": "#4e1e18", "e": "#e9b830",  # olhos, boca, brinco
    "G": "#d8dde3", "j": "#aab4c0",                                  # camiseta (mangas)
    "O": "#7d8a3c", "o": "#58632a", "p": "#a0ad58",                  # colete de trabalho
    "R": "#eef3f5", "r": "#b9c4ca",                                  # faixa refletiva
    "g": "#4a3a2a",                                                  # alça do bag
    "C": "#ffffff", "x": "#3fa4a8",                                  # crachá da cooperativa
    "L": "#d9a64a", "Z": "#a87a2a",                                  # luvas de raspa
    "B": "#ece6d6", "b": "#c8bfa8", "t": "#a89c80",                  # bag de ráfia (trama)
    "N": "#3e5a86", "n": "#2c4266", "m": "#56749e",                  # calça
    "J": "#3e5a86", "i": "#2c4266",                                  # perna da calça
    "D": "#4a2e1c", "d": "#2e1c12",                                  # botina
})

CAT_FRENTE_CABECA = [
    "......KKKKKK......",
    "....KkKyKKkKKK....",
    "...KKyKKkKKyKKq...",
    "...KkKKKKyKKKqq...",
    "..qKKKKKKKKKKKKq..",
    "..HHhSSSSSSSShHH..",
    "..HSlSSSSSSSSSsH..",
    "..HSlwESSSSwESsH..",
    ".eSSlEESSSSEESSe..",
    "..SScSSSSSSSScSs..",
    "...SSSSMSSMSSSs...",
    "....sSSSMMSSSs....",
    ".......ssss.......",
]
CAT_FRENTE_TRONCO = [
    "....oOgGGGGgOo....",
    "...oOOgGGGGgOOo...",
    "..GpOOgOGGOgCxoG..",
    "..GpRRgRGGRgRRrG..",
    "..jpOOOOGGOOOOoj..",
    "..LZOOOOGGOOOOZL..",
]
CAT_COSTAS_CABECA = [
    "......KKKKKK......",
    "....KkKyKKkKKK....",
    "...KKyKKkKKyKKq...",
    "...KkKKKKyKKKqq...",
    "..KKKKKyKKKKKKqq..",
    "..KKqKKKKKKKyKKK..",
    "..HKKKKKKKKKKKKH..",
    "..HHqqKKKKKKqqHH..",
    ".sHHHHqKKKKqHHHHs.",
    "..HHHBBBBBBBBHHH..",
    "...HBbBtBBtBbBH...",
    "....BBtBBBBtBB....",
    "....BtBBtBBtBB....",
]
CAT_COSTAS_TRONCO = [
    "...gBBtBBtBBtBg...",
    "..GBtBBtBBtBBtBG..",
    "..GBBtBBtBBtBBbG..",
    "..jBtBBtBBtBBtbj..",
    "..LBBtBBtBBtBbbL..",
    "..LZbbbbbbbbbbZL..",
]
CAT_LADO_CABECA = [
    ".....KKKKKK.......",
    "...KkKyKKKKq......",
    "..KkKKKyKKKqq.....",
    "..KKyKKKKKKqq.....",
    "..qKKKKKKKKKKq....",
    "BBBHHHSSSSSSS.....",
    "BtBHHHSSSSSwES....",
    "BBtHsSlSSSSEES....",
    "BtBBHSSSSSSSSSS...",
    "BBtBHHSScSSSSS....",
    "BtBBBHSSSSSMSs....",
    "BBtBBsSSSSSSs.....",
    "BtBBB..sss........",
]
CAT_LADO_TRONCO = [
    "BBtBBgoOOOOo......",
    "BtBBBgOOOOOOo.....",
    "BBtBbgOOGGOOo.....",
    "BtBBbgRRGGRRr.....",
    "BBtbbgOOOLOOo.....",
    ".bbbb.OOOZOOo.....",
]

# calça comprida e botina: as pernas à mostra (S, s) do gari viram calça (J, i)
CAT_PERNAS_FRENTE = _pernas(gari.PERNAS_FRENTE, {"S": "J", "s": "i"})
CAT_PERNAS_LADO = _pernas(gari.PERNAS_LADO, {"S": "J", "s": "i"})

CATADORA = Personagem(
    PAL_CAT,
    (CAT_FRENTE_CABECA, CAT_FRENTE_TRONCO),
    (CAT_COSTAS_CABECA, CAT_COSTAS_TRONCO),
    (CAT_LADO_CABECA, CAT_LADO_TRONCO),
    CAT_PERNAS_FRENTE, CAT_PERNAS_LADO,
)


# ================================ RETRATOS ================================

FUNDO_RETRATO = {"gari": "#f8c48c", "salva_vidas": "#a8dcef", "catadora": "#cfe3a8"}


def retrato(id_):
    """32×32 para a loja: cabeça e ombros de frente, na MESMA escala do jogo
    (1 px = 1 px, sem ampliar: não mistura densidades), sobre um fundo
    arredondado de cor própria do personagem."""
    if id_ == "gari":
        linhas = gari.FRENTE_CABECA + gari.FRENTE_TRONCO[:4]
        pal = gari.PALETA
    elif id_ == "salva_vidas":
        linhas = SV_FRENTE_CABECA + SV_FRENTE_TRONCO[:4]
        pal = PAL_SV
    else:
        linhas = CAT_FRENTE_CABECA + CAT_FRENTE_TRONCO[:4]
        pal = PAL_CAT
    sprite = matriz_para_imagem(linhas, pal, contorno=CONTORNO)
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 31, 31], 5, fill=hexcor("#3b2f4a"))
    d.rounded_rectangle([1, 1, 30, 30], 4, fill=hexcor(FUNDO_RETRATO[id_]))
    d.line([4, 2, 27, 2], fill=(255, 255, 255, 140))
    # corta os ombros na borda de baixo (enquadramento de retrato)
    # sobe 4 px: os ombros saem pela borda de baixo e o rosto fica no meio
    q.alpha_composite(sprite, ((32 - sprite.width) // 2, 31 - sprite.height + 4))
    d.rounded_rectangle([0, 0, 31, 31], 5, outline=hexcor("#3b2f4a"))
    return q
