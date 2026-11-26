extends GutTest
## ESCOPO §5 Etapa 2.5 (2026-11-25): os 12 itens novos dos ecopontos. Efeito aplicado,
## máximo de cópias, raridade base fixa nos pesos do sorteio, sorte e liberação na loja.

const CFG_ITENS = preload("res://scripts/config/itens.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CFG_MAPA = preload("res://scripts/config/mapa.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")
const NOVOS: Array[String] = ["figa", "relogio", "chave_grifo", "chave_ecoponto", "cofrinho", "mochila",
	"megafone", "peneira", "guarda_sol", "pimenta", "chinelada", "aspirador"]

var _ativou: Array = []
var _gemas: Array = []


func before_each() -> void:
	_ativou = []
	_gemas = []
	Eventos.item_ativou.connect(_ao_ativar)
	Eventos.gema_solta.connect(_ao_gema)


func after_each() -> void:
	Eventos.item_ativou.disconnect(_ao_ativar)
	Eventos.gema_solta.disconnect(_ao_gema)


func _ao_ativar(id: String, _p: Vector2) -> void:
	_ativou.append(id)


func _ao_gema(valor: int, _p: Vector2) -> void:
	_gemas.append(valor)


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func _item(pos: Vector2, resistencia: int = 99) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, resistencia)
	r.position = pos
	add_child_autoqfree(r)
	return r


func _bonus(id: String, copias: int = 1) -> Dictionary:
	return Itens.bonus_dos_itens({id: {"qtd": copias, "forca": float(copias)}})


# --- Config e loja ---

func test_todos_os_itens_novos_estao_completos() -> void:
	var raridades_base: Array = []
	for id in NOVOS:
		assert_true(CFG_ITENS.ORDEM.has(id), id)
		assert_true(Itens.raridade_fixa(id), "%s tem raridade base fixa" % id)
		assert_true(CFG_UP.RARIDADES.has(Itens.raridade_base(id)), id)
		assert_true(CFG_ITENS.MAX_COPIAS.has(id), "%s tem máximo de cópias" % id)
		assert_ne(Itens.descricao_item(id, Itens.raridade_base(id)), "", "%s tem texto" % id)
		assert_true(CFG_META.ITENS_INICIAIS.has(id) or CFG_META.PRECO_ITEM.has(id), "%s: liberado ou com preço" % id)
		raridades_base.append(Itens.raridade_base(id))
	assert_eq(CFG_ITENS.MAX_COPIAS["chinelada"], 3, "chinelada máx. 3 cópias")
	assert_eq(Itens.raridade_base("pimenta"), "lendaria")
	assert_eq(Itens.raridade_base("mochila"), "rara")
	for r in ["comum", "incomum", "rara", "lendaria"]:
		assert_true(raridades_base.has(r), "há item %s" % r)
	for id in ["relogio", "cofrinho", "megafone"]:
		assert_true(CFG_META.ITENS_INICIAIS.has(id), "%s já vem liberado" % id)
	assert_false(Loja.item_desbloqueado(Loja.perfil_vazio(), "pimenta"), "lendário começa bloqueado")
	assert_gt(Loja.preco_item("pimenta"), Loja.preco_item("chave_grifo"), "lendário custa mais")


func test_raridade_fixa_e_acumula_por_copia_ate_o_teto() -> void:
	var itens := Itens.new()
	add_child_autoqfree(itens)
	var obtidos: Array = []
	var ao_obter := func(i: Dictionary) -> void: obtidos.append(i)
	Eventos.item_obtido.connect(ao_obter)
	itens.adicionar("chinelada", "comum") # a raridade pedida é ignorada: chinelada é lendária
	assert_eq(obtidos[0]["raridade"], "lendaria")
	assert_almost_eq(float(itens.stacks["chinelada"]["forca"]), 1.0, 0.0001, "cópia vale o bônus cheio, sem multiplicar")
	for i in 5:
		itens.adicionar("chinelada", "lendaria")
	Eventos.item_obtido.disconnect(ao_obter)
	assert_eq(int(itens.stacks["chinelada"]["qtd"]), CFG_ITENS.MAX_COPIAS["chinelada"], "para no teto")
	assert_almost_eq(float(Itens.bonus_dos_itens(itens.stacks)["chinelada"]), 0.02 * 3, 0.0001)
	assert_true(Itens.cheio("chinelada", itens.stacks))
	var rng := _rng(3)
	for i in 300:
		assert_ne(Itens.sortear_item(["chinelada", "relogio"], rng, itens.stacks), "chinelada", "item cheio sai do sorteio")
	assert_eq(Itens.sortear_item(["chinelada"], rng, itens.stacks), "", "só cheios: nada")


func test_raridade_base_pesa_no_sorteio_e_a_sorte_puxa_os_raros() -> void:
	var liberados: Array = ["relogio", "pimenta"]
	var contar := func(sorte: float) -> int:
		var rng := _rng(11)
		var n: int = 0
		for i in 6000:
			if Itens.sortear_item(liberados, rng, {}, sorte) == "pimenta":
				n += 1
		return n
	var sem: int = contar.call(0.0)
	var p_esperado: float = CFG_ITENS.PESO_ITEM_POR_RARIDADE["lendaria"] / (CFG_ITENS.PESO_ITEM_POR_RARIDADE["lendaria"] + CFG_ITENS.PESO_ITEM_POR_RARIDADE["comum"])
	assert_almost_eq(sem / 6000.0, p_esperado, 0.02, "lendário sai na proporção do peso")
	assert_gt(contar.call(1.0), sem, "a sorte aumenta a chance do lendário")
	assert_gt(Itens.peso_item("relogio"), Itens.peso_item("pimenta"))
	assert_almost_eq(Itens.peso_item("chinelo"), CFG_ITENS.PESO_ITEM_POR_RARIDADE["comum"], 0.0001, "antigos contam como comum")


# --- Efeitos ---

func test_figa_sorte_nas_cartas() -> void:
	var bonus: Dictionary = _bonus("figa", 2)
	assert_almost_eq(float(bonus["sorte"]), 0.4, 0.0001)
	var pesos: Array = Upgrades.pesos_com_sorte([50, 30, 20], 0.5)
	assert_almost_eq(float(pesos[0]), 50.0, 0.001, "comum não muda")
	assert_almost_eq(float(pesos[2]), 40.0, 0.001, "raridade 2: x(1 + 0,5 x 2)")
	var lendarias := func(sorte: float) -> int:
		var rng := _rng(5)
		var n: int = 0
		for i in 4000:
			if Upgrades.sortear_raridade("normal", rng, sorte) == "lendaria":
				n += 1
		return n
	assert_gt(lendarias.call(0.6), lendarias.call(0.0))


func test_relogio_xp_e_peneira_gema_extra() -> void:
	var prog := Progressao.new()
	add_child_autoqfree(prog)
	var base: float = prog.mult_xp
	Eventos.itens_mudaram.emit({}, _bonus("relogio"))
	assert_almost_eq(prog.mult_xp, base + 0.08, 0.0001, "+8% de XP")
	prog.chance_gema_extra = 1.0
	Eventos.residuo_destruido.emit({"id": "x"}, Vector2.ZERO, "jato", 3)
	assert_eq(_gemas.size(), 2, "peneira: 2ª gema igual")
	prog.chance_gema_extra = 0.0
	Eventos.residuo_destruido.emit({"id": "x"}, Vector2.ZERO, "jato", 3)
	assert_eq(_gemas.size(), 3)


func test_chave_de_grifo_carga_mais_rapida_e_carta_melhor() -> void:
	var tempo_total: float = CFG_MAPA.TEMPO_CARGA_BUEIRO_SEG / (1.0 + float(_bonus("chave_grifo")["bueiro"]))
	assert_gt(Bueiros.avancar_carga(0.0, true, 1.0, tempo_total), Bueiros.avancar_carga(0.0, true, 1.0))
	assert_eq(Bueiros.qualidade_bonus(0.0), "bueiro")
	assert_eq(Bueiros.qualidade_bonus(0.25), CFG_ITENS.QUALIDADE_BUEIRO_GRIFO)
	assert_gt(Upgrades.mult_esperado(CFG_ITENS.QUALIDADE_BUEIRO_GRIFO), Upgrades.mult_esperado("bueiro"))


func test_chave_do_ecoponto_abre_sem_cobrar() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var eco := Ecopontos.new()
	add_child_autoqfree(eco)
	eco.camada_mapa = camada
	var e: Ecoponto = eco.criar_ecoponto(Vector2(500, 500), false)
	eco.tampinhas = eco.preco_atual()
	eco.chance_gratis = 1.0
	assert_true(eco.tentar_abrir(e))
	assert_eq(eco.tampinhas, eco.preco_atual(), "não cobrou")
	assert_eq(eco.aberturas, 0, "o preço não sobe")
	assert_true(_ativou.has("chave_ecoponto"))
	var e2: Ecoponto = eco.criar_ecoponto(Vector2(900, 500), false)
	eco.tampinhas = 0
	assert_false(eco.tentar_abrir(e2), "sem tampinhas a chave não abre")


func test_cofrinho_megafone_e_chinelada_no_golpe() -> void:
	assert_almost_eq(float(_bonus("cofrinho")["tampinhas"]), 0.15, 0.0001)
	var rng := _rng(1)
	assert_almost_eq(float(Coleta.mult_itens(true, _bonus("megafone"), rng)["mult"]), 1.15, 0.0001, "megafone no chefe")
	assert_almost_eq(float(Coleta.mult_itens(false, _bonus("megafone"), rng)["mult"]), 1.0, 0.0001, "megafone não vale no monstrinho")
	var ch: Dictionary = Coleta.mult_itens(false, {"chinelada": 1.0}, rng)
	assert_true(ch["chinelada"])
	assert_almost_eq(float(ch["mult"]), CFG_ITENS.MULT_CHINELADA, 0.0001, "dano x20")
	assert_false(Coleta.rolar(0.0, rng), "chance zero nunca")
	var coleta: Coleta = add_child_autoqfree(Coleta.new())
	coleta.bonus_itens = {"chinelada": 1.0}
	var alvo := _item(Vector2.ZERO, 50)
	coleta.processar_impacto(alvo, "jato", 1)
	assert_eq(alvo.resistencia, 50 - int(CFG_ITENS.MULT_CHINELADA), "CHINELADA!")
	assert_true(_ativou.has("chinelada"))


func test_pimenta_explode_em_area() -> void:
	var coleta: Coleta = add_child_autoqfree(Coleta.new())
	coleta.bonus_itens = {"explosao": 1.0}
	var alvo := _item(Vector2(1000, 1000), 10)
	var vizinho := _item(Vector2(1000 + CFG_ITENS.PIMENTA_RAIO * 0.5, 1000), 10)
	var longe := _item(Vector2(1000 + CFG_ITENS.PIMENTA_RAIO * 3.0, 1000), 10)
	coleta.processar_impacto(alvo, "jato", 2)
	assert_eq(alvo.resistencia, 8, "o golpe normal")
	assert_eq(vizinho.resistencia, 8, "a explosão acerta quem está perto")
	assert_eq(longe.resistencia, 10, "e não quem está longe")
	assert_eq(_ativou.count("pimenta"), 1, "sem reação em cadeia")


func test_guarda_sol_so_limpa_parado() -> void:
	assert_almost_eq(float(_bonus("guarda_sol")["sombra"]), 0.3, 0.0001)
	assert_almost_eq(Partida.limpeza_atual(0.0, 0.3, 0.5), 0.0, 0.0001, "andando: nada")
	assert_almost_eq(Partida.limpeza_atual(0.0, 0.3, CFG_ITENS.GUARDA_SOL_PARADO_SEG), 0.3, 0.0001, "parado 1 s: limpa")
	assert_almost_eq(Partida.limpeza_atual(0.04, 0.3, 5.0), 0.34, 0.0001, "soma com a garrafinha")


func test_aspirador_puxa_todas_as_gemas() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var gemas := Gemas.new()
	gemas.camada_gemas = camada
	add_child_autoqfree(gemas)
	var g1: Gema = gemas.criar_gema(1, Vector2(2000, 0))
	var g2: Gema = gemas.criar_gema(1, Vector2(-2000, 0))
	assert_false(gemas._avancar_aspirador(CFG_ITENS.ASPIRADOR_INTERVALO_SEG), "sem aspirador: nada")
	Eventos.itens_mudaram.emit({}, _bonus("aspirador"))
	assert_eq(gemas.aspiradores, 1)
	assert_false(gemas._avancar_aspirador(CFG_ITENS.ASPIRADOR_INTERVALO_SEG * 0.5))
	assert_true(gemas._avancar_aspirador(CFG_ITENS.ASPIRADOR_INTERVALO_SEG * 0.6))
	assert_true(g1.atraida and g2.atraida, "todas voam para o jogador")
	Eventos.itens_mudaram.emit({}, _bonus("aspirador", 2))
	assert_almost_eq(gemas.tempo_aspirador, CFG_ITENS.ASPIRADOR_INTERVALO_SEG, 0.001)
	gemas._avancar_aspirador(gemas.tempo_aspirador)
	assert_almost_eq(gemas.tempo_aspirador, CFG_ITENS.ASPIRADOR_INTERVALO_SEG / 2.0, 0.001, "2 cópias = metade do intervalo")


func test_nenhum_item_novo_mexe_na_triagem() -> void:
	# Jogo sério: os efeitos dos itens novos são todos de combate/mapa. Nenhum vira bônus de
	# tempo da triagem, de acerto ou de redução da Poluição do ERRO da triagem.
	var proibidos: Array = ["tempo_triagem", "acerto", "erro_triagem", "pular_triagem"]
	for id in NOVOS:
		assert_false(proibidos.has(CFG_ITENS.ITENS[id]["efeito"]), id)
