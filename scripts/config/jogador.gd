extends RefCounted
## Números do personagem (ESCOPO §3 ciclo central).

# ESCOPO §3 item 1: velocidade de caminhada na orla (pixels por segundo)
const VELOCIDADE: float = 240.0
# Tamanho do corpo (colisão e desenho)
const RAIO_CORPO: float = 22.0

# ESCOPO §5 Etapa 2a (movimento sem "travar"): aceleração e freada CURTAS. Responde quase
# na hora (não "patina"), mas sem o tranco de 0 -> 240 px/s num único quadro.
# Segundos para ir de parado à velocidade máxima
const TEMPO_ACELERAR_SEG: float = 0.08
# Segundos para parar soltando as teclas (um pouco mais curto: parar precisa ser preciso)
const TEMPO_FREAR_SEG: float = 0.06
# Câmera: suavização LEVE (o padrão do Godot, 5, atrasa ~50 px e parece "lag").
# Quanto maior, mais grudada no jogador.
const VELOCIDADE_SUAVIZAR_CAMERA: float = 10.0

# Folha de sprites do personagem (assets/jogador/jogador_folha.png, 160x128):
# 5 colunas [parado, andar 1-4] x 4 linhas [baixo, esquerda, direita, cima], quadros 32x32
const FOLHA_COLUNAS: int = 5
const FOLHA_LINHAS_DIRECAO: Array[String] = ["baixo", "esquerda", "direita", "cima"]
const FOLHA_QUADROS_ANDAR: int = 4
# Som de passo a cada N quadros da animação de andar (o pé toca a areia 2× por ciclo de 4)
const QUADROS_POR_PASSO: int = 2

# Habilidades dos chefes (ESCOPO §5 Etapa 2i, 2026-11-25): o empurrão (vento, quique, maré)
# soma à velocidade de andar e some sozinho. Quanto maior, mais rápido ele acaba (por s).
const FREADA_EMPURRAO: float = 5.0
# Abaixo disto (px/s) o empurrão zera
const EMPURRAO_MINIMO: float = 5.0
# Tinta do personagem preso no plástico grudento (só aparência)
const COR_LENTO := Color(0.8, 0.85, 1.0)
