extends GutTest
## Regressão do bug "escolhi as cartas e travou o game" (ESCOPO §5 Etapa 2a, 2026-11-24).
## Estes testes montam a cena REAL do jogo (cenas/jogo.tscn), com a árvore pausando de
## verdade, e dirigem o fluxo como o jogador: teclas 1/2/3, clique, R, ESC.
## Em todo fluxo, no fim, conferimos as 3 condições de "não travou":
##   1) get_tree().paused == false
##   2) tela de triagem e tela de cartas escondidas
##   3) o jogador volta a andar (segurando "direita", a posição x aumenta)
##
## Por que esperar com "await get_tree().process_frame" e não com wait_frames do GUT:
## o temporizador do GUT roda no _physics_process e PARA quando a árvore pausa. O sinal
## process_frame da SceneTree é emitido em todo quadro, pausado ou não.

const CENA_JOGO = preload("res://cenas/jogo.tscn")
const CORES = preload("res://scripts/config/cores.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")
## Teto de espera de qualquer condição (segundos reais): passou disso = travou
const MAX_ESPERA_SEG: float = 8.0

var jogo: Node2D
var partida: Partida
var progressao: Progressao
var triagem: Triagem
var upgrades: Upgrades
var tela_triagem: TelaTriagem
var tela_cartas: TelaCartas
var pausa: Pausa
var jogador: Jogador


func before_each() -> void:
	jogo = CENA_JOGO.instantiate()
	partida = jogo.get_node("Sistemas/Partida")
	partida.trocar_cena = false # a cena de resultado substituiria o próprio GUT
	add_child(jogo)
	progressao = jogo.get_node("Sistemas/Progressao")
	triagem = jogo.get_node("Sistemas/Triagem")
	upgrades = jogo.get_node("Sistemas/Upgrades")
	tela_triagem = jogo.get_node("TelaTriagem")
	tela_cartas = jogo.get_node("TelaCartas")
	pausa = jogo.get_node("Pausa")
	jogador = jogo.get_node("Jogador")
	# Sem horda: nenhum resíduo encosta e nenhuma Poluição muda o fluxo do teste
	jogo.get_node("Sistemas/Ondas").process_mode = Node.PROCESS_MODE_DISABLED
	await _quadros(2)


func after_each() -> void:
	Input.action_release("mover_direita")
	get_tree().paused = false
	Engine.time_scale = 1.0
	jogo.queue_free()
	await _quadros(1)


# --- Ajudantes ---

func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Espera até "cond" ser verdadeira (ou o teto). Devolve se conseguiu.
func _esperar(cond: Callable, max_seg: float = MAX_ESPERA_SEG) -> bool:
	var inicio: int = Time.get_ticks_msec()
	while not cond.call():
		if Time.get_ticks_msec() - inicio > max_seg * 1000.0:
			return false
		await get_tree().process_frame
	return true


## Espera o tempo de aceitar a carta passar (o atraso existe para não escolher sem querer).
func _esperar_atraso_carta() -> void:
	await _esperar(func() -> bool: return false, CFG_UP.ATRASO_ACEITAR_CARTA_SEG + 0.1)


func _tecla(codigo: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = codigo
	ev.keycode = codigo
	ev.pressed = true
	get_viewport().push_input(ev)
	var solta: InputEventKey = ev.duplicate()
	solta.pressed = false
	get_viewport().push_input(solta)


func _tecla_numero(n: int) -> void:
	_tecla(KEY_0 + n)


func _clicar(controle: Control) -> void:
	var centro: Vector2 = controle.get_global_rect().get_center()
	for apertado in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = apertado
		ev.position = centro
		ev.global_position = centro
		get_viewport().push_input(ev)


## Sobe "n" níveis de uma vez, pelo caminho real (gema coletada -> Progressao).
func _subir_niveis(n: int) -> void:
	var xp: int = 0
	for i in n:
		xp += Progressao.xp_para_proximo_nivel(progressao.nivel + i)
	Eventos.gema_coletada.emit(xp)


## Responde a triagem inteira pela tecla 1-6. acertar = cor certa; senão uma errada.
func _responder_triagem(acertar: bool) -> void:
	assert_true(await _esperar(func() -> bool: return triagem.fase == Triagem.Fase.ITEM), "a triagem mostrou o 1º item")
	var inicio: int = Time.get_ticks_msec()
	while triagem.fase != Triagem.Fase.CARTAS and triagem.fase != Triagem.Fase.INATIVA:
		if Time.get_ticks_msec() - inicio > MAX_ESPERA_SEG * 1000.0:
			fail_test("a triagem não terminou: travou")
			return
		if triagem.fase == Triagem.Fase.ITEM:
			var certa: String = str(triagem.itens[triagem.indice]["cor"])
			var cor: String = certa if acertar else _cor_errada(certa)
			_tecla_numero(CORES.ORDEM.find(cor) + 1)
		else:
			# Balão do erro / resumo: apertar uma tecla pula (como o jogador apressado)
			_tecla_numero(1)
		await get_tree().process_frame


func _cor_errada(certa: String) -> String:
	for c in CORES.ORDEM:
		if c != certa:
			return c
	return ""


func _esperar_cartas() -> bool:
	return await _esperar(func() -> bool: return tela_cartas.visible and not upgrades.cartas_atuais.is_empty())


func _botoes_cartas() -> Array:
	return tela_cartas.linha_cartas.get_children().filter(func(b: Node) -> bool: return not b.is_queued_for_deletion())


## As 3 condições de "não travou".
func _conferir_destravado(contexto: String) -> void:
	assert_true(await _esperar(func() -> bool: return not get_tree().paused), contexto + ": a árvore despausou")
	assert_false(tela_cartas.visible, contexto + ": cartas escondidas")
	assert_false(tela_triagem.visible, contexto + ": triagem escondida")
	assert_eq(triagem.fase, Triagem.Fase.INATIVA, contexto + ": triagem inativa")
	await _conferir_jogador_anda(contexto)


func _conferir_jogador_anda(contexto: String) -> void:
	# Longe da borda direita para o limite da areia não segurar o jogador
	jogador.global_position = Vector2(Config.ARENA.LARGURA * 0.5, Config.ARENA.ALTURA * 0.7)
	jogador.reset_physics_interpolation()
	var x0: float = jogador.global_position.x
	Input.action_press("mover_direita")
	var andou: bool = await _esperar(func() -> bool: return jogador.global_position.x > x0 + 5.0, 2.0)
	Input.action_release("mover_direita")
	assert_true(andou, contexto + ": o jogador volta a andar")


# --- Fluxos ---

func test_level_up_simples_tecla() -> void:
	_subir_niveis(1)
	assert_true(get_tree().paused, "a triagem pausa o jogo")
	await _responder_triagem(true)
	assert_true(await _esperar_cartas(), "cartas aparecem depois da triagem")
	await _esperar_atraso_carta()
	_tecla_numero(1)
	if triagem.e_perfeita(triagem.acertos, triagem.itens.size()):
		# Perfeita = 2 rodadas: a 2ª precisa APARECER (o bug escondia esta tela)
		assert_true(await _esperar_cartas(), "2ª rodada visível")
		await _esperar_atraso_carta()
		_tecla_numero(2)
	await _conferir_destravado("level-up simples")


func test_triagem_perfeita_duas_rodadas_a_segunda_aparece() -> void:
	_subir_niveis(1)
	await _responder_triagem(true)
	assert_true(await _esperar_cartas())
	assert_eq(int(triagem.ultimo_resultado["escolhas"]), CFG_TRIAGEM.ESCOLHAS_PERFEITA)
	assert_string_contains(tela_cartas.titulo.text, "Carta 1 de 2")
	await _esperar_atraso_carta()
	_tecla_numero(1)
	await _quadros(1)
	# Causa raiz do travamento: a 2ª rodada era mostrada e escondida no MESMO sinal
	assert_true(tela_cartas.visible, "a 2ª rodada de cartas está visível")
	assert_string_contains(tela_cartas.titulo.text, "Carta 2 de 2")
	assert_true(get_tree().paused)
	await _esperar_atraso_carta()
	_tecla_numero(3)
	await _conferir_destravado("triagem perfeita")


func test_triagem_ruim_duas_cartas() -> void:
	_subir_niveis(1)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	assert_eq(_botoes_cartas().size(), CFG_TRIAGEM.CARTAS_RUIM, "triagem ruim: só 2 cartas")
	await _esperar_atraso_carta()
	_tecla_numero(3) # não existe a 3ª carta: ignorada, a tela continua
	await _quadros(1)
	assert_true(tela_cartas.visible)
	_tecla_numero(2)
	await _conferir_destravado("triagem ruim")


func test_varios_level_ups_de_uma_vez() -> void:
	_subir_niveis(3)
	assert_eq(triagem.niveis_pendentes, 3)
	for rodada in 3:
		await _responder_triagem(false)
		assert_true(await _esperar_cartas(), "cartas da triagem %d" % (rodada + 1))
		await _esperar_atraso_carta()
		_tecla_numero(1)
	await _conferir_destravado("3 level-ups seguidos")


func test_escolha_por_clique() -> void:
	_subir_niveis(1)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	await _esperar_atraso_carta()
	var botoes: Array = _botoes_cartas()
	_clicar(botoes[0])
	await _quadros(1)
	if tela_cartas.visible:
		# Sem layout de verdade no modo headless o clique pode não acertar: aperta o botão
		botoes[0].pressed.emit()
	await _conferir_destravado("clique")


func test_escolher_rapido_demais_e_ignorado_e_tarde_funciona() -> void:
	_subir_niveis(1)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	_tecla_numero(1) # antes do atraso: ignorado (o jogador ainda estava apertando 1-6)
	await _quadros(1)
	assert_true(tela_cartas.visible, "tecla antes do atraso não escolhe")
	# Muito tarde: 3 s depois ainda funciona
	await _esperar(func() -> bool: return false, 3.0)
	_tecla_numero(1)
	await _conferir_destravado("escolha tardia")


func test_troca_de_cartas_tecla_r() -> void:
	upgrades.rerolls_restantes = 2
	Eventos.rerolls_mudou.emit(2)
	_subir_niveis(1)
	await _responder_triagem(true)
	assert_true(await _esperar_cartas())
	var titulo_antes: String = tela_cartas.titulo.text
	await _esperar_atraso_carta()
	_tecla(KEY_R)
	await _quadros(1)
	assert_eq(upgrades.rerolls_restantes, 1, "a troca foi usada")
	assert_true(tela_cartas.visible, "cartas novas na tela")
	assert_eq(tela_cartas.titulo.text, titulo_antes, "trocar não pula para a 'carta 2 de 2'")
	await _esperar_atraso_carta()
	_tecla_numero(1)
	assert_true(await _esperar_cartas(), "2ª rodada da perfeita")
	await _esperar_atraso_carta()
	_tecla(KEY_R)
	await _quadros(1)
	await _esperar_atraso_carta()
	_tecla_numero(2)
	await _conferir_destravado("troca de cartas")


func test_evolucao_e_hit_stop_voltam_ao_normal() -> void:
	upgrades.armas["jato"] = CFG_ARMAS.NIVEL_MAX # a mangueira vem do jato (o gari começa com a vassoura)
	upgrades.passivas[CFG_ARMAS.EVOLUCOES["mangueira"]["passiva"]] = 1
	_subir_niveis(1)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	assert_eq(upgrades.cartas_atuais[0]["tipo"], "evolucao", "a evolução vem garantida na 1ª carta")
	await _esperar_atraso_carta()
	_tecla_numero(1)
	await _conferir_destravado("evolução")
	assert_true(upgrades.armas.has("mangueira"))
	assert_true(await _esperar(func() -> bool: return is_equal_approx(Engine.time_scale, 1.0), 1.0), "o hit-stop devolve o tempo")


func test_esc_durante_as_cartas_e_ignorado_e_depois_abre_e_fecha() -> void:
	_subir_niveis(1)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	_tecla(KEY_ESCAPE)
	await _quadros(1)
	assert_false(pausa.aberta, "ESC não abre a pausa por cima das cartas")
	await _esperar_atraso_carta()
	_tecla_numero(1)
	await _conferir_destravado("ESC nas cartas")
	# Logo depois das cartas: ESC abre e fecha normalmente
	_tecla(KEY_ESCAPE)
	await _quadros(1)
	assert_true(pausa.aberta)
	assert_true(get_tree().paused)
	_tecla(KEY_ESCAPE)
	await _quadros(1)
	assert_false(pausa.aberta)
	await _conferir_destravado("ESC depois das cartas")


func test_esc_durante_a_triagem_e_ignorado() -> void:
	_subir_niveis(1)
	await _esperar(func() -> bool: return triagem.fase == Triagem.Fase.ITEM)
	_tecla(KEY_ESCAPE)
	await _quadros(1)
	assert_false(pausa.aberta)
	await _responder_triagem(false)
	assert_true(await _esperar_cartas())
	await _esperar_atraso_carta()
	_tecla_numero(1)
	await _conferir_destravado("ESC na triagem")


func test_tudo_no_maximo_sem_cartas_nao_trava() -> void:
	upgrades.armas = {}
	for evo in CFG_ARMAS.EVOLUCOES:
		upgrades.armas[evo] = CFG_ARMAS.NIVEL_EVOLUCAO
	for p in CFG_UP.PASSIVAS:
		upgrades.passivas[p] = CFG_UP.NIVEL_MAX_PASSIVA
	_subir_niveis(2)
	# Sem cartas, a 2ª triagem começa direto depois do resumo da 1ª: um laço responde as duas
	await _responder_triagem(false)
	assert_eq(triagem.triagens_feitas, 2, "uma triagem por nível, mesmo sem cartas")
	await _conferir_destravado("tudo no máximo")


func test_level_up_no_mesmo_quadro_da_vitoria() -> void:
	partida.terminar(true)
	_subir_niveis(1)
	await _quadros(1)
	assert_false(get_tree().paused, "a partida acabou: nenhuma triagem pausa o jogo")
	assert_eq(triagem.fase, Triagem.Fase.INATIVA)
	assert_false(tela_triagem.visible)


func test_level_up_e_depois_derrota_no_mesmo_quadro() -> void:
	_subir_niveis(1)
	partida.somar_poluicao(partida.poluicao_max)
	await _quadros(1)
	assert_false(get_tree().paused, "a derrota despausa")
	assert_eq(triagem.fase, Triagem.Fase.INATIVA)
	assert_false(tela_triagem.visible, "a triagem sai da frente no fim da partida")
	assert_false(tela_cartas.visible)


func test_erro_da_triagem_estoura_a_poluicao_no_meio_das_cartas() -> void:
	partida.poluicao = partida.poluicao_max - CFG_TRIAGEM.POLUICAO_POR_ERRO_TRIAGEM * 0.5
	_subir_niveis(1)
	await _esperar(func() -> bool: return triagem.fase == Triagem.Fase.ITEM)
	_tecla_numero(CORES.ORDEM.find(_cor_errada(str(triagem.itens[0]["cor"]))) + 1)
	await _quadros(2)
	assert_false(partida.em_andamento, "o erro estourou a Poluição: derrota")
	assert_false(get_tree().paused)
	assert_false(tela_triagem.visible)
	assert_false(tela_cartas.visible)
