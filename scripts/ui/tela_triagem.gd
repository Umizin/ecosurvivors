class_name TelaTriagem
extends CanvasLayer
## Tela da TRIAGEM RELÂMPAGO (ESCOPO §3 itens 3 e 4). Só MOSTRA e repassa a resposta:
## quem sorteia, cronometra e decide acerto/erro é scripts/sistemas/triagem.gd.
## - Item GRANDE no centro (sprite em escala inteira), nome embaixo, barra de tempo.
## - As 6 lixeiras em fila, SEMPRE na mesma ordem (config/cores.gd), com símbolo, tecla e
##   material: tecla 1-6 ou clique -> Eventos.triagem_responder(cor).
## - Acerto: o item voa para a lixeira, confete na cor dela, "+XP".
## - Erro/tempo: a lixeira errada treme, a certa pisca e o balão explica o MATERIAL.
## Roda com a árvore pausada (process_mode = ALWAYS na cena).

const ARTE = preload("res://scripts/config/arte.gd")
const CORES = preload("res://scripts/config/cores.gd")
const CFG = preload("res://scripts/config/triagem.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const EFEITOS = preload("res://scripts/ui/efeitos.gd")

@onready var palco: Control = $Centro/Caixa/Palco
@onready var aura: Panel = $Centro/Caixa/Palco/Aura
@onready var imagem_item: TextureRect = $Centro/Caixa/Palco/Item
@onready var resumo: Label = $Centro/Caixa/Palco/Resumo
@onready var medalha: TextureRect = $Centro/Caixa/Palco/Medalha
@onready var titulo: Label = $Centro/Caixa/Topo/Titulo
@onready var contador: Label = $Centro/Caixa/Topo/Contador
@onready var rotulo_combo: Label = $Centro/Caixa/Topo/Combo
@onready var dica: Label = $Centro/Caixa/Dica
@onready var nome: Label = $Centro/Caixa/Nome
@onready var barra_tempo: ProgressBar = $Centro/Caixa/BarraTempo
@onready var balao: PanelContainer = $Centro/Caixa/Balao
@onready var texto_balao: Label = $Centro/Caixa/Balao/Texto
@onready var linha_lixeiras: HBoxContainer = $Centro/Caixa/Lixeiras

## cor -> botão da lixeira
var _lixeiras: Dictionary = {}
var _total: int = 0
var _tempo_limite: float = 1.0
var _tempo: float = 0.0
## true enquanto o item espera a resposta (tecla/clique responde); false = tecla/clique pula
var _aguardando: bool = false
var _item: Dictionary = {}
var _textura_confete: Texture2D = null
var _tween_aura: Tween = null


func _ready() -> void:
	visible = false
	_textura_confete = EFEITOS._primeiro_quadro(ARTE.CONFETE_ANIM, ARTE.CONFETE_QUADROS)
	_montar_lixeiras()
	_montar_palco()
	Eventos.triagem_iniciada.connect(_on_iniciada)
	Eventos.triagem_item.connect(_on_item)
	Eventos.triagem_resposta.connect(_on_resposta)
	Eventos.triagem_terminou.connect(_on_terminou)
	Eventos.combo_mudou.connect(_on_combo_mudou)
	# As cartas vêm logo depois: a triagem sai da frente quando elas APARECEM.
	# Por que não em "cartas_pedidas": sem nenhuma carta a oferecer (tudo no máximo), o
	# Upgrades fecha a rodada dentro desse sinal e a PRÓXIMA triagem (vários níveis) já
	# começa ali; esconder depois disso deixava a 2ª triagem invisível, e os itens
	# estouravam o tempo sozinhos (erro + Poluição sem o jogador ver).
	Eventos.cartas_oferecidas.connect(func(_c: Array) -> void: visible = false)
	Eventos.levelup_concluido.connect(func() -> void: visible = false)
	Eventos.partida_terminou.connect(func(_v: bool) -> void: visible = false)


# --- Montagem ---

## As 6 lixeiras na ordem FIXA das teclas (nunca embaralhar: a posição também ensina).
func _montar_lixeiras() -> void:
	for i in CORES.ORDEM.size():
		var cor: String = CORES.ORDEM[i]
		var botao := Button.new()
		botao.set_meta("sem_som", true) # a resposta já tem som próprio (acerto/erro)
		botao.focus_mode = Control.FOCUS_NONE
		botao.custom_minimum_size = JUICE.TAMANHO_BOTAO_LIXEIRA
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Config.cor_rgb(cor)
		estilo.set_corner_radius_all(JUICE.RAIO_CANTO_LIXEIRA)
		estilo.set_border_width_all(JUICE.BORDA_LIXEIRA)
		estilo.border_color = Color.WHITE
		for estado in ["normal", "hover", "pressed"]:
			botao.add_theme_stylebox_override(estado, estilo)
		botao.add_child(_conteudo_lixeira(i, cor))
		botao.pressed.connect(_clicar_lixeira.bind(cor))
		botao.pivot_offset = JUICE.TAMANHO_BOTAO_LIXEIRA * 0.5
		linha_lixeiras.add_child(botao)
		_lixeiras[cor] = botao


func _conteudo_lixeira(indice: int, cor: String) -> Control:
	var caixa := VBoxContainer.new()
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.size = JUICE.TAMANHO_BOTAO_LIXEIRA
	var tex: Texture2D = ARTE.textura(ARTE.PASTA_LIXEIRAS + "lixeira_%s.png" % cor)
	if tex:
		var icone := TextureRect.new()
		icone.texture = tex
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.custom_minimum_size = tex.get_size() * JUICE.ESCALA_LIXEIRA_TRIAGEM
		caixa.add_child(icone)
	# Tecla + material (e a sigla se o símbolo não existir): a cor nunca vem sozinha
	var sigla: String = "" if tex else " " + str(CORES.ICONE[cor])
	var rotulo := _rotulo("%d%s  %s" % [indice + 1, sigla, CORES.MATERIAL[cor]], JUICE.FONTE_LIXEIRA_TRIAGEM, Color.WHITE)
	caixa.add_child(rotulo)
	return caixa


func _montar_palco() -> void:
	var tam: float = JUICE.TAMANHO_ITEM_TRIAGEM
	imagem_item.size = Vector2(tam, tam)
	imagem_item.pivot_offset = imagem_item.size * 0.5
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(JUICE.COR_DOURADA, JUICE.ALFA_AURA_DOURADA)
	estilo.set_corner_radius_all(int(tam))
	aura.add_theme_stylebox_override("panel", estilo)
	aura.size = Vector2.ONE * tam * JUICE.ESCALA_AURA_TRIAGEM
	aura.pivot_offset = aura.size * 0.5
	medalha.texture = ARTE.textura(ARTE.MEDALHA_MARE_PERFEITA)
	if medalha.texture:
		medalha.size = medalha.texture.get_size() * JUICE.ESCALA_MEDALHA


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)
	return l


## Textura do item: o PNG parado, ou o 1º quadro do animado.
static func textura_item(id: String) -> Texture2D:
	var parado: Texture2D = ARTE.textura(ARTE.PASTA_RESIDUOS + id + ".png")
	if parado:
		return parado
	var sf: SpriteFrames = ARTE.quadros(ARTE.PASTA_RESIDUOS + id + "_anim.png", 2, JUICE.FPS_ANIM_RESIDUO)
	return sf.get_frame_texture("default", 0) if sf else null


# --- Sinais da Triagem ---

func _on_iniciada(itens: Array, tempo_por_item: float, primeira: bool) -> void:
	_total = itens.size()
	_tempo_limite = maxf(tempo_por_item, 0.01)
	visible = true
	resumo.visible = false
	medalha.visible = false
	titulo.text = "TRIAGEM!"
	dica.text = CFG.DICA_PRIMEIRA_TRIAGEM if primeira else ""
	_esconder_balao()


func _on_item(indice: int, item: Dictionary) -> void:
	_item = item
	_aguardando = true
	_tempo = 0.0
	contador.text = "%d/%d" % [indice + 1, _total]
	nome.text = str(item.get("nome", "?"))
	imagem_item.texture = textura_item(str(item.get("id", "")))
	imagem_item.visible = true
	imagem_item.modulate = Color.WHITE
	# Centro do palco (o palco tem a largura da caixa, que só é conhecida depois do layout)
	var centro: Vector2 = Vector2(palco.size.x * 0.5, palco.size.y * 0.5)
	imagem_item.position = centro - imagem_item.size * 0.5
	aura.position = centro - aura.size * 0.5
	_mostrar_aura(bool(item.get("dourado", false)))
	_esconder_balao()
	for cor in _lixeiras:
		_lixeiras[cor].rotation = 0.0
		_lixeiras[cor].modulate = Color.WHITE
	# Entrada com "pulo": o próximo item entra quase na hora (triagem rápida)
	imagem_item.scale = Vector2.ONE * JUICE.ESCALA_INICIAL_ITEM_TRIAGEM
	imagem_item.create_tween().tween_property(imagem_item, "scale", Vector2.ONE, JUICE.DURACAO_ENTRADA_ITEM_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _mostrar_aura(sim: bool) -> void:
	aura.visible = sim
	if _tween_aura and _tween_aura.is_valid():
		_tween_aura.kill()
	if not sim:
		return
	titulo.text = "DOURADO!"
	_tween_aura = aura.create_tween().set_loops()
	_tween_aura.tween_property(aura, "scale", Vector2.ONE * JUICE.PULSO_AURA_TRIAGEM, JUICE.DURACAO_PULSO_AURA_SEG)
	_tween_aura.tween_property(aura, "scale", Vector2.ONE, JUICE.DURACAO_PULSO_AURA_SEG)


func _on_resposta(registro: Dictionary) -> void:
	_aguardando = false
	var certa: String = str(registro.get("cor_certa", ""))
	if bool(registro.get("acerto", false)):
		_animar_acerto(certa, int(registro.get("xp", 0)), bool(registro.get("dourado", false)))
		return
	var respondida: String = str(registro.get("cor_respondida", ""))
	if _lixeiras.has(respondida):
		_tremer_lixeira(_lixeiras[respondida])
	_piscar_lixeira(_lixeiras.get(certa))
	_mostrar_balao(registro.get("item", _item), bool(registro.get("tempo_esgotado", false)))


func _on_terminou(resultado: Dictionary) -> void:
	imagem_item.visible = false
	aura.visible = false
	nome.text = ""
	barra_tempo.value = 0.0
	resumo.visible = true
	var perfeita: bool = bool(resultado.get("perfeita", false))
	resumo.text = texto_resumo(int(resultado.get("acertos", 0)), int(resultado.get("total", 0)), perfeita)
	resumo.pivot_offset = resumo.size * 0.5
	resumo.scale = Vector2.ONE * JUICE.ESCALA_INICIAL_ITEM_TRIAGEM
	resumo.create_tween().tween_property(resumo, "scale", Vector2.ONE, JUICE.DURACAO_ENTRADA_ITEM_SEG * 2.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if perfeita:
		medalha.visible = medalha.texture != null
		# Medalha à esquerda do texto, no meio da altura do palco
		medalha.position = Vector2(palco.size.x * JUICE.FRACAO_X_MEDALHA_TRIAGEM, (palco.size.y - medalha.size.y) * 0.5)
		_confete(palco.get_global_rect().get_center(), JUICE.COR_DOURADA, JUICE.PARTICULAS_DOURADO)


## "3/4!" ou "TRIAGEM PERFEITA!" + o que vem a seguir (função pura, testada).
static func texto_resumo(acertos: int, total: int, perfeita: bool) -> String:
	if perfeita:
		return "TRIAGEM PERFEITA!\n2 cartas + chuva de gemas"
	return "%d/%d!" % [acertos, total]


func _on_combo_mudou(combo: int, mult: int) -> void:
	rotulo_combo.text = "Combo %d · gemas x%d" % [combo, mult] if combo > 1 else ""


# --- Juice ---

## O item "voa" para dentro da lixeira certa, encolhendo, com confete na cor dela.
func _animar_acerto(cor: String, xp: int, dourado: bool) -> void:
	var lixeira: Control = _lixeiras.get(cor)
	if lixeira == null:
		return
	var destino: Vector2 = lixeira.get_global_rect().get_center()
	var voador := TextureRect.new()
	voador.texture = imagem_item.texture
	voador.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	voador.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	voador.size = imagem_item.size
	voador.pivot_offset = voador.size * 0.5
	voador.global_position = imagem_item.global_position
	add_child(voador)
	imagem_item.visible = false
	aura.visible = false
	var t := voador.create_tween().set_parallel(true)
	t.tween_property(voador, "global_position", destino - voador.size * 0.5, JUICE.DURACAO_VOO_ITEM_SEG).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(voador, "scale", Vector2.ONE * JUICE.ESCALA_FINAL_VOO, JUICE.DURACAO_VOO_ITEM_SEG)
	t.chain().tween_callback(voador.queue_free)
	var cor_rgb: Color = JUICE.COR_DOURADA if dourado else Config.cor_rgb(cor)
	_confete(destino, cor_rgb, JUICE.PARTICULAS_DOURADO if dourado else JUICE.PARTICULAS_ACERTO_TRIAGEM)
	var texto: String = ("JACKPOT! +%d XP" if dourado else "+%d XP") % xp
	_texto_subindo(texto, destino - Vector2(0, JUICE.TAMANHO_BOTAO_LIXEIRA.y * 0.6), JUICE.COR_TEXTO_DOURADO)
	_pular(lixeira)


func _confete(posicao: Vector2, cor: Color, qtd: int) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = qtd
	p.lifetime = JUICE.DURACAO_PARTICULAS_SEG
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2(0, JUICE.GRAVIDADE_CONFETE_TRIAGEM)
	p.initial_velocity_min = JUICE.VELOCIDADE_PARTICULAS * 0.6
	p.initial_velocity_max = JUICE.VELOCIDADE_PARTICULAS * 1.4
	if _textura_confete:
		p.texture = _textura_confete
		p.scale_amount_min = JUICE.ESCALA_PARTICULA
		p.scale_amount_max = JUICE.ESCALA_PARTICULA
	p.color = cor
	p.position = posicao
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _texto_subindo(texto: String, posicao: Vector2, cor: Color) -> void:
	var l := _rotulo(texto, JUICE.TAMANHO_FONTE_XP_TRIAGEM, cor)
	add_child(l)
	l.position = posicao - l.get_minimum_size() * 0.5
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - JUICE.SUBIDA_TEXTO_FLUTUANTE, JUICE.DURACAO_TEXTO_FLUTUANTE_SEG)
	t.tween_property(l, "modulate:a", 0.0, JUICE.DURACAO_TEXTO_FLUTUANTE_SEG).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(l.queue_free)


func _pular(botao: Control) -> void:
	var t := botao.create_tween()
	t.tween_property(botao, "scale", Vector2.ONE * JUICE.ESCALA_PULO_LIXEIRA, JUICE.DURACAO_VOO_ITEM_SEG * 0.5)
	t.tween_property(botao, "scale", Vector2.ONE, JUICE.DURACAO_VOO_ITEM_SEG * 0.5)


## Erro: a lixeira escolhida balança (rotação: o container não desfaz, ao contrário da posição).
func _tremer_lixeira(botao: Control) -> void:
	var g: float = deg_to_rad(JUICE.TREMOR_LIXEIRA_GRAUS)
	var passo: float = JUICE.DURACAO_TREMOR_LIXEIRA_SEG / 4.0
	var t := botao.create_tween()
	t.tween_property(botao, "rotation", g, passo)
	t.tween_property(botao, "rotation", -g, passo)
	t.tween_property(botao, "rotation", g * 0.5, passo)
	t.tween_property(botao, "rotation", 0.0, passo)


## A lixeira CERTA pisca: o olho aprende onde o item deveria ter ido.
func _piscar_lixeira(botao: Control) -> void:
	if botao == null:
		return
	var t := botao.create_tween().set_loops(JUICE.PISCADAS_LIXEIRA_CERTA)
	t.tween_property(botao, "modulate", JUICE.COR_BRILHO_LIXEIRA_CERTA, JUICE.DURACAO_PISCADA_LIXEIRA_SEG)
	t.tween_property(botao, "modulate", Color.WHITE, JUICE.DURACAO_PISCADA_LIXEIRA_SEG)


## Regra jogo-serio: todo erro mostra material real + cor certa + motivo curto.
func _mostrar_balao(item: Dictionary, tempo_esgotado: bool) -> void:
	texto_balao.text = texto_erro(item, tempo_esgotado)
	balao.modulate.a = 1.0


static func texto_erro(item: Dictionary, tempo_esgotado: bool) -> String:
	var cor: String = str(item.get("cor", ""))
	var inicio: String = "Tempo! " if tempo_esgotado else ""
	return "%s%s é %s → lixeira %s\n%s" % [
		inicio, item.get("nome", "?"), str(item.get("material", "?")).to_upper(),
		CORES.NOME.get(cor, "?"), item.get("texto_erro", ""),
	]


## Esconde sem tirar do layout (alpha 0): a tela não "pula" quando o balão aparece.
func _esconder_balao() -> void:
	balao.modulate.a = 0.0


# --- Entrada e barra de tempo ---

func _process(delta: float) -> void:
	if not visible or not _aguardando:
		return
	_tempo += delta
	barra_tempo.value = clampf(1.0 - _tempo / _tempo_limite, 0.0, 1.0)
	barra_tempo.modulate = JUICE.COR_BARRA_TEMPO_FIM if barra_tempo.value < JUICE.FRACAO_BARRA_TEMPO_ALERTA else Color.WHITE


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	for i in CORES.ORDEM.size():
		if evento.is_action_pressed("opcao_%d" % (i + 1)):
			get_viewport().set_input_as_handled()
			_teclar(CORES.ORDEM[i])
			return
	var clique := evento as InputEventMouseButton
	if clique and clique.pressed and not _aguardando:
		Eventos.triagem_pular.emit()


func _teclar(cor: String) -> void:
	if _aguardando:
		Eventos.triagem_responder.emit(cor)
	else:
		Eventos.triagem_pular.emit()


func _clicar_lixeira(cor: String) -> void:
	_teclar(cor)
