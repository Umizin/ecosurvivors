class_name VisualJogador
extends Node2D
## Só a APARÊNCIA do jogador (nó filho "Visual" de jogador.tscn). Nenhuma regra aqui:
## o Jogador avisa para onde anda; este nó desenha.
## Ordem de preferência da arte do personagem escolhido (Perfil.personagem()):
##   1. PixelLab: assets/personagens/pixellab/<id>_<south|east|north|west>.png (48x48) e,
##      se houver, <id>_andar_<sul|leste|norte|oeste>_frames.png (grade 2x2, 4 quadros do
##      andar). Sem o de oeste, usa o de leste espelhado (e vice-versa). Direção sem andar
##      desenhado nem espelhável ganha passo por código (quique + leve inclinação).
##      Arquivo novo na pasta precisa ser importado (abrir o editor ou --import) para valer.
##   2. Folha antiga: assets/personagens/<id>_folha.png ou assets/jogador/jogador_folha.png
##      (5 colunas [parado + 4 de andar] x 4 linhas [baixo, esquerda, direita, cima]).
##   3. jogador_anim.png / jogador.png; sem nada, desenho provisório.
## Personagem novo do PixelLab entra só colocando os PNG na pasta.
##
## Por que o modo PixelLab desenha num SubViewport pequeno: o personagem é desenhado na tela
## cheia (para andar liso, ver scripts/ui/mundo_pixel.gd), mas a inclinação e o quique
## precisam cair em pixels INTEIROS de arte. No buffer, 1 pixel = 1 pixel de arte; depois
## ele é ampliado em escala inteira, então todo pixel do gari tem o mesmo tamanho.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/jogador.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const QUADROS_ANIM_ANTIGO: int = 2
## Nome da direção na folha antiga -> índice de ARTE.Direcao (ordem do PixelLab)
const DIRECAO_PIXELLAB := {"baixo": ARTE.Direcao.SUL, "direita": ARTE.Direcao.LESTE,
	"cima": ARTE.Direcao.NORTE, "esquerda": ARTE.Direcao.OESTE}

var direcao_olhar: String = "baixo"
var _sprite: Node2D = null
var _tem_folha: bool = false
## Modo PixelLab
var tipo_arte: String = "provisorio"
var _pivo: Node2D = null
var _buffer: SubViewport = null
var _andando: bool = false
var _tempo_passo: float = 0.0
## Direções com andar desenhado (as outras usam o passo por código)
var _andar_desenhado: Dictionary = {}
## Direções cujo andar é o da direção oposta espelhado (oeste <- leste e vice-versa)
var _andar_espelhado: Dictionary = {}
## Metade da altura do quadro PixelLab (24 para o gari de 48 px)
var _meio_quadro: float = 0.0
## ESCOPO §5 Etapa 2j: relógio da respiração parado (modo PixelLab)
var _tempo_respira: float = 0.0


func _ready() -> void:
	_montar_sprite()


## Escolhe a animação pela direção do movimento (o eixo dominante decide).
func atualizar_movimento(direcao: Vector2) -> void:
	if not _tem_folha:
		return
	_andando = direcao.length_squared() > 0.0
	if _andando:
		direcao_olhar = nome_direcao(direcao)
	var anim := _sprite as AnimatedSprite2D
	var nome: String = ("andar_" if _andando else "parado_") + direcao_olhar
	# Espelho só no andar emprestado: parado usa a rotação real da direção
	anim.flip_h = _andando and bool(_andar_espelhado.get(direcao_olhar, false))
	if anim.animation != nome:
		anim.play(nome)


static func nome_direcao(direcao: Vector2) -> String:
	if absf(direcao.x) > absf(direcao.y):
		return "direita" if direcao.x > 0.0 else "esquerda"
	return "baixo" if direcao.y > 0.0 else "cima"


## Caminho da rotação PixelLab do personagem, ou "" se ela não existe.
static func caminho_pixellab(id_personagem: String, dir: int) -> String:
	return ARTE.PASTA_PERSONAGENS_PIXELLAB + id_personagem + "_" + ARTE.DIRECOES_PIXELLAB[dir] + ".png"


static func caminho_andar_pixellab(id_personagem: String, dir: int) -> String:
	return ARTE.PASTA_PERSONAGENS_PIXELLAB + id_personagem + "_andar_" + ARTE.NOMES_ANDAR_PIXELLAB[dir] + "_frames.png"


func _montar_sprite() -> void:
	var id: String = Perfil.personagem()
	if ResourceLoader.exists(caminho_pixellab(id, ARTE.Direcao.SUL)):
		_montar_pixellab(id)
		return
	# ESCOPO §5 Etapa 1.5: personagem escolhido na loja (mesmo layout de folha); sem a
	# arte dele, usa a folha do jogador padrão.
	var caminho_folha: String = Perfil.folha_personagem()
	var folha: Texture2D = ARTE.textura(caminho_folha if caminho_folha != "" else ARTE.JOGADOR_FOLHA)
	if folha:
		tipo_arte = "folha"
		_montar_folha(folha)
	elif ResourceLoader.exists(ARTE.JOGADOR_ANIM):
		var tex: Texture2D = load(ARTE.JOGADOR_ANIM)
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = ARTE.recortar(tex, QUADROS_ANIM_ANTIGO, Config.JUICE.FPS_ANIM_JOGADOR)
		anim.play("default")
		_sprite = anim
		_sprite.scale = Vector2.ONE * _escala_inteira(tex.get_height())
	elif ResourceLoader.exists(ARTE.JOGADOR_PARADO):
		var sprite := Sprite2D.new()
		sprite.texture = load(ARTE.JOGADOR_PARADO)
		_sprite = sprite
		_sprite.scale = Vector2.ONE * _escala_inteira(sprite.texture.get_height())
	if _sprite:
		add_child(_sprite)


# --- Modo PixelLab ---

## SpriteFrames com "parado_<dir>" (a rotação) e "andar_<dir>" (os quadros desenhados ou,
## sem eles, a própria rotação, que o passo por código faz andar).
func quadros_pixellab(id: String) -> SpriteFrames:
	var sul: Texture2D = load(caminho_pixellab(id, ARTE.Direcao.SUL))
	var andares: Array = []
	for dir in ARTE.NOMES_ANDAR_PIXELLAB.size():
		var andar: Texture2D = ARTE.textura(caminho_andar_pixellab(id, dir))
		andares.append(recortar_grade(andar, sul.get_height()) if andar else [])
	var existe: Array = andares.map(func(q: Array) -> bool: return not q.is_empty())
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for nome in DIRECAO_PIXELLAB:
		var dir: int = DIRECAO_PIXELLAB[nome]
		var rot: Texture2D = ARTE.textura(caminho_pixellab(id, dir))
		if rot == null:
			rot = sul # sem a direção, olha de frente
		sf.add_animation("parado_" + nome)
		sf.add_frame("parado_" + nome, rot)
		sf.add_animation("andar_" + nome)
		sf.set_animation_speed("andar_" + nome, JUICE.FPS_ANDAR_PERSONAGEM)
		var origem: Dictionary = origem_andar(dir, existe)
		_andar_desenhado[nome] = not origem.is_empty()
		_andar_espelhado[nome] = bool(origem.get("espelhar", false))
		var quadros: Array = andares[origem["dir"]] if not origem.is_empty() else [rot]
		for q in quadros:
			sf.add_frame("andar_" + nome, q)
	return sf


## Função pura (testada): de onde vêm os quadros do andar na direção `dir`.
## `existe[d]` diz se há <id>_andar_<d>_frames.png. Retorna {"dir", "espelhar"} ou {} (sem
## quadros: passo por código). Leste e oeste são o mesmo andar visto no espelho, então,
## faltando um deles, o outro serve virado (flip_h). Sul e norte não se espelham (costas
## e frente são desenhos diferentes).
static func origem_andar(dir: int, existe: Array) -> Dictionary:
	if bool(existe[dir]):
		return {"dir": dir, "espelhar": false}
	var oposto: int = -1
	if dir == ARTE.Direcao.OESTE:
		oposto = ARTE.Direcao.LESTE
	elif dir == ARTE.Direcao.LESTE:
		oposto = ARTE.Direcao.OESTE
	if oposto >= 0 and bool(existe[oposto]):
		return {"dir": oposto, "espelhar": true}
	return {}


## Recorta uma grade de quadros quadrados (lado = tamanho da rotação), linha a linha.
## O PixelLab exporta o andar de 4 quadros como 2x2 (96x96 para quadros de 48).
static func recortar_grade(tex: Texture2D, lado: int) -> Array:
	var lista: Array = []
	if tex == null or lado <= 0:
		return lista
	@warning_ignore("integer_division")
	var colunas: int = tex.get_width() / lado
	@warning_ignore("integer_division")
	var linhas: int = tex.get_height() / lado
	for l in linhas:
		for c in colunas:
			var r := AtlasTexture.new()
			r.atlas = tex
			r.region = Rect2(c * lado, l * lado, lado, lado)
			lista.append(r)
	return lista


func _montar_pixellab(id: String) -> void:
	tipo_arte = "pixellab"
	var lado: int = JUICE.BUFFER_PERSONAGEM_PX
	_buffer = SubViewport.new()
	_buffer.size = Vector2i(lado, lado)
	_buffer.transparent_bg = true
	_buffer.disable_3d = true
	_buffer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_buffer.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	# Posição arredondada ao pixel do buffer = quique em pixels inteiros de arte
	_buffer.snap_2d_transforms_to_pixel = true
	add_child(_buffer)
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = quadros_pixellab(id)
	_meio_quadro = anim.sprite_frames.get_frame_texture("parado_baixo", 0).get_height() * 0.5
	# Pivô nos PÉS: a inclinação gira em torno do chão, não da barriga
	_pivo = Node2D.new()
	_pivo.position = _posicao_pes()
	anim.offset = Vector2(0.0, _meio_quadro - JUICE.PES_PERSONAGEM_PX)
	anim.play("parado_baixo")
	anim.frame_changed.connect(_on_quadro_mudou.bind(anim))
	_pivo.add_child(anim)
	_buffer.add_child(_pivo)
	# Na tela: a imagem do buffer, ampliada na escala do mundo
	var tela := Sprite2D.new()
	tela.texture = _buffer.get_texture()
	tela.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tela.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	add_child(tela)
	_sprite = anim
	_tem_folha = true


## Onde ficam os pés dentro do buffer: o centro do buffer é o centro do corpo (colisão);
## o desenho sobe ELEVAR px para o círculo cobrir a cintura e as pernas.
func _posicao_pes() -> Vector2:
	var centro: float = JUICE.BUFFER_PERSONAGEM_PX * 0.5
	var pes_abaixo_do_centro: float = JUICE.PES_PERSONAGEM_PX - _meio_quadro
	return Vector2(centro, centro - JUICE.ELEVAR_PERSONAGEM_PX + pes_abaixo_do_centro)


## Passo por código nas direções sem andar desenhado: quique + leve inclinação.
func _process(delta: float) -> void:
	if _pivo == null:
		return
	var por_codigo: bool = _andando and not bool(_andar_desenhado.get(direcao_olhar, false))
	if not por_codigo:
		_tempo_passo = 0.0
		_pivo.position = _posicao_pes()
		_pivo.rotation = 0.0
		# Respiração parado (ESCOPO §5 Etapa 2j): o corpo encolhe 1 px a partir dos pés
		_tempo_respira = 0.0 if _andando else _tempo_respira + delta
		_pivo.scale.y = escala_respiracao(_tempo_respira, _meio_quadro * 2.0)
		return
	_pivo.scale.y = 1.0
	var antes: float = sin(PI * JUICE.PASSOS_SEG_PERSONAGEM * _tempo_passo)
	_tempo_passo += delta
	var onda: float = sin(PI * JUICE.PASSOS_SEG_PERSONAGEM * _tempo_passo)
	_pivo.position = _posicao_pes() - Vector2(0.0, absf(onda) * JUICE.QUIQUE_PERSONAGEM_PX)
	_pivo.rotation = deg_to_rad(JUICE.INCLINACAO_PERSONAGEM_GRAUS) * onda
	# O pé toca a areia quando a onda passa pelo zero (troca de sinal)
	if signf(antes) != signf(onda):
		_pisar()


## Função pura (testada): escala vertical da respiração. Na 2ª metade de cada ciclo o corpo
## fica RESPIRACAO_PX menor (1 pixel de arte inteiro, nada de meio pixel).
static func escala_respiracao(tempo: float, altura_px: float) -> float:
	if altura_px <= 0.0 or fposmod(tempo, JUICE.RESPIRACAO_PERIODO_SEG) < JUICE.RESPIRACAO_PERIODO_SEG * 0.5:
		return 1.0
	return 1.0 - JUICE.RESPIRACAO_PX / altura_px


## Pé na areia: som do passo + poeira (ESCOPO §5 Etapa 2j).
func _pisar() -> void:
	Audio.tocar("passo")
	_soltar_poeira()


## A poeira fica no CHÃO do mundo (não anda com o personagem), atrás de quem passa.
func _soltar_poeira() -> void:
	var chao := get_tree().get_first_node_in_group(ARTE.GRUPO_CHAO) as Node2D
	var fps: float = JUICE.FPS_POEIRA
	var sf: SpriteFrames = ARTE.quadros(ARTE.POEIRA_PASSO_ANIM, ARTE.POEIRA_QUADROS, fps, false)
	if chao == null or sf == null:
		return
	var poeira := AnimatedSprite2D.new()
	poeira.sprite_frames = sf
	poeira.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	poeira.z_index = JUICE.Z_POEIRA
	chao.add_child(poeira)
	poeira.global_position = global_position + Vector2(0.0, JUICE.POEIRA_ABAIXO_PX)
	poeira.reset_physics_interpolation()
	poeira.animation_finished.connect(poeira.queue_free)
	poeira.play("default")


# --- Folha antiga ---

func _montar_folha(folha: Texture2D) -> void:
	var linhas: int = CFG.FOLHA_LINHAS_DIRECAO.size()
	@warning_ignore("integer_division") # tamanho de 1 quadro em pixels inteiros
	var largura: int = folha.get_width() / CFG.FOLHA_COLUNAS
	@warning_ignore("integer_division")
	var altura: int = folha.get_height() / linhas
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for linha in linhas:
		var dir: String = CFG.FOLHA_LINHAS_DIRECAO[linha]
		sf.add_animation("parado_" + dir)
		sf.add_frame("parado_" + dir, _recorte(folha, 0, linha, largura, altura))
		sf.add_animation("andar_" + dir)
		sf.set_animation_speed("andar_" + dir, Config.JUICE.FPS_ANIM_JOGADOR)
		for q in CFG.FOLHA_QUADROS_ANDAR:
			sf.add_frame("andar_" + dir, _recorte(folha, q + 1, linha, largura, altura))
	_usar_idle_desenhado(sf)
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.play("parado_baixo")
	anim.frame_changed.connect(_on_quadro_mudou.bind(anim))
	anim.scale = Vector2.ONE * _escala_inteira(altura)
	_sprite = anim
	_tem_folha = true


## ESCOPO §5 Etapa 2j: se existe <id>_idle_anim.png (respiração desenhada, olhando para
## baixo), ela vira a animação "parado_baixo". Sem o arquivo, fica o quadro parado.
func _usar_idle_desenhado(sf: SpriteFrames) -> void:
	var tex: Texture2D = ARTE.textura(CFG_META.PASTA_PERSONAGENS + Perfil.personagem() + ARTE.SUFIXO_IDLE_PERSONAGEM)
	if tex == null:
		return
	sf.clear("parado_baixo")
	sf.set_animation_speed("parado_baixo", JUICE.FPS_IDLE_PERSONAGEM)
	for q in recortar_grade(tex, tex.get_height()):
		sf.add_frame("parado_baixo", q)


## Som de passo nos quadros em que o pé toca a areia (1º e 3º do andar desenhado).
func _on_quadro_mudou(anim: AnimatedSprite2D) -> void:
	if anim.sprite_frames.get_frame_count(anim.animation) < CFG.QUADROS_POR_PASSO:
		return # andar por código: o som vem de _process
	if anim.animation.begins_with("andar_") and anim.frame % CFG.QUADROS_POR_PASSO == 0:
		_pisar()


func _recorte(tex: Texture2D, coluna: int, linha: int, largura: int, altura: int) -> AtlasTexture:
	var r := AtlasTexture.new()
	r.atlas = tex
	r.region = Rect2(coluna * largura, linha * altura, largura, altura)
	return r


## Escala inteira para a pixel art não ficar com pixels de tamanhos diferentes.
func _escala_inteira(altura_px: int) -> float:
	if altura_px <= 0:
		return 1.0
	return maxf(1.0, roundf(Config.JUICE.ALTURA_SPRITE_JOGADOR / altura_px))


func _draw() -> void:
	if _sprite == null:
		_desenhar_provisorio()


## Arte provisória: círculo. Só aparece se nenhum PNG do personagem existir.
func _desenhar_provisorio() -> void:
	var r: float = Config.JOGADOR.RAIO_CORPO
	draw_circle(Vector2.ZERO, r, Config.JUICE.COR_JOGADOR)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Config.JUICE.COR_CONTORNO, Config.JUICE.ESPESSURA_CONTORNO)
