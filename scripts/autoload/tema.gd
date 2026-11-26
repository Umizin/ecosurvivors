extends Node
## Autoload "Tema": monta o tema visual da interface (botões e painéis em pixel art 9-slice)
## e aplica na janela raiz, então as telas herdam. A FONTE (Pixelify Sans) vem do
## project.godot (gui/theme/custom_font), porque os nós dentro de CanvasLayer (HUD, cartas)
## não herdam o tema da janela, mas sempre usam a fonte do projeto.
## Por que por código e não um .tres: as texturas de 24 px precisam ser ampliadas em
## escala INTEIRA (ESCALA_UI) antes do 9-slice; senão a borda fica fininha em 1280x720.

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")


func _ready() -> void:
	get_tree().root.theme = criar_tema()


static func criar_tema() -> Theme:
	var tema := Theme.new()
	var fonte: Font = load(ARTE.FONTE) if ResourceLoader.exists(ARTE.FONTE) else null
	if fonte:
		tema.default_font = fonte
	tema.default_font_size = JUICE.FONTE_PADRAO_TAMANHO
	_estilo_botoes(tema)
	_estilo_rolagem(tema)
	var painel := caixa_9_slice(ARTE.PAINEL, JUICE.MARGEM_PAINEL_PX)
	if painel:
		tema.set_stylebox("panel", "PanelContainer", painel)
		tema.set_stylebox("panel", "Panel", painel)
	return tema


static func _estilo_botoes(tema: Theme) -> void:
	var pares := {
		"normal": ARTE.BOTAO_NORMAL,
		"hover": ARTE.BOTAO_HOVER,
		"pressed": ARTE.BOTAO_PRESSIONADO,
		"focus": ARTE.BOTAO_HOVER,
	}
	for estado in pares:
		var caixa := caixa_9_slice(pares[estado], JUICE.MARGEM_BOTAO_PX)
		if caixa == null:
			return
		if estado == "focus":
			# foco desenhado POR CIMA do botão: só a borda, para não esconder o texto
			caixa.draw_center = false
		tema.set_stylebox(estado, "Button", caixa)
	tema.set_color("font_color", "Button", Color.WHITE)
	tema.set_color("font_hover_color", "Button", Color.WHITE)
	tema.set_color("font_focus_color", "Button", Color.WHITE)
	tema.set_color("font_pressed_color", "Button", Color.WHITE)
	tema.set_color("font_outline_color", "Button", JUICE.COR_CONTORNO)
	tema.set_constant("outline_size", "Button", JUICE.CONTORNO_TEXTO)


## Barra de rolagem visível e larga (o padrão do Godot é fininha e cinza, some no fundo
## claro da loja e o jogador não percebe que a lista continua).
static func _estilo_rolagem(tema: Theme) -> void:
	var estados := {
		"scroll": JUICE.COR_TRILHO_ROLAGEM,
		"grabber": JUICE.COR_ALCA_ROLAGEM,
		"grabber_highlight": JUICE.COR_ALCA_ROLAGEM_REALCE,
		"grabber_pressed": JUICE.COR_ALCA_ROLAGEM_PRESSIONADA,
	}
	for tipo in ["VScrollBar", "HScrollBar"]:
		for estado in estados:
			var caixa := StyleBoxFlat.new()
			caixa.bg_color = estados[estado]
			caixa.set_corner_radius_all(JUICE.RAIO_BARRA_ROLAGEM_PX)
			# A margem mínima define a grossura da barra
			caixa.content_margin_left = JUICE.LARGURA_BARRA_ROLAGEM_PX * 0.5
			caixa.content_margin_right = JUICE.LARGURA_BARRA_ROLAGEM_PX * 0.5
			caixa.content_margin_top = JUICE.LARGURA_BARRA_ROLAGEM_PX * 0.5
			caixa.content_margin_bottom = JUICE.LARGURA_BARRA_ROLAGEM_PX * 0.5
			tema.set_stylebox(estado, tipo, caixa)


## ScrollContainer padrão das listas: só vertical, ocupa o espaço que sobrar e segue o
## foco (navegando por teclado/controle, o botão focado sempre aparece na tela).
static func rolagem_vertical() -> ScrollContainer:
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolagem.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.follow_focus = true
	return rolagem


## StyleBoxTexture 9-slice a partir de um PNG pequeno, ampliado em escala inteira.
static func caixa_9_slice(caminho: String, margem_px: int) -> StyleBoxTexture:
	var tex := ampliar(caminho, JUICE.ESCALA_UI)
	if tex == null:
		return null
	var caixa := StyleBoxTexture.new()
	caixa.texture = tex
	var m: float = margem_px * JUICE.ESCALA_UI
	caixa.texture_margin_left = m
	caixa.texture_margin_right = m
	caixa.texture_margin_top = m
	caixa.texture_margin_bottom = m
	caixa.content_margin_left = m
	caixa.content_margin_right = m
	caixa.content_margin_top = m * 0.5
	caixa.content_margin_bottom = m * 0.5
	return caixa


## Copia a textura ampliada com vizinho mais próximo (pixels nítidos).
static func ampliar(caminho: String, escala: int) -> Texture2D:
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return tex
	img.decompress()
	img.resize(img.get_width() * escala, img.get_height() * escala, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)
