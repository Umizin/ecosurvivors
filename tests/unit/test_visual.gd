extends GutTest
## A troca de arte não pode quebrar o jogo: sem PNG usa o provisório; com spritesheet
## de 2 quadros monta a animação. (Textura criada em memória: o teste não depende de assets/.)


func _textura(largura: int, altura: int) -> ImageTexture:
	var img := Image.create(largura, altura, false, Image.FORMAT_RGBA8)
	return ImageTexture.create_from_image(img)


func test_sem_png_usa_desenho_provisorio() -> void:
	var visual: VisualResiduo = autofree(VisualResiduo.new())
	add_child(visual)
	visual.montar("item_que_nao_tem_sprite_xyz")
	assert_true(visual._usa_provisorio)
	assert_eq(visual.get_child_count(), 0)


func test_spritesheet_de_2_quadros_vira_animacao() -> void:
	var visual: VisualResiduo = autofree(VisualResiduo.new())
	add_child(visual)
	visual._criar_animado(_textura(32, 16))
	assert_false(visual._usa_provisorio)
	var anim := visual.get_child(0) as AnimatedSprite2D
	assert_not_null(anim)
	assert_eq(anim.sprite_frames.get_frame_count("default"), 2)
	assert_eq(anim.sprite_frames.get_frame_texture("default", 1).get_width(), 16, "cada quadro tem metade da largura")


func test_escala_e_sempre_inteira() -> void:
	var visual: VisualResiduo = autofree(VisualResiduo.new())
	var escala: float = visual._escala_inteira(17)
	assert_eq(escala, roundf(escala))
	assert_true(escala >= 1.0)


## ESCOPO §5 Etapa 2j: respiração parado encolhe 1 px de arte na 2ª metade do ciclo.
func test_respiracao_parado() -> void:
	var j = preload("res://scripts/config/juice.gd")
	assert_eq(VisualJogador.escala_respiracao(0.0, 48.0), 1.0)
	assert_almost_eq(VisualJogador.escala_respiracao(j.RESPIRACAO_PERIODO_SEG * 0.75, 48.0), 1.0 - j.RESPIRACAO_PX / 48.0, 0.0001)
	assert_eq(VisualJogador.escala_respiracao(j.RESPIRACAO_PERIODO_SEG * 1.1, 48.0), 1.0, "volta no ciclo seguinte")
