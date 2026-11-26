class_name Efeitos
extends Node2D
## Juice no mundo do jogo (ESCOPO §6). Ciclo revisado em 2026-11-22: o combate não tem cor,
## então o estouro do item destruído usa uma cor NEUTRA (nunca a de uma lixeira, que só
## aparece na triagem). O confete na cor da lixeira mora na tela da triagem, junto do acerto.
## Aqui: estouro + "+N" da gema, explosão dourada quando o intruso dourado vai para a sacola
## e o "+N" da chuva de gemas da triagem. Os sprites são brancos e tingidos com modulate.
## O som fica no autoload Audio.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")

var _textura_confete: Texture2D = null


func _ready() -> void:
	# Os efeitos não andam na física (ficam parados ou sobem por tween a cada quadro):
	# fora da interpolação de física, para o "+10" subir liso e sem atraso.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_textura_confete = _primeiro_quadro(ARTE.CONFETE_ANIM, ARTE.CONFETE_QUADROS)
	Eventos.residuo_destruido.connect(_on_residuo_destruido)
	Eventos.gema_solta.connect(_on_gema_solta)
	Eventos.chuva_gemas.connect(_on_chuva_gemas)
	# ESCOPO §5 Etapa 2g: óculos de sol (crítico) e o estouro do chefe derrotado
	Eventos.golpe_critico.connect(func(pos: Vector2) -> void: _texto_flutuante("CRÍTICO!", pos, Config.JUICE.COR_TEXTO_CRITICO, Config.JUICE.TAMANHO_FONTE_CRITICO))
	Eventos.chefe_derrotado.connect(func(_id: String, pos: Vector2) -> void: _explosao(Config.JUICE.COR_DOURADA, pos, Config.JUICE.PARTICULAS_DOURADO, Config.JUICE.VELOCIDADE_PARTICULAS_DOURADO))
	# ESCOPO §5 Etapa 2.5: itens que ativam (chinelada, pimenta, chave do ecoponto...)
	Eventos.item_ativou.connect(_on_item_ativou)
	# Com a triagem e as cartas abertas o jogo pausa e os textos "+10" ficariam congelados
	# atrás delas: escondemos a camada inteira até o level-up acabar.
	Eventos.triagem_iniciada.connect(func(_i: Array, _t: float, _p: bool) -> void: visible = false)
	Eventos.levelup_concluido.connect(func() -> void: visible = true)


func _pode_criar_efeito() -> bool:
	# ESCOPO §8: com muitos itens o confete vira ruído; o limite protege a leitura da tela.
	return get_child_count() < Config.JUICE.MAX_EFEITOS_SIMULTANEOS


func _on_residuo_destruido(dados: Dictionary, posicao: Vector2, _origem: String, _xp: int) -> void:
	if bool(dados.get("dourado", false)):
		# Raro e importante: sem o limite de efeitos
		_explosao(Config.JUICE.COR_DOURADA, posicao, Config.JUICE.PARTICULAS_DOURADO, Config.JUICE.VELOCIDADE_PARTICULAS_DOURADO)
		_texto_flutuante("DOURADO NA SACOLA!", posicao + Vector2(0, -Config.JUICE.SUBIDA_TEXTO_FLUTUANTE), Config.JUICE.COR_TEXTO_DOURADO, Config.JUICE.TAMANHO_FONTE_JACKPOT, true)
		return
	if _pode_criar_efeito():
		_explosao(Config.JUICE.COR_ESTOURO_COMBATE, posicao, Config.JUICE.PARTICULAS_ESTOURO, Config.JUICE.VELOCIDADE_PARTICULAS)


func _explosao(cor_rgb: Color, posicao: Vector2, qtd: int, velocidade: float) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = qtd
	p.lifetime = Config.JUICE.DURACAO_PARTICULAS_SEG
	p.explosiveness = 1.0
	p.spread = 180.0 # graus: explode para todos os lados
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = velocidade * 0.5
	p.initial_velocity_max = velocidade
	if _textura_confete:
		p.texture = _textura_confete
		p.scale_amount_min = Config.JUICE.ESCALA_PARTICULA
		p.scale_amount_max = Config.JUICE.ESCALA_PARTICULA
	else:
		p.scale_amount_min = Config.JUICE.TAMANHO_PARTICULA
		p.scale_amount_max = Config.JUICE.TAMANHO_PARTICULA
	p.color = cor_rgb
	p.position = posicao
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _on_item_ativou(id: String, posicao: Vector2) -> void:
	var texto: String = str(CFG_ITENS.TEXTO_ATIVOU.get(id, ""))
	match id:
		"chinelada":
			# Raro (2%) e marcante: texto gigante, sem o limite de efeitos, e a tela treme
			_texto_flutuante(texto, posicao, CFG_ITENS.COR_TEXTO_CHINELADA, CFG_ITENS.TAMANHO_FONTE_CHINELADA, true)
			var j: Node = get_tree().get_first_node_in_group("jogador")
			if j and j.has_method("tremer"):
				j.tremer(CFG_ITENS.TREMOR_CHINELADA, CFG_ITENS.DURACAO_TREMOR_CHINELADA_SEG)
		"pimenta":
			if _pode_criar_efeito():
				_explosao(CFG_ITENS.COR_PIMENTA, posicao, CFG_ITENS.PARTICULAS_PIMENTA, CFG_ITENS.VELOCIDADE_PARTICULAS_PIMENTA)
			_texto_flutuante(texto, posicao, CFG_ITENS.COR_PIMENTA, Config.JUICE.TAMANHO_FONTE_CRITICO)
		_:
			if texto != "":
				_texto_flutuante(texto, posicao + Vector2(0, -Config.JUICE.SUBIDA_TEXTO_FLUTUANTE), Config.JUICE.COR_TEXTO_DOURADO, Config.JUICE.TAMANHO_FONTE_CRITICO, true)


func _on_gema_solta(valor: int, posicao: Vector2) -> void:
	_texto_flutuante("+%d" % valor, posicao, Color.WHITE)


func _on_chuva_gemas(valor_total: int, posicao: Vector2, _qtd: int) -> void:
	_texto_flutuante("+%d" % valor_total, posicao, Config.JUICE.COR_TEXTO_DOURADO, Config.JUICE.TAMANHO_FONTE_JACKPOT, true)


func _texto_flutuante(texto: String, posicao: Vector2, cor: Color, tamanho: int = 0, ignorar_limite: bool = false) -> void:
	if not ignorar_limite and not _pode_criar_efeito():
		return
	if tamanho <= 0:
		tamanho = Config.JUICE.TAMANHO_FONTE_TEXTO_FLUTUANTE
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	rotulo.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	rotulo.position = posicao
	add_child(rotulo)
	# "+XP" pulando: nasce maior e assenta (pivô no centro do texto)
	rotulo.pivot_offset = rotulo.get_minimum_size() * 0.5
	rotulo.scale = Vector2.ONE * Config.JUICE.ESCALA_POP_TEXTO
	var duracao: float = Config.JUICE.DURACAO_TEXTO_FLUTUANTE_SEG
	var tween := rotulo.create_tween().set_parallel(true)
	tween.tween_property(rotulo, "scale", Vector2.ONE, Config.JUICE.DURACAO_POP_TEXTO_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(rotulo, "position:y", posicao.y - Config.JUICE.SUBIDA_TEXTO_FLUTUANTE, duracao)
	tween.tween_property(rotulo, "modulate:a", 0.0, duracao).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(rotulo.queue_free)


## As partículas precisam de UMA imagem (não de um recorte do atlas): copia o 1º quadro.
static func _primeiro_quadro(caminho: String, qtd_quadros: int) -> Texture2D:
	var tex: Texture2D = ARTE.textura(caminho)
	if tex == null:
		return null
	var img: Image = tex.get_image()
	img.decompress()
	@warning_ignore("integer_division")
	var largura: int = img.get_width() / qtd_quadros
	return ImageTexture.create_from_image(img.get_region(Rect2i(0, 0, largura, img.get_height())))
