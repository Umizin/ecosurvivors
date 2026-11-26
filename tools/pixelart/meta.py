"""Etapa 1.5: intruso dourado, maré perfeita, moedas de reciclagem, loja e álbum.

- Dourado: aura e faíscas ficam ATRÁS/em volta do sprite do item. Elas não
  mudam a cor do item (o item continua com a cor real do material), só dizem
  "este vale mais". Assim o dourado não entrega a lixeira certa.
- Moeda: ouro com as três setas da reciclagem gravadas. Nada de dinheiro real
  (ESCOPO §5): a moeda só existe dentro do jogo.
- Loja: ícones 16×16 com um selo "+" (melhoria permanente, pequena) e painel
  9-slice no estilo quiosque de praia.
- Álbum: moldura de figurinha 40×48 com janela 32×32 para o sprite do resíduo
  e faixa de 8 px na cor da lixeira (o código desenha o nome por cima).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-22.
"""
import math
from PIL import Image, ImageDraw
from base import R, TRANSP, hexcor, escurecer, matriz_para_imagem
from armas import T, C, A, CONTORNO_ICONE
import ui

OURO_ESC, OURO, OURO_LUZ = hexcor("#8a6510"), hexcor("#e9b830"), hexcor("#fff0a0")
AURA, AURA_LUZ = hexcor("#ffc21a"), hexcor("#ffe680")  # mais quente que o ouro da UI: aparece sobre a areia


# ================================ DOURADO ================================

def brilho_dourado_anim():
    """4 quadros 48×48: aura dourada semitransparente com raios girando e
    pontos de brilho. Fica ATRÁS do item (o item 32×32 cobre o miolo)."""
    quadros = []
    cx = cy = 24
    for k in range(4):
        q = Image.new("RGBA", (48, 48), TRANSP)
        px = q.load()
        giro = k * math.pi / 16  # 8 raios: 1/4 do intervalo entre raios por quadro
        pulso = 1.0 + 0.06 * math.sin(k * math.pi / 2)
        for y in range(48):
            for x in range(48):
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                r = math.hypot(dx, dy) / pulso
                ang = math.atan2(dy, dx) - giro
                a = 0
                # halo em degraus (alfa quantizado = continua pixel art, sem degradê liso)
                if r < 13:
                    a = 140
                elif r < 16:
                    a = 100
                elif r < 19:
                    a = 60
                # raios: 8 pontas finas e compridas
                raio = abs(math.sin(ang * 4))
                if raio < 0.16 and r < 23:
                    a = max(a, 150 if r < 17 else 95)
                if a:
                    cor = AURA_LUZ if r < 13 or (raio < 0.16 and r < 17) else AURA
                    px[x, y] = cor[:3] + (a,)
        # pontinhos de brilho que trocam de lugar a cada quadro
        for i in range(3):
            ang = (i * 2.1 + k * 0.9)
            rr = 19 + (i + k) % 3
            bx, by = int(cx + math.cos(ang) * rr), int(cy + math.sin(ang) * rr)
            for ox, oy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= bx + ox < 48 and 0 <= by + oy < 48:
                    px[bx + ox, by + oy] = (255, 255, 255, 255 if (ox, oy) == (0, 0) else 170)
        quadros.append(q)
    return quadros


def faisca_dourada_anim():
    """4 quadros 16×16: faísca de 4 pontas que nasce, abre, gira 45° e some."""
    quadros = []
    for k, (tam, diag) in enumerate(((2, False), (5, False), (6, True), (3, True))):
        q = Image.new("RGBA", (16, 16), TRANSP)
        px = q.load()
        c = 7
        for i in range(-tam, tam + 1):
            for j in range(-1, 2):
                if abs(i) > 1 and j != 0:
                    continue
                cor = (255, 255, 255, 255) if abs(i) <= 1 else OURO_LUZ
                if abs(i) == tam:
                    cor = OURO
                for x, y in ((c + i, c + j), (c + j, c + i)):
                    px[x, y] = cor
        if diag:  # pontinhas diagonais menores no quadro girado
            for i in range(2, tam - 1):
                for sx, sy in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
                    px[c + sx * i, c + sy * i] = OURO[:3] + (200,)
        quadros.append(q)
    return quadros


def medalha_mare_perfeita():
    """32×32: medalha de ouro com uma onda no centro e fita turquesa."""
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    # fita em V
    d.polygon([(8, 1), (14, 1), (17, 12), (11, 12)], fill=hexcor("#3fb5ad"))
    d.polygon([(18, 1), (24, 1), (21, 12), (15, 12)], fill=hexcor("#2f948e"))
    d.line([8, 0, 24, 0], fill=hexcor("#1d6b66"))
    d.line([9, 0, 12, 10], fill=hexcor("#7fdcd4"))
    # disco
    d.ellipse([4, 8, 27, 31], fill=OURO_ESC)
    d.ellipse([5, 9, 26, 29], fill=OURO)
    d.ellipse([8, 12, 23, 27], fill=hexcor("#c99a22"))
    d.ellipse([9, 13, 23, 27], fill=hexcor("#2f86b8"))
    # duas ondas brancas sobre o mar
    for base_y in (17, 22):
        for x in range(10, 23):
            y = base_y + (1 if (x // 2) % 3 == 0 else 0) - (1 if (x // 2) % 3 == 2 else 0)
            if (x - 16) ** 2 + (y - 20) ** 2 <= 46:
                q.putpixel((x, y), hexcor("#ffffff"))
                if (x - 16) ** 2 + (y + 1 - 20) ** 2 <= 46:
                    q.putpixel((x, y + 1), hexcor("#7fd0ea"))
    d.arc([5, 9, 26, 29], 150, 250, fill=OURO_LUZ)
    for p in ((9, 13), (24, 11), (6, 26)):
        q.putpixel(p, (255, 255, 255, 255))
    return q


# ================================ MOEDA ================================

# Símbolo gravado: seta circular (giro = reciclar). As três setas do "♻"
# viraram um borrão em 10 px; uma seta só, em volta, continua legível.
SIMBOLO_RECICLA = [
    "..kkkk....",
    ".k....k...",
    "k......k..",
    "k.....kkk.",
    "k......k..",
    "k.........",
    ".k....k...",
    "..kkkk....",
]


def _face_moeda(larg):
    """Moeda 16×16 vista com largura `larg` (giro achatando a moeda)."""
    q = Image.new("RGBA", (16, 16), TRANSP)
    d = ImageDraw.Draw(q)
    x0, x1 = 8 - larg / 2, 8 + larg / 2 - 1
    if larg <= 3:  # de lado: só a borda
        d.rectangle([7, 1, 8, 14], fill=OURO_ESC)
        d.line([7, 2, 7, 13], fill=OURO)
        return q
    d.ellipse([x0, 1, x1, 14], fill=OURO_ESC)
    d.ellipse([x0 + 1, 1, x1, 13], fill=OURO)
    d.ellipse([x0 + 2, 3, x1 - 1, 12], fill=hexcor("#d9a62a"))
    d.arc([x0 + 1, 2, x1 - 1, 13], 120, 250, fill=OURO_LUZ)
    # símbolo comprimido na mesma proporção da moeda
    esc = (larg - 5) / 10
    for y, linha in enumerate(SIMBOLO_RECICLA):
        for x, c in enumerate(linha):
            if c == "k":
                xx = int(round(8 + (x - 4.5) * esc))
                q.putpixel((min(15, max(0, xx)), 4 + y), hexcor("#7a5510"))
    return q


def moeda():
    return _face_moeda(14)


def moeda_anim():
    """4 quadros 16×16: de frente, achatando, de lado, abrindo."""
    quadros = [_face_moeda(14), _face_moeda(9), _face_moeda(3), _face_moeda(9)]
    # brilho "ting" só no primeiro quadro
    for p, a in (((4, 4), 255), ((3, 4), 160), ((4, 3), 160)):
        quadros[0].putpixel(p, (255, 255, 255, a))
    return quadros


# ================================ LOJA ================================

MAIS = [  # selo "+" (canto inferior direito dos ícones da loja)
    ".ggg.",
    "ggwgg",
    "gwwwg",
    "ggwgg",
    ".ggg.",
]

ICONES_LOJA = {
    "loja_velocidade": ([  # tênis com riscos de vento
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
    ], {"T": C("#4fc0b8"), "t": C("#c2f0ec"), "b": C("#f0ece4"), "d": C("#9a96a6"), "l": C("#ffffff")}),
    "loja_ima": ([
        "..SSS....SSS..",
        "..sss....sss..",
        "..MmM....MmM..",
        "..MmM....MmM..",
        "..MmMM..MMmd..",
        "..MmMMMMMMMd..",
        "...MmMMMMMd...",
        "....MMMMMd....",
        ".....dddd.....",
    ], {"M": C("#d9605a"), "m": C("#f39a8f"), "d": C("#a8403c"), "S": C("#eef3f7"), "s": C("#aab4c0")}),
    "loja_poluicao": ([  # barra de Poluição ficando mais comprida (seta para a direita)
        "..........a...",
        "..........aa..",
        "kkkkkkkkkkaaa.",
        "kPPPPPPPP.aaaa",
        "kPPPPPPPP.aaaa",
        "kkkkkkkkkkaaa.",
        "..........aa..",
        "..........a...",
    ], {"k": C("#5a4a6e"), "P": C("#b08ad6"), "a": C("#ffffff")}),
    "loja_xp": ([  # gema de XP (mesmo roxo da barra de XP)
        "....GGGG....",
        "...GgGGGG...",
        "..GgGGGGGG..",
        ".GgGGGGGGGd.",
        "GGGGGGGGGGdd",
        ".dGGGGGGGdd.",
        "..ddGGGGdd..",
        "...ddGGdd...",
        ".....dd.....",
    ], {"G": C("#a95cf0"), "g": C("#e2c2ff"), "d": C("#7a35c4")}),
    "loja_reroll": ([  # duas cartas + setas girando (sortear de novo)
        "...cccc.......",
        "..cWWWWc......",
        "..cWccWc.aa...",
        "..cWWWWccWWc..",
        "..cWccWcWccWc.",
        "..cWWWWcWWWWc.",
        "a..cccccWccWc.",
        "aa....cWWWWc..",
        "aaa....cccc...",
    ], {"c": C("#7b7f8a"), "W": C("#fdf6e8"), "a": C("#4fd3c9")}),
    "loja_vida": ([  # nuvem de poluição com seta para baixo (começa com menos)
        "...NNN........",
        "..NnnnN.NNN...",
        ".NnnnnnNnnnN..",
        "NnnnnnnnnnnnN.",
        "NnnnnnnnnnnnN.",
        ".NNNNNNNNNNN..",
        "..............",
        "...aaaaaaa....",
        "....aaaaa.....",
        ".....aaa......",
        "......a.......",
    ], {"N": C("#6f6a70"), "n": C("#9a949a"), "a": C("#4fd3c9")}),
}


def icone_loja(id_):
    """Ícone 16×16 da loja: desenho + contorno + selo "+" dourado no canto."""
    linhas, pal = ICONES_LOJA[id_]
    s = matriz_para_imagem(linhas, pal, contorno=CONTORNO_ICONE)
    s = s.crop(s.getbbox())
    q = Image.new("RGBA", (16, 16), TRANSP)
    q.alpha_composite(s, ((16 - s.width) // 2, max(0, (15 - s.height) // 2)))
    selo = matriz_para_imagem(MAIS, {"g": C("#e9b830"), "w": C("#fff8d8")}, contorno=CONTORNO_ICONE)
    q.alpha_composite(selo, (16 - selo.width, 16 - selo.height))
    return q


def loja_fundo():
    """Painel 32×32 para NinePatchRect, margens 8: toldo listrado de quiosque
    em cima, colunas de madeira dos lados, balcão embaixo e miolo creme.
    As listras do toldo têm período de 8 px; o miolo (16 px) cabe 2 listras,
    então o painel fica certo esticado e perfeito com o eixo em TILE."""
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    madeira, madeira_esc, madeira_luz = hexcor("#b07a46"), hexcor("#6e4523"), hexcor("#d9a066")
    creme = hexcor("#fdf6e8")
    # corpo
    d.rectangle([0, 4, 31, 31], fill=madeira_esc)
    d.rectangle([1, 5, 30, 30], fill=madeira)
    d.rectangle([4, 8, 27, 25], fill=creme)
    # tábuas das colunas laterais
    for x in (2, 29):
        d.line([x, 8, x, 27], fill=madeira_luz)
    # balcão (tampo com luz)
    d.rectangle([1, 25, 30, 30], fill=madeira)
    d.line([1, 25, 30, 25], fill=madeira_luz)
    d.line([1, 30, 30, 30], fill=madeira_esc)
    for x in range(4, 30, 8):
        d.line([x, 27, x, 29], fill=madeira_esc)
    # toldo listrado (turquesa e creme, período 8) com franja ondulada
    for x in range(32):
        listra = hexcor("#3fb5ad") if (x // 4) % 2 == 0 else hexcor("#fff4dc")
        for y in range(0, 6):
            q.putpixel((x, y), listra)
        if x % 4 in (1, 2):  # franja em ondas
            q.putpixel((x, 6), listra)
        q.putpixel((x, 0), escurecer(listra, 0.55))
    for x in range(32):
        if x % 4 in (0, 3):
            q.putpixel((x, 6), escurecer(hexcor("#3fb5ad"), 0.5)[:3] + (110,))
        q.putpixel((x, 7), (60, 40, 30, 60))  # sombrinha do toldo no painel
    return q


# ================================ ÁLBUM ================================
# Medidas (o código usa): moldura 40×48; janela do sprite em (4, 4) com 32×32;
# faixa da cor em (0, 38) com 40×8; borda de baixo nas linhas 46-47.

PAPEL = hexcor("#fdf6e8")
BORDA = hexcor("#3b2f4a")


def moldura_figurinha(bloqueada=False):
    q = Image.new("RGBA", (40, 48), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 39, 47], 4, fill=BORDA)
    d.rounded_rectangle([1, 1, 38, 46], 3, fill=hexcor("#d9c9b0") if bloqueada else PAPEL)
    d.line([4, 1, 35, 1], fill=(255, 255, 255, 255))
    # janela 32×32: areia clara (o mesmo chão do jogo, só que mais pálido)
    d.rectangle([3, 3, 36, 36], fill=hexcor("#c9b79a"))
    janela = hexcor("#9b958e") if bloqueada else hexcor("#f6e7c8")
    d.rectangle([4, 4, 35, 35], fill=janela)
    if not bloqueada:
        # grãos de areia discretos nos cantos da janela
        for p in ((6, 32), (9, 34), (31, 6), (33, 9), (29, 33)):
            q.putpixel(p, hexcor("#e6d2a8"))
        # cantinhos de "cola" de álbum
        for x0, y0, sx, sy in ((4, 4, 1, 1), (35, 4, -1, 1), (4, 35, 1, -1), (35, 35, -1, -1)):
            for i in range(3):
                q.putpixel((x0 + sx * i, y0), hexcor("#ffffff"))
                q.putpixel((x0, y0 + sy * i), hexcor("#ffffff"))
    # faixa neutra do nome (a faixa da cor é colocada por cima pelo código)
    d.rectangle([1, 38, 38, 45], fill=hexcor("#e8dcc6") if not bloqueada else hexcor("#b9ad99"))
    return q


def figurinha_bloqueada():
    """Figurinha ainda não conquistada: moldura apagada + silhueta com "?"."""
    q = moldura_figurinha(bloqueada=True)
    d = ImageDraw.Draw(q)
    # silhueta genérica de objeto (garrafinha) em cinza escuro
    sil = hexcor("#6f6873")
    d.rectangle([17, 9, 22, 11], fill=sil)
    d.rectangle([16, 12, 23, 14], fill=sil)
    d.rounded_rectangle([13, 14, 26, 32], 3, fill=sil)
    # "?" claro em cima da silhueta
    interrog = [
        ".www.",
        "w...w",
        "....w",
        "...w.",
        "..w..",
        "..w..",
        ".....",
        "..w..",
    ]
    for y, l in enumerate(interrog):
        for x, c in enumerate(l):
            if c == "w":
                for ox in (0,):
                    q.putpixel((17 + x + ox, 17 + y), hexcor("#e4e0e8"))
    # traço no lugar do nome
    d.line([12, 41, 27, 41], fill=hexcor("#8d8478"))
    d.line([12, 42, 27, 42], fill=hexcor("#8d8478"))
    return q


def faixa(cor):
    """40×8 na cor da lixeira (a mais saturada do jogo), com luz e sombra."""
    base = hexcor(ui.CORES_LIXEIRA[cor])
    q = Image.new("RGBA", (40, 8), TRANSP)
    d = ImageDraw.Draw(q)
    d.rectangle([0, 0, 39, 7], fill=escurecer(base, 0.45))
    d.rectangle([1, 0, 38, 6], fill=base)
    luz = tuple(int(v + (255 - v) * 0.35) for v in base[:3]) + (255,)
    d.line([2, 1, 37, 1], fill=luz)
    d.line([1, 6, 38, 6], fill=escurecer(base, 0.75))
    # pontas "de fita" recortadas (parece etiqueta, não botão)
    for x, y in ((0, 0), (0, 7), (39, 0), (39, 7)):
        q.putpixel((x, y), TRANSP)
    return q


def capa_album():
    """64×64: capa do álbum de resíduos (livro turquesa com onda, sol e uma
    garrafa estilizada). Sem texto: o título é escrito pelo Godot."""
    q = Image.new("RGBA", (64, 64), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([2, 1, 61, 62], 5, fill=BORDA)
    d.rounded_rectangle([3, 2, 60, 59], 4, fill=hexcor("#3fa4a8"))
    d.rectangle([3, 2, 9, 59], fill=hexcor("#2a7f86"))       # lombada
    for y in (8, 20, 32, 44, 54):
        d.line([4, y, 8, y], fill=hexcor("#79cfcb"))
    # ilustração: céu, sol, mar, areia
    d.rounded_rectangle([14, 8, 55, 46], 3, fill=BORDA)
    d.rectangle([15, 9, 54, 45], fill=hexcor("#bfe9f2"))
    d.ellipse([40, 12, 50, 22], fill=hexcor("#ffd86a"))
    d.ellipse([42, 14, 48, 20], fill=hexcor("#fff0a0"))
    for x in range(15, 55):
        topo = 30 + int(1.5 * math.sin(x * 0.6))
        for y in range(topo, 38):
            q.putpixel((x, y), hexcor("#4fb3cf") if y > topo else hexcor("#ffffff"))
        for y in range(38, 46):
            q.putpixel((x, y), hexcor("#f2dfb6") if (x + y) % 7 else hexcor("#e2c98f"))
    # garrafa PET estilizada na areia (objeto real, sem carinha)
    d.rectangle([24, 30, 26, 32], fill=hexcor("#3f86d6"))
    d.rounded_rectangle([22, 33, 28, 44], 2, fill=hexcor("#b7dcef"))
    d.rectangle([22, 37, 28, 39], fill=hexcor("#8fd0f0"))
    d.line([23, 34, 23, 43], fill=hexcor("#ffffff"))
    # concha
    d.pieslice([33, 39, 41, 47], 180, 360, fill=hexcor("#f4a6c8"))
    # etiqueta do título (em branco, o Godot escreve)
    d.rounded_rectangle([14, 49, 55, 57], 2, fill=PAPEL)
    d.line([16, 50, 53, 50], fill=(255, 255, 255, 255))
    # canto de página
    d.line([60, 6, 60, 58], fill=hexcor("#fdf6e8"))
    d.line([3, 60, 59, 60], fill=hexcor("#d9c9b0"))
    return q
