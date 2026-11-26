"""Prancha de avaliação da 2ª versão: antes -> depois e um recorte do mapa de
Maricá montado com os monstrinhos e o gari aprovados (PixelLab) por cima,
para julgar se o estilo ficou coerente. Gera `docs/arte/prancha_melhorias.png`
(não vai para o jogo).

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(__file__))
import marica_v2 as mv  # noqa: E402

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MAR = os.path.join(RAIZ, "assets", "cenario", "marica")
FUNDO = (38, 34, 46, 255)
TEXTO = (246, 238, 220, 255)


def _img(rel):
    return Image.open(os.path.join(RAIZ, rel)).convert("RGBA")


def _quadro(rel, i, w):
    im = _img(rel)
    return im.crop((i * w, 0, (i + 1) * w, im.height))


def _fonte(tam):
    try:
        return ImageFont.truetype(os.path.join(RAIZ, "assets", "terceiros", "pixelify_sans", "PixelifySans-wght.ttf"), tam)
    except OSError:
        return ImageFont.load_default()


def recorte_mapa(W=20, quadro=0):
    """Recorte do mapa (em tiles de 32): montanhas, lagoa, areia com quadra,
    calçadão com MARICÁ, ciclovia e rua, com props e personagens."""
    T = 32
    atlas = _img("assets/cenario/marica/tileset_marica.png")
    nomes = [n for n, _ in mv.ATLAS]

    def tile(nome):
        i = nomes.index(nome)
        return atlas.crop(((i % 8) * T, (i // 8) * T, (i % 8 + 1) * T, (i // 8 + 1) * T))

    lagoa_var = _img("assets/cenario/marica/lagoa_var_anim.png")
    beira = _img("assets/cenario/marica/beira_lagoa_anim.png")
    linhas = ["M", "M", "M", "M", "L", "L", "L", "B", "W", "A", "A", "A", "A", "A", "G", "C", "C", "C", "K1", "K2", "K3", "R", "Y", "X"]
    H = len(linhas)
    img = Image.new("RGBA", (W * T, H * T), (0, 0, 0, 255))
    rnd = random.Random(3)
    mont = _img("assets/cenario/marica/montanhas_fundo.png")
    for x in range(0, W * T, mont.width):
        img.paste(mont, (x, 0))
    for j, k in enumerate(linhas):
        for i in range(W):
            t = None
            if k == "L":
                v = rnd.randrange(4)
                t = lagoa_var.crop((quadro * T, v * T, (quadro + 1) * T, (v + 1) * T))
            elif k == "B":
                t = beira.crop((quadro * T, 0, (quadro + 1) * T, T))
            elif k == "W":
                t = tile("areia_molhada")
            elif k == "A":
                t = tile(rnd.choice(["areia_1"] * 5 + ["areia_2", "areia_3", "areia_4"]))
            elif k == "G":
                t = tile("meio_fio_areia")
            elif k == "C":
                t = tile(rnd.choice(["calcadao_1"] * 5 + ["calcadao_2", "calcadao_3"]))
            elif k == "K1":
                t = tile("ciclovia_borda_cima")
            elif k == "K2":
                t = tile("ciclovia_bicicleta" if i == 6 else "ciclovia_faixa")
            elif k == "K3":
                t = tile("ciclovia_borda_baixo")
            elif k == "R":
                t = tile("meio_fio_rua")
            elif k == "Y":
                t = tile("asfalto_faixa")
            elif k == "X":
                t = tile("asfalto_remendo" if i == 9 else "asfalto")
            if t is not None:
                img.paste(t, (i * T, j * T))
    # quadra de vôlei na areia (fitas)
    q0x, q0y, qw, qh = 9, 9, 8, 4
    for i in range(qw):
        for j in range(qh):
            nome = None
            if j == 0:
                nome = "quadra_canto_se" if i == 0 else "quadra_canto_sd" if i == qw - 1 else "quadra_h"
            elif j == qh - 1:
                nome = "quadra_canto_ie" if i == 0 else "quadra_canto_id" if i == qw - 1 else "quadra_h"
            elif i in (0, qw - 1):
                nome = "quadra_v"
            if nome:
                img.paste(tile(nome), ((q0x + i) * T, (q0y + j) * T))

    def prop(nome, x, y, quadro_w=None, q=0):
        im = _img("assets/cenario/marica/" + nome)
        if quadro_w:
            im = im.crop((q * quadro_w, 0, (q + 1) * quadro_w, im.height))
        img.alpha_composite(im, (x, y))

    prop("barco_pesca.png", 300, 170)
    prop("letreiro_marica.png", 230, 15 * T + 8)
    prop("rede_volei.png", (q0x + 2) * T, (q0y + 2) * T - 50)
    prop("amendoeira.png", 20, 14 * T - 60)
    prop("quiosque_marica.png", 120, 14 * T - 40)
    for k, x in enumerate((70, 470, 600)):
        prop("poste_bandeira_anim.png", x, 18 * T - 92, 32, (quadro + k) % 4)
    prop("banco.png", 520, 17 * T - 6)
    prop("lixeira_orla.png", 450, 17 * T - 2)
    prop("bicicletario.png", 380, 17 * T + 2)
    # personagens aprovados (PixelLab) por cima
    pl = "assets/residuos/monstros_pixellab/"
    for nome, x, y in (("garrafa_pet", 260, 345), ("lata_refri", 330, 395), ("casca_banana", 200, 420),
                       ("caixa_papelao", 470, 370), ("coco_verde", 560, 300)):
        im = _img(pl + nome + "_south.png")
        img.alpha_composite(im, (x, y))
    img.alpha_composite(_img("assets/personagens/pixellab/gari_south.png"), (380, 330))
    return img


def _par(rel, esc, fundo_item):
    """Antes (docs/arte/antigos) e depois (assets) lado a lado."""
    velho = Image.open(os.path.join(RAIZ, "docs", "arte", "antigos", rel)).convert("RGBA")
    novo = _img(rel)
    out = []
    for im in (velho, novo):
        b = Image.new("RGBA", im.size, fundo_item)
        b.alpha_composite(im)
        out.append(b.resize((im.width * esc, im.height * esc), Image.NEAREST))
    return out


def _secao(titulo, rels, esc, fundo_item, largura):
    """Bloco: título + linha ANTES + linha DEPOIS (quebra em várias faixas se
    não couber na largura)."""
    pares = [_par(r, esc, fundo_item) for r in rels]
    faixas, atual, w = [], [], 70
    for p in pares:
        pw = p[0].width + 6
        if atual and w + pw > largura - 10:
            faixas.append(atual)
            atual, w = [], 70
        atual.append(p)
        w += pw
    faixas.append(atual)
    altura = 30 + sum(max(p[0].height for p in f) * 2 + 18 for f in faixas)
    img = Image.new("RGBA", (largura, altura), FUNDO)
    d = ImageDraw.Draw(img)
    d.text((10, 6), titulo, fill=TEXTO, font=_fonte(18))
    y = 32
    for f in faixas:
        h = max(p[0].height for p in f)
        d.text((10, y + h // 2 - 8), "antes", fill=(170, 160, 180, 255), font=_fonte(13))
        d.text((10, y + h + 6 + h // 2 - 8), "depois", fill=(255, 214, 120, 255), font=_fonte(13))
        x = 70
        for v, n in f:
            img.alpha_composite(v, (x, y))
            img.alpha_composite(n, (x, y + h + 6))
            x += v.width + 6
        y += h * 2 + 18
    return img


def main():
    L = 1400
    blocos = []
    cab = Image.new("RGBA", (L, 60), FUNDO)
    d = ImageDraw.Draw(cab)
    d.text((10, 8), "Lixo Survivors · pixel art 2ª versão (2026-11-24): antes -> depois", fill=TEXTO, font=_fonte(26))
    d.text((10, 40), "Gerado por tools/pixelart/prancha_melhorias.py (agent arte-audio-creditos, Claude). Monstrinhos e gari no mapa = PixelLab (aprovados).",
           fill=(180, 170, 190, 255), font=_fonte(13))
    blocos.append(cab)
    # mapa montado: 1× inteiro + recorte 3× com os personagens
    mapa = recorte_mapa()
    m = Image.new("RGBA", (L, mapa.height + 40), FUNDO)
    ImageDraw.Draw(m).text((10, 6), "Recorte do mapa de Maricá (1×) e zoom 2× com monstrinhos e gari aprovados", fill=TEXTO, font=_fonte(18))
    m.alpha_composite(mapa, (10, 34))
    zoom = mapa.crop((150, 270, 520, 610)).resize((740, 680), Image.NEAREST)
    m.alpha_composite(zoom, (L - 750, 34))
    blocos.append(m)
    sand = (232, 204, 158, 255)
    mar = "assets/cenario/marica/"
    blocos.append(_secao("Tileset da orla (2×)", [mar + "tileset_marica.png"], 2, sand, L))
    blocos.append(_secao("Props da orla (2×)", [mar + n for n in ("amendoeira.png", "quiosque_marica.png", "poste_bandeira_anim.png", "rede_volei.png")], 2, sand, L))
    blocos.append(_secao("Props da orla (3×)", [mar + n for n in ("banco.png", "lixeira_orla.png", "bicicletario.png", "barco_pesca.png", "letreiro_marica.png")], 3, sand, L))
    blocos.append(_secao("Montanhas ao fundo (1×)", [mar + "montanhas_fundo.png"], 1, sand, L))
    itens = ["assets/itens/%s.png" % n for n in ("chinelo", "protetor_solar", "garrafinha", "bone", "oculos_sol", "luva", "sacola_retornavel", "apito")]
    blocos.append(_secao("Itens do ecoponto (5×)", itens, 5, (70, 64, 84, 255), L))
    ic = sorted(f for f in os.listdir(os.path.join(RAIZ, "assets", "ui", "icones")) if f.endswith(".png"))
    blocos.append(_secao("Ícones das cartas e da loja (4×)", ["assets/ui/icones/" + f for f in ic], 4, (70, 64, 84, 255), L))
    blocos.append(_secao("Moeda, tampinha e gema de XP (4×)", ["assets/ui/moeda_anim.png", "assets/mapa/tampinha_anim.png", "assets/efeitos/gema_xp_anim.png"], 4, (70, 64, 84, 255), L))
    cartas = ["assets/ui/carta_%s.png" % r for r in ("comum", "incomum", "rara", "epica", "lendaria", "evolucao", "verso")]
    blocos.append(_secao("Cartas (3×)", cartas, 3, (70, 64, 84, 255), L))
    ui = ["assets/ui/painel.png", "assets/ui/botao_normal.png", "assets/ui/botao_hover.png", "assets/ui/botao_pressionado.png",
          "assets/ui/loja_fundo.png", "assets/ui/barra_xp_fundo.png", "assets/ui/barra_xp_cheia.png",
          "assets/chefes/barra_chefe_fundo.png", "assets/chefes/barra_chefe_cheia.png"]
    blocos.append(_secao("Painéis, botões e barras (4×, margens 9-slice iguais)", ui, 4, (70, 64, 84, 255), L))
    blocos.append(_secao("Bueiro e ecoponto (2×)", ["assets/mapa/bueiro_entupido_anim.png", "assets/mapa/bueiro_consertado.png",
                                                     "assets/mapa/ecoponto_abrindo_anim.png"], 2, sand, L))
    blocos.append(_secao("Efeitos (3×; os brancos são tingidos no jogo)", ["assets/efeitos/puf_anim.png", "assets/efeitos/estrela_anim.png",
                                                                            "assets/efeitos/faisca_dourada_anim.png", "assets/efeitos/confete_anim.png",
                                                                            "assets/efeitos/poeira_passo_anim.png", "assets/efeitos/brilho_dourado_anim.png"], 3, sand, L))
    H = sum(b.height for b in blocos)
    out = Image.new("RGBA", (L, H), FUNDO)
    y = 0
    for b in blocos:
        out.alpha_composite(b, (0, y))
        y += b.height
    out.save(os.path.join(RAIZ, "docs", "arte", "prancha_melhorias.png"))
    print("prancha:", out.size)


if __name__ == "__main__":
    main()
