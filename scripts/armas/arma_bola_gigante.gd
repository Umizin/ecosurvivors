class_name ArmaBolaGigante
extends ArmaBase
## EVOLUÇÃO da bola de vôlei (bola de vôlei nível 5 + Área, ESCOPO §5 Etapa 2.5): bola de
## praia gigante. Mantém N bolas enormes quicando pela tela (scripts/entidades/bola_gigante.gd);
## esta arma só cria as bolas e repõe se alguma sumir.

var _bolas: Array[BolaGigante] = []


func qtd_bolas() -> int:
	return CFG.BOLA_GIGANTE_QTD + projeteis_extra


func raio_esmagar() -> float:
	return CFG.BOLA_GIGANTE_RAIO_ESMAGAR * mult_area


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(jogador) or camada_projeteis == null:
		return
	_bolas = _bolas.filter(func(b: BolaGigante) -> bool: return is_instance_valid(b))
	while _bolas.size() < qtd_bolas():
		_bolas.append(_criar_bola(_bolas.size()))
	for b in _bolas:
		b.raio_esmagar = raio_esmagar()


func _criar_bola(i: int) -> BolaGigante:
	var b := BolaGigante.new()
	# Cada bola sai numa diagonal diferente (não andam juntas)
	var dir: Vector2 = Vector2.ONE.normalized().rotated(TAU * i / maxf(qtd_bolas(), 1))
	b.configurar(jogador, dir * CFG.BOLA_GIGANTE_VELOCIDADE, raio_esmagar(), id, cor_arma())
	camada_projeteis.add_child(b)
	b.reset_physics_interpolation()
	return b


func _exit_tree() -> void:
	# A evolução foi trocada/removida: as bolas saem junto
	for b in _bolas:
		if is_instance_valid(b):
			b.queue_free()
