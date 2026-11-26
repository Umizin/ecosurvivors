"""Centraliza o desenho de cada ícone de item no quadro 16x16 (o PixelLab às vezes
deixa o objeto encostado num canto). Só move pixels; não redesenha nada.
Rodar: python docs/arte/scripts_lote4/centralizar_itens.py
"""
from pathlib import Path
from PIL import Image

PASTA = Path(__file__).resolve().parents[3] / "assets" / "itens"

for arq in sorted(PASTA.glob("*.png")):
    img = Image.open(arq).convert("RGBA")
    caixa = img.getbbox()
    if not caixa:
        continue
    obj = img.crop(caixa)
    novo = Image.new("RGBA", img.size, (0, 0, 0, 0))
    novo.paste(obj, ((img.width - obj.width) // 2, (img.height - obj.height) // 2))
    novo.save(arq)
    print(arq.name, caixa)
