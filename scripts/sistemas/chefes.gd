class_name Chefes
extends Node
## Chefes com tempo (ESCOPO §5 Etapa 2i). Regras:
## - cada chefe surge num momento fixo (1:30 Sacolão, 3:00 Pneu Rolante, 4:30 Ilha de Lixo);
## - vida alta que escala com a etapa; 60 s para ser derrotado;
## - tempo acabou: ele AFUNDA NA LAGOA (Eventos.chefe_afundou: a Partida soma Poluição);
## - derrotado (a Coleta avisa): chuva de gemas, ecoponto grátis no lugar (Ecopontos) e
##   alguns resíduos entram direto na SACOLA, ou seja, vão para a TRIAGEM. O chefe também
##   vira treino de reconhecimento. O Sacolão ainda estoura em sacolinhas (sacola plástica
##   de verdade, que também vai para a sacola quando destruída).
## O relógio do chefe pausa junto com o jogo (triagem, cartas, pausa).

const CFG = preload("res://scripts/config/chefes.gd")

@export var residuo_cena: PackedScene
@export var camada_residuos: Node2D
@export var jogador: Node2D
@export var partida: Partida

var catalogo: Array[Dictionary] = []
## Chefe vivo agora (no máximo 1) e o tempo que falta para ele afundar
var chefe_atual: Chefe = null
var tempo_restante: float = 0.0
## Índice do próximo chefe em CFG.ORDEM
var proximo: int = 0
var derrotados: Array[String] = []
var afundados: Array[String] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	catalogo = Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS)
	Eventos.chefe_derrotado.connect(_on_chefe_derrotado)


func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Segundo em que o chefe surge. No modo de teste curto, proporcional à duração.
static func tempo_surgimento(id: String, duracao_total: float) -> float:
	return float(CFG.CHEFES[id]["tempo_seg"]) * duracao_total / Config.PARTIDA.DURACAO_PARTIDA_SEG


static func vida_do_chefe(id: String, etapa: int) -> int:
	var mult: float = float(Ondas.valor_da_etapa(CFG.MULT_VIDA_POR_ETAPA, etapa))
	return int(round(int(CFG.CHEFES[id]["vida"]) * mult))


static func qtd_sacolinhas(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(CFG.SACOLINHAS_MIN, CFG.SACOLINHAS_MAX)


# --- Relógio ---

func _process(delta: float) -> void:
	if partida == null or not partida.em_andamento:
		return
	if chefe_atual == null and proximo < CFG.ORDEM.size():
		if partida.tempo_decorrido >= tempo_surgimento(CFG.ORDEM[proximo], partida.duracao):
			surgir(CFG.ORDEM[proximo])
	avancar(delta)


## Conta o tempo do chefe vivo. Chamado todo quadro (os testes chamam direto).
func avancar(delta: float) -> void:
	if chefe_atual == null:
		return
	tempo_restante = maxf(0.0, tempo_restante - delta)
	Eventos.chefe_tempo_mudou.emit(tempo_restante)
	if tempo_restante <= 0.0:
		_afundar()


func surgir(id: String) -> Chefe:
	proximo = maxi(proximo, CFG.ORDEM.find(id) + 1)
	var etapa: int = partida.etapa_atual() if is_instance_valid(partida) else 0
	var vida: int = vida_do_chefe(id, etapa)
	chefe_atual = Chefe.criar(id, vida, jogador)
	chefe_atual.rng.seed = _rng.randi() # habilidades repetíveis com a mesma semente (bot)
	chefe_atual.position = _ponto_de_surgir()
	camada_residuos.add_child(chefe_atual)
	tempo_restante = CFG.TEMPO_LIMITE_SEG
	Eventos.chefe_apareceu.emit({"id": id, "nome": CFG.CHEFES[id]["nome"], "vida_max": vida, "tempo_limite": CFG.TEMPO_LIMITE_SEG})
	Eventos.chefe_vida_mudou.emit(vida, vida)
	return chefe_atual


func _ponto_de_surgir() -> Vector2:
	var centro: Vector2 = jogador.global_position if is_instance_valid(jogador) else Vector2(Config.ARENA.LARGURA, Config.ARENA.ALTURA) * 0.5
	return Ondas._dentro_da_areia(centro + Vector2.from_angle(_rng.randf_range(0.0, TAU)) * CFG.DISTANCIA_SURGIR)


func _afundar() -> void:
	var id: String = chefe_atual.id_chefe
	chefe_atual.afundar()
	chefe_atual = null
	afundados.append(id)
	Eventos.chefe_afundou.emit(id)


# --- Recompensa ---

func _on_chefe_derrotado(id: String, posicao: Vector2) -> void:
	if chefe_atual == null or chefe_atual.id_chefe != id:
		return
	chefe_atual = null
	derrotados.append(id)
	Eventos.chuva_gemas.emit(CFG.XP_CHUVA_CHEFE, posicao, CFG.GEMAS_CHUVA_CHEFE)
	Eventos.itens_para_sacola.emit(_itens_da_recompensa())
	if id == "sacolao":
		estourar_sacolinhas(posicao)


## Resíduos já liberados na etapa atual (o chefe não traz material que o jogador não viu).
func _itens_da_recompensa() -> Array:
	var etapa: int = partida.etapa_atual() if is_instance_valid(partida) else 0
	var liberados: Array[Dictionary] = Ondas.itens_liberados(catalogo, etapa)
	var saida: Array = []
	for i in CFG.ITENS_SACOLA_CHEFE:
		if liberados.is_empty():
			break
		saida.append(liberados[_rng.randi_range(0, liberados.size() - 1)])
	return saida


## Sacolão: 4-6 sacolinhas (resíduo "sacola plástica" do catálogo) em volta do ponto.
func estourar_sacolinhas(posicao: Vector2) -> Array[Residuo]:
	var criadas: Array[Residuo] = []
	var dados: Dictionary = _buscar(CFG.ID_ITEM_SACOLINHA)
	if dados.is_empty() or residuo_cena == null:
		return criadas
	var n: int = qtd_sacolinhas(_rng)
	for i in n:
		var r: Residuo = residuo_cena.instantiate()
		r.arte_combate = CFG.SACOLINHA_ANIM
		r.quadros_arte_combate = CFG.SACOLINHA_QUADROS
		r.configurar(dados, CFG.VELOCIDADE_SACOLINHA, jogador, CFG.RESISTENCIA_SACOLINHA)
		r.position = posicao + Vector2.from_angle(TAU * i / n) * CFG.RAIO_ESTOURO_SACOLINHAS
		# deferred: o Sacolão morre dentro de um sinal de física (golpe da arma)
		camada_residuos.add_child.call_deferred(r)
		criadas.append(r)
	return criadas


func _buscar(id: String) -> Dictionary:
	for item in catalogo:
		if str(item.get("id", "")) == id:
			return item
	return {}
