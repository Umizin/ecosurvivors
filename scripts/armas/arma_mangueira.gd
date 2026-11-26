class_name ArmaMangueira
extends ArmaBase
## EVOLUÇÃO do jato (jato nível 5 + Cadência, ESCOPO §5 Etapa 1.5): mangueira de pressão.
## Em vez de projéteis, N feixes CONTÍNUOS, cada um preso a um dos itens mais próximos;
## o dano entra em "ticks".

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")

var _tempo_tick: float = 0.0
var _alvos: Array[Residuo] = []
var _feixes: Array[Line2D] = []
## Quadros do jato animado como texturas soltas (a Line2D precisa de textura repetível)
var _quadros_feixe: Array[Texture2D] = []
var _tempo_anim: float = 0.0


func _ready() -> void:
	_quadros_feixe = _recortar_quadros(ARTE.MANGUEIRA_JATO_ANIM, ARTE.MANGUEIRA_JATO_QUADROS)
	_garantir_feixes()


func qtd_feixes() -> int:
	return CFG.MANGUEIRA_FEIXES + projeteis_extra


## Mochila: cria as linhas que faltam (nunca tira; os itens só acumulam).
func _ao_mudar_nivel() -> void:
	if is_inside_tree():
		_garantir_feixes()


func _garantir_feixes() -> void:
	while _feixes.size() < qtd_feixes():
		var linha := Line2D.new()
		linha.width = CFG.MANGUEIRA_LARGURA_FEIXE
		linha.visible = false
		if not _quadros_feixe.is_empty():
			linha.texture = _quadros_feixe[0]
			linha.texture_mode = Line2D.LINE_TEXTURE_TILE
			linha.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			linha.width = _quadros_feixe[0].get_height() * JUICE.ESCALA_SPRITE_ARMA
		add_child(linha)
		_feixes.append(linha)


func _process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	global_position = jogador.global_position
	_escolher_alvos()
	_atualizar_feixes(delta)
	_tempo_tick += delta
	if _tempo_tick < intervalo(CFG.MANGUEIRA_INTERVALO_TICK_SEG):
		return
	_tempo_tick = 0.0
	for alvo in _alvos:
		golpear(alvo, CFG.MANGUEIRA_DANO)


## Os N itens mais próximos (um por feixe).
func _escolher_alvos() -> void:
	_alvos = mais_proximos(jogador.global_position, get_tree().get_nodes_in_group("residuos"), CFG.MANGUEIRA_ALCANCE, qtd_feixes())


func _atualizar_feixes(delta: float) -> void:
	_tempo_anim += delta
	var quadro: Texture2D = null
	if not _quadros_feixe.is_empty():
		var i: int = int(_tempo_anim * JUICE.FPS_ARMA_EVOLUCAO) % _quadros_feixe.size()
		quadro = _quadros_feixe[i]
	for i in _feixes.size():
		var linha: Line2D = _feixes[i]
		if i >= _alvos.size():
			linha.visible = false
			continue
		linha.visible = true
		linha.default_color = cor_arma()
		if quadro:
			linha.texture = quadro
		linha.points = PackedVector2Array([Vector2.ZERO, _alvos[i].global_position - global_position])


## Recorta a spritesheet em texturas independentes (ImageTexture), uma por quadro.
static func _recortar_quadros(caminho: String, qtd: int) -> Array[Texture2D]:
	var saida: Array[Texture2D] = []
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return saida
	var img: Image = tex.get_image()
	img.decompress()
	@warning_ignore("integer_division")
	var largura: int = img.get_width() / qtd
	for i in qtd:
		saida.append(ImageTexture.create_from_image(img.get_region(Rect2i(i * largura, 0, largura, img.get_height()))))
	return saida
