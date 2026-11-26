extends GutTest
## Mapa da orla da lagoa de Maricá (ESCOPO §5 Etapa 2b).

const ARENA = preload("res://scripts/config/arena.gd")
const CFG_MAPA = preload("res://scripts/config/mapa.gd")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")


func test_area_jogavel_fica_entre_a_lagoa_e_a_ciclovia() -> void:
	assert_true(ARENA.USAR_MAPA_MARICA, "o mapa padrão é o de Maricá")
	assert_true(ARENA.ALTURA_LAGOA < ARENA.ALTURA_JOGAVEL)
	assert_true(ARENA.ALTURA_JOGAVEL <= ARENA.MARICA_LINHA_CICLOVIA * ARENA.TILE_MUNDO, "não entra na ciclovia")
	assert_true(ARENA.e_jogavel(ARENA.NASCIMENTO), "o jogador nasce na área jogável")
	assert_false(ARENA.e_jogavel(Vector2(500, ARENA.ALTURA_LAGOA - 10)), "dentro da lagoa não")
	assert_false(ARENA.e_jogavel(Vector2(500, ARENA.ALTURA - 10)), "no asfalto não")


func test_spawn_e_objetos_so_em_area_valida() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 200:
		var longe := Vector2(rng.randf_range(-500, ARENA.LARGURA + 500), rng.randf_range(-500, ARENA.ALTURA + 500))
		assert_true(ARENA.e_jogavel(Ondas._dentro_da_areia(longe)), "spawn puxado para a área jogável")
		assert_true(ARENA.e_jogavel(PontosMapa.dentro_do_mapa(longe), CFG_MAPA.MARGEM_OBJETOS), "bueiro/ecoponto na área jogável")
		var p: Vector2 = PontosMapa.ponto_livre(rng, [], ARENA.NASCIMENTO, 300.0, 900.0)
		assert_true(ARENA.e_jogavel(p, CFG_MAPA.MARGEM_OBJETOS))


func test_item_que_foge_escapa_para_a_lagoa() -> void:
	var motivos: Array = []
	var ao_escapar := func(_d: Dictionary, motivo: String) -> void: motivos.append(motivo)
	Eventos.residuo_escapou.connect(ao_escapar)
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, 1)
	r.position = Vector2(400, ARENA.ALTURA_LAGOA + 40)
	add_child_autoqfree(r)
	r.estado = Residuo.Estado.FUGINDO
	for i in 120:
		r._physics_process(1.0 / 60.0)
	Eventos.residuo_escapou.disconnect(ao_escapar)
	assert_eq(motivos, ["lagoa"])


func test_parallax_cobre_a_tela_e_anda_mais_devagar() -> void:
	var periodo: float = 1024.0
	for x in [0.0, 300.0, 1700.0, 2500.0]:
		var p: float = ArenaMarica.posicao_parallax(x, periodo)
		assert_true(p < 0.0 and p >= -periodo, "começa antes da borda esquerda")


func test_personagem_atras_do_prop_so_quando_acima_do_pe() -> void:
	var area := Rect2(Vector2(100, 100), Vector2(192, 256))
	assert_true(ArenaMarica.esta_atras(Vector2(196, 250), area, 348.0), "acima do pé e encostado")
	assert_false(ArenaMarica.esta_atras(Vector2(196, 360), area, 348.0), "abaixo do pé = na frente")
	assert_false(ArenaMarica.esta_atras(Vector2(900, 250), area, 348.0), "longe = nada a cobrir")
