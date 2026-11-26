class_name ControleVolume
extends HBoxContainer
## Controle de volume reaproveitado no menu e na pausa: música, efeitos e mudo.
## Só repassa o valor para o autoload Audio (que aplica nos buses e salva em user://config.cfg).


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	_adicionar_slider("Música", Audio.volume_musica, Audio.definir_volume_musica)
	_adicionar_slider("Efeitos", Audio.volume_sfx, Audio.definir_volume_sfx)
	var mudo := CheckBox.new()
	mudo.text = "Mudo"
	mudo.button_pressed = Audio.mudo
	mudo.add_theme_font_size_override("font_size", Config.JUICE.FONTE_CONTROLE_VOLUME)
	mudo.toggled.connect(Audio.definir_mudo)
	add_child(mudo)


func _adicionar_slider(titulo: String, valor: float, ao_mudar: Callable) -> void:
	var rotulo := Label.new()
	rotulo.text = titulo
	rotulo.add_theme_font_size_override("font_size", Config.JUICE.FONTE_CONTROLE_VOLUME)
	rotulo.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	rotulo.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	add_child(rotulo)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = Config.JUICE.PASSO_SLIDER_VOLUME
	slider.value = valor
	slider.custom_minimum_size = Vector2(Config.JUICE.LARGURA_SLIDER_VOLUME, 0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(ao_mudar)
	add_child(slider)
