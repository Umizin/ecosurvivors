class_name ArmaSino
extends ArmaBase
## Sino da bike (arma inicial do ciclista, ESCOPO §5 Etapa 2d): a cada intervalo, um PULSO
## de som em volta do jogador golpeia todos dentro do raio. E, com outros números, o Ciclone
## sonoro (fusão vassoura + sino): uma aura girando que golpeia sem parar.
## Níveis do sino (config/armas.gd): +raio, cadência, +dano.
## ESCOPO §5 Etapa 2.5: e também o Trio elétrico (evolução sino + cadência): pulsos
## contínuos e maiores, com uma BATIDA forte a cada N pulsos.

signal pulsou(atingidos: int)

var _tempo: float = 0.0
var _anim: AnimatedSprite2D = null
## Trio elétrico: pulsos dados (a cada TRIO_PULSOS_POR_BATIDA vem a batida)
var pulsos: int = 0


func e_ciclone() -> bool:
	return id == "ciclone_sonoro"


func e_trio() -> bool:
	return id == "trio_eletrico"


## Função pura (testada): o pulso número n (contando do 1) é uma batida forte?
static func e_batida(n: int) -> bool:
	return n > 0 and n % CFG.TRIO_PULSOS_POR_BATIDA == 0


func _ready() -> void:
	if e_ciclone():
		# O ciclone fica sempre na tela, girando (é uma aura, não um pulso)
		_anim = efeito_animado(Config.ARTE.CICLONE_SONORO_ANIM, Config.JUICE.FPS_ARMA_EVOLUCAO, true, 1.0)
	else:
		var fps: float = Config.ARTE.QUADROS_ARMA_NOVA / CFG.SINO_DURACAO_PULSO_SEG
		var caminho: String = Config.ARTE.SINO_PULSO_ANIM
		if e_trio() and ResourceLoader.exists(Config.ARTE.TRIO_ELETRICO_ANIM):
			caminho = Config.ARTE.TRIO_ELETRICO_ANIM
		_anim = efeito_animado(caminho, fps, false, 1.0)
	if _anim:
		_anim.visible = e_ciclone()
		if e_ciclone():
			_anim.play("default")
		add_child(_anim)
	_ao_mudar_nivel()


func raio() -> float:
	if e_ciclone():
		return CFG.CICLONE_RAIO * mult_area_pulso()
	if e_trio():
		return CFG.TRIO_RAIO * mult_area_pulso()
	return float(do_nivel(CFG.SINO_RAIO)) * mult_area_pulso()


func _ao_mudar_nivel() -> void:
	if _anim:
		var arte: float = CFG.CICLONE_RAIO_ARTE_PX if e_ciclone() else CFG.SINO_RAIO_ARTE_PX
		if e_trio() and ResourceLoader.exists(Config.ARTE.TRIO_ELETRICO_ANIM):
			arte = CFG.TRIO_RAIO_ARTE_PX
		_anim.scale = Vector2.ONE * maxf(1.0, roundf(raio() / arte))
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	global_position = jogador.global_position
	if e_ciclone() and _anim:
		_anim.rotation = fposmod(_anim.rotation + CFG.CICLONE_GIRO_RAD_SEG * delta, TAU)
	avancar(delta, get_tree().get_nodes_in_group("residuos"))


## Conta o tempo e, quando dá o intervalo, pulsa (o teste chama direto). Devolve quem foi
## atingido neste passo (vazio = não pulsou ou não tinha ninguém no raio).
func avancar(delta: float, candidatos: Array) -> Array[Residuo]:
	_tempo += delta
	var base: float = float(do_nivel(CFG.SINO_INTERVALO_SEG))
	if e_ciclone():
		base = CFG.CICLONE_INTERVALO_GOLPE_SEG
	elif e_trio():
		base = CFG.TRIO_INTERVALO_SEG
	if _tempo < intervalo(base):
		return []
	_tempo = 0.0
	return pulsar(candidatos)


func pulsar(candidatos: Array) -> Array[Residuo]:
	pulsos += 1
	var dano: int = CFG.CICLONE_DANO if e_ciclone() else int(do_nivel(CFG.SINO_DANO))
	var raio_pulso: float = raio()
	var batida: bool = e_trio() and e_batida(pulsos)
	if e_trio():
		dano = CFG.TRIO_DANO + (CFG.TRIO_DANO_EXTRA_BATIDA if batida else 0)
		if batida:
			raio_pulso *= CFG.TRIO_MULT_RAIO_BATIDA
			_batida_visual()
	var atingidos := dentro_do_raio(global_position, candidatos, raio_pulso)
	for r in atingidos:
		golpear(r, dano)
	if _anim and not e_ciclone():
		_anim.visible = true
		_anim.frame = 0
		_anim.play("default")
		if not _anim.animation_finished.is_connected(_anim.hide):
			_anim.animation_finished.connect(_anim.hide)
	pulsou.emit(atingidos.size())
	return atingidos


## Batida do trio: a câmera treme de leve e o anel pulsa maior (só visual).
func _batida_visual() -> void:
	if is_instance_valid(jogador) and jogador.has_method("tremer"):
		jogador.tremer(CFG.TRIO_TREMOR_BATIDA, CFG.TRIO_DURACAO_TREMOR_SEG)
	if _anim:
		var base: Vector2 = _anim.scale
		var t := _anim.create_tween()
		t.tween_property(_anim, "scale", base * CFG.TRIO_MULT_RAIO_BATIDA, CFG.TRIO_DURACAO_TREMOR_SEG)
		t.tween_property(_anim, "scale", base, CFG.TRIO_DURACAO_TREMOR_SEG)


## Sem a arte: anel do raio (mostra a área do golpe).
func _draw() -> void:
	if _anim:
		return
	var c: Color = cor_arma()
	c.a = Config.JUICE.ALFA_DISCO_COR_ARMA * 0.5
	draw_arc(Vector2.ZERO, raio(), 0.0, TAU, 40, c, Config.JUICE.ESPESSURA_CONTORNO)
