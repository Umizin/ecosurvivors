"""Logotipo "LIXO SURVIVORS" (Lote 4), 256x96, fundo transparente.

Letras de pixel art desenhadas à mão numa grade 5x7 e ampliadas em blocos.
"LIXO" usa as cores da coleta seletiva (azul papel, vermelho plástico, verde
vidro, amarelo metal: Resolução CONAMA 275/2001), que é o assunto do jogo.
Atrás do "O" espia o monstrinho garrafa PET (sprite PixelLab aprovado).
Rodar: python docs/arte/scripts_lote4/logo_lote4.py
"""
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parents[3]
SAIDA = RAIZ / "assets" / "ui" / "menu" / "logo.png"
GARRAFA = RAIZ / "assets" / "residuos" / "monstros_pixellab" / "garrafa_pet_south.png"

LETRAS = {
    "L": ["##...", "##...", "##...", "##...", "##...", "#####", "#####"],
    "I": ["####", ".##.", ".##.", ".##.", ".##.", ".##.", "####"],
    "X": ["##..##", "##..##", ".####.", "..##..", ".####.", "##..##", "##..##"],
    "O": [".####.", "##..##", "##..##", "##..##", "##..##", "##..##", ".####."],
    "S": [".####", "##...", "##...", ".###.", "...##", "...##", "####."],
    "U": ["##..##", "##..##", "##..##", "##..##", "##..##", "##..##", ".####."],
    "R": ["#####.", "##..##", "##..##", "#####.", "##.##.", "##..##", "##..##"],
    "V": ["##..##", "##..##", "##..##", "##..##", ".####.", ".####.", "..##.."],
}

# (claro, base, sombra, contorno) por letra
AZUL = ((120, 196, 255), (40, 128, 230), (24, 82, 170), (14, 34, 80))
VERMELHO = ((255, 140, 120), (226, 56, 48), (160, 30, 36), (70, 14, 20))
VERDE = ((140, 230, 120), (52, 170, 72), (28, 116, 52), (12, 52, 26))
AMARELO = ((255, 240, 140), (250, 200, 40), (204, 140, 20), (90, 56, 10))
CREME = ((255, 255, 255), (255, 240, 200), (250, 186, 96), (64, 24, 58))  # creme: contrasta com o céu laranja
SOMBRA = (46, 26, 52)


def desenhar_palavra(canvas, texto, x0, y0, esc, cores, espaco=1):
    x = x0
    for i, ch in enumerate(texto):
        grade = LETRAS[ch]
        claro, base, escura, contorno = cores[i % len(cores)]
        w = len(grade[0])
        bloco = Image.new("RGBA", (w * esc + 6, 7 * esc + 8), (0, 0, 0, 0))
        mascara = set()
        for gy, linha in enumerate(grade):
            for gx, c in enumerate(linha):
                if c == "#":
                    for yy in range(esc):
                        for xx in range(esc):
                            mascara.add((3 + gx * esc + xx, 3 + gy * esc + yy))
        altura = 7 * esc
        # sombra projetada (3 px para baixo) e contorno grosso de 2 px
        vizinhos = [(dx, dy) for dx in range(-2, 3) for dy in range(-2, 3) if abs(dx) + abs(dy) <= 3]
        for deslocamento, cor in ((3, SOMBRA), (0, contorno)):
            for (px, py) in mascara:
                for dx, dy in vizinhos:
                    alvo = (px + dx, py + dy + deslocamento)
                    if 0 <= alvo[0] < bloco.width and 0 <= alvo[1] < bloco.height:
                        bloco.putpixel(alvo, (*cor, 255))
        for (px, py) in mascara:
            rel = (py - 3) / altura
            cor = claro if rel < 0.2 else (base if rel < 0.72 else escura)
            # brilho: 1 px mais claro no canto de cima de cada traço
            if (px - 1, py) not in mascara and (px, py - 1) not in mascara:
                cor = (255, 255, 255)
            bloco.putpixel((px, py), (*cor, 255))
        canvas.alpha_composite(bloco, (x - 3, y0 - 3))
        x += (w + espaco) * esc
    return x


def largura(texto, esc, espaco=1):
    return sum((len(LETRAS[c][0]) + espaco) * esc for c in texto) - espaco * esc


def main():
    canvas = Image.new("RGBA", (256, 96), (0, 0, 0, 0))
    esc1, esc2 = 5, 4
    w1, w2 = largura("LIXO", esc1), largura("SURVIVORS", esc2, espaco=1)
    x1, y1 = (256 - w1) // 2, 20
    x2, y2 = (256 - w2) // 2, 20 + 7 * esc1 + 8

    # a garrafa PET espia por trás do "O": desenhada antes, as letras cobrem a metade de baixo
    garrafa = Image.open(GARRAFA).convert("RGBA")
    garrafa = garrafa.crop(garrafa.getbbox())
    ox = x1 + w1 - 6 * esc1 + (6 * esc1 - garrafa.width) // 2 + 14
    canvas.alpha_composite(garrafa, (ox, 0))

    desenhar_palavra(canvas, "LIXO", x1, y1, esc1, [AZUL, VERMELHO, VERDE, AMARELO])
    desenhar_palavra(canvas, "SURVIVORS", x2, y2, esc2, [CREME])
    SAIDA.parent.mkdir(parents=True, exist_ok=True)
    canvas.crop((0, 0, 256, 96)).save(SAIDA)
    print("ok", SAIDA, canvas.getbbox())


if __name__ == "__main__":
    main()
