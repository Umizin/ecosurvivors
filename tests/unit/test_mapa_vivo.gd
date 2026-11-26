extends GutTest
## Mapa remodelado e vivo (ESCOPO §5 Etapa 2.6): tiles Wang do PixelLab, fallback para a arte
## antiga, ciclo de dia e noite, postes que acendem, vento e ciclistas.

const ARENA = preload("res://scripts/config/arena.gd")
const AMB = preload("res://scripts/config/ambiente.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const T = ARENA.Terreno


# --- Tiles Wang ---

func test_indice_wang_pelos_cantos() -> void:
	assert_eq(ChaoWang.indice_wang(T.SECA, T.SECA, T.SECA, T.SECA, T.CALCADAO), 0, "tudo lower")
	assert_eq(ChaoWang.indice_wang(T.CALCADAO, T.CALCADAO, T.CALCADAO, T.CALCADAO, T.CALCADAO), 15, "tudo upper")
	assert_eq(ChaoWang.indice_wang(T.SECA, T.SECA, T.CALCADAO, T.CALCADAO, T.CALCADAO), 3, "metade de baixo upper")
	assert_eq(ChaoWang.indice_wang(T.CALCADAO, T.SECA, T.SECA, T.SECA, T.CALCADAO), 8, "só NW")
	assert_eq(ChaoWang.indice_wang(T.SECA, T.SECA, T.SECA, T.CALCADAO, T.CALCADAO), 1, "só SE")


func test_posicao_na_folha_segue_o_leiame() -> void:
	assert_eq(ChaoWang.posicao_na_folha(0), Vector2i(2, 1), "índice 0 = coluna 2, linha 1")
	assert_eq(ChaoWang.posicao_na_folha(15), Vector2i(0, 3), "índice 15 = coluna 0, linha 3")
	assert_eq(ChaoWang.posicao_na_folha(13), Vector2i(0, 0))
	assert_eq(ChaoWang.posicao_na_folha(7), Vector2i(3, 3))
	var vistos: Array = []
	for i in 16:
		var p: Vector2i = ChaoWang.posicao_na_folha(i)
		assert_false(vistos.has(p), "cada índice numa posição diferente")
		vistos.append(p)


func test_escolher_tile_acha_o_par_certo() -> void:
	var borda: Dictionary = ChaoWang.escolher_tile([T.SECA, T.SECA, T.CALCADAO, T.CALCADAO])
	assert_eq(ARENA.PARES_WANG[borda["par"]]["folha"], "areia_calcadao.png")
	assert_eq(borda["coord"], Vector2i(1, 2), "índice 3 = coluna 1, linha 2")
	assert_false(borda["cheio"])
	var grama: Dictionary = ChaoWang.escolher_tile([T.GRAMA, T.GRAMA, T.GRAMA, T.GRAMA])
	assert_true(grama["cheio"])
	assert_eq(grama["coord"], Vector2i(0, 3), "grama é o upper do par: índice 15")
	var ciclovia: Dictionary = ChaoWang.escolher_tile([T.CICLOVIA, T.CICLOVIA, T.GRAMA, T.GRAMA])
	assert_eq(ARENA.PARES_WANG[ciclovia["par"]]["folha"], "ciclovia_grama_cor.png", "usa a versão _cor")
	assert_eq(ChaoWang.escolher_tile([T.LAGOA, T.LAGOA, T.SECA, T.SECA]), {}, "sem folha lagoa+seca")
	assert_eq(ChaoWang.escolher_tile([T.LAGOA, T.MOLHADA, T.SECA, T.SECA]), {}, "3 terrenos não existe")


func test_faixas_na_ordem_e_toda_celula_tem_tile() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = ARENA.SEMENTE_DECORACAO
	var molhada: Array[int] = ChaoWang.sortear_beira(rng, ARENA.VERTICES_INICIO_MOLHADA)
	var seca: Array[int] = ChaoWang.sortear_beira(rng, ARENA.VERTICES_INICIO_SECA)
	var ordem: Array = [T.LAGOA, T.MOLHADA, T.SECA, T.CALCADAO, T.CICLOVIA, T.GRAMA, T.ASFALTO]
	for vx in ARENA.COLUNAS + 1:
		var anterior: int = -1
		for vy in ARENA.LINHAS + 1:
			var t: int = ChaoWang.terreno_vertice(vx, vy, molhada, seca)
			assert_true(ordem.find(t) >= ordem.find(anterior), "de cima para baixo, na ordem das faixas")
			anterior = t
	for y in ARENA.LINHAS:
		for x in ARENA.COLUNAS:
			var cantos: Array = [
				ChaoWang.terreno_vertice(x, y, molhada, seca), ChaoWang.terreno_vertice(x + 1, y, molhada, seca),
				ChaoWang.terreno_vertice(x, y + 1, molhada, seca), ChaoWang.terreno_vertice(x + 1, y + 1, molhada, seca),
			]
			assert_false(ChaoWang.escolher_tile(cantos).is_empty(), "célula %d,%d sem tile" % [x, y])


func test_a_agua_acaba_na_linha_da_lagoa_e_o_calcadao_na_area_jogavel() -> void:
	# A borda da água fica no meio da linha de células: com a beira principal em 7, a água
	# visível termina em 6,5 linhas = ALTURA_LAGOA (onde os itens escapam)
	assert_almost_eq((ARENA.VERTICES_INICIO_MOLHADA[0] - 0.5) * ARENA.TILE_MUNDO, ARENA.ALTURA_LAGOA, 0.01)
	assert_true((ARENA.VERTICE_INICIO_CICLOVIA - 0.5) * ARENA.TILE_MUNDO >= ARENA.ALTURA_JOGAVEL, "o jogador não pisa na ciclovia")


func test_mapa_montado_cobre_tudo() -> void:
	if not ChaoWang.folhas_existem():
		pending("sem as folhas do PixelLab")
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var camadas: Dictionary = ChaoWang.montar(rng)
	var lagoa: TileMapLayer = camadas["lagoa"]
	var chao: TileMapLayer = camadas["chao"]
	assert_eq(lagoa.get_used_cells().size() + chao.get_used_cells().size(), ARENA.COLUNAS * ARENA.LINHAS)
	assert_eq(chao.get_cell_source_id(Vector2i(0, 0)), -1, "o topo é lagoa")
	assert_true(lagoa.get_cell_source_id(Vector2i(0, 0)) >= 0)
	lagoa.free()
	chao.free()


# --- Fallback para a arte antiga ---

func test_arte_nova_so_com_chave_e_png() -> void:
	assert_true(ArenaViva.escolher_novo(true, true))
	assert_false(ArenaViva.escolher_novo(false, true), "chave desligada = arte antiga")
	assert_false(ArenaViva.escolher_novo(true, false), "sem os PNGs = arte antiga")


## Chão novo/antigo x objetos todos novos / todos antigos / a escolha do config: o mapa monta
## com postes, lagoa e a camada dos ciclistas, e os postes acendem à noite.
func test_todas_as_combinacoes_de_arte_funcionam() -> void:
	var antes: Array = [ArenaViva.chao_pixellab, ArenaViva.objeto_novo]
	var todos_novos: Dictionary = {}
	var todos_antigos: Dictionary = {}
	for nome in ARENA.OBJETO_NOVO:
		todos_novos[nome] = true
		todos_antigos[nome] = false
	for chao in [true, false]:
		for objetos in [todos_novos, todos_antigos, ARENA.OBJETO_NOVO]:
			ArenaViva.chao_pixellab = chao
			ArenaViva.objeto_novo = objetos
			var arena := ArenaViva.new()
			add_child(arena)
			assert_eq(arena.chao_novo, chao and ChaoWang.folhas_existem())
			assert_true(arena._postes.size() > 0, "postes (chão %s, objetos %s)" % [chao, objetos])
			assert_not_null(arena._lagoa, "a lagoa reflete o céu")
			assert_true(arena._props.is_in_group(AMB.GRUPO_CAMADA_DECORACAO), "ciclistas têm onde andar")
			arena.aplicar_ambiente(Color.WHITE, Color.WHITE, 1.0, 1.0)
			assert_eq(arena.postes_acesos(), arena._postes.size(), "à noite, todos acesos")
			arena.aplicar_ambiente(Color.WHITE, Color.WHITE, 0.0, 0.0)
			assert_eq(arena.postes_acesos(), 0, "de dia, apagados")
			arena.free()
	ArenaViva.chao_pixellab = antes[0]
	ArenaViva.objeto_novo = antes[1]


## Escolha do usuário (2026-11-25): chão antigo; quiosque, poste, rede e coqueiro antigos; o
## resto novo. Cada objeto segue a SUA chave (e cai no antigo sem o PNG novo).
func test_escolha_por_objeto() -> void:
	assert_false(ARENA.CHAO_PIXELLAB, "chão antigo")
	for nome in ["poste", "quiosque", "rede_volei", "coqueiro"]:
		assert_false(ARENA.OBJETO_NOVO[nome], "%s antigo" % nome)
	for nome in ["amendoeira", "banco", "lixeira", "bicicletario", "barco", "pedras", "letreiro_3d"]:
		assert_true(ARENA.OBJETO_NOVO[nome], "%s novo" % nome)
	var antes: Dictionary = ArenaViva.objeto_novo
	ArenaViva.objeto_novo = {"banco": true, "poste": false}
	assert_true(ArenaViva.usa_novo("banco", ARENA.PL_BANCO))
	assert_false(ArenaViva.usa_novo("poste", ARENA.PL_POSTE), "chave desligada")
	assert_false(ArenaViva.usa_novo("quiosque", ARENA.PL_QUIOSQUE), "sem chave = antigo")
	assert_false(ArenaViva.usa_novo("banco", "nao_existe.png"), "sem o PNG = antigo")
	ArenaViva.objeto_novo = antes


## Com o chão antigo o letreiro 3D é o pequeno (1/3), de pé no calçadão (área jogável, fora da
## ciclovia), e o letreiro pintado daquele trecho sai.
func test_letreiro_3d_pequeno_no_calcadao() -> void:
	var y_pe: float = ARENA.PL_LETREIRO_3D_PEQUENO_POS.y * ARENA.TILE_MUNDO
	assert_true(y_pe > ARENA.MARICA_LINHA_CALCADAO * ARENA.TILE_MUNDO, "no calçadão")
	assert_true(y_pe <= ARENA.MARICA_LINHA_CICLOVIA * ARENA.TILE_MUNDO, "antes da ciclovia")
	assert_false(ARENA.LETREIROS_COLUNA_COM_3D.has(ARENA.PL_LETREIRO_3D_PEQUENO_POS.x), "sem pintura embaixo")
	var grande: Texture2D = ARTE.textura(ARENA.PASTA_CENARIO_PIXELLAB + ARENA.PL_LETREIRO_3D)
	var pequeno: Texture2D = ARTE.textura(ARENA.PASTA_CENARIO_PIXELLAB + ARENA.PL_LETREIRO_3D_PEQUENO)
	if grande == null or pequeno == null:
		pending("sem os PNGs do letreiro")
		return
	assert_almost_eq(float(pequeno.get_width()) / grande.get_width(), 1.0 / 3.0, 0.01, "1/3 do tamanho")


func test_poste_antigo_aceso_clareia_so_a_lampada() -> void:
	var img := Image.create(64, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.2, 0.3, 1.0))
	var clara: Image = ArenaViva.clarear_lampada(img, 2, Rect2i(1, 1, 2, 2))
	assert_true(clara.get_pixel(1, 1).r > 0.6, "vidro do 1º quadro clareou")
	assert_true(clara.get_pixel(33, 2).r > 0.6, "vidro do 2º quadro clareou")
	assert_eq(clara.get_pixel(10, 5), img.get_pixel(10, 5), "resto igual")
	assert_true(img.get_pixel(1, 1).r < 0.3, "a original não muda")


func test_objetos_do_mapa_preferem_pixellab_com_fallback() -> void:
	var tem_tudo := func(_c: String) -> bool: return true
	var nada := func(_c: String) -> bool: return false
	assert_eq(ARTE.preferir("novo.png", "antigo.png", true, tem_tudo), "novo.png")
	assert_eq(ARTE.preferir("novo.png", "antigo.png", true, nada), "antigo.png", "sem o PNG novo")
	assert_eq(ARTE.preferir("novo.png", "antigo.png", false, tem_tudo), "antigo.png", "desligado")


# --- Ciclo de dia e noite ---

func test_curva_nos_tempos_chave() -> void:
	for i in AMB.CHAVES_CICLO.size():
		assert_eq(CicloDia.cor_na_curva(AMB.CORES_CENARIO, AMB.CHAVES_CICLO[i]), AMB.CORES_CENARIO[i])
	assert_eq(CicloDia.cor_na_curva(AMB.CORES_CENARIO, -1.0), AMB.CORES_CENARIO[0])
	assert_eq(CicloDia.cor_na_curva(AMB.CORES_CENARIO, 2.0), AMB.CORES_CENARIO[AMB.CORES_CENARIO.size() - 1])
	var meio: float = (AMB.CHAVES_CICLO[1] + AMB.CHAVES_CICLO[2]) * 0.5
	var esperado: Color = AMB.CORES_CENARIO[1].lerp(AMB.CORES_CENARIO[2], 0.5)
	assert_true(CicloDia.cor_na_curva(AMB.CORES_CENARIO, meio).is_equal_approx(esperado), "interpola no meio")


func test_comeca_a_tarde_e_anoitece_entre_3_30_e_4_00() -> void:
	var tarde: Color = CicloDia.cor_na_curva(AMB.CORES_CENARIO, 0.0)
	var noite: Color = CicloDia.cor_na_curva(AMB.CORES_CENARIO, 1.0)
	assert_true(tarde.get_luminance() > 0.9, "a tarde é clara")
	assert_true(noite.get_luminance() < 0.6, "a noite é escura")
	assert_true(noite.b > noite.r, "a noite é azulada")
	var minuto := func(seg: float) -> float: return seg / 300.0
	assert_eq(CicloDia.noite(minuto.call(120.0)), 0.0, "2:00 ainda é dia")
	assert_true(CicloDia.noite(minuto.call(210.0)) > 0.0, "3:30 já escurecendo")
	assert_eq(CicloDia.noite(minuto.call(240.0)), 1.0, "4:00 noite completa")


func test_entidades_continuam_visiveis_a_noite() -> void:
	# Limite da escuridão: o jogo é de reconhecer objetos
	for f in [0.0, 0.5, 0.7, 0.9, 1.0]:
		var c: Color = CicloDia.cor_na_curva(AMB.CORES_ENTIDADES, f)
		assert_true(minf(c.r, minf(c.g, c.b)) >= 0.8, "monstrinhos e jogador nunca abaixo de 80%")
		assert_true(c.get_luminance() > CicloDia.cor_na_curva(AMB.CORES_CENARIO, f).get_luminance() - 0.001, "nunca mais escuros que o cenário")


func test_postes_acendem_a_partir_do_limiar_em_sequencia() -> void:
	assert_false(CicloDia.poste_aceso(AMB.LIMIAR_POSTES - 0.01, 0), "antes do limiar, apagado")
	assert_true(CicloDia.poste_aceso(AMB.LIMIAR_POSTES, 0), "no limiar, o 1º acende")
	assert_false(CicloDia.poste_aceso(AMB.LIMIAR_POSTES, 3), "o 4º acende um pouco depois")
	assert_true(CicloDia.poste_aceso(1.0, 7), "no fim, todos acesos")


func test_ciclo_tinge_entidades_e_avisa_o_mapa() -> void:
	var ciclo := CicloDia.new()
	add_child_autofree(ciclo)
	var alvo := Node2D.new()
	alvo.add_to_group(AMB.GRUPO_LUZ_ENTIDADES)
	add_child_autofree(alvo)
	var recebido: Array = []
	var ouvir := func(cen: Color, _lag: Color, n: float, _f: float) -> void: recebido.append([cen, n])
	Eventos.ambiente_mudou.connect(ouvir)
	Eventos.tempo_mudou.emit(285.0, 15.0) # 0,95 da partida
	Eventos.ambiente_mudou.disconnect(ouvir)
	assert_true(alvo.modulate.is_equal_approx(CicloDia.cor_na_curva(AMB.CORES_ENTIDADES, 0.95)))
	assert_eq(recebido.size(), 1)
	assert_eq(recebido[0][1], 1.0, "noite completa")


# --- Vento ---

func test_vento_nao_move_o_pe() -> void:
	for t in [0.0, 0.7, 3.3, 10.0]:
		var k: float = Vento.inclinacao(t, 1.2, 1.0)
		assert_eq(Vento.deslocamento_x(0.0, k), 0.0, "pé parado")
		assert_eq(Vento.deslocamento_x(-10.0, k), 0.0, "abaixo do pé também")
	var k_max: float = AMB.INCLINACAO_VENTO + AMB.GANHO_RAJADA
	assert_true(absf(Vento.deslocamento_x(120.0, k_max)) <= 6.0, "a copa balança poucos pixels")
	assert_true(absf(Vento.deslocamento_x(120.0, Vento.inclinacao(0.5, 0.0, 0.0))) > 0.0, "e balança")


func test_rajada_sobe_e_desce_suave() -> void:
	assert_eq(Vento.envelope_rajada(-1.0), 0.0)
	assert_eq(Vento.envelope_rajada(AMB.RAJADA_DURACAO_SEG + 0.1), 0.0)
	assert_almost_eq(Vento.envelope_rajada(AMB.RAJADA_DURACAO_SEG * 0.5), 1.0, 0.001, "pico no meio")


# --- Ciclistas ---

func test_ciclista_atravessa_e_some_sem_colidir() -> void:
	for dir in [1, -1]:
		var c := Ciclista.new()
		c.configurar(AMB.CICLISTAS[0], dir, AMB.VELOCIDADE_CICLISTA_MAX)
		add_child(c)
		assert_false(ARENA.e_jogavel(c.position), "anda fora da área jogável")
		assert_true(c.position.y > ARENA.ALTURA_JOGAVEL, "na ciclovia, abaixo do calçadão")
		assert_eq(c.find_children("*", "CollisionObject2D", true, false).size(), 0, "sem corpo nem área")
		for grupo in ["residuos", "chefes", "jogador", "alvo_seta", "perigos", ARTE.GRUPO_COLETAVEIS_CHAO]:
			assert_false(c.is_in_group(grupo), "não é alvo nem obstáculo (%s)" % grupo)
		var inicio_x: float = c.position.x
		var passos: int = 0
		while not c.is_queued_for_deletion() and passos < 10000:
			c._process(1.0 / 30.0)
			passos += 1
		assert_true(c.is_queued_for_deletion(), "saiu do mapa e sumiu")
		assert_true(absf(c.position.x - inicio_x) > ARENA.LARGURA, "atravessou o mapa inteiro")
		assert_eq(signf(c.position.x - inicio_x), float(dir), "na direção sorteada")
		await get_tree().process_frame


func test_sistema_cria_ciclistas_variados() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var dirs: Dictionary = {}
	for i in 20:
		var c: Ciclista = Ciclistas.criar(rng)
		dirs[c.direcao] = true
		assert_true(c.velocidade >= AMB.VELOCIDADE_CICLISTA_MIN and c.velocidade <= AMB.VELOCIDADE_CICLISTA_MAX)
		c.free()
	assert_eq(dirs.size(), 2, "vai para os dois lados")
