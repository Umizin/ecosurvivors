extends Node
## Autoload "Audio": toca os efeitos e a música (ESCOPO §6 "som plim que sobe de tom no
## combo"; ESCOPO §5 Etapa 1.5 "Som e efeitos").
## Como a Telemetria, ele ESCUTA os sinais de Eventos e decide o som; os sistemas de
## regra não sabem que o áudio existe. Assim os sons ficam todos num lugar só.
## - Pool de AudioStreamPlayer no bus "SFX" (vários sons ao mesmo tempo sem criar nós).
## - O mesmo som não toca 2 vezes no mesmo quadro nem antes do intervalo mínimo (a gema!).
## - Volumes e mudo ficam salvos em user://config.cfg.
## Arquivo de som ausente = silêncio, sem erro.

const CFG = preload("res://scripts/config/audio.gd")

var volume_musica: float = CFG.VOLUME_MUSICA_PADRAO
var volume_sfx: float = CFG.VOLUME_SFX_PADRAO
var mudo: bool = false

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _proximo: int = 0
var _musica: AudioStreamPlayer = null
var _musica_atual: String = ""
## nome do som -> último quadro / último ms em que tocou
var _ultimo_quadro: Dictionary = {}
var _ultimo_ms: Dictionary = {}
var _combo_anterior: int = 0
var _fracao_poluicao: float = 0.0
## Sons em loop: nome -> tocador próprio (ex.: a carga do bueiro)
var _loops: Dictionary = {}


func _ready() -> void:
	# Toca também com o jogo pausado (cartas de level-up, menu de pausa).
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nome in CFG.SFX:
		var caminho: String = CFG.PASTA_SFX + nome + CFG.EXTENSAO_SFX
		if ResourceLoader.exists(caminho):
			_streams[nome] = load(caminho)
	for i in CFG.TAMANHO_POOL:
		var p := AudioStreamPlayer.new()
		p.bus = _bus_ou_master(CFG.BUS_SFX)
		add_child(p)
		_pool.append(p)
	_musica = AudioStreamPlayer.new()
	_musica.bus = _bus_ou_master(CFG.BUS_MUSICA)
	_musica.finished.connect(_on_musica_acabou)
	add_child(_musica)
	carregar_config()
	_conectar_eventos()
	get_tree().node_added.connect(_on_node_added)


# --- Funções puras (testáveis) ---

## Tom do "plim" no combo: sobe um passo por acerto seguido, até o teto.
static func pitch_do_combo(combo: int) -> float:
	return minf(CFG.PITCH_BASE_ACERTO + CFG.PASSO_PITCH_COMBO * maxi(0, combo - 1), CFG.PITCH_MAX_ACERTO)


## Limite de repetição: não no mesmo quadro e só depois do intervalo mínimo do som.
static func pode_repetir(nome: String, quadro: int, agora_ms: int, ultimo_quadro: int, ultimo_ms: int) -> bool:
	if quadro == ultimo_quadro:
		return false
	var minimo: int = int(CFG.INTERVALO_MIN_MS.get(nome, CFG.INTERVALO_MIN_MS_PADRAO))
	return agora_ms - ultimo_ms >= minimo


## Material do som de um item do catálogo (pela cor da lixeira certa).
static func material_do_som(dados: Dictionary) -> String:
	return str(CFG.MATERIAL_POR_COR.get(str(dados.get("cor", "")), CFG.MATERIAL_PADRAO))


## Nome do som de golpe/morte de um alvo: chefe tem o próprio; monstrinho, o do material.
static func som_do_golpe(dados: Dictionary, e_chefe: bool, morreu: bool) -> String:
	if e_chefe:
		return "chefe_morte" if morreu else "chefe_hit"
	return (CFG.PREFIXO_MORTE if morreu else CFG.PREFIXO_HIT) + material_do_som(dados)


# --- Tocar ---

func tocar(nome: String, pitch: float = 1.0) -> void:
	if not _streams.has(nome):
		return
	var quadro: int = Engine.get_process_frames()
	var agora: int = Time.get_ticks_msec()
	if not pode_repetir(nome, quadro, agora, int(_ultimo_quadro.get(nome, -1)), int(_ultimo_ms.get(nome, -100000))):
		return
	_ultimo_quadro[nome] = quadro
	_ultimo_ms[nome] = agora
	var p: AudioStreamPlayer = _pool[_proximo]
	_proximo = (_proximo + 1) % _pool.size()
	p.stream = _streams[nome]
	p.pitch_scale = pitch
	p.volume_db = float(CFG.VOLUME_DB.get(nome, CFG.VOLUME_DB_PADRAO))
	p.play()


## Som que repete até parar_loop (carga do bueiro). O tocador PAUSA junto com o jogo
## (triagem, pausa), porque a carga também para.
func tocar_loop(nome: String) -> void:
	if not _streams.has(nome):
		return
	var p: AudioStreamPlayer = _loops.get(nome, null)
	if p == null:
		p = AudioStreamPlayer.new()
		p.bus = _bus_ou_master(CFG.BUS_SFX)
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		p.stream = _streams[nome]
		p.volume_db = float(CFG.VOLUME_DB.get(nome, CFG.VOLUME_DB_PADRAO))
		# .wav sem ponto de loop: recomeça quando acaba, enquanto o loop estiver ligado
		p.finished.connect(func() -> void:
			if p.has_meta("ligado"):
				p.play())
		add_child(p)
		_loops[nome] = p
	p.set_meta("ligado", true)
	if not p.playing:
		p.play()


func parar_loop(nome: String) -> void:
	var p: AudioStreamPlayer = _loops.get(nome, null)
	if p:
		p.remove_meta("ligado")
		p.stop()


func tocar_musica(nome: String) -> void:
	if nome == _musica_atual and _musica.playing:
		return
	_musica_atual = nome
	var stream: AudioStream = null
	for ext in CFG.EXTENSOES_MUSICA:
		var caminho: String = CFG.PASTA_MUSICA + nome + ext
		if ResourceLoader.exists(caminho):
			stream = load(caminho)
			break
	if stream == null:
		_musica.stop()
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_musica.stream = stream
	_musica.play()


func parar_musica() -> void:
	_musica_atual = ""
	_musica.stop()


## .wav sem ponto de loop: recomeça quando acaba (o .ogg já repete sozinho).
func _on_musica_acabou() -> void:
	if _musica_atual != "":
		_musica.play()


# --- Volume (menu e pausa) ---

func definir_volume_musica(v: float) -> void:
	volume_musica = clampf(v, 0.0, 1.0)
	_aplicar_volumes()
	salvar_config()


func definir_volume_sfx(v: float) -> void:
	volume_sfx = clampf(v, 0.0, 1.0)
	_aplicar_volumes()
	salvar_config()


func definir_mudo(sim: bool) -> void:
	mudo = sim
	_aplicar_volumes()
	salvar_config()


static func linear_para_db(v: float) -> float:
	return CFG.DB_SILENCIO if v <= 0.0 else maxf(CFG.DB_SILENCIO, linear_to_db(v))


func _aplicar_volumes() -> void:
	_definir_bus(CFG.BUS_MUSICA, linear_para_db(volume_musica))
	_definir_bus(CFG.BUS_SFX, linear_para_db(volume_sfx))
	AudioServer.set_bus_mute(0, mudo)


func _definir_bus(nome: String, db: float) -> void:
	var i: int = AudioServer.get_bus_index(nome)
	if i >= 0:
		AudioServer.set_bus_volume_db(i, db)


func _bus_ou_master(nome: String) -> String:
	return nome if AudioServer.get_bus_index(nome) >= 0 else "Master"


func carregar_config() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG.ARQUIVO_CONFIG) == OK:
		volume_musica = float(cfg.get_value(CFG.SECAO_CONFIG, "musica", CFG.VOLUME_MUSICA_PADRAO))
		volume_sfx = float(cfg.get_value(CFG.SECAO_CONFIG, "sfx", CFG.VOLUME_SFX_PADRAO))
		mudo = bool(cfg.get_value(CFG.SECAO_CONFIG, "mudo", false))
	_aplicar_volumes()


func salvar_config() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG.ARQUIVO_CONFIG) # mantém outras seções, se houver
	cfg.set_value(CFG.SECAO_CONFIG, "musica", volume_musica)
	cfg.set_value(CFG.SECAO_CONFIG, "sfx", volume_sfx)
	cfg.set_value(CFG.SECAO_CONFIG, "mudo", mudo)
	cfg.save(CFG.ARQUIVO_CONFIG)


# --- Escuta dos sinais do jogo ---

func _conectar_eventos() -> void:
	Eventos.partida_iniciada.connect(_on_partida_iniciada)
	Eventos.combo_mudou.connect(_on_combo_mudou)
	Eventos.triagem_resposta.connect(_on_triagem_resposta)
	Eventos.triagem_terminou.connect(_on_triagem_terminou)
	Eventos.gema_coletada.connect(func(_v: int) -> void: tocar("gema"))
	Eventos.nivel_subiu.connect(func(_n: int) -> void: tocar("level_up"))
	Eventos.cartas_oferecidas.connect(func(_c: Array) -> void: tocar("carta"))
	Eventos.carta_escolhida.connect(func(_i: int) -> void: tocar("carta_escolhida"))
	Eventos.upgrade_aplicado.connect(_on_upgrade_aplicado)
	Eventos.mare_mudou.connect(func(_m: Dictionary) -> void: tocar("mare"))
	Eventos.dourado_apareceu.connect(func(_d: Dictionary) -> void: tocar("intruso_dourado_aparece"))
	Eventos.dourado_acertado.connect(func(_d: Dictionary, _x: int) -> void: tocar("intruso_dourado_acerto"))
	Eventos.poluicao_mudou.connect(_on_poluicao_mudou)
	Eventos.partida_terminou.connect(_on_partida_terminou)
	# ESCOPO §5 Etapa 2f/2g/2i
	Eventos.bueiro_carga_mudou.connect(func(sim: bool) -> void:
		if sim:
			tocar_loop(CFG.SOM_CARGA_BUEIRO)
		else:
			parar_loop(CFG.SOM_CARGA_BUEIRO))
	Eventos.bueiro_consertado.connect(func(_p: Vector2) -> void: tocar("bueiro_consertado"))
	Eventos.tampinha_coletada.connect(func(_v: int) -> void: tocar("tampinha"))
	Eventos.ecoponto_aberto.connect(func(_p: Vector2, _g: bool) -> void: tocar("ecoponto_abre"))
	Eventos.item_obtido.connect(func(_i: Dictionary) -> void: tocar("item_obtido"))
	Eventos.chefe_apareceu.connect(func(_i: Dictionary) -> void: tocar("chefe_aparece"))
	Eventos.chefe_derrotado.connect(func(_id: String, _p: Vector2) -> void: tocar("chefe_derrotado"))
	Eventos.chefe_afundou.connect(func(_id: String) -> void: tocar("poluicao_alerta"))
	# 2026-11-25: golpe e morte por material; chefe: grunhido, rugido + aviso, explosão
	Eventos.golpe.connect(_on_golpe)
	Eventos.residuo_destruido.connect(func(d: Dictionary, _p: Vector2, _o: String, _x: int) -> void:
		tocar(som_do_golpe(d, false, true), _pitch_sorteado()))
	Eventos.chefe_derrotado.connect(func(_id: String, _p: Vector2) -> void: tocar("chefe_morte"))
	Eventos.chefe_habilidade.connect(_on_chefe_habilidade)
	Eventos.jogador_escorregou.connect(func(_s: float) -> void: tocar("oleo_escorregar"))
	Eventos.item_ativou.connect(_on_item_ativou)


## ESCOPO §5 Etapa 2.5: som do item que ativou (arquivo ausente = silêncio, como os outros).
func _on_item_ativou(id: String, _posicao: Vector2) -> void:
	if CFG.SOM_ITEM_ATIVOU.has(id):
		tocar(str(CFG.SOM_ITEM_ATIVOU[id]))


## Todo golpe de arma: o som do material de quem apanhou (o de morte vem do residuo_destruido).
func _on_golpe(alvo: Node2D, _origem: String, _dano: int) -> void:
	if not is_instance_valid(alvo) or (alvo.has_method("pode_ser_coletado") and not alvo.call("pode_ser_coletado")):
		return
	var dados: Variant = alvo.get("dados")
	tocar(som_do_golpe(dados if dados is Dictionary else {}, alvo.is_in_group("chefes"), false), _pitch_sorteado())


func _on_chefe_habilidade(_id: String, habilidade: String) -> void:
	tocar("chefe_rugido")
	if CFG.AVISO_POR_HABILIDADE.has(habilidade):
		tocar(str(CFG.AVISO_POR_HABILIDADE[habilidade]))


func _pitch_sorteado() -> float:
	return 1.0 + randf_range(-CFG.VARIACAO_PITCH_HIT, CFG.VARIACAO_PITCH_HIT)


func _on_partida_iniciada() -> void:
	_combo_anterior = 0
	_fracao_poluicao = 0.0
	tocar_musica(CFG.MUSICA_JOGO)


## O "plim" toca quando o combo de triagem SOBE (= um acerto), com o tom do combo.
func _on_combo_mudou(combo: int, _mult: int) -> void:
	if combo > _combo_anterior:
		tocar("acerto", pitch_do_combo(combo))
	_combo_anterior = combo


## Erro ou tempo esgotado na triagem: som curto de erro (o acerto já tocou pelo combo).
func _on_triagem_resposta(registro: Dictionary) -> void:
	if not bool(registro.get("acerto", false)):
		tocar("erro")


## Triagem perfeita: o som de medalha (o mesmo da antiga maré perfeita).
func _on_triagem_terminou(resultado: Dictionary) -> void:
	if bool(resultado.get("perfeita", false)):
		tocar("mare_perfeita")


func _on_upgrade_aplicado(carta: Dictionary) -> void:
	if carta.get("tipo", "") == "evolucao":
		tocar("evolucao")
	elif carta.get("tipo", "") == "fusao":
		tocar("fusao") # ESCOPO §5 Etapa 2d


func _on_poluicao_mudou(valor: float, maximo: float) -> void:
	var fracao: float = valor / maxf(maximo, 0.001)
	if _fracao_poluicao < CFG.FRACAO_ALERTA_POLUICAO and fracao >= CFG.FRACAO_ALERTA_POLUICAO:
		tocar("poluicao_alerta")
	_fracao_poluicao = fracao


func _on_partida_terminou(vitoria: bool) -> void:
	parar_musica()
	parar_loop(CFG.SOM_CARGA_BUEIRO)
	tocar("vitoria" if vitoria else "derrota")


## Todo botão do jogo ganha som de clique e de passar o mouse, sem cada tela ligar à mão.
## Quem não quer (ex.: as cartas, que já têm som próprio) marca a meta "sem_som".
func _on_node_added(no: Node) -> void:
	if no is BaseButton and not no.has_meta("sem_som"):
		no.pressed.connect(tocar.bind("botao", 1.0))
		no.mouse_entered.connect(tocar.bind("botao_hover", 1.0))
