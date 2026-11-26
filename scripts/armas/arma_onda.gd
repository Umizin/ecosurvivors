class_name ArmaOnda
extends ArmaBase
## Onda da maré (arma inicial do surfista, ESCOPO §5 Etapa 2d) e, com outros números, o
## Tsunami de limpeza (fusão jato + onda). A cada intervalo solta uma onda na direção do
## monstrinho mais próximo; com 2 ondas, a segunda vai para o lado oposto.
## Níveis da onda (config/armas.gd): +largura, cadência, +dano, +onda.

var _tempo: float = 0.0


func e_tsunami() -> bool:
	return id == "tsunami"


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	var base: float = CFG.TSUNAMI_INTERVALO_SEG if e_tsunami() else float(do_nivel(CFG.ONDA_INTERVALO_SEG))
	if _tempo < intervalo(base):
		return
	var origem: Vector2 = jogador.global_position
	var alvos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.ONDA_MIRA_ALCANCE, 1)
	if alvos.is_empty():
		return
	_tempo = 0.0
	soltar(origem, origem.direction_to(alvos[0].global_position))


## Solta as ondas (a 2ª, se houver, vai no sentido oposto; com a mochila, mais ondas
## espalhadas em volta). Devolve as criadas.
func soltar(origem: Vector2, direcao: Vector2) -> Array[Onda]:
	var qtd: int = (2 if e_tsunami() else int(do_nivel(CFG.ONDA_QTD))) + projeteis_extra
	var criadas: Array[Onda] = []
	for i in qtd:
		var o := Onda.new()
		# Espalhadas por igual em volta: 2 ondas = frente e trás; 3 = triângulo (mochila)
		o.configurar(origem, direcao.rotated(TAU * i / qtd), dados_onda())
		camada_projeteis.add_child(o)
		o.reset_physics_interpolation()
		criadas.append(o)
	return criadas


## Números da onda deste nível (ou do tsunami), já com a passiva de área.
func dados_onda() -> Dictionary:
	if e_tsunami():
		return {"meia_largura": CFG.TSUNAMI_MEIA_LARGURA * mult_area, "meia_profundidade": CFG.TSUNAMI_MEIA_PROFUNDIDADE,
			"velocidade": CFG.TSUNAMI_VELOCIDADE, "distancia": CFG.TSUNAMI_DISTANCIA, "dano": CFG.TSUNAMI_DANO,
			"id": id, "cor": cor_arma(), "anim": Config.ARTE.TSUNAMI_ANIM, "meia_largura_arte": CFG.TSUNAMI_MEIA_LARGURA_ARTE_PX}
	return {"meia_largura": float(do_nivel(CFG.ONDA_MEIA_LARGURA)) * mult_area, "meia_profundidade": CFG.ONDA_MEIA_PROFUNDIDADE,
		"velocidade": CFG.ONDA_VELOCIDADE, "distancia": CFG.ONDA_DISTANCIA, "dano": int(do_nivel(CFG.ONDA_DANO)),
		"id": id, "cor": cor_arma(), "anim": Config.ARTE.ONDA_TOPO_ANIM, "meia_largura_arte": CFG.ONDA_MEIA_LARGURA_ARTE_PX}
