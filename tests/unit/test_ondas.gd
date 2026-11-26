extends GutTest
## Liberação de materiais por minuto e curva de ondas (ESCOPO §4).


func test_minuto_0_so_papel_e_plastico() -> void:
	assert_eq(Ondas.cores_liberadas(0), ["azul", "vermelho"] as Array[String])


func test_cores_entram_uma_por_minuto_na_ordem_do_escopo() -> void:
	assert_true(Ondas.cores_liberadas(1).has("amarelo"), "minuto 1: + metal")
	assert_false(Ondas.cores_liberadas(1).has("verde"))
	assert_true(Ondas.cores_liberadas(2).has("verde"), "minuto 2: + vidro")
	assert_true(Ondas.cores_liberadas(3).has("marrom"), "minuto 3: + orgânico")
	assert_false(Ondas.cores_liberadas(3).has("cinza"))
	assert_eq(Ondas.cores_liberadas(4).size(), 6, "minuto 4: todas as 6 cores")


func test_etapa_fora_do_intervalo_nao_quebra() -> void:
	assert_eq(Ondas.cores_liberadas(99).size(), 6)
	assert_eq(Ondas.cores_liberadas(-1), ["azul", "vermelho"] as Array[String])


func test_campo_minuto_segura_item_ambiguo() -> void:
	# Isopor é vermelho (cor liberada no minuto 0), mas é ambíguo e só entra no minuto 4.
	var isopor := {"id": "isopor", "cor": "vermelho", "minuto": 4}
	assert_false(Ondas.item_liberado(isopor, 0))
	assert_false(Ondas.item_liberado(isopor, 3))
	assert_true(Ondas.item_liberado(isopor, 4))


func test_cor_bloqueada_segura_item_mesmo_com_minuto_baixo() -> void:
	var item := {"id": "x", "cor": "cinza", "minuto": 0}
	assert_false(Ondas.item_liberado(item, 3), "cinza só entra no minuto 4")
	assert_true(Ondas.item_liberado(item, 4))


func test_itens_liberados_filtra_lista() -> void:
	var lista: Array[Dictionary] = [
		{"id": "jornal", "cor": "azul", "minuto": 0},
		{"id": "lata", "cor": "amarelo", "minuto": 1},
		{"id": "vidro", "cor": "verde", "minuto": 2},
	]
	assert_eq(Ondas.itens_liberados(lista, 0).size(), 1)
	assert_eq(Ondas.itens_liberados(lista, 1).size(), 2)
	assert_eq(Ondas.itens_liberados(lista, 2).size(), 3)


func test_curva_fica_mais_densa_e_rapida() -> void:
	var cfg = preload("res://scripts/config/ondas.gd")
	for etapa in range(1, cfg.INTERVALO_SPAWN_SEG.size()):
		assert_true(cfg.INTERVALO_SPAWN_SEG[etapa] <= cfg.INTERVALO_SPAWN_SEG[etapa - 1], "spawn não fica mais lento")
		assert_true(Ondas.velocidade_residuo(etapa) >= Ondas.velocidade_residuo(etapa - 1), "itens não ficam mais lentos")


func test_etapa_por_tempo_um_minuto_cada_em_300s() -> void:
	assert_eq(Partida.etapa_por_tempo(0.0, 300.0), 0)
	assert_eq(Partida.etapa_por_tempo(59.9, 300.0), 0)
	assert_eq(Partida.etapa_por_tempo(60.0, 300.0), 1)
	assert_eq(Partida.etapa_por_tempo(299.0, 300.0), 4)
	assert_eq(Partida.etapa_por_tempo(300.0, 300.0), 4, "o último instante continua na etapa 4")
