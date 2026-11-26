"""Pincel: funções de pintura com volume para a 2ª versão da pixel art (2026-11-24).

Por que existe: a 1ª versão desenhava cada peça com 2 ou 3 cores chapadas e
contorno escuro igual em tudo, e o usuário achou "bem ruim". O estilo aprovado
(monstrinhos do PixelLab) tem:
  - sombreamento suave com 4 a 6 tons por material (uma RAMPA de cor);
  - luz vindo do alto à esquerda;
  - contorno SELETIVO: tom escuro da própria cor embaixo/direita e um tom
    médio no lado iluminado, nunca preto puro em volta de tudo;
  - brilho pontual (1 a 3 pixels) no ponto mais iluminado.

Este módulo faz isso de forma explicável: cada peça é uma MÁSCARA (onde ela
existe) + uma RAMPA (tons do material, do mais escuro ao mais claro) + uma
FORMA (como a superfície se curva). A forma vira um vetor normal por pixel; a
luz é o produto escalar normal·luz; o valor é cortado em faixas, uma por tom.

Usa numpy (vem com o Pillow na maioria das instalações; `pip install numpy`).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw

# Luz do alto à esquerda, um pouco de frente (mesma do estilo aprovado)
LUZ = np.array([-0.55, -0.70, 0.62])
LUZ = LUZ / np.linalg.norm(LUZ)

SOMBRA_CHAO = (58, 40, 52)   # sombra no chão: roxo-amarronzado quente, não preto


# ---------------------------------------------------------------- cores ----

def hx(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def rampa(*hexes):
    """Rampa do material: [contorno, sombra2, sombra1, base, luz, brilho...].
    O índice 0 é SEMPRE o contorno (tom escuro e saturado do material)."""
    return [hx(h) for h in hexes]


def misturar(c1, c2, t):
    c1, c2 = [int(v) for v in c1], [int(v) for v in c2]   # aceita pixel numpy (uint8)
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(4))


# --------------------------------------------------------------- telas -----

def tela(w, h):
    return np.zeros((h, w, 4), dtype=np.uint8)


def para_img(arr):
    return Image.fromarray(arr, "RGBA")


def de_img(img):
    return np.array(img.convert("RGBA"), dtype=np.uint8)


def compor(base, topo, x=0, y=0):
    """Cola `topo` (array RGBA) sobre `base` na posição (x, y), com alfa."""
    im = para_img(base)
    im.alpha_composite(para_img(topo), (x, y))
    base[:] = de_img(im)


# ------------------------------------------------------------- máscaras ----

def m_vazia(w, h):
    return np.zeros((h, w), dtype=bool)


def m_desenho(w, h, func):
    """Máscara desenhada com o ImageDraw do Pillow: func(d) recebe o Draw."""
    im = Image.new("L", (w, h), 0)
    func(ImageDraw.Draw(im))
    return np.array(im) > 127


def m_elipse(w, h, x0, y0, x1, y1):
    return m_desenho(w, h, lambda d: d.ellipse([x0, y0, x1, y1], fill=255))


def m_ret(w, h, x0, y0, x1, y1):
    m = m_vazia(w, h)
    m[max(0, y0):y1 + 1, max(0, x0):x1 + 1] = True
    return m


def m_poli(w, h, pts):
    return m_desenho(w, h, lambda d: d.polygon(pts, fill=255))


def m_ret_arred(w, h, x0, y0, x1, y1, r):
    return m_desenho(w, h, lambda d: d.rounded_rectangle([x0, y0, x1, y1], r, fill=255))


def deslocar(m, dx, dy, preencher=False):
    out = np.full_like(m, preencher)
    h, w = m.shape
    xs0, xs1 = max(0, -dx), min(w, w - dx)
    ys0, ys1 = max(0, -dy), min(h, h - dy)
    out[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx] = m[ys0:ys1, xs0:xs1]
    return out


def erodir(m, n=1):
    for _ in range(n):
        m = m & deslocar(m, 1, 0) & deslocar(m, -1, 0) & deslocar(m, 0, 1) & deslocar(m, 0, -1)
    return m


def dilatar(m, n=1):
    for _ in range(n):
        m = m | deslocar(m, 1, 0) | deslocar(m, -1, 0) | deslocar(m, 0, 1) | deslocar(m, 0, -1)
    return m


def borda(m):
    """Pixels da máscara que encostam no lado de fora (4 vizinhos)."""
    return m & ~erodir(m)


# -------------------------------------------------------------- formas -----

def _dist_borda(m, limite=12):
    d = np.zeros(m.shape, dtype=float)
    atual = m.copy()
    for i in range(limite):
        d += atual
        atual = erodir(atual)
        if not atual.any():
            break
    return d


def _suavizar(a, n=1):
    for _ in range(n):
        p = np.pad(a, 1, mode="edge")
        a = (p[1:-1, 1:-1] * 4 + p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) / 8.0
    return a


def normais_de_altura(alt, forca=1.0):
    gy, gx = np.gradient(alt)
    n = np.dstack([-gx * forca, -gy * forca, np.ones_like(alt)])
    return n / np.linalg.norm(n, axis=2, keepdims=True)


def luz_forma(m, forma="auto", raio=6, forca=1.4, achatar=0.0):
    """Devolve a iluminação (-1..1) de cada pixel da máscara.

    forma:
      "auto"   almofada: a altura cresce com a distância até a borda (folhagem,
               pedras, tecido, qualquer blob)
      "esfera" bola perfeita dentro da caixa da máscara
      "cil_v"  cilindro em pé (poste, lata, tronco): curva só na horizontal
      "cil_h"  cilindro deitado (barra, rolo): curva só na vertical
      "plano"  superfície plana virada para cima (luz uniforme)
      "frente" face vertical virada para a câmera (um pouco mais escura)
    `achatar` (0..1) mistura com a superfície plana (menos contraste).
    """
    h, w = m.shape
    if not m.any():
        return np.zeros((h, w))
    if forma == "auto":
        d = _dist_borda(m, raio)
        alt = np.sqrt(np.clip(d / raio, 0, 1)) * raio
        alt = _suavizar(alt, 2)
        n = normais_de_altura(alt, forca * 0.6)
    elif forma == "esfera":
        ys, xs = np.nonzero(m)
        cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
        rx, ry = max(1, (xs.max() - xs.min()) / 2 + 0.5), max(1, (ys.max() - ys.min()) / 2 + 0.5)
        yy, xx = np.mgrid[0:h, 0:w]
        u, v = (xx - cx) / rx, (yy - cy) / ry
        z = np.sqrt(np.clip(1 - u * u - v * v, 0.02, 1))
        n = np.dstack([u, v, z])
        n = n / np.linalg.norm(n, axis=2, keepdims=True)
    elif forma in ("cil_v", "cil_h"):
        n = np.zeros((h, w, 3))
        n[..., 2] = 1
        if forma == "cil_v":
            for y in range(h):
                xs = np.nonzero(m[y])[0]
                if len(xs) == 0:
                    continue
                c, r = (xs.min() + xs.max()) / 2, max(0.5, (xs.max() - xs.min()) / 2 + 0.5)
                u = np.clip((np.arange(w) - c) / r, -1, 1)
                n[y, :, 0] = u * 0.95
                n[y, :, 1] = -0.15
                n[y, :, 2] = np.sqrt(np.clip(1 - u * u, 0.05, 1))
        else:
            for x in range(w):
                ys = np.nonzero(m[:, x])[0]
                if len(ys) == 0:
                    continue
                c, r = (ys.min() + ys.max()) / 2, max(0.5, (ys.max() - ys.min()) / 2 + 0.5)
                v = np.clip((np.arange(h) - c) / r, -1, 1)
                n[:, x, 1] = v * 0.95
                n[:, x, 0] = -0.1
                n[:, x, 2] = np.sqrt(np.clip(1 - v * v, 0.05, 1))
        n = n / np.linalg.norm(n, axis=2, keepdims=True)
    elif forma == "frente":
        n = np.zeros((h, w, 3))
        n[..., 1] = 0.55
        n[..., 2] = 0.85
    else:  # plano
        n = np.zeros((h, w, 3))
        n[..., 2] = 1
    luz = n @ LUZ
    if achatar:
        luz = luz * (1 - achatar) + LUZ[2] * achatar
    return luz


# ------------------------------------------------------------- pintura -----

BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 - 0.5


def indices(luz, m, n_tons, cortes=None, dither=0.0, ruido=0.0, semente=0, deslocar_luz=0.0):
    """Corta a luz em `n_tons` faixas (0 = mais escuro). `cortes` (lista
    crescente com n_tons-1 limites) permite faixas desiguais; o padrão dá mais
    espaço aos tons médios, como no estilo aprovado."""
    h, w = m.shape
    l = luz + deslocar_luz
    if ruido:
        rnd = np.random.default_rng(semente)
        l = l + rnd.uniform(-ruido, ruido, size=l.shape)
    if dither:
        yy, xx = np.mgrid[0:h, 0:w]
        l = l + BAYER4[yy % 4, xx % 4] * dither
    if cortes is None:
        # luz típica vai de ~0.1 (sombra) a 1 (topo iluminado)
        cortes = np.linspace(0.2, 0.92, n_tons + 1)[1:-1]
    idx = np.zeros((h, w), dtype=int)
    for c in cortes:
        idx += (l > c).astype(int)
    idx[~m] = -1
    return idx


def pintar_idx(arr, idx, cores):
    for i, c in enumerate(cores):
        arr[idx == i] = c


def peca(arr, m, rp, forma="auto", contorno=True, raio=6, forca=1.4, achatar=0.0,
         cortes=None, dither=0.0, ruido=0.0, semente=0, brilho=True, deslocar_luz=0.0,
         contorno_luz=True, sobre=None):
    """Pinta uma peça: sombreamento pela forma + contorno seletivo.

    rp = rampa [contorno, tons... do escuro ao claro]. O último tom só aparece
    como brilho pontual se `brilho` (e não como faixa grande).
    sobre: máscara do que já está pintado embaixo; a borda que encosta nela
    ganha contorno mais suave (tom de sombra em vez do contorno escuro), para
    as peças internas não ficarem com "fio preto".
    Devolve o índice de tom por pixel (útil para retoques)."""
    h, w = m.shape
    luz = luz_forma(m, forma, raio, forca, achatar)
    tons = rp[1:-1] if brilho and len(rp) > 3 else rp[1:]
    idx = indices(luz, m, len(tons), cortes, dither, ruido, semente, deslocar_luz)
    pintar_idx(arr, idx, tons)
    if brilho and len(rp) > 3:
        # brilho: só os pixels MAIS iluminados (no máximo ~3% da peça)
        vals = luz[m]
        if vals.size > 4:
            lim = max(np.quantile(vals, 0.97), 0.93)
            bm = m & (luz >= lim) & erodir(m)
            arr[bm] = rp[-1]
    if contorno:
        contorno_seletivo(arr, m, rp, contorno_luz, sobre)
    return idx


def contorno_seletivo(arr, m, rp, lado_luz=True, sobre=None):
    """Contorno dentro da máscara: tom escuro do material embaixo/direita;
    no alto/esquerda (lado da luz) usa o 2º tom (contorno "quebrado")."""
    b = borda(m)
    fora_baixo = ~deslocar(m, 0, -1) | ~deslocar(m, -1, 0)   # vizinho de baixo ou da direita vazio
    fora_cima = ~deslocar(m, 0, 1) | ~deslocar(m, 1, 0)      # vizinho de cima ou da esquerda vazio
    escuro = b & fora_baixo
    claro = b & fora_cima & ~fora_baixo
    arr[escuro] = rp[0]
    arr[claro] = rp[1] if lado_luz else rp[0]
    if sobre is not None:
        # onde a peça encosta numa peça de baixo, o contorno vira o tom de sombra
        interno = b & dilatar(sobre & ~m)
        arr[interno & claro] = rp[2] if len(rp) > 3 else rp[1]


def contorno_fora(arr, m, cor, diagonais=False):
    """Contorno de 1 px por FORA da máscara (para silhuetas pequenas, 16 px)."""
    d = dilatar(m)
    if diagonais:
        d = d | deslocar(m, 1, 1) | deslocar(m, -1, -1) | deslocar(m, 1, -1) | deslocar(m, -1, 1)
    arr[d & ~m & (arr[..., 3] == 0)] = cor


def escurecer(c, f=0.4):
    """Tom escuro da MESMA cor (puxado para o roxo, sombra quente), não preto."""
    r, g, b = int(c[0]), int(c[1]), int(c[2])
    return (int(r * f + 24 * (1 - f) * 0.5), int(g * f + 12 * (1 - f) * 0.5), int(b * f + 40 * (1 - f) * 0.5), 255)


def contorno_externo(arr, f=0.38, diagonais=False):
    """Contorno de 1 px por FORA do desenho, colorido: cada pixel do contorno
    pega o tom escuro do vizinho que ele contorna (contorno seletivo de verdade:
    a borda da parte vermelha fica vinho, a da parte azul fica azul-marinho).
    Nos ícones de 16 px isso dá leitura sem o "fio preto" duro."""
    a = arr[..., 3] > 0
    anel = dilatar(a) & ~a
    if diagonais:
        anel |= (deslocar(a, 1, 1) | deslocar(a, -1, -1) | deslocar(a, 1, -1) | deslocar(a, -1, 1)) & ~a
    h, w = a.shape
    novos = {}
    for y, x in zip(*np.nonzero(anel)):
        viz = []
        for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            xx, yy = x + dx, y + dy
            if 0 <= xx < w and 0 <= yy < h and a[yy, xx]:
                viz.append(arr[yy, xx])
        if viz:
            # usa o vizinho mais escuro: a borda acompanha a sombra
            c = min(viz, key=lambda v: int(v[0]) + int(v[1]) + int(v[2]))
            novos[(y, x)] = escurecer(c, f)
    for (y, x), c in novos.items():
        arr[y, x] = c


def sombra_chao(arr, x0, y0, x1, y1, alfa=80, cor=SOMBRA_CHAO):
    """Elipse de sombra no chão (sob o objeto); desenhar ANTES do objeto."""
    h, w = arr.shape[:2]
    m = m_elipse(w, h, x0, y0, x1, y1)
    camada = tela(w, h)
    camada[m] = (*cor, alfa)
    nucleo = m_elipse(w, h, x0 + (x1 - x0) * 0.18, y0 + (y1 - y0) * 0.2, x1 - (x1 - x0) * 0.18, y1 - (y1 - y0) * 0.15)
    camada[nucleo] = (*cor, min(255, int(alfa * 1.35)))
    compor(arr, camada)


def pontos(arr, m, cor, densidade, semente, so_vazios=False):
    rnd = random.Random(semente)
    ys, xs = np.nonzero(m)
    for i in range(len(xs)):
        if rnd.random() < densidade:
            arr[ys[i], xs[i]] = cor


def px(arr, x, y, cor):
    h, w = arr.shape[:2]
    if 0 <= x < w and 0 <= y < h:
        arr[y, x] = cor


def linha(arr, x0, y0, x1, y1, cor):
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(n + 1):
        px(arr, round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), cor)


# --------------------------------------------- ruído que repete (tiles) ----

def ruido_periodico(w, h, semente, ondas=6, kmax=3):
    """Ruído suave que REPETE perfeitamente em w×h (soma de senos com
    frequências inteiras). Serve para textura de tile sem costura."""
    rnd = random.Random(semente)
    yy, xx = np.mgrid[0:h, 0:w]
    acc = np.zeros((h, w))
    for _ in range(ondas):
        kx, ky = rnd.randint(-kmax, kmax), rnd.randint(-kmax, kmax)
        if kx == 0 and ky == 0:
            kx = 1
        f = rnd.uniform(0, 2 * math.pi)
        a = 1.0 / math.hypot(kx, ky)
        acc += a * np.cos(2 * math.pi * (kx * xx / w + ky * yy / h) + f)
    acc -= acc.min()
    return acc / max(acc.max(), 1e-6)


def folha(quadros):
    """Tira horizontal de quadros (arrays ou imagens) do mesmo tamanho."""
    ims = [q if isinstance(q, Image.Image) else para_img(q) for q in quadros]
    w, h = ims[0].size
    out = Image.new("RGBA", (w * len(ims), h), (0, 0, 0, 0))
    for i, im in enumerate(ims):
        out.paste(im, (i * w, 0))
    return out
