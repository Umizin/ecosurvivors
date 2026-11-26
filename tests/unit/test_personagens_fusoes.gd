extends GutTest
## Personagens com arma própria, armas liberadas pelo desbloqueio e fusões (ESCOPO §5 Etapa 2d).

const CFG = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_META = preload("res://scripts/config/meta.gd")


func _passivas() -> Dictionary:
	var p := {}
	for id in CFG.PASSIVAS:
		p[id] = 0
	return p


func _perfil_com(personagem: String) -> Dictionary:
	var p: Dictionary = Loja.perfil_vazio()
	if personagem != CFG_META.PERSONAGEM_INICIAL:
		p["personagens"].append(personagem)
	p["personagem"] = personagem
	return p


func test_cada_personagem_comeca_com_a_sua_arma_e_bonus() -> void:
	# ESCOPO §5 Etapa 2.5: o gari passou a começar com a vassoura
	var esperado := {"gari": "vassoura", "catadora": "rede", "salva_vidas": "boia",
		"jogadora_volei": "bola_volei", "surfista": "onda", "ciclista": "sino"}
	for id in esperado:
		var p: Dictionary = _perfil_com(id)
		assert_eq(Loja.arma_inicial(p), esperado[id], id)
		assert_true(CFG_ARMAS.ORDEM.has(esperado[id]), "%s: arma existe" % id)
		var bonus: Dictionary = Loja.bonus_partida(p)
		for chave in CFG_META.PERSONAGENS[id]["bonus"]:
			assert_almost_eq(float(bonus[chave]), float(CFG_META.PERSONAGENS[id]["bonus"][chave]), 0.0001, "%s: bônus %s" % [id, chave])
	# Os bônus chegam aos atributos da partida
	var at: Dictionary = Upgrades.calcular_atributos(_passivas(), Loja.bonus_partida(_perfil_com("surfista")))
	assert_almost_eq(float(at["dano"]), 1.0 + float(CFG_META.PERSONAGENS["surfista"]["bonus"]["dano"]), 0.0001)
	at = Upgrades.calcular_atributos(_passivas(), Loja.bonus_partida(_perfil_com("jogadora_volei")))
	assert_almost_eq(float(at["area"]), 1.0 + float(CFG_META.PERSONAGENS["jogadora_volei"]["bonus"]["area"]), 0.0001)


func test_gari_gratis_e_demais_com_preco() -> void:
	assert_eq(int(CFG_META.PERSONAGENS["gari"]["preco"]), 0)
	for id in CFG_META.ORDEM_PERSONAGENS:
		if id != "gari":
			assert_gt(int(CFG_META.PERSONAGENS[id]["preco"]), 0, id)


func test_destravar_personagem_poe_a_arma_no_sorteio() -> void:
	var p: Dictionary = Loja.perfil_vazio()
	assert_false(Loja.armas_liberadas(p).has("onda"), "sem a surfista, a onda não sai")
	var sem: Array = Upgrades.cartas_possiveis({"jato": 1}, _passivas(), CFG_ARMAS.LIMITE_ARMAS, Loja.armas_liberadas(p))
	assert_false(sem.any(func(c: Dictionary) -> bool: return c.id == "onda"))
	p["moedas"] = 1000
	assert_true(Loja.comprar_personagem(p, "surfista"))
	# Continua jogando com o gari: mesmo assim a onda entra no sorteio
	assert_eq(p["personagem"], "gari")
	var com: Array = Upgrades.cartas_possiveis({"jato": 1}, _passivas(), CFG_ARMAS.LIMITE_ARMAS, Loja.armas_liberadas(p))
	assert_true(com.any(func(c: Dictionary) -> bool: return c.id == "onda" and c.tipo == "nova"))


func test_condicao_da_fusao() -> void:
	var m: int = CFG_ARMAS.NIVEL_MAX
	assert_eq(Upgrades.fusoes_disponiveis({"jato": m, "onda": m - 1}), [] as Array[String], "as duas no máximo")
	assert_eq(Upgrades.fusoes_disponiveis({"jato": m, "onda": m}), ["tsunami"] as Array[String])
	assert_eq(Upgrades.fusoes_disponiveis({"bola_volei": m, "boia": m}), ["cortada_relampago"] as Array[String])
	assert_eq(Upgrades.fusoes_disponiveis({"vassoura": m, "sino": m}), ["ciclone_sonoro"] as Array[String])
	assert_eq(Upgrades.fusoes_disponiveis({"tsunami": 1}), [] as Array[String], "já fundiu")


func test_carta_de_fusao_e_lendaria_e_garantida() -> void:
	var m: int = CFG_ARMAS.NIVEL_MAX
	var rng := RandomNumberGenerator.new()
	for semente in 20:
		rng.seed = semente
		var cartas: Array = Upgrades.sortear_cartas({"jato": m, "onda": m}, _passivas(), CFG_ARMAS.LIMITE_ARMAS, 3, rng, "ruim", ["jato", "onda"])
		assert_eq(cartas[0].tipo, "fusao", "a fusão entra primeiro, fora do sorteio")
		assert_eq(cartas[0].id, "tsunami")
		assert_eq(cartas[0].raridade, "lendaria")


func test_fusao_substitui_as_duas_armas() -> void:
	var arsenal: Node2D = add_child_autoqfree(Node2D.new())
	var up := Upgrades.new()
	up.arsenal = arsenal
	up.camada_projeteis = arsenal
	add_child_autoqfree(up)
	for i in CFG_ARMAS.NIVEL_MAX:
		up.adicionar_ou_subir_arma("onda")
	while int(up.armas.get("jato", 0)) < CFG_ARMAS.NIVEL_MAX:
		up.adicionar_ou_subir_arma("jato")
	up.aplicar({"tipo": "fusao", "id": "tsunami", "nivel_novo": 1, "raridade": "lendaria"})
	assert_false(up.armas.has("jato"))
	assert_false(up.armas.has("onda"))
	assert_true(up.armas.has("tsunami"))
	await wait_frames(2)
	var nomes: Array = arsenal.get_children().map(func(n: Node) -> String: return n.name)
	assert_true(nomes.has("Tsunami"))
	assert_false(nomes.has("Onda"))
	# As armas fundidas não voltam como "nova"
	var cartas: Array = Upgrades.cartas_possiveis(up.armas, _passivas(), CFG_ARMAS.LIMITE_ARMAS, CFG_ARMAS.ORDEM)
	assert_false(cartas.any(func(c: Dictionary) -> bool: return c.id in ["jato", "onda"]))


func test_cores_das_armas_novas_existem() -> void:
	for id in CFG_ARMAS.ORDEM + CFG_ARMAS.ORDEM_FUSOES:
		assert_true(CFG_ARMAS.COR_ARMA.has(id), id)
		assert_true(CFG_ARMAS.NOME.has(id), id)
		assert_true(ResourceLoader.exists("res://assets/ui/icones/%s.png" % id), "ícone de %s" % id)
