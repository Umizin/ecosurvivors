extends RefCounted
## Intruso dourado e chuva de gemas (ESCOPO §3 itens 4 e 7). O dourado só paga o bônus se
## for ACERTADO na triagem: a recompensa vem da decisão certa (.claude/rules/jogo-serio.md).

# --- Intruso dourado ---
# ESCOPO §3 item 7: chance de um INTRUSO recém-criado nascer dourado.
# Por que só intrusos: o dourado transforma "achar o diferente no meio da maré" numa caça ao
# tesouro. Na maré misturada não existe intruso, então não existe dourado.
const CHANCE_INTRUSO_DOURADO: float = 0.04
# Nunca mais de 1 dourado vivo ao mesmo tempo (raro de verdade)
const MAX_DOURADOS_VIVOS: int = 1
# ESCOPO §3 item 7: XP do dourado acertado na triagem = XP do acerto × isto
const MULT_XP_DOURADO: int = 10

# Raio (px) em volta do jogador onde as gemas da chuva caem (dentro do ímã base, então o
# jogador pega sem precisar andar muito)
const RAIO_CHUVA_GEMAS_MIN: float = 30.0
const RAIO_CHUVA_GEMAS_MAX: float = 90.0
