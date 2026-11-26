"""Gera TODOS os efeitos sonoros do Lixo Survivors por síntese (estilo sfxr/chiptune).

Uso (na raiz do projeto):
    python tools/audio/gerar_sfx.py

Saída: assets/audio/sfx/<nome>.wav (mono, 44,1 kHz, 16 bits).

Por que síntese própria e não um pack baixado: o som é criação do grupo
(zero dúvida de licença), é reprodutível e cada efeito pode ser explicado
olhando a receita abaixo (quais notas, qual onda, quanto tempo).

Só usa a biblioteca padrão do Python (math, random, struct, wave), para
rodar em qualquer máquina do laboratório sem instalar nada.

Peças do sintetizador:
  - osciladores: quadrada (com "duty" = largura do pulso), triangular,
    senoide, dente de serra e ruído (ruído "com tom", como no sfxr: o valor
    sorteado só muda quando a fase dá a volta, então a frequência muda a cor
    do chiado);
  - envelope: ataque curto + queda exponencial (som de "pluck") ou nota
    sustentada com soltura;
  - deslize de frequência (sweep), vibrato, filtro passa-baixa de 1 polo,
    eco simples;
  - mestre: tira o nível DC, faz fade de 3 ms nas pontas (sem estalo) e
    normaliza o pico em -6 dBFS (os sons de fundo, mais baixos, estão na
    tabela PICO_DB).

Nota sobre o "acerto": é gravado numa altura média (Sol5 -> Dó6) porque o
código sobe o pitch_scale a cada passo do combo; começando agudo demais, o
combo x20 ficaria estridente.

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-22.
"""
import math
import os
import random
import struct
import wave

SR = 44100
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))
SAIDA = os.path.join(RAIZ, "assets", "audio", "sfx")

# Pico de cada som em dBFS. Padrão -6; passos e hover ficam mais baixos porque
# tocam muitas vezes seguidas e não podem competir com o acerto.
PICO_PADRAO = -6.0
PICO_DB = {"passo": -14.0, "botao_hover": -11.0, "gema": -8.0,
           # Etapa 2: o estouro toca dezenas de vezes por minuto e a tampinha
           # cai junto com ele; o bueiro carregando é um loop de fundo
           "estouro_monstro": -13.0, "tampinha": -10.0, "bueiro_carregando": -11.0, "pet": -9.0}

_NOMES = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6,
          "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}


def nota(nome):
    """'A4' -> 440 Hz. Aceita sustenido: 'F#4'."""
    letra, oitava = nome[:-1], int(nome[-1])
    semitom = _NOMES[letra] + (oitava - 4) * 12 - 9
    return 440.0 * 2 ** (semitom / 12)


# ---------------------------------------------------------------------------
# Osciladores e envelopes
# ---------------------------------------------------------------------------

def tom(dur, f0, f1=None, forma="quadrada", duty=0.5, vol=1.0, ataque=0.004,
        queda=None, soltura=0.03, vibrato=(0.0, 0.0), semente=1):
    """Uma nota/efeito de duração dur (s).

    f0 -> f1: deslize exponencial de frequência ao longo da nota.
    queda: se dado, envelope de "pluck" (exp(-t*queda)); senão, nota
    sustentada com soltura linear no fim.
    vibrato: (velocidade Hz, profundidade em fração da frequência).
    """
    n = max(1, int(dur * SR))
    f1 = f0 if f1 is None else f1
    rnd = random.Random(semente)
    fase = 0.0
    ruido = rnd.uniform(-1, 1)
    out = [0.0] * n
    vr, vp = vibrato
    for i in range(n):
        t = i / SR
        p = i / n
        f = f0 * (f1 / f0) ** p
        if vp:
            f *= 1 + vp * math.sin(2 * math.pi * vr * t)
        fase += f / SR
        if fase >= 1.0:
            fase -= int(fase)
            ruido = rnd.uniform(-1, 1)
        if forma == "quadrada":
            v = 1.0 if fase < duty else -1.0
        elif forma == "triangular":
            v = 4 * fase - 1 if fase < 0.5 else 3 - 4 * fase
        elif forma == "seno":
            v = math.sin(2 * math.pi * fase)
        elif forma == "serra":
            v = 2 * fase - 1
        elif forma == "ruido":
            v = ruido
        else:
            raise ValueError(forma)
        # envelope
        e = min(1.0, t / ataque) if ataque > 0 else 1.0
        resto = dur - t
        if queda is not None:
            e *= math.exp(-t * queda)
            # 4 ms de soltura no fim: a nota cortada no meio da queda estala
            if resto < 0.004:
                e *= resto / 0.004
        else:
            if resto < soltura:
                e *= max(0.0, resto / soltura)
        out[i] = v * e * vol
    return out


def sino(dur, f, vol=1.0, queda=6.0):
    """Sino/"ding": senoides em parciais inarmônicas que somem em tempos diferentes."""
    parciais = [(1.0, 1.0, 1.0), (2.0, 0.5, 1.6), (2.76, 0.35, 2.2), (5.4, 0.18, 3.5)]
    n = int(dur * SR)
    out = [0.0] * n
    for mult, amp, qmul in parciais:
        for i in range(n):
            t = i / SR
            out[i] += math.sin(2 * math.pi * f * mult * t) * amp * math.exp(-t * queda * qmul)
    return [v * vol / 2.0 for v in out]


# ---------------------------------------------------------------------------
# Efeitos sobre o sinal
# ---------------------------------------------------------------------------

def passa_baixa(sinal, fc0, fc1=None):
    """Filtro passa-baixa de 1 polo, com corte que pode deslizar de fc0 a fc1."""
    fc1 = fc0 if fc1 is None else fc1
    n = len(sinal)
    out = [0.0] * n
    y = 0.0
    for i, x in enumerate(sinal):
        fc = fc0 * (fc1 / fc0) ** (i / max(1, n - 1))
        a = 1 - math.exp(-2 * math.pi * fc / SR)
        y += a * (x - y)
        out[i] = y
    return out


def passa_alta(sinal, fc):
    baixa = passa_baixa(sinal, fc)
    return [x - b for x, b in zip(sinal, baixa)]


def eco(sinal, atraso=0.09, ganho=0.3, vezes=3):
    d = int(atraso * SR)
    out = sinal + [0.0] * (d * vezes)
    for k in range(1, vezes + 1):
        g = ganho ** k
        for i, x in enumerate(sinal):
            out[i + d * k] += x * g
    return out


def mix(*camadas):
    """camadas: (inicio_s, sinal). Soma tudo numa trilha só."""
    fim = max(int(ini * SR) + len(s) for ini, s in camadas)
    out = [0.0] * fim
    for ini, s in camadas:
        o = int(ini * SR)
        for i, x in enumerate(s):
            out[o + i] += x
    return out


def arpejo(notas, passo, forma="quadrada", duty=0.25, vol=1.0, queda=10.0, ultima=None):
    """Notas em sequência rápida; a última pode durar mais (ultima, em s)."""
    camadas = []
    for k, nm in enumerate(notas):
        dur = ultima if (ultima and k == len(notas) - 1) else passo * 1.6
        q = queda * (0.45 if (ultima and k == len(notas) - 1) else 1.0)
        camadas.append((k * passo, tom(dur, nota(nm), forma=forma, duty=duty, vol=vol, queda=q)))
    return mix(*camadas)


# ---------------------------------------------------------------------------
# Mestre e gravação
# ---------------------------------------------------------------------------

def masterizar(sinal, pico_db):
    n = len(sinal)
    media = sum(sinal) / n
    s = [x - media for x in sinal]
    fade = int(0.003 * SR)
    for i in range(min(fade, n)):
        s[i] *= i / fade
        s[n - 1 - i] *= i / fade
    pico = max(abs(x) for x in s) or 1.0
    alvo = 10 ** (pico_db / 20)
    return [x / pico * alvo for x in s]


def gravar(nome, sinal):
    s = masterizar(sinal, PICO_DB.get(nome, PICO_PADRAO))
    os.makedirs(SAIDA, exist_ok=True)
    caminho = os.path.join(SAIDA, nome + ".wav")
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, x)) * 32767)) for x in s))
    return caminho, len(s) / SR


# ---------------------------------------------------------------------------
# Receitas (uma função por arquivo; o nome do arquivo é o que o jogo procura)
# ---------------------------------------------------------------------------

def acerto():
    # "plim": duas notas coladas subindo (Sol5 -> Dó6) + brilho de senoide uma oitava acima
    a = tom(0.05, nota("G5"), forma="quadrada", duty=0.25, queda=18)
    b = tom(0.16, nota("C6"), forma="quadrada", duty=0.25, queda=16)
    brilho = tom(0.14, nota("C7"), forma="seno", vol=0.35, queda=22)
    return mix((0, a), (0.04, b), (0.04, brilho))


def erro():
    # "boing" grave e fofo: triangular caindo com vibrato + respingo de ruído abafado.
    # Grave e curto, sem buzina de "errado": avisa sem humilhar.
    boing = tom(0.34, 330, 120, forma="triangular", queda=6, vibrato=(16, 0.06))
    respingo = passa_baixa(tom(0.16, 1800, 600, forma="ruido", vol=0.5, queda=18, semente=7), 1800, 500)
    return mix((0, boing), (0, respingo))


def gema():
    # "tilim" bem curto: duas senoides agudas
    a = tom(0.05, nota("E7"), forma="seno", queda=40)
    b = tom(0.09, nota("B7"), forma="seno", vol=0.7, queda=35)
    return mix((0, a), (0.025, b))


def level_up():
    # arpejo ascendente de Dó maior até Mi6, com a última nota longa e eco
    sup = arpejo(["C5", "E5", "G5", "C6", "E6"], 0.055, duty=0.25, ultima=0.45)
    base = arpejo(["C4", "G4", "C5"], 0.11, forma="triangular", vol=0.6, ultima=0.4)
    return eco(mix((0, sup), (0, base)), 0.08, 0.25, 2)


def carta():
    # "whoosh" de carta virando: ruído com filtro que abre e fecha
    r = tom(0.24, 8000, forma="ruido", ataque=0.03, queda=None, soltura=0.12, semente=3)
    sobe = passa_baixa(r[: len(r) // 2], 600, 5000)
    desce = passa_baixa(r[len(r) // 2:], 5000, 900)
    return passa_alta(sobe + desce, 300)


def carta_escolhida():
    # whoosh curto + "ding" de acorde (Dó6 + Sol6)
    w = carta()[: int(0.12 * SR)]
    d1 = sino(0.5, nota("C6"), queda=5)
    d2 = sino(0.5, nota("G6"), vol=0.6, queda=6)
    pop = tom(0.06, nota("C5"), nota("C6"), forma="quadrada", duty=0.5, vol=0.5, queda=30)
    return mix((0, w), (0.07, pop), (0.08, d1), (0.08, d2))


def mare():
    # aviso de maré: sino "ding-dong" (Lá5, Fá5) + apito leve de triangular
    d1 = sino(0.6, nota("A5"), queda=4)
    d2 = sino(0.8, nota("F5"), queda=3.5)
    apito = tom(0.22, nota("A5"), forma="triangular", vol=0.25, ataque=0.02, vibrato=(7, 0.01))
    return mix((0, d1), (0, apito), (0.28, d2))


def mare_perfeita():
    # fanfarra curta: tã-tã-tã-tããã (Sol4 Dó5 Mi5 Sol5) com baixo e acorde final
    m = [("G4", 0.0, 0.09), ("C5", 0.11, 0.09), ("E5", 0.22, 0.09), ("G5", 0.33, 0.55)]
    camadas = [(ini, tom(d, nota(n), forma="quadrada", duty=0.25, vol=0.8, soltura=0.05)) for n, ini, d in m]
    camadas += [(0.33, tom(0.55, nota("E5"), forma="quadrada", duty=0.125, vol=0.4, soltura=0.15))]
    camadas += [(0.33, tom(0.55, nota("C4"), forma="triangular", vol=0.9, soltura=0.15))]
    camadas += [(0.0, tom(0.33, nota("C3"), forma="triangular", vol=0.7, soltura=0.05))]
    camadas += [(0.33, passa_baixa(tom(0.15, 5000, forma="ruido", vol=0.35, queda=25, semente=5), 4000))]
    return eco(mix(*camadas), 0.1, 0.22, 2)


def intruso_dourado_aparece():
    # brilho mágico: cascata rápida de senoides agudas subindo, com tremolo
    notas = ["E6", "G#6", "B6", "E7", "G#7", "B7", "E8"]
    camadas = [(k * 0.045, tom(0.25, nota(nm), forma="seno", vol=0.6 - k * 0.04, queda=12))
               for k, nm in enumerate(notas)]
    cint = passa_alta(tom(0.4, 9000, forma="ruido", vol=0.12, ataque=0.1, soltura=0.2, semente=11), 6000)
    return eco(mix(*camadas, (0, cint)), 0.07, 0.3, 3)


def intruso_dourado_acerto():
    # "jackpot": três moedas subindo + acorde maior brilhante com eco
    camadas = []
    for k, (a, b) in enumerate([("B5", "E6"), ("D6", "G6"), ("E6", "B6")]):
        ini = k * 0.09
        camadas.append((ini, tom(0.05, nota(a), forma="quadrada", duty=0.5, vol=0.6, queda=20)))
        camadas.append((ini + 0.045, tom(0.12, nota(b), forma="quadrada", duty=0.5, vol=0.6, queda=14)))
    for nm in ("E6", "G#6", "B6", "E7"):
        camadas.append((0.3, sino(0.7, nota(nm), vol=0.45, queda=3.5)))
    camadas.append((0.3, tom(0.5, nota("E4"), forma="triangular", vol=0.7, soltura=0.2)))
    return eco(mix(*camadas), 0.09, 0.3, 3)


def evolucao():
    # fanfarra épica (~1,5 s): subida de ruído + Dó-Fá-Sol-Dó em acordes com
    # arpejo por cima e prato no final
    sobe = passa_baixa(tom(0.45, 6000, forma="ruido", vol=0.35, ataque=0.4, soltura=0.02, semente=13), 300, 6000)
    sweep = tom(0.45, nota("C4"), nota("C6"), forma="quadrada", duty=0.125, vol=0.3, ataque=0.3, soltura=0.02)
    camadas = [(0, sobe), (0, sweep)]
    acordes = [(0.45, ["C5", "E5", "G5"], "C3"), (0.62, ["F5", "A5", "C6"], "F3"),
               (0.79, ["G5", "B5", "D6"], "G3")]
    for ini, ac, b in acordes:
        for nm in ac:
            camadas.append((ini, tom(0.15, nota(nm), forma="quadrada", duty=0.25, vol=0.35, soltura=0.04)))
        camadas.append((ini, tom(0.15, nota(b), forma="triangular", vol=0.8, soltura=0.03)))
    final = 0.96
    for nm in ("C5", "E5", "G5", "C6"):
        camadas.append((final, tom(0.6, nota(nm), forma="quadrada", duty=0.25, vol=0.3, soltura=0.35,
                                   vibrato=(6, 0.006))))
    camadas.append((final, tom(0.6, nota("C3"), forma="triangular", vol=0.9, soltura=0.35)))
    camadas.append((final, arpejo(["C6", "E6", "G6", "C7", "E7", "G7"], 0.04, forma="seno", vol=0.35, queda=14)))
    prato = passa_alta(tom(0.5, 9000, forma="ruido", vol=0.45, queda=7, semente=17), 3000)
    camadas.append((final, prato))
    return eco(mix(*camadas), 0.11, 0.2, 2)


def moeda():
    # "cling" clássico de moeda: Si5 -> Mi6 em quadrada
    a = tom(0.06, nota("B5"), forma="quadrada", duty=0.5, queda=8)
    b = tom(0.26, nota("E6"), forma="quadrada", duty=0.5, queda=11)
    return mix((0, a), (0.055, b))


def botao():
    # clique: estalo de ruído curtíssimo + pulso médio
    clique = passa_alta(tom(0.012, 9000, forma="ruido", queda=200, ataque=0.0005, semente=19), 1500)
    pulso = tom(0.04, 1400, 700, forma="quadrada", duty=0.5, vol=0.5, ataque=0.001, queda=80)
    return mix((0, clique), (0, pulso))


def botao_hover():
    # "tic" suave e agudo, mais baixo que o clique
    return tom(0.035, 2400, 2800, forma="seno", ataque=0.001, queda=90)


def poluicao_alerta():
    # alarme suave: dois tons alternados (Mi5, Dó5), duas vezes, triangular (sem sirene agressiva)
    camadas = []
    for k, nm in enumerate(["E5", "C5", "E5", "C5"]):
        camadas.append((k * 0.17, tom(0.15, nota(nm), forma="triangular", vol=0.9, ataque=0.01, soltura=0.05)))
        camadas.append((k * 0.17, tom(0.15, nota(nm) * 2, forma="quadrada", duty=0.125, vol=0.15,
                                      ataque=0.01, soltura=0.05)))
    return mix(*camadas)


def vitoria():
    # jingle ~2 s: melodia alegre em Dó maior com baixo saltitante e acorde final
    bpm = 180
    b = 60 / bpm / 2  # colcheia
    mel = [("C5", 0, 1), ("E5", 1, 1), ("G5", 2, 1), ("C6", 3, 2), ("A5", 5, 1), ("C6", 6, 1),
           ("D6", 7, 1), ("E6", 8, 5)]
    camadas = []
    for nm, ini, dur in mel:
        camadas.append((ini * b, tom(dur * b * 0.95, nota(nm), forma="quadrada", duty=0.25, vol=0.6,
                                     soltura=0.04 if dur < 5 else 0.3, vibrato=(5, 0.004 if dur >= 5 else 0))))
    baixo = [("C3", 0), ("G3", 2), ("F3", 4), ("G3", 6), ("C3", 8), ("C4", 10)]
    for nm, ini in baixo:
        camadas.append((ini * b, tom(b * 1.8, nota(nm), forma="triangular", vol=0.9, soltura=0.05)))
    for nm in ("E5", "G5"):
        camadas.append((8 * b, tom(5 * b, nota(nm), forma="quadrada", duty=0.125, vol=0.25, soltura=0.3)))
    for k in range(0, 8, 2):  # chimbal de ruído
        camadas.append((k * b, passa_alta(tom(0.04, 9000, forma="ruido", vol=0.25, queda=80, semente=23 + k), 5000)))
    return eco(mix(*camadas), 0.12, 0.18, 2)


def derrota():
    # triste e curto (~1,3 s): quatro notas descendo de semitom (Sol4 Fá#4 Fá4 Mi4), a última com vibrato
    camadas = []
    for k, nm in enumerate(["G4", "F#4", "F4"]):
        camadas.append((k * 0.22, tom(0.2, nota(nm), forma="triangular", vol=0.9, soltura=0.05)))
        camadas.append((k * 0.22, tom(0.2, nota(nm), forma="quadrada", duty=0.5, vol=0.18, soltura=0.05)))
    camadas.append((0.66, tom(0.65, nota("E4"), nota("D#4"), forma="triangular", vol=0.9, soltura=0.4,
                               vibrato=(5, 0.012))))
    camadas.append((0.66, tom(0.65, nota("E3"), forma="triangular", vol=0.5, soltura=0.4)))
    return mix(*camadas)


def contaminado():
    # gosma "blorp": senoide grave caindo com bolhas (modulação rápida) + ruído abafado
    blorp = tom(0.3, 420, 90, forma="seno", queda=7, vibrato=(28, 0.18))
    lama = passa_baixa(tom(0.3, 3000, forma="ruido", vol=0.6, queda=10, semente=29), 900, 250)
    bolha = tom(0.06, 500, 1100, forma="seno", vol=0.4, queda=30)
    return mix((0, blorp), (0, lama), (0.2, bolha))


def passo():
    # passo na areia: chiado curto e abafado
    r = tom(0.07, 6000, forma="ruido", ataque=0.004, queda=45, semente=31)
    return passa_alta(passa_baixa(r, 2200, 900), 200)


RECEITAS = [acerto, erro, gema, level_up, carta, carta_escolhida, mare, mare_perfeita,
            intruso_dourado_aparece, intruso_dourado_acerto, evolucao, moeda, botao,
            botao_hover, poluicao_alerta, vitoria, derrota, contaminado, passo]


# ================== Etapa 2 (2026-11-24): monstrinhos, chefes, bueiro, ecoponto ==================

def estouro_monstro():
    """Puf curto e macio: sopro de ruído filtrado que fecha rápido + "pop"
    grave descendo. Curto (0,12 s) porque toca o tempo todo."""
    sopro = passa_baixa(tom(0.12, 5000, forma="ruido", vol=0.8, ataque=0.002, queda=30, semente=41), 3000, 500)
    pop = tom(0.08, 520, 180, forma="seno", vol=0.9, ataque=0.001, queda=35)
    return mix((0, sopro), (0, pop))


def chefe_aparece():
    """Alarme grave: duas batidas de "tambor" (seno que despenca) + acorde menor
    sustentado em onda quadrada larga, subindo de volume, e um ronco de ruído."""
    camadas = []
    for ini in (0.0, 0.32):
        camadas.append((ini, tom(0.3, 110, 45, forma="seno", vol=1.0, ataque=0.002, queda=7)))
        camadas.append((ini, passa_baixa(tom(0.2, 3000, forma="ruido", vol=0.5, queda=18, semente=43), 900)))
    for nm in ("A2", "C3", "E3"):
        camadas.append((0.6, tom(0.9, nota(nm), forma="quadrada", duty=0.4, vol=0.28, ataque=0.25,
                                 soltura=0.3, vibrato=(5, 0.01))))
    camadas.append((0.6, tom(0.9, nota("A1"), forma="triangular", vol=0.9, ataque=0.1, soltura=0.3)))
    return eco(mix(*camadas), 0.14, 0.25, 2)


def chefe_derrotado():
    """Explosão (ruído grave longo) + fanfarra curta maior subindo."""
    bum = passa_baixa(tom(0.7, 4000, forma="ruido", vol=1.0, ataque=0.002, queda=5, semente=47), 2500, 150)
    grave = tom(0.5, 160, 40, forma="seno", vol=0.9, queda=6)
    fan = arpejo(["C5", "E5", "G5", "C6", "E6", "G6"], 0.07, duty=0.25, vol=0.7, ultima=0.6)
    baixo = arpejo(["C3", "G3", "C4"], 0.14, forma="triangular", vol=0.7, ultima=0.5)
    return eco(mix((0, bum), (0, grave), (0.3, fan), (0.3, baixo)), 0.1, 0.25, 2)


def bueiro_carregando():
    """Loop de 0,5 s: zumbido que sobe (quadrada fina com vibrato) + bolhas.
    Começa e termina no mesmo ponto para repetir sem estalo."""
    zum = tom(0.5, 330, 440, forma="quadrada", duty=0.125, vol=0.35, ataque=0.03, soltura=0.03, vibrato=(12, 0.02))
    bolhas = [(k * 0.12, tom(0.05, 400 + k * 90, 900 + k * 120, forma="seno", vol=0.4, queda=40)) for k in range(4)]
    return mix((0, zum), *bolhas)


def bueiro_consertado():
    """Ralo engolindo (seno descendo com vibrato) + "tlin" de conserto."""
    glub = tom(0.35, 600, 120, forma="seno", vol=0.8, queda=5, vibrato=(22, 0.15))
    d1 = sino(0.6, nota("E6"), vol=0.8, queda=5)
    d2 = sino(0.6, nota("B6"), vol=0.6, queda=5)
    return mix((0, glub), (0.3, d1), (0.38, d2))


def ecoponto_abre():
    """Rangido de tampa (serra com deslize) + "uau" de baú: arpejo brilhante."""
    range_ = passa_baixa(tom(0.25, 180, 260, forma="serra", vol=0.35, ataque=0.02, soltura=0.05,
                              vibrato=(30, 0.05)), 1500)
    brilho = arpejo(["G5", "C6", "E6", "G6", "C7"], 0.05, forma="seno", vol=0.6, queda=10, ultima=0.5)
    cint = passa_alta(tom(0.5, 9000, forma="ruido", vol=0.12, ataque=0.1, soltura=0.25, semente=53), 6000)
    return eco(mix((0, range_), (0.22, brilho), (0.22, cint)), 0.08, 0.25, 2)


def item_obtido():
    """Jingle curto de "pegou item": três notas em quadrada + sino."""
    m = arpejo(["E5", "G5", "C6"], 0.07, duty=0.5, vol=0.7, queda=9, ultima=0.35)
    d = sino(0.5, nota("C7"), vol=0.4, queda=6)
    return mix((0, m), (0.14, d))


def tampinha():
    """Cling curtinho e metálico (duas parciais agudas), mais curto que a moeda."""
    a = tom(0.05, nota("A6"), forma="quadrada", duty=0.25, vol=0.6, queda=40)
    b = sino(0.12, nota("E7"), vol=0.8, queda=14)
    return mix((0, a), (0.02, b))


def carta_lendaria():
    """Coro de sinos subindo + varredura brilhante + acorde final longo."""
    camadas = []
    for k, nm in enumerate(["C6", "E6", "G6", "B6", "D7", "G7"]):
        camadas.append((k * 0.06, sino(0.9, nota(nm), vol=0.55, queda=3)))
    camadas.append((0, passa_alta(tom(0.5, 9000, forma="ruido", vol=0.18, ataque=0.35, soltura=0.1,
                                     semente=59), 5000)))
    for nm in ("C5", "E5", "G5", "B5"):
        camadas.append((0.4, tom(0.8, nota(nm), forma="quadrada", duty=0.25, vol=0.22, ataque=0.02,
                                 soltura=0.5, vibrato=(6, 0.006))))
    camadas.append((0.4, tom(0.8, nota("C3"), forma="triangular", vol=0.8, soltura=0.5)))
    return eco(mix(*camadas), 0.12, 0.3, 3)


def fusao():
    """Duas notas que se aproximam e se fundem numa só (glissando de duas
    vozes até o uníssono) + estouro e acorde."""
    v1 = tom(0.5, nota("C4"), nota("G4"), forma="quadrada", duty=0.25, vol=0.4, ataque=0.05, soltura=0.02)
    v2 = tom(0.5, nota("C6"), nota("G4"), forma="quadrada", duty=0.125, vol=0.4, ataque=0.05, soltura=0.02)
    pop = passa_baixa(tom(0.25, 6000, forma="ruido", vol=0.6, queda=12, semente=61), 4000, 800)
    camadas = [(0, v1), (0, v2), (0.5, pop)]
    for nm in ("G4", "B4", "D5", "G5"):
        camadas.append((0.5, tom(0.7, nota(nm), forma="quadrada", duty=0.25, vol=0.3, soltura=0.4,
                                 vibrato=(6, 0.006))))
    camadas.append((0.5, tom(0.7, nota("G2"), forma="triangular", vol=0.9, soltura=0.4)))
    return eco(mix(*camadas), 0.1, 0.25, 2)


def pet():
    """Piado fofo: dois "piu" em seno com subida rápida."""
    p1 = tom(0.08, 1800, 2600, forma="seno", vol=0.8, ataque=0.005, queda=18)
    p2 = tom(0.1, 2000, 3000, forma="seno", vol=0.7, ataque=0.005, queda=16)
    return mix((0, p1), (0.11, p2))


RECEITAS += [estouro_monstro, chefe_aparece, chefe_derrotado, bueiro_carregando, bueiro_consertado,
             ecoponto_abre, item_obtido, tampinha, carta_lendaria, fusao, pet]


# ================== 2026-11-25: golpe e morte por material, chefes e avisos ==================
# Cada material tem um "timbre" próprio e o mesmo timbre aparece no golpe (curto, baixo) e na
# morte (maior + "puf"): o ouvido também aprende que papel farfalha, vidro faz tinc e
# metal faz tlin. Escrito pelo agent programador-gameplay (Claude, Anthropic), 2026-11-25.

def _puf(dur=0.14, semente=101, vol=0.7):
    """O "puf" de fumaça que fecha toda morte (sopro de ruído que escurece)."""
    return passa_baixa(tom(dur, 5000, forma="ruido", vol=vol, ataque=0.003, queda=24, semente=semente), 2600, 400)


def hit_papel():
    """Farfalhar: rajadinha de ruído agudo, filtrado, que some rápido."""
    r = tom(0.07, 9000, forma="ruido", vol=0.9, ataque=0.002, queda=45, semente=201)
    return passa_alta(passa_baixa(r, 7000, 3000), 1500)


def hit_plastico():
    """Crec: dois estalos secos (ruído curtíssimo) + clique de quadrada fina."""
    e1 = passa_alta(tom(0.018, 7000, forma="ruido", vol=1.0, ataque=0.001, queda=180, semente=203), 2000)
    e2 = passa_alta(tom(0.02, 5000, forma="ruido", vol=0.8, ataque=0.001, queda=160, semente=205), 1500)
    clique = tom(0.03, 1400, 900, forma="quadrada", duty=0.125, vol=0.35, ataque=0.001, queda=90)
    return mix((0, e1), (0.028, e2), (0, clique))


def hit_vidro():
    """Tinc: sino agudo bem curto."""
    return sino(0.16, nota("E7"), vol=1.0, queda=22)


def hit_metal():
    """Tlin/clang leve: parciais metálicas (inarmônicas) + ataque de quadrada."""
    a = sino(0.2, nota("A5"), vol=0.9, queda=14)
    b = tom(0.03, nota("A6"), forma="quadrada", duty=0.25, vol=0.3, queda=70)
    return mix((0, a), (0, b))


def hit_organico():
    """Splosh molhado: seno que desce com vibrato rápido + chiado abafado."""
    gota = tom(0.1, 520, 160, forma="seno", vol=0.9, ataque=0.002, queda=26, vibrato=(40, 0.12))
    agua = passa_baixa(tom(0.08, 3000, forma="ruido", vol=0.4, queda=40, semente=207), 1400)
    return mix((0, gota), (0, agua))


def hit_rejeito():
    """Tum abafado: seno grave que despenca + batida de ruído bem filtrada."""
    tum = tom(0.1, 190, 70, forma="seno", vol=1.0, ataque=0.002, queda=30)
    pano = passa_baixa(tom(0.05, 2000, forma="ruido", vol=0.5, queda=60, semente=209), 600)
    return mix((0, tum), (0, pano))


def morte_papel():
    """Papel amassando (3 farfalhos) + puf."""
    camadas = [(k * 0.045, passa_alta(tom(0.06, 8000 - k * 1500, forma="ruido", vol=0.9, queda=50,
                                         semente=211 + k), 1500)) for k in range(3)]
    return mix(*camadas, (0.1, _puf(semente=212)))


def morte_plastico():
    """Garrafa amassando: série de crecs + "plop" + puf."""
    camadas = [(k * 0.035, passa_alta(tom(0.02, 6000, forma="ruido", vol=1.0 - k * 0.15, queda=170,
                                         semente=221 + k), 1500)) for k in range(4)]
    plop = tom(0.08, 700, 260, forma="seno", vol=0.6, queda=30)
    return mix(*camadas, (0.12, plop), (0.12, _puf(semente=222)))


def morte_vidro():
    """Vidro quebrando: vários "tinc" de alturas diferentes + chiado agudo + puf."""
    camadas = [(k * 0.03, sino(0.3, nota(nm), vol=0.6, queda=12)) for k, nm in enumerate(["E7", "B6", "G7", "D7"])]
    chiado = passa_alta(tom(0.15, 9000, forma="ruido", vol=0.35, queda=25, semente=231), 4000)
    return mix(*camadas, (0, chiado), (0.12, _puf(semente=232)))


def morte_metal():
    """Lata amassando: clang com parciais + estalo grave + puf."""
    clang = mix((0, sino(0.4, nota("D5"), vol=0.9, queda=8)), (0.01, sino(0.35, nota("G#5"), vol=0.6, queda=9)))
    amassa = passa_baixa(tom(0.06, 3000, forma="ruido", vol=0.6, queda=50, semente=241), 1800)
    return mix((0, clang), (0, amassa), (0.12, _puf(semente=242)))


def morte_organico():
    """Splash maior: duas gotas descendo + borbulha + puf molhado."""
    g1 = tom(0.14, 600, 140, forma="seno", vol=0.9, queda=18, vibrato=(35, 0.15))
    g2 = tom(0.12, 420, 110, forma="seno", vol=0.7, queda=20, vibrato=(30, 0.15))
    agua = passa_baixa(tom(0.18, 3000, forma="ruido", vol=0.5, queda=16, semente=251), 1200)
    return mix((0, g1), (0.06, g2), (0, agua), (0.1, _puf(semente=252, vol=0.5)))


def morte_rejeito():
    """Tum duplo abafado + puf mais longo (rejeito: sem brilho nenhum)."""
    t1 = tom(0.12, 170, 55, forma="seno", vol=1.0, queda=22)
    t2 = tom(0.1, 130, 50, forma="seno", vol=0.7, queda=26)
    return mix((0, t1), (0.07, t2), (0.08, _puf(0.2, semente=262)))


def chefe_hit():
    """Grunhido grave curto: serra grave com vibrato, filtrada."""
    g = tom(0.14, 120, 85, forma="serra", vol=0.9, ataque=0.005, queda=16, vibrato=(28, 0.08))
    return passa_baixa(g, 900, 400)


def chefe_rugido():
    """Rugido ao usar habilidade: serra + quadrada graves subindo e descendo, com ronco."""
    r1 = tom(0.55, 90, 140, forma="serra", vol=0.6, ataque=0.06, soltura=0.2, vibrato=(18, 0.06))
    r2 = tom(0.55, 60, 95, forma="quadrada", duty=0.3, vol=0.35, ataque=0.06, soltura=0.2, vibrato=(9, 0.05))
    ronco = passa_baixa(tom(0.5, 2000, forma="ruido", vol=0.35, ataque=0.05, soltura=0.2, semente=271), 700)
    return passa_baixa(mix((0, r1), (0, r2), (0, ronco)), 1500, 700)


def chefe_morte():
    """Explosão longa: estrondo grave, chiado que escurece e estalos espalhados."""
    bum = passa_baixa(tom(1.2, 5000, forma="ruido", vol=1.0, ataque=0.002, queda=3, semente=281), 3000, 120)
    grave = tom(0.9, 140, 30, forma="seno", vol=1.0, queda=3.5)
    rnd = random.Random(283)
    estalos = [(rnd.uniform(0.05, 0.7), passa_alta(tom(0.03, 6000, forma="ruido", vol=0.5, queda=90,
                                                      semente=284 + k), 1500)) for k in range(7)]
    return eco(mix((0, bum), (0, grave), *estalos), 0.12, 0.25, 2)


def aviso_vento():
    """Sopro crescendo: ruído com corte que sobe (o Sacolão enchendo de ar)."""
    s = tom(0.8, 6000, forma="ruido", vol=0.8, ataque=0.6, soltura=0.15, semente=291)
    return passa_baixa(s, 300, 3500)


def aviso_quique():
    """Mola subindo (seno que sobe) + assobio de queda (desce) = "boing... fiuuu"."""
    boing = tom(0.25, 180, 520, forma="seno", vol=0.8, queda=6, vibrato=(16, 0.08))
    queda = tom(0.6, 1800, 400, forma="quadrada", duty=0.125, vol=0.25, ataque=0.05, soltura=0.1)
    return mix((0, boing), (0.3, queda))


def aviso_chuva():
    """Assobios de coisas caindo (3 quadradas finas descendo, defasadas)."""
    camadas = [(k * 0.12, tom(0.55, 2400 - k * 250, 500, forma="quadrada", duty=0.125, vol=0.25,
                               ataque=0.03, soltura=0.08)) for k in range(3)]
    return mix(*camadas)


def aviso_mare():
    """Onda chegando: ruído grave que cresce e quebra, com borbulhas."""
    onda = passa_baixa(tom(0.9, 3000, forma="ruido", vol=0.9, ataque=0.6, soltura=0.25, semente=301), 400, 1800)
    bolhas = [(0.2 + k * 0.13, tom(0.05, 300 + k * 80, 700 + k * 90, forma="seno", vol=0.35, queda=40)) for k in range(4)]
    return mix((0, onda), *bolhas)


def oleo_escorregar():
    """Escorregão: "fiiu" deslizando (seno que sobe e desce) + chiado liso."""
    f = tom(0.3, 500, 1300, forma="seno", vol=0.7, ataque=0.01, soltura=0.1, vibrato=(7, 0.04))
    liso = passa_baixa(tom(0.25, 4000, forma="ruido", vol=0.2, ataque=0.02, soltura=0.1, semente=311), 1500)
    return mix((0, f), (0, liso))


NOVAS_2026_11_25 = [hit_papel, hit_plastico, hit_vidro, hit_metal, hit_organico, hit_rejeito,
                    morte_papel, morte_plastico, morte_vidro, morte_metal, morte_organico, morte_rejeito,
                    chefe_hit, chefe_rugido, chefe_morte, aviso_vento, aviso_quique, aviso_chuva,
                    aviso_mare, oleo_escorregar]
RECEITAS += NOVAS_2026_11_25
# Golpes tocam o tempo todo: pico bem mais baixo; mortes um pouco abaixo do padrão
PICO_DB.update({f.__name__: -14.0 for f in NOVAS_2026_11_25 if f.__name__.startswith("hit_")})
PICO_DB.update({f.__name__: -10.0 for f in NOVAS_2026_11_25 if f.__name__.startswith("morte_")})
PICO_DB.update({"chefe_hit": -10.0, "oleo_escorregar": -10.0, "aviso_vento": -8.0, "aviso_chuva": -8.0})


# --- 2026-11-25 (lote 2): sons próprios dos itens que ativam (ESCOPO §5 Etapa 2.5).
# Antes usavam reservas (chefe_hit, morte_rejeito, tampinha) em config/audio.gd.

def chinelada():
    """Tapa estalado e engraçado: estalo de ruído agudo bem seco ("PÁ") + "tum" grave
    de borracha + um "bóin" cômico subindo e descendo (o chinelo vibrando)."""
    estalo = passa_alta(tom(0.05, 9000, forma="ruido", vol=1.0, ataque=0.0005, queda=70, semente=401), 900)
    corpo = passa_baixa(tom(0.09, 4000, forma="ruido", vol=0.7, ataque=0.001, queda=40, semente=402), 2200)
    tum = tom(0.12, 220, 70, forma="seno", vol=0.9, ataque=0.001, queda=28)
    boin = tom(0.22, 330, 520, forma="quadrada", duty=0.25, vol=0.22, ataque=0.01, queda=9, vibrato=(22, 0.12))
    return mix((0, estalo), (0, corpo), (0, tum), (0.05, boin))


def pimenta():
    """"Fsss-pá": pavio chiando (ruído agudo que cresce, 0,25 s) e explosão curta
    (ruído que escurece + seno grave despencando)."""
    pavio = passa_alta(tom(0.25, 7000, forma="ruido", vol=0.45, ataque=0.15, soltura=0.02, semente=411), 2500)
    bum = passa_baixa(tom(0.32, 6000, forma="ruido", vol=1.0, ataque=0.001, queda=11, semente=412), 4000, 250)
    grave = tom(0.25, 160, 40, forma="seno", vol=0.9, ataque=0.001, queda=12)
    return mix((0, pavio), (0.24, bum), (0.24, grave))


def aspirador():
    """Sucção de ~0,6 s: zumbido de motor (serra grave com vibrato) que sobe de tom
    + chiado de ar que abre o filtro, terminando num "flup" curto."""
    motor = tom(0.6, 110, 190, forma="serra", vol=0.45, ataque=0.06, soltura=0.08, vibrato=(40, 0.03))
    ar = passa_baixa(tom(0.6, 6000, forma="ruido", vol=0.6, ataque=0.08, soltura=0.08, semente=421), 600, 3500)
    flup = tom(0.06, 300, 900, forma="seno", vol=0.5, queda=35)
    return mix((0, passa_baixa(motor, 1800)), (0, ar), (0.55, flup))


ITENS_2026_11_25 = [chinelada, pimenta, aspirador]
RECEITAS += ITENS_2026_11_25
# O aspirador toca junto com várias tampinhas puxadas: um pouco mais baixo
PICO_DB.update({"aspirador": -9.0})


# --- 2026-11-25 (Etapa 2.6): campainha da bicicleta dos ciclistas da ciclovia (decoração).

def bike_campainha():
    """"Trim-trim" de bicicleta: dois toques rápidos de sino agudo (parciais inarmônicas,
    ver sino()), o 2º um pouco mais baixo, com um tilintar metálico curto em cada toque."""
    def toque(vol):
        corpo = sino(0.32, 2350, vol=vol, queda=9.0)
        tlim = passa_alta(tom(0.02, 9000, forma="ruido", vol=0.25 * vol, ataque=0.0005, queda=120, semente=431), 4000)
        return mix((0, corpo), (0, tlim))
    return mix((0, toque(1.0)), (0.13, toque(0.8)))


AMBIENTE_2026_11_25 = [bike_campainha]
RECEITAS += AMBIENTE_2026_11_25
# Som de fundo (decoração): bem abaixo dos sons do jogo
PICO_DB.update({"bike_campainha": -12.0})


def main():
    # "python gerar_sfx.py nome1 nome2" gera só esses (os outros arquivos ficam como estão)
    import sys
    pedidos = set(sys.argv[1:])
    for f in RECEITAS:
        if pedidos and f.__name__ not in pedidos:
            continue
        caminho, dur = gravar(f.__name__, f())
        print(f"{os.path.relpath(caminho, RAIZ)}  {dur:.2f} s")


if __name__ == "__main__":
    main()
