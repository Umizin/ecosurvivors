class_name IndicadorBorda
extends Control
## Setas na borda da tela apontando para o que está FORA da tela e importa (ESCOPO §5
## Etapa 2f/2i): o bueiro entupido e o chefe. Qualquer nó no grupo "alvo_seta" ganha uma
## seta; a cor vem da meta "cor_seta" do nó. Só aparência.

const CFG = preload("res://scripts/config/juice.gd")

## Distância da seta até a borda da tela e tamanho do triângulo (px de tela)
const MARGEM_SETA: float = 36.0
const TAMANHO_SETA: float = 22.0
const GRUPO := "alvo_seta"


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


## Função pura (testável): onde a seta fica na borda e para onde aponta. "tela" = retângulo
## visível; devolve {} se o alvo já está dentro da tela.
static func posicao_seta(alvo_tela: Vector2, tela: Rect2, margem: float) -> Dictionary:
	if tela.grow(-margem).has_point(alvo_tela):
		return {}
	var centro: Vector2 = tela.get_center()
	var dir: Vector2 = centro.direction_to(alvo_tela)
	var meia: Vector2 = tela.size * 0.5 - Vector2.ONE * margem
	# Quanto andar do centro na direção do alvo até bater na borda (o lado que bate primeiro)
	var t: float = minf(meia.x / maxf(absf(dir.x), 0.0001), meia.y / maxf(absf(dir.y), 0.0001))
	return {"ponto": centro + dir * t, "direcao": dir}


func _draw() -> void:
	# Mundo -> tela: a transformação da câmera do viewport principal
	var mundo_para_tela: Transform2D = get_viewport().canvas_transform
	var tela := Rect2(Vector2.ZERO, get_viewport_rect().size)
	for alvo in get_tree().get_nodes_in_group(GRUPO):
		if not alvo is Node2D:
			continue
		var seta: Dictionary = posicao_seta(mundo_para_tela * (alvo as Node2D).global_position, tela, MARGEM_SETA)
		if seta.is_empty():
			continue
		var cor: Color = alvo.get_meta("cor_seta", Color.WHITE)
		_desenhar_seta(seta["ponto"], seta["direcao"], cor)


func _desenhar_seta(ponto: Vector2, dir: Vector2, cor: Color) -> void:
	var lado: Vector2 = dir.orthogonal() * TAMANHO_SETA * 0.6
	var pontos := PackedVector2Array([ponto + dir * TAMANHO_SETA, ponto + lado, ponto - lado])
	draw_colored_polygon(pontos, cor)
	pontos.append(pontos[0])
	draw_polyline(pontos, CFG.COR_CONTORNO, CFG.ESPESSURA_CONTORNO)
