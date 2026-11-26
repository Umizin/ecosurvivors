"""Props da orla da lagoa de Maricá, 2ª versão (2026-11-24). Mesmos nomes,
tamanhos e pontos de apoio (pés) da 1ª versão em `marica.py`; o que muda é a
pintura: cada peça tem forma (cilindro, almofada, plano) e rampa de 5-6 tons
(ver `pincel.py`).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np

from pincel import (hx, rampa, tela, para_img, compor, m_vazia, m_elipse, m_ret, m_poli,
                    m_ret_arred, m_desenho, dilatar, peca, contorno_seletivo, sombra_chao,
                    folha, px, linha, misturar, indices, pintar_idx)
from marica_v2 import LAGOA, FITA

AZUL_POSTE = rampa("#0d1430", "#18224a", "#24346a", "#33498c", "#4c66ac", "#8aa6de")
VERMELHO = rampa("#4e1210", "#7e1f1a", "#a52d24", "#c8402f", "#e2604a", "#f79a7c")
METAL = rampa("#3a3f4c", "#6b7282", "#9199a8", "#b9c0cc", "#dde2ea", "#ffffff")
MADEIRA = rampa("#3e2414", "#6a3e22", "#8e5630", "#b07040", "#cc8e58", "#ecc090")
CONCRETO = rampa("#5e5850", "#8c857a", "#aaa397", "#c4bdb0", "#dcd6ca", "#f2eee6")
FOLHAGEM = rampa("#16331f", "#214a26", "#2e632e", "#3f7d36", "#58983f", "#7ab350", "#a8d070")
TRONCO = rampa("#2a1a14", "#4a2e22", "#63402e", "#7e5640", "#9a7058", "#b8907a")
BRANCO_P = rampa("#6a6470", "#a8a2a8", "#cdc8cc", "#e6e2e2", "#f6f3f0", "#ffffff")
AMARELO_S = rampa("#7a4a0a", "#b8761a", "#e0a42a", "#f4c84a", "#ffe48a", "#fffbe0")
SOMBRA = (58, 40, 52)


def _rnd(s):
    return random.Random(s)


def poste_bandeira_anim():
    """Poste azul-escuro com luminária e bandeira vermelha tremulando
    (4 quadros 32×96). Pé em (11, 93), igual à 1ª versão."""
    quadros = []
    W, H = 32, 96
    for q in range(4):
        a = tela(W, H)
        sombra_chao(a, 4, 89, 19, 95, 85)
        peca(a, m_ret_arred(W, H, 7, 86, 15, 93, 2), AZUL_POSTE, "cil_v")
        peca(a, m_ret_arred(W, H, 8, 80, 14, 87, 1), AZUL_POSTE, "cil_v")
        peca(a, m_ret(W, H, 10, 14, 12, 81), AZUL_POSTE, "cil_v", brilho=False)
        for y in (40, 62):  # anéis decorativos
            peca(a, m_ret_arred(W, H, 9, y, 13, y + 2, 1), AZUL_POSTE, "cil_v")
        braco = m_desenho(W, H, lambda d: d.arc([11, 6, 27, 22], 180, 270, fill=255, width=2))
        peca(a, braco | m_ret(W, H, 10, 12, 12, 15), AZUL_POSTE, "cil_h", brilho=False)
        cupula = m_poli(W, H, [(18, 8), (25, 8), (28, 13), (15, 13)])
        peca(a, cupula, AZUL_POSTE, "esfera")
        a[14, 17:27] = hx("#ffe9a0")
        a[14, 18:21] = hx("#fffbe8")
        a[15, 17:27] = (255, 236, 160, 110)   # halo da lâmpada
        # bandeira presa na haste (y 18 a 33), tremulando para a direita
        fase = q * math.pi / 2
        m = m_vazia(W, H)
        desl = {}
        for x in range(13, 31):
            t = (x - 13) / 17
            dy = round(math.sin(fase - t * 5.5) * (0.3 + 2.2 * t))
            desl[x] = dy
            topo, base = 18 + dy, 33 + dy - round(t * 2)
            m[topo:base + 1, x] = True
        # luz pela inclinação do pano: onde a onda sobe, a face olha para a luz
        luz = np.zeros((H, W))
        for x in range(13, 31):
            t = (x - 13) / 17
            luz[:, x] = 0.62 + 0.32 * math.cos(fase - t * 5.5) - 0.12 * t
        idx = indices(luz, m, 4, cortes=[0.38, 0.55, 0.78])
        pintar_idx(a, idx, VERMELHO[1:5])
        for x in range(13, 31):   # sol amarelo e faixa branca (desenho de praia, sem brasão)
            dy = desl[x]
            for y in range(21, 30):
                if (x - 21.5) ** 2 + (y - 25.2) ** 2 <= 9.5 and m[y + dy, x]:
                    a[y + dy, x] = AMARELO_S[4] if idx[y + dy, x] >= 2 else AMARELO_S[3]
            if m[30 + dy, x]:
                a[30 + dy, x] = BRANCO_P[4] if idx[30 + dy, x] >= 2 else BRANCO_P[2]
        contorno_seletivo(a, m, VERMELHO)
        a[18:35, 13] = VERMELHO[0]
        quadros.append(a)
    return folha(quadros)


def rede_volei():
    """Rede de vôlei de praia em 3/4: postes, cabos de tensão, faixa azul com
    costura, malha e sombra na areia. 128×64, pés em y=58."""
    W, H = 128, 64
    a = tela(W, H)
    s = tela(W, H)
    for y in range(54, 63):   # sombra da malha projetada na areia
        for x in range(14 + (y - 54), 118 + (y - 54) // 2):
            if (x + y) % 4 == 0 or y in (54, 55):
                s[y, x] = (*SOMBRA, 60)
    compor(a, s)
    sombra_chao(a, 2, 55, 16, 62, 85)
    sombra_chao(a, 113, 55, 127, 62, 85)
    for (x0, x1) in ((8, 1), (119, 126)):   # cabos e estacas
        linha(a, x0, 6, x1, 58, hx("#efe8da"))
        linha(a, x0 + (1 if x1 > x0 else -1), 7, x1, 59, hx("#9e9688"))
        a[57:61, x1] = MADEIRA[2]
        a[57, x1] = MADEIRA[4]
    for y in range(19, 44):   # malha: fio claro e sombrinha dentro do quadrado
        for x in range(12, 116):
            if (y - 19) % 4 == 0:
                a[y, x] = (250, 248, 240, 240)
            elif (x - 12) % 4 == 0:
                a[y, x] = (216, 212, 204, 235)
            elif (x - 12) % 4 == 1 and (y - 19) % 4 == 1:
                a[y, x] = (90, 80, 90, 45)
    peca(a, m_ret(W, H, 11, 12, 116, 18), FITA, "cil_h", brilho=False)
    for x in range(16, 112, 10):
        a[14, x:x + 5] = hx("#e8f4fc")
    peca(a, m_ret(W, H, 11, 43, 116, 45), BRANCO_P, "cil_h", brilho=False)
    for x in (6, 117):
        peca(a, m_ret(W, H, x, 6, x + 4, 58), METAL, "cil_v")
        peca(a, m_ret_arred(W, H, x - 1, 3, x + 5, 7, 1), METAL, "esfera")
        peca(a, m_ret_arred(W, H, x - 1, 44, x + 5, 57, 1), FITA, "cil_v")
    for x in (12, 114):   # antenas vermelho/branco
        for y in range(1, 19):
            listra = (y // 3) % 2
            a[y, x] = VERMELHO[4] if listra else BRANCO_P[5]
            a[y, x + 1] = VERMELHO[2] if listra else BRANCO_P[2]
    return para_img(a)


def amendoeira():
    """Amendoeira (Terminalia catappa), árvore típica das orlas fluminenses:
    copa em ANDARES horizontais, cada andar feito de tufos redondos
    sombreados; algumas folhas vermelho-alaranjadas. 96×128, pé em (48, 124)."""
    W, H = 96, 128
    a = tela(W, H)
    sombra_chao(a, 8, 112, 88, 127, 90)
    tr = m_vazia(W, H)
    for y in range(58, 125):
        larg = 3 + (124 - y) // 28 + (2 if y > 119 else 0) + (1 if y > 122 else 0)
        cx = 48 + round(math.sin(y / 11) * 1.2)
        tr[y, cx - larg:cx + larg + 1] = True
    galhos = m_desenho(W, H, lambda d: [d.line(p, fill=255, width=4) for p in
                                        ([48, 98, 18, 84], [48, 98, 78, 86], [48, 76, 24, 62], [48, 76, 72, 62],
                                         [48, 60, 38, 42], [48, 60, 60, 42])])
    peca(a, tr | galhos, TRONCO, "cil_v", brilho=False)
    r = _rnd(8)
    for _ in range(50):   # casca: riscos
        x, y = r.randrange(43, 54), r.randrange(66, 121)
        if tr[y, x] and tr[y, x + 1] and tr[y + 2, x]:
            a[y, x] = TRONCO[1]
            a[y + 1, x] = TRONCO[2]
    andares = [(85, 44, 11), (65, 40, 11), (46, 33, 10), (29, 24, 9), (15, 14, 7)]
    pintado = m_vazia(W, H)
    for k, (cy, rx, ry) in enumerate(andares):
        # sombra que este andar projeta no que ficou embaixo
        som = m_elipse(W, H, 48 - rx + 3, cy + ry - 3, 48 + rx - 1, cy + ry + 6) & (a[..., 3] > 0)
        a[som] = (a[som].astype(float) * np.array([0.6, 0.64, 0.78, 1])).astype(np.uint8)
        tufos = []
        nt = max(2, int(rx / 5.5))
        for i in range(nt):   # fileira de trás
            t = i / (nt - 1)
            tufos.append((48 - rx + 8 + t * (2 * rx - 16) + r.uniform(-1.5, 1.5), cy - ry * 0.4 + r.uniform(-1, 1), r.uniform(7.5, 9.5)))
        nf = max(1, int(rx / 7))
        for i in range(nf):   # fileira da frente
            t = i / max(1, nf - 1)
            x = 48 - rx + 10 + t * (2 * rx - 20) if nf > 1 else 48
            tufos.append((x + r.uniform(-1.5, 1.5), cy + ry * 0.3 + r.uniform(-1, 1), r.uniform(8, 10)))
        for j, (x, y, rr) in enumerate(tufos):
            mm = m_elipse(W, H, x - rr, y - rr * 0.78, x + rr, y + rr * 0.78)
            peca(a, mm, FOLHAGEM, "esfera", sobre=pintado, ruido=0.06, semente=k * 50 + j)
            pintado |= mm
        for _ in range(rx + 6):   # folhas soltas: claras em cima, algumas vermelhas
            x, y = r.randrange(48 - rx + 3, 48 + rx - 3), r.randrange(cy - ry, cy + ry)
            if not (pintado[y, x] and pintado[y + 1, x] and pintado[y, x + 1]):
                continue
            if r.random() < 0.05 and y > cy:
                a[y, x] = hx("#ec8c40"); a[y, x + 1] = VERMELHO[4]; a[y + 1, x] = VERMELHO[2]; a[y + 1, x + 1] = VERMELHO[1]
            elif y < cy:
                a[y, x] = FOLHAGEM[6]; a[y, x + 1] = FOLHAGEM[5]
            else:
                a[y, x] = FOLHAGEM[4]; a[y + 1, x] = FOLHAGEM[2]
    return para_img(a)


def banco():
    """Banco de concreto com ripas de madeira e encosto, 3/4. 64×32."""
    W, H = 64, 32
    a = tela(W, H)
    sombra_chao(a, 2, 24, 62, 31, 80)
    for x in (7, 49):
        peca(a, m_ret(W, H, x, 16, x + 7, 28), CONCRETO, "frente", brilho=False)
    for y in (2, 7):
        peca(a, m_ret_arred(W, H, 3, y, 60, y + 3, 1), MADEIRA, "cil_h", brilho=False)
    for x in (9, 53):
        peca(a, m_ret(W, H, x, 6, x + 2, 15), METAL, "cil_v", brilho=False)
    for y in (13, 17, 21):
        peca(a, m_ret_arred(W, H, 2, y, 61, y + 3, 1), MADEIRA, "cil_h", brilho=False)
    r = _rnd(4)
    for _ in range(26):   # veio da madeira
        y = r.choice((3, 4, 8, 9, 14, 15, 18, 19, 22, 23))
        x = r.randrange(5, 56)
        a[y, x:x + r.randrange(3, 7)] = MADEIRA[2]
    for y in (14, 18, 22, 3, 8):   # parafusos
        for x in (11, 54):
            a[y, x] = METAL[4]
    return para_img(a)


# Fonte pixel 3×5 própria (placas pequenas)
MINI = {
    "S": ["111", "100", "111", "001", "111"], "U": ["101", "101", "101", "101", "111"],
    "C": ["111", "100", "100", "100", "111"], "O": ["111", "101", "101", "101", "111"],
    " ": ["000"] * 5,
}


def texto_mini(a, x, y, s, cor):
    for ch in s:
        g = MINI.get(ch, MINI[" "])
        for j, lin in enumerate(g):
            for i, b in enumerate(lin):
                if b == "1":
                    px(a, x + i, y + j, cor)
        x += len(g[0]) + 1
    return x


def _abacaxi(a, x, y):
    W, H = a.shape[1], a.shape[0]
    corpo = m_elipse(W, H, x, y + 4, x + 6, y + 13)
    peca(a, corpo, rampa("#5a3a08", "#9a6614", "#c89024", "#e8b440", "#f8d870", "#fff2c0"), "esfera")
    for yy in range(y + 6, y + 13, 2):
        for xx in range(x + 1, x + 6, 2):
            if corpo[yy, xx]:
                a[yy, xx] = hx("#8a5a10")
    folhas = (m_poli(W, H, [(x + 3, y - 2), (x + 5, y + 4), (x + 1, y + 4)])
              | m_poli(W, H, [(x, y), (x + 3, y + 4), (x + 1, y + 4)])
              | m_poli(W, H, [(x + 6, y), (x + 5, y + 4), (x + 3, y + 4)]))
    peca(a, folhas, rampa("#1a3a14", "#2a5a1e", "#3c7a2a", "#58983a", "#80b858"), "auto", raio=2, brilho=False)


def quiosque_marica():
    """Quiosque de sucos da orla: telhado de telhas, toldo listrado, balcão
    com frutas e copos, placa SUCOS, banquinhos. 96×96, base em y=92."""
    W, H = 96, 96
    a = tela(W, H)
    sombra_chao(a, 4, 84, 94, 95, 90)
    parede = rampa("#6e5a50", "#b8a690", "#d8c8b0", "#eadcc4", "#f6ecd8", "#fffaf0")
    peca(a, m_ret(W, H, 10, 44, 85, 91), parede, "frente", brilho=False)
    peca(a, m_ret(W, H, 10, 84, 85, 91), rampa("#1a3a40", "#24525a", "#2e6a72", "#3c848a", "#5aa0a2", "#8cc6c4"), "frente", brilho=False)
    a[50:66, 15:81] = hx("#3a2a30")   # vão de atendimento
    a[50:52, 15:81] = hx("#2a1e24")
    a[56, 17:79] = MADEIRA[3]          # prateleira
    a[57, 17:79] = MADEIRA[1]
    cores = ["#e8604a", "#f4c040", "#7ac45a", "#e88ab0", "#f49a3a", "#a070d0", "#5ab0e0"]
    for i, x in enumerate(range(19, 77, 5)):
        c = hx(cores[i % len(cores)])
        a[52:56, x:x + 3] = c
        a[52, x] = misturar(c, (255, 255, 255, 255), 0.5)
        a[53:56, x + 2] = misturar(c, (0, 0, 0, 255), 0.3)
        a[51, x + 1] = misturar(c, (0, 0, 0, 255), 0.5)
    a[59:65, 66:72] = hx("#c8e8f0"); a[60:64, 67:71] = hx("#f4a040"); a[59, 67] = (255, 255, 255, 255)
    a[65, 65:73] = METAL[1]
    peca(a, m_ret(W, H, 8, 66, 87, 70), MADEIRA, "plano", brilho=False)
    a[66, 9:87] = MADEIRA[5]
    peca(a, m_ret(W, H, 10, 71, 85, 83), MADEIRA, "frente", brilho=False)
    for x in range(14, 84, 8):
        a[72:83, x] = MADEIRA[1]
        a[72:83, x + 1] = MADEIRA[4]
    _abacaxi(a, 16, 54)
    coco = rampa("#203c14", "#36621e", "#4c8428", "#68a83a", "#8cc858", "#d0f0a0")
    for (cx, cy) in ((29, 63), (35, 63)):
        peca(a, m_elipse(W, H, cx - 3, cy - 3, cx + 3, cy + 3), coco, "esfera")
    lar = rampa("#7a3a08", "#c0641a", "#e88a26", "#f8ac42", "#ffd27a", "#fff2c8")
    for (cx, cy) in ((44, 64), (49, 64), (46, 61)):
        peca(a, m_elipse(W, H, cx - 2, cy - 2, cx + 2, cy + 2), lar, "esfera")
    for i, x in enumerate((56, 62, 76)):   # copos de suco com canudo
        c = hx(("#f4a040", "#e8604a", "#b8d860")[i])
        a[60:66, x:x + 4] = hx("#e8f4f4")
        a[61:66, x:x + 4] = c
        a[61:66, x + 3] = misturar(c, (0, 0, 0, 255), 0.25)
        a[61, x] = misturar(c, (255, 255, 255, 255), 0.5)
        a[56:61, x + 2] = VERMELHO[4]
    tel = rampa("#4a1610", "#7a2618", "#9e3420", "#bf4a2c", "#d86a44", "#f09a70")
    telh = m_poli(W, H, [(16, 10), (80, 10), (93, 38), (3, 38)])
    a[telh] = tel[3]
    for y in range(12, 38, 4):   # fileiras de telha: luz em cima de cada uma
        for x in range(W):
            if telh[y, x]:
                a[y, x] = tel[1]
                if telh[y + 1, x]:
                    a[y + 1, x] = tel[4] if (x + y) % 7 else tel[5]
                if (x + (y // 4) * 3) % 6 == 0:
                    a[y + 1:y + 4, x] = tel[2]
    for y in range(10, 39):      # lado direito do telhado mais escuro (vira para longe da luz)
        for x in range(W):
            if telh[y, x] and x > 48 + (y - 10) * 0.2 + 22:
                a[y, x] = misturar(a[y, x], tel[0], 0.25)
    contorno_seletivo(a, telh, tel)
    peca(a, m_ret_arred(W, H, 14, 7, 82, 11, 2), tel, "cil_h")
    for x in range(4, 92):       # toldo listrado com franja ondulada
        listra = ((x - 4) // 6) % 2 == 0
        for y in range(38, 45):
            a[y, x] = (VERMELHO[4] if y < 41 else VERMELHO[3]) if listra else (BRANCO_P[5] if y < 41 else BRANCO_P[4])
        fr = 45 + (1 if (x - 4) % 6 in (2, 3) else 0)
        a[45:fr + 1, x] = VERMELHO[2] if listra else BRANCO_P[2]
        a[fr + 1, x] = (*SOMBRA, 110)
    a[38, 4:92] = BRANCO_P[5]
    a[38:47, 4] = VERMELHO[0]
    a[38:47, 91] = VERMELHO[0]
    placa = rampa("#2a4a1a", "#3c6a26", "#4e8a32", "#64a63e", "#80c050", "#b0e080")
    peca(a, m_ret_arred(W, H, 33, 0, 62, 9, 2), placa, "plano", brilho=False)
    texto_mini(a, 39, 3, "SUCOS", placa[0])
    texto_mini(a, 38, 2, "SUCOS", BRANCO_P[5])
    for x in (22, 46, 70):       # banquinhos
        peca(a, m_ret(W, H, x + 2, 86, x + 3, 93), METAL, "cil_v", brilho=False)
        peca(a, m_elipse(W, H, x - 1, 82, x + 6, 87), VERMELHO, "esfera")
    return para_img(a)


def lixeira_orla():
    """Lixeira da orla (verde-escura neutra, NÃO é uma das 6 lixeiras do jogo):
    cesto com frisos, tampa e poste. 32×32."""
    W, H = 32, 32
    a = tela(W, H)
    sombra_chao(a, 7, 27, 25, 31, 85)
    verde = rampa("#0e2420", "#163a32", "#1f4e42", "#2a6454", "#3a7c68", "#7ab8a0")
    peca(a, m_ret(W, H, 15, 22, 16, 29), METAL, "cil_v", brilho=False)
    corpo = m_poli(W, H, [(8, 8), (23, 8), (22, 24), (9, 24)])
    peca(a, corpo, verde, "cil_v")
    for x in range(11, 22, 3):
        a[11:23, x] = verde[2]
    peca(a, m_elipse(W, H, 7, 4, 24, 10), verde, "esfera")
    a[6:8, 12:20] = hx("#0a1612")
    a[8, 12:20] = verde[1]
    return para_img(a)


def _bici(a, x, y):
    """Bicicleta de perfil (22×14), quadro laranja."""
    W, H = a.shape[1], a.shape[0]
    pneu = rampa("#141218", "#24222a", "#34323c", "#4a4854")
    for cx in (x + 4, x + 18):
        roda = m_elipse(W, H, cx - 5, y + 3, cx + 5, y + 13) & ~m_elipse(W, H, cx - 3, y + 5, cx + 3, y + 11)
        peca(a, roda, pneu, "auto", raio=1, brilho=False)
        a[y + 8, cx] = METAL[4]
    laranja = rampa("#5a2a08", "#a04a10", "#d06a1a", "#f08c2c", "#ffb860", "#fff0c8")
    quadro = m_desenho(W, H, lambda d: [d.line(p, fill=255, width=2) for p in
                                        ([x + 4, y + 8, x + 9, y + 2, x + 17, y + 2, x + 18, y + 8],
                                         [x + 9, y + 2, x + 11, y + 8, x + 4, y + 8], [x + 11, y + 8, x + 17, y + 2])])
    peca(a, quadro, laranja, "auto", raio=1)
    a[y, x + 7:x + 11] = hx("#2a2228"); a[y + 1, x + 8:x + 10] = hx("#4a3e48")
    linha(a, x + 17, y + 2, x + 16, y - 1, METAL[2]); a[y - 1, x + 14:x + 18] = METAL[3]


def bicicletario():
    """Bicicletário: 3 arcos de aço em "U" invertido e uma bicicleta laranja
    estacionada. 64×32."""
    W, H = 64, 32
    a = tela(W, H)
    sombra_chao(a, 2, 25, 62, 31, 70)
    for x0 in (4, 24, 44):
        arco = m_desenho(W, H, lambda d, x0=x0: d.rounded_rectangle([x0, 6, x0 + 14, 40], 7, outline=255, width=3))
        arco &= m_ret(W, H, 0, 0, W, 28)
        a[28:30, x0:x0 + 3] = (*SOMBRA, 120)
        a[28:30, x0 + 12:x0 + 15] = (*SOMBRA, 120)
        peca(a, arco, METAL, "auto", raio=2)
    _bici(a, 22, 14)
    return para_img(a)


def barco_pesca():
    """Canoa de pesca vista de cima em 3/4, na água: casco azul com amurada
    branca, fundo de tábuas, bancos, remo, rede e boia. 64×32."""
    W, H = 64, 32
    a = tela(W, H)
    s = tela(W, H)
    s[m_elipse(W, H, 4, 14, 62, 29)] = (*LAGOA[0][:3], 120)
    compor(a, s)
    for y, x0, x1 in ((27, 6, 22), (28, 40, 58), (25, 57, 63), (24, 0, 5)):
        a[y, x0:x1] = (*LAGOA[6][:3], 210)
        a[y + 1, x0 + 1:x1 - 1] = (*LAGOA[1][:3], 170)
    casco = m_poli(W, H, [(2, 15), (10, 8), (30, 6), (52, 7), (62, 13), (54, 21), (30, 24), (10, 22)])
    azul_casco = rampa("#14304a", "#1f4a6c", "#2c628a", "#3c7ca8", "#5a9ac4", "#a8d4f0")
    peca(a, casco, azul_casco, "auto", raio=4)
    interior = m_poli(W, H, [(6, 14), (12, 10), (30, 9), (50, 10), (58, 13), (52, 18), (30, 20), (12, 18)])
    a[dilatar(interior) & casco & ~interior] = BRANCO_P[4]
    a[dilatar(interior) & casco & ~interior & (np.arange(H)[:, None] > 15)] = BRANCO_P[2]
    peca(a, interior, MADEIRA, "auto", raio=3, deslocar_luz=-0.15, contorno=False)
    for y in range(11, 19, 2):
        for x in range(8, 58):
            if interior[y, x] and x % 9:
                a[y, x] = MADEIRA[2]
    for x in (20, 40):
        peca(a, m_ret(W, H, x, 9, x + 3, 19) & interior, MADEIRA, "plano", brilho=False)
        a[9:20, x + 3] = MADEIRA[1]
    linha(a, 14, 21, 46, 5, MADEIRA[4]); linha(a, 15, 21, 47, 5, MADEIRA[1])
    peca(a, m_elipse(W, H, 44, 2, 50, 7), MADEIRA, "esfera")
    peca(a, m_elipse(W, H, 25, 11, 34, 17), rampa("#5a5040", "#8a7a5a", "#a8986c", "#c4b488", "#e0d4a8"), "auto", raio=2, ruido=0.25, semente=3)
    peca(a, m_elipse(W, H, 47, 12, 52, 17), VERMELHO, "esfera")
    a[14, 48:51] = VERMELHO[0]
    return para_img(a)
