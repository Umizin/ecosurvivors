extends GutTest
## Sprites PixelLab (2026-11-24): escolha da arte (pixellab > monstro antigo > objeto),
## direção pela velocidade, fallback quando falta arquivo, triagem com o OBJETO real e a
## conta da pixel art nítida (escala inteira + fração da câmera).

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")


## "existe" falso: só os caminhos da lista existem (o teste não depende do que está em assets/)
func _existe(lista: Array) -> Callable:
	return func(c: String) -> bool: return lista.has(c)


func _pixellab(id: String, dir: String) -> String:
	return ARTE.PASTA_MONSTROS_PIXELLAB + id + "_" + dir + ".png"


func test_pixellab_tem_prioridade_sobre_antigo_e_objeto() -> void:
	var todos: Array = [_pixellab("x", "south"), _pixellab("x", "east"), _pixellab("x", "north"), _pixellab("x", "west"),
		ARTE.PASTA_MONSTROS_ANTIGOS + "x_monstro_anim.png", ARTE.PASTA_RESIDUOS + "x_anim.png", ARTE.PASTA_RESIDUOS + "x.png"]
	var arte: Dictionary = VisualResiduo.escolher_arte("x", _existe(todos))
	assert_eq(arte["tipo"], "pixellab")
	assert_eq(arte["caminhos"][ARTE.Direcao.LESTE], _pixellab("x", "east"))


func test_sem_pixellab_usa_monstro_antigo_depois_objeto() -> void:
	var antigo: String = ARTE.PASTA_MONSTROS_ANTIGOS + "x_monstro_anim.png"
	var anim: String = ARTE.PASTA_RESIDUOS + "x_anim.png"
	var parado: String = ARTE.PASTA_RESIDUOS + "x.png"
	assert_eq(VisualResiduo.escolher_arte("x", _existe([antigo, anim, parado]))["tipo"], "monstro_antigo")
	assert_eq(VisualResiduo.escolher_arte("x", _existe([anim, parado]))["tipo"], "objeto_anim")
	assert_eq(VisualResiduo.escolher_arte("x", _existe([parado]))["tipo"], "objeto")
	assert_eq(VisualResiduo.escolher_arte("x", _existe([]))["tipo"], "provisorio")


func test_direcao_que_falta_usa_a_de_frente() -> void:
	var arte: Dictionary = VisualResiduo.escolher_arte("x", _existe([_pixellab("x", "south"), _pixellab("x", "west")]))
	assert_eq(arte["caminhos"][ARTE.Direcao.OESTE], _pixellab("x", "west"))
	assert_eq(arte["caminhos"][ARTE.Direcao.LESTE], _pixellab("x", "south"), "sem _east: usa o _south")
	assert_eq(arte["caminhos"][ARTE.Direcao.NORTE], _pixellab("x", "south"))


func test_garrafa_pet_real_vira_monstrinho_pixellab() -> void:
	var visual: VisualResiduo = autofree(VisualResiduo.new())
	add_child(visual)
	visual.montar("garrafa_pet")
	assert_eq(visual.tipo_arte, "pixellab")
	visual.olhar_para(Vector2.RIGHT)
	assert_eq(visual.direcao, ARTE.Direcao.LESTE)
	# 2026-11-25: com os quadros reais de andar na pasta, o leste toca o andar desenhado
	if visual.tem_andar_real:
		assert_eq((visual._sprite as AnimatedSprite2D).animation, &"andar_leste")
	else:
		assert_eq((visual._sprite as Sprite2D).texture.resource_path, _pixellab("garrafa_pet", "east"))


func test_direcao_pela_velocidade() -> void:
	assert_eq(ARTE.direcao_por_velocidade(Vector2(5, 1)), ARTE.Direcao.LESTE)
	assert_eq(ARTE.direcao_por_velocidade(Vector2(-5, 1)), ARTE.Direcao.OESTE)
	assert_eq(ARTE.direcao_por_velocidade(Vector2(1, -5)), ARTE.Direcao.NORTE)
	assert_eq(ARTE.direcao_por_velocidade(Vector2(1, 5)), ARTE.Direcao.SUL)
	assert_eq(ARTE.direcao_por_velocidade(Vector2.ZERO), ARTE.Direcao.SUL, "parado: de frente")


func test_histerese_perto_da_diagonal_nao_troca_de_eixo() -> void:
	var quase_diagonal := Vector2(1.0, 1.1) # vertical por pouco
	assert_eq(VisualResiduo.direcao_com_histerese(quase_diagonal, ARTE.Direcao.LESTE), ARTE.Direcao.LESTE)
	assert_eq(VisualResiduo.direcao_com_histerese(Vector2(-1.0, 1.1), ARTE.Direcao.LESTE), ARTE.Direcao.OESTE, "o lado vira na hora")
	assert_eq(VisualResiduo.direcao_com_histerese(Vector2(1.0, 3.0), ARTE.Direcao.LESTE), ARTE.Direcao.SUL)


func test_triagem_mostra_o_objeto_e_nao_o_monstro() -> void:
	var tex: Texture2D = TelaTriagem.textura_item("garrafa_pet")
	assert_not_null(tex)
	assert_eq(tex.resource_path, ARTE.PASTA_RESIDUOS + "garrafa_pet.png")


func test_pose_do_passo_fica_nos_limites() -> void:
	for i in 40:
		var pose: Dictionary = VisualResiduo.pose_do_passo(i * 0.037, 0.5)
		assert_between(float(pose["altura"]), 0.0, JUICE.QUIQUE_MONSTRO_PX)
		var escala: Vector2 = pose["escala"]
		assert_almost_eq(escala.x + escala.y, 2.0, 0.0001, "achata de um lado o que estica do outro")
		assert_true(absf(pose["rotacao"]) <= deg_to_rad(JUICE.BALANCO_MONSTRO_GRAUS) + 0.0001)


func test_escala_da_tela_sempre_inteira() -> void:
	assert_eq(MundoPixel.escala_inteira_tela(1.0), 2, "1280x720: 1 pixel de arte = 2 de tela")
	assert_eq(MundoPixel.escala_inteira_tela(1.5), 3, "1920x1080: 3")
	assert_eq(MundoPixel.escala_inteira_tela(0.3), 1, "nunca menos que 1")
	assert_almost_eq(MundoPixel.zoom_camera(3, 1.4) * ARTE.ESCALA_ARTE_MUNDO * 1.4, 3.0, 0.0001)


func test_composicao_separa_inteiro_e_fracao() -> void:
	for origem in [Vector2(-640.0, -540.0), Vector2(-641.3, 17.8), Vector2(0.4, -0.4)]:
		var conta: Dictionary = MundoPixel.composicao(origem, 2)
		var k: Vector2 = conta["origem_buffer"]
		var canto: Vector2 = conta["canto_tela"]
		assert_eq(k, k.floor(), "parte inteira vai para o buffer")
		assert_true(canto.x >= -2.0 and canto.x < 0.0 and canto.y >= -2.0 and canto.y < 0.0, "fração entre -N e 0")
		assert_almost_eq((canto + k * 2.0).distance_to(origem), 0.0, 0.0001, "nada se perde na conta")


func test_andar_do_gari_em_grade_2x2() -> void:
	var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	var quadros: Array = VisualJogador.recortar_grade(ImageTexture.create_from_image(img), 48)
	assert_eq(quadros.size(), 4)
	assert_eq((quadros[1] as AtlasTexture).region, Rect2(48, 0, 48, 48), "lido linha a linha")


## 2026-11-25: andar desenhado em cada direção que tiver o arquivo de quadros.
func test_andar_usa_quadros_da_propria_direcao() -> void:
	var a = preload("res://scripts/config/arte.gd")
	var existe: Array = [true, true, true, true]
	for d in [a.Direcao.SUL, a.Direcao.LESTE, a.Direcao.NORTE, a.Direcao.OESTE]:
		assert_eq(VisualJogador.origem_andar(d, existe), {"dir": d, "espelhar": false})


func test_oeste_sem_arquivo_usa_leste_espelhado_e_vice_versa() -> void:
	var a = preload("res://scripts/config/arte.gd")
	assert_eq(VisualJogador.origem_andar(a.Direcao.OESTE, [true, true, false, false]),
		{"dir": a.Direcao.LESTE, "espelhar": true})
	assert_eq(VisualJogador.origem_andar(a.Direcao.LESTE, [true, false, false, true]),
		{"dir": a.Direcao.OESTE, "espelhar": true})


func test_sem_arquivo_cai_no_andar_por_codigo() -> void:
	var a = preload("res://scripts/config/arte.gd")
	var so_sul: Array = [true, false, false, false]
	assert_eq(VisualJogador.origem_andar(a.Direcao.NORTE, so_sul), {}, "norte não espelha o sul")
	assert_eq(VisualJogador.origem_andar(a.Direcao.LESTE, so_sul), {})
	assert_eq(VisualJogador.origem_andar(a.Direcao.OESTE, so_sul), {})
