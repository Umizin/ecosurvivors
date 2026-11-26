"""Efeitos, 2ª versão (2026-11-24). Mesmos nomes, tamanhos e quadros:
  puf_anim 5×32×32, confete_anim 4×8×8 (BRANCO: o Godot tinge), estrela_anim
  4×16×16 (BRANCO), faisca_dourada_anim 4×16×16, brilho_dourado_anim 4×48×48
  (aura semitransparente ATRÁS do item), poeira_passo_anim 4×16×16.
Os brancos usam tons de cinza-claro para o volume: depois do modulate ficam
tons da cor da lixeira (claro/escuro), não uma mancha chapada.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np

from pincel import (hx, rampa, tela, para_img, m_vazia, m_elipse, m_ret, m_poli, deslocar,
                    dilatar, erodir, peca, px, folha)

FUMACA = rampa("#7a6e96", "#a89cc4", "#cec6e2", "#e8e4f4", "#f8f6fc", "#ffffff")
CINZA_B = rampa("#8a8a8a", "#b4b4b4", "#d2d2d2", "#e8e8e8", "#f6f6f6", "#ffffff")
OURO = rampa("#7a4a0a", "#b8761a", "#e0a42a", "#f4c84a", "#ffe48a", "#fffbe0")
AREIA = rampa("#9a7a54", "#bea078", "#d6ba92", "#e8d0aa", "#f4e2c2", "#fff4e0")


def _nuvem(a, bolas, rp, alfa=255):
    h, w = a.shape[:2]
    m = m_vazia(w, h)
    for (cx, cy, r) in bolas:
        m |= m_elipse(w, h, cx - r, cy - r, cx + r, cy + r)
    peca(a, m, rp, "auto", raio=4, forca=1.3)
    if alfa < 255:
        a[m, 3] = alfa
    return m


def puf_anim():
    quadros = []
    # 0: clarão
    a = tela(32, 32)
    peca(a, m_elipse(32, 32, 11, 11, 20, 20), CINZA_B, "esfera", contorno=False)
    anel = m_elipse(32, 32, 8, 8, 23, 23) & ~m_elipse(32, 32, 9, 9, 22, 22)
    a[anel] = (255, 255, 255, 200)
    quadros.append(a)
    # 1-2: nuvem crescendo com estrelinhas
    for k, (esc, est) in enumerate(((0.75, 2), (1.0, 4))):
        a = tela(32, 32)
        bolas = [(16, 17, 7), (10, 19, 5), (22, 19, 5), (13, 12, 5), (20, 12, 5)]
        _nuvem(a, [(16 + (x - 16) * esc, 17 + (y - 17) * esc, r * esc) for x, y, r in bolas], FUMACA)
        for (x, y) in ((4, 6), (27, 5), (3, 26), (28, 27))[:est]:
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                px(a, x + dx, y + dy, (255, 246, 200, 255) if (dx, dy) == (0, 0) else (255, 230, 150, 200))
        quadros.append(a)
    # 3: nuvem se desfazendo em tufos
    a = tela(32, 32)
    for (x, y, r) in ((8, 20, 5), (24, 20, 5), (16, 9, 5), (15, 22, 4)):
        _nuvem(a, [(x, y, r)], FUMACA, 220)
    quadros.append(a)
    # 4: fiapos finais
    a = tela(32, 32)
    for (x, y, r) in ((5, 22, 3), (27, 22, 3), (16, 5, 3)):
        _nuvem(a, [(x, y, r)], FUMACA, 130)
    quadros.append(a)
    return folha(quadros)


def confete_anim():
    """Papelzinho girando no ar: a largura muda e a face vira (claro/escuro)."""
    quadros = []
    formas = [((1, 3), (6, 4)), ((2, 2), (5, 5)), ((3, 1), (4, 6)), ((2, 2), (5, 5))]
    for q, ((x0, y0), (x1, y1)) in enumerate(formas):
        a = tela(8, 8)
        if q == 1:
            m = m_poli(8, 8, [(1, 5), (5, 1), (6, 2), (2, 6)])
        elif q == 3:
            m = m_poli(8, 8, [(2, 1), (6, 5), (5, 6), (1, 2)])
        else:
            m = m_ret(8, 8, x0, y0, x1, y1)
        a[m] = CINZA_B[4] if q % 2 == 0 else CINZA_B[2]
        a[m & ~deslocar(m, 0, 1)] = CINZA_B[5]
        a[m & ~deslocar(m, 0, -1)] = CINZA_B[1]
        quadros.append(a)
    return folha(quadros)


def _estrela(a, cx, cy, braco, rp, diag=0):
    """Estrela de 4 pontas: braços afinando, núcleo claro, diagonais curtas."""
    for i in range(1, braco + 1):
        c = rp[4] if i < braco * 0.5 else rp[2]
        for dx, dy in ((i, 0), (-i, 0), (0, i), (0, -i)):
            px(a, cx + dx, cy + dy, c)
    for dx, dy in ((1, 1), (-1, -1), (1, -1), (-1, 1)):
        px(a, cx + dx, cy + dy, rp[3])
    for i in range(2, diag + 2):
        for dx, dy in ((i, i), (-i, -i), (i, -i), (-i, i)):
            px(a, cx + dx, cy + dy, rp[2])
    px(a, cx, cy, rp[5])
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        px(a, cx + dx, cy + dy, rp[5])


def estrela_anim():
    return folha([_q_estrela(b, d, CINZA_B) for b, d in ((2, 0), (5, 1), (7, 2), (4, 0))])


def _q_estrela(b, d, rp):
    a = tela(16, 16)
    _estrela(a, 7, 7, b, rp, d)
    return a


def faisca_dourada_anim():
    return folha([_q_estrela(b, d, OURO) for b, d in ((1, 0), (4, 1), (6, 2), (3, 0))])


def brilho_dourado_anim():
    """Aura dourada (fica ATRÁS do item: não muda a cor dele, não entrega a
    lixeira). Anéis de alfa em 3 degraus + raios girando + faíscas."""
    quadros = []
    yy, xx = np.mgrid[0:48, 0:48]
    c = 23.5
    d = np.hypot(xx - c, yy - c)
    ang = np.arctan2(yy - c, xx - c)
    for q in range(4):
        a = tela(48, 48)
        pulso = [0, 1, 2, 1][q]
        r0 = 16 + pulso
        a[d < r0 + 5] = (255, 214, 90, 60)
        a[d < r0 + 2] = (255, 222, 110, 110)
        a[d < r0 - 3] = (255, 234, 150, 150)
        raios = (np.cos(ang * 6 + q * math.pi / 6) > 0.8) & (d < r0 + 7) & (d > 6)
        a[raios] = (255, 240, 170, 190)
        aro = (d >= r0 + 1.5) & (d < r0 + 2.5)
        a[aro] = (255, 244, 190, 200)
        r = random.Random(q)
        for _ in range(3):
            t = r.uniform(0, 2 * math.pi)
            x, y = int(c + math.cos(t) * (r0 + 3)), int(c + math.sin(t) * (r0 + 3))
            _estrela(a, x, y, 2, OURO)
        quadros.append(a)
    return folha(quadros)


def poeira_passo_anim():
    quadros = []
    for q in range(4):
        a = tela(16, 16)
        esc = [0.6, 1.0, 1.2, 1.1][q]
        al = [255, 230, 170, 100][q]
        bolas = [(6, 11, 3 * esc), (10, 11, 2.5 * esc), (8, 9 - q, 2.2 * esc)]
        _nuvem(a, bolas, AREIA, al)
        quadros.append(a)
    return folha(quadros)


ARQUIVOS = {
    "assets/efeitos/puf_anim.png": puf_anim,
    "assets/efeitos/confete_anim.png": confete_anim,
    "assets/efeitos/estrela_anim.png": estrela_anim,
    "assets/efeitos/faisca_dourada_anim.png": faisca_dourada_anim,
    "assets/efeitos/brilho_dourado_anim.png": brilho_dourado_anim,
    "assets/efeitos/poeira_passo_anim.png": poeira_passo_anim,
}
