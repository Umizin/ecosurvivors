class_name Progressao
extends Node
## Gemas de XP e nível (ESCOPO §3 itens 2, 3 e 6).
## Fluxo: item destruído no combate -> gema_solta (valor = XP do item × multiplicador do
## COMBO DE TRIAGEM) -> o ímã puxa -> gema_coletada -> soma XP -> nivel_subiu (a Triagem
## abre a triagem relâmpago e depois as cartas).
## O combo é contado pela Triagem (acertos seguidos na triagem); aqui ele só multiplica o
## XP das gemas do combate até a próxima triagem. Assim separar certo deixa o combate
## mais rápido de evoluir (ESCOPO §3 item 6).

const CFG = preload("res://scripts/config/progressao.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")

var xp: int = 0
var nivel: int = 1
## Combo de triagem atual (espelho do que a Triagem avisa em Eventos.combo_mudou)
var combo: int = 0
## Loja (melhoria "xp"): multiplica o XP das gemas que encostam. 1.0 = sem bônus.
var mult_xp: float = 1.0
## Parte do mult_xp que vem da loja (o relógio dos ecopontos soma por cima)
var _xp_loja: float = 0.0
## Item "peneira" (ESCOPO §5 Etapa 2.5): chance de o monstrinho soltar uma 2ª gema igual
var chance_gema_extra: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	Eventos.residuo_destruido.connect(_on_residuo_destruido)
	Eventos.combo_mudou.connect(_on_combo_mudou)
	Eventos.gema_coletada.connect(_on_gema_coletada)
	_rng.randomize()
	_xp_loja = float(Perfil.bonus_partida().get("xp", 0.0))
	mult_xp = 1.0 + _xp_loja
	Eventos.itens_mudaram.connect(_on_itens_mudaram)
	Eventos.xp_mudou.emit.call_deferred(xp, xp_para_proximo_nivel(nivel), nivel)


# --- Funções puras (testadas no GUT) ---

## x1 até o 1º degrau de acertos seguidos, x2 no 1º degrau, x3 no 2º... até o teto.
@warning_ignore("integer_division") # a divisão inteira é proposital: degraus de N em N
static func multiplicador_combo(acertos_seguidos: int) -> int:
	return mini(1 + maxi(0, acertos_seguidos) / CFG.ACERTOS_POR_DEGRAU_COMBO, CFG.MULT_COMBO_MAX)


## ESCOPO §3 item 6: valor da gema = XP do item × multiplicador do combo de triagem.
static func valor_gema(xp_item: int, acertos_seguidos: int) -> int:
	return xp_item * multiplicador_combo(acertos_seguidos)


## XP necessário para sair do "nivel_atual" para o próximo (cresce a cada nível).
static func xp_para_proximo_nivel(nivel_atual: int) -> int:
	return int(round(CFG.XP_PRIMEIRO_NIVEL * pow(CFG.CRESCIMENTO_XP_NIVEL, nivel_atual - 1)))


## Bônus permanente da loja aplicado na entrada (arredondado, nunca menos que o valor da gema)
static func xp_com_bonus(valor: int, multiplicador: float) -> int:
	return maxi(valor, int(round(valor * multiplicador)))


# --- Reação aos sinais ---

func definir_semente(semente: int) -> void:
	_rng.seed = semente


func _on_residuo_destruido(_dados: Dictionary, posicao: Vector2, _origem: String, xp_item: int) -> void:
	Eventos.gema_solta.emit(valor_gema(xp_item, combo), posicao)
	if Coleta.rolar(chance_gema_extra, _rng):
		Eventos.gema_solta.emit(valor_gema(xp_item, combo), posicao + CFG_ITENS.PENEIRA_DESLOCAMENTO)


## Itens: relógio (+XP, soma com a loja) e peneira (gema extra).
func _on_itens_mudaram(_stacks: Dictionary, bonus: Dictionary) -> void:
	mult_xp = 1.0 + _xp_loja + float(bonus.get("xp", 0.0))
	chance_gema_extra = float(bonus.get("gema_extra", 0.0))


func _on_combo_mudou(novo: int, _mult: int) -> void:
	combo = novo


func _on_gema_coletada(valor: int) -> void:
	somar_xp(xp_com_bonus(valor, mult_xp))


## O XP só conta quando a gema encosta no jogador (é preciso ir buscar).
func somar_xp(ganho: int) -> void:
	xp += ganho
	while xp >= xp_para_proximo_nivel(nivel):
		xp -= xp_para_proximo_nivel(nivel)
		nivel += 1
		Eventos.nivel_subiu.emit(nivel)
	Eventos.xp_mudou.emit(xp, xp_para_proximo_nivel(nivel), nivel)
