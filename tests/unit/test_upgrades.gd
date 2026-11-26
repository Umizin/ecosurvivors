extends GutTest
## Cartas depois da triagem (ESCOPO §3 itens 4 e 5): o sorteio nunca oferece arma acima do
## nível 5 nem mais armas que o limite; a rodada respeita o que a triagem deu (perfeita =
## 2 rodadas; ruim = só 2 cartas); escolher uma carta aplica o upgrade.

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")


func _passivas_zeradas() -> Dictionary:
	var p := {}
	for id in CFG.PASSIVAS:
		p[id] = 0
	return p


func _estado_aleatorio(rng: RandomNumberGenerator) -> Array:
	var armas := {}
	for id in CFG_ARMAS.ORDEM:
		if rng.randf() < 0.6:
			armas[id] = rng.randi_range(1, CFG_ARMAS.NIVEL_MAX)
	var passivas := {}
	for id in CFG.PASSIVAS:
		passivas[id] = rng.randi_range(0, CFG.NIVEL_MAX_PASSIVA)
	return [armas, passivas]


func test_sorteio_respeita_nivel_maximo_e_limite_de_armas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for rodada in 300:
		var estado: Array = _estado_aleatorio(rng)
		var armas: Dictionary = estado[0]
		var limite: int = rng.randi_range(1, CFG_ARMAS.ORDEM.size())
		var cartas: Array = Upgrades.sortear_cartas(armas, estado[1], limite, CFG.CARTAS_POR_NIVEL, rng)
		assert_true(cartas.size() <= CFG.CARTAS_POR_NIVEL)
		var vistas := {}
		for c in cartas:
			var chave: String = "%s:%s" % [c.tipo, c.id]
			assert_false(vistas.has(chave), "carta repetida na mesma rodada")
			vistas[chave] = true
			if c.tipo == "subir":
				assert_true(c.nivel_novo <= CFG_ARMAS.NIVEL_MAX, "arma nunca passa do nível 5")
				assert_true(armas.has(c.id))
			elif c.tipo == "nova":
				assert_true(armas.size() < limite, "arma nova só se ainda cabe")
				assert_false(armas.has(c.id))
			else:
				assert_true(c.nivel_novo <= CFG.NIVEL_MAX_PASSIVA)


## Etapa 1.5: "tudo no máximo" agora inclui as 3 evoluções (antes de evoluir, as armas no
## nível 5 + passivas oferecem só as cartas de evolução).
func test_tudo_no_maximo_nao_oferece_nada() -> void:
	var armas := {}
	for id in CFG_ARMAS.ORDEM:
		armas[id] = CFG_ARMAS.NIVEL_MAX
	var passivas := {}
	for id in CFG.PASSIVAS:
		passivas[id] = CFG.NIVEL_MAX_PASSIVA
	var cartas: Array = Upgrades.cartas_possiveis(armas, passivas, CFG_ARMAS.LIMITE_ARMAS)
	# Etapa 2d: com as 7 armas no máximo, também sobram as 3 fusões
	assert_eq(cartas.size(), CFG_ARMAS.EVOLUCOES.size() + CFG_ARMAS.FUSOES.size(), "só sobram as evoluções e as fusões")
	for c in cartas:
		assert_true(c.tipo in ["evolucao", "fusao"])
	var evoluidas := {}
	for evo in CFG_ARMAS.EVOLUCOES:
		evoluidas[evo] = CFG_ARMAS.NIVEL_EVOLUCAO
	assert_eq(Upgrades.cartas_possiveis(evoluidas, passivas, CFG_ARMAS.LIMITE_ARMAS).size(), 0)


func test_limite_de_armas_bloqueia_arma_nova() -> void:
	var cartas: Array = Upgrades.cartas_possiveis({"jato": 1}, _passivas_zeradas(), 1)
	for c in cartas:
		assert_ne(c.tipo, "nova")


## ESCOPO §5 Etapa 2e (2026-11-24): a raridade deixou de vir do tipo; agora é sorteada em
## sortear_cartas (ver test_raridade.gd). Antes do sorteio toda carta é "comum".
func test_carta_nasce_comum_antes_do_sorteio_de_raridade() -> void:
	for c in Upgrades.cartas_possiveis({"jato": 1}, _passivas_zeradas(), CFG_ARMAS.LIMITE_ARMAS):
		assert_eq(c.raridade, CFG.RARIDADES[0])


func test_atributos_das_passivas() -> void:
	var at: Dictionary = Upgrades.calcular_atributos({"area": 2, "cadencia": 0, "ima": 1, "velocidade": 0})
	assert_almost_eq(at.area, 1.0 + 2 * CFG.BONUS_AREA_POR_NIVEL, 0.0001)
	assert_almost_eq(at.cadencia, 1.0, 0.0001)
	assert_almost_eq(at.ima, preload("res://scripts/config/progressao.gd").RAIO_IMA_BASE + CFG.BONUS_IMA_POR_NIVEL, 0.0001)


## Smoke test: a triagem pede 3 cartas, escolhe por código, aplica e fecha a rodada.
func test_fluxo_de_level_up_escolhendo_carta() -> void:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	assert_eq(up.armas.get(CFG_ARMAS.ARMA_INICIAL, 0), 1, "começa com a arma do personagem (gari = vassoura) nível 1")
	assert_eq(arsenal.get_child_count(), 1, "nó da arma inicial criado")
	var aplicadas: Array = []
	var ao_aplicar := func(c: Dictionary) -> void: aplicadas.append(c)
	Eventos.upgrade_aplicado.connect(ao_aplicar)
	var fechadas: Array = []
	var ao_fechar := func() -> void: fechadas.append(true)
	Eventos.cartas_fechadas.connect(ao_fechar)
	Eventos.cartas_pedidas.emit(CFG.CARTAS_POR_NIVEL, 1)
	assert_eq(up.cartas_atuais.size(), CFG.CARTAS_POR_NIVEL)
	var carta: Dictionary = up.cartas_atuais[0]
	Eventos.carta_escolhida.emit(0)
	Eventos.upgrade_aplicado.disconnect(ao_aplicar)
	Eventos.cartas_fechadas.disconnect(ao_fechar)
	assert_eq(fechadas.size(), 1, "a rodada fechou (a Triagem segue)")
	assert_eq(aplicadas.size(), 1)
	assert_eq(aplicadas[0], carta)
	assert_eq(up.cartas_atuais.size(), 0, "cartas fecham depois da escolha")
	if carta.tipo == "passiva":
		assert_eq(up.passivas[carta.id], 1)
	else:
		assert_eq(up.armas[carta.id], carta.nivel_novo)


func test_triagem_perfeita_da_duas_rodadas_e_ruim_so_duas_cartas() -> void:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	up.oferecer_rodada(CFG.CARTAS_POR_NIVEL, 2)
	up.escolher(0)
	assert_eq(up.cartas_atuais.size(), CFG.CARTAS_POR_NIVEL, "2ª rodada de cartas")
	up.escolher(1)
	assert_eq(up.cartas_atuais.size(), 0)
	up.oferecer_rodada(2, 1)
	assert_eq(up.cartas_atuais.size(), 2, "triagem ruim: só 2 opções")
	up.escolher(0)
