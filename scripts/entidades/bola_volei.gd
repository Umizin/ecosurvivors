class_name BolaVolei
extends Node2D
## A bola da arma "Bola de vôlei" (jogadora de vôlei, ESCOPO §5 Etapa 2d). Vai até o alvo,
## golpeia e QUICA para o monstrinho mais próximo que ela ainda não atingiu, até acabar os
## quiques ou não ter ninguém perto. Só avisa os golpes (Eventos.golpe).

signal terminou(acertos: int)

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")
## Rastro desenhado atrás da bola (px de arte, para a esquerda do centro)
const RECUO_RASTRO_PX: float = 12.0
const FPS_RASTRO: float = 12.0

var alvo: Residuo = null
var quiques_restantes: int = 0
var dano: int = 1
var origem_golpe: String = "bola_volei"
var cor: Color = Color.WHITE
var acertos: int = 0
var _atingidos: Dictionary = {}
var _percorrido: float = 0.0
var _acabou: bool = false
var _bola: Sprite2D = null
var _rastro: AnimatedSprite2D = null


func configurar(origem: Vector2, primeiro_alvo: Residuo, quiques: int, dano_golpe: int, id_arma: String, cor_arma: Color) -> void:
	position = origem
	alvo = primeiro_alvo
	quiques_restantes = quiques
	dano = dano_golpe
	origem_golpe = id_arma
	cor = cor_arma


func _ready() -> void:
	var sf: SpriteFrames = ARTE.quadros(ARTE.BOLA_VOLEI_RASTRO_ANIM, ARTE.QUADROS_ARMA_NOVA, FPS_RASTRO)
	if sf:
		_rastro = AnimatedSprite2D.new()
		_rastro.sprite_frames = sf
		_rastro.offset = Vector2(-RECUO_RASTRO_PX, 0.0)
		_rastro.modulate = cor
		_rastro.scale = Vector2.ONE * JUICE.ESCALA_SPRITE_ARMA
		_rastro.play("default")
		add_child(_rastro)
	var tex: Texture2D = ARTE.textura(ARTE.BOLA_VOLEI)
	if tex:
		_bola = Sprite2D.new()
		_bola.texture = tex # cores fixas (bola de vôlei de verdade)
		_bola.scale = Vector2.ONE * JUICE.ESCALA_SPRITE_ARMA
		add_child(_bola)


func _physics_process(delta: float) -> void:
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo do voo (o teste chama direto). Devolve false quando a bola acabou.
func avancar(delta: float, candidatos: Array) -> bool:
	if _acabou:
		return false
	if not is_instance_valid(alvo) or not alvo.pode_ser_coletado():
		alvo = proximo_alvo(global_position, candidatos, _atingidos, CFG.BOLA_ALCANCE_QUIQUE)
		if alvo == null:
			return _acabar()
	var passo: float = CFG.BOLA_VELOCIDADE * delta
	var destino: Vector2 = alvo.global_position
	if global_position.distance_to(destino) <= maxf(passo, CFG.BOLA_DISTANCIA_ACERTO):
		global_position = destino
		return _acertar(candidatos)
	var dir: Vector2 = global_position.direction_to(destino)
	global_position += dir * passo
	_percorrido += passo
	if _rastro:
		_rastro.rotation = dir.angle()
	if _bola:
		_bola.rotation += JUICE.GIRO_REDE_RAD_SEG * delta
	if _percorrido >= CFG.BOLA_DISTANCIA_MAX:
		return _acabar()
	return true


func _acertar(candidatos: Array) -> bool:
	_atingidos[alvo.get_instance_id()] = true
	acertos += 1
	Eventos.golpe.emit(alvo, origem_golpe, dano)
	if quiques_restantes <= 0:
		return _acabar()
	quiques_restantes -= 1
	alvo = proximo_alvo(global_position, candidatos, _atingidos, CFG.BOLA_ALCANCE_QUIQUE)
	if alvo == null:
		return _acabar()
	return true


func _acabar() -> bool:
	_acabou = true
	terminou.emit(acertos)
	queue_free()
	return false


## Função pura (testada): o monstrinho coletável mais próximo, dentro do alcance, que a
## bola ainda não atingiu. null se não há.
static func proximo_alvo(origem: Vector2, candidatos: Array, atingidos: Dictionary, alcance: float) -> Residuo:
	var melhor: Residuo = null
	var melhor_d2: float = alcance * alcance
	for c in candidatos:
		var r := c as Residuo
		if r == null or not r.pode_ser_coletado() or atingidos.has(r.get_instance_id()):
			continue
		var d2: float = origem.distance_squared_to(r.global_position)
		if d2 <= melhor_d2:
			melhor_d2 = d2
			melhor = r
	return melhor


func _draw() -> void:
	if _bola == null:
		draw_circle(Vector2.ZERO, CFG.BOLA_DISTANCIA_ACERTO * 0.5, cor)
