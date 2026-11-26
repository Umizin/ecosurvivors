"""Funções comuns do gerador de pixel art do Lixo Survivors.

Por que um script e não um editor de imagem: o grupo consegue ler, explicar e
regerar toda a arte com `python tools/pixelart/gerar_tudo.py`. Cada sprite é uma
matriz de caracteres (um caractere = um pixel) mais uma paleta.

Densidade escolhida: 32 px por tile (ESCOPO §6: "reconhecível em 32×32").
Com 16 px não dá para diferenciar garrafa PET de long neck ou de frasco de
perfume, e reconhecer o material é justamente o que o jogo treina.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
from PIL import Image, ImageDraw

TILE = 32
TRANSP = (0, 0, 0, 0)


def hexcor(h, a=255):
    """'#rrggbb' -> (r, g, b, a)."""
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def escurecer(c, f=0.45):
    """Escurece mantendo o matiz. Usado no contorno: tom escuro da própria cor,
    nunca preto puro (preto puro deixa a pixel art "dura")."""
    r, g, b, a = c
    # puxa um pouco para o roxo-azulado: sombra "fria" fica mais bonita que cinza
    return (int(r * f + 10 * (1 - f)), int(g * f + 6 * (1 - f)), int(b * f + 22 * (1 - f)), a)


def rampa(*hexes):
    """Rampa de material: [contorno, sombra, base, luz, brilho]."""
    return [hexcor(h) for h in hexes]


# ---------------------------------------------------------------------------
# Rampas de material (cores REAIS dos objetos, não a cor da lixeira)
# ---------------------------------------------------------------------------
R = {
    "pet": rampa("#2a4f72", "#82b4d6", "#b7dcef", "#e0f3fb", "#ffffff"),
    "tampa_azul": rampa("#14305a", "#2a5ea8", "#3f86d6", "#7cb6f0", "#c9e4ff"),
    "rotulo_agua": rampa("#1d4e74", "#4f9fd0", "#8fd0f0", "#c7ecfb", "#ffffff"),
    "branco": rampa("#4f5d6e", "#c3cedb", "#e4ebf2", "#f6f9fc", "#ffffff"),
    "copo": rampa("#4d6276", "#b3c5d5", "#d6e3ec", "#eef5f9", "#ffffff"),
    "isopor": rampa("#6b6556", "#d6cfbd", "#ece7da", "#f9f7f0", "#ffffff"),
    "aluminio": rampa("#353d4a", "#8792a1", "#b6c0cc", "#dce3eb", "#ffffff"),
    "roxo": rampa("#2b1545", "#5a2d88", "#7c44b6", "#a673dc", "#d8bdf6"),
    "papelao": rampa("#4a2e16", "#a26f3d", "#c68f55", "#deae78", "#f0cea0"),
    "fita": rampa("#5e4a2a", "#c2a970", "#ddc98f", "#efe2bb", "#fffaf0"),
    "jornal": rampa("#4a4850", "#c5c0b2", "#e3ded0", "#f3f0e6", "#ffffff"),
    "tinta": rampa("#22222a", "#46464f", "#686872", "#94949e", "#bdbdc6"),
    "ambar": rampa("#3a1904", "#87420f", "#bb661b", "#e4973a", "#ffe0a8"),
    "vidro": rampa("#2a5552", "#98c6c0", "#c6e6e0", "#e6f7f3", "#ffffff"),
    "perfume": rampa("#55163c", "#bb4479", "#e270a4", "#f4a6c8", "#ffe2f0"),
    "dourado": rampa("#4a3510", "#a37b1c", "#cfa43a", "#ebcd78", "#fff3c6"),
    "banana": rampa("#5a4210", "#c7981a", "#eac331", "#f6df78", "#fff8c8"),
    "banana_int": rampa("#6a5a30", "#d6cc98", "#ece5bd", "#f8f4dc", "#ffffff"),
    "sabugo": rampa("#5a4224", "#bf9c6c", "#d8bc8a", "#ecd9b2", "#faf2de"),
    "milho": rampa("#6a4a08", "#d39d1f", "#efc23e", "#f8de86", "#fff6cc"),
    "melancia": rampa("#12341a", "#2d6a33", "#468f45", "#72b863", "#a8dc8e"),
    "melancia_br": rampa("#4a6a3a", "#c3d9a3", "#dfecc6", "#f2f8e2", "#ffffff"),
    "melancia_polpa": rampa("#6a1a24", "#cf4b57", "#ec7680", "#f6a7ae", "#ffd6da"),
    "coco": rampa("#1c3a10", "#4c8628", "#6eab38", "#9bcf5a", "#d3eea3"),
    "coco_int": rampa("#6a5a3a", "#d6caa9", "#ede4cc", "#faf5e8", "#ffffff"),
    "filtro": rampa("#5a2a08", "#bd5e1e", "#e08838", "#f2ad66", "#ffd6a6"),
    "cinza": rampa("#33333a", "#76767e", "#9a9aa2", "#c2c2c8", "#e4e4ea"),
    "mancha": rampa("#5a3414", "#a8682e", "#c98a48", "#ddb07a", "#f0d4ac"),
    "espelho": rampa("#22394a", "#6c99b2", "#a5cfe3", "#d6eff9", "#ffffff"),
    "laranja": rampa("#5a1e06", "#cc5419", "#ee7a24", "#ffa64a", "#ffd9a0"),
    "magenta": rampa("#4a1238", "#a8306e", "#d4529a", "#ee86bf", "#ffc8e4"),
    "teal": rampa("#103e46", "#2a7f86", "#3fa4a8", "#79cfcb", "#c2f0ec"),
    "pele": rampa("#4a2416", "#8c5435", "#b5764a", "#d39566", "#f0c29a"),
    "azul_claro": rampa("#2a4a6a", "#7fa6cc", "#a8c8e6", "#d2e6f6", "#ffffff"),
    "marrom_esc": rampa("#2a1a10", "#4a2e1c", "#6b4a2e", "#8e6a48", "#b8946c"),
}


def tom(nome, i):
    """Cor de um tom da rampa: 0 contorno, 1 sombra, 2 base, 3 luz, 4 brilho."""
    return R[nome][i]


# ---------------------------------------------------------------------------
# Matriz -> imagem
# ---------------------------------------------------------------------------
# Especificação de cada caractere da paleta:
#   ("m", rampa, modo)   material com sombreamento automático:
#                        "cil" cilindro vertical (garrafa, lata), "cilb" cilindro com brilho,
#                        "plano" (luz nas bordas de cima/esquerda, sombra embaixo/direita),
#                        "esfera" (coco, bola de papel-alumínio), "base" (sem sombreamento)
#   ("t", rampa, i)      tom fixo i da rampa
#   ("c", "#rrggbb")     cor fixa
#   ("a", "#rrggbb", a)  cor fixa com transparência (vidro, plástico translúcido)

def _normalizar(linhas):
    larg = max(len(l) for l in linhas)
    return [l.ljust(larg, ".") for l in linhas]


def matriz_para_imagem(linhas, paleta, contorno=None, sem_contorno=()):
    """Converte a matriz em imagem RGBA (já com contorno de 1 px).

    contorno: cor fixa do contorno (personagem) ou None = tom escuro do vizinho.
    sem_contorno: caracteres que não geram contorno (ex.: brilho solto).
    """
    linhas = _normalizar(linhas)
    h, w = len(linhas), len(linhas[0])
    # margem de 1 px em volta para o contorno caber
    img = Image.new("RGBA", (w + 2, h + 2), TRANSP)
    px = img.load()
    opaco = lambda x, y: 0 <= y < h and 0 <= x < w and linhas[y][x] != "."

    # extensão horizontal de cada linha (para o sombreamento cilíndrico)
    vaos = []
    for y in range(h):
        xs = [x for x in range(w) if linhas[y][x] != "."]
        vaos.append((min(xs), max(xs)) if xs else (0, 0))

    # caixa de cada material (para o sombreamento esférico)
    caixas = {}
    for y in range(h):
        for x in range(w):
            c = linhas[y][x]
            if c == ".":
                continue
            x0, y0, x1, y1 = caixas.get(c, (x, y, x, y))
            caixas[c] = (min(x0, x), min(y0, y), max(x1, x), max(y1, y))

    for y in range(h):
        for x in range(w):
            c = linhas[y][x]
            if c == ".":
                continue
            if c not in paleta:
                raise KeyError(f"caractere '{c}' sem cor na paleta")
            px[x + 1, y + 1] = _cor_do_pixel(linhas, paleta, c, x, y, vaos, caixas)

    # contorno: pixel transparente encostado (4 vizinhos) num pixel opaco
    for y in range(-1, h + 1):
        for x in range(-1, w + 1):
            if opaco(x, y):
                continue
            viz = [(x, y + 1), (x + 1, y), (x, y - 1), (x - 1, y)]
            viz = [(vx, vy) for vx, vy in viz if opaco(vx, vy) and linhas[vy][vx] not in sem_contorno]
            if not viz:
                continue
            if contorno is not None:
                px[x + 1, y + 1] = contorno
                continue
            cands = [_cor_contorno(paleta[linhas[vy][vx]], px[vx + 1, vy + 1]) for vx, vy in viz]
            px[x + 1, y + 1] = min(cands, key=lambda k: k[0] * 3 + k[1] * 6 + k[2])
    return img


def _cor_contorno(spec, cor_pixel):
    if spec[0] in ("m", "t"):
        return R[spec[1]][0]
    return escurecer((cor_pixel[0], cor_pixel[1], cor_pixel[2], 255), 0.35)


def _cor_do_pixel(linhas, paleta, c, x, y, vaos, caixas):
    spec = paleta[c]
    tipo = spec[0]
    if tipo == "c":
        return hexcor(spec[1])
    if tipo == "a":
        return hexcor(spec[1], spec[2])
    if tipo == "t":
        return R[spec[1]][spec[2]]
    _, nome, modo = spec
    rp = R[nome]
    if modo == "base":
        return rp[2]
    if modo in ("cil", "cilb"):
        x0, x1 = vaos[y]
        t = (x - x0) / max(1, x1 - x0)
        # luz vem do canto superior esquerdo: faixa clara à esquerda, sombra à direita
        if t < 0.14:
            return rp[3]
        if t < 0.30:
            return rp[4] if modo == "cilb" else rp[3]
        if t < 0.70:
            return rp[2]
        return rp[1]
    if modo == "cilh":
        # cilindro deitado (sabugo, bituca): luz em cima, sombra embaixo
        col = [yy for yy in range(len(linhas)) if linhas[yy][x] != "."]
        y0, y1 = min(col), max(col)
        t = (y - y0) / max(1, y1 - y0)
        if t < 0.2:
            return rp[3]
        if t < 0.35:
            return rp[4]
        if t < 0.72:
            return rp[2]
        return rp[1]
    if modo == "esfera":
        x0, y0, x1, y1 = caixas[c]
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        rx, ry = max(1, (x1 - x0) / 2), max(1, (y1 - y0) / 2)
        dx, dy = (x - cx) / rx, (y - cy) / ry
        # distância até o ponto de luz (acima e à esquerda do centro)
        d = ((dx + 0.42) ** 2 + (dy + 0.42) ** 2) ** 0.5
        if d < 0.28:
            return rp[4]
        if d < 0.75:
            return rp[3]
        if d < 1.30:
            return rp[2]
        return rp[1]
    if modo == "plano":
        h, w = len(linhas), len(linhas[0])
        mesmo = lambda xx, yy: 0 <= yy < h and 0 <= xx < w and linhas[yy][xx] == c
        if not mesmo(x + 1, y) or not mesmo(x, y + 1):
            return rp[1]
        if not mesmo(x - 1, y) or not mesmo(x, y - 1):
            return rp[3]
        return rp[2]
    raise ValueError(modo)


# ---------------------------------------------------------------------------
# Sombra projetada e montagem no quadro de 32x32
# ---------------------------------------------------------------------------
COR_SOMBRA = (70, 48, 60, 78)  # sombra arroxeada translúcida, combina com areia pastel


def sombra_elipse(quadro, cx, cy, larg, alt, cor=COR_SOMBRA):
    """Sombra suave em elipse pixelada (sem antialias)."""
    camada = Image.new("RGBA", quadro.size, TRANSP)
    d = ImageDraw.Draw(camada)
    d.ellipse([cx - larg / 2, cy - alt / 2, cx + larg / 2 - 1, cy + alt / 2 - 1], fill=cor)
    return Image.alpha_composite(quadro, camada)


def montar_no_quadro(sprite, tam=TILE, sombra="elipse", subir=0, encolher_sombra=0):
    """Centraliza o sprite num quadro tam×tam, apoiado no chão, com sombra.

    subir: quantos px o objeto sobe (quadro 2 do quique). A sombra fica no chão
    e encolhe: é isso que vende a sensação de pulo.
    """
    quadro = Image.new("RGBA", (tam, tam), TRANSP)
    w, h = sprite.size
    x = (tam - w) // 2
    y = tam - h - 2  # 2 px de chão para a sombra aparecer
    if sombra == "elipse":
        larg = max(6, int(w * 0.9)) - encolher_sombra * 2
        quadro = sombra_elipse(quadro, tam / 2, tam - 3, larg, 5 - min(encolher_sombra, 1))
    elif sombra == "deslocada":
        # objeto deitado (papel): a própria silhueta, 1 px para baixo e para a direita
        mascara = sprite.split()[3].point(lambda a: COR_SOMBRA[3] if a > 0 else 0)
        sil = Image.new("RGBA", sprite.size, COR_SOMBRA[:3] + (0,))
        sil.putalpha(mascara)
        # a sombra fica no chão; o objeto sobe (subir) no quadro do quique
        quadro.alpha_composite(sil, (x + 1, y + 2))
    quadro.alpha_composite(sprite, (x, y - subir))
    return quadro


def folha_horizontal(quadros):
    w, h = quadros[0].size
    folha = Image.new("RGBA", (w * len(quadros), h), TRANSP)
    for i, q in enumerate(quadros):
        folha.alpha_composite(q, (i * w, 0))
    return folha


def ampliar(img, f):
    return img.resize((img.width * f, img.height * f), Image.NEAREST)
