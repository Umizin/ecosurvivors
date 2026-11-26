class_name ArmaRedeArrasto
extends ArmaBase
## EVOLUÇÃO da rede (rede nível 5 + Ímã, ESCOPO §5 Etapa 1.5): rede de arrasto.
## A cada intervalo arremessa uma rede gigante onde há mais itens. Ao pousar, PUXA os
## itens do raio de puxão para o centro e, no fim do puxão, golpeia TODOS os itens dentro
## do raio final.

var _tempo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	if _tempo < intervalo(CFG.REDE_ARRASTO_INTERVALO_SEG):
		return
	var candidatos := mais_proximos(jogador.global_position, get_tree().get_nodes_in_group("residuos"), CFG.REDE_ARRASTO_ALCANCE, CFG.REDE_MAX_CANDIDATOS)
	if candidatos.is_empty():
		return
	_tempo = 0.0
	var ponto: Vector2 = ArmaRede.ponto_mais_cheio(candidatos, raio_puxao())
	var rede := RedeArrasto.new()
	rede.configurar(cor_arma(), jogador.global_position, ponto, raio_puxao(), raio_golpe())
	rede.terminou_puxao.connect(_on_terminou_puxao)
	camada_projeteis.add_child(rede)
	rede.reset_physics_interpolation() # nasce no ponto certo (ver ArmaBase.nascer_no_lugar)


func raio_puxao() -> float:
	return CFG.REDE_ARRASTO_RAIO_PUXAO * mult_area_pulso()


func raio_golpe() -> float:
	return CFG.REDE_ARRASTO_RAIO_GOLPE * mult_area_pulso()


## Os itens coletáveis dentro do raio de puxão são arrastados (função pura, testada).
static func itens_para_puxar(itens: Array, centro: Vector2, raio: float) -> Array[Residuo]:
	var saida: Array[Residuo] = []
	var raio2: float = raio * raio
	for r in itens:
		var item := r as Residuo
		if item and item.pode_ser_coletado() and centro.distance_squared_to(item.global_position) <= raio2:
			saida.append(item)
	return saida


func _on_terminou_puxao(centro: Vector2) -> void:
	var raio2: float = raio_golpe() * raio_golpe()
	for r in get_tree().get_nodes_in_group("residuos"):
		var item := r as Residuo
		if item and centro.distance_squared_to(item.global_position) <= raio2:
			golpear(item, CFG.REDE_ARRASTO_DANO)
