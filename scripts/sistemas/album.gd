class_name Album
extends RefCounted
## Álbum de resíduos (ESCOPO §5 Etapa 1.5): cada item ACERTADO NA TRIAGEM pela 1ª vez na
## vida do perfil vira uma figurinha com curiosidade real e fonte. Aprende fora da partida,
## sem quiz: a figurinha só sai acertando a lixeira na própria ação de jogar.
## Funções puras sobre o dicionário do perfil e o catálogo.

const CFG = preload("res://scripts/config/meta.gd")


## Só conta registro de triagem com acerto e com id (destruir no combate não dá figurinha:
## lá não houve decisão de lixeira).
static func conta_para_figurinha(registro: Dictionary) -> bool:
	return bool(registro.get("acerto", false)) and str(registro.get("id", "")) != ""


## true se a figurinha é NOVA (1ª vez); false se já existia.
static func desbloquear(perfil: Dictionary, id: String) -> bool:
	var lista: Array = perfil.get("figurinhas", [])
	if id == "" or lista.has(id):
		return false
	lista.append(id)
	perfil["figurinhas"] = lista
	return true


static func tem(perfil: Dictionary, id: String) -> bool:
	return perfil.get("figurinhas", []).has(id)


## Quantas figurinhas do catálogo atual o perfil já tem (ids que saíram do catálogo não contam).
static func contar(perfil: Dictionary, catalogo: Array[Dictionary]) -> int:
	var qtd: int = 0
	for item in catalogo:
		if tem(perfil, str(item.get("id", ""))):
			qtd += 1
	return qtd


## Lê dados/curiosidades.json -> {id: {curiosidade, dica, fonte}}. Arquivo ausente ou item
## inválido não trava: o álbum mostra o texto padrão.
static func carregar_curiosidades(caminho: String) -> Dictionary:
	var saida := {}
	if not FileAccess.file_exists(caminho):
		return saida
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(dados) != TYPE_ARRAY:
		push_warning("Curiosidades: o JSON precisa ser uma lista.")
		return saida
	for item in dados:
		if typeof(item) == TYPE_DICTIONARY and item.has("id") and item.has("curiosidade"):
			saida[str(item["id"])] = item
	return saida
