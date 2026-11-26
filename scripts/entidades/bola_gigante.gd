class_name BolaGigante
extends Node2D
## A bola de praia gigante (evolução da bola de vôlei, ESCOPO §5 Etapa 2.5). Anda reta e
## REBATE nas bordas de um retângulo em volta do jogador (a "tela"). A cada quique (de
## tempos em tempos no chão e em cada rebatida) esmaga todos dentro do raio.
## Só avisa os golpes (Eventos.golpe); a regra do dano é da Coleta.

signal quicou(centro: Vector2, atingidos: int)

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var dono: Node2D = null
var velocidade: Vector2 = Vector2.ZERO
var raio_esmagar: float = CFG.BOLA_GIGANTE_RAIO_ESMAGAR
var origem_golpe: String = "bola_gigante"
var cor: Color = Color.WHITE
var quiques: int = 0
var _tempo_quique: float = 0.0
var _visual: Node2D = null
var _impacto: AnimatedSprite2D = null


func configurar(quem: Node2D, vel: Vector2, raio: float, id_arma: String, cor_arma: Color) -> void:
	dono = quem
	velocidade = vel
	raio_esmagar = raio
	origem_golpe = id_arma
	cor = cor_arma
	if is_instance_valid(quem):
		position = quem.global_position


## Arte: bola_gigante.png (a bola, cores fixas: não tinge) e bola_gigante_anim.png (o anel
## do impacto, branco, tingido na cor da arma e tocado a cada quique).
func _ready() -> void:
	var sf: SpriteFrames = ARTE.quadros(ARTE.BOLA_GIGANTE_ANIM, ARTE.QUADROS_ARMA_NOVA, CFG.BOLA_GIGANTE_FPS_IMPACTO, false)
	if sf:
		_impacto = AnimatedSprite2D.new()
		_impacto.sprite_frames = sf
		_impacto.modulate = cor
		_impacto.visible = false
		_impacto.animation_finished.connect(_impacto.hide)
		add_child(_impacto)
	var tex: Texture2D = ARTE.textura(ARTE.BOLA_GIGANTE)
	if tex == null:
		tex = ARTE.textura(ARTE.BOLA_VOLEI) # reserva: a bola da arma base, bem maior
	if tex:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2.ONE * maxf(1.0, roundf(CFG.BOLA_GIGANTE_RAIO_VISUAL / CFG.BOLA_GIGANTE_RAIO_ARTE_PX))
		_visual = s
		add_child(_visual)


## Função pura (testada): rebate a velocidade quando a posição RELATIVA ao jogador passa da
## meia caixa. Devolve {rel (já dentro da caixa), vel, bateu}.
static func rebater(rel: Vector2, vel: Vector2, meia: Vector2) -> Dictionary:
	var bateu: bool = false
	if absf(rel.x) > meia.x:
		vel.x = -signf(rel.x) * absf(vel.x)
		rel.x = clampf(rel.x, -meia.x, meia.x)
		bateu = true
	if absf(rel.y) > meia.y:
		vel.y = -signf(rel.y) * absf(vel.y)
		rel.y = clampf(rel.y, -meia.y, meia.y)
		bateu = true
	return {"rel": rel, "vel": vel, "bateu": bateu}


func _physics_process(delta: float) -> void:
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo (o teste chama direto). Devolve true se quicou (esmagou) neste passo.
func avancar(delta: float, candidatos: Array) -> bool:
	if not is_instance_valid(dono):
		queue_free()
		return false
	var centro: Vector2 = dono.global_position
	var r: Dictionary = rebater(global_position + velocidade * delta - centro, velocidade, CFG.BOLA_GIGANTE_MEIA_CAIXA)
	velocidade = r["vel"]
	global_position = centro + r["rel"]
	_tempo_quique += delta
	var quica: bool = bool(r["bateu"]) or _tempo_quique >= CFG.BOLA_GIGANTE_INTERVALO_QUIQUE_SEG
	if quica:
		_esmagar(candidatos)
	_animar_pulo(delta)
	return quica


func _esmagar(candidatos: Array) -> void:
	_tempo_quique = 0.0
	quiques += 1
	var atingidos := ArmaBase.dentro_do_raio(global_position, candidatos, raio_esmagar)
	for alvo in atingidos:
		Eventos.golpe.emit(alvo, origem_golpe, CFG.BOLA_GIGANTE_DANO)
	quicou.emit(global_position, atingidos.size())
	if _impacto:
		_impacto.scale = Vector2.ONE * maxf(1.0, roundf(raio_esmagar / CFG.BOLA_GIGANTE_RAIO_IMPACTO_ARTE_PX))
		_impacto.visible = true
		_impacto.frame = 0
		_impacto.play("default")


## Entre um quique e outro a bola "sobe e desce" (só o desenho; a área do golpe fica no chão).
func _animar_pulo(delta: float) -> void:
	var t: float = clampf(_tempo_quique / CFG.BOLA_GIGANTE_INTERVALO_QUIQUE_SEG, 0.0, 1.0)
	var altura: float = sin(PI * t) * CFG.BOLA_GIGANTE_ALTURA_PULO_PX
	if _visual:
		_visual.position.y = -altura
		# Gira para o lado em que anda (rola)
		_visual.rotation += signf(velocidade.x) * CFG.BOLA_GIGANTE_GIRO_RAD_SEG * delta
	queue_redraw()


## Sombra/área do esmagamento no chão (na cor da arma); sem arte, a bola é um círculo.
func _draw() -> void:
	var c: Color = cor
	c.a = JUICE.ALFA_DISCO_COR_ARMA * 0.3
	draw_circle(Vector2.ZERO, raio_esmagar, c)
	if _impacto == null:
		draw_arc(Vector2.ZERO, raio_esmagar, 0.0, TAU, 40, cor, JUICE.ESPESSURA_CONTORNO)
	if _visual == null:
		var t: float = clampf(_tempo_quique / CFG.BOLA_GIGANTE_INTERVALO_QUIQUE_SEG, 0.0, 1.0)
		draw_circle(Vector2(0.0, -sin(PI * t) * CFG.BOLA_GIGANTE_ALTURA_PULO_PX), CFG.BOLA_GIGANTE_RAIO_VISUAL, cor)
