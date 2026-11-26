"""Prancha de prévia (docs/arte/preview.png) para o grupo avaliar a arte.

Mostra: protagonista (todas as direções e quadros), lixeiras com símbolos,
efeitos e UI, um recorte da orla montado com os tiles, e os 26 resíduos
ampliados 4× sobre areia (o fundo real do jogo), agrupados pela lixeira certa.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
import random
from PIL import Image, ImageDraw, ImageFont
from base import ampliar, hexcor, montar_no_quadro, matriz_para_imagem
import cenario
import personagem
import ui
import residuos
import armas
import evolucoes
import meta
import personagens
import os

FUNDO = hexcor("#2e2c3a")
CARTAO = hexcor("#3b3949")
TEXTO = hexcor("#f4efe6")
TEXTO2 = hexcor("#b9b3c9")
LARG = 1440
ORDEM_CORES = ["azul", "vermelho", "amarelo", "verde", "marrom", "cinza"]


def _fonte(caminho, tam):
    return ImageFont.truetype(caminho, tam)


def _titulo_secao(d, x, y, texto, f):
    d.text((x, y), texto, font=f, fill=TEXTO)


def _cena_orla():
    """Recorte 20×9 tiles: mar, beira, areia, meio-fio e calçadão, com objetos,
    resíduos espalhados, o protagonista e duas lixeiras."""
    cols, lins = 20, 9
    cena = Image.new("RGBA", (cols * 32, lins * 32))
    rnd = random.Random(3)
    for ty in range(lins):
        for tx in range(cols):
            if ty < 2:
                nome = "mar_0"
            elif ty == 2:
                nome = "beira_0"
            elif ty in (3,):
                nome = "areia_molhada"
            elif ty < 7:
                nome = rnd.choice(["areia_1", "areia_2", "areia_1", "areia_concha"])
            elif ty == 7:
                nome = "meio_fio"
            else:
                nome = "calcadao_1"
            cena.alpha_composite(cenario.tile(nome), (tx * 32, ty * 32))
    objs = {n: f() for n, f in cenario.OBJETOS.items()}
    # ordem de desenho de cima para baixo (o que está mais embaixo fica na frente)
    colocar = [
        ("toalha", 300, 140), ("guarda_sol", 286, 108),
        ("coqueiro", 14, 132), ("coqueiro", 520, 128), ("quiosque", 396, 156),
    ]
    sprites_res = {}
    for id_, (l, p, s) in residuos.SPRITES.items():
        sprites_res[id_] = montar_no_quadro(matriz_para_imagem(l, p), sombra=s)
    lixo = [("garrafa_pet", 120, 120), ("lata_refri", 214, 168), ("casca_banana", 362, 196),
            ("jornal", 160, 196), ("coco_verde", 250, 108), ("bituca", 96, 170),
            ("copo_isopor", 250, 196)]
    for nome, x, y in colocar:
        o = objs[nome]
        cena.alpha_composite(o, (x, y - o.height + 32) if nome != "toalha" else (x, y))
    for id_, x, y in lixo:
        if id_ in sprites_res:
            cena.alpha_composite(sprites_res[id_], (x, y))
    jog = personagem.quadros_direcao("direita")[1]
    cena.alpha_composite(jog, (190, 128))
    cena.alpha_composite(ui.lixeira("vermelho"), (560, 190))
    cena.alpha_composite(ui.lixeira("amarelo"), (596, 190))
    return cena


def prancha(itens, quadros, folha_jogador, caminho_fonte, pasta_antes=None):
    f_tit = _fonte(caminho_fonte, 40)
    f_sec = _fonte(caminho_fonte, 26)
    f_txt = _fonte(caminho_fonte, 17)
    f_peq = _fonte(caminho_fonte, 14)

    # alturas das seções
    alt_topo = 110
    alt_pers = 640
    alt_cena = 9 * 32 * 2 + 70
    alt_res = 6 * 168 + 70
    alt_armas = 640
    alt_antes = 330
    alt_etapa15 = 1180
    alt_rodape = 60
    H = alt_topo + alt_pers + alt_cena + alt_res + alt_armas + alt_antes + alt_etapa15 + alt_rodape
    img = Image.new("RGBA", (LARG, H), FUNDO)
    d = ImageDraw.Draw(img)

    d.text((40, 26), "Lixo Survivors · pacote de arte (prévia)", font=f_tit, fill=TEXTO)
    d.text((42, 74), "pixel art 32 px por tile · objetos reais, sem carinha · cenário pastel, lixeiras saturadas",
           font=f_txt, fill=TEXTO2)

    # ---------- protagonista ----------
    y = alt_topo
    _titulo_secao(d, 40, y, "Protagonista: agente de limpeza da orla", f_sec)
    d.rounded_rectangle([40, y + 40, 40 + 5 * 96 + 120, y + 40 + 4 * 96 + 16], 10, fill=CARTAO)
    rot = ["frente", "esquerda", "direita", "costas"]
    for i, r in enumerate(rot):
        d.text((52, y + 52 + i * 96 + 36), r, font=f_peq, fill=TEXTO2)
    img.alpha_composite(ampliar(folha_jogador, 3), (140, y + 48))
    d.text((140, y + 40 + 4 * 96 + 22), "parado   ·   andar 1   ·   andar 2   ·   andar 3   ·   andar 4",
           font=f_peq, fill=TEXTO2)

    # ---------- lixeiras, efeitos e UI (à direita) ----------
    x0 = 700
    _titulo_secao(d, x0, y, "Lixeiras (cor + símbolo para daltônicos)", f_sec)
    d.rounded_rectangle([x0, y + 40, LARG - 40, y + 40 + 170], 10, fill=CARTAO)
    for i, cor in enumerate(ui.CORES_LIXEIRA):
        cx = x0 + 14 + i * 116
        img.alpha_composite(ampliar(ui.lixeira(cor), 3), (cx, y + 48))
        img.alpha_composite(ampliar(ui.simbolo_16(cor), 2), (cx + 78, y + 50))
        d.text((cx + 6, y + 150), f"{cor}", font=f_txt, fill=TEXTO)
        d.text((cx + 6, y + 170), ui.MATERIAL[cor], font=f_peq, fill=TEXTO2)

    yy = y + 228
    _titulo_secao(d, x0, yy, "Recompensas e interface", f_sec)
    d.rounded_rectangle([x0, yy + 40, LARG - 40, yy + 40 + 340], 10, fill=CARTAO)
    # linha 1: brilho, confete (brancos: o jogo tinge na cor da lixeira) e gema de XP
    ex = x0 + 16
    for q in ui.estrela_anim():
        img.alpha_composite(ampliar(q, 3), (ex, yy + 56)); ex += 54
    ex += 10
    for q in ui.confete_anim():
        img.alpha_composite(ampliar(q, 4), (ex, yy + 64)); ex += 38
    ex += 10
    for q in ui.gema_xp_anim():
        img.alpha_composite(ampliar(q, 4), (ex, yy + 56)); ex += 56
    # linha 2: gosma do erro, medalhas, botões
    ex = x0 + 16
    for q in ui.splash_gosma_anim():
        img.alpha_composite(ampliar(q, 2), (ex, yy + 116)); ex += 68
    ex += 8
    for m in ui.MEDALHA:
        img.alpha_composite(ampliar(ui.medalha(m), 2), (ex, yy + 120)); ex += 54
    ex += 8
    for e in ("normal", "hover", "pressionado"):
        img.alpha_composite(ampliar(ui.botao(e), 2), (ex, yy + 136)); ex += 70
    # linha 3: cartas de upgrade (raridade só visual), barra de XP e painel
    ex = x0 + 16
    for r in ui.RARIDADE:
        img.alpha_composite(ampliar(ui.carta(r), 2), (ex, yy + 196)); ex += 108
    ex += 16
    fundo, cheia = ui.barra_xp()
    img.alpha_composite(ampliar(fundo, 3), (ex, yy + 210))
    img.alpha_composite(ampliar(cheia, 3), (ex + 44, yy + 210))
    img.alpha_composite(ampliar(ui.painel(), 3), (ex, yy + 260))
    d.text((ex + 90, yy + 216), "barra de XP", font=f_peq, fill=TEXTO2)
    d.text((ex + 90, yy + 290), "painel", font=f_peq, fill=TEXTO2)
    d.text((x0 + 16, yy + 334), "comum · rara · épica (raridade só visual: sem compra, sem loot box)",
           font=f_peq, fill=TEXTO2)

    # ---------- cena ----------
    y = alt_topo + alt_pers
    _titulo_secao(d, 40, y, "Orla montada com o tileset (mar e espuma são animados no jogo)", f_sec)
    cena = ampliar(_cena_orla(), 2)
    img.alpha_composite(cena, ((LARG - cena.width) // 2, y + 44))

    # ---------- resíduos ----------
    y = alt_topo + alt_pers + alt_cena
    _titulo_secao(d, 40, y, "Os 26 resíduos (4×, sobre areia), agrupados pela lixeira certa", f_sec)
    por_cor = {c: [it for it in itens if it["cor"] == c] for c in ORDEM_CORES}
    areia = cenario.tile("areia_1")
    for lin, cor in enumerate(ORDEM_CORES):
        ly = y + 46 + lin * 168
        d.rounded_rectangle([40, ly, LARG - 40, ly + 158], 10, fill=CARTAO)
        img.alpha_composite(ampliar(ui.lixeira(cor), 3), (56, ly + 18))
        d.text((58, ly + 118), f"{cor}: {ui.MATERIAL[cor]}", font=f_peq, fill=TEXTO2)
        for i, it in enumerate(por_cor[cor]):
            cx = 200 + i * 196
            fundo_areia = ampliar(areia, 4)
            img.alpha_composite(fundo_areia, (cx, ly + 6))
            img.alpha_composite(ampliar(quadros[it["id"]], 4), (cx, ly + 6))
            d.text((cx + 64, ly + 140), it["nome"], font=f_txt, fill=TEXTO, anchor="mm")
    # ---------- armas e efeitos ----------
    y = alt_topo + alt_pers + alt_cena + alt_res
    _secao_armas(img, d, y, f_sec, f_txt, f_peq)

    # ---------- revisão: antes -> depois ----------
    y += alt_armas
    _secao_antes_depois(img, d, y, f_sec, f_txt, f_peq, pasta_antes)

    # ---------- etapa 1.5 (2026-11-22) ----------
    y += alt_antes
    _secao_etapa15(img, d, y, f_sec, f_txt, f_peq)

    d.text((40, H - 40), "Gerado por tools/pixelart/gerar_tudo.py (script do agent arte-audio-creditos, Claude). "
           "Fonte: Pixelify Sans (OFL). Revisão do grupo: PENDENTE.", font=f_peq, fill=TEXTO2)
    return img


# Seções acrescentadas em 2026-11-19 (armas do survivors-like e revisão dos sprites fracos)

def _rotulo(d, x, y, texto, f):
    d.text((x, y), texto, font=f, fill=TEXTO2)


def _secao_armas(img, d, y, f_sec, f_txt, f_peq):
    _titulo_secao(d, 40, y, "Armas e efeitos (brancos = tingidos no jogo com a cor ATIVA)", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 600], 10, fill=CARTAO)
    areia = ampliar(cenario.tile("areia_1"), 4)
    # linha 1: armas da etapa 1 e 2 em 4x sobre areia
    lin1 = [("jato (16 px, 6x)", armas.jato_projetil(), 6), ("vassoura", armas.vassoura(), 4),
            ("rede em voo", armas.rede_voo(), 4), ("pá (etapa 2)", armas.pa(), 4),
            ("drone (etapa 2)", armas.drone(), 4)]
    x = 60
    for nome, im, f in lin1:
        img.alpha_composite(areia, (x, y + 56))
        if nome.startswith("jato"):
            # o jato aparece tingido nas 6 cores, como fica no jogo
            for i, cor in enumerate(ORDEM_CORES):
                tint = _tingir(im, ui.CORES_LIXEIRA[cor])
                img.alpha_composite(ampliar(tint, 2), (x + 4 + (i % 3) * 40, y + 62 + (i // 3) * 40))
            img.alpha_composite(ampliar(im, 3), (x + 40, y + 140))
        else:
            img.alpha_composite(ampliar(im, f), (x, y + 56))
        _rotulo(d, x, y + 192, nome, f_peq)
        x += 150
    # contaminação e saco misturado
    garrafa = montar_no_quadro(matriz_para_imagem(*residuos.SPRITES["garrafa_pet"][:2]))
    img.alpha_composite(areia, (x, y + 56))
    img.alpha_composite(ampliar(_acinzentar(garrafa), 4), (x, y + 56))
    img.alpha_composite(ampliar(armas.contaminado_overlay(), 4), (x, y + 56))
    _rotulo(d, x, y + 192, "contaminado", f_peq)
    x += 150
    for q in armas.saco_misturado_quadros():
        img.alpha_composite(areia, (x, y + 56))
        img.alpha_composite(ampliar(q, 4), (x, y + 56))
        x += 136
    _rotulo(d, x - 272, y + 192, "saco misturado (inimigo forte, etapa 2)", f_peq)
    # linha 2: animações brancas (rede abrindo, onda) sobre areia, tingidas de exemplo
    yy = y + 226
    x = 60
    for i, q in enumerate(armas.rede_impacto_anim()):
        img.alpha_composite(ampliar(cenario.tile("areia_2"), 4), (x, yy))
        img.alpha_composite(ampliar(_tingir(q, ui.CORES_LIXEIRA["verde"]), 2), (x, yy))
        x += 132
    _rotulo(d, 60, yy + 136, "rede_impacto_anim (4 quadros 64x64, aqui tingida de verde)", f_peq)
    x += 20
    for i, q in enumerate(armas.onda_anim()):
        img.alpha_composite(ampliar(_faixa_mar(), 2), (x + (i % 2) * 136, yy + (i // 2) * 72))
        img.alpha_composite(ampliar(_tingir(q, ui.CORES_LIXEIRA["azul"]), 2), (x + (i % 2) * 136, yy + (i // 2) * 72))
    _rotulo(d, x, yy + 150, "onda_anim (etapa 2, tingida de azul)", f_peq)
    xd = x + 290
    for i, q in enumerate(armas.drone_anim()):
        img.alpha_composite(ampliar(q, 3), (xd + i * 100, yy))
    _rotulo(d, xd, yy + 100, "drone_anim (hélices)", f_peq)
    # disparo do protagonista
    xj = xd
    for i, q in enumerate(personagem.quadros_disparo()):
        img.alpha_composite(ampliar(q, 3), (xj + i * 96, yy + 130))
    _rotulo(d, xj, yy + 230, "jogador_disparo (baixo, esq., dir., cima)", f_peq)
    # linha 3: ícones das cartas dentro da moldura de carta
    yi = y + 480
    x = 60
    for id_ in armas.ICONES:
        img.alpha_composite(ampliar(armas.icone(id_), 4), (x, yi))
        d.text((x + 32, yi + 76), id_, font=f_peq, fill=TEXTO, anchor="mm")
        x += 112


def _tingir(im, hexa):
    """Simula o `modulate` do Godot: multiplica cada canal pela cor."""
    r, g, b, _ = hexcor(hexa)
    px = im.copy()
    dados = [(p[0] * r // 255, p[1] * g // 255, p[2] * b // 255, p[3]) for p in im.getdata()]
    px.putdata(dados)
    return px


def _acinzentar(im):
    """Simula o item contaminado no jogo (dessaturado), só para a prévia."""
    dados = []
    for p in im.getdata():
        l = (p[0] * 3 + p[1] * 6 + p[2]) // 10
        dados.append(((l + p[0]) // 2, (l + p[1]) // 2, (l + p[2]) // 2, p[3]))
    out = im.copy()
    out.putdata(dados)
    return out


def _faixa_mar():
    faixa = Image.new("RGBA", (64, 32))
    faixa.alpha_composite(cenario.tile("areia_molhada"), (0, 0))
    faixa.alpha_composite(cenario.tile("areia_molhada"), (32, 0))
    return faixa


def _secao_antes_depois(img, d, y, f_sec, f_txt, f_peq, pasta_antes):
    _titulo_secao(d, 40, y, "Revisão dos sprites fracos: antes -> depois", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 310], 10, fill=CARTAO)
    if not pasta_antes or not os.path.isdir(pasta_antes):
        _rotulo(d, 60, y + 60, "(pasta docs/arte/antes não encontrada)", f_peq)
        return
    areia = ampliar(cenario.tile("areia_1"), 3)
    ids = ["sabugo_milho", "fralda_usada", "cupom_fiscal", "guardanapo_usado", "sacola_plastica",
           "tampinha_metal"]
    x = 60
    for id_ in ids:
        antes = Image.open(os.path.join(pasta_antes, id_ + ".png")).convert("RGBA")
        l, p, s = residuos.SPRITES[id_]
        depois = montar_no_quadro(matriz_para_imagem(l, p), sombra=s)
        img.alpha_composite(areia, (x, y + 60))
        img.alpha_composite(ampliar(antes, 3), (x, y + 60))
        d.text((x + 99, y + 98), "->", font=f_txt, fill=TEXTO2)
        img.alpha_composite(areia, (x + 120, y + 60))
        img.alpha_composite(ampliar(depois, 3), (x + 120, y + 60))
        d.text((x + 108, y + 170), id_.replace("_", " "), font=f_peq, fill=TEXTO, anchor="mm")
        x += 222
    # coqueiro: antes e depois lado a lado, na escala 2x
    antes = Image.open(os.path.join(pasta_antes, "coqueiro.png")).convert("RGBA")
    yc = y + 196
    _rotulo(d, 60, yc, "coqueiro (copa mais cheia):", f_peq)
    img.alpha_composite(antes, (300, yc - 16 - 0))
    d.text((390, yc + 30), "->", font=f_txt, fill=TEXTO2)
    img.alpha_composite(cenario.coqueiro(), (420, yc - 16))


# Seções acrescentadas em 2026-11-22 (Etapa 1.5: diversão)

SONS = ("acerto, erro, gema, level_up, carta, carta_escolhida, mare, mare_perfeita, "
        "intruso_dourado_aparece, intruso_dourado_acerto, evolucao, moeda, botao, botao_hover, "
        "poluicao_alerta, vitoria, derrota, contaminado, passo")


def _item(id_):
    linhas, paleta, sombra = residuos.SPRITES[id_]
    return montar_no_quadro(matriz_para_imagem(linhas, paleta), sombra=sombra)


def _ninepatch_previa(f, larg, alt, m=8):
    """Simula o NinePatchRect do Godot (eixo horizontal em TILE), só para a prévia."""
    w, h = f.size
    out = Image.new("RGBA", (larg, alt))
    cols = ((0, m, 0, m), (m, w - m, m, larg - m), (w - m, w, larg - m, larg))
    lins = ((0, m, 0, m), (m, h - m, m, alt - m), (h - m, h, alt - m, alt))
    for sx0, sx1, dx0, dx1 in cols:
        for sy0, sy1, dy0, dy1 in lins:
            pedaco = f.crop((sx0, sy0, sx1, sy1))
            faixa = Image.new("RGBA", (dx1 - dx0, sy1 - sy0))
            for tx in range(0, dx1 - dx0, sx1 - sx0):
                faixa.alpha_composite(pedaco, (tx, 0))
            out.alpha_composite(faixa.resize((dx1 - dx0, dy1 - dy0), Image.NEAREST), (dx0, dy0))
    return out


def _secao_etapa15(img, d, y, f_sec, f_txt, f_peq):
    areia = ampliar(cenario.tile("areia_1"), 3)
    # ---- Evoluções ----
    _titulo_secao(d, 40, y, "Evoluções de arma (animações brancas = tingidas com a cor ATIVA)", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 330], 10, fill=CARTAO)
    x = 60
    for nome, im, ic in (("mangueira", evolucoes.mangueira(), "mangueira"),
                         ("furacão", evolucoes.furacao(), "furacao"),
                         ("rede de arrasto", evolucoes.rede_arrasto(), "rede_arrasto")):
        img.alpha_composite(areia, (x, y + 56))
        img.alpha_composite(ampliar(im, 3), (x, y + 56))
        img.alpha_composite(ampliar(evolucoes.icone_evolucao(ic), 3), (x + 104, y + 60))
        _rotulo(d, x, y + 156, nome, f_peq)
        x += 170
    img.alpha_composite(ampliar(evolucoes.carta_evolucao(), 2), (x, y + 52))
    img.alpha_composite(ampliar(evolucoes.icone_evolucao("mangueira"), 2), (x + 32, y + 66))
    _rotulo(d, x, y + 186, "carta_evolucao", f_peq)
    x += 120
    for i, q in enumerate(evolucoes.mangueira_jato_anim()):
        img.alpha_composite(ampliar(_tingir(q, ui.CORES_LIXEIRA["vermelho"]), 3), (x, y + 56 + i * 52))
    _rotulo(d, x, y + 266, "mangueira_jato_anim", f_peq)
    x += 120
    for i, q in enumerate(evolucoes.furacao_anim()):
        img.alpha_composite(ampliar(_tingir(q, ui.CORES_LIXEIRA["azul"]), 2),
                            (x + (i % 2) * 130, y + 50 + (i // 2) * 130))
    _rotulo(d, x, y + 312, "furacao_anim (azul)", f_peq)
    x += 270
    anim = evolucoes.rede_arrasto_anim()
    for i, q in enumerate(anim):
        img.alpha_composite(_tingir(q, ui.CORES_LIXEIRA["verde"]), (x + (i % 2) * 100, y + 56 + (i // 2) * 104))
    _rotulo(d, x, y + 266, "rede_arrasto_anim (1x, verde)", f_peq)

    # ---- Dourado e maré perfeita ----
    y += 350
    _titulo_secao(d, 40, y, "Intruso dourado e maré perfeita (a aura não muda a cor do item)", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 200], 10, fill=CARTAO)
    exemplo = _item("garrafa_pet")
    x = 60
    for q in meta.brilho_dourado_anim():
        fundo = Image.new("RGBA", (48, 48))
        for ox in (0, 32):
            for oy in (0, 32):
                fundo.alpha_composite(cenario.tile("areia_1"), (ox, oy))
        fundo.alpha_composite(q)
        fundo.alpha_composite(exemplo, (8, 8))
        img.alpha_composite(ampliar(fundo, 3), (x, y + 50))
        x += 156
    for q in meta.faisca_dourada_anim():
        img.alpha_composite(ampliar(q, 4), (x, y + 80))
        x += 70
    x += 20
    img.alpha_composite(ampliar(meta.medalha_mare_perfeita(), 4), (x, y + 50))
    _rotulo(d, x - 10, y + 182, "medalha_mare_perfeita", f_peq)

    # ---- Moedas, loja e álbum ----
    y += 220
    _titulo_secao(d, 40, y, "Moedas, loja e álbum (sem dinheiro real)", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 260], 10, fill=CARTAO)
    x = 60
    for q in meta.moeda_anim():
        img.alpha_composite(ampliar(q, 4), (x, y + 56))
        x += 70
    _rotulo(d, 60, y + 126, "moeda_anim", f_peq)
    x += 10
    for id_ in meta.ICONES_LOJA:
        img.alpha_composite(ampliar(meta.icone_loja(id_), 4), (x, y + 56))
        d.text((x + 32, y + 136), id_.replace("loja_", ""), font=f_peq, fill=TEXTO, anchor="mm")
        x += 84
    img.alpha_composite(ampliar(_ninepatch_previa(meta.loja_fundo(), 96, 56), 3), (x + 30, y + 50))
    _rotulo(d, x + 10, y + 226, "loja_fundo (9-slice esticado a 96x56)", f_peq)
    ya = y + 210
    x = 60
    for id_, cor in (("garrafa_pet", "vermelho"), ("caixa_papelao", "azul"), ("casca_banana", "marrom")):
        fig = meta.moldura_figurinha()
        fig.alpha_composite(_item(id_), (4, 4))
        fig.alpha_composite(meta.faixa(cor), (0, 38))
        img.alpha_composite(ampliar(fig, 2), (x, ya - 60))
        x += 92
    img.alpha_composite(ampliar(meta.figurinha_bloqueada(), 2), (x, ya - 60))
    x += 100
    img.alpha_composite(meta.capa_album(), (x, ya - 40))
    x += 80
    for i, cor in enumerate(ORDEM_CORES):
        img.alpha_composite(ampliar(meta.faixa(cor), 2), (x + (i % 2) * 90, ya - 50 + (i // 2) * 26))

    # ---- Personagens ----
    y += 280
    _titulo_secao(d, 40, y, "Personagens da loja (mesmo layout 160x128) e retratos 32x32", f_sec)
    d.rounded_rectangle([40, y + 40, LARG - 40, y + 270], 10, fill=CARTAO)
    x = 60
    for nome, folha in (("salva-vidas", personagens.SALVA_VIDAS.folha()),
                        ("catadora", personagens.CATADORA.folha())):
        img.alpha_composite(ampliar(folha.crop((0, 0, 160, 32)), 2), (x, y + 52))
        img.alpha_composite(ampliar(folha.crop((32, 64, 160, 96)), 2), (x, y + 120))
        img.alpha_composite(ampliar(folha.crop((0, 96, 32, 128)), 2), (x + 260, y + 120))
        _rotulo(d, x, y + 188, nome, f_txt)
        x += 360
    for id_ in ("gari", "salva_vidas", "catadora"):
        img.alpha_composite(ampliar(personagens.retrato(id_), 3), (x, y + 60))
        _rotulo(d, x, y + 162, id_, f_peq)
        x += 112
    _rotulo(d, 60, y + 216, "Áudio (não aparece aqui): assets/audio/sfx/*.wav, síntese própria (tools/audio/gerar_sfx.py): "
            + SONS[:60] + "...", f_peq)
    _rotulo(d, 60, y + 238, "Música: jogo.ogg = Beach Stage (MintoDog, CC0) · menu.ogg = Flowerbed Fields "
            "(Zane Little Music, CC0), ambas do OpenGameArt", f_peq)
