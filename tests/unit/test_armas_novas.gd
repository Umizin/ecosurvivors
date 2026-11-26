extends GutTest
## Armas dos personagens novos (ESCOPO §5 Etapa 2d): boia volta, bola quica, sino pulsa,
## onda varre.

const CFG_ARMAS = preload("res://scripts/config/armas.gd")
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


func _item(pos: Vector2, resistencia: int = 99) -> Residuo:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "x", "cor": "azul"}, 0.0, null, resistencia)
	r.position = pos
	add_child_autoqfree(r)
	return r


func test_boia_vai_e_volta_acertando_duas_vezes() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var no_caminho := _item(Vector2(120, 0))
	var b := Boia.new()
	b.configurar(Vector2.ZERO, Vector2.RIGHT, 260.0, CFG_ARMAS.BOIA_RAIO, 1, dono, "boia", Color.WHITE)
	add_child_autoqfree(b)
	var voltou: Array = [false]
	b.voltou.connect(func() -> void: voltou[0] = true)
	var foi_longe: float = 0.0
	for i in 300:
		if not b.avancar(DT, [no_caminho]):
			break
		foi_longe = maxf(foi_longe, b.global_position.x)
	assert_true(voltou[0], "a boia voltou ao dono")
	assert_almost_eq(foi_longe, 260.0, 10.0, "foi até a distância")
	assert_eq(b.golpes_dados, 2, "acertou na ida e na volta")


func test_bola_quica_n_vezes() -> void:
	var alvos: Array = []
	for i in 6:
		alvos.append(_item(Vector2(100 + i * 80, 0)))
	var bola := BolaVolei.new()
	bola.configurar(Vector2.ZERO, alvos[0], 3, 1, "bola_volei", Color.WHITE)
	add_child_autoqfree(bola)
	for i in 600:
		if not bola.avancar(DT, alvos):
			break
	assert_eq(bola.acertos, 4, "1 acerto + 3 quiques")
	var atingidos: Array = _golpes.map(func(g: Array) -> Node2D: return g[0])
	assert_eq(atingidos, alvos.slice(0, 4), "quica sempre no mais próximo ainda não atingido")


func test_bola_para_sem_ninguem_perto() -> void:
	var a := _item(Vector2(50, 0))
	var _longe := _item(Vector2(50 + CFG_ARMAS.BOLA_ALCANCE_QUIQUE + 100, 0))
	var bola := BolaVolei.new()
	bola.configurar(Vector2.ZERO, a, 5, 1, "bola_volei", Color.WHITE)
	add_child_autoqfree(bola)
	for i in 300:
		if not bola.avancar(DT, [a, _longe]):
			break
	assert_eq(bola.acertos, 1)


func test_sino_pulsa_no_intervalo_e_acerta_so_no_raio() -> void:
	var arma := ArmaSino.new()
	arma.id = "sino"
	add_child_autoqfree(arma)
	var raio: float = CFG_ARMAS.SINO_RAIO[0]
	var dentro := _item(Vector2(raio * 0.5, 0))
	var fora := _item(Vector2(raio * 2.0, 0))
	var intervalo: float = CFG_ARMAS.SINO_INTERVALO_SEG[0]
	assert_eq(arma.avancar(intervalo * 0.5, [dentro, fora]).size(), 0, "antes do intervalo não pulsa")
	var atingidos: Array = arma.avancar(intervalo * 0.6, [dentro, fora])
	assert_eq(atingidos, [dentro])
	assert_eq(arma.avancar(DT, [dentro, fora]).size(), 0, "o tempo zera depois do pulso")


func test_onda_varre_e_acerta_cada_um_uma_vez() -> void:
	var na_frente := _item(Vector2(200, 10))
	var de_lado := _item(Vector2(200, 300))
	var atras := _item(Vector2(-100, 0))
	var o := Onda.new()
	o.configurar(Vector2.ZERO, Vector2.RIGHT, {"meia_largura": 56.0, "meia_profundidade": 26.0,
		"velocidade": 360.0, "distancia": 560.0, "dano": 1, "id": "onda"})
	add_child_autoqfree(o)
	for i in 200:
		if not o.avancar(DT, [na_frente, de_lado, atras]):
			break
	assert_eq(o.golpes_dados, 1)
	assert_eq(_golpes.map(func(g: Array) -> Node2D: return g[0]), [na_frente])


func test_area_da_onda_e_virada_para_a_direcao() -> void:
	assert_true(Onda.atinge(Vector2.ZERO, Vector2.UP, 50.0, 10.0, Vector2(40, 0)), "de lado, dentro da largura")
	assert_false(Onda.atinge(Vector2.ZERO, Vector2.UP, 50.0, 10.0, Vector2(0, -40)), "à frente, fora da profundidade")


func test_cortada_escolhe_os_grupos_sem_repetir() -> void:
	var grupo_a: Array = [_item(Vector2(0, 0)), _item(Vector2(20, 0)), _item(Vector2(10, 15))]
	var grupo_b: Array = [_item(Vector2(500, 0)), _item(Vector2(520, 0))]
	var pontos: Array[Vector2] = ArmaCortada.pontos_de_queda(grupo_a + grupo_b, 60.0, 3)
	assert_eq(pontos.size(), 2, "só dois grupos")
	assert_true(pontos[0].x < 100.0, "o grupo maior primeiro")
	assert_true(pontos[1].x > 400.0)
