"""Protagonista: jovem agente de limpeza da orla (uniforme laranja de gari,
boné, borrifador nas costas, que é de onde sai o "jato" do jogo).

Quadros de 32×32. Cada direção = cabeça + tronco + pernas (matrizes),
assim a animação de andar só troca as pernas e desce o corpo 1 px no passo
("bob"), que é o que dá peso ao andar em pixel art.
A esquerda é o espelho da direita.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
from PIL import Image, ImageOps
from base import hexcor, matriz_para_imagem, sombra_elipse, TRANSP

PALETA = {k: ("c", v) for k, v in {
    "K": "#2f9e9a", "k": "#62cbbf", "q": "#1f6f73", "b": "#18575b",  # boné
    "H": "#2b1a14", "h": "#4e3226",                                  # cabelo
    "S": "#b97a4c", "s": "#8f5636", "l": "#d99e6c", "c": "#d9806a",  # pele
    "E": "#1c1424", "w": "#ffffff", "M": "#7a3426",                  # olhos, boca
    "O": "#ee7f32", "o": "#bf5a20", "p": "#f8a85c",                  # camisa laranja
    "R": "#e6eef0", "r": "#aebcc4",                                  # faixa refletiva
    "g": "#3a4250",                                                  # alça
    "N": "#2f4470", "n": "#22325a", "m": "#43609a",                  # bermuda
    "D": "#3a3346", "d": "#f0ece4",                                  # tênis
    "B": "#9aa8b8", "v": "#cfdae5", "V": "#6c7a8c",                  # tanque
}.items()}
CONTORNO = hexcor("#2a1c2e")

# ------------------------------- de frente -------------------------------
FRENTE_CABECA = [
    "......KKKKKK......",
    "....KkkkkKKKKK....",
    "...KkkkKKKKKKKq...",
    "...KkKKKKKKKKqq...",
    "..bbbbbbbbbbbbbb..",
    "..HHhSSSSSSSShHH..",
    "..HSlSSSSSSSSSsH..",
    "..HSlwESSSSwESsH..",
    ".sSSlEESSSSEESSs..",
    "..SScSSSSSSSScSs..",
    "...SSSSSMMSSSSs...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
FRENTE_TRONCO = [
    "....oOgOOOOgOo....",
    "...oOOgOOOOgOOo...",
    "..SpOOgOOOOgOOoS..",
    "..SpRRgRRRRgRRrS..",
    "..SpOOOOOOOOOOoS..",
    "..lsOOOOOOOOOOsl..",
]
PERNAS_FRENTE = {
    "parado": [
        "....NNNNNNNNNN....",
        "....mNNNNNNNNn....",
        "....mNNn..mNNn....",
        ".....SS....Ss.....",
        ".....SS....Ss.....",
        "....dDD....DDd....",
        "....ddd....ddd....",
    ],
    "passo_a": [
        "....NNNNNNNNNN....",
        "....mNNn..mNNn....",
        ".....SS....Ss.....",
        ".....SS....DD.....",
        "....dDD....dd.....",
        "....ddd...........",
    ],
    "passo_b": [
        "....NNNNNNNNNN....",
        "....mNNn..mNNn....",
        ".....SS....Ss.....",
        ".....DD....Ss.....",
        ".....dd....DDd....",
        "...........ddd....",
    ],
}

# -------------------------------- de costas -------------------------------
COSTAS_CABECA = [
    "......KKKKKK......",
    "....KkkkkKKKKK....",
    "...KkkkKKKKKKKq...",
    "...KkKKKKKKKKqq...",
    "..KKKKKKKKKKKKqq..",
    "..HHHHHqHHqHHHHH..",
    "..HhHHHHHHHHHHHH..",
    "..HhhHHHHHHHHHHH..",
    ".sHHHHHHHHHHHHHHs.",
    "..HHHHHHHHHHHHHH..",
    "...HHHHHHHHHHHH...",
    "....sSSSSSSSSs....",
    ".......ssss.......",
]
COSTAS_TRONCO = [
    "....oOOBBBBOOo....",
    "...oOBvBBBBBVOo...",
    "..SpOBvBBBBBVOoS..",
    "..SpRBvBBBBBVRrS..",
    "..SpOBvBBBBBVOoS..",
    "..lsOOVVVVVVOOsl..",
]

# --------------------------- de lado (direita) ----------------------------
LADO_CABECA = [
    ".....KKKKKK.......",
    "...KkkkkKKKKq.....",
    "..KkkkKKKKKKqq....",
    "..KkKKKKKKKKqq....",
    "..KKKKKKKKKbbbbbb.",
    "..HHHHHSSSSSSS....",
    "..HHhHSSSSSwES....",
    "..HHHsSlSSSEES....",
    "..HHHHSSSSSSSSS...",
    "...HHHSScSSSSS....",
    "....HSSSSSSMSs....",
    ".....sSSSSSSs.....",
    ".......sss........",
]
LADO_TRONCO = [
    "...BB.oOOOOo......",
    "..BvBBOOOOOOo.....",
    "..BvBBOOpSOOo.....",
    "..BvBBRRpSRRr.....",
    "..BvBBOOOSOOo.....",
    "..VBBVOOOlOOo.....",
]
PERNAS_LADO = {
    "parado": [
        "......NNNNNN......",
        "......mNNNNn......",
        "......mNNNNn......",
        ".......SSSs.......",
        ".......SSSs.......",
        ".......DDDDD......",
        ".......dddddd.....",
    ],
    "passo_a": [
        "......NNNNNN......",
        ".....mNNn.mNn.....",
        ".....SSs...SSs....",
        "....SSs.....SSs...",
        "...DDDD.....DDDD..",
        "...dddd.....ddddd.",
    ],
    "passo_b": [
        "......NNNNNN......",
        "......mNnNNn......",
        "......SSs.SS......",
        ".....SSs...SSs....",
        "....DDDD...DDDD...",
        "....dddd...ddddd..",
    ],
}

# ciclo de andar: parado, passo, parado, passo (o outro pé)
CICLO = ["parado", "passo_a", "parado", "passo_b"]


def quadro(cabeca, tronco, pernas):
    """Monta um quadro 32×32 com sombra nos pés. Os pés ficam sempre na mesma
    altura; como o passo tem 1 linha de perna a menos, o corpo desce 1 px."""
    sprite = matriz_para_imagem(cabeca + tronco + pernas, PALETA, contorno=CONTORNO)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, 29, 16, 5)
    x = (32 - sprite.width) // 2
    y = 31 - sprite.height
    q.alpha_composite(sprite, (x, y))
    return q


def quadros_direcao(direcao):
    if direcao == "baixo":
        return [quadro(FRENTE_CABECA, FRENTE_TRONCO, PERNAS_FRENTE[p]) for p in CICLO]
    if direcao == "cima":
        return [quadro(COSTAS_CABECA, COSTAS_TRONCO, PERNAS_FRENTE[p]) for p in CICLO]
    lado = [quadro(LADO_CABECA, LADO_TRONCO, PERNAS_LADO[p]) for p in CICLO]
    if direcao == "direita":
        return lado
    return [ImageOps.mirror(q) for q in lado]


DIRECOES = ["baixo", "esquerda", "direita", "cima"]


def folha_completa():
    """Linhas: baixo, esquerda, direita, cima. Colunas: parado + 4 quadros de andar."""
    folha = Image.new("RGBA", (32 * 5, 32 * 4), TRANSP)
    for lin, d in enumerate(DIRECOES):
        qs = quadros_direcao(d)
        folha.alpha_composite(qs[0], (0, lin * 32))
        for col, q in enumerate(qs):
            folha.alpha_composite(q, ((col + 1) * 32, lin * 32))
    return folha


# ------------------------ disparo (arquivo separado) ------------------------
# Acrescentado em 2026-11-19. NÃO entra em jogador_folha.png (o layout 160×128
# já está em uso no jogo): vai para jogador_disparo.png, 4 quadros 32×32 na
# ordem baixo, esquerda, direita, cima. O braço segura o bico do borrifador
# (V) ligado ao tanque por uma mangueira (g); de lado aparece o esguicho (w).
LADO_TRONCO_DISPARO = [
    "...BB.oOOOOo......",
    "..BvBBOOOOOOo.....",
    "..BvBBOOOOOOpSSVVw",
    "..BvgBRRRRRRgggVVw",
    "..BvBgOOOOOOo...w.",
    "..VBBVOOOOOOo.....",
]
FRENTE_TRONCO_DISPARO = [
    "....oOgOOOOgOo....",
    "...oOOgOOOOgOOo...",
    "..SpOOgOOOOgOOoS..",
    "..SpRRgRRRRgRRSS..",
    "..SpOOOOOOOOSSVv..",
    "..lsOOOOOOOOggVv..",
]
COSTAS_CABECA_DISPARO = [l[:14] + s + l[16:] for l, s in zip(COSTAS_CABECA, [
    "..", "..", "..", "..", "..", "..", "..", "..", "..", "..", ".V", "vV", "vV"])]
COSTAS_TRONCO_DISPARO = [
    "....oOOBBBBOOoSS..",
    "...oOBvBBBBBVOoS..",
    "..SpOBvBBBBBVOo...",
    "..SpRBvBBBBBVRr...",
    "..SpOBvBBBBBVOo...",
    "..lsOOVVVVVVOO....",
]


def quadros_disparo():
    lado = quadro(LADO_CABECA, LADO_TRONCO_DISPARO, PERNAS_LADO["parado"])
    return [
        quadro(FRENTE_CABECA, FRENTE_TRONCO_DISPARO, PERNAS_FRENTE["parado"]),
        ImageOps.mirror(lado),
        lado,
        quadro(COSTAS_CABECA_DISPARO, COSTAS_TRONCO_DISPARO, PERNAS_FRENTE["parado"]),
    ]
