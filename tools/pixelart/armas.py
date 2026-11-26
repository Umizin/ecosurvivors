"""Armas, efeito de contaminação, ícones de carta e o inimigo forte (saco misturado).

Mesma técnica do resto do pacote: cada sprite é uma matriz de caracteres
(1 caractere = 1 pixel) + paleta, com contorno automático (base.py).
Formas em diagonal (vassoura, pá) são montadas por fórmula, em coordenadas
"ao longo do cabo" (u) e "atravessando o cabo" (v): escrever uma diagonal
à mão sempre sai torta.

Regra de cor (ESCOPO §3 e §6): o jato, a rede aberta e a onda são BRANCOS
(tons de cinza claro) porque o Godot pinta com `modulate` na cor ATIVA.
Assim a arma mostra a decisão de cor do jogador, e o sprite não precisa de
uma versão por lixeira. Vassoura, pá, drone e rede em voo têm cores reais
(madeira, piaçava, metal), sem cor saturada de lixeira.

Orientação: tudo que "aponta" (jato) aponta para a DIREITA (rotação 0 no Godot).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
import math
from PIL import Image, ImageDraw
from base import R, TRANSP, hexcor, matriz_para_imagem, rampa, montar_no_quadro

M = lambda r, modo: ("m", r, modo)
T = lambda r, i: ("t", r, i)
C = lambda h: ("c", h)
A = lambda h, a: ("a", h, a)

# rampas novas (madeira de cabo, piaçava da vassoura de gari, saco de lixo preto, palha)
R["madeira"] = rampa("#3e2414", "#8a5a32", "#b07a46", "#cf9c62", "#ecc48e")
R["piacava"] = rampa("#3a2210", "#6e4320", "#8f5c2c", "#b07c42", "#d2a46a")
R["saco"] = rampa("#0e0f16", "#22242f", "#343846", "#535a70", "#8d97b4")
R["corda"] = rampa("#4a3418", "#a98552", "#cdb07a", "#e6d4a4", "#fbf1d2")
R["laranja_gari"] = rampa("#5a2208", "#c55a1c", "#ee7f32", "#f8a85c", "#ffd4a0")

CONTORNO_ICONE = hexcor("#2a1c2e")  # mesmo contorno do protagonista e da UI


def por_formula(w, h, f):
    """Monta a matriz de caracteres chamando f(x, y) -> caractere ('.' = vazio)."""
    return ["".join(f(x, y) for x in range(w)) for y in range(h)]


def _quadro(sprite, tam=32, dx=0, dy=0):
    """Centraliza o sprite num quadro tam×tam (sem sombra: arma voando)."""
    q = Image.new("RGBA", (tam, tam) if isinstance(tam, int) else tam, TRANSP)
    W, H = q.size
    q.alpha_composite(sprite, ((W - sprite.width) // 2 + dx, (H - sprite.height) // 2 + dy))
    return q


# =============================== JATO ===============================

def jato_projetil():
    """Gota/jato de água 16×16 apontando para a direita, em branco e cinzas claros
    (o Godot tinge com a cor ativa). Cabeça redonda + cauda afinando + gotículas."""
    def f(x, y):
        cabeca = (x - 9.5) ** 2 + (y - 6) ** 2 <= 11
        cauda = 1 <= x <= 9 and abs(y - 6) <= (x - 0.5) * 3.2 / 9
        if not (cabeca or cauda):
            return "."
        if y >= 8 or (x >= 11 and y >= 7):
            return "s"      # lado de baixo: sombra clara
        if (x, y) in ((9, 4), (10, 4), (8, 5)):
            return "w"      # reflexo
        if y <= 4 and x < 9:
            return "l"
        return "b"
    sprite = matriz_para_imagem(por_formula(14, 12, f), {
        "b": C("#eef3f7"), "l": C("#ffffff"), "w": C("#ffffff"), "s": C("#c6d0da"),
    }, contorno=hexcor("#8c99a8"))
    q = _quadro(sprite, 16, dx=1)
    # gotículas soltas atrás do jato (sem contorno: parecem respingo)
    for x, y, a in ((1, 6, 230), (0, 9, 160), (2, 10, 200)):
        q.putpixel((x, y), (235, 241, 246, a))
    return q


# ============================== VASSOURA ==============================

def _local(x, y, cx, cy, ang):
    """Coordenadas no referencial do objeto: u ao longo do cabo, v atravessando."""
    dx, dy = x - cx, y - cy
    c, s = math.cos(ang), math.sin(ang)
    return dx * c + dy * s, -dx * s + dy * c


def vassoura():
    """Vassoura de gari (cabo de madeira, cinta laranja, piaçava) na diagonal 45°.
    Diagonal porque ela orbita o jogador: girando, a silhueta continua legível."""
    ang = math.radians(-45)  # cabo subindo para a direita
    def f(x, y):
        u, v = _local(x + 0.5, y + 0.5, 15, 16, ang)
        if 0 <= u <= 15 and abs(v) <= 1.0:          # cabo
            return "H" if v < 0 else "h"
        if -3.5 <= u < 0 and abs(v) <= 4.2:          # cinta (base da cabeça)
            return "c" if u > -1.5 else "C"
        if -13 <= u < -3.5:                          # cerdas abrindo em leque
            abre = 4.2 + (-3.5 - u) * 0.38
            if abs(v) <= abre:
                if u < -12 and (int(v * 2) % 2):     # pontas irregulares
                    return "."
                lis = int(math.floor(v + 0.5)) % 2
                if u > -6:
                    return "P" if lis else "p"
                return "Q" if lis else "q"
        return "."
    sprite = matriz_para_imagem(por_formula(32, 32, f), {
        "H": T("madeira", 3), "h": T("madeira", 1),
        "C": T("laranja_gari", 2), "c": T("laranja_gari", 3),
        "P": T("piacava", 2), "p": T("piacava", 1), "Q": T("piacava", 3), "q": T("piacava", 2),
    })
    return sprite.crop((1, 1, 33, 33))


# ================================ REDE ================================

def rede_voo():
    """Rede de coleta enrolada, voando: bolo de malha de corda com boias e
    chumbinhos, e a corda de arremesso arrastando atrás (riscos de velocidade)."""
    def f(x, y):
        dx, dy = x - 19, y - 13
        d = (dx * dx / 90 + dy * dy / 64)
        if d <= 1:
            if d > 0.78:
                return "R"                            # borda (tralha)
            if (x + y) % 4 == 0 or (x - y) % 4 == 0:
                return "m" if dy < 2 else "n"         # fios da malha
            return "o"                                # miolo (camadas da rede)
        # corda de arremesso: curva saindo do bolo para baixo/esquerda
        for k in range(14):
            t = k / 13
            cx = 10 - 9 * t
            cy = 18 + 9 * t * t
            if abs(x - cx) < 0.8 and abs(y - cy) < 0.8:
                return "r"
        return "."
    sprite = matriz_para_imagem(por_formula(30, 28, f), {
        "R": M("corda", "cilh"), "m": T("corda", 3), "n": T("corda", 2),
        "o": A("#6e5634", 210), "r": T("corda", 2),
    })
    q = _quadro(sprite)
    d = ImageDraw.Draw(q)
    # boias (cortiça laranja-clara) e chumbinhos (cinza) presos na borda
    for bx, by in ((12, 7), (22, 4), (27, 11)):
        d.rectangle([bx, by, bx + 2, by + 1], fill=hexcor("#f2a65a"))
        d.point((bx, by), fill=hexcor("#ffd29a"))
    for bx, by in ((15, 21), (21, 22), (26, 19)):
        d.rectangle([bx, by, bx + 1, by + 1], fill=hexcor("#7d8590"))
    # riscos de velocidade (brancos translúcidos)
    for y0, x0, n in ((6, 2, 5), (10, 0, 4), (14, 3, 3)):
        d.line([x0, y0, x0 + n, y0], fill=(255, 255, 255, 150))
    return q


def rede_impacto_anim():
    """4 quadros 64×64, BRANCOS: a rede se abre, cai e assenta numa área circular.
    O círculo final mostra a área de efeito (o Godot tinge com a cor ativa)."""
    quadros = []
    # (raio, achatamento, alfa da malha, alfa do preenchimento)
    etapas = ((9, 0.75, 255, 0), (19, 0.85, 245, 25), (28, 1.0, 235, 45), (29, 1.0, 140, 30))
    for k, (raio, ach, alfa, preench) in enumerate(etapas):
        q = Image.new("RGBA", (64, 64), TRANSP)
        px = q.load()
        cx, cy = 32, 32
        passo = 4 if k == 0 else 5
        for y in range(64):
            for x in range(64):
                dx, dy = (x - cx), (y - cy) / ach
                d = math.hypot(dx, dy)
                # borda ondulada enquanto abre (rede ainda não esticou)
                borda = raio + (math.sin(math.atan2(dy, dx) * 7 + k) * (2 if k < 2 else 0.6))
                if d > borda:
                    continue
                if d > borda - 1.5:
                    px[x, y] = (255, 255, 255, alfa)            # tralha (borda)
                elif (x + y) % passo == 0 or (x - y) % passo == 0:
                    tom = 255 if (x + y) % (passo * 2) == 0 else 228
                    px[x, y] = (tom, tom, tom, alfa)            # malha
                elif preench:
                    px[x, y] = (255, 255, 255, preench)
        # chumbinhos na borda (pesos que fazem a rede cair aberta)
        for i in range(10):
            a = i * 2 * math.pi / 10 + k * 0.15
            bx = int(round(cx + math.cos(a) * (raio - 0.5)))
            by = int(round(cy + math.sin(a) * (raio - 0.5) * ach))
            for ox, oy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                if 0 <= bx + ox < 64 and 0 <= by + oy < 64:
                    px[bx + ox, by + oy] = (196, 204, 214, max(alfa, 160))
        if k == 3:  # poeira de areia assentando: pontinhos soltos fora da borda
            for i in range(12):
                a = i * 2 * math.pi / 12 + 0.3
                bx, by = int(cx + math.cos(a) * 31), int(cy + math.sin(a) * 31)
                if 0 <= bx < 64 and 0 <= by < 64:
                    px[bx, by] = (255, 255, 255, 120)
        quadros.append(q)
    return quadros


# ============================ ETAPA 2: PÁ ============================

def pa():
    """Pá de lixo de gari (chapa de metal com borda virada + cabo de madeira
    com pega laranja). Diagonal, porque é arremessada girando (bumerangue)."""
    ang = math.radians(-45)
    def f(x, y):
        u, v = _local(x + 0.5, y + 0.5, 17, 15, ang)
        if 10 <= u <= 14 and abs(v) <= 1.3:
            return "g"                               # pega emborrachada
        if 0 <= u < 10 and abs(v) <= 1.0:
            return "H" if v < 0 else "h"             # cabo
        if -14 <= u < 0 and abs(v) <= 7.5:           # chapa da pá
            if u >= -1.5:
                return "B"                           # parede de trás (dobra)
            if abs(v) >= 6.5:
                return "L" if v < 0 else "l"         # abas laterais
            if u < -12.5:
                return "F"                           # boca da pá (fio)
            if (int(u) % 4 == 0) and abs(v) < 5:
                return "k"                           # vincos da chapa
            return "P"
        return "."
    sprite = matriz_para_imagem(por_formula(32, 32, f), {
        "H": T("madeira", 3), "h": T("madeira", 1),
        "g": T("laranja_gari", 2), "B": T("aluminio", 1), "L": T("aluminio", 4),
        "l": T("aluminio", 1), "F": T("aluminio", 4), "k": T("aluminio", 2),
        "P": M("aluminio", "plano"),
    })
    return sprite.crop((1, 1, 33, 33))


# =========================== ETAPA 2: DRONE ===========================

DRONE_CORPO = [
    "...aa..........aa...",
    "...aaa........aaa...",
    "....aaa......aaa....",
    ".....aaaWWWWaaa.....",
    "......WWWWWWWW......",
    "......WttttttW......",
    "......WtLWWLtW......",
    "......WWWWWWWW......",
    "......WWccccWW......",
    "......WttttttW......",
    ".....aaaWWWWaaa.....",
    "....aaa..kk..aaa....",
    "...aaa...kk...aaa...",
    "...aa..........aa...",
]


def _drone_quadro(fase):
    corpo = matriz_para_imagem(DRONE_CORPO, {
        "a": T("cinza", 2), "W": M("branco", "plano"), "t": T("teal", 2),
        "L": C("#fff4b0"), "c": T("tinta", 1), "k": T("cinza", 1),
    })
    q = Image.new("RGBA", (32, 32), TRANSP)
    # sombra no chão (o drone voa: sombra pequena e afastada)
    d0 = ImageDraw.Draw(q)
    d0.ellipse([10, 27, 22, 30], fill=(70, 48, 60, 70))
    q.alpha_composite(corpo, (6, 6))
    d = ImageDraw.Draw(q)
    # 4 hélices: disco de borrão translúcido + pá em ângulo diferente a cada quadro
    for hx, hy in ((9, 8), (23, 8), (9, 21), (23, 21)):
        d.ellipse([hx - 5, hy - 4, hx + 5, hy + 4], fill=(230, 238, 245, 70))
        if fase == 0:
            d.line([hx - 5, hy, hx + 5, hy], fill=hexcor("#3a3f4c"))
        else:
            d.line([hx - 3, hy - 3, hx + 3, hy + 3], fill=hexcor("#3a3f4c"))
        d.point((hx, hy), fill=hexcor("#c9d2dc"))
    return q


def drone():
    return _drone_quadro(0)


def drone_anim():
    return [_drone_quadro(0), _drone_quadro(1)]


# ============================ ETAPA 2: ONDA ============================

def onda_anim():
    """4 quadros 64×32, BRANCOS: a crista da onda avançando para a direita com
    espuma e respingos. O corpo é translúcido para a areia aparecer embaixo."""
    quadros = []
    for k in range(4):
        q = Image.new("RGBA", (64, 32), TRANSP)
        px = q.load()
        fase = k * math.pi / 2
        for x in range(64):
            t = x / 63
            # topo sobe em direção à frente da onda (direita)
            topo = 26 - 15 * t ** 1.6 + math.sin(x * 0.35 + fase) * 1.2
            for y in range(32):
                if y < topo or y > 29:
                    continue
                prof = y - topo
                if prof < 1.5:
                    cor = (255, 255, 255, 255)                     # espuma da crista
                elif prof < 3 and (x + y + k) % 3:
                    cor = (240, 245, 249, 240)
                elif y > 27:
                    cor = (205, 216, 226, 120)                     # base se desfazendo
                else:
                    cor = (222, 231, 239, 185)                     # corpo translúcido
                px[x, y] = cor
        # lábio enrolando na frente (arco de espuma) + sombra embaixo dele
        d = ImageDraw.Draw(q)
        lx = 52 + (k % 2)
        d.arc([lx - 6, 6, lx + 8, 20], 200, 360, fill=(255, 255, 255, 255), width=2)
        d.arc([lx - 4, 10, lx + 6, 22], 200, 330, fill=(170, 186, 200, 200), width=1)
        # respingos que mudam a cada quadro
        for i in range(6):
            sx = 30 + (i * 7 + k * 5) % 32
            sy = 4 + (i * 5 + k * 3) % 8
            if 0 <= sx < 64:
                px[sx, sy] = (255, 255, 255, 220)
        # linhas de espuma no corpo (correm para a esquerda)
        for i in range(3):
            fx = (i * 21 + k * 6) % 56
            for j in range(5):
                xx = fx + j
                yy = int(26 - 15 * (xx / 63) ** 1.6) + 5
                if 0 <= xx < 64 and yy < 30:
                    px[xx, yy] = (255, 255, 255, 230)
        quadros.append(q)
    return quadros


# =========================== CONTAMINAÇÃO ===========================

def contaminado_overlay():
    """Gosma cinza-esverdeada semitransparente, escorrendo, para sobrepor ao item
    contaminado (cor errada vira rejeito, ESCOPO §3). Cinza-esverdeado e fosco de
    propósito: não pode parecer nenhuma das 6 cores de lixeira."""
    esc, base, luz, bri = (hexcor(c) for c in ("#3c4634", "#68765a", "#8c9a78", "#c4cfac"))
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    A_ = 175
    # respingo achatado e torto em cima do item (elipses baixas = borda irregular)
    for bx, by, rx, ry in ((14, 10, 9, 3), (8, 12, 5, 3), (21, 12, 6, 3), (17, 8, 4, 2),
                           (26, 10, 2, 2), (4, 11, 2, 1), (12, 14, 4, 2)):
        d.ellipse([bx - rx, by - ry, bx + rx, by + ry], fill=base[:3] + (A_,))
    # escorridos de comprimentos e larguras diferentes, com gota na ponta
    for gx, larg, comp in ((6, 1, 4), (11, 2, 10), (19, 1, 6), (23, 2, 8)):
        d.rectangle([gx, 13, gx + larg - 1, 13 + comp], fill=base[:3] + (A_,))
        d.ellipse([gx - 1, 12 + comp, gx + larg, 14 + comp + (larg > 1)], fill=base[:3] + (A_,))
    # poça no chão, onde a gosma pingou (ancora o efeito no item)
    d.ellipse([7, 27, 25, 30], fill=base[:3] + (A_ - 30,))
    # tom escuro embaixo da mancha (volume) e luz em cima
    px = q.load()
    for y in range(31, 0, -1):
        for x in range(32):
            if px[x, y][3] and not px[x, y - 1][3]:
                px[x, y] = luz[:3] + (A_,)
            elif px[x, y][3] and y + 1 < 32 and not px[x, y + 1][3]:
                px[x, y] = esc[:3] + (A_ + 30,)
    # bolhas e brilho de gosma
    for bx, by in ((12, 10), (19, 12), (16, 15)):
        d.ellipse([bx, by, bx + 2, by + 2], outline=bri[:3] + (220,))
    for bx, by in ((11, 9), (21, 10)):
        px[bx, by] = (255, 255, 255, 230)
    return q


# ========================= SACO MISTURADO (etapa 2) =========================

# itens aparecendo pela boca do saco: (coluna, linha, texto). Desenhados ANTES
# da borda do saco, então a borda passa por cima (parecem estar dentro).
_SACO_ITENS = [
    (8, 0, "GGG"), (7, 1, "GGGGG"), (8, 2, "nnn"),
    (8, 3, "gPq"), (7, 4, "ggPqq"), (6, 5, "gggPqqq"),
    (6, 6, "LLLLLLL"), (6, 7, "LwwwLLL"), (6, 8, "LLLLLLL"),      # garrafa PET com rótulo
    (16, 2, "JJJJJ"), (15, 3, "JJjjJJ"), (15, 4, "JJJJJJ"),
    (15, 5, "JjjjjJ"), (15, 6, "JJJJJJ"), (15, 7, "JjjjJJ"), (15, 8, "JJJJJJ"),  # jornal
    (22, 6, "YY"), (21, 7, "YyyY"), (21, 8, "YyYyY"),              # casca de banana
]
_SACO_BANANA_FORA = [  # tiras da casca caindo POR FORA do saco (desenhadas depois)
    (22, 9, "YyYyY"), (23, 10, "YyYy"), (23, 11, "Y.yY"), (23, 12, "Y.y."), (23, 13, "b.b."),
]


def _matriz_saco():
    w, h = 28, 28
    g = [["."] * w for _ in range(h)]
    for col, lin, txt in _SACO_ITENS:
        for i, c in enumerate(txt):
            if c != ".":
                g[lin][col + i] = c
    # corpo estufado: elipse grande; boca franzida (rRrR) na linha 9
    for y in range(9, h):
        for x in range(w):
            if ((x - 13.5) / 12.9) ** 2 + ((y - 18.6) / 9.6) ** 2 <= 1 or (y == 9 and 4 <= x <= 22):
                if y == 9:
                    g[y][x] = "r" if x % 2 else "R"
                elif (x - y) in (-5, -4) and 11 <= y <= 18:
                    g[y][x] = "z"            # reflexo do plástico (diagonal)
                elif x + y in (36, 37) and 14 <= y <= 22:
                    g[y][x] = "Z"            # dobra/vinco do saco
                else:
                    g[y][x] = "S"
    for col, lin, txt in _SACO_BANANA_FORA:
        for i, c in enumerate(txt):
            if c != ".":
                g[lin][col + i] = c
    return ["".join(l) for l in g]


def saco_misturado_sprite():
    """Saco de lixo preto estufado e transbordando, com itens de materiais
    DIFERENTES saindo pela boca (garrafa PET, jornal, casca de banana): é o
    "lixo misturado", o inimigo forte da etapa 2. 32×32 para não misturar
    densidades; ele ocupa o quadro inteiro, o que já o faz parecer maior."""
    return matriz_para_imagem(_matriz_saco(), {
        "S": M("saco", "esfera"), "z": T("saco", 4), "Z": T("saco", 1),
        "r": T("saco", 3), "R": T("saco", 4),
        "G": M("tampa_azul", "cilb"), "n": T("pet", 1), "g": T("pet", 3), "P": T("pet", 4),
        "q": T("pet", 1), "L": T("rotulo_agua", 2), "w": T("branco", 4),
        "J": M("jornal", "plano"), "j": T("tinta", 3),
        "Y": T("banana", 2), "y": T("banana", 3), "b": T("marrom_esc", 2),
    })


def saco_misturado_quadros():
    s = saco_misturado_sprite()
    return [montar_no_quadro(s), montar_no_quadro(s, subir=1, encolher_sombra=1)]


# ============================== ÍCONES 16×16 ==============================
# 14×14 de desenho + 1 px de contorno escuro fixo = 16×16. Contorno igual ao do
# protagonista para ícone e personagem parecerem do mesmo jogo.

ICONES = {
    "jato": ([
        "......ww......",
        ".....wBBw.....",
        ".....BBBB.....",
        "....BlBBBB....",
        "....BlBBBB....",
        "...BlBBBBBB...",
        "..BBlBBBBBBB..",
        "..BlBBBBBBbB..",
        "..BlBBBBBBbB..",
        "..BBBBBBBbbB..",
        "..BBBBBBbbBB..",
        "...BBbbbbBB...",
        "....BBBBBB....",
        "......BB......",
    ], {"w": C("#ffffff"), "B": C("#7fd6ea"), "l": C("#e8fbff"), "b": C("#3f9fbe")}),
    "vassoura": ([
        "...........hH.",
        "..........hH..",
        ".........hH...",
        "........hH....",
        ".......hH.....",
        "......hH......",
        ".....oOo......",
        "....oOOOo.....",
        "...pPpOOo.....",
        "..pPpPpPo.....",
        ".pPpPpPp......",
        "PpPpPpPp......",
        "pPpPpPp.......",
        ".p.p.p........",
    ], {"h": T("madeira", 1), "H": T("madeira", 3), "o": T("laranja_gari", 1),
        "O": T("laranja_gari", 3), "p": T("piacava", 1), "P": T("piacava", 3)}),
    "rede": ([
        "....RRRRRR....",
        "..RRm.mm.mRR..",
        ".Rm.m.mm.m.mR.",
        ".RmmmmmmmmmmR.",
        "Rm.m.mm.m.m.mR",
        "RmmmmmmmmmmmmR",
        "Rm.m.mm.m.m.mR",
        "RmmmmmmmmmmmmR",
        "Rm.m.mm.m.m.mR",
        ".RmmmmmmmmmmR.",
        ".Rm.m.mm.m.mR.",
        "..RRmmmmmmRR..",
        "....RRRRRR....",
        "..............",
    ], {"R": T("corda", 2), "m": T("corda", 3)}),
    "area": ([
        "......AA......",
        ".....AAAA.....",
        "..............",
        "....cccccc....",
        "...c......c...",
        ".A.c..oo..c.A.",
        "AA.c.oooo.c.AA",
        "AA.c.oooo.c.AA",
        ".A.c..oo..c.A.",
        "...c......c...",
        "....cccccc....",
        "..............",
        ".....AAAA.....",
        "......AA......",
    ], {"A": C("#ffd04a"), "c": C("#fff4d6"), "o": C("#ffffff")}),
    "cadencia": ([
        ".....kkkk.....",
        "......kk......",
        "....WWWWWW..k.",
        "..WWWWWWWWWWk.",
        ".WWWWWWkWWWWW.",
        ".WWWWWWkWWWWW.",
        "WWWWWWWkWWWWWW",
        "WWWWWWWkkkkWWW",
        "WWWWWWWWWWWWWW",
        ".WWWWWWWWWWWW.",
        ".WWWWWWWWWWWW.",
        "..WWWWWWWWWW..",
        "....WWWWWW....",
        "..............",
    ], {"W": M("branco", "esfera"), "k": T("tinta", 1)}),
    "ima": ([
        "..SSS....SSS..",
        "..sss....sss..",
        "..MmM....MmM..",
        "..MmM....MmM..",
        "..MmM....MmM..",
        "..MmMM..MMmd..",
        "..MmMMMMMMMd..",
        "...MmMMMMMd...",
        "....MMMMMd....",
        ".....dddd.....",
    ], {"M": C("#d9605a"), "m": C("#f39a8f"), "d": C("#a8403c"), "S": C("#eef3f7"), "s": C("#aab4c0")}),
    "velocidade": ([
        "..............",
        "..............",
        "......TTTT....",
        ".....TttTT....",
        "ll...TTTTT....",
        "....TTTTTTT...",
        "lll.TTTTTTTTT.",
        "...TTTTTTTTTTT",
        "ll.TTTTTTTTTTT",
        "...bbbbbbbbbbb",
        "...dddddddddd.",
        "..............",
        "..............",
        "..............",
    ], {"T": C("#4fc0b8"), "t": C("#c2f0ec"), "b": C("#f0ece4"), "d": C("#9a96a6"),
        "l": C("#ffffff")}),
    "pa": ([
        "...........gg.",
        "..........gg..",
        ".........hh...",
        "........hh....",
        ".......hh.....",
        "..BBBBBhh.....",
        ".BPPPPPB......",
        "BPPPPPPB......",
        "BPkPPPPB......",
        "BPPPkPPB......",
        "BPPPPPkB......",
        "BLPPPPPB......",
        ".LLLLLLB......",
        "..............",
    ], {"g": T("laranja_gari", 2), "h": T("madeira", 2), "B": T("aluminio", 1),
        "P": T("aluminio", 3), "k": T("aluminio", 2), "L": T("aluminio", 4)}),
    "drone": ([
        "rrrr......rrrr",
        "..a........a..",
        "...a......a...",
        "....WWWWWW....",
        "....WttttW....",
        "....WtLLtW....",
        "....WWWWWW....",
        "...a......a...",
        "..a........a..",
        "rrrr......rrrr",
        "..............",
        "..............",
        "..............",
        "..............",
    ], {"r": T("tinta", 1), "a": T("cinza", 2), "W": T("branco", 3), "t": T("teal", 2),
        "L": C("#fff4b0")}),
    "onda": ([
        "..............",
        "......WWWW....",
        "....WWbbbbW...",
        "...WbbBBBbbW..",
        "..WbBB...WbW..",
        "..WbB....WW...",
        ".WbB..........",
        ".WbB......w...",
        "WbBB.....WW...",
        "WbBBB...WbbW..",
        "WbBBBBBBbbbbWW",
        "BBBBBBBBBBBBBB",
        "..............",
        "..............",
    ], {"W": C("#ffffff"), "b": C("#9fe0ec"), "B": C("#4fb3cf"), "w": C("#ffffff")}),
}


def icone(id_):
    """Ícone 16×16: desenho + contorno, centralizado pela caixa dos pixels opacos."""
    linhas, pal = ICONES[id_]
    s = matriz_para_imagem(linhas, pal, contorno=CONTORNO_ICONE)
    s = s.crop(s.getbbox())
    q = Image.new("RGBA", (16, 16), TRANSP)
    q.alpha_composite(s, ((16 - s.width) // 2, (16 - s.height) // 2))
    return q
