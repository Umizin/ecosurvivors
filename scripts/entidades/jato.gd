class_name Jato
extends Area2D
## Projétil do jato de coleta, na cor própria da arma (nunca uma cor de lixeira).
## Ele só AVISA que encostou (Eventos.golpe); a regra fica em coleta.gd.

var cor: Color = Color.WHITE
## id da arma que disparou (Telemetria conta destruídos por arma)
var origem_golpe: String = "jato"
var dano: int = 1
var alvo: Residuo = null
var direcao: Vector2 = Vector2.RIGHT
var distancia_percorrida: float = 0.0
var ja_atingiu: bool = false
var _sprite: Sprite2D = null

@onready var forma: CollisionShape2D = $Forma


func configurar(cor_jato: Color, alvo_inicial: Residuo, origem: Vector2, dano_golpe: int, origem_telemetria: String) -> void:
	cor = cor_jato
	origem_golpe = origem_telemetria
	alvo = alvo_inicial
	dano = dano_golpe
	# position (e não global_position): é chamado ANTES de entrar na árvore, para o _ready
	# já saber a cor. A camada de projéteis fica na origem do mundo, então dá no mesmo.
	position = origem
	if is_instance_valid(alvo):
		direcao = origem.direction_to(alvo.global_position)


func _ready() -> void:
	collision_layer = Config.FISICA.CAMADA_JATO
	collision_mask = Config.FISICA.CAMADA_RESIDUO
	monitorable = false # ninguém precisa detectar o jato; só ele detecta os itens
	var circulo := CircleShape2D.new()
	circulo.radius = Config.ARMAS.JATO_RAIO
	forma.shape = circulo
	area_entered.connect(_on_area_entered)
	var tex: Texture2D = Config.ARTE.textura(Config.ARTE.JATO_PROJETIL)
	if tex:
		# Sprite branco tingido na cor da arma
		_sprite = Sprite2D.new()
		_sprite.texture = tex
		_sprite.modulate = cor
		_sprite.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
		add_child(_sprite)


func _physics_process(delta: float) -> void:
	# Persegue o alvo enquanto ele existir: os resíduos andam, e um jato que erra
	# por geometria seria frustrante sem ensinar nada.
	if is_instance_valid(alvo) and alvo.pode_ser_coletado():
		direcao = global_position.direction_to(alvo.global_position)
	rotation = direcao.angle()
	var passo: float = Config.ARMAS.JATO_VELOCIDADE_PROJETIL * delta
	global_position += direcao * passo
	distancia_percorrida += passo
	if distancia_percorrida >= Config.ARMAS.JATO_DISTANCIA_MAX:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if ja_atingiu:
		return
	if area is Residuo and area.pode_ser_coletado():
		ja_atingiu = true
		Eventos.golpe.emit(area, origem_golpe, dano)
		queue_free()


func _draw() -> void:
	if _sprite:
		return
	draw_circle(Vector2.ZERO, Config.ARMAS.JATO_RAIO, cor)
	draw_arc(Vector2.ZERO, Config.ARMAS.JATO_RAIO, 0.0, TAU, 16, Config.JUICE.COR_CONTORNO, Config.JUICE.ESPESSURA_CONTORNO * 0.7)
