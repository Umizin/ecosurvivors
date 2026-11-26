"""Orla da lagoa de Maricá, 2ª versão (2026-11-24): mesmo nome, tamanho e
ordem dos arquivos de `marica.py`, com sombreamento em rampas (`pincel.py`).

O que mudou e por quê:
  - Lagoa: 4 variações que se encaixam em qualquer ordem (as marolas nunca
    tocam a borda do tile, então não há costura) e uma folha nova
    `lagoa_var_anim.png` com as 4 variações animadas, para o mapa não repetir.
  - Areia: textura de grãos em 3 tons + 1 base comum a todos os tiles de areia
    (por isso areia_1/2/3 se misturam sem emenda); conchas, pegadas e folhas
    de amendoeira só nas variações.
  - Ciclovia vermelho-tijolo com textura de piso, faixa branca gasta.
  - Calçadão com placas chanfradas (luz no alto/esquerda de cada placa).
  - Props com volume: cada peça tem forma (cilindro, almofada, plano).

Tiles NOVOS nas casas que estavam vazias do atlas (28 a 31): não mudam os
índices antigos. Ver `tileset_marica.txt`.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import os
import random

import numpy as np
from PIL import Image

from pincel import (hx, rampa, tela, para_img, de_img, compor, m_vazia, m_elipse, m_ret,
                    m_poli, m_ret_arred, m_desenho, deslocar, erodir, dilatar, borda, peca,
                    contorno_seletivo, sombra_chao, ruido_periodico, folha, px, linha,
                    misturar, luz_forma, indices, pintar_idx)

T = 32
RAIZ = os.path.join(os.path.dirname(__file__), "..", "..")
PASTA = os.path.join(RAIZ, "assets", "cenario", "marica")

# ------------------------------------------------------------------ cores --
# Quentes e aconchegantes; a lagoa é verde-azulada (água salobra de lagoa).
LAGOA = [hx(c) for c in ("#245a6b", "#2e6f7f", "#378391", "#4596a0", "#5aaaae", "#86c9c4", "#c4ece0", "#f4fff6")]
AREIA = [hx(c) for c in ("#c49a68", "#d6b07e", "#e4c592", "#edd3a5", "#f4e0ba", "#fbefd6")]
MOLHADA = [hx(c) for c in ("#9d8059", "#b0916a", "#c0a27a", "#ccb08a", "#d8bf9a")]
ESPUMA = [hx(c) for c in ("#a8d8d0", "#d6f2ea", "#f6fff9")]
FITA = rampa("#1d4a7a", "#2f6aa8", "#4a8acb", "#7ab4e6", "#b8dcf8")
CIMENTO = [hx(c) for c in ("#8d8478", "#a89f92", "#bfb7aa", "#cec7ba", "#dbd5c9", "#e8e3d9", "#f4f0e8")]
CICLO = [hx(c) for c in ("#6e2522", "#86302b", "#9b3a33", "#ab443b", "#b84d43", "#c65d50", "#d6735f")]
TINTA = [hx(c) for c in ("#c9b9ae", "#e6ddd4", "#f7f2ea")]
ASFALTO = [hx(c) for c in ("#2b2c36", "#353641", "#3f404c", "#4a4b58", "#575966", "#6a6c78")]
AMARELO = [hx(c) for c in ("#9a7424", "#c99c34", "#e6c052", "#f4da80")]
GRAMA = [hx(c) for c in ("#28502c", "#346636", "#437e3c", "#5a9644", "#76ad50", "#98c766")]
FOLHA_SECA = rampa("#7a2e1c", "#b04a2a", "#d46a32", "#ec9446", "#f8c472")


def _rnd(s):
    return random.Random(s)


# ================================================================ TILES ====

def _base_areia(semente_graos, molhada=False):
    """Base da areia: tom único + grãos finos (pixel a pixel) + covinhas de
    2-4 px longe da borda. Sem manchas grandes: mancha grande repete a cada
    32 px e denuncia a grade. Grão solto não emenda com nada, então qualquer
    variação encosta em qualquer outra."""
    cores = MOLHADA if molhada else AREIA
    arr = tela(T, T)
    arr[:] = cores[2]
    r = _rnd(semente_graos)
    for y in range(T):
        for x in range(T):
            k = r.random()
            if k < 0.10:
                arr[y, x] = cores[3]
            elif k < 0.17:
                arr[y, x] = cores[1]
            elif k < 0.19:
                arr[y, x] = cores[4]
    # covinhas (marcas de vento): sombra curva em cima, luz embaixo
    for _ in range(3):
        x, y = r.randrange(3, 25), r.randrange(3, 27)
        L = r.randrange(3, 6)
        for i in range(L):
            arr[y, x + i] = cores[1]
            arr[y + 1, x + i] = cores[3] if i else cores[2]
        arr[y + 1, x + L] = cores[4]
    return arr


def _concha(arr, x, y, r):
    """Conchinha de 5×4 com volume (rosada, luz em cima-esquerda)."""
    cores = rampa("#8a5a4a", "#c98e7a", "#e8b6a0", "#f6d6c4", "#fff2ea")
    m = m_vazia(T, T)
    for dx, dy in ((1, 0), (2, 0), (3, 0), (0, 1), (1, 1), (2, 1), (3, 1), (4, 1), (0, 2), (1, 2), (2, 2), (3, 2), (4, 2), (1, 3), (2, 3), (3, 3)):
        m[y + dy, x + dx] = True
    arr[y + 4, x + 1:x + 5] = AREIA[0]
    peca(arr, m, cores, "esfera", brilho=True)
    arr[y + 1, x + 2] = cores[1]
    arr[y + 2, x + 2] = cores[1]


def _folha_amendoeira(arr, x, y, ang, sem):
    """Folha seca de amendoeira (grande, oval, vermelho-alaranjada)."""
    w = 6
    m = m_vazia(T, T)
    ca, sa = math.cos(ang), math.sin(ang)
    for i in range(-w, w + 1):
        for j in range(-3, 4):
            u, v = i / w, j / 3.2
            if u * u + v * v <= 1:
                xx, yy = round(x + i * ca - j * sa), round(y + i * sa + j * ca)
                if 0 <= xx < T and 0 <= yy < T:
                    m[yy, xx] = True
    sombra = deslocar(m, 1, 1) & ~m
    arr[sombra] = AREIA[1]
    peca(arr, m, FOLHA_SECA, "esfera", contorno_luz=True)
    for i in range(-w + 2, w - 1):   # nervura central (clara: folha seca)
        px(arr, round(x + i * ca), round(y + i * sa), FOLHA_SECA[4] if i < 0 else FOLHA_SECA[3])
    # cabinho
    px(arr, round(x + (w + 1) * ca), round(y + (w + 1) * sa), FOLHA_SECA[0])


def tile_areia(var):
    arr = _base_areia(100 + var)
    if var == 2:
        _concha(arr, 20, 8, _rnd(3))
        arr[24, 7] = AREIA[1]; arr[23, 7] = AREIA[-1]; arr[24, 8] = AREIA[0]  # pedrinha
    if var == 3:
        _folha_amendoeira(arr, 15, 15, -0.5, 9)
    if var == 4:
        # pegadas de pé descalço (2 pares), afundadas: sombra em cima, luz embaixo
        for (x, y) in ((6, 6), (12, 18), (20, 4), (25, 17)):
            for dy in range(5):
                for dx in range(3 if dy else 2):
                    arr[y + dy, x + dx] = AREIA[1] if dy < 2 else AREIA[2]
            arr[y + 5, x:x + 3] = AREIA[4]
            arr[y - 2, x:x + 3] = AREIA[1]
    return arr


def tile_areia_molhada():
    """Areia molhada em cima (encosta na beira) indo para areia seca embaixo."""
    seca = _base_areia(150)
    mol = _base_areia(151, molhada=True)
    arr = seca.copy()
    lim = ruido_periodico(T, 1, 5, ondas=3, kmax=2)[0]
    for x in range(T):
        corte = 14 + round(lim[x] * 6)
        arr[:corte, x] = mol[:corte, x]
        arr[corte, x] = MOLHADA[4]
        arr[corte + 1, x] = AREIA[1]
    return arr


def _marolas(arr, sem, quadro=0, n=4):
    """Marolas: tracinhos claros com sombra embaixo, sempre longe da borda (por
    isso qualquer variação encosta em qualquer outra sem costura). No quadro
    animado elas 'respiram' (1 px a mais/a menos) e brilhos piscam."""
    r = _rnd(sem)
    for k in range(n):
        x, y = r.randrange(3, 20), r.randrange(3, 27)
        L = r.randrange(5, 10)
        fase = (quadro + k) % 4
        dl = (0, 1, 2, 1)[fase]
        x0, x1 = x + 1 - dl // 2, min(T - 3, x + L + dl // 2)
        # crista curva: o meio sobe 1 px
        for xx in range(x0, x1 + 1):
            meio = abs(xx - (x0 + x1) / 2) < (x1 - x0) / 4
            yy = y - (1 if meio else 0)
            arr[yy, xx] = LAGOA[5]
            arr[yy + 1, xx] = LAGOA[1]
        arr[y - 1, x0 + (x1 - x0) // 3] = LAGOA[6]
        # brilho do sol na crista
        if (k + quadro) % 3 == 0:
            bx = x0 + (x1 - x0) // 2
            arr[y - 2 if (x1 - x0) > 6 else y - 1, bx] = LAGOA[7]
    # cintilas soltas
    for k in range(3):
        x, y = r.randrange(3, 29), r.randrange(3, 29)
        if (k + quadro) % 4 in (0, 1) and tuple(arr[y, x]) == tuple(LAGOA[3]) or (k + quadro) % 4 == 0:
            arr[y, x] = LAGOA[6] if (k + quadro) % 2 else LAGOA[5]


def _base_lagoa():
    """Base da lagoa comum a todas as variações: faixas horizontais suaves
    (ondulação larga vista de cima). Só dependem de y, então encaixam em
    qualquer vizinho na horizontal; a transição entre faixas é em xadrez."""
    arr = tela(T, T)
    arr[:] = LAGOA[3]
    for y in range(T):
        for x in range(T):
            # a faixa ondula na horizontal (período de 1 tile: sem costura)
            yy = y + 1.6 * math.sin(2 * math.pi * x / 32 + y * 0.2)
            v = math.sin(2 * math.pi * yy / 32) * 0.6 + math.sin(2 * math.pi * 2 * yy / 32 + 1) * 0.4
            if v > 0.62 or (v > 0.42 and (x + y) % 2 == 0):
                arr[y, x] = LAGOA[4]
            elif v < -0.68 or (v < -0.48 and (x + y) % 2 == 0):
                arr[y, x] = LAGOA[2]
    return arr


def tile_lagoa(var, quadro=0):
    arr = _base_lagoa()
    _marolas(arr, 500 + var * 17, quadro, n=3 + var % 2)
    return arr


def tile_beira(quadro=0):
    """Água em cima, espuma recortada, areia molhada embaixo. A linha da
    espuma usa senos de período inteiro: encaixa com a beira vizinha."""
    arr = tile_lagoa(0, quadro)
    mol = _base_areia(160, molhada=True)
    yy = np.arange(T)
    for x in range(T):
        onda = 13 + 2.2 * math.sin(2 * math.pi * x / 32 + quadro * math.pi / 2) \
            + 1.2 * math.sin(2 * math.pi * 3 * x / 32 + 1 + quadro * math.pi / 2)
        e = round(onda)
        # água rasa (mais clara) logo antes da espuma
        for y in range(max(0, e - 4), e):
            arr[y, x] = LAGOA[5] if y >= e - 2 else LAGOA[4]
        arr[e, x] = ESPUMA[2]
        arr[e + 1, x] = ESPUMA[1]
        arr[e + 2, x] = ESPUMA[0] if (x + quadro) % 3 else MOLHADA[4]
        for y in range(e + 3, T):
            arr[y, x] = mol[y, x]
        # areia recém-molhada brilha logo abaixo da espuma
        if e + 3 < T and (x * 7 + quadro) % 5 == 0:
            arr[e + 3, x] = MOLHADA[4]
    # bolhinhas de espuma soltas na água
    r = _rnd(70 + quadro)
    for _ in range(4):
        x = r.randrange(2, 30)
        y = r.randrange(4, 8)
        arr[y, x] = ESPUMA[1]
    return arr


def tile_quadra(tipo):
    """Fita azul da quadra de vôlei (2 px + sombra), passando em y=15 e x=15
    (mesma posição da 1ª versão)."""
    arr = _base_areia(200 + len(tipo))
    m = 15
    pts = []
    if tipo == "h":
        pts = [(x, m, "h") for x in range(T)]
    elif tipo == "v":
        pts = [(m, y, "v") for y in range(T)]
    else:
        vai_dir = tipo in ("canto_se", "canto_ie", "t_cima")
        vai_baixo = tipo in ("canto_se", "canto_sd")
        xs = range(m, T) if vai_dir else range(0, m + 2)
        ys = range(m, T) if vai_baixo else range(0, m + 2)
        if tipo == "t_cima":
            xs = range(0, T)
            ys = range(0, m + 2)
        pts = [(x, m, "h") for x in xs] + [(m, y, "v") for y in ys]
    # sombra primeiro, depois a fita (luz no lado de cima/esquerda)
    for x, y, o in pts:
        if o == "h":
            arr[y + 2, x] = AREIA[1]
        else:
            arr[y, x + 2] = AREIA[1]
    for x, y, o in pts:
        if o == "h":
            arr[y, x] = FITA[4]
            arr[y + 1, x] = FITA[2]
        else:
            arr[y, x] = FITA[4]
            arr[y, x + 1] = FITA[2]
    for x, y, o in pts:   # costura e areia por cima da fita
        if o == "h" and x % 8 == 3:
            arr[y + 1, x] = FITA[3]
        if (x * 13 + y * 7) % 23 == 0:
            arr[y, x] = AREIA[3]
    return arr


def _placa(arr, x0, y0, w, h, sem, rachada=False):
    """Placa de cimento chanfrada: luz no alto/esquerda, junta embaixo/direita."""
    r = _rnd(sem)
    sub = arr[y0:y0 + h, x0:x0 + w]
    n = ruido_periodico(w, h, sem, ondas=4, kmax=2)
    sub[:] = CIMENTO[4]
    sub[n > 0.7] = CIMENTO[5]
    sub[n < 0.25] = CIMENTO[3]
    for _ in range(w * h // 10):
        sub[r.randrange(h), r.randrange(w)] = CIMENTO[r.choice((2, 3, 5, 6))]
    sub[0, :] = CIMENTO[6]
    sub[:, 0] = CIMENTO[5]
    sub[0, 0] = CIMENTO[6]
    sub[h - 1, :] = CIMENTO[0]
    sub[:, w - 1] = CIMENTO[0]
    sub[h - 2, 1:w - 1] = CIMENTO[2]
    sub[1:h - 1, w - 2] = CIMENTO[2]
    if rachada:
        x, y = w // 2 + 1, 1
        while y < h - 2:
            sub[y, x] = CIMENTO[1]
            if x + 1 < w - 2:
                sub[y, x + 1] = CIMENTO[6]
            y += 1
            x = max(2, min(w - 4, x + r.choice((-1, 0, 0, 1))))


def tile_calcadao(var):
    arr = tela(T, T)
    for i, (x, y) in enumerate(((0, 0), (16, 0), (0, 16), (16, 16))):
        _placa(arr, x, y, 16, 16, 300 + var * 10 + i, rachada=(var == 1 and i == 1))
    if var == 2:
        # placa com folhinha de amendoeira caída e uma mancha de chuva
        _folha_peq(arr, 22, 22)
        for (x, y) in ((5, 5), (6, 5), (5, 6), (7, 6), (6, 7)):
            arr[y, x] = CIMENTO[3]
    return arr


def _folha_peq(arr, x, y):
    for dx, dy, c in ((0, 0, 3), (1, 0, 3), (2, 0, 2), (-1, 1, 2), (0, 1, 2), (1, 1, 1), (2, 1, 1), (0, 2, 1)):
        arr[y + dy, x + dx] = FOLHA_SECA[c]
    arr[y - 1, x + 1] = FOLHA_SECA[4]
    arr[y + 3, x + 1] = CIMENTO[2]


def tile_meio_fio_areia():
    arr = _base_areia(330)
    arr[15, :] = AREIA[1]
    for y in range(16, 26):
        for x in range(T):
            c = CIMENTO[5]
            if y in (16, 17):
                c = CIMENTO[6]
            elif y == 18:
                c = CIMENTO[5]
            elif y >= 23:
                c = CIMENTO[3] if y < 25 else CIMENTO[1]
            else:
                c = CIMENTO[4]
            arr[y, x] = c
        for x in (0, 16):
            arr[18:25, x] = CIMENTO[2]
            arr[18:25, x + 1] = CIMENTO[6]
    r = _rnd(331)
    for _ in range(12):
        arr[r.randrange(19, 23), r.randrange(T)] = CIMENTO[3]
    cal = tile_calcadao(0)
    arr[26:, :] = cal[:6, :]
    arr[26, :] = CIMENTO[1]
    # areia jogada por cima da guia (vento)
    for x in range(T):
        if (x * 5) % 7 < 2:
            arr[16, x] = AREIA[3]
    return arr


def _base_ciclo(sem):
    """Piso vermelho-tijolo: manchas grandes periódicas + grãos de agregado."""
    n = ruido_periodico(T, T, 900, ondas=7, kmax=2)
    arr = tela(T, T)
    arr[:] = CICLO[3]
    arr[n > 0.66] = CICLO[4]
    arr[n < 0.3] = CICLO[2]
    r = _rnd(sem)
    for _ in range(70):
        x, y = r.randrange(T), r.randrange(T)
        k = r.random()
        arr[y, x] = CICLO[1] if k < 0.4 else CICLO[5] if k < 0.8 else CICLO[6]
    return arr


def _tinta(arr, m, sem):
    """Pintura branca de piso: luz em cima, sombra fina embaixo, desgaste."""
    r = _rnd(sem)
    sob = deslocar(m, 0, 1) & ~m
    arr[sob] = CICLO[1]
    arr[m] = TINTA[2]
    arr[m & ~deslocar(m, 0, -1)] = TINTA[1]  # linha de baixo da pintura mais escura
    ys, xs = np.nonzero(m)
    for i in range(len(xs)):
        if r.random() < 0.08:
            arr[ys[i], xs[i]] = TINTA[0]
        elif r.random() < 0.03:
            arr[ys[i], xs[i]] = CICLO[5]


def tile_ciclovia(tipo):
    arr = _base_ciclo(700 + len(tipo))
    m = m_vazia(T, T)
    if tipo == "faixa":
        for x in range(T):
            if x % 16 < 10:
                m[15:17, x] = True
    elif tipo == "borda_cima":
        m[1:4, :] = True
        arr[0, :] = CICLO[0]
    elif tipo == "borda_baixo":
        m[28:31, :] = True
        arr[31, :] = CICLO[0]
    elif tipo == "bicicleta":
        m = m_desenho(T, T, _desenho_bici)
    if m.any():
        _tinta(arr, m, 710 + len(tipo))
    return arr


def _desenho_bici(d):
    d.ellipse([3, 15, 12, 24], outline=255)
    d.ellipse([19, 15, 28, 24], outline=255)
    d.line([7, 19, 13, 12, 22, 12, 23, 19], fill=255)
    d.line([13, 12, 16, 19, 7, 19], fill=255)
    d.line([16, 19, 22, 12], fill=255)
    d.line([11, 9, 15, 9], fill=255)
    d.line([13, 10, 13, 12], fill=255)
    d.line([21, 9, 24, 9], fill=255)
    d.line([22, 10, 22, 12], fill=255)


def _base_asfalto(sem):
    n = ruido_periodico(T, T, 950, ondas=6, kmax=2)
    arr = tela(T, T)
    arr[:] = ASFALTO[2]
    arr[n > 0.68] = ASFALTO[3]
    arr[n < 0.28] = ASFALTO[1]
    r = _rnd(sem)
    for _ in range(80):
        x, y = r.randrange(T), r.randrange(T)
        k = r.random()
        arr[y, x] = ASFALTO[0] if k < 0.35 else ASFALTO[4] if k < 0.85 else ASFALTO[5]
    return arr


def tile_asfalto(tipo):
    arr = _base_asfalto(800 + len(tipo))
    if tipo == "faixa":
        for x in range(T):
            if x % 32 < 18:
                arr[15, x] = AMARELO[3] if x % 5 else AMARELO[2]
                arr[16, x] = AMARELO[2]
                arr[17, x] = AMARELO[0]
        for x in (3, 11, 15):
            arr[16, x] = AMARELO[1]
    elif tipo == "meio_fio":
        cal = tile_calcadao(0)
        arr[:8, :] = cal[:8, :]
        arr[7, :] = CIMENTO[1]
        arr[8, :] = CIMENTO[6]
        arr[9, :] = CIMENTO[5]
        arr[10:13, :] = CIMENTO[4]
        arr[13, :] = CIMENTO[2]
        arr[14, :] = CIMENTO[0]
        for x in (0, 16):
            arr[9:14, x] = CIMENTO[2]
        arr[15, :] = ASFALTO[0]
        arr[16, :] = ASFALTO[1]
    elif tipo == "remendo":
        for y in range(8, 22):
            for x in range(6, 26):
                if (x - 16) ** 2 / 100 + (y - 15) ** 2 / 49 <= 1:
                    arr[y, x] = ASFALTO[1] if (x + y) % 5 else ASFALTO[0]
        linha(arr, 7, 13, 12, 9, ASFALTO[4])
    return arr


def tile_grama(sem):
    n = ruido_periodico(T, T, 960, ondas=7, kmax=2)
    arr = tela(T, T)
    arr[:] = GRAMA[2]
    arr[n > 0.62] = GRAMA[3]
    arr[n < 0.3] = GRAMA[1]
    r = _rnd(sem)
    for _ in range(26):   # tufos: 2 folhinhas claras em "v" com sombra no pé
        x, y = r.randrange(T), r.randrange(T)
        arr[y, x] = GRAMA[0]
        arr[(y - 1) % T, (x - 1) % T] = GRAMA[4]
        arr[(y - 1) % T, (x + 1) % T] = GRAMA[4]
        arr[(y - 2) % T, (x - 1) % T] = GRAMA[5]
    if sem % 2:   # florzinhas (trevo) em uma variação
        for (x, y) in ((8, 9), (22, 20), (14, 26)):
            arr[y, x] = hx("#fff4d8"); arr[y - 1, x] = hx("#f6e6a8"); arr[y, x + 1] = hx("#f6e6a8")
            arr[y + 1, x] = GRAMA[0]
    return arr


ATLAS = [
    ("lagoa_0", lambda: tile_lagoa(0)), ("lagoa_1", lambda: tile_lagoa(1)),
    ("lagoa_2", lambda: tile_lagoa(2)), ("lagoa_3", lambda: tile_lagoa(3)),
    ("beira_lagoa", lambda: tile_beira(0)), ("areia_molhada", tile_areia_molhada),
    ("areia_1", lambda: tile_areia(1)), ("areia_2", lambda: tile_areia(2)),
    ("areia_3", lambda: tile_areia(3)), ("quadra_h", lambda: tile_quadra("h")),
    ("quadra_v", lambda: tile_quadra("v")), ("quadra_canto_se", lambda: tile_quadra("canto_se")),
    ("quadra_canto_sd", lambda: tile_quadra("canto_sd")), ("quadra_canto_ie", lambda: tile_quadra("canto_ie")),
    ("quadra_canto_id", lambda: tile_quadra("canto_id")), ("quadra_t_cima", lambda: tile_quadra("t_cima")),
    ("meio_fio_areia", tile_meio_fio_areia), ("calcadao_1", lambda: tile_calcadao(0)),
    ("calcadao_2", lambda: tile_calcadao(1)), ("ciclovia_faixa", lambda: tile_ciclovia("faixa")),
    ("ciclovia_lisa", lambda: tile_ciclovia("lisa")), ("ciclovia_borda_cima", lambda: tile_ciclovia("borda_cima")),
    ("ciclovia_borda_baixo", lambda: tile_ciclovia("borda_baixo")), ("ciclovia_bicicleta", lambda: tile_ciclovia("bicicleta")),
    ("meio_fio_rua", lambda: tile_asfalto("meio_fio")), ("asfalto", lambda: tile_asfalto("liso")),
    ("asfalto_faixa", lambda: tile_asfalto("faixa")), ("grama", lambda: tile_grama(960)),
    # novos (casas 28 a 31, antes vazias)
    ("areia_4", lambda: tile_areia(4)), ("calcadao_3", lambda: tile_calcadao(2)),
    ("grama_2", lambda: tile_grama(961)), ("asfalto_remendo", lambda: tile_asfalto("remendo")),
]


def atlas():
    img = Image.new("RGBA", (8 * T, 4 * T), (0, 0, 0, 0))
    for i, (_, f) in enumerate(ATLAS):
        img.paste(para_img(f()), ((i % 8) * T, (i // 8) * T))
    return img


def atlas_txt():
    linhas = ["# tileset_marica.png: tiles 32x32, 8 colunas. indice = linha*8 + coluna",
              "# 2a versao (2026-11-24, tools/pixelart/marica_v2.py). Indices 0-27 iguais aos da 1a versao;",
              "# 28-31 sao NOVOS (variacoes para quebrar a repeticao).",
              "# indice  coluna,linha  nome"]
    for i, (n, _) in enumerate(ATLAS):
        linhas.append(f"{i:3d}     {i % 8},{i // 8}          {n}")
    linhas += ["",
               "# Variacoes que se misturam sem emenda (sortear por celula):",
               "#   lagoa: 0,1,2,3      areia: 6,7,8,28      calcadao: 17,18,29",
               "#   grama: 27,30        asfalto: 25,31",
               "# Animados (arquivos separados, quadros 32x32):",
               "# lagoa_anim.png        = lagoa_0 cintilando (4 quadros em tira 128x32)",
               "# lagoa_var_anim.png    = NOVO: as 4 variacoes da lagoa animadas, 4 linhas (variacao) x 4",
               "#                         colunas (quadro) = 128x128. Sortear a linha por celula.",
               "# beira_lagoa_anim.png  = beira_lagoa com a espuma indo e voltando (4 quadros 128x32)",
               "# Ordem sugerida do mapa (de cima para baixo): montanhas_fundo (parallax) > lagoa >",
               "# beira_lagoa > areia_molhada > areia (quadras com quadra_*) > meio_fio_areia >",
               "# calcadao (letreiro_marica por cima) > ciclovia_borda_cima > ciclovia_faixa >",
               "# ciclovia_borda_baixo > meio_fio_rua > asfalto_faixa > asfalto"]
    return "\n".join(linhas) + "\n"


def lagoa_anim():
    return folha([tile_lagoa(0, q) for q in range(4)])


def lagoa_var_anim():
    img = Image.new("RGBA", (4 * T, 4 * T), (0, 0, 0, 0))
    for v in range(4):
        for q in range(4):
            img.paste(para_img(tile_lagoa(v, q)), (q * T, v * T))
    return img


def beira_lagoa_anim():
    return folha([tile_beira(q) for q in range(4)])
