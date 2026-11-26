extends RefCounted
## Tamanho e cenário do mapa (ESCOPO §6 direção de arte e §5 Etapa 2b).
## Desde 2026-11-25 o mapa é a orla da LAGOA de Maricá (assets/cenario/marica/), montado em
## scripts/entidades/arena_marica.gd. A praia de mar antiga (assets/cenario/) continua
## acessível pela constante USAR_MAPA_MARICA = false (fallback).

# ESCOPO §5 Etapa 2b: true = orla da lagoa de Maricá; false = praia de mar antiga
const USAR_MAPA_MARICA: bool = true
# ESCOPO §5 Etapa 2.6: arte do PixelLab (lote 5) x arte antiga feita por script. As escolhas são
# INDEPENDENTES (chão, cada objeto e os coletáveis). Dia e noite, vento, postes acendendo e
# ciclistas funcionam em qualquer combinação (scripts/entidades/arena_viva.gd).
# Sem o PNG novo, cada parte cai sozinha na arte antiga.
# Decisão do usuário (2026-11-25, vendo o mapa): chão ANTIGO; quiosque, postes, rede e coqueiros
# ANTIGOS; ecoponto e bueiro NOVOS; os demais objetos NOVOS (combinam com o chão antigo).
# Chão: true = tiles Wang (marica_pixellab/tiles/); false = tileset_marica.png + montanhas
const CHAO_PIXELLAB: bool = false
# Objetos, um a um: true = marica_pixellab/; false = a versão antiga. Os que não existiam no
# mapa antigo de Maricá: o coqueiro antigo é o da praia de mar (assets/cenario/coqueiro.png);
# pedras, arbustos e letreiro 3D não têm versão antiga (false = não aparecem).
const OBJETO_NOVO: Dictionary = {
	"poste": false,
	"quiosque": false,
	"rede_volei": false,
	"coqueiro": false,
	"amendoeira": true,
	"banco": true,
	"lixeira": true,
	"bicicletario": true,
	"barco": true,
	"pedras": true,
	"arbustos": true, # só com o chão novo (precisam da faixa de grama)
	"letreiro_3d": true,
}
# Coletáveis e objetos de jogo (ecoponto, bueiro, tampinha, gema, moeda): true = assets/mapa/pixellab/
const COLETAVEIS_PIXELLAB: bool = true

# Tile da pixel art (32 px nos dois tilesets)
const TAMANHO_TILE: int = 32
# Escala inteira do cenário na tela (1 pixel de arte = 2x2 unidades do mundo, igual aos sprites)
const ESCALA_CENARIO: int = 2
# Lado de 1 tile em unidades do mundo (64)
const TILE_MUNDO: float = TAMANHO_TILE * ESCALA_CENARIO
const COLUNAS: int = 40

# --- Orla de Maricá: faixas de cima para baixo (em linhas de tile) ---
# montanhas (fundo com parallax) > lagoa > beira > areia molhada > areia (quadras de vôlei)
# > meio-fio > calçadão (letreiro MARICÁ) > ciclovia (borda, faixa, borda) > meio-fio > asfalto
const MARICA_LINHAS_MONTANHA: int = 4 # montanhas_fundo.png tem 128 px = 4 tiles
const MARICA_LINHAS_LAGOA: int = 2
const MARICA_LINHAS_AREIA: int = 15
const MARICA_LINHAS_CALCADAO: int = 3
const MARICA_LINHAS_ASFALTO: int = 2 # 1 com faixa amarela + 1 liso
const MARICA_LINHA_BEIRA: int = MARICA_LINHAS_MONTANHA + MARICA_LINHAS_LAGOA
const MARICA_LINHA_MOLHADA: int = MARICA_LINHA_BEIRA + 1
const MARICA_LINHA_AREIA: int = MARICA_LINHA_MOLHADA + 1
const MARICA_LINHA_MEIO_FIO: int = MARICA_LINHA_AREIA + MARICA_LINHAS_AREIA
const MARICA_LINHA_CALCADAO: int = MARICA_LINHA_MEIO_FIO + 1
const MARICA_LINHA_CICLOVIA: int = MARICA_LINHA_CALCADAO + MARICA_LINHAS_CALCADAO # 3 linhas
const MARICA_LINHA_MEIO_FIO_RUA: int = MARICA_LINHA_CICLOVIA + 3
const MARICA_LINHA_ASFALTO: int = MARICA_LINHA_MEIO_FIO_RUA + 1
const MARICA_LINHAS: int = MARICA_LINHA_ASFALTO + MARICA_LINHAS_ASFALTO

# --- Praia antiga (fallback): mar no topo e calçadão embaixo ---
const ANTIGA_LINHAS: int = 25
const LINHAS_MAR: int = 3
const LINHAS_CALCADAO: int = 2

const LINHAS: int = MARICA_LINHAS if USAR_MAPA_MARICA else ANTIGA_LINHAS
# Tamanho total do mapa em unidades do mundo (a câmera segue o jogador dentro dele)
const LARGURA: float = COLUNAS * TILE_MUNDO
const ALTURA: float = LINHAS * TILE_MUNDO
# ESCOPO §3 item 5: linha da ÁGUA (lagoa; no fallback, o mar), para onde os itens escapam.
# É o meio da faixa da beira, onde a espuma encontra a areia no desenho.
const ALTURA_LAGOA: float = ((MARICA_LINHA_BEIRA if USAR_MAPA_MARICA else LINHAS_MAR) + 0.5) * TILE_MUNDO
# Limite de baixo da área jogável. Na orla de Maricá o jogador ANDA NO CALÇADÃO (o letreiro
# MARICÁ fica à vista e o calçadão é onde o lixo da orla se acumula de verdade), mas não
# entra na ciclovia nem na rua: elas ficam como moldura do mapa.
const ALTURA_JOGAVEL: float = (MARICA_LINHA_CICLOVIA * TILE_MUNDO) if USAR_MAPA_MARICA else ANTIGA_LINHAS * TILE_MUNDO
# Margem da borda que o jogador (e os spawns) não atravessam
const MARGEM: float = 30.0
# Ponto de nascimento do jogador: no meio da área jogável
const NASCIMENTO := Vector2(LARGURA * 0.5, (ALTURA_LAGOA + ALTURA_JOGAVEL) * 0.5)

# --- Tiles da orla de Maricá (tileset_marica.png, 8 colunas; ver tileset_marica.txt) ---
const MARICA_AREIA: Array[Vector2i] = [Vector2i(6, 0), Vector2i(7, 0), Vector2i(0, 1), Vector2i(4, 3)]
const MARICA_AREIA_MOLHADA := Vector2i(5, 0)
const MARICA_QUADRA_H := Vector2i(1, 1)
const MARICA_QUADRA_V := Vector2i(2, 1)
const MARICA_QUADRA_CANTO_SE := Vector2i(3, 1)
const MARICA_QUADRA_CANTO_SD := Vector2i(4, 1)
const MARICA_QUADRA_CANTO_IE := Vector2i(5, 1)
const MARICA_QUADRA_CANTO_ID := Vector2i(6, 1)
const MARICA_MEIO_FIO_AREIA := Vector2i(0, 2)
const MARICA_CALCADAO: Array[Vector2i] = [Vector2i(1, 2), Vector2i(2, 2), Vector2i(5, 3)]
const MARICA_CICLOVIA_FAIXA := Vector2i(3, 2)
const MARICA_CICLOVIA_BORDA_CIMA := Vector2i(5, 2)
const MARICA_CICLOVIA_BORDA_BAIXO := Vector2i(6, 2)
const MARICA_CICLOVIA_BICICLETA := Vector2i(7, 2)
const MARICA_MEIO_FIO_RUA := Vector2i(0, 3)
const MARICA_ASFALTO: Array[Vector2i] = [Vector2i(1, 3), Vector2i(7, 3)]
const MARICA_ASFALTO_FAIXA := Vector2i(2, 3)
# lagoa_var_anim.png: 4 variações (linhas) x 4 quadros (colunas), sorteia a linha por célula
const MARICA_VARIACOES_LAGOA: int = 4
# A cada N colunas, a faixa da ciclovia mostra o desenho da bicicleta
const MARICA_COLUNAS_ENTRE_BICICLETAS: int = 9
# Chance de um tile de asfalto ser o "remendo" (o resto é o liso)
const MARICA_CHANCE_REMENDO: float = 0.08

# Montanhas ao fundo (parallax): 0 = parada no mapa; 1 = presa na câmera. 0,6 = andam a 40%
# da velocidade do mapa, parecendo longe.
const PARALLAX_MONTANHAS: float = 0.6

# Quadras de vôlei (linhas pintadas na areia + rede_volei.png): coluna e linha do canto de
# cima à esquerda (linha contada a partir do começo da areia), tamanho em tiles
const QUADRAS: Array[Vector2i] = [Vector2i(8, 4), Vector2i(27, 6)]
const QUADRA_COLUNAS: int = 4
const QUADRA_LINHAS: int = 6

# Letreiro "MARICÁ" pintado no piso do calçadão: coluna do centro de cada um
const LETREIROS_COLUNA: Array[float] = [13.0, 29.5]

# Props (ESCOPO §5 Etapa 2b). Colunas em tiles (fração = meio tile). Sem colisão.
# Postes com bandeirinha: em intervalo regular ao longo do calçadão, na borda com a areia
const POSTE_PRIMEIRA_COLUNA: float = 2.0
const POSTE_INTERVALO_COLUNAS: float = 5.0
# Fração da linha do calçadão em que cada prop pisa (0 = topo do calçadão)
const POSTE_LINHA: float = 0.35
const AMENDOEIRAS_COLUNA: Array[float] = [4.5, 21.5, 37.0]
const AMENDOEIRA_LINHA: float = 2.7
const BANCOS_COLUNA: Array[float] = [7.5, 19.0, 35.0]
const BANCO_LINHA: float = 2.75
# A lixeira da orla fica ao lado de cada banco
const LIXEIRA_DESLOCAMENTO_COLUNAS: float = 1.5
const BICICLETARIOS_COLUNA: Array[float] = [24.5]
# Quiosques: na areia, encostados no meio-fio (linha da areia contada do começo dela)
const QUIOSQUES_COLUNA: Array[float] = [3.5, 18.0, 34.0]
const QUIOSQUE_LINHA_AREIA: float = 14.6
# Barcos de pesca na lagoa (coluna, linha a partir do topo da lagoa)
const BARCOS: Array[Vector2] = [Vector2(9.0, 0.7), Vector2(31.0, 1.3)]
# Balanço do barco na água (px de arte e segundos por ida e volta)
const BALANCO_BARCO_PX: float = 1.0
const PERIODO_BALANCO_BARCO_SEG: float = 2.4

# Âncora (o "pé" no chão) de cada prop, em pixels da arte (docs/arte/creditos-arte.md)
const PE_POSTE := Vector2(11, 93)
const PE_AMENDOEIRA := Vector2(48, 124)
const PE_QUIOSQUE := Vector2(48, 92)
const PE_REDE_VOLEI := Vector2(64, 58)
const QUADROS_POSTE: int = 4
const FPS_POSTE: float = 5.0
# Props mais altos que isto (px de arte) passam NA FRENTE do personagem quando ele está
# atrás (acima do pé). Os baixos (banco, lixeira) ficam sempre embaixo.
const ALTURA_PROP_ALTO_PX: int = 48

# --- Orla PixelLab (ESCOPO §5 Etapa 2.6): tiles Wang de CANTOS ---
# O mapa é uma grade de VÉRTICES (COLUNAS+1 x LINHAS+1); cada vértice tem um terreno e cada
# célula escolhe o tile pelos 4 cantos (ver assets/cenario/marica_pixellab/tiles/LEIAME.md).
# A fronteira de dois terrenos aparece no MEIO da linha de células entre os vértices, por
# isso as linhas abaixo são de vértice. As faixas e a área jogável são as mesmas do mapa antigo:
# a água acaba em ~6,5 linhas (= ALTURA_LAGOA) e o calçadão em 27,5 (ALTURA_JOGAVEL = 27).
const PASTA_TILES_PIXELLAB := "res://assets/cenario/marica_pixellab/tiles/"
const PASTA_CENARIO_PIXELLAB := "res://assets/cenario/marica_pixellab/"
enum Terreno { LAGOA, MOLHADA, SECA, CALCADAO, CICLOVIA, GRAMA, ASFALTO }
# Par (lower, upper) -> folha. Os "_cor" são a versão com a cor corrigida (LEIAME).
const PARES_WANG: Array[Dictionary] = [
	{"lower": Terreno.LAGOA, "upper": Terreno.MOLHADA, "folha": "lagoa_areia_molhada.png"},
	{"lower": Terreno.MOLHADA, "upper": Terreno.SECA, "folha": "areia_molhada_areia_seca.png"},
	{"lower": Terreno.SECA, "upper": Terreno.CALCADAO, "folha": "areia_calcadao.png"},
	{"lower": Terreno.CALCADAO, "upper": Terreno.CICLOVIA, "folha": "calcadao_ciclovia_cor.png"},
	{"lower": Terreno.CICLOVIA, "upper": Terreno.GRAMA, "folha": "ciclovia_grama_cor.png"},
	{"lower": Terreno.ASFALTO, "upper": Terreno.GRAMA, "folha": "asfalto_grama_cor.png"},
	{"lower": Terreno.ASFALTO, "upper": Terreno.CALCADAO, "folha": "asfalto_calcadao.png"},
]
# Índice Wang (8*NW + 4*NE + 2*SW + SE) de cada posição da folha 4x4, linha a linha
# (igual nas 7 folhas, conferido nos .json do PixelLab)
const GRADE_WANG: Array = [[13, 10, 4, 12], [6, 8, 0, 1], [11, 3, 2, 5], [15, 14, 9, 7]]
const INDICE_TODO_LOWER: int = 0
const INDICE_TODO_UPPER: int = 15
# Linha de vértice onde cada terreno COMEÇA (de cima para baixo). Lagoa/areia molhada e
# molhada/seca são irregulares: cada coluna sorteia uma das linhas da lista (a 1ª tem peso
# PESO_BORDA_PRINCIPAL). Entre duas fronteiras ficam >= 2 linhas de vértice (o LEIAME pede:
# uma célula só mistura 2 terrenos).
const VERTICES_INICIO_MOLHADA: Array[int] = [7, 6]
const VERTICES_INICIO_SECA: Array[int] = [9, 10]
const PESO_BORDA_PRINCIPAL: float = 0.7
const VERTICE_INICIO_CALCADAO: int = 24
const VERTICE_INICIO_CICLOVIA: int = 28
const VERTICE_INICIO_GRAMA: int = 30
const VERTICE_INICIO_ASFALTO: int = 32
# Terrenos cujo tile cheio pode ser espelhado (textura sem direção; o calçadão tem juntas de
# placa e a ciclovia tem borda, então não). Quebra a repetição sem gastar geração.
const TERRENOS_ESPELHAVEIS: Array[int] = [Terreno.LAGOA, Terreno.MOLHADA, Terreno.SECA, Terreno.GRAMA, Terreno.ASFALTO]
# Faixa amarela tracejada no meio da ciclovia (overlay de 32 px; traço em y = 15..17)
const PIXELLAB_FAIXA_CICLOVIA := "ciclovia_faixa_h.png"
const LINHA_FAIXA_CICLOVIA: int = 28
# Tufos de grama (decalque) por célula de grama cheia
const CHANCE_TUFO: float = 0.35
const PE_TUFO := Vector2(16, 25)

# Objetos PixelLab: arquivo e PÉ (px da arte, do LEIAME). Posições em tiles (coluna, linha
# ABSOLUTA do mapa; fração = parte do tile). Os que existiam no mapa antigo usam as mesmas
# constantes de lugar (postes, amendoeiras, bancos, lixeiras, bicicletário, quiosques, barcos).
const PL_POSTE := "poste.png"
const PL_POSTE_ACESO := "poste_aceso.png"
const PL_PE_POSTE := Vector2(22, 122)
const PL_AMENDOEIRA := "amendoeira.png"
const PL_PE_AMENDOEIRA := Vector2(61, 121)
const PL_COQUEIRO := "coqueiro.png"
const PL_PE_COQUEIRO := Vector2(47, 119)
const PL_REDE_VOLEI := "rede_volei.png"
const PL_PE_REDE_VOLEI := Vector2(64, 51)
const PL_QUADRA_LINHAS := "quadra_volei_linhas.png"
# Canto da fita da quadra em relação ao pé da rede (a rede cruza a fita em y = 68)
const PL_QUADRA_DESLOCAMENTO := Vector2(-44, -70)
const PL_BANCO := "banco.png"
const PL_PE_BANCO := Vector2(32, 38)
const PL_LIXEIRA := "lixeira_orla.png"
const PL_PE_LIXEIRA := Vector2(16, 43)
const PL_BICICLETARIO := "bicicletario.png"
const PL_PE_BICICLETARIO := Vector2(32, 31)
const PL_QUIOSQUE := "quiosque.png"
const PL_PE_QUIOSQUE := Vector2(48, 71)
const PL_BARCO := "barco_pesca.png"
const PL_PE_BARCO := Vector2(47, 43)
const PL_ARBUSTOS: Array[String] = ["arbusto_1.png", "arbusto_2.png"]
const PL_PES_ARBUSTOS: Array[Vector2] = [Vector2(24, 33), Vector2(28, 34)]
const PL_PEDRAS := "pedras_lagoa.png"
const PL_PE_PEDRAS := Vector2(23, 30)
const PL_MARICA_PISO := "marica_piso.png"
const PL_LETREIRO_3D := "letreiro_marica_3d.png"
const PL_PE_LETREIRO_3D := Vector2(259, 140)
const PL_TUFO := "decalques/tufo_grama.png"
# Coqueiros na areia, fora das quadras (coluna, linha absoluta do pé)
const PL_COQUEIROS: Array[Vector2] = [Vector2(4.0, 13.5), Vector2(15.0, 11.5), Vector2(22.5, 19.0), Vector2(34.5, 12.5), Vector2(38.5, 19.5)]
# Arbustos na grama, fora do letreiro (coluna, linha absoluta do pé)
const PL_ARBUSTOS_POS: Array[Vector2] = [Vector2(3.0, 31.0), Vector2(8.5, 30.9), Vector2(31.5, 31.0), Vector2(36.0, 30.9)]
# Pedras na beira da lagoa (coluna, linha absoluta do pé)
const PL_PEDRAS_POS: Array[Vector2] = [Vector2(5.5, 7.6), Vector2(17.0, 7.8), Vector2(26.5, 7.6), Vector2(37.5, 7.8)]
# Os arbustos só existem com o chão novo: o chão antigo não tem faixa de grama (a rua começa
# logo depois da ciclovia).
# Letreiro MARICÁ 3D com o chão NOVO: em pé na GRAMA, no meio do mapa (onde o jogador nasce,
# em x). Fica abaixo da área jogável (linha 27): não bloqueia nada e não tem colisão (como
# todo prop). As letras sobem por cima da ciclovia: os ciclistas passam ATRÁS dele (y-sort).
const PL_LETREIRO_3D_POS := Vector2(20.0, 31.25)
# Letreiro com o chão ANTIGO (sem grama): versão a 1/3 do tamanho (letreiro_marica_3d_pequeno.png,
# reduzido por script do original), em pé na borda de baixo do calçadão, encostado na ciclovia,
# no trecho livre entre o bicicletário e o último banco. Ocupa o lugar do 2º letreiro pintado
# no piso, que some nesse caso (LETREIROS_COLUNA_COM_3D).
const PL_LETREIRO_3D_PEQUENO := "letreiro_marica_3d_pequeno.png"
const PL_PE_LETREIRO_3D_PEQUENO := Vector2(86, 47)
const PL_LETREIRO_3D_PEQUENO_POS := Vector2(29.5, 26.9)
const LETREIROS_COLUNA_COM_3D: Array[float] = [13.0]

# Cores do desenho por código (sem o tileset de Maricá)
const COR_LAGOA := Color(0.28, 0.62, 0.66)
const COR_CALCADAO := Color(0.9, 0.88, 0.82)
const COR_CICLOVIA := Color(0.72, 0.25, 0.22)
const COR_ASFALTO := Color(0.25, 0.25, 0.28)
const COR_MONTANHA := Color(0.55, 0.7, 0.62)

# --- Praia antiga (fallback): tileset_orla.png, atlas 8x2 de 32 px ---
const TILE_AREIA: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]
const TILE_AREIA_CONCHA := Vector2i(2, 0)
const TILE_AREIA_MOLHADA := Vector2i(3, 0)
const TILE_CALCADAO: Array[Vector2i] = [Vector2i(4, 0), Vector2i(5, 0)]
const TILE_MEIO_FIO := Vector2i(6, 0)
# Água e beira animadas (4 quadros de 32 px nos dois mapas)
const QUADROS_ANIM_MAR: int = 4
const SEG_POR_QUADRO_MAR: float = 0.35
# Chance de um tile de areia ter concha (decoração)
const CHANCE_CONCHA: float = 0.04

# Decoração (sem colisão). Semente fixa: o mapa é igual em toda partida.
const SEMENTE_DECORACAO: int = 2026
const QTD_COQUEIROS: int = 7
const QTD_GUARDA_SOIS: int = 6
const QTD_TOALHAS: int = 6
const QTD_QUIOSQUES: int = 2
# Distância mínima entre decorações e do centro (onde o jogador nasce)
const DISTANCIA_MIN_DECORACAO: float = 180.0
const TENTATIVAS_DECORACAO: int = 20
# Linhas de areia livres de decoração junto à beira (onde os itens fogem para a água)
const LINHAS_LIVRES_BEIRA: int = 2

# Cor de fundo caso o tileset não exista (fallback desenhado por código)
const COR_AREIA := Color(0.98, 0.91, 0.72)
const COR_MAR := Color(0.62, 0.85, 0.93)
const COR_BORDA := Color(0.35, 0.28, 0.20)


## Ponto puxado para dentro da área JOGÁVEL (entre a beira da água e o fim do calçadão),
## com uma margem. Usado pelo jogador, pelos spawns, pelo bueiro e pelos ecopontos.
static func limitar_jogavel(p: Vector2, margem: float = MARGEM) -> Vector2:
	return Vector2(
		clampf(p.x, margem, LARGURA - margem),
		clampf(p.y, ALTURA_LAGOA + margem, ALTURA_JOGAVEL - margem)
	)


## true se o ponto está na área jogável (com a margem).
static func e_jogavel(p: Vector2, margem: float = MARGEM) -> bool:
	return limitar_jogavel(p, margem) == p
