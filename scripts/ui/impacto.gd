class_name Impacto
extends Node
## Pausa de impacto (hit-stop) e tremor de tela quando a EVOLUÇÃO de arma entra em jogo
## (ESCOPO §5 Etapa 1.5). A evolução é escolhida nas cartas (jogo pausado): o impacto vem
## quando o jogo volta. Os outros momentos fortes (combo, dourado) agora acontecem na
## triagem, que tem o próprio juice (scripts/ui/tela_triagem.gd).
##
## Como funciona o hit-stop: Engine.time_scale fica quase zero por ~50 ms. O temporizador
## que devolve o tempo IGNORA a escala (último parâmetro de create_timer), senão ele também
## andaria em câmera lenta. O _exit_tree garante que a próxima cena nunca começa com o
## tempo parado.

const JUICE = preload("res://scripts/config/juice.gd")

@export var jogador: Jogador

var _evolucao_pendente: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Eventos.upgrade_aplicado.connect(_on_upgrade_aplicado)
	Eventos.levelup_concluido.connect(_on_levelup_concluido)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _on_upgrade_aplicado(carta: Dictionary) -> void:
	# A fusão (ESCOPO §5 Etapa 2d) treme e congela igual à evolução
	if carta.get("tipo", "") in ["evolucao", "fusao"]:
		_evolucao_pendente = true


func _on_levelup_concluido() -> void:
	if not _evolucao_pendente:
		return
	_evolucao_pendente = false
	if is_instance_valid(jogador):
		jogador.tremer(JUICE.TREMOR_EVOLUCAO_PIXELS, JUICE.TREMOR_EVOLUCAO_SEG)
	hit_stop(JUICE.HIT_STOP_EVOLUCAO_SEG)


func hit_stop(duracao: float) -> void:
	Engine.time_scale = JUICE.HIT_STOP_ESCALA_TEMPO
	# create_timer(tempo, roda_pausado, na_fisica, IGNORA_ESCALA_DE_TEMPO)
	get_tree().create_timer(duracao, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)
