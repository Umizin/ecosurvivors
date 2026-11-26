extends RefCounted
## Ambiente vivo do mapa (ESCOPO §5 Etapa 2.6, 2026-11-25): ciclo de dia e noite, postes que
## acendem, vento e ciclistas na ciclovia. TUDO só aparência: nenhuma regra do jogo muda com a
## hora do dia (o jogo sério não pode ficar mais fácil ou mais difícil por causa da luz).
## Código: scripts/sistemas/ciclo_dia.gd, scripts/entidades/vento.gd,
## scripts/sistemas/ciclistas.gd, scripts/entidades/ciclista.gd e arena_viva.gd.

# --- Ciclo de dia e noite ---
# A curva é por FRAÇÃO da partida (0 = início, 1 = fim), para valer também no modo de teste
# curto. Com 5 min: 0,35 = 1:45, 0,58 = 2:54, 0,68 = 3:24, 0,78 = 3:54.
# Começa à tarde (luz quente normal), entardece (laranja/rosado) e anoitece (azul escuro).
const CHAVES_CICLO: Array[float] = [0.0, 0.35, 0.58, 0.68, 0.78, 1.0]
# Cor do CENÁRIO (chão e objetos): é a que mais escurece
const CORES_CENARIO: Array[Color] = [
	Color(1.0, 0.98, 0.94), # tarde
	Color(1.0, 0.94, 0.84), # tarde mais quente
	Color(1.0, 0.82, 0.70), # pôr do sol (laranja)
	Color(0.80, 0.60, 0.74), # crepúsculo (rosado/lilás)
	Color(0.47, 0.52, 0.80), # noite
	Color(0.42, 0.47, 0.76), # noite fechada
]
# REFLEXO do céu na água da lagoa (shaders/lagoa_reflexo.gdshader): cor SOMADA aos pixels de
# água, já com a luz do cenário; o alfa é a força. Laranja/rosa no pôr do sol, azul à noite.
const CORES_LAGOA: Array[Color] = [
	Color(1.0, 1.0, 1.0, 0.0), # tarde: sem reflexo
	Color(1.0, 0.85, 0.6, 0.06),
	Color(1.0, 0.55, 0.42, 0.22), # pôr do sol
	Color(0.85, 0.45, 0.75, 0.2), # crepúsculo
	Color(0.25, 0.32, 0.65, 0.12), # noite
	Color(0.22, 0.28, 0.6, 0.1),
]
# Água = pixel com azul maior que vermelho + esta margem (a areia é alaranjada)
const MARGEM_COR_AGUA: float = 0.02
# Cor dos MONSTRINHOS, gemas, tampinhas, ecopontos, pets e do jogador. Escurece POUCO de
# propósito: o jogo é de reconhecer objetos, então eles nunca podem sumir no escuro. A
# diferença para o cenário (bem mais escuro) faz os itens "saltarem" do fundo à noite.
const CORES_ENTIDADES: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(1.0, 1.0, 1.0),
	Color(1.0, 0.96, 0.93),
	Color(0.96, 0.92, 0.97),
	Color(0.88, 0.90, 1.0),
	Color(0.86, 0.89, 1.0),
]
# "Quanto é noite" (0 a 1): sobe de INICIO_NOITE até NOITE_COMPLETA. Controla o brilho dos
# halos dos postes e do jogador.
const INICIO_NOITE: float = 0.62
const NOITE_COMPLETA: float = 0.78
# Os postes acendem ao anoitecer: o 1º em LIMIAR_POSTES e cada um seguinte um pouquinho
# depois (efeito de "acendendo em sequência" ao longo da orla)
const LIMIAR_POSTES: float = 0.66
const ATRASO_ENTRE_POSTES: float = 0.003
# Grupo dos nós de entidades que recebem CORES_ENTIDADES (cenas/jogo.tscn)
const GRUPO_LUZ_ENTIDADES := "luz_entidades"

# --- Luz dos postes e do jogador (sprites de luz ADITIVA, não PointLight2D) ---
# Por que sprite e não PointLight2D: o mundo é desenhado num SubViewport que compartilha o
# World2D com a tela; uma luz 2D teria de valer nos dois e o renderer Compatibility limita as
# luzes por item. Uma mancha aditiva no chão faz o mesmo efeito, barata e previsível.
# Textura gerada por código (gradiente radial em degraus = cara de pixel art)
const TAMANHO_TEXTURA_LUZ: int = 32
const DEGRAUS_LUZ: Array[float] = [0.0, 0.35, 0.65, 1.0]
const ALFAS_LUZ: Array[float] = [1.0, 0.55, 0.22, 0.0]
# Halo do poste no chão: raio (px de arte), achatamento (perspectiva top-down) e cor
const RAIO_LUZ_POSTE_PX: float = 46.0
const ACHATAMENTO_LUZ: float = 0.55
const COR_LUZ_POSTE := Color(1.0, 0.82, 0.45, 0.5)
# Centro do halo no chão, a partir do pé do poste (px de arte): embaixo da luminária, que no
# poste novo fica à esquerda do mastro e no antigo à direita
const DESLOCAMENTO_LUZ_POSTE := Vector2(-11, -2)
const DESLOCAMENTO_LUZ_POSTE_ANTIGO := Vector2(11, -2)
# Poste ANTIGO aceso (não tem PNG "aceso"): o código clareia o vidro da luminária em cada
# quadro (região em px do quadro de 32x96) na direção desta cor, e põe um brilho pequeno nela
const REGIAO_LAMPADA_ANTIGA := Rect2i(16, 13, 12, 3)
const COR_LAMPADA_ACESA := Color(1.0, 0.93, 0.55)
const FORCA_CLAREAR_LAMPADA: float = 0.8
const LUMINARIA_ANTIGA_DESLOCAMENTO := Vector2(11, -79) # do pé até o vidro (px de arte)
const RAIO_BRILHO_LAMPADA_PX: float = 9.0
const COR_BRILHO_LAMPADA := Color(1.0, 0.9, 0.5, 0.7)
# Brilho suave em volta do jogador à noite (ajuda a achar o personagem e os itens perto dele)
const RAIO_LUZ_JOGADOR_PX: float = 44.0
const COR_LUZ_JOGADOR := Color(0.9, 0.9, 1.0, 0.28)

# --- Vento (shader barato; ver shaders/vento_vegetacao.gdshader e vento_tecido.gdshader) ---
# Vegetação: inclinação da copa (px de deslocamento por px de altura acima do pé). O pé
# nunca anda (altura 0 = deslocamento 0).
const INCLINACAO_VENTO: float = 0.018
const VELOCIDADE_VENTO: float = 1.4
# Semente fixa das rajadas (o vento é igual em toda partida)
const SEMENTE_VENTO: int = 2611
# Fase por posição no mundo (cada árvore balança num tempo diferente)
const FASE_POR_PX: float = 0.011
# Rajada: a cada RAJADA_MIN..MAX s, um sopro de RAJADA_DURACAO_SEG que soma GANHO_RAJADA à
# inclinação (envelope em seno: sobe e desce suave)
const RAJADA_MIN_SEG: float = 6.0
const RAJADA_MAX_SEG: float = 14.0
const RAJADA_DURACAO_SEG: float = 2.2
const GANHO_RAJADA: float = 0.022
# Tecido (bandeira do poste e malha da rede): deslocamento em px INTEIROS (pixel art)
const AMPLITUDE_TECIDO_PX: float = 1.4
const VELOCIDADE_TECIDO: float = 3.2
const ONDAS_TECIDO: float = 0.35
const GANHO_RAJADA_TECIDO: float = 0.8
# Região do tecido em cada sprite (x0, y0, x1, y1 em px da arte; medido nos PNGs)
const REGIAO_BANDEIRA := Vector4(25, 31, 44, 51)
const REGIAO_REDE := Vector4(23, 16, 106, 36)
const REGIAO_REDE_ANTIGA := Vector4(12, 11, 117, 46)
enum ModoTecido { BANDEIRA, REDE }

# --- Ciclistas na ciclovia (só decoração: sem colisão, não é atacado, não atrapalha) ---
const PASTA_NPC_PIXELLAB := "res://assets/npc/pixellab/"
# Os 2 ciclistas: tira de 4 quadros indo para a direita (para a esquerda, flip_h)
const CICLISTAS: Array[Dictionary] = [
	{"arquivo": "ciclista_bike_leste_frames.png", "pe": Vector2(21, 60)},
	{"arquivo": "ciclista_bike2_leste_frames.png", "pe": Vector2(27, 63)},
]
const QUADROS_CICLISTA: int = 4
const FPS_CICLISTA: float = 8.0
# Um ciclista a cada INTERVALO_MIN..MAX s (o 1º mais cedo, para aparecer logo)
const PRIMEIRO_CICLISTA_SEG: float = 5.0
const INTERVALO_CICLISTA_MIN_SEG: float = 10.0
const INTERVALO_CICLISTA_MAX_SEG: float = 20.0
# Velocidade (px do mundo/s). O gari anda a ~260: a bike passa sem pressa.
const VELOCIDADE_CICLISTA_MIN: float = 150.0
const VELOCIDADE_CICLISTA_MAX: float = 200.0
# Chance de ir para a direita (senão, para a esquerda)
const CHANCE_IR_PARA_LESTE: float = 0.5
# Mão de direção (Brasil): quem vai para a direita usa a faixa de BAIXO; para a esquerda, a de
# cima. Linha ABSOLUTA do pé, em tiles (a ciclovia vai de 27,5 a 29,5; a faixa amarela em 28,5)
const LINHA_PE_CICLISTA_LESTE: float = 29.25
const LINHA_PE_CICLISTA_OESTE: float = 28.4
# Nasce e some fora do mapa (px do mundo além da borda)
const MARGEM_CICLISTA: float = 120.0
# Campainha: chance por travessia; toca quando o ciclista está na tela
const CHANCE_CAMPAINHA: float = 0.45
const SOM_CAMPAINHA := "bike_campainha"
# Grupo da camada y-sort de decoração onde os ciclistas entram (arena_viva.gd)
const GRUPO_CAMADA_DECORACAO := "camada_decoracao"
