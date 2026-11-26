extends GutTest
## Intruso dourado e chuva de gemas (ESCOPO §3 itens 4 e 7). O pagamento do dourado na
## triagem está em test_triagem.gd.

const CFG = preload("res://scripts/config/recompensas.gd")


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func test_dourado_so_em_intruso_e_nunca_na_mare_misturada() -> void:
	var rng := _rng(1)
	for i in 2000:
		assert_false(Ondas.deve_nascer_dourado("vermelho", "vermelho", 0, rng), "item do material da maré nunca é dourado")
		assert_false(Ondas.deve_nascer_dourado("azul", "", 0, rng), "maré misturada não tem dourado")


func test_dourado_nunca_dois_ao_mesmo_tempo() -> void:
	var rng := _rng(2)
	for i in 2000:
		assert_false(Ondas.deve_nascer_dourado("azul", "vermelho", CFG.MAX_DOURADOS_VIVOS, rng))


func test_chance_do_dourado_bate_com_a_constante() -> void:
	var rng := _rng(3)
	var n: int = 20000
	var qtd: int = 0
	for i in n:
		if Ondas.deve_nascer_dourado("azul", "vermelho", 0, rng):
			qtd += 1
	assert_almost_eq(float(qtd) / n, CFG.CHANCE_INTRUSO_DOURADO, 0.01)


func test_chuva_de_gemas_soma_o_valor_total() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var gemas := Gemas.new()
	gemas.camada_gemas = camada
	add_child_autoqfree(gemas)
	var criadas: Array[Gema] = gemas.criar_chuva(103, Vector2.ZERO, preload("res://scripts/config/triagem.gd").GEMAS_CHUVA_TRIAGEM)
	var soma: int = 0
	for g in criadas:
		soma += g.valor
	assert_eq(criadas.size(), preload("res://scripts/config/triagem.gd").GEMAS_CHUVA_TRIAGEM)
	assert_eq(soma, 103, "nenhum XP se perde na explosão")


func test_telemetria_exporta_json_com_os_campos_novos() -> void:
	Telemetria.resetar()
	Eventos.dourado_apareceu.emit({"id": "lata"})
	Eventos.dourado_acertado.emit({"id": "lata"}, 100)
	Eventos.triagem_terminou.emit({"acertos": 3, "total": 3, "perfeita": true})
	Eventos.triagem_resposta.emit({"id": "lata", "cor_certa": "amarelo", "cor_respondida": "azul", "acerto": false, "tempo_resposta": 1.2, "decorrido_seg": 5.0})
	var pasta := "user://gut_partidas/"
	var caminho: String = Telemetria.exportar_json(pasta)
	assert_ne(caminho, "")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	assert_eq(typeof(d), TYPE_DICTIONARY)
	assert_eq(int(d["dourados_vistos"]), 1)
	assert_eq(int(d["dourados_acertados"]), 1)
	assert_eq(int(d["triagens_perfeitas"]), 1)
	assert_eq(d["registros_triagem"].size(), 1)
	for campo in ["moedas_ganhas", "figurinhas_novas", "matriz_confusao", "taxa_acerto_por_minuto", "tempo_medio_resposta_por_minuto", "itens_mais_errados"]:
		assert_true(d.has(campo), campo)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pasta))
	Telemetria.resetar()
