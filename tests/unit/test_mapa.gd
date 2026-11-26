extends GutTest
## Bueiro, tampinhas, ecopontos e itens (ESCOPO §5 Etapa 2f e 2g).

const CFG_MAPA = preload("res://scripts/config/mapa.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const SCRIPT_PERFIL = preload("res://scripts/autoload/perfil.gd")
const CAMINHO_TESTE := "user://perfil_gut_itens.json"
const CENTRO := Vector2(1200, 900)

var _pedidos_bonus: Array = []


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CAMINHO_TESTE))


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


# --- Bueiro (Etapa 2f) ---

func test_carga_pausa_fora_do_circulo_e_nao_zera() -> void:
	var p: float = Bueiros.avancar_carga(0.0, true, 1.5, 3.0)
	assert_almost_eq(p, 0.5, 0.0001, "1,5 s de 3 s dentro")
	assert_almost_eq(Bueiros.avancar_carga(p, false, 10.0, 3.0), 0.5, 0.0001, "fora: pausa, não zera")
	assert_almost_eq(Bueiros.avancar_carga(p, true, 5.0, 3.0), 1.0, 0.0001, "completa e para no 1")


func _on_bonus(origem: String) -> void:
	_pedidos_bonus.append(origem)


func test_bueiro_completo_pede_carta_bonus() -> void:
	var jogador: Node2D = add_child_autoqfree(Node2D.new())
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var b := Bueiros.new()
	b.jogador = jogador
	b.camada_mapa = camada
	add_child_autoqfree(b)
	b.set_physics_process(false) # o teste avança o tempo na mão
	var bueiro: Bueiro = b.surgir(CENTRO)
	_pedidos_bonus = []
	Eventos.carta_bonus_pedida.connect(_on_bonus)
	jogador.global_position = CENTRO # dentro do círculo
	b.avancar(1.0)
	jogador.global_position = CENTRO + Vector2(CFG_MAPA.RAIO_BUEIRO * 2.0, 0) # saiu
	b.avancar(5.0)
	assert_almost_eq(bueiro.progresso, 1.0 / CFG_MAPA.TEMPO_CARGA_BUEIRO_SEG, 0.001, "fora: a carga pausou")
	assert_eq(_pedidos_bonus.size(), 0)
	jogador.global_position = CENTRO
	for i in 4:
		b.avancar(CFG_MAPA.TEMPO_CARGA_BUEIRO_SEG / 3.0)
	Eventos.carta_bonus_pedida.disconnect(_on_bonus)
	assert_eq(_pedidos_bonus, ["bueiro"], "consertado: 1 rodada de carta bônus")
	assert_true(bueiro.consertado)
	assert_null(b.bueiro_atual, "no máximo 1 ativo: o próximo já pode surgir")
	assert_eq(b.consertados, 1)


func test_ponto_livre_longe_dos_outros() -> void:
	var rng := _rng(5)
	var ocupados: Array = []
	for i in 4:
		var p: Vector2 = PontosMapa.ponto_livre(rng, ocupados, CENTRO, 300.0, 1500.0)
		for o in ocupados:
			assert_true(p.distance_to(o) >= CFG_MAPA.DISTANCIA_MIN_ENTRE_OBJETOS)
		ocupados.append(p)


# --- Tampinhas e ecopontos (Etapa 2g) ---

func test_preco_do_ecoponto_cresce_a_cada_abertura() -> void:
	assert_eq(Ecopontos.preco_ecoponto(0), CFG_MAPA.PRECO_ECOPONTO_INICIAL)
	for n in 5:
		assert_gt(Ecopontos.preco_ecoponto(n + 1), Ecopontos.preco_ecoponto(n))


func test_abrir_ecoponto_paga_e_o_gratis_nao_cobra() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var eco := Ecopontos.new()
	eco.camada_mapa = camada
	add_child_autoqfree(eco)
	eco.set_physics_process(false)
	var e1: Ecoponto = eco.criar_ecoponto(CENTRO, false)
	assert_false(eco.tentar_abrir(e1), "sem tampinhas não abre")
	Eventos.tampinha_coletada.emit(CFG_MAPA.PRECO_ECOPONTO_INICIAL + 2)
	assert_true(eco.tentar_abrir(e1))
	assert_eq(eco.tampinhas, 2, "pagou o preço")
	assert_eq(eco.preco_atual(), Ecopontos.preco_ecoponto(1), "o próximo ficou mais caro")
	var gratis: Ecoponto = eco.criar_ecoponto(CENTRO + Vector2(400, 0), true)
	assert_true(eco.tentar_abrir(gratis), "o do chefe abre de graça")
	assert_eq(eco.tampinhas, 2)
	assert_eq(eco.aberturas, 1, "o grátis não encarece o próximo")


func test_monstrinho_solta_tampinha_com_a_chance_do_config() -> void:
	var rng := _rng(9)
	var n: int = 0
	var total: int = 5000
	for i in total:
		if Coleta.solta_tampinha(rng):
			n += 1
	assert_almost_eq(float(n) / total, CFG_MAPA.CHANCE_TAMPINHA, 0.01)


# --- Itens (Etapa 2g) ---

func test_item_aplicado_e_acumulado() -> void:
	var itens := Itens.new()
	add_child_autoqfree(itens)
	itens.adicionar("chinelo", "comum")
	itens.adicionar("chinelo", "rara")
	assert_eq(int(itens.stacks["chinelo"]["qtd"]), 2, "acumula cópias")
	var bonus: Dictionary = Itens.bonus_dos_itens(itens.stacks)
	assert_almost_eq(float(bonus["velocidade"]), float(CFG_ITENS.ITENS["chinelo"]["bonus"]) * (1.0 + 1.6), 0.0001, "comum + rara")
	var at: Dictionary = Upgrades.calcular_atributos({}, {}, bonus)
	assert_almost_eq(float(at["velocidade"]), 1.0 + float(bonus["velocidade"]), 0.0001, "entra nos atributos")


func test_teto_do_critico() -> void:
	var pilhas := {"oculos_sol": {"qtd": 50, "forca": 125.0}}
	assert_almost_eq(float(Itens.bonus_dos_itens(pilhas)["critico"]), float(CFG_ITENS.TETO["critico"]), 0.0001)


func test_item_bloqueado_nao_e_sorteado() -> void:
	var rng := _rng(2)
	var liberados: Array = CFG_META.ITENS_INICIAIS.duplicate()
	for i in 500:
		assert_true(liberados.has(Itens.sortear_item(liberados, rng)))
	assert_eq(Itens.sortear_item([], rng), "", "nada liberado: nenhum item")


func test_critico_e_bonus_de_dano() -> void:
	var rng := _rng(4)
	assert_eq(int(Coleta.dano_final(2, 1.0, 0.0, rng)["dano"]), 2, "sem bônus: dano igual")
	var g: Dictionary = Coleta.dano_final(3, 1.0, 1.0, rng)
	assert_true(g["critico"])
	assert_eq(int(g["dano"]), 6, "crítico = x2")
	var soma: int = 0
	for i in 4000:
		soma += int(Coleta.dano_final(1, 1.25, 0.0, rng)["dano"])
	assert_almost_eq(soma / 4000.0, 1.25, 0.03, "a parte quebrada vira +1 com essa chance")


func test_desbloqueio_de_item_persiste() -> void:
	var perfil: Node = autofree(SCRIPT_PERFIL.new())
	perfil.usar_caminho(CAMINHO_TESTE)
	perfil.dados = Loja.perfil_vazio()
	for id in CFG_META.ITENS_INICIAIS:
		assert_true(Loja.item_desbloqueado(perfil.dados, id), "itens iniciais já liberados")
	assert_false(Loja.item_desbloqueado(perfil.dados, "apito"))
	assert_false(perfil.desbloquear_item("apito"), "sem moedas")
	perfil.dados["moedas"] = Loja.preco_item("apito")
	assert_true(perfil.desbloquear_item("apito"))
	assert_eq(perfil.moedas(), 0)
	var outro: Node = autofree(SCRIPT_PERFIL.new())
	outro.usar_caminho(CAMINHO_TESTE)
	outro.carregar()
	assert_true(outro.itens_desbloqueados().has("apito"), "salvo no arquivo")
	assert_false(Loja.desbloquear_item(outro.dados, "apito"), "não compra duas vezes")


func test_perfil_antigo_ganha_os_itens_iniciais() -> void:
	var antigo := {"moedas": 10, "loja": {}}
	var p: Dictionary = Loja.normalizar(antigo)
	for id in CFG_META.ITENS_INICIAIS:
		assert_true(p["itens"].has(id))


## Ajuste de 2026-11-25: com poucos ecopontos pagos fechados, um novo surge depois do
## intervalo (as tampinhas sempre têm onde ser gastas).
func test_ecoponto_reaparece_depois_de_abrir() -> void:
	var camada: Node2D = add_child_autoqfree(Node2D.new())
	var eco := Ecopontos.new()
	add_child_autoqfree(eco)
	eco.camada_mapa = camada # depois do _ready: sem os ecopontos iniciais
	eco.set_physics_process(false)
	var abertos: Array = []
	for i in CFG_MAPA.MIN_ECOPONTOS_FECHADOS:
		abertos.append(eco.criar_ecoponto(CENTRO + Vector2(300 * i, 0), false))
	assert_null(eco.repor(CFG_MAPA.INTERVALO_NOVO_ECOPONTO_SEG * 2.0), "com ecopontos suficientes, nada surge")
	Eventos.tampinha_coletada.emit(CFG_MAPA.PRECO_ECOPONTO_INICIAL)
	assert_true(eco.tentar_abrir(abertos[0]))
	assert_null(eco.repor(CFG_MAPA.INTERVALO_NOVO_ECOPONTO_SEG * 0.5), "ainda no intervalo")
	var novo: Ecoponto = eco.repor(CFG_MAPA.INTERVALO_NOVO_ECOPONTO_SEG * 0.6)
	assert_not_null(novo, "surgiu um ecoponto novo")
	assert_eq(eco.pagos_fechados(), CFG_MAPA.MIN_ECOPONTOS_FECHADOS)
	assert_true(Config.ARENA.e_jogavel(novo.position, CFG_MAPA.MARGEM_OBJETOS), "em área válida")
