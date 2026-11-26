class_name Itens
extends Node
## Itens dos ecopontos (ESCOPO §5 Etapa 2g). Quando um ecoponto abre, sorteia 1 item entre
## os DESBLOQUEADOS na loja (Perfil) e uma raridade; os itens acumulam (stacks) e cada cópia
## vale bonus × multiplicador da raridade. O bônus somado vai por Eventos.itens_mudaram
## (Upgrades junta nos atributos; a Partida usa proteção e limpeza).
## Raridade do item: ecoponto pago usa os pesos da QUALIDADE DA ÚLTIMA TRIAGEM (separar
## certo também melhora o item); o ecoponto grátis do chefe usa os pesos do chefe.
## ESCOPO §5 Etapa 2.5: os 12 itens novos têm raridade BASE fixa (não sorteiam raridade;
## cada cópia vale o bônus cheio) e um máximo de cópias. O sorteio de QUAL item sai usa a
## raridade base como peso (lendário é raro) e a sorte da Figa puxa para os raros.

const CFG = preload("res://scripts/config/itens.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const PORCENTAGEM: float = 100.0

## id do item -> {qtd: cópias, forca: soma dos multiplicadores de raridade}
var stacks: Dictionary = {}
## ids liberados na loja (lidos do Perfil no começo da partida)
var desbloqueados: Array[String] = []
var qualidade_triagem: String = CFG_UP.QUALIDADE_PADRAO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	desbloqueados = Perfil.itens_desbloqueados()
	Eventos.ecoponto_aberto.connect(_on_ecoponto_aberto)
	Eventos.triagem_terminou.connect(func(r: Dictionary) -> void: qualidade_triagem = Upgrades.qualidade_da_triagem(r))


func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Raridade base do item: a fixa dos itens novos; os antigos contam como "comum".
static func raridade_base(id: String) -> String:
	return str(CFG.ITENS.get(id, {}).get("raridade", CFG.RARIDADE_BASE_ANTIGOS))


## O item tem raridade fixa (itens novos da Etapa 2.5)?
static func raridade_fixa(id: String) -> bool:
	return CFG.ITENS.get(id, {}).has("raridade")


## Já chegou no máximo de cópias? (itens sem máximo nunca enchem)
static func cheio(id: String, pilhas: Dictionary) -> bool:
	return CFG.MAX_COPIAS.has(id) and int(pilhas.get(id, {}).get("qtd", 0)) >= int(CFG.MAX_COPIAS[id])


## Peso de 1 item no sorteio: o da raridade base × (1 + sorte × índice da raridade).
static func peso_item(id: String, sorte: float = 0.0) -> float:
	var raridade: String = raridade_base(id)
	var indice: int = maxi(0, CFG_UP.RARIDADES.find(raridade))
	return float(CFG.PESO_ITEM_POR_RARIDADE.get(raridade, 1.0)) * (1.0 + maxf(sorte, 0.0) * indice)


## Sorteia 1 item entre os desbloqueados que ainda não encheram (roleta pelos pesos).
## "" se nenhum.
static func sortear_item(liberados: Array, rng: RandomNumberGenerator, pilhas: Dictionary = {}, sorte: float = 0.0) -> String:
	var validos: Array[String] = []
	var total: float = 0.0
	for id in CFG.ORDEM:
		if liberados.has(id) and not cheio(id, pilhas):
			validos.append(id)
			total += peso_item(id, sorte)
	if validos.is_empty():
		return ""
	var r: float = rng.randf() * total
	for id in validos:
		r -= peso_item(id, sorte)
		if r < 0.0:
			return id
	return validos[validos.size() - 1]


## Soma os bônus de todos os itens: efeito -> valor (com os tetos do config).
static func bonus_dos_itens(pilhas: Dictionary) -> Dictionary:
	var bonus: Dictionary = {}
	for id in CFG.ITENS:
		bonus[CFG.ITENS[id]["efeito"]] = 0.0
	for id in pilhas:
		if not CFG.ITENS.has(id):
			continue
		var efeito: String = CFG.ITENS[id]["efeito"]
		bonus[efeito] += float(CFG.ITENS[id]["bonus"]) * float(pilhas[id].get("forca", 0.0))
	for efeito in CFG.TETO:
		bonus[efeito] = minf(float(bonus.get(efeito, 0.0)), float(CFG.TETO[efeito]))
	return bonus


## Texto do efeito de 1 cópia com a raridade: "+9% de velocidade".
static func descricao_item(id: String, raridade: String) -> String:
	var dados: Dictionary = CFG.ITENS.get(id, {})
	if dados.is_empty():
		return ""
	var efeito: String = dados["efeito"]
	# Item novo: a raridade é fixa e não multiplica (cada cópia vale o bônus cheio)
	var mult: float = 1.0 if raridade_fixa(id) else Upgrades.mult_raridade(raridade)
	var valor: float = float(dados["bonus"]) * mult
	var numero: String = ("%.2f" % valor).replace(".", ",")
	if efeito == "aspirador":
		numero = "%d" % int(round(CFG.ASPIRADOR_INTERVALO_SEG / maxf(valor, 1.0)))
	elif CFG.EFEITOS_INTEIROS.has(efeito):
		numero = "%d" % int(round(valor))
	elif CFG.EFEITOS_PORCENTAGEM.has(efeito):
		numero = "%d%%" % int(round(valor * PORCENTAGEM))
	return str(CFG.TEXTO_EFEITO[efeito]) % numero


# --- Ganhar item ---

## Sorte atual (Figa) somada nos itens que o jogador tem.
func sorte() -> float:
	return float(bonus_dos_itens(stacks).get("sorte", 0.0))


func _on_ecoponto_aberto(_posicao: Vector2, gratis: bool) -> void:
	# O ecoponto grátis do chefe tem sorte extra: é o lugar mais provável do lendário
	var s: float = sorte() + (CFG.SORTE_ECOPONTO_CHEFE if gratis else 0.0)
	var id: String = sortear_item(desbloqueados, _rng, stacks, s)
	if id == "":
		return
	if raridade_fixa(id):
		adicionar(id, raridade_base(id))
	else:
		adicionar(id, Upgrades.sortear_raridade("chefe" if gratis else qualidade_triagem, _rng, sorte()))


func adicionar(id: String, raridade: String) -> void:
	if cheio(id, stacks):
		return
	var pilha: Dictionary = stacks.get(id, {"qtd": 0, "forca": 0.0})
	# Item novo: raridade fixa, cada cópia soma 1 (a raridade não multiplica)
	var mult: float = 1.0 if raridade_fixa(id) else Upgrades.mult_raridade(raridade)
	if raridade_fixa(id):
		raridade = raridade_base(id)
	pilha["qtd"] = int(pilha["qtd"]) + 1
	pilha["forca"] = float(pilha["forca"]) + mult
	stacks[id] = pilha
	Eventos.item_obtido.emit({
		"id": id, "nome": CFG.ITENS[id]["nome"], "raridade": raridade,
		"mult": mult, "qtd": pilha["qtd"],
		"descricao": descricao_item(id, raridade),
	})
	Eventos.itens_mudaram.emit(stacks, bonus_dos_itens(stacks))
