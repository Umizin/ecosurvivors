extends GutTest
## Habilidades dos chefes, animação real (quadros PixelLab) e sons por material (2026-11-25).
## Cada habilidade: recarga, aviso ANTES do efeito e efeito só DENTRO da área.

const CFG = preload("res://scripts/config/chefes.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const CFG_AUDIO = preload("res://scripts/config/audio.gd")

var alvo: Node2D
var atingidos: Array = []
var empurroes: Array = []
var lentos: Array = []
var escorregoes: Array = []
var lixos: Array = []
var habilidades: Array = []


func before_each() -> void:
	alvo = add_child_autoqfree(Node2D.new())
	alvo.global_position = Vector2(1000, 900)
	for lista in [atingidos, empurroes, lentos, escorregoes, lixos, habilidades]:
		lista.clear()
	Eventos.perigo_atingiu.connect(_on_atingiu)
	Eventos.jogador_empurrado.connect(_on_empurrado)
	Eventos.jogador_lento.connect(_on_lento)
	Eventos.jogador_escorregou.connect(_on_escorregou)
	Eventos.lixo_caiu.connect(_on_lixo)
	Eventos.chefe_habilidade.connect(_on_habilidade)


func after_each() -> void:
	Eventos.perigo_atingiu.disconnect(_on_atingiu)
	Eventos.jogador_empurrado.disconnect(_on_empurrado)
	Eventos.jogador_lento.disconnect(_on_lento)
	Eventos.jogador_escorregou.disconnect(_on_escorregou)
	Eventos.lixo_caiu.disconnect(_on_lixo)
	Eventos.chefe_habilidade.disconnect(_on_habilidade)


func _on_atingiu(tipo: String, pol: float) -> void: atingidos.append([tipo, pol])
func _on_empurrado(v: Vector2) -> void: empurroes.append(v)
func _on_lento(f: float, s: float) -> void: lentos.append([f, s])
func _on_escorregou(s: float) -> void: escorregoes.append(s)
func _on_lixo(p: Vector2) -> void: lixos.append(p)
func _on_habilidade(id: String, h: String) -> void: habilidades.append([id, h])


## Perigo no mundo, sem a física automática (o teste avança o tempo na mão)
func _por(p: Perigo, onde: Vector2) -> Perigo:
	p.position = onde
	add_child_autoqfree(p)
	p.set_physics_process(false)
	return p


func _chefe(id: String) -> Chefe:
	var c: Chefe = Chefe.criar(id, 999, alvo)
	add_child_autoqfree(c)
	c.set_physics_process(false)
	c.global_position = alvo.global_position + Vector2(200, 0)
	return c


# --- Escolha e recarga ---

func test_todo_chefe_tem_pelo_menos_2_habilidades_com_recarga_e_aviso() -> void:
	for id in CFG.ORDEM:
		var lista: Array = CFG.HABILIDADES[id]
		assert_gte(lista.size(), 2, id)
		for h in lista:
			assert_gt(float(CFG.RECARGA_HABILIDADE_SEG[h]), 0.0, h)
			if h != "oleo": # o óleo é anunciado pela própria linha da investida
				var aviso: float = float(CFG.AVISO_HABILIDADE_SEG[h])
				assert_between(aviso, 0.8, 1.0, "aviso de %s entre 0,8 e 1 s" % h)


func test_escolhe_a_primeira_pronta_da_lista() -> void:
	assert_eq(Chefe.escolher_habilidade(["vento", "embrulho"], {"vento": 0.0, "embrulho": 0.0}), "vento")
	assert_eq(Chefe.escolher_habilidade(["vento", "embrulho"], {"vento": 2.0, "embrulho": 0.0}), "embrulho")
	assert_eq(Chefe.escolher_habilidade(["vento", "embrulho"], {"vento": 2.0, "embrulho": 1.0}), "")


func test_sacolao_espera_antes_da_primeira_e_respeita_a_recarga() -> void:
	var c: Chefe = _chefe("sacolao")
	c._physics_process(CFG.ESPERA_PRIMEIRA_HABILIDADE_SEG - 0.5)
	assert_eq(habilidades.size(), 0, "nada antes da espera inicial")
	c._physics_process(1.0)
	assert_eq(habilidades, [["sacolao", "vento"]])
	assert_eq(c.recargas["vento"], CFG.RECARGA_HABILIDADE_SEG["vento"])
	c._physics_process(CFG.INTERVALO_ENTRE_HABILIDADES_SEG + 0.01)
	assert_eq(habilidades.back(), ["sacolao", "embrulho"], "vento em recarga: usa a outra")
	assert_eq(get_tree().get_nodes_in_group("perigos").size(), 1 + CFG.EMBRULHO_QTD, "1 cone + 3 sacolas")


# --- Aviso antes, efeito só dentro ---

func test_aviso_antes_do_golpe_e_so_quem_esta_dentro_leva() -> void:
	var dentro: Perigo = _por(Perigo.circulo("quique", 100.0, 1.0, 0.3, alvo), alvo.global_position + Vector2(50, 0))
	var fora: Perigo = _por(Perigo.circulo("chuva", 100.0, 1.0, 0.3, alvo), alvo.global_position + Vector2(300, 0))
	dentro.avancar(0.9)
	fora.avancar(0.9)
	assert_eq(atingidos.size(), 0, "durante o aviso ninguém é atingido")
	assert_true(dentro.e_ameaca())
	dentro.avancar(0.2)
	fora.avancar(0.2)
	assert_eq(atingidos, [["quique", CFG.POLUICAO_HABILIDADE["quique"]]], "só o quique (jogador dentro) acerta")
	assert_eq(empurroes.size(), 1)
	assert_lt(empurroes[0].x, 0.0, "empurra para LONGE do centro do impacto")
	assert_eq(lixos.size(), 1, "o lixo da chuva caiu e vira monstrinho mesmo sem acertar")


func test_cone_do_vento_so_pega_na_frente() -> void:
	var p: Perigo = _por(Perigo.cone("vento", Vector2.RIGHT, 300.0, 70.0, 0.9, 1.5, alvo), Vector2(500, 500))
	assert_true(p.contem(Vector2(700, 520)))
	assert_false(p.contem(Vector2(300, 500)), "atrás do Sacolão")
	assert_false(p.contem(Vector2(700, 800)), "fora da abertura")
	assert_false(p.contem(Vector2(900, 500)), "além do alcance")


func test_embrulho_deixa_lento_so_dentro_da_zona() -> void:
	var p: Perigo = _por(Perigo.circulo("embrulho", CFG.EMBRULHO_RAIO, 1.0, CFG.EMBRULHO_ZONA_SEG, alvo), alvo.global_position)
	p.avancar(0.5)
	assert_eq(lentos.size(), 0, "aviso: ainda não gruda")
	p.avancar(0.6)
	p.avancar(0.1)
	assert_gt(lentos.size(), 0)
	assert_eq(lentos[0][0], CFG.EMBRULHO_FATOR_LENTO)
	var n: int = lentos.size()
	alvo.global_position += Vector2(CFG.EMBRULHO_RAIO * 2.0, 0)
	p.avancar(0.1)
	assert_eq(lentos.size(), n, "fora da zona: não gruda")


func test_oleo_escorrega_so_dentro_da_poca() -> void:
	var p: Perigo = _por(Perigo.circulo("oleo", CFG.OLEO_RAIO, 0.0, CFG.OLEO_POCA_SEG, alvo), alvo.global_position + Vector2(CFG.OLEO_RAIO * 3.0, 0))
	p.avancar(0.1)
	assert_eq(escorregoes.size(), 0)
	alvo.global_position = p.global_position
	p.avancar(0.1)
	assert_eq(escorregoes, [CFG.OLEO_ESCORREGAR_SEG])
	assert_eq(atingidos.size(), 0, "óleo não polui: só atrapalha o movimento")


func test_mare_acerta_uma_vez_quem_esta_na_faixa() -> void:
	var p: Perigo = _por(Perigo.faixa("mare", 1.0, CFG.MARE_ALTURA_FAIXA, 1.0, Config.ARENA.LARGURA / CFG.MARE_VELOCIDADE, alvo), Vector2(0, alvo.global_position.y))
	p.avancar(1.0)
	assert_eq(atingidos.size(), 0, "aviso: a onda ainda não saiu")
	for i in 120:
		p.avancar(1.0 / 60.0)
	assert_eq(atingidos.size(), 1, "a onda passa pelo jogador uma vez só")
	assert_gt(empurroes[0].x, 0.0, "empurra no sentido da onda")
	var longe: Perigo = _por(Perigo.faixa("mare", 1.0, CFG.MARE_ALTURA_FAIXA, 0.1, 2.0, alvo), Vector2(0, alvo.global_position.y + CFG.MARE_ALTURA_FAIXA))
	for i in 120:
		longe.avancar(1.0 / 60.0)
	assert_eq(atingidos.size(), 1, "fora da faixa: nada")


func test_pontos_espalhados_comecam_no_jogador() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var pts: Array[Vector2] = Chefe.pontos_espalhados(alvo.global_position, 5, 200.0, rng)
	assert_eq(pts.size(), 5)
	assert_eq(pts[0], Ondas._dentro_da_areia(alvo.global_position))
	for i in range(1, 5):
		assert_lte(pts[i].distance_to(alvo.global_position), 200.01)


# --- Pneu: óleo e quique no ciclo da investida ---

func test_pneu_depois_da_tontura_usa_oleo_e_depois_quique() -> void:
	var c: Chefe = _chefe("pneu_rolante")
	c.espera_habilidade = 0.0
	c._decidir_proxima_carga()
	assert_true(c.carga_com_oleo, "1ª da lista: investida com óleo")
	assert_eq(c.modo_pneu, Chefe.ModoPneu.MIRANDO)
	c.espera_habilidade = 0.0
	c._decidir_proxima_carga()
	assert_eq(c.modo_pneu, Chefe.ModoPneu.SALTANDO, "óleo em recarga: quique")
	assert_eq(c.alvo_salto, Ondas._dentro_da_areia(alvo.global_position), "cai onde o jogador estava")
	c._decidir_proxima_carga()
	assert_eq(c.modo_pneu, Chefe.ModoPneu.MIRANDO, "as duas em recarga: investida normal")
	assert_false(c.carga_com_oleo)


func test_pneu_salta_e_cai_no_ponto_marcado() -> void:
	var c: Chefe = _chefe("pneu_rolante")
	c._comecar_quique(CFG.AVISO_HABILIDADE_SEG["quique"])
	for i in 30:
		c._mover_pneu(1.0 / 60.0)
	assert_gt(c.altura_salto(), 0.0, "no meio do salto está no alto")
	for i in 40:
		c._mover_pneu(1.0 / 60.0)
	assert_eq(c.modo_pneu, Chefe.ModoPneu.TONTO)
	assert_almost_eq(c.global_position, c.alvo_salto, Vector2.ONE)


# --- Jogador ---

func test_empurrao_freia_sozinho_e_oleo_da_inercia() -> void:
	var e: Vector2 = Vector2(600, 0)
	for i in 120:
		e = Jogador.frear_empurrao(e, 1.0 / 60.0)
	assert_eq(e, Vector2.ZERO, "em 2 s o empurrão acabou")
	var normal: Vector2 = Jogador.velocidade_suavizada(Vector2.ZERO, Vector2(240, 0), 240.0, 1.0 / 60.0)
	var oleo: Vector2 = Jogador.velocidade_suavizada(Vector2.ZERO, Vector2(240, 0), 240.0, 1.0 / 60.0, CFG.OLEO_FATOR_INERCIA)
	assert_lt(oleo.x, normal.x, "no óleo acelera bem mais devagar (desliza)")


# --- Sons por material ---

func test_som_de_golpe_e_morte_pelo_material() -> void:
	var esperado := {"azul": "papel", "vermelho": "plastico", "verde": "vidro", "amarelo": "metal", "marrom": "organico", "cinza": "rejeito"}
	for cor in esperado:
		assert_eq(Audio.som_do_golpe({"cor": cor}, false, false), "hit_" + esperado[cor])
		assert_eq(Audio.som_do_golpe({"cor": cor}, false, true), "morte_" + esperado[cor])
	assert_eq(Audio.som_do_golpe({"cor": "azul"}, true, false), "chefe_hit")
	assert_eq(Audio.som_do_golpe({}, true, true), "chefe_morte")
	assert_eq(Audio.som_do_golpe({}, false, false), "hit_rejeito", "sem cor: tum neutro")


func test_sons_novos_existem_e_estao_registrados() -> void:
	var novos: Array = ["hit_papel", "morte_vidro", "chefe_hit", "chefe_rugido", "chefe_morte",
		"aviso_vento", "aviso_quique", "aviso_chuva", "aviso_mare", "oleo_escorregar"]
	for nome in novos:
		assert_has(CFG_AUDIO.SFX, nome)
		assert_true(ResourceLoader.exists(CFG_AUDIO.PASTA_SFX + nome + CFG_AUDIO.EXTENSAO_SFX), nome)
	for h in CFG_AUDIO.AVISO_POR_HABILIDADE.values():
		assert_has(CFG_AUDIO.SFX, h)


# --- Animação real (quadros) x animação por código ---

func _existe(lista: Array) -> Callable:
	return func(c: String) -> bool: return lista.has(c)


func test_monstro_escolhe_quadros_reais_e_espelha_so_o_oeste() -> void:
	var sul: String = VisualResiduo.caminho_pixellab("x", ARTE.Direcao.SUL)
	var andar_sul: String = VisualResiduo.caminho_andar("x", ARTE.Direcao.SUL)
	var andar_leste: String = VisualResiduo.caminho_andar("x", ARTE.Direcao.LESTE)
	var arte: Dictionary = VisualResiduo.escolher_arte("x", _existe([sul, andar_sul, andar_leste]))
	var o: Array = arte["andar"]
	assert_eq(o[ARTE.Direcao.SUL], {"dir": ARTE.Direcao.SUL, "espelhar": false})
	assert_eq(o[ARTE.Direcao.OESTE], {"dir": ARTE.Direcao.LESTE, "espelhar": true}, "oeste = leste espelhado")
	assert_eq(o[ARTE.Direcao.NORTE], {}, "norte nunca espelha o sul: cai na animação por código")
	var sem: Dictionary = VisualResiduo.escolher_arte("x", _existe([sul]))
	assert_false(sem["andar"].any(func(d: Dictionary) -> bool: return not d.is_empty()), "sem quadros: só código")


func test_monstro_com_quadros_reais_anima_e_quique_fica_suave() -> void:
	var v := VisualResiduo.new()
	add_child_autoqfree(v)
	var tex := ImageTexture.create_from_image(Image.create(40, 40, false, Image.FORMAT_RGBA8))
	v._criar_pixellab([tex, tex, tex, tex])
	var sf := SpriteFrames.new()
	for d in ARTE.NOMES_ANDAR_PIXELLAB:
		sf.add_animation("andar_" + d)
		for i in 4:
			sf.add_frame("andar_" + d, tex)
	var leste := {"dir": ARTE.Direcao.LESTE, "espelhar": false}
	v._usar_andar_real(sf, [{}, leste, {}, {"dir": ARTE.Direcao.LESTE, "espelhar": true}])
	assert_true(v._sprite is AnimatedSprite2D)
	v.olhar_para(Vector2(-1, 0))
	assert_true(v.andar_desenhado)
	assert_true((v._sprite as AnimatedSprite2D).flip_h, "oeste: leste espelhado")
	v.olhar_para(Vector2(0, -1))
	assert_false(v.andar_desenhado, "norte sem quadros: quique por código cheio")
	var cheio: Dictionary = VisualResiduo.pose_do_passo(0.15, 0.0)
	var suave: Dictionary = VisualResiduo.pose_do_passo(0.15, 0.0, Config.JUICE.FATOR_POSE_COM_QUADROS_MONSTRO)
	assert_lt(suave["altura"], cheio["altura"])


func test_chefe_escolhe_idle_e_ataque_quando_existem() -> void:
	var base: String = Chefe.caminho_pixellab("sacolao")
	var idle: String = Chefe.caminho_quadros("sacolao", "idle")
	var arte: Dictionary = Chefe.escolher_arte("sacolao", _existe([base, idle]))
	assert_eq(arte["idle"], idle)
	assert_eq(arte["ataque"], "", "sem ataque: só o idle")
	assert_eq(Chefe.escolher_arte("sacolao", _existe([base]))["idle"], "", "sem quadros: anima por código")
	assert_null(Chefe.quadros_reais("", ""))


func test_chefe_com_quadros_toca_ataque_e_volta_ao_idle() -> void:
	var c: Chefe = _chefe("sacolao")
	if c._pivo == null:
		pass_test("sem arte PixelLab do sacolão nesta máquina")
		return
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var tira := ImageTexture.create_from_image(Image.create(96 * 3, 96, false, Image.FORMAT_RGBA8))
	Chefe._adicionar_tira(sf, "idle", tira, CFG.FPS_IDLE_CHEFE, true)
	Chefe._adicionar_tira(sf, "ataque", tira, CFG.FPS_ATAQUE_CHEFE, false)
	assert_eq(sf.get_frame_count("idle"), 3, "nº de quadros = largura / altura")
	c._usar_quadros_reais(sf)
	assert_eq(c._anim_real.animation, &"idle")
	c.tocar_ataque()
	assert_eq(c._anim_real.animation, &"ataque")
	c._anim_real.animation_finished.emit()
	assert_eq(c._anim_real.animation, &"idle")
