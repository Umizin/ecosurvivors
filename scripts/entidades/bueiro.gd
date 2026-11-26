class_name Bueiro
extends Node2D
## Bueiro entupido (ESCOPO §5 Etapa 2f): a tampa borbulhando, o círculo de carga em volta e
## a barra de progresso. Só aparência e estado; a regra da carga (pausa ao sair, completa)
## mora em scripts/sistemas/bueiros.gd.

const CFG = preload("res://scripts/config/mapa.gd")
const ARTE = preload("res://scripts/config/arte.gd")

## 0 a 1: quanto do conserto já foi feito
var progresso: float = 0.0
var carregando: bool = false
var consertado: bool = false
var _sprite: Node2D = null
var _circulo: AnimatedSprite2D = null


func _ready() -> void:
	add_to_group("alvo_seta") # seta na borda da tela (scripts/ui/indicador_borda.gd)
	set_meta("cor_seta", CFG.COR_SETA_BUEIRO)
	_criar_circulo()
	var sf: SpriteFrames = ARTE.quadros(ARTE.preferir(CFG.BUEIRO_ENTUPIDO_PIXELLAB, CFG.BUEIRO_ENTUPIDO_ANIM), CFG.BUEIRO_QUADROS, CFG.FPS_MAPA)
	if sf:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = sf
		anim.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
		anim.play("default")
		_trocar_no(anim)
	reset_physics_interpolation()
	queue_redraw()


## Círculo branco tingido; a escala faz o círculo da arte bater com o raio da regra.
func _criar_circulo() -> void:
	var sf: SpriteFrames = ARTE.quadros(CFG.CIRCULO_CARGA_ANIM, CFG.CIRCULO_QUADROS, CFG.FPS_MAPA)
	if sf == null:
		return
	_circulo = AnimatedSprite2D.new()
	_circulo.sprite_frames = sf
	_circulo.scale = Vector2.ONE * (CFG.RAIO_BUEIRO / CFG.RAIO_CIRCULO_ARTE_PX)
	_circulo.modulate = CFG.COR_CARGA_BUEIRO_PAUSADA
	add_child(_circulo)
	_circulo.play("default")


func atualizar(novo_progresso: float, dentro: bool) -> void:
	progresso = novo_progresso
	carregando = dentro
	if _circulo:
		_circulo.modulate = CFG.COR_CARGA_BUEIRO if dentro else CFG.COR_CARGA_BUEIRO_PAUSADA
	queue_redraw()


## Consertado: tampa limpa, sem círculo; some depois de alguns segundos.
func consertar() -> void:
	consertado = true
	remove_from_group("alvo_seta")
	if _circulo:
		_circulo.queue_free()
		_circulo = null
	var tex: Texture2D = ARTE.textura(ARTE.preferir(CFG.BUEIRO_CONSERTADO_PIXELLAB, CFG.BUEIRO_CONSERTADO))
	if tex:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
		_trocar_no(s)
	queue_redraw()
	var tween := create_tween()
	tween.tween_interval(CFG.TEMPO_SUMIR_BUEIRO_SEG)
	tween.tween_property(self, "modulate:a", 0.0, Config.JUICE.DURACAO_AFUNDAR_SEG)
	tween.tween_callback(queue_free)


func _trocar_no(novo: Node2D) -> void:
	if is_instance_valid(_sprite):
		_sprite.queue_free()
	_sprite = novo
	add_child(novo)


func _draw() -> void:
	if _circulo == null and not consertado:
		draw_arc(Vector2.ZERO, CFG.RAIO_BUEIRO, 0.0, TAU, 48, CFG.COR_CARGA_BUEIRO if carregando else CFG.COR_CARGA_BUEIRO_PAUSADA, Config.JUICE.ESPESSURA_CONTORNO)
	if _sprite == null:
		var lado: float = CFG.LADO_BUEIRO_PROVISORIO
		draw_rect(Rect2(-lado * 0.5, -lado * 0.5, lado, lado), CFG.COR_BUEIRO_PROVISORIO)
	if consertado or progresso <= 0.0:
		return
	# Barra de progresso acima do bueiro
	var largura: float = CFG.LARGURA_BARRA_BUEIRO
	var topo := Vector2(-largura * 0.5, -CFG.SUBIDA_BARRA_BUEIRO)
	draw_rect(Rect2(topo, Vector2(largura, CFG.ALTURA_BARRA_BUEIRO)), Config.JUICE.COR_CONTORNO)
	draw_rect(Rect2(topo, Vector2(largura * progresso, CFG.ALTURA_BARRA_BUEIRO)), CFG.COR_SETA_BUEIRO)
