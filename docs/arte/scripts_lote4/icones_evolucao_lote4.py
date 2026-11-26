"""Ícones 16x16 das 4 evoluções novas (Lote 4).

Pega a moldura dourada do ícone de evolução que já existe (furacao.png),
pinta o miolo 12x12 com o mesmo degradê azul-noite e encaixa o sprite
32x32 da evolução reduzido por "voto de cor" (cada pixel novo fica com a
cor mais comum do bloco de origem, para não borrar a pixel art).
Rodar: python docs/arte/scripts_lote4/icones_evolucao_lote4.py
"""
from collections import Counter
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parents[3]
EVOL = RAIZ / "assets" / "armas" / "evolucoes"
ICONES = RAIZ / "assets" / "ui" / "icones"
FONTES = Path(__file__).resolve().parent / "fontes"
HALO = (112, 104, 168)  # lilás claro: separa objetos escuros do fundo azul-noite
IDS = ["jet_ski", "bola_gigante", "ressaca", "trio_eletrico"]

FUNDO_TOPO = (58, 50, 104)   # mesmas cores do miolo de furacao.png
FUNDO_BASE = (21, 18, 42)
CONTORNO = (21, 18, 42)


def reduzir(img, tam):
    """Reduz por voto de cor, mantendo a proporção, para caber em tam x tam."""
    img = img.crop(img.getbbox())
    w, h = img.size
    esc = max(w, h) / tam
    nw, nh = max(1, round(w / esc)), max(1, round(h / esc))
    out = Image.new("RGBA", (nw, nh), (0, 0, 0, 0))
    for y in range(nh):
        for x in range(nw):
            x0, x1 = int(x * w / nw), max(int(x * w / nw) + 1, int((x + 1) * w / nw))
            y0, y1 = int(y * h / nh), max(int(y * h / nh) + 1, int((y + 1) * h / nh))
            cores = [img.getpixel((i, j)) for i in range(x0, x1) for j in range(y0, y1)]
            opacos = [c for c in cores if c[3] > 128]
            if len(opacos) * 2 >= len(cores):
                out.putpixel((x, y), Counter(opacos).most_common(1)[0][0])
    return out


def escuro(c):
    return c[3] > 0 and sum(c[:3]) < 200


def halo(spr):
    """Contorno de 1 px em lilás claro onde o objeto encosta no fundo (cabe nos 12 px:
    o objeto é reduzido para 12 e o halo só pinta pixels vazios do próprio quadro)."""
    out = spr.copy()
    w, h = spr.size
    for y in range(h):
        for x in range(w):
            if spr.getpixel((x, y))[3] == 0:
                viz = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                if any(0 <= i < w and 0 <= j < h and escuro(spr.getpixel((i, j))) for i, j in viz):
                    out.putpixel((x, y), (*HALO, 255))
    return out


def icone(nome):
    base = Image.open(ICONES / "furacao.png").convert("RGBA")
    for y in range(2, 14):
        f = (y - 2) / 11
        cor = tuple(round(FUNDO_TOPO[i] * (1 - f) + FUNDO_BASE[i] * f) for i in range(3))
        for x in range(2, 14):
            base.putpixel((x, y), (*cor, 255))
    # jet_ski e trio_eletrico: o sprite 32x32 virava borrão em 12 px, então
    # usamos uma versão 16x16 gerada só para o ícone (pasta fontes/).
    fonte = FONTES / f"icone_{nome}.png"
    if not fonte.exists():
        fonte = EVOL / f"{nome}.png"
    spr = reduzir(Image.open(fonte).convert("RGBA"), 12)
    if nome == "trio_eletrico":  # caixa de som preta sumia no fundo escuro
        spr = halo(spr)
    ox, oy = 2 + (12 - spr.width) // 2, 2 + (12 - spr.height) // 2
    base.alpha_composite(spr, (ox, oy))
    base.save(ICONES / f"{nome}.png")


if __name__ == "__main__":
    for n in IDS:
        icone(n)
        print("ok", n)
