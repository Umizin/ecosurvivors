class_name ArmaVassoura
extends ArmaBase
## Vassoura giratória (ESCOPO §3 item 1): N vassouras orbitam o jogador e golpeiam o que
## encostam.
## Níveis (config/armas.gd): +quantidade, +raio, +velocidade.

var _vassouras: Array[Vassoura] = []
var _angulo: float = 0.0
## instance_id do item -> hora (ms) do último golpe. Uma vassoura passando por cima de um
## item não pode "moer" ele 60 vezes por segundo.
var _ultimo_golpe_ms: Dictionary = {}


func _ao_mudar_nivel() -> void:
	var qtd: int = int(do_nivel(CFG.VASSOURA_QTD)) + projeteis_extra
	while _vassouras.size() < qtd:
		var v := Vassoura.new()
		v.tocou.connect(_on_tocou)
		add_child(v)
		_vassouras.append(v)
	for v in _vassouras:
		v.definir_raio(CFG.VASSOURA_RAIO_GOLPE * mult_area)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	global_position = jogador.global_position
	_angulo = fposmod(_angulo + float(do_nivel(CFG.VASSOURA_VEL_ANGULAR)) * delta, TAU)
	var raio: float = float(do_nivel(CFG.VASSOURA_RAIO_ORBITA)) * mult_area
	var cor: Color = cor_arma()
	for i in _vassouras.size():
		# Vassouras espaçadas igualmente na volta (2 = lados opostos, 3 = triângulo)
		var a: float = _angulo + TAU * i / _vassouras.size()
		_vassouras[i].position = Vector2.from_angle(a) * raio
		_vassouras[i].definir_cor(cor)
		_vassouras[i].girar(delta)


func _on_tocou(residuo: Residuo) -> void:
	var chave: int = residuo.get_instance_id()
	var agora: int = Time.get_ticks_msec()
	var intervalo_ms: float = CFG.VASSOURA_INTERVALO_REGOLPE_SEG * 1000.0
	if _ultimo_golpe_ms.has(chave) and agora - int(_ultimo_golpe_ms[chave]) < intervalo_ms:
		return
	_ultimo_golpe_ms[chave] = agora
	golpear(residuo, CFG.VASSOURA_DANO)
	_limpar_registro_antigo(agora, intervalo_ms)


## O dicionário só precisa lembrar golpes recentes; apaga o resto para não crescer sem fim.
func _limpar_registro_antigo(agora: int, intervalo_ms: float) -> void:
	if _ultimo_golpe_ms.size() < CFG.VASSOURA_MAX_REGISTROS:
		return
	for chave in _ultimo_golpe_ms.keys():
		if agora - int(_ultimo_golpe_ms[chave]) >= intervalo_ms:
			_ultimo_golpe_ms.erase(chave)
