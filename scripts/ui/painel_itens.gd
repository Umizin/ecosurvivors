class_name PainelItens
extends VBoxContainer
## HUD dos ecopontos (ESCOPO §5 Etapa 2g): tampinhas no bolso (com o preço do próximo
## ecoponto), a fileira de itens com o contador de cópias e o popup "Item obtido!".
## Só mostra; tudo chega por sinais.

const CFG = preload("res://scripts/config/itens.gd")
const CFG_MAPA = preload("res://scripts/config/mapa.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const ARTE = preload("res://scripts/config/arte.gd")

## Posição no canto esquerdo, embaixo do rótulo da sacola (px de tela)
const TOPO: float = 156.0
const ESQUERDA: float = 20.0
const FONTE_TAMPINHAS: int = 22
## Popup: distância da base da tela
const BASE_POPUP: float = 120.0

var _rotulo_tampinhas: Label = null
var _linha_itens: HBoxContainer = null
var _popup: PanelContainer = null
var _tween_popup: Tween = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(ESQUERDA, TOPO)
	var linha := HBoxContainer.new()
	add_child(linha)
	var sf: SpriteFrames = ARTE.quadros(ARTE.preferir(CFG_MAPA.TAMPINHA_PIXELLAB, CFG_MAPA.TAMPINHA_ANIM), CFG_MAPA.TAMPINHA_QUADROS, CFG_MAPA.FPS_TAMPINHA)
	if sf:
		var icone := TextureRect.new()
		icone.texture = sf.get_frame_texture("default", 0)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.custom_minimum_size = icone.texture.get_size() * CFG.ESCALA_ICONE_HUD_ITEM
		linha.add_child(icone)
	_rotulo_tampinhas = _rotulo("", FONTE_TAMPINHAS, Color.WHITE)
	linha.add_child(_rotulo_tampinhas)
	_linha_itens = HBoxContainer.new()
	add_child(_linha_itens)
	Eventos.tampinhas_mudou.connect(_on_tampinhas)
	Eventos.itens_mudaram.connect(_on_itens_mudaram)
	Eventos.item_obtido.connect(_mostrar_popup)
	_on_tampinhas(0, 0)


func _on_tampinhas(qtd: int, preco: int) -> void:
	_rotulo_tampinhas.text = "Tampinhas: %d" % qtd if preco <= 0 else "Tampinhas: %d  (ecoponto: %d)" % [qtd, preco]


## Fileira de ícones na ordem do config, com "x2" quando há cópias.
func _on_itens_mudaram(stacks: Dictionary, _bonus: Dictionary) -> void:
	for filho in _linha_itens.get_children():
		filho.queue_free()
	for id in CFG.ORDEM:
		if not stacks.has(id):
			continue
		_linha_itens.add_child(_icone_item(id, CFG.ESCALA_ICONE_HUD_ITEM))
		_linha_itens.add_child(_rotulo("x%d" % int(stacks[id]["qtd"]), CFG.FONTE_CONTADOR_ITEM, Color.WHITE))


func _icone_item(id: String, escala: float) -> Control:
	var tex: Texture2D = ARTE.textura(CFG.PASTA + id + ".png")
	if tex == null:
		return _rotulo(str(CFG.ITENS[id]["nome"]).left(1), CFG.FONTE_POPUP_TITULO, Color.WHITE)
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.custom_minimum_size = tex.get_size() * escala
	return r


## "Item obtido!" com ícone, nome, raridade (na cor dela) e o efeito.
func _mostrar_popup(item: Dictionary) -> void:
	if is_instance_valid(_popup):
		_popup.queue_free()
	_popup = PanelContainer.new()
	_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", FONTE_TAMPINHAS)
	_popup.add_child(caixa)
	caixa.add_child(_icone_item(str(item["id"]), CFG.ESCALA_ICONE_POPUP))
	var textos := VBoxContainer.new()
	caixa.add_child(textos)
	var raridade: String = str(item.get("raridade", "comum"))
	textos.add_child(_rotulo("Item obtido! %s (x%d)" % [item.get("nome", "?"), int(item.get("qtd", 1))], CFG.FONTE_POPUP_TITULO, Color.WHITE))
	textos.add_child(_rotulo(str(CFG_UP.NOME_RARIDADE.get(raridade, raridade)).to_upper(), CFG.FONTE_POPUP_TEXTO, CFG_UP.COR_RARIDADE.get(raridade, Color.WHITE)))
	textos.add_child(_rotulo(str(item.get("descricao", "")), CFG.FONTE_POPUP_TEXTO, Color.WHITE))
	# O popup fica na HUD (pai deste painel), centralizado embaixo
	get_parent().add_child(_popup)
	_popup.reset_size()
	var tela: Vector2 = get_viewport_rect().size
	_popup.position = Vector2((tela.x - _popup.size.x) * 0.5, tela.y - BASE_POPUP - _popup.size.y)
	if _tween_popup and _tween_popup.is_valid():
		_tween_popup.kill()
	_tween_popup = _popup.create_tween()
	_tween_popup.tween_interval(CFG.DURACAO_POPUP_ITEM_SEG)
	_tween_popup.tween_property(_popup, "modulate:a", 0.0, Config.JUICE.DURACAO_AFUNDAR_SEG)
	_tween_popup.tween_callback(_popup.queue_free)


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	return l
