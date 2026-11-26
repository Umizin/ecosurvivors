extends GutTest
## Métricas da triagem (ESCOPO §2 e §3 "Telemetria"): acerto e tempo de resposta por
## minuto, matriz de confusão, itens mais errados.

const TELEMETRIA = preload("res://scripts/autoload/telemetria.gd")


func test_indice_do_minuto() -> void:
	assert_eq(TELEMETRIA.indice_minuto(0.0), 0)
	assert_eq(TELEMETRIA.indice_minuto(59.9), 0)
	assert_eq(TELEMETRIA.indice_minuto(60.0), 1)
	assert_eq(TELEMETRIA.indice_minuto(299.0), 4)


func test_contar_no_minuto_cresce_lista() -> void:
	var lista: Array[int] = []
	TELEMETRIA.contar_no_minuto(lista, 2)
	TELEMETRIA.contar_no_minuto(lista, 2)
	assert_eq(lista, [0, 0, 2] as Array[int])


func test_taxa_por_minuto() -> void:
	assert_almost_eq(TELEMETRIA.calcular_taxa_por_minuto(10, 300.0), 2.0, 0.001)
	assert_almost_eq(TELEMETRIA.calcular_taxa_por_minuto(3, 30.0), 6.0, 0.001)


func test_taxa_com_tempo_zero_nao_divide_por_zero() -> void:
	assert_eq(TELEMETRIA.calcular_taxa_por_minuto(5, 0.0), 0.0)


func _registro(id: String, certa: String, resposta: String, segundo: float, tempo: float) -> Dictionary:
	return {"id": id, "cor_certa": certa, "cor_respondida": resposta, "acerto": certa == resposta,
		"tempo_esgotado": resposta == "tempo", "tempo_resposta": tempo, "decorrido_seg": segundo,
		"dourado": false, "ambiguidade": 3, "item": {"id": id, "cor": certa, "nome": id}}


func test_triagem_grava_acerto_e_tempo_por_minuto() -> void:
	Telemetria.resetar()
	Eventos.triagem_resposta.emit(_registro("copo_isopor", "vermelho", "azul", 10.0, 2.0))
	Eventos.triagem_resposta.emit(_registro("jornal", "azul", "azul", 20.0, 1.0))
	Eventos.triagem_resposta.emit(_registro("lata_refri", "amarelo", "amarelo", 70.0, 0.5))
	Eventos.triagem_resposta.emit(_registro("copo_isopor", "vermelho", "tempo", 80.0, 3.0))
	assert_eq(Telemetria.total_respostas(), 4)
	assert_eq(Telemetria.total_acertos(), 2)
	assert_eq(Telemetria.taxa_acerto_por_minuto(), [0.5, 0.5] as Array[float])
	assert_eq(Telemetria.tempo_medio_resposta_por_minuto(), [1.5, 1.75] as Array[float])
	assert_eq(Telemetria.matriz_confusao.get("copo_isopor>azul", 0), 1)
	assert_eq(Telemetria.matriz_confusao.get("copo_isopor>tempo", 0), 1, "tempo esgotado entra na matriz")
	assert_eq(Telemetria.tempos_esgotados, 1)
	assert_eq(Telemetria.itens_mais_errados(1)[0]["dados"]["id"], "copo_isopor")
	assert_eq(Telemetria.minutos_extremos(), Vector2i(0, 1))
	assert_eq(Telemetria.registros_triagem.size(), 4)
	assert_eq(int(Telemetria.registros_triagem[2]["minuto"]), 1)
	Telemetria.resetar()


func test_minuto_sem_triagem_nao_vira_zero_por_cento() -> void:
	Telemetria.resetar()
	Eventos.triagem_resposta.emit(_registro("jornal", "azul", "azul", 130.0, 1.0))
	assert_eq(Telemetria.taxa_acerto_por_minuto(), [-1.0, -1.0, 1.0] as Array[float])
	Telemetria.resetar()
