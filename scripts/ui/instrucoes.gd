extends Control
## Tela de instruções: o jogo precisa ser jogável sem ajuda do grupo (ESCOPO §5).
## Curta e com ícones (ciclo de 2026-11-22): 4 passos em cartões + as 6 lixeiras na ordem
## das teclas (LegendaCores, gerada de config/cores.gd).

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
## Cada passo: ícones (caminhos de arte) e o texto curto
const PASSOS: Array[Dictionary] = [
	{"icones": [CFG_META.PASTA_PERSONAGENS + "gari_retrato.png"], "texto": "Ande (WASD ou setas)\ne sobreviva 5 minutos."},
	{"icones": [ARTE.PASTA_ICONES + "jato.png"], "texto": "Suas armas atacam sozinhas.\nO lixo destruído vai para a SACOLA."},
	{"icones": [ARTE.PASTA_RESIDUOS + "garrafa_pet.png", ARTE.PASTA_LIXEIRAS + "lixeira_vermelho.png"], "texto": "Subiu de nível? TRIAGEM!\nAperte a lixeira certa: 1 a 6."},
	{"icones": [ARTE.PASTA_UI + "carta_epica.png"], "texto": "Acertou: cartas melhores.\nErrou: a Poluição sobe."},
]
const LARGURA_PASSO: float = 250.0
const ALTURA_ICONE: float = 72.0
const FONTE_PASSO: int = 18

@onready var botao_jogar: Button = $Centro/Caixa/Botoes/Jogar
@onready var botao_voltar: Button = $Centro/Caixa/Botoes/Voltar
@onready var linha_passos: HBoxContainer = $Centro/Caixa/Passos


func _ready() -> void:
	botao_jogar.pressed.connect(func() -> void: get_tree().change_scene_to_file(Config.CENAS.JOGO))
	botao_voltar.pressed.connect(func() -> void: get_tree().change_scene_to_file(Config.CENAS.MENU))
	for passo in PASSOS:
		linha_passos.add_child(_criar_passo(passo))
	botao_jogar.grab_focus()


func _criar_passo(passo: Dictionary) -> Control:
	var caixa := VBoxContainer.new()
	caixa.custom_minimum_size = Vector2(LARGURA_PASSO, 0)
	var icones := HBoxContainer.new()
	icones.alignment = BoxContainer.ALIGNMENT_CENTER
	for caminho in passo["icones"]:
		var tex: Texture2D = ARTE.textura(caminho)
		if tex == null:
			continue
		var r := TextureRect.new()
		r.texture = tex
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = Vector2(ALTURA_ICONE * tex.get_width() / tex.get_height(), ALTURA_ICONE)
		icones.add_child(r)
	caixa.add_child(icones)
	var l := Label.new()
	l.text = passo["texto"]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", FONTE_PASSO)
	l.add_theme_color_override("font_color", Config.JUICE.COR_CONTORNO)
	caixa.add_child(l)
	return caixa
