"""Fundo da orla de Maricá, 2ª versão (2026-11-24): letreiro MARICÁ pintado no
piso e montanhas do outro lado da lagoa (parallax). Mesmos nomes e tamanhos
da 1ª versão (`letreiro_marica.png` 192×64, `montanhas_fundo.png` 512×128,
repete na horizontal).

Só o NOME da cidade: sem brasão, sem logotipo oficial. As montanhas são
genéricas (serra verde com casinhas), sem copiar foto ou mapa.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np

from pincel import (hx, rampa, tela, para_img, m_vazia, m_elipse, m_ret, m_desenho, dilatar, erodir,
                    deslocar, peca, misturar)
from marica_v2 import LAGOA, AREIA

# Letras desenhadas como TRAÇOS (polilinhas de 5 px) numa caixa 23×34: fica
# redondo e com diagonais limpas (o "M" e o "A"), coisa que a grade de blocos
# da 1ª versão não conseguia.
TRACOS = {
    "M": [[(2, 32), (2, 2), (11, 18), (20, 2), (20, 32)]],
    "A": [[(2, 32), (2, 9), (4, 4), (8, 2), (14, 2), (18, 4), (20, 9), (20, 32)], [(2, 19), (20, 19)]],
    "R": [[(2, 32), (2, 2), (14, 2), (18, 4), (20, 9), (18, 14), (14, 17), (2, 17)], [(11, 17), (20, 32)]],
    "I": [[(4, 2), (18, 2)], [(11, 2), (11, 32)], [(4, 32), (18, 32)]],
    "C": [[(20, 5), (16, 2), (8, 2), (4, 4), (2, 9), (2, 25), (4, 30), (8, 32), (16, 32), (20, 29)]],
}
VERM_L = rampa("#5a1410", "#8c2219", "#b5321f", "#d6452a", "#ec6a3c", "#ffb27a")
AMAR_L = [hx("#e8a420"), hx("#f6c843"), hx("#ffe58a")]
BRANCO_L = [hx("#cfc6b8"), hx("#efe9de"), hx("#fffdf6")]


def letreiro():
    W, H = 192, 64
    a = tela(W, H)
    rnd = random.Random(5)
    y0, passo, x0 = 22, 28, 15
    full = m_vazia(W, H)
    caixas = []
    for i, ch in enumerate("MARICA"):
        x = x0 + i * passo
        caixas.append((x, y0))
        full |= m_desenho(W, H, lambda d, x=x, ch=ch: [d.line([(x + px_, y0 + py_) for px_, py_ in t], fill=255, width=5, joint="curve") for t in TRACOS[ch]])
    xa = caixas[-1][0]
    full |= m_desenho(W, H, lambda d: d.line([(xa + 9, y0 - 4), (xa + 16, y0 - 10)], fill=255, width=4))   # acento do Á
    # 1) sombra pintada (para baixo/direita) e borda branca grossa
    borda_b = dilatar(full, 2)
    sombra = deslocar(borda_b, 2, 2) & ~borda_b
    a[sombra] = (70, 50, 58, 110)
    a[borda_b] = BRANCO_L[1]
    a[borda_b & ~deslocar(borda_b, 0, -1)] = BRANCO_L[0]
    a[borda_b & ~deslocar(borda_b, 0, 1)] = BRANCO_L[2]
    # 2) letra vermelha com volume
    peca(a, full, VERM_L, "auto", raio=3, forca=1.6)
    # 3) metade de cima pintada de amarelo (as cores da orla), transição em xadrez
    miolo = erodir(full, 1)
    yy, xx = np.mgrid[0:H, 0:W]
    meio = y0 + 13
    amarelo = miolo & ((yy < meio) | ((yy == meio) & ((xx % 2) == 0)))
    amarelo &= ~(yy < y0 - 2)
    a[amarelo] = AMAR_L[1]
    a[amarelo & ~deslocar(miolo, 0, 1)] = AMAR_L[2]
    a[amarelo & ~deslocar(miolo, -1, 0)] = AMAR_L[0]
    # 4) desgaste da tinta
    ys, xs = np.nonzero(borda_b)
    for i in range(len(xs)):
        if rnd.random() < 0.02:
            a[ys[i], xs[i]] = VERM_L[2] if full[ys[i], xs[i]] else BRANCO_L[0]
    return para_img(a)


# ------------------------------------------------------------ montanhas ----

CEU = [hx(c) for c in ("#7fb6de", "#94c4e6", "#aad2ec", "#c2def0", "#dbe8ee", "#efeee4", "#f8f0dc")]
NUVEM = rampa("#8a9cc0", "#b4c2dc", "#d4dcec", "#eef2f8", "#ffffff", "#ffffff")
LONGE = [hx(c) for c in ("#7c8fb0", "#8ea2c0", "#a2b4cc", "#b6c4d6")]
MEIO = [hx(c) for c in ("#4e7a7a", "#5e8c84", "#729e8e", "#88b098", "#a0c2a6")]
PERTO = [hx(c) for c in ("#244a2c", "#2e5e30", "#3c7436", "#4e8a3c", "#68a24a", "#88ba5c")]
CASAS = ["#f2e8da", "#f4c8a8", "#f4d070", "#a8d0e0", "#e8a0a0", "#c8e0a0", "#f0b070"]


def _serra(W, base, amp, harm, sem):
    """Altura da serra por coluna, periódica em W (soma de senos inteiros)."""
    r = random.Random(sem)
    fs = [(k, r.uniform(0, 2 * math.pi), r.uniform(0.4, 1) / k ** 0.8) for k in harm]
    xs = np.arange(W)
    h = sum(a * np.sin(2 * math.pi * k * xs / W + f) for k, f, a in fs)
    h = (h - h.min()) / (h.max() - h.min())
    return base - h * amp


def _camada(a, topo, y_fim, cores, sem, textura=0.0, ravinas=0.25):
    """Pinta uma camada de serra: luz pela inclinação (encosta virada para a
    esquerda pega sol), ravinas descendo, e a base mais clara (névoa)."""
    H, W = a.shape[:2]
    incl = np.roll(topo, -2) - np.roll(topo, 2)   # >0: desce para a direita (encosta à direita do pico)
    r = random.Random(sem)
    rav = _serra(W, 0, 1, (7, 11, 17, 23), sem + 1)
    for x in range(W):
        y0 = int(round(topo[x]))
        for y in range(max(0, y0), y_fim):
            prof = (y - topo[x]) / max(1, y_fim - topo[x])
            l = 0.5 - incl[x] * 0.18
            if ravinas:
                l += ravinas * math.sin((x + (y - topo[x]) * 0.8 * (1 if incl[x] < 0 else -1)) * 0.35 + rav[x] * 6)
            l += prof * 0.35
            if textura:
                l += r.uniform(-textura, textura)
            i = int(np.clip(l * (len(cores) - 1) + 0.5, 0, len(cores) - 1))
            if (x + y) % 2 and abs(l * (len(cores) - 1) + 0.5 - round(l * (len(cores) - 1) + 0.5)) < 0.12:
                i = max(0, i - 1)   # xadrez só na fronteira entre tons
            a[y, x] = cores[i]
        if 0 <= y0 < H:
            a[y0, x] = cores[min(len(cores) - 1, 2 if incl[x] < 0 else 1)]


def _nuvem(a, cx, cy, escala, sem):
    H, W = a.shape[:2]
    r = random.Random(sem)
    m = m_vazia(W, H)
    bolas = [(0, 0, 9), (-11, 3, 7), (11, 3, 7), (-5, -4, 7), (6, -5, 8), (-18, 6, 5), (18, 6, 5)]
    for dx, dy, rr in bolas:
        rr = rr * escala
        m |= m_elipse(W, H, cx + dx * escala - rr, cy + dy * escala - rr * 0.8, cx + dx * escala + rr, cy + dy * escala + rr * 0.8)
    m &= ~m_ret(W, H, 0, int(cy + 7 * escala), W, H)   # base reta
    peca(a, m, NUVEM, "auto", raio=5, forca=1.2, contorno=True)


def montanhas_fundo():
    W, H = 512, 128
    a = tela(W, H)
    # céu em faixas com xadrez entre elas (gradiente de pixel art)
    for y in range(H):
        t = y / 96
        f = t * (len(CEU) - 1)
        i = min(len(CEU) - 1, int(f))
        for x in range(W):
            j = i + 1 if (f - i > 0.5 and (x + y) % 2 == 0) or f - i > 0.8 else i
            a[y, x] = CEU[min(j, len(CEU) - 1)]
    # nuvens (posições longe das bordas laterais para repetir sem corte)
    for (cx, cy, e, s) in ((50, 22, 1.1, 1), (170, 14, 0.8, 2), (300, 26, 1.3, 3), (430, 16, 0.9, 4)):
        _nuvem(a, cx, cy, e, s)
    # 3 camadas de serra
    _camada(a, _serra(W, 74, 40, (1, 2, 3, 5), 10), 110, LONGE, 1, ravinas=0.1)
    _camada(a, _serra(W, 92, 26, (2, 3, 4, 7), 20), 112, MEIO, 2, ravinas=0.18)
    perto = _serra(W, 104, 22, (3, 4, 6, 9), 30)
    _camada(a, perto, 114, PERTO, 3, textura=0.12, ravinas=0)
    # mata: copinhas redondas no alto dos morros próximos
    r = random.Random(7)
    for x in range(0, W, 3):
        y = int(perto[x])
        if y < 110 and r.random() < 0.8:
            for dx, dy, c in ((0, -1, 4), (1, -1, 5), (-1, 0, 3), (2, 0, 3), (0, 0, 4), (1, 0, 4)):
                if 0 <= x + dx < W:
                    a[y + dy, (x + dx) % W] = PERTO[c]
    # casinhas na beira da lagoa (fachada clara, telhado de barro)
    x = 4
    while x < W - 10:
        w = r.choice((6, 7, 8, 10))
        h = r.choice((5, 6, 7, 9))
        c = hx(r.choice(CASAS))
        yb = 114
        a[yb - h:yb, x:x + w] = c
        a[yb - h:yb, x + w - 1] = misturar(c, (40, 30, 40, 255), 0.25)
        tel = hx(r.choice(("#b8442c", "#c85a34", "#9e3a2a")))
        a[yb - h - 2, x + 1:x + w - 1] = tel
        a[yb - h - 1, x:x + w] = misturar(tel, (0, 0, 0, 255), 0.2)
        a[yb - h - 2, x + 1] = misturar(tel, (255, 255, 255, 255), 0.3)
        for jx in range(x + 1, x + w - 2, 3):   # janelinhas
            a[yb - h + 2, jx] = hx("#4a5a70")
        x += w + r.choice((1, 2, 3, 5, 9))
    # faixa de areia e água da lagoa (mesmas cores dos tiles)
    a[114:116, :] = AREIA[3]
    a[116, :] = AREIA[1]
    for y in range(117, H):
        for x in range(W):
            a[y, x] = LAGOA[4] if y < 119 else LAGOA[3]
    for y in range(118, H, 3):   # reflexos horizontais
        for x in range((y * 7) % 11, W, 13):
            a[y, x:x + 4] = LAGOA[5]
    return para_img(a)
