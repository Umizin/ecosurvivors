class_name Tampinha
extends Node2D
## Tampinha no chão (ESCOPO §5 Etapa 2g): a moeda da PARTIDA, gasta nos ecopontos.
## Só aparência; quem puxa pelo ímã e conta é o sistema Gemas (o mesmo laço das gemas).

const CFG = preload("res://scripts/config/mapa.gd")
const ARTE = preload("res://scripts/config/arte.gd")

## Depois que o ímã pega a tampinha, ela voa até o jogador mesmo se ele se afastar
var atraida: bool = false
var _anim: AnimatedSprite2D = null


func _ready() -> void:
	# ESCOPO §5 Etapa 2h: a tartaruga (pet) procura gemas e tampinhas por este grupo
	add_to_group(ARTE.GRUPO_COLETAVEIS_CHAO)
	var sf: SpriteFrames = ARTE.quadros(ARTE.preferir(CFG.TAMPINHA_PIXELLAB, CFG.TAMPINHA_ANIM), CFG.TAMPINHA_QUADROS, CFG.FPS_TAMPINHA)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		_anim.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
		add_child(_anim)
		_anim.play("default")
	else:
		queue_redraw()


func _draw() -> void:
	if _anim == null:
		draw_circle(Vector2.ZERO, CFG.RAIO_TAMPINHA_PROVISORIA, CFG.COR_TAMPINHA_PROVISORIA)
