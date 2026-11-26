class_name Ondas
extends Node
## Cria os resíduos ao redor do jogador e controla a curva de dificuldade (ESCOPO §4).
## Canal de fluxo: os materiais entram um de cada vez, para o jogador aprender
## cada cor antes da próxima (e o pico com itens ambíguos fica no fim).
##
## MARÉS POR MATERIAL (ESCOPO §3 item 1): a partida é uma sequência de marés de ~15 s.
## Cada maré tem um material DOMINANTE (a maioria dos itens) e alguns INTRUSOS de outros
## materiais já liberados. Na última etapa a maré é MISTURADA (sem dominante).
## Por que as marés ficaram no ciclo sem cor: elas dão ritmo ao combate e decidem O QUE
## enche a sacola (e portanto o que cai na triagem): a maré de plástico treina plástico.

const CFG = preload("res://scripts/config/ondas.gd")
const CFG_ARENA = preload("res://scripts/config/arena.gd")
const CFG_PARTIDA = preload("res://scripts/config/partida.gd")
const CORES = preload("res://scripts/config/cores.gd")
const CFG_RECOMPENSAS = preload("res://scripts/config/recompensas.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")

@export var residuo_cena: PackedScene
@export var camada_residuos: Node2D
@export var jogador: Node2D
@export var partida: Partida

var catalogo: Array[Dictionary] = []
## Maré em andamento: {indice, dominante ("" na misturada), misturada, etapa, inicio_seg, fim_seg}
var mare_atual: Dictionary = {}
## Materiais que já foram dominantes (garante que todo material liberado tenha a sua maré)
var _ja_dominantes: Array[String] = []
var _tempo_desde_spawn: float = 0.0
var _rng := RandomNumberGenerator.new()
## O intruso dourado vivo agora (no máximo 1, ESCOPO §3 item 7)
var _dourado_vivo: Residuo = null


func _ready() -> void:
	_rng.randomize()
	catalogo = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
	Eventos.chefe_invocou.connect(invocar)
	# Chuva de lixo da Ilha: cada lixo que cai vira 1 monstrinho bem no ponto
	Eventos.lixo_caiu.connect(func(p: Vector2) -> void: invocar(p, 1, 0.0))


## Usado pelo bot de simulação para repetir a mesma partida (mesma semente = mesmas marés).
func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Cores liberadas até a etapa (acumulativo): etapa 0 = azul+vermelho, 1 = +amarelo...
static func cores_liberadas(etapa: int) -> Array[String]:
	var cores: Array[String] = []
	var ultima: int = clampi(etapa, 0, CFG.CORES_NOVAS_POR_ETAPA.size() - 1)
	for i in ultima + 1:
		for cor in CFG.CORES_NOVAS_POR_ETAPA[i]:
			cores.append(cor)
	return cores


## Um item entra quando a COR dele já foi liberada E o "minuto" do catálogo já chegou.
## O campo "minuto" segura os itens ambíguos para o fim, mesmo que a cor já exista.
static func item_liberado(item: Dictionary, etapa: int) -> bool:
	return cores_liberadas(etapa).has(str(item.get("cor", ""))) and int(item.get("minuto", 0)) <= etapa


static func itens_liberados(lista: Array[Dictionary], etapa: int) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for item in lista:
		if item_liberado(item, etapa):
			saida.append(item)
	return saida


## Lê o valor da etapa num array de config, sem estourar o índice.
static func valor_da_etapa(valores: Array, etapa: int) -> Variant:
	return valores[clampi(etapa, 0, valores.size() - 1)]


static func velocidade_residuo(etapa: int) -> float:
	return CFG.VELOCIDADE_RESIDUO_BASE * float(valor_da_etapa(CFG.MULT_VELOCIDADE, etapa))


## Golpes para destruir um item nascido nesta etapa (resistência).
static func resistencia_da_etapa(etapa: int) -> int:
	return int(valor_da_etapa(CFG.RESISTENCIA_POR_ETAPA, etapa))


# --- Marés (funções puras) ---

## Duração de uma maré. No modo de teste curto as marés encolhem junto com a partida,
## para continuarem 4 por etapa.
static func duracao_mare(duracao_total: float) -> float:
	return CFG.DURACAO_MARE_SEG * duracao_total / CFG_PARTIDA.DURACAO_PARTIDA_SEG


static func indice_mare(decorrido: float, dur_mare: float) -> int:
	if dur_mare <= 0.0:
		return 0
	return maxi(0, int(floor(decorrido / dur_mare)))


## Os primeiros segundos de cada maré não têm spawn (respiro para ler o aviso).
static func em_pausa_de_mare(decorrido: float, dur_mare: float) -> bool:
	if dur_mare <= 0.0:
		return false
	var pausa: float = CFG.PAUSA_ENTRE_MARES_SEG * dur_mare / CFG.DURACAO_MARE_SEG
	return fposmod(decorrido, dur_mare) < pausa


static func e_etapa_misturada(etapa: int) -> bool:
	return etapa >= CFG.ETAPA_MARE_MISTURADA


static func fracao_intrusos(etapa: int) -> float:
	return float(valor_da_etapa(CFG.FRACAO_INTRUSOS, etapa))


## Cores que têm pelo menos um item disponível, na ordem das teclas.
static func cores_com_itens(disponiveis: Array[Dictionary]) -> Array[String]:
	var cores: Array[String] = []
	for cor in CORES.ORDEM:
		for item in disponiveis:
			if str(item.get("cor", "")) == cor:
				cores.append(cor)
				break
	return cores


## Material dominante da próxima maré.
## 1º) material liberado que ainda não teve maré (quando o metal entra, a 1ª maré do
##     minuto é de metal: o material novo ganha atenção total, canal de fluxo);
## 2º) senão, sorteio entre os liberados, sem repetir a maré anterior.
static func escolher_dominante(disponiveis: Array[Dictionary], anterior: String, ja_dominantes: Array[String], rng: RandomNumberGenerator) -> String:
	var cores: Array[String] = cores_com_itens(disponiveis)
	if cores.is_empty():
		return ""
	for cor in cores:
		if not ja_dominantes.has(cor) and cor != anterior:
			return cor
	var candidatas: Array[String] = cores.duplicate()
	if candidatas.size() > 1:
		candidatas.erase(anterior)
	return candidatas[rng.randi_range(0, candidatas.size() - 1)]


## Sorteia o próximo item. Maré com dominante: (1 - fração) do material dominante, o resto
## intrusos de outros materiais liberados. Maré misturada (dominante ""): todos os liberados,
## com peso extra para os itens ambíguos/rejeito que só entram no fim.
static func sortear_item(disponiveis: Array[Dictionary], dominante: String, fracao: float, rng: RandomNumberGenerator) -> Dictionary:
	if disponiveis.is_empty():
		return {}
	var principal: Array[Dictionary] = []
	var extra: Array[Dictionary] = []
	var chance_extra: float = fracao
	if dominante == "":
		chance_extra = CFG.FRACAO_AMBIGUOS_MARE_MISTURADA
		principal = disponiveis
		for item in disponiveis:
			if int(item.get("minuto", 0)) >= CFG.ETAPA_MARE_MISTURADA:
				extra.append(item)
	else:
		for item in disponiveis:
			if str(item.get("cor", "")) == dominante:
				principal.append(item)
			else:
				extra.append(item)
	if principal.is_empty():
		principal = disponiveis
	var lista: Array[Dictionary] = principal
	if not extra.is_empty() and rng.randf() < chance_extra:
		lista = extra
	return lista[rng.randi_range(0, lista.size() - 1)]


## Texto grande do aviso. Só o MATERIAL: nunca a cor nem o ícone da lixeira.
static func texto_aviso(dominante: String) -> String:
	if dominante == "":
		return CFG.TEXTO_MARE_MISTURADA
	return str(CFG.TEXTO_MARE.get(dominante, CFG.TEXTO_MARE_MISTURADA))


static func subtitulo_aviso(dominante: String) -> String:
	return CFG.SUBTITULO_MARE_MISTURADA if dominante == "" else CFG.SUBTITULO_MARE


static func nome_curto_mare(dominante: String) -> String:
	if dominante == "":
		return CFG.NOME_CURTO_MARE_MISTURADA
	return str(CFG.NOME_CURTO_MARE.get(dominante, dominante))


# --- Intruso dourado (ESCOPO §3 item 7) ---

## Só um INTRUSO (cor diferente da dominante) pode nascer dourado; nunca na maré misturada
## (dominante "") e nunca com outro dourado vivo. Aí sorteia a chance.
static func deve_nascer_dourado(cor_item: String, dominante: String, dourados_vivos: int, rng: RandomNumberGenerator) -> bool:
	if dominante == "" or cor_item == dominante:
		return false
	if dourados_vivos >= CFG_RECOMPENSAS.MAX_DOURADOS_VIVOS:
		return false
	return rng.randf() < CFG_RECOMPENSAS.CHANCE_INTRUSO_DOURADO


func dourados_vivos() -> int:
	if is_instance_valid(_dourado_vivo) and _dourado_vivo.dourado and _dourado_vivo.pode_ser_coletado():
		return 1
	return 0


# --- Spawn ---

func _process(delta: float) -> void:
	if partida == null or not partida.em_andamento:
		return
	var decorrido: float = partida.tempo_decorrido
	var dur: float = duracao_mare(partida.duracao)
	_atualizar_mare(decorrido, dur)
	if em_pausa_de_mare(decorrido, dur):
		_tempo_desde_spawn = 0.0
		return
	var etapa: int = int(mare_atual["etapa"])
	_tempo_desde_spawn += delta
	if _tempo_desde_spawn < float(valor_da_etapa(CFG.INTERVALO_SPAWN_SEG, etapa)):
		return
	_tempo_desde_spawn = 0.0
	var disponiveis: Array[Dictionary] = itens_liberados(catalogo, etapa)
	for i in int(valor_da_etapa(CFG.QTD_POR_SPAWN, etapa)):
		if camada_residuos.get_child_count() >= CFG.MAX_RESIDUOS_VIVOS:
			return
		var item: Dictionary = sortear_item(disponiveis, str(mare_atual["dominante"]), fracao_intrusos(etapa), _rng)
		if item.is_empty():
			return
		_criar_residuo(item, etapa)


## Começa uma maré nova quando o relógio passa do limite (e avisa HUD e Telemetria).
func _atualizar_mare(decorrido: float, dur: float) -> void:
	var indice: int = indice_mare(decorrido, dur)
	if not mare_atual.is_empty() and int(mare_atual["indice"]) == indice:
		return
	var etapa: int = partida.etapa_atual()
	var dominante: String = ""
	if not e_etapa_misturada(etapa):
		var anterior: String = str(mare_atual.get("dominante", ""))
		dominante = escolher_dominante(itens_liberados(catalogo, etapa), anterior, _ja_dominantes, _rng)
		if dominante != "" and not _ja_dominantes.has(dominante):
			_ja_dominantes.append(dominante)
	mare_atual = {
		"indice": indice,
		"dominante": dominante,
		"misturada": dominante == "",
		"etapa": etapa,
		"inicio_seg": indice * dur,
		"fim_seg": minf((indice + 1) * dur, partida.duracao),
	}
	Eventos.mare_mudou.emit(mare_atual)


func _criar_residuo(dados: Dictionary, etapa: int) -> void:
	var dominante: String = str(mare_atual.get("dominante", ""))
	var dourado: bool = deve_nascer_dourado(str(dados.get("cor", "")), dominante, dourados_vivos(), _rng)
	var residuo: Residuo = residuo_cena.instantiate()
	residuo.configurar(dados, velocidade_residuo(etapa), jogador, resistencia_da_etapa(etapa), dourado)
	residuo.position = _ponto_de_spawn()
	camada_residuos.add_child(residuo)
	if dourado:
		_dourado_vivo = residuo
		Eventos.dourado_apareceu.emit(dados)


## ESCOPO §5 Etapa 2i: a Ilha de Lixo solta uma onda de monstrinhos em volta dela. Os
## itens seguem a maré atual (o que enche a sacola continua sendo o material da maré).
func invocar(posicao: Vector2, qtd: int, raio: float = CFG_CHEFES.RAIO_INVOCACAO) -> void:
	if partida == null or not partida.em_andamento or mare_atual.is_empty():
		return
	var etapa: int = int(mare_atual["etapa"])
	var disponiveis: Array[Dictionary] = itens_liberados(catalogo, etapa)
	for i in qtd:
		if camada_residuos.get_child_count() >= CFG.MAX_RESIDUOS_VIVOS:
			return
		var item: Dictionary = sortear_item(disponiveis, str(mare_atual["dominante"]), fracao_intrusos(etapa), _rng)
		if item.is_empty():
			return
		var residuo: Residuo = residuo_cena.instantiate()
		residuo.configurar(item, velocidade_residuo(etapa), jogador, resistencia_da_etapa(etapa))
		residuo.position = _dentro_da_areia(posicao + Vector2.from_angle(TAU * i / qtd) * raio)
		camada_residuos.add_child(residuo)


## Ponto num círculo ao redor do jogador (fora da tela), puxado para dentro da areia.
func _ponto_de_spawn() -> Vector2:
	var centro: Vector2 = jogador.global_position
	var ponto: Vector2 = centro
	for tentativa in CFG.TENTATIVAS_SPAWN:
		var angulo: float = _rng.randf_range(0.0, TAU)
		ponto = _dentro_da_areia(centro + Vector2.from_angle(angulo) * CFG.DISTANCIA_SPAWN)
		if ponto.distance_to(centro) >= CFG.DISTANCIA_SPAWN * CFG.FRACAO_DISTANCIA_MINIMA:
			return ponto
	return ponto


static func _dentro_da_areia(p: Vector2) -> Vector2:
	return CFG_ARENA.limitar_jogavel(p)
