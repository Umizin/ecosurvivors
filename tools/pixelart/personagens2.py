"""Personagens novos da Etapa 2 (ESCOPO §5, item 2d) e respiração parada (2j).

Mesmo layout de gari_folha.png (160×128: 5 colunas = parado + 4 de andar;
linhas = baixo, esquerda, direita, cima), mesmas pernas e ciclo de andar do
protagonista (personagem.py), então o mesmo código de animação serve.

- Jogadora de vôlei: top esportivo turquesa com faixa branca, faixa de cabelo,
  rabo de cavalo, short azul-marinho, descalça (vôlei de praia).
- Surfista: cabelo descolorido de sol, lycra branca com onda turquesa,
  bermuda de surf magenta e a PRANCHA ao lado do corpo (desenhada por cima
  do quadro, sobe e desce junto com o tronco).
- Ciclista: capacete laranja com entradas de ar e jugular, camisa de ciclismo
  roxa, luvas pretas, bermuda de ciclismo preta e tênis. Anda a pé.

Nenhuma roupa usa as 6 cores puras das lixeiras como cor dominante.

<id>_idle_anim.png (4 quadros 32×32, de frente): respiração. Quadros 1 e 2
"soltam o ar": o tronco perde 1 linha e a cabeça desce 1 px; os pés não mexem.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
from PIL import Image, ImageDraw, ImageOps
from base import hexcor, matriz_para_imagem, sombra_elipse, TRANSP
import personagem as gari
import personagens as p1

CONTORNO = gari.CONTORNO
CICLO = gari.CICLO
_pal = p1._pal
_pernas = p1._pernas


# ============================ JOGADORA DE VÔLEI ============================
PAL_VOLEI = _pal({
    "V": "#f6f2ea", "v": "#c9cfd6",                                  # faixa de cabelo
    "H": "#3a1e14", "h": "#6a3a24",                                  # cabelo
    "S": "#c98a5c", "s": "#9a6238", "l": "#e2a878", "c": "#e08a74",  # pele
    "E": "#1c1424", "w": "#ffffff", "M": "#9a3a40",                  # olhos, boca
    "T": "#2fb5a8", "t": "#1f857c", "p": "#6ad8c8",                  # top turquesa
    "W": "#f6f2ea",                                                  # faixa branca do top
    "N": "#2a3a6a", "n": "#1c284e", "m": "#43589a",                  # short
    "D": "#c98a5c", "d": "#9a6238",                                  # pés descalços
})
VOLEI_FRENTE_CABECA = [
    "......HHHHHH.hh...",
    "....HHhhhhHHHHhh..",
    "...HhhhHHHHHHHHh..",
    "...VVVVVVVVVVVV...",
    "..HHHHHHHHHHHHHH..",
    "..HHhSSSSSSSShHH..",
    "..HSlSSSSSSSSSsH..",
    "..HSlwESSSSwESsH..",
    "..HSlEESSSSEESsH..",
    "..HScSSSSSSSScSH..",
    "...HSSSSMMSSSSH...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
VOLEI_FRENTE_TRONCO = [
    "....STTTTTTTTS....",
    "...SpTTTTTTTTtS...",
    "..SSpTTWWWWTTtSS..",
    "..SSpTTTTTTTTtSS..",
    "..SlpTTTTTTTTtsS..",
    "..lsTTTTTTTTTTsl..",
]
VOLEI_COSTAS_CABECA = list(p1.SV_COSTAS_CABECA)  # faixa (V) e rabo de cavalo iguais
VOLEI_COSTAS_TRONCO = [
    "....STTTTTTTTS....",
    "...SpTTTTTTTTtS...",
    "..SSpTTTTTTTTtSS..",
    "..SSpTTTWWTTTtSS..",
    "..SlpTTTWWTTTtsS..",
    "..lsTTTTTTTTTTsl..",
]
VOLEI_LADO_CABECA = list(p1.SV_LADO_CABECA)
VOLEI_LADO_CABECA[3] = "..VVVVVVVVVVV....."
VOLEI_LADO_CABECA[4] = "..HHHHHHHHHHHH...."
VOLEI_LADO_TRONCO = [
    "......TTTTTt......",
    ".....TTTTTTTt.....",
    ".....TTTpSTTt.....",
    ".....WWWpSWWt.....",
    ".....TTTTSTTt.....",
    ".....TTTTlTTt.....",
]
JOGADORA_VOLEI = p1.Personagem(
    PAL_VOLEI,
    (VOLEI_FRENTE_CABECA, VOLEI_FRENTE_TRONCO),
    (VOLEI_COSTAS_CABECA, VOLEI_COSTAS_TRONCO),
    (VOLEI_LADO_CABECA, VOLEI_LADO_TRONCO),
    gari.PERNAS_FRENTE, gari.PERNAS_LADO,
)


# ================================ SURFISTA ================================
PAL_SURF = _pal({
    "Y": "#d9a84a", "y": "#f2d27a",                                  # cabelo descolorido
    "S": "#a8683e", "s": "#7a4626", "l": "#c98a5c", "c": "#b8705a",  # pele bronzeada
    "E": "#1c1424", "w": "#ffffff", "M": "#5a1e18",                  # olhos, boca
    "L": "#eef3f5", "o": "#b9c6d0", "p": "#ffffff",                  # lycra branca
    "W": "#2fb5a8",                                                  # onda turquesa
    "N": "#b04aa0", "n": "#7e2e72", "m": "#d070c0",                  # bermuda de surf
    "D": "#3fa4a8", "d": "#a8683e",                                  # chinelo, pé
})
SURF_FRENTE_CABECA = [
    ".....YYYYYYY......",
    "...YYyyyyYYYYY....",
    "..YyyyYYYYYyYYY...",
    "..YYyYYYyYYYYYYY..",
    "..YYYyYYYyYYyYYY..",
    "..YYYSSYSSSYSYYY..",
    "..YSlSSSSSSSSSsY..",
    "..YSlwESSSSwESsY..",
    ".sSSlEESSSSEESSs..",
    "..SScSSSSSSSScSs..",
    "...SSSSMMMMSSSs...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
SURF_FRENTE_TRONCO = [
    "....oLLLLLLLLo....",
    "...oLLLLLLLLLLo...",
    "..SpLLLLLLLLLLoS..",
    "..SpWWLLLLLLWWoS..",
    "..SpLLWWWWWWLLoS..",
    "..lsLLLLLLLLLLsl..",
]
SURF_COSTAS_CABECA = [
    ".....YYYYYYY......",
    "...YYyyyyYYYYY....",
    "..YyyyYYYYYyYYY...",
    "..YYyYYYyYYYYYYY..",
    "..YYYyYYYyYYyYYY..",
    "..YyYYYyYYYYYyYY..",
    "..YYyYYYYyYYYYYY..",
    "..YYYYyYYYYyYYYY..",
    ".sYYYYYYYYYYYYYYs.",
    "..YYyYYYYYYYyYYY..",
    "...YYYYYYYYYYYY...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
SURF_COSTAS_TRONCO = [
    "....oLLLLLLLLo....",
    "...oLLLLLLLLLLo...",
    "..SpLLLLLLLLLLoS..",
    "..SpLLWWLLWWLLoS..",
    "..SpWWLLWWLLWWoS..",
    "..lsLLLLLLLLLLsl..",
]
SURF_LADO_CABECA = [
    "....YYYYYYY.......",
    "..YYyyyyYYYYY.....",
    ".YyyyYYYYYyYYY....",
    ".YYyYYYyYYYYYYY...",
    "YYYYyYYYYyYYYYY...",
    "YYYYYYYSSYSSSS....",
    ".YYYYYSSSSSwES....",
    "..YYYsSlSSSEES....",
    "..YYYYSSSSSSSSS...",
    "...YYYSScSSSSS....",
    "....YSSSSSSMMs....",
    ".....sSSSSSSs.....",
    ".......sss........",
]
SURF_LADO_TRONCO = [
    "......oLLLLo......",
    ".....oLLLLLLo.....",
    ".....oLLpSLLo.....",
    ".....WWWpSWWo.....",
    ".....oLLLSLLo.....",
    ".....oLLLlLLo.....",
]
SURF_PERNAS_FRENTE = gari.PERNAS_FRENTE
SURF_PERNAS_LADO = gari.PERNAS_LADO


def prancha_surf():
    """Prancha 7×30 vista de frente (de pé ao lado do corpo): branca com
    longarina e faixa coral, bico arredondado, quilha embaixo."""
    img = Image.new("RGBA", (9, 31), TRANSP)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([1, 0, 7, 29], 3, fill=hexcor("#2a1c2e"))
    d.rounded_rectangle([2, 1, 6, 28], 2, fill=hexcor("#f6f2ea"))
    d.line([2, 3, 2, 26], fill=hexcor("#ffffff"))
    d.line([6, 3, 6, 26], fill=hexcor("#c9cfd6"))
    d.line([4, 2, 4, 27], fill=hexcor("#d9c9a2"))             # longarina de madeira
    d.rectangle([2, 9, 6, 11], fill=hexcor("#ee7468"))         # faixa coral
    d.rectangle([2, 12, 6, 12], fill=hexcor("#2fb5a8"))
    d.rectangle([4, 29, 4, 30], fill=hexcor("#2a1c2e"))        # quilha
    return img


class Surfista(p1.Personagem):
    """Personagem + prancha. A prancha fica de pé ao lado do corpo e acompanha
    o "bob" do passo (o tronco desce 1 px quando a perna dobra)."""

    def _com_prancha(self, q, direcao, alt_pernas):
        prancha = prancha_surf()
        bob = 7 - alt_pernas        # parado tem 7 linhas de perna; passo tem 6
        y = 0 + bob
        out = Image.new("RGBA", (32, 32), TRANSP)
        if direcao == "baixo":
            out.alpha_composite(prancha, (23, y))
            out.alpha_composite(q)
        elif direcao == "cima":
            out.alpha_composite(prancha, (0, y))
            out.alpha_composite(q)
        else:  # direita (a esquerda é espelho): prancha atrás, nas costas
            out.alpha_composite(prancha, (5, y))
            out.alpha_composite(q)
        return out

    def quadros(self, direcao):
        base = super().quadros(direcao)
        alts = [len(gari.PERNAS_FRENTE[p]) for p in CICLO]
        if direcao == "esquerda":
            dir_ = [self._com_prancha(ImageOps.mirror(q), "direita", a) for q, a in zip(base, alts)]
            return [ImageOps.mirror(q) for q in dir_]
        return [self._com_prancha(q, direcao, a) for q, a in zip(base, alts)]


SURFISTA = Surfista(
    PAL_SURF,
    (SURF_FRENTE_CABECA, SURF_FRENTE_TRONCO),
    (SURF_COSTAS_CABECA, SURF_COSTAS_TRONCO),
    (SURF_LADO_CABECA, SURF_LADO_TRONCO),
    SURF_PERNAS_FRENTE, SURF_PERNAS_LADO,
)


# ================================ CICLISTA ================================
PAL_CICLO = _pal({
    "K": "#f07a2a", "k": "#ffa64a", "q": "#b8521a", "g": "#3a2a2a",  # capacete e entradas de ar
    "b": "#2a2a30",                                                  # jugular
    "H": "#4a2a1a", "h": "#6e4228",                                  # cabelo
    "S": "#e0a878", "s": "#b07a50", "l": "#f2c49a", "c": "#ec9a88",  # pele
    "E": "#1c1424", "w": "#ffffff", "M": "#9a3a40",                  # olhos, boca
    "J": "#7c5ad6", "j": "#5a3ea8", "p": "#a888f0",                  # camisa roxa
    "W": "#f6f2ea",                                                  # faixas brancas
    "L": "#26262e",                                                  # luvas
    "N": "#26262e", "n": "#18181e", "m": "#40404c",                  # bermuda de ciclismo
    "D": "#f6f2ea", "d": "#9aa2ae",                                  # tênis
})
CICLO_FRENTE_CABECA = [
    "......KKKKKK......",
    "....KkkgKKgKKq....",
    "...KkkKKgKKgKqq...",
    "...KkKgKKgKKgqq...",
    "..qKKKKKKKKKKKKq..",
    "..bHhSSSSSSSShHb..",
    "..bSlSSSSSSSSSsb..",
    "..bSlwESSSSwESsb..",
    ".sbSlEESSSSEESsbs.",
    "..bScSSSSSSSScSb..",
    "...bSSSSMMSSSSb...",
    "....bbSSSSSSbb....",
    ".......ssss.......",
]
CICLO_FRENTE_TRONCO = [
    "....jJJJWWJJJj....",
    "...jJJJJWWJJJJj...",
    "..SpJJJJWWJJJJjS..",
    "..SpWWWJJJJWWWjS..",
    "..SpJJJJJJJJJJjS..",
    "..LLJJJJJJJJJJLL..",
]
CICLO_COSTAS_CABECA = [
    "......KKKKKK......",
    "....KkkgKKgKKq....",
    "...KkkKKgKKgKqq...",
    "...KkKgKKgKKgqq...",
    "..qKKKKKKKKKKKKq..",
    "..qKKKKKKKKKKKKq..",
    "..HHHHHHHHHHHHHH..",
    "..HhHHHHHHHHHHHH..",
    ".sHHhHHHHHHHHHHHs.",
    "..HHHHHHHHHHHHHH..",
    "...HHHHHHHHHHHH...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
CICLO_COSTAS_TRONCO = [
    "....jJJJJJJJJj....",
    "...jJJJJJJJJJJj...",
    "..SpJJJJJJJJJJjS..",
    "..SpWWWWWWWWWWjS..",
    "..SpJjJJjJJjJJjS..",
    "..LLJjJJjJJjJJLL..",
]
CICLO_LADO_CABECA = [
    ".....KKKKKK.......",
    "...KkkgKKKKq......",
    "..KkKKgKKgKqq.....",
    "..KkgKKKgKKKqq....",
    "..qKKKKKKKKKKKKq..",
    "..HHHHbSSSSSSS....",
    "..HHhHbSSSSwES....",
    "..HHHsbSlSSEES....",
    "..HHHHHbSSSSSSS...",
    "...HHHSbcSSSSS....",
    "....HSSSbbbMSs....",
    ".....sSSSSSSs.....",
    ".......sss........",
]
CICLO_LADO_TRONCO = [
    "......jJJJJj......",
    ".....jJJJJJJj.....",
    ".....jJJpSJJj.....",
    ".....WWWpSWWj.....",
    ".....jJJJSJJj.....",
    ".....jJJJLJJj.....",
]
CICLISTA = p1.Personagem(
    PAL_CICLO,
    (CICLO_FRENTE_CABECA, CICLO_FRENTE_TRONCO),
    (CICLO_COSTAS_CABECA, CICLO_COSTAS_TRONCO),
    (CICLO_LADO_CABECA, CICLO_LADO_TRONCO),
    gari.PERNAS_FRENTE, gari.PERNAS_LADO,
)

# a jogadora joga descalça: na paleta dela o "tênis" (D/d) já é cor de pele


# ================================ RETRATOS ================================
FUNDO_RETRATO = {"jogadora_volei": "#a8e6dc", "surfista": "#f8d48c", "ciclista": "#d8c6f6"}
RETRATO = {
    "jogadora_volei": (VOLEI_FRENTE_CABECA + VOLEI_FRENTE_TRONCO[:4], PAL_VOLEI),
    "surfista": (SURF_FRENTE_CABECA + SURF_FRENTE_TRONCO[:4], PAL_SURF),
    "ciclista": (CICLO_FRENTE_CABECA + CICLO_FRENTE_TRONCO[:4], PAL_CICLO),
}


def retrato(id_):
    """32×32, mesma composição dos retratos da Etapa 1.5 (personagens.py)."""
    linhas, pal = RETRATO[id_]
    sprite = matriz_para_imagem(linhas, pal, contorno=CONTORNO)
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 31, 31], 5, fill=hexcor("#3b2f4a"))
    d.rounded_rectangle([1, 1, 30, 30], 4, fill=hexcor(FUNDO_RETRATO[id_]))
    d.line([4, 2, 27, 2], fill=(255, 255, 255, 140))
    if id_ == "surfista":  # bico da prancha aparecendo atrás do ombro
        p = prancha_surf()
        q.alpha_composite(p.crop((0, 0, 9, 22)), (22, 4))
    q.alpha_composite(sprite, ((32 - sprite.width) // 2, 31 - sprite.height + 4))
    d.rounded_rectangle([0, 0, 31, 31], 5, outline=hexcor("#3b2f4a"))
    return q


# ============================ RESPIRAÇÃO (IDLE) ============================

def _quadro_idle(cabeca, tronco, pernas, paleta, soltar):
    if soltar:
        # solta o ar: some a 2ª linha do tronco (peito), a cabeça desce 1 px
        tronco = tronco[:1] + tronco[2:]
    sprite = matriz_para_imagem(cabeca + tronco + pernas, paleta, contorno=CONTORNO)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, 29, 16 + (1 if soltar else 0), 5)
    q.alpha_composite(sprite, ((32 - sprite.width) // 2, max(0, 31 - sprite.height)))
    return q


DADOS_IDLE = {
    "gari": (gari.FRENTE_CABECA, gari.FRENTE_TRONCO, gari.PERNAS_FRENTE["parado"], gari.PALETA),
    "salva_vidas": (p1.SV_FRENTE_CABECA, p1.SV_FRENTE_TRONCO, gari.PERNAS_FRENTE["parado"], p1.PAL_SV),
    "catadora": (p1.CAT_FRENTE_CABECA, p1.CAT_FRENTE_TRONCO, p1.CAT_PERNAS_FRENTE["parado"], p1.PAL_CAT),
    "jogadora_volei": (VOLEI_FRENTE_CABECA, VOLEI_FRENTE_TRONCO, gari.PERNAS_FRENTE["parado"], PAL_VOLEI),
    "surfista": (SURF_FRENTE_CABECA, SURF_FRENTE_TRONCO, gari.PERNAS_FRENTE["parado"], PAL_SURF),
    "ciclista": (CICLO_FRENTE_CABECA, CICLO_FRENTE_TRONCO, gari.PERNAS_FRENTE["parado"], PAL_CICLO),
}


def idle_anim(id_):
    cab, tro, per, pal = DADOS_IDLE[id_]
    quadros = [_quadro_idle(cab, tro, per, pal, s) for s in (False, True, True, False)]
    if id_ == "surfista":
        com = []
        for k, q in enumerate(quadros):
            out = Image.new("RGBA", (32, 32), TRANSP)
            out.alpha_composite(prancha_surf(), (23, 0))
            out.alpha_composite(q)
            com.append(out)
        quadros = com
    return quadros


FOLHAS = {"jogadora_volei": JOGADORA_VOLEI, "surfista": SURFISTA, "ciclista": CICLISTA}
