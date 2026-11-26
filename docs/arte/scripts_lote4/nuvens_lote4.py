"""Nuvens soltas para o parallax da tela principal (Lote 4).

Mesmo desenho das nuvens pintadas no fundo_menu.png (gerado no PixelLab):
corpo malva, faixa de baixo alaranjada e uma linha dourada na borda inferior.
As cores foram amostradas do próprio fundo, para a nuvem solta não destoar.
Rodar: python docs/arte/scripts_lote4/nuvens_lote4.py
"""
import math
import random
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parents[3]
SAIDA = RAIZ / "assets" / "ui" / "menu"

MALVA = (109, 76, 91)
MALVA_CLARO = (141, 99, 109)
BAIXO = (155, 90, 72)
LARANJA = (196, 107, 70)
DOURADO = (239, 165, 75)


def nuvem(largura, altura, bolhas, semente):
    rnd = random.Random(semente)
    img = Image.new("RGBA", (largura, altura), (0, 0, 0, 0))
    # base levemente ondulada (como as faixas do fundo) e bolhas espalhadas
    # em intervalos regulares, que sempre se encostam (nuvem inteira, sem buracos)
    fundo = [altura - 3 - round(1.5 + 1.5 * math.sin(x / 9 + semente)) for x in range(largura)]
    passo = largura / bolhas
    formas = []
    for i in range(bolhas):
        cx = passo * (i + 0.5) + rnd.uniform(-passo / 5, passo / 5)
        meio = 1 - abs(i - (bolhas - 1) / 2) / bolhas  # bolhas do meio mais altas
        rx = passo * rnd.uniform(0.75, 0.95)
        ry = (altura - 6) * (0.45 + 0.55 * meio) * rnd.uniform(0.85, 1.0)
        formas.append((cx, rx, ry))
    dentro = set()
    for x in range(largura):
        for y in range(altura):
            if y > fundo[x]:
                continue
            if any(((x + 0.5 - cx) / rx) ** 2 + ((y - fundo[x]) / ry) ** 2 <= 1 for cx, rx, ry in formas):
                dentro.add((x, y))
    for (x, y) in dentro:
        prof = fundo[x] - y
        if prof == 0:
            cor = DOURADO
        elif prof <= 2:
            cor = LARANJA
        elif prof <= 4:
            cor = BAIXO
        else:
            # beirada de cima de cada bolha um tom mais claro (luz do pôr do sol)
            cor = MALVA_CLARO if (x, y - 1) not in dentro or (x, y - 2) not in dentro else MALVA
        img.putpixel((x, y), (*cor, 255))
    return img.crop(img.getbbox())


if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    for n, (w, h, b, s) in enumerate([(120, 30, 6, 1), (84, 24, 5, 2), (56, 16, 4, 3)], start=1):
        nuvem(w, h, b, s).save(SAIDA / f"nuvem_{n}.png")
        print("ok nuvem", n)
