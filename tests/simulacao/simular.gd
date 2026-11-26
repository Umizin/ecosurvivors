extends SceneTree
## Simulação headless de uma partida com um "bot" (ferramenta do grupo, não vai no jogo).
## Serve para: (1) provar que a cena roda sem erro de script, (2) medir o custo por quadro
## com a horda cheia e (3) dar números ao balanceamento.
##
## Uso (na pasta do projeto):
##   Godot_v4.3-stable_win64_console.exe --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=certo seg=310
## Ciclo de 2026-11-22 (triagem relâmpago). O MOVIMENTO é igual em todos os modos (foge da
## horda e busca gemas); só muda como o bot responde a triagem:
##   certo     -> responde a lixeira certa em ~0,8 s, com ~10% de erro "humano" nos ambíguos
##   aleatorio -> aperta uma lixeira qualquer em ~0,8 s (quem não sabe separar)
##   lento     -> não responde: deixa o tempo de cada item estourar
## semente=N define a semente do bot e dos sistemas explicitamente semeados; não garante
## repetição integral dos eventos e estatísticas, pois há outras fontes de aleatoriedade.
## No fim imprime uma linha "RESUMO ..." (tempo, vitória, acertos, poluição...).
## --fixed-fps 60 faz cada quadro valer 1/60 s, então 300 s de jogo rodam o mais rápido
## que a CPU deixar, e o tempo real por quadro mede o custo do jogo.
## Capturas (precisam rodar SEM --headless):
##   captura_triagem=S -> no segundo S força um level-up e salva docs/arte/captura_triagem.png
##   captura_combate=S -> no segundo S salva docs/arte/captura_combate.png
##   captura_evolucao=S -> força as 3 evoluções e salva docs/arte/captura_evolucao.png
##   captura_nome=NOME  -> salva em docs/arte/NOME.png em vez do nome padrão da captura
##   captura_etapa2=TIPO captura_seg=S -> Etapa 2 (2026-11-24): TIPO = chefe (Sacolão com a
##     barra e o relógio), ecoponto (preço flutuando + HUD de itens) ou cartas_raridade
##     (cartas de raridades diferentes); salva docs/arte/captura_TIPO.png
##     2026-11-25: TIPO = fusao (força as 3 fusões e espera elas agirem)
##     2026-11-25: TIPO = evolucoes2 (as 4 evoluções novas + itens novos na HUD)
##   chefe=ID -> com captura_etapa2=chefe, qual chefe aparece (padrão: sacolao)
##   2026-11-25 (Etapa 2.6): captura_etapa2=mapa_dia / mapa_noite -> jogador no calçadão
##     perto do letreiro, 2 ciclistas na ciclovia; a noite pula o relógio para o fim
##     (postes acesos). Salva docs/arte/captura_mapa_dia.png / captura_mapa_noite.png
##   mapa_antigo=1 -> chão e objetos da arte ANTIGA (ignora as chaves de config/arena.gd),
##     para comparar (com captura_nome=captura_mapa_antigo_noite)
##   2026-11-25: captura_etapa2=habilidades chefe=ID habilidade=H -> o chefe usa H na hora e a
##     foto sai no meio do aviso (docs/arte/captura_habilidades.png)
##   personagem=ID pet=ID -> joga com esse personagem/pet (o perfil de teste destrava os dois;
##     o personagem destravado também põe a arma dele no sorteio, como na loja)

const CENA_JOGO := "res://cenas/jogo.tscn"
const CORES = preload("res://scripts/config/cores.gd")
const ARENA = preload("res://scripts/config/arena.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const SEG_POR_RELATORIO: float = 30.0
const RAIO_FUGA: float = 220.0
const PESO_GEMA: float = 0.8
## Etapa 2f/2g: o bot também vai até o bueiro e até o ecoponto que ele consegue pagar
## (o mesmo para todos os modos: só a triagem muda entre eles)
const PESO_OBJETIVO: float = 1.2
## 2026-11-25: o bot vê o aviso das habilidades dos chefes e sai da área (como um jogador
## atento). Igual em todos os modos. Forte: sair do aviso vale mais que pegar a gema.
const PESO_PERIGO: float = 3.0
## Tempo que o bot leva para responder cada item da triagem (humano rápido)
const TEMPO_RESPOSTA_SEG: float = 0.8
## "certo": chance de errar um item ambíguo (ambiguidade >= AMBIGUIDADE_DIFICIL)
const CHANCE_ERRO_AMBIGUO: float = 0.10
const AMBIGUIDADE_DIFICIL: int = 3
## Preferência do bot nas cartas (menor = escolhe antes)
const PRIORIDADE_CARTA := {"evolucao": -1, "fusao": -1, "nova": 0, "subir": 1, "passiva": 2}
const QUADROS_ATE_CAPTURA_TRIAGEM: int = 24
const QUADROS_ATE_CAPTURA_EVOLUCAO: int = 150
const QUADROS_ATE_CAPTURA_ETAPA2: int = 50
## No meio do aviso (~0,5 s de 1 s): a área já está meio cheia e piscando
const QUADROS_ATE_CAPTURA_HABILIDADE: int = 32
## Captura do mapa (Etapa 2.6): espera a câmera assentar e os ciclistas entrarem no quadro
const QUADROS_ATE_CAPTURA_MAPA: int = 90
## Fração da partida da foto da noite (noite fechada, todos os postes acesos)
const FRACAO_NOITE_CAPTURA: float = 0.93
## Onde o jogador fica na foto do mapa (px do mundo a partir do pé do letreiro / da borda)
const DESLOCAMENTO_X_CAPTURA_MAPA: float = 160.0
const DISTANCIA_BORDA_CAPTURA_MAPA: float = 70.0
const CICLISTAS_CAPTURA_X: Array[float] = [-330.0, 260.0]
const ARQUIVO_CAPTURA_TRIAGEM := "res://docs/arte/captura_triagem.png"
const ARQUIVO_CAPTURA_COMBATE := "res://docs/arte/captura_combate.png"
const ARQUIVO_CAPTURA_EVOLUCAO := "res://docs/arte/captura_evolucao.png"

var modo: String = "certo"
var semente: int = 7
var segundos: float = 310.0
## estresse=N cria N resíduos e mantém a horda cheia (teste de desempenho, sem Poluição)
var estresse: int = 0
var captura_triagem_seg: float = -1.0
var captura_combate_seg: float = -1.0
var captura_evolucao_seg: float = -1.0
var captura_nome: String = ""
var captura_etapa2: String = ""
var captura_seg: float = -1.0
var personagem: String = ""
## Quadros entre montar a captura da Etapa 2 e salvar
var _alvo_etapa2: int = QUADROS_ATE_CAPTURA_ETAPA2
var pet: String = ""
## Etapa 2.6: força a arte antiga do chão e dos objetos (comparação)
var mapa_antigo: bool = false
var chefe_captura: String = "sacolao"
var habilidade_captura: String = ""
## Golpes de habilidade de chefe que acertaram o bot (2026-11-25, para o balanceamento)
var _golpes_habilidade: int = 0
var _poluicao_habilidade: float = 0.0
var _quadros_etapa2: int = -1
var _capturando_triagem: bool = false
var _quadros_captura: int = -1
var _evolucoes_forcadas: bool = false
var _quadros_desde_evolucao: int = 0
var _semente_aplicada: bool = false
var _poluicao: float = 0.0
var _poluicao_triagem: float = 0.0
var _escapes: Dictionary = {}
## Resposta agendada da triagem: cor e quanto falta (s). cor "" = nenhuma pendente.
var _resposta_cor: String = ""
var _resposta_falta: float = -1.0
var _t: float = 0.0
var _t_relatorio: float = 0.0
var _quadros: int = 0
var _us_acumulado: int = 0
var _us_max: int = 0
var _us_inicio: int = 0
var _rng := RandomNumberGenerator.new()
var _terminou: bool = false


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var partes: PackedStringArray = arg.split("=")
		if partes.size() != 2:
			continue
		match partes[0]:
			"modo": modo = partes[1]
			"seg": segundos = float(partes[1])
			"semente": semente = int(partes[1])
			"estresse": estresse = int(partes[1])
			"captura_triagem": captura_triagem_seg = float(partes[1])
			"captura_combate": captura_combate_seg = float(partes[1])
			"captura_evolucao": captura_evolucao_seg = float(partes[1])
			"captura_nome": captura_nome = partes[1]
			"captura_etapa2": captura_etapa2 = partes[1]
			"captura_seg": captura_seg = float(partes[1])
			"personagem": personagem = partes[1]
			"pet": pet = partes[1]
			"chefe": chefe_captura = partes[1]
			"habilidade": habilidade_captura = partes[1]
			"mapa_antigo": mapa_antigo = partes[1] == "1"
	_rng.seed = semente
	# deferred: o _ready do Perfil (que ZERA o perfil de teste) roda depois do _initialize;
	# o personagem/pet só pode ser escolhido depois dele, e antes da cena do jogo abrir.
	_abrir_jogo.call_deferred()
	if estresse > 0:
		_criar_horda.call_deferred()
	var eventos: Node = root.get_node("Eventos")
	eventos.cartas_oferecidas.connect(_on_cartas)
	eventos.partida_terminou.connect(_on_fim)
	eventos.triagem_item.connect(_on_triagem_item)
	eventos.triagem_resposta.connect(_on_triagem_resposta)
	eventos.residuo_escapou.connect(func(_d: Dictionary, motivo: String) -> void: _escapes[motivo] = int(_escapes.get(motivo, 0)) + 1)
	eventos.poluicao_mudou.connect(func(v: float, _m: float) -> void: _poluicao = v)
	eventos.chefe_apareceu.connect(func(i: Dictionary) -> void: print("  [%5.1fs] chefe %s apareceu (vida %d)" % [_t, i["id"], i["vida_max"]]))
	eventos.chefe_derrotado.connect(func(id: String, _p: Vector2) -> void: print("  [%5.1fs] chefe %s DERROTADO" % [_t, id]))
	eventos.perigo_atingiu.connect(func(_tipo: String, pol: float) -> void:
		_golpes_habilidade += 1
		_poluicao_habilidade += pol)
	eventos.chefe_afundou.connect(func(id: String) -> void: print("  [%5.1fs] chefe %s afundou" % [_t, id]))
	print("SIMULACAO modo=%s seg=%d semente=%d" % [modo, segundos, semente])


func _abrir_jogo() -> void:
	_escolher_personagem_e_pet()
	if mapa_antigo:
		# load() aqui (e não o nome da classe no topo): o script do mapa usa os autoloads, que
		# só existem depois do _initialize
		var arena_viva: GDScript = load("res://scripts/entidades/arena_viva.gd")
		arena_viva.chao_pixellab = false
		var todos_antigos: Dictionary = {}
		for nome in ARENA.OBJETO_NOVO:
			todos_antigos[nome] = false
		arena_viva.objeto_novo = todos_antigos
	change_scene_to_file(CENA_JOGO)


## O Perfil de teste começa zerado; destrava e escolhe o que foi pedido ANTES da cena abrir.
func _escolher_personagem_e_pet() -> void:
	var dados: Dictionary = root.get_node("Perfil").dados
	if personagem != "":
		if not dados["personagens"].has(personagem):
			dados["personagens"].append(personagem)
		dados["personagem"] = personagem
	if pet != "":
		dados["pets"].append(pet)
		dados["pet"] = pet


# --- Triagem ---

func _on_triagem_item(_indice: int, item: Dictionary) -> void:
	if _capturando_triagem:
		_quadros_captura = 0
		return # deixa o item na tela para a foto
	_resposta_cor = _escolher_cor(item)
	_resposta_falta = TEMPO_RESPOSTA_SEG if _resposta_cor != "" else -1.0


func _escolher_cor(item: Dictionary) -> String:
	var certa: String = str(item.get("cor", ""))
	match modo:
		"lento":
			return "" # nunca responde: o tempo estoura
		"aleatorio":
			return CORES.ORDEM[_rng.randi_range(0, CORES.ORDEM.size() - 1)]
	# "certo": erro humano só nos itens difíceis
	if int(item.get("ambiguidade", 1)) >= AMBIGUIDADE_DIFICIL and _rng.randf() < CHANCE_ERRO_AMBIGUO:
		var erradas: Array = CORES.ORDEM.filter(func(c: String) -> bool: return c != certa)
		return erradas[_rng.randi_range(0, erradas.size() - 1)]
	return certa


func _on_triagem_resposta(registro: Dictionary) -> void:
	if not bool(registro.get("acerto", false)):
		_poluicao_triagem += preload("res://scripts/config/triagem.gd").POLUICAO_POR_ERRO_TRIAGEM


func _responder_triagem(delta: float) -> void:
	if _resposta_falta < 0.0:
		return
	_resposta_falta -= delta
	if _resposta_falta <= 0.0:
		_resposta_falta = -1.0
		root.get_node("Eventos").triagem_responder.emit(_resposta_cor)


func _on_cartas(cartas: Array) -> void:
	var escolha: int = 0
	for i in cartas.size():
		if PRIORIDADE_CARTA[cartas[i].tipo] < PRIORIDADE_CARTA[cartas[escolha].tipo]:
			escolha = i
	# deferred: escolher dentro do próprio sinal reentraria no Upgrades
	root.get_node("Eventos").carta_escolhida.emit.call_deferred(escolha)


# --- Fim ---

func _on_fim(vitoria: bool) -> void:
	_terminou = true
	print("FIM: %s em %.1fs" % ["VITORIA" if vitoria else "DERROTA", _t])
	_resumo(vitoria)


## Linha única para montar a tabela do balanceamento.
func _resumo(vitoria: bool) -> void:
	var tele: Node = root.get_node("Telemetria")
	var r: Dictionary = tele.resumo_partida()
	r["vitoria"] = vitoria # o bot escuta o fim ANTES da Telemetria (conectou primeiro)
	print("RESUMO modo=%s semente=%d tempo=%.0f vitoria=%s nivel=%d triagens=%d perfeitas=%d respostas=%d acertos=%d taxa=%.0f%% t_resp=%.2f combo_max=%d poluicao=%.0f (triagem %.0f) destruidos=%d escapes=%s dourados=%d/%d moedas=%d" % [
		modo, semente, _t, "sim" if vitoria else "nao", tele.nivel_final, tele.triagens, tele.triagens_perfeitas,
		tele.total_respostas(), tele.total_acertos(), tele.taxa_acerto_geral() * 100.0, tele.tempo_medio_resposta(),
		tele.combo_maximo, _poluicao, _poluicao_triagem, tele.destruidos, _escapes,
		tele.dourados_acertados, tele.dourados_vistos, Moedas.calcular(r)])
	print("  armas=%s acerto_por_minuto=%s" % [_armas_atuais(), tele.taxa_acerto_por_minuto().map(func(v: float) -> String: return "%.0f%%" % (v * 100.0))])
	print("  habilidades de chefe que acertaram o bot=%d (poluicao %.1f)" % [_golpes_habilidade, _poluicao_habilidade])
	print("  chefes derrotados=%s afundados=%s bueiros=%d tampinhas=%d ecopontos=%d itens=%s raridades=%s" % [
		tele.chefes_derrotados, tele.chefes_afundados, tele.bueiros_consertados, tele.tampinhas_coletadas,
		tele.ecopontos_abertos, tele.itens_obtidos, tele.raridades_cartas])


func _armas_atuais() -> String:
	if current_scene == null or not current_scene.has_node("Sistemas/Upgrades"):
		return "?"
	return str(current_scene.get_node("Sistemas/Upgrades").armas)


# --- Laço ---

func _process(delta: float) -> bool:
	_medir_quadro()
	if _quadros_etapa2 >= 0:
		# Conta também com a árvore pausada (a captura das cartas é com o jogo pausado)
		_quadros_etapa2 += 1
		if _quadros_etapa2 == _alvo_etapa2:
			_salvar("res://docs/arte/captura_%s.png" % captura_etapa2)
			return true
		if paused:
			return false
	if _quadros_captura >= 0:
		_quadros_captura += 1
		if _quadros_captura == QUADROS_ATE_CAPTURA_TRIAGEM:
			_salvar(ARQUIVO_CAPTURA_TRIAGEM)
			return true
	if paused:
		_responder_triagem(delta) # a triagem roda com a árvore pausada
		return false
	_t += delta
	var jogo: Node = current_scene
	if jogo == null or jogo.name != "Jogo":
		return _terminou or _t >= segundos
	_preparar(jogo)
	if _capturas(jogo):
		return true
	if estresse > 0 and _t > 1.0:
		_completar_horda()
	if _quadros_etapa2 < 0:
		_mover(jogo, jogo.get_node("Jogador"))
	else:
		for acao in ["mover_esquerda", "mover_direita", "mover_cima", "mover_baixo"]:
			Input.action_release(acao) # parado para a foto
	_t_relatorio += delta
	if _t_relatorio >= SEG_POR_RELATORIO:
		_t_relatorio = 0.0
		_relatorio(jogo)
	if _t >= segundos and not _terminou:
		_resumo(false)
	return _terminou or _t >= segundos


func _medir_quadro() -> void:
	var agora: int = Time.get_ticks_usec()
	if _us_inicio > 0:
		var gasto: int = agora - _us_inicio
		_us_acumulado += gasto
		_us_max = maxi(_us_max, gasto)
		_quadros += 1
	_us_inicio = agora


## Antes do 1º _process do Ondas: a 1ª maré já sai com esta semente.
func _preparar(jogo: Node) -> void:
	if _semente_aplicada:
		return
	_semente_aplicada = true
	jogo.get_node("Sistemas/Ondas").definir_semente(semente)
	jogo.get_node("Sistemas/Upgrades")._rng.seed = semente
	jogo.get_node("Sistemas/Triagem").definir_semente(semente)
	for sistema in ["Coleta", "Chefes", "Itens", "Ecopontos", "Bueiros", "Progressao"]:
		jogo.get_node("Sistemas/" + sistema).definir_semente(semente)
	# O Perfil detecta "-s res://tests/..." e começa ZERADO (sem bônus da loja).
	var perfil: Node = root.get_node("Perfil")
	print("PERFIL teste=%s arquivo=%s personagem=%s arma=%s pet=%s bonus=%s" % [perfil.modo_teste, perfil.caminho, perfil.personagem(), perfil.arma_inicial(), perfil.pet(), perfil.bonus_partida()])


## Devolve true quando a captura pedida já foi salva (encerra a simulação).
func _capturas(jogo: Node) -> bool:
	if captura_combate_seg > 0.0 and _t >= captura_combate_seg:
		_salvar(ARQUIVO_CAPTURA_COMBATE)
		return true
	if captura_triagem_seg > 0.0 and _t >= captura_triagem_seg and not _capturando_triagem:
		_capturando_triagem = true
		var prog: Node = jogo.get_node("Sistemas/Progressao")
		prog.somar_xp(prog.xp_para_proximo_nivel(prog.nivel) - prog.xp)
	if captura_etapa2 != "" and _t >= captura_seg and _quadros_etapa2 < 0:
		_quadros_etapa2 = 0
		_montar_captura_etapa2(jogo)
	if captura_evolucao_seg > 0.0 and _t >= captura_evolucao_seg:
		if not _evolucoes_forcadas:
			_evolucoes_forcadas = true
			_forcar_evolucoes(jogo)
		_quadros_desde_evolucao += 1
		if _quadros_desde_evolucao == QUADROS_ATE_CAPTURA_EVOLUCAO:
			_salvar(ARQUIVO_CAPTURA_EVOLUCAO)
			return true
	return false


## Monta a cena da captura da Etapa 2 (chefe, ecoponto ou cartas de raridade).
func _montar_captura_etapa2(jogo: Node) -> void:
	var jogador: Node2D = jogo.get_node("Jogador")
	match captura_etapa2:
		"chefe":
			var chefe: Node2D = jogo.get_node("Sistemas/Chefes").surgir(chefe_captura)
			chefe.global_position = jogador.global_position + Vector2(260, -40)
			chefe.reset_physics_interpolation()
			chefe.receber_dano(chefe.resistencia / 3)
		"habilidades":
			var c: Node2D = jogo.get_node("Sistemas/Chefes").surgir(chefe_captura)
			c.global_position = jogador.global_position + Vector2(240, -60)
			c.reset_physics_interpolation()
			var h: String = habilidade_captura if habilidade_captura != "" else str(preload("res://scripts/config/chefes.gd").HABILIDADES[chefe_captura][0])
			c.usar_habilidade(h)
			_alvo_etapa2 = QUADROS_ATE_CAPTURA_HABILIDADE
		"ecoponto":
			var eco: Node = jogo.get_node("Sistemas/Ecopontos")
			eco.criar_ecoponto(jogador.global_position + Vector2(170, -30), false)
			root.get_node("Eventos").tampinha_coletada.emit(11)
			var itens: Node = jogo.get_node("Sistemas/Itens")
			for par in [["chinelo", "rara"], ["luva", "comum"], ["luva", "epica"], ["sacola_retornavel", "lendaria"]]:
				itens.adicionar(par[0], par[1])
		"evolucoes2":
			# 2026-11-25 (Etapa 2.5): as 4 evoluções novas + uma fileira de itens novos na HUD
			_forcar_evolucoes(jogo, ["jet_ski", "bola_gigante", "ressaca", "trio_eletrico"])
			var itens2: Node = jogo.get_node("Sistemas/Itens")
			for id in ["mochila", "pimenta", "chinelada", "aspirador", "figa", "relogio", "guarda_sol", "chinelada"]:
				itens2.adicionar(id, "comum")
			_alvo_etapa2 = QUADROS_ATE_CAPTURA_EVOLUCAO
		"mapa_dia", "mapa_noite":
			_montar_captura_mapa(jogo, captura_etapa2 == "mapa_noite")
		"fusao":
			_forcar_fusoes(jogo)
			_alvo_etapa2 = QUADROS_ATE_CAPTURA_EVOLUCAO # espera as fusões agirem
		"cartas_raridade":
			paused = true
			jogo.get_node("TelaCartas").mostrar([
				{"tipo": "passiva", "id": "area", "nivel_novo": 2, "raridade": "incomum"},
				{"tipo": "subir", "id": "jato", "nivel_novo": 3, "raridade": "epica"},
				{"tipo": "nova", "id": "vassoura", "nivel_novo": 1, "raridade": "lendaria"},
			])


## Etapa 2.6: jogador no fim do calçadão, perto do letreiro MARICÁ 3D; ciclistas no quadro.
func _montar_captura_mapa(jogo: Node, noite: bool) -> void:
	var jogador: Node2D = jogo.get_node("Jogador")
	# Com o chão antigo, o letreiro 3D (pequeno) fica no calçadão, em outra coluna
	var x_letreiro: float = ARENA.LARGURA * 0.5 if ARENA.CHAO_PIXELLAB else ARENA.PL_LETREIRO_3D_PEQUENO_POS.x * ARENA.TILE_MUNDO
	jogador.global_position = Vector2(x_letreiro + DESLOCAMENTO_X_CAPTURA_MAPA, ARENA.ALTURA_JOGAVEL - DISTANCIA_BORDA_CAPTURA_MAPA)
	jogador.reset_physics_interpolation()
	if noite:
		# Para o relógio (senão o pulo de tempo chamaria os chefes) e põe a luz da noite
		jogo.get_node("Sistemas/Partida").em_andamento = false
		jogo.get_node("Sistemas/CicloDia").aplicar(FRACAO_NOITE_CAPTURA)
	var ciclistas: Node = jogo.get_node("Sistemas/Ciclistas")
	for i in CICLISTAS_CAPTURA_X.size():
		ciclistas.soltar(i, jogador.global_position.x + CICLISTAS_CAPTURA_X[i])
	_alvo_etapa2 = QUADROS_ATE_CAPTURA_MAPA


func _salvar(arquivo: String) -> void:
	if captura_nome != "":
		arquivo = "res://docs/arte/%s.png" % captura_nome
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(arquivo))
	print("captura salva: %s" % arquivo)


## Leva cada arma ao nível 5, dá a passiva par e aplica a evolução (o mesmo caminho da carta).
## "quais" vazio = as 3 evoluções originais (a captura_evolucao antiga).
func _forcar_evolucoes(jogo: Node, quais: Array = ["mangueira", "furacao", "rede_arrasto"]) -> void:
	var up: Node = jogo.get_node("Sistemas/Upgrades")
	for evo in quais:
		var base: String = CFG_ARMAS.EVOLUCOES[evo]["arma"]
		while int(up.armas.get(base, 0)) < CFG_ARMAS.NIVEL_MAX:
			up.adicionar_ou_subir_arma(base)
		if int(up.passivas.get(CFG_ARMAS.EVOLUCOES[evo]["passiva"], 0)) < 1:
			up.aplicar({"tipo": "passiva", "id": CFG_ARMAS.EVOLUCOES[evo]["passiva"], "nivel_novo": 1})
		up.aplicar({"tipo": "evolucao", "id": evo, "nivel_novo": 1})
	print("  [%5.1fs] evoluções forçadas: %s" % [_t, up.armas])


## Leva os pares ao nível 5 e aplica as 3 fusões (o mesmo caminho da carta).
func _forcar_fusoes(jogo: Node) -> void:
	var up: Node = jogo.get_node("Sistemas/Upgrades")
	for fusao in CFG_ARMAS.FUSOES:
		for base in CFG_ARMAS.FUSOES[fusao]:
			while int(up.armas.get(base, 0)) < CFG_ARMAS.NIVEL_MAX:
				up.adicionar_ou_subir_arma(base)
		up.aplicar({"tipo": "fusao", "id": fusao, "nivel_novo": 1, "raridade": "lendaria"})
	print("  [%5.1fs] fusões forçadas: %s" % [_t, up.armas])


# --- Estresse ---

func _criar_horda() -> void:
	while current_scene == null: # a troca de cena só acontece no fim do quadro
		await process_frame
	await process_frame
	# No estresse a Poluição é desligada: o objetivo é medir o custo com a horda cheia.
	var partida: Node = current_scene.get_node("Sistemas/Partida")
	root.get_node("Eventos").residuo_escapou.disconnect(partida._on_residuo_escapou)
	_completar_horda()
	print("  horda de estresse criada: %d residuos" % get_nodes_in_group("residuos").size())


func _completar_horda() -> void:
	var ondas: Node = current_scene.get_node("Sistemas/Ondas")
	var disponiveis: Array = ondas.catalogo
	for i in estresse - get_nodes_in_group("residuos").size():
		ondas._criar_residuo(disponiveis[_rng.randi_range(0, disponiveis.size() - 1)], 4)


# --- Movimento (igual em todos os modos) ---

## (Sem tipar como Residuo: este script compila antes dos autoloads existirem.)
func _mais_proximo(lista: Array, origem: Vector2) -> Node2D:
	var melhor: Node2D = null
	var melhor_d: float = INF
	for r in lista:
		var d: float = origem.distance_squared_to(r.global_position)
		if d < melhor_d:
			melhor_d = d
			melhor = r
	return melhor


## Foge dos itens próximos (soma dos vetores de repulsão), volta para o centro da areia e
## vai buscar a gema mais próxima.
func _mover(jogo: Node, jogador: Node2D) -> void:
	var p: Vector2 = jogador.global_position
	var fuga := Vector2.ZERO
	for r in get_nodes_in_group("residuos"):
		var d: Vector2 = p - r.global_position
		var dist: float = d.length()
		if dist < RAIO_FUGA and dist > 0.0:
			fuga += d / dist * (RAIO_FUGA - dist)
	var centro: Vector2 = ARENA.NASCIMENTO
	var dir: Vector2 = fuga.normalized() + (centro - p) / ARENA.LARGURA
	var gema: Node2D = _mais_proximo(jogo.get_node("Gemas").get_children(), p)
	if gema:
		dir += p.direction_to(gema.global_position) * PESO_GEMA
	var objetivo: Node2D = _objetivo(jogo, p)
	if objetivo:
		dir += p.direction_to(objetivo.global_position) * PESO_OBJETIVO
	dir += _fugir_dos_avisos(p) * PESO_PERIGO
	for acao in ["mover_esquerda", "mover_direita", "mover_cima", "mover_baixo"]:
		Input.action_release(acao)
	if dir.x < 0.0: Input.action_press("mover_esquerda", minf(1.0, -dir.x))
	if dir.x > 0.0: Input.action_press("mover_direita", minf(1.0, dir.x))
	if dir.y < 0.0: Input.action_press("mover_cima", minf(1.0, -dir.y))
	if dir.y > 0.0: Input.action_press("mover_baixo", minf(1.0, dir.y))


## Saída da área de cada aviso de habilidade em que o bot está (faixa: sobe ou desce).
func _fugir_dos_avisos(p: Vector2) -> Vector2:
	var saida := Vector2.ZERO
	for perigo in get_nodes_in_group("perigos"):
		if not perigo.e_ameaca() or not perigo.contem(p):
			continue
		var centro: Vector2 = perigo.global_position
		if perigo.forma == 2: # Perigo.Forma.FAIXA
			saida += Vector2(0.0, 1.0 if p.y >= centro.y else -1.0)
		else:
			saida += (p - centro).normalized() if p != centro else Vector2.DOWN
	return saida


## Bueiro ativo ou o ecoponto mais perto que dá para abrir (grátis ou com tampinhas).
func _objetivo(jogo: Node, p: Vector2) -> Node2D:
	var bueiros: Node = jogo.get_node("Sistemas/Bueiros")
	if is_instance_valid(bueiros.bueiro_atual):
		return bueiros.bueiro_atual
	var eco: Node = jogo.get_node("Sistemas/Ecopontos")
	var abriveis: Array = eco.ecopontos.filter(func(e: Node) -> bool: return e.estado == 0 and (e.gratis or eco.tampinhas >= eco.preco_atual()))
	return _mais_proximo(abriveis, p)


func _relatorio(jogo: Node) -> void:
	var tele: Node = root.get_node("Telemetria")
	var partida: Node = jogo.get_node("Sistemas/Partida")
	var prog: Node = jogo.get_node("Sistemas/Progressao")
	var ms_medio: float = (_us_acumulado / maxf(1.0, _quadros)) / 1000.0
	print("[%5.1fs] residuos=%d nivel=%d poluicao=%.0f triagens=%d acertos=%d/%d destruidos=%d escapes=%s | ms/quadro medio=%.2f max=%.2f" % [
		_t, get_nodes_in_group("residuos").size(), prog.nivel, partida.poluicao, tele.triagens,
		tele.total_acertos(), tele.total_respostas(), tele.destruidos, _escapes, ms_medio, _us_max / 1000.0])
	_us_acumulado = 0
	_us_max = 0
	_quadros = 0
