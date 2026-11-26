class_name Boia
extends Node2D
## A boia da arma "Boia bumerangue" (salva-vidas, ESCOPO §5 Etapa 2d). Vai reto até a
## distância e VOLTA para o jogador. Acerta cada monstrinho uma vez na IDA e uma vez na
## VOLTA (por isso "bumerangue": quem fica no caminho leva dois golpes).
## Só avisa os golpes (Eventos.golpe); a regra do dano é da Coleta.

signal voltou

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")

enum Estado { INDO, VOLTANDO }

var estado: Estado = Estado.INDO
var dono: Node2D = null
var direcao: Vector2 = Vector2.RIGHT
var distancia_ida: float = 0.0
var raio: float = CFG.BOIA_RAIO
var dano: int = 1
var origem_golpe: String = "boia"
var cor: Color = Color.WHITE
## Quantos golpes esta boia já deu (o teste confere a ida e a volta)
var golpes_dados: int = 0
var _percorrido: float = 0.0
var _total: float = 0.0
## instance_id -> true: quem já levou o golpe NESTA passada (zera na virada)
var _atingidos: Dictionary = {}
var _sprite: Sprite2D = null


func configurar(origem: Vector2, dir: Vector2, distancia: float, raio_golpe: float, dano_golpe: int, quem_arremessou: Node2D, id_arma: String, cor_arma: Color) -> void:
	position = origem # antes de entrar na árvore; a camada de projéteis fica na origem
	direcao = dir.normalized()
	distancia_ida = distancia
	raio = raio_golpe
	dano = dano_golpe
	dono = quem_arremessou
	origem_golpe = id_arma
	cor = cor_arma


func _ready() -> void:
	var tex: Texture2D = ARTE.textura(ARTE.BOIA)
	if tex:
		_sprite = Sprite2D.new()
		_sprite.texture = tex # cores fixas: a boia é laranja e branca de verdade
		_sprite.scale = Vector2.ONE * JUICE.ESCALA_SPRITE_ARMA
		add_child(_sprite)


func _physics_process(delta: float) -> void:
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo do voo (o teste chama direto). Devolve false quando a boia acabou.
func avancar(delta: float, candidatos: Array) -> bool:
	var passo: float = CFG.BOIA_VELOCIDADE * delta
	if estado == Estado.INDO:
		global_position += direcao * passo
		_percorrido += passo
		if _percorrido >= distancia_ida:
			estado = Estado.VOLTANDO
			_atingidos.clear() # a volta pode acertar de novo quem levou na ida
	else:
		if not is_instance_valid(dono):
			queue_free()
			return false
		var alvo: Vector2 = dono.global_position
		if global_position.distance_to(alvo) <= maxf(passo, CFG.BOIA_DISTANCIA_PEGAR):
			voltou.emit()
			queue_free()
			return false
		global_position += global_position.direction_to(alvo) * passo
	_total += passo
	if _sprite:
		_sprite.rotation += CFG.BOIA_GIRO_RAD_SEG * delta
	_golpear(candidatos)
	if _total >= CFG.BOIA_DISTANCIA_MAX:
		queue_free()
		return false
	return true


func _golpear(candidatos: Array) -> void:
	for r in ArmaBase.dentro_do_raio(global_position, candidatos, raio):
		var chave: int = r.get_instance_id()
		if _atingidos.has(chave):
			continue
		_atingidos[chave] = true
		golpes_dados += 1
		Eventos.golpe.emit(r, origem_golpe, dano)


func _draw() -> void:
	if _sprite == null:
		draw_circle(Vector2.ZERO, raio, cor)
