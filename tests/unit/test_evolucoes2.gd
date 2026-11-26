extends GutTest
## ESCOPO §5 Etapa 2.5 (2026-11-25): gari com a vassoura, uma evolução para cada arma
## (jet ski, bola gigante, ressaca, trio elétrico) e a regra evolução × fusão.

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")
const DT: float = 1.0 / 60.0
const NOVAS := {
	"jet_ski": "ArmaJetSki",
	"bola_gigante": "ArmaBolaGigante",
	"ressaca": "ArmaRessaca",
	"trio_eletrico": "ArmaSino",
}

var _golpes: Array = []


func before_each() -> void:
	_golpes = []
	Eventos.golpe.connect(_ao_golpe)


func after_each() -> void:
	Eventos.golpe.disconnect(_ao_golpe)


func _ao_golpe(r: Node2D, origem: String, dano: int) -> void:
	_golpes.append([r, origem, dano])


func _passivas(extra: Dictionary = {}) -> Dictionary:
	var p := {}
	for id in CFG.PASSIVAS:
		p[id] = 0
	p.merge(extra, true)
	return p


func _item(pos: Vector2, resistencia: int = 99) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, resistencia)
	r.position = pos
	add_child_autoqfree(r)
	return r


func _upgrades() -> Upgrades:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	return up


# --- 1. Gari com a vassoura ---

func test_gari_comeca_com_a_vassoura_e_o_jato_continua_no_sorteio() -> void:
	var p: Dictionary = Loja.perfil_vazio()
	p["personagem"] = CFG_META.PERSONAGEM_INICIAL
	assert_eq(Loja.arma_inicial(p), "vassoura")
	assert_true(CFG_ARMAS.ARMAS_SEMPRE_LIBERADAS.has("jato"), "o jato continua sempre liberado")
	var cartas: Array = Upgrades.cartas_possiveis({"vassoura": 1}, _passivas(), CFG_ARMAS.LIMITE_ARMAS, Loja.armas_liberadas(p))
	assert_true(cartas.any(func(c: Dictionary) -> bool: return c.tipo == "nova" and c.id == "jato"), "jato aparece como arma nova")
	assert_true(cartas.any(func(c: Dictionary) -> bool: return c.tipo == "subir" and c.id == "vassoura"))


func test_arma_inicial_orbital_cria_o_no_e_sobe_sem_quebrar() -> void:
	var up := _upgrades()
	await wait_frames(1)
	assert_true(up.armas.has(Perfil.arma_inicial()))
	up.adicionar_ou_subir_arma("vassoura")
	for i in 30:
		await wait_frames(1)
	var arma: Node = up._nos_armas.get("vassoura", null)
	assert_not_null(arma, "nó da vassoura existe")
	if arma:
		assert_eq(arma.get_child_count(), int(CFG_ARMAS.VASSOURA_QTD[1]), "vassouras do nível 2")


# --- 2. As 4 evoluções novas ---

func test_condicao_das_evolucoes_novas() -> void:
	var m: int = CFG_ARMAS.NIVEL_MAX
	for evo in NOVAS:
		var par: Dictionary = CFG_ARMAS.EVOLUCOES[evo]
		assert_eq(Upgrades.evolucoes_disponiveis({par["arma"]: m}, _passivas()), [] as Array[String], "%s: sem passiva" % evo)
		assert_eq(Upgrades.evolucoes_disponiveis({par["arma"]: m - 1}, _passivas({par["passiva"]: 1})), [] as Array[String], "%s: arma abaixo do 5" % evo)
		assert_eq(Upgrades.evolucoes_disponiveis({par["arma"]: m}, _passivas({par["passiva"]: 1})), [evo] as Array[String])
		assert_true(CFG_ARMAS.NOME.has(evo) and CFG_ARMAS.DESCRICAO_EVOLUCAO.has(evo) and CFG_ARMAS.COR_ARMA.has(evo), "%s: textos e cor" % evo)
	assert_eq(CFG_ARMAS.EVOLUCOES["jet_ski"], {"arma": "boia", "passiva": "velocidade"})
	assert_eq(CFG_ARMAS.EVOLUCOES["bola_gigante"], {"arma": "bola_volei", "passiva": "area"})
	assert_eq(CFG_ARMAS.EVOLUCOES["ressaca"], {"arma": "onda", "passiva": "ima"})
	assert_eq(CFG_ARMAS.EVOLUCOES["trio_eletrico"], {"arma": "sino", "passiva": "cadencia"})
	assert_eq(CFG_ARMAS.ORDEM.size(), CFG_ARMAS.EVOLUCOES.size(), "uma evolução para cada arma")


func test_cor_das_evolucoes_nao_e_cor_de_lixeira() -> void:
	var cores = preload("res://scripts/config/cores.gd")
	var lixeiras: Array = cores.ORDEM.map(func(c: String) -> Color: return cores.RGB[c])
	for evo in NOVAS:
		assert_false(lixeiras.has(CFG_ARMAS.COR_ARMA[evo]), evo)


func test_cada_evolucao_nova_substitui_a_arma() -> void:
	for evo in NOVAS:
		var up := _upgrades()
		var base: String = CFG_ARMAS.EVOLUCOES[evo]["arma"]
		while int(up.armas.get(base, 0)) < CFG_ARMAS.NIVEL_MAX:
			up.adicionar_ou_subir_arma(base)
		up.aplicar({"tipo": "passiva", "id": CFG_ARMAS.EVOLUCOES[evo]["passiva"], "nivel_novo": 1})
		up.oferecer_rodada(CFG.CARTAS_POR_NIVEL, 1)
		assert_eq(up.cartas_atuais[0].tipo, "evolucao", "%s garantida" % evo)
		assert_eq(up.cartas_atuais[0].id, evo)
		up.escolher(0)
		assert_false(up.armas.has(base), "%s: a base saiu" % evo)
		assert_eq(up.armas.get(evo, 0), CFG_ARMAS.NIVEL_EVOLUCAO)
		await wait_frames(1)
		assert_eq(up._nos_armas[evo].get_script().get_global_name(), NOVAS[evo])


func test_jet_ski_orbita_larga_vai_e_volta_e_golpeia() -> void:
	var r0: float = ArmaJetSki.raio_orbita(0.0, 0, 3)
	var minimo: float = INF
	var maximo: float = 0.0
	for i in 240:
		var r: float = ArmaJetSki.raio_orbita(i * DT, 0, 3)
		minimo = minf(minimo, r)
		maximo = maxf(maximo, r)
	assert_almost_eq(minimo, CFG_ARMAS.JET_SKI_RAIO_MIN, 2.0, "volta para perto")
	assert_almost_eq(maximo, CFG_ARMAS.JET_SKI_RAIO_MAX, 2.0, "sai para longe (órbita larga)")
	assert_ne(r0, ArmaJetSki.raio_orbita(0.0, 1, 3), "cada boia numa fase")
	var arma := ArmaJetSki.new()
	arma.id = "jet_ski"
	add_child_autoqfree(arma)
	arma.definir_nivel(1)
	assert_eq(arma._boias.size(), CFG_ARMAS.JET_SKI_QTD)
	var alvo := _item(Vector2.ZERO)
	var golpes: int = 0
	for i in 240:
		alvo.global_position = arma._boias[0].global_position # o monstrinho "no caminho" da boia 0
		golpes += arma.avancar(DT, [alvo])
	assert_true(golpes >= 2, "golpeia mais de uma vez (com tempo de regolpe)")
	assert_true(golpes <= int(240 * DT / CFG_ARMAS.JET_SKI_INTERVALO_REGOLPE_SEG) + 1, "sem moer o mesmo alvo")


func test_bola_gigante_rebate_na_tela_e_esmaga_em_area() -> void:
	var meia: Vector2 = CFG_ARMAS.BOLA_GIGANTE_MEIA_CAIXA
	var r: Dictionary = BolaGigante.rebater(Vector2(meia.x + 10.0, 0.0), Vector2(100, 50), meia)
	assert_true(r["bateu"])
	assert_lt(float(r["vel"].x), 0.0, "volta para dentro")
	assert_almost_eq(float(r["rel"].x), meia.x, 0.001)
	assert_false(BolaGigante.rebater(Vector2.ZERO, Vector2(100, 50), meia)["bateu"])
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var b := BolaGigante.new()
	b.configurar(dono, Vector2.ZERO, CFG_ARMAS.BOLA_GIGANTE_RAIO_ESMAGAR, "bola_gigante", Color.WHITE)
	add_child_autoqfree(b)
	var perto := _item(Vector2(CFG_ARMAS.BOLA_GIGANTE_RAIO_ESMAGAR * 0.5, 0))
	var longe := _item(Vector2(CFG_ARMAS.BOLA_GIGANTE_RAIO_ESMAGAR * 2.0, 0))
	var quiques: int = 0
	for i in int(CFG_ARMAS.BOLA_GIGANTE_INTERVALO_QUIQUE_SEG / DT) + 2:
		if b.avancar(DT, [perto, longe]):
			quiques += 1
	assert_eq(quiques, 1, "quica no intervalo")
	assert_eq(_golpes.size(), 1, "esmaga só quem está no raio")
	assert_eq(_golpes[0][0], perto)
	assert_eq(_golpes[0][2], CFG_ARMAS.BOLA_GIGANTE_DANO)


func test_ressaca_puxa_para_a_linha_e_golpeia() -> void:
	var na_faixa := _item(Vector2(200, CFG_ARMAS.RESSACA_DISTANCIA_PUXAO * 0.5))
	var fora := _item(Vector2(200, CFG_ARMAS.RESSACA_DISTANCIA_PUXAO * 2.0))
	var r := Ressaca.new()
	r.configurar(Vector2.ZERO, Vector2.RIGHT, CFG_ARMAS.RESSACA_MEIA_COMPRIMENTO, CFG_ARMAS.RESSACA_DISTANCIA_PUXAO,
		CFG_ARMAS.RESSACA_MEIA_LARGURA_GOLPE, "ressaca", Color.WHITE)
	add_child_autoqfree(r)
	var y_antes: float = na_faixa.global_position.y
	r.avancar(DT, [na_faixa, fora])
	r.avancar(CFG_ARMAS.RESSACA_DURACAO_PUXAO_SEG * 0.5, [na_faixa, fora])
	assert_lt(absf(na_faixa.global_position.y), absf(y_antes), "foi puxado para a linha")
	assert_almost_eq(na_faixa.global_position.x, 200.0, 0.01, "o puxão é de lado (não muda o 'ao longo')")
	assert_almost_eq(fora.global_position.y, CFG_ARMAS.RESSACA_DISTANCIA_PUXAO * 2.0, 0.01, "quem está longe não é puxado")
	for i in 60:
		if not r.avancar(DT, [na_faixa, fora]):
			break
	assert_eq(_golpes.size(), 1, "golpeia só quem chegou na linha")
	assert_eq(_golpes[0][0], na_faixa)
	assert_eq(Ressaca.coordenadas(Vector2.ZERO, Vector2.UP, Vector2(0, -50)), Vector2(50, 0), "eixos da linha")


func test_trio_eletrico_pulsa_rapido_e_tem_batida() -> void:
	assert_false(ArmaSino.e_batida(1))
	assert_true(ArmaSino.e_batida(CFG_ARMAS.TRIO_PULSOS_POR_BATIDA))
	var arma := ArmaSino.new()
	arma.id = "trio_eletrico"
	add_child_autoqfree(arma)
	assert_almost_eq(arma.raio(), CFG_ARMAS.TRIO_RAIO, 0.01)
	assert_gt(CFG_ARMAS.TRIO_RAIO, float(CFG_ARMAS.SINO_RAIO[CFG_ARMAS.NIVEL_MAX - 1]), "maior que o sino 5")
	var alvo := _item(Vector2(CFG_ARMAS.TRIO_RAIO * 0.5, 0))
	var batida := _item(Vector2(CFG_ARMAS.TRIO_RAIO * 1.15, 0)) # só a batida alcança
	for i in CFG_ARMAS.TRIO_PULSOS_POR_BATIDA:
		arma.avancar(CFG_ARMAS.TRIO_INTERVALO_SEG + 0.01, [alvo, batida])
	var no_alvo: Array = _golpes.filter(func(g: Array) -> bool: return g[0] == alvo)
	var na_batida: Array = _golpes.filter(func(g: Array) -> bool: return g[0] == batida)
	assert_eq(no_alvo.size(), CFG_ARMAS.TRIO_PULSOS_POR_BATIDA, "um golpe por pulso")
	assert_eq(na_batida.size(), 1, "a batida tem raio maior")
	assert_eq(int(na_batida[0][2]), CFG_ARMAS.TRIO_DANO + CFG_ARMAS.TRIO_DANO_EXTRA_BATIDA)


# --- Evolução × fusão: caminhos alternativos ---

func test_arma_evoluida_nao_entra_em_fusao() -> void:
	var m: int = CFG_ARMAS.NIVEL_MAX
	assert_eq(Upgrades.fusoes_disponiveis({"mangueira": 1, "onda": m}), [] as Array[String], "o jato virou mangueira: sem tsunami")
	assert_eq(Upgrades.fusoes_disponiveis({"jato": m, "ressaca": 1}), [] as Array[String], "a onda virou ressaca: sem tsunami")
	assert_eq(Upgrades.evolucoes_disponiveis({"tsunami": 1}, _passivas({"cadencia": 1, "ima": 1})), [] as Array[String], "fundida não evolui")


func test_evolucao_e_fusao_juntas_o_jogador_escolhe_um_caminho() -> void:
	var up := _upgrades()
	var m: int = CFG_ARMAS.NIVEL_MAX
	up.armas = {"jato": m, "onda": m}
	up.passivas["cadencia"] = 1
	var cartas: Array = Upgrades.cartas_possiveis(up.armas, up.passivas, CFG_ARMAS.LIMITE_ARMAS)
	assert_true(cartas.any(func(c: Dictionary) -> bool: return c.id == "mangueira"), "evolução oferecida")
	assert_true(cartas.any(func(c: Dictionary) -> bool: return c.id == "tsunami"), "fusão oferecida")
	up.evoluir("mangueira")
	var depois: Array = Upgrades.cartas_possiveis(up.armas, up.passivas, CFG_ARMAS.LIMITE_ARMAS)
	assert_false(depois.any(func(c: Dictionary) -> bool: return c.id == "tsunami"), "escolheu evoluir: a fusão some")
	up.fundir("tsunami")
	assert_false(up.armas.has("tsunami"), "nem forçando: falta o jato")


# --- Mochila nas armas ---

func test_mochila_soma_projeteis_nas_armas() -> void:
	var at: Dictionary = Upgrades.calcular_atributos({}, {}, {"projeteis": 1.0})
	assert_eq(int(at["projeteis"]), 1)
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var onda := ArmaOnda.new()
	onda.configurar("onda", null, camada)
	add_child_autoqfree(onda)
	assert_eq(onda.soltar(Vector2.ZERO, Vector2.RIGHT).size(), 1)
	onda.aplicar_atributos(at)
	assert_eq(onda.soltar(Vector2.ZERO, Vector2.RIGHT).size(), 2, "+1 onda")
	var boia := ArmaBoia.new()
	boia.configurar("boia", null, camada)
	add_child_autoqfree(boia)
	boia.aplicar_atributos(at)
	assert_eq(boia.arremessar(Vector2.ZERO, Vector2.RIGHT).size(), int(CFG_ARMAS.BOIA_QTD[0]) + 1, "+1 boia")
	var sino := ArmaSino.new()
	sino.id = "sino"
	add_child_autoqfree(sino)
	var raio_antes: float = sino.raio()
	sino.aplicar_atributos(at)
	assert_almost_eq(sino.raio(), raio_antes * (1.0 + CFG_ARMAS.MOCHILA_AREA_PULSO), 0.01, "pulso: +raio")
	var vassoura := ArmaVassoura.new()
	add_child_autoqfree(vassoura)
	vassoura.aplicar_atributos(at)
	assert_eq(vassoura._vassouras.size(), int(CFG_ARMAS.VASSOURA_QTD[0]) + 1, "+1 vassoura")
