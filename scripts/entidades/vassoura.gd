class_name Vassoura
extends Area2D
## Uma vassoura da arma "Vassoura giratória". Só detecta o toque e se desenha na cor da arma;
## quem decide o golpe (e o intervalo entre golpes) é scripts/armas/arma_vassoura.gd.

signal tocou(residuo: Residuo)

const ARTE = preload("res://scripts/config/arte.gd")

var cor: Color = Color.WHITE
var _sprite: Sprite2D = null
var _forma: CollisionShape2D = null
var _circulo := CircleShape2D.new()


func _ready() -> void:
	collision_layer = 0
	collision_mask = Config.FISICA.CAMADA_RESIDUO
	monitorable = false
	_forma = CollisionShape2D.new()
	_forma.shape = _circulo
	add_child(_forma)
	var tex: Texture2D = ARTE.textura(ARTE.VASSOURA)
	if tex:
		_sprite = Sprite2D.new()
		_sprite.texture = tex
		_sprite.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
		add_child(_sprite)
	area_entered.connect(_on_area_entered)


func definir_raio(raio: float) -> void:
	_circulo.radius = raio
	queue_redraw()


func definir_cor(nova: Color) -> void:
	if nova != cor:
		cor = nova
		queue_redraw()


func girar(delta: float) -> void:
	if _sprite:
		_sprite.rotation += Config.JUICE.GIRO_VASSOURA_RAD_SEG * delta


func _on_area_entered(area: Area2D) -> void:
	if area is Residuo:
		tocou.emit(area)


## Disco claro embaixo do sprite: mostra a área de golpe da vassoura.
func _draw() -> void:
	var c: Color = cor
	c.a = Config.JUICE.ALFA_DISCO_COR_ARMA
	draw_circle(Vector2.ZERO, _circulo.radius, c)
	if _sprite == null:
		var esp: float = Config.JUICE.ESPESSURA_CONTORNO
		draw_arc(Vector2.ZERO, _circulo.radius, 0.0, TAU, 20, Config.JUICE.COR_CONTORNO, esp)
		draw_line(Vector2(-_circulo.radius, 0), Vector2(_circulo.radius, 0), Config.JUICE.COR_CONTORNO, esp)
