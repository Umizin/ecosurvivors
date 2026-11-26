class_name Ciclistas
extends Node
## De tempos em tempos, um ciclista atravessa a ciclovia (ESCOPO §5 Etapa 2.6). Só decoração.
## Sorteia quem (um dos 2 desenhos), para que lado, a velocidade e se a campainha toca.
## Os ciclistas entram na camada y-sort de decoração do mapa (grupo "camada_decoracao", criada
## pela ArenaViva): assim passam atrás do letreiro MARICÁ e das árvores. Funciona com o chão novo
## e com o antigo (a ciclovia está no mesmo lugar nos dois).

const AMB = preload("res://scripts/config/ambiente.gd")
const ARENA = preload("res://scripts/config/arena.gd")

var _rng := RandomNumberGenerator.new()
var _espera: float = AMB.PRIMEIRO_CICLISTA_SEG


func _ready() -> void:
	_rng.randomize() # decoração: não entra na semente da simulação


func _process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = _rng.randf_range(AMB.INTERVALO_CICLISTA_MIN_SEG, AMB.INTERVALO_CICLISTA_MAX_SEG)
	var camada: Node = get_tree().get_first_node_in_group(AMB.GRUPO_CAMADA_DECORACAO)
	if camada:
		camada.add_child(criar(_rng))


## Solta o ciclista "indice" (de AMB.CICLISTAS) já no meio da ciclovia, em x (captura de
## tela e depuração). Devolve null no mapa antigo (sem a camada de decoração).
func soltar(indice: int, x: float) -> Ciclista:
	var camada: Node = get_tree().get_first_node_in_group(AMB.GRUPO_CAMADA_DECORACAO)
	if camada == null:
		return null
	var c := Ciclista.new()
	var dir: int = 1 if indice % 2 == 0 else -1
	c.configurar(AMB.CICLISTAS[indice % AMB.CICLISTAS.size()], dir, AMB.VELOCIDADE_CICLISTA_MIN)
	c.position.x = x
	camada.add_child(c)
	return c


## Um ciclista novo, já configurado (sem pai). Separado do _process para o teste.
static func criar(rng: RandomNumberGenerator) -> Ciclista:
	var c := Ciclista.new()
	var tipo: Dictionary = AMB.CICLISTAS[rng.randi_range(0, AMB.CICLISTAS.size() - 1)]
	var dir: int = 1 if rng.randf() < AMB.CHANCE_IR_PARA_LESTE else -1
	c.configurar(tipo, dir, rng.randf_range(AMB.VELOCIDADE_CICLISTA_MIN, AMB.VELOCIDADE_CICLISTA_MAX))
	if rng.randf() < AMB.CHANCE_CAMPAINHA:
		c.x_campainha = rng.randf_range(0.0, ARENA.LARGURA)
	return c
