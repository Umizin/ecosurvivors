class_name Residuo
extends Area2D
## Um item de lixo da orla. Guarda o dicionário do catálogo e a RESISTÊNCIA (golpes que
## faltam); anda até o jogador e, se demorar demais, a maré leva para a lagoa.
## Sem o nome escrito embaixo (ESCOPO §5 Etapa 2a): com centenas de itens, um Label por
## item poluía a tela e pesava no desenho. O nome aparece onde ele ensina: na triagem.
## A entidade NÃO decide nada: quem tira resistência e destrói é scripts/sistemas/coleta.gd,
## que chama receber_dano() e recolher() daqui.

const CFG_PROGRESSAO = preload("res://scripts/config/progressao.gd")

enum Estado { ANDANDO, FUGINDO, SAINDO }

var dados: Dictionary = {}
var velocidade: float = 0.0
var alvo: Node2D = null
var estado: Estado = Estado.ANDANDO
var tempo_vivo: float = 0.0
## Golpes que ainda faltam para destruir o item
var resistencia: int = 1
## Resistência com que o item nasceu (define o XP, ver xp_do_item)
var resistencia_inicial: int = 1
## ESCOPO §3 item 7: intruso dourado. No combate ele só brilha; destruído, vai para a
## sacola com a marca e o bônus grande é pago se for ACERTADO na triagem.
var dourado: bool = false
## Arte própria do combate (ex.: as sacolinhas do Sacolão). "" = arte do catálogo pelo id.
var arte_combate: String = ""
var quadros_arte_combate: int = 1

@onready var forma: CollisionShape2D = $Forma
@onready var visual: VisualResiduo = $Visual


func configurar(dados_item: Dictionary, vel: float, alvo_seguir: Node2D, resistencia_base: int = 1, e_dourado: bool = false) -> void:
	dados = dados_item
	dourado = e_dourado
	velocidade = vel
	alvo = alvo_seguir
	resistencia_inicial = maxi(1, resistencia_base)
	resistencia = resistencia_inicial


func _ready() -> void:
	add_to_group("residuos")
	collision_layer = Config.FISICA.CAMADA_RESIDUO
	collision_mask = Config.FISICA.CAMADA_JOGADOR
	var circulo := CircleShape2D.new()
	circulo.radius = Config.JUICE.RAIO_RESIDUO
	forma.shape = circulo
	if arte_combate != "":
		visual.montar_folha(arte_combate, quadros_arte_combate, str(dados.get("id", "")))
	else:
		visual.montar(str(dados.get("id", "")))
	# Nasce já no ponto de spawn: sem isto a interpolação de física desenharia o item
	# "voando" da origem do mapa até o ponto no 1º quadro.
	reset_physics_interpolation()
	if dourado:
		visual.mostrar_dourado(true)
	body_entered.connect(_on_body_entered)


# --- Consultas usadas pela Coleta e pelas armas ---

func pode_ser_coletado() -> bool:
	return estado != Estado.SAINDO


## Dados que vão para a sacola: cópia com a marca "dourado" (a Triagem paga o bônus).
func dados_efetivos() -> Dictionary:
	if not dourado:
		return dados
	var d: Dictionary = dados.duplicate()
	d["dourado"] = true
	return d


## ESCOPO §3 item 2: XP da gema = XP base × resistência com que o item nasceu (o
## "material recuperado" cresce com o esforço). O dourado NÃO vale mais no combate: o
## jackpot vem de reconhecer o material na triagem.
static func xp_do_item(resistencia_base: int) -> int:
	return CFG_PROGRESSAO.XP_POR_ACERTO * maxi(1, resistencia_base)


func xp_valor() -> int:
	return xp_do_item(resistencia_inicial)


# --- Chamadas pela Coleta ---

## Tira resistência. Devolve true se zerou (a Coleta então destrói o item).
func receber_dano(dano: int) -> bool:
	resistencia = maxi(0, resistencia - dano)
	if resistencia > 0:
		visual.piscar_dano()
	return resistencia <= 0


func recolher() -> void:
	estado = Estado.SAINDO
	visual.soltar_puf(get_parent())
	_sumir(Config.JUICE.DURACAO_COLETA_SEG)


# --- Movimento e escape ---

func _physics_process(delta: float) -> void:
	if estado == Estado.SAINDO:
		return
	tempo_vivo += delta
	if estado == Estado.ANDANDO and tempo_vivo >= Config.ONDAS.TEMPO_ATE_FUGIR_SEG:
		estado = Estado.FUGINDO
	if estado == Estado.ANDANDO and is_instance_valid(alvo):
		var rumo: Vector2 = global_position.direction_to(alvo.global_position)
		global_position += rumo * velocidade * delta
		visual.olhar_para(rumo)
	elif estado == Estado.FUGINDO:
		visual.olhar_para(Vector2.UP) # de costas, indo para a lagoa
		# A maré puxa o item reto para a lagoa (topo do mapa, ESCOPO §5 Etapa 2b).
		global_position.y -= Config.ONDAS.VELOCIDADE_FUGA * delta
		if global_position.y <= Config.ARENA.ALTURA_LAGOA - Config.JUICE.RAIO_RESIDUO:
			escapar("lagoa")


func _on_body_entered(corpo: Node2D) -> void:
	if corpo is Jogador and pode_ser_coletado():
		escapar("encostou")


## Item não destruído: avisa (a Partida sobe a Poluição) e afunda.
func escapar(motivo: String) -> void:
	estado = Estado.SAINDO
	Eventos.residuo_escapou.emit(dados_efetivos(), motivo)
	_sumir(Config.JUICE.DURACAO_AFUNDAR_SEG)


func _sumir(duracao: float) -> void:
	remove_from_group("residuos") # as armas param de mirar nele na hora
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	# Tween no passo da FÍSICA: a escala é interpolada como a posição (sem degraus).
	var tween := create_tween().set_parallel(true).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "scale", Vector2.ZERO, duracao)
	tween.tween_property(self, "modulate:a", 0.0, duracao)
	tween.chain().tween_callback(queue_free)
