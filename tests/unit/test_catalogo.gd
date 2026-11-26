extends GutTest
## Catálogo de resíduos válido (dados/residuos.json) e validação de itens ruins.

const CORES = preload("res://scripts/config/cores.gd")
const CAMINHO := "res://dados/residuos.json"


func _item_valido() -> Dictionary:
	return {
		"id": "jornal", "nome": "Jornal", "material": "papel", "cor": "azul",
		"ambiguidade": 1, "minuto": 0, "texto_erro": "Jornal é papel → azul", "fonte": "teste",
	}


func test_arquivo_do_catalogo_existe_e_e_lista() -> void:
	assert_true(FileAccess.file_exists(CAMINHO))
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	assert_eq(typeof(dados), TYPE_ARRAY, "o JSON precisa ser uma lista")


func test_todos_os_itens_do_catalogo_sao_validos() -> void:
	var dados: Array = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	for item in dados:
		var problemas := Catalogo.validar_item(item)
		assert_eq(problemas.size(), 0, "item %s: %s" % [item.get("id", "?"), problemas])


func test_ids_unicos() -> void:
	var dados: Array = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
	var vistos := {}
	for item in dados:
		assert_false(vistos.has(item["id"]), "id repetido: %s" % item["id"])
		vistos[item["id"]] = true


func test_cada_cor_tem_pelo_menos_um_item() -> void:
	var itens := Catalogo.carregar(CAMINHO)
	for cor in CORES.ORDEM:
		var achou := false
		for item in itens:
			if item["cor"] == cor:
				achou = true
		assert_true(achou, "nenhum item para a cor %s" % cor)


func test_item_bom_passa() -> void:
	assert_eq(Catalogo.validar_item(_item_valido()).size(), 0)


func test_cor_invalida_reprovada() -> void:
	var item := _item_valido()
	item["cor"] = "roxo"
	assert_gt(Catalogo.validar_item(item).size(), 0)


func test_campo_faltando_reprovado() -> void:
	var item := _item_valido()
	item.erase("texto_erro")
	assert_gt(Catalogo.validar_item(item).size(), 0)


func test_texto_erro_acima_de_70_reprovado() -> void:
	var item := _item_valido()
	item["texto_erro"] = "x".repeat(71)
	assert_gt(Catalogo.validar_item(item).size(), 0)
	item["texto_erro"] = "x".repeat(70)
	assert_eq(Catalogo.validar_item(item).size(), 0, "70 caracteres ainda vale")


func test_json_quebrado_nao_trava() -> void:
	assert_eq(Catalogo.ler_texto("isto não é json").size(), 0)
	assert_eq(Catalogo.ler_texto("[{\"id\": \"so_id\"}]").size(), 0, "item incompleto é ignorado")
