class_name CenarioMenu
extends Control
## Cenário da tela principal (2026-11-25): fundo da orla da lagoa de Maricá em escala
## INTEIRA, nuvens em parallax, logo com "pop" de entrada e flutuação.
## Por que escala inteira: o fundo é pixel art de 640x360; em x2 (1280x720) ou x3
## (1920x1080) cada pixel de arte vira um quadrado igual. Com escala quebrada (ex.: x2,13)
## umas colunas ficam mais largas que outras e a arte "treme". O que sobra em volta é
## preenchido com a cor do céu (em cima) e do chão (embaixo).
## Sem os PNGs (fallback): fica só a cor lisa e o título vira texto.

const CFG = preload("res://scripts/config/menu.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")

## Caminhos da arte (variáveis para o teste poder simular "PNG ausente")
var caminho_fundo: String = CFG.FUNDO
var caminho_logo: String = CFG.LOGO
var caminhos_nuvens: Array[String] = CFG.NUVENS.duplicate()
## Escala inteira em PIXELS REAIS da janela (2 em 1280x720, 3 em 1920x1080)
var escala: int = 1

@onready var cor_chao: ColorRect = $CorChao
@onready var palco: Control = $Palco
@onready var fundo: Sprite2D = $Palco/Fundo
@onready var nuvens: Node2D = $Palco/Nuvens
@onready var logo: Sprite2D = $Palco/Logo
@onready var titulo_reserva: Label = $TituloReserva

var _tempo: float = 0.0
## Cada nuvem: {"no": Sprite2D, "velocidade": float}
var _nuvens: Array[Dictionary] = []


func _ready() -> void:
	fundo.texture = ARTE.textura(caminho_fundo)
	logo.texture = ARTE.textura(caminho_logo)
	titulo_reserva.visible = logo.texture == null
	titulo_reserva.add_theme_font_size_override("font_size", CFG.FONTE_TITULO_RESERVA)
	titulo_reserva.add_theme_color_override("font_color", JUICE.COR_TEXTO_DOURADO)
	titulo_reserva.add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
	titulo_reserva.add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)
	$CorCeu.color = CFG.COR_CEU
	cor_chao.color = CFG.COR_CHAO
	logo.position = CFG.POSICAO_LOGO + CFG.TAMANHO_LOGO * 0.5
	_montar_nuvens()
	resized.connect(ajustar_escala)
	get_tree().root.size_changed.connect(ajustar_escala)
	ajustar_escala()
	_pop_logo()


## Maior escala inteira em que a arte cabe inteira na tela (mínimo 1). Função pura.
static func escala_inteira(tamanho_tela: Vector2, tamanho_arte: Vector2) -> int:
	var cabe: float = minf(tamanho_tela.x / tamanho_arte.x, tamanho_tela.y / tamanho_arte.y)
	return maxi(1, floori(cabe))


## Pixels reais por unidade da tela. O projeto usa stretch "canvas_items" (a tela "pensa"
## em 1280x720 e o Godot amplia); a escala inteira precisa ser contada em pixels REAIS.
func _fator_tela() -> float:
	var visivel: Vector2 = get_viewport_rect().size
	var real := Vector2(get_tree().root.size)
	if visivel.x <= 0.0 or visivel.y <= 0.0 or real.x <= 0.0 or real.y <= 0.0:
		return 1.0
	return minf(real.x / visivel.x, real.y / visivel.y)


func ajustar_escala() -> void:
	var fator: float = _fator_tela()
	escala = escala_inteira(size * fator, CFG.TAMANHO_FUNDO)
	var s: float = escala / fator
	palco.size = CFG.TAMANHO_FUNDO
	palco.scale = Vector2(s, s)
	# Centralizado e alinhado ao pixel real (senão a borda do fundo cai no meio de um pixel)
	palco.position = (((size - CFG.TAMANHO_FUNDO * s) * 0.5) * fator).round() / fator
	var y_chao: float = palco.position.y + CFG.LINHA_CHAO_Y * s
	cor_chao.position = Vector2(0.0, y_chao)
	cor_chao.size = Vector2(size.x, maxf(0.0, size.y - y_chao))


func _montar_nuvens() -> void:
	for i in caminhos_nuvens.size():
		var tex: Texture2D = ARTE.textura(caminhos_nuvens[i])
		if tex == null:
			continue
		var nuvem := Sprite2D.new()
		nuvem.texture = tex
		nuvem.centered = false
		nuvem.modulate.a = CFG.NUVENS_OPACIDADE
		nuvem.position = Vector2(randf_range(0.0, CFG.TAMANHO_FUNDO.x), CFG.NUVENS_Y[i % CFG.NUVENS_Y.size()])
		nuvens.add_child(nuvem)
		_nuvens.append({"no": nuvem, "velocidade": CFG.NUVENS_VELOCIDADE[i % CFG.NUVENS_VELOCIDADE.size()]})


## O logo nasce pequeno e "estoura" para o tamanho certo (TRANS_BACK passa um pouco e volta).
func _pop_logo() -> void:
	if logo.texture == null:
		return
	logo.scale = Vector2.ONE * CFG.LOGO_ESCALA_INICIAL
	var t := create_tween()
	t.tween_property(logo, "scale", Vector2.ONE, CFG.LOGO_DURACAO_POP_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_tempo += delta
	# Flutuação em pixels inteiros de arte: meio pixel faria o logo "borrar" entre dois pixels
	logo.offset.y = roundf(sin(_tempo * TAU / CFG.LOGO_CICLO_FLUTUACAO_SEG) * CFG.LOGO_FLUTUACAO_PX)
	for n in _nuvens:
		var nuvem: Sprite2D = n["no"]
		nuvem.position.x += float(n["velocidade"]) * delta
		# Saiu pela direita: volta pela esquerda (loop infinito)
		if nuvem.position.x > CFG.TAMANHO_FUNDO.x:
			nuvem.position.x = -nuvem.texture.get_width()
