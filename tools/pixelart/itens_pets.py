"""Itens do ecoponto (ESCOPO §5, Etapa 2, item 2g) e pets da fauna da lagoa
(item 2h).

Itens 16×16 (matriz + contorno, padrão dos ícones): chinelo, protetor solar,
garrafinha reutilizável, boné, óculos de sol, luva de coleta, sacola
retornável (de pano) e apito.

Pets 32×32, 4 quadros andando para a DIREITA (tira 128×32) + retrato 32×32:
capivara, garça (garça-branca), caranguejo (guaiamum/maria-farinha estilizado,
laranja-coral) e tartaruga. Fofos: olho grande com brilho, proporção de filhote.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-24.
"""
from PIL import Image, ImageDraw
from base import R, rampa, hexcor, matriz_para_imagem, sombra_elipse, TRANSP

ESC = hexcor("#2a1c2e")
M = lambda r, modo: ("m", r, modo)
T = lambda r, i: ("t", r, i)
C = lambda h: ("c", h)

R["capivara"] = rampa("#3a2414", "#7a5232", "#9c6e44", "#bc8e5e", "#d8b080")
R["garca"] = rampa("#5a6270", "#c9d1dc", "#eef2f6", "#ffffff", "#ffffff")
R["carangueijo"] = rampa("#5a1e0e", "#c0502a", "#e0703a", "#f29a5a", "#ffc890")
R["casco"] = rampa("#1e3a1a", "#3e6a2e", "#5a8a3a", "#82b25a", "#b4dc86")
R["pele_tart"] = rampa("#2e4a24", "#6a9a4a", "#8abc62", "#acd884", "#d2f0b0")


def _icone(linhas, pal):
    s = matriz_para_imagem(linhas, pal, contorno=ESC)
    s = s.crop(s.getbbox())
    q = Image.new("RGBA", (16, 16), TRANSP)
    q.alpha_composite(s, ((16 - s.width) // 2, (16 - s.height) // 2))
    return q


# ================================ ITENS ================================
ITENS = {
    "chinelo": ([  # par de chinelos de dedo vistos de cima
        ".ccc...ccc..",
        "cCCCc.cCCCc.",
        "cCtCc.cCtCc.",
        "ctCtc.ctCtc.",
        "tCCCt.tCCCt.",
        "cCCCc.cCCCc.",
        "cCCCc.cCCCc.",
        "cCCCc.cCCCc.",
        "cCCCc.cCCCc.",
        ".ccc...ccc..",
    ], {"c": C("#2f9e9a"), "C": C("#62cbbf"), "t": C("#f6f2ea")}),
    "protetor_solar": ([  # bisnaga com sol
        "..kkkk..",
        "..kKKk..",
        ".wwwwww.",
        ".wWWWWw.",
        ".wWssWw.",
        ".wsSSsw.",
        ".wWssWw.",
        ".wWWWWw.",
        ".wooooW.",
        ".wWWWWw.",
        "..wWWw..",
    ], {"k": C("#ee7a24"), "K": C("#ffa64a"), "w": C("#d6dbe2"), "W": C("#ffffff"),
        "s": C("#ffb03a"), "S": C("#ffd870"), "o": C("#ee7468")}),
    "garrafinha": ([  # garrafa de inox reutilizável
        "..kk..",
        ".kKKk.",
        ".aaaa.",
        "aAAaaa",
        "aAgaaa",
        "aAgaaa",
        "aAgaaa",
        "aAaaaa",
        "aAaaaa",
        ".aaaa.",
    ], {"k": C("#3a2a2a"), "K": C("#6a5a5a"), "a": C("#7fb8c8"), "A": C("#c2e6ee"), "g": C("#2fb5a8")}),
    "bone": ([
        "...KKKKK...",
        ".KKkkKKKKq.",
        "KKkKKKKKKqq",
        "KkKKKKKKKqq",
        "bbbbbbbbbbbbb",
        ".bbbbbbbbbbb.",
    ], {"K": C("#c84238"), "k": C("#e8705a"), "q": C("#8a2a24"), "b": C("#f6f2ea")}),
    "oculos_sol": ([
        "f..........f",
        "ffffffffffff",
        "fLLLff.fLLLf",
        "fLlLLf.fLlLf",
        "fLLLLf.fLLLf",
        ".fff....fff.",
    ], {"f": C("#3a2a4a"), "L": C("#2a3a6a"), "l": C("#8cc0e6")}),
    "luva": ([
        ".g.g.g...",
        "gGgGgGg..",
        "gGgGgGg..",
        "gGGGGGg.g",
        "gGGGGGggG",
        "gGGGGGGGg",
        "gGGGGGGg.",
        ".gGGGGg..",
        ".rrrrrr..",
        ".RRRRRR..",
    ], {"g": C("#b8862a"), "G": C("#e2b05a"), "r": C("#2f6fb8"), "R": C("#5a96d8")}),
    "sacola_retornavel": ([  # ecobag de pano cru com folhinha
        "..a....a..",
        ".a.a..a.a.",
        ".a.a..a.a.",
        "PPPPPPPPPP",
        "PpppppppPP",
        "PppplpppPP",
        "PpplLlppPP",
        "PppplpppPP",
        "PpppppppPP",
        "PPPPPPPPPP",
    ], {"a": C("#a8865a"), "P": C("#d8c8a0"), "p": C("#efe4c8"), "l": C("#5a9a4a"), "L": C("#86c46a")}),
    "apito": ([
        "c.........",
        ".c........",
        "..c.......",
        "...AAAAAa.",
        "..AaaaaaAA",
        ".AaAAAaaA.",
        ".AaAkAaA..",
        ".AaaAaaA..",
        "..AAAAA...",
    ], {"c": C("#ee7a24"), "A": C("#8c96a6"), "a": C("#dce3eb"), "k": C("#3a3a44")}),
}


def item(id_):
    return _icone(*ITENS[id_])


# ================================= PETS =================================
# Cada pet: corpo (linhas comuns) + 4 variações das linhas de baixo (pernas).

CAPIVARA_CORPO = [
    "..............ee......",
    ".............eEe......",
    "....BBBBBBBBBBBBBB....",
    "..BBBBBBBBBBBBBBBBBB..",
    ".BBBBBBBBBBBBBBBkwBBB.",
    ".BBBBBBBBBBBBBBBkkBBBB",
    "BBBBBBBBBBBBBBBBBBBBnn",
    "BBBBBBBBBBBBBBBBBBBBBn",
    ".BBBBBBBBBBBBBBBBBBBB.",
    "..BBBBBBBBBBBBBBBBBB..",
    "...BBBBBBBBBBBBBBBB...",
]
CAPIVARA_PERNAS = [
    ["...LL.LL......LL.LL...", "...LL.LL......LL.LL...", "...pp.pp......pp.pp..."],
    ["..LL...LL....LL...LL..", "..LL...LL....LL....LL.", "..pp...pp....pp....pp."],
    ["...LL.LL......LL.LL...", "...LL.LL......LL.LL...", "...pp.pp......pp.pp..."],
    ["....LLLL......LLLL....", "....LL.LL......LLLL...", "....pp.pp......pppp..."],
]
PAL_CAPIVARA = {"B": M("capivara", "esfera"), "e": T("capivara", 1), "E": T("capivara", 0),
                "k": C("#1c1424"), "w": C("#ffffff"), "n": T("capivara", 0),
                "L": T("capivara", 1), "p": T("capivara", 0)}

GARCA_CORPO = [
    "..............WWW....",
    ".............WWkWyyyy",
    ".............WWWW....",
    "..............WW.....",
    "..............WW.....",
    ".............WW......",
    "............WW.......",
    "............WW.......",
    "....WWWWWWWWWW.......",
    "..WWWWWWWWWWWW.......",
    "WWWWWWWWWWWWW........",
    ".WWWWWWWWWWWW........",
    "...WWWWWWWWW.........",
]
GARCA_PERNAS = [
    ["......l.l........", "......l.l........", "......l.l........", "......l.l........", ".....ff.ff......."],
    [".....l...l.......", ".....l...l.......", "....l.....l......", "....l.....l......", "...ff.....ff....."],
    ["......l.l........", "......l.l........", "......l.l........", "......l.l........", ".....ff.ff......."],
    ["......ll.........", "......ll.........", "......l.l........", ".....l...l.......", "....ff...ff......"],
]
PAL_GARCA = {"W": M("garca", "esfera"), "k": C("#1c1424"), "y": C("#f2c23a"),
             "l": C("#2a2a30"), "f": C("#2a2a30")}

CARANG_CORPO = [
    "..cc..........cc..",
    ".cCCc........cCCc.",
    ".cCC..........CCc.",
    "..c.ww......ww.c..",
    "...wkw......wkw...",
    "....w.CCCCCC.w....",
    "...CCCCCCCCCCCC...",
    "..CCCCCCCCCCCCCC..",
    "..CCCmCCCCCCmCCC..",
    "...CCCCCCCCCCCC...",
]
CARANG_PERNAS = [
    [".L.L.L......L.L.L.", "L.L.L........L.L.L"],
    ["L.L.L........L.L.L", ".L.L.L......L.L.L."],
    [".L.L.L......L.L.L.", "L.L.L........L.L.L"],
    ["..L.L.L....L.L.L..", ".L.L.L......L.L.L."],
]
PAL_CARANG = {"c": T("carangueijo", 1), "C": M("carangueijo", "esfera"), "w": C("#ffffff"),
              "k": C("#1c1424"), "m": T("carangueijo", 1), "L": T("carangueijo", 1)}

TART_CORPO = [
    "......ssssss..........",
    "....ssSSsSSss.........",
    "...sSSssSSssSs....hhh.",
    "..sSSsSSsSSsSSs..hhhhh",
    "..sSsSSsSSsSSsSs.hhkwh",
    ".ssSSsSSsSSsSSss.hhhhh",
    ".bbbbbbbbbbbbbbbhhhhm.",
    "..bbbbbbbbbbbbbb.hhh..",
]
TART_PERNAS = [
    ["..hhh.......hhh.......", "..hh........hh........"],
    [".hhh.........hhh......", ".hh...........hh......"],
    ["..hhh.......hhh.......", "..hh........hh........"],
    ["...hhh.....hhh........", "....hh.....hh........."],
]
PAL_TART = {"s": T("casco", 1), "S": M("casco", "esfera"), "b": C("#e8d6a0"),
            "h": M("pele_tart", "esfera"), "k": C("#1c1424"), "w": C("#ffffff"), "m": C("#2e4a24")}

PETS = {
    "capivara": (CAPIVARA_CORPO, CAPIVARA_PERNAS, PAL_CAPIVARA, [0, -1, 0, -1]),
    "garca": (GARCA_CORPO, GARCA_PERNAS, PAL_GARCA, [0, 0, 0, -1]),
    "caranguejo": (CARANG_CORPO, CARANG_PERNAS, PAL_CARANG, [0, -1, 0, -1]),
    "tartaruga": (TART_CORPO, TART_PERNAS, PAL_TART, [0, 0, 0, 0]),
}


def _quadro_pet(id_, k):
    corpo, pernas, pal, bob = PETS[id_]
    larg = max(len(l) for l in corpo + pernas[k])
    linhas = [l.ljust(larg, ".") for l in corpo] + [l.ljust(larg, ".") for l in pernas[k]]
    # pernas finas da garça sem contorno (com contorno ficariam grossas demais)
    sem = ("l", "f") if id_ == "garca" else ()
    s = matriz_para_imagem(linhas, pal, contorno=ESC, sem_contorno=sem)
    q = Image.new("RGBA", (32, 32), TRANSP)
    q = sombra_elipse(q, 16, 29, min(26, s.width), 4)
    q.alpha_composite(s, ((32 - s.width) // 2, 31 - s.height + bob[k]))
    return q


def pet_anim(id_):
    return [_quadro_pet(id_, k) for k in range(4)]


FUNDO_PET = {"capivara": "#cfe3a8", "garca": "#a8dcef", "caranguejo": "#f8d4b0", "tartaruga": "#b8e6d4"}


def pet_retrato(id_):
    q = Image.new("RGBA", (32, 32), TRANSP)
    d = ImageDraw.Draw(q)
    d.rounded_rectangle([0, 0, 31, 31], 5, fill=hexcor("#3b2f4a"))
    d.rounded_rectangle([1, 1, 30, 30], 4, fill=hexcor(FUNDO_PET[id_]))
    d.line([4, 2, 27, 2], fill=(255, 255, 255, 140))
    p = _quadro_pet(id_, 0)
    caixa = p.getbbox()
    p = p.crop(caixa)
    # enquadra no meio; bichos maiores que a moldura são cortados embaixo
    q.alpha_composite(p.crop((0, 0, min(30, p.width), min(30, p.height))),
                      ((32 - min(30, p.width)) // 2, max(1, (32 - p.height) // 2 + 2)))
    d.rounded_rectangle([0, 0, 31, 31], 5, outline=hexcor("#3b2f4a"))
    return q
