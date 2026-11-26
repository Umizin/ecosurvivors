class_name Onda
extends Node2D
## Uma onda que anda reto e acerta UMA vez cada monstrinho que ela cobre. Usada pela "Onda
## da maré" (surfista) e, maior, pelo "Tsunami de limpeza" (fusão jato + onda), ESCOPO §5
## Etapa 2d. A área é um retângulo virado para a direção do movimento.

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")
## Fração final do caminho em que a onda vai sumindo
const FRACAO_SUMIR: float = 0.25

var direcao: Vector2 = Vector2.RIGHT
var meia_largura: float = 0.0
var meia_profundidade: float = 0.0
var velocidade: float = 0.0
var distancia: float = 0.0
var dano: int = 1
var origem_golpe: String = "onda"
var cor: Color = Color.WHITE
var golpes_dados: int = 0
var _anim_caminho: String = ""
var _meia_largura_arte: float = 1.0
var _percorrido: float = 0.0
var _atingidos: Dictionary = {}
var _anim: AnimatedSprite2D = null


func configurar(origem: Vector2, dir: Vector2, dados: Dictionary) -> void:
	position = origem
	direcao = dir.normalized()
	rotation = direcao.angle() # a arte anda para a direita (rotação 0)
	meia_largura = float(dados["meia_largura"])
	meia_profundidade = float(dados["meia_profundidade"])
	velocidade = float(dados["velocidade"])
	distancia = float(dados["distancia"])
	dano = int(dados["dano"])
	origem_golpe = str(dados["id"])
	cor = dados.get("cor", Color.WHITE)
	_anim_caminho = str(dados.get("anim", ""))
	_meia_largura_arte = float(dados.get("meia_largura_arte", 1.0))


func _ready() -> void:
	var sf: SpriteFrames = ARTE.quadros(_anim_caminho, ARTE.QUADROS_ARMA_NOVA, JUICE.FPS_ARMA_EVOLUCAO)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		_anim.modulate = cor
		# Escala inteira para a altura da arte bater com a largura que dá dano
		_anim.scale = Vector2.ONE * maxf(1.0, roundf(meia_largura / _meia_largura_arte))
		_anim.play("default")
		add_child(_anim)


func _physics_process(delta: float) -> void:
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo (o teste chama direto). Devolve false quando a onda acabou.
func avancar(delta: float, candidatos: Array) -> bool:
	var passo: float = velocidade * delta
	global_position += direcao * passo
	_percorrido += passo
	for c in candidatos:
		var r := c as Residuo
		if r == null or not r.pode_ser_coletado() or _atingidos.has(r.get_instance_id()):
			continue
		if atinge(global_position, direcao, meia_largura, meia_profundidade, r.global_position):
			_atingidos[r.get_instance_id()] = true
			golpes_dados += 1
			Eventos.golpe.emit(r, origem_golpe, dano)
	var resto: float = 1.0 - _percorrido / maxf(distancia, 1.0)
	modulate.a = clampf(resto / FRACAO_SUMIR, 0.0, 1.0)
	if _percorrido >= distancia:
		queue_free()
		return false
	queue_redraw()
	return true


## Função pura (testada): o ponto está dentro do retângulo da onda?
## "ao longo" = na direção do movimento; "de lado" = perpendicular a ela.
static func atinge(centro: Vector2, dir: Vector2, meia_l: float, meia_p: float, ponto: Vector2) -> bool:
	var rel: Vector2 = ponto - centro
	return absf(rel.dot(dir)) <= meia_p and absf(rel.dot(dir.orthogonal())) <= meia_l


func _draw() -> void:
	if _anim == null:
		var c: Color = cor
		c.a = JUICE.ALFA_DISCO_COR_ARMA
		draw_rect(Rect2(-meia_profundidade, -meia_largura, meia_profundidade * 2.0, meia_largura * 2.0), c)
