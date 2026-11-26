class_name ArmaBoia
extends ArmaBase
## Boia bumerangue (arma inicial do salva-vidas, ESCOPO §5 Etapa 2d): a cada intervalo
## arremessa N boias (em leque) na direção do monstrinho mais próximo; cada uma vai e volta.
## Níveis (config/armas.gd): +distância, +boias, +dano, cadência.

var _tempo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	if _tempo < intervalo(float(do_nivel(CFG.BOIA_INTERVALO_SEG))):
		return
	var origem: Vector2 = jogador.global_position
	var alvos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.BOIA_MIRA_ALCANCE, 1)
	if alvos.is_empty():
		return # sem alvo, fica "carregada" até alguém chegar perto
	_tempo = 0.0
	arremessar(origem, origem.direction_to(alvos[0].global_position))


## Cria as boias abertas em leque em volta da direção (1 boia = reto no alvo).
func arremessar(origem: Vector2, direcao: Vector2) -> Array[Boia]:
	var qtd: int = int(do_nivel(CFG.BOIA_QTD)) + projeteis_extra
	var criadas: Array[Boia] = []
	for i in qtd:
		var desvio: float = (i - (qtd - 1) * 0.5) * CFG.BOIA_LEQUE_RAD
		var b := Boia.new()
		b.configurar(origem, direcao.rotated(desvio), float(do_nivel(CFG.BOIA_DISTANCIA)), CFG.BOIA_RAIO * mult_area, int(do_nivel(CFG.BOIA_DANO)), jogador, id, cor_arma())
		camada_projeteis.add_child(b)
		b.reset_physics_interpolation() # nasce no ponto certo (ver nascer_no_lugar)
		criadas.append(b)
	return criadas
