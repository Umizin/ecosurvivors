extends RefCounted
## Caminhos da pixel art (créditos em CREDITOS.md). Um lugar só para trocar arquivo.
## Todo uso passa por ResourceLoader.exists: sem o PNG, o jogo cai num desenho por código
## (alguns sprites de arma ainda estão sendo desenhados pelo agent de arte).

const FONTE := "res://assets/terceiros/pixelify_sans/PixelifySans-wght.ttf"

# Cenário
const TILESET_ORLA := "res://assets/cenario/tileset_orla.png"
const MAR_ANIM := "res://assets/cenario/mar_anim.png"
const BEIRA_ANIM := "res://assets/cenario/beira_anim.png"
const COQUEIRO := "res://assets/cenario/coqueiro.png"
const GUARDA_SOL := "res://assets/cenario/guarda_sol.png"
const QUIOSQUE := "res://assets/cenario/quiosque.png"
const TOALHA := "res://assets/cenario/toalha.png"
# Orla da lagoa de Maricá (ESCOPO §5 Etapa 2b; layout em tileset_marica.txt)
const PASTA_MARICA := "res://assets/cenario/marica/"
const TILESET_MARICA := PASTA_MARICA + "tileset_marica.png"
const LAGOA_VAR_ANIM := PASTA_MARICA + "lagoa_var_anim.png"
const BEIRA_LAGOA_ANIM := PASTA_MARICA + "beira_lagoa_anim.png"
const MONTANHAS_FUNDO := PASTA_MARICA + "montanhas_fundo.png"
const LETREIRO_MARICA := PASTA_MARICA + "letreiro_marica.png"
const POSTE_BANDEIRA_ANIM := PASTA_MARICA + "poste_bandeira_anim.png"
const AMENDOEIRA := PASTA_MARICA + "amendoeira.png"
const QUIOSQUE_MARICA := PASTA_MARICA + "quiosque_marica.png"
const BANCO := PASTA_MARICA + "banco.png"
const LIXEIRA_ORLA := PASTA_MARICA + "lixeira_orla.png"
const BICICLETARIO := PASTA_MARICA + "bicicletario.png"
const BARCO_PESCA := PASTA_MARICA + "barco_pesca.png"
const REDE_VOLEI := PASTA_MARICA + "rede_volei.png"

# Personagem
const JOGADOR_FOLHA := "res://assets/jogador/jogador_folha.png"
const JOGADOR_ANIM := "res://assets/jogador/jogador_anim.png"
const JOGADOR_PARADO := "res://assets/jogador/jogador.png"

# Resíduos: <pasta><id>_anim.png (2 quadros) ou <pasta><id>.png
# (o OBJETO real: é o que aparece na triagem e no álbum, onde se aprende o material)
const PASTA_RESIDUOS := "res://assets/residuos/"

# --- Monstrinhos do COMBATE (2026-11-24). Ordem de preferência (VisualResiduo.escolher_arte):
#   1. PixelLab: <PASTA_MONSTROS_PIXELLAB><id>_<south|east|north|west>.png (40x40, parados;
#      a animação é por código). Sem o arquivo de uma direção, usa o _south.
#   2. Monstro antigo por script: <PASTA_MONSTROS_ANTIGOS><id>_monstro_anim.png (4 quadros 32 px)
#   3. Objeto: <PASTA_RESIDUOS><id>_anim.png ou <id>.png
# Os sprites novos entram só colocando o PNG na pasta, sem mexer em código.
const PASTA_MONSTROS_PIXELLAB := "res://assets/residuos/monstros_pixellab/"
const PASTA_MONSTROS_ANTIGOS := "res://assets/residuos/monstros/"
const SUFIXO_MONSTRO_ANTIGO := "_monstro_anim"
const QUADROS_MONSTRO_ANTIGO: int = 4
# Direções geradas no PixelLab, na ordem do enum Direcao abaixo
const DIRECOES_PIXELLAB: Array[String] = ["south", "east", "north", "west"]
enum Direcao { SUL, LESTE, NORTE, OESTE }

# --- Personagens PixelLab: <pasta><id>_<direcao>.png (48x48) e, se houver,
# <pasta><id>_andar_<sul|leste|norte|oeste>_frames.png (grade de quadros do tamanho da
# rotação, lidos linha a linha). Direção sem andar animado ganha passo por código.
const PASTA_PERSONAGENS_PIXELLAB := "res://assets/personagens/pixellab/"
const NOMES_ANDAR_PIXELLAB: Array[String] = ["sul", "leste", "norte", "oeste"]

# "Puf" quando o monstrinho é destruído (5 quadros de 32 px)
const PUF_ANIM := "res://assets/efeitos/puf_anim.png"
const PUF_QUADROS: int = 5

# --- Pixel art nítida (2026-11-24) ---
# Toda arte do MUNDO usa a mesma escala: 1 pixel de arte = 2 unidades do mundo (tiles de
# 32, monstrinhos de 40, gari de 48: todos x2). O mundo é desenhado num SubViewport em que
# 1 pixel = 1 pixel de arte (scripts/ui/mundo_pixel.gd).
const ESCALA_ARTE_MUNDO: int = 2
# Camada de visibilidade (bit) dos nós desenhados no SubViewport do mundo. A tela principal
# não desenha esta camada (senão o mundo apareceria duas vezes).
const CAMADA_VISUAL_MUNDO: int = 2
const GRUPO_MUNDO_PIXEL := "mundo_pixel"
# Camada (bit) dos nós que ficam SÓ na tela cheia (personagem e textos "+10"): o buffer do
# mundo desenha as camadas 1 e 2, então eles precisam sair da camada 1
const CAMADA_VISUAL_TELA_CHEIA: int = 4
const GRUPO_TELA_CHEIA := "tela_cheia"
# CanvasLayer onde a imagem do mundo é mostrada: ATRÁS da camada padrão (0), onde ficam o
# personagem e os textos "+10" em resolução cheia, e do HUD (camadas positivas)
const CAMADA_CANVAS_MUNDO: int = -1
# Prioridade de processo alta: roda DEPOIS da câmera do jogador ter andado neste quadro
const PRIORIDADE_PROCESSO_MUNDO: int = 1000


## Direção de 4 vias pela velocidade (o eixo dominante decide). Parado = SUL (de frente).
static func direcao_por_velocidade(v: Vector2) -> int:
	if v.length_squared() < 0.0001:
		return Direcao.SUL
	if absf(v.x) > absf(v.y):
		return Direcao.LESTE if v.x > 0.0 else Direcao.OESTE
	return Direcao.SUL if v.y > 0.0 else Direcao.NORTE

# Efeitos (spritesheets horizontais; QUADROS = número de quadros)
const GEMA_ANIM := "res://assets/efeitos/gema_xp_anim.png"
# ESCOPO §5 Etapa 2.6: gema do PixelLab (4 quadros de 16 px); sem ela, a antiga
const GEMA_ANIM_PIXELLAB := "res://assets/mapa/pixellab/gema_xp_frames.png"
const GEMA_QUADROS: int = 4
const CONFETE_ANIM := "res://assets/efeitos/confete_anim.png"
const CONFETE_QUADROS: int = 4

# Armas
const JATO_PROJETIL := "res://assets/armas/jato_projetil.png"
const VASSOURA := "res://assets/armas/vassoura.png"
const REDE := "res://assets/armas/rede.png"
const REDE_IMPACTO_ANIM := "res://assets/armas/rede_impacto_anim.png"
const REDE_IMPACTO_QUADROS: int = 4
# Raio do círculo desenhado no último quadro de rede_impacto_anim.png (px de arte, num
# quadro de 64). A escala do sprite faz este raio bater com o raio de área do config.
const REDE_IMPACTO_RAIO_ARTE_PX: float = 28.0
# Armas dos personagens novos e fusões (ESCOPO §5 Etapa 2d). Animações em tiras de 4 quadros;
# andam para a direita (rotação 0). Brancas = tingidas com COR_ARMA; a cortada tem cores fixas.
const BOIA := "res://assets/armas/boia.png"
const BOLA_VOLEI := "res://assets/armas/bola_volei.png"
const BOLA_VOLEI_RASTRO_ANIM := "res://assets/armas/bola_volei_rastro_anim.png"
const ONDA_TOPO_ANIM := "res://assets/armas/onda_topo_anim.png"
const SINO_PULSO_ANIM := "res://assets/armas/sino_pulso_anim.png"
const TSUNAMI_ANIM := "res://assets/armas/tsunami_anim.png"
const CORTADA_RELAMPAGO_ANIM := "res://assets/armas/cortada_relampago_anim.png"
const CICLONE_SONORO_ANIM := "res://assets/armas/ciclone_sonoro_anim.png"
const QUADROS_ARMA_NOVA: int = 4
# Pets (ESCOPO §5 Etapa 2h): <PASTA_PETS><id>_anim.png (4x32x32, olhando para a direita) e
# <id>_retrato.png
const PASTA_PETS := "res://assets/pets/"
# Pets PixelLab (lote 2, 2026-11-25): <PASTA_PETS_PIXELLAB><id>_<south|east>.png, parados
# (canvas 48; a capivara 64). Têm prioridade sobre o _anim.png; a animação é por código.
const PASTA_PETS_PIXELLAB := "res://assets/pets/pixellab/"
# Chefes PixelLab (lote 2): <PASTA_CHEFES_PIXELLAB><id>.png, imagem única animada por código
# (sacolão e pneu 96x96, ilha 128x128). Prioridade sobre os <id>_anim.png antigos.
const PASTA_CHEFES_PIXELLAB := "res://assets/chefes/pixellab/"
const QUADROS_PET: int = 4
# Grupo das gemas e tampinhas no chão (a tartaruga busca)
const GRUPO_COLETAVEIS_CHAO := "coletaveis_chao"
# Poeira do passo do personagem (ESCOPO §5 Etapa 2j), 4 quadros de 16 px
const POEIRA_PASSO_ANIM := "res://assets/efeitos/poeira_passo_anim.png"
const POEIRA_QUADROS: int = 4
# Nó do CHÃO do mundo (cenas/jogo.tscn: Arena): a poeira do passo é posta nele
const GRUPO_CHAO := "chao_mundo"
# Respiração parado do personagem da folha antiga (4 quadros de 32 px, olhando para baixo)
const SUFIXO_IDLE_PERSONAGEM := "_idle_anim.png"
const QUADROS_IDLE_PERSONAGEM: int = 4

# Interface
const PAINEL := "res://assets/ui/painel.png"
const BOTAO_NORMAL := "res://assets/ui/botao_normal.png"
const BOTAO_HOVER := "res://assets/ui/botao_hover.png"
const BOTAO_PRESSIONADO := "res://assets/ui/botao_pressionado.png"
const BARRA_XP_FUNDO := "res://assets/ui/barra_xp_fundo.png"
const BARRA_XP_CHEIA := "res://assets/ui/barra_xp_cheia.png"
# carta_<raridade>.png: comum/incomum/rara/epica/lendaria/evolucao (ESCOPO §5 Etapa 2e)
const PASTA_UI := "res://assets/ui/"
const CARTA_VERSO := "res://assets/ui/carta_verso.png"
const BRILHO_LENDARIO_ANIM := "res://assets/ui/brilho_lendario_anim.png"
# lixeira_<cor>.png e simbolo_<cor>.png
const PASTA_LIXEIRAS := "res://assets/ui/lixeiras/"
# <id>.png (16x16) para armas e passivas
const PASTA_ICONES := "res://assets/ui/icones/"


# --- Etapa 1.5 (todos opcionais: sem o PNG, desenho por código) ---
# Evoluções de arma: sprites brancos tingidos na cor própria da arma
const PASTA_EVOLUCOES := "res://assets/armas/evolucoes/"
const MANGUEIRA := PASTA_EVOLUCOES + "mangueira.png"
const MANGUEIRA_JATO_ANIM := PASTA_EVOLUCOES + "mangueira_jato_anim.png"
const MANGUEIRA_JATO_QUADROS: int = 4
const FURACAO := PASTA_EVOLUCOES + "furacao.png"
const FURACAO_ANIM := PASTA_EVOLUCOES + "furacao_anim.png"
const FURACAO_QUADROS: int = 4
const REDE_ARRASTO := PASTA_EVOLUCOES + "rede_arrasto.png"
const REDE_ARRASTO_ANIM := PASTA_EVOLUCOES + "rede_arrasto_anim.png"
const REDE_ARRASTO_QUADROS: int = 4
# Raio do círculo da arte no quadro de 96 px (a escala faz bater com o raio do config)
const REDE_ARRASTO_RAIO_ARTE_PX: float = 44.0
const FURACAO_RAIO_ARTE_PX: float = 30.0
# ESCOPO §5 Etapa 2.5: as 4 evoluções novas. <id>.png parado e <id>_anim.png (4 quadros).
# Tudo opcional: sem o PNG, a arma usa a arte da arma base ou desenha por código.
const JET_SKI := PASTA_EVOLUCOES + "jet_ski.png"
const JET_SKI_ANIM := PASTA_EVOLUCOES + "jet_ski_anim.png"
const BOLA_GIGANTE := PASTA_EVOLUCOES + "bola_gigante.png"
const BOLA_GIGANTE_ANIM := PASTA_EVOLUCOES + "bola_gigante_anim.png"
const RESSACA := PASTA_EVOLUCOES + "ressaca.png"
const RESSACA_ANIM := PASTA_EVOLUCOES + "ressaca_anim.png"
const TRIO_ELETRICO := PASTA_EVOLUCOES + "trio_eletrico.png"
const TRIO_ELETRICO_ANIM := PASTA_EVOLUCOES + "trio_eletrico_anim.png"
# Intruso dourado
const BRILHO_DOURADO_ANIM := "res://assets/efeitos/brilho_dourado_anim.png"
const BRILHO_DOURADO_QUADROS: int = 4
const FAISCA_DOURADA_ANIM := "res://assets/efeitos/faisca_dourada_anim.png"
const FAISCA_DOURADA_QUADROS: int = 4
# Medalha mostrada no resumo da TRIAGEM PERFEITA (arte feita para a antiga maré perfeita)
const MEDALHA_MARE_PERFEITA := "res://assets/ui/medalha_mare_perfeita.png"
# Moedas e loja
const MOEDA := "res://assets/ui/moeda.png"
const MOEDA_PIXELLAB := "res://assets/mapa/pixellab/moeda.png"
const MOEDA_ANIM := "res://assets/ui/moeda_anim.png"
const MOEDA_QUADROS: int = 4
const LOJA_FUNDO := "res://assets/ui/loja_fundo.png"
const MARGEM_LOJA_FUNDO_PX: int = 8
# Ícone de cada melhoria: <PASTA_ICONES>loja_<id>.png
const PREFIXO_ICONE_LOJA := "loja_"
# Álbum
const PASTA_ALBUM := "res://assets/ui/album/"
const MOLDURA_FIGURINHA := PASTA_ALBUM + "moldura_figurinha.png"
const FIGURINHA_BLOQUEADA := PASTA_ALBUM + "figurinha_bloqueada.png"
const CAPA_ALBUM := PASTA_ALBUM + "capa_album.png"
# faixa_<cor>.png (40x8) embaixo de cada figurinha
const PREFIXO_FAIXA_ALBUM := "faixa_"


# ESCOPO §5 Etapa 2.6: a chave dos coletáveis (ecoponto, bueiro, tampinha, gema e moeda) é
# config/arena.gd COLETAVEIS_PIXELLAB
const ARENA = preload("res://scripts/config/arena.gd")


## Caminho da arte nova (PixelLab) se ela estiver ligada e existir; senão o da antiga.
## "existe" é trocável no teste (não depende do que está em assets/).
static func preferir(novo: String, antigo: String, ligado: bool = ARENA.COLETAVEIS_PIXELLAB, existe: Callable = Callable()) -> String:
	var tem: bool = existe.call(novo) if existe.is_valid() else ResourceLoader.exists(novo)
	return novo if ligado and tem else antigo


## Carrega a textura se ela existir; senão devolve null (quem chama usa o fallback).
static func textura(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		return load(caminho) as Texture2D
	return null


## Recorta uma spritesheet horizontal em SpriteFrames (animação "default").
## Cache por caminho: centenas de resíduos/gemas reaproveitam o mesmo SpriteFrames.
static var _cache_quadros: Dictionary = {}

static func quadros(caminho: String, qtd_quadros: int, fps: float, repetir: bool = true) -> SpriteFrames:
	var chave: String = "%s|%d|%s|%s" % [caminho, qtd_quadros, fps, repetir]
	if _cache_quadros.has(chave):
		return _cache_quadros[chave]
	var tex: Texture2D = textura(caminho)
	if tex == null:
		return null
	var sf := recortar(tex, qtd_quadros, fps, repetir)
	_cache_quadros[chave] = sf
	return sf


static func recortar(tex: Texture2D, qtd_quadros: int, fps: float, repetir: bool = true) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", fps)
	sf.set_animation_loop("default", repetir)
	@warning_ignore("integer_division") # largura de 1 quadro em pixels inteiros
	var largura: int = tex.get_width() / qtd_quadros
	for i in qtd_quadros:
		var recorte := AtlasTexture.new()
		recorte.atlas = tex
		recorte.region = Rect2(i * largura, 0, largura, tex.get_height())
		sf.add_frame("default", recorte)
	return sf
