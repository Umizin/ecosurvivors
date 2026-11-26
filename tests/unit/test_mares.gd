extends GutTest
## Marés por material (ESCOPO §3 item 1): composição da maré, escolha do dominante,
## maré misturada no fim, aviso sem nome de cor e pausa.

const CFG = preload("res://scripts/config/ondas.gd")
const CORES = preload("res://scripts/config/cores.gd")
const CFG_PARTIDA = preload("res://scripts/config/partida.gd")
const CENA_PAUSA = preload("res://cenas/pausa.tscn")
const AMOSTRAS: int = 4000
const TOLERANCIA_FRACAO: float = 0.03

var _catalogo: Array[Dictionary] = []


func before_all() -> void:
	_catalogo = Catalogo.carregar("res://dados/residuos.json")


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


# --- Composição ---

func test_fracao_de_intrusos_cresce_por_etapa() -> void:
	for etapa in range(1, CFG.ETAPA_MARE_MISTURADA):
		assert_true(Ondas.fracao_intrusos(etapa) > Ondas.fracao_intrusos(etapa - 1), "intrusos aumentam")


func test_composicao_da_mare_respeita_fracao_de_intrusos() -> void:
	for etapa in CFG.ETAPA_MARE_MISTURADA:
		var disponiveis := Ondas.itens_liberados(_catalogo, etapa)
		var dominante: String = Ondas.cores_com_itens(disponiveis)[0]
		var rng := _rng(etapa + 1)
		var intrusos: int = 0
		for i in AMOSTRAS:
			var item: Dictionary = Ondas.sortear_item(disponiveis, dominante, Ondas.fracao_intrusos(etapa), rng)
			assert_true(Ondas.item_liberado(item, etapa), "só nasce item liberado")
			if item["cor"] != dominante:
				intrusos += 1
		var fracao: float = float(intrusos) / AMOSTRAS
		assert_almost_eq(fracao, Ondas.fracao_intrusos(etapa), TOLERANCIA_FRACAO, "etapa %d" % etapa)


func test_dominante_sempre_entre_os_liberados_e_sem_repetir() -> void:
	var rng := _rng(42)
	for etapa in CFG.ETAPA_MARE_MISTURADA:
		var disponiveis := Ondas.itens_liberados(_catalogo, etapa)
		var liberadas := Ondas.cores_liberadas(etapa)
		var ja: Array[String] = []
		var anterior: String = ""
		for i in 20:
			var dom: String = Ondas.escolher_dominante(disponiveis, anterior, ja, rng)
			assert_true(liberadas.has(dom), "dominante %s liberado na etapa %d" % [dom, etapa])
			assert_ne(dom, anterior, "não repete a maré anterior")
			if not ja.has(dom):
				ja.append(dom)
			anterior = dom


func test_material_novo_ganha_a_proxima_mare() -> void:
	# Metal entra na etapa 1: a 1ª maré da etapa 1 tem que ser de metal.
	var disponiveis := Ondas.itens_liberados(_catalogo, 1)
	var ja: Array[String] = ["azul", "vermelho"]
	assert_eq(Ondas.escolher_dominante(disponiveis, "vermelho", ja, _rng(1)), "amarelo")


func test_todo_material_liberado_aparece_como_dominante() -> void:
	var rng := _rng(3)
	var ja: Array[String] = []
	var anterior: String = ""
	var mares_por_etapa: int = int(CFG_PARTIDA.DURACAO_PARTIDA_SEG / CFG.DURACAO_MARE_SEG / CFG_PARTIDA.NUM_ETAPAS)
	for etapa in CFG.ETAPA_MARE_MISTURADA:
		var disponiveis := Ondas.itens_liberados(_catalogo, etapa)
		for i in mares_por_etapa:
			anterior = Ondas.escolher_dominante(disponiveis, anterior, ja, rng)
			if not ja.has(anterior):
				ja.append(anterior)
		for cor in Ondas.cores_com_itens(disponiveis):
			assert_true(ja.has(cor), "%s teve maré até a etapa %d" % [cor, etapa])


func test_ultima_etapa_e_mare_misturada_com_ambiguos() -> void:
	assert_true(Ondas.e_etapa_misturada(4))
	assert_false(Ondas.e_etapa_misturada(3))
	var disponiveis := Ondas.itens_liberados(_catalogo, 4)
	var rng := _rng(9)
	var cores_vistas: Dictionary = {}
	var ambiguos: int = 0
	for i in AMOSTRAS:
		var item: Dictionary = Ondas.sortear_item(disponiveis, "", 0.0, rng)
		cores_vistas[item["cor"]] = true
		if int(item["minuto"]) >= CFG.ETAPA_MARE_MISTURADA:
			ambiguos += 1
	assert_eq(cores_vistas.size(), CORES.ORDEM.size(), "maré misturada tem todas as cores")
	assert_true(float(ambiguos) / AMOSTRAS >= CFG.FRACAO_AMBIGUOS_MARE_MISTURADA, "ambíguos/rejeito têm peso extra")


func test_relogio_das_mares() -> void:
	assert_eq(Ondas.indice_mare(0.0, 15.0), 0)
	assert_eq(Ondas.indice_mare(14.9, 15.0), 0)
	assert_eq(Ondas.indice_mare(15.0, 15.0), 1)
	assert_true(Ondas.em_pausa_de_mare(15.5, 15.0), "começo da maré = respiro sem spawn")
	assert_false(Ondas.em_pausa_de_mare(20.0, 15.0))
	assert_eq(Ondas.duracao_mare(300.0), CFG.DURACAO_MARE_SEG)
	# Cada etapa (60 s) começa exatamente no começo de uma maré
	assert_eq(fmod(60.0, CFG.DURACAO_MARE_SEG), 0.0)


# --- Aviso ---

func test_aviso_nunca_contem_nome_de_cor() -> void:
	var dominantes: Array = CORES.ORDEM.duplicate()
	dominantes.append("") # maré misturada
	for dom in dominantes:
		var texto: String = (Ondas.texto_aviso(dom) + " " + Ondas.subtitulo_aviso(dom) + " " + Ondas.nome_curto_mare(dom)).to_upper()
		for cor in CORES.ORDEM:
			assert_false(texto.contains(str(CORES.NOME[cor]).to_upper()), "aviso '%s' não pode citar %s" % [texto, CORES.NOME[cor]])
		assert_false(texto.contains("LIXEIRA "), "o aviso não diz qual lixeira")


func test_aviso_diz_o_material() -> void:
	assert_eq(Ondas.texto_aviso("vermelho"), "MARÉ DE PLÁSTICO!")
	assert_eq(Ondas.texto_aviso(""), "MARÉ MISTURADA!")


# --- Pausa ---

func test_esc_abre_fecha_e_respeita_as_cartas() -> void:
	assert_eq(Pausa.acao_do_esc(false, false), "abrir")
	assert_eq(Pausa.acao_do_esc(true, false), "fechar")
	assert_eq(Pausa.acao_do_esc(false, true), "ignorar", "não abre por cima da triagem nem das cartas")


func test_painel_de_pausa_alterna() -> void:
	var pausa: Pausa = CENA_PAUSA.instantiate()
	pausa.pausar_arvore = false # não pausar a árvore do próprio GUT
	add_child_autoqfree(pausa)
	assert_false(pausa.visible)
	pausa.alternar()
	assert_true(pausa.aberta)
	assert_true(pausa.visible)
	pausa.alternar()
	assert_false(pausa.aberta)
	assert_false(pausa.visible)
