extends Control
## Tela principal (remodelada em 2026-11-25). Botões: Jogar (vai para a seleção de
## personagem e pet), Loja, Álbum, Instruções, Opções (volume) e Sair.
## O cenário animado mora em cenario_menu.gd e desfile_menu.gd; este script só cuida dos
## botões, das informações (moedas e álbum) e da transição (fade) ao sair.
## O seletor "<" / ">" de personagem saiu daqui: a tela de seleção já faz isso.

const CFG = preload("res://scripts/config/menu.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")
## Destino especial: fechar o jogo em vez de trocar de cena
const DESTINO_SAIR := "sair"

## false no teste: o menu decide o destino, mas não troca a cena da árvore do GUT
@export var troca_de_cena_ativa: bool = true
## Para onde o menu está indo ("" = ainda no menu). Também impede clique duplo na saída.
var destino: String = ""

@onready var botoes: VBoxContainer = $Botoes
@onready var botao_jogar: Button = $Botoes/Jogar
@onready var botao_loja: Button = $Botoes/Loja
@onready var botao_album: Button = $Botoes/Album
@onready var botao_instrucoes: Button = $Botoes/Instrucoes
@onready var botao_opcoes: Button = $Botoes/Opcoes
@onready var botao_sair: Button = $Botoes/Sair
@onready var painel_opcoes: PanelContainer = $PainelOpcoes
@onready var botao_fechar_opcoes: Button = $PainelOpcoes/Caixa/Fechar
@onready var controle_volume: HBoxContainer = $PainelOpcoes/Caixa/Volume
@onready var icone_moeda: TextureRect = $Info/Moedas/Icone
@onready var rotulo_moedas: Label = $Info/Moedas/Valor
@onready var rotulo_album: Label = $Info/Album
@onready var cortina: ColorRect = $Cortina


func _ready() -> void:
	Engine.time_scale = 1.0 # segurança: nunca voltar ao menu com a pausa de impacto ativa
	get_tree().paused = false
	Audio.tocar_musica(Audio.CFG.MUSICA_MENU)
	_montar_layout()
	_ligar_botoes()
	_mostrar_info()
	painel_opcoes.visible = false
	_fade_entrada()
	botao_jogar.grab_focus() # permite jogar só com o teclado/controle (Enter / A)


## Botão -> cena de destino. Um lugar só (o teste confere este mapa).
func destinos() -> Dictionary:
	return {
		botao_jogar: Config.CENAS.SELECAO,
		botao_loja: Config.CENAS.LOJA,
		botao_album: Config.CENAS.ALBUM,
		botao_instrucoes: Config.CENAS.INSTRUCOES,
		botao_sair: DESTINO_SAIR,
	}


## Tamanhos e fontes vêm do config (nada de número só no Inspector).
func _montar_layout() -> void:
	botoes.add_theme_constant_override("separation", CFG.ESPACO_BOTOES)
	for botao in botoes.get_children():
		if botao is Button:
			botao.custom_minimum_size = Vector2(CFG.LARGURA_BOTAO, CFG.ALTURA_BOTAO)
			botao.add_theme_font_size_override("font_size", CFG.FONTE_BOTAO)
	# Coluna encostada à direita (cresce para a esquerda e para cima/baixo a partir do meio)
	botoes.offset_right = -CFG.MARGEM_DIREITA_BOTOES
	botoes.offset_left = -CFG.MARGEM_DIREITA_BOTOES - CFG.LARGURA_BOTAO
	$Info.position = Vector2(CFG.MARGEM_INFO, CFG.MARGEM_INFO)
	icone_moeda.custom_minimum_size = Vector2.ONE * CFG.TAMANHO_ICONE_MOEDA
	for rotulo in [rotulo_moedas, rotulo_album, $PainelOpcoes/Caixa/Titulo]:
		(rotulo as Label).add_theme_font_size_override("font_size", CFG.FONTE_INFO)
		(rotulo as Label).add_theme_color_override("font_color", CFG.COR_INFO)
		(rotulo as Label).add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
		(rotulo as Label).add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)


func _ligar_botoes() -> void:
	var mapa: Dictionary = destinos()
	for botao in mapa:
		(botao as Button).pressed.connect(ir_para.bind(str(mapa[botao])))
	botao_opcoes.pressed.connect(abrir_opcoes)
	botao_fechar_opcoes.pressed.connect(fechar_opcoes)
	for botao in botoes.get_children():
		if botao is Button:
			_ligar_hover(botao)


## Hover e foco aumentam um pouco o botão (o som de hover/clique é automático no Audio).
## O foco também aumenta: quem navega no teclado/controle vê onde está.
func _ligar_hover(botao: Button) -> void:
	botao.resized.connect(func() -> void: botao.pivot_offset = botao.size * 0.5)
	var crescer := _escalar.bind(botao, CFG.ESCALA_HOVER)
	var voltar := func() -> void:
		# Só encolhe se não estiver nem com o mouse em cima nem com o foco
		if not botao.has_focus() and not botao.is_hovered():
			_escalar(botao, 1.0)
	botao.mouse_entered.connect(crescer)
	botao.focus_entered.connect(crescer)
	botao.mouse_exited.connect(voltar)
	botao.focus_exited.connect(voltar)


func _escalar(botao: Button, alvo: float) -> void:
	var t := botao.create_tween()
	t.tween_property(botao, "scale", Vector2.ONE * alvo, CFG.DURACAO_HOVER_SEG)


func _mostrar_info() -> void:
	icone_moeda.texture = ARTE.textura(ARTE.preferir(ARTE.MOEDA_PIXELLAB, ARTE.MOEDA))
	icone_moeda.visible = icone_moeda.texture != null
	rotulo_moedas.text = "%d moedas" % Perfil.moedas()
	var catalogo: Array[Dictionary] = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
	rotulo_album.text = texto_album(Album.contar(Perfil.dados, catalogo), catalogo.size())


## "Álbum 17/26" (função pura)
static func texto_album(tem: int, total: int) -> String:
	return "Álbum %d/%d" % [tem, total]


func abrir_opcoes() -> void:
	painel_opcoes.visible = true
	# O foco vai para o 1º controle do volume (teclado/controle continuam funcionando)
	for filho in controle_volume.get_children():
		if filho is Control and (filho as Control).focus_mode != Control.FOCUS_NONE:
			(filho as Control).grab_focus()
			return
	botao_fechar_opcoes.grab_focus()


func fechar_opcoes() -> void:
	painel_opcoes.visible = false
	botao_opcoes.grab_focus()


func _unhandled_input(evento: InputEvent) -> void:
	if painel_opcoes.visible and evento.is_action_pressed("ui_cancel"):
		fechar_opcoes()
		get_viewport().set_input_as_handled()


func _fade_entrada() -> void:
	cortina.color = CFG.COR_FADE
	cortina.modulate.a = 1.0
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := create_tween()
	t.tween_property(cortina, "modulate:a", 0.0, CFG.DURACAO_FADE_ENTRADA_SEG)


## Escurece a tela e só então troca de cena (ou fecha o jogo).
func ir_para(caminho: String) -> void:
	if destino != "":
		return
	destino = caminho
	# A cortina passa a segurar o mouse: nada mais é clicado durante o fade
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(cortina, "modulate:a", 1.0, CFG.DURACAO_FADE_SAIDA_SEG)
	t.tween_callback(_concluir_saida)


func _concluir_saida() -> void:
	if not troca_de_cena_ativa:
		return
	if destino == DESTINO_SAIR:
		get_tree().quit()
	else:
		get_tree().change_scene_to_file(destino)
