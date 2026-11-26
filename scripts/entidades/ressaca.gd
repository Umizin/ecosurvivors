class_name Ressaca
extends Node2D
## Uma linha de ressaca (evolução da onda, ESCOPO §5 Etapa 2.5). Fica parada no mundo onde
## nasceu. Ao nascer, marca quem está perto da linha (até a distância de puxão); durante um
## tempo curto arrasta esses monstrinhos para cima da linha e, no fim, golpeia todos que
## estão sobre ela. Só avisa os golpes (Eventos.golpe).

signal golpeou(atingidos: int)

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var direcao: Vector2 = Vector2.RIGHT
var meia_comprimento: float = CFG.RESSACA_MEIA_COMPRIMENTO
var distancia_puxao: float = CFG.RESSACA_DISTANCIA_PUXAO
var meia_largura_golpe: float = CFG.RESSACA_MEIA_LARGURA_GOLPE
var origem_golpe: String = "ressaca"
var cor: Color = Color.WHITE
var _tempo: float = 0.0
var _puxados: Array[Residuo] = []
var _marcou: bool = false
var _acabou: bool = false
var _anim: AnimatedSprite2D = null


func configurar(centro: Vector2, dir: Vector2, meia_comp: float, dist_puxao: float, meia_golpe: float, id_arma: String, cor_arma: Color) -> void:
	position = centro
	direcao = dir.normalized()
	rotation = direcao.angle()
	meia_comprimento = meia_comp
	distancia_puxao = dist_puxao
	meia_largura_golpe = meia_golpe
	origem_golpe = id_arma
	cor = cor_arma


func _ready() -> void:
	var sf: SpriteFrames = ARTE.quadros(ARTE.RESSACA_ANIM, ARTE.QUADROS_ARMA_NOVA, JUICE.FPS_ARMA_EVOLUCAO)
	if sf:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = sf
		_anim.modulate = cor
		# A arte anda para a direita: estica no comprimento e escala inteira na largura
		var quadro: Vector2 = sf.get_frame_texture("default", 0).get_size()
		var escala_l: float = maxf(1.0, roundf(meia_largura_golpe / CFG.RESSACA_MEIA_LARGURA_ARTE_PX))
		_anim.scale = Vector2(meia_comprimento * 2.0 / maxf(quadro.x, 1.0), escala_l)
		_anim.play("default")
		add_child(_anim)


## Função pura (testada): posição do ponto nos eixos da linha: x = ao longo, y = de lado.
static func coordenadas(centro: Vector2, dir: Vector2, ponto: Vector2) -> Vector2:
	var rel: Vector2 = ponto - centro
	return Vector2(rel.dot(dir), rel.dot(dir.orthogonal()))


## Função pura (testada): quem está dentro da faixa (meia_comp ao longo, meia_lado de lado).
static func na_faixa(centro: Vector2, dir: Vector2, meia_comp: float, meia_lado: float, candidatos: Array) -> Array[Residuo]:
	var saida: Array[Residuo] = []
	for c in candidatos:
		var r := c as Residuo
		if r == null or not r.pode_ser_coletado():
			continue
		var p: Vector2 = coordenadas(centro, dir, r.global_position)
		if absf(p.x) <= meia_comp and absf(p.y) <= meia_lado:
			saida.append(r)
	return saida


func _physics_process(delta: float) -> void:
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo (o teste chama direto). Devolve false quando a ressaca acabou.
func avancar(delta: float, candidatos: Array) -> bool:
	if _acabou:
		return false
	if not _marcou:
		_marcou = true
		_puxados = na_faixa(global_position, direcao, meia_comprimento, distancia_puxao, candidatos)
	_tempo += delta
	_puxar(delta)
	queue_redraw()
	if _tempo < CFG.RESSACA_DURACAO_PUXAO_SEG:
		return true
	var atingidos := na_faixa(global_position, direcao, meia_comprimento, meia_largura_golpe, candidatos)
	for r in atingidos:
		Eventos.golpe.emit(r, origem_golpe, CFG.RESSACA_DANO)
	golpeou.emit(atingidos.size())
	_acabou = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, JUICE.DURACAO_SUMIR_REDE_ARRASTO_SEG)
	t.tween_callback(queue_free)
	return false


## Arrasta cada marcado para o ponto da linha mais perto dele (de lado, sem mudar o "ao longo").
func _puxar(delta: float) -> void:
	var passo: float = CFG.RESSACA_VELOCIDADE_PUXAO * delta
	for r in _puxados:
		if not is_instance_valid(r) or not r.pode_ser_coletado():
			continue
		var p: Vector2 = coordenadas(global_position, direcao, r.global_position)
		var na_linha: Vector2 = global_position + direcao * p.x
		r.global_position = r.global_position.move_toward(na_linha, passo)


## Faixa do puxão afinando até a faixa do golpe (o jogador vê o que vai ser golpeado).
func _draw() -> void:
	var t: float = clampf(_tempo / CFG.RESSACA_DURACAO_PUXAO_SEG, 0.0, 1.0)
	var lado: float = lerpf(distancia_puxao, meia_largura_golpe, t)
	var c: Color = cor
	# Com a arte da onda por cima, a faixa fica bem clarinha (só marca a área)
	c.a = JUICE.ALFA_DISCO_COR_ARMA * (0.2 if _anim else 0.5)
	draw_rect(Rect2(-meia_comprimento, -lado, meia_comprimento * 2.0, lado * 2.0), c)
	if _anim == null:
		draw_line(Vector2(-meia_comprimento, 0.0), Vector2(meia_comprimento, 0.0), cor, JUICE.ESPESSURA_CONTORNO)
