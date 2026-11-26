class_name ArmaBolaVolei
extends ArmaBase
## Bola de vôlei (arma inicial da jogadora de vôlei, ESCOPO §5 Etapa 2d): a cada intervalo
## saca N bolas nos monstrinhos mais próximos; cada bola quica de um em um.
## Níveis (config/armas.gd): +quique, +dano, +bola, cadência.

var _tempo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo += delta
	if _tempo < intervalo(float(do_nivel(CFG.BOLA_INTERVALO_SEG))):
		return
	var origem: Vector2 = jogador.global_position
	var qtd: int = int(do_nivel(CFG.BOLA_QTD)) + projeteis_extra
	var alvos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.BOLA_MIRA_ALCANCE, qtd)
	if alvos.is_empty():
		return
	_tempo = 0.0
	for i in qtd:
		var bola := BolaVolei.new()
		bola.configurar(origem, alvos[i % alvos.size()], int(do_nivel(CFG.BOLA_QUIQUES)), int(do_nivel(CFG.BOLA_DANO)), id, cor_arma())
		camada_projeteis.add_child(bola)
		bola.reset_physics_interpolation()
