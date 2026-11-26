extends GutTest
## Bug "na loja não consigo dar scroll" (2026-11-25): cada lista longa fica num
## ScrollContainer que rola até o último item.

const TEMA = preload("res://scripts/autoload/tema.gd")


func test_lista_maior_que_a_altura_rola_ate_o_ultimo() -> void:
	var rolagem: ScrollContainer = TEMA.rolagem_vertical()
	rolagem.size = Vector2(300, 200)
	add_child_autofree(rolagem)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(lista)
	var ultimo: Button = null
	for i in 20:
		ultimo = Button.new()
		ultimo.custom_minimum_size = Vector2(100, 40)
		lista.add_child(ultimo)
	await wait_frames(3)
	assert_gt(lista.size.y, rolagem.size.y, "o conteúdo passa da altura visível")
	rolagem.ensure_control_visible(ultimo)
	await wait_frames(2)
	var barra: VScrollBar = rolagem.get_v_scroll_bar()
	assert_gt(rolagem.scroll_vertical, 0)
	assert_almost_eq(float(rolagem.scroll_vertical), barra.max_value - barra.page, 1.0, "chegou ao fim")


func test_loja_tem_uma_rolagem_por_lista() -> void:
	var loja = load("res://cenas/loja.tscn").instantiate()
	add_child_autofree(loja)
	await wait_frames(2)
	assert_eq(loja.rolagens.size(), 4, "melhorias, personagens, itens e pets")
	for r in loja.rolagens:
		assert_true(r.follow_focus, "teclado/controle rola junto com o foco")
		assert_eq(r.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED)
