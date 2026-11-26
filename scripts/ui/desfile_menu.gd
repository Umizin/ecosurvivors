class_name DesfileMenu
extends Node2D
## "Vida" na tela principal (2026-11-25): monstrinhos de resíduo andando na areia, às vezes
## um personagem correndo atrás deles e, de vez em quando, um pet passeando.
## Só enfeite do menu, sem regra de jogo: mostra logo de cara QUEM o jogador vai enfrentar
## (os resíduos) e QUEM ele controla (os personagens), sem precisar de texto.
## Coordenadas em PIXELS DE ARTE do fundo (640x360): o nó pai (Palco) faz a escala inteira.
## Quais bichos aparecem é sorteado entre os que TÊM o PNG: sem arquivo, não aparece nada.

const CFG = preload("res://scripts/config/menu.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const VISUAL_JOGADOR = preload("res://scripts/entidades/visual_jogador.gd")

## Ids sorteáveis (preenchidos no _ready se vazios; o teste pode trocar antes)
var ids_monstros: Array[String] = []
var ids_personagens: Array[String] = []
var ids_pets: Array[String] = []
## Cada andante: {"no": Node2D, "direcao": 1 ou -1, "velocidade": float, "pet": bool}
var andantes: Array[Dictionary] = []

var _rng := RandomNumberGenerator.new()
var _espera: float = 0.0
var _tempo: float = 0.0


func _ready() -> void:
	# Ordenar pela altura: quem está mais embaixo na areia é desenhado na frente
	y_sort_enabled = true
	_rng.randomize()
	if ids_monstros.is_empty():
		var catalogo: Array[Dictionary] = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
		var ids: Array[String] = []
		for item in catalogo:
			ids.append(str(item.get("id", "")))
		ids_monstros = ids_com_arquivo(ids, ARTE.PASTA_MONSTROS_PIXELLAB, CFG.SUFIXO_ANDAR_LESTE)
	if ids_personagens.is_empty():
		ids_personagens = ids_com_arquivo(CFG_META.ORDEM_PERSONAGENS, ARTE.PASTA_PERSONAGENS_PIXELLAB, CFG.SUFIXO_ANDAR_LESTE)
	if ids_pets.is_empty():
		ids_pets = ids_com_arquivo(CFG_META.ORDEM_PETS, ARTE.PASTA_PETS_PIXELLAB, CFG.SUFIXO_PET)
	# O primeiro grupo já nasce no meio da areia: a tela nunca abre vazia
	soltar_grupo(true)
	_espera = _rng.randf_range(CFG.INTERVALO_GRUPO_MIN_SEG, CFG.INTERVALO_GRUPO_MAX_SEG)


## Só os ids que têm o PNG (pasta + id + sufixo). Função pura, testada no GUT.
static func ids_com_arquivo(ids: Array, pasta: String, sufixo: String) -> Array[String]:
	var saida: Array[String] = []
	for id in ids:
		if str(id) != "" and ResourceLoader.exists(pasta + str(id) + sufixo):
			saida.append(str(id))
	return saida


func _process(delta: float) -> void:
	_tempo += delta
	_andar(delta)
	_espera -= delta
	if _espera <= 0.0:
		soltar_grupo(false)
		_espera = _rng.randf_range(CFG.INTERVALO_GRUPO_MIN_SEG, CFG.INTERVALO_GRUPO_MAX_SEG)


func _andar(delta: float) -> void:
	for i in range(andantes.size() - 1, -1, -1):
		var a: Dictionary = andantes[i]
		var no: Node2D = a["no"]
		var direcao: float = a["direcao"]
		no.position.x += direcao * float(a["velocidade"]) * delta
		if bool(a["pet"]):
			# O pet é um PNG parado: os pulinhos por código fazem ele "andar"
			var sprite: Sprite2D = no
			sprite.offset.y = _pes_pet(sprite) - roundf(absf(sin(_tempo * CFG.FREQUENCIA_PULINHO_PET)) * CFG.PULINHO_PET_PX)
		if _saiu(no.position.x, direcao):
			no.queue_free()
			andantes.remove_at(i)


## Saiu pelo lado para onde estava andando (do outro lado ele ainda está chegando).
static func _saiu(x: float, direcao: float) -> bool:
	if direcao > 0.0:
		return x > CFG.TAMANHO_FUNDO.x + CFG.MARGEM_FORA_PX
	return x < -CFG.MARGEM_FORA_PX


## Um grupo de 1 a 3 monstrinhos; às vezes um personagem atrás e, às vezes, um pet.
func soltar_grupo(no_meio: bool) -> void:
	if ids_monstros.is_empty():
		return
	var qtd: int = _rng.randi_range(CFG.GRUPO_MIN, CFG.GRUPO_MAX)
	if andantes.size() + qtd + 1 > CFG.MAXIMO_NA_TELA:
		return
	var direcao: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var y: float = _rng.randf_range(CFG.AREIA_Y_MIN, CFG.AREIA_Y_MAX)
	var velocidade: float = _rng.randf_range(CFG.VELOCIDADE_MIN, CFG.VELOCIDADE_MAX)
	var x: float = _x_inicial(direcao, no_meio)
	for i in qtd:
		var id: String = ids_monstros[_rng.randi() % ids_monstros.size()]
		# Cada um do grupo um pouco atrás do anterior (e com a altura levemente diferente)
		var pos := Vector2(x - direcao * i * CFG.ESPACO_NO_GRUPO_PX, clampf(y + _rng.randf_range(-CFG.VARIACAO_Y_GRUPO_PX, CFG.VARIACAO_Y_GRUPO_PX), CFG.AREIA_Y_MIN, CFG.AREIA_Y_MAX))
		_criar_andante(ARTE.PASTA_MONSTROS_PIXELLAB + id + CFG.SUFIXO_ANDAR_LESTE, CFG.LADO_MONSTRO_PX, CFG.PES_MONSTRO_PX, pos, direcao, velocidade)
	if not ids_personagens.is_empty() and _rng.randf() < CFG.CHANCE_PERSEGUIDOR:
		# Mesma velocidade do grupo: o personagem "persegue" sem nunca alcançar
		var id_p: String = ids_personagens[_rng.randi() % ids_personagens.size()]
		var pos_p := Vector2(x - direcao * ((qtd - 1) * CFG.ESPACO_NO_GRUPO_PX + CFG.DISTANCIA_PERSEGUIDOR_PX), y)
		_criar_andante(ARTE.PASTA_PERSONAGENS_PIXELLAB + id_p + CFG.SUFIXO_ANDAR_LESTE, CFG.LADO_PERSONAGEM_PX, CFG.PES_PERSONAGEM_PX, pos_p, direcao, velocidade)
	if not _tem_pet() and not ids_pets.is_empty() and _rng.randf() < CFG.CHANCE_PET:
		_soltar_pet()


func _x_inicial(direcao: float, no_meio: bool) -> float:
	if no_meio:
		return _rng.randf_range(CFG.TAMANHO_FUNDO.x * CFG.FAIXA_INICIO_MEIO.x, CFG.TAMANHO_FUNDO.x * CFG.FAIXA_INICIO_MEIO.y)
	return -CFG.MARGEM_FORA_PX if direcao > 0.0 else CFG.TAMANHO_FUNDO.x + CFG.MARGEM_FORA_PX


## AnimatedSprite2D com os 4 quadros de andar para a direita; espelhado para ir à esquerda.
func _criar_andante(caminho: String, lado: int, pes: float, pos: Vector2, direcao: float, velocidade: float) -> void:
	var quadros: Array = VISUAL_JOGADOR.recortar_grade(ARTE.textura(caminho), lado)
	if quadros.is_empty():
		return
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", CFG.FPS_ANDAR)
	for q in quadros:
		sf.add_frame("default", q)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = sf
	sprite.flip_h = direcao < 0.0
	# Origem nos pés (o y-sort compara os pés, não o centro do quadro)
	sprite.offset = Vector2(0.0, lado * 0.5 - pes)
	sprite.position = pos.round()
	add_child(sprite)
	sprite.play("default")
	sprite.frame = _rng.randi() % quadros.size() # o grupo não pisa todo junto
	andantes.append({"no": sprite, "direcao": direcao, "velocidade": velocidade, "pet": false})


func _soltar_pet() -> void:
	var id: String = ids_pets[_rng.randi() % ids_pets.size()]
	var tex: Texture2D = ARTE.textura(ARTE.PASTA_PETS_PIXELLAB + id + CFG.SUFIXO_PET)
	if tex == null:
		return
	var direcao: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.flip_h = direcao < 0.0
	sprite.position = Vector2(_x_inicial(direcao, false), _rng.randf_range(CFG.AREIA_Y_MIN, CFG.AREIA_Y_MAX)).round()
	sprite.offset.y = _pes_pet(sprite)
	add_child(sprite)
	andantes.append({"no": sprite, "direcao": direcao, "velocidade": CFG.VELOCIDADE_PET, "pet": true})


## O pet não tem linha dos pés medida: usa a base do quadro (o desenho encosta embaixo).
static func _pes_pet(sprite: Sprite2D) -> float:
	return -sprite.texture.get_height() * 0.5 if sprite.texture else 0.0


func _tem_pet() -> bool:
	for a in andantes:
		if bool(a["pet"]):
			return true
	return false
