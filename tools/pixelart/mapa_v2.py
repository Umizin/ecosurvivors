"""Bueiro e ecoponto, 2ª versão (2026-11-24). Mesmos nomes, tamanhos e
quadros de `mapa_objetos.py` (48×48; bueiro entupido 4 quadros; ecoponto
abrindo 6 quadros). O círculo de carga (branco) continua o da 1ª versão.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np

from pincel import (hx, rampa, tela, para_img, m_vazia, m_elipse, m_ret, m_poli, m_ret_arred,
                    m_desenho, deslocar, dilatar, erodir, peca, contorno_seletivo, contorno_externo,
                    sombra_chao, px, linha, folha, misturar, compor)

W = H = 48
FERRO = rampa("#16141c", "#2a2832", "#3c3a46", "#52505c", "#6e6c7a", "#a8a6b4")
GOSMA = rampa("#1e2a10", "#34461a", "#4a6024", "#647a30", "#86983e", "#c4d07a")
TEAL = rampa("#0c3436", "#165456", "#207472", "#2e9890", "#4cbcb0", "#a8ece0")
CINZA_E = rampa("#1e2428", "#323c42", "#48545a", "#5e6c72", "#7c8c90", "#b8c8c8")
BRANCO = rampa("#4a4458", "#9a94a8", "#c4c0cc", "#e4e2e8", "#f6f5f8", "#ffffff")
OURO = rampa("#5a3606", "#94600e", "#c88c1a", "#eab432", "#ffd866", "#fff8d0")


def _grelha(a, cx, cy, r, limpa=False):
    """Tampa de bueiro redonda em 3/4: aro com volume, fendas com fundo
    escuro e luz na borda de baixo de cada fenda."""
    ry = r * 0.78
    aro = m_elipse(W, H, cx - r, cy - ry, cx + r, cy + ry + 2)
    peca(a, aro, FERRO, "esfera")
    tampa = m_elipse(W, H, cx - r + 3, cy - ry + 3, cx + r - 3, cy + ry - 1)
    peca(a, tampa, FERRO, "plano", contorno=False, brilho=False, deslocar_luz=-0.05)
    a[tampa & ~deslocar(tampa, 0, 1)] = FERRO[1]    # rebaixo: sombra em cima
    a[tampa & ~deslocar(tampa, 0, -1)] = FERRO[4]
    for k in range(-3, 4):   # fendas
        y = int(cy + k * 2.6)
        for x in range(int(cx - r + 6), int(cx + r - 5)):
            if tampa[y, x] and tampa[y, x - 2] and tampa[y, x + 2]:
                a[y, x] = hx("#08070c")
                a[y + 1, x] = FERRO[4] if not limpa else FERRO[5]
    if limpa:
        for (x, y) in ((cx - r + 4, cy - ry + 3), (cx + r - 5, cy + ry - 2)):
            x, y = int(x), int(y)
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                px(a, x + dx, y + dy, BRANCO[5] if (dx, dy) == (0, 0) else BRANCO[3])


def bueiro_entupido(q):
    """Gosma de esgoto subindo pelas fendas e se espalhando; uma bolha cresce
    e estoura; fedor sobe; lixo preso na grelha (bituca e embalagem)."""
    a = tela(W, H)
    r = random.Random(4)
    cresce = [0, 1, 2, 1][q]
    poca = m_vazia(W, H)
    for (dx, dy, rx, ry) in ((0, 4, 20, 12), (-12, 8, 9, 6), (13, 9, 9, 5), (-4, 14, 10, 5), (8, -3, 8, 5)):
        poca |= m_elipse(W, H, 24 + dx - rx - cresce, 28 + dy - ry - cresce // 2, 24 + dx + rx + cresce, 28 + dy + ry + cresce // 2)
    sombra = deslocar(poca, 0, 1) & ~poca
    a[sombra] = (30, 36, 20, 140)
    peca(a, poca, GOSMA, "auto", raio=3, forca=1.3, ruido=0.05, semente=q)
    _grelha(a, 24, 26, 14)
    # gosma saindo pelas fendas
    for k in (0, 1):
        y = int(26 + k * 2.6)
        for x in range(16, 32):
            if (x + k * 4 + q) % 8 < 3 and tuple(a[y, x][:3]) == (8, 7, 12):
                a[y, x] = GOSMA[3]
                a[y + 1, x] = GOSMA[2]
    # lixo preso: bituca e pedaço de embalagem
    a[33, 12:16] = hx("#f4ecd8"); a[33, 16:18] = hx("#e08a3c"); a[34, 12:18] = hx("#b8aa90")
    emb = m_poli(W, H, [(30, 31), (36, 30), (37, 34), (31, 35)])
    peca(a, emb, rampa("#4a0e10", "#8a1c1c", "#c8302a", "#e85a40", "#ff9a7a"), "plano", brilho=False)
    a[32, 32:35] = hx("#f4d040")
    # bolha que cresce e estoura
    b = [(1, 0), (2, 1), (3, 1), (0, 0)][q]
    if b[0]:
        bm = m_elipse(W, H, 34 - b[0], 38 - b[0], 34 + b[0], 38 + b[0])
        peca(a, bm, GOSMA, "esfera")
        px(a, 34 - b[0] // 2, 38 - b[0] // 2 - 0, GOSMA[5])
    else:
        for (x, y) in ((31, 37), (37, 37), (34, 35), (32, 40), (36, 40)):
            a[y, x] = GOSMA[4]
    # fedor: duas fitas onduladas subindo (verde translúcido)
    for j, x0 in enumerate((17, 30)):
        for y in range(2, 14):
            x = x0 + round(1.5 * math.sin((y + q * 2 + j * 3) * 0.7))
            al = int(200 * (y - 1) / 13)
            a[y, x] = (150, 176, 90, al)
            if y % 3 == 0:
                a[y, x + 1] = (190, 210, 130, al)
    return a


def bueiro_entupido_anim():
    return folha([bueiro_entupido(q) for q in range(4)])


def bueiro_consertado():
    a = tela(W, H)
    molhado = m_elipse(W, H, 6, 16, 42, 42)
    a[molhado] = (70, 60, 60, 60)    # chão ainda molhado em volta
    _grelha(a, 24, 26, 14, limpa=True)
    return para_img(a)


def _triangulo_setas(a, cx, cy, cor, cor_luz):
    tri = m_desenho(W, H, lambda d: d.polygon([(cx, cy - 6), (cx + 6.5, cy + 5), (cx - 6.5, cy + 5)], outline=255, width=2))
    a[tri] = cor
    a[tri & ~deslocar(tri, 0, 1)] = cor_luz
    for (x, y) in ((cx + 3, cy - 1), (cx, cy + 5), (cx - 3, cy - 1)):   # pontas de seta
        x, y = int(round(x)), int(round(y))
        for dx, dy in ((0, 0), (1, 0), (0, 1), (-1, 0), (0, -1)):
            px(a, x + dx, y + dy, cor_luz)


def ecoponto(abertura=0.0, brilho=0, tremor=0):
    """Contêiner de ecoponto em 3/4: frente teal com placa branca e o
    triângulo de 3 setas, tampa que gira para trás, luz dourada de dentro."""
    a = tela(W, H)
    sombra_chao(a, 4, 39, 44, 47, 90)
    for x in (10, 34):   # rodinhas
        peca(a, m_elipse(W, H, x, 40, x + 5, 45), FERRO, "esfera")
    frente = m_ret_arred(W, H, 6, 20, 41, 42, 2)
    peca(a, frente, TEAL, "frente", brilho=False)
    lado = m_ret(W, H, 38, 21, 41, 41)
    a[lado & frente] = TEAL[1]
    for x in (11, 36):   # frisos verticais
        a[22:41, x] = TEAL[2]; a[22:41, x + 1] = TEAL[4]
    # placa
    placa = m_ret_arred(W, H, 15, 25, 32, 38, 2)
    peca(a, placa, BRANCO, "plano", brilho=False)
    _triangulo_setas(a, 23.5, 31.5, TEAL[2], TEAL[4])
    # boca (aparece quando a tampa abre)
    boca = m_ret(W, H, 7, 14, 40, 20)
    if abertura > 0:
        a[boca] = hx("#0e1a1c")
        if brilho:
            cores = [None, hx("#c89030"), hx("#f4c850"), hx("#fff0b0")]
            luz = m_elipse(W, H, 10, 15 - brilho, 37, 24)
            a[luz & boca] = cores[brilho]
            a[m_elipse(W, H, 16, 17 - brilho, 31, 22) & boca] = cores[min(3, brilho + 1)] if brilho < 3 else hx("#ffffff")
    else:
        a[boca] = TEAL[2]
    # borda de cima do contêiner
    peca(a, m_ret_arred(W, H, 5, 18, 42, 21, 1), TEAL, "cil_h", brilho=False)
    # tampa: fechada = placa grossa em cima; abrindo = sobe e fica mais fina
    alt = int(round(7 - abertura * 5))
    y0 = int(round(12 - abertura * 9))
    tampa = m_ret_arred(W, H, 5, y0, 42, y0 + alt, 2)
    peca(a, tampa, TEAL, "plano" if abertura < 0.5 else "frente", brilho=False)
    a[tampa & ~deslocar(tampa, 0, 1)] = TEAL[5]
    a[tampa & ~deslocar(tampa, 0, -1)] = TEAL[1]
    if abertura < 0.5:
        peca(a, m_ret_arred(W, H, 19, y0 + 2, 28, y0 + 4, 1), CINZA_E, "cil_h", brilho=False)   # puxador
    # raios de luz saindo
    if brilho >= 2:
        for i, x in enumerate((12, 18, 24, 30, 36)):
            topo = 2 + (i % 2) * 3
            for y in range(topo, 15):
                if a[y, x][3] == 0 or y < y0:
                    a[y, x] = (255, 232, 140, 150 if brilho == 2 else 210)
        for (x, y) in ((9, 4), (39, 6), (24, 1)):
            if brilho == 3 or (x + brilho) % 2:
                for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                    px(a, x + dx, y + dy, (255, 255, 255, 255) if (dx, dy) == (0, 0) else (255, 240, 180, 220))
    if tremor:
        b = tela(W, H)
        b[:, max(0, tremor):W + min(0, tremor)] = a[:, max(0, -tremor):W - max(0, tremor)]
        a = b
    return a


def ecoponto_abrindo_anim():
    passos = ((0, 0, -1), (0, 0, 1), (0.35, 1, 0), (0.7, 2, 0), (1, 3, 0), (1, 2, 0))
    return folha([ecoponto(ab, br, tr) for ab, br, tr in passos])


ARQUIVOS = {
    "assets/mapa/bueiro_entupido_anim.png": bueiro_entupido_anim,
    "assets/mapa/bueiro_consertado.png": bueiro_consertado,
    "assets/mapa/ecoponto_fechado.png": lambda: para_img(ecoponto(0, 0)),
    "assets/mapa/ecoponto_abrindo_anim.png": ecoponto_abrindo_anim,
    "assets/mapa/ecoponto_aberto.png": lambda: para_img(ecoponto(1, 2)),
}
