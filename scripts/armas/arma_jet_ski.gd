class_name ArmaJetSki
extends ArmaBase
## EVOLUÇÃO da boia (boia nível 5 + Velocidade, ESCOPO §5 Etapa 2.5): jet ski de resgate.
## N boias giram numa órbita LARGA em volta do jogador. O raio da órbita vai e volta (seno)
## e cada boia está numa fase diferente: enquanto uma sai para longe, outra volta para
## perto. É o "ricochete": a boia vai, bate em quem está no caminho e volta.
## Cada boia golpeia quem encosta, com um tempo de regolpe (sem "moer" o mesmo monstrinho).

var _angulo: float = 0.0
var _tempo: float = 0.0
var _boias: Array[Node2D] = []
## instance_id do monstrinho -> segundos de partida no último golpe
var _ultimo_golpe: Dictionary = {}


func qtd_boias() -> int:
	return CFG.JET_SKI_QTD + projeteis_extra


func raio_golpe() -> float:
	return CFG.JET_SKI_RAIO_GOLPE * mult_area


## Função pura (testada): raio da órbita da boia "i" de "qtd" no tempo t. A fase espalha as
## boias: com 3 boias, uma está longe, outra no meio e outra perto ao mesmo tempo.
static func raio_orbita(t: float, i: int, qtd: int, area: float = 1.0) -> float:
	var fase: float = TAU * i / maxf(qtd, 1)
	var vaivem: float = (sin(TAU * CFG.JET_SKI_FREQ_VAIVEM * t + fase) + 1.0) * 0.5
	return lerpf(CFG.JET_SKI_RAIO_MIN, CFG.JET_SKI_RAIO_MAX, vaivem) * area


func _ao_mudar_nivel() -> void:
	while _boias.size() < qtd_boias():
		var b := _nova_boia()
		add_child(b)
		_boias.append(b)


## Cada "boia" do jet ski: a espuma animada (branca, tingida na cor da arma) embaixo e o
## jet ski (cores fixas) por cima. Sem a arte, usa a boia da arma base; sem nada, círculo.
func _nova_boia() -> Node2D:
	var no := Node2D.new()
	var sf: SpriteFrames = Config.ARTE.quadros(Config.ARTE.JET_SKI_ANIM, Config.ARTE.QUADROS_ARMA_NOVA, Config.JUICE.FPS_ARMA_EVOLUCAO)
	if sf:
		var espuma := AnimatedSprite2D.new()
		espuma.sprite_frames = sf
		espuma.modulate = cor_arma()
		espuma.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
		espuma.play("default")
		no.add_child(espuma)
	var tex: Texture2D = Config.ARTE.textura(Config.ARTE.JET_SKI)
	if tex == null:
		tex = Config.ARTE.textura(Config.ARTE.BOIA) # reserva: a boia da arma base
	if tex:
		var s := Sprite2D.new()
		s.texture = tex # cores fixas (ARTE_COR_FIXA): o jet ski e a boia já vêm coloridos
		s.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
		no.add_child(s)
	return no


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	global_position = jogador.global_position
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Um passo (o teste chama direto). Devolve quantos golpes saíram neste passo.
func avancar(delta: float, candidatos: Array) -> int:
	_tempo += delta
	_angulo = fposmod(_angulo + CFG.JET_SKI_VEL_ANGULAR * delta, TAU)
	var golpes: int = 0
	for i in _boias.size():
		var a: float = _angulo + TAU * i / _boias.size()
		_boias[i].position = Vector2.from_angle(a) * raio_orbita(_tempo, i, _boias.size(), mult_area)
		_boias[i].rotation = a + PI * 0.5 # de frente para onde anda (tangente da órbita)
		for r in dentro_do_raio(_boias[i].global_position, candidatos, raio_golpe()):
			var chave: int = r.get_instance_id()
			if _tempo - float(_ultimo_golpe.get(chave, -INF)) < CFG.JET_SKI_INTERVALO_REGOLPE_SEG:
				continue
			_ultimo_golpe[chave] = _tempo
			golpear(r, CFG.JET_SKI_DANO)
			golpes += 1
	_limpar_registro()
	queue_redraw()
	return golpes


## Esquece golpes antigos (o dicionário não cresce sem fim).
func _limpar_registro() -> void:
	if _ultimo_golpe.size() < CFG.VASSOURA_MAX_REGISTROS:
		return
	for chave in _ultimo_golpe.keys():
		if _tempo - float(_ultimo_golpe[chave]) >= CFG.JET_SKI_INTERVALO_REGOLPE_SEG:
			_ultimo_golpe.erase(chave)


## Rastro de espuma (na cor da arma) embaixo de cada boia; sem arte, a boia é um círculo.
func _draw() -> void:
	var c: Color = cor_arma()
	c.a = Config.JUICE.ALFA_DISCO_COR_ARMA * 0.5
	for b in _boias:
		if b.get_child_count() == 0:
			draw_circle(b.position, raio_golpe(), c)
			draw_circle(b.position, raio_golpe() * 0.6, cor_arma())
