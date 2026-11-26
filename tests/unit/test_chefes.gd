extends GutTest
## Chefes com tempo (ESCOPO §5 Etapa 2i): 60 s para derrotar; o tempo acabou = afunda e
## soma Poluição; derrotado = recompensa (itens na sacola, ecoponto grátis); o Sacolão
## estoura em sacolinhas; vida escala com a etapa; moedas do chefe.

const CFG = preload("res://scripts/config/chefes.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")

var camada: Node2D
var jogador: Node2D
var chefes: Chefes
var _afundados: Array = []
var _derrotados: Array = []
var _para_sacola: Array = []


func before_each() -> void:
	camada = add_child_autoqfree(Node2D.new())
	jogador = add_child_autoqfree(Node2D.new())
	jogador.global_position = Vector2(1200, 900)
	add_child_autoqfree(Coleta.new())
	chefes = Chefes.new()
	chefes.camada_residuos = camada
	chefes.jogador = jogador
	chefes.residuo_cena = CENA_RESIDUO
	add_child_autoqfree(chefes)
	chefes.definir_semente(1)
	_afundados = []
	_derrotados = []
	_para_sacola = []
	Eventos.chefe_afundou.connect(_on_afundou)
	Eventos.chefe_derrotado.connect(_on_derrotado)
	Eventos.itens_para_sacola.connect(_on_sacola)


func after_each() -> void:
	Eventos.chefe_afundou.disconnect(_on_afundou)
	Eventos.chefe_derrotado.disconnect(_on_derrotado)
	Eventos.itens_para_sacola.disconnect(_on_sacola)


func _on_afundou(id: String) -> void:
	_afundados.append(id)


func _on_derrotado(id: String, _p: Vector2) -> void:
	_derrotados.append(id)


func _on_sacola(itens: Array) -> void:
	_para_sacola.append_array(itens)


func test_tempo_acabou_chefe_afunda() -> void:
	var c: Chefe = chefes.surgir("pneu_rolante")
	chefes.avancar(CFG.TEMPO_LIMITE_SEG - 1.0)
	assert_eq(_afundados.size(), 0, "ainda tem 1 s")
	chefes.avancar(2.0)
	assert_eq(_afundados, ["pneu_rolante"])
	assert_null(chefes.chefe_atual)
	assert_false(c.pode_ser_coletado(), "afundando: as armas param de mirar")
	assert_eq(_derrotados.size(), 0)


func test_derrotado_antes_do_tempo_da_recompensa() -> void:
	var c: Chefe = chefes.surgir("pneu_rolante")
	chefes.avancar(10.0)
	Eventos.golpe.emit(c, "jato", c.resistencia) # a Coleta zera a vida
	assert_eq(_derrotados, ["pneu_rolante"])
	assert_eq(_para_sacola.size(), CFG.ITENS_SACOLA_CHEFE, "itens vão para a sacola (triagem)")
	assert_null(chefes.chefe_atual)
	chefes.avancar(CFG.TEMPO_LIMITE_SEG)
	assert_eq(_afundados.size(), 0, "derrotado não afunda depois")
	assert_eq(chefes.derrotados, ["pneu_rolante"])


func test_golpe_parcial_tira_vida() -> void:
	var c: Chefe = chefes.surgir("sacolao")
	var vida: int = c.resistencia
	Eventos.golpe.emit(c, "jato", 1)
	assert_eq(c.resistencia, vida - 1)
	assert_eq(_derrotados.size(), 0)


func test_sacolao_estoura_em_sacolinhas() -> void:
	var c: Chefe = chefes.surgir("sacolao")
	Eventos.golpe.emit(c, "jato", c.resistencia)
	await wait_frames(2)
	var sacolinhas: Array = camada.get_children().filter(func(n: Node) -> bool: return n is Residuo and not n is Chefe)
	assert_between(sacolinhas.size(), CFG.SACOLINHAS_MIN, CFG.SACOLINHAS_MAX)
	for s in sacolinhas:
		assert_eq(str(s.dados["id"]), CFG.ID_ITEM_SACOLINHA, "sacola plástica de verdade (vai para a triagem)")


func test_vida_escala_com_a_etapa() -> void:
	assert_gt(Chefes.vida_do_chefe("sacolao", 3), Chefes.vida_do_chefe("sacolao", 1))
	assert_eq(Chefes.tempo_surgimento("sacolao", 300.0), 90.0)
	assert_eq(Chefes.tempo_surgimento("ilha_de_lixo", 300.0), 270.0)


func test_moedas_do_chefe_e_bonus_do_final() -> void:
	var base: int = Moedas.calcular({})
	assert_eq(Moedas.calcular({"chefes_derrotados": 2}), base + 2 * CFG_META.MOEDAS_POR_CHEFE)
	assert_eq(Moedas.calcular({"chefes_derrotados": 1, "chefe_final_derrotado": true}), base + CFG_META.MOEDAS_POR_CHEFE + CFG_META.BONUS_CHEFE_FINAL)


func test_partida_soma_poluicao_quando_afunda() -> void:
	var partida := Partida.new()
	partida.trocar_cena = false
	add_child_autoqfree(partida)
	Eventos.chefe_afundou.emit("sacolao")
	assert_almost_eq(partida.poluicao, CFG.POLUICAO_AFUNDOU, 0.001)
	partida.em_andamento = false
