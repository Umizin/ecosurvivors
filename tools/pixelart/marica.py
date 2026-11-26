"""Mapa com a cara da orla da LAGOA DE MARICÁ (ESCOPO §5, Etapa 2, item 2b).

Referência: foto da orla enviada pelo usuário. De cima para baixo no mapa:
    montanhas verdes ao fundo (parallax) -> lagoa calma -> beira da lagoa ->
    areia larga e clara com quadras de vôlei (fita azul) -> meio-fio ->
    calçadão de cimento claro (com "MARICÁ" pintado no piso) ->
    ciclovia VERMELHA com faixa branca -> asfalto com faixa amarela.
Props: postes azul-escuros com bandeira vermelha, amendoeiras, quiosque,
bancos, lixeira pública, bicicletário, rede de vôlei, barco de pesca.

Regras de cor (ESCOPO §6): o vermelho da ciclovia e das bandeiras é um
vermelho-tijolo (#b94a42), mais escuro e menos saturado que o vermelho da
lixeira (#e5262b); a fita da quadra é azul-céu acinzentado, não o azul da
lixeira. As lixeiras continuam sendo as cores mais fortes da tela.
Só o NOME da cidade e as cores da orla: nada de brasão ou logotipo oficial.

Tiles 32×32 por fórmula (semente fixa + senos de período 32): emendam sem
costura e saem sempre iguais.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random
from PIL import Image, ImageDraw
from base import hexcor, escurecer, TRANSP
from cenario import contornar

T = 32

C = {k: hexcor(v) for k, v in {
    # lagoa: verde-azulada e calma (céu nublado reflete cinza-azulado)
    "lagoa": "#6ea9ae", "lagoa_esc": "#5a95a0", "lagoa_fundo": "#4e8793",
    "lagoa_clara": "#8cc3c1", "lagoa_brilho": "#d7f1ea", "lagoa_reflexo": "#a9d6d0",
    # areia clara e larga da orla da lagoa
    "areia": "#f4e7c6", "areia_esc": "#e6d4aa", "areia_clara": "#fbf3df",
    "grao": "#d6bf8f", "folha_seca": "#c98a4a", "folha_seca2": "#a8683a",
    "molhada": "#d9c9a2", "molhada_esc": "#c8b68c", "molhada_clara": "#e6d8b6",
    "espuma": "#eef8f2",
    # fita das quadras (azul-céu acinzentado, NÃO o azul da lixeira)
    "fita": "#4f8fc4", "fita_luz": "#8cc0e6", "fita_esc": "#2f6894",
    # calçadão de cimento claro
    "cimento": "#dcd8cf", "cimento_luz": "#ebe8e1", "cimento_esc": "#c4bfb4",
    "cimento_junta": "#aaa498", "cimento_ponto": "#cfcabf",
    "meio_fio": "#e6e3dc", "meio_fio_luz": "#f7f5f1", "meio_fio_sombra": "#a9a399",
    # ciclovia vermelho-tijolo
    "ciclo": "#b94a42", "ciclo_esc": "#a23f39", "ciclo_luz": "#c95d52",
    "ciclo_ponto": "#8f3530", "pintura": "#f3efe8", "pintura_sombra": "#d9cfc6",
    # asfalto
    "asfalto": "#4d4d58", "asfalto_esc": "#41414b", "asfalto_luz": "#5e5e6a",
    "faixa_amarela": "#e2bf4f", "faixa_amarela_esc": "#bf9d3a",
    # grama dos canteiros das amendoeiras
    "grama": "#7fb35a", "grama_esc": "#659a48", "grama_luz": "#9ccb72",
}.items()}


def _ruido(img, semente, cores, probs):
    """Salpica pixels: cada cor com a sua probabilidade (textura de material)."""
    rnd = random.Random(semente)
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r = rnd.random()
            acc = 0
            for cor, p in zip(cores, probs):
                acc += p
                if r < acc:
                    px[x, y] = cor
                    break


# ================================ LAGOA ================================

def _tile_lagoa(variacao, quadro=0):
    """Água calma: manchas largas e suaves (não ondas de mar) + reflexos curtos
    do céu nublado. variacao muda a posição dos reflexos (4 tiles diferentes
    para quebrar a repetição); quadro faz os brilhos piscarem (animação)."""
    img = Image.new("RGBA", (T, T), C["lagoa"])
    px = img.load()
    # o padrão de fundo é o MESMO nas 4 variações (senão aparece costura entre
    # tiles vizinhos); a variação muda só os reflexos e os brilhos
    fase = 0.0
    for y in range(T):
        for x in range(T):
            v = (math.sin(2 * math.pi * (x / T + fase)) * 0.6
                 + math.sin(2 * math.pi * (y / 16 + x / 32 * 0.5 + fase * 0.3)))
            if v < -1.05:
                px[x, y] = C["lagoa_fundo"]
            elif v < -0.55:
                px[x, y] = C["lagoa_esc"]
            elif v > 1.25:
                px[x, y] = C["lagoa_clara"]
    rnd = random.Random(40 + variacao)
    # reflexos horizontais compridos e finos: lagoa parada reflete o céu em faixas
    for _ in range(4):
        cx, cy, L = rnd.randrange(T), rnd.randrange(2, T - 2), rnd.randrange(4, 9)
        desloc = [0, 1, 2, 1][quadro]
        for i in range(L):
            xx = (cx + i + desloc) % T
            px[xx, cy] = C["lagoa_reflexo"] if 0 < i < L - 1 else C["lagoa_clara"]
    # cintilar: 3 brilhos que acendem em quadros diferentes (losango 3×3 no auge)
    for k in range(3):
        bx, by = rnd.randrange(3, T - 3), rnd.randrange(3, T - 3)
        etapa = (quadro + k) % 4
        if etapa == 0:
            px[bx, by] = C["lagoa_brilho"]
        elif etapa == 1:
            px[bx, by] = C["lagoa_brilho"]
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                px[bx + dx, by + dy] = C["lagoa_reflexo"]
        elif etapa == 2:
            px[bx, by] = (255, 255, 255, 255)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                px[bx + dx, by + dy] = C["lagoa_brilho"]
            px[bx + 2, by] = px[bx - 2, by] = C["lagoa_reflexo"]
    return img


def _tile_areia(semente, folhas=0, molhada=False):
    base, esc, clara = ("molhada", "molhada_esc", "molhada_clara") if molhada else ("areia", "areia_esc", "areia_clara")
    img = Image.new("RGBA", (T, T), C[base])
    _ruido(img, semente, [C[esc], C[clara]], [0.07, 0.06])
    rnd = random.Random(semente * 7 + 1)
    px = img.load()
    for _ in range(7):  # grãos maiores com luz em cima-esquerda
        x, y = rnd.randrange(T), rnd.randrange(T)
        px[x, y] = C["grao"]
        px[(x - 1) % T, (y - 1) % T] = C[clara]
    for _ in range(folhas):  # folha seca de amendoeira caída (tom ferrugem)
        x, y = rnd.randrange(3, T - 6), rnd.randrange(3, T - 5)
        for dx, dy, c in ((1, 0, "folha_seca"), (2, 0, "folha_seca"), (0, 1, "folha_seca"),
                          (1, 1, "folha_seca2"), (2, 1, "folha_seca"), (3, 1, "folha_seca"),
                          (1, 2, "folha_seca2"), (2, 2, "folha_seca2"), (4, 2, "folha_seca2")):
            px[x + dx, y + dy] = C[c]
    return img


def _tile_beira_lagoa(quadro=0):
    """Lagoa em cima, linha fina de espuma (fraca: lagoa não tem arrebentação)
    e areia molhada embaixo. A margem avança 1 px e volta ao longo dos quadros."""
    img = _tile_areia(77, molhada=True)
    agua = _tile_lagoa(0, quadro)
    px, pa = img.load(), agua.load()
    sobe = [0, -1, -1, 0][quadro]
    for x in range(T):
        borda = 15 + sobe + round(1.5 * math.sin(2 * math.pi * x / T) + 0.8 * math.sin(4 * math.pi * x / T + 1))
        for y in range(T):
            if y < borda - 1:
                px[x, y] = pa[x, y]
            elif y < borda:
                px[x, y] = C["lagoa_clara"]
            elif y == borda:
                px[x, y] = C["espuma"] if (x + quadro) % 5 else C["lagoa_reflexo"]
            elif y == borda + 1:
                px[x, y] = C["molhada_esc"]          # areia encharcada logo abaixo da água
            elif y == borda + 2 and (x + quadro * 2) % 7 == 0:
                px[x, y] = C["espuma"]               # bolhinhas soltas
    return img


# ============================ QUADRA DE VÔLEI ============================

def _fita(px, pontos):
    """Fita da quadra: 2 px (luz em cima/esquerda, base), sombra de 1 px
    embaixo/direita na areia, e grãos de areia por cima aqui e ali."""
    rnd = random.Random(len(pontos))
    for x, y, orient in pontos:
        if orient == "h":
            px[x, y] = C["fita_luz"]
            px[x, y + 1] = C["fita"]
            px[x, y + 2] = escurecer(px[x, y + 2], 0.86)
        else:
            px[x, y] = C["fita_luz"]
            px[x + 1, y] = C["fita"]
            px[x + 2, y] = escurecer(px[x + 2, y], 0.86)
    for x, y, orient in pontos:
        if rnd.random() < 0.08:
            px[x, y] = C["areia_esc"]


def _tile_quadra(tipo):
    """tipo: h (linha horizontal), v (vertical), canto_se (sup. esq.: linha
    vai para a direita e para baixo), canto_sd, canto_ie, canto_id,
    t_cima (linha central encontrando a lateral de cima)."""
    img = _tile_areia({"h": 11, "v": 12}.get(tipo, 13))
    px = img.load()
    m = 15  # a fita passa no meio do tile
    pts = []
    if tipo == "h":
        pts = [(x, m, "h") for x in range(T)]
    elif tipo == "v":
        pts = [(m, y, "v") for y in range(T)]
    else:
        vai_dir = tipo in ("canto_se", "canto_ie", "t_cima")
        vai_baixo = tipo in ("canto_se", "canto_sd", "t_cima")
        xs = range(m, T) if vai_dir else range(0, m + 2)
        ys = range(m, T) if vai_baixo else range(0, m + 2)
        pts = [(x, m, "h") for x in xs] + [(m, y, "v") for y in ys]
        if tipo == "t_cima":
            pts += [(x, m, "h") for x in range(0, m)]
    _fita(px, pts)
    return img


# ============================ CALÇADÃO E RUA ============================

def _tile_cimento(variacao):
    """Placas de cimento claro 16×16 com junta (luz na borda de cima/esquerda
    de cada placa, junta escura embaixo/direita). variacao 1 tem rachadura."""
    img = Image.new("RGBA", (T, T), C["cimento"])
    _ruido(img, 60 + variacao, [C["cimento_ponto"], C["cimento_luz"], C["cimento_esc"]], [0.08, 0.05, 0.02])
    px = img.load()
    for y in range(T):
        for x in range(T):
            if x % 16 == 15 or y % 16 == 15:
                px[x, y] = C["cimento_junta"]
            elif x % 16 == 0 or y % 16 == 0:
                px[x, y] = C["cimento_luz"]
    if variacao == 1:
        x, y = 20, 3
        for _ in range(10):  # rachadura fina, caminho aleatório com semente fixa
            px[x, y] = C["cimento_junta"]
            px[x + 1, y] = C["cimento_esc"]
            y += 1
            x += random.Random(x * y).choice((-1, 0, 0, 1))
    return img


def _tile_meio_fio_areia():
    """Areia em cima, guia de concreto, calçadão embaixo (o mapa tem a lagoa
    no alto e a cidade na base)."""
    img = _tile_areia(91)
    cim = _tile_cimento(0)
    img.paste(cim.crop((0, 0, T, 6)), (0, 26))
    d = ImageDraw.Draw(img)
    for x in range(T):
        img.putpixel((x, 15), escurecer(img.getpixel((x, 15)), 0.9))
    d.rectangle([0, 16, T - 1, 25], fill=C["meio_fio"])
    d.line([0, 16, T - 1, 16], fill=C["meio_fio_luz"])
    d.line([0, 17, T - 1, 17], fill=C["meio_fio_luz"])
    d.line([0, 25, T - 1, 25], fill=C["meio_fio_sombra"])
    for x in (0, 16):
        d.line([x, 18, x, 24], fill=C["meio_fio_sombra"])
    return img


def _tile_ciclovia(tipo):
    """Ciclovia vermelho-tijolo. tipo:
    'faixa'  = faixa branca TRACEJADA no meio (separa os dois sentidos);
    'lisa'   = sem pintura;
    'borda_cima' / 'borda_baixo' = linha branca contínua na borda;
    'bicicleta' = pictograma branco de bicicleta pintado no piso."""
    img = Image.new("RGBA", (T, T), C["ciclo"])
    _ruido(img, 70 + len(tipo), [C["ciclo_esc"], C["ciclo_luz"], C["ciclo_ponto"]], [0.12, 0.07, 0.03])
    px = img.load()
    d = ImageDraw.Draw(img)
    if tipo == "faixa":
        # tracejado com período 16 (10 pintado + 6 vazio): emenda no tile vizinho
        for x in range(T):
            if x % 16 < 10:
                px[x, 15] = C["pintura"]
                px[x, 16] = C["pintura"]
                px[x, 17] = C["pintura_sombra"] if x % 3 else C["ciclo_esc"]
    elif tipo == "borda_cima":
        d.rectangle([0, 1, T - 1, 3], fill=C["pintura"])
        d.line([0, 4, T - 1, 4], fill=C["ciclo_esc"])
    elif tipo == "borda_baixo":
        d.rectangle([0, 28, T - 1, 30], fill=C["pintura"])
        d.line([0, 27, T - 1, 27], fill=C["ciclo_luz"])
    elif tipo == "bicicleta":
        b = C["pintura"]
        d.ellipse([3, 15, 12, 24], outline=b)
        d.ellipse([19, 15, 28, 24], outline=b)
        d.line([7, 19, 13, 12, 22, 12, 23, 19], fill=b)
        d.line([13, 12, 16, 19, 7, 19], fill=b)
        d.line([16, 19, 22, 12], fill=b)
        d.line([11, 9, 15, 9], fill=b)
        d.line([13, 10, 13, 12], fill=b)
        d.line([21, 9, 24, 9], fill=b)
        d.line([22, 10, 22, 12], fill=b)
    # desgaste da pintura: alguns pixels brancos voltam ao vermelho
    rnd = random.Random(99)
    for y in range(T):
        for x in range(T):
            if px[x, y] == C["pintura"] and rnd.random() < 0.07:
                px[x, y] = C["ciclo_luz"]
    return img


def _tile_asfalto(tipo):
    img = Image.new("RGBA", (T, T), C["asfalto"])
    _ruido(img, 80 + len(tipo), [C["asfalto_esc"], C["asfalto_luz"]], [0.14, 0.08])
    px = img.load()
    if tipo == "faixa":
        for x in range(T):
            if x % 32 < 18:  # faixa amarela tracejada (período de um tile)
                px[x, 15] = C["faixa_amarela"]
                px[x, 16] = C["faixa_amarela"]
                px[x, 17] = C["faixa_amarela_esc"]
    elif tipo == "meio_fio":
        # calçadão em cima, guia e asfalto embaixo
        img.paste(_tile_cimento(0).crop((0, 0, T, 8)), (0, 0))
        d = ImageDraw.Draw(img)
        d.rectangle([0, 8, T - 1, 14], fill=C["meio_fio"])
        d.line([0, 8, T - 1, 8], fill=C["meio_fio_luz"])
        d.line([0, 14, T - 1, 14], fill=C["meio_fio_sombra"])
        d.line([0, 15, T - 1, 15], fill=C["asfalto_esc"])
    return img


def _tile_grama(semente):
    img = Image.new("RGBA", (T, T), C["grama"])
    _ruido(img, semente, [C["grama_esc"], C["grama_luz"]], [0.15, 0.1])
    px = img.load()
    rnd = random.Random(semente)
    for _ in range(14):  # tufinhos em "v"
        x, y = rnd.randrange(1, T - 1), rnd.randrange(1, T)
        px[x - 1, y - 1] = C["grama_luz"]
        px[x + 1, y - 1] = C["grama_luz"]
        px[x, y] = C["grama_esc"]
    return img


# Ordem dos tiles no atlas (8 colunas). O índice é a posição nesta lista:
# coluna = índice % 8, linha = índice // 8. O programador usa esta ordem.
ATLAS = [
    ("lagoa_0", lambda: _tile_lagoa(0)),
    ("lagoa_1", lambda: _tile_lagoa(1)),
    ("lagoa_2", lambda: _tile_lagoa(2)),
    ("lagoa_3", lambda: _tile_lagoa(3)),
    ("beira_lagoa", lambda: _tile_beira_lagoa(0)),
    ("areia_molhada", lambda: _tile_areia(4, molhada=True)),
    ("areia_1", lambda: _tile_areia(1)),
    ("areia_2", lambda: _tile_areia(2)),
    ("areia_3", lambda: _tile_areia(3, folhas=1)),
    ("quadra_h", lambda: _tile_quadra("h")),
    ("quadra_v", lambda: _tile_quadra("v")),
    ("quadra_canto_se", lambda: _tile_quadra("canto_se")),
    ("quadra_canto_sd", lambda: _tile_quadra("canto_sd")),
    ("quadra_canto_ie", lambda: _tile_quadra("canto_ie")),
    ("quadra_canto_id", lambda: _tile_quadra("canto_id")),
    ("quadra_t_cima", lambda: _tile_quadra("t_cima")),
    ("meio_fio_areia", _tile_meio_fio_areia),
    ("calcadao_1", lambda: _tile_cimento(0)),
    ("calcadao_2", lambda: _tile_cimento(1)),
    ("ciclovia_faixa", lambda: _tile_ciclovia("faixa")),
    ("ciclovia_lisa", lambda: _tile_ciclovia("lisa")),
    ("ciclovia_borda_cima", lambda: _tile_ciclovia("borda_cima")),
    ("ciclovia_borda_baixo", lambda: _tile_ciclovia("borda_baixo")),
    ("ciclovia_bicicleta", lambda: _tile_ciclovia("bicicleta")),
    ("meio_fio_rua", lambda: _tile_asfalto("meio_fio")),
    ("asfalto", lambda: _tile_asfalto("liso")),
    ("asfalto_faixa", lambda: _tile_asfalto("faixa")),
    ("grama", lambda: _tile_grama(5)),
]


def atlas():
    cols = 8
    linhas = (len(ATLAS) + cols - 1) // cols
    img = Image.new("RGBA", (cols * T, linhas * T), TRANSP)
    for i, (_, f) in enumerate(ATLAS):
        img.alpha_composite(f(), ((i % cols) * T, (i // cols) * T))
    return img


def atlas_txt():
    linhas = ["# tileset_marica.png: tiles 32x32, 8 colunas. indice = linha*8 + coluna",
              "# indice  coluna,linha  nome"]
    for i, (nome, _) in enumerate(ATLAS):
        linhas.append(f"{i:>3}     {i % 8},{i // 8}          {nome}")
    linhas += ["", "# Animados (arquivos separados, 4 quadros 32x32 em tira 128x32):",
               "# lagoa_anim.png        = lagoa_0 cintilando (brilhos acendem e apagam)",
               "# beira_lagoa_anim.png  = beira_lagoa com a margem avancando 1 px e espuma correndo",
               "# Ordem sugerida do mapa (de cima para baixo): montanhas_fundo (parallax) > lagoa >",
               "# beira_lagoa > areia_molhada > areia (quadras com quadra_*) > meio_fio_areia >",
               "# calcadao (letreiro_marica por cima) > ciclovia_borda_cima > ciclovia_faixa >",
               "# ciclovia_borda_baixo > meio_fio_rua > asfalto_faixa > asfalto"]
    return "\n".join(linhas) + "\n"


def tile(nome):
    return dict(ATLAS)[nome]()


def lagoa_anim():
    return [_tile_lagoa(0, q) for q in range(4)]


def beira_lagoa_anim():
    return [_tile_beira_lagoa(q) for q in range(4)]


# ============================ LETREIRO MARICÁ ============================
# Fonte própria 7×11 (cada célula vira um bloco 4×4 de "tinta"). Desenho de
# letra de piso: hastes grossas, cantos chanfrados.
LETRAS = {
    "M": ["##...##", "###.###", "#######", "##.#.##", "##.#.##", "##...##",
          "##...##", "##...##", "##...##", "##...##", "##...##"],
    "A": ["..###..", ".#####.", "##...##", "##...##", "##...##", "#######",
          "#######", "##...##", "##...##", "##...##", "##...##"],
    "R": ["######.", "#######", "##...##", "##...##", "######.", "#####..",
          "##.###.", "##..###", "##...##", "##...##", "##...##"],
    "I": ["#######", "#######", "..###..", "..###..", "..###..", "..###..",
          "..###..", "..###..", "..###..", "#######", "#######"],
    "C": [".######", "#######", "###....", "##.....", "##.....", "##.....",
          "##.....", "##.....", "###....", "#######", ".######"],
}


def letreiro():
    """'MARICÁ' pintado no piso, 192×64, fundo transparente (vai por cima do
    calçadão). Camadas, de fora para dentro: borda branca (2 px), sombra
    vermelho-escura (profundidade da tinta vista de cima, para baixo/direita),
    miolo vermelho com faixa amarela no terço de cima. Tinta gasta em alguns
    pixels, como pintura de rua de verdade."""
    W, H = 192, 64
    esc = 4  # tamanho do bloco de cada célula da fonte
    mascara = Image.new("L", (W, H), 0)
    mp = mascara.load()
    x0, y0 = 6, 14
    for letra in "MARICA":
        forma = LETRAS[letra]
        for j, linha in enumerate(forma):
            for i, c in enumerate(linha):
                if c == "#":
                    for dy in range(esc):
                        for dx in range(esc):
                            mp[x0 + i * esc + dx, y0 + j * esc + dy] = 255
        # chanfro: tira 1 px dos cantos externos de cada bloco (letra menos "quadrada")
        if letra == "A" and x0 > 100:  # o acento agudo do último A (diagonal de 3 px)
            for k in range(9):
                for t in range(5):
                    mp[x0 + 10 + k + t, y0 - 3 - k] = 255
        x0 += 7 * esc + 3
    # chanfra cantos convexos (pixel opaco com 2 vizinhos ortogonais vazios em L)
    m2 = mascara.copy()
    p2 = m2.load()
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if mp[x, y] and ((not mp[x - 1, y] and not mp[x, y - 1]) or (not mp[x + 1, y] and not mp[x, y - 1])
                             or (not mp[x - 1, y] and not mp[x, y + 1]) or (not mp[x + 1, y] and not mp[x, y + 1])):
                p2[x, y] = 0
    mascara = m2
    mp = mascara.load()

    img = Image.new("RGBA", (W, H), TRANSP)
    px = img.load()
    branco, vermelho, vermelho_esc = hexcor("#f6f2ea"), hexcor("#c84238"), hexcor("#93302b")
    amarelo, amarelo_luz = hexcor("#e9be3e"), hexcor("#f6dc82")
    dentro = lambda x, y: 0 <= x < W and 0 <= y < H and mp[x, y]

    def dist_borda(x, y, r):
        for d in range(1, r + 1):
            for dx, dy in ((d, 0), (-d, 0), (0, d), (0, -d), (d, d), (-d, -d), (d, -d), (-d, d)):
                if not dentro(x + dx, y + dy):
                    return d
        return r + 1

    # 1) borda branca de 2 px POR FORA da letra (contorno de pintura)
    for y in range(H):
        for x in range(W):
            if mp[x, y]:
                continue
            perto = any(dentro(x + dx, y + dy) for dx in range(-2, 3) for dy in range(-2, 3)
                        if abs(dx) + abs(dy) <= 3)
            if perto:
                px[x, y] = branco
    # 2) miolo vermelho, sombra embaixo/direita, faixa amarela no terço de cima
    for y in range(H):
        for x in range(W):
            if not mp[x, y]:
                continue
            if not dentro(x + 1, y + 1) or not dentro(x, y + 1):
                px[x, y] = vermelho_esc
            elif y < 14 + 4 * 4 and dist_borda(x, y, 2) > 1 and y >= 14:
                px[x, y] = amarelo if (y - 14) % 16 > 1 else amarelo_luz
            else:
                px[x, y] = vermelho
            if (not dentro(x - 1, y) or not dentro(x, y - 1)) and px[x, y] == vermelho:
                px[x, y] = hexcor("#dd5a4c")  # luz na quina de cima/esquerda
    # acento: todo amarelo-claro com borda branca (já desenhada)
    for y in range(0, 14):
        for x in range(W):
            if mp[x, y]:
                px[x, y] = amarelo
    # 3) desgaste
    rnd = random.Random(2026)
    for y in range(H):
        for x in range(W):
            if px[x, y][3] and rnd.random() < 0.035:
                r, g, b, a = px[x, y]
                px[x, y] = (r, g, b, 150)   # tinta gasta deixa o cimento aparecer
    # contorno fino escuro (meio transparente) por fora do branco: a letra "descola" do cimento
    out = img.copy()
    po = out.load()
    for y in range(H):
        for x in range(W):
            if px[x, y][3]:
                continue
            for dx, dy in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < W and 0 <= yy < H and px[xx, yy][3] > 200:
                    po[x, y] = (150, 140, 128, 110)
                    break
    return out


# ================================ PROPS ================================

def _sombra_chao(img, caixa, alfa=70):
    camada = Image.new("RGBA", img.size, TRANSP)
    ImageDraw.Draw(camada).ellipse(caixa, fill=(70, 48, 60, alfa))
    return Image.alpha_composite(camada, img)


def poste_bandeira_anim():
    """Poste azul-escuro com luminária e um banner vermelho vertical pendurado
    num braço, tremulando (4 quadros, 32×96 cada). O pé fica no centro-baixo
    do quadro (x=11, y=93)."""
    quadros = []
    azul = [hexcor(c) for c in ("#18203a", "#243256", "#33477a", "#4d66a3")]
    verm = [hexcor(c) for c in ("#5e1c1a", "#9a302b", "#c0453b", "#de6b5a")]
    for q in range(4):
        img = Image.new("RGBA", (32, 96), TRANSP)
        d = ImageDraw.Draw(img)
        px = img.load()
        # haste (cilindro: luz à esquerda)
        for y in range(10, 92):
            for x, i in ((10, 3), (11, 2), (12, 1)):
                px[x, y] = azul[i]
        d.rectangle([8, 88, 14, 92], fill=azul[1])     # base
        d.line([8, 88, 14, 88], fill=azul[3])
        # topo: braço curvo e luminária
        d.line([11, 10, 11, 7], fill=azul[2])
        d.line([12, 6, 20, 6], fill=azul[2])
        d.line([12, 7, 20, 7], fill=azul[1])
        d.rectangle([18, 8, 24, 10], fill=azul[2])
        d.line([18, 8, 24, 8], fill=azul[3])
        d.line([19, 11, 23, 11], fill=hexcor("#fff4c8"))  # lâmpada
        # braço do banner
        d.line([12, 22, 26, 22], fill=azul[1])
        d.line([12, 21, 26, 21], fill=azul[3])
        d.line([12, 52, 22, 52], fill=azul[1])
        # banner: tecido 12×30 preso no braço, ondulando (deslocamento por linha)
        fase = q * math.pi / 2
        for y in range(23, 53):
            t = (y - 23) / 29
            onda = math.sin(fase + t * 5) * (0.6 + 1.6 * t)
            x0 = 13 + round(onda)
            for x in range(x0, x0 + 12):
                u = (x - x0) / 11
                # luz da dobra: a derivada da onda decide se a faixa está virada para a luz
                inc = math.cos(fase + t * 5)
                i = 2
                if inc > 0.5:
                    i = 3
                elif inc < -0.5:
                    i = 1
                if u > 0.85:
                    i = max(1, i - 1)
                px[x, y] = verm[i]
            # faixas brancas e amarela do banner (cores da orla)
            if 27 <= y <= 28:
                for x in range(x0 + 1, x0 + 11):
                    px[x, y] = hexcor("#f6f2ea")
            if 46 <= y <= 47:
                for x in range(x0 + 1, x0 + 11):
                    px[x, y] = hexcor("#e9be3e")
            if 33 <= y <= 37:   # sol amarelo (cores da orla; nada de brasão)
                r = 2 - abs(y - 35) // 2
                for x in range(x0 + 6 - r - 1, x0 + 6 + r + 1):
                    px[x, y] = hexcor("#e9be3e")
            if 39 <= y <= 41:   # onda branca da lagoa embaixo do sol
                for x in range(x0 + 1, x0 + 11):
                    if (y == 39 and (x - x0) % 4 == 1) or (y == 40 and (x - x0) % 4 in (0, 2)) or                        (y == 41 and (x - x0) % 4 == 3):
                        px[x, y] = hexcor("#f6f2ea")
        img = contornar(img)
        img = _sombra_chao(img, [5, 90, 19, 95], 70)
        quadros.append(img)
    return quadros


def rede_volei():
    """Rede de vôlei de praia vista em 3/4 (de cima e um pouco de frente):
    dois postes, faixa azul em cima, malha branca, sombra projetada na areia.
    128×64; os pés dos postes ficam em y=58."""
    W, H = 128, 64
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)
    sombra = Image.new("RGBA", (W, H), TRANSP)
    ImageDraw.Draw(sombra).polygon([(10, 58), (118, 58), (124, 62), (16, 62)], fill=(70, 48, 60, 60))
    img.alpha_composite(sombra)
    # malha: quadrados de 4 px, fio branco translúcido
    for y in range(18, 44):
        for x in range(12, 116):
            if (x - 12) % 4 == 0 or (y - 18) % 4 == 0:
                img.putpixel((x, y), (246, 246, 240, 220))
    # faixa de cima (azul-céu da fita) e de baixo
    d.rectangle([11, 12, 116, 17], fill=hexcor("#4f8fc4"))
    d.line([11, 12, 116, 12], fill=hexcor("#8cc0e6"))
    d.line([11, 17, 116, 17], fill=hexcor("#2f6894"))
    for x in range(16, 112, 12):   # costura branca da faixa
        d.line([x, 14, x + 5, 14], fill=hexcor("#d8ecf8"))
    d.line([11, 44, 116, 44], fill=hexcor("#e6e3dc"))
    # postes
    poste = [hexcor(c) for c in ("#6b6f7c", "#b9bec8", "#dfe3ea")]
    for x in (6, 117):
        d.rectangle([x, 6, x + 4, 58], fill=poste[1])
        d.line([x, 6, x, 58], fill=poste[2])
        d.line([x + 4, 6, x + 4, 58], fill=poste[0])
        d.rectangle([x - 1, 4, x + 5, 6], fill=poste[2])
    # antenas vermelho/branco na ponta da rede (como na quadra oficial)
    for x in (12, 114):
        for y in range(2, 18):
            img.putpixel((x, y), hexcor("#c0453b") if (y // 3) % 2 else hexcor("#f6f2ea"))
    return contornar(img)


def amendoeira():
    """Amendoeira (Terminalia catappa), árvore típica das orlas fluminenses:
    copa em ANDARES horizontais (forma de pagode), folhas grandes, algumas
    avermelhadas (ela troca as folhas e fica com tons de vermelho e laranja).
    96×128; o pé do tronco fica em (48, 124)."""
    W, H = 96, 128
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)
    tronco = [hexcor(c) for c in ("#3e2a22", "#5e4234", "#7d5a46", "#9c7860")]
    # tronco grosso com galhos que se abrem em "V" para cada andar
    for y in range(60, 125):
        larg = 5 + (124 - y) // 30
        cx = 48 + round(math.sin(y / 9) * 1)
        for x in range(cx - larg, cx + larg + 1):
            u = (x - cx + larg) / (2 * larg)
            i = 3 if u < 0.25 else 2 if u < 0.6 else 1
            img.putpixel((x, y), tronco[i])
    d.rectangle([40, 121, 56, 124], fill=tronco[1])  # raízes
    for (x0, y0, x1, y1) in ((48, 92, 22, 74), (48, 92, 74, 74), (48, 72, 30, 52), (48, 72, 66, 52)):
        d.line([x0, y0, x1, y1], fill=tronco[1], width=3)
        d.line([x0, y0 - 1, x1, y1 - 1], fill=tronco[3])
    folhas = [hexcor(c) for c in ("#2d5a2c", "#3f7a36", "#58994a", "#7bb862", "#a6d67e")]
    verm = [hexcor(c) for c in ("#8a2e22", "#c0503a", "#e08050")]
    rnd = random.Random(17)
    # andares de baixo para cima: (centro y, meia-largura, meia-altura)
    andares = [(82, 46, 12), (60, 40, 12), (38, 32, 11), (18, 22, 10)]
    for cy, rx, ry in andares:
        # sombra do andar (embaixo) e massa de folhas
        for y in range(cy - ry, cy + ry + 1):
            for x in range(48 - rx, 48 + rx + 1):
                dx, dy = (x - 48) / rx, (y - cy) / ry
                # borda recortada em "folhas" (seno), não elipse lisa
                borda = 1 + 0.12 * math.sin(x * 1.3) + 0.1 * math.sin(y * 2.1 + x)
                if dx * dx + dy * dy * 1.2 > borda:
                    continue
                luz = -dx * 0.55 - dy * 0.9 + rnd.uniform(-0.25, 0.25)
                i = 4 if luz > 0.95 else 3 if luz > 0.35 else 2 if luz > -0.3 else 1 if luz > -0.8 else 0
                img.putpixel((x, y), folhas[i])
        # folhas grandes destacadas (losangos 3×2) e algumas vermelhas
        for _ in range(rx // 2):
            x = 48 + rnd.randint(-rx + 4, rx - 4)
            y = cy + rnd.randint(-ry + 2, ry - 3)
            cor = verm[rnd.randrange(3)] if rnd.random() < 0.22 else folhas[4]
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, -1)):
                if img.getpixel((x + dx, y + dy))[3]:
                    img.putpixel((x + dx, y + dy), cor)
        # sombra embaixo do andar (sobre o andar de baixo e o tronco)
        for x in range(48 - rx + 6, 48 + rx - 5):
            y = cy + ry + 1
            if y < H and img.getpixel((x, y))[3]:
                img.putpixel((x, y), escurecer(img.getpixel((x, y)), 0.7))
    img = contornar(img, 0.45)
    return _sombra_chao(img, [16, 116, 82, 127], 75)


def banco():
    """Banco de concreto com assento de ripas de madeira, 3/4. 64×32."""
    img = Image.new("RGBA", (64, 32), TRANSP)
    d = ImageDraw.Draw(img)
    conc = [hexcor(c) for c in ("#8e8a82", "#b9b5ac", "#dcd8cf")]
    mad = [hexcor(c) for c in ("#6e4a30", "#9a6a44", "#be8a5c", "#d9a878")]
    for x in (6, 50):  # pés de concreto
        d.rectangle([x, 16, x + 7, 27], fill=conc[1])
        d.line([x, 16, x, 27], fill=conc[2])
        d.line([x + 7, 16, x + 7, 27], fill=conc[0])
    for k, y in enumerate((6, 10, 14)):  # ripas do assento (vistas de cima)
        d.rectangle([2, y, 61, y + 2], fill=mad[2])
        d.line([2, y, 61, y], fill=mad[3])
        d.line([2, y + 3, 61, y + 3], fill=mad[0])
    d.rectangle([2, 18, 61, 19], fill=mad[1])  # frente do assento
    for x in (8, 54):
        d.point((x, 7), fill=mad[0]); d.point((x, 11), fill=mad[0]); d.point((x, 15), fill=mad[0])
    img = contornar(img)
    return _sombra_chao(img, [2, 24, 62, 31], 70)


def _texto_mini(d, x, y, texto, cor):
    """Fonte 3×5 própria (só letras usadas nas placas)."""
    f = {"S": ["###", "#..", "###", "..#", "###"], "U": ["#.#", "#.#", "#.#", "#.#", "###"],
         "C": ["###", "#..", "#..", "#..", "###"], "O": ["###", "#.#", "#.#", "#.#", "###"],
         "A": ["###", "#.#", "###", "#.#", "#.#"], "I": ["###", ".#.", ".#.", ".#.", "###"],
         "Ç": ["###", "#..", "#..", "###", ".#."], "Í": [".#.", "###", ".#.", ".#.", "###"],
         " ": ["...", "...", "...", "...", "..."], "E": ["###", "#..", "##.", "#..", "###"],
         "P": ["###", "#.#", "###", "#..", "#.."], "X": ["#.#", "#.#", ".#.", "#.#", "#.#"]}
    for letra in texto:
        for j, linha in enumerate(f[letra]):
            for i, c in enumerate(linha):
                if c == "#":
                    d.point((x + i, y + j), fill=cor)
        x += 4


def quiosque_marica():
    """Quiosque da orla: paredes brancas, toldo listrado vermelho-tijolo e
    branco, balcão com coco e açaí, placa "SUCOS". 96×96; base em y=92."""
    W, H = 96, 96
    img = Image.new("RGBA", (W, H), TRANSP)
    d = ImageDraw.Draw(img)
    branco = [hexcor(c) for c in ("#9f9a92", "#d8d4cc", "#eeebe4", "#fbfaf6")]
    verm = [hexcor(c) for c in ("#6e2420", "#a23f39", "#c0453b", "#d9685a")]
    # telhado (visto de cima em 3/4): plano inclinado de telhas vermelhas
    for y in range(4, 34):
        t = (y - 4) / 29
        x0, x1 = int(14 - 8 * t), int(81 + 8 * t)
        for x in range(x0, x1 + 1):
            fileira = (y - 4) // 4
            telha = ((x + fileira * 3) // 6) % 2
            i = 2 if telha else 3
            if (y - 4) % 4 == 3:
                i = 1
            img.putpixel((x, y), verm[i])
    d.line([14, 4, 81, 4], fill=verm[3])
    # paredes brancas
    d.rectangle([10, 34, 85, 88], fill=branco[2])
    d.line([10, 34, 10, 88], fill=branco[3])
    d.line([85, 34, 85, 88], fill=branco[1])
    # toldo listrado com borda em gomos
    for x in range(4, 92):
        listra = (x // 6) % 2
        for y in range(34, 42 + (2 if (x % 6) in (2, 3) else 0)):
            cor = verm[2] if listra else branco[3]
            if y == 34:
                cor = verm[3] if listra else branco[3]
            if y >= 41:
                cor = verm[1] if listra else branco[1]
            img.putpixel((x, y), cor)
    # janela/balcão aberto
    d.rectangle([16, 46, 79, 66], fill=hexcor("#5a4a48"))
    d.rectangle([18, 48, 77, 51], fill=hexcor("#7a6662"))   # prateleira
    for gx in range(20, 76, 6):   # garrafas e potes coloridos na prateleira
        cor = ("#9cc6c2", "#e8b04a", "#7c44b6", "#f2a8a1")[(gx // 6) % 4]
        d.rectangle([gx, 52, gx + 2, 56], fill=hexcor(cor))
        d.point((gx, 52), fill=hexcor("#ffffff"))
    d.rectangle([12, 66, 83, 70], fill=branco[3])          # tampo do balcão
    d.line([12, 70, 83, 70], fill=branco[1])
    for cx in (22, 30):  # cocos no balcão
        d.ellipse([cx - 3, 60, cx + 3, 66], fill=hexcor("#6eab38"))
        d.point((cx - 1, 61), fill=hexcor("#b6dc86"))
    d.rectangle([60, 61, 66, 66], fill=hexcor("#5a2d88"))   # copo de açaí
    d.line([60, 61, 66, 61], fill=hexcor("#a673dc"))
    # faixa vermelha embaixo e placa
    d.rectangle([10, 78, 85, 81], fill=verm[2])
    d.line([10, 78, 85, 78], fill=verm[3])
    d.rectangle([33, 20, 62, 30], fill=branco[3])
    d.rectangle([33, 30, 62, 30], fill=branco[1])
    _texto_mini(d, 38, 23, "SUCOS", verm[1])
    img = contornar(img)
    return _sombra_chao(img, [4, 84, 92, 95], 70)


def lixeira_orla():
    """Lixeira pública da orla (cesto de metal verde-escuro num poste) para
    LIXO COMUM: cor escura e neutra, de propósito, para não ser confundida
    com as 6 lixeiras da coleta seletiva do jogo. 32×32."""
    img = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(img)
    met = [hexcor(c) for c in ("#1e2e2c", "#2f4642", "#41605a", "#5f847b")]
    d.rectangle([15, 20, 16, 29], fill=met[1])              # poste
    for y in range(6, 22):  # cesto cilíndrico com frisos verticais
        for x in range(9, 23):
            u = (x - 9) / 13
            i = 3 if u < 0.2 else 2 if u < 0.65 else 1
            if (x - 9) % 3 == 2:
                i = max(0, i - 1)
            img.putpixel((x, y), met[i])
    d.ellipse([9, 3, 22, 8], fill=met[0])                    # boca aberta (vista de cima)
    d.ellipse([10, 4, 21, 7], fill=hexcor("#1a1a20"))
    d.line([11, 3, 20, 3], fill=met[3])
    img = contornar(img)
    return _sombra_chao(img, [9, 27, 23, 31], 70)


def bicicletario():
    """Bicicletário de arcos (U invertido) com uma bicicleta laranja presa. 64×32."""
    img = Image.new("RGBA", (64, 32), TRANSP)
    d = ImageDraw.Draw(img)
    aco = [hexcor(c) for c in ("#5e6470", "#9aa2ae", "#d4dae2")]
    for x in (6, 22, 38, 54):
        d.arc([x - 4, 8, x + 4, 22], 180, 360, fill=aco[1], width=2)
        d.line([x - 4, 15, x - 4, 27], fill=aco[1], width=2)
        d.line([x + 4, 15, x + 4, 27], fill=aco[0], width=2)
        d.line([x - 4, 9, x - 1, 8], fill=aco[2])
    # bicicleta de lado entre o 2º e o 3º arco
    pneu, quadro = hexcor("#2a2a30"), hexcor("#e07a2a")
    d.ellipse([18, 16, 28, 26], outline=pneu, width=2)
    d.ellipse([34, 16, 44, 26], outline=pneu, width=2)
    d.line([23, 21, 29, 14, 37, 14, 39, 21], fill=quadro, width=1)
    d.line([29, 14, 31, 21, 23, 21], fill=quadro)
    d.line([31, 21, 37, 14], fill=quadro)
    d.line([27, 11, 30, 11], fill=hexcor("#3a2a2a"))  # selim
    d.line([36, 11, 39, 11], fill=aco[2])             # guidão
    d.line([37, 12, 37, 14], fill=aco[1])
    img = contornar(img)
    return _sombra_chao(img, [2, 25, 62, 31], 60)


def montanhas_fundo():
    """Faixa de fundo 512×128 (repete na horizontal) para o alto da lagoa,
    com parallax: céu nublado em faixas pontilhadas, duas cadeias de serra
    (a de trás azulada pela distância, a da frente verde com textura de mata),
    casinhas coloridas na margem e a linha d'água embaixo."""
    W, H = 512, 128
    img = Image.new("RGBA", (W, H), TRANSP)
    px = img.load()
    ceu = [hexcor(c) for c in ("#b8c8d0", "#c9d6da", "#d8e2e2", "#e6ecea")]
    for y in range(H):
        for x in range(W):
            # gradiente em faixas com pontilhado (dither 2×2) na transição
            t = y / 70
            i = min(3, int(t * 4))
            frac = t * 4 - int(t * 4)
            if frac > 0.6 and (x + y) % 2 == 0 and i < 3:
                i += 1
            px[x, y] = ceu[i]
    rnd = random.Random(8)
    # nuvens: bolhas brancas achatadas (cinza-claro embaixo)
    for k in range(7):
        cx, cy = rnd.randrange(W), rnd.randrange(8, 36)
        for j in range(5):
            bx = cx + j * 9 - 18
            r = 9 - abs(j - 2) * 2
            for y in range(cy - r, cy + r // 2):
                for x in range(bx - r * 2, bx + r * 2):
                    if ((x - bx) / (2 * r)) ** 2 + ((y - cy) / r) ** 2 <= 1:
                        px[x % W, y] = hexcor("#f6f8f6") if y < cy - 1 else hexcor("#dfe6e6")

    def serra(base, amp, freqs, sem):
        r = random.Random(sem)
        fases = [r.uniform(0, 6.28) for _ in freqs]
        alt = []
        for x in range(W):
            # soma de senos com período que divide 512: a faixa repete sem costura
            v = sum(a * math.sin(2 * math.pi * f * x / W + fz) for (f, a), fz in zip(freqs, fases))
            alt.append(int(base - amp - v))
        return alt

    tras = serra(70, 18, [(1, 18), (3, 8), (7, 3), (13, 1.5)], 3)
    frente = serra(92, 8, [(2, 12), (5, 6), (11, 2.5), (23, 1.2)], 5)
    azul = [hexcor(c) for c in ("#7d9ca6", "#8eadb2", "#a1bebe", "#b3cdc9")]
    verde = [hexcor(c) for c in ("#2a5434", "#376a3e", "#47804a", "#5f9958", "#82b86c")]

    def inclinacao(alt, x):
        # média da inclinação numa janela larga: evita listras verticais
        return sum(alt[(x - k) % W] - alt[(x + k) % W] for k in range(2, 9)) / 7

    for x in range(W):
        incl = inclinacao(tras, x)
        for y in range(max(0, tras[x]), 104):
            prof = (y - tras[x]) / 30          # mais embaixo = mais névoa (clareia)
            v = 1.2 + incl * 0.25 + prof * 0.8
            v += 0.5 if (x + y) % 2 else 0      # pontilhado entre os tons
            px[x, y] = azul[max(0, min(3, int(v)))]
    for x in range(W):
        incl = inclinacao(frente, x)
        for y in range(max(0, frente[x]), 108):
            prof = (y - frente[x]) / 14
            v = 2.6 + incl * 0.35 - prof * 0.9
            v += 0.5 if (x + y) % 2 else 0
            # textura de mata: copinhas de árvore (pixel claro com sombra embaixo)
            if (x * 7 + y * 13) % 23 == 0:
                v += 1.2
            elif (x * 7 + (y - 1) * 13) % 23 == 0:
                v -= 1.2
            i = max(0, min(4, int(v)))
            px[x, y] = verde[i]
            if y == frente[x]:
                px[x, y] = verde[4] if incl > -0.5 else verde[3]
    # faixa de margem com casinhas coloridas
    for y in range(104, 112):
        for x in range(W):
            px[x, y] = hexcor("#8a9a6a") if y < 108 else hexcor("#c9b98e")
    cores = ["#e8b04a", "#f2a8a1", "#9cc6c2", "#f6f2ea", "#d9685a", "#a8c8e6", "#c9d98a"]
    x = 4
    while x < W - 12:
        larg = rnd.randrange(7, 12)
        alt = rnd.randrange(5, 9)
        cor = hexcor(rnd.choice(cores))
        topo = 107 - alt
        for yy in range(topo, 108):
            for xx in range(x, x + larg):
                px[xx, yy] = cor if xx < x + larg - 1 else escurecer(cor, 0.8)
        for xx in range(x - 1, x + larg + 1):  # telhado
            px[xx, topo - 1] = hexcor("#a23f39")
        for xx in range(x, x + larg):
            px[xx, topo - 2] = hexcor("#c0453b") if xx > x and xx < x + larg - 1 else px[xx, topo - 2]
        px[x + 2, topo + 2] = hexcor("#4a5a6a")   # janelinha
        x += larg + rnd.randrange(3, 22)
    # linha d'água com reflexo das casas
    for y in range(112, H):
        for x in range(W):
            px[x, y] = C["lagoa"] if (y + x // 6) % 5 else C["lagoa_reflexo"]
    return img


def barco_pesca():
    """Barquinho de pesca de madeira (casco branco com faixa azul e vermelha),
    visto de cima em 3/4, com reflexo na água. 64×32, sem fundo."""
    img = Image.new("RGBA", (64, 32), TRANSP)
    px = img.load()
    for y in range(6, 24):
        for x in range(4, 60):
            # casco: elipse com proa pontuda à direita
            u = (x - 4) / 55
            meia = 9 * math.sqrt(max(0.0, 1 - (2 * u - 1) ** 2)) if u < 0.75 else 9 * (1 - (u - 0.75) / 0.25) * 0.94
            cy = 15
            if abs(y - cy) > meia:
                continue
            borda = abs(y - cy) > meia - 2
            if borda:
                cor = hexcor("#f6f2ea") if y < cy else hexcor("#c9c4ba")
                if abs(y - cy) > meia - 1 and y > cy:
                    cor = hexcor("#2f6894")
            else:
                cor = hexcor("#9a6a44") if (y % 3) else hexcor("#7a5236")   # tábuas do fundo
            px[x, y] = cor
    d = ImageDraw.Draw(img)
    d.line([18, 8, 18, 22], fill=hexcor("#be8a5c"), width=2)   # banco
    d.line([38, 8, 38, 22], fill=hexcor("#be8a5c"), width=2)
    d.line([6, 15, 50, 15], fill=hexcor("#c0453b"))             # friso vermelho do casco
    d.line([24, 12, 34, 10], fill=hexcor("#d9c9a2"))            # remo
    d.line([34, 10, 46, 4], fill=hexcor("#be8a5c"))
    img = contornar(img)
    # reflexo e ondinhas
    camada = Image.new("RGBA", img.size, TRANSP)
    cd = ImageDraw.Draw(camada)
    cd.ellipse([2, 20, 62, 30], fill=(60, 100, 110, 70))
    for x0 in (4, 26, 48):
        cd.line([x0, 29, x0 + 8, 29], fill=(215, 241, 234, 200))
    return Image.alpha_composite(camada, img)


PROPS = {
    "rede_volei": rede_volei, "amendoeira": amendoeira, "banco": banco,
    "quiosque_marica": quiosque_marica, "lixeira_orla": lixeira_orla,
    "bicicletario": bicicletario, "montanhas_fundo": montanhas_fundo, "barco_pesca": barco_pesca,
}
