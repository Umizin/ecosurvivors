class_name Bueiros
extends Node
## Bueiro entupido (ESCOPO §5 Etapa 2f). Regras:
## - a cada 60-75 s (o 1º mais cedo) surge um bueiro num ponto livre da areia, no máximo 1;
## - o jogador fica DENTRO do círculo por 3 s para consertar (a horda continua vindo);
##   sair do círculo PAUSA a carga (não zera);
## - consertado: Eventos.carta_bonus_pedida("bueiro"): a Triagem, dona da pausa, abre 1
##   rodada de 3 cartas SEM triagem, com raridade puxada para as altas.
## Que parte do problema treina: nenhuma diretamente (é risco × recompensa no combate).
## Por isso vale pouco: ~4 cartas por partida contra ~20 vindas da triagem, e nenhuma
## carta faz a triagem pelo jogador.

const CFG = preload("res://scripts/config/mapa.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")

@export var jogador: Node2D
@export var camada_mapa: Node2D
## Para não pôr o bueiro em cima de um ecoponto
@export var ecopontos: Ecopontos

var bueiro_atual: Bueiro = null
## Segundos até o próximo bueiro surgir (conta só sem bueiro ativo)
var tempo_ate_proximo: float = CFG.PRIMEIRO_BUEIRO_SEG
var consertados: int = 0
## Item "chave de grifo" (ESCOPO §5 Etapa 2.5): fração a mais na velocidade da carga
var bonus_carga: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	Eventos.itens_mudaram.connect(func(_s: Dictionary, bonus: Dictionary) -> void: bonus_carga = float(bonus.get("bueiro", 0.0)))


## Saiu da partida (menu, resultado) no meio da carga: o som de carga não pode continuar.
func _exit_tree() -> void:
	Eventos.bueiro_carga_mudou.emit(false)


func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Avança a carga: dentro do círculo soma delta / tempo total; fora, PAUSA (não zera).
static func avancar_carga(progresso: float, dentro: bool, delta: float, tempo_total: float = CFG.TEMPO_CARGA_BUEIRO_SEG) -> float:
	if not dentro or tempo_total <= 0.0:
		return progresso
	return minf(1.0, progresso + delta / tempo_total)


static func esta_dentro(posicao_jogador: Vector2, centro: Vector2) -> bool:
	return posicao_jogador.distance_to(centro) <= CFG.RAIO_BUEIRO


# --- Laço ---

func _physics_process(delta: float) -> void:
	avancar(delta)


## Chamado todo passo de física (os testes chamam direto).
func avancar(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	if bueiro_atual == null or bueiro_atual.consertado:
		tempo_ate_proximo -= delta
		if tempo_ate_proximo <= 0.0:
			surgir()
		return
	var dentro: bool = esta_dentro(jogador.global_position, bueiro_atual.position)
	if dentro != bueiro_atual.carregando:
		Eventos.bueiro_carga_mudou.emit(dentro)
	# Chave de grifo: +25% de velocidade = o tempo total dividido por 1,25
	var tempo_total: float = CFG.TEMPO_CARGA_BUEIRO_SEG / (1.0 + bonus_carga)
	bueiro_atual.atualizar(avancar_carga(bueiro_atual.progresso, dentro, delta, tempo_total), dentro)
	if bueiro_atual.progresso >= 1.0:
		_consertar()


func surgir(posicao: Variant = null) -> Bueiro:
	tempo_ate_proximo = _rng.randf_range(CFG.INTERVALO_BUEIRO_MIN_SEG, CFG.INTERVALO_BUEIRO_MAX_SEG)
	var ocupados: Array = []
	if is_instance_valid(ecopontos):
		ocupados = ecopontos.ecopontos.map(func(e: Ecoponto) -> Vector2: return e.position)
	var p: Vector2 = posicao if posicao is Vector2 else PontosMapa.ponto_livre(_rng, ocupados, jogador.global_position, CFG.DISTANCIA_MIN_BUEIRO_JOGADOR, CFG.DISTANCIA_MAX_BUEIRO_JOGADOR)
	bueiro_atual = Bueiro.new()
	bueiro_atual.position = p
	camada_mapa.add_child(bueiro_atual)
	Eventos.bueiro_surgiu.emit(p)
	return bueiro_atual


func _consertar() -> void:
	consertados += 1
	Eventos.bueiro_carga_mudou.emit(false)
	bueiro_atual.consertar()
	var pos: Vector2 = bueiro_atual.position
	# O nó some sozinho em 2 s; o próximo bueiro já pode ser sorteado
	bueiro_atual = null
	Eventos.bueiro_consertado.emit(pos)
	Eventos.carta_bonus_pedida.emit(qualidade_bonus(bonus_carga))


## Com a chave de grifo, a carta do bueiro usa pesos melhores (config/upgrades.gd).
static func qualidade_bonus(bonus: float) -> String:
	return CFG_ITENS.QUALIDADE_BUEIRO_GRIFO if bonus > 0.0 else "bueiro"
