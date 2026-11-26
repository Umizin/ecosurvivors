class_name RedeArrasto
extends Node2D
## A rede gigante da evolução "Rede de arrasto". Voa até o ponto, arrasta para o centro
## os itens do raio de puxão durante um tempo curto e avisa no fim (a arma golpeia).
## A escolha de quem é puxado é a função pura ArmaRedeArrasto.itens_para_puxar.

signal terminou_puxao(centro: Vector2)

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var cor: Color = Color.WHITE
var destino: Vector2 = Vector2.ZERO
var raio_puxao: float = 0.0
var raio_golpe: float = 0.0
var _pousou: bool = false
var _tempo_puxao: float = 0.0
var _puxados: Array[Residuo] = []
var _anim: AnimatedSprite2D = null


func configurar(cor_rede: Color, origem: Vector2, ponto: Vector2, r_puxao: float, r_golpe: float) -> void:
	cor = cor_rede
	position = origem # chamado antes de entrar na árvore; a camada fica na origem do mundo
	destino = ponto
	raio_puxao = r_puxao
	raio_golpe = r_golpe


func _ready() -> void:
	var sf: SpriteFrames = ARTE.quadros(ARTE.REDE_ARRASTO_ANIM, ARTE.REDE_ARRASTO_QUADROS, JUICE.FPS_ARMA_EVOLUCAO)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		_anim.modulate = cor
		_anim.scale = Vector2.ONE * maxf(1.0, roundf(raio_puxao / ARTE.REDE_ARRASTO_RAIO_ARTE_PX))
		add_child(_anim)
		_anim.play("default")


func _physics_process(delta: float) -> void:
	if not _pousou:
		_voar(delta)
		return
	_tempo_puxao += delta
	# Arrasta cada item puxado em direção ao centro (o item continua "vivo" e coletável).
	var passo: float = CFG.REDE_ARRASTO_VELOCIDADE_PUXAO * delta
	for item in _puxados:
		if is_instance_valid(item) and item.pode_ser_coletado():
			item.global_position = item.global_position.move_toward(global_position, passo)
	queue_redraw()
	if _tempo_puxao >= CFG.REDE_ARRASTO_DURACAO_PUXAO_SEG:
		set_physics_process(false)
		terminou_puxao.emit(global_position)
		var t := create_tween()
		t.tween_property(self, "modulate:a", 0.0, JUICE.DURACAO_SUMIR_REDE_ARRASTO_SEG)
		t.tween_callback(queue_free)


func _voar(delta: float) -> void:
	var passo: float = CFG.REDE_VELOCIDADE * delta
	if global_position.distance_to(destino) <= passo:
		global_position = destino
		_pousou = true
		_puxados = ArmaRedeArrasto.itens_para_puxar(get_tree().get_nodes_in_group("residuos"), destino, raio_puxao)
	else:
		global_position += global_position.direction_to(destino) * passo
	queue_redraw()


## Anel do puxão e o círculo do golpe final: o jogador vê o que vai ser golpeado.
func _draw() -> void:
	var c: Color = cor
	if not _pousou:
		if _anim == null:
			draw_circle(Vector2.ZERO, CFG.JATO_RAIO * 2.0, c)
		return
	var t: float = clampf(_tempo_puxao / CFG.REDE_ARRASTO_DURACAO_PUXAO_SEG, 0.0, 1.0)
	var r: float = lerpf(raio_puxao, raio_golpe, t)
	var cheio: Color = c
	cheio.a = JUICE.ALFA_DISCO_COR_ARMA * 0.5
	draw_circle(Vector2.ZERO, r, cheio)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, c, JUICE.ESPESSURA_CONTORNO)
