extends GutTest
## Evoluções de arma (ESCOPO §5 Etapa 1.5): arma nível 5 + passiva par >= 1 libera a carta
## de evolução, ela é garantida no sorteio e SUBSTITUI a arma base.

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")


func _passivas(extra: Dictionary = {}) -> Dictionary:
	var p := {}
	for id in CFG.PASSIVAS:
		p[id] = 0
	p.merge(extra, true)
	return p


func test_condicao_da_evolucao() -> void:
	var max5: int = CFG_ARMAS.NIVEL_MAX
	assert_eq(Upgrades.evolucoes_disponiveis({"jato": max5}, _passivas()), [] as Array[String], "sem a passiva par")
	assert_eq(Upgrades.evolucoes_disponiveis({"jato": max5 - 1}, _passivas({"cadencia": 3})), [] as Array[String], "arma abaixo do nível 5")
	assert_eq(Upgrades.evolucoes_disponiveis({"jato": max5}, _passivas({"area": 3})), [] as Array[String], "passiva errada")
	assert_eq(Upgrades.evolucoes_disponiveis({"jato": max5}, _passivas({"cadencia": 1})), ["mangueira"] as Array[String])
	assert_eq(Upgrades.evolucoes_disponiveis({"vassoura": max5}, _passivas({"area": 1})), ["furacao"] as Array[String])
	assert_eq(Upgrades.evolucoes_disponiveis({"rede": max5}, _passivas({"ima": 1})), ["rede_arrasto"] as Array[String])


func test_evolucao_e_garantida_no_sorteio() -> void:
	var rng := RandomNumberGenerator.new()
	for semente in 200:
		rng.seed = semente
		var cartas: Array = Upgrades.sortear_cartas({"jato": CFG_ARMAS.NIVEL_MAX}, _passivas({"cadencia": 1}), CFG_ARMAS.LIMITE_ARMAS, CFG.CARTAS_POR_NIVEL, rng)
		assert_eq(cartas.size(), CFG.CARTAS_POR_NIVEL)
		assert_eq(cartas[0].tipo, "evolucao")
		assert_eq(cartas[0].id, "mangueira")
		assert_eq(cartas[0].raridade, "evolucao")


func test_arma_evoluida_nao_volta_como_nova_nem_sobe() -> void:
	var cartas: Array = Upgrades.cartas_possiveis({"mangueira": 1}, _passivas(), CFG_ARMAS.LIMITE_ARMAS)
	for c in cartas:
		assert_ne(c.id, "jato", "o jato virou mangueira: não aparece de novo")
		assert_ne(c.id, "mangueira", "a evolução tem nível único")


func test_escolher_evolucao_substitui_a_arma() -> void:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	# 2026-11-25: o gari começa com a vassoura; o jato entra como arma nova e sobe até o 5
	while int(up.armas.get("jato", 0)) < CFG_ARMAS.NIVEL_MAX:
		up.aplicar({"tipo": "subir", "id": "jato", "nivel_novo": int(up.armas.get("jato", 0)) + 1})
	up.aplicar({"tipo": "passiva", "id": "cadencia", "nivel_novo": 1})
	up.oferecer_rodada(CFG.CARTAS_POR_NIVEL, 1)
	assert_eq(up.cartas_atuais[0].tipo, "evolucao", "garantida no próximo level-up")
	up.escolher(0)
	assert_false(up.armas.has("jato"), "a arma base saiu")
	assert_eq(up.armas.get("mangueira", 0), CFG_ARMAS.NIVEL_EVOLUCAO)
	await wait_frames(1) # o nó antigo sai com queue_free
	var nomes: Array = arsenal.get_children().map(func(n: Node) -> String: return n.get_script().get_global_name())
	assert_true(nomes.has("ArmaMangueira"), "a mangueira entrou")
	assert_false(nomes.has("ArmaJato"), "o nó do jato saiu")


func test_rede_de_arrasto_puxa_todo_material_do_raio() -> void:
	var azul: Residuo = CENA_RESIDUO.instantiate()
	azul.configurar({"id": "jornal", "cor": "azul"}, 0.0, null, 1)
	add_child_autoqfree(azul)
	var vermelho: Residuo = CENA_RESIDUO.instantiate()
	vermelho.configurar({"id": "pet", "cor": "vermelho"}, 0.0, null, 1)
	vermelho.position = Vector2(10, 0)
	add_child_autoqfree(vermelho)
	var longe: Residuo = CENA_RESIDUO.instantiate()
	longe.configurar({"id": "lata", "cor": "amarelo"}, 0.0, null, 1)
	longe.position = Vector2(500, 0)
	add_child_autoqfree(longe)
	var puxados := ArmaRedeArrasto.itens_para_puxar([azul, vermelho, longe], Vector2.ZERO, 100.0)
	assert_eq(puxados, [azul, vermelho] as Array[Residuo], "sem cor no combate: puxa tudo dentro do raio")
