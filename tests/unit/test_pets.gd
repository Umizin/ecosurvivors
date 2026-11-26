extends GutTest
## Pets da fauna da lagoa (ESCOPO §5 Etapa 2h): comportamento básico, desbloqueio e seleção.

const CFG = preload("res://scripts/config/pets.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")
const DT: float = 1.0 / 60.0

var _golpes: Array = []


func before_each() -> void:
	_golpes = []
	Eventos.golpe.connect(_ao_golpe)


func after_each() -> void:
	Eventos.golpe.disconnect(_ao_golpe)


func _ao_golpe(r: Node2D, origem: String, dano: int) -> void:
	_golpes.append([r, origem, dano])


func _item(pos: Vector2) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, 99)
	r.position = pos
	add_child_autoqfree(r)
	return r


func _pet(id: String, dono: Node2D) -> Pet:
	var p := Pet.new()
	p.configurar(id, dono)
	add_child_autoqfree(p)
	return p


func test_pet_segue_o_jogador_com_atraso() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var p := _pet("capivara", dono)
	dono.global_position = Vector2(600, 0)
	p.avancar(DT, [], [])
	assert_true(p.global_position.distance_to(dono.global_position) > 100.0, "não teletransporta")
	for i in 240:
		p.avancar(DT, [], [])
	# 2026-11-25 (Etapa 2.5): pets mais soltos; "perto" agora é dentro da distância de voltar
	assert_true(p.global_position.distance_to(dono.global_position) < CFG.DISTANCIA_VOLTAR, "chega perto")


## ESCOPO §5 Etapa 2.5: o pet fica numa folga de ~90-140 px, passeia e não gruda.
func test_pet_solto_passeia_na_folga_sem_grudar() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var atual: Vector2 = CFG.DESLOCAMENTO_DESCANSO
	for i in 200:
		var novo: Vector2 = Pet.novo_passeio(atual, rng)
		assert_true(novo.length() >= CFG.FOLGA_MIN - 0.01 and novo.length() <= CFG.FOLGA_MAX + 0.01, "no anel da folga")
		assert_true(absf(angle_difference(atual.angle(), novo.angle())) <= CFG.PASSEIO_ANGULO_MAX_RAD + 0.01, "não cruza o jogador")
		atual = novo
	assert_eq(Pet.fora_do_espaco_pessoal(Vector2(10, 0), Vector2.ZERO), Vector2(CFG.RAIO_PESSOAL, 0))
	assert_lt(Pet.velocidade_seguir(CFG.FOLGA_MIN), Pet.velocidade_seguir(CFG.DISTANCIA_VOLTAR), "longe corre mais")
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var p := _pet("garca", dono)
	var posicoes: Array = []
	var menor: float = INF
	for i in 900:
		p.avancar(DT, [], [])
		menor = minf(menor, p.global_position.distance_to(dono.global_position))
		if i % 60 == 0:
			posicoes.append(p.global_position)
	assert_gt(menor, CFG.RAIO_PESSOAL - 0.5, "nunca gruda no jogador")
	var d: float = p.global_position.distance_to(dono.global_position)
	assert_true(d >= CFG.FOLGA_MIN * 0.8 and d <= CFG.FOLGA_MAX + 1.0, "descansa na folga (%.0f px)" % d)
	var andou: float = 0.0
	for i in range(1, posicoes.size()):
		andou += posicoes[i].distance_to(posicoes[i - 1])
	assert_gt(andou, CFG.FOLGA_MIN * 0.5, "passeia em volta (não fica plantado)")
	# O jogador anda POR CIMA do pet: ele sai da frente
	for i in 120:
		dono.global_position = dono.global_position.move_toward(p.global_position, 4.0)
		p.avancar(DT, [], [])
		assert_gt(p.global_position.distance_to(dono.global_position), CFG.RAIO_PESSOAL - 0.5)


func test_capivara_cabeceia_e_e_fraquinha() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var p := _pet("capivara", dono)
	var alvo := _item(p.global_position + Vector2(80, 0))
	for i in 180:
		p.avancar(DT, [alvo], [])
	assert_eq(_golpes.size(), 1, "uma cabeçada (é lenta: recarga longa)")
	assert_eq(_golpes[0][1], "pet_capivara")
	assert_eq(_golpes[0][2], CFG.DANO_PET)


func test_garca_bica_de_longe_e_caranguejo_perto_do_jogador() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var garca := _pet("garca", dono)
	var longe := _item(garca.global_position + Vector2(CFG.GARCA_ALCANCE * 0.8, 0))
	garca.avancar(DT, [longe], [])
	assert_eq(_golpes.size(), 1, "a garça alcança de longe")
	_golpes.clear()
	var carangueijo := _pet("caranguejo", dono)
	var fora := _item(Vector2(CFG.CARANGUEJO_RAIO * 3.0, 0))
	carangueijo.avancar(DT, [fora], [])
	assert_eq(_golpes.size(), 0, "o caranguejo só belisca quem chega perto do jogador")
	var perto := _item(Vector2(CFG.CARANGUEJO_RAIO * 0.5, 0))
	carangueijo.avancar(DT, [fora, perto], [])
	assert_eq(_golpes.size(), 1)


func test_tartaruga_busca_gema() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var p := _pet("tartaruga", dono)
	var gema := Gema.new()
	gema.position = Vector2(200, 100)
	add_child_autoqfree(gema)
	for i in 300:
		p.avancar(DT, [], [gema])
	assert_true(gema.atraida, "a gema foi buscada e voa até o jogador")
	assert_eq(p.buscados, 1)


func test_desbloqueio_e_selecao_do_pet() -> void:
	var perfil: Dictionary = Loja.perfil_vazio()
	assert_eq(perfil["pet"], CFG_META.SEM_PET, "começa sem pet")
	assert_false(Loja.escolher_pet(perfil, "garca"), "não tem ainda")
	assert_false(Loja.comprar_pet(perfil, "garca"), "sem moedas")
	perfil["moedas"] = int(CFG_META.PETS["garca"]["preco"])
	assert_true(Loja.comprar_pet(perfil, "garca"))
	assert_eq(perfil["moedas"], 0)
	assert_true(Loja.escolher_pet(perfil, "garca"))
	assert_eq(Loja.normalizar(perfil)["pet"], "garca", "a escolha sobrevive ao arquivo")
	assert_true(Loja.escolher_pet(perfil, CFG_META.SEM_PET), "sempre dá para ir sem pet")
	var sem_ter: Dictionary = Loja.perfil_vazio()
	sem_ter["pet"] = "tartaruga"
	assert_eq(Loja.normalizar(sem_ter)["pet"], CFG_META.SEM_PET, "pet não comprado no arquivo é ignorado")


func test_sistema_cria_o_pet_escolhido() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var sistema := Pets.new()
	sistema.camada = camada
	sistema.jogador = dono
	add_child_autoqfree(sistema)
	assert_null(sistema.criar(CFG_META.SEM_PET))
	var p: Pet = sistema.criar("tartaruga")
	assert_not_null(p)
	assert_eq(p.id, "tartaruga")
	assert_eq(p.get_parent(), camada)
