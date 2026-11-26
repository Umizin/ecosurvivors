extends GutTest
## Gemas de XP (ESCOPO §3 item 2): valor = XP do item x combo de triagem; só somam XP ao encostar;
## acima do limite, as antigas se fundem sem perder XP.

const CFG = preload("res://scripts/config/progressao.gd")

var _gemas_soltas: Array[int] = []


func _on_gema(valor: int, _pos: Vector2) -> void:
	_gemas_soltas.append(valor)


func test_valor_gema_e_xp_vezes_combo() -> void:
	assert_eq(Progressao.valor_gema(10, 0), 10, "sem combo, x1")
	assert_eq(Progressao.valor_gema(10, CFG.ACERTOS_POR_DEGRAU_COMBO), 20, "1 degrau, x2")
	assert_eq(Progressao.valor_gema(20, 9999), 20 * CFG.MULT_COMBO_MAX, "teto do combo")


func test_destruido_solta_gema_e_xp_so_conta_ao_coletar() -> void:
	var prog: Progressao = add_child_autoqfree(Progressao.new())
	_gemas_soltas = []
	Eventos.gema_solta.connect(_on_gema)
	for i in 3:
		Eventos.residuo_destruido.emit({"id": "x", "cor": "azul"}, Vector2.ZERO, "jato", 10)
	Eventos.gema_solta.disconnect(_on_gema)
	assert_eq(_gemas_soltas.size(), 3, "1 gema por item destruído")
	assert_eq(_gemas_soltas[0], 10, "sem combo de triagem: x1")
	assert_eq(prog.xp, 0, "gema no chão ainda não é XP")
	Eventos.gema_coletada.emit(30)
	assert_eq(prog.xp, 30, "gema encostou: soma XP")


func test_xp_sobe_de_nivel() -> void:
	var prog: Progressao = add_child_autoqfree(Progressao.new())
	var niveis: Array[int] = []
	var ao_subir := func(n: int) -> void: niveis.append(n)
	Eventos.nivel_subiu.connect(ao_subir)
	prog.somar_xp(Progressao.xp_para_proximo_nivel(1) + 1)
	Eventos.nivel_subiu.disconnect(ao_subir)
	assert_eq(prog.nivel, 2)
	assert_eq(prog.xp, 1, "sobra passa para o nível seguinte")
	assert_eq(niveis, [2] as Array[int])


func test_limite_de_gemas_funde_sem_perder_xp() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var gemas := Gemas.new()
	gemas.camada_gemas = camada
	add_child_autoqfree(gemas)
	var extra: int = 7
	for i in CFG.MAX_GEMAS + extra:
		gemas.criar_gema(1, Vector2(i, 0))
	assert_eq(gemas.quantidade(), CFG.MAX_GEMAS, "nunca passa do limite")
	var soma: int = 0
	for g in gemas._gemas:
		soma += g.valor
	assert_eq(soma, CFG.MAX_GEMAS + extra, "o valor das fundidas foi somado em outra gema")


func test_faixa_da_gema_pelo_valor() -> void:
	assert_eq(Gema.faixa_do_valor(0), 0)
	assert_eq(Gema.faixa_do_valor(CFG.FAIXAS_VALOR_GEMA[1]), 1)
	assert_eq(Gema.faixa_do_valor(999999), CFG.FAIXAS_VALOR_GEMA.size() - 1)
