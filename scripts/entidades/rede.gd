class_name Rede
extends Node2D
## A rede arremessada pela arma "Rede de coleta". Voa até o ponto escolhido, avisa que
## pousou (a arma aplica o dano em área) e mostra a animação de impacto na cor da rede.

signal pousou(posicao: Vector2)

const ARTE = preload("res://scripts/config/arte.gd")

var cor: Color = Color.WHITE
var destino: Vector2 = Vector2.ZERO
var raio_area: float = 0.0
var _pousou: bool = false
var _sprite: Node2D = null
var _impacto_t: float = 0.0


func configurar(cor_rede: Color, origem: Vector2, ponto: Vector2, raio: float) -> void:
	cor = cor_rede
	# Chamado antes de entrar na árvore (o _ready precisa da cor); camada fica na origem.
	position = origem
	destino = ponto
	raio_area = raio


func _ready() -> void:
	var tex: Texture2D = ARTE.textura(ARTE.REDE)
	if tex:
		var s := Sprite2D.new()
		s.texture = tex
		s.modulate = cor
		s.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
		_sprite = s
		add_child(s)


func _physics_process(delta: float) -> void:
	if _pousou:
		_impacto_t += delta
		queue_redraw()
		return
	var passo: float = Config.ARMAS.REDE_VELOCIDADE * delta
	if global_position.distance_to(destino) <= passo:
		global_position = destino
		_pousar()
		return
	global_position += global_position.direction_to(destino) * passo
	if _sprite:
		_sprite.rotation += Config.JUICE.GIRO_REDE_RAD_SEG * delta
	queue_redraw()


func _pousar() -> void:
	_pousou = true
	pousou.emit(global_position)
	if _sprite:
		_sprite.queue_free()
		_sprite = null
	_mostrar_impacto()
	get_tree().create_timer(Config.JUICE.DURACAO_IMPACTO_REDE_SEG, false).timeout.connect(queue_free)


func _mostrar_impacto() -> void:
	var fps: float = ARTE.REDE_IMPACTO_QUADROS / Config.JUICE.DURACAO_IMPACTO_REDE_SEG
	var sf: SpriteFrames = ARTE.quadros(ARTE.REDE_IMPACTO_ANIM, ARTE.REDE_IMPACTO_QUADROS, fps, false)
	if sf == null:
		return # sem o sprite, o _draw desenha o anel
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.modulate = cor
	# Escala para o círculo da arte ter o mesmo raio da área que leva dano (o jogador vê
	# exatamente o que a rede pegou). Arredondada para inteiro: pixel art nítida.
	anim.scale = Vector2.ONE * maxf(1.0, roundf(raio_area / ARTE.REDE_IMPACTO_RAIO_ARTE_PX))
	add_child(anim)
	anim.play("default")


func _draw() -> void:
	var c: Color = cor
	if not _pousou:
		if _sprite == null:
			draw_circle(Vector2.ZERO, Config.ARMAS.JATO_RAIO * 1.5, c)
		return
	# Anel que se abre até o raio da área (mostra exatamente onde a rede pegou)
	var t: float = clampf(_impacto_t / Config.JUICE.DURACAO_IMPACTO_REDE_SEG, 0.0, 1.0)
	c.a = Config.JUICE.ALFA_DISCO_COR_ARMA * (1.0 - t)
	draw_circle(Vector2.ZERO, raio_area * t, c)
	draw_arc(Vector2.ZERO, raio_area * t, 0.0, TAU, 32, cor, Config.JUICE.ESPESSURA_CONTORNO)
