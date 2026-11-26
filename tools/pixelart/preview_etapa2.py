"""Prancha de prévia só da Etapa 2 (docs/arte/preview_etapa2.png).

Topo: recorte do mapa da orla da lagoa de Maricá montado com o tileset novo
(montanhas, lagoa com barco, areia com quadra e rede de vôlei, calçadão com
MARICÁ pintado, postes com bandeira, ciclovia vermelha, asfalto), com
monstrinhos, personagens, pet, bueiro, ecoponto e o Sacolão.
Depois: monstrinhos (4 quadros + dano), chefes, objetos do mapa,
personagens, armas, cartas, itens e pets.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import random
from PIL import Image, ImageDraw, ImageFont
from base import ampliar, hexcor
import marica
import monstros
import chefes
import mapa_objetos as mo
import personagens2
import armas2
import cartas
import itens_pets

FUNDO = hexcor("#2e2c3a")
CARTAO = hexcor("#3b3949")
TEXTO = hexcor("#f4efe6")
TEXTO2 = hexcor("#b9b3c9")
LARG = 1440


def _tingir(im, hexa):
    r, g, b = int(hexa[1:3], 16), int(hexa[3:5], 16), int(hexa[5:7], 16)
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            R, G, B, A = px[x, y]
            px[x, y] = (R * r // 255, G * g // 255, B * b // 255, A)
    return out


def _chao(w, h, nome="areia_1"):
    t = marica.tile(nome)
    b = Image.new("RGBA", (w, h))
    for x in range(0, w, 32):
        for y in range(0, h, 32):
            b.alpha_composite(t, (x, y))
    return b


def cena_marica():
    """22×20 tiles (704×640)."""
    cols, lins = 22, 20
    cena = Image.new("RGBA", (cols * 32, lins * 32))
    rnd = random.Random(11)
    tiles = {n: marica.tile(n) for n, _ in marica.ATLAS}
    lagoas = ["lagoa_0", "lagoa_1", "lagoa_2", "lagoa_3"]
    for ty in range(lins):
        for tx in range(cols):
            if ty < 6:
                n = rnd.choice(lagoas)
            elif ty == 6:
                n = "beira_lagoa"
            elif ty == 7:
                n = "areia_molhada"
            elif ty < 12:
                n = rnd.choice(["areia_1", "areia_2", "areia_1", "areia_3"])
            elif ty == 12:
                n = "meio_fio_areia"
            elif ty < 15:
                n = rnd.choice(["calcadao_1", "calcadao_1", "calcadao_2"])
            elif ty == 15:
                n = "ciclovia_borda_cima"
            elif ty == 16:
                n = "ciclovia_bicicleta" if tx == 8 else "ciclovia_faixa"
            elif ty == 17:
                n = "ciclovia_borda_baixo"
            elif ty == 18:
                n = "meio_fio_rua"
            else:
                n = "asfalto_faixa"
            cena.alpha_composite(tiles[n], (tx * 32, ty * 32))
    # quadra de vôlei: 8×3 tiles na areia (linhas 8..10)
    qx0, qy0, qx1, qy1 = 12, 8, 19, 11
    for tx in range(qx0, qx1 + 1):
        for ty in range(qy0, qy1 + 1):
            n = None
            if (tx, ty) == (qx0, qy0):
                n = "quadra_canto_se"
            elif (tx, ty) == (qx1, qy0):
                n = "quadra_canto_sd"
            elif (tx, ty) == (qx0, qy1):
                n = "quadra_canto_ie"
            elif (tx, ty) == (qx1, qy1):
                n = "quadra_canto_id"
            elif ty in (qy0, qy1):
                n = "quadra_h"
            elif tx in (qx0, qx1):
                n = "quadra_v"
            if n:
                cena.alpha_composite(tiles[n], (tx * 32, ty * 32))
    # montanhas por cima do alto da lagoa (parallax no jogo)
    mont = marica.montanhas_fundo()
    for x in range(0, cols * 32, mont.width):  # a faixa repete sem costura
        cena.alpha_composite(mont, (x, 0))
    cena.alpha_composite(marica.barco_pesca(), (420, 150))
    cena.alpha_composite(marica.lagoa_anim()[2].crop((0, 0, 32, 32)), (0, 160))
    # objetos (de cima para baixo)
    cena.alpha_composite(marica.rede_volei(), (15 * 32 - 64 + 16, 9 * 32 - 30))
    cena.alpha_composite(marica.amendoeira(), (10, 12 * 32 - 124 + 10))
    cena.alpha_composite(marica.quiosque_marica(), (150, 12 * 32 - 92 + 8))
    cena.alpha_composite(marica.letreiro(), (250, 13 * 32 + 6))
    postes = marica.poste_bandeira_anim()
    for i, x in enumerate((60, 470, 660)):
        cena.alpha_composite(postes[i % 4], (x, 15 * 32 - 96 + 6))
    cena.alpha_composite(marica.banco(), (560, 13 * 32 + 20))
    cena.alpha_composite(marica.lixeira_orla(), (520, 13 * 32 + 14))
    cena.alpha_composite(marica.bicicletario(), (110, 13 * 32 + 30))
    cena.alpha_composite(mo.bueiro_entupido_anim()[1], (440, 13 * 32 + 2))
    cena.alpha_composite(mo.ecoponto_fechado(), (300, 9 * 32))
    # monstrinhos, chefe, personagem, pet, tampinhas
    for k, (id_, x, y) in enumerate((("garrafa_pet", 250, 270), ("lata_refri", 330, 300), ("bituca", 200, 330),
                                     ("casca_banana", 400, 320), ("copo_isopor", 450, 250),
                                     ("pacote_salgadinho", 500, 300), ("jornal", 260, 340))):
        cena.alpha_composite(monstros.quadros(id_)[k % 4], (x, y))
    cena.alpha_composite(chefes.sacolao_anim()[1], (560, 215))
    cena.alpha_composite(mo.circulo_carga_anim()[0], (400, 13 * 32 - 40))
    cena.alpha_composite(personagens2.JOGADORA_VOLEI.quadros("direita")[1], (360, 290))
    cena.alpha_composite(monstros.poeira_passo_anim()[1], (350, 306))
    cena.alpha_composite(itens_pets.pet_anim("capivara")[1], (320, 270))
    for x, y in ((230, 300), (300, 330)):
        cena.alpha_composite(mo.tampinha_anim()[0], (x, y))
    cena.alpha_composite(monstros.puf_anim()[2], (470, 330))
    return cena


def _rot(d, x, y, t, f):
    d.text((x, y), t, font=f, fill=TEXTO2)


def prancha(caminho_fonte):
    f_tit = ImageFont.truetype(caminho_fonte, 40)
    f_sec = ImageFont.truetype(caminho_fonte, 26)
    f_peq = ImageFont.truetype(caminho_fonte, 14)
    H = 110 + 1300 + 1010 + 260 + 520 + 470 + 420 + 470 + 420 + 60
    img = Image.new("RGBA", (LARG, H), FUNDO)
    d = ImageDraw.Draw(img)
    d.text((40, 26), "Lixo Survivors · Etapa 2: orla da lagoa de Maricá", font=f_tit, fill=TEXTO)
    d.text((42, 74), "pixel art 32 px · lixo-monstrinho no combate, objeto real na triagem · "
           "vermelho da orla mais escuro que o da lixeira", font=f_peq, fill=TEXTO2)

    # ---- mapa ----
    y = 110
    d.text((40, y), "Mapa montado com tileset_marica + props (2x)", font=f_sec, fill=TEXTO)
    img.alpha_composite(ampliar(cena_marica(), 2), ((LARG - 1408) // 2, y + 40))
    y += 1300

    # ---- monstrinhos ----
    d.text((40, y), "Lixo-monstrinho: 4 quadros de andar + quadro de dano (2x, sobre areia)", font=f_sec, fill=TEXTO)
    areia = marica.tile("areia_1")
    for k, id_ in enumerate(monstros.ROSTO):
        col, lin = k % 3, k // 3
        x0, y0 = 40 + col * 460, y + 44 + lin * 106
        for j, q in enumerate(monstros.quadros(id_) + [monstros.quadro_dano(id_)]):
            b = areia.copy()
            b.alpha_composite(q)
            img.alpha_composite(ampliar(b, 2), (x0 + j * 68, y0))
        _rot(d, x0 + 342, y0 + 24, id_.replace("_", " "), f_peq)
    y += 1010

    # ---- efeitos ----
    d.text((40, y), "Efeitos: puf (5 quadros), poeira do passo (4), tampinha (4), círculo de carga (branco, tingido)",
           font=f_sec, fill=TEXTO)
    x = 40
    for q in monstros.puf_anim():
        img.alpha_composite(ampliar(q, 3), (x, y + 44)); x += 100
    for q in monstros.poeira_passo_anim():
        b = _chao(16, 16).crop((0, 0, 16, 16)); b.alpha_composite(q)
        img.alpha_composite(ampliar(b, 4), (x, y + 60)); x += 70
    for q in mo.tampinha_anim():
        img.alpha_composite(ampliar(q, 4), (x, y + 60)); x += 70
    for q in mo.circulo_carga_anim()[:2]:
        b = _chao(96, 96); b.alpha_composite(_tingir(q, "#7ad0ff"))
        img.alpha_composite(b, (x, y + 50)); x += 104
    y += 260

    # ---- chefes ----
    d.text((40, y), "Chefes: Sacolão, Sacolinha, Pneu Rolante, Ilha de Lixo; barra de vida e relógio", font=f_sec, fill=TEXTO)
    x = 40
    for q in chefes.sacolao_anim():
        b = _chao(96, 96); b.alpha_composite(q); img.alpha_composite(ampliar(b, 2), (x, y + 44)); x += 200
    for i, q in enumerate(chefes.sacolinha_anim()):
        b = _chao(32, 32); b.alpha_composite(q); img.alpha_composite(ampliar(b, 2), (x + (i % 2) * 70, y + 44 + (i // 2) * 70))
    x = 40
    for q in chefes.pneu_rolante_anim():
        b = _chao(96, 96); b.alpha_composite(q); img.alpha_composite(ampliar(b, 2), (x, y + 250)); x += 200
    lag = _chao(160, 160, "lagoa_0")
    for i, q in enumerate(chefes.ilha_de_lixo_anim()[:2]):
        b = lag.copy(); b.alpha_composite(q); img.alpha_composite(b, (960 + i * 170, y + 44))
    img.alpha_composite(ampliar(chefes.barra_chefe_fundo(), 4), (960, y + 230))
    img.alpha_composite(ampliar(chefes.barra_chefe_cheia(), 4), (960, y + 290))
    img.alpha_composite(ampliar(chefes.icone_relogio(), 4), (1180, y + 240))
    y += 520

    # ---- bueiro e ecoponto ----
    d.text((40, y), "Bueiro entupido / consertado e ecoponto (fechado, abrindo 6 quadros, aberto)", font=f_sec, fill=TEXTO)
    x = 40
    for q in mo.bueiro_entupido_anim() + [mo.bueiro_consertado()]:
        b = _chao(48, 48, "calcadao_1"); b.alpha_composite(q); img.alpha_composite(ampliar(b, 3), (x, y + 44)); x += 156
    x = 40
    for q in [mo.ecoponto_fechado()] + mo.ecoponto_abrindo_anim() + [mo.ecoponto_aberto()]:
        b = _chao(48, 48); b.alpha_composite(q); img.alpha_composite(ampliar(b, 3), (x, y + 250)); x += 156
    y += 470

    # ---- personagens ----
    d.text((40, y), "Personagens novos (folha 160x128) + retratos + respiração parada (6 personagens)", font=f_sec, fill=TEXTO)
    x = 40
    for id_, p in personagens2.FOLHAS.items():
        img.alpha_composite(ampliar(p.folha(), 2), (x, y + 44))
        img.alpha_composite(ampliar(personagens2.retrato(id_), 2), (x + 330, y + 44))
        _rot(d, x, y + 304, id_, f_peq)
        x += 460
    x = 40
    for id_ in personagens2.DADOS_IDLE:
        for q in personagens2.idle_anim(id_):
            img.alpha_composite(ampliar(q, 2), (x, y + 330)); x += 54
        x += 10
    y += 420

    # ---- armas ----
    d.text((40, y), "Armas novas e fusões (brancas = tingidas no jogo; aqui em azul) + ícones", font=f_sec, fill=TEXTO)
    img.alpha_composite(ampliar(armas2.boia(), 3), (40, y + 44))
    img.alpha_composite(ampliar(armas2.bola_volei(), 4), (150, y + 50))
    x = 230
    for q in armas2.bola_volei_rastro_anim():
        b = _chao(32, 16).crop((0, 0, 32, 16)); b.alpha_composite(_tingir(q, "#f6e07a"))
        img.alpha_composite(ampliar(b, 3), (x, y + 50)); x += 104
    x = 660
    for q in armas2.onda_topo_anim():
        b = _chao(64, 64); b.alpha_composite(_tingir(q, "#7ad0ff")); img.alpha_composite(ampliar(b, 2), (x, y + 44)); x += 136
    x = 40
    for q in armas2.sino_pulso_anim() + armas2.ciclone_sonoro_anim():
        b = _chao(96, 96); b.alpha_composite(_tingir(q, "#7ad0ff")); img.alpha_composite(b, (x, y + 190)); x += 102
    x = 860
    for q in armas2.cortada_relampago_anim():
        b = _chao(64, 64); b.alpha_composite(q); img.alpha_composite(b, (x, y + 190)); x += 70
    x = 40
    for q in armas2.tsunami_anim():
        b = _chao(128, 64); b.alpha_composite(_tingir(q, "#7ad0ff")); img.alpha_composite(b, (x, y + 300)); x += 136
    x = 620
    for id_ in list(armas2.ICONES) + list(armas2.ICONES_FUSAO):
        ic = armas2.icone_fusao(id_) if id_ in armas2.ICONES_FUSAO else armas2.icone(id_)
        img.alpha_composite(ampliar(ic, 4), (x, y + 310)); _rot(d, x, y + 378, id_[:10], f_peq); x += 100
    y += 470

    # ---- cartas, itens, pets ----
    d.text((40, y), "Cartas (5 raridades, verso, brilho lendário), itens 16x16 e pets", font=f_sec, fill=TEXTO)
    x = 40
    for r in cartas.RARIDADES_ORDEM:
        img.alpha_composite(ampliar(cartas.carta(r), 2), (x, y + 44)); _rot(d, x, y + 176, r, f_peq); x += 110
    img.alpha_composite(ampliar(cartas.carta_verso(), 2), (x, y + 44)); x += 110
    for q in cartas.brilho_lendario_anim()[:2]:
        b = q.copy(); b.alpha_composite(cartas.carta("lendaria"), (8, 8)); img.alpha_composite(ampliar(b, 2), (x, y + 36)); x += 140
    x = 40
    for id_ in itens_pets.ITENS:
        img.alpha_composite(ampliar(itens_pets.item(id_), 4), (x, y + 210)); _rot(d, x - 6, y + 276, id_[:12], f_peq); x += 100
    x = 40
    for id_ in itens_pets.PETS:
        for q in itens_pets.pet_anim(id_):
            b = marica.tile("areia_1"); b.alpha_composite(q); img.alpha_composite(ampliar(b, 2), (x, y + 310)); x += 66
        img.alpha_composite(ampliar(itens_pets.pet_retrato(id_), 2), (x, y + 310)); x += 82
    y += 420
    d.text((40, H - 40), "Gerado por tools/pixelart/gerar_tudo.py (preview_etapa2.py), escrito pelo agent "
           "arte-audio-creditos (Claude), 2026-11-24. Sons novos em assets/audio/sfx (gerar_sfx.py). "
           "Revisão do grupo: PENDENTE.", font=f_peq, fill=TEXTO2)
    return img
