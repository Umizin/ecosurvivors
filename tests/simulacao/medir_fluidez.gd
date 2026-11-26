extends SceneTree
## Medição de FLUIDEZ com janela (ferramenta do grupo, não vai no jogo). ESCOPO §5 Etapa 2a.
## Roda a cena do jogo em TEMPO REAL (sem --fixed-fps, com V-Sync do projeto), enche a
## orla com N resíduos e anda o jogador em linha reta, ida e volta, a velocidade constante.
##
## Uso (na pasta do projeto, SEM --headless):
##   Godot_v4.3-stable_win64_console.exe --path . --position 320,180 -s res://tests/simulacao/medir_fluidez.gd -- itens=300 seg=20
##   (--max-fps 60 imita um monitor de 60 Hz, como os do laboratório)
##
## O que mede (uma linha "FLUIDEZ ..." no fim):
##   fps_medio        quadros por segundo no período medido
##   p99_ms / max_ms  pior quadro (99º percentil e o máximo): os "engasgos"
##   desvio_ms        desvio-padrão do tempo de quadro: frame pacing irregular = alto
##   passo_cv         irregularidade do PASSO do cenário na tela: quanto a câmera anda em
##                    cada quadro, com o jogador a velocidade constante. 0 = todo quadro
##                    anda igual (liso); alto = quadros que andam o dobro e quadros parados
##                    (o "travado" que o olho sente mesmo com FPS alto).
##   tremor_px        desvio-padrão do quanto o JOGADOR se mexe na tela de um quadro para o
##                    outro (andando reto, a câmera atrás dele). Liso = perto de 0.
## Por que o passo importa: com a física a 60 Hz e o monitor a outra frequência (ou o
## quadro oscilando), sem interpolação o jogador anda "aos saltos". O FPS sozinho não
## mostra isso.

const CENA_JOGO := "res://cenas/jogo.tscn"
## Primeiros segundos ignorados (carregar texturas, criar a horda)
const AQUECIMENTO_SEG: float = 2.0
## Cada perna da ida e volta (segundos)
const PERNA_SEG: float = 2.5

var itens: int = 300
var segundos: float = 20.0
var _t: float = 0.0
var _medindo: bool = false
var _tempos_us: PackedInt64Array = []
var _passos: PackedFloat32Array = []
var _us_anterior: int = 0
var _camera_anterior: Vector2 = Vector2.INF
## Posições do jogador nos dois últimos ticks de física (para saber onde ele é DESENHADO)
var _fis_anterior: Vector2 = Vector2.ZERO
var _fis_atual: Vector2 = Vector2.ZERO
var _tela_anterior: float = INF
var _passos_tela: PackedFloat32Array = []
var _rng := RandomNumberGenerator.new()
## depurar=CAMINHO grava um CSV por quadro (t; us; x físico; fração; câmera na tela; x do jogador na tela; alvo da câmera)
var _arquivo_depurar: FileAccess = null


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var partes: PackedStringArray = arg.split("=")
		if partes.size() != 2:
			continue
		match partes[0]:
			"itens": itens = int(partes[1])
			"seg": segundos = float(partes[1])
			"depurar": _arquivo_depurar = FileAccess.open(partes[1], FileAccess.WRITE)
	_rng.seed = 1
	change_scene_to_file(CENA_JOGO)
	_preparar.call_deferred()
	print("FLUIDEZ inicio itens=%d seg=%d refresh_monitor=%.0fHz vsync=%d physics_tps=%d interpolacao=%s snap_transforms=%s" % [
		itens, segundos, DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_vsync_mode(),
		Engine.physics_ticks_per_second, ProjectSettings.get_setting("physics/common/physics_interpolation", false),
		ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", false)])


func _preparar() -> void:
	while current_scene == null:
		await process_frame
	await process_frame
	var jogo: Node = current_scene
	var eventos: Node = root.get_node("Eventos")
	# Sem Poluição e sem level-up: a medição é do combate puro, sem pausas
	eventos.residuo_escapou.disconnect(jogo.get_node("Sistemas/Partida")._on_residuo_escapou)
	eventos.gema_coletada.disconnect(jogo.get_node("Sistemas/Progressao")._on_gema_coletada)
	jogo.get_node("Sistemas/Ondas").process_mode = Node.PROCESS_MODE_DISABLED
	var jogador: Node2D = jogo.get_node("Jogador")
	jogador.global_position = Vector2(root.get_node("Config").ARENA.LARGURA * 0.3, root.get_node("Config").ARENA.ALTURA * 0.7)
	_completar_horda()


func _completar_horda() -> void:
	var ondas: Node = current_scene.get_node("Sistemas/Ondas")
	var cat: Array = ondas.catalogo
	for i in itens - get_nodes_in_group("residuos").size():
		ondas._criar_residuo(cat[_rng.randi_range(0, cat.size() - 1)], 4)


func _process(delta: float) -> bool:
	_t += delta
	var jogo: Node = current_scene
	if jogo == null or jogo.name != "Jogo":
		return false
	_completar_horda()
	# Ida e volta na horizontal, velocidade constante
	var para_direita: bool = int(_t / PERNA_SEG) % 2 == 0
	Input.action_release("mover_esquerda")
	Input.action_release("mover_direita")
	Input.action_press("mover_direita" if para_direita else "mover_esquerda")
	_medir(jogo)
	if _t >= AQUECIMENTO_SEG + segundos:
		_relatorio()
		return true
	return false


func _medir(jogo: Node) -> void:
	var agora: int = Time.get_ticks_usec()
	var cam: Camera2D = jogo.get_node("Jogador/Camera")
	# O que vai para a tela de fato: o deslocamento do canvas que a câmera aplicou
	var centro: Vector2 = -root.get_viewport().canvas_transform.origin
	if cam == null:
		return
	var tela_x: float = _x_do_jogador_na_tela(jogo) # todo quadro: guarda os 2 últimos ticks
	if _t >= AQUECIMENTO_SEG:
		_medindo = true
		_tempos_us.append(agora - _us_anterior)
		var passo: float = absf(centro.x - _camera_anterior.x)
		# Só os quadros no meio de uma perna (fora da virada de direção e do limite da câmera)
		var fase: float = fmod(_t, PERNA_SEG)
		if fase > 0.6 and fase < PERNA_SEG - 0.1:
			_passos.append(passo)
			if _tela_anterior != INF:
				_passos_tela.append(tela_x - _tela_anterior)
		_tela_anterior = tela_x
		if _arquivo_depurar:
			var j: Node2D = jogo.get_node("Jogador")
			_arquivo_depurar.store_line("%.4f;%d;%.3f;%.4f;%.3f;%.3f;%.3f" % [_t, agora - _us_anterior, j.global_position.x, Engine.get_physics_interpolation_fraction(), centro.x, tela_x, cam.global_position.x])
	_us_anterior = agora
	_camera_anterior = centro


## Onde o jogador é desenhado: com interpolação, entre os 2 últimos ticks de física
## (a mesma conta que o motor faz); sem ela, na posição do último tick.
func _x_do_jogador_na_tela(jogo: Node) -> float:
	var jogador: Node2D = jogo.get_node("Jogador")
	if jogador.global_position != _fis_atual:
		_fis_anterior = _fis_atual
		_fis_atual = jogador.global_position
	var desenhado: Vector2 = _fis_atual
	if ProjectSettings.get_setting("physics/common/physics_interpolation", false):
		desenhado = _fis_anterior.lerp(_fis_atual, Engine.get_physics_interpolation_fraction())
	return (root.get_viewport().canvas_transform * desenhado).x


func _desvio(valores: PackedFloat32Array) -> float:
	var m: float = 0.0
	for v in valores:
		m += v
	m /= maxf(1.0, valores.size())
	var acc: float = 0.0
	for v in valores:
		acc += (v - m) * (v - m)
	return sqrt(acc / maxf(1.0, valores.size()))


func _relatorio() -> void:
	var lista: Array = Array(_tempos_us)
	lista.sort()
	var n: int = lista.size()
	var soma: float = 0.0
	for v in lista:
		soma += v
	var media_us: float = soma / maxf(1.0, n)
	var var_us: float = 0.0
	for v in lista:
		var_us += (v - media_us) * (v - media_us)
	var desvio_ms: float = sqrt(var_us / maxf(1.0, n)) / 1000.0
	var p99_ms: float = lista[int(n * 0.99)] / 1000.0 if n > 0 else 0.0
	var max_ms: float = lista[n - 1] / 1000.0 if n > 0 else 0.0
	var passo_medio: float = 0.0
	for p in _passos:
		passo_medio += p
	passo_medio /= maxf(1.0, _passos.size())
	var var_passo: float = 0.0
	var parados: int = 0
	for p in _passos:
		var_passo += (p - passo_medio) * (p - passo_medio)
		if p < 0.01:
			parados += 1
	var cv: float = sqrt(var_passo / maxf(1.0, _passos.size())) / maxf(0.0001, passo_medio)
	print("FLUIDEZ itens=%d quadros=%d fps_medio=%.1f p99_ms=%.2f max_ms=%.2f desvio_ms=%.2f passo_px=%.2f passo_cv=%.2f quadros_parados=%d/%d tremor_px=%.2f" % [
		get_nodes_in_group("residuos").size(), n, 1000000.0 / maxf(1.0, media_us), p99_ms, max_ms, desvio_ms,
		passo_medio, cv, parados, _passos.size(), _desvio(_passos_tela)])
