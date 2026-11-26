class_name ArenaViva
extends ArenaMarica
## A orla da lagoa de Maricá "viva" (ESCOPO §5 Etapa 2.6, 2026-11-25). Só aparência: nenhuma
## regra. Mesmas faixas e mesma área jogável do mapa antigo, com dia e noite, postes que
## acendem, vento e ciclistas. A arte vem de escolhas independentes de config/arena.gd:
##   CHAO_PIXELLAB -> chão em tiles Wang (ChaoWang) ou o tileset antigo + montanhas
##   OBJETO_NOVO   -> objeto a objeto: o do PixelLab (marica_pixellab/) ou o antigo (marica/)
## Qualquer combinação funciona (o usuário escolhe vendo no jogo). Herda de ArenaMarica a
## montagem do chão antigo, o "passar por trás" dos props altos e o balanço dos barcos.
##
## Camadas (de baixo para cima):
##   _lagoa  (tiles com água; shader que soma a cor do CÉU na água: reflete o pôr do sol)
##   _cenario: chão, montanhas, pinturas do chão e _props (y-sort; os ciclistas entram aqui)
##   _luzes  (halos aditivos dos postes e do jogador; NÃO são tingidos, senão a luz apagaria)
##   _luzes_alto (brilho da luminária do poste antigo, por cima dos props)

const AMB = preload("res://scripts/config/ambiente.gd")
const SHADER_LAGOA = preload("res://shaders/lagoa_reflexo.gdshader")

## Escolha da arte. Começam nas constantes do config; a ferramenta de captura troca antes de
## abrir o jogo (tests/simulacao/simular.gd mapa_antigo=1) para comparar as duas versões.
static var chao_pixellab: bool = CFG.CHAO_PIXELLAB
## nome do objeto -> true (arte nova) / false (antiga). Cópia: a captura e o teste trocam.
static var objeto_novo: Dictionary = CFG.OBJETO_NOVO.duplicate()

var chao_novo: bool = false
var _cenario: Node2D = null
var _lagoa: TileMapLayer = null
var _luzes: Node2D = null
## Brilho das luminárias (no alto): por cima dos props, também sem a cor da noite
var _luzes_alto: Node2D = null
var _vento: Vento = null
## Postes da esquerda para a direita: [{"no", "apagado", "aceso", "halo", "brilho", "ligado"}]
var _postes: Array[Dictionary] = []
var _halo_jogador: Sprite2D = null
var _tex_luz: Texture2D = null
var _noite: float = 0.0


# --- Funções puras (testadas no GUT) ---

## Usa a arte nova só com a chave ligada E o PNG presente (sem ele, a antiga).
static func escolher_novo(ligado: bool, arte_existe: bool) -> bool:
	return ligado and arte_existe


## true se o objeto (chave de OBJETO_NOVO) usa a arte nova: escolhido E o PNG existe.
static func usa_novo(nome: String, arquivo: String) -> bool:
	return escolher_novo(bool(objeto_novo.get(nome, false)), ResourceLoader.exists(CFG.PASTA_CENARIO_PIXELLAB + arquivo))


static func textura(arquivo: String) -> Texture2D:
	return ARTE.textura(CFG.PASTA_CENARIO_PIXELLAB + arquivo)


func _ready() -> void:
	_rng.seed = CFG.SEMENTE_DECORACAO
	chao_novo = escolher_novo(chao_pixellab, ChaoWang.folhas_existem())
	_vento = Vento.new()
	add_child(_vento)
	_tex_luz = textura_luz()
	_cenario = Node2D.new()
	add_child(_cenario)
	_luzes = Node2D.new()
	_luzes.z_index = -8 # em cima do chão e das pinturas, embaixo dos props e de quem anda
	add_child(_luzes)
	_luzes_alto = Node2D.new()
	_luzes_alto.z_index = -4 # logo acima dos props (-5), embaixo de quem anda (0)
	add_child(_luzes_alto)
	_props = Node2D.new()
	_props.y_sort_enabled = true # o de pé mais baixo fica na frente
	_props.z_index = -5
	_props.add_to_group(AMB.GRUPO_CAMADA_DECORACAO) # os ciclistas entram aqui
	_cenario.add_child(_props)
	if chao_novo:
		_montar_chao_novo()
	else:
		_montar_chao_antigo()
	_criar_objetos()
	_halo_jogador = _novo_halo(AMB.RAIO_LUZ_JOGADOR_PX, AMB.COR_LUZ_JOGADOR)


func _pai_cenario() -> Node:
	return _cenario


## A lagoa fica numa camada própria, fora do _cenario: o shader aplica a luz e o reflexo.
func _usar_lagoa(camada: TileMapLayer) -> void:
	_lagoa = camada
	var mat := ShaderMaterial.new()
	mat.shader = SHADER_LAGOA
	mat.set_shader_parameter("margem_agua", AMB.MARGEM_COR_AGUA)
	_lagoa.material = mat
	add_child(_lagoa)


# --- Chão NOVO (tiles Wang) ---

func _montar_chao_novo() -> void:
	var camadas: Dictionary = ChaoWang.montar(_rng)
	_usar_lagoa(camadas["lagoa"])
	_cenario.add_child(camadas["chao"])
	var faixa: Texture2D = ARTE.textura(CFG.PASTA_TILES_PIXELLAB + CFG.PIXELLAB_FAIXA_CICLOVIA)
	if faixa:
		for x in CFG.COLUNAS:
			_pintura(faixa, Vector2(x, CFG.LINHA_FAIXA_CICLOVIA) * CFG.TILE_MUNDO)
	var piso: Texture2D = textura(CFG.PL_MARICA_PISO)
	if piso:
		var y: float = (CFG.MARICA_LINHA_CALCADAO + CFG.MARICA_LINHAS_CALCADAO * 0.5) * CFG.TILE_MUNDO
		for coluna in CFG.LETREIROS_COLUNA:
			_pintura(piso, Vector2(coluna * CFG.TILE_MUNDO, y) - Vector2(piso.get_size()) * 0.5 * CFG.ESCALA_CENARIO)
	var linhas: Texture2D = textura(CFG.PL_QUADRA_LINHAS)
	if linhas:
		for q in CFG.QUADRAS:
			_pintura(linhas, _centro_quadra(q) + CFG.PL_QUADRA_DESLOCAMENTO * CFG.ESCALA_CENARIO)
	var tufo: Texture2D = textura(CFG.PL_TUFO)
	if tufo:
		for celula in camadas["grama"]:
			if _rng.randf() < CFG.CHANCE_TUFO:
				# Sorteia um ponto dentro da célula; o tufo balança no vento como a grama
				var p: Vector2 = (Vector2(celula) + Vector2(_rng.randf(), _rng.randf())) * CFG.TILE_MUNDO
				_pintura(tufo, p - CFG.PE_TUFO * CFG.ESCALA_CENARIO).material = _vento.material_vegetacao


func _pintura(tex: Texture2D, canto: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = canto
	s.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	s.z_index = -9
	_cenario.add_child(s)
	return s


# --- Chão ANTIGO (tileset_marica.png, pintado pela ArenaMarica) ---

func _montar_chao_antigo() -> void:
	var camada: TileMapLayer = _criar_camada_tiles()
	if camada == null:
		_usa_fallback = true # sem o tileset: faixas de cor (ArenaMarica._draw)
		queue_redraw()
		return
	_pintar_faixas(camada)
	for q in CFG.QUADRAS:
		_pintar_quadra(camada, q, false) # só as linhas; a rede é objeto (antiga ou nova)
	# As linhas da água (até a beira) vão para a camada da lagoa, que reflete o céu
	var lagoa := TileMapLayer.new()
	lagoa.tile_set = camada.tile_set
	lagoa.scale = camada.scale
	lagoa.z_index = camada.z_index
	for y in CFG.MARICA_LINHA_BEIRA + 1:
		for x in CFG.COLUNAS:
			var c := Vector2i(x, y)
			if camada.get_cell_source_id(c) >= 0:
				lagoa.set_cell(c, camada.get_cell_source_id(c), camada.get_cell_atlas_coords(c), camada.get_cell_alternative_tile(c))
				camada.erase_cell(c)
	_usar_lagoa(lagoa)
	_cenario.add_child(camada)
	_criar_montanhas()
	# Se o letreiro 3D pequeno vai para o calçadão, o letreiro pintado daquele trecho sai
	var com_3d: bool = usa_novo("letreiro_3d", CFG.PL_LETREIRO_3D_PEQUENO)
	_criar_letreiros(CFG.LETREIROS_COLUNA_COM_3D if com_3d else CFG.LETREIROS_COLUNA)


func _centro_quadra(canto: Vector2i) -> Vector2:
	var y0: int = CFG.MARICA_LINHA_AREIA + canto.y
	return Vector2(canto.x + CFG.QUADRA_COLUNAS * 0.5, y0 + CFG.QUADRA_LINHAS * 0.5) * CFG.TILE_MUNDO


# --- Objetos (mesmos lugares nas duas artes; a escolha é objeto a objeto) ---

## Textura e pé de um objeto na arte escolhida (nome = chave de OBJETO_NOVO), e "novo" para
## quem precisa tratar diferente (vento da rede). pe_antigo = Vector2.INF -> meio da base.
func _arte(nome: String, novo: String, pe_novo: Vector2, antigo: String, pe_antigo: Vector2) -> Dictionary:
	if usa_novo(nome, novo):
		return {"tex": textura(novo), "pe": pe_novo, "novo": true}
	var tex: Texture2D = ARTE.textura(antigo)
	var pe: Vector2 = pe_antigo
	if tex and pe == Vector2.INF:
		pe = Vector2(tex.get_width() * 0.5, tex.get_height())
	return {"tex": tex, "pe": pe, "novo": false}


func _criar_objetos() -> void:
	var topo_calcadao: float = CFG.MARICA_LINHA_CALCADAO * CFG.TILE_MUNDO
	_criar_postes(topo_calcadao + CFG.POSTE_LINHA * CFG.TILE_MUNDO)
	var arvore: Material = _vento.material_vegetacao
	_em_linha(_arte("amendoeira", CFG.PL_AMENDOEIRA, CFG.PL_PE_AMENDOEIRA, ARTE.AMENDOEIRA, CFG.PE_AMENDOEIRA), CFG.AMENDOEIRAS_COLUNA, topo_calcadao + CFG.AMENDOEIRA_LINHA * CFG.TILE_MUNDO, arvore)
	var y_banco: float = topo_calcadao + CFG.BANCO_LINHA * CFG.TILE_MUNDO
	_em_linha(_arte("banco", CFG.PL_BANCO, CFG.PL_PE_BANCO, ARTE.BANCO, Vector2.INF), CFG.BANCOS_COLUNA, y_banco)
	var lixeiras: Array[float] = []
	for c in CFG.BANCOS_COLUNA:
		lixeiras.append(c + CFG.LIXEIRA_DESLOCAMENTO_COLUNAS)
	_em_linha(_arte("lixeira", CFG.PL_LIXEIRA, CFG.PL_PE_LIXEIRA, ARTE.LIXEIRA_ORLA, Vector2.INF), lixeiras, y_banco)
	_em_linha(_arte("bicicletario", CFG.PL_BICICLETARIO, CFG.PL_PE_BICICLETARIO, ARTE.BICICLETARIO, Vector2.INF), CFG.BICICLETARIOS_COLUNA, y_banco)
	var y_quiosque: float = (CFG.MARICA_LINHA_AREIA + CFG.QUIOSQUE_LINHA_AREIA) * CFG.TILE_MUNDO
	_em_linha(_arte("quiosque", CFG.PL_QUIOSQUE, CFG.PL_PE_QUIOSQUE, ARTE.QUIOSQUE_MARICA, CFG.PE_QUIOSQUE), CFG.QUIOSQUES_COLUNA, y_quiosque)
	var rede: Dictionary = _arte("rede_volei", CFG.PL_REDE_VOLEI, CFG.PL_PE_REDE_VOLEI, ARTE.REDE_VOLEI, CFG.PE_REDE_VOLEI)
	if rede["tex"]:
		# Cada arte tem o seu vento (o desenho da rede antiga pede outro balanço)
		var vento_rede: Material = _vento.material_rede if rede["novo"] else _vento.material_rede_antiga
		for q in CFG.QUADRAS:
			_adicionar_prop(rede["tex"], null, rede["pe"], _centro_quadra(q), vento_rede)
	var barco: Dictionary = _arte("barco", CFG.PL_BARCO, CFG.PL_PE_BARCO, ARTE.BARCO_PESCA, Vector2.INF)
	if barco["tex"]:
		_criar_barcos(barco["tex"], barco["pe"])
	_criar_soltos(arvore)


## Objetos sem lugar no mapa antigo de Maricá. O coqueiro antigo é o da praia de mar (o mapa
## antigo de Maricá não tinha coqueiro). Pedras e arbustos só existem na arte nova; os arbustos
## só com o chão novo (que tem a faixa de grama).
func _criar_soltos(arvore: Material) -> void:
	var coqueiro: Dictionary = _arte("coqueiro", CFG.PL_COQUEIRO, CFG.PL_PE_COQUEIRO, ARTE.COQUEIRO, Vector2.INF)
	if coqueiro["tex"]:
		for p in CFG.PL_COQUEIROS:
			_adicionar_prop(coqueiro["tex"], null, coqueiro["pe"], p * CFG.TILE_MUNDO, arvore)
	if usa_novo("pedras", CFG.PL_PEDRAS):
		_soltos(CFG.PL_PEDRAS, CFG.PL_PE_PEDRAS, CFG.PL_PEDRAS_POS)
	if chao_novo and usa_novo("arbustos", CFG.PL_ARBUSTOS[0]):
		for i in CFG.PL_ARBUSTOS_POS.size():
			var qual: int = i % CFG.PL_ARBUSTOS.size()
			_soltos(CFG.PL_ARBUSTOS[qual], CFG.PL_PES_ARBUSTOS[qual], [CFG.PL_ARBUSTOS_POS[i]], arvore)
	_criar_letreiro_3d()


## Letreiro MARICÁ 3D, de concreto (sem vento) e sem colisão (como todo prop). Chão novo: o
## grande, na grama. Chão antigo (não tem grama): o pequeno (1/3), de pé no calçadão.
func _criar_letreiro_3d() -> void:
	if chao_novo:
		if usa_novo("letreiro_3d", CFG.PL_LETREIRO_3D):
			_soltos(CFG.PL_LETREIRO_3D, CFG.PL_PE_LETREIRO_3D, [CFG.PL_LETREIRO_3D_POS])
	elif usa_novo("letreiro_3d", CFG.PL_LETREIRO_3D_PEQUENO):
		_soltos(CFG.PL_LETREIRO_3D_PEQUENO, CFG.PL_PE_LETREIRO_3D_PEQUENO, [CFG.PL_LETREIRO_3D_PEQUENO_POS])


func _em_linha(arte: Dictionary, colunas: Array, y: float, material: Material = null) -> void:
	if arte["tex"] == null:
		return
	for coluna in colunas:
		_adicionar_prop(arte["tex"], null, arte["pe"], Vector2(float(coluna) * CFG.TILE_MUNDO, y), material)


## Props da arte nova em (coluna, linha absoluta) cada.
func _soltos(arquivo: String, pe: Vector2, posicoes: Array, material: Material = null) -> void:
	var tex: Texture2D = textura(arquivo)
	if tex == null:
		return
	for p in posicoes:
		_adicionar_prop(tex, null, pe, (p as Vector2) * CFG.TILE_MUNDO, material)


# --- Postes: apagado / aceso nas duas artes ---

func _criar_postes(y: float) -> void:
	var visual: Dictionary = _visual_poste()
	if visual.is_empty():
		return
	var x: float = CFG.POSTE_PRIMEIRA_COLUNA
	while x < CFG.COLUNAS:
		var pe := Vector2(x * CFG.TILE_MUNDO, y)
		var no: Node2D = _adicionar_prop(visual["tex"], visual["quadros"], visual["pe"], pe, visual["material"])
		var halo: Sprite2D = _novo_halo(AMB.RAIO_LUZ_POSTE_PX, AMB.COR_LUZ_POSTE)
		halo.position = pe + visual["luz"] * CFG.ESCALA_CENARIO
		var brilho: Sprite2D = null
		if not visual["novo"]: # o PNG novo aceso já tem o brilho da luminária desenhado
			brilho = _novo_halo(AMB.RAIO_BRILHO_LAMPADA_PX, AMB.COR_BRILHO_LAMPADA, false)
			brilho.position = pe + AMB.LUMINARIA_ANTIGA_DESLOCAMENTO * CFG.ESCALA_CENARIO
		_postes.append({"no": no, "apagado": visual["apagado"], "aceso": visual["aceso"], "halo": halo, "brilho": brilho, "ligado": false})
		x += CFG.POSTE_INTERVALO_COLUNAS


## Novo: Sprite2D com poste.png / poste_aceso.png e a bandeira no shader de vento.
## Antigo: animação (a bandeira já tremula nos 4 quadros) e a versão acesa CLAREADA por código.
func _visual_poste() -> Dictionary:
	if usa_novo("poste", CFG.PL_POSTE):
		var tex: Texture2D = textura(CFG.PL_POSTE)
		if tex == null:
			return {}
		var aceso: Texture2D = textura(CFG.PL_POSTE_ACESO)
		return {"tex": tex, "quadros": null, "pe": CFG.PL_PE_POSTE, "material": _vento.material_bandeira,
			"apagado": tex, "aceso": aceso if aceso else tex, "luz": AMB.DESLOCAMENTO_LUZ_POSTE, "novo": true}
	var quadros: SpriteFrames = ARTE.quadros(ARTE.POSTE_BANDEIRA_ANIM, CFG.QUADROS_POSTE, CFG.FPS_POSTE)
	if quadros == null:
		return {}
	var acesos: SpriteFrames = quadros
	var img: Image = ARTE.textura(ARTE.POSTE_BANDEIRA_ANIM).get_image()
	if img: # no modo sem tela (testes) a imagem pode não existir: fica a mesma arte + halo
		var clara := ImageTexture.create_from_image(clarear_lampada(img, CFG.QUADROS_POSTE, AMB.REGIAO_LAMPADA_ANTIGA))
		acesos = ARTE.recortar(clara, CFG.QUADROS_POSTE, CFG.FPS_POSTE)
	return {"tex": null, "quadros": quadros, "pe": CFG.PE_POSTE, "material": null,
		"apagado": quadros, "aceso": acesos, "luz": AMB.DESLOCAMENTO_LUZ_POSTE_ANTIGO, "novo": false}


## Função pura (testada): cópia da tira de quadros com o vidro da luminária (região em px de
## cada quadro) puxado para a cor da lâmpada acesa. Só pixels visíveis mudam.
static func clarear_lampada(original: Image, qtd_quadros: int, regiao: Rect2i) -> Image:
	var img: Image = original.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	@warning_ignore("integer_division") # largura de 1 quadro em pixels inteiros
	var largura: int = img.get_width() / qtd_quadros
	for q in qtd_quadros:
		for y in range(regiao.position.y, regiao.end.y):
			for x in range(regiao.position.x, regiao.end.x):
				var c: Color = img.get_pixel(q * largura + x, y)
				if c.a > 0.0:
					img.set_pixel(q * largura + x, y, Color(c.lerp(AMB.COR_LAMPADA_ACESA, AMB.FORCA_CLAREAR_LAMPADA), c.a))
	return img


# --- Luz (dia e noite) ---

## Mancha de luz em degraus (cara de pixel art), branca: a cor vem do modulate.
static func textura_luz() -> Texture2D:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array(AMB.DEGRAUS_LUZ)
	var cores := PackedColorArray()
	for a in AMB.ALFAS_LUZ:
		cores.append(Color(1, 1, 1, a))
	g.colors = cores
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = AMB.TAMANHO_TEXTURA_LUZ
	tex.height = AMB.TAMANHO_TEXTURA_LUZ
	return tex


## Halo aditivo apagado. achatado = no chão (elipse, perspectiva top-down); senão, redondo
## (brilho da luminária, no alto: fica na frente do poste).
func _novo_halo(raio_px: float, cor: Color, achatado: bool = true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex_luz
	var lado: float = raio_px * 2.0 * CFG.ESCALA_CENARIO / AMB.TAMANHO_TEXTURA_LUZ
	s.scale = Vector2(lado, lado * (AMB.ACHATAMENTO_LUZ if achatado else 1.0))
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD # luz SOMA cor ao chão escuro
	s.material = mat
	s.modulate = Color(cor, 0.0) # apagada de dia
	s.set_meta("cor", cor)
	(_luzes if achatado else _luzes_alto).add_child(s)
	return s


func aplicar_ambiente(cor_cenario: Color, cor_lagoa: Color, noite: float, fracao: float) -> void:
	if _cenario == null:
		return
	_noite = noite
	_cenario.modulate = cor_cenario
	if _lagoa:
		var mat := _lagoa.material as ShaderMaterial
		mat.set_shader_parameter("cor_cenario", cor_cenario)
		mat.set_shader_parameter("cor_reflexo", cor_lagoa)
	if camada_frente:
		camada_frente.modulate = cor_cenario
	for i in _postes.size():
		_atualizar_poste(_postes[i], CicloDia.poste_aceso(fracao, i), noite)
	_acender(_halo_jogador, noite)


func _atualizar_poste(poste: Dictionary, aceso: bool, noite: float) -> void:
	if aceso != poste["ligado"]:
		poste["ligado"] = aceso
		var arte: Variant = poste["aceso"] if aceso else poste["apagado"]
		var no_poste: Node = poste["no"]
		for no in [no_poste, no_poste.get_meta("frente") if no_poste.has_meta("frente") else null]:
			if no is Sprite2D:
				(no as Sprite2D).texture = arte
			elif no is AnimatedSprite2D:
				var anim := no as AnimatedSprite2D
				var quadro: int = anim.frame
				anim.sprite_frames = arte
				anim.play("default")
				anim.frame = quadro # sem "pular" a bandeira
	var forca: float = noite if aceso else 0.0
	_acender(poste["halo"], forca)
	_acender(poste["brilho"], 1.0 if aceso else 0.0)


func _acender(halo: Sprite2D, forca: float) -> void:
	if halo == null:
		return
	var cor: Color = halo.get_meta("cor")
	halo.modulate = Color(cor, cor.a * forca)


## Quantos postes estão acesos agora (o teste confere).
func postes_acesos() -> int:
	var n: int = 0
	for p in _postes:
		if p["ligado"]:
			n += 1
	return n


func _process(delta: float) -> void:
	super(delta)
	if _halo_jogador == null or _noite <= 0.0:
		return
	var jogador := get_tree().get_first_node_in_group("jogador") as Jogador
	if jogador:
		_halo_jogador.position = jogador.posicao_desenhada()
