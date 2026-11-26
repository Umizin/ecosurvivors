"""Cartas em 5 raridades (ESCOPO §5, Etapa 2, item 2e).

Conjunto coerente, todas 48×64 (mesmo tamanho das cartas antigas): a mesma
estrutura (borda escura, moldura colorida, papel creme, janela do ícone) e a
raridade sobe com a COR e com a quantidade de enfeites:
    comum    cinza            sem gema
    incomum  verde-jade       1 gema
    rara     azul-céu         2 gemas + brilhos nos cantos
    épica    roxa             3 gemas + cantoneiras
    lendária dourada          3 gemas grandes + raios na janela + estrela no topo
As cores de raridade são tons próprios (jade, azul-céu), diferentes do verde
e do azul das lixeiras. Raridade é só visual: nada de compra ou loot box.

Também: brilho_lendario_anim (aura atrás da carta lendária) e carta_verso
(para a animação de virar a carta).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
from PIL import Image, ImageDraw
from base import hexcor, TRANSP

PAPEL = hexcor("#fdf6e8")
BRANCO = (255, 255, 255, 255)

# (escuro, base, luz, janela, gema)
RARIDADES = {
    "comum":    ("#4a4d58", "#9aa0ac", "#c9ced6", "#e4e7ec", None),
    "incomum":  ("#1e5a44", "#3fae7e", "#86dcb0", "#d2f4e2", "#9af0c4"),
    "rara":     ("#1e3e7a", "#4a86d8", "#92c2f4", "#d6e8fc", "#a8d4ff"),
    "epica":    ("#3e1e6a", "#8a4ad0", "#c094f0", "#ead8fc", "#e0b8ff"),
    "lendaria": ("#7a5410", "#e0a82a", "#ffe08a", "#fff2c4", "#fff6d0"),
}
GEMAS = {"comum": 0, "incomum": 1, "rara": 2, "epica": 3, "lendaria": 3}


def _gema(d, q, cx, cy, cor_luz, cor_esc, grande=False):
    r = 3 if grande else 2
    d.polygon([(cx, cy - r - 1), (cx + r + 1, cy), (cx, cy + r + 1), (cx - r - 1, cy)], fill=cor_esc)
    d.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=cor_luz)
    q.putpixel((cx - 1, cy - 1), BRANCO)


def carta(raridade):
    esc, base, luz, janela, gema = (hexcor(c) if c else None for c in RARIDADES[raridade])
    q = Image.new("RGBA", (48, 64), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 47, 63], 6, fill=esc)
    d.rounded_rectangle([1, 1, 46, 61], 5, fill=base)
    d.line([4, 1, 43, 1], fill=luz)                          # luz no topo
    d.line([1, 4, 1, 57], fill=luz)                          # luz na lateral esquerda
    d.rounded_rectangle([4, 4, 43, 58], 3, fill=esc)
    d.rounded_rectangle([5, 5, 42, 57], 3, fill=PAPEL)
    d.rounded_rectangle([7, 7, 40, 30], 2, fill=janela)
    d.rounded_rectangle([7, 7, 40, 30], 2, outline=luz)
    d.line([8, 31, 39, 31], fill=hexcor("#e8dcc4"))          # sombra da janela no papel
    if raridade == "lendaria":
        # raios de sol na janela (atrás do ícone)
        raios = Image.new("RGBA", q.size, TRANSP)
        dr = ImageDraw.Draw(raios)
        cx, cy = 23.5, 18.5
        for i in range(0, 12, 2):
            a = i * math.pi / 6
            p1 = (cx + math.cos(a - 0.16) * 30, cy + math.sin(a - 0.16) * 30)
            p2 = (cx + math.cos(a + 0.16) * 30, cy + math.sin(a + 0.16) * 30)
            dr.polygon([(cx, cy), p1, p2], fill=hexcor("#ffe9a6"))
        mascara = Image.new("L", q.size, 0)
        ImageDraw.Draw(mascara).rounded_rectangle([8, 8, 39, 29], 2, fill=255)
        q.paste(raios, (0, 0), Image.composite(raios.split()[3], mascara, mascara))
        d.rounded_rectangle([2, 2, 45, 60], 4, outline=luz)  # friso duplo
    # brilhos nos cantos (rara para cima)
    if raridade in ("rara", "epica", "lendaria"):
        for bx, by in ((3, 3), (44, 3), (3, 59), (44, 59)):
            q.putpixel((bx, by), BRANCO)
    # cantoneiras (épica e lendária): triângulos claros nos cantos do papel
    if raridade in ("epica", "lendaria"):
        for (x, y, sx, sy) in ((5, 5, 1, 1), (42, 5, -1, 1), (5, 57, 1, -1), (42, 57, -1, -1)):
            d.polygon([(x, y), (x + 4 * sx, y), (x, y + 4 * sy)], fill=luz)
            q.putpixel((x, y), base)
    # gemas no rodapé, sobre a moldura
    n = GEMAS[raridade]
    if n:
        xs = {1: [24], 2: [19, 29], 3: [13, 24, 35]}[n]
        for gx in xs:
            _gema(d, q, gx, 60, gema, esc, grande=(raridade == "lendaria"))
    if raridade == "lendaria":  # estrela no topo da moldura
        cx, cy = 24, 2
        d.polygon([(cx, cy - 2), (cx + 1, cy), (cx + 3, cy), (cx + 1, cy + 1), (cx + 2, cy + 3),
                   (cx, cy + 2), (cx - 2, cy + 3), (cx - 1, cy + 1), (cx - 3, cy), (cx - 1, cy)],
                  fill=hexcor("#fff6d0"))
        q.putpixel((cx, cy), BRANCO)
    return q


def brilho_lendario_anim():
    """4 quadros 64×80: aura dourada para ficar ATRÁS da carta lendária
    (a carta 48×64 vai centralizada, em (8, 8)). Raios giram 15° por quadro e
    a borda pulsa."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (64, 80), TRANSP)
        camada = Image.new("RGBA", (64, 80), TRANSP)
        d = ImageDraw.Draw(camada)
        cx, cy = 32, 40
        for i in range(12):
            a = math.radians(i * 30 + k * 15)
            L = 46
            p1 = (cx + math.cos(a - 0.09) * L, cy + math.sin(a - 0.09) * L)
            p2 = (cx + math.cos(a + 0.09) * L, cy + math.sin(a + 0.09) * L)
            d.polygon([(cx, cy), p1, p2], fill=(255, 220, 90, 200 if i % 2 else 120))
        q.alpha_composite(camada)
        d = ImageDraw.Draw(q)
        m = [3, 2, 1, 2][k]   # halo em volta da carta, pulsando
        for j in range(m + 2):
            alfa = 255 - j * 50
            d.rounded_rectangle([8 - j - m, 8 - j - m, 55 + j + m, 71 + j + m], 7 + j,
                                outline=(255, 214, 90, max(60, alfa)) if j else (255, 246, 200, 255))
        # faíscas nos cantos, alternando
        for (sx, sy) in ((4, 4), (59, 6), (3, 74), (60, 75), (32, 1), (32, 78)):
            if (sx + sy + k) % 2:
                for ox, oy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = sx + ox, sy + oy
                    if 0 <= xx < 64 and 0 <= yy < 80:
                        q.putpixel((xx, yy), (255, 255, 255, 255 if (ox, oy) == (0, 0) else 200))
        # tira o miolo (a carta cobre; evita sujar as bordas arredondadas)
        ImageDraw.Draw(q).rounded_rectangle([9, 9, 54, 70], 6, fill=TRANSP)
        quadros.append(q)
    return quadros


def carta_verso():
    """48×64: verso da carta (animação de virar). Roxo-noite com padrão de
    losangos, moldura dourada e o símbolo das 3 setas da reciclagem no meio."""
    q = Image.new("RGBA", (48, 64), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 47, 63], 6, fill=hexcor("#1e1626"))
    d.rounded_rectangle([1, 1, 46, 61], 5, fill=hexcor("#cfa43a"))
    d.line([4, 1, 43, 1], fill=hexcor("#fff0a0"))
    d.rounded_rectangle([3, 3, 44, 59], 4, fill=hexcor("#3b2f4a"))
    px = q.load()
    for y in range(5, 58):
        for x in range(5, 43):
            if (x + y) % 8 == 0 or (x - y) % 8 == 0:
                px[x, y] = hexcor("#4e3e62")
    d.rounded_rectangle([5, 5, 42, 57], 3, outline=hexcor("#8a6510"))
    # medalhão central com as 3 setas
    d.ellipse([12, 20, 35, 43], fill=hexcor("#8a6510"))
    d.ellipse([13, 21, 34, 42], fill=hexcor("#e9b830"))
    d.ellipse([15, 23, 32, 40], fill=hexcor("#3b2f4a"))
    cx, cy = 23.5, 31.5
    for i in range(3):
        a = math.radians(-90 + i * 120)
        b = math.radians(-90 + (i + 1) * 120)
        p0 = (cx + math.cos(a) * 6, cy + math.sin(a) * 6)
        p1 = (cx + math.cos(b) * 6, cy + math.sin(b) * 6)
        d.line([p0, p1], fill=hexcor("#fff0a0"), width=2)
        # ponta de seta no fim de cada lado
        d.point((round(p1[0]), round(p1[1])), fill=BRANCO)
    for bx, by in ((8, 8), (39, 8), (8, 54), (39, 54)):
        d.point((bx, by), fill=hexcor("#fff0a0"))
    return q


RARIDADES_ORDEM = ["comum", "incomum", "rara", "epica", "lendaria"]
