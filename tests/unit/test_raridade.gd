extends GutTest
## Raridade das cartas (ESCOPO §5 Etapa 2e): o sorteio usa pesos que dependem da TRIAGEM
## (perfeita puxa para as raridades altas, ruim puxa para baixo) e a raridade multiplica a
## força da melhoria. Também: carta bônus do bueiro pela Triagem (sem triagem, Etapa 2f).

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const AMOSTRAS: int = 4000


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func _contar(qualidade: String) -> Dictionary:
	var rng := _rng(11)
	var cont: Dictionary = {}
	for r in CFG.RARIDADES:
		cont[r] = 0
	for i in AMOSTRAS:
		cont[Upgrades.sortear_raridade(qualidade, rng)] += 1
	return cont


func _altas(cont: Dictionary) -> int:
	return int(cont["rara"]) + int(cont["epica"]) + int(cont["lendaria"])


func test_triagem_perfeita_aumenta_chance_de_raridade_alta() -> void:
	var perfeita: Dictionary = _contar("perfeita")
	var normal: Dictionary = _contar("normal")
	var ruim: Dictionary = _contar("ruim")
	assert_gt(_altas(perfeita), _altas(normal), "perfeita dá mais raras/épicas/lendárias que a normal")
	assert_gt(_altas(normal), _altas(ruim), "triagem ruim diminui a chance de raridade alta")
	assert_gt(int(perfeita["lendaria"]), int(normal["lendaria"]))
	assert_gt(Upgrades.mult_esperado("perfeita"), Upgrades.mult_esperado("normal"))
	assert_gt(Upgrades.mult_esperado("normal"), Upgrades.mult_esperado("ruim"))


func test_bueiro_tem_peso_nas_altas_e_sem_comum() -> void:
	var bueiro: Dictionary = _contar("bueiro")
	assert_eq(int(bueiro["comum"]), 0)
	assert_gt(Upgrades.mult_esperado("bueiro"), Upgrades.mult_esperado("perfeita"))


func test_frequencia_bate_com_os_pesos() -> void:
	var cont: Dictionary = _contar("normal")
	var pesos: Array = Upgrades.pesos_raridade("normal")
	var total: float = 0.0
	for p in pesos:
		total += float(p)
	for i in CFG.RARIDADES.size():
		var esperado: float = float(pesos[i]) / total
		assert_almost_eq(float(cont[CFG.RARIDADES[i]]) / AMOSTRAS, esperado, 0.03, CFG.RARIDADES[i])


func test_qualidade_vem_do_resultado_da_triagem() -> void:
	assert_eq(Upgrades.qualidade_da_triagem({"perfeita": true, "cartas": 3}), "perfeita")
	assert_eq(Upgrades.qualidade_da_triagem({"perfeita": false, "cartas": 3}), "normal")
	assert_eq(Upgrades.qualidade_da_triagem({"perfeita": false, "cartas": 2}), "ruim")


func test_multiplicador_de_raridade() -> void:
	assert_almost_eq(Upgrades.mult_raridade("comum"), 1.0, 0.0001)
	assert_almost_eq(Upgrades.mult_raridade("incomum"), 1.3, 0.0001)
	assert_almost_eq(Upgrades.mult_raridade("rara"), 1.6, 0.0001)
	assert_almost_eq(Upgrades.mult_raridade("epica"), 2.0, 0.0001)
	assert_almost_eq(Upgrades.mult_raridade("lendaria"), 2.5, 0.0001)


func test_evolucao_continua_dourada_e_as_outras_ganham_raridade() -> void:
	var armas := {"jato": CFG_ARMAS.NIVEL_MAX}
	var passivas := {"area": 0, "cadencia": 1, "ima": 0, "velocidade": 0}
	var cartas: Array = Upgrades.sortear_cartas(armas, passivas, CFG_ARMAS.LIMITE_ARMAS, 3, _rng(3), "perfeita")
	assert_eq(cartas[0].tipo, "evolucao")
	assert_eq(cartas[0].raridade, CFG.RARIDADE_EVOLUCAO)
	for c in cartas.slice(1):
		assert_true(CFG.RARIDADES.has(c.raridade), "carta comum/rara/... sorteada")


func _upgrades() -> Upgrades:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	return up


func test_passiva_rara_vale_mais_que_comum() -> void:
	var up: Upgrades = _upgrades()
	up.aplicar({"tipo": "passiva", "id": "area", "nivel_novo": 1, "raridade": "rara"})
	assert_eq(up.passivas["area"], 1, "o NÍVEL sobe 1 (limite de 5 e evoluções não mudam)")
	assert_almost_eq(up.atributos()["area"], 1.0 + CFG.BONUS_AREA_POR_NIVEL * 1.6, 0.0001, "força x1,6")
	up.aplicar({"tipo": "passiva", "id": "area", "nivel_novo": 2, "raridade": "comum"})
	assert_almost_eq(up.atributos()["area"], 1.0 + CFG.BONUS_AREA_POR_NIVEL * 2.6, 0.0001, "acumula")


func test_arma_epica_ganha_dano_na_arma() -> void:
	var up: Upgrades = _upgrades()
	up.aplicar({"tipo": "subir", "id": "jato", "nivel_novo": 2, "raridade": "epica"})
	var esperado: float = 1.0 + (2.0 - 1.0) * CFG.BONUS_DANO_ARMA_POR_RARIDADE
	assert_almost_eq(float(up.atributos()["dano_arma"]["jato"]), esperado, 0.0001)


## Bueiro consertado: a Triagem abre 1 rodada de cartas bônus SEM triagem e fecha certinho.
func test_carta_bonus_do_bueiro_abre_e_fecha_sem_triagem() -> void:
	var up: Upgrades = _upgrades()
	var t := Triagem.new()
	t.pausar_jogo = false
	add_child_autoqfree(t)
	var iniciadas: Array = []
	var ao_iniciar := func(_i: Array, _t: float, _p: bool) -> void: iniciadas.append(true)
	Eventos.triagem_iniciada.connect(ao_iniciar)
	Eventos.carta_bonus_pedida.emit("bueiro")
	assert_eq(t.fase, Triagem.Fase.BONUS)
	assert_eq(up.cartas_atuais.size(), CFG.CARTAS_BONUS, "3 cartas")
	assert_eq(up._qualidade_rodada, "bueiro", "pesos do bueiro")
	up.escolher(0)
	Eventos.triagem_iniciada.disconnect(ao_iniciar)
	assert_eq(t.fase, Triagem.Fase.INATIVA, "fechou e o jogo volta")
	assert_eq(iniciadas.size(), 0, "nenhuma triagem foi aberta")
