extends GutTest
## PixelLab lote 2 (2026-11-25): pets e chefes novos têm prioridade sobre a arte antiga,
## o pet espelha o east para andar à esquerda e olha para baixo (south) parado, o retrato
## recortado fica quadrado e dentro do canvas, e as poses por código ficam pequenas.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_PETS = preload("res://scripts/config/pets.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")


## "existe" falso: só os caminhos da lista existem (não depende do que está em assets/)
func _existe(lista: Array) -> Callable:
	return func(c: String) -> bool: return lista.has(c)


# --- Pets ---

func test_pet_pixellab_tem_prioridade_sobre_anim_antigo() -> void:
	var sul: String = Pet.caminho_pixellab("capivara", "south")
	var leste: String = Pet.caminho_pixellab("capivara", "east")
	var antigo: String = ARTE.PASTA_PETS + "capivara_anim.png"
	var arte: Dictionary = Pet.escolher_arte("capivara", _existe([sul, leste, antigo]))
	assert_eq(arte["tipo"], "pixellab")
	assert_eq(arte["leste"], leste)


func test_pet_sem_pixellab_usa_anim_antigo_e_sem_nada_provisorio() -> void:
	var antigo: String = ARTE.PASTA_PETS + "garca_anim.png"
	assert_eq(Pet.escolher_arte("garca", _existe([antigo]))["tipo"], "antigo")
	assert_eq(Pet.escolher_arte("garca", _existe([]))["tipo"], "provisorio")


func test_pet_sem_east_usa_o_south() -> void:
	var sul: String = Pet.caminho_pixellab("garca", "south")
	assert_eq(Pet.escolher_arte("garca", _existe([sul]))["leste"], sul)


func test_pet_vira_para_a_esquerda_com_flip_do_east() -> void:
	var v: Dictionary = Pet.vista_pet(Vector2(-3.0, 0.5), false)
	assert_eq(v["vista"], "east")
	assert_true(v["esquerda"], "andando para a esquerda: east espelhado")
	v = Pet.vista_pet(Vector2(3.0, 0.0), true)
	assert_false(v["esquerda"], "voltou para a direita: sem espelho")


func test_pet_parado_ou_descendo_olha_south_e_guarda_o_lado() -> void:
	var parado: Dictionary = Pet.vista_pet(Vector2.ZERO, true)
	assert_eq(parado["vista"], "south")
	assert_true(parado["esquerda"], "parado mantém o lado de antes")
	assert_eq(Pet.vista_pet(Vector2(0.5, 3.0), false)["vista"], "south")
	assert_eq(Pet.vista_pet(Vector2(0.5, -3.0), false)["vista"], "east", "subindo: de lado (não há vista de costas)")


func test_pet_real_usa_pixellab_e_espelha_no_tree() -> void:
	var dono: Node2D = add_child_autoqfree(Node2D.new())
	var p := Pet.new()
	p.configurar("caranguejo", dono)
	add_child_autoqfree(p)
	assert_eq(p.tipo_arte, "pixellab")
	p._animar_pixellab(1.0 / 60.0, Vector2(-4.0, 0.0))
	var sprite := p._anim as Sprite2D
	assert_true(sprite.flip_h)
	assert_eq(sprite.texture.resource_path, Pet.caminho_pixellab("caranguejo", "east"))


func test_pose_do_pet_quica_pouco_e_parado_nao_sai_do_chao() -> void:
	for i in 40:
		var t: float = i * 0.037
		var andando: Dictionary = Pet.pose_pet(t, true)
		assert_between(float(andando["altura"]), 0.0, CFG_PETS.QUIQUE_PET_PX)
		assert_eq(float(Pet.pose_pet(t, false)["altura"]), 0.0)


func test_retrato_quadrado_centrado_e_dentro_do_canvas() -> void:
	var r: Rect2 = Pet.regiao_quadrada(Rect2i(10, 14, 45, 34), Vector2(64, 64))
	assert_eq(r.size, Vector2(45, 45))
	assert_true(Rect2(0, 0, 64, 64).encloses(r))
	# Bicho encostado na borda: o quadrado não sai do canvas
	r = Pet.regiao_quadrada(Rect2i(0, 40, 20, 8), Vector2(48, 48))
	assert_true(Rect2(0, 0, 48, 48).encloses(r))


func test_retrato_real_vem_do_south_recortado_em_escala_inteira() -> void:
	var tex: Texture2D = Pet.retrato("capivara")
	assert_true(tex is AtlasTexture, "south PixelLab recortado")
	var escala: float = Pet.escala_retrato(tex)
	assert_eq(escala, floorf(escala), "escala inteira: pixel nítido")
	assert_true(tex.get_width() * escala <= CFG_PETS.LADO_RETRATO_PET_PX)


# --- Chefes ---

func test_chefe_pixellab_tem_prioridade_sobre_anim_antigo() -> void:
	for id in CFG_CHEFES.ORDEM:
		var novo: String = Chefe.caminho_pixellab(id)
		var antigo: String = str(CFG_CHEFES.CHEFES[id]["arte"])
		assert_eq(Chefe.escolher_arte(id, _existe([novo, antigo]))["tipo"], "pixellab", id)
		assert_eq(Chefe.escolher_arte(id, _existe([antigo]))["tipo"], "antigo", id)
		assert_eq(Chefe.escolher_arte(id, _existe([]))["tipo"], "provisorio", id)


func test_escala_dos_chefes_e_multiplo_da_escala_do_mundo() -> void:
	for id in CFG_CHEFES.ORDEM:
		assert_eq(int(CFG_CHEFES.CHEFES[id]["escala_pixellab"]) % ARTE.ESCALA_ARTE_MUNDO, 0, id)


func test_chefe_real_monta_o_sprite_pixellab() -> void:
	var alvo: Node2D = add_child_autoqfree(Node2D.new())
	var c: Chefe = Chefe.criar("ilha_de_lixo", 10, alvo)
	add_child_autoqfree(c)
	assert_eq(c.tipo_arte, "pixellab")
	assert_eq(c._pivo.scale, Vector2.ONE * float(CFG_CHEFES.CHEFES["ilha_de_lixo"]["escala_pixellab"]))


func test_pose_dos_chefes() -> void:
	for i in 30:
		var t: float = i * 0.071
		var sac: Dictionary = Chefe.pose_chefe("sacolao", t, false)
		assert_true(absf(sac["deslocamento"].y) <= CFG_CHEFES.SACOLAO_FLUTUA_PX)
		assert_true(sac["escala"].x >= 1.0, "o sacolão só infla, não murcha")
		var ilha: Dictionary = Chefe.pose_chefe("ilha_de_lixo", t, false)
		assert_true(absf(ilha["deslocamento"].y) <= CFG_CHEFES.ILHA_BOIA_PX)
		assert_eq(Chefe.pose_chefe("pneu_rolante", t, true)["deslocamento"], Vector2.ZERO, "rolando: gira, não treme")
	assert_false(Chefe.pose_chefe("pneu_rolante", 0.0, false).has("rotacao"), "parado: mantém o ângulo do giro")
