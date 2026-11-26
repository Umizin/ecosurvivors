class_name Pet
extends Node2D
## Pet da fauna da lagoa (ESCOPO §5 Etapa 2h). Segue o jogador com atraso e faz UMA coisa:
##   capivara   -> cabeçada lenta no monstrinho mais perto dela
##   garca      -> bica de longe um monstrinho por vez
##   caranguejo -> belisca quem chega perto do jogador
##   tartaruga  -> busca gemas e tampinhas (elas voam até o jogador)
## O golpe vai por Eventos.golpe (origem "pet_<id>"), igual às armas: a Coleta decide o resto.
## Nenhum pet mexe na triagem.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG = preload("res://scripts/config/pets.gd")

enum Estado { SEGUINDO, AGINDO }

var id: String = ""
var jogador: Node2D = null
var estado: Estado = Estado.SEGUINDO
## Monstrinho (capivara) ou gema/tampinha (tartaruga) que o pet está buscando
var alvo: Node2D = null
## Golpes dados e coisas buscadas (os testes conferem)
var golpes: int = 0
var buscados: int = 0
var _recarga: float = 0.0
var _tempo_acao: float = 0.0
var _tempo_som: float = 0.0
## Arte do pet: AnimatedSprite2D (folha antiga) ou Sprite2D (PixelLab parado, animado por código)
var _anim: Node2D = null
## "pixellab", "antigo" ou "provisorio" (os testes conferem a prioridade)
var tipo_arte: String = "provisorio"
## PixelLab: texturas south/east e o pivô que quica (o pet em si não se mexe com a pose)
var _textura_sul: Texture2D = null
var _textura_leste: Texture2D = null
var _pivo: Node2D = null
var _esquerda: bool = false
var _tempo_anim: float = 0.0
var _andando: bool = false
var _bicada_ate: Vector2 = Vector2.ZERO
var _bicada_t: float = 0.0
## Passeio (ESCOPO §5 Etapa 2.5): ponto em volta do jogador (relativo a ele) e quanto falta
## para sortear outro
var passeio: Vector2 = CFG.DESLOCAMENTO_DESCANSO
var _tempo_passeio: float = 0.0
var _rng := RandomNumberGenerator.new()


func configurar(id_pet: String, dono: Node2D) -> void:
	id = id_pet
	jogador = dono
	_rng.randomize()
	if is_instance_valid(dono):
		position = dono.global_position + CFG.DESLOCAMENTO_DESCANSO


func _ready() -> void:
	var arte: Dictionary = escolher_arte(id)
	tipo_arte = str(arte["tipo"])
	match tipo_arte:
		"pixellab":
			_textura_sul = load(str(arte["sul"]))
			_textura_leste = load(str(arte["leste"]))
			_pivo = Node2D.new()
			_pivo.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
			var sprite := Sprite2D.new()
			sprite.texture = _textura_sul
			_pivo.add_child(sprite)
			add_child(_pivo)
			_anim = sprite
		"antigo":
			var anim := AnimatedSprite2D.new()
			anim.sprite_frames = ARTE.quadros(str(arte["caminho"]), ARTE.QUADROS_PET, CFG.FPS_PET)
			anim.scale = Vector2.ONE * CFG.ESCALA_PET
			anim.play("default")
			add_child(anim)
			_anim = anim
	reset_physics_interpolation()


static func caminho_pixellab(id_pet: String, direcao: String) -> String:
	return ARTE.PASTA_PETS_PIXELLAB + id_pet + "_" + direcao + ".png"


## Função pura (testada): PixelLab (south; east, se houver) > folha antiga > provisório.
static func escolher_arte(id_pet: String, existe: Callable = Callable()) -> Dictionary:
	if not existe.is_valid():
		existe = func(c: String) -> bool: return ResourceLoader.exists(c)
	var sul: String = caminho_pixellab(id_pet, "south")
	if existe.call(sul):
		var leste: String = caminho_pixellab(id_pet, "east")
		return {"tipo": "pixellab", "sul": sul, "leste": leste if existe.call(leste) else sul}
	var antigo: String = ARTE.PASTA_PETS + id_pet + "_anim.png"
	if existe.call(antigo):
		return {"tipo": "antigo", "caminho": antigo}
	return {"tipo": "provisorio"}


## Função pura (testada): qual vista usar pelo movimento do passo e para que lado olhava.
## A arte só tem south e east: oeste = east espelhado; parado ou descendo = south; subindo
## não tem vista de costas, então fica de lado (mantém o lado de antes).
static func vista_pet(movimento: Vector2, esquerda_antes: bool) -> Dictionary:
	if movimento.length() < CFG.MOVIMENTO_MIN_PET_PX:
		return {"vista": "south", "esquerda": esquerda_antes}
	var esquerda: bool = esquerda_antes
	if absf(movimento.x) > 0.01:
		esquerda = movimento.x < 0.0
	if movimento.y > absf(movimento.x):
		return {"vista": "south", "esquerda": esquerda}
	return {"vista": "east", "esquerda": esquerda}


## Função pura (testada): pose do pet PixelLab. Andando, pulinho com achatar/esticar;
## parado, respiração lenta. "altura" em px de arte.
static func pose_pet(t: float, andando: bool) -> Dictionary:
	if andando:
		var no_ar: float = absf(sin(PI * CFG.PASSOS_SEG_PET * t))
		var s: float = CFG.SQUASH_PET * (no_ar * 2.0 - 1.0)
		return {"altura": roundf(no_ar * CFG.QUIQUE_PET_PX), "escala": Vector2(1.0 - s, 1.0 + s)}
	var respira: float = CFG.RESPIRA_ESCALA_PET * sin(TAU * t / CFG.RESPIRA_SEG_PET)
	return {"altura": 0.0, "escala": Vector2(1.0, 1.0 + respira)}


## Retrato da loja e da seleção: o south PixelLab recortado no bicho (quadrado e centrado);
## sem ele, o retrato antigo. Assim o retrato é o mesmo bicho que aparece no jogo.
static func retrato(id_pet: String) -> Texture2D:
	var sul: Texture2D = ARTE.textura(caminho_pixellab(id_pet, "south"))
	if sul == null:
		return ARTE.textura(ARTE.PASTA_PETS + id_pet + "_retrato.png")
	var corte := AtlasTexture.new()
	corte.atlas = sul
	corte.region = regiao_quadrada(sul.get_image().get_used_rect(), sul.get_size())
	return corte


## Função pura (testada): quadrado em volta da parte usada, centrado e dentro do canvas.
static func regiao_quadrada(usado: Rect2i, canvas: Vector2) -> Rect2:
	var lado: float = minf(maxf(usado.size.x, usado.size.y), minf(canvas.x, canvas.y))
	var centro: Vector2 = Vector2(usado.position) + Vector2(usado.size) * 0.5
	var canto: Vector2 = (centro - Vector2.ONE * lado * 0.5).round()
	canto = canto.clamp(Vector2.ZERO, canvas - Vector2.ONE * lado)
	return Rect2(canto, Vector2.ONE * lado)


## Escala inteira do retrato para caber em CFG.LADO_RETRATO_PET_PX (nítido na tela).
static func escala_retrato(tex: Texture2D) -> float:
	if tex == null:
		return CFG.ESCALA_RETRATO_PET
	return maxf(1.0, floorf(CFG.LADO_RETRATO_PET_PX / maxf(tex.get_width(), tex.get_height())))


func _physics_process(delta: float) -> void:
	var coletaveis: Array = []
	if id == "tartaruga":
		coletaveis = get_tree().get_nodes_in_group(ARTE.GRUPO_COLETAVEIS_CHAO)
	var antes: Vector2 = global_position
	avancar(delta, get_tree().get_nodes_in_group("residuos"), coletaveis)
	_animar_pixellab(delta, global_position - antes)


## Troca a vista (south/east, com flip) e aplica o quique no pivô.
func _animar_pixellab(delta: float, movimento: Vector2) -> void:
	if _pivo == null:
		return
	var vista: Dictionary = vista_pet(movimento, _esquerda)
	_esquerda = bool(vista["esquerda"])
	var sprite := _anim as Sprite2D
	sprite.texture = _textura_sul if vista["vista"] == "south" else _textura_leste
	sprite.flip_h = _esquerda
	var andando: bool = movimento.length() >= CFG.MOVIMENTO_MIN_PET_PX
	if andando != _andando:
		_andando = andando
		_tempo_anim = 0.0 # recomeça o ciclo no chão, sem salto
	_tempo_anim += delta
	var pose: Dictionary = pose_pet(_tempo_anim, _andando)
	_pivo.position.y = -float(pose["altura"]) * ARTE.ESCALA_ARTE_MUNDO
	_pivo.scale = pose["escala"] * ARTE.ESCALA_ARTE_MUNDO


## Um passo do pet (os testes chamam direto).
func avancar(delta: float, residuos: Array, coletaveis: Array) -> void:
	if not is_instance_valid(jogador):
		return
	_recarga = maxf(0.0, _recarga - delta)
	_tempo_som = maxf(0.0, _tempo_som - delta)
	_bicada_t = maxf(0.0, _bicada_t - delta)
	match id:
		"capivara": _capivara(delta, residuos)
		"garca": _garca(delta, residuos)
		"caranguejo": _caranguejo(delta, residuos)
		"tartaruga": _tartaruga(delta, coletaveis)
		_: _seguir(delta)
	queue_redraw()


# --- Comportamentos ---

func _capivara(delta: float, residuos: Array) -> void:
	if estado == Estado.SEGUINDO:
		_seguir(delta)
		if _recarga <= 0.0:
			var perto := ArmaBase.mais_proximos(global_position, residuos, CFG.CAPIVARA_ALCANCE, 1)
			if not perto.is_empty():
				_comecar_acao(perto[0])
		return
	if _alvo_perdido():
		_parar_acao(CFG.CAPIVARA_INTERVALO_SEG)
		return
	if _andar_ate(alvo.global_position, CFG.CAPIVARA_VELOCIDADE, delta):
		_golpear(alvo as Residuo)
		_parar_acao(CFG.CAPIVARA_INTERVALO_SEG)


func _garca(delta: float, residuos: Array) -> void:
	_seguir(delta)
	if _recarga > 0.0:
		return
	var perto := ArmaBase.mais_proximos(global_position, residuos, CFG.GARCA_ALCANCE, 1)
	if perto.is_empty():
		return
	_recarga = CFG.GARCA_INTERVALO_SEG
	_bicada_ate = perto[0].global_position
	_bicada_t = CFG.GARCA_DURACAO_BICADA_SEG
	_golpear(perto[0])


func _caranguejo(delta: float, residuos: Array) -> void:
	_seguir(delta)
	if _recarga > 0.0:
		return
	var perto := ArmaBase.mais_proximos(jogador.global_position, residuos, CFG.CARANGUEJO_RAIO, 1)
	if perto.is_empty():
		return
	_recarga = CFG.CARANGUEJO_INTERVALO_SEG
	_golpear(perto[0])


func _tartaruga(delta: float, coletaveis: Array) -> void:
	if estado == Estado.SEGUINDO:
		_seguir(delta)
		var achado: Node2D = mais_proximo_no_chao(jogador.global_position, coletaveis, CFG.TARTARUGA_ALCANCE)
		if achado:
			_comecar_acao(achado)
		return
	if _alvo_perdido() or bool(alvo.get("atraida")):
		_parar_acao(0.0)
		return
	if _andar_ate(alvo.global_position, CFG.TARTARUGA_VELOCIDADE, delta):
		# Pegou: a gema/tampinha voa até o jogador (o sistema Gemas faz o resto)
		alvo.set("atraida", true)
		buscados += 1
		_tocar_som()
		_parar_acao(0.0)


## Função pura (testada): gema/tampinha ainda no chão (não atraída) mais perto da origem.
static func mais_proximo_no_chao(origem: Vector2, coletaveis: Array, alcance: float) -> Node2D:
	var melhor: Node2D = null
	var melhor_d2: float = alcance * alcance
	for c in coletaveis:
		var n := c as Node2D
		if n == null or not is_instance_valid(n) or n.is_queued_for_deletion() or bool(n.get("atraida")):
			continue
		var d2: float = origem.distance_squared_to(n.global_position)
		if d2 <= melhor_d2:
			melhor_d2 = d2
			melhor = n
	return melhor


# --- Movimento e ações ---

## Segue SOLTO (ESCOPO §5 Etapa 2.5): passeia até o ponto em volta do jogador; longe demais,
## corre de volta; nunca entra no espaço pessoal do jogador.
func _seguir(delta: float) -> void:
	var centro: Vector2 = jogador.global_position
	var antes: Vector2 = global_position
	_tempo_passeio -= delta
	var destino: Vector2 = centro + passeio
	var vel: float = velocidade_seguir(global_position.distance_to(centro))
	global_position = global_position.move_toward(destino, vel * delta)
	global_position = fora_do_espaco_pessoal(global_position, centro)
	# Chegou ao ponto: fica ali (parado, respirando) até o tempo do passeio acabar
	if _tempo_passeio <= 0.0:
		passeio = novo_passeio(passeio, _rng)
		_tempo_passeio = _rng.randf_range(CFG.PASSEIO_TEMPO_MIN_SEG, CFG.PASSEIO_TEMPO_MAX_SEG)
	_virar(global_position - antes)


## Função pura (testada): velocidade pela distância ao jogador. Dentro do anel, passeia
## devagar; entre a folga máxima e DISTANCIA_VOLTAR acelera aos poucos até a de voltar (sem
## tranco: com o jogador andando, o pet acha uma distância em que acompanha o passo dele).
static func velocidade_seguir(distancia: float) -> float:
	var t: float = clampf((distancia - CFG.FOLGA_MAX) / (CFG.DISTANCIA_VOLTAR - CFG.FOLGA_MAX), 0.0, 1.0)
	return lerpf(CFG.VELOCIDADE_PASSEIO, CFG.VELOCIDADE_VOLTAR, t)


## Função pura (testada): ponto de passeio novo, no anel [FOLGA_MIN, FOLGA_MAX] em volta do
## jogador e a no máximo PASSEIO_ANGULO_MAX_RAD do atual (dá a volta, não cruza o jogador).
static func novo_passeio(atual: Vector2, rng: RandomNumberGenerator) -> Vector2:
	var angulo: float = atual.angle() + rng.randf_range(-CFG.PASSEIO_ANGULO_MAX_RAD, CFG.PASSEIO_ANGULO_MAX_RAD)
	return Vector2.from_angle(angulo) * rng.randf_range(CFG.FOLGA_MIN, CFG.FOLGA_MAX)


## Função pura (testada): se o ponto caiu no espaço pessoal do jogador, empurra para a borda.
static func fora_do_espaco_pessoal(ponto: Vector2, centro: Vector2) -> Vector2:
	var rel: Vector2 = ponto - centro
	if rel.length() >= CFG.RAIO_PESSOAL:
		return ponto
	var dir: Vector2 = rel.normalized() if rel != Vector2.ZERO else Vector2.LEFT
	return centro + dir * CFG.RAIO_PESSOAL


## Anda até o ponto; true quando encostou.
func _andar_ate(ponto: Vector2, velocidade: float, delta: float) -> bool:
	_tempo_acao += delta
	var passo: float = velocidade * delta
	if global_position.distance_to(ponto) <= maxf(passo, CFG.DISTANCIA_ENCOSTAR):
		return true
	var dir: Vector2 = global_position.direction_to(ponto)
	global_position += dir * passo
	_virar(dir)
	return false


func _comecar_acao(novo_alvo: Node2D) -> void:
	estado = Estado.AGINDO
	alvo = novo_alvo
	_tempo_acao = 0.0


func _parar_acao(recarga: float) -> void:
	estado = Estado.SEGUINDO
	alvo = null
	_recarga = recarga


func _alvo_perdido() -> bool:
	if not is_instance_valid(alvo) or alvo.is_queued_for_deletion() or _tempo_acao > CFG.TEMPO_MAX_ACAO_SEG:
		return true
	var r := alvo as Residuo
	return r != null and not r.pode_ser_coletado()


func _golpear(r: Residuo) -> void:
	if r == null or not r.pode_ser_coletado():
		return
	golpes += 1
	Eventos.golpe.emit(r, "pet_" + id, CFG.DANO_PET)
	_tocar_som()


func _tocar_som() -> void:
	if _tempo_som > 0.0:
		return
	_tempo_som = CFG.INTERVALO_MIN_SOM_SEG
	Audio.tocar("pet")


## A arte olha para a direita: andando para a esquerda, espelha.
func _virar(movimento: Vector2) -> void:
	if _anim != null and absf(movimento.x) > 0.01:
		_esquerda = movimento.x < 0.0
		var anim := _anim as AnimatedSprite2D
		if anim:
			anim.flip_h = _esquerda



## Bicada da garça: um traço rápido até o alvo. Sem a arte, um círculo marca o pet.
func _draw() -> void:
	if _bicada_t > 0.0:
		draw_line(Vector2.ZERO, to_local(_bicada_ate), CFG.COR_BICADA, Config.JUICE.ESPESSURA_CONTORNO)
	if _anim == null:
		draw_circle(Vector2.ZERO, CFG.DISTANCIA_ENCOSTAR * 0.5, CFG.COR_BICADA)
