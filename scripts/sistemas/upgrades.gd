class_name Upgrades
extends Node
## Cartas de level-up (ESCOPO §3 itens 4 e 5): depois de cada TRIAGEM, a Triagem pede uma
## rodada de cartas (Eventos.cartas_pedidas) com a quantidade e o número de escolhas que o
## resultado da triagem deu (perfeita = 2 escolhas; ruim = só 2 cartas). As cartas são
## sorteadas entre: arma nova (se ainda cabe), subir arma (até o nível 5), passiva (área,
## cadência, ímã, velocidade) ou evolução. Também guarda as armas e passivas e cria os nós.
## Regra de jogo sério: o PODER vem da triagem; nenhuma carta faz a triagem por você.
## Raridade (ESCOPO §5 Etapa 2e): cada carta tem raridade sorteada com pesos que dependem
## da QUALIDADE da última triagem (perfeita puxa para lendária). A raridade multiplica a
## força: passiva = bônus × multiplicador; arma = + dano naquela arma.
## Quem pausa e despausa o jogo é a Triagem (ela controla o level-up inteiro).

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_PROGRESSAO = preload("res://scripts/config/progressao.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")
const SCRIPT_ARMA := {
	"jato": preload("res://scripts/armas/arma_jato.gd"),
	"vassoura": preload("res://scripts/armas/arma_vassoura.gd"),
	"rede": preload("res://scripts/armas/arma_rede.gd"),
	"mangueira": preload("res://scripts/armas/arma_mangueira.gd"),
	"furacao": preload("res://scripts/armas/arma_furacao.gd"),
	"rede_arrasto": preload("res://scripts/armas/arma_rede_arrasto.gd"),
	# ESCOPO §5 Etapa 2d: armas dos personagens novos e fusões
	"boia": preload("res://scripts/armas/arma_boia.gd"),
	"bola_volei": preload("res://scripts/armas/arma_bola_volei.gd"),
	"onda": preload("res://scripts/armas/arma_onda.gd"),
	"sino": preload("res://scripts/armas/arma_sino.gd"),
	"tsunami": preload("res://scripts/armas/arma_onda.gd"),
	"cortada_relampago": preload("res://scripts/armas/arma_cortada.gd"),
	"ciclone_sonoro": preload("res://scripts/armas/arma_sino.gd"),
	# ESCOPO §5 Etapa 2.5: uma evolução para cada arma
	"jet_ski": preload("res://scripts/armas/arma_jet_ski.gd"),
	"bola_gigante": preload("res://scripts/armas/arma_bola_gigante.gd"),
	"ressaca": preload("res://scripts/armas/arma_ressaca.gd"),
	"trio_eletrico": preload("res://scripts/armas/arma_sino.gd"),
}

@export var jogador: Jogador
## Onde os nós das armas ficam
@export var arsenal: Node2D
@export var camada_projeteis: Node2D

## id da arma -> nível (1 a 5)
var armas: Dictionary = {}
## id da passiva -> nível (0 = não tem)
var passivas: Dictionary = {}
## id da passiva -> força somada (soma dos multiplicadores de raridade de cada carta).
## Com tudo "comum", força = nível. É a força que entra nos atributos.
var forca_passivas: Dictionary = {}
## id da arma -> bônus de dano vindo da raridade das cartas daquela arma (0,3 = +30%)
var bonus_dano_armas: Dictionary = {}
## Bônus dos itens dos ecopontos (Itens.bonus_dos_itens), entram nos atributos
var bonus_itens: Dictionary = {}
## Qualidade da última triagem ("perfeita", "normal", "ruim"): decide os pesos da raridade
var qualidade_triagem: String = CFG.QUALIDADE_PADRAO
## Qualidade usada na rodada aberta agora (a troca de cartas usa a mesma)
var _qualidade_rodada: String = CFG.QUALIDADE_PADRAO
var cartas_atuais: Array = []
## Rodada atual: quantas cartas mostrar e quantas escolhas ainda faltam
var _qtd_cartas: int = CFG.CARTAS_POR_NIVEL
var _escolhas_restantes: int = 0
var _rng := RandomNumberGenerator.new()
var _nos_armas: Dictionary = {}
## Loja (melhoria "reroll"): quantas vezes o jogador ainda pode trocar as cartas
var rerolls_restantes: int = 0
## Bônus permanentes (loja + personagem), lidos do Perfil no começo da partida
var bonus_permanente: Dictionary = {}
## ESCOPO §5 Etapa 2d: armas que podem sair nas cartas (as 3 de sempre + a arma de cada
## personagem destravado). Lidas do Perfil no começo da partida.
var armas_liberadas: Array[String] = CFG_ARMAS.ARMAS_SEMPRE_LIBERADAS.duplicate()


func _ready() -> void:
	_rng.randomize()
	for p in CFG.PASSIVAS:
		passivas[p] = 0
		forca_passivas[p] = 0.0
	Eventos.cartas_pedidas.connect(oferecer_rodada)
	Eventos.cartas_bonus_pedidas.connect(func(qtd: int, origem: String) -> void: oferecer_rodada(qtd, 1, origem))
	Eventos.triagem_terminou.connect(func(r: Dictionary) -> void: qualidade_triagem = qualidade_da_triagem(r))
	Eventos.itens_mudaram.connect(_on_itens_mudaram)
	Eventos.carta_escolhida.connect(escolher)
	Eventos.reroll_pedido.connect(rerolar)
	bonus_permanente = Perfil.bonus_partida()
	rerolls_restantes = int(bonus_permanente.get("rerolls", 0))
	armas_liberadas = Perfil.armas_liberadas()
	# ESCOPO §5 Etapa 2d: cada personagem começa com a SUA arma
	adicionar_ou_subir_arma(Perfil.arma_inicial())
	Eventos.atributos_mudaram.emit.call_deferred(atributos())
	Eventos.rerolls_mudou.emit.call_deferred(rerolls_restantes)


# --- Funções puras (testadas no GUT) ---

## Todas as cartas possíveis agora. limite_armas é parâmetro para o teste usar outro valor.
## "liberadas" = armas que podem aparecer como NOVA (vazio = só as de sempre). Uma arma que
## o jogador já tem pode subir mesmo fora da lista (é a arma inicial do personagem).
static func cartas_possiveis(armas_atuais: Dictionary, passivas_atuais: Dictionary, limite_armas: int, liberadas: Array = []) -> Array:
	var cartas: Array = []
	var pode_nova: Array = liberadas if not liberadas.is_empty() else CFG_ARMAS.ARMAS_SEMPRE_LIBERADAS
	for id in CFG_ARMAS.ORDEM:
		if armas_atuais.has(id):
			if int(armas_atuais[id]) < CFG_ARMAS.NIVEL_MAX:
				cartas.append(_carta("subir", id, int(armas_atuais[id]) + 1))
		elif arma_consumida(id, armas_atuais):
			continue # a arma já evoluiu ou entrou numa fusão: nem "nova" nem "subir"
		elif armas_atuais.size() < limite_armas and pode_nova.has(id):
			cartas.append(_carta("nova", id, 1))
	for id in CFG.PASSIVAS:
		var nv: int = int(passivas_atuais.get(id, 0))
		if nv < CFG.NIVEL_MAX_PASSIVA:
			cartas.append(_carta("passiva", id, nv + 1))
	for evo in evolucoes_disponiveis(armas_atuais, passivas_atuais):
		cartas.append(_carta("evolucao", evo, CFG_ARMAS.NIVEL_EVOLUCAO))
	for fusao in fusoes_disponiveis(armas_atuais):
		cartas.append(_carta("fusao", fusao, CFG_ARMAS.NIVEL_FUSAO))
	return cartas


## A arma base sumiu porque virou evolução ou fusão?
static func arma_consumida(id_arma: String, armas_atuais: Dictionary) -> bool:
	if armas_atuais.has(evolucao_da_arma(id_arma)):
		return true
	for fusao in CFG_ARMAS.FUSOES:
		if armas_atuais.has(fusao) and CFG_ARMAS.FUSOES[fusao].has(id_arma):
			return true
	return false


# --- Fusões (ESCOPO §5 Etapa 2d) ---

## Fusões liberadas agora: as DUAS armas do par no nível máximo.
static func fusoes_disponiveis(armas_atuais: Dictionary) -> Array[String]:
	var saida: Array[String] = []
	for fusao in CFG_ARMAS.ORDEM_FUSOES:
		if armas_atuais.has(fusao):
			continue
		var completas: bool = true
		for base in CFG_ARMAS.FUSOES[fusao]:
			if int(armas_atuais.get(base, 0)) < CFG_ARMAS.NIVEL_MAX:
				completas = false
		if completas:
			saida.append(fusao)
	return saida


# --- Evoluções (ESCOPO §5 Etapa 1.5) ---

## Evolução de uma arma base ("jato" -> "mangueira"); "" se não tem.
static func evolucao_da_arma(id_arma: String) -> String:
	for evo in CFG_ARMAS.EVOLUCOES:
		if CFG_ARMAS.EVOLUCOES[evo]["arma"] == id_arma:
			return evo
	return ""


## Evoluções liberadas agora: arma no nível máximo + passiva par com nível >= 1.
static func evolucoes_disponiveis(armas_atuais: Dictionary, passivas_atuais: Dictionary) -> Array[String]:
	var saida: Array[String] = []
	for evo in CFG_ARMAS.ORDEM_EVOLUCOES:
		var par: Dictionary = CFG_ARMAS.EVOLUCOES[evo]
		if armas_atuais.has(evo):
			continue
		if int(armas_atuais.get(par["arma"], 0)) < CFG_ARMAS.NIVEL_MAX:
			continue
		if int(passivas_atuais.get(par["passiva"], 0)) >= CFG_ARMAS.NIVEL_PASSIVA_PARA_EVOLUIR:
			saida.append(evo)
	return saida


## Sorteia até "qtd" cartas diferentes (sem repetir). Menos opções = menos cartas.
## "qualidade" decide os pesos da raridade de cada carta (ver PESOS_RARIDADE).
## "sorte" = item Figa (ESCOPO §5 Etapa 2.5): mais peso para as raridades altas.
static func sortear_cartas(armas_atuais: Dictionary, passivas_atuais: Dictionary, limite_armas: int, qtd: int, rng: RandomNumberGenerator, qualidade: String = CFG.QUALIDADE_PADRAO, liberadas: Array = [], sorte: float = 0.0) -> Array:
	var todas: Array = cartas_possiveis(armas_atuais, passivas_atuais, limite_armas, liberadas)
	# ESCOPO §5 Etapa 1.5 e 2d: a evolução e a fusão são GARANTIDAS quando liberadas: entram
	# primeiro, fora do sorteio. As outras vagas são sorteadas normalmente.
	var garantidas: Array = todas.filter(func(c: Dictionary) -> bool: return c["tipo"] in ["evolucao", "fusao"])
	var pool: Array = todas.filter(func(c: Dictionary) -> bool: return not c["tipo"] in ["evolucao", "fusao"])
	# Embaralhamento de Fisher-Yates com o rng recebido (o teste usa semente fixa)
	for i in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var saida: Array = garantidas.slice(0, mini(qtd, garantidas.size()))
	var sorteadas: Array = pool.slice(0, maxi(0, mini(qtd - saida.size(), pool.size())))
	for carta in sorteadas:
		carta["raridade"] = sortear_raridade(qualidade, rng, sorte)
	return saida + sorteadas


## A evolução tem a raridade própria (moldura dourada) e a fusão é sempre LENDÁRIA; as
## outras nascem "comum" e ganham a raridade sorteada em sortear_cartas.
static func _carta(tipo: String, id: String, nivel_novo: int) -> Dictionary:
	var raridade: String = CFG.RARIDADES[0]
	if tipo == "evolucao":
		raridade = CFG.RARIDADE_EVOLUCAO
	elif tipo == "fusao":
		raridade = CFG_ARMAS.RARIDADE_FUSAO
	return {"tipo": tipo, "id": id, "nivel_novo": nivel_novo, "raridade": raridade}


# --- Raridade (ESCOPO §5 Etapa 2e) ---

## Liga o aprendizado à recompensa: o resultado da triagem vira a "qualidade" do sorteio.
static func qualidade_da_triagem(resultado: Dictionary) -> String:
	if bool(resultado.get("perfeita", false)):
		return "perfeita"
	if int(resultado.get("cartas", CFG_TRIAGEM.CARTAS_NORMAL)) < CFG_TRIAGEM.CARTAS_NORMAL:
		return "ruim"
	return "normal"


static func pesos_raridade(qualidade: String) -> Array:
	return CFG.PESOS_RARIDADE.get(qualidade, CFG.PESOS_RARIDADE[CFG.QUALIDADE_PADRAO])


## ESCOPO §5 Etapa 2.5 (Figa): a sorte multiplica o peso da raridade de índice i por
## (1 + sorte × i). Comum não muda; quanto mais alta a raridade, mais ela ganha. Sem sorte,
## os pesos ficam iguais (o sorteio da triagem continua sendo o que manda).
static func pesos_com_sorte(pesos: Array, sorte: float) -> Array:
	var saida: Array = []
	for i in pesos.size():
		saida.append(float(pesos[i]) * (1.0 + maxf(sorte, 0.0) * i))
	return saida


## Sorteio por pesos (roleta): cada raridade ocupa uma fatia do tamanho do seu peso.
static func sortear_raridade(qualidade: String, rng: RandomNumberGenerator, sorte: float = 0.0) -> String:
	var pesos: Array = pesos_com_sorte(pesos_raridade(qualidade), sorte)
	var total: float = 0.0
	for p in pesos:
		total += float(p)
	var r: float = rng.randf() * total
	for i in pesos.size():
		r -= float(pesos[i])
		if r < 0.0:
			return CFG.RARIDADES[i]
	return CFG.RARIDADES[0]


static func mult_raridade(raridade: String) -> float:
	return float(CFG.MULT_RARIDADE.get(raridade, 1.0))


## Multiplicador médio de uma qualidade (o teste prova que perfeita > normal > ruim).
static func mult_esperado(qualidade: String) -> float:
	var pesos: Array = pesos_raridade(qualidade)
	var soma: float = 0.0
	var total: float = 0.0
	for i in pesos.size():
		soma += float(pesos[i]) * mult_raridade(CFG.RARIDADES[i])
		total += float(pesos[i])
	return soma / total if total > 0.0 else 1.0


## Multiplicadores lidos pelas armas, pelo jogador, pelas gemas e pela Coleta.
## "passivas_atuais" = força de cada passiva (= nível quando todas as cartas são comuns).
## "bonus" = bônus permanentes da loja/personagem (Loja.bonus_partida); vazio = sem bônus.
## "itens" = bônus dos itens dos ecopontos; "dano_armas" = id da arma -> bônus de raridade.
static func calcular_atributos(passivas_atuais: Dictionary, bonus: Dictionary = {}, itens: Dictionary = {}, dano_armas: Dictionary = {}) -> Dictionary:
	var ima: float = CFG_PROGRESSAO.RAIO_IMA_BASE + CFG.BONUS_IMA_POR_NIVEL * float(passivas_atuais.get("ima", 0))
	var mult_armas: Dictionary = {}
	for id in dano_armas:
		mult_armas[id] = 1.0 + float(dano_armas[id])
	return {
		"area": (1.0 + CFG.BONUS_AREA_POR_NIVEL * float(passivas_atuais.get("area", 0))) * (1.0 + float(itens.get("area", 0.0)) + float(bonus.get("area", 0.0))),
		"cadencia": 1.0 + CFG.BONUS_CADENCIA_POR_NIVEL * float(passivas_atuais.get("cadencia", 0)) + float(itens.get("cadencia", 0.0)) + float(bonus.get("cadencia", 0.0)),
		"ima": ima * (1.0 + float(bonus.get("ima", 0.0)) + float(itens.get("ima", 0.0))),
		"velocidade": 1.0 + CFG.BONUS_VELOCIDADE_POR_NIVEL * float(passivas_atuais.get("velocidade", 0)) + float(bonus.get("velocidade", 0.0)) + float(itens.get("velocidade", 0.0)),
		"dano": 1.0 + float(itens.get("dano", 0.0)) + float(bonus.get("dano", 0.0)),
		"critico": float(itens.get("critico", 0.0)),
		"dano_arma": mult_armas,
		# ESCOPO §5 Etapa 2.5: mochila (+N projéteis em todas as armas)
		"projeteis": int(round(float(itens.get("projeteis", 0.0)))),
	}


## Item Figa: sorte somada (vai para o sorteio da raridade das cartas).
func sorte() -> float:
	return float(bonus_itens.get("sorte", 0.0))


## Atributos atuais desta partida (passivas + loja + itens + raridade das armas).
func atributos() -> Dictionary:
	return calcular_atributos(forca_passivas, bonus_permanente, bonus_itens, bonus_dano_armas)


func _on_itens_mudaram(_stacks: Dictionary, bonus: Dictionary) -> void:
	bonus_itens = bonus
	Eventos.atributos_mudaram.emit(atributos())


# --- Fluxo do level-up ---

## Chamado pela Triagem (Eventos.cartas_pedidas) ou direto pelo teste.
## qtd = cartas por rodada; escolhas = quantas rodadas seguidas (triagem perfeita = 2).
## qualidade "" = a da última triagem; o bueiro passa "bueiro".
func oferecer_rodada(qtd: int, escolhas: int, qualidade: String = "") -> void:
	_qualidade_rodada = qualidade if qualidade != "" else qualidade_triagem
	_qtd_cartas = qtd
	_escolhas_restantes = maxi(1, escolhas)
	_oferecer()


func _oferecer() -> void:
	cartas_atuais = sortear_cartas(armas, passivas, CFG_ARMAS.LIMITE_ARMAS, _qtd_cartas, _rng, _qualidade_rodada, armas_liberadas, sorte())
	if cartas_atuais.is_empty():
		# Tudo no máximo: não há o que oferecer, a rodada fecha na hora.
		_escolhas_restantes = 0
		Eventos.cartas_fechadas.emit()
		return
	Eventos.cartas_oferecidas.emit(cartas_atuais)


## Chamado pela tela de cartas (via Eventos.carta_escolhida) ou direto pelo teste.
func escolher(indice: int) -> void:
	if indice < 0 or indice >= cartas_atuais.size():
		return
	var carta: Dictionary = cartas_atuais[indice]
	cartas_atuais = []
	aplicar(carta)
	_escolhas_restantes -= 1
	if _escolhas_restantes > 0:
		_oferecer() # triagem perfeita: mais uma rodada de cartas
	else:
		Eventos.cartas_fechadas.emit()


## Loja: troca as cartas na tela por outras (sorteio novo), se ainda há trocas.
func rerolar() -> void:
	if cartas_atuais.is_empty() or rerolls_restantes <= 0:
		return
	rerolls_restantes -= 1
	cartas_atuais = sortear_cartas(armas, passivas, CFG_ARMAS.LIMITE_ARMAS, _qtd_cartas, _rng, _qualidade_rodada, armas_liberadas, sorte())
	Eventos.rerolls_mudou.emit(rerolls_restantes)
	Eventos.cartas_oferecidas.emit(cartas_atuais)


func aplicar(carta: Dictionary) -> void:
	var id: String = str(carta.get("id", ""))
	var tipo: String = str(carta.get("tipo", ""))
	var mult: float = mult_raridade(str(carta.get("raridade", CFG.RARIDADES[0])))
	if tipo == "passiva":
		passivas[id] = mini(int(passivas.get(id, 0)) + 1, CFG.NIVEL_MAX_PASSIVA)
		forca_passivas[id] = float(forca_passivas.get(id, 0.0)) + mult
		Eventos.atributos_mudaram.emit(atributos())
	elif tipo == "evolucao":
		evoluir(id)
	elif tipo == "fusao":
		fundir(id)
	else:
		adicionar_ou_subir_arma(id)
		# Arma: a raridade acima de comum vira dano extra NAQUELA arma
		bonus_dano_armas[id] = float(bonus_dano_armas.get(id, 0.0)) + (mult - 1.0) * CFG.BONUS_DANO_ARMA_POR_RARIDADE
		Eventos.atributos_mudaram.emit(atributos())
	Eventos.upgrade_aplicado.emit(carta)


func adicionar_ou_subir_arma(id: String) -> void:
	if armas.has(id):
		armas[id] = mini(int(armas[id]) + 1, CFG_ARMAS.NIVEL_MAX)
	else:
		armas[id] = 1
		_criar_no_arma(id)
	if _nos_armas.has(id):
		_nos_armas[id].definir_nivel(armas[id])


## A evolução SUBSTITUI a arma base: some o nó antigo, entra o novo (nível único).
func evoluir(evo: String) -> void:
	if not CFG_ARMAS.EVOLUCOES.has(evo) or armas.has(evo):
		return
	var base: String = CFG_ARMAS.EVOLUCOES[evo]["arma"]
	# ESCOPO §5 Etapa 2.5: evolução × fusão são caminhos alternativos. Sem a arma base (ela já
	# entrou numa fusão), não há o que evoluir.
	if not armas.has(base):
		return
	_remover_arma(base)
	armas[evo] = CFG_ARMAS.NIVEL_EVOLUCAO
	# O dano extra das cartas raras da arma base passa para a evolução
	bonus_dano_armas[evo] = float(bonus_dano_armas.get(base, 0.0))
	bonus_dano_armas.erase(base)
	_criar_no_arma(evo)


## ESCOPO §5 Etapa 2d: a fusão SUBSTITUI as duas armas (abre uma vaga de arma). O dano extra
## das cartas raras fica com o MAIOR dos dois (não soma, para a fusão não dobrar o bônus).
func fundir(fusao: String) -> void:
	if not CFG_ARMAS.FUSOES.has(fusao) or armas.has(fusao):
		return
	# Precisa das DUAS armas base ainda no arsenal (uma arma evoluída não entra em fusão)
	for base in CFG_ARMAS.FUSOES[fusao]:
		if not armas.has(base):
			return
	var bonus: float = 0.0
	for base in CFG_ARMAS.FUSOES[fusao]:
		bonus = maxf(bonus, float(bonus_dano_armas.get(base, 0.0)))
		bonus_dano_armas.erase(base)
		_remover_arma(base)
	armas[fusao] = CFG_ARMAS.NIVEL_FUSAO
	bonus_dano_armas[fusao] = bonus
	_criar_no_arma(fusao)


func _remover_arma(base: String) -> void:
	armas.erase(base)
	if _nos_armas.has(base):
		var no: ArmaBase = _nos_armas[base]
		if Eventos.atributos_mudaram.is_connected(no.aplicar_atributos):
			Eventos.atributos_mudaram.disconnect(no.aplicar_atributos)
		no.queue_free()
		_nos_armas.erase(base)


func _criar_no_arma(id: String) -> void:
	if arsenal == null or not SCRIPT_ARMA.has(id):
		return
	var arma: ArmaBase = SCRIPT_ARMA[id].new()
	arma.configurar(id, jogador, camada_projeteis)
	arma.name = id.capitalize()
	arsenal.add_child(arma)
	arma.nascer_no_lugar()
	arma.aplicar_atributos(atributos())
	Eventos.atributos_mudaram.connect(arma.aplicar_atributos)
	_nos_armas[id] = arma

