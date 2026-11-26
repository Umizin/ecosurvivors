class_name ArmaJato
extends ArmaBase
## Jato de coleta (ESCOPO §3 item 1): a cada intervalo atira no(s) resíduo(s) mais
## próximo(s), de qualquer material. O jogador não mira: ele anda e sobrevive.
## Níveis (config/armas.gd): +cadência, +projéteis, +dano.

const JATO_CENA = preload("res://cenas/jato.tscn")

var _tempo_desde_disparo: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_tempo_desde_disparo += delta
	if _tempo_desde_disparo < intervalo(float(do_nivel(CFG.JATO_INTERVALO_SEG))):
		return
	var origem: Vector2 = jogador.global_position
	var qtd: int = int(do_nivel(CFG.JATO_PROJETEIS)) + projeteis_extra
	var alvos := mais_proximos(origem, get_tree().get_nodes_in_group("residuos"), CFG.JATO_ALCANCE, qtd)
	if alvos.is_empty():
		return # sem alvo, o jato fica "carregado" e dispara assim que algo entrar no alcance
	_tempo_desde_disparo = 0.0
	var dano: int = int(do_nivel(CFG.JATO_DANO))
	for i in qtd:
		# Menos alvos que jatos: os extras repetem os alvos (do mais perto ao mais longe)
		var jato: Jato = JATO_CENA.instantiate()
		jato.configurar(cor_arma(), alvos[i % alvos.size()], origem, dano, id)
		camada_projeteis.add_child(jato)
		jato.reset_physics_interpolation() # nasce no ponto certo (ver ArmaBase.nascer_no_lugar)
