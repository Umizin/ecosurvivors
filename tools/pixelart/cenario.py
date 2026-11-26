"""Cenário da orla: tiles 32×32 (areia, mar animado, beira-mar animada,
calçadão de pedra portuguesa, meio-fio) e objetos (coqueiro, guarda-sol,
quiosque, toalha).

Regra de cor do ESCOPO §6: o cenário é PASTEL e pouco saturado, para que as
6 cores de lixeira sejam as mais fortes da tela. Por isso nada aqui usa o
vermelho/azul/verde/amarelo puros das lixeiras.

Tiles são gerados por fórmula (ruído com semente fixa + senos com período de
32 px), então emendam sem costura e o resultado é sempre o mesmo.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
import math
import random
from PIL import Image, ImageDraw
from base import hexcor, escurecer, TRANSP

C = {k: hexcor(v) for k, v in {
    "areia": "#f3dfb4", "areia_esc": "#e7cc9a", "areia_clara": "#faeed4",
    "grao": "#d8bb88", "concha": "#f2c4b9", "concha_esc": "#d99c92", "pedrinha": "#c4b3a2",
    "molhada": "#dcc69c", "molhada_esc": "#cdb488", "molhada_clara": "#e8d6b0",
    "mar": "#86cfd6", "mar_fundo": "#6fbfcb", "mar_claro": "#a8e1e0", "espuma": "#eefbf8",
    "pedra_clara": "#efe7da", "pedra_clara2": "#e4dbcc", "pedra_esc": "#8b8497",
    "pedra_esc2": "#7a7387", "junta": "#cfc6b6",
    "meio_fio": "#dedad3", "meio_fio_luz": "#f4f2ee", "meio_fio_sombra": "#b4afa7",
}.items()}

T = 32


def _tile_areia(semente, conchas=0, molhada=False):
    rnd = random.Random(semente)
    base, esc, clara = ("molhada", "molhada_esc", "molhada_clara") if molhada else ("areia", "areia_esc", "areia_clara")
    img = Image.new("RGBA", (T, T), C[base])
    px = img.load()
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.07:
                px[x, y] = C[esc]
            elif r < 0.12:
                px[x, y] = C[clara]
    # grãos maiores em pares (diagonal de luz: claro em cima-esquerda, escuro embaixo)
    for _ in range(6):
        x, y = rnd.randrange(T), rnd.randrange(T)
        px[x, y] = C["grao"]
        px[(x - 1) % T, (y - 1) % T] = C[clara]
    for _ in range(conchas):
        x, y = rnd.randrange(2, T - 4), rnd.randrange(2, T - 3)
        for dx, dy, cor in ((0, 0, "concha"), (1, 0, "concha"), (2, 0, "concha"),
                            (0, 1, "concha_esc"), (1, 1, "concha"), (2, 1, "concha_esc"),
                            (1, -1, "concha")):
            px[x + dx, y + dy] = C[cor]
        px[x + 4, y + 2] = C["pedrinha"]
    return img


def _tile_mar(quadro):
    """Mar animado em 4 quadros: cristas curtas que deslizam 8 px por quadro
    (32/4 = 8, então o ciclo fecha sem pulo)."""
    img = Image.new("RGBA", (T, T), C["mar"])
    px = img.load()
    for y in range(T):
        for x in range(T):
            v = math.sin(2 * math.pi * (x / T + y / 16)) + math.sin(2 * math.pi * (y / 8 - x / 32))
            if v < -1.3:
                px[x, y] = C["mar_fundo"]
    desloc = quadro * 8
    for (cx, cy, L) in ((3, 4, 6), (19, 10, 5), (9, 18, 7), (25, 25, 5), (14, 29, 4)):
        for i in range(L):
            xx = (cx + i + desloc) % T
            px[xx, cy] = C["mar_claro"]
            if 1 <= i < L - 1:
                px[xx, (cy - 1) % T] = C["espuma"] if i == L // 2 else C["mar_claro"]
            px[xx, (cy + 1) % T] = C["mar_fundo"] if i % 2 == 0 else px[xx, (cy + 1) % T]
    return img


def _tile_beira(quadro):
    """Beira-mar: mar em cima, espuma ondulada, areia molhada embaixo.
    A espuma sobe e desce 2 px ao longo dos 4 quadros (a maré "respira")."""
    img = _tile_areia(77, molhada=True)
    mar = _tile_mar(quadro)
    px, pm = img.load(), mar.load()
    sobe = [0, -1, -2, -1][quadro]
    for x in range(T):
        borda = 14 + sobe + round(2 * math.sin(2 * math.pi * x / T) + math.sin(2 * math.pi * 2 * x / T + 1))
        for y in range(T):
            if y < borda - 2:
                px[x, y] = pm[x, y]
            elif y < borda:
                px[x, y] = C["espuma"]
            elif y == borda:
                px[x, y] = C["mar_claro"] if x % 3 else C["espuma"]
            elif y == borda + 1 and x % 4 == quadro:
                px[x, y] = C["espuma"]
    return img


def _tile_calcadao(fase=0):
    """Calçadão de pedra portuguesa em ondas (padrão clássico da orla).
    Ondas com período 32 na horizontal e 16 na vertical: o tile emenda."""
    img = Image.new("RGBA", (T, T), C["pedra_clara"])
    px = img.load()
    rnd = random.Random(5 + fase)
    for y in range(T):
        for x in range(T):
            onda = (y + fase * 8 + 4 * math.sin(2 * math.pi * x / T)) / 8
            escura = int(math.floor(onda)) % 2 == 0
            # pedrinhas: rejunte a cada 3 px, deslocado por linha, dá a textura de mosaico
            junta = (x + (y // 3) * 2) % 3 == 0 and y % 3 == 0
            if escura:
                cor = C["pedra_esc2"] if rnd.random() < 0.25 else C["pedra_esc"]
            else:
                cor = C["pedra_clara2"] if rnd.random() < 0.25 else C["pedra_clara"]
            if junta:
                cor = escurecer(cor, 0.85)
            px[x, y] = cor
    return img


def _tile_meio_fio():
    """Meio-fio entre a areia (em cima) e o calçadão (embaixo): a orla do jogo
    tem o mar no alto da tela e o calçadão na base."""
    img = _tile_areia(91)
    d = ImageDraw.Draw(img)
    # sombra suave na areia, logo acima da guia
    for x in range(T):
        img.putpixel((x, 19), escurecer(img.getpixel((x, 19)), 0.88))
    d.rectangle([0, 20, T - 1, 29], fill=C["meio_fio"])
    d.line([0, 20, T - 1, 20], fill=C["meio_fio_luz"])
    d.rectangle([0, 30, T - 1, 31], fill=C["meio_fio_sombra"])
    for x in range(0, T, 16):
        d.line([x, 21, x, 29], fill=C["meio_fio_sombra"])
    return img


# Ordem dos tiles no atlas (8 colunas). O programador usa esta ordem no TileSet.
ATLAS = [
    ("areia_1", lambda: _tile_areia(1)),
    ("areia_2", lambda: _tile_areia(2)),
    ("areia_concha", lambda: _tile_areia(3, conchas=1)),
    ("areia_molhada", lambda: _tile_areia(4, molhada=True)),
    ("calcadao_1", lambda: _tile_calcadao(0)),
    ("calcadao_2", lambda: _tile_calcadao(1)),
    ("meio_fio", _tile_meio_fio),
    ("mar_0", lambda: _tile_mar(0)),
    ("mar_1", lambda: _tile_mar(1)),
    ("mar_2", lambda: _tile_mar(2)),
    ("mar_3", lambda: _tile_mar(3)),
    ("beira_0", lambda: _tile_beira(0)),
    ("beira_1", lambda: _tile_beira(1)),
    ("beira_2", lambda: _tile_beira(2)),
    ("beira_3", lambda: _tile_beira(3)),
]


def atlas():
    cols = 8
    linhas = (len(ATLAS) + cols - 1) // cols
    img = Image.new("RGBA", (cols * T, linhas * T), TRANSP)
    for i, (_, f) in enumerate(ATLAS):
        img.alpha_composite(f(), ((i % cols) * T, (i // cols) * T))
    return img


def tile(nome):
    return dict(ATLAS)[nome]()


# ============================== objetos ==============================

def contornar(img, fator=0.42):
    """Contorno de 1 px no tom escuro do pixel vizinho (mesma regra dos sprites)."""
    w, h = img.size
    src = img.load()
    out = img.copy()
    po = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 0:
                continue
            for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and src[xx, yy][3] > 200:
                    po[x, y] = escurecer(src[xx, yy][:3] + (255,), fator)
                    break
    return out


def coqueiro():
    W, H = 72, 104
    img = Image.new("RGBA", (W, H), TRANSP)
    px = img.load()
    tronco = [hexcor(c) for c in ("#86613f", "#a8825a", "#c29c70", "#dcbf94")]
    # tronco curvo: centro x cresce com o quadrado da altura (inclinação de coqueiro de praia)
    topo, base = 34, H - 4
    for y in range(topo, base):
        t = (base - y) / (base - topo)
        cx = 30 + 12 * t * t
        larg = 4.5 - 1.5 * t
        anel = (y // 4) % 2 == 0
        for x in range(int(cx - larg), int(cx + larg) + 1):
            u = (x - (cx - larg)) / (2 * larg)
            i = 3 if u < 0.25 else 2 if u < 0.6 else 1 if u < 0.85 else 0
            if anel and i > 0:
                i -= 1
            px[x, y] = tronco[i]
        if (y // 4) % 2 == 0 and y % 4 == 0:
            px[int(cx + larg) + 1, y] = tronco[0]
    copa = (42, 32)
    folha = [hexcor(c) for c in ("#4f7f4a", "#6f9f62", "#8fbe7a", "#b4d99a")]
    d = ImageDraw.Draw(img)
    # cada folha: nervura curva (bezier quadrática) + folíolos pendendo para baixo
    # (fim x, fim y, controle x, controle y): todas sobem um pouco e caem na ponta
    # Revisado 2026-11-19 (copa mais cheia): 12 folhas em duas camadas. As de trás
    # são mais escuras (profundidade); folíolos mais longos e em dois tons.
    folha_tras = [hexcor(c) for c in ("#3f6a40", "#557f50", "#6c9a62", "#8fb57e")]
    # (o lado direito é mais curto porque a copa fica a 42 px de um quadro de 72:
    # o tamanho do PNG não muda, para não quebrar o posicionamento no jogo)
    atras = [(-30, -2, -14, -18), (24, -6, 12, -20), (-14, -16, -6, -20), (12, -16, 6, -22),
             (-36, 16, -18, -6), (24, 18, 14, -6)]
    frente = [(-34, 8, -16, -14), (-26, 24, -16, 2), (26, 8, 14, -16), (22, 24, 14, 2),
              (-22, -6, -10, -18), (22, -8, 10, -20), (2, 26, 0, 6), (-6, -12, -4, -16),
              (-12, 22, -8, 4), (12, 24, 8, 4)]
    camadas = [(atras, folha_tras), (sorted(frente, key=lambda f: f[1]), folha)]
    for lista, tons in camadas:
        for ex, ey, mx, my in lista:
            pts = []
            for k in range(23):
                s = k / 22
                x = (1 - s) ** 2 * copa[0] + 2 * (1 - s) * s * (copa[0] + mx) + s * s * (copa[0] + ex)
                y = (1 - s) ** 2 * copa[1] + 2 * (1 - s) * s * (copa[1] + my) + s * s * (copa[1] + ey)
                pts.append((x, y, s))
            for x, y, s in pts[1:]:
                comp = 9 * (1 - s) + 3
                for lado in (-1, 1):
                    fx = x + lado * comp * 0.6
                    fy = y + comp * 0.85
                    d.line([x, y, fx, fy], fill=tons[1] if lado > 0 else tons[2])
                    # segundo folíolo, mais curto e claro: enche o vão entre os primeiros
                    d.line([x, y, x + lado * comp * 0.35, y + comp * 0.5], fill=tons[2] if lado > 0 else tons[3])
            for (x0, y0, _), (x1, y1, _) in zip(pts, pts[1:]):
                d.line([x0, y0, x1, y1], fill=tons[3], width=2)
    # cocos (verdes, foscos: o coco-lixo do jogo é mais saturado e tem corte no topo)
    for cx, cy in ((38, 37), (45, 38), (41, 41)):
        d.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=hexcor("#4f5a24"))
        d.ellipse([cx - 2, cy - 2, cx + 2, cy + 2], fill=hexcor("#7a8a3a"))
        px[cx - 1, cy - 1] = hexcor("#a8b866")
    return contornar(img)


def guarda_sol():
    W, H = 56, 64
    img = Image.new("RGBA", (W, H), TRANSP)
    px = img.load()
    d = ImageDraw.Draw(img)
    d.rectangle([27, 14, 28, 60], fill=hexcor("#e9e4dc"))
    d.line([29, 22, 29, 60], fill=hexcor("#b9b2a6"))
    cx, cy, rx, ry = 28, 16, 25, 13
    coral = [hexcor(c) for c in ("#d98a85", "#f2a8a1", "#f8c6bf")]
    creme = [hexcor(c) for c in ("#e2d5bf", "#faf1e2", "#ffffff")]
    for y in range(cy - ry, cy + ry + 4):
        for x in range(cx - rx, cx + rx + 1):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            # borda de baixo recortada em "gomos" (vieiras), como lona de guarda-sol
            gomo = 2.5 * abs(math.sin(math.pi * 4 * (math.atan2(dy, dx) / math.pi)))
            if dx * dx + dy * dy > 1 and not (dy > 0 and dx * dx + (dy * ry / (ry + gomo)) ** 2 <= 1):
                continue
            ang = math.atan2(dy, dx * 1.0)
            seg = int((ang + math.pi) / (2 * math.pi) * 10) % 2
            rampa = coral if seg else creme
            luz = -dx * 0.6 - dy * 0.8
            i = 2 if luz > 0.55 else 1 if luz > -0.45 else 0
            px[x, y] = rampa[i]
    d.ellipse([26, 1, 30, 4], fill=hexcor("#f2a8a1"))
    return contornar(img)


def _letra(d, x, y, letra, cor):
    """Fonte 3×5 mínima, só para a placa do quiosque."""
    formas = {"C": ["###", "#..", "#..", "#..", "###"], "O": ["###", "#.#", "#.#", "#.#", "###"]}
    for j, linha in enumerate(formas[letra]):
        for i, c in enumerate(linha):
            if c == "#":
                d.point((x + i, y + j), fill=cor)


def quiosque():
    W, H = 104, 92
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)
    mad = [hexcor(c) for c in ("#7a5a42", "#a47a58", "#c79c74", "#e0bd94")]
    # interior sombreado e postes
    d.rectangle([14, 34, 89, 66], fill=hexcor("#6b5444"))
    d.rectangle([20, 40, 83, 44], fill=hexcor("#8a6c56"))  # prateleira
    for gx in range(24, 80, 9):
        d.rectangle([gx, 36, gx + 3, 39], fill=hexcor("#9cc6c2"))  # garrafinhas na prateleira
    for x in (12, 88):
        d.rectangle([x, 30, x + 4, 86], fill=mad[2])
        d.line([x, 30, x, 86], fill=mad[3])
        d.line([x + 4, 30, x + 4, 86], fill=mad[1])
    # balcão de tábuas
    d.rectangle([10, 62, 93, 86], fill=mad[2])
    for x in range(10, 94, 7):
        d.line([x, 63, x, 86], fill=mad[1])
        d.line([x + 1, 63, x + 1, 86], fill=mad[3])
    d.rectangle([8, 58, 95, 62], fill=mad[3])
    d.line([8, 62, 95, 62], fill=mad[1])
    # cocos no balcão
    for cx in (26, 34, 72):
        d.ellipse([cx - 4, 51, cx + 4, 58], fill=hexcor("#88a85a"))
        d.point((cx - 2, 53), fill=hexcor("#b6cf86"))
    # telhado de sapê: trapézio com fios de palha
    palha = [hexcor(c) for c in ("#b48a4a", "#d4ac64", "#e7c784", "#f4dfa8")]
    rnd = random.Random(9)
    for y in range(2, 36):
        t = (y - 2) / 33
        x0, x1 = int(30 - 28 * t), int(73 + 28 * t)
        for x in range(x0, x1 + 1):
            fio = (x * 3 + rnd.randrange(3)) % 5
            i = 3 if fio == 0 else 2 if fio < 3 else 1
            if y > 31:
                i = max(0, i - 1)
            img.putpixel((x, y), palha[i])
    for x in range(2, 102, 3):  # franja irregular
        img.putpixel((x, 36 + (x % 2)), palha[0])
    # placa
    d.rectangle([36, 14, 67, 24], fill=hexcor("#8fd0c9"))
    d.rectangle([36, 14, 67, 14], fill=hexcor("#c2ece6"))
    for i, l in enumerate("COCO"):
        _letra(d, 42 + i * 6, 17, l, hexcor("#ffffff"))
    return contornar(img)


def toalha():
    W, H = 30, 46
    img = Image.new("RGBA", (W, H), TRANSP)
    px = img.load()
    listras = [hexcor(c) for c in ("#c9b6e4", "#fbf3e6", "#a9dcc8", "#fbf3e6")]
    for y in range(3, H - 3):
        for x in range(1, W - 1):
            cor = listras[(y // 5) % 4]
            if x == 1 or y == 3:
                cor = tuple(min(255, c + 12) for c in cor[:3]) + (255,)
            if x == W - 2:
                cor = escurecer(cor, 0.9)
            px[x, y] = cor
    for x in range(2, W - 2, 2):  # franjas
        px[x, 1], px[x, 2] = listras[2], listras[2]
        px[x, H - 3], px[x, H - 2] = listras[0], listras[0]
    return contornar(img)


OBJETOS = {"coqueiro": coqueiro, "guarda_sol": guarda_sol, "quiosque": quiosque, "toalha": toalha}
