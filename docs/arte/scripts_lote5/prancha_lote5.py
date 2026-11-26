# -*- coding: utf-8 -*-
"""Prancha do Lote 5: um recorte da orla de Maricá MONTADO com os tiles Wang e os
objetos novos (mesmo método que o programador vai usar), e depois os itens soltos.

Também serve de exemplo de encaixe: cada célula olha os 4 cantos (NW, NE, SW, SE),
calcula índice = 8*NW + 4*NE + 2*SW + 1*SE (1 = terreno "upper" do par) e pega o
tile na posição LAYOUT[índice] da folha do par.

Rodar da raiz: python -I docs/arte/scripts_lote5/prancha_lote5.py
"""
import os
import random

from PIL import Image, ImageDraw

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
A = os.path.join(RAIZ, "assets")
CEN = os.path.join(A, "cenario", "marica_pixellab")
TIL = os.path.join(CEN, "tiles")
SAIDA = os.path.join(RAIZ, "docs", "arte", "piloto_pixellab", "lote5.png")

# índice Wang -> (coluna, linha) na folha 4x4 (igual nas 7 folhas; conferido no .json)
GRADE = [[13, 10, 4, 12], [6, 8, 0, 1], [11, 3, 2, 5], [15, 14, 9, 7]]
LAYOUT = {GRADE[l][c]: (c, l) for l in range(4) for c in range(4)}

# par (lower, upper) -> folha
PARES = {
    ("lagoa", "molhada"): "lagoa_areia_molhada.png",
    ("molhada", "seca"): "areia_molhada_areia_seca.png",
    ("seca", "calcadao"): "areia_calcadao.png",
    ("calcadao", "ciclovia"): "calcadao_ciclovia_cor.png",
    ("ciclovia", "grama"): "ciclovia_grama_cor.png",
    ("asfalto", "grama"): "asfalto_grama_cor.png",
    ("asfalto", "calcadao"): "asfalto_calcadao.png",
}


def abrir(*c):
    return Image.open(os.path.join(*c)).convert("RGBA")


FOLHAS = {k: abrir(TIL, v) for k, v in PARES.items()}


def tile(lower, upper, idx):
    c, l = LAYOUT[idx]
    return FOLHAS[(lower, upper)].crop((c * 32, l * 32, c * 32 + 32, l * 32 + 32))


def tile_cheio(terreno):
    for (lo, up) in PARES:
        if lo == terreno:
            return tile(lo, up, 0)
        if up == terreno:
            return tile(lo, up, 15)


def montar_chao(cols, linhas, terreno_vertice):
    img = Image.new("RGBA", (cols * 32, linhas * 32))
    for ly in range(linhas):
        for cx in range(cols):
            nw, ne = terreno_vertice(cx, ly), terreno_vertice(cx + 1, ly)
            sw, se = terreno_vertice(cx, ly + 1), terreno_vertice(cx + 1, ly + 1)
            tipos = {nw, ne, sw, se}
            if len(tipos) == 1:
                t = tile_cheio(nw)
            else:
                par = next(k for k in PARES if set(k) == tipos)
                up = par[1]
                idx = 8 * (nw == up) + 4 * (ne == up) + 2 * (sw == up) + (se == up)
                t = tile(par[0], par[1], idx)
            img.paste(t, (cx * 32, ly * 32))
    return img


def main():
    COLS, LIN = 20, 24
    rnd = random.Random(7)
    b1 = [rnd.choice((3, 4)) for _ in range(COLS + 1)]  # lagoa | areia molhada
    b2 = [rnd.choice((6, 7)) for _ in range(COLS + 1)]  # areia molhada | areia seca

    def ter(vx, vy):
        if vy < b1[vx]:
            return "lagoa"
        if vy < b2[vx]:
            return "molhada"
        if vy < 13:
            return "seca"
        if vy < 16:
            return "calcadao"
        if vy < 18:
            return "ciclovia"
        if vy < 22:
            return "grama"
        return "asfalto"

    mapa = montar_chao(COLS, LIN, ter)

    # overlays de chão (antes dos objetos de pé)
    faixa = abrir(TIL, "ciclovia_faixa_h.png")
    for cx in range(COLS):
        mapa.alpha_composite(faixa, (cx * 32, 16 * 32 + 16 - 16))
    mapa.alpha_composite(abrir(CEN, "quadra_volei_linhas.png"), (64, 236))
    mapa.alpha_composite(abrir(CEN, "marica_piso.png"), (200, 13 * 32 + 22))
    tufo = abrir(CEN, "decalques", "tufo_grama.png")
    for x, y in [(40, 600), (250, 650), (560, 610), (420, 660)]:
        mapa.alpha_composite(tufo, (x, y))

    # objetos de pé: (arquivo, pé_x, pé_y no mapa, âncora_x, âncora_y no sprite)
    objs = [
        ("barco_pesca.png", 150, 70, 47, 43),
        ("pedras_lagoa.png", 470, 125, 23, 30),
        ("pedras_lagoa.png", 90, 128, 23, 30),
        ("rede_volei.png", 108, 306, 64, 51),
        ("coqueiro.png", 560, 330, 47, 119),
        ("coqueiro.png", 30, 395, 47, 119),
        ("quiosque.png", 440, 405, 48, 71),
        ("arbusto_2.png", 610, 400, 28, 34),
        ("poste.png", 50, 506, 22, 122),
        ("poste_aceso.png", 330, 506, 22, 122),
        ("poste.png", 610, 506, 22, 122),
        ("banco.png", 130, 504, 32, 38),
        ("banco.png", 520, 504, 32, 38),
        ("lixeira_orla.png", 175, 505, 16, 43),
        ("amendoeira.png", 70, 640, 61, 121),
        ("arbusto_1.png", 600, 660, 24, 33),
        ("letreiro_marica_3d.png", 330, 690, 259, 140),
        ("bicicletario.png", 595, 705, 32, 31),
    ]
    pecas = [(abrir(CEN, f), x - ax, y - ay, y) for f, x, y, ax, ay in objs]
    # mapa/pixellab: ecoponto e bueiro no chão
    pecas.append((abrir(A, "mapa", "pixellab", "ecoponto_fechado.png"), 250 - 24, 380 - 44, 380))
    pecas.append((abrir(A, "mapa", "pixellab", "ecoponto_aberto.png"), 300 - 24, 380 - 44, 380))
    bueiro = abrir(A, "mapa", "pixellab", "bueiro_entupido_frames.png").crop((0, 0, 48, 48))
    pecas.append((bueiro, 470 - 24, 740 - 39, 700))
    pecas.append((abrir(A, "mapa", "pixellab", "bueiro_consertado.png"), 540 - 24, 740 - 39, 700))
    # ciclista na ciclovia (quadro 0 de cada tira)
    c1 = abrir(A, "npc", "pixellab", "ciclista_bike_leste_frames.png")
    c1 = c1.crop((0, 0, c1.width // 4, c1.height))
    pecas.append((c1, 250 - c1.width // 2, 560 - c1.height + 1, 560))
    c2 = abrir(A, "npc", "pixellab", "ciclista_bike2_leste_frames.png")
    c2 = c2.crop((0, 0, c2.width // 4, c2.height))
    pecas.append((c2, 470 - c2.width // 2, 548 - c2.height + 1, 548))
    # escala: gari, 2 monstrinhos e a garça
    gari = abrir(A, "personagens", "pixellab", "gari_south.png")
    pecas.append((gari, 380 - 24, 470 - 47, 470))
    pecas.append((abrir(A, "residuos", "monstros_pixellab", "sabugo_milho_south.png"), 420 - 20, 300 - 38, 300))
    pecas.append((abrir(A, "residuos", "monstros_pixellab", "garrafa_pet_south.png"), 470 - 20, 290 - 38, 290))
    pecas.append((abrir(A, "pets", "pixellab", "garca_south.png"), 345 - 24, 470 - 44, 470))
    tamp = abrir(A, "mapa", "pixellab", "tampinha_frames.png").crop((0, 0, 16, 16))
    gema = abrir(A, "mapa", "pixellab", "gema_xp_frames.png").crop((0, 0, 16, 16))
    for x, y, im in [(500, 300, tamp), (520, 318, gema), (380, 330, gema), (230, 465, tamp)]:
        pecas.append((im, x, y, y + 14))
    for im, x, y, _ in sorted(pecas, key=lambda t: t[3]):
        mapa.alpha_composite(im, (x, y))

    # ----- itens soltos (2x), abaixo do mapa
    ESC = 2
    soltos = [
        ("ecoponto_abrindo_frames", abrir(A, "mapa", "pixellab", "ecoponto_abrindo_frames.png")),
        ("bueiro_entupido_frames", abrir(A, "mapa", "pixellab", "bueiro_entupido_frames.png")),
        ("ciclista_bike_leste", abrir(A, "npc", "pixellab", "ciclista_bike_leste_frames.png")),
        ("ciclista_bike2_leste", abrir(A, "npc", "pixellab", "ciclista_bike2_leste_frames.png")),
        ("sabugo andar sul/leste/norte", None),
        ("poste / aceso / letreiro IA (descartado)", None),
    ]
    linhas_img = []
    for nome, im in soltos:
        if im is None and nome.startswith("sabugo"):
            grades = [abrir(A, "residuos", "monstros_pixellab", "sabugo_milho_andar_%s_frames.png" % d) for d in ("sul", "leste", "norte")]
            rot = [abrir(A, "residuos", "monstros_pixellab", "sabugo_milho_%s.png" % d) for d in ("south", "east", "north")]
            ga = [abrir(A, "pets", "pixellab", "garca_%s.png" % d) for d in ("south", "east")]
            pec = rot + grades + ga
            w = sum(x.width for x in pec) + 8 * len(pec)
            im = Image.new("RGBA", (w, 80))
            x = 0
            for q in pec:
                im.alpha_composite(q, (x, 80 - q.height))
                x += q.width + 8
        elif im is None:
            pec = [abrir(CEN, "brutos", "poste_v2.png"), abrir(CEN, "poste.png"), abrir(CEN, "poste_aceso.png"),
                   abrir(CEN, "brutos", "letreiro_marica_3d_ia.png")]
            w = sum(x.width for x in pec) + 8 * len(pec)
            im = Image.new("RGBA", (w, 144))
            x = 0
            for q in pec:
                im.alpha_composite(q, (x, 144 - q.height))
                x += q.width + 8
        linhas_img.append(im)
    icones = [abrir(A, "mapa", "pixellab", "tampinha_frames.png"), abrir(A, "mapa", "pixellab", "gema_xp_frames.png"),
              abrir(A, "mapa", "pixellab", "moeda.png")]
    ic_novos = [abrir(A, "itens", n + ".png") for n in ("aspirador", "pimenta", "chinelo", "peneira")]
    ic_velhos = [abrir(RAIZ, "docs", "arte", "antigos", "assets", "itens", "v3", n + ".png") for n in ("aspirador", "pimenta", "chinelo", "peneira")]
    linha_ic = Image.new("RGBA", (64 * 3 + 16 * 10 + 200, 16))
    x = 0
    for q in icones:
        linha_ic.alpha_composite(q, (x, 0))
        x += q.width + 6
    x += 20
    for v, n in zip(ic_velhos, ic_novos):
        linha_ic.alpha_composite(v, (x, 0))
        linha_ic.alpha_composite(n, (x + 18, 0))
        x += 44
    linhas_img.append(linha_ic.resize((linha_ic.width * 2, 32), Image.NEAREST))

    W = max(mapa.width * ESC, max(i.width * ESC for i in linhas_img)) + 32
    H = mapa.height * ESC + sum(i.height * ESC + 24 for i in linhas_img) + 48
    folha = Image.new("RGBA", (W, H), (38, 42, 50, 255))
    folha.alpha_composite(mapa.resize((mapa.width * ESC, mapa.height * ESC), Image.NEAREST), (16, 16))
    y = 16 + mapa.height * ESC + 24
    d = ImageDraw.Draw(folha)
    for im in linhas_img:
        fundo = Image.new("RGBA", (im.width * ESC + 8, im.height * ESC + 8), (200, 190, 170, 255))
        folha.alpha_composite(fundo, (12, y - 4))
        folha.alpha_composite(im.resize((im.width * ESC, im.height * ESC), Image.NEAREST), (16, y))
        y += im.height * ESC + 24
    d.text((20, H - 20), "Lote 5 (2026-11-25): recorte montado com tiles Wang + objetos; abaixo, tiras e itens a 2x", fill=(230, 230, 230, 255))
    folha.save(SAIDA)
    print(SAIDA, folha.size)


if __name__ == "__main__":
    main()
