class_name Arena
extends Node2D
## Monta o mapa em pixel art. Desde 2026-11-25 (ESCOPO §5 Etapa 2b) o mapa padrão é a orla
## da LAGOA de Maricá, montada por ArenaMarica (scripts/entidades/arena_marica.gd).
## Com config/arena.gd USAR_MAPA_MARICA = false, monta a praia de MAR antiga (fallback):
## mar animado no topo, beira com espuma, areia, meio-fio e calçadão embaixo, mais coqueiros,
## guarda-sóis, toalhas e quiosques. Tudo com semente fixa (o mapa é igual em toda partida).
## Usa TileMapLayer (Godot 4.3). Sem o tileset, cai no desenho simples de areia e mar.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/arena.gd")

var _rng := RandomNumberGenerator.new()
var _usa_fallback: bool = false
## ids das fontes de tile dentro do TileSet
var _fonte_orla: int = -1
var _fonte_mar: int = -1
var _fonte_beira: int = -1

## Camada de TELA CHEIA na frente do personagem: a copa da amendoeira, o poste e o quiosque
## aparecem aqui quando o personagem passa atrás deles (ver ArenaMarica).
@export var camada_frente: Node2D


func _ready() -> void:
	_rng.seed = CFG.SEMENTE_DECORACAO
	if CFG.USAR_MAPA_MARICA:
		# ESCOPO §5 Etapa 2.6: orla "viva" (dia e noite, vento, ciclistas), com chão e objetos
		# novos ou antigos conforme as chaves de config/arena.gd
		var marica := ArenaViva.new()
		marica.camada_frente = camada_frente
		add_child(marica)
		return
	var camada := _criar_camada_tiles()
	if camada == null:
		_usa_fallback = true
		queue_redraw()
		return
	add_child(camada)
	_pintar_tiles(camada)
	_espalhar_decoracao()


func _criar_camada_tiles() -> TileMapLayer:
	var orla: Texture2D = ARTE.textura(ARTE.TILESET_ORLA)
	if orla == null:
		return null
	var ts := TileSet.new()
	ts.tile_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
	_fonte_orla = ts.add_source(_fonte_atlas(orla, [
		CFG.TILE_AREIA[0], CFG.TILE_AREIA[1], CFG.TILE_AREIA_CONCHA, CFG.TILE_AREIA_MOLHADA,
		CFG.TILE_CALCADAO[0], CFG.TILE_CALCADAO[1], CFG.TILE_MEIO_FIO,
	]))
	_fonte_mar = _fonte_animada(ts, ARTE.MAR_ANIM)
	_fonte_beira = _fonte_animada(ts, ARTE.BEIRA_ANIM)
	var camada := TileMapLayer.new()
	camada.tile_set = ts
	camada.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	camada.z_index = -10 # sempre embaixo de itens, gemas e jogador
	return camada


func _fonte_atlas(tex: Texture2D, tiles: Array) -> TileSetAtlasSource:
	var fonte := TileSetAtlasSource.new()
	fonte.texture = tex
	fonte.texture_region_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
	for coord in tiles:
		fonte.create_tile(coord)
	return fonte


## Folha de 4 quadros lado a lado vira UM tile animado (o Godot troca o quadro sozinho).
func _fonte_animada(ts: TileSet, caminho: String) -> int:
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return -1
	var fonte := _fonte_atlas(tex, [Vector2i.ZERO])
	fonte.set_tile_animation_frames_count(Vector2i.ZERO, CFG.QUADROS_ANIM_MAR)
	for i in CFG.QUADROS_ANIM_MAR:
		fonte.set_tile_animation_frame_duration(Vector2i.ZERO, i, CFG.SEG_POR_QUADRO_MAR)
	return ts.add_source(fonte)


## Linha a linha, de cima para baixo: mar, beira, areia molhada, areia, meio-fio, calçadão.
func _pintar_tiles(camada: TileMapLayer) -> void:
	var linha_beira: int = CFG.LINHAS_MAR
	var linha_meio_fio: int = CFG.LINHAS - CFG.LINHAS_CALCADAO - 1
	for y in CFG.LINHAS:
		for x in CFG.COLUNAS:
			var c := Vector2i(x, y)
			if y < linha_beira:
				_pintar_animado(camada, c, _fonte_mar)
			elif y == linha_beira:
				_pintar_animado(camada, c, _fonte_beira)
			elif y == linha_beira + 1:
				camada.set_cell(c, _fonte_orla, CFG.TILE_AREIA_MOLHADA)
			elif y < linha_meio_fio:
				camada.set_cell(c, _fonte_orla, _tile_de_areia())
			elif y == linha_meio_fio:
				camada.set_cell(c, _fonte_orla, CFG.TILE_MEIO_FIO)
			else:
				camada.set_cell(c, _fonte_orla, CFG.TILE_CALCADAO[(x + y) % CFG.TILE_CALCADAO.size()])


func _pintar_animado(camada: TileMapLayer, c: Vector2i, fonte: int) -> void:
	if fonte >= 0:
		camada.set_cell(c, fonte, Vector2i.ZERO)


func _tile_de_areia() -> Vector2i:
	if _rng.randf() < CFG.CHANCE_CONCHA:
		return CFG.TILE_AREIA_CONCHA
	return CFG.TILE_AREIA[_rng.randi_range(0, CFG.TILE_AREIA.size() - 1)]


# --- Decoração ---

func _espalhar_decoracao() -> void:
	var ocupados: Array[Vector2] = [Vector2(CFG.LARGURA, CFG.ALTURA) * 0.5]
	var pedidos := {
		ARTE.QUIOSQUE: CFG.QTD_QUIOSQUES,
		ARTE.COQUEIRO: CFG.QTD_COQUEIROS,
		ARTE.GUARDA_SOL: CFG.QTD_GUARDA_SOIS,
		ARTE.TOALHA: CFG.QTD_TOALHAS,
	}
	for caminho in pedidos:
		var tex: Texture2D = ARTE.textura(caminho)
		if tex == null:
			continue
		for i in pedidos[caminho]:
			var p: Vector2 = _ponto_livre(ocupados)
			ocupados.append(p)
			var s := Sprite2D.new()
			s.texture = tex
			s.scale = Vector2.ONE * CFG.ESCALA_CENARIO
			s.offset.y = -tex.get_height() * 0.5 # a "base" do objeto fica no ponto sorteado
			s.position = p
			s.z_index = -5
			add_child(s)


## Ponto na areia longe das outras decorações (até algumas tentativas).
func _ponto_livre(ocupados: Array[Vector2]) -> Vector2:
	var tile_px: float = CFG.TAMANHO_TILE * CFG.ESCALA_CENARIO
	var topo: float = (CFG.LINHAS_MAR + 1 + CFG.LINHAS_LIVRES_BEIRA) * tile_px
	var base: float = CFG.ALTURA - (CFG.LINHAS_CALCADAO + 1) * tile_px
	var p := Vector2.ZERO
	for tentativa in CFG.TENTATIVAS_DECORACAO:
		p = Vector2(_rng.randf_range(tile_px, CFG.LARGURA - tile_px), _rng.randf_range(topo, base))
		var livre := true
		for o in ocupados:
			if p.distance_to(o) < CFG.DISTANCIA_MIN_DECORACAO:
				livre = false
				break
		if livre:
			return p
	return p


func _draw() -> void:
	if not _usa_fallback:
		return
	draw_rect(Rect2(0, 0, CFG.LARGURA, CFG.ALTURA), CFG.COR_AREIA)
	draw_rect(Rect2(0, 0, CFG.LARGURA, CFG.ALTURA_LAGOA), CFG.COR_MAR)
	draw_rect(Rect2(0, 0, CFG.LARGURA, CFG.ALTURA), CFG.COR_BORDA, false, Config.JUICE.ESPESSURA_CONTORNO * 2.0)
