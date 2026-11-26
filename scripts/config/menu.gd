extends RefCounted
## Tela principal (menu), remodelada em 2026-11-25 (ESCOPO §5 Etapa 2.5 "tela principal").
## Todos os números da tela ficam aqui: posições em PIXELS DE ARTE do fundo (640x360),
## tempos em segundos. Sem um PNG, a tela usa o fallback (cor lisa, título em texto).

# --- Arte (assets/ui/menu/, créditos em CREDITOS.md) ---
const PASTA := "res://assets/ui/menu/"
const FUNDO := PASTA + "fundo_menu.png"
const LOGO := PASTA + "logo.png"
const NUVENS: Array[String] = [PASTA + "nuvem_1.png", PASTA + "nuvem_2.png", PASTA + "nuvem_3.png"]

# Tamanho do fundo em pixels de arte. A tela mostra o fundo em escala INTEIRA (x2 em 1280x720,
# x3 em 1920x1080), centralizado: escala quebrada deixaria pixels de larguras diferentes.
const TAMANHO_FUNDO := Vector2(640, 360)
# Linha (px de arte) onde a borda deixa de ser céu e vira chão (o gramado/calçadão do PNG)
const LINHA_CHAO_Y: float = 300.0
# Cores das bordas que sobram em volta do fundo (medidas no PNG): céu em cima, calçadão embaixo
const COR_CEU := Color8(141, 99, 109)
const COR_CHAO := Color8(223, 212, 192)

# --- Logo ---
# Canto superior esquerdo do logo (256x96) no fundo: centralizado em x (192 + 128 = 320)
const POSICAO_LOGO := Vector2(192, 20)
const TAMANHO_LOGO := Vector2(256, 96)
# "Pop" de entrada: nasce pequeno e passa do tamanho antes de assentar (TRANS_BACK)
const LOGO_ESCALA_INICIAL: float = 0.3
const LOGO_DURACAO_POP_SEG: float = 0.6
# Flutuação: sobe e desce esta altura (px de arte) num ciclo deste tempo
const LOGO_FLUTUACAO_PX: float = 3.0
const LOGO_CICLO_FLUTUACAO_SEG: float = 2.4
# Sem logo.png: título em texto (tamanho em px de tela)
const FONTE_TITULO_RESERVA: int = 72

# --- Nuvens (parallax lento, em loop) ---
# Faixa do céu onde as nuvens passam (y em px de arte) e velocidade de cada camada (px/s):
# a nuvem menor (mais "longe") anda mais devagar, que é o que dá a sensação de profundidade
const NUVENS_Y: Array[float] = [34.0, 70.0, 12.0]
const NUVENS_VELOCIDADE: Array[float] = [6.0, 4.0, 2.5]
const NUVENS_OPACIDADE: float = 0.9

# --- Desfile na areia ---
# Faixa da areia em y (linha dos pés, px de arte; a areia do PNG vai de 240 a 284)
const AREIA_Y_MIN: float = 258.0
const AREIA_Y_MAX: float = 282.0
# Margem fora da tela onde os bichos nascem e somem (px de arte)
const MARGEM_FORA_PX: float = 56.0
# Quadros de andar (grade 2x2, lida linha a linha). Monstrinho 40, personagem 48.
const LADO_MONSTRO_PX: int = 40
const LADO_PERSONAGEM_PX: int = 48
const PES_MONSTRO_PX: float = 37.0
const PES_PERSONAGEM_PX: float = 47.0
const FPS_ANDAR: float = 8.0
const SUFIXO_ANDAR_LESTE := "_andar_leste_frames.png"
# Um "grupo" = 1 a 3 monstrinhos lado a lado; às vezes um personagem vem atrás perseguindo
const GRUPO_MIN: int = 1
const GRUPO_MAX: int = 3
const ESPACO_NO_GRUPO_PX: float = 30.0
# Cada monstrinho do grupo sobe/desce até isto em relação à linha do grupo (px de arte)
const VARIACAO_Y_GRUPO_PX: float = 4.0
# O primeiro grupo nasce já na tela, entre estas frações da largura (x = mín, y = máx)
const FAIXA_INICIO_MEIO := Vector2(0.3, 0.7)
const VELOCIDADE_MIN: float = 22.0
const VELOCIDADE_MAX: float = 34.0
const CHANCE_PERSEGUIDOR: float = 0.55
# Distância do perseguidor ao último monstrinho do grupo (px de arte)
const DISTANCIA_PERSEGUIDOR_PX: float = 46.0
# Intervalo entre grupos (s) e quantos bichos no máximo ao mesmo tempo
const INTERVALO_GRUPO_MIN_SEG: float = 3.0
const INTERVALO_GRUPO_MAX_SEG: float = 6.0
const MAXIMO_NA_TELA: int = 9
# Pet passeando (bônus): parado no PNG, anda com pulinhos por código
const CHANCE_PET: float = 0.35
const SUFIXO_PET := "_east.png"
const VELOCIDADE_PET: float = 16.0
const PULINHO_PET_PX: float = 2.0
const FREQUENCIA_PULINHO_PET: float = 9.0

# --- Botões e informações ---
const LARGURA_BOTAO: float = 270.0
const ALTURA_BOTAO: float = 46.0
const FONTE_BOTAO: int = 26
const ESPACO_BOTOES: int = 8
# Coluna de botões à direita do logo (px de TELA, a partir da borda direita)
const MARGEM_DIREITA_BOTOES: float = 56.0
# Hover/foco: leve aumento
const ESCALA_HOVER: float = 1.08
const DURACAO_HOVER_SEG: float = 0.08
# Saldo e álbum no canto superior esquerdo, discretos
const FONTE_INFO: int = 20
const MARGEM_INFO: float = 16.0
const TAMANHO_ICONE_MOEDA: float = 24.0
const COR_INFO := Color(1.0, 0.95, 0.8)

# --- Transição ---
const DURACAO_FADE_ENTRADA_SEG: float = 0.35
const DURACAO_FADE_SAIDA_SEG: float = 0.3
const COR_FADE := Color(0.05, 0.03, 0.08)
