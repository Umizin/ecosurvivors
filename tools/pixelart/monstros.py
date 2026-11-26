"""Lixo-monstrinho (ESCOPO §5, Etapa 2, item 2c).

No COMBATE cada resíduo anda pela areia como um monstrinho feito do próprio
objeto: olhos, boca e perninhas são acrescentados POR CIMA do sprite real
(residuos.py), sem redesenhar o objeto. Assim o rótulo da PET, a aba da lata
e o filtro laranja da bituca continuam lá, e o jogador continua treinando o
reconhecimento do material (ESCOPO §8, risco "fofo demais esconde o
material"). Nada é pintado com a cor da lixeira: olhos brancos, boca escura,
língua rosa e pernas no tom de contorno do jogo.

Na TRIAGEM e no álbum continua aparecendo o objeto real (<id>.png).

Saídas por id:
  <id>_monstro_anim.png  4 quadros 32×32 (128×32): andar quicando
      q0 apoio · q1 passo com o pé esquerdo (corpo sobe 1 px, braços trocam)
      q2 apoio achatado (corpo desce 1 px, olhos apertam) · q3 passo com o pé direito
  <id>_monstro_dano.png  32×32: silhueta branca achatada com olhos "> <"

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
import math
import random
from PIL import Image, ImageDraw
from base import matriz_para_imagem, sombra_elipse, hexcor, escurecer, TRANSP
import residuos

PERNA = hexcor("#2a1c2e")       # mesmo contorno do protagonista
PE = hexcor("#4a3a58")
PE_LUZ = hexcor("#6e5c80")
OLHO = hexcor("#ffffff")
OLHO_SOMBRA = hexcor("#d6dbe6")
PUPILA = hexcor("#1c1424")
BOCA = hexcor("#3a1424")
DENTE = hexcor("#ffffff")
LINGUA = hexcor("#ee7f97")
LINGUA_ESC = hexcor("#c25472")

# Rosto de cada monstrinho, em coordenadas do sprite REAL (com contorno):
#   olhos: (x do centro, y do topo do olho), mesmo y para os dois
#   boca: (x do centro, y)
#   estilo do olho: "g" grande (3×4) | "p" pequeno (2×3) | "c" ciclope (um olho 4×5)
#   boca: "dentes" | "lingua" | "presa" (um dentinho) | "sorriso" (risquinho) | "grito" (O)
#   sobrancelha: True = cara de travesso (sobrancelha inclinada)
#   haste: True = olhos de caranguejo, saindo para cima do objeto (bituca)
ROSTO = {
    "jornal":            dict(olhos=(14, 5), boca=(14, 12), estilo="g", b="dentes", sob=True),
    "caixa_papelao":     dict(olhos=(9, 8), boca=(9, 15), estilo="g", b="dentes", sob=True),
    "panfleto":          dict(olhos=(10, 9), boca=(10, 16), estilo="g", b="lingua", sob=False),
    "revista":           dict(olhos=(10, 3), boca=(10, 20), estilo="p", b="sorriso", sob=True),
    "garrafa_pet":       dict(olhos=(7, 7), boca=(7, 22), estilo="p", b="presa", sob=True),
    "copo_plastico":     dict(olhos=(9, 6), boca=(9, 13), estilo="g", b="lingua", sob=False),
    "sacola_plastica":   dict(olhos=(11, 8), boca=(11, 17), estilo="g", b="grito", sob=False),
    "canudo":            dict(olhos=(15, 7), boca=(12, 14), estilo="p", b="lingua", sob=True),
    "copo_isopor":       dict(olhos=(9, 7), boca=(9, 14), estilo="g", b="dentes", sob=True),
    "lata_refri":        dict(olhos=(8, 8), boca=(8, 16), estilo="g", b="dentes", sob=True),
    "marmita_aluminio":  dict(olhos=(12, 4), boca=(12, 10), estilo="g", b="lingua", sob=False),
    "tampinha_metal":    dict(olhos=(10, 3), boca=(10, 10), estilo="p", b="presa", sob=True),
    "papel_aluminio":    dict(olhos=(9, 4), boca=(9, 10), estilo="g", b="dentes", sob=True),
    "garrafa_long_neck": dict(olhos=(6, 9), boca=(6, 23), estilo="c", b="presa", sob=True),
    "pote_vidro":        dict(olhos=(9, 4), boca=(9, 17), estilo="g", b="dentes", sob=False),
    "frasco_perfume":    dict(olhos=(8, 7), boca=(8, 17), estilo="p", b="sorriso", sob=False),
    "casca_banana":      dict(olhos=(13, 4), boca=(13, 10), estilo="p", b="lingua", sob=True),
    "sabugo_milho":      dict(olhos=(18, 3), boca=(18, 9), estilo="p", b="dentes", sob=True),
    "casca_melancia":    dict(olhos=(14, 1), boca=(14, 8), estilo="p", b="dentes", sob=False),
    "coco_verde":        dict(olhos=(10, 8), boca=(10, 15), estilo="g", b="grito", sob=False),
    "bituca":            dict(olhos=(15, -6), boca=(15, 3), estilo="p", b="sorriso", sob=True, haste=True),
    "guardanapo_usado":  dict(olhos=(15, 5), boca=(14, 12), estilo="g", b="lingua", sob=False),
    "espelho":           dict(olhos=(9, 5), boca=(9, 13), estilo="g", b="grito", sob=False),
    "cupom_fiscal":      dict(olhos=(7, 6), boca=(7, 13), estilo="p", b="lingua", sob=True),
    "pacote_salgadinho": dict(olhos=(11, 3), boca=(11, 21), estilo="p", b="dentes", sob=True),
    "fralda_usada":      dict(olhos=(12, 4), boca=(12, 10), estilo="g", b="lingua", sob=False),
}

CHAO = 30        # linha dos pés
BASE_CORPO = 28  # última linha do corpo no quadro de apoio (as pernas aparecem embaixo)
ALT_MAX = 27     # objetos mais altos perdem linhas do meio (só o cupom fiscal)


def _sprite_real(id_):
    linhas, paleta, _ = residuos.SPRITES[id_]
    img = matriz_para_imagem(linhas, paleta)
    return img.crop(img.getbbox())


def _encurtar(img, alt):
    """Tira linhas do MEIO (as mais parecidas com a vizinha) até caber em alt.
    Só o cupom fiscal (30 px) precisa: perde linhas de texto repetidas."""
    while img.height > alt:
        px = img.load()
        meio = range(img.height // 3, 2 * img.height // 3)
        dif = lambda y: sum(sum(abs(a - b) for a, b in zip(px[x, y], px[x, y + 1])) for x in range(img.width))
        y = min(meio, key=dif)
        nova = Image.new("RGBA", (img.width, img.height - 1), TRANSP)
        nova.paste(img.crop((0, 0, img.width, y)), (0, 0))
        nova.paste(img.crop((0, y + 1, img.width, img.height)), (0, y))
        img = nova
    return img


def _olho(d, px, x, y, estilo, fase, olhar=1):
    """Um olho com contorno. x,y = canto superior esquerdo do branco.
    fase 2 = apertado (achatado no apoio). olhar = +1 pupila para a direita."""
    w, h = {"g": (3, 4), "p": (2, 3), "c": (4, 5)}[estilo]
    if fase == 2:
        h -= 1
        y += 1
    d.rectangle([x - 1, y - 1, x + w, y + h], fill=PERNA)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=OLHO)
    d.line([x, y + h - 1, x + w - 1, y + h - 1], fill=OLHO_SOMBRA)
    # pupila grande encostada no lado do olhar: dá direção e personalidade
    # (pupila de 1 px nos olhos comuns: sobra branco e o olhar fica "esperto")
    pw = 2 if estilo == "c" else 1
    pxx = x + w - pw if olhar > 0 else x
    d.rectangle([pxx, y + 1, pxx + pw - 1, y + h - 1], fill=PUPILA)
    if estilo == "c":
        px[pxx, y + 1] = OLHO  # brilho dentro da pupila do ciclope
    return w, h


def _rosto(img, cfg, ox, oy, fase):
    """Desenha olhos, sobrancelhas e boca no quadro (ox, oy = posição do sprite)."""
    d = ImageDraw.Draw(img)
    px = img.load()
    est = cfg["estilo"]
    cx, ey = cfg["olhos"]
    cx += ox
    ey += oy
    w = {"g": 3, "p": 2, "c": 4}[est]
    if cfg.get("haste"):
        # olhos em antenas: hastes finas do corpo até os olhos
        for sx in (cx - w - 1, cx + 1):
            d.line([sx + w // 2, ey + 4, sx + w // 2, ey + 7], fill=PERNA)
    if est == "c":
        xs = [cx - w // 2]
    else:
        xs = [cx - w - 1, cx + 1]   # 2 px de contorno entre os olhos
    for x in xs:
        _olho(d, px, x, ey, est, fase)
    if cfg.get("sob"):
        # sobrancelhas de travesso: descem para o meio do rosto
        for i, x in enumerate(xs):
            if est == "c":
                d.line([x - 1, ey - 3, x + w, ey - 2], fill=PERNA)
            elif i == 0:
                d.line([x - 1, ey - 3, x + w - 1, ey - 2], fill=PERNA)
            else:
                d.line([x, ey - 2, x + w, ey - 3], fill=PERNA)
    bx, by = cfg["boca"]
    bx += ox
    by += oy
    tipo = cfg["b"]
    abre = 0 if fase == 2 else 1   # no apoio achatado a boca fecha um pouco
    if tipo == "dentes":
        d.rectangle([bx - 3, by - 1, bx + 3, by + 1 + abre], fill=PERNA)
        d.rectangle([bx - 2, by, bx + 2, by + abre], fill=BOCA)
        for x in (bx - 2, bx, bx + 2):
            px[x, by] = DENTE
    elif tipo == "lingua":
        d.rectangle([bx - 3, by - 1, bx + 2, by + 1 + abre], fill=PERNA)
        d.rectangle([bx - 2, by, bx + 1, by + abre], fill=BOCA)
        d.rectangle([bx, by + abre, bx + 1, by + 2 + abre], fill=LINGUA)
        px[bx + 1, by + 2 + abre] = LINGUA_ESC
        px[bx + 2, by + 1 + abre] = PERNA
        px[bx + 2, by + 2 + abre] = PERNA
        px[bx - 1, by + 1 + abre] = PERNA
    elif tipo == "presa":
        d.line([bx - 2, by, bx + 2, by], fill=PERNA)
        px[bx - 3, by - 1] = PERNA
        px[bx + 3, by - 1] = PERNA
        px[bx + 1, by + 1] = DENTE
        px[bx + 1, by + 2] = OLHO_SOMBRA if abre else DENTE
    elif tipo == "sorriso":
        d.line([bx - 1, by + 1, bx + 1, by + 1], fill=PERNA)
        px[bx - 2, by] = PERNA
        px[bx + 2, by] = PERNA
    elif tipo == "grito":
        d.rectangle([bx - 2, by - 1, bx + 2, by + 2 + abre], fill=PERNA)
        d.rectangle([bx - 1, by, bx + 1, by + 1 + abre], fill=BOCA)
        px[bx, by + 1 + abre] = LINGUA


def _pernas(img, xs, topo, fase):
    """Perninhas finas com pezinho redondo. fase 1 levanta o pé esquerdo,
    fase 3 o direito (1 px acima do chão e 1 px para a frente)."""
    d = ImageDraw.Draw(img)
    for i, x in enumerate(xs):
        levantado = (fase == 1 and i == 0) or (fase == 3 and i == 1)
        chao = CHAO - (1 if levantado else 0)
        dx = 1 if levantado else 0
        d.line([x, topo, x + dx, chao - 1], fill=PERNA)
        d.line([x + 1, topo, x + 1 + dx, chao - 1], fill=PERNA)
        # pé: 4×2 com contorno, luz em cima, apontando para a frente (direita)
        d.rectangle([x - 2 + dx, chao - 2, x + 3 + dx, chao + 1], fill=PERNA)
        d.rectangle([x - 1 + dx, chao - 1, x + 2 + dx, chao], fill=PE)
        d.line([x - 1 + dx, chao - 1, x + 1 + dx, chao - 1], fill=PE_LUZ)


def _bracos(img, corpo_box, fase):
    """Bracinhos curtos nos lados do corpo, balançando ao contrário das pernas.
    Em q1/q3 um braço sobe (aceno travesso); em q0/q2 os dois ficam baixos."""
    x0, y0, x1, y1 = corpo_box
    meio = y0 + (y1 - y0) * 3 // 5
    d = ImageDraw.Draw(img)
    for lado, x in ((-1, x0), (1, x1)):
        sobe = (fase == 1 and lado == 1) or (fase == 3 and lado == -1)
        ponta_y = meio - 3 if sobe else meio + 2
        ponta_x = x + lado * 3
        d.line([x + lado * 0, meio, ponta_x, ponta_y], fill=PERNA)
        d.line([x + lado * 0, meio + 1, ponta_x, ponta_y + 1], fill=PERNA)
        # mãozinha: 2×2 clara
        d.rectangle([ponta_x - (1 if lado < 0 else 0), ponta_y - 1, ponta_x + (0 if lado < 0 else 1), ponta_y],
                    fill=PE_LUZ)


def _colunas_de_baixo(spr):
    """Colunas opacas nas 3 últimas linhas: é ali que as pernas encostam."""
    px = spr.load()
    cols = [x for x in range(spr.width) for y in range(spr.height - 3, spr.height) if px[x, y][3] > 0]
    return min(cols), max(cols)


def quadros(id_):
    spr = _encurtar(_sprite_real(id_), ALT_MAX)
    cfg = ROSTO[id_]
    w, h = spr.size
    ox = (32 - w) // 2
    c0, c1 = _colunas_de_baixo(spr)
    meio = ox + (c0 + c1) // 2
    abre = max(2, min(5, (c1 - c0) // 4))
    pernas_x = [meio - abre - 1, meio + abre - 1]
    saida = []
    for fase, dy in enumerate((0, -1, 1, -1)):
        q = Image.new("RGBA", (32, 32), TRANSP)
        # sombra encolhe quando o corpo sobe (vende o quique)
        q = sombra_elipse(q, 16, CHAO + 0.5, max(10, w * 0.75) - (2 if dy < 0 else 0), 4)
        oy = BASE_CORPO - h + 1 + dy
        if oy < 0:
            oy = 0
        _pernas(q, pernas_x, oy + h - 2, fase)
        if h >= 12 and id_ not in ("canudo", "bituca"):
            caixa = spr.getbbox()
            _bracos(q, (ox + caixa[0], oy, ox + caixa[2] - 1, oy + h - 1), fase)
        q.alpha_composite(spr, (ox, oy))
        _rosto(q, cfg, ox, oy, fase)
        saida.append(q)
    return saida


def quadro_dano(id_):
    """Golpe: silhueta branca, 2 px mais larga e 3 px mais baixa (achatada),
    olhos "> <". Mostrar por ~0,08 s no impacto."""
    spr = _encurtar(_sprite_real(id_), ALT_MAX)
    w, h = spr.size
    larg, alt = min(31, w + 2), max(6, h - 3)
    achatado = spr.resize((larg, alt), Image.NEAREST)
    px = achatado.load()
    for y in range(alt):
        for x in range(larg):
            r, g, b, a = px[x, y]
            if a:
                # contorno vira cinza-lilás claro, resto branco: lê como "flash"
                escuro = (r + g + b) < 300
                px[x, y] = hexcor("#c9c2dc") if escuro else (255, 255, 255, 255)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, CHAO + 0.5, max(10, larg * 0.8), 4)
    ox, oy = (32 - larg) // 2, CHAO - alt + 1
    q.alpha_composite(achatado, (ox, oy))
    d = ImageDraw.Draw(q)
    cx = 16
    ey = oy + max(2, alt // 3)
    for s in (-1, 1):  # olhos "> <" bem apertados
        x = cx + s * 4
        d.line([x - s * 1, ey, x + s * 1, ey + 1], fill=PERNA)
        d.line([x + s * 1, ey + 1, x - s * 1, ey + 2], fill=PERNA)
    d.line([cx - 1, ey + 4, cx + 1, ey + 4], fill=PERNA)
    return q


# ============================== EFEITOS ==============================

def puf_anim():
    """5 quadros 32×32: nuvem de "puf" quando o monstrinho vira objeto.
    Bolhas brancas que crescem e se desfazem + estrelinhas. Branco/cinza
    neutro (não entrega cor de lixeira; pode ser tingido se quiserem)."""
    rnd = random.Random(4)
    bolhas = [(rnd.uniform(0, 2 * math.pi), rnd.uniform(0.6, 1.0)) for _ in range(7)]
    raios = [3, 6, 8, 9, 9]
    dist = [2, 5, 8, 10, 12]
    quadros = []
    for k in range(5):
        q = Image.new("RGBA", (32, 32), TRANSP)
        d = ImageDraw.Draw(q)
        sumindo = k >= 3
        for ang, f in bolhas:
            r = raios[k] * f * (0.7 if k == 4 else 1)
            x = 16 + math.cos(ang) * dist[k] * f
            y = 17 + math.sin(ang) * dist[k] * f * 0.8
            if k == 4 and f < 0.75:
                continue
            d.ellipse([x - r - 1, y - r - 1, x + r + 1, y + r + 1], fill=hexcor("#8f88a8"))
        for ang, f in bolhas:
            r = raios[k] * f * (0.7 if k == 4 else 1)
            x = 16 + math.cos(ang) * dist[k] * f
            y = 17 + math.sin(ang) * dist[k] * f * 0.8
            if k == 4 and f < 0.75:
                continue
            d.ellipse([x - r, y - r, x + r, y + r], fill=hexcor("#e6e2f0"))
            d.ellipse([x - r, y - r, x + r * 0.4, y + r * 0.3], fill=hexcor("#ffffff"))
        if k == 0:  # clarão inicial
            d.ellipse([10, 11, 22, 23], fill=(255, 255, 255, 255))
        if sumindo:  # buracos na nuvem: ela se desfaz em fiapos (ruído com semente fixa)
            px = q.load()
            rb = random.Random(k)
            chance = 0.12 if k == 3 else 0.45
            for y in range(32):
                for x in range(32):
                    if px[x, y][3] and rb.random() < chance:
                        px[x, y] = TRANSP
        # estrelinhas que saltam para fora
        for i in range(4):
            a = i * math.pi / 2 + math.pi / 4
            rr = 6 + k * 3
            sx, sy = int(16 + math.cos(a) * rr), int(16 + math.sin(a) * rr)
            if 1 <= sx < 31 and 1 <= sy < 31 and k >= 1:
                q.putpixel((sx, sy), (255, 255, 255, 255))
                if k <= 3:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        q.putpixel((sx + dx, sy + dy), (255, 246, 200, 255))
        quadros.append(q)
    return quadros


def poeira_passo_anim():
    """4 quadros 16×16: nuvenzinha de areia que sobe atrás do pé e some."""
    quadros = []
    cores = [hexcor("#c8b48a"), hexcor("#e6d8b6"), hexcor("#f6eed8")]
    for k in range(4):
        q = Image.new("RGBA", (16, 16), TRANSP)
        d = ImageDraw.Draw(q)
        bolas = [(5 - k * 0.5, 11 - k, 2 + k * 0.6), (10 + k * 0.5, 11 - k * 0.7, 1.6 + k * 0.5),
                 (8, 9 - k * 1.2, 1.2 + k * 0.4)]
        alfa = [255, 230, 170, 90][k]
        for x, y, r in bolas:
            d.ellipse([x - r - 1, y - r - 1, x + r + 1, y + r + 1], fill=cores[0][:3] + (alfa,))
        for x, y, r in bolas:
            d.ellipse([x - r, y - r, x + r, y + r], fill=cores[1][:3] + (alfa,))
            d.point((int(x - r / 2), int(y - r / 2)), fill=cores[2][:3] + (alfa,))
        quadros.append(q)
    return quadros
