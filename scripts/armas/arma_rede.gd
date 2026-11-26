class_name ArmaRede
extends ArmaBase
## Rede de coleta (ESCOPO §3 item 1): a cada intervalo arremessa uma rede no ponto com MAIS
## itens juntos e golpeia TODOS na área.
## Níveis (config/armas.gd): +área, +cadência, +dano.

var _tempo_desde_arremesso: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo_desde_arremesso += delta
	if _tempo_desde_arremesso < intervalo(float(do_nivel(CFG.REDE_INTERVALO_SEG))):
		return
	var origem: Vector2 = jogador.global_position
	var candidatos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.REDE_ALCANCE, CFG.REDE_MAX_CANDIDATOS)
	if candidatos.is_empty():
		return
	_tempo_desde_arremesso = 0.0
	var raio: float = raio_area()
	# Mochila: +1 rede por cópia, cada uma no próximo ponto mais cheio (sem repetir a turma)
	for ponto in ArmaCortada.pontos_de_queda(candidatos, raio, 1 + projeteis_extra):
		var rede := Rede.new()
		rede.configurar(cor_arma(), origem, ponto, raio)
		rede.pousou.connect(_on_pousou.bind(raio))
		camada_projeteis.add_child(rede)
		rede.reset_physics_interpolation() # nasce no ponto certo (ver ArmaBase.nascer_no_lugar)


func raio_area() -> float:
	return float(do_nivel(CFG.REDE_RAIO_AREA)) * mult_area


## Função pura: posição do item com mais vizinhos dentro do raio (onde a rede pega mais).
## Empate fica com o mais próximo do jogador (a lista vem ordenada por distância).
static func ponto_mais_cheio(itens: Array, raio: float) -> Vector2:
	var melhor: Vector2 = itens[0].global_position
	var melhor_qtd: int = -1
	var raio2: float = raio * raio
	for a in itens:
		var qtd: int = 0
		for b in itens:
			if a.global_position.distance_squared_to(b.global_position) <= raio2:
				qtd += 1
		if qtd > melhor_qtd:
			melhor_qtd = qtd
			melhor = a.global_position
	return melhor


func _on_pousou(posicao: Vector2, raio: float) -> void:
	var dano: int = int(do_nivel(CFG.REDE_DANO))
	var raio2: float = raio * raio
	for r in get_tree().get_nodes_in_group("residuos"):
		var item := r as Residuo
		if item and posicao.distance_squared_to(item.global_position) <= raio2:
			golpear(item, dano)
