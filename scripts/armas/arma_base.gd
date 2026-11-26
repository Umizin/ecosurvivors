class_name ArmaBase
extends Node2D
## Base comum das armas (ESCOPO §3 itens 1 e 5). Cada arma é um script próprio que herda daqui.
## O que é IGUAL em todas mora aqui:
##   - todo golpe vira Eventos.golpe -> a Coleta tira resistência e destrói (sem cor);
##   - a cor PRÓPRIA da arma (config/armas.gd COR_ARMA), que nunca é cor de lixeira;
##   - nível (1 a 5) e passivas de área e cadência.

const CFG = preload("res://scripts/config/armas.gd")

## id da arma (jato, vassoura, rede): também é a "origem" gravada na Telemetria
var id: String = ""
var nivel: int = 1
var jogador: Jogador = null
## Onde os projéteis/redes são criados (fica fora do jogador para não andar junto com ele)
var camada_projeteis: Node2D = null
## Passivas (ESCOPO §3 item 6): área multiplica tamanhos; cadência divide intervalos
var mult_area: float = 1.0
var mult_cadencia: float = 1.0
## Item "mochila" (ESCOPO §5 Etapa 2.5): projéteis a mais em cada disparo (ver armas.gd)
var projeteis_extra: int = 0


## Interpolação de física (project.godot, ESCOPO §5 Etapa 2a): o Godot desenha cada
## objeto entre a posição do passo anterior e a do atual. Um objeto recém-criado ou
## teletransportado precisa de reset_physics_interpolation(), senão aparece "voando" da
## posição antiga (ou da origem do mapa) por um quadro. É o que os projéteis e a arma
## recém-criada fazem logo depois do add_child.
func nascer_no_lugar() -> void:
	if is_instance_valid(jogador):
		global_position = jogador.global_position
	reset_physics_interpolation()


func configurar(id_arma: String, dono: Jogador, camada: Node2D) -> void:
	id = id_arma
	jogador = dono
	camada_projeteis = camada


func definir_nivel(novo: int) -> void:
	nivel = clampi(novo, 1, CFG.NIVEL_MAX)
	_ao_mudar_nivel()


func aplicar_atributos(atributos: Dictionary) -> void:
	mult_area = float(atributos.get("area", 1.0))
	mult_cadencia = float(atributos.get("cadencia", 1.0))
	projeteis_extra = int(atributos.get("projeteis", 0))
	_ao_mudar_nivel()


## Ganchos para as armas filhas (vazios aqui).
func _ao_mudar_nivel() -> void:
	pass


## Cor dos projéteis/efeitos desta arma (só visual).
func cor_arma() -> Color:
	return CFG.COR_ARMA.get(id, Color.WHITE)


## Mochila nas armas de pulso/aura (sino, trio, ciclone, furacão, rede de arrasto): elas não
## lançam nada, então cada projétil extra aumenta o raio (config MOCHILA_AREA_PULSO).
func mult_area_pulso() -> float:
	return mult_area * (1.0 + CFG.MOCHILA_AREA_PULSO * projeteis_extra)


func golpear(residuo: Residuo, dano: int) -> void:
	if not is_instance_valid(residuo) or not residuo.pode_ser_coletado():
		return
	Eventos.golpe.emit(residuo, id, dano)


## Intervalo entre disparos já com a passiva de cadência (+10% cadência = intervalo / 1,1).
func intervalo(base_seg: float) -> float:
	return base_seg / maxf(mult_cadencia, 0.01)


## Valor do nível atual num array "por nível" do config.
func do_nivel(valores: Array) -> Variant:
	return CFG.do_nivel(valores, nivel)


# --- Funções puras de mira (testáveis no GUT) ---

## Até "qtd" resíduos coletáveis mais próximos da origem, dentro do alcance, do mais perto
## ao mais longe.
static func mais_proximos(origem: Vector2, candidatos: Array, alcance: float, qtd: int) -> Array[Residuo]:
	var dentro: Array = []
	var alcance2: float = alcance * alcance
	for c in candidatos:
		var r := c as Residuo
		if r == null or not r.pode_ser_coletado():
			continue
		var d2: float = origem.distance_squared_to(r.global_position)
		if d2 <= alcance2:
			dentro.append([d2, r])
	dentro.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var saida: Array[Residuo] = []
	for i in mini(qtd, dentro.size()):
		saida.append(dentro[i][1])
	return saida



## Todos os resíduos coletáveis dentro do raio (armas de área: sino, cortada, ciclone).
static func dentro_do_raio(centro: Vector2, candidatos: Array, raio: float) -> Array[Residuo]:
	var saida: Array[Residuo] = []
	var raio2: float = raio * raio
	for c in candidatos:
		var r := c as Residuo
		if r and r.pode_ser_coletado() and centro.distance_squared_to(r.global_position) <= raio2:
			saida.append(r)
	return saida


## Animação de efeito (tira de 4 quadros) pronta para pôr na cena; null sem o PNG.
## "tingir" = false para a arte de cores fixas (cortada relâmpago).
func efeito_animado(caminho: String, fps: float, repetir: bool, escala: float, tingir: bool = true) -> AnimatedSprite2D:
	var sf: SpriteFrames = Config.ARTE.quadros(caminho, Config.ARTE.QUADROS_ARMA_NOVA, fps, repetir)
	if sf == null:
		return null
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.scale = Vector2.ONE * escala
	if tingir and not CFG.ARTE_COR_FIXA.has(id):
		anim.modulate = cor_arma()
	return anim
