"""Evoluções de arma (ESCOPO §5, Etapa 1.5): mangueira de pressão, furacão de
vassouras e rede de arrasto. Mais o ícone com moldura dourada e a carta de evolução.

Mesma técnica e mesma regra de cor de armas.py:
  - o sprite "de item" (32×32) tem cores reais (mangueira de borracha, madeira,
    corda), para o grupo reconhecer na carta;
  - as animações de ataque (jato contínuo, redemoinho, rede grande) são
    BRANCAS/cinza claro, porque o Godot pinta com `modulate` na cor ATIVA:
    a evolução continua mostrando a decisão de cor do jogador.
  - tudo que aponta (jato contínuo) aponta para a DIREITA.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-22.
"""
import math
from PIL import Image, ImageDraw
from base import R, TRANSP, hexcor, matriz_para_imagem, rampa
from armas import por_formula, _local, T, C, A, CONTORNO_ICONE

# borracha da mangueira (azul-petróleo: não é cor de lixeira) e latão do bico
R["borracha"] = rampa("#0f3438", "#22686c", "#2f8a8c", "#5cb8b2", "#a8e6dc")
R["latao"] = rampa("#4a3208", "#a87a1e", "#d6a73c", "#efcf76", "#fff2c0")
CINZA_CONTORNO = hexcor("#8c99a8")  # contorno das animações brancas (igual ao jato)


# ============================ MANGUEIRA DE PRESSÃO ============================

def mangueira():
    """32×32: mangueira enrolada (duas voltas) e a pistola de pressão apontando
    para a direita, com gatilho laranja de gari."""
    cx, cy = 12.5, 18.5

    def f(x, y):
        px, py = x + 0.5, y + 0.5
        # pistola: corpo de alumínio, bico de latão, gatilho
        if 19 <= px <= 28 and 9 <= py <= 12.5:
            return "a" if py < 10.5 else "A"
        if 28 < px <= 31 and 9.5 <= py <= 12:
            return "b"
        if 20 <= px <= 23 and 12.5 < py <= 17:
            return "g" if px < 21.6 else "G"
        # pedaço de mangueira subindo do rolo até a pistola
        if 17 <= px <= 20 and 10 <= py <= 17:
            return "L" if px < 18.5 else "H"
        dx, dy = (px - cx) / 11, (py - cy) / 9
        d = math.hypot(dx, dy)
        ang = math.atan2(dy, dx)
        luz = math.cos(ang + math.radians(135))  # luz vem de cima/esquerda
        for r0, r1 in ((0.72, 1.0), (0.32, 0.6)):  # duas voltas do rolo
            if r0 <= d <= r1:
                meio = (r0 + r1) / 2
                if luz > 0.45 and d < meio:
                    return "W"
                if luz > 0.1:
                    return "L"
                if luz < -0.55:
                    return "h"
                return "H"
        return "."
    sprite = matriz_para_imagem(por_formula(31, 29, f), {
        "H": T("borracha", 2), "h": T("borracha", 1), "L": T("borracha", 3), "W": T("borracha", 4),
        "a": T("aluminio", 3), "A": T("aluminio", 2), "b": T("latao", 2),
        "g": T("laranja_gari", 2), "G": T("laranja_gari", 1),
    })
    q = Image.new("RGBA", (32, 32), TRANSP)
    q.alpha_composite(sprite.crop((0, 0, 32, 31)), (0, 1))
    # três gotinhas saindo do bico (sem contorno)
    for x, y, a in ((30, 7, 220), (31, 14, 180), (29, 15, 140)):
        q.putpixel((x, y), (214, 240, 250, a))
    return q


def mangueira_jato_anim():
    """4 quadros 32×16, BRANCOS, apontando para a direita.
    É um trecho de jato contínuo que se repete (período de 16 px na horizontal):
    o código pode esticar o nó ou repetir o trecho ao longo do alcance. A cada
    quadro a ondulação anda 4 px, então a água parece correr para a frente."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (32, 16), TRANSP)
        px = q.load()
        for x in range(32):
            fase = 2 * math.pi * (x - 4 * k) / 16
            meia = 3.2 + 0.9 * math.sin(fase)          # espessura que pulsa
            centro = 7.5 + 0.6 * math.sin(fase * 0.5 + 1)
            for y in range(16):
                dy = (y + 0.5) - centro
                if abs(dy) > meia:
                    continue
                borda = meia - abs(dy)
                if borda < 1.0:
                    cor = (206, 217, 228, 205)              # borda translúcida
                elif dy < -meia + 2.2:
                    cor = (255, 255, 255, 255)              # luz em cima
                elif dy > meia - 2.0:
                    cor = (220, 229, 237, 240)              # sombra clara embaixo
                else:
                    cor = (242, 246, 250, 250)
                px[x, y] = cor
            # risco de brilho correndo dentro do jato
            if (x - 4 * k) % 16 in (2, 3, 4):
                yb = int(centro - 1)
                px[x, yb] = (255, 255, 255, 255)
        # gotículas soltas acima e abaixo (andam junto com a água)
        for gx, gy in ((6, 1), (13, 14), (1, 13), (10, 2)):
            for rep in (0, 16):
                xx = (gx + 4 * k + rep) % 32
                px[xx, gy] = (236, 242, 247, 210)
        quadros.append(q)
    return quadros


# ============================ FURACÃO DE VASSOURAS ============================

def _vassoura_local(u, v, escala=1.0):
    """Caractere de uma vassoura pequena em coordenadas locais (u ao longo do cabo,
    cabo em u > 0, cerdas em u < 0). None = fora da vassoura."""
    s = escala
    if 0 <= u <= 7 * s and abs(v) <= 0.75:
        return "H" if v < 0 else "h"
    if -1.6 * s <= u < 0 and abs(v) <= 2.2 * s:
        return "c"
    if -6.5 * s <= u < -1.6 * s:
        abre = 2.2 * s + (-1.6 * s - u) * 0.35
        if abs(v) <= abre:
            return "P" if int(math.floor(v + 0.5)) % 2 else "p"
    return None


def _espiral(x, y, cx, cy, giro, braços=3, r_max=14.0):
    """Verdadeiro se (x, y) cai num braço da espiral de vento."""
    dx, dy = x - cx, y - cy
    r = math.hypot(dx, dy)
    if r < 1.5 or r > r_max:
        return False
    ang = math.atan2(dy, dx) - giro
    # espiral de Arquimedes: o braço gira com o raio
    t = (ang + r * 0.28) * braços / (2 * math.pi)
    return abs(t - round(t)) < 0.09 + 0.04 * (1 - r / r_max)


def furacao():
    """32×32: três vassouras de gari girando em volta de um redemoinho de vento."""
    cx, cy = 16, 16
    vassouras = []
    for i in range(3):
        a = math.radians(-90 + i * 120)
        bx, by = cx + math.cos(a) * 8.5, cy + math.sin(a) * 8.5
        vassouras.append((bx, by, a + math.pi / 2))  # tangente: cabo seguindo o giro

    def f(x, y):
        px, py = x + 0.5, y + 0.5
        for bx, by, ang in vassouras:
            u, v = _local(px, py, bx, by, ang)
            c = _vassoura_local(u + 1.5, v, 1.0)
            if c:
                return c
        if _espiral(px, py, cx, cy, 0.0, 3, 14.5):
            return "w" if math.hypot(px - cx, py - cy) < 9 else "W"
        if math.hypot(px - cx, py - cy) <= 2.2:
            return "o"
        return "."
    sprite = matriz_para_imagem(por_formula(32, 32, f), {
        "H": T("madeira", 3), "h": T("madeira", 1), "c": T("laranja_gari", 2),
        "P": T("piacava", 3), "p": T("piacava", 1),
        "w": C("#d8f1f6"), "W": C("#a9d9e6"), "o": C("#ffffff"),
    }, sem_contorno=("W",))
    return sprite.crop((1, 1, 33, 33))


def furacao_anim():
    """4 quadros 64×64, BRANCOS/cinza claro: redemoinho de vento com 3 vassouras.
    Como a figura tem simetria de 3 (120°), girar 30° por quadro fecha o ciclo
    em 4 quadros sem "pulo"."""
    quadros = []
    cx, cy = 32, 32
    for k in range(4):
        giro = math.radians(30 * k)
        vassouras = []
        for i in range(3):
            a = giro + math.radians(-90 + i * 120)
            vassouras.append((cx + math.cos(a) * 17, cy + math.sin(a) * 17, a + math.pi / 2))

        def f(x, y):
            px, py = x + 0.5, y + 0.5
            for bx, by, ang in vassouras:
                u, v = _local(px, py, bx, by, ang)
                c = _vassoura_local(u + 2.5, v, 1.6)
                if c:
                    return c
            r = math.hypot(px - cx, py - cy)
            if _espiral(px, py, cx, cy, giro, 3, 25):
                return "e" if r < 18 else "E"
            if r <= 3.5:
                return "o"
            if r <= 30 and (int(r * 3 + k * 2) % 9 == 0) and ((x * 7 + y * 3) % 5 == 0):
                return "z"  # poeira/areia levantada no redemoinho
            return "."
        q = matriz_para_imagem(por_formula(62, 62, f), {
            "H": C("#e8edf2"), "h": C("#c4ced8"), "c": C("#ffffff"),
            "P": C("#f4f7fa"), "p": C("#d6dee6"),
            "e": A("#ffffff", 200), "E": A("#eef3f7", 130), "o": A("#ffffff", 230),
            "z": A("#ffffff", 150),
        }, contorno=CINZA_CONTORNO, sem_contorno=("e", "E", "o", "z"))
        quadros.append(q)
    return quadros


# =============================== REDE DE ARRASTO ===============================

def rede_arrasto():
    """32×32: rede de arrasto em funil (boca com boias laranja à esquerda,
    cordas de puxar, saco do fundo amarrado à direita)."""
    def meia_altura(px):
        t = (px - 7) / 20
        return 11.5 * (1 - t) + 3.0 * t

    def f(x, y):
        px, py = x + 0.5, y + 0.5
        # cordas de puxar: da boca até o canto esquerdo
        for sinal in (-1, 1):
            yy = 16 + sinal * (11.5 - (7 - px) * 1.5)
            if 0 <= px < 7 and abs(py - yy) < 0.75 and abs(py - 16) > 1:
                return "r"
        # nó do saco (ponta direita)
        if 27 <= px <= 30 and abs(py - 16) <= 1.8:
            return "R"
        if 7 <= px < 27:
            h = meia_altura(px)
            if abs(py - 16) <= h:
                if px < 8.6:
                    return "B" if int(py) % 4 in (0, 1) else "R"   # tralha de boias
                if abs(py - 16) > h - 1.0:
                    return "R"
                if (x + y) % 3 == 0 or (x - y) % 3 == 0:
                    return "m" if py < 16 else "n"
                return "o"
        return "."
    sprite = matriz_para_imagem(por_formula(31, 30, f), {
        "R": T("corda", 1), "m": T("corda", 3), "n": T("corda", 2), "o": A("#6e5634", 200),
        "r": T("corda", 2), "B": C("#f2a65a"),
    })
    q = Image.new("RGBA", (32, 32), TRANSP)
    q.alpha_composite(sprite.crop((0, 0, 32, 32)), (0, 0))
    return q


def rede_arrasto_anim():
    """4 quadros 96×96, BRANCOS: rede grande aberta (teia de cordas radiais e
    anéis) com boias na borda. Os anéis andam para DENTRO a cada quadro:
    é a rede puxando os itens da cor ativa para o centro."""
    quadros = []
    cx, cy = 48, 48
    raio = 45
    passo_anel = 7.0
    for k in range(4):
        q = Image.new("RGBA", (96, 96), TRANSP)
        px = q.load()
        desloc = k * passo_anel / 4
        for y in range(96):
            for x in range(96):
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                r = math.hypot(dx, dy)
                ang = math.atan2(dy, dx)
                borda = raio + math.sin(ang * 9 + k * math.pi / 2) * 0.8
                if r > borda:
                    continue
                if r > borda - 2:
                    px[x, y] = (255, 255, 255, 250)                 # tralha (borda)
                    continue
                # anéis concêntricos que encolhem com o tempo
                anel = (r + desloc) % passo_anel
                radial = (math.degrees(ang) + 360) % 20
                # os fios radiais engrossam perto da borda (perspectiva da rede esticada)
                larg_radial = 1.6 * (20 / max(r, 1)) * (0.6 + r / raio)
                if anel < 1.1:
                    tom = 255 if r > 14 else 238
                    px[x, y] = (tom, tom, tom, 235)
                elif radial < larg_radial or radial > 20 - larg_radial * 0.2:
                    px[x, y] = (232, 238, 244, 220)
                else:
                    px[x, y] = (255, 255, 255, 26 + int(20 * (1 - r / raio)))
        d = ImageDraw.Draw(q)
        # boias na borda (seguem paradas: quem anda é a malha)
        for i in range(12):
            a = i * 2 * math.pi / 12
            bx, by = cx + math.cos(a) * (raio - 1), cy + math.sin(a) * (raio - 1)
            d.ellipse([bx - 2, by - 2, bx + 1, by + 1], fill=(250, 252, 255, 255), outline=(170, 182, 196, 255))
        # nó central
        d.ellipse([cx - 3, cy - 3, cx + 2, cy + 2], fill=(255, 255, 255, 255), outline=(170, 182, 196, 255))
        quadros.append(q)
    return quadros


# ===================== ÍCONES 16×16 COM MOLDURA DOURADA =====================

OURO = ("#8a6510", "#e9b830", "#fff0a0")  # escuro, base, luz

ICONES_EVOLUCAO = {
    "mangueira": ([
        "..hhhh....",
        ".hLLLHh...",
        "hLh..hHhaa",
        "hL.hh.Haab",
        "hL.hL.Hag.",
        "hHh..hHh..",
        ".hHHHHh...",
        "..hhhh....",
    ], {"h": T("borracha", 1), "H": T("borracha", 2), "L": T("borracha", 3),
        "a": T("aluminio", 3), "b": T("latao", 3), "g": T("laranja_gari", 2)}),
    "furacao": ([
        "...wwwww..",
        ".ww....ww.",
        "w...www..w",
        "w..w...w.H",
        "w..w.o.wH.",
        ".w..ww.H..",
        "..w...cc..",
        "...wwPpP..",
        "....PpPp..",
        ".....p.p..",
    ], {"w": C("#bfe6f0"), "o": C("#ffffff"), "H": T("madeira", 2), "c": T("laranja_gari", 2),
        "P": T("piacava", 3), "p": T("piacava", 1)}),
    "rede_arrasto": ([
        "r.........",
        ".rBm......",
        "..Bmmm....",
        "..Rm.mmm..",
        "..Bmmm.mmR",
        "..Rm.mmm..",
        "..Bmmm....",
        ".rBm......",
        "r.........",
    ], {"r": T("corda", 2), "R": T("corda", 1), "m": T("corda", 3), "B": C("#f2a65a")}),
}


def icone_evolucao(id_):
    """16×16: moldura dourada (é o que diz "evoluída") com o desenho no meio."""
    esc, base, luz = (hexcor(c) for c in OURO)
    q = Image.new("RGBA", (16, 16), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 15, 15], 3, fill=esc)
    d.rounded_rectangle([1, 1, 14, 14], 2, fill=base)
    d.rectangle([2, 2, 13, 13], fill=hexcor("#3b2f4a"))
    d.line([3, 1, 12, 1], fill=luz)
    d.line([1, 3, 1, 12], fill=luz)
    for p in ((1, 1), (14, 14)):
        q.putpixel(p, (255, 255, 255, 255))
    linhas, pal = ICONES_EVOLUCAO[id_]
    s = matriz_para_imagem(linhas, pal, contorno=CONTORNO_ICONE)
    s = s.crop(s.getbbox())
    q.alpha_composite(s, (2 + (12 - s.width) // 2, 2 + (12 - s.height) // 2))
    return q


# ============================== CARTA DE EVOLUÇÃO ==============================

def carta_evolucao():
    """48×64, mesmo formato das cartas comum/rara/épica, em ouro, com raios no
    topo, brilhos e três gemas douradas embaixo. Raridade só visual."""
    esc, base, luz = (hexcor(c) for c in OURO)
    q = Image.new("RGBA", (48, 64), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 47, 63], 6, fill=esc)
    d.rounded_rectangle([1, 1, 46, 61], 5, fill=base)
    # friso interno mais claro (moldura dupla = "mais valiosa" que a épica)
    d.rounded_rectangle([2, 2, 45, 60], 4, outline=luz)
    d.rounded_rectangle([4, 4, 43, 58], 3, fill=hexcor("#fff8e6"))
    # janela do ícone com raios de sol saindo do centro (desenhados numa camada
    # à parte e recortados pela janela, para não vazarem para o resto da carta)
    d.rounded_rectangle([7, 7, 40, 30], 2, fill=hexcor("#ffe9a6"))
    raios = Image.new("RGBA", q.size, TRANSP)
    dr = ImageDraw.Draw(raios)
    cx, cy = 23.5, 18.5
    for i in range(0, 12, 2):
        a = i * math.pi / 6
        p1 = (cx + math.cos(a - 0.14) * 30, cy + math.sin(a - 0.14) * 30)
        p2 = (cx + math.cos(a + 0.14) * 30, cy + math.sin(a + 0.14) * 30)
        dr.polygon([(cx, cy), p1, p2], fill=hexcor("#fff6d6"))
    mascara = Image.new("L", q.size, 0)
    ImageDraw.Draw(mascara).rounded_rectangle([8, 8, 39, 29], 2, fill=255)
    q.paste(raios, (0, 0), Image.composite(raios.split()[3], mascara, mascara).point(lambda v: v))
    d.rounded_rectangle([7, 7, 40, 30], 2, outline=hexcor("#f3d36b"))
    d.line([3, 2, 40, 2], fill=(255, 255, 255, 255))
    # brilhos em cruz nos cantos
    for bx, by in ((5, 5), (42, 5), (5, 57), (42, 57)):
        for ox, oy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            q.putpixel((bx + ox, by + oy), (255, 255, 255, 255 if (ox, oy) == (0, 0) else 200))
    # três gemas douradas no rodapé (a épica tem amarelas; aqui são maiores e com brilho)
    for gx in (12, 24, 36):
        d.polygon([(gx, 58), (gx + 3, 61), (gx, 64), (gx - 3, 61)], fill=hexcor("#fff0a0"))
        d.polygon([(gx, 59), (gx + 2, 61), (gx, 63), (gx - 2, 61)], fill=hexcor("#e9b830"))
        q.putpixel((gx - 1, 60), (255, 255, 255, 255))
    return q
