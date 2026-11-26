class_name Jogador
extends CharacterBody2D
## O personagem: anda pela orla (WASD/setas) e treme a câmera nos momentos fortes.
## Ciclo revisado em 2026-11-22 (ESCOPO §3 item 1): no combate não existe mais cor ativa;
## as armas atacam qualquer resíduo e a decisão da lixeira acontece na triagem.
##
## Fluidez (ESCOPO §5 Etapa 2a, "movimento travado"):
## - O corpo anda no _physics_process (60 Hz, como resíduos, gemas e armas) e o projeto
##   liga a INTERPOLAÇÃO DE FÍSICA: o Godot desenha cada objeto entre os 2 últimos passos
##   da física, então num monitor de 144/240 Hz nada anda "aos saltos".
## - A câmera do Godot 4.3 não sabe dessa interpolação: presa ao corpo, ela andaria aos
##   saltos de 60 Hz e o jogador tremeria na tela. Por isso ela é "top_level" (não herda a
##   posição) e, a cada quadro desenhado, vai para a posição INTERPOLADA do corpo (a mesma
##   conta que o motor faz: posição anterior -> atual, pela fração do passo).
## - Aceleração e freada curtas (config/jogador.gd): responde rápido sem tranco.

const CFG = preload("res://scripts/config/jogador.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")

## Passiva "velocidade" (ESCOPO §3 item 5): multiplicador vindo do sistema Upgrades
var mult_velocidade: float = 1.0
var _tween_tremor: Tween = null
## Posição do corpo nos dois últimos passos de física (para a câmera interpolar)
var _pos_fisica_anterior: Vector2 = Vector2.ZERO
var _pos_fisica_atual: Vector2 = Vector2.ZERO
## Habilidades dos chefes (2026-11-25): empurrão que freia sozinho, lentidão e escorregão
var empurrao: Vector2 = Vector2.ZERO
var fator_lento: float = 1.0
var lento_restante: float = 0.0
var escorregar_restante: float = 0.0
## Segundos seguidos sem apertar direção (item guarda-sol, ESCOPO §5 Etapa 2.5)
var tempo_parado: float = 0.0

@onready var forma: CollisionShape2D = $Forma
@onready var camera: Camera2D = $Camera
@onready var visual: VisualJogador = $Visual


func _ready() -> void:
	add_to_group("jogador")
	collision_layer = Config.FISICA.CAMADA_JOGADOR
	collision_mask = 0 # não esbarra em nada; os resíduos é que detectam o jogador
	var circulo := CircleShape2D.new()
	circulo.radius = Config.JOGADOR.RAIO_CORPO
	forma.shape = circulo
	reset_physics_interpolation()
	_configurar_camera()
	Eventos.atributos_mudaram.connect(_on_atributos_mudaram)
	Eventos.jogador_empurrado.connect(empurrar)
	Eventos.jogador_lento.connect(ficar_lento)
	Eventos.jogador_escorregou.connect(escorregar)


func _physics_process(delta: float) -> void:
	# get_vector já limita o vetor a comprimento 1: andar na diagonal não é mais rápido
	var direcao: Vector2 = Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo")
	var maxima: float = Config.JOGADOR.VELOCIDADE * mult_velocidade * (fator_lento if lento_restante > 0.0 else 1.0)
	# No óleo, acelerar e frear demoram muito mais: o corpo "desliza" com a inércia
	var inercia: float = CFG_CHEFES.OLEO_FATOR_INERCIA if escorregar_restante > 0.0 else 1.0
	tempo_parado = tempo_parado + delta if direcao == Vector2.ZERO else 0.0
	velocity = velocidade_suavizada(velocity, direcao * maxima, maxima, delta, inercia)
	var andar: Vector2 = velocity
	velocity = andar + empurrao # o empurrão não entra na suavização: ele freia sozinho
	move_and_slide()
	velocity = andar
	_passar_efeitos(delta)
	_limitar_na_areia()
	visual.atualizar_movimento(direcao)
	_pos_fisica_anterior = _pos_fisica_atual
	_pos_fisica_atual = global_position


func _process(delta: float) -> void:
	_seguir_com_camera(delta)


## Função pura (testada no GUT): aproxima a velocidade atual da desejada.
## Acelera em TEMPO_ACELERAR_SEG e freia em TEMPO_FREAR_SEG (do zero ao máximo e volta).
## "inercia" multiplica esses tempos (óleo do Pneu Rolante: escorrega).
static func velocidade_suavizada(atual: Vector2, desejada: Vector2, maxima: float, delta: float, inercia: float = 1.0) -> Vector2:
	var tempo: float = (CFG.TEMPO_ACELERAR_SEG if desejada != Vector2.ZERO else CFG.TEMPO_FREAR_SEG) * inercia
	if tempo <= 0.0:
		return desejada
	return atual.move_toward(desejada, maxima / tempo * delta)


## Função pura (testada): o empurrão perde força exponencialmente (igual em qualquer FPS).
static func frear_empurrao(e: Vector2, delta: float) -> Vector2:
	var novo: Vector2 = e * exp(-CFG.FREADA_EMPURRAO * delta)
	return Vector2.ZERO if novo.length() < CFG.EMPURRAO_MINIMO else novo


func _passar_efeitos(delta: float) -> void:
	empurrao = frear_empurrao(empurrao, delta)
	lento_restante = maxf(0.0, lento_restante - delta)
	escorregar_restante = maxf(0.0, escorregar_restante - delta)
	visual.modulate = CFG.COR_LENTO if lento_restante > 0.0 else Color.WHITE


# --- Efeitos das habilidades dos chefes (sinais de Eventos, emitidos por Perigo) ---

func empurrar(impulso: Vector2) -> void:
	empurrao += impulso


## Dentro da zona grudenta o sinal chega todo quadro: guarda o mais forte e o mais longo.
func ficar_lento(fator: float, segundos: float) -> void:
	fator_lento = fator if lento_restante <= 0.0 else minf(fator_lento, fator)
	lento_restante = maxf(lento_restante, segundos)


func escorregar(segundos: float) -> void:
	escorregar_restante = maxf(escorregar_restante, segundos)


## Onde o corpo está DESENHADO agora (entre os dois últimos passos de física).
func posicao_desenhada() -> Vector2:
	if not is_physics_interpolated_and_enabled():
		return global_position
	return _pos_fisica_anterior.lerp(_pos_fisica_atual, Engine.get_physics_interpolation_fraction())


## Suavização feita aqui (e não a do Camera2D): no 4.3, a suavização do Camera2D com a
## interpolação ligada andava em passos desiguais (1,6 px, 0,8, 0,8, 0,8... medido com
## tests/simulacao/medir_fluidez.gd), o "travado" que o olho sente.
## 1 - exp(-v * delta) deixa a suavização igual em 60, 144 ou 240 quadros por segundo.
func _seguir_com_camera(delta: float) -> void:
	var peso: float = 1.0 - exp(-CFG.VELOCIDADE_SUAVIZAR_CAMERA * delta)
	camera.global_position = camera.global_position.lerp(posicao_desenhada(), peso)


## O jogador anda na areia e no calçadão: a lagoa é para onde o lixo escapa, e a ciclovia
## e a rua ficam de fora (ESCOPO §5 Etapa 2b).
func _limitar_na_areia() -> void:
	global_position = Config.ARENA.limitar_jogavel(global_position)


func _configurar_camera() -> void:
	# A câmera mesma fica FORA da interpolação e atualiza a cada quadro desenhado (IDLE).
	# Por que a cena já traz process_callback = PHYSICS: com a interpolação ligada, o 4.3
	# força a câmera para PHYSICS ao entrar na árvore (e avisa no console); ela só pode
	# voltar para IDLE depois de sair da interpolação, que é o que fazemos aqui. Definir
	# physics_interpolation_mode direto no .tscn dá erro no 4.3 ("data.tree is null").
	camera.top_level = true
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE
	camera.position_smoothing_enabled = false # a suavização é a nossa (_seguir_com_camera)
	_pos_fisica_anterior = global_position
	_pos_fisica_atual = global_position
	camera.global_position = global_position
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(Config.ARENA.LARGURA)
	camera.limit_bottom = int(Config.ARENA.ALTURA)


func _on_atributos_mudaram(atributos: Dictionary) -> void:
	mult_velocidade = float(atributos.get("velocidade", 1.0))


## Tremor de câmera (evolução de arma). O mais novo substitui o anterior.
func tremer(p: float, duracao: float) -> void:
	if _tween_tremor and _tween_tremor.is_valid():
		_tween_tremor.kill()
	var passo: float = duracao / 4.0
	_tween_tremor = create_tween()
	_tween_tremor.tween_property(camera, "offset", Vector2(p, -p), passo)
	_tween_tremor.tween_property(camera, "offset", Vector2(-p, p), passo)
	_tween_tremor.tween_property(camera, "offset", Vector2(p * 0.5, 0), passo)
	_tween_tremor.tween_property(camera, "offset", Vector2.ZERO, passo)
