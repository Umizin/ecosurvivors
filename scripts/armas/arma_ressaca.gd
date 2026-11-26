class_name ArmaRessaca
extends ArmaBase
## EVOLUÇÃO da onda (onda nível 5 + Ímã, ESCOPO §5 Etapa 2.5): ressaca. A cada intervalo,
## uma linha de ressaca passa pelo jogador na direção do monstrinho mais próximo, PUXA quem
## está perto para cima dela e golpeia todos de uma vez (scripts/entidades/ressaca.gd).
## Mochila: +1 linha por cópia, espalhadas em volta (2 linhas = um "X").

var _tempo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	if _tempo < intervalo(CFG.RESSACA_INTERVALO_SEG):
		return
	var origem: Vector2 = jogador.global_position
	var alvos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.RESSACA_MIRA_ALCANCE, 1)
	if alvos.is_empty():
		return
	_tempo = 0.0
	soltar(origem, origem.direction_to(alvos[0].global_position))


## Cria as linhas (a 1ª na direção do alvo; as outras giradas por igual). Devolve as criadas.
func soltar(origem: Vector2, direcao: Vector2) -> Array[Ressaca]:
	var qtd: int = 1 + projeteis_extra
	var criadas: Array[Ressaca] = []
	for i in qtd:
		# Uma linha vale nos dois sentidos: girar meia volta (PI) já cobre todas as direções
		var r := Ressaca.new()
		r.configurar(origem, direcao.rotated(PI * i / qtd), CFG.RESSACA_MEIA_COMPRIMENTO * mult_area,
			CFG.RESSACA_DISTANCIA_PUXAO * mult_area, CFG.RESSACA_MEIA_LARGURA_GOLPE * mult_area, id, cor_arma())
		camada_projeteis.add_child(r)
		r.reset_physics_interpolation()
		criadas.append(r)
	return criadas
