class_name ArmaFuracao
extends ArmaBase
## EVOLUÇÃO da vassoura (vassoura nível 5 + Área, ESCOPO §5 Etapa 1.5): furacão de
## vassouras. Um redemoinho grande orbita o jogador com várias vassouras girando dentro e
## golpeia, a cada intervalo, TODOS os itens dentro dele.

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var _angulo: float = 0.0
var _giro_vassouras: float = 0.0
var _tempo_golpe: float = 0.0
## Centro do redemoinho (filho deste nó; este nó segue o jogador)
var _centro: Node2D = null
var _anim: AnimatedSprite2D = null
var _vassouras: Array[Sprite2D] = []


func _ready() -> void:
	_centro = Node2D.new()
	add_child(_centro)
	var sf: SpriteFrames = ARTE.quadros(ARTE.FURACAO_ANIM, ARTE.FURACAO_QUADROS, JUICE.FPS_ARMA_EVOLUCAO)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		_anim.play("default")
		_centro.add_child(_anim)
	var tex: Texture2D = ARTE.textura(ARTE.VASSOURA)
	for i in CFG.FURACAO_QTD_VASSOURAS:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2.ONE * JUICE.ESCALA_SPRITE_ARMA
		_centro.add_child(s)
		_vassouras.append(s)
	_ao_mudar_nivel()


func raio_golpe() -> float:
	return CFG.FURACAO_RAIO_GOLPE * mult_area_pulso()


func _ao_mudar_nivel() -> void:
	if _anim:
		# Escala inteira para o redemoinho da arte ter o raio da área de golpe
		_anim.scale = Vector2.ONE * maxf(1.0, roundf(raio_golpe() / ARTE.FURACAO_RAIO_ARTE_PX))
	if _centro:
		_centro.queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	global_position = jogador.global_position
	_angulo = fposmod(_angulo + CFG.FURACAO_VEL_ANGULAR * delta, TAU)
	_centro.position = Vector2.from_angle(_angulo) * CFG.FURACAO_RAIO_ORBITA * mult_area
	_girar_visual(delta)
	_tempo_golpe += delta
	if _tempo_golpe < intervalo(CFG.FURACAO_INTERVALO_GOLPE_SEG):
		return
	_tempo_golpe = 0.0
	var raio2: float = raio_golpe() * raio_golpe()
	var p: Vector2 = _centro.global_position
	for r in get_tree().get_nodes_in_group("residuos"):
		var item := r as Residuo
		if item and p.distance_squared_to(item.global_position) <= raio2:
			golpear(item, CFG.FURACAO_DANO)


func _girar_visual(delta: float) -> void:
	_giro_vassouras = fposmod(_giro_vassouras + CFG.FURACAO_VEL_VASSOURAS * delta, TAU)
	var c: Color = cor_arma()
	if _anim:
		_anim.modulate = c
	var raio: float = raio_golpe() * 0.7
	for i in _vassouras.size():
		var a: float = _giro_vassouras + TAU * i / _vassouras.size()
		_vassouras[i].position = Vector2.from_angle(a) * raio
		_vassouras[i].rotation = a * 2.0
	_centro.queue_redraw()
	queue_redraw()


## Disco embaixo do redemoinho: mostra a área exata do golpe.
func _draw() -> void:
	if _centro == null:
		return
	var c: Color = cor_arma()
	var cheio: Color = c
	cheio.a = JUICE.ALFA_DISCO_COR_ARMA * 0.6
	draw_circle(_centro.position, raio_golpe(), cheio)
	draw_arc(_centro.position, raio_golpe(), 0.0, TAU, 40, c, JUICE.ESPESSURA_CONTORNO)
