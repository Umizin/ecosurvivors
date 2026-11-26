"""Objetos do mapa da Etapa 2: bueiro entupido (item 2f), círculo de carga,
ecoponto (baú, item 2g) e a tampinha (moeda da partida).

- Bueiro: grelha redonda de ferro transbordando gosma cinza-esverdeada
  (esgoto). Consertado: grelha limpa com brilho.
- Círculo de carga: anel BRANCO (o Godot tinge com modulate e escala com o
  progresso). Pulsa e os tracinhos de dentro giram.
- Ecoponto: contêiner de reciclagem com tampa teal e o símbolo das 3 setas.
  A tampa teal não é cor de lixeira (as 6 cores continuam exclusivas do HUD).
- Tampinha: tampinha de refrigerante laranja com serrilha, girando como moeda.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random
from PIL import Image, ImageDraw
from base import hexcor, TRANSP
from cenario import contornar

ESC = hexcor("#2a1c2e")
BRANCO = (255, 255, 255, 255)
GOSMA = [hexcor(c) for c in ("#2f3a2a", "#4e5a3a", "#6b7a4c", "#8e9e64", "#b6c487")]
FERRO = [hexcor(c) for c in ("#1e2024", "#33363e", "#4a4e58", "#686d78", "#8c929e")]


def _sombra(img, caixa, alfa=70):
    camada = Image.new("RGBA", img.size, TRANSP)
    ImageDraw.Draw(camada).ellipse(caixa, fill=(70, 48, 60, alfa))
    return Image.alpha_composite(camada, img)


def _grelha(d, cx, cy, r, limpa=False):
    """Tampa de bueiro redonda vista de cima (3/4 achatada): aro, fendas."""
    ry = r * 0.8
    d.ellipse([cx - r - 1, cy - ry - 1, cx + r + 1, cy + ry + 2], fill=FERRO[0])
    d.ellipse([cx - r, cy - ry, cx + r, cy + ry + 1], fill=FERRO[2])
    d.arc([cx - r, cy - ry, cx + r, cy + ry + 1], 170, 280, fill=FERRO[4])
    d.arc([cx - r, cy - ry, cx + r, cy + ry + 1], 0, 120, fill=FERRO[1])
    for k in range(-3, 4):  # fendas horizontais
        y = cy + k * 2.6
        meia = r * math.sqrt(max(0, 1 - (k * 2.6 / ry) ** 2)) - 3
        if meia > 2:
            d.line([cx - meia, y, cx + meia, y], fill=FERRO[0])
            d.line([cx - meia, y - 1, cx + meia, y - 1], fill=FERRO[3] if limpa else FERRO[2])


def bueiro_entupido_anim():
    """4 quadros 48×48: gosma sobe pelas fendas e se espalha; uma bolha cresce
    e estoura (q3); ondinha de fedor sobe."""
    quadros = []
    for q in range(4):
        img = Image.new("RGBA", (48, 48), TRANSP)
        d = ImageDraw.Draw(img)
        # poça de gosma em volta, borda ondulada que respira
        cresce = [0, 1, 2, 1][q]
        px = img.load()
        for y in range(48):
            for x in range(48):
                dx, dy = (x - 24) / (20 + cresce), (y - 28) / (13 + cresce * 0.5)
                ang = math.atan2(dy, dx)
                borda = 1 + 0.13 * math.sin(ang * 5 + q) + 0.08 * math.sin(ang * 9)
                dist = math.hypot(dx, dy)
                if dist < borda:
                    luz = -dx * 0.5 - dy * 0.7
                    i = 3 if luz > 0.45 else 2 if luz > -0.25 else 1
                    if dist > borda - 0.12:
                        i = 1
                    px[x, y] = GOSMA[i]
        _grelha(d, 24, 26, 12)
        # gosma saindo pelas fendas (escorre por cima da grelha)
        for k, x in enumerate((17, 22, 28, 31)):
            comp = 2 + (k + q) % 3
            d.line([x, 22 + k % 2, x, 22 + k % 2 + comp], fill=GOSMA[3], width=2)
            d.point((x, 22 + k % 2), fill=GOSMA[4])
        # bolha
        r = [2, 3, 4, 0][q]
        if r:
            d.ellipse([30 - r, 32 - r, 30 + r, 32 + r], fill=GOSMA[2], outline=GOSMA[0])
            d.point((29 - r // 2, 31 - r // 2), fill=GOSMA[4])
        else:
            for a in range(0, 360, 60):  # respingos do estouro
                d.point((30 + 5 * math.cos(math.radians(a)), 32 + 4 * math.sin(math.radians(a))), fill=GOSMA[3])
        # fedor: duas linhas onduladas subindo
        for k, x0 in enumerate((14, 34)):
            for y in range(2, 14):
                x = x0 + round(1.5 * math.sin((y + q * 3 + k * 2) * 0.7))
                if (y + q) % 6 < 4:
                    d.point((x, y), fill=hexcor("#9aa87a"))
        # um lixinho boiando na gosma (bituca)
        d.line([8, 34, 12, 34], fill=hexcor("#e08838"))
        d.line([13, 34, 15, 34], fill=hexcor("#f6f2ea"))
        quadros.append(contornar(img, 0.5))
    return quadros


def bueiro_consertado():
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    _grelha(d, 24, 26, 12, limpa=True)
    # brilho de "novo"
    for cx, cy, r in ((14, 18, 2), (34, 33, 1)):
        d.line([cx - r - 1, cy, cx + r + 1, cy], fill=BRANCO)
        d.line([cx, cy - r - 1, cx, cy + r + 1], fill=BRANCO)
    img = contornar(img, 0.5)
    return _sombra(img, [11, 30, 37, 39], 50)


def circulo_carga_anim():
    """4 quadros 96×96 BRANCOS: anel grosso que pulsa (raio 44 -> 46 -> 44 -> 42),
    preenchimento translúcido e 12 tracinhos internos girando 7,5° por quadro."""
    quadros = []
    for q in range(4):
        img = Image.new("RGBA", (96, 96), TRANSP)
        d = ImageDraw.Draw(img)
        r = [44, 45, 46, 45][q]
        d.ellipse([48 - r, 48 - r, 48 + r - 1, 48 + r - 1], fill=(255, 255, 255, 40))
        d.ellipse([48 - r, 48 - r, 48 + r - 1, 48 + r - 1], outline=(255, 255, 255, 255), width=3)
        d.ellipse([48 - r + 3, 48 - r + 3, 48 + r - 4, 48 + r - 4], outline=(225, 230, 240, 160), width=1)
        for k in range(12):
            a = math.radians(k * 30 + q * 7.5)
            r0, r1 = r - 10, r - 6
            d.line([48 + math.cos(a) * r0, 48 + math.sin(a) * r0, 48 + math.cos(a) * r1, 48 + math.sin(a) * r1],
                   fill=(255, 255, 255, 220), width=2)
        quadros.append(img)
    return quadros


# ================================ ECOPONTO ================================
TEAL = [hexcor(c) for c in ("#103e46", "#2a7f86", "#3fa4a8", "#79cfcb", "#c2f0ec")]
CORPO = [hexcor(c) for c in ("#2c3a3a", "#4a6060", "#638080", "#86a4a0", "#b4ccc6")]


def _seta_recicla(d, cx, cy, cor):
    """Símbolo de 3 setas em triângulo, 11 px."""
    pts = [(cx, cy - 5), (cx + 5, cy + 4), (cx - 5, cy + 4)]
    for i in range(3):
        a, b = pts[i], pts[(i + 1) % 3]
        d.line([a, b], fill=cor, width=2)
    for (x, y) in pts:  # pontas de seta
        d.point((x, y), fill=BRANCO)


def _ecoponto(abertura, brilho=0):
    """abertura: 0 fechado ... 1 tampa toda aberta (para trás). brilho: luz
    saindo de dentro (0..3)."""
    img = Image.new("RGBA", (48, 48), TRANSP)
    d = ImageDraw.Draw(img)
    # corpo do contêiner (caixa em 3/4: frente + topo)
    d.rectangle([7, 22, 40, 43], fill=CORPO[2])
    d.rectangle([7, 22, 9, 43], fill=CORPO[3])
    d.rectangle([37, 22, 40, 43], fill=CORPO[1])
    for x in range(12, 37, 5):  # nervuras de chapa
        d.line([x, 25, x, 41], fill=CORPO[1])
        d.line([x + 1, 25, x + 1, 41], fill=CORPO[3])
    d.rectangle([7, 41, 40, 43], fill=CORPO[1])
    # placa frontal com o símbolo
    d.rounded_rectangle([16, 27, 31, 39], 2, fill=TEAL[2])
    d.line([17, 27, 30, 27], fill=TEAL[3])
    _seta_recicla(d, 23, 33, TEAL[4])
    # rodinhas
    for x in (10, 34):
        d.ellipse([x, 42, x + 4, 46], fill=hexcor("#2a2a30"))
        d.point((x + 1, 43), fill=hexcor("#6a6a74"))
    # tampa: articulada atrás. Ao abrir, sobe e mostra a parte de baixo (mais
    # escura); a boca do contêiner aparece com o brilho do prêmio lá dentro.
    if abertura > 0:
        topo_boca = 22 - int(8 * abertura)
        # tampa inclinada para trás (parte de baixo, escura), acima da boca
        alt_lado = 3 + int(6 * abertura)
        d.rectangle([6, topo_boca - alt_lado - 1, 41, topo_boca - 1], fill=TEAL[1])
        d.line([6, topo_boca - alt_lado - 1, 41, topo_boca - alt_lado - 1], fill=TEAL[3])
        if alt_lado > 4:
            d.rectangle([9, topo_boca - alt_lado + 1, 38, topo_boca - 3], fill=TEAL[0])
        d.rectangle([7, topo_boca, 40, 22], fill=hexcor("#1a1420"))
        if brilho:
            ouro = [(255, 236, 150, 255), (255, 246, 200, 255), (255, 255, 255, 255)][min(2, brilho - 1)]
            d.ellipse([10, topo_boca + 1, 37, 25], fill=ouro)
            d.rectangle([7, 23, 40, 25], fill=CORPO[2])   # borda frontal cobre a base do brilho
            d.line([7, 22, 40, 22], fill=CORPO[4])
    else:
        y1 = 22
        y0 = y1 - 6
        d.rectangle([6, y0, 41, y1], fill=TEAL[2])
        d.line([6, y0, 41, y0], fill=TEAL[4])
        d.line([6, y0 + 1, 41, y0 + 1], fill=TEAL[3])
        d.line([6, y1, 41, y1], fill=TEAL[1])
        d.rectangle([20, y1 - 2, 27, y1], fill=TEAL[1])     # puxador
        d.line([21, y1 - 2, 26, y1 - 2], fill=TEAL[3])
    img = contornar(img, 0.45)
    d = ImageDraw.Draw(img)
    if brilho >= 2:  # raios de luz por cima de tudo (depois do contorno)
        for k, x in enumerate((13, 19, 28, 34)):
            alt = 4 + brilho * 3 + (k % 2) * 4
            topo = 22 - int(8 * abertura)
            d.line([x, topo, x + (k - 1.5) * 1.5, topo - alt], fill=(255, 236, 150, 200), width=2)
    return _sombra(img, [5, 40, 43, 48], 70)


def ecoponto_fechado():
    return _ecoponto(0)


def ecoponto_abrindo_anim():
    """6 quadros: treme (2), tampa sobe (2), abre com luz (2)."""
    quadros = []
    for k, (ab, br, tremor) in enumerate(((0, 0, -1), (0, 0, 1), (0.35, 1, 0), (0.7, 2, 0), (1, 3, 0), (1, 2, 0))):
        q = _ecoponto(ab, br)
        if tremor:
            q2 = Image.new("RGBA", q.size, TRANSP)
            q2.alpha_composite(q, (tremor, 0))
            q = q2
        if k >= 4:  # estrelinhas saindo
            d = ImageDraw.Draw(q)
            for sx, sy in ((10, 6 - (k - 4) * 2), (38, 8 - (k - 4) * 3), (24, 2)):
                if sy >= 1:
                    d.line([sx - 1, sy, sx + 1, sy], fill=BRANCO)
                    d.line([sx, sy - 1, sx, sy + 1], fill=BRANCO)
        quadros.append(q)
    return quadros


def ecoponto_aberto():
    return _ecoponto(1, 1)


def tampinha_anim():
    """4 quadros 16×16: tampinha laranja girando (frente, 3/4, perfil, 3/4)."""
    lar = [hexcor(c) for c in ("#5a1e06", "#cc5419", "#ee7a24", "#ffa64a", "#ffd9a0")]
    quadros = []
    for larg in (12, 8, 3, 8):
        q = Image.new("RGBA", (16, 16), TRANSP)
        d = ImageDraw.Draw(q)
        x0, x1 = 8 - larg // 2, 8 + (larg + 1) // 2 - 1
        if larg <= 3:
            d.rectangle([x0, 2, x1, 13], fill=lar[2])
            d.line([x0, 2, x0, 13], fill=lar[3])
            for y in range(3, 13, 2):  # serrilha
                d.point((x1, y), fill=lar[1])
        else:
            d.ellipse([x0, 2, x1, 13], fill=lar[1])
            d.ellipse([x0 + 1, 3, x1 - 1, 12], fill=lar[2])
            if larg > 8:
                d.ellipse([x0 + 2, 4, x1 - 2, 11], fill=lar[3])
                d.arc([x0 + 2, 4, x1 - 2, 11], 180, 270, fill=lar[4])
            # serrilha da borda
            for a in range(0, 360, 30):
                xx = 8 + math.cos(math.radians(a)) * (larg / 2)
                yy = 7.5 + math.sin(math.radians(a)) * 5.5
                d.point((xx, yy), fill=lar[1])
            d.point((x0 + 2, 5), fill=BRANCO)
        out = Image.new("RGBA", (16, 16), TRANSP)
        out.alpha_composite(q)
        px = out.load()
        for y in range(16):  # contorno fixo escuro
            for x in range(16):
                if px[x, y][3]:
                    continue
                for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < 16 and 0 <= yy < 16 and q.getpixel((xx, yy))[3] > 200:
                        px[x, y] = lar[0]
                        break
        quadros.append(out)
    return quadros
