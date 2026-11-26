class_name MundoPixel
extends CanvasLayer
## Pixel art NÍTIDA com câmera LISA (2026-11-24). Só aparência: nenhuma regra aqui.
##
## O problema: com o "snap" de pixel do Godot ligado, tudo pulava de 1 em 1 pixel (câmera
## travada); desligado, cada sprite ficava numa fração de pixel diferente, e a arte parecia
## "macia" (pixels de arte desalinhados entre si, e de tamanhos diferentes quando a janela
## não é 1280x720 exatos, ou quando um sprite gira/achata).
##
## A solução (técnica comum em jogos de pixel art):
## 1. O MUNDO (cenário, monstrinhos, gemas, armas) é desenhado num SubViewport pequeno em que
##    1 pixel = 1 pixel de ARTE (1280x720 de tela -> 642x362). Lá dentro tudo cai em pixels
##    inteiros, inclusive o quique, a inclinação e o achatamento dos monstrinhos.
## 2. Essa imagem é ampliada em escala INTEIRA (N pixels de tela por pixel de arte; N = 2 em
##    1280x720, 3 em 1920x1080). A câmera ganha um zoom que acerta esse N em qualquer janela.
## 3. A câmera anda liso: a parte inteira do deslocamento vai para o SubViewport e o resto
##    (a fração de pixel de arte) desloca a imagem ampliada na hora de compor, em pixels de
##    TELA. Assim o cenário rola de 1 em 1 pixel de tela, não de N em N.
## 4. O personagem (seguido pela câmera) e os textos ficam na tela cheia, por cima: se ele
##    estivesse no buffer, andaria de N em N pixels em relação à câmera e tremeria.
##
## O SubViewport usa o MESMO World2D da tela principal (mesmos nós, mesma física). Para cada
## nó aparecer em um lugar só, usamos camadas de visibilidade (um nó só é desenhado se ele E
## todos os pais estão na máscara do viewport):
##   grupo "mundo_pixel" -> camada 2: só o buffer desenha (a tela principal não tem o bit 2)
##   grupo "tela_cheia"  -> camada 4: só a tela principal desenha (o buffer não tem o bit 4)
##   o resto (filhos criados em código) fica na camada 1 e segue o que o pai decidir.

const ARTE = preload("res://scripts/config/arte.gd")

## 1 pixel de arte de folga em cada lado: o deslocamento fracionário nunca mostra a borda
const FOLGA_BUFFER_PX: int = 2

@export var jogador: Jogador

## Pixels de tela por pixel de arte (escala inteira da imagem do mundo)
var pixel_tela: int = ARTE.ESCALA_ARTE_MUNDO
## Onde a origem do mundo cai na tela, em pixels de tela (a ferramenta de fluidez mede isto)
var origem_mundo_tela: Vector2 = Vector2.ZERO
var _buffer: SubViewport = null
var _imagem: Sprite2D = null
var _mascara_antiga: int = 0


func _ready() -> void:
	layer = ARTE.CAMADA_CANVAS_MUNDO
	process_priority = ARTE.PRIORIDADE_PROCESSO_MUNDO
	process_mode = Node.PROCESS_MODE_ALWAYS # a janela pode mudar de tamanho com o jogo pausado
	_buffer = SubViewport.new()
	_buffer.world_2d = get_viewport().world_2d
	# Camada 1 também: os filhos criados em código (sprites, tiles) nascem nela
	_buffer.canvas_cull_mask = 1 | ARTE.CAMADA_VISUAL_MUNDO
	_buffer.disable_3d = true
	_buffer.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_buffer.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	# Dentro do buffer, posições arredondadas ao pixel de arte (sem amostras "meio pixel")
	_buffer.snap_2d_transforms_to_pixel = true
	add_child(_buffer)
	_imagem = Sprite2D.new()
	_imagem.centered = false
	_imagem.texture = _buffer.get_texture()
	_imagem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_imagem.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_imagem)
	_marcar_mundo()
	var raiz: Viewport = get_viewport()
	_mascara_antiga = raiz.canvas_cull_mask
	raiz.canvas_cull_mask = raiz.canvas_cull_mask & ~ARTE.CAMADA_VISUAL_MUNDO
	_atualizar()


func _exit_tree() -> void:
	# A janela principal continua existindo nas outras cenas: devolve a máscara original
	get_viewport().canvas_cull_mask = _mascara_antiga


## Os nós do grupo vão só para o buffer. Os pais deles (a cena Jogo) precisam estar nas duas
## camadas: um nó só é desenhado se ele E todos os pais estão na máscara do viewport.
func _marcar_mundo() -> void:
	_marcar_grupo(ARTE.GRUPO_MUNDO_PIXEL, ARTE.CAMADA_VISUAL_MUNDO)
	_marcar_grupo(ARTE.GRUPO_TELA_CHEIA, ARTE.CAMADA_VISUAL_TELA_CHEIA)


func _marcar_grupo(grupo: String, camada: int) -> void:
	for n in get_tree().get_nodes_in_group(grupo):
		if not n is CanvasItem:
			continue
		(n as CanvasItem).visibility_layer = camada
		var pai: Node = n.get_parent()
		while pai is CanvasItem:
			(pai as CanvasItem).visibility_layer |= camada
			pai = pai.get_parent()


func _process(_delta: float) -> void:
	_atualizar()


func _atualizar() -> void:
	var raiz: Viewport = get_viewport()
	# Escala da janela (modo canvas_items: 1280x720 -> 1; 1920x1080 -> 1,5)
	var janela: Transform2D = raiz.get_final_transform()
	var s: float = maxf(0.01, janela.get_scale().x)
	pixel_tela = escala_inteira_tela(s)
	if jogador:
		jogador.camera.zoom = Vector2.ONE * zoom_camera(pixel_tela, s)
	# Mundo -> tela de verdade: câmera (com tremor e limites) e depois a escala da janela
	var mundo_para_tela: Transform2D = janela * raiz.canvas_transform
	origem_mundo_tela = mundo_para_tela.origin
	var conta: Dictionary = composicao(origem_mundo_tela, pixel_tela)
	_buffer.canvas_transform = Transform2D(0.0, Vector2.ONE / ARTE.ESCALA_ARTE_MUNDO, 0.0, conta["origem_buffer"])
	var tela_px: Vector2 = raiz.get_visible_rect().size * s
	_buffer.size = Vector2i((tela_px / pixel_tela).ceil()) + Vector2i.ONE * FOLGA_BUFFER_PX
	# Canto do buffer na tela -> coordenadas desta CanvasLayer (que também sofre a escala da janela)
	_imagem.position = janela.affine_inverse() * (conta["canto_tela"] as Vector2)
	_imagem.scale = Vector2.ONE * (pixel_tela / s)


## Função pura (testada): pixels de tela por pixel de arte, sempre inteiro e >= 1.
static func escala_inteira_tela(escala_janela: float) -> int:
	return maxi(1, roundi(ARTE.ESCALA_ARTE_MUNDO * escala_janela))


## Zoom da câmera para 1 pixel de arte virar exatamente "pixel_tela" pixels de tela.
static func zoom_camera(px_tela: int, escala_janela: float) -> float:
	return float(px_tela) / (ARTE.ESCALA_ARTE_MUNDO * escala_janela)


## Função pura (testada): separa o deslocamento da câmera em parte INTEIRA (pixels de arte,
## vai para o buffer) e FRAÇÃO (pixels de tela, desloca a imagem ampliada).
## "origem" = onde a origem do mundo cai na tela, em pixels de tela.
## Devolve origem_buffer (inteiro, em pixels de arte) e canto_tela (onde o pixel 0,0 do
## buffer cai na tela; sempre entre -px_tela e 0, por isso o buffer tem 1 pixel de folga
## em cada lado).
static func composicao(origem: Vector2, px_tela: int) -> Dictionary:
	var k: Vector2 = (origem / px_tela).floor() + Vector2.ONE
	return {"origem_buffer": k, "canto_tela": origem - k * px_tela}
