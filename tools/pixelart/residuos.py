"""Os 26 resíduos de dados/residuos.json como pixel art 32×32.

Cada item: matriz de caracteres (1 caractere = 1 pixel, '.' = transparente)
+ paleta. O contorno de 1 px e a sombra no chão são automáticos (base.py).

Regra de arte (ESCOPO §6 e regra do jogo sério): cada objeto usa as cores REAIS
dele, nunca a cor da lixeira como cor dominante. Ex.: a garrafa PET é
transparente-azulada com rótulo de água, não vermelha; a lata é roxa (refri de
uva), não amarela. Reconhecer o material pela forma é o que o jogador treina.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
from base import R, rampa

M = lambda rampa, modo: ("m", rampa, modo)
T = lambda rampa, i: ("t", rampa, i)
A = lambda h, a: ("a", h, a)
C = lambda h: ("c", h)

SPRITES = {}

# palha do milho (rampa nova da revisão de 2026-11-19)
R["palha"] = rampa("#4a5424", "#93a253", "#b9c47c", "#dbe0a6", "#f3f4d6")


def item(id_, sombra="elipse"):
    def reg(f):
        linhas, paleta = f()
        SPRITES[id_] = (linhas, paleta, sombra)
        return f
    return reg


# ============================== PAPEL (azul) ==============================

@item("jornal", sombra="deslocada")
def _():
    return [
        "JJJJJJJJJJJJJJJJJJJJJJJJJJ",
        "JJTTJTJTTJTTJJTJTTJTTJTJJJ",
        "JJTJJTJTJJTJTJTJTJJTJJTJJJ",
        "JJJJJJJJJJJJJJJJJJJJJJJJJJ",
        "JkkkkkkkkkkkkJJJggggggggJJ",
        "JJJJJJJJJJJJJJJJgfgfgfgfJJ",
        "JttttJttttttJJJJfgfgfgfgJJ",
        "JJJJJJJJJJJJJJJJgfgfgfgfJJ",
        "JttttJttttttJJJJfgfgfgfgJJ",
        "JJJJJJJJJJJJJJJJJJJJJJJJJJ",
        "dddddddddddddddddddddddddd",
        "JttttJttttttJJtttttJttttJJ",
        "JJJJJJJJJJJJJJJJJJJJJJJJJJ",
        "JttttJttttttJJtttttJttttJJ",
        "JJJJJJJJJJJJJJJJJJJJJJJJJJ",
        "JttttJttttttJJtttttJttcccc",
        "JJJJJJJJJJJJJJJJJJJJJJccc.",
        "JttttJttttttJJtttttJcc....",
        "JJJJJJJJJJJJJJJJJJJJc.....",
    ], {
        "J": M("jornal", "plano"), "T": T("tinta", 0), "k": T("tinta", 1),
        "t": T("tinta", 3), "g": T("tinta", 3), "f": T("jornal", 1),
        "d": T("jornal", 1), "c": T("jornal", 4),
    }


@item("caixa_papelao")
def _():
    topo = "TTTTTTTTtttTTTTTTT"
    frente = "FFFFFFFFFFFFFFFFFF"
    fita_f = "FFFFFFFFfffFFFFFFF"
    return [
        "......" + topo,
        "....." + topo + "S",
        "...." + topo + "SS",
        "..." + topo + "SSS",
        ".." + topo + "SSSS",
        "." + topo + "SSSSS",
        "hhhhhhhhuuuhhhhhhh" + "SSSSSS",
        fita_f + "SSSSSS",
        fita_f + "SSSSSS",
        "FFFFFFFFfffFLLLLFF" + "SSSSSS",
        "FFFFFFFFfffFLnnLFF" + "SSSSSS",
        "FFFFFFFFfffFLLLLFF" + "SSSSSS",
        "FFkFFFkFFFFFFFFFFF" + "SSSSSS",
        "FkkkFkkkFFFFFFFFFF" + "SSSSSS",
        "FFkFFFkFFFFFFFFFFF" + "SSSSSS",
        "FFkFFFkFFFFFFFFFFF" + "SSSSSS",
        "FkkkkkkkFFFFFFFFFF" + "SSSSS",
        frente + "SSSS",
        frente + "SSS",
        frente + "SS",
        "BBBBBBBBBBBBBBBBBB" + "S",
    ], {
        "T": T("papelao", 3), "t": T("fita", 3), "u": T("fita", 4),
        "h": T("papelao", 4), "F": T("papelao", 2), "f": T("fita", 2),
        "S": T("papelao", 1), "k": T("papelao", 0), "L": T("branco", 3),
        "n": T("cinza", 2), "B": T("papelao", 1),
    }


@item("panfleto", sombra="deslocada")
def _():
    return [
        "MMMMMMMMMMMMMMMMMM",
        "MwwwMwMwMwwMwwwMMM",
        "MwMwMwMwMwMMwMwMMM",
        "MwwwMwwwMwwMwwwMMM",
        "MMMMMMMMMMMMMMMMMM",
        "PPPPPPPPPPPPPPPPPP",
        "PAAAAAAAAAAAAAyyAP",
        "PAAAAAAAAAAAAyyyyP",
        "PAAAAAAAAAAAAAyyAP",
        "PAAAAAAAAAAAAAAAAP",
        "PTTTTTTTTTTTTTTTTP",
        "PTTtTTTTTTTtTTTTTP",
        "PssssssssssssssssP",
        "PPPPPPPPPPPPPPPPPP",
        "PkkkkkkkkkkkkPPPPP",
        "PPPPPPPPPPPPPPPPPP",
        "PlllllllPllllllllP",
        "PPPPPPPPPPPPPPPPPP",
        "PllllllPlllllllPPP",
        "PPPPPPPPPPPPPPPPPP",
        "MMMMMMMMMMMMMMbbbb",
        "MMMMMMMMMMMMMMbbb.",
        "MMMMMMMMMMMMMMbb..",
    ], {
        "M": T("magenta", 2), "w": T("branco", 4), "P": M("branco", "plano"),
        "A": T("azul_claro", 3), "y": T("banana", 3), "T": T("teal", 3),
        "t": T("branco", 4), "s": T("banana_int", 2), "k": T("magenta", 1),
        "l": T("cinza", 3), "b": T("branco", 1),
    }


@item("revista", sombra="deslocada")
def _():
    return [
        "sMMMMMMMMMMMMMMMMMp",
        "sMwwMwwMwMwwMwwMMMp",
        "sMwMMwMMwMwMMwMwMMp",
        "sMwwMwwMwMwwMwwMMMp",
        "sMMMMMMMMMMMMMMMMMp",
        "sCCCCCCCCCCCCCCCCCp",
        "sCCCCCCHHHHHCCCCCCp",
        "sCCCCCHHHHHHHCCCCCp",
        "sCCCCCHSSSSSHCCCCCp",
        "sCkkCCHSeSSeSCCCCCp",
        "sCCCCCHSSSSSHCCCCCp",
        "sCkkkCCSSmSSCCCCCCp",
        "sCCCCCCCSSSCCCCCCCp",
        "sCkkCCCOOOOOOCCCCCp",
        "sCCCCCOOOOOOOOCCCCp",
        "sCCCCOOOOOOOOOOCCCp",
        "sCCCCOOOOOOOOOOCCCp",
        "sYYYYYYYYYYYYYYYYYp",
        "sYnnnnYnnnnnYnnnYYp",
        "sYYYYYYYYYYYYYYYYYp",
        "spppppppppppppppppp",
        ".ppppppppppppppppp.",
    ], {
        "s": T("magenta", 1), "M": T("magenta", 2), "w": T("branco", 4),
        "C": T("teal", 3), "H": T("marrom_esc", 1), "S": T("pele", 3),
        "e": T("marrom_esc", 0), "m": T("pele", 1), "O": T("banana", 2),
        "k": T("branco", 3), "Y": T("branco", 3), "n": T("tinta", 3),
        "p": T("branco", 1),
    }


# ============================ PLÁSTICO (vermelho) ============================

@item("garrafa_pet")
def _():
    return [
        "....CCCC....",
        "...CCCCCC...",
        "...ccccccc..",
        "...CCCCCC...",
        "....nnnn....",
        "....PPPP....",
        "....PPPP....",
        "...PPPPPP...",
        "..PPPPPPPP..",
        ".PPPPPPPPPP.",
        ".PPPPPPPPPP.",
        ".rrrrrrrrrr.",
        ".PPPPPPPPPP.",
        ".LLLLLLLLLL.",
        ".LLLLLLLLLL.",
        ".WWWWWWWWWW.",
        ".LLLbbbbLLL.",
        ".LLLLLLLLLL.",
        ".PPPPPPPPPP.",
        ".rrrrrrrrrr.",
        ".PPPPPPPPPP.",
        ".PPPPPPPPPP.",
        ".rrrrrrrrrr.",
        ".PPPPPPPPPP.",
        "..PPPPPPPP..",
        "..PP.PP.PP..",
    ], {
        "C": M("tampa_azul", "cilb"), "c": T("tampa_azul", 1), "n": T("pet", 1),
        "P": M("pet", "cilb"), "r": T("pet", 1), "L": M("rotulo_agua", "cil"),
        "W": M("branco", "cil"), "b": T("tampa_azul", 2),
    }


@item("copo_plastico")
def _():
    return [
        "...RRRRRRRRRR...",
        ".RRiiiiiiiiiiRR.",
        "RiiiiiiiiiiiiiiR",
        "RRjjjjjjjjjjjjRR",
        "CRRRjjjjjjjjRRRC",
        "CCCCRRRRRRRRCCCC",
        ".CCCCCCCCCCCCCC.",
        ".gggggggggggggg.",
        ".CCCCCCCCCCCCCC.",
        ".gggggggggggggg.",
        "..CCCCCCCCCCCC..",
        "..CCCCCCCCCCCC..",
        "..CCCCCCCCCCCC..",
        "..CCCCCCCCCCCC..",
        "...CCCCCCCCCC...",
        "...CCCCCCCCCC...",
        "...CCCCCCCCCC...",
        "...BBBBBBBBBB...",
    ], {
        "R": T("branco", 4), "i": T("copo", 1), "j": T("copo", 2),
        "C": M("copo", "cilb"), "g": T("copo", 1), "B": T("copo", 1),
    }


@item("sacola_plastica")
def _():
    # Revisado 2026-11-19: antes era uma mancha branca parecida com o guardanapo.
    # Agora: em pé, com as DUAS ALÇAS em laço, vincos laterais (sanfona da sacola),
    # reflexos brancos de plástico e corpo translúcido (a areia aparece através).
    return [
        "...hhhh.......hhhh...",
        "..hh..hh.....hh..hh..",
        "..h....h.....h....h..",
        "..h....h.....h....h..",
        "..hw..wh.....hw..sh..",
        "..Sw..wSSSSSSSw..sS..",
        "..SwSSwSSSSSSSwSSsS..",
        ".SSwSSSSSSSSSSSSSssS.",
        ".SzwSSSSSSSSSSSSSszS.",
        ".SzwSSSSSllllSSSSszS.",
        "SSzwSSSSlLLLLlSSSszSS",
        "SSzwSSSSlLooLlSSSszSS",
        "SSzSwSSSlLLLLlSSSszSS",
        "SSzSwSSSSllllSSSSszSs",
        "SSzSwSSSSSSSSSSSsszSs",
        "SSzSSwSSSSSSSSSSsszSs",
        "SSzSSwSSSSSSSSSSsszss",
        ".SzSSSSSSSSSSSSssszs.",
        ".SSzSSSwSSSSSSssszss.",
        "..SSSSSSSSSSSSsssss..",
        "...SSSSSzzSSSzsssS...",
    ], {
        "h": A("#e3eaf0", 235), "S": A("#eef3f7", 200), "s": A("#c8d3dd", 215),
        "w": A("#ffffff", 250), "z": A("#a9b8c6", 225),
        "L": T("teal", 3), "l": T("teal", 2), "o": T("branco", 4),
    }


def _matriz_canudo():
    """Canudo listrado na diagonal com a dobra sanfonada no alto.
    Montado por fórmula porque é uma linha de 3 px de espessura: escrever à mão
    erraria a diagonal. Listras perpendiculares ao canudo: dependem de (x - y)."""
    w, h = 24, 22
    g = [["."] * w for _ in range(h)]
    for y in range(6, h):
        x0 = (h - 1) - y
        for k in range(3):
            listra = ((x0 + k - y) // 3) % 2
            g[y][x0 + k] = ("wWv" if listra else "aAb")[k]
    # dobra sanfonada (anéis) e ponta curta virada para a direita
    for y, x0, s in ((5, 15, "kKkK"), (4, 16, "KkKkW"), (3, 18, "wWWW"), (2, 19, "wwW")):
        for i, c in enumerate(s):
            g[y][x0 + i] = c
    return ["".join(l) for l in g]


@item("canudo", sombra="deslocada")
def _():
    return _matriz_canudo(), {
        "w": T("branco", 4), "W": T("branco", 2), "v": T("branco", 1),
        "a": T("teal", 4), "A": T("teal", 3), "b": T("teal", 2),
        "k": T("branco", 1), "K": T("branco", 3),
    }


@item("copo_isopor")
def _():
    return [
        "...RRRRRRRRRR...",
        ".RRrrrrrrrrrrRR.",
        "RRiiiiiiiiiiiiRR",
        "RijjjjjjjjjjjjiR",
        "RRRjjjjjjjjjjRRR",
        "CRRRRRRRRRRRRRRC",
        "CCCCCCCCCCCCCCCC",
        ".CCoCCCCCoCCCCC.",
        ".CCCCCoCCCCCCoC.",
        ".CoCCCCCCCoCCCC.",
        ".CCCCoCCCCCCCCC.",
        "..CCCCCCCoCCoC..",
        "..CoCCCCCCCCCC..",
        "..CCCCoCCCCCCC..",
        "..CCCCCCCCoCCC..",
        "...CCoCCCCCCC...",
        "...CCCCCCoCCC...",
        "...CCCCCCCCCC...",
        "...CCCoCCCCCC...",
        "....CCCCCCCC....",
    ], {
        "R": T("isopor", 4), "r": T("isopor", 3), "i": T("isopor", 1),
        "j": T("isopor", 2), "C": M("isopor", "cil"), "o": T("isopor", 1),
    }


# ============================== METAL (amarelo) ==============================

@item("lata_refri")
def _():
    return [
        "...aaaaaaaa...",
        ".aaAAAAAAAAaa.",
        "aAAAAAttAAAAAa",
        "aAAAAAtoAAAAAa",
        ".aaAAAAAAAAaa.",
        "..mmmmmmmmmm..",
        ".mmmmmmmmmmmm.",
        "PPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPP",
        "PWWWPPPPPPPPPP",
        "PPPWWWPPPPPPPP",
        "PPPPPWWWPPPWWW",
        "PPPPPPPWWWWWPP",
        "PPPPPPPPdPPPPP",
        "PPPPPPPdDPPPPP",
        "PPPPPPdDPPPPPP",
        "PPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPP",
        ".mmmmmmmmmmmm.",
        "..mmmmmmmmmm..",
    ], {
        "a": T("aluminio", 3), "A": T("aluminio", 2), "t": T("aluminio", 4),
        "o": T("aluminio", 0), "m": M("aluminio", "cilb"), "P": M("roxo", "cilb"),
        "W": M("branco", "cil"), "d": T("roxo", 0), "D": T("roxo", 4),
    }


@item("marmita_aluminio")
def _():
    fundo = "Rijbbbbbbbbbbbbbbbbjir"
    return [
        "rRrRrRrRrRrRrRrRrRrRrR",
        "RiiiiiiiiiiiiiiiiiiiiR",
        fundo,
        "Rijbbbbfbbbbbbbbbbbjir",
        "rijbbbbbfbbbbbbfbbbjiR",
        "Rijbbbbbbfbbbbfbbbbjir",
        "rijbbbbbbbbbbbbbbbbjiR",
        "RRjjjjjjjjjjjjjjjjjjRr",
        "rRrRrRrRrRrRrRrRrRrRrR",
        ".FFFFFFFFFFFFFFFFFFFF.",
        ".FkFFFkFFFFkFFFFkFFFF.",
        "..FFFFFFFFFFFFFFFFFF..",
        "..FFkFFFFkFFFFkFFFkF..",
        "...FFFFFFFFFFFFFFFF...",
    ], {
        "r": T("aluminio", 4), "R": T("aluminio", 3), "i": T("aluminio", 1),
        "j": T("aluminio", 2), "b": T("aluminio", 3), "f": T("aluminio", 4),
        "F": M("aluminio", "cil"), "k": T("aluminio", 1),
    }


def _matriz_tampinha():
    """Por fórmula: topo = elipse; saia = faixa entre o topo e a mesma elipse
    deslocada para baixo; pregas de 2 px alternando claro/escuro; a última
    linha vira dentes (é a "coroa" que identifica a tampinha de garrafa)."""
    w, h = 18, 13
    cx, rx, ry, cy, alt = 8.5, 8.6, 3.4, 3.4, 5
    g = [["."] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            dx = (x - cx) / rx
            if abs(dx) > 1:
                continue
            meia = ry * (1 - dx * dx) ** 0.5
            if abs(y - cy) <= meia:
                e = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                if e > 0.70:
                    g[y][x] = "r"                        # aro de metal
                elif e < 0.10:
                    g[y][x] = "o"                        # marca no centro
                else:
                    g[y][x] = "T" if (y < cy or x < cx - 2) else "b"   # tinta (luz/sombra)
            elif cy <= y <= cy + meia + alt:
                prega = (x // 2) % 2
                if y >= int(cy + meia + alt):
                    if prega:
                        continue                         # vão entre os dentes
                    g[y][x] = "g"
                else:
                    g[y][x] = "F" if prega == 0 else "f"
    return ["".join(l) for l in g]


@item("tampinha_metal")
def _():
    # Revisado 2026-11-19: antes parecia um botão redondo. Agora é a tampinha de
    # garrafa (coroa) em 3/4: topo pintado de laranja (não é cor de lixeira),
    # aro de metal e saia com as pregas e os dentes da coroa.
    return _matriz_tampinha(), {
        "r": T("aluminio", 4), "T": T("laranja", 3), "b": T("laranja", 2),
        "o": T("branco", 4), "F": T("aluminio", 3), "f": T("aluminio", 1), "g": T("aluminio", 2),
    }


@item("papel_aluminio")
def _():
    return [
        "......FFFF......",
        "...FFFFFFFFF....",
        "..FFeeFFkFFFF...",
        ".FFeFFFFkFFFFF..",
        ".FeFFkkFFFeeFFF.",
        "FFFFkFFFFeFFkFFF",
        "FFeFFFFFkFFFkFFF",
        "FFFeekFFkFFFFFFF",
        "FFFFkFFFFeekFFF.",
        ".FkFFFFeFFFkFFFF",
        ".FFkFFeFFFFkFFF.",
        "..FFFeFFkkFFFF..",
        "...FFFFFFFkFF...",
        ".....FFFFFF.....",
    ], {
        "F": M("aluminio", "esfera"), "e": T("aluminio", 4), "k": T("aluminio", 1),
    }


# =============================== VIDRO (verde) ===============================

@item("garrafa_long_neck")
def _():
    return [
        "...cccc...",
        "..cCCCCc..",
        "...ffff...",
        "...ffff...",
        "...GGGG...",
        "...GGGG...",
        "...GGGG...",
        "...GGGG...",
        "...GGGG...",
        "..GGGGGG..",
        ".GGGGGGGG.",
        "GGGGGGGGGG",
        "GGGGGGGGGG",
        "LLLLLLLLLL",
        "LLLkkkkLLL",
        "LLkkwwkkLL",
        "LLLkkkkLLL",
        "LLLLLLLLLL",
        "LLnnnnnnLL",
        "LLLLLLLLLL",
        "GGGGGGGGGG",
        "GGGGGGGGGG",
        "GGGGGGGGGG",
        "GGGGGGGGGG",
        "GGGGGGGGGG",
        ".GGGGGGGG.",
    ], {
        "c": M("aluminio", "cilb"), "C": M("aluminio", "cil"), "f": M("fita", "cil"),
        "G": M("ambar", "cilb"), "L": M("jornal", "cil"), "k": T("tampa_azul", 1),
        "w": T("branco", 4), "n": T("tinta", 3),
    }


@item("pote_vidro")
def _():
    return [
        "..llllllllllll..",
        ".lLLLLLLLLLLLLl.",
        ".TTTTTTTTTTTTTT.",
        ".TtTtTtTtTtTtTT.",
        "..nnnnnnnnnnnn..",
        ".VVVVVVVVVVVVVV.",
        "VVVVVVVVVVVVVVVV",
        "VVVVVVVVVVVVVhVV",
        "VVVVVVVVVVVVVhVV",
        "KKKKKKKKKKKKKKKK",
        "KKkkkkkkkkkkkKKK",
        "KKKKKKKKKKKKKKKK",
        "KKKkkkkkkkKKKKKK",
        "KKKKKKKKKKKKKKKK",
        "VVVVVVVVVVVVVhVV",
        "VVVVVVVVVVVVVhVV",
        "VVVVVVVVVVVVVVVV",
        "VVVVVVVVVVVVVVVV",
        ".BBBBBBBBBBBBBB.",
        "..BBBBBBBBBBBB..",
    ], {
        "l": T("tinta", 3), "L": T("tinta", 4), "T": M("tinta", "cilb"),
        "t": T("tinta", 1), "n": T("vidro", 1), "V": M("vidro", "cilb"),
        "h": T("vidro", 4), "K": M("papelao", "cil"), "k": T("papelao", 0),
        "B": T("vidro", 1),
    }


@item("frasco_perfume")
def _():
    return [
        "....DDDDDD....",
        "....DDDDDD....",
        "....DDDDDD....",
        "....dddddd....",
        ".....ssss.....",
        "....ssssss....",
        "..gggggggggg..",
        ".gggggggggggg.",
        "ggppppppppppgg",
        "ggPPPPPPPPPPgg",
        "ggPhPPPPPPPPgg",
        "ggPPhPPPPPPPgg",
        "ggPPPhPPPPPPgg",
        "ggPPPPPPPPPPgg",
        "ggPPPPPPPPhPgg",
        "ggPPPPPPPPPPgg",
        "ggPPPPPPPPPPgg",
        "gggggggggggggg",
        ".gggggggggggg.",
    ], {
        "D": M("tinta", "cilb"), "d": T("tinta", 0), "s": M("aluminio", "cilb"),
        "g": M("vidro", "cilb"), "p": T("perfume", 4), "P": M("perfume", "cil"),
        "h": T("perfume", 4),
    }


# ============================= ORGÂNICO (marrom) =============================

@item("casca_banana", sombra="deslocada")
def _():
    return [
        "..........ss............",
        "..........ss............",
        ".........YYYY...........",
        "........YYYYYY..........",
        ".......YYYYYYYY.........",
        "......YYYiiiiYYY........",
        ".....YYYiiiiiiYYY.......",
        "....YYYYiiYYiiYYYY......",
        "...YYYYYi.YY.iYYYYY.....",
        "..YYYYYi.YYYY.iYYYYY....",
        "..YYYYi..YYYY..iYYYY....",
        ".YYYYi..YYYYYY..iYYYY...",
        ".YYYYi..YYYYYY..iYYYY...",
        "YYYmi...YYYYYY...imYYY..",
        "YYYi....YYmYYY....iYYY..",
        "YYmi....YYYYYY....imYY..",
        "kYYY....YYYYYY....YYYk..",
        "kkY.....YYYYYY.....Ykk..",
        ".k......kYYYYk......k...",
        "........kkkkkk..........",
    ], {
        "s": T("marrom_esc", 3), "Y": M("banana", "plano"), "i": M("banana_int", "base"),
        "m": T("marrom_esc", 2), "k": T("marrom_esc", 1),
    }


def _matriz_sabugo():
    w, h = 28, 14
    cx, cy, rx, ry = 16.5, 7.0, 10.6, 5.3
    g = [["."] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 > 1:
                continue
            borda_roida = 19 + (1 if y % 3 == 0 else 0) - (1 if y % 4 == 1 else 0)
            if x <= borda_roida:
                # grãos 2×2 com 1 px de vão, fileiras desencontradas como no milho
                gx, gy = x % 3, (y + (x // 3) % 2) % 3
                banda = (y - (cy - ry)) / (2 * ry)
                if gx == 2 or gy == 2:
                    ch = "m" if banda < 0.7 else "n"
                elif gx == 0 and gy == 0:
                    ch = "A" if banda < 0.35 else "K"
                else:
                    ch = "K" if banda < 0.35 else ("M" if banda < 0.7 else "m")
                g[y][x] = ch
            else:
                g[y][x] = "p" if (x % 3 == 1 and (y + x // 3) % 3 == 1) else "S"
    # palha: duas folhas saindo da base (esquerda), por cima do sabugo
    for x in range(0, 12):
        for k, (yc, inc) in enumerate(((3.6, 0.32), (10.4, -0.30))):
            centro = yc - (11 - x) * inc
            meia = 0.6 + x * 0.17
            for y in range(h):
                if abs(y - centro) <= meia:
                    g[y][x] = "v" if abs(y - centro) < 0.5 else ("L" if (y < centro) == (k == 0) else "l")
    return ["".join(l) for l in g]


@item("sabugo_milho")
def _():
    # Revisado 2026-11-19: antes parecia um pão. Agora: grãos AMARELOS visíveis
    # (metade ainda com milho), ponta roída mostrando o sabugo, e a PALHA verde-
    # clara abrindo na base.
    return _matriz_sabugo(), {
        "A": T("milho", 4), "K": T("milho", 3), "M": T("milho", 2), "m": T("milho", 1),
        "n": T("milho", 0), "S": M("sabugo", "cilh"), "p": T("sabugo", 1),
        "L": T("palha", 3), "l": T("palha", 2), "v": T("palha", 1),
    }


@item("casca_melancia", sombra="deslocada")
def _():
    return [
        "PP......................PP",
        "PPP....................PPP",
        "wPPP..................PPPw",
        "wwPPPb..............bPPPww",
        "GwwPPPPPb........bPPPPPwwG",
        "GGwwwPPPPPPPPPPPPPPPPwwwGG",
        "gGGwwwwPPPPbPPPPbPPwwwwGGg",
        "ggGGGwwwwwwwwwwwwwwwwGGGgg",
        ".gGgGGGwwwwwwwwwwwwGGGgGg.",
        "..ggGgGGGGGGGGGGGGGGgGgg..",
        "...gggGgGGgGGgGGgGGgggg...",
        ".....gggggggggggggggg.....",
    ], {
        "P": M("melancia_polpa", "plano"), "b": T("tinta", 0), "w": T("melancia_br", 2),
        "G": T("melancia", 3), "g": T("melancia", 1),
    }


@item("coco_verde")
def _():
    return [
        ".......cccccc.......",
        ".....ccWWWWWWcc.....",
        "....cWWoooooWWWc....",
        "....cWooooooWWWc....",
        "...CcWWoooooWWWcC...",
        "..CCCccWWWWWWccCCC..",
        ".CCCCCCccccccCCCCCC.",
        ".CCCCCCCCfCCCCCCCCC.",
        "CCCCCCCCCfCCCCCCCCCC",
        "CCCCCCCCCfCCCCCCCCCC",
        "CCCCCCCCCCfCCCCCCCCC",
        "CCCCCCCCCCfCCCCCCCCC",
        "CCCCCCCCCCfCCCCCCCCC",
        ".CCCCCCCCCfCCCCCCCC.",
        ".CCCCCCCCCCfCCCCCCC.",
        "..CCCCCCCCCfCCCCCC..",
        "...CCCCCCCCfCCCCC...",
        "....CCCCCCCCCCCC....",
        "......CCCCCCCC......",
    ], {
        "c": T("coco", 4), "W": T("coco_int", 3), "o": T("marrom_esc", 1),
        "C": M("coco", "esfera"), "f": T("coco", 1),
    }


# ============================== REJEITO (cinza) ==============================

@item("bituca")
def _():
    return [
        ".FFFFFFFFFgWWWWWW.....",
        "FFfFFFfFFFgWWWWWWWWck.",
        "FFFFfFFFfFgWWWWWWWccAk",
        "FfFFFFfFFFgWWWWWWWWcA.",
        ".FFFfFFFFFgWWWWWW.....",
    ], {
        "F": M("filtro", "cilh"), "f": T("filtro", 1), "g": T("dourado", 2),
        "W": M("branco", "cilh"), "c": T("cinza", 2), "A": T("cinza", 3),
        "k": T("marrom_esc", 1),
    }


@item("guardanapo_usado", sombra="deslocada")
def _():
    # Revisado 2026-11-19: antes era uma bola branca parecida com a sacola.
    # Agora: guardanapo de PAPEL quadrado, deitado, com as dobras em cruz,
    # uma ponta dobrada e mancha de molho. Fosco, sem reflexo de plástico.
    return [
        "...NNNNNNNNNdNNNNN....",
        "..NNNNNNNNNNdNNNNNNN..",
        ".NNNNNNNNNNNdNNNNNNNN.",
        ".NNNNNNNNNNNdNNNNNNNNN",
        "NNNNNNNNNNNNdNNNNNNNNN",
        "NNNNNmmNNNNNdNNNNNNNNN",
        "NNNNmMMmNNNNdNNNNNNNN.",
        "NNNmMMMMmmNNdNNNNNNNNN",
        "NNNNmMMMMmNNdNNNNNNNNN",
        "ddddddmmdddddddddddddd",
        "NNNNNNNNNNNNdNNNNNNNNN",
        "NNNNNNNNNNNNdNNNNNNNNN",
        ".NNNNNNNNNNNdNNNNNNNNN",
        "NNNNNNNNNNNNdNNNNNNNVV",
        "NNNNNNNNNNNNdNNNNNNVVV",
        ".NNNNNNNNNNNdNNNNNVVVV",
        "..NNNNNNNNNNdNNNNVVVV.",
        "...NNNNNNNNNdNNNVVVV..",
    ], {
        "N": M("jornal", "plano"), "d": T("jornal", 1), "V": T("branco", 4),
        "m": C("#c4502f"), "M": C("#de6d3d"),
    }


@item("espelho", sombra="deslocada")
def _():
    return [
        "FFFFFFFFFF......",
        "FeEEeeeeeeF.....",
        "FeEEEeeeeekF....",
        "FeeEEEeeekeeF...",
        "FeeeEEEeekeeeF..",
        "FleeeEEEkeeeeeF.",
        "FlleeeEkEeeeeeeF",
        "FlllekkkkkkeeeeF",
        "FlllkeekEEeeeeeF",
        "FllkleekeEEeeeeF",
        "FlkllekeeeEEeeeF",
        "FkllleeeeeeEEeeF",
        "FllllleeeeeeEEeF",
        "FlllllleeeeeeEEF",
        "FllllllleeeeeeeF",
        "FlllllllleeeeeeF",
        "FllllllllleeeeeF",
        "FFFFFFFFFFFFFFFF",
    ], {
        "F": T("tinta", 2), "e": T("espelho", 2), "E": T("espelho", 4),
        "l": T("espelho", 3), "k": T("espelho", 0),
    }


@item("cupom_fiscal", sombra="deslocada")
def _():
    # Revisado 2026-11-19: antes parecia uma lápide (topo redondo e curto).
    # Agora: tira LONGA e estreita de papel térmico, enrolada no alto (rolinho),
    # linhas de texto, TOTAL em negrito, QR code e a borda de baixo serrilhada.
    return [
        ".RRRRRRRRRe.",
        "RRRRRRRRRReE",
        "RRRRRRRRRReE",
        ".rrrrrrrrre.",
        ".PPPPPPPPPP.",
        ".PPkkkkkkPP.",
        ".PPPPPPPPPP.",
        ".PttttPtttP.",
        ".PPPPPPPPPP.",
        ".PdPdPdPdPP.",
        ".PttttPPttP.",
        ".PPPPPPPPPP.",
        ".PtttPPPttP.",
        ".PPPPPPPPPP.",
        ".PttttPPttP.",
        ".PPPPPPPPPP.",
        ".PdPdPdPdPP.",
        ".PkkkkPkkkP.",
        ".PPPPPPPPPP.",
        ".PPqqqqqPPP.",
        ".PPqQqQqPPP.",
        ".PPqqQqqPPP.",
        ".PPqQqQqPPP.",
        ".PPqqqqqPPP.",
        ".PPPPPPPPPP.",
        ".PttttttPPP.",
        ".PPPPPPPPPP.",
        ".P.P.P.P.P..",
    ], {
        "R": M("isopor", "cilh"), "r": T("isopor", 1), "e": T("isopor", 2), "E": T("isopor", 1),
        "P": M("isopor", "plano"), "t": T("cinza", 2), "k": T("tinta", 1), "d": T("cinza", 3),
        "q": T("tinta", 0), "Q": T("isopor", 3),
    }


@item("pacote_salgadinho")
def _():
    return [
        "..ssssssssssssssiii.",
        "..SsSsSsSsSsSsSsiii.",
        "..ssssssssssssssss..",
        ".OOOOOOOOOOOOOOOOOO.",
        "OOOOOOOOOOOOOOOOOOOO",
        "OOOOOyyyyyyyyyyOOOOO",
        "OOOOyyrryrrryrryOOOO",
        "OOOOyyryyryryryyOOOO",
        "OOOOyyrryrrryrryOOOO",
        "OOOOOyyyyyyyyyyOOOOO",
        "OOzOOOOOOOOOOOOOOOOO",
        "OOOzOOOOccccOOOOOOOO",
        "OOOOOOOcCCCCcOOOzOOO",
        "OOOOOOcCCCCCCcOOzOOO",
        "OOOOOOcCCCCCCCcOOOOO",
        "OOOOOccCCCCCCcccOOOO",
        "OOOOcCCCCCcCCCCcOOOO",
        "OOOOcCCCCCCcCCCcOOOO",
        "OzOOOccccccccccOOOOO",
        "OOzOOOOOOOOOOOOOOOOO",
        ".OOOOOOOOOOOOOOOOOO.",
        "..ssssssssssssssss..",
        "..SsSsSsSsSsSsSsSs..",
        "..ssssssssssssssss..",
    ], {
        "s": T("aluminio", 3), "S": T("aluminio", 1), "i": T("aluminio", 2),
        "O": M("laranja", "esfera"), "y": T("banana", 3), "r": T("marrom_esc", 2),
        "z": T("laranja", 1), "c": T("milho", 1), "C": T("milho", 3),
    }


@item("fralda_usada")
def _():
    # Revisado 2026-11-19: antes parecia um carretel (ampulheta simétrica).
    # Agora: silhueta de fralda fechada (larga no cós, afinando até o fundo),
    # as duas FITAS ADESIVAS na frente da cintura, estampa infantil, acolchoado,
    # elástico das pernas franzido e a mancha amarelada de usada.
    return [
        "WvWvWvWvWvWvWvWvWvWvWv",
        "WWWWWWWWWWWWWWWWWWWWWW",
        "TTTTDDDBBBBBBBBDDDTTTT",
        "TttTDDBByBBBByBBDDTttT",
        "TTTTDDDBBByBBBBDDDTTTT",
        "DDDDDDDDDDDDDDDDDDDDDD",
        "RDDDDDqDDDDDqDDDDDqDDR",
        "rRDDDDDDDDDDDDDDDDDDRr",
        ".rRRDDDqDDDDDqDDDDRRr.",
        "...rRRDDDDDDDDDDRRr...",
        ".....rRDDDuuDDDRr.....",
        "......RDDuUUuDDR......",
        "......RDDDuuDDDR......",
        "......rRDDDDDDRr......",
        ".......rRRRRRRr.......",
    ], {
        "W": T("branco", 4), "v": T("branco", 1), "D": M("branco", "plano"),
        "T": T("azul_claro", 2), "t": T("branco", 4),
        "B": T("azul_claro", 3), "y": T("banana", 2), "q": T("branco", 1),
        "u": T("isopor", 1), "U": T("banana_int", 1),
        "R": T("branco", 2), "r": T("branco", 1),
    }
