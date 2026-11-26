class_name Pausa
extends CanvasLayer
## Pausa com ESC: Continuar / Instruções resumidas / Menu.
## Roda com o jogo pausado (process_mode = ALWAYS na cena) e fica acima do HUD e das cartas.
## Não abre por cima das cartas de level-up: ali o jogo já está pausado por outro motivo e
## o ESC não pode "despausar" no meio da escolha.

## Os testes GUT desligam isto para não pausar a própria árvore de testes
@export var pausar_arvore: bool = true

var aberta: bool = false

@onready var fundo: ColorRect = $Fundo
@onready var botao_continuar: Button = $Centro/Caixa/Continuar
@onready var botao_instrucoes: Button = $Centro/Caixa/Instrucoes
@onready var botao_menu: Button = $Centro/Caixa/Menu
@onready var texto_instrucoes: Label = $Centro/Caixa/TextoInstrucoes


func _ready() -> void:
	visible = false
	texto_instrucoes.visible = false
	fundo.color = Config.JUICE.COR_FUNDO_PAUSA
	botao_continuar.pressed.connect(fechar)
	botao_instrucoes.pressed.connect(func() -> void: texto_instrucoes.visible = not texto_instrucoes.visible)
	botao_menu.pressed.connect(_ir_para_menu)


## Função pura: o que o ESC faz. "abrir", "fechar" ou "ignorar".
## jogo_ja_pausado = a árvore está pausada por OUTRO motivo (cartas de level-up).
static func acao_do_esc(esta_aberta: bool, jogo_ja_pausado: bool) -> String:
	if esta_aberta:
		return "fechar"
	if jogo_ja_pausado:
		return "ignorar"
	return "abrir"


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		alternar()


func alternar() -> void:
	var ja_pausado: bool = pausar_arvore and is_inside_tree() and get_tree().paused
	match acao_do_esc(aberta, ja_pausado):
		"abrir":
			abrir()
		"fechar":
			fechar()


func abrir() -> void:
	aberta = true
	visible = true
	texto_instrucoes.visible = false
	_pausar(true)
	botao_continuar.grab_focus()
	Eventos.pausa_mudou.emit(true)


func fechar() -> void:
	if not aberta:
		return
	aberta = false
	visible = false
	_pausar(false)
	Eventos.pausa_mudou.emit(false)


func _ir_para_menu() -> void:
	aberta = false
	_pausar(false) # o menu nunca pode começar pausado
	get_tree().change_scene_to_file(Config.CENAS.MENU)


func _pausar(sim: bool) -> void:
	if pausar_arvore:
		get_tree().paused = sim
