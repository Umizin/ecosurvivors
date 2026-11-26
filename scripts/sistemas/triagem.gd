class_name Triagem
extends Node
## TRIAGEM RELÂMPAGO: a regra central do jogo sério (ESCOPO §3 itens 2, 3, 4, 6, 7 e 8,
## ciclo revisado em 2026-11-22).
## - Guarda a SACOLA: cada item destruído no combate entra aqui.
## - A cada level-up (um por nível, em sequência) pausa o jogo, sorteia alguns itens da
##   sacola e mostra um de cada vez, com tempo-limite. A tela (scripts/ui/tela_triagem.gd)
##   ou o bot respondem por Eventos.triagem_responder(cor).
## - Acerto: combo +1, XP (pago em gemas quando o jogo volta). Erro ou tempo esgotado:
##   combo zera e a Partida soma Poluição (ela escuta Eventos.triagem_resposta).
## - Fim: o resultado decide as cartas (perfeita = 2 rodadas, metade+ = 1 de 3, menos = 1 de 2).
## Que parte do problema treina: reconhecer o material e decidir a lixeira em menos de 2 s,
## sem ruído de mira ou posicionamento. Só este script decide acerto/erro.

const CFG = preload("res://scripts/config/triagem.gd")
const CFG_REC = preload("res://scripts/config/recompensas.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")

## BONUS = rodada de cartas do bueiro consertado (sem triagem, ESCOPO §5 Etapa 2f)
enum Fase { INATIVA, ITEM, FEEDBACK, RESUMO, CARTAS, BONUS }

## Para a chuva de gemas sair em volta do jogador
@export var jogador: Node2D
## Para saber a etapa (itens liberados, tempo por item) e o momento da partida
@export var partida: Partida
## Os testes desligam isto para o GUT não pausar a própria árvore
@export var pausar_jogo: bool = true

var catalogo: Array[Dictionary] = []
## Itens destruídos desde a última triagem (dicionários do catálogo, com "dourado")
var sacola: Array[Dictionary] = []
var fase: Fase = Fase.INATIVA
## Itens da triagem atual e o índice do que está na tela
var itens: Array[Dictionary] = []
var indice: int = 0
var tempo_limite: float = 0.0
## Segundos desde que o item atual apareceu (vira o "tempo de resposta")
var tempo_item: float = 0.0
## Quanto falta do balão/voo (FEEDBACK) ou do resumo (RESUMO)
var tempo_fase: float = 0.0
var _tempo_desde_resposta: float = 0.0
var acertos: int = 0
## ESCOPO §3 item 6: acertos seguidos ATRAVÉS das triagens; um erro zera
var combo: int = 0
var niveis_pendentes: int = 0
var triagens_feitas: int = 0
## id do item -> erros nesta partida (repetição espaçada)
var erros_partida: Dictionary = {}
var ultimo_resultado: Dictionary = {}
## XP ganho nas triagens que ainda vai virar gema quando o jogo voltar
var xp_pendente: int = 0
var _xp_triagem: int = 0
## Rodadas de cartas bônus esperando (bueiro consertado durante um level-up)
var _bonus_pendentes: Array[String] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Roda com a árvore pausada: a triagem acontece justamente com o jogo parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	catalogo = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
	Eventos.residuo_destruido.connect(_on_residuo_destruido)
	Eventos.nivel_subiu.connect(_on_nivel_subiu)
	Eventos.triagem_responder.connect(responder)
	Eventos.triagem_pular.connect(pular)
	Eventos.cartas_fechadas.connect(_on_cartas_fechadas)
	Eventos.partida_terminou.connect(_on_partida_terminou)
	Eventos.itens_para_sacola.connect(_on_itens_para_sacola)
	Eventos.carta_bonus_pedida.connect(pedir_carta_bonus)
	Eventos.combo_mudou.emit.call_deferred(combo, Progressao.multiplicador_combo(combo))


func _exit_tree() -> void:
	# Segurança: nunca deixar a próxima cena (Resultado) começar pausada.
	if pausar_jogo and is_inside_tree() and fase != Fase.INATIVA:
		get_tree().paused = false


## Usado pelo bot de simulação para repetir a mesma partida.
func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

static func quantidade_itens(etapa: int) -> int:
	return int(Ondas.valor_da_etapa(CFG.ITENS_POR_TRIAGEM, etapa))


static func tempo_por_item(etapa: int) -> float:
	return float(Ondas.valor_da_etapa(CFG.TEMPO_POR_ITEM_SEG, etapa))


static func e_acerto(item: Dictionary, cor: String) -> bool:
	return cor != "" and cor == str(item.get("cor", ""))


static func e_perfeita(n_acertos: int, total: int) -> bool:
	return total > 0 and n_acertos == total


## ESCOPO §3 item 4: perfeita = 2 rodadas de 3; metade ou mais = 1 de 3; menos = 1 de 2.
static func cartas_do_resultado(n_acertos: int, total: int) -> Dictionary:
	if e_perfeita(n_acertos, total):
		return {"cartas": CFG.CARTAS_NORMAL, "escolhas": CFG.ESCOLHAS_PERFEITA}
	if total > 0 and float(n_acertos) / total >= CFG.FRACAO_CARTAS_NORMAIS:
		return {"cartas": CFG.CARTAS_NORMAL, "escolhas": CFG.ESCOLHAS_NORMAL}
	return {"cartas": CFG.CARTAS_RUIM, "escolhas": CFG.ESCOLHAS_NORMAL}


## XP de um acerto na triagem. Dourado: × MULT_XP_DOURADO (o jackpot).
## Por que o combo NÃO multiplica aqui: ele já multiplica as gemas do combate; multiplicar
## os dois fazia o XP da triagem virar uma bola de neve (level-up a cada poucos segundos).
static func xp_do_acerto(dourado: bool) -> int:
	return CFG.XP_ACERTO_TRIAGEM * CFG_REC.MULT_XP_DOURADO if dourado else CFG.XP_ACERTO_TRIAGEM


## ESCOPO §3 item 8 (repetição espaçada): peso de sorteio do item.
## fracao_partida = 0 no começo, 1 no fim (os ambíguos pesam mais no fim).
static func peso_item(item: Dictionary, erros_na_partida: Dictionary, erros_no_perfil: Dictionary, fracao_partida: float) -> float:
	var id: String = str(item.get("id", ""))
	var peso: float = CFG.PESO_BASE
	peso += CFG.PESO_ERRO_PARTIDA * int(erros_na_partida.get(id, 0))
	peso += CFG.PESO_ERRO_PERFIL * mini(int(erros_no_perfil.get(id, 0)), CFG.MAX_ERROS_PERFIL_CONTADOS)
	peso += CFG.PESO_AMBIGUO_FIM * clampf(fracao_partida, 0.0, 1.0) * maxi(0, int(item.get("ambiguidade", 1)) - 1)
	return peso


## Sorteia "qtd" itens: 1º os dourados da sacola (o jackpot é garantido para quem destruiu),
## depois a sacola por peso, e se faltar completa com os itens já liberados. Nunca o mesmo
## id duas vezes se houver alternativa.
static func sortear_itens(da_sacola: Array[Dictionary], liberados: Array[Dictionary], qtd: int, erros_na_partida: Dictionary, erros_no_perfil: Dictionary, fracao_partida: float, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var escolhidos: Array[Dictionary] = []
	var ids: Dictionary = {}
	for item in da_sacola:
		if escolhidos.size() < qtd and bool(item.get("dourado", false)) and not ids.has(item["id"]):
			escolhidos.append(item)
			ids[item["id"]] = true
	for fonte in [da_sacola, liberados]:
		var candidatos: Array[Dictionary] = _unicos_fora(fonte, ids)
		while escolhidos.size() < qtd and not candidatos.is_empty():
			var i: int = _indice_ponderado(candidatos, erros_na_partida, erros_no_perfil, fracao_partida, rng)
			var item: Dictionary = candidatos.pop_at(i)
			escolhidos.append(item)
			ids[item["id"]] = true
	# Catálogo menor que a triagem (só em teste): aí sim repete
	var todos: Array[Dictionary] = liberados if not liberados.is_empty() else da_sacola
	while escolhidos.size() < qtd and not todos.is_empty():
		escolhidos.append(todos[rng.randi_range(0, todos.size() - 1)])
	return escolhidos


## Um item por id, sem os ids já escolhidos (a 1ª ocorrência fica).
static func _unicos_fora(lista: Array[Dictionary], ja: Dictionary) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var vistos: Dictionary = ja.duplicate()
	for item in lista:
		var id: String = str(item.get("id", ""))
		if not vistos.has(id):
			vistos[id] = true
			saida.append(item)
	return saida


static func _indice_ponderado(candidatos: Array[Dictionary], erros_na_partida: Dictionary, erros_no_perfil: Dictionary, fracao: float, rng: RandomNumberGenerator) -> int:
	var pesos: Array[float] = []
	var total: float = 0.0
	for item in candidatos:
		var p: float = peso_item(item, erros_na_partida, erros_no_perfil, fracao)
		pesos.append(p)
		total += p
	var r: float = rng.randf() * total
	for i in pesos.size():
		r -= pesos[i]
		if r <= 0.0:
			return i
	return pesos.size() - 1


# --- Sacola ---

func _on_residuo_destruido(dados: Dictionary, _pos: Vector2, _origem: String, _xp: int) -> void:
	sacola.append(dados)
	Eventos.sacola_mudou.emit(sacola.size())


## ESCOPO §5 Etapa 2i: o chefe derrotado põe resíduos direto na sacola (vão para a triagem)
func _on_itens_para_sacola(lista: Array) -> void:
	for item in lista:
		sacola.append(item)
	Eventos.sacola_mudou.emit(sacola.size())


# --- Cartas bônus do bueiro (ESCOPO §5 Etapa 2f) ---
# A Triagem já é a dona da pausa do level-up; a rodada bônus usa a mesma pausa para nunca
# abrir duas telas de cartas ao mesmo tempo. Se chegar no meio de um level-up, espera.

func pedir_carta_bonus(origem: String) -> void:
	if is_instance_valid(partida) and not partida.em_andamento:
		return
	_bonus_pendentes.append(origem)
	if fase == Fase.INATIVA:
		_iniciar_bonus()


func _iniciar_bonus() -> void:
	var origem: String = _bonus_pendentes.pop_front()
	fase = Fase.BONUS
	_pausar(true)
	Eventos.cartas_bonus_pedidas.emit(CFG_UP.CARTAS_BONUS, origem)


# --- Fluxo do level-up ---

func _on_nivel_subiu(_nivel: int) -> void:
	# Partida já acabou (ex.: a última gema e o fim do tempo no mesmo quadro): uma triagem
	# agora pausaria o jogo por cima da troca para a tela de resultado.
	if is_instance_valid(partida) and not partida.em_andamento:
		return
	niveis_pendentes += 1
	if fase == Fase.INATIVA:
		iniciar()


func iniciar() -> void:
	var etapa: int = partida.etapa_atual() if is_instance_valid(partida) else 0
	itens = sortear_itens(sacola, Ondas.itens_liberados(catalogo, etapa), quantidade_itens(etapa), erros_partida, Perfil.erros_itens(), _fracao_partida(), _rng)
	sacola.clear()
	Eventos.sacola_mudou.emit(0)
	tempo_limite = tempo_por_item(etapa)
	acertos = 0
	_xp_triagem = 0
	_pausar(true)
	Eventos.triagem_iniciada.emit(itens, tempo_limite, triagens_feitas == 0)
	triagens_feitas += 1
	if itens.is_empty():
		_fechar() # catálogo vazio: vai direto para as cartas
		return
	_mostrar_item(0)


func _mostrar_item(i: int) -> void:
	indice = i
	fase = Fase.ITEM
	tempo_item = 0.0
	Eventos.triagem_item.emit(indice, itens[indice])


## Chamado todo quadro (também com a árvore pausada). Os testes chamam direto.
func avancar(delta: float) -> void:
	match fase:
		Fase.ITEM:
			tempo_item += delta
			if tempo_item >= tempo_limite:
				_registrar("") # tempo esgotado conta como erro
		Fase.FEEDBACK, Fase.RESUMO:
			_tempo_desde_resposta += delta
			tempo_fase -= delta
			if tempo_fase <= 0.0:
				if fase == Fase.FEEDBACK:
					_proximo()
				else:
					_pedir_cartas()


func _process(delta: float) -> void:
	if fase != Fase.INATIVA:
		avancar(delta)


## Resposta da tela ou do bot (Eventos.triagem_responder). Fora da hora é ignorada.
func responder(cor: String) -> void:
	if fase == Fase.ITEM:
		_registrar(cor)


## Pula o balão do erro (ou o resumo), depois de um instante mínimo.
func pular() -> void:
	if (fase == Fase.FEEDBACK or fase == Fase.RESUMO) and _tempo_desde_resposta >= CFG.MIN_ANTES_DE_PULAR_SEG:
		tempo_fase = 0.0


func _registrar(cor: String) -> void:
	var item: Dictionary = itens[indice]
	var acerto: bool = e_acerto(item, cor)
	var dourado: bool = bool(item.get("dourado", false))
	var xp: int = 0
	if acerto:
		combo += 1
		acertos += 1
		xp = xp_do_acerto(dourado)
		_xp_triagem += xp
	else:
		combo = 0
		erros_partida[item["id"]] = int(erros_partida.get(item["id"], 0)) + 1
	Eventos.combo_mudou.emit(combo, Progressao.multiplicador_combo(combo))
	Eventos.triagem_resposta.emit(_montar_registro(item, cor, acerto, xp))
	if acerto and dourado:
		Eventos.dourado_acertado.emit(item, xp)
	fase = Fase.FEEDBACK
	tempo_fase = CFG.PAUSA_APOS_ACERTO_SEG if acerto else CFG.PAUSA_APOS_ERRO_SEG
	_tempo_desde_resposta = 0.0


func _montar_registro(item: Dictionary, cor: String, acerto: bool, xp: int) -> Dictionary:
	return {
		"id": str(item.get("id", "")),
		"nome": str(item.get("nome", "")),
		"cor_certa": str(item.get("cor", "")),
		"cor_respondida": cor if cor != "" else CFG.RESPOSTA_TEMPO_ESGOTADO,
		"acerto": acerto,
		"tempo_esgotado": cor == "",
		"tempo_resposta": tempo_item,
		"decorrido_seg": partida.tempo_decorrido if is_instance_valid(partida) else 0.0,
		"dourado": bool(item.get("dourado", false)),
		"ambiguidade": int(item.get("ambiguidade", 1)),
		"xp": xp,
		"item": item,
	}


func _proximo() -> void:
	if indice + 1 < itens.size():
		_mostrar_item(indice + 1)
	else:
		_fechar()


func _fechar() -> void:
	var total: int = itens.size()
	var perfeita: bool = e_perfeita(acertos, total)
	if perfeita:
		_xp_triagem += CFG.BONUS_XP_TRIAGEM_PERFEITA
	xp_pendente += _xp_triagem
	ultimo_resultado = {"acertos": acertos, "total": total, "perfeita": perfeita, "xp": _xp_triagem}
	ultimo_resultado.merge(cartas_do_resultado(acertos, total))
	fase = Fase.RESUMO
	tempo_fase = CFG.DURACAO_RESUMO_PERFEITA_SEG if perfeita else CFG.DURACAO_RESUMO_SEG
	_tempo_desde_resposta = 0.0
	Eventos.triagem_terminou.emit(ultimo_resultado)


func _pedir_cartas() -> void:
	# A fase muda ANTES do sinal: o Upgrades pode fechar as cartas na hora (nada a oferecer).
	fase = Fase.CARTAS
	Eventos.cartas_pedidas.emit(int(ultimo_resultado["cartas"]), int(ultimo_resultado["escolhas"]))


func _on_cartas_fechadas() -> void:
	if fase == Fase.BONUS:
		# Subiu de nível enquanto escolhia a carta bônus: a triagem vem agora
		if niveis_pendentes > 0:
			iniciar()
		else:
			_concluir()
		return
	if fase != Fase.CARTAS:
		return
	niveis_pendentes = maxi(0, niveis_pendentes - 1)
	if niveis_pendentes > 0:
		iniciar() # subiu vários níveis de uma vez: uma triagem por nível
	else:
		_concluir()


func _concluir() -> void:
	if not _bonus_pendentes.is_empty():
		_iniciar_bonus() # o jogo continua pausado: a carta bônus vem logo depois
		return
	fase = Fase.INATIVA
	_pausar(false)
	if xp_pendente > 0 and is_instance_valid(jogador):
		Eventos.chuva_gemas.emit(xp_pendente, jogador.global_position, CFG.GEMAS_CHUVA_TRIAGEM)
	xp_pendente = 0
	Eventos.levelup_concluido.emit()


## Fim da partida no meio do level-up: larga tudo e nunca deixa a árvore pausada.
func _on_partida_terminou(_vitoria: bool) -> void:
	var estava_ativa: bool = fase != Fase.INATIVA
	fase = Fase.INATIVA
	niveis_pendentes = 0
	_bonus_pendentes.clear()
	if estava_ativa:
		_pausar(false)


func _fracao_partida() -> float:
	if not is_instance_valid(partida) or partida.duracao <= 0.0:
		return 0.0
	return partida.tempo_decorrido / partida.duracao


func _pausar(sim: bool) -> void:
	if pausar_jogo and is_inside_tree():
		get_tree().paused = sim
