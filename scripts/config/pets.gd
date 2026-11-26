extends RefCounted
## Pets da fauna da lagoa (ESCOPO §5 Etapa 2h, 2026-11-25). Fraquinhos de propósito: ajudam
## um pouco no combate, nunca na triagem (.claude/rules/jogo-serio.md). Quem compra é a loja
## (preços em config/meta.gd PETS); quem escolhe é a tela de seleção.

# --- Seguir "solto" (ESCOPO §5 Etapa 2.5, 2026-11-25: antes ficavam colados no jogador) ---
# O pet escolhe um PONTO DE PASSEIO em volta do jogador (num anel entre a folga mínima e a
# máxima) e anda até ele devagar; chegou ou deu o tempo, escolhe outro perto do anterior.
# Se o jogador se afasta demais, o pet corre de volta. Nunca entra no "espaço pessoal".
const FOLGA_MIN: float = 90.0
const FOLGA_MAX: float = 140.0
# Passou disto do jogador: corre de volta (mais rápido que o jogador, que anda a 240 px/s)
const DISTANCIA_VOLTAR: float = 220.0
const VELOCIDADE_PASSEIO: float = 55.0
const VELOCIDADE_VOLTAR: float = 300.0
# Raio em volta do jogador que o pet não atravessa (é empurrado para fora)
const RAIO_PESSOAL: float = 56.0
# Tempo em cada ponto de passeio (andando até ele e depois parado) antes de sortear outro (s)
const PASSEIO_TEMPO_MIN_SEG: float = 1.5
const PASSEIO_TEMPO_MAX_SEG: float = 3.5
# O ponto novo fica no máximo a este ângulo do atual (em volta do jogador): o pet dá a volta
# aos poucos em vez de cruzar por cima do jogador
const PASSEIO_ANGULO_MAX_RAD: float = 1.2
# Ponto de descanso inicial (atrás e ao lado do jogador, dentro do anel)
const DESLOCAMENTO_DESCANSO := Vector2(-104.0, 40.0)
# Velocidade máxima do pet quando está fazendo algo (ataque/busca), px/s
const VELOCIDADE_ACAO: float = 200.0
# Dano de todos os pets (ESCOPO §5 Etapa 2h: "fraquinhos")
const DANO_PET: int = 1
# Acertou: encostou a esta distância do alvo
const DISTANCIA_ENCOSTAR: float = 20.0
# Desiste de uma ação que demora mais que isto (o alvo fugiu)
const TEMPO_MAX_ACAO_SEG: float = 2.0

# Capivara: cabeçada LENTA no monstrinho mais próximo dela
const CAPIVARA_INTERVALO_SEG: float = 2.6
const CAPIVARA_ALCANCE: float = 170.0
const CAPIVARA_VELOCIDADE: float = 150.0

# Garça: bica DE LONGE (sem sair do lugar) um monstrinho por vez
const GARCA_INTERVALO_SEG: float = 1.9
const GARCA_ALCANCE: float = 260.0
# Duração do traço do bico desenhado até o alvo
const GARCA_DURACAO_BICADA_SEG: float = 0.15
const COR_BICADA := Color(1.0, 0.95, 0.8, 0.9)

# Caranguejo: belisca quem chega PERTO DO JOGADOR (fica colado nele)
const CARANGUEJO_INTERVALO_SEG: float = 0.9
# 2026-11-25: o caranguejo passeia solto como os outros; o raio do beliscão continua
# contado a partir do JOGADOR (ele protege você mesmo um pouco longe)
const CARANGUEJO_RAIO: float = 90.0

# Tartaruga: busca gemas e tampinhas no chão e "entrega" (elas voam até o jogador)
const TARTARUGA_ALCANCE: float = 420.0
const TARTARUGA_VELOCIDADE: float = 170.0

# Som "pet" ocasional: no máximo 1 a cada N segundos (com a horda, o pet age o tempo todo)
const INTERVALO_MIN_SOM_SEG: float = 6.0

# Arte: 4 quadros de 32 px olhando para a DIREITA (vira para a esquerda com flip)
const FPS_PET: float = 6.0
const ESCALA_PET: float = 2.0
# Tamanho do retrato na tela de seleção e na loja
const ESCALA_RETRATO_PET: float = 3.0

# --- Arte PixelLab (lote 2, 2026-11-25): parada, animada por código (ESCOPO §6) ---
# Mesma escala do resto do mundo (ARTE.ESCALA_ARTE_MUNDO): o pet fica menor que o jogador
# porque o bicho ocupa 25-41 px do canvas e o personagem 45-47 px.
# Andando: um pulinho por passo; parado: respiração lenta (achata e estica de leve)
const PASSOS_SEG_PET: float = 4.0
const QUIQUE_PET_PX: float = 2.0
const SQUASH_PET: float = 0.06
const RESPIRA_SEG_PET: float = 1.6
const RESPIRA_ESCALA_PET: float = 0.04
# Abaixo disto (px por passo de física) o pet conta como parado (olha para baixo, south)
const MOVIMENTO_MIN_PET_PX: float = 0.3
# Retrato PixelLab: o south recortado no bicho e ampliado em escala inteira até caber
# neste lado (mesmo tamanho na tela do retrato antigo de 32 px x 3)
const LADO_RETRATO_PET_PX: float = 96.0
