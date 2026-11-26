extends GutTest
## TRIAGEM RELÂMPAGO (ESCOPO §3 itens 2, 3, 4, 6, 7 e 8): sorteio (quantidade, peso dos
## errados, sem repetição), resultado -> cartas, Poluição no erro, tempo esgotado = erro,
## combo, dourado e figurinha no acerto.

const CFG = preload("res://scripts/config/triagem.gd")
const CFG_REC = preload("res://scripts/config/recompensas.gd")
const SCRIPT_PERFIL = preload("res://scripts/autoload/perfil.gd")
const CAMINHO_PERFIL_TESTE := "user://perfil_gut_triagem.json"
const AMOSTRAS: int = 3000

var _catalogo: Array[Dictionary] = []
var _respostas: Array[Dictionary] = []
var _pedidos: Array = []


func before_all() -> void:
	_catalogo = Catalogo.carregar("res://dados/residuos.json")


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CAMINHO_PERFIL_TESTE))


func before_each() -> void:
	_respostas = []
	_pedidos = []
	Eventos.triagem_resposta.connect(_on_resposta)
	Eventos.cartas_pedidas.connect(_on_pedidas)


func after_each() -> void:
	Eventos.triagem_resposta.disconnect(_on_resposta)
	Eventos.cartas_pedidas.disconnect(_on_pedidas)


func _on_resposta(r: Dictionary) -> void:
	_respostas.append(r)


func _on_pedidas(qtd: int, escolhas: int) -> void:
	_pedidos.append([qtd, escolhas])


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func _item(id: String, cor: String, ambiguidade: int = 1, dourado: bool = false) -> Dictionary:
	return {"id": id, "nome": id, "cor": cor, "material": "x", "texto_erro": "x", "ambiguidade": ambiguidade, "dourado": dourado}


## Triagem sem pausar a árvore do GUT, com a sacola dada.
func _triagem(sacola: Array[Dictionary]) -> Triagem:
	var t := Triagem.new()
	t.pausar_jogo = false
	add_child_autoqfree(t)
	t.definir_semente(1)
	t.sacola = sacola
	return t


# --- Curva ---

func test_itens_crescem_e_tempo_diminui_ao_longo_da_partida() -> void:
	for etapa in range(1, CFG.ITENS_POR_TRIAGEM.size()):
		assert_true(Triagem.quantidade_itens(etapa) >= Triagem.quantidade_itens(etapa - 1))
		assert_true(Triagem.tempo_por_item(etapa) < Triagem.tempo_por_item(etapa - 1))
	assert_eq(Triagem.quantidade_itens(0), 3)
	assert_eq(Triagem.quantidade_itens(4), 5)
	assert_almost_eq(Triagem.tempo_por_item(0), 3.0, 0.001)
	assert_almost_eq(Triagem.tempo_por_item(4), 1.8, 0.001)


# --- Sorteio ---

func test_sorteio_tem_a_quantidade_certa_e_nao_repete() -> void:
	var rng := _rng(5)
	var liberados := Ondas.itens_liberados(_catalogo, 4)
	for i in 300:
		var sacola: Array[Dictionary] = []
		for j in rng.randi_range(0, 12):
			sacola.append(liberados[rng.randi_range(0, 3)]) # muitos repetidos de propósito
		var qtd: int = rng.randi_range(3, 5)
		var itens := Triagem.sortear_itens(sacola, liberados, qtd, {}, {}, 0.5, rng)
		assert_eq(itens.size(), qtd)
		var ids := {}
		for it in itens:
			assert_false(ids.has(it["id"]), "mesmo item 2x na mesma triagem")
			ids[it["id"]] = true


func test_sorteio_usa_a_sacola_primeiro_e_completa_com_liberados() -> void:
	var liberados := Ondas.itens_liberados(_catalogo, 0)
	var sacola: Array[Dictionary] = [liberados[0], liberados[0], liberados[1]]
	var itens := Triagem.sortear_itens(sacola, liberados, 4, {}, {}, 0.0, _rng(2))
	var ids: Array = itens.map(func(i: Dictionary) -> String: return i["id"])
	assert_true(ids.has(liberados[0]["id"]) and ids.has(liberados[1]["id"]), "os 2 materiais da sacola entram")
	assert_eq(itens.size(), 4, "faltou na sacola: completa com itens liberados")
	for it in itens:
		assert_true(Ondas.item_liberado(it, 0), "só completa com item já liberado")


func test_item_errado_volta_mais_vezes() -> void:
	var sacola: Array[Dictionary] = [_item("a", "azul"), _item("b", "azul"), _item("c", "azul"), _item("d", "azul")]
	var rng := _rng(7)
	var vezes_errado: int = 0
	var vezes_outro: int = 0
	for i in AMOSTRAS:
		var ids: Array = Triagem.sortear_itens(sacola, [] as Array[Dictionary], 1, {"a": 2}, {}, 0.0, rng).map(func(x: Dictionary) -> String: return x["id"])
		vezes_errado += 1 if ids.has("a") else 0
		vezes_outro += 1 if ids.has("b") else 0
	assert_gt(vezes_errado, vezes_outro * 3, "errou 2x nesta partida: peso 1 + 2×%.0f" % CFG.PESO_ERRO_PARTIDA)


func test_erros_do_perfil_e_ambiguos_no_fim_pesam() -> void:
	var simples := _item("a", "azul", 1)
	var ambiguo := _item("b", "cinza", 3)
	assert_gt(Triagem.peso_item(simples, {}, {"a": 3}, 0.0), Triagem.peso_item(simples, {}, {}, 0.0), "erro em partida anterior")
	assert_eq(Triagem.peso_item(simples, {}, {"a": 999}, 0.0), Triagem.peso_item(simples, {}, {"a": CFG.MAX_ERROS_PERFIL_CONTADOS}, 0.0), "teto do perfil")
	assert_eq(Triagem.peso_item(ambiguo, {}, {}, 0.0), CFG.PESO_BASE, "no começo o ambíguo não tem peso extra")
	assert_gt(Triagem.peso_item(ambiguo, {}, {}, 1.0), Triagem.peso_item(simples, {}, {}, 1.0), "no fim o ambíguo pesa mais")


func test_dourado_da_sacola_sempre_entra() -> void:
	var sacola: Array[Dictionary] = []
	for i in 20:
		sacola.append(_item("comum_%d" % i, "azul"))
	sacola.append(_item("lata", "amarelo", 1, true))
	for semente in 50:
		var itens := Triagem.sortear_itens(sacola, [] as Array[Dictionary], 3, {}, {}, 0.0, _rng(semente))
		assert_true(itens.any(func(i: Dictionary) -> bool: return i.get("dourado", false)), "jackpot garantido para quem destruiu o dourado")


# --- Resultado -> cartas ---

func test_resultado_decide_as_cartas() -> void:
	assert_eq(Triagem.cartas_do_resultado(4, 4), {"cartas": CFG.CARTAS_NORMAL, "escolhas": CFG.ESCOLHAS_PERFEITA}, "perfeita: 2 cartas")
	assert_eq(Triagem.cartas_do_resultado(2, 4), {"cartas": CFG.CARTAS_NORMAL, "escolhas": 1}, "metade: 1 de 3")
	assert_eq(Triagem.cartas_do_resultado(3, 5), {"cartas": CFG.CARTAS_NORMAL, "escolhas": 1})
	assert_eq(Triagem.cartas_do_resultado(1, 4), {"cartas": CFG.CARTAS_RUIM, "escolhas": 1}, "menos da metade: 1 de 2")
	assert_eq(Triagem.cartas_do_resultado(0, 3), {"cartas": CFG.CARTAS_RUIM, "escolhas": 1})


# --- Fluxo com o nó ---

func test_fluxo_perfeito_pede_duas_rodadas_e_conclui() -> void:
	var t := _triagem([_item("a", "azul"), _item("b", "vermelho"), _item("c", "verde")] as Array[Dictionary])
	var concluido: Array = []
	var ao_concluir := func() -> void: concluido.append(true)
	Eventos.levelup_concluido.connect(ao_concluir)
	t.iniciar()
	assert_eq(t.itens.size(), Triagem.quantidade_itens(0))
	assert_true(t.sacola.is_empty(), "a sacola esvazia na triagem")
	for i in t.itens.size():
		Eventos.triagem_responder.emit(t.itens[t.indice]["cor"])
		t.avancar(CFG.PAUSA_APOS_ACERTO_SEG + 0.01)
	assert_true(t.ultimo_resultado["perfeita"])
	t.avancar(CFG.DURACAO_RESUMO_PERFEITA_SEG + 0.01)
	assert_eq(_pedidos, [[CFG.CARTAS_NORMAL, CFG.ESCOLHAS_PERFEITA]])
	Eventos.cartas_fechadas.emit()
	Eventos.levelup_concluido.disconnect(ao_concluir)
	assert_eq(concluido.size(), 1)
	assert_eq(t.fase, Triagem.Fase.INATIVA)


func test_tempo_esgotado_conta_como_erro() -> void:
	var t := _triagem([_item("a", "azul")] as Array[Dictionary])
	t.iniciar()
	t.avancar(t.tempo_limite + 0.01)
	assert_eq(_respostas.size(), 1)
	assert_false(_respostas[0]["acerto"])
	assert_true(_respostas[0]["tempo_esgotado"])
	assert_eq(_respostas[0]["cor_respondida"], CFG.RESPOSTA_TEMPO_ESGOTADO)
	assert_eq(int(t.erros_partida["a"]), 1, "o item errado ganha peso nesta partida")


func test_resposta_fora_da_hora_e_ignorada() -> void:
	var t := _triagem([_item("a", "azul")] as Array[Dictionary])
	t.iniciar()
	Eventos.triagem_responder.emit("vermelho")
	Eventos.triagem_responder.emit("azul") # já está no balão do erro
	assert_eq(_respostas.size(), 1, "uma resposta por item")


func test_combo_soma_entre_triagens_e_erro_zera() -> void:
	var t := _triagem([_item("a", "azul"), _item("b", "vermelho"), _item("c", "verde")] as Array[Dictionary])
	t.iniciar()
	Eventos.triagem_responder.emit(t.itens[0]["cor"])
	t.avancar(1.0)
	Eventos.triagem_responder.emit(t.itens[1]["cor"])
	assert_eq(t.combo, 2)
	t.avancar(1.0)
	Eventos.triagem_responder.emit("marrom" if t.itens[2]["cor"] != "marrom" else "azul")
	assert_eq(t.combo, 0, "erro zera o combo")
	t.avancar(5.0) # fim do balão -> resumo
	t.avancar(5.0) # fim do resumo -> cartas
	Eventos.cartas_fechadas.emit()
	t.sacola = [_item("d", "azul")] as Array[Dictionary]
	t.iniciar()
	Eventos.triagem_responder.emit(t.itens[0]["cor"])
	assert_eq(t.combo, 1)


func test_poluicao_sobe_no_erro_da_triagem() -> void:
	var partida := Partida.new()
	add_child_autoqfree(partida)
	Eventos.triagem_resposta.emit({"id": "a", "acerto": true})
	assert_eq(partida.poluicao, 0.0, "acerto não polui")
	Eventos.triagem_resposta.emit({"id": "a", "acerto": false})
	Eventos.triagem_resposta.emit({"id": "a", "acerto": false, "tempo_esgotado": true})
	assert_almost_eq(partida.poluicao, CFG.POLUICAO_POR_ERRO_TRIAGEM * 2, 0.001)
	partida.em_andamento = false


func test_dourado_acertado_paga_o_jackpot() -> void:
	var t := _triagem([_item("lata", "amarelo", 1, true)] as Array[Dictionary])
	var pagos: Array = []
	var ao_pagar := func(_d: Dictionary, xp: int) -> void: pagos.append(xp)
	Eventos.dourado_acertado.connect(ao_pagar)
	t.iniciar()
	assert_true(t.itens[0]["dourado"])
	Eventos.triagem_responder.emit("amarelo")
	Eventos.dourado_acertado.disconnect(ao_pagar)
	assert_eq(pagos, [CFG.XP_ACERTO_TRIAGEM * CFG_REC.MULT_XP_DOURADO])
	assert_eq(Triagem.xp_do_acerto(false), CFG.XP_ACERTO_TRIAGEM)


func test_dourado_errado_nao_paga() -> void:
	var t := _triagem([_item("lata", "amarelo", 1, true)] as Array[Dictionary])
	var pagos: Array = []
	var ao_pagar := func(_d: Dictionary, xp: int) -> void: pagos.append(xp)
	Eventos.dourado_acertado.connect(ao_pagar)
	t.iniciar()
	Eventos.triagem_responder.emit("azul")
	Eventos.dourado_acertado.disconnect(ao_pagar)
	assert_eq(pagos, [])
	assert_eq(int(_respostas[0]["xp"]), 0)


func test_varios_niveis_uma_triagem_por_nivel() -> void:
	var t := _triagem([_item("a", "azul")] as Array[Dictionary])
	var iniciadas: Array = []
	var ao_iniciar := func(_i: Array, _t: float, primeira: bool) -> void: iniciadas.append(primeira)
	Eventos.triagem_iniciada.connect(ao_iniciar)
	Eventos.nivel_subiu.emit(2)
	Eventos.nivel_subiu.emit(3)
	assert_eq(iniciadas.size(), 1, "a 2ª espera a 1ª acabar")
	t.avancar(t.tempo_limite + 0.01) # deixa o tempo estourar em todos
	# Cada item: estoura o tempo e depois termina o balão; no fim, o resumo
	for i in t.itens.size() * 2 + 2:
		t.avancar(CFG.PAUSA_APOS_ERRO_SEG + CFG.DURACAO_RESUMO_SEG + t.tempo_limite)
	Eventos.cartas_fechadas.emit()
	Eventos.triagem_iniciada.disconnect(ao_iniciar)
	assert_eq(iniciadas, [true, false], "2ª triagem em sequência; só a 1ª da partida mostra a dica")


func test_figurinha_so_no_acerto_da_triagem() -> void:
	var perfil: Node = autofree(SCRIPT_PERFIL.new())
	perfil.usar_caminho(CAMINHO_PERFIL_TESTE)
	perfil.dados = Loja.perfil_vazio()
	var novas: Array = []
	var ao_ganhar := func(d: Dictionary) -> void: novas.append(d["id"])
	Eventos.figurinha_desbloqueada.connect(ao_ganhar)
	var item := _item("lata_refri", "amarelo")
	perfil._on_triagem_resposta({"id": "lata_refri", "acerto": false, "item": item})
	perfil._on_triagem_resposta({"id": "lata_refri", "acerto": true, "item": item})
	perfil._on_triagem_resposta({"id": "lata_refri", "acerto": true, "item": item})
	Eventos.figurinha_desbloqueada.disconnect(ao_ganhar)
	assert_eq(novas, ["lata_refri"], "1º acerto na triagem: figurinha; erro antes não conta")
	assert_false(perfil.erros_itens().has("lata_refri"), "o erro foi descontado pelos acertos")
