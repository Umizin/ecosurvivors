extends GutTest
## Meta-progressão (ESCOPO §5 Etapa 1.5): álbum, moedas, loja e o arquivo do perfil.
## Usa um arquivo PRÓPRIO do teste: nunca toca no user://perfil.json do jogador.

const CFG = preload("res://scripts/config/meta.gd")
const SCRIPT_PERFIL = preload("res://scripts/autoload/perfil.gd")
const CAMINHO_TESTE := "user://perfil_gut_save_load.json"


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CAMINHO_TESTE))


func test_figurinha_so_na_primeira_vez() -> void:
	var p: Dictionary = Loja.perfil_vazio()
	assert_true(Album.desbloquear(p, "garrafa_pet"), "1ª vez: figurinha nova")
	assert_false(Album.desbloquear(p, "garrafa_pet"), "2ª vez: já tinha")
	assert_eq(p["figurinhas"].size(), 1)


func test_so_acerto_na_triagem_da_figurinha() -> void:
	assert_false(Album.conta_para_figurinha({"id": "pet", "acerto": false}), "erro na triagem")
	assert_false(Album.conta_para_figurinha({"id": "pet"}), "sem registro de acerto (ex.: só destruiu no combate)")
	assert_true(Album.conta_para_figurinha({"id": "pet", "acerto": true}))


func test_figurinha_nova_avisa_uma_vez_por_perfil() -> void:
	var perfil: Node = autofree(SCRIPT_PERFIL.new())
	perfil.usar_caminho(CAMINHO_TESTE)
	perfil.dados = Loja.perfil_vazio()
	var avisos: Array = []
	var ao_avisar := func(d: Dictionary) -> void: avisos.append(d["id"])
	Eventos.figurinha_desbloqueada.connect(ao_avisar)
	perfil.registrar_acerto_item({"id": "lata", "acerto": true, "item": {"id": "lata", "nome": "Lata"}})
	perfil.registrar_acerto_item({"id": "lata", "acerto": true, "item": {"id": "lata", "nome": "Lata"}})
	Eventos.figurinha_desbloqueada.disconnect(ao_avisar)
	assert_eq(avisos, ["lata"])


func test_formula_de_moedas() -> void:
	var r := {"acertos": 57, "tempo_seg": 185.7, "triagens_perfeitas": 2, "dourados_acertados": 1, "vitoria": false}
	@warning_ignore("integer_division")
	var esperado: int = 57 / CFG.ACERTOS_POR_MOEDA + 185 / CFG.SEGUNDOS_POR_MOEDA 		+ 2 * CFG.MOEDAS_POR_TRIAGEM_PERFEITA + 1 * CFG.MOEDAS_POR_DOURADO
	assert_eq(Moedas.calcular(r), esperado)
	r["vitoria"] = true
	assert_eq(Moedas.calcular(r), esperado + CFG.BONUS_VITORIA)
	assert_eq(Moedas.calcular({}), 0, "partida vazia não dá moeda")


func test_erros_do_perfil_sobem_no_erro_e_descem_no_acerto() -> void:
	var erros := {}
	SCRIPT_PERFIL.atualizar_erros(erros, "copo_isopor", false)
	SCRIPT_PERFIL.atualizar_erros(erros, "copo_isopor", false)
	assert_eq(int(erros["copo_isopor"]), 2)
	SCRIPT_PERFIL.atualizar_erros(erros, "copo_isopor", true)
	assert_eq(int(erros["copo_isopor"]), 1, "acerto desconta: o item volta ao peso normal aos poucos")
	SCRIPT_PERFIL.atualizar_erros(erros, "copo_isopor", true)
	assert_false(erros.has("copo_isopor"))
	assert_true(Loja.perfil_vazio().has("erros_itens"), "perfil novo já tem o campo")


func test_compra_desconta_saldo_e_respeita_nivel_maximo() -> void:
	var p: Dictionary = Loja.perfil_vazio()
	assert_false(Loja.comprar_melhoria(p, "velocidade"), "sem saldo")
	assert_eq(Loja.motivo_bloqueio(p, "velocidade"), "saldo")
	p["moedas"] = 100000
	var gasto: int = 0
	for nv in Loja.nivel_max("velocidade"):
		gasto += Loja.preco("velocidade", nv)
		assert_true(Loja.comprar_melhoria(p, "velocidade"))
	assert_eq(int(p["moedas"]), 100000 - gasto)
	assert_eq(Loja.nivel(p, "velocidade"), Loja.nivel_max("velocidade"))
	assert_false(Loja.comprar_melhoria(p, "velocidade"), "nível máximo")
	assert_eq(Loja.motivo_bloqueio(p, "velocidade"), "maximo")
	assert_gt(Loja.preco("velocidade", 1), Loja.preco("velocidade", 0), "preço cresce")


func test_efeitos_da_loja_sao_pequenos() -> void:
	for id in ["velocidade", "ima", "xp", "poluicao"]:
		assert_true(float(CFG.LOJA[id]["bonus_por_nivel"]) <= 0.05, "%s: no máximo 5%% por nível" % id)
		assert_true(int(CFG.LOJA[id]["nivel_max"]) <= 5)
	var vazio: Dictionary = Loja.bonus_partida(Loja.perfil_vazio())
	assert_eq(vazio["velocidade"], 0.0, "perfil zerado = jogo base")
	assert_eq(vazio["rerolls"], 0)


func test_personagem_comprar_e_escolher() -> void:
	var p: Dictionary = Loja.perfil_vazio()
	assert_false(Loja.escolher_personagem(p, "catadora"), "não tem ainda")
	p["moedas"] = int(CFG.PERSONAGENS["catadora"]["preco"])
	assert_true(Loja.comprar_personagem(p, "catadora"))
	assert_eq(int(p["moedas"]), 0)
	assert_false(Loja.comprar_personagem(p, "catadora"), "não compra duas vezes")
	assert_true(Loja.escolher_personagem(p, "catadora"))
	assert_almost_eq(float(Loja.bonus_partida(p)["ima"]), float(CFG.PERSONAGENS["catadora"]["bonus"]["ima"]), 0.0001)


func test_salvar_e_carregar_perfil() -> void:
	var perfil: Node = autofree(SCRIPT_PERFIL.new())
	perfil.usar_caminho(CAMINHO_TESTE)
	perfil.dados = Loja.perfil_vazio()
	perfil.dados["moedas"] = 321
	perfil.dados["loja"]["xp"] = 2
	Album.desbloquear(perfil.dados, "jornal")
	assert_true(perfil.salvar())
	var outro: Node = autofree(SCRIPT_PERFIL.new())
	outro.usar_caminho(CAMINHO_TESTE)
	outro.carregar()
	assert_eq(outro.moedas(), 321)
	assert_eq(Loja.nivel(outro.dados, "xp"), 2)
	assert_true(Album.tem(outro.dados, "jornal"))


func test_perfil_quebrado_vira_perfil_vazio() -> void:
	var normal: Dictionary = Loja.normalizar("lixo")
	assert_eq(int(normal["moedas"]), 0)
	assert_eq(normal["personagem"], CFG.PERSONAGEM_INICIAL)
	var parcial: Dictionary = Loja.normalizar({"moedas": 50, "personagem": "inexistente"})
	assert_eq(int(parcial["moedas"]), 50)
	assert_eq(parcial["personagem"], CFG.PERSONAGEM_INICIAL, "personagem que não tem volta ao inicial")


func test_testes_nunca_usam_o_perfil_real() -> void:
	assert_true(Perfil.modo_teste)
	assert_eq(Perfil.caminho, CFG.ARQUIVO_PERFIL_TESTE)
	assert_true(SCRIPT_PERFIL.e_execucao_de_teste(PackedStringArray(["-s", "res://addons/gut/gut_cmdln.gd"])))
	assert_false(SCRIPT_PERFIL.e_execucao_de_teste(PackedStringArray(["--path", "."])))


func test_curiosidades_carregam_e_tem_fonte() -> void:
	var cur: Dictionary = Album.carregar_curiosidades(CFG.ARQUIVO_CURIOSIDADES)
	if cur.is_empty():
		pending("dados/curiosidades.json ainda não existe")
		return
	for id in cur:
		assert_true(str(cur[id].get("curiosidade", "")).length() <= CFG.MAX_CHARS_CURIOSIDADE, id)
		assert_true(str(cur[id].get("dica", "")).length() <= CFG.MAX_CHARS_DICA, id)
		assert_ne(str(cur[id].get("fonte", "")), "", "%s precisa de fonte" % id)


func test_pitch_do_acerto_sobe_com_o_combo_e_tem_teto() -> void:
	var cfg = preload("res://scripts/config/audio.gd")
	var a: Script = preload("res://scripts/autoload/audio.gd")
	assert_almost_eq(a.pitch_do_combo(1), cfg.PITCH_BASE_ACERTO, 0.0001)
	assert_gt(a.pitch_do_combo(5), a.pitch_do_combo(4))
	assert_almost_eq(a.pitch_do_combo(9999), cfg.PITCH_MAX_ACERTO, 0.0001)
	assert_false(a.pode_repetir("gema", 10, 1000, 10, 0), "mesmo quadro: não repete")
	assert_false(a.pode_repetir("gema", 11, 1010, 10, 1000), "antes do intervalo mínimo")
	assert_true(a.pode_repetir("gema", 11, 2000, 10, 1000))
