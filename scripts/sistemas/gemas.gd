class_name Gemas
extends Node
## Gemas de XP no chão (ESCOPO §3 item 3): cria a gema quando um item é recolhido, puxa
## pelo ímã do jogador e transforma em XP quando encosta.
## Desempenho: UM laço move todas as gemas (sem física, só distância ao quadrado), e acima
## de MAX_GEMAS as mais antigas se FUNDEM numa só (o valor é somado, nada se perde).

const CFG = preload("res://scripts/config/progressao.gd")
const CFG_RECOMPENSAS = preload("res://scripts/config/recompensas.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")

@export var jogador: Node2D
@export var camada_gemas: Node2D

var raio_ima: float = CFG.RAIO_IMA_BASE
## Gemas em ordem de criação (a primeira é a mais antiga)
var _gemas: Array[Gema] = []
## ESCOPO §5 Etapa 2g: tampinhas no chão (puxadas pelo mesmo ímã das gemas)
var _tampinhas: Array[Tampinha] = []
## Item "aspirador" (ESCOPO §5 Etapa 2.5): cópias e o tempo até a próxima aspirada
var aspiradores: int = 0
var tempo_aspirador: float = CFG_ITENS.ASPIRADOR_INTERVALO_SEG


func _ready() -> void:
	Eventos.gema_solta.connect(criar_gema)
	Eventos.chuva_gemas.connect(criar_chuva)
	Eventos.atributos_mudaram.connect(_on_atributos_mudaram)
	Eventos.tampinha_solta.connect(criar_tampinha)
	Eventos.itens_mudaram.connect(func(_s: Dictionary, bonus: Dictionary) -> void: aspiradores = int(round(float(bonus.get("aspirador", 0.0)))))


func quantidade() -> int:
	return _gemas.size()


func quantidade_tampinhas() -> int:
	return _tampinhas.size()


func criar_tampinha(posicao: Vector2) -> Tampinha:
	var t := Tampinha.new()
	t.position = posicao
	# deferred: a tampinha nasce dentro do sinal de física do golpe que destruiu o monstrinho
	camada_gemas.add_child.call_deferred(t)
	_tampinhas.append(t)
	return t


func criar_gema(valor: int, posicao: Vector2) -> Gema:
	if _gemas.size() >= CFG.MAX_GEMAS:
		_fundir_mais_antiga()
	var g := Gema.new()
	g.definir_valor(valor)
	g.position = posicao
	camada_gemas.add_child(g)
	g.reset_physics_interpolation() # interpolação de física: nasce no ponto, sem "voar"
	_gemas.append(g)
	return g


## Explosão do dourado / chuva da maré perfeita: "qtd" gemas espalhadas em volta do
## ponto. O resto da divisão vai na 1ª gema: a soma é exatamente valor_total.
func criar_chuva(valor_total: int, posicao: Vector2, qtd: int) -> Array[Gema]:
	var criadas: Array[Gema] = []
	var n: int = clampi(qtd, 1, maxi(1, valor_total))
	@warning_ignore("integer_division")
	var parte: int = valor_total / n
	for i in n:
		var valor: int = parte + (valor_total - parte * n if i == 0 else 0)
		var angulo: float = TAU * i / n + randf() * 0.5
		var dist: float = randf_range(CFG_RECOMPENSAS.RAIO_CHUVA_GEMAS_MIN, CFG_RECOMPENSAS.RAIO_CHUVA_GEMAS_MAX)
		criadas.append(criar_gema(valor, posicao + Vector2.from_angle(angulo) * dist))
	return criadas


## A gema mais antiga entrega o valor para a segunda mais antiga e some.
## Por que a antiga: é a que o jogador deixou para trás; a nova continua onde ele está.
func _fundir_mais_antiga() -> void:
	if _gemas.size() < 2:
		return
	var velha: Gema = _gemas.pop_front()
	_gemas[0].definir_valor(_gemas[0].valor + velha.valor)
	velha.queue_free()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jogador):
		return
	_avancar_aspirador(delta)
	var alvo: Vector2 = jogador.global_position
	var ima2: float = raio_ima * raio_ima
	var coleta2: float = CFG.RAIO_COLETA_GEMA * CFG.RAIO_COLETA_GEMA
	var passo: float = CFG.VELOCIDADE_GEMA * delta
	var i: int = 0
	while i < _gemas.size():
		var g: Gema = _gemas[i]
		var d2: float = g.position.distance_squared_to(alvo)
		if d2 <= coleta2:
			_gemas.remove_at(i)
			Eventos.gema_coletada.emit(g.valor)
			g.queue_free()
			continue
		if d2 <= ima2:
			g.atraida = true
		if g.atraida:
			g.position = g.position.move_toward(alvo, passo)
		i += 1
	_mover_tampinhas(alvo, ima2, coleta2, passo)


## O mesmo ímã das gemas puxa as tampinhas; encostou = Eventos.tampinha_coletada.
func _mover_tampinhas(alvo: Vector2, ima2: float, coleta2: float, passo: float) -> void:
	var i: int = 0
	while i < _tampinhas.size():
		var t: Tampinha = _tampinhas[i]
		var d2: float = t.position.distance_squared_to(alvo)
		if d2 <= coleta2:
			_tampinhas.remove_at(i)
			Eventos.tampinha_coletada.emit(1)
			t.queue_free()
			continue
		if d2 <= ima2:
			t.atraida = true
		if t.atraida:
			t.position = t.position.move_toward(alvo, passo)
		i += 1


## Aspirador: a cada intervalo (dividido pelas cópias) TODAS as gemas e tampinhas da tela
## passam a voar para o jogador. Devolve true quando aspirou (o teste chama direto).
func _avancar_aspirador(delta: float) -> bool:
	if aspiradores <= 0:
		return false
	tempo_aspirador -= delta
	if tempo_aspirador > 0.0:
		return false
	tempo_aspirador = CFG_ITENS.ASPIRADOR_INTERVALO_SEG / aspiradores
	aspirar()
	return true


func aspirar() -> void:
	for g in _gemas:
		g.atraida = true
	for t in _tampinhas:
		t.atraida = true
	if is_instance_valid(jogador):
		Eventos.item_ativou.emit("aspirador", jogador.global_position)


func _on_atributos_mudaram(atributos: Dictionary) -> void:
	raio_ima = float(atributos.get("ima", CFG.RAIO_IMA_BASE))
