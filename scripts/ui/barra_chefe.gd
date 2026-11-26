class_name BarraChefe
extends VBoxContainer
## Barra do chefe no topo da HUD (ESCOPO §5 Etapa 2i): nome, relógio com os segundos que
## faltam e a vida (9-slice barra_chefe_fundo/cheia.png). Só mostra; tudo chega por sinais.

const CFG = preload("res://scripts/config/chefes.gd")
const TEMA = preload("res://scripts/autoload/tema.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const SEG_POR_MINUTO: int = 60

var _nome: Label = null
var _relogio: Label = null
var _barra: TextureProgressBar = null
var _barra_simples: ProgressBar = null


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	offset_left = -CFG.LARGURA_BARRA_CHEFE * 0.5
	offset_right = CFG.LARGURA_BARRA_CHEFE * 0.5
	offset_top = CFG.TOPO_BARRA_CHEFE
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	_montar()
	Eventos.chefe_apareceu.connect(_on_apareceu)
	Eventos.chefe_vida_mudou.connect(_on_vida)
	Eventos.chefe_tempo_mudou.connect(_on_tempo)
	Eventos.chefe_derrotado.connect(func(_id: String, _p: Vector2) -> void: visible = false)
	Eventos.chefe_afundou.connect(func(_id: String) -> void: visible = false)


func _montar() -> void:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(linha)
	_nome = _rotulo()
	linha.add_child(_nome)
	var tex: Texture2D = ARTE.textura(CFG.ICONE_RELOGIO)
	if tex:
		var icone := TextureRect.new()
		icone.texture = tex
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.custom_minimum_size = tex.get_size() * Config.JUICE.ESCALA_ICONE_HUD
		linha.add_child(icone)
	_relogio = _rotulo()
	linha.add_child(_relogio)
	var fundo: Texture2D = TEMA.ampliar(CFG.BARRA_CHEFE_FUNDO, Config.JUICE.ESCALA_UI)
	var cheia: Texture2D = TEMA.ampliar(CFG.BARRA_CHEFE_CHEIA, Config.JUICE.ESCALA_UI)
	if fundo and cheia:
		_barra = TextureProgressBar.new()
		_barra.texture_under = fundo
		_barra.texture_progress = cheia
		_barra.nine_patch_stretch = true
		var m: int = CFG.MARGEM_BARRA_CHEFE_PX * Config.JUICE.ESCALA_UI
		_barra.stretch_margin_left = m
		_barra.stretch_margin_right = m
		_barra.stretch_margin_top = m
		_barra.stretch_margin_bottom = m
		_barra.custom_minimum_size = Vector2(CFG.LARGURA_BARRA_CHEFE, CFG.ALTURA_BARRA_CHEFE)
		add_child(_barra)
	else:
		# Sem a arte: barra simples do Godot
		_barra_simples = ProgressBar.new()
		_barra_simples.show_percentage = false
		_barra_simples.custom_minimum_size = Vector2(CFG.LARGURA_BARRA_CHEFE, CFG.ALTURA_BARRA_CHEFE)
		add_child(_barra_simples)


func _rotulo() -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", CFG.FONTE_NOME_CHEFE)
	l.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	return l


func _on_apareceu(info: Dictionary) -> void:
	visible = true
	_nome.text = str(info.get("nome", "?")).to_upper()
	_on_vida(int(info.get("vida_max", 1)), int(info.get("vida_max", 1)))
	_on_tempo(float(info.get("tempo_limite", CFG.TEMPO_LIMITE_SEG)))


func _on_vida(vida: int, vida_max: int) -> void:
	for b: Range in [_barra, _barra_simples]:
		if b:
			b.max_value = vida_max
			b.value = vida


@warning_ignore("integer_division") # minutos inteiros para o relógio
func _on_tempo(restante: float) -> void:
	var seg: int = int(ceil(restante))
	_relogio.text = "%d:%02d" % [seg / SEG_POR_MINUTO, seg % SEG_POR_MINUTO]
	_relogio.add_theme_color_override("font_color", CFG.COR_RELOGIO_ALERTA if restante <= CFG.SEGUNDOS_ALERTA_CHEFE else Color.WHITE)
