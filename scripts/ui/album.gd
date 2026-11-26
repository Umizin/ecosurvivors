extends Control
## Tela do Álbum de resíduos (ESCOPO §5 Etapa 1.5). Grade por cor de lixeira; figurinha
## bloqueada mostra "?". Clicar numa desbloqueada mostra sprite grande, nome, material,
## cor da lixeira, curiosidade, dica e fonte. Contador "17/26".
## Só MOSTRA: quem desbloqueia é o Perfil (Album.desbloquear), na hora do acerto.
## A tela é montada por código a partir do catálogo: item novo no JSON aparece sozinho.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CORES = preload("res://scripts/config/cores.gd")
const JUICE = preload("res://scripts/config/juice.gd")
# Layout da moldura (px de arte, combinado com a arte): janela do sprite e faixa de cor
const JANELA_SPRITE := Rect2(4, 4, 32, 32)
const POSICAO_FAIXA := Vector2(0, 38)
const TAMANHO_MOLDURA := Vector2(40, 48)
const TAMANHO_SIMBOLO_PX: float = 8.0
const FONTE_TITULO: int = 44
const FONTE_GRUPO: int = 18
const FONTE_DETALHE: int = 19
const LARGURA_DETALHE: float = 470.0
const ESPACO: int = 8

var catalogo: Array[Dictionary] = []
var curiosidades: Dictionary = {}
var _detalhe_sprite: TextureRect = null
var _detalhe_texto: Label = null


func _ready() -> void:
	catalogo = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
	curiosidades = Album.carregar_curiosidades(CFG_META.ARQUIVO_CURIOSIDADES)
	_montar()
	_limpar_detalhe()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = JUICE.COR_FUNDO_META
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, ESPACO * 2)
	add_child(margem)
	var coluna := VBoxContainer.new()
	margem.add_child(coluna)
	coluna.add_child(_cabecalho())
	var meio := HBoxContainer.new()
	meio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", ESPACO * 2)
	coluna.add_child(meio)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# Navegando pelas figurinhas no teclado/controle, a lista rola até a figurinha focada
	rolagem.follow_focus = true
	meio.add_child(rolagem)
	var grupos := VBoxContainer.new()
	grupos.add_theme_constant_override("separation", ESPACO)
	rolagem.add_child(grupos)
	for cor in CORES.ORDEM:
		grupos.add_child(_grupo_da_cor(cor))
	meio.add_child(_painel_detalhe())
	var voltar := Button.new()
	voltar.text = "Voltar"
	voltar.custom_minimum_size = Vector2(240, 52)
	voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	voltar.pressed.connect(func() -> void: get_tree().change_scene_to_file(Config.CENAS.MENU))
	coluna.add_child(voltar)
	voltar.grab_focus()


func _cabecalho() -> Control:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", ESPACO * 2)
	var capa: Texture2D = ARTE.textura(ARTE.CAPA_ALBUM)
	if capa:
		var r := TextureRect.new()
		r.texture = capa
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = Vector2(FONTE_TITULO, FONTE_TITULO) * 1.4
		linha.add_child(r)
	linha.add_child(_rotulo("Álbum de resíduos   %s" % texto_contador(Album.contar(Perfil.dados, catalogo), catalogo.size()), FONTE_TITULO, Color(1, 0.82, 0.05)))
	return linha


## "17/26" (função pura, usada no título)
static func texto_contador(tem: int, total: int) -> String:
	return "%d/%d" % [tem, total]


func _grupo_da_cor(cor: String) -> Control:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", ESPACO)
	var titulo := _rotulo("%s\n%s" % [CORES.NOME[cor], CORES.MATERIAL[cor]], FONTE_GRUPO, Config.cor_rgb(cor))
	titulo.custom_minimum_size = Vector2(120, 0)
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha.add_child(titulo)
	for item in catalogo:
		if str(item.get("cor", "")) == cor:
			linha.add_child(_figurinha(item))
	return linha


func _figurinha(item: Dictionary) -> Button:
	var id: String = str(item.get("id", ""))
	var tem: bool = Album.tem(Perfil.dados, id)
	var escala: float = JUICE.ESCALA_FIGURINHA
	var botao := Button.new()
	botao.custom_minimum_size = TAMANHO_MOLDURA * escala
	botao.flat = true
	botao.tooltip_text = str(item.get("nome", "?")) if tem else "?"
	var moldura: Texture2D = ARTE.textura(ARTE.MOLDURA_FIGURINHA if tem else ARTE.FIGURINHA_BLOQUEADA)
	if moldura == null:
		moldura = ARTE.textura(ARTE.MOLDURA_FIGURINHA)
	_textura_em(botao, moldura, Rect2(Vector2.ZERO, TAMANHO_MOLDURA), escala)
	if tem:
		_textura_em(botao, ARTE.textura(ARTE.PASTA_RESIDUOS + id + ".png"), JANELA_SPRITE, escala)
		botao.pressed.connect(selecionar.bind(id))
	else:
		var interrog := _rotulo("?", int(JANELA_SPRITE.size.y * escala * 0.7), Color.WHITE)
		interrog.position = JANELA_SPRITE.position * escala
		interrog.size = JANELA_SPRITE.size * escala
		interrog.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		interrog.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		botao.add_child(interrog)
		botao.disabled = true
	# Faixa da cor da lixeira + símbolo (para daltônicos: a cor nunca vem sozinha)
	var cor: String = str(item.get("cor", ""))
	var faixa: Texture2D = ARTE.textura(ARTE.PASTA_ALBUM + ARTE.PREFIXO_FAIXA_ALBUM + cor + ".png")
	if faixa:
		_textura_em(botao, faixa, Rect2(POSICAO_FAIXA, faixa.get_size()), escala)
		var simbolo: Texture2D = ARTE.textura(ARTE.PASTA_LIXEIRAS + "simbolo_%s.png" % cor)
		var meio_x: float = (TAMANHO_MOLDURA.x - TAMANHO_SIMBOLO_PX) * 0.5
		_textura_em(botao, simbolo, Rect2(Vector2(meio_x, POSICAO_FAIXA.y), Vector2.ONE * TAMANHO_SIMBOLO_PX), escala)
	return botao


## Coloca uma textura num retângulo (em px de arte) dentro do botão, ampliada em escala inteira.
func _textura_em(pai: Control, tex: Texture2D, area: Rect2, escala: float) -> void:
	if tex == null:
		return
	var r := TextureRect.new()
	r.texture = tex
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.position = area.position * escala
	r.size = area.size * escala
	pai.add_child(r)


func _painel_detalhe() -> Control:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(LARGURA_DETALHE, 0)
	# Rolagem: a fonte (com link) pode ser longa e não pode empurrar o botão Voltar para fora
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	painel.add_child(rolagem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", ESPACO)
	rolagem.add_child(caixa)
	_detalhe_sprite = TextureRect.new()
	_detalhe_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detalhe_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detalhe_sprite.custom_minimum_size = JANELA_SPRITE.size * JUICE.ESCALA_SPRITE_DETALHE
	caixa.add_child(_detalhe_sprite)
	_detalhe_texto = _rotulo("", FONTE_DETALHE, Color.WHITE)
	_detalhe_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detalhe_texto.custom_minimum_size = Vector2(LARGURA_DETALHE - ESPACO * 6, 0)
	caixa.add_child(_detalhe_texto)
	return painel


func _limpar_detalhe() -> void:
	_detalhe_sprite.texture = ARTE.textura(ARTE.CAPA_ALBUM)
	_detalhe_texto.text = "Cada item que você acerta na TRIAGEM pela primeira vez vira uma figurinha.\n\nClique numa figurinha para ver a curiosidade, a dica para reconhecer o material e a fonte."


## Mostra a ficha da figurinha (só se o perfil já tem).
func selecionar(id: String) -> void:
	if not Album.tem(Perfil.dados, id):
		return
	var item: Dictionary = {}
	for i in catalogo:
		if str(i.get("id", "")) == id:
			item = i
	var cur: Dictionary = curiosidades.get(id, {})
	var cor: String = str(item.get("cor", ""))
	_detalhe_sprite.texture = ARTE.textura(ARTE.PASTA_RESIDUOS + id + ".png")
	_detalhe_texto.text = "%s\nMaterial: %s\nLixeira: %s (%s)\n\nCuriosidade: %s\n\nDica: %s\n\nFonte: %s" % [
		item.get("nome", "?"), item.get("material", "?"), CORES.NOME.get(cor, "?"), CORES.MATERIAL.get(cor, "?"),
		cur.get("curiosidade", CFG_META.TEXTO_SEM_CURIOSIDADE), cur.get("dica", "-"),
		cur.get("fonte", item.get("fonte", "-")),
	]


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)
	return l
