extends RefCounted
## XP, gemas, nível e combo de triagem (ESCOPO §3 itens 2, 3 e 6).

# ESCOPO §3 item 2: XP da gema de um item de resistência 1 ("+10"). Item que aguenta N
# golpes vale N vezes isso: o "material recuperado" cresce com o esforço.
const XP_POR_ACERTO: int = 10
# ESCOPO §3 item 6: combo de TRIAGEM. A cada N acertos seguidos na triagem o multiplicador
# das gemas do combate sobe 1 (x2, x3...). N pequeno porque cada triagem tem só 3 a 5 itens:
# uma triagem perfeita já leva ao x2.
const ACERTOS_POR_DEGRAU_COMBO: int = 3
# ESCOPO §3 item 6: teto do multiplicador de combo (2026-11-22: 5 -> 3; com x5 o XP do
# "certo" virava bola de neve e o level-up não parava)
const MULT_COMBO_MAX: int = 3
# ESCOPO §3 item 3: XP para chegar ao nível 2
# Balanceamento 2026-11-22: 50 -> 60 e crescimento 1,3 -> 1,55. Com a horda maior o bot
# "certo" chegava a ~30 level-ups (uma triagem a cada 10 s); agora são ~18 por partida.
const XP_PRIMEIRO_NIVEL: int = 60
# ESCOPO §3 item 3: cada nível pede esta fração a mais de XP que o anterior
const CRESCIMENTO_XP_NIVEL: float = 1.55

# --- Gemas de XP (ESCOPO §3 item 2: "solta uma gema de XP, puxada pelo ímã") ---
# Raio inicial do ímã do jogador (a passiva "ímã" soma a isto)
const RAIO_IMA_BASE: float = 100.0
# Distância em que a gema encosta no jogador e vira XP
const RAIO_COLETA_GEMA: float = 22.0
# Velocidade da gema voando até o jogador depois de "pega" pelo ímã (pixels/s)
const VELOCIDADE_GEMA: float = 480.0
# Desempenho: acima deste número de gemas no chão, as mais antigas se FUNDEM (o valor
# é somado em outra gema, nada de XP se perde)
const MAX_GEMAS: int = 150
# Faixas de valor da gema: a partir de cada valor, a gema fica maior e muda de tom
const FAIXAS_VALOR_GEMA: Array[int] = [0, 40, 100]
