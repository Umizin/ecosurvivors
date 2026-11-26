class_name ArenaMarica
extends Node2D
## A orla da LAGOA de Maricá (ESCOPO §5 Etapa 2b, 2026-11-25). Só aparência: nenhuma regra.
## De cima para baixo: montanhas ao fundo (parallax) > lagoa animada > beira > areia molhada
## > areia com quadras de vôlei > meio-fio > calçadão com "MARICÁ" no piso > ciclovia
## vermelha > meio-fio > asfalto. Props: postes com bandeirinha, amendoeiras, quiosques,
## bancos, lixeiras da orla, bicicletário e barcos de pesca. Números em config/arena.gd.
##
## Por que os props altos têm uma CÓPIA na camada da frente: o personagem é desenhado em tela
## cheia, POR CIMA da imagem do mundo (ver scripts/ui/mundo_pixel.gd). Sem a cópia ele
## sempre ficaria na frente da árvore. A cópia só aparece quando ele está ATRÁS do prop
## (acima do pé) e encostado nele: aí a copa/poste cobre o personagem, como no mundo real.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/arena.gd")

## Camada de tela cheia desenhada depois do personagem (cenas/jogo.tscn: FrenteCenario)
var camada_frente: Node2D = null
var _rng := RandomNumberGenerator.new()
var _fonte_atlas: int = -1
var _fonte_lagoa: int = -1
var _fonte_beira: int = -1
var _montanhas: Sprite2D = null
var _props: Node2D = null
## Cópias da frente: [{"no": Node2D, "area": Rect2, "pe_y": float}]
var _frentes: Array[Dictionary] = []
var _usa_fallback: bool = false


func _ready() -> void:
	_rng.seed = CFG.SEMENTE_DECORACAO
	var camada := _criar_camada_tiles()
	if camada == null:
		_usa_fallback = true
		queue_redraw()
		return
	add_child(camada)
	_criar_montanhas()
	_criar_letreiros(CFG.LETREIROS_COLUNA)
	_props = Node2D.new()
	_props.y_sort_enabled = true # props sobrepostos: o de baixo (pé mais baixo) na frente
	_props.z_index = -5
	add_child(_props)
	_pintar_faixas(camada)
	for q in CFG.QUADRAS:
		_pintar_quadra(camada, q)
	_criar_props()


## Ciclo de dia e noite (ESCOPO §5 Etapa 2.6): o mapa escuta e se tinge (ver aplicar_ambiente).
func _enter_tree() -> void:
	if not Eventos.ambiente_mudou.is_connected(aplicar_ambiente):
		Eventos.ambiente_mudou.connect(aplicar_ambiente)


## Arte antiga: só tinge o mapa inteiro e as cópias da frente (sem postes acesos nem reflexo).
## A ArenaViva sobrescreve com lagoa refletindo o céu e postes que acendem.
func aplicar_ambiente(cor_cenario: Color, _cor_lagoa: Color, _noite: float, _fracao: float) -> void:
	modulate = cor_cenario
	if camada_frente:
		camada_frente.modulate = cor_cenario


# --- Tiles ---

func _criar_camada_tiles() -> TileMapLayer:
	var tex: Texture2D = ARTE.textura(ARTE.TILESET_MARICA)
	if tex == null:
		return null
	var ts := TileSet.new()
	ts.tile_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
	var atlas := _nova_fonte(tex)
	@warning_ignore("integer_division")
	for linha in tex.get_height() / CFG.TAMANHO_TILE:
		@warning_ignore("integer_division")
		for coluna in tex.get_width() / CFG.TAMANHO_TILE:
			atlas.create_tile(Vector2i(coluna, linha))
	_fonte_atlas = ts.add_source(atlas)
	_fonte_lagoa = _fonte_animada(ts, ARTE.LAGOA_VAR_ANIM, CFG.MARICA_VARIACOES_LAGOA)
	_fonte_beira = _fonte_animada(ts, ARTE.BEIRA_LAGOA_ANIM, 1)
	var camada := TileMapLayer.new()
	camada.tile_set = ts
	camada.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	camada.z_index = -10 # sempre embaixo de itens, gemas e props
	return camada


func _nova_fonte(tex: Texture2D) -> TileSetAtlasSource:
	var fonte := TileSetAtlasSource.new()
	fonte.texture = tex
	fonte.texture_region_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
	return fonte


## Folha com "variacoes" linhas de 4 quadros: cada linha vira UM tile animado. Os tiles
## começam a animação em tempos sorteados, então a água não "pisca" toda junta.
func _fonte_animada(ts: TileSet, caminho: String, variacoes: int) -> int:
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return -1
	var fonte := _nova_fonte(tex)
	for v in variacoes:
		var c := Vector2i(0, v)
		fonte.create_tile(c)
		fonte.set_tile_animation_frames_count(c, CFG.QUADROS_ANIM_MAR)
		fonte.set_tile_animation_mode(c, TileSetAtlasSource.TILE_ANIMATION_MODE_RANDOM_START_TIMES)
		for i in CFG.QUADROS_ANIM_MAR:
			fonte.set_tile_animation_frame_duration(c, i, CFG.SEG_POR_QUADRO_MAR)
	return ts.add_source(fonte)


func _pintar_faixas(camada: TileMapLayer) -> void:
	for y in CFG.LINHAS:
		for x in CFG.COLUNAS:
			var c := Vector2i(x, y)
			if y < CFG.MARICA_LINHA_BEIRA:
				# Sob as montanhas também tem lagoa (se o PNG do fundo faltar, fica água)
				if _fonte_lagoa >= 0:
					camada.set_cell(c, _fonte_lagoa, Vector2i(0, _rng.randi_range(0, CFG.MARICA_VARIACOES_LAGOA - 1)))
			elif y == CFG.MARICA_LINHA_BEIRA:
				if _fonte_beira >= 0:
					camada.set_cell(c, _fonte_beira, Vector2i.ZERO)
			else:
				camada.set_cell(c, _fonte_atlas, _tile_terra(x, y))


## Tile fixo (sem animação) de uma célula abaixo da beira, pela faixa em que ela está.
func _tile_terra(x: int, y: int) -> Vector2i:
	if y == CFG.MARICA_LINHA_MOLHADA:
		return CFG.MARICA_AREIA_MOLHADA
	if y < CFG.MARICA_LINHA_MEIO_FIO:
		return _sortear(CFG.MARICA_AREIA)
	if y == CFG.MARICA_LINHA_MEIO_FIO:
		return CFG.MARICA_MEIO_FIO_AREIA
	if y < CFG.MARICA_LINHA_CICLOVIA:
		return _sortear(CFG.MARICA_CALCADAO)
	if y == CFG.MARICA_LINHA_CICLOVIA:
		return CFG.MARICA_CICLOVIA_BORDA_CIMA
	if y == CFG.MARICA_LINHA_CICLOVIA + 1:
		@warning_ignore("integer_division") # a bicicleta no meio de cada trecho
		var bici: bool = x % CFG.MARICA_COLUNAS_ENTRE_BICICLETAS == CFG.MARICA_COLUNAS_ENTRE_BICICLETAS / 2
		return CFG.MARICA_CICLOVIA_BICICLETA if bici else CFG.MARICA_CICLOVIA_FAIXA
	if y == CFG.MARICA_LINHA_CICLOVIA + 2:
		return CFG.MARICA_CICLOVIA_BORDA_BAIXO
	if y == CFG.MARICA_LINHA_MEIO_FIO_RUA:
		return CFG.MARICA_MEIO_FIO_RUA
	if y == CFG.MARICA_LINHA_ASFALTO:
		return CFG.MARICA_ASFALTO_FAIXA
	return CFG.MARICA_ASFALTO[1] if _rng.randf() < CFG.MARICA_CHANCE_REMENDO else CFG.MARICA_ASFALTO[0]


func _sortear(lista: Array[Vector2i]) -> Vector2i:
	return lista[_rng.randi_range(0, lista.size() - 1)]


## Quadra de vôlei: retângulo de linhas na areia + a rede atravessando o meio.
## com_rede = false: só as linhas (a ArenaViva põe a rede, antiga ou nova, à parte).
func _pintar_quadra(camada: TileMapLayer, canto: Vector2i, com_rede: bool = true) -> void:
	var x0: int = canto.x
	var y0: int = CFG.MARICA_LINHA_AREIA + canto.y
	var x1: int = x0 + CFG.QUADRA_COLUNAS - 1
	var y1: int = y0 + CFG.QUADRA_LINHAS - 1
	for x in range(x0 + 1, x1):
		camada.set_cell(Vector2i(x, y0), _fonte_atlas, CFG.MARICA_QUADRA_H)
		camada.set_cell(Vector2i(x, y1), _fonte_atlas, CFG.MARICA_QUADRA_H)
	for y in range(y0 + 1, y1):
		camada.set_cell(Vector2i(x0, y), _fonte_atlas, CFG.MARICA_QUADRA_V)
		camada.set_cell(Vector2i(x1, y), _fonte_atlas, CFG.MARICA_QUADRA_V)
	camada.set_cell(Vector2i(x0, y0), _fonte_atlas, CFG.MARICA_QUADRA_CANTO_SE)
	camada.set_cell(Vector2i(x1, y0), _fonte_atlas, CFG.MARICA_QUADRA_CANTO_SD)
	camada.set_cell(Vector2i(x0, y1), _fonte_atlas, CFG.MARICA_QUADRA_CANTO_IE)
	camada.set_cell(Vector2i(x1, y1), _fonte_atlas, CFG.MARICA_QUADRA_CANTO_ID)
	# As linhas passam no MEIO dos tiles: o centro da quadra fica no meio das colunas
	var centro := Vector2((x0 + x1 + 1) * 0.5, y0 + CFG.QUADRA_LINHAS * 0.5) * CFG.TILE_MUNDO
	if com_rede:
		_adicionar_prop(ARTE.textura(ARTE.REDE_VOLEI), null, CFG.PE_REDE_VOLEI, centro)


# --- Fundo e piso ---

## Montanhas repetidas na horizontal. A posição anda com a câmera (ver _process).
func _criar_montanhas() -> void:
	var tex: Texture2D = ARTE.textura(ARTE.MONTANHAS_FUNDO)
	if tex == null:
		return
	_montanhas = Sprite2D.new()
	_montanhas.texture = tex
	_montanhas.centered = false
	_montanhas.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_montanhas.region_enabled = true
	var periodo: float = tex.get_width() * CFG.ESCALA_CENARIO
	_montanhas.region_rect = Rect2(0, 0, (CFG.LARGURA + periodo) / CFG.ESCALA_CENARIO, tex.get_height())
	_montanhas.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	_montanhas.z_index = -9
	_pai_cenario().add_child(_montanhas)


## colunas: onde pintar (a ArenaViva tira um quando o letreiro 3D pequeno ocupa o lugar).
func _criar_letreiros(colunas: Array[float]) -> void:
	var tex: Texture2D = ARTE.textura(ARTE.LETREIRO_MARICA)
	if tex == null:
		return
	var y: float = (CFG.MARICA_LINHA_CALCADAO + CFG.MARICA_LINHAS_CALCADAO * 0.5) * CFG.TILE_MUNDO
	for coluna in colunas:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2.ONE * CFG.ESCALA_CENARIO
		s.position = Vector2(coluna * CFG.TILE_MUNDO, y)
		s.z_index = -9 # pintado no piso: embaixo de tudo que anda
		_pai_cenario().add_child(s)


## Onde ficam o fundo e as pinturas do chão (a ArenaViva põe num nó que recebe a luz do dia).
func _pai_cenario() -> Node:
	return self


# --- Props ---

func _criar_props() -> void:
	var topo_calcadao: float = CFG.MARICA_LINHA_CALCADAO * CFG.TILE_MUNDO
	var postes: SpriteFrames = ARTE.quadros(ARTE.POSTE_BANDEIRA_ANIM, CFG.QUADROS_POSTE, CFG.FPS_POSTE)
	var x: float = CFG.POSTE_PRIMEIRA_COLUNA
	while x < CFG.COLUNAS:
		_adicionar_prop(null, postes, CFG.PE_POSTE, Vector2(x, 0) * CFG.TILE_MUNDO + Vector2(0, topo_calcadao + CFG.POSTE_LINHA * CFG.TILE_MUNDO))
		x += CFG.POSTE_INTERVALO_COLUNAS
	_linha_de_props(ARTE.AMENDOEIRA, CFG.PE_AMENDOEIRA, CFG.AMENDOEIRAS_COLUNA, topo_calcadao + CFG.AMENDOEIRA_LINHA * CFG.TILE_MUNDO)
	var y_banco: float = topo_calcadao + CFG.BANCO_LINHA * CFG.TILE_MUNDO
	_linha_de_props(ARTE.BANCO, Vector2.INF, CFG.BANCOS_COLUNA, y_banco)
	var lixeiras: Array[float] = []
	for c in CFG.BANCOS_COLUNA:
		lixeiras.append(c + CFG.LIXEIRA_DESLOCAMENTO_COLUNAS)
	_linha_de_props(ARTE.LIXEIRA_ORLA, Vector2.INF, lixeiras, y_banco)
	_linha_de_props(ARTE.BICICLETARIO, Vector2.INF, CFG.BICICLETARIOS_COLUNA, y_banco)
	var y_quiosque: float = (CFG.MARICA_LINHA_AREIA + CFG.QUIOSQUE_LINHA_AREIA) * CFG.TILE_MUNDO
	_linha_de_props(ARTE.QUIOSQUE_MARICA, CFG.PE_QUIOSQUE, CFG.QUIOSQUES_COLUNA, y_quiosque)
	var barco: Texture2D = ARTE.textura(ARTE.BARCO_PESCA)
	if barco:
		_criar_barcos(barco, Vector2(barco.get_width() * 0.5, barco.get_height()))


## Vários props iguais na mesma linha. pe = Vector2.INF -> pé no meio da borda de baixo.
func _linha_de_props(caminho: String, pe: Vector2, colunas: Array, y: float) -> void:
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return
	var ancora: Vector2 = pe if pe != Vector2.INF else Vector2(tex.get_width() * 0.5, tex.get_height())
	for coluna in colunas:
		_adicionar_prop(tex, null, ancora, Vector2(float(coluna) * CFG.TILE_MUNDO, y))


func _criar_barcos(tex: Texture2D, pe: Vector2) -> void:
	for b in CFG.BARCOS:
		var p := Vector2(b.x, CFG.MARICA_LINHAS_MONTANHA + b.y) * CFG.TILE_MUNDO
		var barco: Node2D = _adicionar_prop(tex, null, pe, p)
		# Balanço lento na água (só visual)
		var t := barco.create_tween().set_loops()
		var meio: float = CFG.PERIODO_BALANCO_BARCO_SEG * 0.5
		var desce: float = CFG.BALANCO_BARCO_PX * CFG.ESCALA_CENARIO
		t.tween_property(barco, "position:y", p.y + desce, meio).set_trans(Tween.TRANS_SINE)
		t.tween_property(barco, "position:y", p.y, meio).set_trans(Tween.TRANS_SINE)


## Cria o prop (textura OU animação) com o pé em "posicao". Props altos ganham a cópia da
## frente (guardada no meta "frente" do nó, para quem precisa trocar a textura nas duas).
## "material" = shader do vento (ArenaViva), igual na cópia. Devolve o nó criado (ou um
## nó vazio, se a arte não existe).
func _adicionar_prop(tex: Texture2D, quadros: SpriteFrames, pe: Vector2, posicao: Vector2, material: Material = null) -> Node2D:
	var no: Node2D = _visual_prop(tex, quadros, pe)
	no.material = material
	no.position = posicao
	_props.add_child(no)
	var altura: float = tex.get_height() if tex else (quadros.get_frame_texture("default", 0).get_height() if quadros else 0.0)
	if camada_frente and altura > CFG.ALTURA_PROP_ALTO_PX:
		var frente: Node2D = _visual_prop(tex, quadros, pe)
		frente.material = material
		frente.position = posicao
		no.set_meta("frente", frente)
		frente.visible = false
		camada_frente.add_child(frente)
		var largura: float = tex.get_width() if tex else quadros.get_frame_texture("default", 0).get_width()
		var area := Rect2(posicao - pe * CFG.ESCALA_CENARIO, Vector2(largura, altura) * CFG.ESCALA_CENARIO)
		_frentes.append({"no": frente, "area": area, "pe_y": posicao.y})
	return no


func _visual_prop(tex: Texture2D, quadros: SpriteFrames, pe: Vector2) -> Node2D:
	if quadros:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = quadros
		anim.centered = false
		anim.offset = -pe
		anim.scale = Vector2.ONE * CFG.ESCALA_CENARIO
		anim.play("default")
		return anim
	if tex == null:
		return Node2D.new()
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.offset = -pe
	s.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	return s


# --- A cada quadro: parallax e props na frente do personagem ---

func _process(_delta: float) -> void:
	var camera: Camera2D = get_viewport().get_camera_2d()
	if _montanhas and camera:
		_montanhas.position.x = posicao_parallax(camera.get_screen_center_position().x, _montanhas.texture.get_width() * CFG.ESCALA_CENARIO)
	var jogador := get_tree().get_first_node_in_group("jogador") as Jogador
	if jogador == null:
		return
	var p: Vector2 = jogador.posicao_desenhada()
	for f in _frentes:
		(f["no"] as Node2D).visible = esta_atras(p, f["area"], f["pe_y"])


## Função pura (testada): posição x do fundo repetido. Ele anda FATOR da câmera (parece
## longe) e é deslocado em períodos inteiros para sempre cobrir a tela.
static func posicao_parallax(camera_x: float, periodo: float) -> float:
	return fposmod(camera_x * CFG.PARALLAX_MONTANHAS, periodo) - periodo


## Função pura (testada): o personagem está ATRÁS do prop (acima do pé) e encostado nele?
static func esta_atras(p: Vector2, area: Rect2, pe_y: float) -> bool:
	return p.y < pe_y and area.grow(CFG.TILE_MUNDO * 0.5).has_point(p)


## Sem o tileset: faixas de cor (o jogo continua jogável e legível).
func _draw() -> void:
	if not _usa_fallback:
		return
	var t: float = CFG.TILE_MUNDO
	draw_rect(Rect2(0, 0, CFG.LARGURA, CFG.ALTURA), CFG.COR_AREIA)
	draw_rect(Rect2(0, 0, CFG.LARGURA, CFG.MARICA_LINHAS_MONTANHA * t), CFG.COR_MONTANHA)
	draw_rect(Rect2(0, CFG.MARICA_LINHAS_MONTANHA * t, CFG.LARGURA, CFG.ALTURA_LAGOA - CFG.MARICA_LINHAS_MONTANHA * t), CFG.COR_LAGOA)
	draw_rect(Rect2(0, CFG.MARICA_LINHA_CALCADAO * t, CFG.LARGURA, CFG.MARICA_LINHAS_CALCADAO * t), CFG.COR_CALCADAO)
	draw_rect(Rect2(0, CFG.MARICA_LINHA_CICLOVIA * t, CFG.LARGURA, 3 * t), CFG.COR_CICLOVIA)
	draw_rect(Rect2(0, CFG.MARICA_LINHA_MEIO_FIO_RUA * t, CFG.LARGURA, CFG.ALTURA - CFG.MARICA_LINHA_MEIO_FIO_RUA * t), CFG.COR_ASFALTO)
