"""Itens 16×16, ícones 16×16, tampinha, moeda e gema de XP, 2ª versão
(2026-11-24). Mesmos nomes, tamanhos e número de quadros da 1ª versão.

Como cada ícone é feito: peças (máscaras) pintadas com rampa e forma
(`pincel.peca`, sem contorno interno, que comeria metade do desenho em 16 px),
detalhes à mão (pixel a pixel) e, no fim, um contorno de 1 px POR FORA,
colorido com o tom escuro da parte que ele contorna (`contorno_externo`).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math

import numpy as np
from PIL import Image

from pincel import (hx, rampa, tela, para_img, m_vazia, m_elipse, m_ret, m_poli, m_ret_arred,
                    m_desenho, deslocar, dilatar, erodir, peca, contorno_externo, px, linha, folha,
                    misturar)

W = H = 16

# Rampas: [contorno, sombra2, sombra1, base, luz, brilho]
AZUL_AGUA = rampa("#123a6a", "#1f5c9e", "#2f7ccc", "#4aa0e6", "#86c8f6", "#e8f8ff")
TEAL = rampa("#0e3a3a", "#1a5c58", "#25807a", "#36a49a", "#62c8b8", "#c8f4e8")
VERM = rampa("#4a1010", "#801c1c", "#b02a26", "#d8443a", "#f07a62", "#ffd0c0")
LARANJA = rampa("#5a2408", "#a04414", "#d86a1e", "#f48c2c", "#ffb85a", "#fff0c8")
AMAR = rampa("#5a3a06", "#a06a10", "#d49a1c", "#f2c43a", "#ffe27a", "#fffbe0")
OURO = rampa("#4a2c08", "#8a5a10", "#c08a1c", "#e8b432", "#ffd860", "#fff6c8")
PRATA = rampa("#2e3440", "#5e6878", "#8a94a4", "#b4bcc8", "#dce2ea", "#ffffff")
MADEIRA = rampa("#3a2210", "#6a3e1e", "#94582c", "#b8763c", "#d69a5a", "#f4d0a0")
PALHA = rampa("#4a3410", "#8a6420", "#b88a30", "#dcb04a", "#f2d27a", "#fff2c0")
BRANCO = rampa("#4a4458", "#9a94a8", "#c4c0cc", "#e4e2e8", "#f6f5f8", "#ffffff")
ROXO = rampa("#2a0e4a", "#4a1c80", "#6a2cb4", "#8e48dc", "#b882f4", "#f0dcff")
VERDE = rampa("#123a14", "#1e5c1e", "#2c7e28", "#40a036", "#6cc456", "#d0f4b0")
CINZA = rampa("#26222e", "#46404e", "#625a6a", "#827a88", "#a69eaa", "#e0dae0")
PNEU = rampa("#0e0c12", "#1c1a22", "#2a2832", "#3a3844", "#56545e", "#8a8890")
LONA = rampa("#4a3a24", "#8a7450", "#b09a70", "#cfbc90", "#e6d8b0", "#fff6dc")
FUNDO_EVO = rampa("#0c0a1a", "#15122a", "#1e1a3a", "#2a2450", "#3a3268", "#5a4c90")


def novo():
    return tela(W, H)


def fim(a, f=0.36):
    contorno_externo(a, f)
    return para_img(a)


def M(func):
    return m_desenho(W, H, func)


# =============================================================== ITENS ====

def chinelo():
    """Par de chinelos de dedo vistos de cima: sola azul e tira branca em "V"."""
    a = novo()
    sola = rampa("#123a6a", "#1f5c9e", "#2f7ccc", "#4aa0e6", "#86c8f6", "#e8f8ff")
    for x0, dy in ((1, 1), (9, 0)):
        m = m_ret_arred(W, H, x0, dy, x0 + 5, dy + 14, 3)
        peca(a, m, sola, "auto", raio=2, contorno=False, brilho=False)
        a[m & ~deslocar(m, 0, 1)] = sola[4]
        cx = x0 + 2
        # tira: do dedão (cx, dy+3) descendo para as duas laterais
        for i in range(4):
            px(a, cx - i // 2, dy + 3 + i, BRANCO[5])
            px(a, cx + 1 + (i + 1) // 2, dy + 3 + i, BRANCO[4])
        px(a, cx, dy + 2, BRANCO[2])
        px(a, x0 + 3, dy + 11, sola[2])   # marca do calcanhar
    return fim(a)


def protetor_solar():
    a = novo()
    corpo = m_ret_arred(W, H, 4, 4, 11, 15, 2)
    peca(a, corpo, BRANCO, "cil_v", contorno=False)
    peca(a, m_ret(W, H, 5, 1, 10, 4), LARANJA, "cil_v", contorno=False)    # tampa
    a[0, 6:10] = LARANJA[3]
    # rótulo: faixa laranja com sol amarelo
    peca(a, m_ret(W, H, 4, 8, 11, 13), LARANJA, "cil_v", contorno=False, brilho=False)
    sol = m_elipse(W, H, 6, 9, 9, 12)
    a[sol] = AMAR[4]
    a[9, 7] = AMAR[5]
    for (x, y) in ((5, 10), (10, 10), (7, 8), (7, 13)):
        a[y, x] = AMAR[3]
    a[6, 6:9] = BRANCO[1]   # texto "FPS" abstrato
    return fim(a)


def garrafinha():
    """Garrafinha reutilizável de aço (azul-petróleo) com tampa e alça."""
    a = novo()
    corpo = m_ret_arred(W, H, 4, 4, 11, 15, 2)
    peca(a, corpo, TEAL, "cil_v", contorno=False)
    peca(a, m_ret_arred(W, H, 5, 1, 10, 4, 1), PRATA, "cil_v", contorno=False)
    alca = M(lambda d: d.arc([9, 0, 14, 5], 270, 90, fill=255, width=1))
    a[alca] = PRATA[2]
    a[10:12, 4:12] = TEAL[1]    # faixa
    a[10, 5:11] = TEAL[2]
    a[13, 6] = TEAL[5]
    return fim(a)


def bone():
    """Boné vermelho em 3/4 com aba para a direita-baixo."""
    a = novo()
    copa = m_elipse(W, H, 1, 3, 12, 13) & m_ret(W, H, 0, 0, 15, 10)
    peca(a, copa, VERM, "esfera", contorno=False)
    aba = m_poli(W, H, [(6, 9), (15, 9), (14, 13), (8, 12)])
    peca(a, aba, VERM, "plano", contorno=False, deslocar_luz=-0.1, brilho=False)
    a[10, 7:14] = VERM[1]
    linha(a, 6, 4, 6, 9, VERM[2])   # costura da copa
    a[3, 6:8] = VERM[5]
    a[2, 6] = BRANCO[5]           # botão no topo
    return fim(a)


def oculos_sol():
    a = novo()
    lente = rampa("#0a0a1a", "#14143a", "#20205a", "#30307a", "#5a50b0", "#c0d8ff")
    for x0 in (1, 9):
        m = m_ret_arred(W, H, x0, 5, x0 + 5, 10, 2)
        peca(a, m, lente, "esfera", contorno=False)
        # reflexo diagonal
        px(a, x0 + 1, 6, (220, 236, 255, 255)); px(a, x0 + 2, 6, (160, 190, 255, 255)); px(a, x0 + 1, 7, (140, 160, 230, 255))
    a[5:7, 7:9] = PRATA[2]          # ponte
    a[5, 7:9] = PRATA[4]
    a[5, 0] = PRATA[2]; a[5, 15] = PRATA[1]   # hastes
    a[4, 0:2] = PRATA[3]; a[4, 14:16] = PRATA[2]
    return fim(a)


def luva():
    """Luva de trabalho amarela com punho azul (catar lixo com segurança)."""
    a = novo()
    dedos = m_vazia(W, H)
    for i, (x, top) in enumerate(((3, 4), (5, 2), (7, 2), (9, 3))):
        dedos |= m_ret_arred(W, H, x, top, x + 2, top + 7, 1)
    palma = m_ret_arred(W, H, 3, 6, 11, 12, 2)
    polegar = m_poli(W, H, [(10, 8), (14, 5), (15, 7), (11, 11)])
    mao = dedos | palma | polegar
    peca(a, mao, AMAR, "auto", raio=2, contorno=False)
    for x in (5, 7, 9):   # vãos entre os dedos
        a[3:7, x] = AMAR[2]
        a[3, x] = (0, 0, 0, 0) if x != 9 else a[3, x]
    peca(a, m_ret_arred(W, H, 3, 12, 11, 15, 1), AZUL_AGUA, "cil_h", contorno=False, brilho=False)
    return fim(a)


def sacola_retornavel():
    """Sacola retornável de lona com alças e folhinha verde estampada."""
    a = novo()
    alca = M(lambda d: (d.arc([3, 0, 8, 8], 180, 360, fill=255, width=1), d.arc([7, 0, 12, 8], 180, 360, fill=255, width=1)))
    a[alca] = LONA[1]
    corpo = m_poli(W, H, [(2, 5), (13, 5), (14, 15), (1, 15)])
    peca(a, corpo, LONA, "auto", raio=3, contorno=False)
    a[5, 2:14] = LONA[5]
    folha_ = m_poli(W, H, [(6, 12), (8, 8), (11, 7), (10, 10)])
    a[folha_] = VERDE[3]
    a[8, 9] = VERDE[5]; a[9, 8] = VERDE[4]
    linha(a, 6, 12, 10, 8, VERDE[1])
    return fim(a)


def apito():
    """Apito laranja com argola e cordão (o salva-vidas da orla)."""
    a = novo()
    corpo = m_elipse(W, H, 1, 6, 10, 14)
    bocal = m_ret_arred(W, H, 6, 6, 14, 10, 1)
    peca(a, corpo | bocal, LARANJA, "auto", raio=3, contorno=False)
    a[7, 8:11] = LARANJA[1]      # abertura de cima
    a[8, 8:11] = LARANJA[0]
    linha(a, 2, 6, 5, 1, BRANCO[3]); linha(a, 5, 1, 9, 1, BRANCO[4])   # cordão
    peca(a, m_elipse(W, H, 1, 5, 4, 8) & ~m_ret(W, H, 2, 6, 2, 6), PRATA, "esfera", contorno=False)
    return fim(a)


# =============================================================== ÍCONES ===

def _gota(a, x0=3, y0=1, w=10, h=14, rp=AZUL_AGUA):
    m = m_elipse(W, H, x0, y0 + h - w, x0 + w - 1, y0 + h - 1) | m_poli(W, H, [(x0 + w // 2 - 0.5, y0), (x0 + w - 1, y0 + h - w // 2 - 1), (x0, y0 + h - w // 2 - 1)])
    peca(a, m, rp, "esfera", contorno=False)
    return m


def ic_jato():
    a = novo()
    _gota(a)
    a[8, 5] = AZUL_AGUA[5]; a[9, 5] = AZUL_AGUA[4]; a[7, 6] = AZUL_AGUA[4]
    return fim(a)


def ic_vassoura():
    a = novo()
    cabo = M(lambda d: d.line([14, 1, 7, 8], fill=255, width=2))
    peca(a, cabo, MADEIRA, "auto", raio=1, contorno=False)
    palha = m_poli(W, H, [(6, 7), (9, 10), (5, 15), (0, 14), (1, 10)])
    peca(a, palha, PALHA, "auto", raio=2, contorno=False)
    for i in range(4):   # fios de palha
        linha(a, 6 - i, 10 + i // 2, 1 + i, 14, PALHA[2])
    linha(a, 5, 7, 8, 10, VERM[3]); linha(a, 5, 8, 7, 10, VERM[2])   # amarração
    return fim(a)


def ic_rede():
    a = novo()
    cabo = M(lambda d: d.line([10, 10, 15, 15], fill=255, width=2))
    peca(a, cabo, MADEIRA, "auto", raio=1, contorno=False)
    aro = m_elipse(W, H, 0, 0, 11, 11) & ~m_elipse(W, H, 1, 1, 10, 10)
    disco = m_elipse(W, H, 1, 1, 10, 10)
    for y in range(H):
        for x in range(W):
            if disco[y, x] and ((x + y) % 3 == 0 or (x - y) % 3 == 0):
                a[y, x] = BRANCO[3] if y < 6 else BRANCO[2]
    peca(a, aro, PRATA, "auto", raio=1, contorno=False)
    return fim(a)


def ic_area():
    """Alvo com 4 setas para fora: a área de efeito cresce."""
    a = novo()
    anel = m_elipse(W, H, 3, 3, 12, 12) & ~m_elipse(W, H, 5, 5, 10, 10)
    peca(a, anel, TEAL, "esfera", contorno=False)
    peca(a, m_elipse(W, H, 6, 6, 9, 9), TEAL, "esfera", contorno=False)
    for (x, y, dx, dy) in ((7, 0, 0, 1), (7, 13, 0, -1), (0, 7, 1, 0), (13, 7, -1, 0)):
        seta = m_poli(W, H, [(x + 0.5 - dy * 0 + (1 if dx == 0 else 0) * 0, y), (x, y), (x, y)])
    for (pts) in ([(7.5, 0), (10, 2.5), (5, 2.5)], [(7.5, 15), (10, 12.5), (5, 12.5)],
                  [(0, 7.5), (2.5, 5), (2.5, 10)], [(15, 7.5), (12.5, 5), (12.5, 10)]):
        m = m_poli(W, H, pts)
        peca(a, m, AMAR, "plano", contorno=False, brilho=False)
    return fim(a)


def ic_cadencia():
    """Cronômetro: atira mais rápido."""
    a = novo()
    corpo = m_elipse(W, H, 1, 3, 14, 15)
    peca(a, corpo, PRATA, "esfera", contorno=False)
    face = m_elipse(W, H, 3, 5, 12, 13)
    peca(a, face, BRANCO, "plano", contorno=False, brilho=False, deslocar_luz=0.05)
    peca(a, m_ret(W, H, 6, 0, 9, 2), VERM, "cil_v", contorno=False)
    a[2, 7:9] = PRATA[2]
    linha(a, 8, 9, 8, 6, CINZA[1]); linha(a, 8, 9, 10, 10, VERM[2])
    a[9, 8] = CINZA[0]
    for (x, y) in ((8, 5), (12, 9), (8, 13), (4, 9)):
        a[y, x] = CINZA[3]
    a[4, 3] = BRANCO[5]
    return fim(a)


def _ima(a, ox=0, oy=0):
    u = m_elipse(W, H, 1 + ox, 1 + oy, 14 + ox, 14 + oy) & ~m_elipse(W, H, 5 + ox, 5 + oy, 10 + ox, 10 + oy)
    u &= m_ret(W, H, 0, 0, 15, 9 + oy)
    pernas = m_ret(W, H, 1 + ox, 8 + oy, 4 + ox, 14 + oy) | m_ret(W, H, 11 + ox, 8 + oy, 14 + ox, 14 + oy)
    peca(a, u | pernas, VERM, "auto", raio=2, contorno=False)
    for x0 in (1 + ox, 11 + ox):
        peca(a, m_ret(W, H, x0, 12 + oy, x0 + 3, 14 + oy), PRATA, "cil_v", contorno=False)


def ic_ima():
    a = novo()
    _ima(a)
    return fim(a)


def _tenis(a, ox=0, oy=0):
    corpo = m_poli(W, H, [(4 + ox, 5 + oy), (9 + ox, 5 + oy), (10 + ox, 9 + oy), (15 + ox, 11 + oy), (15 + ox, 14 + oy), (3 + ox, 14 + oy)])
    peca(a, corpo, TEAL, "auto", raio=2, contorno=False)
    a[13 + oy, 3 + ox:16 + ox] = BRANCO[4]
    a[14 + oy, 3 + ox:16 + ox] = BRANCO[2]
    for i in range(3):   # cadarço
        px(a, 7 + ox + i, 8 + oy + i // 2, BRANCO[5])
    a[6 + oy, 4 + ox:9 + ox] = TEAL[4]
    for (y, x0, x1) in ((7, 0, 2), (10, 0, 2), (12, 0, 1)):   # riscos de vento
        a[y + oy, x0 + ox:x1 + ox + 1] = BRANCO[4]


def ic_velocidade():
    a = novo()
    _tenis(a)
    return fim(a)


def ic_pa():
    a = novo()
    cabo = M(lambda d: d.line([13, 2, 7, 8], fill=255, width=2))
    peca(a, cabo, MADEIRA, "auto", raio=1, contorno=False)
    peca(a, m_ret_arred(W, H, 12, 0, 15, 3, 1), MADEIRA, "esfera", contorno=False)
    lamina = m_poli(W, H, [(6, 6), (10, 10), (6, 15), (1, 14), (1, 10)])
    peca(a, lamina, PRATA, "auto", raio=2, contorno=False)
    return fim(a)


def ic_drone():
    a = novo()
    for (x, y) in ((1, 2), (10, 2), (1, 10), (10, 10)):
        helice = m_elipse(W, H, x, y, x + 4, y + 3)
        a[helice] = (200, 210, 225, 170)
        a[y + 1, x + 2] = PRATA[1]
    bracos = M(lambda d: (d.line([3, 4, 12, 11], fill=255, width=1), d.line([12, 4, 3, 11], fill=255, width=1)))
    a[bracos] = CINZA[2]
    corpo = m_ret_arred(W, H, 5, 5, 10, 10, 2)
    peca(a, corpo, CINZA, "esfera", contorno=False)
    a[7:9, 7:9] = TEAL[4]
    a[7, 7] = TEAL[5]
    return fim(a)


def _onda(a, rp=AZUL_AGUA, x0=0, y0=0, s=1.0):
    corpo = m_poli(W, H, [(0 + x0, 15 + y0), (1 + x0, 8 + y0), (4 + x0, 3 + y0), (9 + x0, 1 + y0), (14 + x0, 3 + y0), (15 + x0, 7 + y0),
                          (12 + x0, 5 + y0), (9 + x0, 6 + y0), (8 + x0, 9 + y0), (10 + x0, 11 + y0), (15 + x0, 12 + y0), (15 + x0, 15 + y0)])
    peca(a, corpo, rp, "auto", raio=3, contorno=False)
    for (x, y) in ((9, 1), (10, 1), (11, 1), (12, 2), (13, 2), (14, 3), (14, 4), (13, 4), (8, 2), (6, 2)):   # espuma da crista
        px(a, x + x0, y + y0, BRANCO[5] if y < 3 else BRANCO[3])
    return corpo


def ic_onda():
    a = novo()
    _onda(a)
    return fim(a)


def ic_boia():
    a = novo()
    anel = m_elipse(W, H, 1, 1, 14, 14) & ~m_elipse(W, H, 5, 5, 10, 10)
    peca(a, anel, LARANJA, "esfera", contorno=False)
    yy, xx = np.mgrid[0:H, 0:W]
    ang = np.arctan2(yy - 7.5, xx - 7.5)
    faixa = anel & ((np.abs(np.sin(2 * ang)) > 0.86))
    l = (xx + yy) < 15
    a[faixa & l] = BRANCO[4]
    a[faixa & ~l] = BRANCO[2]
    return fim(a)


def _bola(a, x0=1, y0=1, d=13):
    bola = m_elipse(W, H, x0, y0, x0 + d, y0 + d)
    peca(a, bola, BRANCO, "esfera", contorno=False)
    yy, xx = np.mgrid[0:H, 0:W]
    cx, cy = x0 + d / 2, y0 + d / 2
    # gomos: faixas curvas amarela e azul (bola de vôlei de praia)
    g1 = bola & (np.abs((xx - cx) * 0.6 + (yy - cy) - 2 - 0.08 * (xx - cx) ** 2) < 1.6)
    g2 = bola & (np.abs((yy - cy) * 0.6 - (xx - cx) + 1.5 - 0.08 * (yy - cy) ** 2) < 1.6)
    luz = (xx + yy) < (x0 + y0 + d)
    a[g1 & luz] = AMAR[4]; a[g1 & ~luz] = AMAR[2]
    a[g2 & luz] = AZUL_AGUA[4]; a[g2 & ~luz] = AZUL_AGUA[2]
    a[y0 + 3, x0 + 3] = BRANCO[5]
    return bola


def ic_bola_volei():
    a = novo()
    _bola(a)
    return fim(a)


def _sino(a, ox=0, oy=0, rp=OURO):
    corpo = m_poli(W, H, [(7.5 + ox, 1 + oy), (11 + ox, 3 + oy), (12 + ox, 9 + oy), (14 + ox, 12 + oy), (1 + ox, 12 + oy), (3 + ox, 9 + oy), (4 + ox, 3 + oy)])
    peca(a, corpo, rp, "cil_v", contorno=False)
    peca(a, m_ret_arred(W, H, 1 + ox, 11 + oy, 14 + ox, 13 + oy, 1), rp, "cil_h", contorno=False)
    peca(a, m_elipse(W, H, 6 + ox, 12 + oy, 9 + ox, 15 + oy), rp, "esfera", contorno=False)
    a[0 + oy, 7 + ox:9 + ox] = rp[2]


def ic_sino():
    a = novo()
    _sino(a)
    return fim(a)


# --- molduras (evolução/fusão dourada e selo "+" da loja) ---

def _moldura_dourada(desenho):
    """Ícone de evolução/fusão: moldura dourada chanfrada, fundo azul-noite
    com brilho no centro, desenho por cima (encolhido para caber em 12×12)."""
    a = novo()
    fora = m_ret_arred(W, H, 0, 0, 15, 15, 2)
    dentro = m_ret(W, H, 2, 2, 13, 13)
    peca(a, fora & ~dentro, OURO, "auto", raio=1, contorno=False)
    a[0, 2:14] = OURO[5]; a[2:14, 0] = OURO[4]
    a[15, 2:14] = OURO[1]; a[2:14, 15] = OURO[1]
    peca(a, dentro, FUNDO_EVO, "esfera", contorno=False, brilho=False, deslocar_luz=-0.1)
    for (x, y) in ((1, 1), (14, 1), (1, 14), (14, 14)):
        a[y, x] = OURO[5] if x + y < 15 else OURO[3]
    d = tela(W, H)
    desenho(d)
    contorno_externo(d, 0.3)
    peq = para_img(d).resize((12, 12), Image.NEAREST)
    im = para_img(a)
    im.alpha_composite(peq, (2, 2))
    return im


def _selo_mais(im):
    a = np.array(im)
    m = m_elipse(W, H, 9, 9, 15, 15)
    a[dilatar(m) & ~m & (a[..., 3] > 0)] = OURO[0]
    peca(a, m, OURO, "esfera", contorno=False, brilho=False)
    a[12, 10:15] = BRANCO[5]
    a[10:15, 12] = BRANCO[5]
    a[13, 10:15] = misturar(OURO[1], OURO[1], 0)
    a[13, 12] = BRANCO[3]
    return para_img(a)


def _loja(desenho):
    a = novo()
    desenho(a)
    contorno_externo(a, 0.36)
    return _selo_mais(para_img(a))


def ic_mangueira():
    def d(a):
        rolo = m_elipse(W, H, 1, 3, 12, 14) & ~m_elipse(W, H, 4, 6, 9, 11)
        peca(a, rolo, VERDE, "esfera", contorno=False)
        for y in (5, 8, 11):
            for x in range(1, 13):
                if rolo[y, x]:
                    a[y, x] = VERDE[2]
        bico = M(lambda dd: dd.line([11, 6, 15, 1], fill=255, width=2))
        peca(a, bico, AMAR, "auto", raio=1, contorno=False)
        a[0, 15] = AZUL_AGUA[4]
    return _moldura_dourada(d)


def ic_furacao():
    def d(a):
        for i, (y, x0, x1) in enumerate(((1, 1, 14), (4, 3, 13), (7, 4, 11), (10, 5, 10), (13, 6, 9))):
            m = m_ret_arred(W, H, x0 + (i % 2), y, x1 + (i % 2), y + 2, 1)
            peca(a, m, rampa("#1a2a4a", "#3a5a8a", "#5a80b0", "#82a8d4", "#b8d4f0", "#ffffff"), "cil_h", contorno=False)
        a[15, 7:9] = BRANCO[2]
    return _moldura_dourada(d)


def ic_rede_arrasto():
    def d(a):
        rede = m_poli(W, H, [(0, 3), (15, 3), (12, 15), (3, 15)])
        for y in range(H):
            for x in range(W):
                if rede[y, x] and ((x + y) % 4 == 0 or (x - y) % 4 == 0):
                    a[y, x] = BRANCO[4] if y < 9 else BRANCO[2]
        peca(a, m_elipse(W, H, 4, 8, 11, 12), LARANJA, "esfera", contorno=False)   # peixinho de lixo preso: uma lata
        a[8:13, 11] = PRATA[3]
        a[3, 0:16] = MADEIRA[4]; a[4, 0:16] = MADEIRA[2]
        for x in (2, 8, 13):   # boias
            peca(a, m_elipse(W, H, x - 2, 0, x + 1, 4), LARANJA, "esfera", contorno=False)
    return _moldura_dourada(d)


def ic_tsunami():
    def d(a):
        _onda(a, rampa("#0a2a5a", "#16488a", "#2468b8", "#3a8ade", "#7ac0f4", "#e8f8ff"))
        a[0, 4] = BRANCO[5]; a[1, 2] = BRANCO[4]
    return _moldura_dourada(d)


def ic_cortada_relampago():
    def d(a):
        _bola(a, 0, 3, 11)
        raio = m_poli(W, H, [(12, 0), (8, 7), (11, 7), (7, 15), (15, 5), (11, 5), (14, 0)])
        peca(a, raio, AMAR, "plano", contorno=False)
        a[raio & ~deslocar(raio, 1, 0)] = AMAR[5]
    return _moldura_dourada(d)


def ic_ciclone_sonoro():
    def d(a):
        _sino(a, 0, 1)
        for r_ in (3, 5):
            arco = M(lambda dd, r_=r_: dd.arc([7.5 - r_ - 6, 7 - r_, 7.5 + r_ + 6, 7 + r_ + 4], 300, 60, fill=255, width=1))
            a[arco & (a[..., 3] == 0)] = AZUL_AGUA[4]
    return _moldura_dourada(d)


def ic_loja_velocidade():
    return _loja(lambda a: _tenis(a, 0, -2))


def ic_loja_ima():
    return _loja(lambda a: _ima(a, -1, -1))


def ic_loja_poluicao():
    """Barra de Poluição (cinza-arroxeada) com seta: a barra aguenta mais."""
    def d(a):
        barra = m_ret_arred(W, H, 0, 4, 10, 9, 2)
        peca(a, barra, CINZA, "cil_h", contorno=False)
        a[6:8, 1:8] = rampa("#3a1a4a", "#6a3a80")[1]
        a[5, 1:8] = CINZA[4]
        seta = m_poli(W, H, [(9, 1), (15, 6.5), (9, 12)]) | m_ret(W, H, 6, 5, 10, 8)
        peca(a, seta, VERDE, "plano", contorno=False, brilho=False)
        a[seta & ~deslocar(seta, 0, 1)] = VERDE[5]
    return _loja(d)


def _gema(a, x0, y0, w, h, rp=ROXO, quadro=0):
    """Gema lapidada: topo claro (mesa), faces laterais em 3 tons."""
    cx = x0 + w / 2
    m = m_poli(W, H, [(cx - w * 0.28, y0), (cx + w * 0.28, y0), (x0 + w, y0 + h * 0.35), (cx, y0 + h), (x0, y0 + h * 0.35)])
    yy, xx = np.mgrid[0:H, 0:W]
    a[m] = rp[3]
    a[m & (yy < y0 + h * 0.35)] = rp[4]
    a[m & (yy >= y0 + h * 0.35) & (xx < cx - 0.5)] = rp[3]
    a[m & (yy >= y0 + h * 0.35) & (xx >= cx - 0.5)] = rp[2]
    a[m & (yy >= y0 + h * 0.7) & (xx >= cx)] = rp[1]
    return m


def ic_loja_xp():
    def d(a):
        _gema(a, 1, 1, 12, 13)
        a[2, 4] = ROXO[5]; a[3, 3] = ROXO[5]
    return _loja(d)


def ic_loja_reroll():
    """Duas cartas e uma seta circular: sortear as cartas de novo."""
    def d(a):
        for (x, y, rp) in ((1, 1, BRANCO), (5, 3, AMAR)):
            peca(a, m_ret_arred(W, H, x, y, x + 6, y + 9, 1), rp, "plano", contorno=False, brilho=False)
            a[y, x + 1:x + 6] = rp[5]
            a[y + 9, x + 1:x + 6] = rp[1]
        a[6:9, 7:10] = AMAR[2]
        arco = M(lambda dd: dd.arc([3, 6, 15, 15], 200, 20, fill=255, width=2))
        peca(a, arco, VERDE, "auto", raio=1, contorno=False)
        ponta = m_poli(W, H, [(15, 8), (15, 13), (11, 11)])
        a[ponta] = VERDE[4]
    return _loja(d)


def ic_loja_vida():
    """Nuvem de poluição com seta verde para baixo: começa com menos Poluição."""
    def d(a):
        nuvem = m_elipse(W, H, 0, 3, 8, 10) | m_elipse(W, H, 4, 1, 12, 9) | m_elipse(W, H, 7, 4, 14, 10)
        peca(a, nuvem, CINZA, "auto", raio=3, contorno=False)
        seta = m_ret(W, H, 6, 8, 9, 11) | m_poli(W, H, [(3, 11), (12, 11), (7.5, 15)])
        peca(a, seta, VERDE, "plano", contorno=False, brilho=False)
        a[seta & ~deslocar(seta, 1, 0)] = VERDE[5]
    return _loja(d)


# ============================================== tampinha, moeda, gema =====

def _disco_girando(rp, fase, desenho_face=None, borda_serrilhada=False, tam=16):
    """Disco visto girando: a largura encolhe pelo cosseno (1, 0.6, 0.2, 0.6),
    a borda (espessura) aparece de lado nos quadros estreitos."""
    a = tela(tam, tam)
    larg = [1.0, 0.55, 0.18, 0.55][fase]
    r = tam / 2 - 1.5
    rx = max(1.0, r * larg)
    cx, cy = tam / 2 - 0.5, tam / 2 - 0.5
    face = m_elipse(tam, tam, cx - rx, cy - r, cx + rx, cy + r)
    if larg < 1:
        lado = m_elipse(tam, tam, cx - rx + 1, cy - r, cx + rx + 1, cy + r) & ~face
        a[lado] = rp[1]
    peca(a, face, rp, "esfera", contorno=False)
    if borda_serrilhada and larg > 0.5:
        anel = face & ~erodir(face)
        yy, xx = np.mgrid[0:tam, 0:tam]
        a[anel & ((xx + yy) % 2 == 0)] = rp[1]
    if desenho_face and larg > 0.5:
        desenho_face(a, cx, cy, rx, r, larg)
    contorno_externo(a, 0.34)
    return a


def tampinha_anim():
    """Tampinha laranja (moeda da partida) girando: serrilhado na borda e um
    anel interno com brilho."""
    def face(a, cx, cy, rx, r, larg):
        anel = m_elipse(16, 16, cx - rx * 0.55, cy - r * 0.55, cx + rx * 0.55, cy + r * 0.55)
        dentro = erodir(anel)
        a[anel & ~dentro & (np.mgrid[0:16, 0:16][0] + np.mgrid[0:16, 0:16][1] < 15)] = LARANJA[2]
        a[anel & ~dentro & (np.mgrid[0:16, 0:16][0] + np.mgrid[0:16, 0:16][1] >= 15)] = LARANJA[4]
        px(a, int(cx - rx * 0.4), int(cy - r * 0.5), LARANJA[5])
    return folha([_disco_girando(LARANJA, f, face, True) for f in range(4)])


def _seta_circular(a, cx, cy, rx, r, larg, cor_esc, cor_luz):
    arco = m_desenho(16, 16, lambda d: d.arc([cx - rx * 0.6, cy - r * 0.6, cx + rx * 0.6, cy + r * 0.6], 40, 320, fill=255, width=1))
    a[arco] = cor_esc
    a[deslocar(arco, -1, -1) & ~arco & (a[..., 3] > 0) & dilatar(arco)] = cor_luz
    pt = (int(round(cx + rx * 0.6 * math.cos(math.radians(40)))), int(round(cy + r * 0.6 * math.sin(math.radians(40)))))
    for dx, dy in ((0, 0), (1, 0), (0, -1), (-1, 0)):
        px(a, pt[0] + dx, pt[1] + dy - 1, cor_esc)


def moeda_quadro(f):
    return _disco_girando(OURO, f, lambda a, cx, cy, rx, r, larg: _seta_circular(a, cx, cy, rx, r, larg, OURO[1], OURO[5]))


def moeda():
    return para_img(moeda_quadro(0))


def moeda_anim():
    return folha([moeda_quadro(f) for f in range(4)])


def gema_xp_anim():
    """Gema de XP violeta 12×12 com um brilho que atravessa a face (4 quadros)."""
    quadros = []
    for q in range(4):
        a = tela(12, 12)
        yy, xx = np.mgrid[0:12, 0:12]
        m = m_poli(12, 12, [(3, 1), (8, 1), (11, 4), (5.5, 11), (0, 4)])
        a[m] = ROXO[3]
        a[m & (yy < 4)] = ROXO[4]
        a[m & (yy >= 4) & (xx >= 6)] = ROXO[2]
        a[m & (yy >= 7) & (xx >= 6)] = ROXO[1]
        a[m & (yy == 4)] = ROXO[5] if False else a[m & (yy == 4)]
        # faixa de brilho diagonal que anda pela gema
        faixa = m & (np.abs((xx + yy) - (2 + q * 4)) <= 0)
        a[faixa] = ROXO[5]
        a[2, 3] = ROXO[5]
        contorno_externo(a, 0.4)
        if q == 0:
            a[0, 9] = (255, 255, 255, 255)
        quadros.append(a)
    return folha(quadros)


ARQUIVOS = {}
for _n, _f in (("chinelo", chinelo), ("protetor_solar", protetor_solar), ("garrafinha", garrafinha),
               ("bone", bone), ("oculos_sol", oculos_sol), ("luva", luva),
               ("sacola_retornavel", sacola_retornavel), ("apito", apito)):
    ARQUIVOS["assets/itens/%s.png" % _n] = _f
for _n in ("jato", "vassoura", "rede", "area", "cadencia", "ima", "velocidade", "pa", "drone", "onda",
           "mangueira", "furacao", "rede_arrasto", "boia", "bola_volei", "sino", "tsunami",
           "cortada_relampago", "ciclone_sonoro", "loja_velocidade", "loja_ima", "loja_poluicao",
           "loja_xp", "loja_reroll", "loja_vida"):
    ARQUIVOS["assets/ui/icones/%s.png" % _n] = globals()["ic_" + _n]
ARQUIVOS["assets/mapa/tampinha_anim.png"] = tampinha_anim
ARQUIVOS["assets/ui/moeda.png"] = moeda
ARQUIVOS["assets/ui/moeda_anim.png"] = moeda_anim
ARQUIVOS["assets/efeitos/gema_xp_anim.png"] = gema_xp_anim
