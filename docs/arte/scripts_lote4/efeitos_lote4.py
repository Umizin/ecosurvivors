"""Efeitos animados das 4 evoluções novas (Lote 4).

Desenho por fórmula (pixel a pixel, sem antisserrilhado), em branco e
cinza-claro: o jogo tinge com `modulate`, como os efeitos que já existem.
Cada arquivo é uma tira horizontal de 4 quadros.
Rodar: python docs/arte/scripts_lote4/efeitos_lote4.py
"""
import math
import random
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parents[3]
SAIDA = RAIZ / "assets" / "armas" / "evolucoes"

BRANCO = (255, 255, 255)
CLARO = (232, 240, 246)
MEDIO = (196, 210, 222)


def px(img, x, y, cor, a=255):
    x, y = int(round(x)), int(round(y))
    if 0 <= x < img.width and 0 <= y < img.height:
        atual = img.getpixel((x, y))
        if atual[3] <= a:  # o mais opaco ganha (não mistura cores)
            img.putpixel((x, y), (*cor, a))


def anel(img, cx, cy, r, esp, cor, a, falhas=0, semente=0):
    """Anel de raio r e espessura esp; 'falhas' abre buracos (anel se partindo)."""
    rnd = random.Random(semente)
    cortes = [rnd.uniform(0, 2 * math.pi) for _ in range(falhas)]
    for y in range(img.height):
        for x in range(img.width):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if r - esp / 2 <= d <= r + esp / 2:
                ang = math.atan2(y + 0.5 - cy, x + 0.5 - cx) % (2 * math.pi)
                if any(abs((ang - c + math.pi) % (2 * math.pi) - math.pi) < 0.28 for c in cortes):
                    continue
                px(img, x, y, cor, a)


def disco(img, cx, cy, r, cor, a):
    for y in range(img.height):
        for x in range(img.width):
            if math.hypot(x + 0.5 - cx, y + 0.5 - cy) <= r:
                px(img, x, y, cor, a)


def gota(img, x, y, tam, a):
    """Gotinha/bolinha de espuma: núcleo branco e borda clara."""
    if tam <= 1:
        px(img, x, y, BRANCO, a)
        return
    disco(img, x, y, tam / 2 + 0.3, MEDIO, a)
    disco(img, x - 0.4, y - 0.4, tam / 2 - 0.5, BRANCO, a)


def tira(quadros):
    w, h = quadros[0].size
    out = Image.new("RGBA", (w * len(quadros), h), (0, 0, 0, 0))
    for i, q in enumerate(quadros):
        out.paste(q, (i * w, 0))
    return out


def jet_ski():
    """48x48: respingo de ricochete (a boia bate no monstrinho e espirra água)."""
    quadros = []
    rnd = random.Random(7)
    gotas = [(rnd.uniform(0, 2 * math.pi), rnd.uniform(0.7, 1.0), rnd.choice([1, 2, 3])) for _ in range(12)]
    for t in range(4):
        q = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
        r = [6, 11, 16, 20][t]
        a = [255, 235, 190, 120][t]
        if t == 0:
            disco(q, 24, 24, 7, CLARO, 230)
            disco(q, 23.5, 23.5, 4, BRANCO, 255)
        anel(q, 24, 24, r, [3, 3, 2, 2][t], CLARO, a, falhas=t * 2, semente=t)
        anel(q, 24, 24, r - 3, 1, BRANCO, a, falhas=t * 2 + 1, semente=t + 9)
        for ang, f, tam in gotas:
            dist = (r + 2 + t * 2) * f
            gota(q, 24 + math.cos(ang) * dist, 24 + math.sin(ang) * dist, max(1, tam - t // 2), a)
        quadros.append(q)
    return tira(quadros)


def bola_gigante():
    """64x64: impacto da bola quicando (clarão, onda de choque e poeira que se desfaz)."""
    quadros = []
    rnd = random.Random(3)
    nuvens = [(i * 2 * math.pi / 10 + rnd.uniform(-0.2, 0.2), rnd.uniform(0.85, 1.1)) for i in range(10)]
    for t in range(4):
        q = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        r = [10, 18, 25, 29][t]
        a = [255, 240, 190, 110][t]
        if t == 0:
            disco(q, 32, 32, 12, CLARO, 220)
            disco(q, 32, 32, 8, BRANCO, 255)
            # estrela de impacto de 4 pontas
            for k in range(-15, 16):
                esp = max(0, 2 - abs(k) // 6)
                for e in range(-esp, esp + 1):
                    px(q, 32 + k, 32 + e, BRANCO, 255)
                    px(q, 32 + e, 32 + k, BRANCO, 255)
        else:
            anel(q, 32, 32, r, 4 - t, CLARO, a, falhas=(t - 1) * 3, semente=t)
            anel(q, 32, 32, r - 4, 1, BRANCO, a, falhas=t * 2, semente=t + 5)
            for ang, f in nuvens:
                d = (r - 1) * f
                tam = [0, 5, 4, 3][t]
                cx, cy = 32 + math.cos(ang) * d, 32 + math.sin(ang) * d
                disco(q, cx, cy, tam / 2 + 0.5, MEDIO, a)
                disco(q, cx - 0.6, cy - 0.6, tam / 2 - 0.4, BRANCO, a)
        quadros.append(q)
    return tira(quadros)


def ressaca():
    """128x64: duas frentes de onda vistas de cima, vindo das bordas e se fechando no centro
    (a ressaca puxa os monstrinhos para o meio e golpeia)."""
    quadros = []
    rnd = random.Random(11)
    espuma = [(rnd.uniform(-1, 1), rnd.uniform(0, 1)) for _ in range(14)]
    bandas = [(2, BRANCO, 255), (3, CLARO, 220), (4, MEDIO, 150), (5, MEDIO, 80)]
    for t in range(4):
        q = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
        frente = [12, 26, 40, 52][t]  # distância da crista até a borda
        for lado in (-1, 1):
            for y in range(64):
                v = (y - 31.5) / 31.5
                # crista curva: o meio da onda avança mais (côncava para o centro)
                xc = frente - 10 * v * v
                recuo = 0
                for banda, (larg, cor, a) in enumerate(bandas):
                    for k in range(larg):
                        x = xc - recuo - k
                        # ondulação da água atrás da crista
                        if banda >= 2 and int(y + x * 0.7 + t * 3) % 6 == 0:
                            continue
                        px(q, x if lado == -1 else 127 - x, y, cor, a)
                    recuo += larg
            for fx, fy in espuma:
                y = 4 + fy * 56
                v = (y - 31.5) / 31.5
                x = frente - 10 * v * v + 2 + abs(fx) * 3
                gota(q, x if lado == -1 else 127 - x, y, 2 if fx > 0 else 1, 230)
        if t == 3:
            # as duas frentes se encontram: redemoinho no centro
            for i in range(40):
                ang = i * 0.45
                r = 2 + i * 0.35
                px(q, 64 + math.cos(ang) * r, 32 + math.sin(ang) * r * 0.8, BRANCO, 255)
                px(q, 64 - math.cos(ang) * r, 32 - math.sin(ang) * r * 0.8, CLARO, 220)
        quadros.append(q)
    return tira(quadros)


NOTA = [
    "...##.",
    "...#.#",
    "...#..",
    "...#..",
    ".###..",
    "####..",
    ".##...",
]


def nota(img, x, y, a):
    for j, linha in enumerate(NOTA):
        for i, c in enumerate(linha):
            if c == "#":
                px(img, x + i, y + j, BRANCO, a)


def trio_eletrico():
    """128x128: pulsos sonoros contínuos. Os anéis andam 13 px por quadro e o espaçamento é 26 px
    (ciclo de 52 px), então o 4º quadro emenda no 1º (laço sem salto)."""
    quadros = []
    for t in range(4):
        q = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        for k in range(2):
            r = 10 + ((t * 13 + k * 26) % 52)
            a = int(255 - (r - 10) / 52 * 170)
            anel(q, 64, 64, r, 3, CLARO, a)
            anel(q, 64, 64, r - 0.5, 1, BRANCO, min(255, a + 20))
            anel(q, 64, 64, r - 5, 1, MEDIO, a // 2, falhas=6, semente=k + t)
        for i in range(4):
            ang = i * math.pi / 2 + t * 0.35 + 0.4
            rr = 34 + t * 6
            nota(q, 64 + math.cos(ang) * rr - 3, 64 + math.sin(ang) * rr - 4, 255 - t * 40)
        disco(q, 64, 64, 6, CLARO, 200)
        disco(q, 64, 64, 3, BRANCO, 255)
        quadros.append(q)
    return tira(quadros)


if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    for nome, func in [("jet_ski", jet_ski), ("bola_gigante", bola_gigante),
                       ("ressaca", ressaca), ("trio_eletrico", trio_eletrico)]:
        func().save(SAIDA / f"{nome}_anim.png")
        print("ok", nome)
