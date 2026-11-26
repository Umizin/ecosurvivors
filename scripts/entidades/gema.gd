class_name Gema
extends Node2D
## Gema de XP ("material recuperado", ESCOPO §3 item 3). Só guarda o valor e a aparência.
## Quem move a gema até o jogador é o sistema Gemas (um laço só para todas as gemas é
## mais leve que 150 nós cada um com seu _process).

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/progressao.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var valor: int = 0
## Depois que o ímã pega a gema, ela voa até o jogador mesmo se ele se afastar
var atraida: bool = false
var _anim: AnimatedSprite2D = null


func _ready() -> void:
	# ESCOPO §5 Etapa 2h: a tartaruga (pet) procura gemas e tampinhas por este grupo
	add_to_group(ARTE.GRUPO_COLETAVEIS_CHAO)
	var sf: SpriteFrames = ARTE.quadros(ARTE.preferir(ARTE.GEMA_ANIM_PIXELLAB, ARTE.GEMA_ANIM), ARTE.GEMA_QUADROS, JUICE.FPS_GEMA)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		add_child(_anim)
		_anim.play("default")
	_atualizar_visual()


func definir_valor(novo: int) -> void:
	valor = novo
	if is_inside_tree():
		_atualizar_visual()


## Faixa de valor (0, 1, 2...) pela tabela FAIXAS_VALOR_GEMA. Gema maior = vale mais.
static func faixa_do_valor(v: int) -> int:
	var faixa: int = 0
	for i in CFG.FAIXAS_VALOR_GEMA.size():
		if v >= CFG.FAIXAS_VALOR_GEMA[i]:
			faixa = i
	return faixa


func _atualizar_visual() -> void:
	var faixa: int = faixa_do_valor(valor)
	var escala: float = JUICE.ESCALA_GEMA[mini(faixa, JUICE.ESCALA_GEMA.size() - 1)]
	scale = Vector2.ONE * escala
	modulate = JUICE.TINTA_GEMA[mini(faixa, JUICE.TINTA_GEMA.size() - 1)]
	queue_redraw()


func _draw() -> void:
	if _anim == null:
		draw_circle(Vector2.ZERO, JUICE.RAIO_GEMA_PROVISORIA / scale.x, JUICE.COR_GEMA_PROVISORIA)
