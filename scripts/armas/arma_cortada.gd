class_name ArmaCortada
extends ArmaBase
## Cortada relâmpago (FUSÃO bola de vôlei + boia, ESCOPO §5 Etapa 2d): a cada intervalo, N
## bolas caem do alto nos pontos com MAIS monstrinhos e um raio atinge a área toda.
## A arte (cortada_relampago_anim.png) tem cores fixas: não é tingida.

var _tempo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	if _tempo < intervalo(CFG.CORTADA_INTERVALO_SEG):
		return
	var candidatos := mais_proximos(jogador.global_position, get_tree().get_nodes_in_group("residuos"), CFG.CORTADA_ALCANCE, CFG.CORTADA_MAX_CANDIDATOS)
	if candidatos.is_empty():
		return
	_tempo = 0.0
	for p in pontos_de_queda(candidatos, raio(), CFG.CORTADA_QTD + projeteis_extra):
		_soltar(p)


func raio() -> float:
	return CFG.CORTADA_RAIO * mult_area


## Função pura (testada): até "qtd" pontos onde a bola pega mais monstrinhos, sem repetir a
## mesma turma (depois de escolher um ponto, quem está no raio dele sai da conta).
static func pontos_de_queda(itens: Array, raio_area: float, qtd: int) -> Array[Vector2]:
	var restantes: Array = itens.duplicate()
	var pontos: Array[Vector2] = []
	var raio2: float = raio_area * raio_area
	while pontos.size() < qtd and not restantes.is_empty():
		var p: Vector2 = ArmaRede.ponto_mais_cheio(restantes, raio_area)
		pontos.append(p)
		restantes = restantes.filter(func(r: Node2D) -> bool: return p.distance_squared_to(r.global_position) > raio2)
	return pontos


func _soltar(ponto: Vector2) -> void:
	var queda := Node2D.new()
	queda.position = ponto
	camada_projeteis.add_child(queda)
	queda.reset_physics_interpolation()
	var fps: float = Config.ARTE.QUADROS_ARMA_NOVA / CFG.CORTADA_DURACAO_QUEDA_SEG
	var anim := efeito_animado(Config.ARTE.CORTADA_RELAMPAGO_ANIM, fps, false, Config.JUICE.ESCALA_SPRITE_ARMA, false)
	if anim:
		anim.centered = false
		# O ponto de impacto da arte cai exatamente no ponto escolhido
		anim.offset = -CFG.CORTADA_PONTO_IMPACTO_ARTE
		anim.play("default")
		queda.add_child(anim)
	# Timer da árvore (pausa junto com o jogo): o raio cai quando a bola chega
	get_tree().create_timer(CFG.CORTADA_DURACAO_QUEDA_SEG, false).timeout.connect(_on_caiu.bind(queda))


func _on_caiu(queda: Node2D) -> void:
	if not is_instance_valid(queda):
		return
	for r in dentro_do_raio(queda.global_position, get_tree().get_nodes_in_group("residuos"), raio()):
		golpear(r, CFG.CORTADA_DANO)
	queda.queue_free()
