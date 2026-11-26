# -*- coding: utf-8 -*-
"""Pós-processamento do Lote 5 (mapa e vida), sem gastar geração no PixelLab.

O que este script faz (e por quê):
- recolore 3 folhas de tiles: o PixelLab pintou a ciclovia vinho e a grama verde-limão;
  a ciclovia real de Maricá é vermelho-tijolo e a grama precisa conversar com as
  amendoeiras. Os arquivos brutos ficam intactos; o resultado é "<par>_cor.png";
- desenha à mão (fórmula) o que IA desenha mal: texto ("MARICÁ" no piso e o letreiro
  3D de letras soltas), as linhas da quadra e a faixa amarela da ciclovia;
- ajustes pequenos em sprites do PixelLab: poste mais azul-marinho, poste aceso
  (brilho da luminária), malha da rede de vôlei redesenhada;
- monta tiras horizontais de animação (ecoponto, bueiro, tampinha, gema, ciclistas)
  e a grade 2x2 do sabugo, no mesmo formato dos outros monstrinhos.

Rodar da raiz do projeto: python -I docs/arte/scripts_lote5/pos_lote5.py
"""
import colorsys
import os
import random
import shutil

from PIL import Image, ImageDraw

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
CEN = os.path.join(RAIZ, "assets", "cenario", "marica_pixellab")
TILES = os.path.join(CEN, "tiles")
MAPA = os.path.join(RAIZ, "assets", "mapa", "pixellab")
NPC = os.path.join(RAIZ, "assets", "npc", "pixellab")
BRUTOS5 = os.path.join(RAIZ, "docs", "arte", "piloto_pixellab", "lote5_brutos")


def p(*partes):
    return os.path.join(*partes)


def abrir(caminho):
    return Image.open(caminho).convert("RGBA")


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


# ---------------------------------------------------------------- tiles
def recolorir(img, regra):
    """Aplica regra(h, s, v) -> (h, s, v) só nos pixels que a regra aceitar."""
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            novo = regra(h, s, v)
            if novo is None:
                continue
            rr, gg, bb = colorsys.hsv_to_rgb(*novo)
            px[x, y] = (round(rr * 255), round(gg * 255), round(bb * 255), a)
    return out


def regra_tijolo(h, s, v):
    # vinho (#8e282a) -> vermelho-tijolo (perto de #b94a3c): gira o matiz para o
    # laranja e clareia. Só pega vermelho saturado (não mexe no cimento nem na grama).
    if (h > 0.93 or h < 0.04) and s > 0.45:
        return ((h + 0.025) % 1.0 if h > 0.93 else h + 0.02, s * 0.82, min(1.0, v * 1.28))
    return None


def regra_grama(h, s, v):
    # verde-limão (#72a908) -> verde de gramado mais quente e menos gritante.
    if 0.17 < h < 0.36 and s > 0.35:
        return (h + 0.035, s * 0.78, v * 0.9)
    return None


def tiles():
    for par, regras in [("calcadao_ciclovia", [regra_tijolo]),
                        ("ciclovia_grama", [regra_tijolo, regra_grama]),
                        ("asfalto_grama", [regra_grama])]:
        img = abrir(p(TILES, par + ".png"))
        for r in regras:
            img = recolorir(img, r)
        img.save(p(TILES, par + "_cor.png"))

    # Faixa amarela tracejada da ciclovia (overlay 32x32, transparente).
    # Período de 16 px: traço de 10 + vão de 6, então emenda em qualquer tile vizinho.
    amarelo, sombra, brilho = hexrgb("#f2c23a"), hexrgb("#c9952a"), hexrgb("#fde58a")
    h = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(h)
    for x0 in (3, 19):
        d.rectangle([x0, 15, x0 + 9, 16], fill=amarelo + (235,))
        d.line([x0, 17, x0 + 9, 17], fill=sombra + (200,))
        d.line([x0 + 1, 15, x0 + 4, 15], fill=brilho + (235,))
    h.save(p(TILES, "ciclovia_faixa_h.png"))
    h.rotate(90).save(p(TILES, "ciclovia_faixa_v.png"))


# ---------------------------------------------------------------- fonte de bloco
# Letras desenhadas por polígonos (coordenadas em "alturas": 1.0 = altura da letra).
# Fonte reta, sem serifa e grossa, como o letreiro turístico real.
LARG = {"M": 0.9, "A": 0.86, "R": 0.72, "I": 0.23, "C": 0.76, "Á": 0.86}
T = 0.23  # espessura do traço


def glifo(letra, h):
    """Máscara (L) da letra com altura h; a do Á tem espaço extra em cima para o acento."""
    w = round(LARG[letra] * h)
    extra = round(0.31 * h) if letra == "Á" else 0
    m = Image.new("L", (w + 1, h + extra + 1), 0)
    d = ImageDraw.Draw(m)

    def P(pts):
        d.polygon([(round(x * h), round(y * h) + extra) for x, y in pts], fill=255)

    W = LARG[letra]
    if letra == "M":
        P([(0, 0), (T, 0), (T, 1), (0, 1)])
        P([(W - T, 0), (W, 0), (W, 1), (W - T, 1)])
        P([(0, 0), (T + 0.04, 0), (W / 2 + T * 0.45, 0.52), (W / 2, 0.78), (W / 2 - T * 0.45, 0.52 + 0.1)])
        P([(W, 0), (W - T - 0.04, 0), (W / 2 - T * 0.45, 0.52), (W / 2, 0.78), (W / 2 + T * 0.45, 0.62)])
    elif letra in ("A", "Á"):
        # trapézio cheio menos o "olho" triangular e o vão de baixo (assim o A sempre abre)
        P([(0, 1), (W / 2 - 0.12, 0), (W / 2 + 0.12, 0), (W, 1)])
        d.polygon([(round(x * h), round(y * h) + extra) for x, y in
                   [(W / 2, 0.27), (W / 2 - 0.115, 0.55), (W / 2 + 0.115, 0.55)]], fill=0)
        d.polygon([(round(x * h), round(y * h) + extra) for x, y in
                   [(W / 2 - 0.2, 1.01), (W / 2 - 0.14, 0.77), (W / 2 + 0.14, 0.77), (W / 2 + 0.2, 1.01)]], fill=0)
        if letra == "Á":  # acento agudo, solto acima da letra e inclinado para a direita
            P([(W / 2 - 0.03, -0.14), (W / 2 + 0.09, -0.14), (W / 2 + 0.24, -0.29), (W / 2 + 0.12, -0.29)])
    elif letra == "R":
        P([(0, 0), (T, 0), (T, 1), (0, 1)])
        d.rounded_rectangle([0, extra, round(W * h), round(0.6 * h) + extra], radius=round(0.24 * h), fill=255)
        d.rounded_rectangle([round(T * h), round(T * 0.75 * h) + extra, round((W - T) * h),
                             round((0.6 - T * 0.75) * h) + extra], radius=round(0.08 * h), fill=0)
        P([(0, 0), (T, 0), (T, 1), (0, 1)])
        P([(0.3, 0.5), (0.3 + T, 0.5), (W, 1), (W - T * 1.05, 1)])
    elif letra == "I":
        P([(0, 0), (W, 0), (W, 1), (0, 1)])
    elif letra == "C":
        d.ellipse([0, extra, round(W * h), h + extra], fill=255)
        d.ellipse([round(T * h), round(T * 0.9 * h) + extra, round((W - T) * h), round((1 - T * 0.9) * h) + extra], fill=0)
        d.rectangle([round(W * 0.58 * h), round(0.36 * h) + extra, round(W * h) + 1, round(0.64 * h) + extra], fill=0)
    return m, extra


def palavra(texto, h, espaco):
    """Monta a máscara da palavra; devolve (máscara, linha de base y)."""
    gl = [glifo(c, h) for c in texto]
    topo = max(e for _, e in gl)
    W = sum(g.width for g, _ in gl) + espaco * (len(gl) - 1)
    m = Image.new("L", (W, h + topo + 1), 0)
    x = 0
    for g, e in gl:
        m.paste(g, (x, topo - e), g)
        x += g.width + espaco
    return m, topo + h


# ---------------------------------------------------------------- letreiro 3D
def letreiro_3d():
    """Letreiro turístico: letras brancas 3D soltas, de pé, com lateral cinza e sombra."""
    H = 96  # altura da face da letra (~2x o gari de 47 px; com acento e topo, ~3x)
    face, base = palavra("MARICÁ", H, 16)
    PROF_X, PROF_Y = 4, -9  # o fundo da letra aparece para cima e à direita (low top-down)
    mx, my_top, my_bot = 6, 14, 22
    Wc = face.width + PROF_X + 2 * mx
    Hc = face.height + my_top + my_bot
    img = Image.new("RGBA", (Wc, Hc), (0, 0, 0, 0))
    ox, oy = mx, my_top

    # sombra no chão: a silhueta achatada, deslocada para a direita
    sombra = Image.new("L", (Wc, Hc), 0)
    achatada = face.crop((0, base - H, face.width, base)).resize((face.width, 14), Image.NEAREST)
    sombra.paste(achatada, (ox + 7, oy + base - 7), achatada)
    img.paste(Image.new("RGBA", (Wc, Hc), hexrgb("#3c4a3a") + (90,)), (0, 0), sombra)

    # volume: cópias deslocadas da máscara (da mais funda para a mais rasa)
    n = 9
    vol = Image.new("L", (Wc, Hc), 0)
    for k in range(n, 0, -1):
        dx = round(PROF_X * k / n)
        dy = round(PROF_Y * k / n)
        vol.paste(face, (ox + dx, oy + dy), face)
    fm = Image.new("L", (Wc, Hc), 0)
    fm.paste(face, (ox, oy), face)
    vp, fp, ip = vol.load(), fm.load(), img.load()
    topo_c, lado_c, aresta = hexrgb("#e3e6ea"), hexrgb("#b7bdc7"), hexrgb("#9aa1ad")
    for y in range(Hc):
        for x in range(Wc):
            if vp[x, y] and not fp[x, y]:
                # é "topo" se houver face logo abaixo nesta coluna (até a profundidade)
                topo = any(0 <= y + k < Hc and fp[x, y + k] for k in range(1, -PROF_Y + 2))
                ip[x, y] = (topo_c if topo else lado_c) + (255,)
    # face frontal branca com leve degradê (a base pega menos luz)
    for y in range(Hc):
        for x in range(Wc):
            if fp[x, y]:
                t = (y - oy) / max(1, base)
                c = (247, 247, 243) if t < 0.72 else ((236, 238, 238) if t < 0.9 else (222, 225, 229))
                ip[x, y] = c + (255,)
    # contorno seletivo: aresta da face mais escura embaixo/à esquerda, clara no resto
    for y in range(1, Hc - 1):
        for x in range(1, Wc - 1):
            if fp[x, y] and (not fp[x, y + 1] or not fp[x - 1, y]):
                if not vp[x, y + 1] or not vp[x - 1, y]:
                    ip[x, y] = aresta + (255,)
    # contorno externo de 1 px em cinza-ardósia (lê bem sobre grama e cimento)
    al = img.split()[3]
    ap = al.load()
    out = img.copy()
    op = out.load()
    for y in range(1, Hc - 1):
        for x in range(1, Wc - 1):
            if ap[x, y] < 200 and (vp[x, y] == 0 and fp[x, y] == 0):
                viz = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
                if any(vp[a, b] or fp[a, b] for a, b in viz):
                    op[x, y] = hexrgb("#6d7584") + (255,)
    out.save(p(CEN, "letreiro_marica_3d.png"))
    return out.size, (Wc // 2, oy + base)


# ---------------------------------------------------------------- MARICÁ no piso
def marica_piso():
    """Letreiro pintado no chão do calçadão: letras vermelhas e amarelas com borda branca.
    Visto de cima, então a altura é achatada (perspectiva de piso)."""
    H = 44
    face, base = palavra("MARICÁ", H, 6)
    face = face.resize((face.width, round(face.height * 0.72)), Image.NEAREST)
    W, Hh = face.width + 8, face.height + 8
    borda = Image.new("L", (W, Hh), 0)
    for dx in range(-2, 3):
        for dy in range(-2, 3):
            if abs(dx) + abs(dy) <= 3:
                borda.paste(face, (4 + dx, 4 + dy), face)
    img = Image.new("RGBA", (W, Hh), (0, 0, 0, 0))
    img.paste(Image.new("RGBA", (W, Hh), (246, 244, 236, 235)), (0, 0), borda)
    # cor por letra: alterna vermelho e amarelo (cores da orla, sem brasão nem logo)
    cores = [hexrgb("#c8392f"), hexrgb("#f0b92e")]
    fp = face.load()
    ip = img.load()
    # descobre as colunas de cada letra pelas colunas vazias
    colunas = [any(fp[x, y] for y in range(face.height)) for x in range(face.width)]
    idx, dentro = -1, False
    letra_da_coluna = []
    for c in colunas:
        if c and not dentro:
            idx += 1
        dentro = c
        letra_da_coluna.append(idx)
    rnd = random.Random(5)
    for y in range(face.height):
        for x in range(face.width):
            if fp[x, y]:
                cor = cores[max(0, letra_da_coluna[x]) % 2]
                sombra = y > face.height * 0.8
                c = tuple(int(v * (0.9 if sombra else 1.0)) for v in cor)
                # tinta gasta: alguns pixels mais claros, como piso pisado
                a = 225 if rnd.random() > 0.06 else 150
                ip[x + 4, y + 4] = c + (a,)
    img.save(p(CEN, "marica_piso.png"))
    return img.size


# ---------------------------------------------------------------- quadra
def quadra():
    """Linhas da quadra de vôlei de praia (fita azul) num overlay transparente.
    Quadra real 8 m x 16 m; a rede (rede_volei.png, ~86 px entre os postes) cruza a
    quadra na horizontal, então a quadra é "em pé": 88 x 136 px (a profundidade vem
    achatada pela câmera low top-down). Linha central fina sob a rede em y=68."""
    W, H = 88, 136
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fita, fita_s, fita_b = hexrgb("#2f78c8"), hexrgb("#1f5596"), hexrgb("#6fb0ee")
    d.rectangle([1, 1, W - 2, H - 2], outline=fita + (235,), width=2)
    d.line([2, 3, W - 3, 3], fill=fita_b + (200,))
    d.line([2, H - 2, W - 3, H - 2], fill=fita_s + (235,))
    for x, y in [(0, 0), (W - 4, 0), (0, H - 4), (W - 4, H - 4)]:
        d.rectangle([x, y, x + 3, y + 3], fill=hexrgb("#f4f1e8") + (255,))
    img.save(p(CEN, "quadra_volei_linhas.png"))
    return img.size


# ---------------------------------------------------------------- poste
def poste():
    img = abrir(p(CEN, "brutos", "poste_v2.png"))

    def marinho(h, s, v):
        if 0.52 < h < 0.70 and s > 0.2:  # só o azul do poste
            return (h + 0.01, min(1.0, s * 1.15), v * 0.74)
        return None

    img = recolorir(img, marinho)
    img.save(p(CEN, "poste.png"))
    # aceso: luminária amarela + halo semitransparente (mesmo tamanho e mesmo pé)
    aceso = img.copy()
    px = aceso.load()
    cx, cy = 10, 13
    for y in range(aceso.height):
        for x in range(aceso.width):
            r, g, b, a = px[x, y]
            if a and 10 <= y <= 14 and 6 <= x <= 13 and r > 150 and g > 140:
                px[x, y] = (255, 244, 170, 255)
    halo = Image.new("RGBA", aceso.size, (0, 0, 0, 0))
    hp = halo.load()
    for y in range(aceso.height):
        for x in range(aceso.width):
            dist = ((x - cx) ** 2 + ((y - cy) * 1.15) ** 2) ** 0.5
            if dist < 16:
                a = int(170 * (1 - dist / 16) ** 1.2)
                hp[x, y] = (255, 226, 120, a)
    fundo = Image.alpha_composite(halo, aceso)
    # o halo fica por trás do poste e por cima só do ar; a lâmpada volta por cima
    fundo = Image.alpha_composite(fundo, Image.new("RGBA", aceso.size, (0, 0, 0, 0)))
    fundo.save(p(CEN, "poste_aceso.png"))


# ---------------------------------------------------------------- rede
def rede():
    """A malha que o PixelLab desenhou parece um painel; refaz só a malha (quadradinhos
    de 3 px com o chão aparecendo), mantendo postes e faixa branca de cima."""
    img = abrir(p(CEN, "brutos", "rede_volei_v2.png"))
    px = img.load()
    x0, x1, y0, y1 = 25, 103, 22, 31
    branco, branco_s = (246, 246, 240, 255), (205, 208, 214, 255)
    for y in range(18, 34):
        for x in range(x0 - 1, x1 + 2):
            px[x, y] = (0, 0, 0, 0)
    for x in range(x0 - 1, x1 + 2):
        px[x, 18] = branco_s
        px[x, 19] = branco
        px[x, 20] = branco
        px[x, 21] = branco_s
        px[x, 32] = (230, 230, 226, 255)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x - x0) % 3 == 0 or (y - y0) % 3 == 0:
                px[x, y] = (44, 47, 58, 235)
    for y in range(18, 33):  # cordinhas laterais presas aos postes
        px[x0 - 1, y] = (60, 62, 72, 255)
        px[x1 + 1, y] = (60, 62, 72, 255)
    img.save(p(CEN, "rede_volei.png"))


# ---------------------------------------------------------------- tiras
def tira(frames, destino):
    w = max(f.width for f in frames)
    h = max(f.height for f in frames)
    out = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        out.paste(f, (i * w, 0))
    out.save(destino)
    return out.size


def recorte_comum(frames, margem=1):
    caixa = None
    for f in frames:
        b = f.getbbox()
        caixa = b if caixa is None else (min(caixa[0], b[0]), min(caixa[1], b[1]), max(caixa[2], b[2]), max(caixa[3], b[3]))
    caixa = (max(0, caixa[0] - margem), max(0, caixa[1] - margem),
             min(frames[0].width, caixa[2] + margem), min(frames[0].height, caixa[3] + margem))
    return [f.crop(caixa) for f in frames]


def animacoes_mapa():
    br = p(MAPA, "brutos")
    eco = [abrir(p(br, "ecoponto_abrindo2_%d.png" % i)) for i in range(6)]
    tam_eco = tira(eco, p(MAPA, "ecoponto_abrindo_frames.png"))
    bue = [abrir(p(br, "bueiro_entupido_%d.png" % i)) for i in range(4)]
    tam_bue = tira(bue, p(MAPA, "bueiro_entupido_frames.png"))

    # tampinha girando: o giro é o achatamento horizontal da mesma tampinha
    # (largura 100%, 60%, 20%, 60%), com o brilho trocando de lado.
    base = abrir(p(br, "tampinha_base2.png"))
    q = []
    for esc in (1.0, 0.6, 0.2, 0.6):
        b = base.getbbox()
        obj = base.crop(b)
        nw = max(2, round(obj.width * esc))
        obj = obj.resize((nw, obj.height), Image.NEAREST)
        f = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        f.paste(obj, ((16 - nw) // 2, b[1]))
        q.append(f)
    tira(q, p(MAPA, "tampinha_frames.png"))

    # gema: a mesma gema com um brilho branco que atravessa na diagonal
    gema = abrir(p(br, "gema_base.png"))
    q = []
    for i, desloc in enumerate((-99, 4, 10, 16)):
        f = gema.copy()
        fp = f.load()
        for y in range(16):
            for x in range(16):
                r, g, b, a = fp[x, y]
                if a > 0 and abs((x + y) - desloc) <= 1 and desloc > 0:
                    fp[x, y] = (min(255, r + 90), min(255, g + 90), min(255, b + 90), a)
        q.append(f)
    tira(q, p(MAPA, "gema_xp_frames.png"))
    shutil.copy(p(br, "moeda_base.png"), p(MAPA, "moeda.png"))
    return tam_eco, tam_bue


def ciclistas():
    br = p(NPC, "brutos")
    res = {}
    for nome, prefixo in (("ciclista_bike_leste_frames.png", "ciclista_bike_leste_"),
                          ("ciclista_bike2_leste_frames.png", "ciclista_bike2_leste_")):
        fr = recorte_comum([abrir(p(br, prefixo + "%d.png" % i)) for i in range(4)])
        res[nome] = (tira(fr, p(NPC, nome)), fr[0].size)
    return res


# ---------------------------------------------------------------- sabugo
def alinhar_40(frames, rotacao):
    """Mesmo método do lote 3: acha o deslocamento que mais sobrepõe a silhueta do
    quadro 0 à rotação 40x40 e usa o MESMO nos 4 quadros (não apaga o balanço)."""
    ra = rotacao.split()[3].load()
    f0 = frames[0].split()[3].load()
    W, H = frames[0].size
    melhor, best = (0, 0), -1
    for dy in range(-(H - 40) - 4, 5):
        for dx in range(-(W - 40) - 4, 5):
            s = 0
            for y in range(0, 40, 2):
                for x in range(0, 40, 2):
                    sx, sy = x - dx, y - dy
                    if 0 <= sx < W and 0 <= sy < H and ra[x, y] > 0 and f0[sx, sy] > 0:
                        s += 1
            if s > best:
                best, melhor = s, (dx, dy)
    dx, dy = melhor
    out = []
    for f in frames:
        c = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
        c.paste(f, (dx, dy), f)
        out.append(c)
    return out


def sabugo():
    mon = p(RAIZ, "assets", "residuos", "monstros_pixellab")
    orig = p(mon, "originais")
    os.makedirs(orig, exist_ok=True)
    for d in ("south", "east", "north", "west"):
        src = p(mon, "sabugo_milho_%s.png" % d)
        if os.path.exists(src) and not os.path.exists(p(orig, "sabugo_milho_v1_%s.png" % d)):
            shutil.copy(src, p(orig, "sabugo_milho_v1_%s.png" % d))
    for d in ("sul", "leste", "norte"):
        src = p(mon, "sabugo_milho_andar_%s_frames.png" % d)
        if os.path.exists(src) and not os.path.exists(p(orig, "sabugo_milho_v1_andar_%s_frames.png" % d)):
            shutil.copy(src, p(orig, "sabugo_milho_v1_andar_%s_frames.png" % d))
    rot = {}
    for d in ("south", "east", "north", "west"):
        im = abrir(p(BRUTOS5, "sabugo_v2_%s.png" % d))
        im.save(p(mon, "sabugo_milho_%s.png" % d))
        rot[d] = im
    for en, pt in (("south", "sul"), ("east", "leste"), ("north", "norte")):
        fr = [abrir(p(BRUTOS5, "sabugo_v2_andar_%s_%d.png" % (en, i))) for i in range(4)]
        fr = alinhar_40(fr, rot[en])
        g = Image.new("RGBA", (80, 80), (0, 0, 0, 0))
        for i, f in enumerate(fr):
            g.paste(f, ((i % 2) * 40, (i // 2) * 40))
        g.save(p(mon, "sabugo_milho_andar_%s_frames.png" % pt))


# ---------------------------------------------------------------- itens e garça
def itens_e_garca(aspirador_escolhido):
    itens = p(RAIZ, "assets", "itens")
    ant = p(RAIZ, "docs", "arte", "antigos", "assets", "itens", "v3")
    os.makedirs(ant, exist_ok=True)
    for nome, bruto in (("aspirador", aspirador_escolhido), ("pimenta", "pimenta"),
                        ("chinelo", "chinelo"), ("peneira", "peneira")):
        if not os.path.exists(p(ant, nome + ".png")):
            shutil.copy(p(itens, nome + ".png"), p(ant, nome + ".png"))
        shutil.copy(p(BRUTOS5, bruto + ".png"), p(itens, nome + ".png"))
    pets = p(RAIZ, "assets", "pets", "pixellab")
    antp = p(RAIZ, "docs", "arte", "antigos", "assets", "pets", "pixellab")
    os.makedirs(antp, exist_ok=True)
    for d in ("south", "east"):
        if not os.path.exists(p(antp, "garca_%s.png" % d)):
            shutil.copy(p(pets, "garca_%s.png" % d), p(antp, "garca_%s.png" % d))
        shutil.copy(p(BRUTOS5, "garca_v2_%s.png" % d), p(pets, "garca_%s.png" % d))


if __name__ == "__main__":
    import sys
    passos = sys.argv[1:] or ["tiles", "letreiro", "piso", "quadra", "poste", "rede", "mapa", "ciclistas"]
    if "tiles" in passos:
        tiles()
    if "letreiro" in passos:
        print("letreiro_3d", letreiro_3d())
    if "piso" in passos:
        print("marica_piso", marica_piso())
    if "quadra" in passos:
        print("quadra", quadra())
    if "poste" in passos:
        poste()
    if "rede" in passos:
        rede()
    if "mapa" in passos:
        print("mapa", animacoes_mapa())
    if "ciclistas" in passos:
        print("ciclistas", ciclistas())
    if "sabugo" in passos:
        sabugo()
    if "itens" in passos:
        itens_e_garca(os.environ.get("ASPIRADOR", "aspirador2"))
