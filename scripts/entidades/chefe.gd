class_name Chefe
extends Residuo
## Chefe com tempo (ESCOPO §5 Etapa 2i): Sacolão, Pneu Rolante e Ilha de Lixo.
## Herda de Residuo de propósito: assim TODAS as armas já miram e golpeiam o chefe (grupo
## "residuos") e o golpe passa pela mesma Coleta, sem código novo em cada arma.
## Aqui fica só o movimento, a animação e a aparência. Quem decide o tempo de 60 s, o
## "afundou" e a recompensa é scripts/sistemas/chefes.gd; quem decide a derrota é a Coleta.
## Habilidades (2026-11-25): o chefe decide QUANDO usar (recarga em config/chefes.gd) e cria
## as áreas telegrafadas (scripts/entidades/perigo.gd), que avisam antes e medem quem foi
## atingido. Sacolão: vento + embrulho. Pneu: investida + óleo + quique. Ilha: invocação +
## chuva de lixo + maré suja.

const CFG_CHEFES = preload("res://scripts/config/chefes.gd")
const ARTE_CFG = preload("res://scripts/config/arte.gd")

enum ModoPneu { MIRANDO, ROLANDO, TONTO, SALTANDO }

var id_chefe: String = ""
var raio: float = 0.0
## AnimatedSprite2D (folha antiga) ou Sprite2D (PixelLab, imagem única animada por código)
var _sprite: Node2D = null
## "pixellab", "antigo" ou "provisorio" (círculo): os testes conferem a prioridade
var tipo_arte: String = "provisorio"
## Pivô da arte PixelLab: o código mexe nele (flutuar, girar, tremer) e não no chefe,
## que é quem tem a colisão e a posição de verdade
var _pivo: Node2D = null
var _escala_pivo: float = 1.0
var _tempo_anim: float = 0.0
var _desde_encostar: float = 0.0
## Pneu Rolante: estado da carga e direção travada no aviso
var modo_pneu: ModoPneu = ModoPneu.MIRANDO
var _tempo_modo: float = 0.0
var _direcao_carga: Vector2 = Vector2.RIGHT
var _rolado: float = 0.0
## Ilha de Lixo: tempo até a próxima onda de monstrinhos
var _tempo_invocacao: float = 0.0
## Habilidades: recarga que falta de cada uma (s) e a espera mínima até a próxima qualquer
var recargas: Dictionary = {}
var espera_habilidade: float = 0.0
## Última habilidade usada (os testes e o bot conferem)
var ultima_habilidade: String = ""
var rng := RandomNumberGenerator.new()
## Pneu: esta investida deixa rastro de óleo? (decidido no início da mira)
var carga_com_oleo: bool = false
var _rolado_desde_poca: float = 0.0
## Pneu saltando: de onde saiu e onde vai cair
var _salto_inicio: Vector2 = Vector2.ZERO
var alvo_salto: Vector2 = Vector2.ZERO
## Quadros reais (PixelLab idle/ataque): o AnimatedSprite2D e se ele existe
var _anim_real: AnimatedSprite2D = null
var tem_quadros_reais: bool = false


## Monta o nó com os filhos que Residuo espera ($Forma e $Visual), sem precisar de cena.
static func criar(id: String, vida: int, alvo_seguir: Node2D) -> Chefe:
	var c := Chefe.new()
	var forma := CollisionShape2D.new()
	forma.name = "Forma"
	c.add_child(forma)
	var visual := VisualResiduo.new()
	visual.name = "Visual"
	visual.visible = false # o chefe usa o próprio sprite (o Visual só existe para o Residuo)
	c.add_child(visual)
	var cfg: Dictionary = CFG_CHEFES.CHEFES[id]
	c.id_chefe = id
	c.raio = float(cfg["raio"])
	c.configurar({"id": id, "nome": cfg["nome"]}, float(cfg["velocidade"]), alvo_seguir, vida)
	return c


func _ready() -> void:
	add_to_group("residuos") # as armas miram no chefe como em qualquer monstrinho
	add_to_group("chefes")
	add_to_group("alvo_seta") # seta na borda da tela (scripts/ui/indicador_borda.gd)
	set_meta("cor_seta", CFG_CHEFES.COR_SETA_CHEFE)
	collision_layer = Config.FISICA.CAMADA_RESIDUO
	collision_mask = 0 # o encostar no jogador é por distância (com intervalo)
	var circulo := CircleShape2D.new()
	circulo.radius = raio
	forma.shape = circulo
	_montar_sprite()
	_tempo_invocacao = CFG_CHEFES.INTERVALO_INVOCACAO_SEG
	espera_habilidade = CFG_CHEFES.ESPERA_PRIMEIRA_HABILIDADE_SEG
	for h in CFG_CHEFES.HABILIDADES.get(id_chefe, []):
		recargas[h] = 0.0
	reset_physics_interpolation()


## Caminho da arte PixelLab do chefe (imagem única).
static func caminho_pixellab(id: String) -> String:
	return ARTE_CFG.PASTA_CHEFES_PIXELLAB + id + ".png"


## Quadros reais do PixelLab: "idle" ou "ataque" (tira horizontal de quadros quadrados).
static func caminho_quadros(id: String, animacao: String) -> String:
	return ARTE_CFG.PASTA_CHEFES_PIXELLAB + id + "_" + animacao + "_frames.png"


## Função pura (testada): qual arte usar. PixelLab > folha antiga > círculo provisório.
## "existe" é ResourceLoader.exists no jogo; o teste passa um falso. No PixelLab, "idle" e
## "ataque" trazem o caminho dos quadros reais quando existem ("" = anima por código).
static func escolher_arte(id: String, existe: Callable = Callable()) -> Dictionary:
	if not existe.is_valid():
		existe = func(c: String) -> bool: return ResourceLoader.exists(c)
	if existe.call(caminho_pixellab(id)):
		var arte: Dictionary = {"tipo": "pixellab", "caminho": caminho_pixellab(id), "idle": "", "ataque": ""}
		for a in ["idle", "ataque"]:
			if existe.call(caminho_quadros(id, a)):
				arte[a] = caminho_quadros(id, a)
		return arte
	var antigo: String = str(CFG_CHEFES.CHEFES[id]["arte"])
	if existe.call(antigo):
		return {"tipo": "antigo", "caminho": antigo}
	return {"tipo": "provisorio"}


func _montar_sprite() -> void:
	var cfg: Dictionary = CFG_CHEFES.CHEFES[id_chefe]
	var arte: Dictionary = escolher_arte(id_chefe)
	tipo_arte = str(arte["tipo"])
	match tipo_arte:
		"pixellab":
			_pivo = Node2D.new()
			_escala_pivo = float(cfg["escala_pixellab"])
			_pivo.scale = Vector2.ONE * _escala_pivo
			add_child(_pivo)
			var sf: SpriteFrames = quadros_reais(str(arte["idle"]), str(arte["ataque"]))
			if sf:
				_usar_quadros_reais(sf)
			else:
				var sprite := Sprite2D.new()
				sprite.texture = load(str(arte["caminho"]))
				_pivo.add_child(sprite)
				_sprite = sprite
		"antigo":
			var anim := AnimatedSprite2D.new()
			anim.sprite_frames = ARTE_CFG.quadros(str(arte["caminho"]), int(cfg["quadros"]), CFG_CHEFES.FPS_CHEFE)
			anim.scale = Vector2.ONE * ARTE_CFG.ESCALA_ARTE_MUNDO
			add_child(anim)
			anim.play("default")
			_sprite = anim
		_:
			queue_redraw() # sem arte: círculo desenhado em _draw


## SpriteFrames com "idle" (loop) e, se houver, "ataque" (uma vez). null = sem quadros.
## Tira horizontal: nº de quadros = largura / altura (quadros quadrados).
static func quadros_reais(caminho_idle: String, caminho_ataque: String) -> SpriteFrames:
	var idle: Texture2D = ARTE_CFG.textura(caminho_idle) if caminho_idle != "" else null
	if idle == null:
		return null
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_adicionar_tira(sf, "idle", idle, CFG_CHEFES.FPS_IDLE_CHEFE, true)
	var ataque: Texture2D = ARTE_CFG.textura(caminho_ataque) if caminho_ataque != "" else null
	if ataque:
		_adicionar_tira(sf, "ataque", ataque, CFG_CHEFES.FPS_ATAQUE_CHEFE, false)
	return sf


static func _adicionar_tira(sf: SpriteFrames, nome: String, tex: Texture2D, fps: float, repetir: bool) -> void:
	sf.add_animation(nome)
	sf.set_animation_speed(nome, fps)
	sf.set_animation_loop(nome, repetir)
	var lado: int = tex.get_height()
	@warning_ignore("integer_division")
	var n: int = maxi(1, tex.get_width() / lado)
	for i in n:
		var r := AtlasTexture.new()
		r.atlas = tex
		r.region = Rect2(i * lado, 0, lado, lado)
		sf.add_frame(nome, r)


## Monta o AnimatedSprite2D dos quadros reais dentro do pivô (o teste passa quadros em memória).
func _usar_quadros_reais(sf: SpriteFrames) -> void:
	_anim_real = AnimatedSprite2D.new()
	_anim_real.sprite_frames = sf
	_pivo.add_child(_anim_real)
	_sprite = _anim_real
	tem_quadros_reais = true
	_anim_real.animation_finished.connect(func() -> void: _anim_real.play("idle"))
	_anim_real.play("idle")
	# Fase aleatória: o idle não começa sempre no mesmo quadro
	_anim_real.set_frame_and_progress(randi() % sf.get_frame_count("idle"), randf())


## Ao usar uma habilidade: toca o "ataque" uma vez e volta ao idle (animation_finished).
func tocar_ataque() -> void:
	if _anim_real and _anim_real.sprite_frames.has_animation("ataque"):
		_anim_real.play("ataque")


# --- Golpes (chamados pela Coleta) ---

func receber_dano(dano: int) -> bool:
	resistencia = maxi(0, resistencia - dano)
	Eventos.chefe_vida_mudou.emit(resistencia, resistencia_inicial)
	if resistencia > 0 and _sprite:
		_sprite.modulate = CFG_CHEFES.COR_PISCADA_CHEFE
		create_tween().tween_property(_sprite, "modulate", Color.WHITE, CFG_CHEFES.DURACAO_PISCADA_CHEFE_SEG)
	return resistencia <= 0


## Derrotado: estoura (o puf e a chuva de gemas vêm do sistema Chefes e dos Efeitos).
func recolher() -> void:
	_sair()
	visual.soltar_puf(get_parent())
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ONE * CFG_CHEFES.ESCALA_ESTOURO_CHEFE, CFG_CHEFES.DURACAO_DERROTA_CHEFE_SEG)
	tween.tween_property(self, "modulate:a", 0.0, CFG_CHEFES.DURACAO_DERROTA_CHEFE_SEG)
	tween.chain().tween_callback(queue_free)


## O tempo acabou: afunda (achata, escurece e some). A Poluição é somada pela Partida.
func afundar() -> void:
	_sair()
	var d: float = CFG_CHEFES.DURACAO_AFUNDAR_CHEFE_SEG
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale:y", CFG_CHEFES.ESCALA_Y_AFUNDADO, d)
	tween.tween_property(self, "modulate", CFG_CHEFES.COR_AFUNDADO, d)
	tween.chain().tween_callback(queue_free)


func _sair() -> void:
	estado = Estado.SAINDO
	for g in ["residuos", "chefes", "alvo_seta"]:
		remove_from_group(g)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)


# --- Movimento ---

func _physics_process(delta: float) -> void:
	if estado == Estado.SAINDO or not is_instance_valid(alvo):
		return
	tempo_vivo += delta
	_animar_pixellab(delta)
	_contar_recargas(delta)
	match id_chefe:
		"pneu_rolante":
			_mover_pneu(delta)
		"ilha_de_lixo":
			_andar_ate_alvo(delta)
			_invocar(delta)
			_tentar_habilidade()
		_:
			_andar_ate_alvo(delta)
			_tentar_habilidade()
	if modo_pneu != ModoPneu.SALTANDO:
		_conferir_encostar(delta) # no ar, o pneu não encosta em ninguém


## Arte PixelLab parada ganha vida por código (a folha antiga já vem animada).
func _animar_pixellab(delta: float) -> void:
	if _pivo == null:
		return
	_tempo_anim += delta
	var pose: Dictionary = pose_chefe(id_chefe, _tempo_anim, modo_pneu == ModoPneu.ROLANDO)
	# Com quadros reais o movimento por código fica só numa fração (não soma dois movimentos)
	var f: float = CFG_CHEFES.FATOR_POSE_COM_QUADROS if tem_quadros_reais else 1.0
	# Deslocamentos em px de ARTE: vezes a escala do pivô, para cair em pixel inteiro
	_pivo.position = (pose["deslocamento"] * f).round() * _escala_pivo
	_pivo.position.y -= roundf(altura_salto()) * _escala_pivo
	_pivo.scale = (Vector2.ONE + (pose["escala"] - Vector2.ONE) * f) * _escala_pivo
	if pose.has("rotacao"):
		_pivo.rotation = pose["rotacao"] * f


## Função pura (testada): pose do chefe no instante t (deslocamento em px de arte, escala
## relativa e, quando muda, rotação). O giro do pneu rolando fica em _mover_pneu (depende do
## sentido da carga), então aqui ele só treme quando está parado.
static func pose_chefe(id: String, t: float, rolando: bool) -> Dictionary:
	match id:
		"sacolao":
			var flutua: float = sin(TAU * t / CFG_CHEFES.SACOLAO_FLUTUA_SEG)
			var infla: float = CFG_CHEFES.SACOLAO_INFLA * (0.5 + 0.5 * sin(TAU * t / CFG_CHEFES.SACOLAO_INFLA_SEG))
			return {"deslocamento": Vector2(0.0, roundf(flutua * CFG_CHEFES.SACOLAO_FLUTUA_PX)),
				"escala": Vector2(1.0 + infla, 1.0 + infla),
				"rotacao": deg_to_rad(CFG_CHEFES.SACOLAO_BALANCO_GRAUS) * cos(TAU * t / CFG_CHEFES.SACOLAO_FLUTUA_SEG)}
		"pneu_rolante":
			# Parado: treme de um lado para o outro (onda quadrada: 1 px para cada lado)
			var lado: float = 0.0 if rolando else signf(sin(TAU * CFG_CHEFES.PNEU_TREME_HZ * t))
			return {"deslocamento": Vector2(lado * CFG_CHEFES.PNEU_TREME_PX, 0.0), "escala": Vector2.ONE}
		"ilha_de_lixo":
			var boia: float = sin(TAU * t / CFG_CHEFES.ILHA_BOIA_SEG)
			var pulso: float = CFG_CHEFES.ILHA_PULSO * sin(TAU * t / CFG_CHEFES.ILHA_PULSO_SEG)
			return {"deslocamento": Vector2(0.0, roundf(boia * CFG_CHEFES.ILHA_BOIA_PX)),
				"escala": Vector2(1.0 + pulso, 1.0 + pulso)}
	return {"deslocamento": Vector2.ZERO, "escala": Vector2.ONE}


func _andar_ate_alvo(delta: float) -> void:
	global_position += global_position.direction_to(alvo.global_position) * velocidade * delta


## Pneu: mira no jogador (linha de aviso no chão), rola reto, fica tonto, repete.
## Ele é atacável o tempo todo, mas só fica PERTO do jogador quando passa rolando e
## quando para tonto depois da carga.
func _mover_pneu(delta: float) -> void:
	_tempo_modo += delta
	match modo_pneu:
		ModoPneu.MIRANDO:
			_direcao_carga = global_position.direction_to(alvo.global_position)
			if _tempo_modo >= CFG_CHEFES.AVISO_CARGA_SEG:
				_mudar_pneu(ModoPneu.ROLANDO)
		ModoPneu.ROLANDO:
			var passo: float = CFG_CHEFES.VELOCIDADE_CARGA * delta
			global_position += _direcao_carga * passo
			_rolado += passo
			_soltar_oleo(passo)
			# Gira rolando (no pivô da arte PixelLab ou na folha antiga); para quando para
			var giro: Node2D = _pivo if _pivo else _sprite
			if giro:
				giro.rotation += CFG_CHEFES.GIRO_PNEU * delta * signf(_direcao_carga.x + 0.01)
			if _rolado >= CFG_CHEFES.DISTANCIA_CARGA or not _dentro_da_arena():
				global_position = Ondas._dentro_da_areia(global_position)
				_mudar_pneu(ModoPneu.TONTO)
		ModoPneu.TONTO:
			if _tempo_modo >= CFG_CHEFES.PAUSA_ENTRE_CARGAS_SEG:
				_decidir_proxima_carga()
		ModoPneu.SALTANDO:
			_saltar()
	queue_redraw()


## Fim da tontura: a próxima ação do pneu é o quique, uma investida com óleo ou a normal.
func _decidir_proxima_carga() -> void:
	var h: String = proxima_habilidade()
	if h == "quique":
		usar_habilidade(h)
		return
	carga_com_oleo = h == "oleo"
	if carga_com_oleo:
		usar_habilidade(h)
	_mudar_pneu(ModoPneu.MIRANDO)


## Investida com óleo: uma poça a cada OLEO_DISTANCIA_ENTRE_POCAS rolados.
func _soltar_oleo(passo: float) -> void:
	if not carga_com_oleo:
		return
	_rolado_desde_poca += passo
	if _rolado_desde_poca >= CFG_CHEFES.OLEO_DISTANCIA_ENTRE_POCAS:
		_rolado_desde_poca = 0.0
		var poca := Perigo.circulo("oleo", CFG_CHEFES.OLEO_RAIO, 0.0, CFG_CHEFES.OLEO_POCA_SEG, alvo)
		_colocar_perigo(poca, global_position, true)


## Quique: sobe, anda em arco até o ponto marcado e cai junto com o fim do aviso (o Perigo
## do impacto foi criado no mesmo instante, com o mesmo tempo de aviso).
func _saltar() -> void:
	var d: float = float(CFG_CHEFES.AVISO_HABILIDADE_SEG["quique"])
	var p: float = clampf(_tempo_modo / d, 0.0, 1.0)
	global_position = _salto_inicio.lerp(alvo_salto, p)
	if _pivo == null and _sprite:
		_sprite.position.y = -altura_salto() * ARTE_CFG.ESCALA_ARTE_MUNDO # folha antiga
	if p >= 1.0:
		_mudar_pneu(ModoPneu.TONTO)


## Altura do salto agora (px de arte): meia senoide durante o quique, 0 fora dele.
func altura_salto() -> float:
	if modo_pneu != ModoPneu.SALTANDO:
		return 0.0
	var d: float = float(CFG_CHEFES.AVISO_HABILIDADE_SEG["quique"])
	return sin(PI * clampf(_tempo_modo / d, 0.0, 1.0)) * CFG_CHEFES.QUIQUE_ALTURA_PX


func _mudar_pneu(novo: ModoPneu) -> void:
	if modo_pneu == ModoPneu.ROLANDO:
		carga_com_oleo = false # o óleo é só da investida anunciada
	modo_pneu = novo
	_tempo_modo = 0.0
	_rolado = 0.0
	_rolado_desde_poca = 0.0


func _dentro_da_arena() -> bool:
	return Config.ARENA.e_jogavel(global_position)


## Ilha de Lixo: a cada intervalo, uma onda de monstrinhos em volta dela (Ondas cria).
func _invocar(delta: float) -> void:
	_tempo_invocacao -= delta
	if _tempo_invocacao <= 0.0:
		_tempo_invocacao = CFG_CHEFES.INTERVALO_INVOCACAO_SEG
		Eventos.chefe_invocou.emit(global_position, CFG_CHEFES.QTD_INVOCACAO)


# --- Habilidades ---

## Função pura (testada): a primeira habilidade da lista com a recarga zerada ("" = nenhuma).
static func escolher_habilidade(lista: Array, recargas_atuais: Dictionary) -> String:
	for h in lista:
		if float(recargas_atuais.get(h, 0.0)) <= 0.0:
			return str(h)
	return ""


## A próxima habilidade pronta deste chefe, respeitando a espera entre duas habilidades.
func proxima_habilidade() -> String:
	if espera_habilidade > 0.0:
		return ""
	return escolher_habilidade(CFG_CHEFES.HABILIDADES.get(id_chefe, []), recargas)


func _contar_recargas(delta: float) -> void:
	espera_habilidade = maxf(0.0, espera_habilidade - delta)
	for h in recargas:
		recargas[h] = maxf(0.0, float(recargas[h]) - delta)


## Sacolão e Ilha: usam a próxima habilidade assim que ela fica pronta.
func _tentar_habilidade() -> void:
	var h: String = proxima_habilidade()
	if h != "":
		usar_habilidade(h)


## Começa a habilidade: recarga, som/animação de ataque e as áreas com aviso.
func usar_habilidade(h: String) -> void:
	if not is_instance_valid(alvo):
		return
	recargas[h] = float(CFG_CHEFES.RECARGA_HABILIDADE_SEG[h])
	espera_habilidade = CFG_CHEFES.INTERVALO_ENTRE_HABILIDADES_SEG
	ultima_habilidade = h
	tocar_ataque()
	Eventos.chefe_habilidade.emit(id_chefe, h)
	var aviso: float = float(CFG_CHEFES.AVISO_HABILIDADE_SEG.get(h, 0.0))
	match h:
		"vento":
			var cone := Perigo.cone(h, global_position.direction_to(alvo.global_position), CFG_CHEFES.VENTO_ALCANCE,
				CFG_CHEFES.VENTO_ABERTURA_GRAUS, aviso, CFG_CHEFES.VENTO_DURACAO_SEG, alvo)
			_colocar_perigo(cone, global_position)
		"embrulho":
			for ponto in pontos_espalhados(alvo.global_position, CFG_CHEFES.EMBRULHO_QTD, CFG_CHEFES.EMBRULHO_ESPALHAR, rng):
				_colocar_perigo(Perigo.circulo(h, CFG_CHEFES.EMBRULHO_RAIO, aviso, CFG_CHEFES.EMBRULHO_ZONA_SEG, alvo), ponto, true)
		"quique":
			_comecar_quique(aviso)
		"chuva":
			for ponto in pontos_espalhados(alvo.global_position, CFG_CHEFES.CHUVA_QTD, CFG_CHEFES.CHUVA_ESPALHAR, rng):
				_colocar_perigo(Perigo.circulo(h, CFG_CHEFES.CHUVA_RAIO, aviso, CFG_CHEFES.IMPACTO_VISIVEL_SEG, alvo), ponto)
		"mare":
			# A onda vem do lado do chefe e atravessa a arena inteira
			var sentido: float = signf(alvo.global_position.x - global_position.x)
			var dur: float = Config.ARENA.LARGURA / CFG_CHEFES.MARE_VELOCIDADE
			var f := Perigo.faixa(h, sentido, CFG_CHEFES.MARE_ALTURA_FAIXA, aviso, dur, alvo)
			_colocar_perigo(f, Vector2(0.0, alvo.global_position.y))
	# "oleo" não cria área agora: as poças nascem durante a investida (_soltar_oleo)


func _comecar_quique(aviso: float) -> void:
	_salto_inicio = global_position
	alvo_salto = Ondas._dentro_da_areia(alvo.global_position)
	_mudar_pneu(ModoPneu.SALTANDO)
	var impacto := Perigo.circulo("quique", CFG_CHEFES.QUIQUE_RAIO, aviso, CFG_CHEFES.IMPACTO_VISIVEL_SEG, alvo)
	_colocar_perigo(impacto, alvo_salto, true)


## Função pura (testada): o 1º ponto é o centro (onde o jogador está: parar = ser atingido)
## e os outros ficam num círculo em volta, em ângulos espalhados com sorteio leve.
static func pontos_espalhados(centro: Vector2, qtd: int, distancia: float, gerador: RandomNumberGenerator) -> Array[Vector2]:
	var pontos: Array[Vector2] = [Ondas._dentro_da_areia(centro)]
	var giro: float = gerador.randf_range(0.0, TAU)
	for i in range(1, qtd):
		var ang: float = giro + TAU * i / maxi(1, qtd - 1)
		var r: float = distancia * gerador.randf_range(0.6, 1.0)
		pontos.append(Ondas._dentro_da_areia(centro + Vector2.from_angle(ang) * r))
	return pontos


## Põe a área na mesma camada do chefe. "no_chao" = atrás dos monstrinhos (poças, sombras).
func _colocar_perigo(p: Perigo, onde: Vector2, no_chao: bool = false) -> void:
	var camada: Node = get_parent()
	if camada == null:
		return
	p.position = onde
	camada.add_child(p)
	if no_chao:
		camada.move_child(p, 0)


func _conferir_encostar(delta: float) -> void:
	_desde_encostar += delta
	var perto: float = raio + Config.JOGADOR.RAIO_CORPO
	if _desde_encostar >= CFG_CHEFES.INTERVALO_ENCOSTAR_CHEFE_SEG and global_position.distance_to(alvo.global_position) <= perto:
		_desde_encostar = 0.0
		Eventos.chefe_encostou.emit()


func _draw() -> void:
	if id_chefe == "pneu_rolante" and modo_pneu == ModoPneu.MIRANDO and estado != Estado.SAINDO:
		# Aviso da carga: faixa vermelha no caminho que o pneu vai rolar; cor de óleo quando
		# esta investida vai deixar poças (o jogador sabe antes que o caminho vai sujar)
		var cor: Color = CFG_CHEFES.COR_AVISO_OLEO if carga_com_oleo else CFG_CHEFES.COR_AVISO_CARGA
		draw_line(Vector2.ZERO, _direcao_carga * CFG_CHEFES.DISTANCIA_CARGA, cor, CFG_CHEFES.LARGURA_AVISO_CARGA)
	if _sprite == null:
		draw_circle(Vector2.ZERO, raio, CFG_CHEFES.COR_CHEFE_PROVISORIO)
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, Config.JUICE.COR_CONTORNO, Config.JUICE.ESPESSURA_CONTORNO)
