extends GutTest
## Combate SEM cor (ESCOPO §3 itens 1 e 2, ciclo de 2026-11-22): qualquer arma atinge
## qualquer resíduo; zerou a resistência = destruído -> sacola + gema de XP.

const CENA_RESIDUO = preload("res://cenas/residuo.tscn")
const CFG_PROG = preload("res://scripts/config/progressao.gd")

var _destruidos: Array = []


func before_each() -> void:
	_destruidos = []
	Eventos.residuo_destruido.connect(_on_destruido)


func after_each() -> void:
	Eventos.residuo_destruido.disconnect(_on_destruido)


func _on_destruido(dados: Dictionary, _pos: Vector2, origem: String, xp: int) -> void:
	_destruidos.append({"dados": dados, "origem": origem, "xp": xp})


func _item(cor: String, resistencia: int = 1, dourado: bool = false) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "teste_" + cor, "nome": "Teste", "material": "x", "cor": cor, "texto_erro": "x"}, 0.0, null, resistencia, dourado)
	add_child_autoqfree(r)
	return r


func _coleta() -> Coleta:
	return add_child_autoqfree(Coleta.new())


func test_qualquer_arma_destroi_qualquer_material() -> void:
	var coleta := _coleta()
	for cor in preload("res://scripts/config/cores.gd").ORDEM:
		for arma in ["jato", "vassoura", "rede", "mangueira", "furacao", "rede_arrasto"]:
			var item := _item(cor)
			coleta.processar_impacto(item, arma, 1)
			assert_false(item.pode_ser_coletado(), "%s destrói item %s" % [arma, cor])
	assert_eq(_destruidos.size(), 36, "sem erro de cor no combate: tudo vira sacola")


func test_resistencia_2_precisa_de_2_golpes() -> void:
	var coleta := _coleta()
	var lata := _item("amarelo", 2)
	coleta.processar_impacto(lata, "jato", 1)
	assert_eq(lata.resistencia, 1)
	assert_true(lata.pode_ser_coletado())
	assert_eq(_destruidos.size(), 0, "golpe que não zera não destrói")
	coleta.processar_impacto(lata, "vassoura", 1)
	assert_false(lata.pode_ser_coletado())
	assert_eq(_destruidos.size(), 1)
	assert_eq(_destruidos[0]["origem"], "vassoura")


func test_dano_maior_que_resistencia_destroi_de_uma_vez() -> void:
	var coleta := _coleta()
	var lata := _item("amarelo", 2)
	coleta.processar_impacto(lata, "rede", 3)
	assert_false(lata.pode_ser_coletado())
	assert_eq(lata.resistencia, 0, "resistência nunca fica negativa")


func test_item_ja_destruido_ignora_golpes() -> void:
	var coleta := _coleta()
	var pet := _item("vermelho")
	coleta.processar_impacto(pet, "jato", 1)
	coleta.processar_impacto(pet, "jato", 1)
	assert_eq(_destruidos.size(), 1, "um item só entra uma vez na sacola")


func test_dourado_vai_para_a_sacola_com_a_marca() -> void:
	var coleta := _coleta()
	coleta.processar_impacto(_item("amarelo", 1, true), "jato", 1)
	assert_true(bool(_destruidos[0]["dados"].get("dourado", false)))
	assert_eq(_destruidos[0]["xp"], CFG_PROG.XP_POR_ACERTO, "no combate o dourado vale o normal: o jackpot é na triagem")


func test_xp_do_item_cresce_com_a_resistencia() -> void:
	assert_eq(Residuo.xp_do_item(1), CFG_PROG.XP_POR_ACERTO)
	assert_eq(Residuo.xp_do_item(3), CFG_PROG.XP_POR_ACERTO * 3)


func test_combo_de_triagem_multiplica_a_gema_do_combate() -> void:
	var prog: Progressao = add_child_autoqfree(Progressao.new())
	var gemas: Array[int] = []
	var ao_soltar := func(v: int, _p: Vector2) -> void: gemas.append(v)
	Eventos.gema_solta.connect(ao_soltar)
	Eventos.residuo_destruido.emit({"id": "x"}, Vector2.ZERO, "jato", 10)
	Eventos.combo_mudou.emit(CFG_PROG.ACERTOS_POR_DEGRAU_COMBO, 2)
	Eventos.residuo_destruido.emit({"id": "x"}, Vector2.ZERO, "jato", 10)
	Eventos.combo_mudou.emit(0, 1) # erro na triagem zera
	Eventos.residuo_destruido.emit({"id": "x"}, Vector2.ZERO, "jato", 10)
	Eventos.gema_solta.disconnect(ao_soltar)
	assert_eq(gemas, [10, 20, 10] as Array[int])
	assert_eq(prog.xp, 0, "gema no chão ainda não é XP")


func test_multiplicador_do_combo_tem_degraus_e_teto() -> void:
	assert_eq(Progressao.multiplicador_combo(0), 1)
	assert_eq(Progressao.multiplicador_combo(CFG_PROG.ACERTOS_POR_DEGRAU_COMBO - 1), 1)
	assert_eq(Progressao.multiplicador_combo(CFG_PROG.ACERTOS_POR_DEGRAU_COMBO), 2)
	assert_eq(Progressao.multiplicador_combo(9999), CFG_PROG.MULT_COMBO_MAX)
