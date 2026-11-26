"""Lixeiras, símbolos para daltônicos, efeitos de recompensa e peças de UI.

As 6 lixeiras são as cores MAIS saturadas do jogo (ESCOPO §6). Cada uma tem
um símbolo próprio (folha, garrafa, taça, lata, maçã, X), para quem não
distingue as cores: o símbolo sozinho já diz qual é a lixeira.

Efeitos (estrela, confete) são brancos de propósito: o Godot pinta com
`modulate` na cor da lixeira certa no momento do acerto.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
import math
from PIL import Image, ImageDraw
from base import hexcor, escurecer, matriz_para_imagem, sombra_elipse, R, TRANSP

# Cores de lixeira da coleta seletiva (padrão CONAMA 275/2001), versão saturada
CORES_LIXEIRA = {
    "azul": "#1f6fe5", "vermelho": "#e5262b", "verde": "#1fae48",
    "amarelo": "#ffc812", "marrom": "#8b4f22", "cinza": "#7d8590",
}
MATERIAL = {"azul": "papel", "vermelho": "plástico", "verde": "vidro",
            "amarelo": "metal", "marrom": "orgânico", "cinza": "rejeito"}


def _clarear(c, f):
    return tuple(int(v + (255 - v) * f) for v in c[:3]) + (255,)


def _registrar_rampas():
    for nome, h in CORES_LIXEIRA.items():
        b = hexcor(h)
        R["lix_" + nome] = [escurecer(b, 0.38), escurecer(b, 0.78), b, _clarear(b, 0.28), _clarear(b, 0.6)]


_registrar_rampas()

SIMBOLOS = {
    "azul": [  # folha de papel com canto dobrado
        "WWWWWWk...",
        "WWWWWWfk..",
        "WkkkkWffk.",
        "WWWWWWkkkk",
        "WkkkkkkkkW",
        "WWWWWWWWWW",
        "WkkkkkkkkW",
        "WWWWWWWWWW",
        "WkkkkkkkkW",
        "WWWWWWWWWW",
        "WkkkkkWWWW",
        "WWWWWWWWWW",
    ],
    "vermelho": [  # garrafa
        "..WWWW..",
        "..kkkk..",
        "..WWWW..",
        "..WWWW..",
        ".WWWWWW.",
        "WWWWWWWW",
        "WkkkkkkW",
        "WkkkkkkW",
        "WWWWWWWW",
        "WWWWWWWW",
        "WWWWWWWW",
        ".WWWWWW.",
    ],
    "verde": [  # taça
        "WWWWWWWWWW",
        "WfWWWWWWWW",
        "WfWWWWWWWW",
        ".WWWWWWWW.",
        "..WWWWWW..",
        "....WW....",
        "....WW....",
        "....WW....",
        "....WW....",
        "....WW....",
        "..WWWWWW..",
        ".WWWWWWWW.",
    ],
    "amarelo": [  # lata
        ".WWWWWW.",
        "WkkkkkkW",
        "WWWWWWWW",
        "WWWWWWWW",
        "WkkWWWWW",
        "WWWkkWWW",
        "WWWWWkkW",
        "WWWWWWWW",
        "WWWWWWWW",
        "WWWWWWWW",
        "WkkkkkkW",
        ".WWWWWW.",
    ],
    "marrom": [  # maçã
        "......kWW..",
        ".....kWW...",
        "..WWWkWWW..",
        ".WWWWWWWWW.",
        "WWfWWWWWWWW",
        "WfWWWWWWWWW",
        "WWWWWWWWWWW",
        "WWWWWWWWWWW",
        "WWWWWWWWWWW",
        ".WWWWWWWWW.",
        "..WWW.WWW..",
    ],
    "cinza": [  # X de rejeito (não reciclável)
        "WW......WW",
        "WWW....WWW",
        ".WWW..WWW.",
        "..WWWWWW..",
        "...WWWW...",
        "...WWWW...",
        "..WWWWWW..",
        ".WWW..WWW.",
        "WWW....WWW",
        "WW......WW",
    ],
}


def simbolo(cor):
    esc = R["lix_" + cor][0]
    pal = {"W": ("c", "#ffffff"), "k": ("t", "lix_" + cor, 1), "f": ("c", "#dfe6ee")}
    return matriz_para_imagem(SIMBOLOS[cor], pal, contorno=esc)


LIXEIRA = [
    ".......hhhhhhhh.......",
    ".......h......h.......",
    "..LLLLLLLLLLLLLLLLLL..",
    ".LLLLLLLLLLLLLLLLLLLL.",
    "LLLLLLLLLLLLLLLLLLLLLL",
    "llllllllllllllllllllll",
    ".CCCCCCCCCCCCCCCCCCCC.",
    ".CCCCCCCCCCCCCCCCCCCC.",
    ".CCCCCCCCCCCCCCCCCCCC.",
    ".CCCCCCCCCCCCCCCCCCCC.",
    ".CCCCCCCCCCCCCCCCCCCC.",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "..CCCCCCCCCCCCCCCCCC..",
    "...CCCCCCCCCCCCCCCC...",
    "...CCCCCCCCCCCCCCCC...",
    "...CCCCCCCCCCCCCCCC...",
    "...CCCCCCCCCCCCCCCC...",
    "...ssssssssssssssss...",
    "...ww............ww...",
]


def lixeira(cor):
    """Lixeira 32×32 na cor saturada, com o símbolo na frente."""
    r = "lix_" + cor
    pal = {"h": ("t", r, 1), "L": ("m", r, "cil"), "l": ("t", r, 1),
           "C": ("m", r, "cilb"), "s": ("t", r, 0), "w": ("c", "#2a2a33")}
    corpo = matriz_para_imagem(LIXEIRA, pal)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, 29, 24, 5)
    x0, y0 = (32 - corpo.width) // 2, 32 - corpo.height - 1
    q.alpha_composite(corpo, (x0, y0))
    s = simbolo(cor)
    q.alpha_composite(s, (16 - s.width // 2, y0 + 15 - s.height // 2))
    return q


def simbolo_16(cor):
    """Símbolo sozinho em 16×16, num disco da cor da lixeira (HUD, legenda)."""
    q = Image.new("RGBA", (16, 16), TRANSP)
    d = ImageDraw.Draw(q)
    r = R["lix_" + cor]
    d.ellipse([0, 0, 15, 15], fill=r[0])
    d.ellipse([1, 1, 14, 14], fill=r[2])
    d.arc([2, 2, 13, 13], 180, 270, fill=r[3])
    s = simbolo(cor)
    if s.width > 14 or s.height > 14:
        s = s.crop((1, 1, s.width - 1, s.height - 1))  # tira o contorno: o disco já contorna
    q.alpha_composite(s, (8 - s.width // 2, 8 - s.height // 2))
    return q


# ================================ efeitos ================================

def estrela_anim():
    """Brilho de 4 pontas que pisca (4 quadros 16×16). Branco: o Godot tinge."""
    tamanhos = [3, 6, 7, 4]
    quadros = []
    for n in tamanhos:
        q = Image.new("RGBA", (16, 16), TRANSP)
        px = q.load()
        for i in range(-n, n + 1):
            a = 255 if abs(i) < n - 1 else 150
            px[8 + i, 8] = (255, 255, 255, a)
            px[8, 8 + i] = (255, 255, 255, a)
        for dx, dy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            if n > 4:
                px[8 + dx, 8 + dy] = (255, 255, 255, 200)
        px[8, 8] = (255, 255, 255, 255)
        quadros.append(q)
    return quadros


def confete_anim():
    """Papelzinho girando (4 quadros 8×8): largo, fino, largo virado, fino."""
    formas = [["######", "######", "######"], ["##", "##", "##"],
              ["#####.", "######", ".#####"], ["####"]]
    quadros = []
    for f in formas:
        q = Image.new("RGBA", (8, 8), TRANSP)
        h = len(f)
        for j, linha in enumerate(f):
            for i, c in enumerate(linha):
                if c == "#":
                    luz = 255 if j == 0 else 225 if j < h - 1 else 195
                    q.putpixel((1 + i + (6 - len(linha)) // 2, 4 - h // 2 + j), (luz, luz, luz, 255))
        quadros.append(q)
    return quadros


def splash_gosma_anim():
    """Respingo de gosma cinza no erro (4 quadros 32×32): estoura, espalha, escorre, some.
    Cinza neutro de propósito: não pode parecer nenhuma cor de lixeira."""
    cores = [hexcor(c) for c in ("#55585f", "#8c9098", "#b5b9c0", "#e2e5ea")]
    quadros = []
    for k, (raio, gotas, alfa) in enumerate(((5, 4, 255), (9, 7, 255), (10, 7, 220), (10, 7, 120))):
        q = Image.new("RGBA", (32, 32), TRANSP)
        d = ImageDraw.Draw(q)
        cx, cy = 16, 15 + (k >= 2) * 1
        d.ellipse([cx - raio, cy - raio * 0.8, cx + raio, cy + raio * 0.8], fill=cores[1][:3] + (alfa,))
        for g in range(gotas):
            ang = g * 2 * math.pi / gotas + 0.4
            dist = raio + 2 + (g % 2) * 2
            gx, gy = cx + math.cos(ang) * dist, cy + math.sin(ang) * dist * 0.8
            rr = 2 if g % 2 else 1.5
            d.ellipse([gx - rr, gy - rr, gx + rr, gy + rr], fill=cores[1][:3] + (alfa,))
        if k >= 2:  # escorrendo
            for gx in (cx - 4, cx + 3):
                d.line([gx, cy + 4, gx, cy + 7 + k], fill=cores[1][:3] + (alfa,), width=2)
        d.ellipse([cx - raio * 0.5, cy - raio * 0.5, cx - raio * 0.1, cy - raio * 0.2], fill=cores[3][:3] + (alfa,))
        quadros.append(_contornar_alfa(q, cores[0]))
    return quadros


def _contornar_alfa(img, cor):
    w, h = img.size
    src = img.load()
    out = img.copy()
    po = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3]:
                continue
            for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and src[xx, yy][3]:
                    po[x, y] = cor[:3] + (src[xx, yy][3],)
                    break
    return out


GEMA = [
    "...kk...",
    "..kLHk..",
    ".kLLHBk.",
    "kLLHBBBk",
    "kLHBBBDk",
    ".kBBBDk.",
    "..kBDk..",
    "...kk...",
]


def gema_xp_anim():
    """Gema de XP (violeta: não é cor de lixeira) com reflexo que percorre (4 quadros 12×12)."""
    pal = {"k": ("c", "#3d1a6e"), "L": ("c", "#d9a8ff"), "H": ("c", "#ffffff"),
           "B": ("c", "#a95cf0"), "D": ("c", "#6f2fb8")}
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (12, 12), TRANSP)
        g = matriz_para_imagem(GEMA, pal)
        q.alpha_composite(g, (1, 1))
        if k == 1:
            q.putpixel((3, 3), (255, 255, 255, 255))
            q.putpixel((2, 2), (255, 255, 255, 180))
        if k == 2:
            q.putpixel((9, 2), (255, 255, 255, 255))
            q.putpixel((10, 1), (255, 255, 255, 150))
        quadros.append(q)
    return quadros


# ================================== UI ===================================

def painel():
    """Painel 24×24 para NinePatchRect (margens de 8 px)."""
    q = Image.new("RGBA", (24, 24), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 23, 23], 5, fill=hexcor("#3b2f4a"))
    d.rounded_rectangle([1, 1, 22, 21], 4, fill=hexcor("#fdf6e8"))
    d.rounded_rectangle([1, 19, 22, 22], 2, fill=hexcor("#d9c9b0"))
    d.rounded_rectangle([1, 1, 22, 20], 4, fill=hexcor("#fdf6e8"))
    d.line([4, 2, 19, 2], fill=hexcor("#ffffff"))
    return q


def botao(estado):
    """Botão 32×16 para NinePatch (margens 6). Turquesa: não compete com lixeira."""
    base = {"normal": "#3fb5ad", "hover": "#5fcfc6", "pressionado": "#2f948e"}[estado]
    q = Image.new("RGBA", (32, 16), TRANSP)
    d = ImageDraw.Draw(q)
    desce = 2 if estado == "pressionado" else 0
    d.rounded_rectangle([0, desce, 31, 15], 4, fill=hexcor("#1d4f4c"))
    if not desce:
        d.rounded_rectangle([1, 1, 30, 14], 3, fill=escurecer(hexcor(base), 0.75))
    d.rounded_rectangle([1, 1 + desce, 30, 12 if not desce else 14], 3, fill=hexcor(base))
    d.line([4, 2 + desce, 27, 2 + desce], fill=_clarear(hexcor(base), 0.45))
    return q


def barra_xp():
    """Moldura e preenchimento da barra de XP (12×10, NinePatch horizontal de 4 px)."""
    fundo = Image.new("RGBA", (12, 10), TRANSP)
    d = ImageDraw.Draw(fundo)
    d.rounded_rectangle([0, 0, 11, 9], 3, fill=hexcor("#3b2f4a"))
    d.rounded_rectangle([1, 1, 10, 8], 2, fill=hexcor("#5a4a6e"))
    cheia = Image.new("RGBA", (12, 10), TRANSP)
    d = ImageDraw.Draw(cheia)
    d.rounded_rectangle([1, 1, 10, 8], 2, fill=hexcor("#a95cf0"))
    d.line([3, 2, 8, 2], fill=hexcor("#e2c2ff"))
    d.line([2, 7, 9, 7], fill=hexcor("#7a35c4"))
    return fundo, cheia


RARIDADE = {  # raridade é SÓ visual (ESCOPO §6): nada de compra ou loot box
    "comum": ("#c9ccd4", "#eef0f4", "#7b7f8a"),
    "rara": ("#4fd3c9", "#c2f5f0", "#227d77"),
    "epica": ("#b46af5", "#ead2ff", "#5e249e"),
}


def carta(raridade):
    """Moldura de carta de upgrade 48×64 (o texto e o ícone entram pelo Godot)."""
    borda, luz, esc = (hexcor(c) for c in RARIDADE[raridade])
    q = Image.new("RGBA", (48, 64), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 47, 63], 6, fill=esc)
    d.rounded_rectangle([1, 1, 46, 61], 5, fill=borda)
    d.rounded_rectangle([4, 4, 43, 58], 3, fill=hexcor("#fdf6e8"))
    d.rounded_rectangle([7, 7, 40, 30], 2, fill=luz)
    d.line([3, 2, 40, 2], fill=luz)
    if raridade != "comum":  # brilhos nos cantos
        for cx, cy in ((5, 5), (42, 5), (5, 57), (42, 57)):
            d.point((cx, cy), fill=(255, 255, 255, 255))
    if raridade == "epica":
        for cx in (12, 24, 36):
            d.polygon([(cx, 59), (cx + 2, 61), (cx, 63), (cx - 2, 61)], fill=hexcor("#f3d36b"))
    return q


MEDALHA = {"bronze": ("#c9824a", "#e8b080", "#7a4520"),
           "prata": ("#b8c2cc", "#eef3f7", "#66707c"),
           "ouro": ("#e9b830", "#fff0a0", "#8a6510")}


def medalha(tipo):
    base, luz, esc = (hexcor(c) for c in MEDALHA[tipo])
    q = Image.new("RGBA", (24, 28), TRANSP)
    d = ImageDraw.Draw(q)
    d.polygon([(6, 0), (11, 0), (13, 10), (8, 10)], fill=hexcor("#3fb5ad"))   # fita
    d.polygon([(13, 0), (18, 0), (16, 10), (11, 10)], fill=hexcor("#2f948e"))
    d.ellipse([2, 8, 21, 27], fill=esc)
    d.ellipse([3, 9, 20, 25], fill=base)
    d.ellipse([6, 12, 17, 22], fill=esc)
    d.ellipse([7, 13, 17, 22], fill=base)
    d.arc([4, 10, 19, 24], 160, 250, fill=luz)
    d.point((9, 15), fill=(255, 255, 255, 255))
    return q
