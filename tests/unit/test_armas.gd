extends GutTest
## Mira das armas e golpe sem cor (ESCOPO §3 item 1, ciclo de 2026-11-22).

const CENA_RESIDUO = preload("res://cenas/residuo.tscn")


func _item(pos: Vector2) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, 1)
	r.position = pos
	add_child_autoqfree(r)
	return r


func test_mais_proximos_ordena_e_respeita_alcance() -> void:
	var perto := _item(Vector2(10, 0))
	var medio := _item(Vector2(50, 0))
	var _longe := _item(Vector2(500, 0))
	var alvos := ArmaBase.mais_proximos(Vector2.ZERO, [_longe, medio, perto], 100.0, 5)
	assert_eq(alvos.size(), 2, "fora do alcance não entra")
	assert_eq(alvos[0], perto)
	assert_eq(alvos[1], medio)


func test_rede_mira_onde_tem_mais_itens() -> void:
	var sozinho := _item(Vector2(0, 0))
	var grupo: Array = [_item(Vector2(300, 0)), _item(Vector2(310, 0)), _item(Vector2(305, 10))]
	var ponto: Vector2 = ArmaRede.ponto_mais_cheio([sozinho] + grupo, 50.0)
	assert_true(ponto.distance_to(Vector2(305, 0)) < 20.0, "rede vai no grupo, não no item sozinho")


func test_cor_das_armas_nunca_e_cor_de_lixeira() -> void:
	var cores_lixeira: Array = preload("res://scripts/config/cores.gd").RGB.values()
	for id in preload("res://scripts/config/armas.gd").COR_ARMA:
		var c: Color = preload("res://scripts/config/armas.gd").COR_ARMA[id]
		for l in cores_lixeira:
			assert_false(c.is_equal_approx(l), "%s não pode usar a cor de uma lixeira" % id)


func test_golpe_da_arma_nao_tem_cor() -> void:
	var golpes: Array = []
	var ao_golpe := func(r: Node2D, origem: String, dano: int) -> void: golpes.append([r, origem, dano])
	Eventos.golpe.connect(ao_golpe)
	var arma: ArmaBase = add_child_autoqfree(ArmaBase.new())
	arma.id = "vassoura"
	var item := _item(Vector2.ZERO)
	arma.golpear(item, 2)
	Eventos.golpe.disconnect(ao_golpe)
	assert_eq(golpes, [[item, "vassoura", 2]])
