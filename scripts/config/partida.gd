extends RefCounted
## Regras de início e fim da partida (ESCOPO §3 "Fim de partida").

# ESCOPO §3: vitória = sobreviver aos 5 minutos da fase
const DURACAO_PARTIDA_SEG: float = 300.0

# Só para testes do grupo: encurta a partida. Deixar FALSE na entrega.
const MODO_DEBUG_PARTIDA_CURTA: bool = false
# Duração usada quando MODO_DEBUG_PARTIDA_CURTA = true (não é regra do jogo)
const DURACAO_DEBUG_SEG: float = 60.0

# ESCOPO §4: a fase é dividida em 5 etapas de 1 minuto (canal de fluxo)
const NUM_ETAPAS: int = 5

# ESCOPO §3: derrota quando a barra de Poluição chega a 100%
const POLUICAO_MAX: float = 100.0
# ESCOPO §3 item 1: item que escapa (a maré leva para a lagoa) sobe a Poluição.
# Valores menores que na versão sem horda: com centenas de itens, 5% por item acabaria
# a partida em segundos (ajuste fino com o agent de balanceamento).
const POLUICAO_POR_ESCAPE: float = 1.0
# ESCOPO §3 item 1: item que encosta no jogador também polui
const POLUICAO_POR_ENCOSTAR: float = 1.0
