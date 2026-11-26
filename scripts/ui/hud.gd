class_name Hud
extends CanvasLayer
## HUD do combate: só MOSTRA o estado (tempo, Poluição, XP/nível, armas, sacola, combo de
## triagem, aviso e rótulo da maré). Não decide regra nenhuma; tudo chega por sinais.
## Ciclo revisado em 2026-11-22: sem painel de cor ativa nem barra de lixeiras no combate.
## As 6 lixeiras aparecem só na triagem (cenas/triagem.tscn).

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const TEMA = preload("res://scripts/autoload/tema.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")
const SEG_POR_MINUTO: int = 60
const FONTE_NIVEL_ARMA: int = 16

@onready var rotulo_tempo: Label = $Topo/Tempo
@onready var barra_poluicao: ProgressBar = $Topo/Poluicao/Barra
@onready var rotulo_nivel: Label = $Topo/Nivel
@onready var barra_xp: TextureProgressBar = $Topo/XP
@onready var linha_armas: HBoxContainer = $Armas
@onready var rotulo_combo: Label = $Combo
@onready var rotulo_sacola: Label = $Sacola
@onready var rotulo_mare: Label = $Topo/Mare
@onready var banner_mare: VBoxContainer = $BannerMare
@onready var titulo_banner: Label = $BannerMare/Titulo
@onready var subtitulo_banner: Label = $BannerMare/Subtitulo

## id da arma -> nível, só para desenhar a linha de armas
var _niveis_armas: Dictionary = {}
var _tween_banner: Tween = null
## Maré atual (para o rótulo fixo com o tempo até a próxima)
var _mare: Dictionary = {}
## Durante a triagem/cartas o aviso de maré não aparece (ficaria atrás da triagem)
var _levelup_aberto: bool = false
## Avisos rápidos empilhados no canto (figurinha nova, dourado apareceu, evolução)
var _toasts: VBoxContainer = null
var _tween_brilho_xp: Tween = null
var _tween_pulo_xp: Tween = null
var _xp_anterior: int = 0


func _ready() -> void:
	banner_mare.visible = false
	_estilizar_banner()
	_montar_barra_xp()
	_niveis_armas[Perfil.arma_inicial()] = 1
	_desenhar_armas()
	Eventos.tempo_mudou.connect(_on_tempo_mudou)
	Eventos.poluicao_mudou.connect(_on_poluicao_mudou)
	Eventos.combo_mudou.connect(_on_combo_mudou)
	Eventos.xp_mudou.connect(_on_xp_mudou)
	Eventos.upgrade_aplicado.connect(_on_upgrade_aplicado)
	Eventos.mare_mudou.connect(_on_mare_mudou)
	Eventos.sacola_mudou.connect(_on_sacola_mudou)
	Eventos.triagem_iniciada.connect(_on_triagem_iniciada)
	Eventos.levelup_concluido.connect(_on_levelup_concluido)
	_on_sacola_mudou(0)
	_criar_toasts()
	# ESCOPO §5 Etapa 2f/2g/2i: barra do chefe, tampinhas + itens e setas na borda
	add_child(BarraChefe.new())
	add_child(PainelItens.new())
	add_child(IndicadorBorda.new())
	Eventos.chefe_apareceu.connect(_on_chefe_apareceu)
	Eventos.chefe_derrotado.connect(func(id: String, _p: Vector2) -> void: mostrar_toast("%s DERROTADO! Ecoponto grátis e itens na sacola!" % _nome_chefe(id), Config.JUICE.COR_TEXTO_DOURADO))
	Eventos.chefe_afundou.connect(func(id: String) -> void: mostrar_toast("%s afundou na lagoa... +%d de Poluição!" % [_nome_chefe(id), int(CFG_CHEFES.POLUICAO_AFUNDOU)], CFG_CHEFES.COR_RELOGIO_ALERTA))
	Eventos.bueiro_surgiu.connect(func(_p: Vector2) -> void: mostrar_toast("Um BUEIRO entupiu! Fique no círculo para consertar (siga a seta)."))
	Eventos.figurinha_desbloqueada.connect(_on_figurinha)
	Eventos.dourado_apareceu.connect(func(_d: Dictionary) -> void: mostrar_toast("Um INTRUSO DOURADO apareceu! Destrua e acerte a lixeira na triagem.", Config.JUICE.COR_TEXTO_DOURADO))


# --- Triagem aberta: esconder o que é passageiro ---

## O HUD inteiro some durante a triagem e as cartas: o combo e a barra de XP vazavam por
## trás do título da triagem (a triagem mostra o próprio combo).
func _on_triagem_iniciada(_itens: Array, _tempo: float, _primeira: bool) -> void:
	_levelup_aberto = true
	banner_mare.hide()
	visible = false


func _on_levelup_concluido() -> void:
	_levelup_aberto = false
	visible = true


## Quantos itens estão na sacola esperando a próxima triagem.
func _on_sacola_mudou(qtd: int) -> void:
	rotulo_sacola.text = "Sacola: %d" % qtd


func _montar_barra_xp() -> void:
	var fundo: Texture2D = TEMA.ampliar(ARTE.BARRA_XP_FUNDO, Config.JUICE.ESCALA_UI)
	var cheia: Texture2D = TEMA.ampliar(ARTE.BARRA_XP_CHEIA, Config.JUICE.ESCALA_UI)
	if fundo == null or cheia == null:
		return
	barra_xp.texture_under = fundo
	barra_xp.texture_progress = cheia
	barra_xp.nine_patch_stretch = true
	var m: int = Config.JUICE.MARGEM_BARRA_XP_PX * Config.JUICE.ESCALA_UI
	barra_xp.stretch_margin_left = m
	barra_xp.stretch_margin_right = m
	barra_xp.stretch_margin_top = m
	barra_xp.stretch_margin_bottom = m


@warning_ignore("integer_division") # minutos inteiros para o relógio
func _on_tempo_mudou(decorrido: float, restante: float) -> void:
	var seg: int = int(ceil(restante))
	rotulo_tempo.text = "%d:%02d" % [seg / SEG_POR_MINUTO, seg % SEG_POR_MINUTO]
	_atualizar_rotulo_mare(decorrido)


func _on_poluicao_mudou(valor: float, maximo: float) -> void:
	barra_poluicao.max_value = maximo
	barra_poluicao.value = valor


## ESCOPO §3 item 6: combo de TRIAGEM (acertos seguidos na triagem) multiplica as gemas.
func _on_combo_mudou(combo: int, multiplicador: int) -> void:
	rotulo_combo.visible = combo > 1
	rotulo_combo.text = "Combo de triagem %d  ·  gemas x%d" % [combo, multiplicador]
	# ESCOPO §6: "contador de combo gigante (x10! Separação perfeita!)" nos marcos
	if Config.JUICE.TEXTO_MARCO_COMBO.has(combo):
		rotulo_combo.text = "%s  ·  gemas x%d" % [Config.JUICE.TEXTO_MARCO_COMBO[combo], multiplicador]
		rotulo_combo.pivot_offset = rotulo_combo.size * 0.5
		rotulo_combo.scale = Vector2.ONE * Config.JUICE.ESCALA_POP_COMBO
		var t := rotulo_combo.create_tween()
		t.tween_property(rotulo_combo, "scale", Vector2.ONE, Config.JUICE.DURACAO_POP_COMBO_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_xp_mudou(xp: int, xp_proximo: int, nivel: int) -> void:
	rotulo_nivel.text = "Nível %d" % nivel
	barra_xp.max_value = xp_proximo
	barra_xp.value = xp
	if xp > _xp_anterior:
		_pular_barra_xp()
	_xp_anterior = xp
	_brilho_barra_xp(float(xp) / maxf(1.0, float(xp_proximo)) >= Config.JUICE.FRACAO_BRILHO_XP)


## "Números de XP pulando": a barra dá um pulinho a cada gema que entra.
func _pular_barra_xp() -> void:
	if _tween_pulo_xp and _tween_pulo_xp.is_valid():
		return
	barra_xp.pivot_offset = barra_xp.size * 0.5
	_tween_pulo_xp = barra_xp.create_tween()
	_tween_pulo_xp.tween_property(barra_xp, "scale", Vector2.ONE * Config.JUICE.ESCALA_PULO_BARRA_XP, Config.JUICE.DURACAO_PULO_BARRA_XP_SEG)
	_tween_pulo_xp.tween_property(barra_xp, "scale", Vector2.ONE, Config.JUICE.DURACAO_PULO_BARRA_XP_SEG)


## Barra quase cheia brilha pulsando: "falta pouco para o level-up".
func _brilho_barra_xp(ligar: bool) -> void:
	var ligado: bool = _tween_brilho_xp != null and _tween_brilho_xp.is_valid()
	if ligar == ligado:
		return
	if not ligar:
		_tween_brilho_xp.kill()
		_tween_brilho_xp = null
		barra_xp.modulate = Color.WHITE
		return
	var d: float = Config.JUICE.DURACAO_PULSO_XP_SEG
	_tween_brilho_xp = barra_xp.create_tween().set_loops()
	_tween_brilho_xp.tween_property(barra_xp, "modulate", Config.JUICE.COR_BRILHO_XP, d)
	_tween_brilho_xp.tween_property(barra_xp, "modulate", Color.WHITE, d)


func _on_upgrade_aplicado(carta: Dictionary) -> void:
	var tipo: String = str(carta.get("tipo", ""))
	if tipo == "evolucao":
		# A evolução substitui a arma base na linha de armas
		_niveis_armas.erase(CFG_ARMAS.EVOLUCOES[carta["id"]]["arma"])
		mostrar_toast("EVOLUÇÃO: %s!" % CFG_ARMAS.NOME.get(carta["id"], carta["id"]), Config.JUICE.COR_TEXTO_DOURADO)
	elif tipo == "fusao":
		# ESCOPO §5 Etapa 2d: a fusão substitui as DUAS armas na linha de armas
		for base in CFG_ARMAS.FUSOES[carta["id"]]:
			_niveis_armas.erase(base)
		mostrar_toast("FUSÃO: %s!" % CFG_ARMAS.NOME.get(carta["id"], carta["id"]), Config.JUICE.COR_TEXTO_DOURADO)
	if tipo != "passiva":
		_niveis_armas[carta["id"]] = int(carta["nivel_novo"])
		_desenhar_armas()


## Ícone + nível de cada arma que o jogador tem (canto superior esquerdo).
func _desenhar_armas() -> void:
	for filho in linha_armas.get_children():
		filho.queue_free()
	for id in CFG_ARMAS.ORDEM + CFG_ARMAS.ORDEM_EVOLUCOES + CFG_ARMAS.ORDEM_FUSOES:
		if not _niveis_armas.has(id):
			continue
		var tex: Texture2D = ARTE.textura(ARTE.PASTA_ICONES + id + ".png")
		if tex:
			var icone := TextureRect.new()
			icone.texture = tex
			icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icone.custom_minimum_size = tex.get_size() * Config.JUICE.ESCALA_ICONE_HUD
			linha_armas.add_child(icone)
		var rotulo := Label.new()
		rotulo.text = "%s %d" % ["" if tex else CFG_ARMAS.NOME[id], _niveis_armas[id]]
		rotulo.add_theme_font_size_override("font_size", FONTE_NIVEL_ARMA)
		rotulo.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
		rotulo.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
		linha_armas.add_child(rotulo)


# --- Marés (ESCOPO §3 item 1) ---

func _estilizar_banner() -> void:
	var j = Config.JUICE
	for rotulo: Label in [titulo_banner, subtitulo_banner]:
		rotulo.add_theme_color_override("font_color", j.COR_TEXTO_BANNER_MARE)
		rotulo.add_theme_color_override("font_outline_color", j.COR_CONTORNO_BANNER_MARE)
		rotulo.add_theme_constant_override("outline_size", j.CONTORNO_BANNER_MARE)
	titulo_banner.add_theme_font_size_override("font_size", j.TAMANHO_FONTE_BANNER_MARE)
	subtitulo_banner.add_theme_font_size_override("font_size", j.TAMANHO_FONTE_SUBTITULO_MARE)
	rotulo_mare.add_theme_font_size_override("font_size", j.TAMANHO_FONTE_ROTULO_MARE)


## Aviso grande: só o MATERIAL ("MARÉ DE PLÁSTICO!"), nunca a cor nem a lixeira.
## Entra com um "pulo", fica parado e some; dura ~2 s.
func _on_mare_mudou(mare: Dictionary) -> void:
	_mare = mare
	var dominante: String = str(mare.get("dominante", ""))
	_atualizar_rotulo_mare(float(mare.get("inicio_seg", 0.0)))
	if _levelup_aberto:
		return
	mostrar_banner(Ondas.texto_aviso(dominante), Ondas.subtitulo_aviso(dominante))


## ESCOPO §5 Etapa 2i: aviso grande "CHEFE: SACOLÃO!" no mesmo banner das marés.
func _on_chefe_apareceu(info: Dictionary) -> void:
	mostrar_banner("CHEFE: %s!" % str(info.get("nome", "?")).to_upper(), CFG_CHEFES.TEXTO_SUBTITULO_CHEFE)


func _nome_chefe(id: String) -> String:
	return str(CFG_CHEFES.CHEFES.get(id, {}).get("nome", id)).to_upper()


## Banner grande no meio do topo: entra com um "pulo", fica parado e some (~2 s).
func mostrar_banner(titulo: String, subtitulo: String) -> void:
	titulo_banner.text = titulo
	subtitulo_banner.text = subtitulo
	var j = Config.JUICE
	banner_mare.visible = true
	banner_mare.modulate.a = 1.0
	banner_mare.pivot_offset = banner_mare.size * 0.5
	banner_mare.scale = Vector2.ONE * j.ESCALA_INICIAL_BANNER_MARE
	if _tween_banner and _tween_banner.is_valid():
		_tween_banner.kill()
	_tween_banner = create_tween()
	_tween_banner.tween_property(banner_mare, "scale", Vector2.ONE, j.ENTRADA_BANNER_MARE_SEG).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween_banner.tween_interval(j.DURACAO_BANNER_MARE_SEG - j.ENTRADA_BANNER_MARE_SEG - j.SAIDA_BANNER_MARE_SEG)
	_tween_banner.tween_property(banner_mare, "modulate:a", 0.0, j.SAIDA_BANNER_MARE_SEG)
	_tween_banner.tween_callback(banner_mare.hide)


## Rótulo fixo no topo: "Maré: plástico · 8 s" (sem cor).
func _atualizar_rotulo_mare(decorrido: float) -> void:
	if _mare.is_empty():
		rotulo_mare.text = ""
		return
	var falta: int = maxi(0, int(ceil(float(_mare.get("fim_seg", 0.0)) - decorrido)))
	rotulo_mare.text = "Maré: %s · %d s" % [Ondas.nome_curto_mare(str(_mare.get("dominante", ""))), falta]


# --- Avisos rápidos ---

func _criar_toasts() -> void:
	_toasts = VBoxContainer.new()
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_toasts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toasts.grow_vertical = Control.GROW_DIRECTION_BEGIN # empilha para cima
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.offset_bottom = -Config.JUICE.TOAST_BASE_PX
	_toasts.offset_right = -Config.JUICE.TOAST_MARGEM_PX
	_toasts.offset_left = -Config.JUICE.TOAST_MARGEM_PX - Config.JUICE.LARGURA_TOAST_PX
	_toasts.offset_top = _toasts.offset_bottom
	add_child(_toasts)


func mostrar_toast(texto: String, cor: Color = Color.WHITE) -> void:
	if _toasts.get_child_count() >= Config.JUICE.MAX_TOASTS:
		_toasts.get_child(0).queue_free()
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = Config.JUICE.LARGURA_TOAST_PX
	l.add_theme_font_size_override("font_size", Config.JUICE.TAMANHO_FONTE_TOAST)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Config.JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", Config.JUICE.CONTORNO_TEXTO)
	_toasts.add_child(l)
	var t := l.create_tween()
	t.tween_interval(Config.JUICE.DURACAO_TOAST_SEG)
	t.tween_property(l, "modulate:a", 0.0, Config.JUICE.DURACAO_COLETA_SEG)
	t.tween_callback(l.queue_free)


## ESCOPO §5 Etapa 1.5: "Nova figurinha: Garrafa PET!" (o álbum ensina fora da partida)
func _on_figurinha(dados: Dictionary) -> void:
	mostrar_toast("Nova figurinha: %s!" % dados.get("nome", "?"))

