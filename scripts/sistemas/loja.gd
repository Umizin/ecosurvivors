class_name Loja
extends RefCounted
## Regras da loja entre partidas (ESCOPO §5 Etapa 1.5): preço, compra de melhoria e de
## personagem, escolha de personagem e o bônus que tudo isso dá na próxima partida.
## Funções puras sobre o dicionário do perfil (o autoload Perfil só lê/grava o arquivo).
## Assim a regra é testada no GUT sem tocar no perfil real.

const CFG = preload("res://scripts/config/meta.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")


## Perfil novo (também usado para "zerar progresso").
static func perfil_vazio() -> Dictionary:
	var loja := {}
	for id in CFG.ORDEM_LOJA:
		loja[id] = 0
	return {
		"versao": CFG.VERSAO_PERFIL,
		"moedas": 0,
		"loja": loja,
		"personagens": [CFG.PERSONAGEM_INICIAL],
		"personagem": CFG.PERSONAGEM_INICIAL,
		# ESCOPO §5 Etapa 2h: pets comprados e o escolhido para a próxima partida ("" = nenhum)
		"pets": [],
		"pet": CFG.SEM_PET,
		"figurinhas": [],
		# ESCOPO §5 Etapa 2g: itens liberados para os ecopontos (3 já vêm liberados)
		"itens": CFG.ITENS_INICIAIS.duplicate(),
		# ESCOPO §3 item 8 (repetição espaçada entre partidas): id do item -> erros na triagem
		"erros_itens": {},
		"recordes": {"partidas": 0, "vitorias": 0, "maior_combo": 0, "mais_acertos": 0,
			"triagens_perfeitas": 0, "dourados": 0, "moedas_ganhas": 0},
	}


## Completa um perfil lido do disco com os campos que faltarem (arquivo antigo ou editado
## à mão não pode travar o jogo).
static func normalizar(lido: Variant) -> Dictionary:
	var base: Dictionary = perfil_vazio()
	if typeof(lido) != TYPE_DICTIONARY:
		return base
	for chave in base:
		if not lido.has(chave):
			continue
		# O JSON lê todo número como float: "moedas": 321 volta como 321.0
		if typeof(base[chave]) == TYPE_INT and typeof(lido[chave]) in [TYPE_INT, TYPE_FLOAT]:
			base[chave] = int(lido[chave])
		elif typeof(lido[chave]) == typeof(base[chave]):
			if typeof(base[chave]) == TYPE_DICTIONARY:
				base[chave].merge(lido[chave], true)
			else:
				base[chave] = lido[chave]
	base["moedas"] = maxi(0, int(base["moedas"]))
	if not base["personagens"].has(CFG.PERSONAGEM_INICIAL):
		base["personagens"].append(CFG.PERSONAGEM_INICIAL)
	if not base["personagens"].has(base["personagem"]):
		base["personagem"] = CFG.PERSONAGEM_INICIAL
	if base["pet"] != CFG.SEM_PET and not base["pets"].has(base["pet"]):
		base["pet"] = CFG.SEM_PET
	for id in CFG.ITENS_INICIAIS:
		if not base["itens"].has(id):
			base["itens"].append(id)
	return base


# --- Melhorias ---

static func nivel(perfil: Dictionary, id: String) -> int:
	return int(perfil.get("loja", {}).get(id, 0))


static func nivel_max(id: String) -> int:
	return int(CFG.LOJA.get(id, {}).get("nivel_max", 0))


## Preço do PRÓXIMO nível (cresce a cada compra).
static func preco(id: String, nivel_atual: int) -> int:
	var base: float = float(CFG.LOJA.get(id, {}).get("preco_base", 0))
	return int(round(base * pow(CFG.CRESCIMENTO_PRECO, nivel_atual)))


## "" = pode comprar; senão o motivo ("maximo", "saldo", "inexistente").
static func motivo_bloqueio(perfil: Dictionary, id: String) -> String:
	if not CFG.LOJA.has(id):
		return "inexistente"
	var nv: int = nivel(perfil, id)
	if nv >= nivel_max(id):
		return "maximo"
	if int(perfil.get("moedas", 0)) < preco(id, nv):
		return "saldo"
	return ""


static func comprar_melhoria(perfil: Dictionary, id: String) -> bool:
	if motivo_bloqueio(perfil, id) != "":
		return false
	var nv: int = nivel(perfil, id)
	perfil["moedas"] = int(perfil["moedas"]) - preco(id, nv)
	perfil["loja"][id] = nv + 1
	return true


# --- Personagens ---

static func tem_personagem(perfil: Dictionary, id: String) -> bool:
	return perfil.get("personagens", []).has(id)


static func comprar_personagem(perfil: Dictionary, id: String) -> bool:
	if not CFG.PERSONAGENS.has(id) or tem_personagem(perfil, id):
		return false
	var custo: int = int(CFG.PERSONAGENS[id]["preco"])
	if int(perfil.get("moedas", 0)) < custo:
		return false
	perfil["moedas"] = int(perfil["moedas"]) - custo
	perfil["personagens"].append(id)
	return true


static func escolher_personagem(perfil: Dictionary, id: String) -> bool:
	if not tem_personagem(perfil, id):
		return false
	perfil["personagem"] = id
	return true


## ESCOPO §5 Etapa 2d: as armas que podem sair nas cartas = as de sempre + a arma de cada
## personagem destravado (destravar a surfista põe a onda no sorteio de todos).
static func armas_liberadas(perfil: Dictionary) -> Array[String]:
	var saida: Array[String] = CFG_ARMAS.ARMAS_SEMPRE_LIBERADAS.duplicate()
	for id in perfil.get("personagens", []):
		var arma: String = str(CFG.PERSONAGENS.get(str(id), {}).get("arma", ""))
		if arma != "" and not saida.has(arma):
			saida.append(arma)
	return saida


## Arma com que o personagem escolhido começa a partida.
static func arma_inicial(perfil: Dictionary) -> String:
	var dados: Dictionary = CFG.PERSONAGENS.get(str(perfil.get("personagem", "")), {})
	return str(dados.get("arma", CFG_ARMAS.ARMA_INICIAL))


# --- Pets (ESCOPO §5 Etapa 2h) ---

static func tem_pet(perfil: Dictionary, id: String) -> bool:
	return perfil.get("pets", []).has(id)


static func comprar_pet(perfil: Dictionary, id: String) -> bool:
	if not CFG.PETS.has(id) or tem_pet(perfil, id):
		return false
	var custo: int = int(CFG.PETS[id]["preco"])
	if int(perfil.get("moedas", 0)) < custo:
		return false
	perfil["moedas"] = int(perfil["moedas"]) - custo
	perfil["pets"].append(id)
	return true


## "" (SEM_PET) sempre pode; os outros só se foram comprados.
static func escolher_pet(perfil: Dictionary, id: String) -> bool:
	if id != CFG.SEM_PET and not tem_pet(perfil, id):
		return false
	perfil["pet"] = id
	return true


# --- Itens dos ecopontos (ESCOPO §5 Etapa 2g) ---

static func item_desbloqueado(perfil: Dictionary, id: String) -> bool:
	return perfil.get("itens", []).has(id)


static func preco_item(id: String) -> int:
	return int(CFG.PRECO_ITEM.get(id, 0))


## Libera o item para o sorteio dos ecopontos. false se não existe, já tem ou falta saldo.
static func desbloquear_item(perfil: Dictionary, id: String) -> bool:
	if not CFG.PRECO_ITEM.has(id) or item_desbloqueado(perfil, id):
		return false
	if int(perfil.get("moedas", 0)) < preco_item(id):
		return false
	perfil["moedas"] = int(perfil["moedas"]) - preco_item(id)
	perfil["itens"].append(id)
	return true


# --- Efeito na partida ---

## Bônus permanentes para a próxima partida. Os valores somam ao multiplicador
## (velocidade 0,09 = +9%). Perfil vazio = tudo zero (o jogo base).
static func bonus_partida(perfil: Dictionary) -> Dictionary:
	var personagem: Dictionary = CFG.PERSONAGENS.get(str(perfil.get("personagem", "")), {}).get("bonus", {})
	return {
		"velocidade": _bonus(perfil, "velocidade") + float(personagem.get("velocidade", 0.0)),
		"ima": _bonus(perfil, "ima") + float(personagem.get("ima", 0.0)),
		# ESCOPO §5 Etapa 2d: bônus passivos dos personagens novos (só vêm do personagem)
		"area": float(personagem.get("area", 0.0)),
		"dano": float(personagem.get("dano", 0.0)),
		"cadencia": float(personagem.get("cadencia", 0.0)),
		"xp": _bonus(perfil, "xp"),
		"poluicao_escape": _bonus(perfil, "poluicao"),
		"poluicao_max": _bonus(perfil, "vida"),
		"rerolls": int(_bonus(perfil, "reroll")),
	}


static func _bonus(perfil: Dictionary, id: String) -> float:
	return float(CFG.LOJA[id]["bonus_por_nivel"]) * nivel(perfil, id)
