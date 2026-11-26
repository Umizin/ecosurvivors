extends RefCounted
## Cartas e passivas (ESCOPO §3 itens 4 e 5). A quantidade de cartas vem do resultado da
## triagem (config/triagem.gd). Nenhuma carta faz a triagem pelo jogador: as passivas só
## mudam área, cadência, ímã e velocidade (.claude/rules/jogo-serio.md).

# ESCOPO §3 item 4: escolher 1 entre 3 cartas (rodada normal; o padrão antes do 1º pedido)
const CARTAS_POR_NIVEL: int = 3
# ESCOPO §3 item 5: cada passiva também vai até o nível 5
const NIVEL_MAX_PASSIVA: int = 5
# ESCOPO §3 item 5: as 4 passivas (id usado no código e no ícone assets/ui/icones/<id>.png)
const PASSIVAS: Array[String] = ["area", "cadencia", "ima", "velocidade"]

const NOME_PASSIVA := {
	"area": "Área",
	"cadencia": "Cadência",
	"ima": "Ímã",
	"velocidade": "Velocidade",
}
const DESCRICAO_PASSIVA := {
	"area": "Vassoura e rede alcançam +15% de área.",
	"cadencia": "Todas as armas disparam 10% mais rápido.",
	"ima": "Puxa as gemas de mais longe (+40 px).",
	"velocidade": "Você anda 8% mais rápido.",
}

# Bônus por nível de cada passiva (somados: nível 3 de área = +45%)
const BONUS_AREA_POR_NIVEL: float = 0.15
const BONUS_CADENCIA_POR_NIVEL: float = 0.10
const BONUS_IMA_POR_NIVEL: float = 40.0
const BONUS_VELOCIDADE_POR_NIVEL: float = 0.08

# --- Raridade das cartas (ESCOPO §5 Etapa 2e, 2026-11-24) ---
# Toda carta (menos a evolução) recebe uma raridade SORTEADA, que multiplica a força da
# melhoria. Por que sorteio e não "loot box": o PESO do sorteio vem do resultado da TRIAGEM
# (separar certo = chance maior de carta forte). A recompensa continua vindo da habilidade.
const RARIDADES: Array[String] = ["comum", "incomum", "rara", "epica", "lendaria"]
# ESCOPO §5 Etapa 2e: multiplicador da força da melhoria por raridade
const MULT_RARIDADE := {
	"comum": 1.0,
	"incomum": 1.3,
	"rara": 1.6,
	"epica": 2.0,
	"lendaria": 2.5,
}
const NOME_RARIDADE := {
	"comum": "Comum",
	"incomum": "Incomum",
	"rara": "Rara",
	"epica": "Épica",
	"lendaria": "Lendária",
	"evolucao": "Evolução",
}
# Cor do texto da raridade (carta, popup de item, HUD). Nenhuma é cor de lixeira pura.
const COR_RARIDADE := {
	"comum": Color(0.85, 0.85, 0.85),
	"incomum": Color(0.55, 0.95, 0.55),
	"rara": Color(0.45, 0.75, 1.0),
	"epica": Color(0.8, 0.5, 1.0),
	"lendaria": Color(1.0, 0.75, 0.2),
	"evolucao": Color(1.0, 0.82, 0.2),
}
# ESCOPO §5 Etapa 2e: pesos do sorteio (na ordem de RARIDADES) por QUALIDADE da triagem.
#   perfeita = a triagem acertou tudo; normal = metade ou mais; ruim = menos da metade.
#   bueiro / chefe = recompensa do bueiro consertado e do ecoponto grátis do chefe (com peso
#   para as altas, ESCOPO §5 Etapa 2f). Somas = 100 (lê como porcentagem).
# Multiplicador esperado: ruim ~1,11; normal ~1,25; perfeita ~1,51 (bueiro ~1,71, chefe ~1,76).
const PESOS_RARIDADE := {
	"ruim": [72, 20, 7, 1, 0],
	"normal": [52, 26, 14, 6, 2],
	"perfeita": [24, 28, 24, 16, 8],
	"bueiro": [0, 30, 35, 23, 12],
	"chefe": [0, 25, 35, 25, 15],
	# ESCOPO §5 Etapa 2.5: bueiro consertado com a chave de grifo (carta melhor)
	"bueiro_grifo": [0, 20, 35, 28, 17],
}
const QUALIDADE_PADRAO: String = "normal"
# Armas: cada carta de arma (nova ou subir) acima de comum soma (mult - 1) × isto ao
# multiplicador de DANO daquela arma (uma "Rara" soma +30% de dano na arma).
# Por que no dano: os níveis das armas são tabelas fixas; o dano é a força mais fácil de ler.
const BONUS_DANO_ARMA_POR_RARIDADE: float = 0.5
# Evolução: a moldura dourada própria (assets/ui/carta_evolucao.png), fora do sorteio
const RARIDADE_EVOLUCAO: String = "evolucao"
# Sem carta_evolucao.png, usa a moldura épica tingida de dourado
const RARIDADE_RESERVA_EVOLUCAO: String = "epica"
# Sem a moldura de uma raridade, usa a comum tingida com a cor da raridade
const RARIDADE_RESERVA: String = "comum"

# ESCOPO §5 Etapa 2f: bueiro consertado = 1 escolha entre 3 cartas, sem triagem
const CARTAS_BONUS: int = 3

# Tempo em que as cartas aparecem mas ainda não aceitam tecla. Por quê: o jogador acabou de
# apertar 1 a 6 na triagem; sem esse atraso ele escolheria carta sem querer.
const ATRASO_ACEITAR_CARTA_SEG: float = 0.4
