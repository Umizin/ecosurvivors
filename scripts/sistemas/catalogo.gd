class_name Catalogo
extends RefCounted
## Lê e valida o catálogo de resíduos (dados/residuos.json).
## Por que validar: o JSON é escrito à mão pelo especialista-residuos; um campo faltando
## não pode travar o jogo no laboratório. Item inválido é ignorado e avisado no console.

const CORES = preload("res://scripts/config/cores.gd")

const CAMPOS_OBRIGATORIOS: Array[String] = [
	"id", "nome", "material", "cor", "ambiguidade", "minuto", "texto_erro", "fonte",
]
# ESCOPO §3 item 3: o motivo do erro é "curto" (cabe num balão lido em poucos segundos)
const MAX_CHARS_TEXTO_ERRO: int = 70
const AMBIGUIDADE_MIN: int = 1
const AMBIGUIDADE_MAX: int = 3
# ESCOPO §4: minutos 0 a 4 (5 etapas)
const MINUTO_MIN: int = 0
const MINUTO_MAX: int = 4


## Devolve a lista de problemas do item. Lista vazia = item válido.
static func validar_item(item: Variant) -> Array[String]:
	var problemas: Array[String] = []
	if typeof(item) != TYPE_DICTIONARY:
		problemas.append("item não é um objeto JSON")
		return problemas
	for campo in CAMPOS_OBRIGATORIOS:
		if not item.has(campo):
			problemas.append("falta o campo '%s'" % campo)
	if not problemas.is_empty():
		return problemas
	if not CORES.ORDEM.has(str(item["cor"])):
		problemas.append("cor inválida '%s'" % item["cor"])
	var amb: int = int(item["ambiguidade"])
	if amb < AMBIGUIDADE_MIN or amb > AMBIGUIDADE_MAX:
		problemas.append("ambiguidade fora de 1-3")
	var minuto: int = int(item["minuto"])
	if minuto < MINUTO_MIN or minuto > MINUTO_MAX:
		problemas.append("minuto fora de 0-4")
	var texto: String = str(item["texto_erro"])
	if texto.is_empty() or texto.length() > MAX_CHARS_TEXTO_ERRO:
		problemas.append("texto_erro vazio ou com mais de %d caracteres" % MAX_CHARS_TEXTO_ERRO)
	return problemas


## Converte o texto JSON em lista de itens válidos. Avisa (push_warning) cada item ruim.
static func ler_texto(texto_json: String) -> Array[Dictionary]:
	var itens: Array[Dictionary] = []
	var dados: Variant = JSON.parse_string(texto_json)
	if typeof(dados) != TYPE_ARRAY:
		push_error("Catálogo: o JSON precisa ser uma lista de itens.")
		return itens
	for item in dados:
		var problemas: Array[String] = validar_item(item)
		if problemas.is_empty():
			itens.append(item)
		else:
			push_warning("Catálogo: item %s ignorado: %s" % [_id_para_log(item), ", ".join(problemas)])
	return itens


static func carregar(caminho: String) -> Array[Dictionary]:
	if not FileAccess.file_exists(caminho):
		push_error("Catálogo não encontrado: %s" % caminho)
		return []
	var texto: String = FileAccess.get_file_as_string(caminho)
	var itens: Array[Dictionary] = ler_texto(texto)
	if itens.is_empty():
		push_error("Catálogo sem nenhum item válido: %s" % caminho)
	return itens


static func _id_para_log(item: Variant) -> String:
	if typeof(item) == TYPE_DICTIONARY:
		return str(item.get("id", "?"))
	return "?"
