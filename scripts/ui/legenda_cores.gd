class_name LegendaCores
extends HBoxContainer
## Faixa com as 6 lixeiras: tecla, cor, símbolo (para daltônicos) e material.
## Usada na tela de instruções. Gerada a partir de config/cores.gd para
## nunca ficar diferente da regra.

## Tamanho de cada "chip" de cor
const TAMANHO_CHIP := Vector2(118, 64)
const ESPACO: int = 8
const FONTE_CHIP: int = 16
const BORDA_DESTAQUE: int = 5
const BORDA_NORMAL: int = 2
const RAIO_CANTO: int = 10
const ESCALA_SIMBOLO: float = 2.0
const ARTE = preload("res://scripts/config/arte.gd")

var _chips: Dictionary = {}


func _ready() -> void:
	add_theme_constant_override("separation", ESPACO)
	alignment = BoxContainer.ALIGNMENT_CENTER
	for i in Config.CORES.ORDEM.size():
		var cor: String = Config.CORES.ORDEM[i]
		var chip := _criar_chip(i, cor)
		add_child(chip)
		_chips[cor] = chip
	destacar("")


func _criar_chip(indice: int, cor: String) -> PanelContainer:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = TAMANHO_CHIP
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	painel.add_child(linha)
	# ESCOPO §6: cada cor tem um SÍMBOLO (folha, garrafa, taça...), para daltônicos.
	# Sem o PNG, usa a sigla de 2 letras do config.
	var simbolo: Texture2D = ARTE.textura(ARTE.PASTA_LIXEIRAS + "simbolo_%s.png" % cor)
	var sigla: String = ""
	if simbolo:
		var icone := TextureRect.new()
		icone.texture = simbolo
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.custom_minimum_size = simbolo.get_size() * ESCALA_SIMBOLO
		linha.add_child(icone)
	else:
		sigla = "  " + Config.CORES.ICONE[cor]
	var rotulo := Label.new()
	rotulo.text = "%d%s\n%s" % [indice + 1, sigla, Config.CORES.MATERIAL[cor]]
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", FONTE_CHIP)
	rotulo.add_theme_color_override("font_color", Color.WHITE)
	rotulo.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	rotulo.add_theme_constant_override("outline_size", BORDA_DESTAQUE)
	linha.add_child(rotulo)
	return painel


## Realça uma cor (borda grossa branca) e apaga um pouco as outras ("" = todas iguais).
func destacar(cor_destaque: String) -> void:
	for cor in _chips:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Config.cor_rgb(cor)
		estilo.set_corner_radius_all(RAIO_CANTO)
		var ativa: bool = cor == cor_destaque
		estilo.set_border_width_all(BORDA_DESTAQUE if ativa else BORDA_NORMAL)
		estilo.border_color = Color.WHITE if ativa else Config.JUICE.COR_CONTORNO
		_chips[cor].add_theme_stylebox_override("panel", estilo)
		_chips[cor].modulate.a = 1.0 if (ativa or cor_destaque == "") else 0.75
