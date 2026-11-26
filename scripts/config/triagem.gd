extends RefCounted
## Triagem relâmpago (ESCOPO §3 itens 3, 4, 6 e 8, ciclo revisado em 2026-11-22).
## A cada level-up o jogo pausa e alguns itens da sacola aparecem um de cada vez: o
## jogador aperta a lixeira certa (1-6 ou clique) antes do tempo acabar.
## Arrays "por etapa": índice 0 = minuto 0-1 ... índice 4 = minuto 4-5 (ESCOPO §4).

# ESCOPO §3 item 3: itens por triagem, crescendo ao longo da partida (3 no início, 5 no fim)
const ITENS_POR_TRIAGEM: Array[int] = [3, 3, 4, 4, 5]
# ESCOPO §3 item 8: tempo-limite por item, diminuindo ao longo da partida (3,0 -> 1,8 s).
# Por que diminui: o objetivo é decidir a lixeira em menos de 2 s, como na vida real.
const TEMPO_POR_ITEM_SEG: Array[float] = [3.0, 2.7, 2.4, 2.1, 1.8]

# ESCOPO §3 item 3: erro ou tempo esgotado soma Poluição ("reciclável no lugar errado
# contamina a coleta"). É o que faz a triagem pesar na sobrevivência.
const POLUICAO_POR_ERRO_TRIAGEM: float = 4.0

# --- XP da triagem (entregue numa chuva de gemas quando o jogo volta) ---
# Por que em gemas no chão e não direto na barra: XP direto durante a pausa poderia subir
# outro nível no meio da triagem; no chão, o jogador ainda precisa ir buscar.
const XP_ACERTO_TRIAGEM: int = 5
# ESCOPO §3 item 4: triagem perfeita solta uma chuva de gemas extra
const BONUS_XP_TRIAGEM_PERFEITA: int = 20
# Quantas gemas a chuva da triagem cria (a soma é o XP total, nada se perde)
const GEMAS_CHUVA_TRIAGEM: int = 8

# --- Cartas pelo resultado (ESCOPO §3 item 4) ---
# Perfeita: 2 rodadas de 3 cartas. Metade ou mais: 1 de 3. Menos da metade: 1 de 2.
const CARTAS_NORMAL: int = 3
const CARTAS_RUIM: int = 2
const ESCOLHAS_PERFEITA: int = 2
const ESCOLHAS_NORMAL: int = 1
# "Metade ou mais certa" = acertos / total >= isto
const FRACAO_CARTAS_NORMAIS: float = 0.5

# --- Repetição espaçada (ESCOPO §3 item 8) ---
# Peso de sorteio de um item = 1 + bônus. Errou nesta partida: + PESO_ERRO_PARTIDA por erro.
const PESO_BASE: float = 1.0
const PESO_ERRO_PARTIDA: float = 2.0
# Errou em partidas anteriores (perfil): + PESO_ERRO_PERFIL por erro, até o teto (um item
# errado 30 vezes não pode dominar todas as triagens para sempre)
const PESO_ERRO_PERFIL: float = 0.5
const MAX_ERROS_PERFIL_CONTADOS: int = 6
# Itens ambíguos ganham peso no fim: + PESO_AMBIGUO_FIM × fração da partida × (ambiguidade - 1)
const PESO_AMBIGUO_FIM: float = 1.5
# Acerto na triagem desconta 1 erro do perfil (o item volta a ter peso normal aos poucos)
const ACERTO_DESCONTA_ERRO_PERFIL: int = 1

# --- Ritmo da tela (ESCOPO §3: "~5 s", rápida e gostosa) ---
# Depois do acerto, o próximo item entra quase na hora (o tempo do voo até a lixeira)
const PAUSA_APOS_ACERTO_SEG: float = 0.35
# Depois do erro, o balão fica este tempo (qualquer tecla/clique pula)
const PAUSA_APOS_ERRO_SEG: float = 1.2
# Mínimo antes de um clique/tecla poder pular o balão do erro (evita pular sem querer com
# a mesma tecla que respondeu)
const MIN_ANTES_DE_PULAR_SEG: float = 0.25
# Resumo no fim ("3/4!" ou "TRIAGEM PERFEITA!")
const DURACAO_RESUMO_SEG: float = 0.8
const DURACAO_RESUMO_PERFEITA_SEG: float = 1.3

# Dica de 1 linha na primeira triagem da partida
const DICA_PRIMEIRA_TRIAGEM: String = "Aperte a lixeira certa: 1 a 6 (ou clique)"
# Resposta registrada quando o tempo acaba (aparece na matriz de confusão)
const RESPOSTA_TEMPO_ESGOTADO: String = "tempo"
