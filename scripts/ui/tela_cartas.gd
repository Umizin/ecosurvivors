class_name TelaCartas
extends CanvasLayer
## Tela de cartas (ESCOPO §3 itens 4 e 5 e §6 "cartas brilhantes"): vem DEPOIS da triagem
## e mostra as cartas que o sistema Upgrades sorteou; devolve a escolha por
## Eventos.carta_escolhida. O título diz o que o resultado da triagem deu (2 cartas para
## escolher na perfeita, só 2 opções na triagem fraca).
## Só MOSTRA; quem sorteia e aplica é scripts/sistemas/upgrades.gd.
## Roda com o jogo pausado (process_mode = ALWAYS na cena).
## Teclas 1/2/3 ou clique. ESCOPO §5 Etapa 2e: a moldura mostra a raridade SORTEADA (que
## multiplica a força); a carta entra de costas e vira; a lendária brilha e tem som próprio.
## Etapa 2f: a rodada bônus do bueiro usa esta mesma tela, com outro título.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")
const TEMA = preload("res://scripts/autoload/tema.gd")
const PORCENTAGEM: float = 100.0

@onready var linha_cartas: HBoxContainer = $Centro/Caixa/Cartas
@onready var fundo: ColorRect = $Fundo
@onready var titulo: Label = $Centro/Caixa/Titulo
@onready var dica: Label = $Centro/Caixa/Dica

var _aceita_entrada: bool = false
var _qtd_cartas: int = 0
## Loja (melhoria "reroll"): trocas de cartas que ainda restam nesta partida
var _rerolls: int = 0
var _botao_reroll: Button = null
## Rodada atual de cartas e quantas rodadas a triagem deu
var _rodada: int = 0
var _rodadas: int = 1
var _qtd_pedida: int = 3
## true enquanto a troca de cartas (reroll) está sendo pedida: a rodada não avança
var _trocando: bool = false
## Conta as exibições de cartas (ver mostrar())
var _exibicao: int = 0
## true quando a rodada é a carta bônus do bueiro (sem triagem)
var _bonus: bool = false


func _ready() -> void:
	visible = false
	fundo.color = Config.JUICE.COR_FUNDO_LEVEL_UP
	linha_cartas.add_theme_constant_override("separation", Config.JUICE.ESPACO_ENTRE_CARTAS)
	Eventos.cartas_oferecidas.connect(mostrar)
	Eventos.cartas_pedidas.connect(_on_cartas_pedidas)
	Eventos.cartas_bonus_pedidas.connect(_on_cartas_bonus)
	# Fecha quando a RODADA acaba (Upgrades avisa), e não em "carta_escolhida".
	# Bug de 2026-11-24 ("escolhi as cartas e travou"): na triagem perfeita, a escolha da
	# 1ª carta faz o Upgrades mostrar a 2ª rodada DENTRO do sinal carta_escolhida; um
	# "visible = false" ligado a esse mesmo sinal rodava DEPOIS e escondia a 2ª rodada.
	# O jogo ficava pausado esperando uma escolha numa tela invisível (e o _input ignora
	# tela invisível). Com cartas_fechadas não existe essa corrida.
	Eventos.cartas_fechadas.connect(_esconder)
	Eventos.partida_terminou.connect(func(_v: bool) -> void: _esconder())
	Eventos.rerolls_mudou.connect(_on_rerolls_mudou)
	_botao_reroll = Button.new()
	_botao_reroll.focus_mode = Control.FOCUS_NONE
	_botao_reroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botao_reroll.pressed.connect(_pedir_reroll)
	_botao_reroll.visible = false
	linha_cartas.get_parent().add_child(_botao_reroll)


func _esconder() -> void:
	visible = false
	_aceita_entrada = false
	_rodada = 0 # a próxima tela de cartas começa uma rodada nova


func _on_rerolls_mudou(restantes: int) -> void:
	_rerolls = restantes
	_botao_reroll.visible = _rerolls > 0
	_botao_reroll.text = "Trocar cartas [R] · %d" % _rerolls


func _pedir_reroll() -> void:
	if _aceita_entrada and _rerolls > 0:
		_trocando = true
		Eventos.reroll_pedido.emit()
		_trocando = false # se o Upgrades recusou a troca, nada foi mostrado


## Por que não zera a rodada aqui: o Upgrades também escuta este sinal e, por estar antes
## na cena, já MOSTROU as cartas quando este código roda. Só guardamos o resultado da
## triagem e reescrevemos o título da tela que já está aberta.
func _on_cartas_pedidas(qtd: int, escolhas: int) -> void:
	_rodadas = escolhas
	_qtd_pedida = qtd
	_bonus = false
	if visible:
		_atualizar_textos()


## Mesma ordem do sinal normal: o Upgrades já mostrou as cartas; aqui só o título muda.
func _on_cartas_bonus(qtd: int, _origem: String) -> void:
	_rodadas = 1
	_qtd_pedida = qtd
	_bonus = true
	if visible:
		_atualizar_textos()


func _atualizar_textos() -> void:
	var textos: PackedStringArray = textos_da_rodada(maxi(1, _rodada), _rodadas, _qtd_pedida, _bonus)
	titulo.text = textos[0]
	dica.text = textos[1]


## Título e dica pelo resultado da triagem (função pura, testável).
static func textos_da_rodada(rodada: int, rodadas: int, qtd: int, bonus: bool = false) -> PackedStringArray:
	if bonus:
		return PackedStringArray(["BUEIRO CONSERTADO!", "Carta bônus, com mais chance de raridade alta. Tecla 1, 2, 3 ou clique."])
	if rodadas > 1:
		return PackedStringArray(["TRIAGEM PERFEITA! Carta %d de %d" % [rodada, rodadas], "Você ganhou 2 cartas. Tecla 1, 2, 3 ou clique."])
	if qtd < CFG_TRIAGEM.CARTAS_NORMAL:
		return PackedStringArray(["Subiu de nível!", "Triagem com muitos erros: só %d cartas desta vez." % qtd])
	return PackedStringArray(["Subiu de nível!", "Escolha 1 carta: tecla 1, 2, 3 ou clique."])


func mostrar(cartas: Array) -> void:
	for filho in linha_cartas.get_children():
		filho.queue_free()
	# Trocar as cartas (reroll) mostra cartas novas na MESMA rodada: só conta rodada nova
	# quando a tela vem de uma escolha (ou da 1ª vez).
	if not _trocando:
		_rodada += 1
	_trocando = false
	_atualizar_textos()
	_qtd_cartas = cartas.size()
	for i in cartas.size():
		linha_cartas.add_child(_criar_carta(i, cartas[i]))
	visible = true
	_aceita_entrada = false
	# Atraso curto: o jogador acabou de apertar 1-6 na triagem; sem isto escolheria carta sem querer.
	# O número da exibição evita que o temporizador de uma tela ANTERIOR (rodada ou troca)
	# libere a entrada antes da hora nesta.
	_exibicao += 1
	var esta: int = _exibicao
	get_tree().create_timer(CFG_UP.ATRASO_ACEITAR_CARTA_SEG, true).timeout.connect(func() -> void: _liberar_entrada(esta))


func _liberar_entrada(exibicao: int) -> void:
	if exibicao == _exibicao and visible:
		_aceita_entrada = true


func _input(evento: InputEvent) -> void:
	if not visible or not _aceita_entrada:
		return
	if evento.is_action_pressed("rerolar_cartas"):
		get_viewport().set_input_as_handled()
		_pedir_reroll()
		return
	for i in _qtd_cartas:
		if evento.is_action_pressed("opcao_%d" % (i + 1)):
			get_viewport().set_input_as_handled()
			_escolher(i)
			return


func _escolher(indice: int) -> void:
	if not _aceita_entrada:
		return
	_aceita_entrada = false
	visible = false
	Eventos.carta_escolhida.emit(indice)


# --- Montagem de uma carta ---

func _criar_carta(indice: int, carta: Dictionary) -> Button:
	var escala: int = Config.JUICE.ESCALA_CARTA
	var raridade: String = str(carta["raridade"])
	var botao := Button.new()
	botao.set_meta("sem_som", true) # a carta já tem som próprio (Audio: carta_escolhida)
	var moldura: Texture2D = _moldura(raridade, botao)
	botao.focus_mode = Control.FOCUS_NONE # escolha só por clique ou tecla 1/2/3
	if moldura:
		var caixa := StyleBoxTexture.new()
		caixa.texture = moldura
		for estado in ["normal", "hover", "pressed"]:
			botao.add_theme_stylebox_override(estado, caixa)
		botao.custom_minimum_size = moldura.get_size()
	botao.pressed.connect(_escolher.bind(indice))
	botao.mouse_entered.connect(func() -> void: botao.modulate = Color(1.15, 1.15, 1.15))
	botao.mouse_exited.connect(func() -> void: botao.modulate = Color.WHITE)
	var conteudo: Control = _conteudo_carta(indice, carta, botao.custom_minimum_size)
	botao.add_child(conteudo)
	_animar_entrada(botao, conteudo, raridade, indice, escala)
	return botao


## Moldura da raridade. Sem o PNG: evolução = épica dourada; outras = comum tingida.
func _moldura(raridade: String, botao: Button) -> Texture2D:
	var escala: int = Config.JUICE.ESCALA_CARTA
	var moldura: Texture2D = TEMA.ampliar(ARTE.PASTA_UI + "carta_%s.png" % raridade, escala)
	if moldura != null:
		return moldura
	if raridade == CFG_UP.RARIDADE_EVOLUCAO:
		botao.self_modulate = Config.JUICE.COR_DOURADA
		return TEMA.ampliar(ARTE.PASTA_UI + "carta_%s.png" % CFG_UP.RARIDADE_RESERVA_EVOLUCAO, escala)
	botao.self_modulate = CFG_UP.COR_RARIDADE.get(raridade, Color.WHITE)
	return TEMA.ampliar(ARTE.PASTA_UI + "carta_%s.png" % CFG_UP.RARIDADE_RESERVA, escala)


## Entrada com "pulo" de COSTAS (carta_verso.png) e depois a virada (escala x 1 -> 0 -> 1,
## trocando o verso pela frente no meio). Sem o verso: só o pulo.
func _animar_entrada(botao: Button, conteudo: Control, raridade: String, indice: int, escala: int) -> void:
	var j = Config.JUICE
	botao.pivot_offset = botao.custom_minimum_size * 0.5
	botao.scale = Vector2.ZERO
	var tween := botao.create_tween()
	tween.tween_property(botao, "scale", Vector2.ONE, j.DURACAO_ENTRADA_CARTA_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var verso_tex: Texture2D = TEMA.ampliar(ARTE.CARTA_VERSO, escala)
	if verso_tex == null:
		if raridade == "lendaria":
			tween.tween_callback(_revelar.bind(botao, conteudo, null, raridade, escala))
		return
	var verso := TextureRect.new()
	verso.texture = verso_tex
	verso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botao.add_child(verso)
	conteudo.visible = false
	var meia: float = j.DURACAO_VIRAR_CARTA_SEG * 0.5
	tween.tween_interval(j.ATRASO_VIRAR_ENTRE_CARTAS_SEG * indice)
	tween.tween_property(botao, "scale:x", 0.0, meia).set_ease(Tween.EASE_IN)
	tween.tween_callback(_revelar.bind(botao, conteudo, verso, raridade, escala))
	tween.tween_property(botao, "scale:x", 1.0, meia).set_ease(Tween.EASE_OUT)


## Meio da virada: some o verso, aparece a frente. Lendária: brilho animado + som.
func _revelar(botao: Button, conteudo: Control, verso: Control, raridade: String, escala: int) -> void:
	if is_instance_valid(verso):
		verso.queue_free()
	conteudo.visible = true
	if raridade != "lendaria":
		return
	Audio.tocar("carta_lendaria")
	var j = Config.JUICE
	var sf: SpriteFrames = ARTE.quadros(ARTE.BRILHO_LENDARIO_ANIM, j.QUADROS_BRILHO_LENDARIO, j.FPS_BRILHO_LENDARIO)
	if sf == null:
		return
	var brilho := AnimatedSprite2D.new()
	brilho.sprite_frames = sf
	brilho.centered = false
	brilho.scale = Vector2.ONE * escala
	# O quadro do brilho é maior que a carta: a carta fica em (8, 8) dentro dele
	brilho.position = -Vector2.ONE * j.BORDA_BRILHO_LENDARIO_PX * escala
	botao.add_child(brilho)
	botao.move_child(brilho, 0) # atrás do texto da carta
	brilho.play("default")


func _conteudo_carta(indice: int, carta: Dictionary, tamanho: Vector2) -> Control:
	var caixa := VBoxContainer.new()
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.size = tamanho
	caixa.alignment = BoxContainer.ALIGNMENT_BEGIN
	# Margem interna proporcional à moldura (a borda da carta tem ~4 px de arte)
	var margem: float = tamanho.x * 0.1
	caixa.position = Vector2(margem, margem * 0.6)
	caixa.size = tamanho - Vector2(margem * 2.0, margem * 1.2)
	caixa.add_child(_icone(str(carta["id"])))
	caixa.add_child(_rotulo(nome_carta(carta), Config.JUICE.FONTE_TITULO_CARTA))
	var rar: Label = _rotulo(texto_raridade(carta), Config.JUICE.FONTE_RARIDADE_CARTA)
	rar.add_theme_color_override("font_color", CFG_UP.COR_RARIDADE.get(str(carta["raridade"]), Color.WHITE))
	rar.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	rar.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	caixa.add_child(rar)
	caixa.add_child(_rotulo(subtitulo_carta(carta), Config.JUICE.FONTE_TEXTO_CARTA))
	caixa.add_child(_rotulo(descricao_carta(carta), Config.JUICE.FONTE_TEXTO_CARTA))
	caixa.add_child(_rotulo("[%d]" % (indice + 1), Config.JUICE.FONTE_TITULO_CARTA))
	return caixa


## "RARA · força x1,6" (a evolução não tem multiplicador).
static func texto_raridade(carta: Dictionary) -> String:
	var r: String = str(carta.get("raridade", "comum"))
	var nome: String = str(CFG_UP.NOME_RARIDADE.get(r, r)).to_upper()
	if r == CFG_UP.RARIDADE_EVOLUCAO:
		return nome
	if carta.get("tipo", "") == "fusao":
		return "%s · FUSÃO" % nome # a força está na própria arma fundida
	var mult: float = Upgrades.mult_raridade(r)
	if mult <= 1.0:
		return nome
	if carta.get("tipo", "") == "passiva":
		return "%s · força x%s" % [nome, str(mult).replace(".", ",")]
	return "%s · +%d%% de dano" % [nome, int(round((mult - 1.0) * CFG_UP.BONUS_DANO_ARMA_POR_RARIDADE * PORCENTAGEM))]


func _icone(id: String) -> Control:
	var tex: Texture2D = ARTE.textura(ARTE.PASTA_ICONES + id + ".png")
	if tex:
		var r := TextureRect.new()
		r.texture = tex
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.custom_minimum_size = tex.get_size() * Config.JUICE.ESCALA_ICONE_CARTA
		return r
	# Sem ícone ainda: a inicial do nome em letra grande
	return _rotulo(id.left(1).to_upper(), Config.JUICE.FONTE_TITULO_CARTA * 2)


func _rotulo(texto: String, tamanho: int) -> Label:
	var l := Label.new()
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", Config.JUICE.COR_TEXTO_CARTA)
	return l


# --- Textos (funções estáticas: também servem para o HUD e para testes) ---

static func nome_carta(carta: Dictionary) -> String:
	var id: String = str(carta["id"])
	if carta["tipo"] == "passiva":
		return CFG_UP.NOME_PASSIVA.get(id, id)
	return CFG_ARMAS.NOME.get(id, id)


## Texto de origem da evolução: "Jato 5 + Cadência"
static func origem_evolucao(id: String) -> String:
	var par: Dictionary = CFG_ARMAS.EVOLUCOES.get(id, {})
	if par.is_empty():
		return ""
	return "%s %d + %s" % [CFG_ARMAS.NOME.get(par["arma"], par["arma"]), CFG_ARMAS.NIVEL_MAX, CFG_UP.NOME_PASSIVA.get(par["passiva"], par["passiva"])]


## Texto de origem da fusão: "Jato de coleta 5 + Onda da maré 5"
static func origem_fusao(id: String) -> String:
	var partes: Array = []
	for base in CFG_ARMAS.FUSOES.get(id, []):
		partes.append("%s %d" % [CFG_ARMAS.NOME.get(base, base), CFG_ARMAS.NIVEL_MAX])
	return " + ".join(partes)


static func subtitulo_carta(carta: Dictionary) -> String:
	match carta["tipo"]:
		"nova":
			return "ARMA NOVA"
		"evolucao":
			return "EVOLUÇÃO! (%s)" % origem_evolucao(str(carta["id"]))
		"fusao":
			return "FUSÃO! (%s)" % origem_fusao(str(carta["id"]))
		"subir":
			return "Nível %d → %d" % [int(carta["nivel_novo"]) - 1, carta["nivel_novo"]]
	return "Passiva · nível %d" % carta["nivel_novo"]


static func descricao_carta(carta: Dictionary) -> String:
	var id: String = str(carta["id"])
	if carta["tipo"] == "passiva":
		return CFG_UP.DESCRICAO_PASSIVA.get(id, "")
	if carta["tipo"] == "evolucao":
		return CFG_ARMAS.DESCRICAO_EVOLUCAO.get(id, "")
	if carta["tipo"] == "fusao":
		return CFG_ARMAS.DESCRICAO_FUSAO.get(id, "")
	var textos: Array = CFG_ARMAS.DESCRICAO_NIVEL.get(id, [])
	var i: int = int(carta["nivel_novo"]) - 1
	return textos[i] if i >= 0 and i < textos.size() else ""
