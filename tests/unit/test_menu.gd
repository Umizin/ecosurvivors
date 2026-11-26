extends GutTest
## Tela principal remodelada (2026-11-25): fundo em escala inteira, fallback sem PNG,
## botões levando às cenas certas e o seletor antigo de personagem removido.

const CENA_MENU := "res://cenas/menu.tscn"
const CFG = preload("res://scripts/config/menu.gd")
const MENU = preload("res://scripts/ui/menu.gd")


func _menu(sem_arte: bool = false) -> Control:
	var menu: Control = load(CENA_MENU).instantiate()
	menu.troca_de_cena_ativa = false
	if sem_arte:
		var cenario: CenarioMenu = menu.get_node("Cenario")
		cenario.caminho_fundo = "res://nao_existe/fundo.png"
		cenario.caminho_logo = "res://nao_existe/logo.png"
		cenario.caminhos_nuvens = ["res://nao_existe/nuvem.png"]
		var desfile: DesfileMenu = menu.get_node("Cenario/Palco/Desfile")
		# Lista com um id sem arquivo: o desfile tenta criar e não cria nada
		desfile.ids_monstros = ["nao_existe"]
		desfile.ids_personagens = ["nao_existe"]
		desfile.ids_pets = ["nao_existe"]
	add_child_autofree(menu)
	return menu


func test_escala_inteira_do_fundo() -> void:
	assert_eq(CenarioMenu.escala_inteira(Vector2(1280, 720), CFG.TAMANHO_FUNDO), 2, "x2 em 1280x720")
	assert_eq(CenarioMenu.escala_inteira(Vector2(1920, 1080), CFG.TAMANHO_FUNDO), 3, "x3 em 1920x1080")
	assert_eq(CenarioMenu.escala_inteira(Vector2(1366, 768), CFG.TAMANHO_FUNDO), 2, "nunca escala quebrada")
	assert_eq(CenarioMenu.escala_inteira(Vector2(300, 200), CFG.TAMANHO_FUNDO), 1, "mínimo x1")


func test_menu_carrega_com_a_arte() -> void:
	var menu := _menu()
	await wait_frames(2)
	var cenario: CenarioMenu = menu.get_node("Cenario")
	assert_not_null(cenario.fundo.texture, "fundo_menu.png carregado")
	assert_not_null(cenario.logo.texture, "logo.png carregado")
	assert_false(cenario.titulo_reserva.visible, "com logo, sem título em texto")
	assert_gte(cenario.escala, 1)
	var s: float = cenario.palco.scale.x
	assert_almost_eq(cenario.palco.scale.y, s, 0.0001, "mesma escala nos dois eixos")
	var desfile: DesfileMenu = menu.get_node("Cenario/Palco/Desfile")
	assert_gt(desfile.andantes.size(), 0, "a areia já começa com monstrinhos andando")


func test_menu_carrega_sem_os_pngs() -> void:
	var menu := _menu(true)
	await wait_frames(2)
	var cenario: CenarioMenu = menu.get_node("Cenario")
	assert_null(cenario.fundo.texture)
	assert_null(cenario.logo.texture)
	assert_true(cenario.titulo_reserva.visible, "sem logo.png, o título aparece em texto")
	assert_eq(cenario.nuvens.get_child_count(), 0, "sem nuvem")
	var desfile: DesfileMenu = menu.get_node("Cenario/Palco/Desfile")
	assert_eq(desfile.andantes.size(), 0, "sem PNG de monstrinho, ninguém anda")


func test_botoes_levam_as_cenas_certas() -> void:
	var esperado := {
		"Jogar": Config.CENAS.SELECAO,
		"Loja": Config.CENAS.LOJA,
		"Album": Config.CENAS.ALBUM,
		"Instrucoes": Config.CENAS.INSTRUCOES,
		"Sair": MENU.DESTINO_SAIR,
	}
	for nome in esperado:
		var menu := _menu()
		await wait_frames(1)
		(menu.get_node("Botoes/" + nome) as Button).pressed.emit()
		assert_eq(menu.destino, esperado[nome], "botão %s" % nome)
		# A cortina escurece antes de trocar (fade de saída)
		assert_eq(menu.cortina.mouse_filter, Control.MOUSE_FILTER_STOP)


func test_clique_duplo_nao_troca_o_destino() -> void:
	var menu := _menu()
	await wait_frames(1)
	menu.botao_loja.pressed.emit()
	menu.botao_album.pressed.emit()
	assert_eq(menu.destino, Config.CENAS.LOJA)


func test_opcoes_mostra_o_volume() -> void:
	var menu := _menu()
	await wait_frames(1)
	assert_false(menu.painel_opcoes.visible)
	menu.botao_opcoes.pressed.emit()
	assert_true(menu.painel_opcoes.visible)
	assert_gt(menu.controle_volume.get_child_count(), 0, "controle de volume mantido")
	assert_eq(menu.destino, "", "Opções não sai do menu")
	menu.botao_fechar_opcoes.pressed.emit()
	assert_false(menu.painel_opcoes.visible)


func test_seletor_antigo_de_personagem_removido() -> void:
	var menu := _menu()
	await wait_frames(1)
	assert_null(menu.find_child("Personagem", true, false), "sem a linha < retrato >")
	assert_null(menu.find_child("Anterior", true, false))
	assert_null(menu.find_child("Proximo", true, false))


func test_jogar_tem_foco_para_teclado() -> void:
	var menu := _menu()
	await wait_frames(1)
	assert_true(menu.botao_jogar.has_focus(), "Enter/A já joga")


func test_texto_album() -> void:
	assert_eq(MENU.texto_album(17, 26), "Álbum 17/26")


func test_desfile_so_sorteia_quem_tem_arquivo() -> void:
	var ids: Array[String] = DesfileMenu.ids_com_arquivo(["garrafa_pet", "nao_existe"], Config.ARTE.PASTA_MONSTROS_PIXELLAB, CFG.SUFIXO_ANDAR_LESTE)
	assert_eq(ids, ["garrafa_pet"] as Array[String])
