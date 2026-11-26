"""Chefes com tempo (ESCOPO §5, Etapa 2, item 2i) e a barra de vida deles.

- Sacolão (1:30): sacola plástica gigante, translúcida, com alças de "orelha".
  Estoura em Sacolinhas (filhotes 32×32, mesmo desenho em escala menor).
- Pneu Rolante (3:00): pneu velho rolando de lado, banda de rodagem gira a
  cada quadro, olhos fixos no aro (não giram junto: lê melhor).
- Ilha de Lixo (4:30, chefe final): montinho de lixo flutuando na lagoa,
  montado com os PRÓPRIOS sprites dos resíduos (PET, lata, jornal, coco...),
  com dois olhões e uma boca de lama. Boia para cima e para baixo.

Todos continuam reconhecíveis como objeto (sacola, pneu, lixo) e nenhum é
pintado com a cor de uma lixeira.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random
from PIL import Image, ImageDraw
from base import hexcor, escurecer, matriz_para_imagem, TRANSP
from cenario import contornar
import residuos

ESC = hexcor("#2a1c2e")
BRANCO = (255, 255, 255, 255)
PUPILA = hexcor("#1c1424")
BOCA = hexcor("#3a1424")
LINGUA = hexcor("#ee7f97")


def _sombra(img, caixa, alfa=80):
    camada = Image.new("RGBA", img.size, TRANSP)
    ImageDraw.Draw(camada).ellipse(caixa, fill=(70, 48, 60, alfa))
    return Image.alpha_composite(camada, img)


def _olho_grande(d, cx, cy, r, olhar=(1, 0), raiva=True, fechado=False):
    """Olho redondo de chefe: contorno, branco, pupila e 2 brilhos.
    raiva = pálpebra reta inclinada cortando o topo (cara de chefe)."""
    d.ellipse([cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1], fill=ESC)
    if fechado:
        d.line([cx - r, cy, cx + r, cy], fill=BRANCO)
        return
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=BRANCO)
    d.chord([cx - r, cy - r, cx + r, cy + r], 20, 160, fill=hexcor("#d6dbe6"))
    pr = max(1, r // 2)
    px_, py_ = cx + olhar[0] * (r - pr - 1), cy + olhar[1] * (r - pr - 1) + 1
    d.ellipse([px_ - pr, py_ - pr, px_ + pr, py_ + pr], fill=PUPILA)
    d.point((px_ - pr // 2, py_ - pr // 2), fill=BRANCO)


def _palpebra(d, cx, cy, r, lado):
    """Sobrancelha/pálpebra de raiva: triângulo escuro cobrindo o canto de dentro."""
    if lado < 0:   # olho esquerdo: desce para a direita
        d.polygon([(cx - r - 2, cy - r - 3), (cx + r + 2, cy - r + 3 + r // 3), (cx + r + 2, cy - r - 3)], fill=ESC)
    else:
        d.polygon([(cx - r - 2, cy - r - 3), (cx - r - 2, cy - r + 3 + r // 3), (cx + r + 2, cy - r - 3)], fill=ESC)


def _boca_dentes(d, x0, y0, x1, y1, n_dentes, lingua=True):
    d.rounded_rectangle([x0 - 1, y0 - 1, x1 + 1, y1 + 1], 3, fill=ESC)
    d.rounded_rectangle([x0, y0, x1, y1], 2, fill=BOCA)
    if lingua and y1 - y0 >= 5:
        d.ellipse([(x0 + x1) // 2 - 4, y1 - 4, (x0 + x1) // 2 + 6, y1 + 1], fill=LINGUA)
    passo = (x1 - x0) / n_dentes
    for i in range(n_dentes):  # dentes de cima (triângulos) alternando com os de baixo
        a = x0 + i * passo
        d.polygon([(a, y0), (a + passo - 1, y0), (a + passo / 2, y0 + 3)], fill=BRANCO)
        if i % 2 and y1 - y0 >= 6:
            d.polygon([(a, y1), (a + passo - 1, y1), (a + passo / 2, y1 - 3)], fill=BRANCO)


# ================================ SACOLA ================================

def _sacola(tam, quadro, chefe=True):
    """Sacola plástica monstro (sacola "camiseta" de supermercado): corpo
    largo, duas alças que são a continuação das laterais (com o furo da mão)
    e o recorte em U entre elas. O corpo "respira" (estica e achata) e as
    alças balançam como orelhas. tam = lado do quadro (96 chefe, 32 filhote)."""
    s = tam / 96
    img = Image.new("RGBA", (tam, tam), TRANSP)
    px = img.load()
    estica = [0, 3, 0, -3][quadro]
    cx = 48
    base = 86
    topo = 40 - estica          # boca da sacola (fundo do recorte em U)
    larg = 34 + [0, -1, 1, 2][quadro]
    alca_topo = 12 - estica + [0, -2, 0, 2][quadro]
    plast = [hexcor(c) for c in ("#7d8ea0", "#b9c6d2", "#dde5ec", "#f2f6f9", "#ffffff")]
    # trabalha em 96×96 e reduz no fim (filhote): a forma fica igual
    W = 96
    grande = Image.new("RGBA", (W, W), TRANSP)
    gp = grande.load()
    balanco = [0, 2, 0, -2][quadro]
    for y in range(0, W):
        for x in range(0, W):
            dentro = False
            if topo <= y <= base:
                t = (y - topo) / (base - topo)
                meia = larg * (0.86 + 0.18 * math.sin(math.pi * min(1.0, t * 1.15)))
                if t > 0.92:
                    meia *= 1 - (t - 0.92) * 4
                dentro = abs(x - cx) <= meia
            # alças: faixas que sobem das laterais, com furo oval
            for lado in (-1, 1):
                ax = cx + lado * 22 + balanco * (1 if lado > 0 else -1) * (topo - y) / 30
                if alca_topo <= y < topo + 4:
                    if abs(x - ax) <= 11:
                        fy = (y - (alca_topo + 12)) / 7.0
                        fx = (x - ax) / 5.0
                        furo = fx * fx + fy * fy < 1
                        if not furo:
                            # ponta de cima arredondada
                            if y < alca_topo + 6:
                                dentro = dentro or ((x - ax) / 11) ** 2 + ((y - alca_topo - 6) / 6) ** 2 <= 1
                            else:
                                dentro = True
            if not dentro:
                continue
            u = (x - (cx - larg)) / (2 * larg)
            tt = (y - alca_topo) / (base - alca_topo)
            vinco = math.sin(u * math.pi * 4 + tt * 3 + quadro * 0.5)
            luz = (1 - u) * 1.7 - tt * 1.0 + vinco * 0.55
            i = 4 if luz > 1.35 else 3 if luz > 0.6 else 2 if luz > -0.15 else 1
            gp[x, y] = plast[i][:3] + (240,)
    gd = ImageDraw.Draw(grande)
    if chefe:  # coisas dentro da sacola (silhuetas apagadas: lata e garrafa)
        gd.rounded_rectangle([cx - 26, 64, cx - 16, 80], 2, fill=(150, 120, 190, 90))
        gd.rounded_rectangle([cx + 16, 58, cx + 23, 82], 2, fill=(130, 180, 210, 90))
    # logo teal da loja (igual à sacola do jogo) e franzido do fundo
    gd.ellipse([cx + 15, 66, cx + 27, 78], fill=hexcor("#3fa4a8"))
    gd.ellipse([cx + 18, 69, cx + 24, 75], fill=hexcor("#c2f0ec"))
    for k in range(-3, 4):
        gd.line([cx + k * 8, base - 3, cx + k * 7, base], fill=plast[1])
    if tam != W:
        grande = grande.resize((tam, tam), Image.NEAREST)
    img = contornar(grande, 0.4)
    d = ImageDraw.Draw(img)
    if chefe:
        oy = 58 - estica // 2
        for lado in (-1, 1):
            _olho_grande(d, cx + lado * 13 - 4, oy, 9, olhar=(0.3, 0.4))
            _palpebra(d, cx + lado * 13 - 4, oy, 9, lado)
        bh = [11, 15, 11, 8][quadro]
        _boca_dentes(d, cx - 18, 71, cx + 10, 71 + bh, 6)
        img = _sombra(img, [cx - 32, base - 4, cx + 32, base + 8], 80)
    else:
        # filhote: rosto desenhado pixel a pixel (olho 2×3 com pupila, boca com dentinho)
        oy = 19 - (estica // 3)
        pxs = img.load()
        for ex in (11, 17):
            d.rectangle([ex - 1, oy - 1, ex + 2, oy + 3], fill=ESC)
            d.rectangle([ex, oy, ex + 1, oy + 2], fill=BRANCO)
            if quadro != 3:
                d.line([ex + 1, oy + 1, ex + 1, oy + 2], fill=PUPILA)
            else:
                d.rectangle([ex, oy, ex + 1, oy + 2], fill=ESC)
        d.line([10, oy - 2, 12, oy - 1], fill=ESC)
        d.line([19, oy - 2, 17, oy - 1], fill=ESC)
        by = oy + 5
        d.rectangle([12, by, 17, by + 1 + (quadro == 1)], fill=ESC)
        pxs[13, by] = BRANCO
        pxs[16, by] = BRANCO
        img = _sombra(img, [6, 27, 26, 31], 80)
    return img


def sacolao_anim():
    return [_sacola(96, q, chefe=True) for q in range(4)]


def sacolinha_anim():
    return [_sacola(32, q, chefe=False) for q in range(4)]


# ================================= PNEU =================================

def pneu_rolante_anim():
    """Pneu de lado, 4 quadros 96×96. A banda de rodagem (blocos) gira 22,5°
    por quadro (o padrão tem 16 blocos = 22,5° cada... com 4 quadros a volta
    parece contínua). Olhos e boca ficam fixos no aro, com o corpo quicando."""
    quadros = []
    borracha = [hexcor(c) for c in ("#141418", "#24242c", "#34343e", "#4a4a56", "#62626e")]
    aro = [hexcor(c) for c in ("#5e6470", "#8e96a2", "#b8c0ca", "#e2e7ee")]
    for q in range(4):
        img = Image.new("RGBA", (96, 96), TRANSP)
        px = img.load()
        cx, cy = 48, 46 + [0, -2, 0, 1][q]
        R, r_int = 38, 21
        giro = q * (2 * math.pi / 16) / 2   # meio bloco por quadro
        for y in range(96):
            for x in range(96):
                dx, dy = x - cx, y - cy
                dist = math.hypot(dx, dy)
                if dist > R + 0.5:
                    continue
                ang = math.atan2(dy, dx) + giro
                luz = -(dx + dy) / (R * 1.4)    # luz do canto superior esquerdo
                if dist > R - 6:
                    # banda de rodagem: blocos com sulcos
                    bloco = int((ang / (2 * math.pi)) * 16 * 2) % 2
                    i = 2 + (1 if luz > 0.3 else 0) - (1 if luz < -0.3 else 0)
                    if bloco:
                        i -= 1
                    if dist > R - 1.5 and bloco:
                        continue  # sulco recortado na borda (silhueta dentada)
                    px[x, y] = borracha[max(0, i)]
                elif dist > r_int:
                    # parede lateral com letras gastas (anel claro)
                    i = 2 + (1 if luz > 0.25 else 0) - (1 if luz < -0.25 else 0)
                    if abs(dist - (R - 10)) < 0.8 and int((ang / (2 * math.pi)) * 40) % 3 == 0:
                        i = 4
                    px[x, y] = borracha[i]
                else:
                    # aro de metal (calota) com furos
                    i = 2 + (1 if luz > 0.2 else 0) - (1 if luz < -0.2 else 0)
                    if dist > r_int - 2:
                        i = 0
                    px[x, y] = aro[i]
        img = contornar(img, 0.5)
        d = ImageDraw.Draw(img)
        # lama e grama grudadas na borracha (detalhe de pneu abandonado)
        rnd = random.Random(q)
        for k in range(5):
            a = k * 1.3 + giro
            mx, my = cx + math.cos(a) * (R - 3), cy + math.sin(a) * (R - 3)
            d.ellipse([mx - 2, my - 1, mx + 2, my + 2], fill=hexcor("#6b4a2e"))
        # rosto no aro (fixo)
        for lado in (-1, 1):
            _olho_grande(d, cx + lado * 9, cy - 5, 6, olhar=(1, 0.2))
            _palpebra(d, cx + lado * 9, cy - 5, 6, lado)
        _boca_dentes(d, cx - 11, cy + 6, cx + 11, cy + 13 + [0, 2, 0, -1][q], 5)
        # poeira atrás (ele rola para a direita)
        for k in range(3):
            pxx = cx - R - 4 - k * 6 - q % 2 * 2
            pyy = cy + R - 6 - k * 3
            rr = 5 - k + (q % 2)
            d.ellipse([pxx - rr, pyy - rr, pxx + rr, pyy + rr], fill=hexcor("#e6d8b6"))
            d.ellipse([pxx - rr, pyy - rr, pxx + rr - 2, pyy + rr - 2], fill=hexcor("#f6eed8"))
        img = _sombra(img, [cx - 30, 84, cx + 30, 93], 85)
        quadros.append(img)
    return quadros


# ============================= ILHA DE LIXO =============================

def _residuo(id_):
    l, p, _ = residuos.SPRITES[id_]
    s = matriz_para_imagem(l, p)
    return s.crop(s.getbbox())


def ilha_de_lixo_anim():
    """Chefe final 160×160, 4 quadros: montanha de lixo boiando na lagoa.
    Base de lama escura em forma de morro, coberta pelos sprites reais dos
    resíduos; dois olhões no topo e uma boca de lama. A ilha sobe e desce
    (boia), as ondinhas em volta mudam e os olhos piscam no último quadro."""
    W = H = 160
    pilha = [  # (id, x, y) relativos ao centro do topo; desenhados de trás para a frente
        ("jornal", -46, 0), ("caixa_papelao", 18, -6), ("sacola_plastica", -20, -14),
        ("garrafa_pet", 40, -14), ("pneu", 0, 0), ("coco_verde", -56, 18), ("lata_refri", -30, 8),
        ("pacote_salgadinho", 30, 14), ("casca_banana", 52, 20), ("copo_isopor", -6, 22),
        ("marmita_aluminio", -42, 34), ("garrafa_long_neck", 14, 28), ("fralda_usada", 36, 38),
        ("sabugo_milho", -14, 42), ("canudo", 52, 44), ("papel_aluminio", -58, 46),
        ("tampinha_metal", 4, 52), ("copo_plastico", -30, 54), ("bituca", 28, 58),
    ]
    lama = [hexcor(c) for c in ("#2e2424", "#46382f", "#5e4a3a", "#78604a", "#957a5e")]
    quadros = []
    for q in range(4):
        img = Image.new("RGBA", (W, H), TRANSP)
        px = img.load()
        boia = [0, -2, -3, -1][q]
        topo_y = 44 + boia
        base_y = 132 + boia
        # morro de lama: perfil em sino com calombos
        for x in range(8, 152):
            u = (x - 80) / 72
            alt = (1 - u * u) ** 0.8 if abs(u) < 1 else 0
            calombo = 4 * math.sin(x * 0.21) + 3 * math.sin(x * 0.53 + 1)
            y0 = int(base_y - alt * (base_y - topo_y) - calombo * alt)
            for y in range(max(0, y0), base_y + 1):
                luz = -u * 1.2 - (y - y0) / 40
                i = 4 if luz > 0.9 else 3 if luz > 0.3 else 2 if luz > -0.4 else 1 if luz > -1 else 0
                px[x, y] = lama[i]
        d = ImageDraw.Draw(img)
        # lixo por cima do morro
        for id_, dx, dy in pilha:
            if id_ == "pneu":
                cx_, cy_ = 80 + dx + 8, topo_y + 30 + dy
                d.ellipse([cx_ - 13, cy_ - 13, cx_ + 13, cy_ + 13], fill=hexcor("#24242c"))
                d.ellipse([cx_ - 12, cy_ - 13, cx_ + 10, cy_ + 9], fill=hexcor("#34343e"))
                d.ellipse([cx_ - 6, cy_ - 6, cx_ + 6, cy_ + 6], fill=lama[1])
                continue
            s = _residuo(id_)
            img.alpha_composite(s, (80 + dx - s.width // 2, topo_y + 12 + dy - s.height // 2))
        # gosma escorrendo por cima do lixo (une tudo num "monstro")
        for k, x in enumerate(range(26, 140, 13)):
            comp = 6 + (k * 7 + q * 3) % 9
            u = (x - 80) / 72
            y0 = int(base_y - (1 - u * u) ** 0.8 * (base_y - topo_y)) + 14
            d.line([x, y0, x, y0 + comp], fill=hexcor("#4e5a3a"), width=2)
            d.ellipse([x - 2, y0 + comp - 1, x + 2, y0 + comp + 2], fill=hexcor("#5f6e46"))
        # rosto: olhões no topo e boca de lama
        fechado = q == 3
        for lado in (-1, 1):
            ex, ey = 80 + lado * 16, topo_y + 2
            _olho_grande(d, ex, ey, 10, olhar=(0.2, 0.6), fechado=fechado)
            _palpebra(d, ex, ey, 10, lado)
        boca_h = [10, 13, 10, 8][q]
        _boca_dentes(d, 58, topo_y + 46, 102, topo_y + 46 + boca_h, 8)
        img = contornar(img, 0.5)
        # água em volta: anel de ondinhas + reflexo escuro (desenhado ATRÁS)
        agua = Image.new("RGBA", (W, H), TRANSP)
        da = ImageDraw.Draw(agua)
        da.ellipse([2, base_y - 14, 158, base_y + 18], fill=(78, 135, 147, 200))
        da.ellipse([12, base_y - 8, 148, base_y + 12], fill=(58, 70, 70, 150))
        for k in range(6):
            a = k * math.pi / 3 + q * 0.4
            wx = 80 + math.cos(a) * 74
            wy = base_y + 4 + math.sin(a) * 13
            da.arc([wx - 7, wy - 3, wx + 7, wy + 3], 200, 340, fill=(215, 241, 234, 255), width=1)
        img = Image.alpha_composite(agua, img)
        # espuma na linha d'água (por cima)
        d = ImageDraw.Draw(img)
        for x in range(14, 146, 3):
            if (x // 3 + q) % 3:
                d.point((x, base_y + 1 + int(math.sin(x * 0.3 + q) * 1.2)), fill=hexcor("#eef8f2"))
        # moscas voando em volta
        for k in range(3):
            a = q * math.pi / 2 + k * 2.1
            fx, fy = 80 + math.cos(a) * 52, topo_y - 6 + math.sin(a * 2) * 8
            d.point((fx, fy), fill=ESC)
            d.point((fx - 1, fy - 1), fill=(220, 230, 240, 200))
            d.point((fx + 1, fy - 1), fill=(220, 230, 240, 200))
        quadros.append(img)
    return quadros


# ========================== BARRA DE VIDA E RELÓGIO ==========================
# 9-slice: 48×12, margens 5 (esquerda/direita) e 4 (cima/baixo).
# O roxo-gosma da barra NÃO é cor de lixeira (é a cor da "poluição" do HUD).

def barra_chefe_fundo():
    q = Image.new("RGBA", (48, 12), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 47, 11], 3, fill=ESC)
    d.rounded_rectangle([1, 1, 46, 10], 2, fill=hexcor("#4a3a58"))
    d.rectangle([3, 3, 44, 8], fill=hexcor("#1e1626"))
    d.line([3, 1, 44, 1], fill=hexcor("#6e5c80"))
    for x in (2, 45):  # rebites dourados nas pontas
        d.point((x, 5), fill=hexcor("#e9b830"))
        d.point((x, 6), fill=hexcor("#8a6510"))
    return q


def barra_chefe_cheia():
    q = Image.new("RGBA", (48, 12), TRANSP)
    d = ImageDraw.Draw(q)
    cores = ["#f0a8ff", "#c46be0", "#a24ad0", "#7e2fae", "#5e2088", "#5e2088"]
    for i, y in enumerate(range(3, 9)):
        d.line([3, y, 44, y], fill=hexcor(cores[i]))
    for x in range(5, 44, 6):  # bolhas de gosma (repetem a cada 6 px)
        d.point((x, 5), fill=hexcor("#e6b8ff"))
    return q


def icone_relogio():
    """16×16: relógio de bolso/cronômetro (tempo do chefe)."""
    q = Image.new("RGBA", (16, 16), TRANSP)
    d = ImageDraw.Draw(q)
    d.rectangle([6, 0, 9, 2], fill=hexcor("#cfa43a"))
    d.line([6, 0, 9, 0], fill=hexcor("#ebcd78"))
    d.ellipse([1, 2, 14, 15], fill=hexcor("#cfa43a"))
    d.ellipse([3, 4, 12, 13], fill=hexcor("#fdf6e8"))
    d.arc([3, 4, 12, 13], 200, 290, fill=BRANCO)
    d.line([7, 8, 7, 5], fill=ESC)
    d.line([8, 9, 10, 9], fill=hexcor("#c0453b"))
    d.point((7, 8), fill=ESC)
    out = contornar(q, 0.4)
    # contorno fixo escuro (padrão dos ícones)
    px = out.load()
    for y in range(16):
        for x in range(16):
            if px[x, y][3] and not q.getpixel((x, y))[3]:
                px[x, y] = ESC
    return out
