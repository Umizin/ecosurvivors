class_name Ecoponto
extends Node2D
## Ecoponto (o "baú" da orla, ESCOPO §5 Etapa 2g): fechado com o preço flutuando em cima;
## abre com animação e fica aberto. Só aparência e estado: quem decide se abre (tampinhas,
## preço) é scripts/sistemas/ecopontos.gd.
## O preço é um Label numa camada de TELA CHEIA (camada_textos): no buffer de pixel art do
## mundo o texto ficaria serrilhado.

const CFG = preload("res://scripts/config/mapa.gd")
const ARTE = preload("res://scripts/config/arte.gd")

enum Estado { FECHADO, ABRINDO, ABERTO }

var estado: Estado = Estado.FECHADO
## Ecoponto deixado pelo chefe derrotado: abre de graça
var gratis: bool = false
var rotulo: Label = null
var _sprite: Node2D = null


## camada_textos = nó de tela cheia onde o preço fica (pode ser null nos testes).
func preparar(camada_textos: Node) -> void:
	if camada_textos == null:
		return
	rotulo = Label.new()
	rotulo.add_theme_font_size_override("font_size", CFG.FONTE_PRECO_ECOPONTO)
	rotulo.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	rotulo.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	camada_textos.add_child(rotulo)


func _ready() -> void:
	_trocar_sprite(ARTE.textura(ARTE.preferir(CFG.ECOPONTO_FECHADO_PIXELLAB, CFG.ECOPONTO_FECHADO)))
	reset_physics_interpolation()


func _exit_tree() -> void:
	if is_instance_valid(rotulo):
		rotulo.queue_free()


## Texto e cor do preço ("12" amarelo se dá para pagar, vermelho se falta tampinha).
func mostrar_preco(texto: String, pode: bool) -> void:
	if not is_instance_valid(rotulo):
		return
	rotulo.visible = estado == Estado.FECHADO
	rotulo.text = texto
	rotulo.add_theme_color_override("font_color", CFG.COR_PRECO_PODE if pode else CFG.COR_PRECO_NAO_PODE)
	# Centralizado acima do ecoponto (posição em coordenadas do mundo)
	rotulo.position = global_position + Vector2(-rotulo.get_minimum_size().x * 0.5, -CFG.SUBIDA_PRECO_ECOPONTO - rotulo.get_minimum_size().y)


func abrir() -> void:
	if estado != Estado.FECHADO:
		return
	estado = Estado.ABRINDO
	if is_instance_valid(rotulo):
		rotulo.visible = false
	var sf: SpriteFrames = ARTE.quadros(ARTE.preferir(CFG.ECOPONTO_ABRINDO_PIXELLAB, CFG.ECOPONTO_ABRINDO_ANIM), CFG.QUADROS_ECOPONTO_ABRINDO, CFG.FPS_ECOPONTO_ABRINDO, false)
	if sf == null:
		_ficar_aberto()
		return
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	_trocar_no(anim)
	anim.animation_finished.connect(_ficar_aberto)
	anim.play("default")


func _ficar_aberto() -> void:
	estado = Estado.ABERTO
	_trocar_sprite(ARTE.textura(ARTE.preferir(CFG.ECOPONTO_ABERTO_PIXELLAB, CFG.ECOPONTO_ABERTO)))


func _trocar_sprite(tex: Texture2D) -> void:
	if tex == null:
		_trocar_no(null)
		return
	var s := Sprite2D.new()
	s.texture = tex
	s.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	_trocar_no(s)


func _trocar_no(novo: Node2D) -> void:
	if is_instance_valid(_sprite):
		_sprite.queue_free()
	_sprite = novo
	if novo:
		add_child(novo)
	queue_redraw()


func _draw() -> void:
	if _sprite != null:
		return
	# Sem arte: caixa verde (fechada) ou contorno (aberta)
	var lado: float = CFG.LADO_ECOPONTO_PROVISORIO
	var r := Rect2(-lado * 0.5, -lado * 0.5, lado, lado)
	draw_rect(r, CFG.COR_ECOPONTO, estado == Estado.FECHADO)
	draw_rect(r, Config.JUICE.COR_CONTORNO, false, Config.JUICE.ESPESSURA_CONTORNO)
