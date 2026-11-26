class_name VisualResiduo
extends Node2D
## Só a APARÊNCIA do resíduo no COMBATE (nó filho "Visual" de residuo.tscn). Nenhuma regra aqui.
## Ordem de preferência da arte (ver escolher_arte e config/arte.gd):
##   1. monstrinho PixelLab: monstros_pixellab/<id>_<direcao>.png, parado, animado POR CÓDIGO
##      (quique no ritmo do passo, squash & stretch, gingado) e virado pela velocidade.
##      Se houver <id>_andar_<sul|leste|norte|oeste>_frames.png (grade 2x2 de 40 px), aquela
##      direção usa os QUADROS REAIS do andar e o movimento por código fica suave (fração
##      JUICE.FATOR_POSE_COM_QUADROS_MONSTRO). Oeste sem arquivo = leste espelhado.
##   2. monstrinho antigo por script: monstros/<id>_monstro_anim.png (4 quadros)
##   3. o OBJETO: <id>_anim.png (2 quadros) ou <id>.png
##   4. desenho provisório por código (_desenhar_provisorio)
## Assim a arte entra só colocando o PNG na pasta, sem mexer em código.
## A triagem e o álbum NÃO usam este script: lá aparece sempre o objeto real
## (TelaTriagem.textura_item), porque é ali que o jogador aprende a reconhecer o material.

const ARTE = preload("res://scripts/config/arte.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const SUFIXO_ANIM := "_anim"
const QUADROS_ANIM: int = 2
## Altura da arte do brilho dourado (48 px), para calcular a escala inteira
const ARTE_TAMANHO_BRILHO: int = 48
## Lado do quadro PixelLab (px de arte); o centro do quadro fica no centro do corpo
const LADO_PIXELLAB_PX: float = 40.0

var _usa_provisorio: bool = true
var _sprite: Node2D = null
var _dourado: bool = false
var _brilho: Node2D = null
var _faiscas: Node2D = null
## Tipo de arte escolhido ("pixellab", "monstro_antigo", "objeto_anim", "objeto", "provisorio")
var tipo_arte: String = "provisorio"
## Modo PixelLab: pivô nos pés (o squash não faz flutuar) e as 4 texturas de direção
var _pivo: Node2D = null
var _texturas_direcao: Array = []
var direcao: int = ARTE.Direcao.SUL
var _tempo: float = 0.0
var _fase: float = 0.0
var _ritmo: float = 1.0
## Quadros reais de andar: origem por direção ({"dir", "espelhar"} ou {} = sem quadros)
var _origem_andar: Array = []
## Há quadros reais na direção atual? (deixa o quique por código suave)
var andar_desenhado: bool = false
## Montou o AnimatedSprite2D do andar real (em alguma direção)
var tem_andar_real: bool = false

## Cache por id: com centenas de monstros na tela, carregar as 4 direções uma vez só
static var _cache_pixellab: Dictionary = {}
## Cache por id dos SpriteFrames do andar real (recortar 300 vezes a mesma grade pesa)
static var _cache_andar: Dictionary = {}


## Decide QUAL arte usar. "existe" decide se um caminho existe (o teste passa um falso;
## no jogo é ResourceLoader.exists, que funciona também no .exe exportado).
static func escolher_arte(id_item: String, existe: Callable = Callable()) -> Dictionary:
	if not existe.is_valid():
		existe = func(c: String) -> bool: return ResourceLoader.exists(c)
	var sul: String = caminho_pixellab(id_item, ARTE.Direcao.SUL)
	if existe.call(sul):
		var caminhos: Array[String] = []
		for d in ARTE.DIRECOES_PIXELLAB.size():
			var c: String = caminho_pixellab(id_item, d)
			# Sem o arquivo de uma direção, usa o de frente (south)
			caminhos.append(c if existe.call(c) else sul)
		return {"tipo": "pixellab", "caminhos": caminhos, "andar": origens_andar(id_item, existe)}
	var antigo: String = ARTE.PASTA_MONSTROS_ANTIGOS + id_item + ARTE.SUFIXO_MONSTRO_ANTIGO + ".png"
	if existe.call(antigo):
		return {"tipo": "monstro_antigo", "caminho": antigo}
	var anim: String = ARTE.PASTA_RESIDUOS + id_item + SUFIXO_ANIM + ".png"
	if existe.call(anim):
		return {"tipo": "objeto_anim", "caminho": anim}
	var parado: String = ARTE.PASTA_RESIDUOS + id_item + ".png"
	if existe.call(parado):
		return {"tipo": "objeto", "caminho": parado}
	return {"tipo": "provisorio"}


static func caminho_pixellab(id_item: String, dir: int) -> String:
	return ARTE.PASTA_MONSTROS_PIXELLAB + id_item + "_" + ARTE.DIRECOES_PIXELLAB[dir] + ".png"


static func caminho_andar(id_item: String, dir: int) -> String:
	return ARTE.PASTA_MONSTROS_PIXELLAB + id_item + "_andar_" + ARTE.NOMES_ANDAR_PIXELLAB[dir] + "_frames.png"


## Função pura (testada): de onde vem o andar real de cada direção (na ordem de
## ARTE.Direcao). Reaproveita a regra do gari (VisualJogador.origem_andar): oeste e leste
## se espelham; sul e norte nunca (frente e costas são desenhos diferentes).
static func origens_andar(id_item: String, existe: Callable) -> Array:
	var tem: Array = []
	for d in ARTE.NOMES_ANDAR_PIXELLAB.size():
		tem.append(bool(existe.call(caminho_andar(id_item, d))))
	var lista: Array = []
	for d in ARTE.NOMES_ANDAR_PIXELLAB.size():
		lista.append(VisualJogador.origem_andar(d, tem))
	return lista


func montar(id_item: String) -> void:
	var arte: Dictionary = escolher_arte(id_item)
	tipo_arte = str(arte["tipo"])
	match tipo_arte:
		"pixellab":
			_criar_pixellab(_texturas_pixellab(id_item, arte["caminhos"]))
			var origens: Array = arte.get("andar", [])
			if origens.any(func(o: Dictionary) -> bool: return not o.is_empty()):
				_usar_andar_real(_quadros_andar(id_item, origens, _texturas_direcao), origens)
		"monstro_antigo":
			_criar_animado(load(arte["caminho"]), arte["caminho"], ARTE.QUADROS_MONSTRO_ANTIGO)
		"objeto_anim":
			_criar_animado(load(arte["caminho"]), arte["caminho"])
		"objeto":
			_criar_parado(load(arte["caminho"]))
		_:
			_usa_provisorio = true
			queue_redraw()
	# Só o monstrinho PixelLab anima por código; os outros nem entram no passo da física
	set_physics_process(_pivo != null)


## Folha de quadros própria (ex.: sacolinha do Sacolão). Sem o arquivo, usa a arte do id.
func montar_folha(caminho: String, qtd_quadros: int, id_reserva: String) -> void:
	if not ResourceLoader.exists(caminho):
		montar(id_reserva)
		return
	tipo_arte = "folha"
	_criar_animado(load(caminho), caminho, qtd_quadros)
	set_physics_process(false)


static func _texturas_pixellab(id_item: String, caminhos: Array) -> Array:
	if _cache_pixellab.has(id_item):
		return _cache_pixellab[id_item]
	var lista: Array = []
	for c in caminhos:
		lista.append(load(c))
	_cache_pixellab[id_item] = lista
	return lista


## "texturas": uma por direção, na ordem de ARTE.Direcao (o teste passa texturas em memória).
func _criar_pixellab(texturas: Array) -> void:
	_usa_provisorio = false
	_texturas_direcao = texturas
	_pivo = Node2D.new()
	# Pés na posição certa em relação ao centro do corpo (que é o centro da colisão)
	_pivo.position = Vector2(0.0, (JUICE.PES_MONSTRO_PX - LADO_PIXELLAB_PX * 0.5) * ARTE.ESCALA_ARTE_MUNDO)
	_pivo.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	var sprite := Sprite2D.new()
	sprite.texture = texturas[ARTE.Direcao.SUL]
	sprite.offset = Vector2(0.0, LADO_PIXELLAB_PX * 0.5 - JUICE.PES_MONSTRO_PX)
	_pivo.add_child(sprite)
	add_child(_pivo)
	_sprite = sprite
	# Fase e ritmo aleatórios: a horda não pula toda no mesmo compasso
	_fase = randf() * TAU
	_ritmo = 1.0 + randf_range(-JUICE.VARIACAO_RITMO_MONSTRO, JUICE.VARIACAO_RITMO_MONSTRO)
	queue_redraw()


## SpriteFrames com "andar_<d>" para cada direção (na ordem de ARTE.Direcao): os quadros
## reais da grade ou, sem eles, a pose parada da direção (que o quique por código anima).
static func _quadros_andar(id_item: String, origens: Array, parados: Array) -> SpriteFrames:
	if _cache_andar.has(id_item):
		return _cache_andar[id_item]
	var grades: Dictionary = {}
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for d in ARTE.NOMES_ANDAR_PIXELLAB.size():
		var nome: String = "andar_" + ARTE.NOMES_ANDAR_PIXELLAB[d]
		sf.add_animation(nome)
		sf.set_animation_speed(nome, JUICE.FPS_ANDAR_MONSTRO)
		var o: Dictionary = origens[d]
		if o.is_empty():
			sf.add_frame(nome, parados[d])
			continue
		var de: int = int(o["dir"])
		if not grades.has(de):
			grades[de] = VisualJogador.recortar_grade(ARTE.textura(caminho_andar(id_item, de)), int(LADO_PIXELLAB_PX))
		for q in grades[de]:
			sf.add_frame(nome, q)
	_cache_andar[id_item] = sf
	return sf


## Troca o Sprite2D parado por um AnimatedSprite2D com o andar real (mesmo offset nos pés).
## O teste chama direto, com quadros em memória.
func _usar_andar_real(sf: SpriteFrames, origens: Array) -> void:
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.offset = (_sprite as Sprite2D).offset
	_sprite.queue_free()
	_pivo.add_child(anim)
	_sprite = anim
	_origem_andar = origens
	tem_andar_real = true
	_aplicar_direcao()
	# Fase aleatória: cada monstrinho começa num quadro e num ponto do quadro diferentes
	var n: int = sf.get_frame_count(anim.animation)
	anim.set_frame_and_progress(randi() % maxi(1, n), randf())


## A entidade avisa para onde anda; o sprite vira para a direção dominante.
func olhar_para(velocidade: Vector2) -> void:
	if _pivo == null:
		return
	var nova: int = direcao_com_histerese(velocidade, direcao)
	if nova != direcao:
		direcao = nova
		_aplicar_direcao()


func _aplicar_direcao() -> void:
	if _sprite is AnimatedSprite2D:
		var anim := _sprite as AnimatedSprite2D
		var o: Dictionary = _origem_andar[direcao]
		andar_desenhado = not o.is_empty()
		anim.flip_h = bool(o.get("espelhar", false))
		var quadro: int = anim.frame
		var progresso: float = anim.frame_progress
		anim.play("andar_" + ARTE.NOMES_ANDAR_PIXELLAB[direcao])
		# Mantém o passo ao virar (não volta ao quadro 0 a cada curva)
		anim.set_frame_and_progress(quadro % maxi(1, anim.sprite_frames.get_frame_count(anim.animation)), progresso)
	else:
		(_sprite as Sprite2D).texture = _texturas_direcao[direcao]


## Função pura (testada): só troca de eixo quando o outro eixo domina com folga.
static func direcao_com_histerese(v: Vector2, atual: int) -> int:
	var candidata: int = ARTE.direcao_por_velocidade(v)
	var atual_horizontal: bool = atual == ARTE.Direcao.LESTE or atual == ARTE.Direcao.OESTE
	var nova_horizontal: bool = candidata == ARTE.Direcao.LESTE or candidata == ARTE.Direcao.OESTE
	if atual_horizontal == nova_horizontal:
		return candidata
	var maior: float = maxf(absf(v.x), absf(v.y))
	var menor: float = minf(absf(v.x), absf(v.y))
	if maior < menor * JUICE.HISTERESE_DIRECAO:
		# Perto da diagonal: fica no eixo de antes, mas vira o lado se o sinal mudou
		if atual_horizontal:
			return ARTE.Direcao.LESTE if v.x >= 0.0 else ARTE.Direcao.OESTE
		return ARTE.Direcao.SUL if v.y >= 0.0 else ARTE.Direcao.NORTE
	return candidata


## Animação no passo da FÍSICA: a interpolação de física deixa o movimento liso em
## qualquer monitor e custa menos que a cada quadro desenhado (centenas de monstros).
func _physics_process(delta: float) -> void:
	if _pivo == null:
		return
	_tempo += delta
	_pivo.position.y = (JUICE.PES_MONSTRO_PX - LADO_PIXELLAB_PX * 0.5) * ARTE.ESCALA_ARTE_MUNDO
	var pose: Dictionary = pose_do_passo(_tempo * _ritmo, _fase, JUICE.FATOR_POSE_COM_QUADROS_MONSTRO if andar_desenhado else 1.0)
	_pivo.position.y -= float(pose["altura"]) * ARTE.ESCALA_ARTE_MUNDO
	_pivo.scale = pose["escala"] * ARTE.ESCALA_ARTE_MUNDO
	_pivo.rotation = pose["rotacao"]


## Função pura (testada): pose do monstrinho no instante t.
## Um ciclo de seno = 2 passos. |sen| = altura do pulinho (0 no chão, 1 no alto).
## "forca" < 1 deixa tudo mais suave (com quadros reais de andar).
static func pose_do_passo(t: float, fase: float, forca: float = 1.0) -> Dictionary:
	var angulo: float = PI * JUICE.PASSOS_SEG_MONSTRO * t + fase
	var onda: float = sin(angulo)
	var no_ar: float = absf(onda)
	# no chão (no_ar = 0) achata; no alto (no_ar = 1) estica
	var s: float = JUICE.SQUASH_MONSTRO * forca * (no_ar * 2.0 - 1.0)
	return {
		"altura": no_ar * JUICE.QUIQUE_MONSTRO_PX * forca,
		"escala": Vector2(1.0 - s, 1.0 + s),
		"rotacao": deg_to_rad(JUICE.BALANCO_MONSTRO_GRAUS) * forca * onda,
	}


## Golpe que não destrói: pisca BRANCO e volta.
func piscar_dano() -> void:
	var cor: Color = JUICE.COR_PISCADA_DANO_MONSTRO if _pivo != null else JUICE.COR_PISCADA_DANO
	modulate = cor
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, JUICE.DURACAO_PISCADA_DANO_SEG)


## "Puf" de fumaça no lugar onde o monstro foi destruído. Vai para a "camada" (a mesma
## do resíduo) e não para dentro do resíduo, que some antes da animação acabar.
func soltar_puf(camada: Node) -> void:
	if camada == null:
		return
	var sf: SpriteFrames = ARTE.quadros(ARTE.PUF_ANIM, ARTE.PUF_QUADROS, JUICE.FPS_PUF, false)
	if sf == null:
		return
	var puf := AnimatedSprite2D.new()
	puf.sprite_frames = sf
	puf.scale = Vector2.ONE * ARTE.ESCALA_ARTE_MUNDO
	camada.add_child(puf)
	puf.global_position = global_position
	puf.reset_physics_interpolation() # nasce no lugar, sem "voar" da origem
	puf.animation_finished.connect(puf.queue_free)
	puf.play("default")


func _criar_parado(textura: Texture2D) -> void:
	_usa_provisorio = false
	var sprite := Sprite2D.new()
	sprite.texture = textura
	sprite.scale = Vector2.ONE * _escala_inteira(textura.get_height())
	_sprite = sprite
	add_child(sprite)
	queue_redraw()


## "caminho" vazio = não usa o cache (o teste passa uma textura criada em memória).
func _criar_animado(textura: Texture2D, caminho: String = "", qtd_quadros: int = QUADROS_ANIM) -> void:
	_usa_provisorio = false
	# Cache: com 300 itens na tela, recortar a mesma folha 300 vezes desperdiça memória.
	var quadros: SpriteFrames = null
	if caminho != "":
		quadros = ARTE.quadros(caminho, qtd_quadros, Config.JUICE.FPS_ANIM_RESIDUO)
	if quadros == null:
		quadros = ARTE.recortar(textura, qtd_quadros, Config.JUICE.FPS_ANIM_RESIDUO)
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = quadros
	anim.scale = Vector2.ONE * _escala_inteira(textura.get_height())
	_sprite = anim
	add_child(anim)
	anim.play("default")
	# Começa em quadro aleatório: a horda não "pula" toda no mesmo ritmo
	anim.frame = randi() % qtd_quadros
	queue_redraw()


## ESCOPO §3 item 7: intruso dourado = aura dourada ATRÁS do item + faíscas por cima.
## O item em si não muda de cor: o jogador ainda precisa reconhecer o MATERIAL.
func mostrar_dourado(sim: bool) -> void:
	_dourado = sim
	if sim and _brilho == null:
		_brilho = _anim_efeito(ARTE.BRILHO_DOURADO_ANIM, ARTE.BRILHO_DOURADO_QUADROS)
		if _brilho:
			add_child(_brilho)
			move_child(_brilho, 0) # atrás do sprite do item
			_brilho.scale = Vector2.ONE * Config.JUICE.ESCALA_BRILHO_DOURADO * _escala_inteira(ARTE_TAMANHO_BRILHO)
		_faiscas = _anim_efeito(ARTE.FAISCA_DOURADA_ANIM, ARTE.FAISCA_DOURADA_QUADROS)
		if _faiscas:
			add_child(_faiscas)
			_faiscas.scale = Vector2.ONE * Config.JUICE.ESCALA_SPRITE_ARMA
	for n in [_brilho, _faiscas]:
		if n:
			n.visible = sim
	queue_redraw()


func _anim_efeito(caminho: String, qtd: int) -> AnimatedSprite2D:
	var sf: SpriteFrames = ARTE.quadros(caminho, qtd, Config.JUICE.FPS_BRILHO_DOURADO)
	if sf == null:
		return null
	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = sf
	anim.play("default")
	return anim


## Escala INTEIRA (1x, 2x, 3x...): escala quebrada deixa os pixels com tamanhos diferentes.
func _escala_inteira(altura_px: int) -> float:
	if altura_px <= 0:
		return 1.0
	return maxf(1.0, roundf(Config.JUICE.ALTURA_SPRITE_RESIDUO / altura_px))


func _draw() -> void:
	if _dourado and _brilho == null:
		# Sem o sprite do brilho: aura dourada desenhada (atrás, porque o _draw vem antes dos filhos)
		var c: Color = Config.JUICE.COR_DOURADA
		c.a = Config.JUICE.ALFA_AURA_DOURADA
		draw_circle(Vector2.ZERO, Config.JUICE.RAIO_AURA_DOURADA, c)
		draw_arc(Vector2.ZERO, Config.JUICE.RAIO_AURA_DOURADA, 0.0, TAU, 32, Config.JUICE.COR_DOURADA, Config.JUICE.ESPESSURA_CONTORNO)
	if _usa_provisorio:
		_desenhar_provisorio()


## Arte provisória: forma redonda creme. Cor NEUTRA de propósito: o jogador precisa
## reconhecer pelo objeto/nome, não pela cor do desenho.
func _desenhar_provisorio() -> void:
	var raio: float = Config.JUICE.RAIO_RESIDUO
	var contorno: Color = Config.JUICE.COR_CONTORNO
	draw_circle(Vector2.ZERO, raio, Config.JUICE.COR_RESIDUO)
	draw_arc(Vector2.ZERO, raio, 0.0, TAU, 32, contorno, Config.JUICE.ESPESSURA_CONTORNO)
