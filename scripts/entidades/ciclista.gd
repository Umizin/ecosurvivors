class_name Ciclista
extends Node2D
## Ciclista atravessando a ciclovia (ESCOPO §5 Etapa 2.6). SÓ DECORAÇÃO: não tem corpo de
## física nem área (não colide com o jogador nem com os monstrinhos), não está em nenhum grupo
## de alvo (as armas não o atacam) e anda fora da área jogável. Entra por um lado do mapa,
## sai pelo outro e some. Quem decide quando nasce é scripts/sistemas/ciclistas.gd.
## Escala: o desenho (bike + pessoa) tem ~62 px, uns 30% maior que o gari (48). Fica em
## escala inteira (x2) como todo o mundo: a ciclovia é fundo, fora da área jogável, e a
## pessoa montada na bicicleta é mesmo mais alta que alguém a pé; reduzir para x1,5
## quebraria a pixel art nítida.

const AMB = preload("res://scripts/config/ambiente.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const ARENA = preload("res://scripts/config/arena.gd")

## +1 = para a direita (leste); -1 = para a esquerda
var direcao: int = 1
var velocidade: float = AMB.VELOCIDADE_CICLISTA_MIN
## Onde (x) a campainha toca nesta travessia (INF = não toca)
var x_campainha: float = INF
var _anim: AnimatedSprite2D = null


## tipo = um item de AMB.CICLISTAS. Pode ser chamado antes de entrar na árvore.
func configurar(tipo: Dictionary, nova_direcao: int, nova_velocidade: float) -> void:
	direcao = 1 if nova_direcao >= 0 else -1
	velocidade = nova_velocidade
	position = Vector2(x_inicial(direcao), y_da_faixa(direcao))
	var sf: SpriteFrames = ARTE.quadros(AMB.PASTA_NPC_PIXELLAB + str(tipo["arquivo"]), AMB.QUADROS_CICLISTA, AMB.FPS_CICLISTA)
	if sf == null:
		return
	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = sf
	_anim.centered = false
	var pe: Vector2 = tipo["pe"]
	var largura: float = sf.get_frame_texture("default", 0).get_width()
	# Espelhado para a esquerda: o pé fica do outro lado do quadro
	_anim.flip_h = direcao < 0
	_anim.offset = -Vector2(largura - pe.x if _anim.flip_h else pe.x, pe.y)
	_anim.scale = Vector2.ONE * ARENA.ESCALA_CENARIO
	add_child(_anim)
	_anim.play("default")


func _process(delta: float) -> void:
	var antes: float = position.x
	position.x += direcao * velocidade * delta
	if _passou(antes, position.x, x_campainha) and _na_tela():
		Audio.tocar(AMB.SOM_CAMPAINHA)
	if saiu_do_mapa(position.x, direcao):
		queue_free()


func _passou(antes: float, depois: float, alvo: float) -> bool:
	return alvo != INF and (antes - alvo) * (depois - alvo) <= 0.0


func _na_tela() -> bool:
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera == null:
		return false
	var meia: Vector2 = get_viewport().get_visible_rect().size * 0.5 / camera.zoom
	return Rect2(camera.get_screen_center_position() - meia, meia * 2.0).has_point(global_position)


# --- Funções puras (testadas no GUT) ---

## Nasce fora do mapa, do lado de onde vem.
static func x_inicial(dir: int) -> float:
	return -AMB.MARGEM_CICLISTA if dir > 0 else ARENA.LARGURA + AMB.MARGEM_CICLISTA


## Faixa da mão de direção: para a direita, a de baixo; para a esquerda, a de cima.
static func y_da_faixa(dir: int) -> float:
	return (AMB.LINHA_PE_CICLISTA_LESTE if dir > 0 else AMB.LINHA_PE_CICLISTA_OESTE) * ARENA.TILE_MUNDO


## Já atravessou e saiu pelo outro lado?
static func saiu_do_mapa(x: float, dir: int) -> bool:
	return x > ARENA.LARGURA + AMB.MARGEM_CICLISTA if dir > 0 else x < -AMB.MARGEM_CICLISTA
