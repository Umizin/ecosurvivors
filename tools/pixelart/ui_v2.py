"""Cartas, painéis, botões e barras, 2ª versão (2026-11-24). Mesmos nomes,
tamanhos e margens 9-slice da 1ª versão:
  painel.png              24×24, margens 8 (o miolo 8×8 é liso: estica sem borrar)
  botao_*.png             32×16, margens 6 (miolo liso na horizontal)
  loja_fundo.png          32×32, margens 8, toldo com listras de período 8 (eixo em TILE)
  barra_xp_fundo/cheia    12×10, margens 4 na horizontal
  barra_chefe_fundo/cheia 48×12, margens 5 (esq./dir.) e 4 (cima/baixo)
  carta_<raridade>.png    48×64 (comum, incomum, rara, epica, lendaria, evolucao) e carta_verso
  brilho_lendario_anim    4 quadros 64×80, a carta fica em (8, 8)
Raridade é só visual (sem compra, sem loot box).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np
from PIL import Image

from pincel import (hx, rampa, tela, para_img, m_vazia, m_elipse, m_ret, m_poli, m_ret_arred,
                    m_desenho, deslocar, dilatar, erodir, borda, peca, contorno_seletivo, px, linha,
                    folha, misturar, compor)

PAPEL = [hx(c) for c in ("#d8c8a8", "#eadcc0", "#f6ecd6", "#fdf6e8", "#fffbf2")]
TINTA = hx("#3b2f4a")

# rampa da moldura: [contorno, sombra2, sombra1, base, luz, brilho], janela, gema
RARIDADES = {
    "comum":    (rampa("#3a3c48", "#5e626e", "#7e838f", "#a2a7b2", "#c8ccd4", "#eef0f4"), "#e4e7ec", None),
    "incomum":  (rampa("#123e2e", "#1e6448", "#2c8a62", "#40ae7e", "#78d4a6", "#d4f8e4"), "#d2f4e2", "jade"),
    "rara":     (rampa("#122a5a", "#1e4a90", "#2e6cc4", "#4a8ee0", "#86bcf4", "#e0f0ff"), "#d6e8fc", "safira"),
    "epica":    (rampa("#2a1050", "#4a1e84", "#6a30b4", "#8e4ad8", "#ba86f2", "#f2e2ff"), "#ead8fc", "ametista"),
    "lendaria": (rampa("#5a3606", "#94600e", "#c88c1a", "#eab432", "#ffd866", "#fff8d0"), "#fff2c4", "topazio"),
    "evolucao": (rampa("#5a1e06", "#943a0e", "#c85a1a", "#ea7e2e", "#ffae5e", "#fff0d0"), "#ffe4c8", "rubi"),
}
GEMAS = {
    "jade": rampa("#0e3a26", "#1e6a44", "#34a06a", "#5ad49a", "#a8f4cc", "#ffffff"),
    "safira": rampa("#0e1e5a", "#1a3a9a", "#2e60d8", "#5a90f4", "#a8ccff", "#ffffff"),
    "ametista": rampa("#2a0a4a", "#4e1a8a", "#7a34c8", "#a866ec", "#d8b0ff", "#ffffff"),
    "topazio": rampa("#5a2a04", "#a0540a", "#e08a1a", "#ffb83a", "#ffe08a", "#ffffff"),
    "rubi": rampa("#4a0a14", "#8a1428", "#c82a3c", "#f05a64", "#ffa8a8", "#ffffff"),
}
N_GEMAS = {"comum": 0, "incomum": 1, "rara": 2, "epica": 3, "lendaria": 3, "evolucao": 3}


def _gema(a, cx, cy, rp, r=2):
    """Gema lapidada em losango: metade de cima clara, de baixo escura, brilho."""
    W, H = a.shape[1], a.shape[0]
    m = m_poli(W, H, [(cx, cy - r - 0.5), (cx + r + 0.5, cy), (cx, cy + r + 0.5), (cx - r - 0.5, cy)])
    cont = dilatar(m) & ~m
    a[cont] = rp[0]
    yy, xx = np.mgrid[0:H, 0:W]
    a[m] = rp[3]
    a[m & (yy < cy)] = rp[4]
    a[m & (yy > cy) & (xx >= cx)] = rp[2]
    a[m & (yy > cy) & (xx < cx)] = rp[3]
    px(a, int(cx - 1) if r > 1 else int(cx), int(cy - 1), rp[5])


def _papel(a, m, sem=1):
    """Papel creme com fibra sutil e base um pouco mais escura (volume)."""
    r = random.Random(sem)
    a[m] = PAPEL[3]
    ys, xs = np.nonzero(m)
    for i in range(len(xs)):
        k = r.random()
        if k < 0.05:
            a[ys[i], xs[i]] = PAPEL[2]
        elif k < 0.07:
            a[ys[i], xs[i]] = PAPEL[4]


def carta(rar):
    W, H = 48, 64
    rp, janela_hex, gema = RARIDADES[rar]
    a = tela(W, H)
    fora = m_ret_arred(W, H, 0, 0, W - 1, H - 1, 4)
    dentro = m_ret_arred(W, H, 4, 4, W - 5, H - 5, 2)
    # moldura com volume (almofada) e contorno seletivo
    peca(a, fora & ~dentro, rp, "auto", raio=2, forca=1.8, brilho=False)
    _papel(a, dentro, 3)
    # sombra interna do papel (a moldura projeta em cima/esquerda)
    a[dentro & ~deslocar(dentro, 0, 1)] = PAPEL[1]
    a[dentro & ~deslocar(dentro, 1, 0)] = PAPEL[1]
    a[dentro & ~deslocar(dentro, 0, -1)] = PAPEL[2]
    # janela do ícone (rebaixada): luz radial no centro, sombra interna em cima
    jan = m_ret_arred(W, H, 7, 7, 40, 30, 2)
    base = hx(janela_hex)
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.sqrt(((xx - 23.5) / 17) ** 2 + ((yy - 18.5) / 12) ** 2)
    a[jan] = misturar(base, rp[3], 0.18)
    a[jan & (d < 0.85)] = base
    a[jan & (d < 0.55)] = misturar(base, (255, 255, 255, 255), 0.45)
    a[jan & (d < 0.85) & (d >= 0.78) & ((xx + yy) % 2 == 0)] = misturar(base, rp[3], 0.18)
    a[jan & (d < 0.55) & (d >= 0.49) & ((xx + yy) % 2 == 0)] = base
    a[jan & ~deslocar(jan, 0, 1)] = rp[2]
    a[jan & ~deslocar(jan, 1, 0)] = rp[2]
    a[jan & ~deslocar(jan, 0, -1)] = misturar(base, (255, 255, 255, 255), 0.6)
    a[jan & ~deslocar(jan, -1, 0)] = misturar(base, (255, 255, 255, 255), 0.6)
    moldura_jan = dilatar(jan) & ~jan
    a[moldura_jan] = rp[1]
    # filete decorativo sob a janela (separa ícone e texto)
    for x in range(10, 38):
        a[33, x] = rp[3] if x % 2 == 0 else PAPEL[3]
    a[33, 23:25] = rp[4]
    # raios na janela das cartas douradas
    if rar in ("lendaria", "evolucao"):
        ang = np.arctan2(yy - 18.5, xx - 23.5)
        raios = jan & (np.cos(ang * 8) > 0.55) & (d > 0.35)
        a[raios] = misturar(base, rp[4], 0.55)
    # enfeites por raridade
    if rar in ("rara", "epica", "lendaria", "evolucao"):
        for (x, y) in ((4, 4), (43, 4), (4, 59), (43, 59)):   # rebites nos cantos
            g = GEMAS[gema] if rar != "rara" else rampa("#2e3440", "#5e6878", "#8a94a4", "#b4bcc8", "#dce2ea", "#ffffff")
            _gema(a, x, y, g, 1)
    if rar in ("epica", "lendaria", "evolucao"):
        for (x, y, sx, sy) in ((7, 7, 1, 1), (40, 7, -1, 1), (7, 56, 1, -1), (40, 56, -1, -1)):   # cantoneiras
            for i in range(4):
                px(a, x + i * sx, y, rp[4]); px(a, x, y + i * sy, rp[4])
            px(a, x + sx, y + sy, rp[3])
    if rar in ("lendaria", "evolucao"):   # estrela no topo
        st = m_poli(W, H, [(24, -1), (25.5, 2), (29, 2.5), (26.3, 4.5), (27.5, 8), (24, 6), (20.5, 8), (21.7, 4.5), (19, 2.5), (22.5, 2)])
        a[dilatar(st) & ~st] = rp[0]
        a[st] = rp[4]
        a[st & (yy > 4)] = rp[3]
        a[2, 23] = rp[5]
    # gemas na base
    n = N_GEMAS[rar]
    if n:
        grande = rar in ("lendaria", "evolucao")
        xs = {1: [23.5], 2: [19.5, 27.5], 3: [15.5, 23.5, 31.5]}[n]
        for x in xs:
            _gema(a, x, 59.5, GEMAS[gema], 3 if grande else 2)
    return para_img(a)


def carta_verso():
    W, H = 48, 64
    rp = RARIDADES["lendaria"][0]
    a = tela(W, H)
    fora = m_ret_arred(W, H, 0, 0, W - 1, H - 1, 4)
    dentro = m_ret_arred(W, H, 4, 4, W - 5, H - 5, 2)
    peca(a, fora & ~dentro, rp, "auto", raio=2, forca=1.8, brilho=False)
    noite = rampa("#0e0a1e", "#1a1434", "#241c46", "#30265a", "#40347a", "#6a5aa8")
    peca(a, dentro, noite, "esfera", contorno=False, brilho=False, deslocar_luz=-0.1)
    yy, xx = np.mgrid[0:H, 0:W]
    trelica = dentro & (((xx + yy) % 8 == 0) | ((xx - yy) % 8 == 0))
    a[trelica] = noite[4]
    a[dentro & (((xx + yy) % 8 == 0) & ((xx - yy) % 8 == 0))] = rp[3]
    # medalhão central: círculo dourado com triângulo de 3 setas (separar)
    med = m_elipse(W, H, 11, 19, 36, 44)
    peca(a, med, rp, "esfera", brilho=True)
    miolo = m_elipse(W, H, 14, 22, 33, 41)
    peca(a, miolo, noite, "esfera", contorno=False, brilho=False)
    tri = m_desenho(W, H, lambda d: d.polygon([(23.5, 25), (31, 37), (16, 37)], outline=255, width=2))
    peca(a, tri, rp, "auto", raio=1, contorno=False)
    for (x, y) in ((27, 30), (23, 37), (19, 30)):   # pontas de seta no triângulo
        a[y - 1:y + 2, x - 1:x + 2] = np.where(tri[y - 1:y + 2, x - 1:x + 2, None], rp[5], a[y - 1:y + 2, x - 1:x + 2])
    for (x, y) in ((8, 8), (39, 8), (8, 55), (39, 55), (24, 9), (24, 54)):
        a[y, x] = rp[4]
        px(a, x - 1, y, noite[5]); px(a, x + 1, y, noite[5])
    return para_img(a)


def brilho_lendario_anim():
    """Aura dourada atrás da carta lendária: raios girando, halo e faíscas."""
    W, H = 64, 80
    quadros = []
    yy, xx = np.mgrid[0:H, 0:W]
    cx, cy = 31.5, 39.5
    ang = np.arctan2(yy - cy, xx - cx)
    dist = np.sqrt(((xx - cx) / 30) ** 2 + ((yy - cy) / 38) ** 2)
    for q in range(4):
        a = tela(W, H)
        raios = np.cos(ang * 10 + q * math.pi / 10 * 2) > 0.6
        halo = (dist > 0.7) & (dist < 1.02)
        alfa = np.clip((1.02 - dist) / 0.32, 0, 1)
        cor = np.zeros((H, W, 4), dtype=np.uint8)
        cor[...] = (255, 214, 90, 0)
        cor[halo, 3] = (alfa[halo] * 150).astype(np.uint8)
        forte = halo & raios
        cor[forte] = (255, 236, 150, 0)
        cor[forte, 3] = (alfa[forte] * 230).astype(np.uint8)
        a[:] = cor
        # anel quantizado em 3 tons (pixel art, não degradê liso)
        a[halo & (dist < 0.78)] = (255, 246, 200, 210)
        a[..., 3] = (np.round(a[..., 3] / 64.0) * 64).clip(0, 255).astype(np.uint8)
        r = random.Random(q)
        for (sx, sy) in ((5, 6), (58, 9), (3, 70), (60, 72), (31, 2), (32, 77), (2, 38), (61, 40)):
            if r.random() < 0.6:
                c = (255, 255, 255, 255)
                for ox, oy, al in ((0, 0, 255), (1, 0, 200), (-1, 0, 200), (0, 1, 200), (0, -1, 200)):
                    px(a, sx + ox, sy + oy, (255, 250, 220, al))
                if (q + sx) % 2:
                    for ox, oy in ((2, 0), (-2, 0), (0, 2), (0, -2)):
                        px(a, sx + ox, sy + oy, (255, 230, 140, 150))
        quadros.append(a)
    return folha(quadros)


# -------------------------------------------------------- painéis/botões ----

def painel():
    """24×24, margens 8: borda roxa-escura, papel creme, base mais escura (dá
    espessura) e brilho no topo. Miolo 8×8 liso."""
    W = H = 24
    a = tela(W, H)
    fora = m_ret_arred(W, H, 0, 0, 23, 23, 5)
    a[fora] = TINTA
    corpo = m_ret_arred(W, H, 1, 1, 22, 22, 4)
    a[corpo] = PAPEL[1]                          # espessura (aparece embaixo)
    topo = m_ret_arred(W, H, 1, 1, 22, 20, 4)
    a[topo] = PAPEL[3]
    a[topo & ~deslocar(topo, 0, 1)] = PAPEL[4]   # brilho da borda de cima
    a[2, 5:19] = (255, 255, 255, 255)
    a[topo & ~deslocar(topo, 1, 0)] = PAPEL[4]
    a[topo & ~deslocar(topo, -1, 0)] = PAPEL[2]
    a[20, 2:22] = PAPEL[2]
    for (x, y) in ((3, 3), (20, 3)):            # pregos dourados nos cantos
        a[y, x] = hx("#e8b432"); px(a, x, y + 1, hx("#94600e"))
    return para_img(a)


BOTAO = {"normal": rampa("#123c3a", "#1e5e5a", "#2a807a", "#3fa59c", "#66c8be", "#c4f4ec"),
         "hover": rampa("#164a46", "#287872", "#3a9c94", "#56c0b6", "#86e0d6", "#e0fffa"),
         "pressionado": rampa("#0e302e", "#184c48", "#226a66", "#2f8a84", "#4aa8a0", "#a0e0d8")}


def botao(estado):
    """32×16, margens 6. Turquesa (não compete com as cores das lixeiras).
    Normal/hover: topo + espessura de 2 px; pressionado: afundado 2 px."""
    W, H = 32, 16
    rp = BOTAO[estado]
    a = tela(W, H)
    desce = 2 if estado == "pressionado" else 0
    a[m_ret_arred(W, H, 0, desce, 31, 15, 4)] = rp[0]
    if not desce:
        a[m_ret_arred(W, H, 1, 3, 30, 14, 3)] = rp[1]       # espessura
    face = m_ret_arred(W, H, 1, 1 + desce, 30, 12 if not desce else 14, 3)
    a[face] = rp[3]
    meio = face & (np.mgrid[0:H, 0:W][0] >= 7 + desce)
    a[meio] = rp[2] if estado != "hover" else rp[3]
    a[face & ~deslocar(face, 0, 1)] = rp[4]
    a[2 + desce, 4:28] = rp[5]
    a[3 + desce, 3] = rp[4]
    a[face & ~deslocar(face, 0, -1)] = rp[1] if not desce else rp[2]
    if estado == "hover":   # brilhinho extra no canto
        a[3, 5:8] = (255, 255, 255, 255)
    return para_img(a)


def loja_fundo():
    """32×32, margens 8: toldo listrado de quiosque (período 8: 4 turquesa + 4
    creme), colunas de madeira, balcão embaixo e miolo creme liso."""
    W = H = 32
    a = tela(W, H)
    mad = rampa("#3a2210", "#6a3e1e", "#94582c", "#b8763c", "#d69a5a", "#f4d0a0")
    a[4:, :] = mad[0]
    a[5:31, 1:31] = mad[3]
    for x in (1, 2, 3):          # colunas laterais com veio
        a[8:27, x] = mad[4] if x == 1 else mad[3]
        a[8:27, 31 - x] = mad[2] if x == 1 else mad[3]
    a[8:26, 4:28] = PAPEL[3]
    a[8, 4:28] = PAPEL[1]        # sombra do toldo no papel
    a[9, 4:28] = PAPEL[2]
    a[8:26, 4] = PAPEL[2]
    a[25, 4:28] = PAPEL[2]
    a[26, 1:31] = mad[5]         # tampo do balcão
    a[27, 1:31] = mad[4]
    a[28:31, 1:31] = mad[2]
    for x in range(4, 30, 8):
        a[28:31, x] = mad[1]
    a[30, 1:31] = mad[1]
    tq = rampa("#0e3a38", "#1e605c", "#2c8680", "#3fb5ad", "#7ad8d0", "#d0fff8")
    cr = [hx("#b8a688"), hx("#e4d6b8"), hx("#f6ecd6"), hx("#fff8e8")]
    for x in range(W):
        lis = (x // 4) % 2 == 0
        for y in range(0, 7):
            if lis:
                c = tq[4] if y == 1 else tq[3] if y < 4 else tq[2]
            else:
                c = cr[3] if y == 1 else cr[2] if y < 4 else cr[1]
            a[y, x] = c
        a[0, x] = tq[0] if lis else cr[0]
        if x % 4 in (1, 2):      # franja em ondas
            a[7, x] = tq[2] if lis else cr[1]
            a[8, x] = (60, 40, 30, 90)
        else:
            a[7, x] = (60, 40, 30, 90)
    return para_img(a)


ROXO_XP = rampa("#2a0e4a", "#4a1c80", "#6a2cb4", "#8e48dc", "#b882f4", "#f0dcff")


def barra_xp():
    W, H = 12, 10
    f = tela(W, H)
    f[m_ret_arred(W, H, 0, 0, 11, 9, 3)] = TINTA
    f[m_ret_arred(W, H, 1, 1, 10, 8, 2)] = hx("#2a2236")
    f[2, 2:10] = hx("#1e1828")   # sombra interna
    f[8, 2:10] = hx("#4a3e5a")   # luz da borda de baixo (rebaixo)
    c = tela(W, H)
    m = m_ret_arred(W, H, 1, 1, 10, 8, 2)
    c[m] = ROXO_XP[3]
    c[m & (np.mgrid[0:H, 0:W][0] >= 6)] = ROXO_XP[2]
    c[7, 2:10] = ROXO_XP[1]
    c[2, 2:10] = ROXO_XP[4]
    c[3, 3:9] = ROXO_XP[5]
    c[3, 2] = ROXO_XP[4]; c[3, 9] = ROXO_XP[4]
    return para_img(f), para_img(c)


def barra_chefe_fundo():
    W, H = 48, 12
    a = tela(W, H)
    a[m_ret_arred(W, H, 0, 0, 47, 11, 3)] = hx("#1a1222")
    a[m_ret_arred(W, H, 1, 1, 46, 10, 2)] = hx("#4a3a58")
    a[1, 3:45] = hx("#6e5c80")
    a[10, 3:45] = hx("#2e2438")
    a[3:9, 3:45] = hx("#1e1626")
    a[3, 3:45] = hx("#120c18")
    a[8, 3:45] = hx("#2a2034")
    for x in (1, 46):            # rebites dourados (ficam nas margens de 5 px)
        a[5, x] = hx("#ffd866"); a[6, x] = hx("#94600e")
    return para_img(a)


def barra_chefe_cheia():
    """Gosma roxa (cor da Poluição do HUD, não de lixeira) em 6 tons, com
    brilho em cima. Liso na horizontal para esticar no 9-slice."""
    W, H = 48, 12
    a = tela(W, H)
    cores = ["#f6c8ff", "#d886f0", "#b45ae0", "#9040c4", "#6e2a9e", "#521c7e"]
    for i, y in enumerate(range(3, 9)):
        a[y, 3:45] = hx(cores[i])
    a[3, 3] = hx("#b45ae0"); a[3, 44] = hx("#b45ae0")
    a[8, 3] = hx("#3a1060"); a[8, 44] = hx("#3a1060")
    return para_img(a)


ARQUIVOS = {}
for _r in ("comum", "incomum", "rara", "epica", "lendaria", "evolucao"):
    ARQUIVOS["assets/ui/carta_%s.png" % _r] = (lambda r: lambda: carta(r))(_r)
ARQUIVOS["assets/ui/carta_verso.png"] = carta_verso
ARQUIVOS["assets/ui/brilho_lendario_anim.png"] = brilho_lendario_anim
ARQUIVOS["assets/ui/painel.png"] = painel
for _e in ("normal", "hover", "pressionado"):
    ARQUIVOS["assets/ui/botao_%s.png" % _e] = (lambda e: lambda: botao(e))(_e)
ARQUIVOS["assets/ui/loja_fundo.png"] = loja_fundo
ARQUIVOS["assets/ui/barra_xp_fundo.png"] = lambda: barra_xp()[0]
ARQUIVOS["assets/ui/barra_xp_cheia.png"] = lambda: barra_xp()[1]
ARQUIVOS["assets/chefes/barra_chefe_fundo.png"] = barra_chefe_fundo
ARQUIVOS["assets/chefes/barra_chefe_cheia.png"] = barra_chefe_cheia
