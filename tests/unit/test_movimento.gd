extends GutTest
## Fluidez do movimento (ESCOPO §5 Etapa 2a, 2026-11-24): aceleração e freada curtas,
## diagonal sem bônus de velocidade, câmera fora da hierarquia (interpolada) e resíduo
## sem o Label do nome no combate.

const CFG = preload("res://scripts/config/jogador.gd")
const CENA_JOGADOR = preload("res://cenas/jogador.tscn")
const CENA_RESIDUO = preload("res://cenas/residuo.tscn")
const PASSO: float = 1.0 / 60.0


func _passos_ate(desejada: Vector2, inicial: Vector2, maxima: float, limite: int) -> int:
	var v: Vector2 = inicial
	for i in limite:
		if v.is_equal_approx(desejada):
			return i
		v = Jogador.velocidade_suavizada(v, desejada, maxima, PASSO)
	return limite


func test_acelera_em_poucos_quadros_sem_tranco() -> void:
	var maxima: float = CFG.VELOCIDADE
	var v1: Vector2 = Jogador.velocidade_suavizada(Vector2.ZERO, Vector2.RIGHT * maxima, maxima, PASSO)
	assert_gt(v1.x, 0.0, "já se mexe no 1º quadro (responsivo)")
	assert_lt(v1.x, maxima, "mas não salta direto para a velocidade máxima")
	var quadros: int = _passos_ate(Vector2.RIGHT * maxima, Vector2.ZERO, maxima, 60)
	assert_almost_eq(quadros * PASSO, CFG.TEMPO_ACELERAR_SEG, PASSO + 0.001, "chega ao máximo em TEMPO_ACELERAR_SEG")


func test_freia_em_poucos_quadros() -> void:
	var maxima: float = CFG.VELOCIDADE
	var quadros: int = _passos_ate(Vector2.ZERO, Vector2.RIGHT * maxima, maxima, 60)
	assert_almost_eq(quadros * PASSO, CFG.TEMPO_FREAR_SEG, PASSO + 0.001, "para em TEMPO_FREAR_SEG (não patina)")


func test_diagonal_nao_e_mais_rapida() -> void:
	var maxima: float = CFG.VELOCIDADE
	var desejada: Vector2 = Vector2(1, 1).normalized() * maxima
	var v: Vector2 = Vector2.ZERO
	for i in 60:
		v = Jogador.velocidade_suavizada(v, desejada, maxima, PASSO)
	assert_almost_eq(v.length(), maxima, 0.01)


func test_camera_segue_solta_e_sem_suavizacao_do_godot() -> void:
	var j: Jogador = CENA_JOGADOR.instantiate()
	j.position = Vector2(500, 600)
	add_child_autoqfree(j)
	assert_true(j.camera.top_level, "câmera não herda os saltos de 60 Hz do corpo")
	assert_false(j.camera.position_smoothing_enabled, "a suavização é a do jogador.gd")
	assert_eq(j.camera.physics_interpolation_mode, Node.PHYSICS_INTERPOLATION_MODE_OFF)
	assert_eq(j.camera.process_callback, Camera2D.CAMERA2D_PROCESS_IDLE, "a câmera anda a cada quadro desenhado")
	assert_eq(j.camera.global_position, j.global_position, "começa centrada no jogador")


func test_residuo_sem_nome_escrito_no_combate() -> void:
	var r: Residuo = CENA_RESIDUO.instantiate()
	r.configurar({"id": "x", "nome": "Garrafa PET", "cor": "vermelho"}, 0.0, null)
	add_child_autoqfree(r)
	assert_false(r.has_node("Nome"), "o nome só aparece na triagem")
	for filho in r.get_children():
		assert_false(filho is Label, "nenhum Label por resíduo (pesava com centenas)")


func test_projeto_liga_interpolacao_e_desliga_snap() -> void:
	assert_true(ProjectSettings.get_setting("physics/common/physics_interpolation", false))
	assert_false(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", true))
	assert_false(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", true))
