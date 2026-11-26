class_name Ecopontos
extends Node
## Tampinhas e ecopontos (ESCOPO §5 Etapa 2g). Regras:
## - guarda as TAMPINHAS da partida (Eventos.tampinha_coletada);
## - espalha 3-4 ecopontos no começo; o chefe derrotado deixa 1 GRÁTIS onde caiu;
## - encostar num ecoponto fechado com tampinhas suficientes paga o preço e abre; o preço
##   cresce a cada abertura paga;
## - abriu: Eventos.ecoponto_aberto (o sistema Itens sorteia e entrega o item).
## Que parte do problema treina: nenhuma diretamente; é a recompensa do COMBATE. Por isso
## nenhum item mexe na triagem, e a raridade do item paga melhora com a triagem perfeita.

const CFG = preload("res://scripts/config/mapa.gd")

@export var jogador: Node2D
## Onde os ecopontos ficam (camada do mundo em pixel art)
@export var camada_mapa: Node2D
## Onde os preços flutuantes ficam (camada de tela cheia)
@export var camada_textos: Node2D

var tampinhas: int = 0
## Aberturas PAGAS até agora (decide o preço da próxima)
var aberturas: int = 0
var ecopontos: Array[Ecoponto] = []
## Segundos até surgir um ecoponto novo (conta só com poucos ecopontos pagos fechados)
var tempo_novo_ecoponto: float = CFG.INTERVALO_NOVO_ECOPONTO_SEG
## Item "chave do ecoponto" (ESCOPO §5 Etapa 2.5): chance de abrir um pago sem cobrar
var chance_gratis: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	Eventos.tampinha_coletada.connect(_on_tampinha_coletada)
	Eventos.itens_mudaram.connect(func(_s: Dictionary, bonus: Dictionary) -> void: chance_gratis = float(bonus.get("ecoponto_gratis", 0.0)))
	Eventos.chefe_derrotado.connect(func(_id: String, pos: Vector2) -> void: criar_ecoponto.call_deferred(pos, true))
	if camada_mapa:
		espalhar_iniciais.call_deferred()
	Eventos.tampinhas_mudou.emit.call_deferred(tampinhas, preco_atual())


func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Preço da próxima abertura paga: inicial × crescimento ^ aberturas (arredondado).
static func preco_ecoponto(n_aberturas: int) -> int:
	return int(round(CFG.PRECO_ECOPONTO_INICIAL * pow(CFG.CRESCIMENTO_PRECO_ECOPONTO, n_aberturas)))


static func pode_abrir(n_tampinhas: int, preco: int, e_gratis: bool) -> bool:
	return e_gratis or n_tampinhas >= preco


func preco_atual() -> int:
	return preco_ecoponto(aberturas)


# --- Ecopontos no mapa ---

func espalhar_iniciais() -> void:
	var centro: Vector2 = jogador.global_position if is_instance_valid(jogador) else Vector2(Config.ARENA.LARGURA, Config.ARENA.ALTURA) * 0.5
	var dist_max: float = Vector2(Config.ARENA.LARGURA, Config.ARENA.ALTURA).length()
	for i in _rng.randi_range(CFG.QTD_ECOPONTOS_MIN, CFG.QTD_ECOPONTOS_MAX):
		var ocupados: Array = ecopontos.map(func(e: Ecoponto) -> Vector2: return e.position)
		criar_ecoponto(PontosMapa.ponto_livre(_rng, ocupados, centro, CFG.DISTANCIA_MIN_ECOPONTO_JOGADOR, dist_max), false)


func criar_ecoponto(posicao: Vector2, e_gratis: bool) -> Ecoponto:
	var e := Ecoponto.new()
	e.gratis = e_gratis
	e.position = PontosMapa.dentro_do_mapa(posicao)
	e.preparar(camada_textos)
	camada_mapa.add_child(e)
	ecopontos.append(e)
	_atualizar_precos()
	return e


## Ecopontos pagos ainda fechados no mapa (o grátis do chefe não conta).
func pagos_fechados() -> int:
	return ecopontos.filter(func(e: Ecoponto) -> bool: return is_instance_valid(e) and not e.gratis and e.estado == Ecoponto.Estado.FECHADO).size()


## Reposição (2026-11-25): com poucos ecopontos pagos fechados, conta o tempo e cria um novo
## longe do jogador. Devolve o ecoponto criado (o teste chama direto) ou null.
func repor(delta: float) -> Ecoponto:
	if pagos_fechados() >= CFG.MIN_ECOPONTOS_FECHADOS or camada_mapa == null:
		tempo_novo_ecoponto = CFG.INTERVALO_NOVO_ECOPONTO_SEG
		return null
	tempo_novo_ecoponto -= delta
	if tempo_novo_ecoponto > 0.0:
		return null
	tempo_novo_ecoponto = CFG.INTERVALO_NOVO_ECOPONTO_SEG
	var centro: Vector2 = jogador.global_position if is_instance_valid(jogador) else Config.ARENA.NASCIMENTO
	var ocupados: Array = ecopontos.map(func(e: Ecoponto) -> Vector2: return e.position)
	var dist_max: float = Vector2(Config.ARENA.LARGURA, Config.ARENA.ALTURA).length()
	return criar_ecoponto(PontosMapa.ponto_livre(_rng, ocupados, centro, CFG.DISTANCIA_MIN_ECOPONTO_JOGADOR, dist_max), false)


func _physics_process(delta: float) -> void:
	repor(delta)
	if not is_instance_valid(jogador):
		return
	var raio2: float = CFG.RAIO_ECOPONTO * CFG.RAIO_ECOPONTO
	for e in ecopontos:
		if e.estado == Ecoponto.Estado.FECHADO and e.position.distance_squared_to(jogador.global_position) <= raio2:
			tentar_abrir(e)


## Encostou: paga (se não é grátis) e abre. Sem tampinhas suficientes, nada acontece
## (o preço vermelho já avisa).
func tentar_abrir(e: Ecoponto) -> bool:
	var preco: int = preco_atual()
	if e.estado != Ecoponto.Estado.FECHADO or not pode_abrir(tampinhas, preco, e.gratis):
		return false
	if not e.gratis:
		# Chave do ecoponto: às vezes abre sem cobrar (e o preço não sobe). Só depois de o
		# jogador juntar as tampinhas: a chave não abre ecoponto "de graça" sem esforço.
		if Coleta.rolar(chance_gratis, _rng):
			Eventos.item_ativou.emit("chave_ecoponto", e.position)
		else:
			tampinhas -= preco
			aberturas += 1
	e.abrir()
	Eventos.ecoponto_aberto.emit(e.position, e.gratis)
	Eventos.tampinhas_mudou.emit(tampinhas, preco_atual())
	_atualizar_precos()
	return true


func _on_tampinha_coletada(valor: int) -> void:
	tampinhas += valor
	Eventos.tampinhas_mudou.emit(tampinhas, preco_atual())
	_atualizar_precos()


## Preço em cima de cada ecoponto fechado (amarelo = dá para pagar, vermelho = falta).
func _atualizar_precos() -> void:
	var preco: int = preco_atual()
	for e in ecopontos:
		if e.gratis:
			e.mostrar_preco(CFG.TEXTO_GRATIS, true)
		else:
			e.mostrar_preco("%d tampinhas" % preco, tampinhas >= preco)
