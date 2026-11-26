"""Armas novas da Etapa 2 (ESCOPO §5, item 2d) e as 3 fusões.

Convenção já usada no jogo: efeitos de área/onda são BRANCOS (o Godot tinge
com modulate na cor da arma); objetos (boia, bola) têm cores reais.
Direção padrão: o efeito anda para a DIREITA (rotação 0).

- Boia bumerangue (salva-vidas): boia laranja e branca com corda, 32×32 (gira).
- Bola de vôlei (jogadora): bola amarela e azul 16×16 + rastro branco.
- Sino da bike (ciclista): pulso circular branco 96×96.
- Onda da maré (surfista): onda VISTA DE CIMA, 64×64 branca.
- Fusões: Tsunami de limpeza (128×64 branco), Cortada relâmpago (64×64,
  bola + raio branco-azulado), Ciclone sonoro (96×96 branco).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random
from PIL import Image, ImageDraw
from base import hexcor, matriz_para_imagem, TRANSP
from cenario import contornar
import evolucoes

C = lambda h: ("c", h)
ESC = hexcor("#2a1c2e")
CONTORNO_ICONE = ESC
BRANCO = (255, 255, 255, 255)


def _contorno_fixo(img, cor):
    out = img.copy()
    px, po = img.load(), out.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if px[x, y][3]:
                continue
            for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and px[xx, yy][3] > 160:
                    po[x, y] = cor
                    break
    return out


# ================================ BOIA ================================

def boia():
    """Boia salva-vidas vista de cima: anel laranja com 4 faixas brancas,
    corda presa em 4 pontos, sombreamento de toro (luz em cima-esquerda)."""
    img = Image.new("RGBA", (32, 32), TRANSP)
    px = img.load()
    lar = [hexcor(c) for c in ("#8a3410", "#cc5419", "#ee7a24", "#ffa64a", "#ffd9a0")]
    bra = [hexcor(c) for c in ("#8a96a6", "#c9d1dc", "#eef2f6", "#ffffff", "#ffffff")]
    cx = cy = 15.5
    R, r = 14, 7
    for y in range(32):
        for x in range(32):
            dx, dy = x - cx, y - cy
            dist = math.hypot(dx, dy)
            if not (r <= dist <= R):
                continue
            ang = math.degrees(math.atan2(dy, dx)) % 360
            faixa = any(abs(((ang - a + 180) % 360) - 180) < 13 for a in (45, 135, 225, 315))
            rp = bra if faixa else lar
            # toro: normal aponta para fora do meio do anel
            meio = (R + r) / 2
            t = (dist - meio) / ((R - r) / 2)          # -1 borda de dentro, +1 de fora
            nx, ny = dx / dist * t, dy / dist * t
            luz = -(nx + ny) * 0.7 + (1 - abs(t)) * 0.5
            i = 4 if luz > 0.75 else 3 if luz > 0.3 else 2 if luz > -0.25 else 1
            px[x, y] = rp[i]
    d = ImageDraw.Draw(img)
    corda = hexcor("#f6f2ea")
    for a in (0, 90, 180, 270):  # corda: arcos curtos por fora entre as faixas
        rad = math.radians(a)
        x, y = cx + math.cos(rad) * (R - 1), cy + math.sin(rad) * (R - 1)
        d.point((x, y), fill=hexcor("#7a6a5a"))
    d.arc([1, 1, 30, 30], 0, 360, fill=None)
    img = contornar(img, 0.4)
    for a in range(0, 360, 90):  # amarração da corda (pontinhos)
        rad = math.radians(a + 45)
        img.putpixel((int(cx + math.cos(rad) * (R + 1)), int(cy + math.sin(rad) * (R + 1))), corda)
    return img


# ============================== BOLA DE VÔLEI ==============================

def bola_volei():
    """16×16: bola de vôlei de praia com gomos curvos amarelo-claro, azul e
    branco (não é o azul nem o amarelo puros das lixeiras)."""
    img = Image.new("RGBA", (16, 16), TRANSP)
    px = img.load()
    am = [hexcor(c) for c in ("#a8801c", "#e2b43a", "#f6d870", "#fff2b8")]
    az = [hexcor(c) for c in ("#1e4a8a", "#2f6fb8", "#5a96d8", "#9cc4f0")]
    br = [hexcor(c) for c in ("#9aa2ae", "#d6dbe2", "#f2f4f6", "#ffffff")]
    cx = cy = 7.5
    for y in range(16):
        for x in range(16):
            dx, dy = (x - cx) / 6.6, (y - cy) / 6.6
            if dx * dx + dy * dy > 1:
                continue
            # 3 famílias de gomos curvos (como a bola real)
            v = math.sin((dx * 1.2 + dy * 0.4) * 4.6 + dy * dy * 2.5)
            rp = am if v > 0.35 else az if v < -0.35 else br
            luz = -(dx + dy) * 0.8 + (1 - (dx * dx + dy * dy)) * 0.6
            i = 3 if luz > 0.9 else 2 if luz > 0.1 else 1 if luz > -0.6 else 0
            px[x, y] = rp[i]
    return _contorno_fixo(img, ESC)


def bola_volei_rastro_anim():
    """4 quadros 32×16 BRANCOS: rastro atrás da bola (a bola vai para a
    direita, o rastro fica à esquerda). Afina e pisca para dar velocidade."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (32, 16), TRANSP)
        d = ImageDraw.Draw(q)
        for x in range(32):
            t = x / 31                      # 0 = cauda, 1 = encosta na bola
            meia = 0.5 + 5 * t ** 1.5
            alfa = int(40 + 200 * t)
            ondula = math.sin(x * 0.6 + k * 1.6) * (1 - t) * 1.2
            y0, y1 = 8 - meia + ondula, 8 + meia + ondula
            d.line([x, y0, x, y1], fill=(255, 255, 255, alfa))
        for i in range(3):  # riscos de velocidade soltos
            x = (i * 9 + k * 5) % 22
            y = (3, 12, 6)[i]
            d.line([x, y, x + 5, y], fill=(255, 255, 255, 170))
        quadros.append(q)
    return quadros


# ================================ SINO ================================

def sino_pulso_anim():
    """4 quadros 96×96 BRANCOS: o "trrrim" do sino da bike. Um anel grosso
    que cresce e afina + um anel de eco atrás + tracinhos de vibração."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (96, 96), TRANSP)
        d = ImageDraw.Draw(q)
        r = 14 + k * 11
        larg = 5 - k
        alfa = 255 - k * 40
        d.ellipse([48 - r, 48 - r, 48 + r - 1, 48 + r - 1], fill=(255, 255, 255, 30 + 10 * (3 - k)))
        d.ellipse([48 - r, 48 - r, 48 + r - 1, 48 + r - 1], outline=(255, 255, 255, alfa), width=max(1, larg))
        if k:
            re = r - 9
            d.ellipse([48 - re, 48 - re, 48 + re - 1, 48 + re - 1], outline=(255, 255, 255, alfa // 2), width=1)
        # vibração: pares de tracinhos curvos por fora do anel, em 8 direções
        for i in range(8):
            a = math.radians(i * 45 + 22.5 + k * 6)
            for off in (3, 6):
                rr = r + off
                if rr < 47:
                    d.arc([48 - rr, 48 - rr, 48 + rr, 48 + rr], math.degrees(a) - 5, math.degrees(a) + 5,
                          fill=(255, 255, 255, alfa - 40), width=1)
        quadros.append(q)
    return quadros


# ============================ ONDA VISTA DE CIMA ============================

def _onda_topo(W, H, k, cristas=1, larg_corpo=26):
    """Onda vista de cima andando para a direita: crista em arco (convexa
    para a frente) com espuma grossa, corpo translúcido atrás com linhas de
    espuma e respingos na frente. Tudo branco/cinza-claro para o modulate."""
    q = Image.new("RGBA", (W, H), TRANSP)
    px = q.load()
    cy = H / 2
    fase = k * math.pi / 2
    for y in range(H):
        u = (y - cy) / (H / 2 - 2)
        if abs(u) > 1:
            continue
        # frente da onda (x da crista) curva: centro mais à frente
        frente = W - 8 - (1 - math.sqrt(max(0, 1 - u * u))) * W * 0.25 + math.sin(y * 0.4 + fase) * 1.3
        for x in range(W):
            dist = frente - x
            if dist < -1 or dist > larg_corpo * (1 - u * u * 0.35):
                continue
            borda_lat = abs(u) > 0.92
            if dist < 3:
                cor = (255, 255, 255, 255)                      # crista de espuma
            elif dist < 5 and (x + y + k) % 3:
                cor = (240, 245, 250, 240)
            else:
                t = dist / larg_corpo
                alfa = int(200 * (1 - t))
                cor = (222, 232, 242, max(40, alfa))
                # linhas de espuma no corpo, correndo para trás
                if (int(dist) + k * 2 + int(abs(u) * 6)) % 7 == 0:
                    cor = (250, 252, 255, max(80, alfa + 40))
            if borda_lat and dist > 3:
                cor = (cor[0], cor[1], cor[2], cor[3] // 2)
            px[x, y] = cor
        for c in range(1, cristas):  # cristas extras (tsunami)
            fx = frente - c * 14
            for x in range(int(fx) - 1, int(fx) + 2):
                if 0 <= x < W and px[x, y][3]:
                    px[x, y] = (255, 255, 255, 235)
    d = ImageDraw.Draw(q)
    rnd = random.Random(k)
    for i in range(6 + cristas * 3):  # respingos na frente
        a = rnd.uniform(-1.1, 1.1)
        r = rnd.uniform(1, 6) + k
        y = cy + math.sin(a) * (H / 2 - 6)
        x = W - 8 - (1 - math.cos(a)) * W * 0.25 + r
        if 0 <= x < W - 1 and 0 <= y < H - 1:
            d.point((x, y), fill=BRANCO)
            if i % 2:
                d.point((x + 1, y), fill=(255, 255, 255, 180))
    # contorno cinza-azulado suave na crista (lê sobre areia clara)
    out = q.copy()
    po = out.load()
    for y in range(H):
        for x in range(W):
            if px[x, y][3]:
                continue
            for dx, dy in ((-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < W and 0 <= yy < H and px[xx, yy][3] > 230:
                    po[x, y] = (150, 166, 184, 200)
                    break
    return out


def onda_topo_anim():
    return [_onda_topo(64, 64, k) for k in range(4)]


def tsunami_anim():
    return [_onda_topo(128, 64, k, cristas=3, larg_corpo=70) for k in range(4)]


# ============================= CORTADA RELÂMPAGO =============================

def cortada_relampago_anim():
    """4 quadros 64×64: a bola desce em diagonal (de cima-esquerda para
    baixo-direita) com um raio branco-azulado em zigue-zague no rastro e um
    estalo de impacto no último quadro. Cores fixas (não tingir): o raio é
    branco com brilho ciano claro."""
    quadros = []
    bola = bola_volei()
    for k in range(4):
        q = Image.new("RGBA", (64, 64), TRANSP)
        d = ImageDraw.Draw(q)
        bx, by = 10 + k * 12, 6 + k * 12
        # raio: zigue-zague do canto até a bola (camada de brilho + núcleo)
        rnd = random.Random(k * 7 + 1)
        pts = [(0, 0)]
        n = 4 + k
        for i in range(1, n):
            t = i / n
            pts.append((bx * t + rnd.randint(-4, 4), by * t + rnd.randint(-4, 4)))
        pts.append((bx + 4, by + 4))
        d.line(pts, fill=(70, 170, 230, 150), width=8)
        d.line(pts, fill=(150, 230, 255, 235), width=4)
        d.line(pts, fill=BRANCO, width=2)
        # galhos curtos do raio
        for (x, y) in pts[1:-1:2]:
            d.line([x, y, x + rnd.randint(-6, 6), y + rnd.randint(2, 7)], fill=(220, 250, 255, 200), width=1)
        if k == 3:  # impacto: estrela branca + anel
            cx, cy = bx + 8, by + 8
            for i in range(8):
                a = i * math.pi / 4
                L = 12 if i % 2 == 0 else 7
                d.line([cx, cy, cx + math.cos(a) * L, cy + math.sin(a) * L], fill=BRANCO, width=2)
            d.ellipse([cx - 9, cy - 9, cx + 9, cy + 9], outline=(168, 240, 255, 220), width=1)
        q.alpha_composite(bola, (min(48, bx), min(48, by)))
        quadros.append(q)
    return quadros


# ============================== CICLONE SONORO ==============================

def ciclone_sonoro_anim():
    """4 quadros 96×96 BRANCOS: vassoura + sino. Três braços em espiral feitos
    de arcos de som (tracejados) girando 30° por quadro, anel de pulso no meio."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (96, 96), TRANSP)
        d = ImageDraw.Draw(q)
        giro = k * 30
        for braco in range(3):
            base = braco * 120 + giro
            for s in range(0, 26):
                r = 8 + s * 1.5
                a = math.radians(base + s * 11)
                if (s + k) % 4 == 3:
                    continue  # tracejado: "pulsos" de som ao longo do braço
                x, y = 48 + math.cos(a) * r, 48 + math.sin(a) * r
                w = 3 if s < 12 else 2 if s < 20 else 1
                alfa = 255 - s * 6
                d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=(255, 255, 255, alfa))
        r = 10 + (k % 2) * 3
        d.ellipse([48 - r, 48 - r, 48 + r, 48 + r], outline=(255, 255, 255, 230), width=2)
        d.ellipse([48 - 4, 48 - 4, 48 + 4, 48 + 4], fill=(255, 255, 255, 120))
        for i in range(6):  # ondas de som curtas por fora
            a = i * 60 + giro / 2
            rr = 40 + (k % 2) * 2
            d.arc([48 - rr, 48 - rr, 48 + rr, 48 + rr], a, a + 18, fill=(255, 255, 255, 200), width=2)
        quadros.append(q)
    return quadros


# ================================ ÍCONES ================================
ICONES = {
    "boia": ([
        "...oooo...",
        ".oowwoooo.",
        ".owww.oow.",
        "ooo....ooo",
        "ooo....www",
        "www....ooo",
        "ooo....ooo",
        ".woo..wwo.",
        ".oooowwoo.",
        "...oooo...",
    ], {"o": C("#ee7a24"), "w": C("#f6f2ea")}),
    "bola_volei": None,   # usa o próprio sprite 16×16 reduzido a 12×12
    "sino": ([
        "....aa....",
        "...aAAa...",
        "..aAAAAa..",
        "..aAAAAa..",
        ".aAAAAAAa.",
        ".aAAAAAAa.",
        "aAAAAAAAAa",
        "dddddddddd",
        "....kk....",
        "..kkk.....",
    ], {"a": C("#e6ebf2"), "A": C("#aab4c2"), "d": C("#6c7686"), "k": C("#f07a2a")}),
}
ICONES_FUSAO = {
    "tsunami": ([
        "......wwww..",
        "....wwbbbbw.",
        "...wbbBBbbw.",
        "..wbBB..wbw.",
        ".wbB.....w..",
        "wbBB..wwww..",
        "wbBBwwbbbbw.",
        "bBBbbbBBBbbw",
        "BBBBBBBBBBBB",
    ], {"w": C("#ffffff"), "b": C("#9fe0ec"), "B": C("#4fb3cf")}),
    "cortada_relampago": ([
        ".....yyy...",
        "....yyy....",
        "...yyy.....",
        "..yyyyyy...",
        ".....yy....",
        "....yy.....",
        "...yAAA....",
        "..y.AbbA...",
        "...AbbwbA..",
        "....AbbA...",
        ".....AA....",
    ], {"y": C("#d8f6ff"), "A": C("#e2b43a"), "b": C("#2f6fb8"), "w": C("#ffffff")}),
    "ciclone_sonoro": ([
        "...wwwww...",
        ".ww.....w..",
        "w...www..w.",
        "w..w...w..w",
        "w..w.a.w..w",
        ".w..w..w..w",
        "..w...w..w.",
        "...www..w..",
        ".......w...",
    ], {"w": C("#ffffff"), "a": C("#aab4c2")}),
}


def icone(id_):
    """16×16 com contorno escuro, centralizado (mesmo padrão de armas.icone)."""
    if id_ == "bola_volei":
        s = bola_volei().resize((12, 12), Image.NEAREST)
        s = _contorno_fixo(s.crop(s.getbbox()), ESC)
    else:
        linhas, pal = ICONES[id_]
        s = matriz_para_imagem(linhas, pal, contorno=CONTORNO_ICONE)
        s = s.crop(s.getbbox())
    q = Image.new("RGBA", (16, 16), TRANSP)
    q.alpha_composite(s, ((16 - s.width) // 2, (16 - s.height) // 2))
    return q


def icone_fusao(id_):
    """16×16 com a moldura dourada das evoluções (arma "lendária")."""
    q = evolucoes.icone_evolucao("mangueira")
    d = ImageDraw.Draw(q)
    d.rectangle([2, 2, 13, 13], fill=hexcor("#3b2f4a"))
    linhas, pal = ICONES_FUSAO[id_]
    s = matriz_para_imagem(linhas, pal, contorno=CONTORNO_ICONE)
    s = s.crop(s.getbbox())
    if s.width > 12 or s.height > 12:
        s = s.crop((0, 0, min(12, s.width), min(12, s.height)))
    q.alpha_composite(s, (2 + (12 - s.width) // 2, 2 + (12 - s.height) // 2))
    return q
