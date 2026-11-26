class_name Perigo
extends Node2D
## Área de uma habilidade de chefe (ESCOPO §5 Etapa 2i, 2026-11-25), sempre TELEGRAFADA:
##   1. AVISO: a área pisca em vermelho no chão pelo tempo de aviso (o jogador vê ONDE e
##      QUANDO vai acontecer e tem tempo de sair);
##   2. DISPARO: no fim do aviso, o golpe vale só para quem está DENTRO da área;
##   3. ATIVO: efeitos que duram (zona grudenta, poça de óleo, vento arrastando gemas, a
##      onda da maré atravessando a faixa).
## Este nó só mede a área e avisa por sinais de Eventos; quem soma a Poluição é a Partida e
## quem empurra, deixa lento ou faz escorregar é o próprio Jogador. Os números ficam em
## scripts/config/chefes.gd. Os testes chamam avancar() direto, sem esperar a física.

const CFG = preload("res://scripts/config/chefes.gd")
const ARTE = preload("res://scripts/config/arte.gd")

enum Forma { CIRCULO, CONE, FAIXA }
enum Fase { AVISO, ATIVO, FIM }

## "vento", "embrulho", "oleo", "quique", "chuva" ou "mare"
var tipo: String = ""
var forma: Forma = Forma.CIRCULO
var fase: Fase = Fase.AVISO
var raio: float = 0.0
## Cone: para onde sopra. Faixa: sentido em que a onda anda (x = +1 ou -1).
var direcao: Vector2 = Vector2.RIGHT
var abertura_rad: float = 0.0
var altura_faixa: float = 0.0
var tempo_aviso: float = 0.0
var tempo_ativo: float = 0.0
## Quem pode ser atingido (o jogador)
var alvo: Node2D = null
## Já acertou o jogador nesta habilidade (cada golpe acerta no máximo 1 vez)
var atingiu: bool = false
var _t: float = 0.0
## Maré: posição x da frente da onda (global) e a do passo anterior
var frente_x: float = 0.0
var _frente_anterior: float = 0.0


# --- Montagem (uma função por formato, chamada pelo Chefe) ---

static func circulo(tipo_perigo: String, raio_area: float, aviso: float, ativo: float, quem: Node2D) -> Perigo:
	var p := Perigo.new()
	p.tipo = tipo_perigo
	p.forma = Forma.CIRCULO
	p.raio = raio_area
	p._definir_tempos(aviso, ativo, quem)
	return p


static func cone(tipo_perigo: String, rumo: Vector2, alcance: float, abertura_graus: float, aviso: float, ativo: float, quem: Node2D) -> Perigo:
	var p := Perigo.new()
	p.tipo = tipo_perigo
	p.forma = Forma.CONE
	p.raio = alcance
	p.direcao = rumo.normalized() if rumo != Vector2.ZERO else Vector2.DOWN
	p.abertura_rad = deg_to_rad(abertura_graus)
	p._definir_tempos(aviso, ativo, quem)
	return p


## Faixa horizontal que atravessa a arena inteira, centrada em y = position.y.
static func faixa(tipo_perigo: String, sentido_x: float, altura: float, aviso: float, ativo: float, quem: Node2D) -> Perigo:
	var p := Perigo.new()
	p.tipo = tipo_perigo
	p.forma = Forma.FAIXA
	p.altura_faixa = altura
	p.direcao = Vector2(signf(sentido_x) if sentido_x != 0.0 else 1.0, 0.0)
	p._definir_tempos(aviso, ativo, quem)
	return p


func _definir_tempos(aviso: float, ativo: float, quem: Node2D) -> void:
	tempo_aviso = aviso
	tempo_ativo = ativo
	alvo = quem
	fase = Fase.AVISO if aviso > 0.0 else Fase.ATIVO


func _ready() -> void:
	add_to_group("perigos") # o bot de simulação desvia daqui, como um jogador que vê o aviso
	if fase == Fase.ATIVO:
		_disparar() # sem aviso (poça de óleo: a linha da investida já foi o aviso)
	reset_physics_interpolation()


# --- Consultas ---

## O ponto (global) está dentro da área?
func contem(ponto: Vector2) -> bool:
	var d: Vector2 = ponto - global_position
	match forma:
		Forma.CIRCULO:
			return d.length() <= raio
		Forma.CONE:
			return d.length() <= raio and absf(direcao.angle_to(d)) <= abertura_rad * 0.5
		Forma.FAIXA:
			return absf(d.y) <= altura_faixa * 0.5
	return false


## Ainda vai machucar? (aviso piscando ou zona que atrapalha). O bot usa para desviar.
func e_ameaca() -> bool:
	return fase == Fase.AVISO or (fase == Fase.ATIVO and tipo in ["embrulho", "oleo", "mare"])


## Fração do aviso já passada (0 no início, 1 no golpe): a sombra cresce com isto.
func progresso_aviso() -> float:
	return 1.0 if tempo_aviso <= 0.0 else clampf(_t / tempo_aviso, 0.0, 1.0)


# --- Tempo ---

func _physics_process(delta: float) -> void:
	avancar(delta)


func avancar(delta: float) -> void:
	if fase == Fase.FIM:
		return
	_t += delta
	if fase == Fase.AVISO and _t >= tempo_aviso:
		fase = Fase.ATIVO
		_t -= tempo_aviso
		_disparar()
	elif fase == Fase.ATIVO:
		_efeito_continuo(delta)
		if _t >= tempo_ativo:
			fase = Fase.FIM
			queue_free()
	queue_redraw()


## O golpe no fim do aviso: só quem está DENTRO leva (justo e desviável).
func _disparar() -> void:
	_t = 0.0
	if tipo == "mare":
		frente_x = 0.0 if direcao.x > 0.0 else Config.ARENA.LARGURA
		_frente_anterior = frente_x
		return
	if tipo == "chuva" and CFG.CHUVA_VIRA_MONSTRO:
		Eventos.lixo_caiu.emit(global_position)
	var dentro: bool = is_instance_valid(alvo) and contem(alvo.global_position)
	if dentro and tipo in ["vento", "embrulho", "quique", "chuva"]:
		_atingir(_empurrao_do_golpe())


func _empurrao_do_golpe() -> Vector2:
	var para_fora: Vector2 = global_position.direction_to(alvo.global_position)
	match tipo:
		"vento":
			return para_fora * CFG.VENTO_EMPURRAO
		"quique":
			return para_fora * CFG.QUIQUE_EMPURRAO
	return Vector2.ZERO


func _atingir(empurrao: Vector2) -> void:
	atingiu = true
	var pol: float = float(CFG.POLUICAO_HABILIDADE.get(tipo, 0.0))
	Eventos.perigo_atingiu.emit(tipo, pol)
	if empurrao != Vector2.ZERO:
		Eventos.jogador_empurrado.emit(empurrao)


func _efeito_continuo(delta: float) -> void:
	var dentro: bool = is_instance_valid(alvo) and contem(alvo.global_position)
	match tipo:
		"vento":
			_arrastar_coletaveis(delta)
		"embrulho":
			if dentro:
				Eventos.jogador_lento.emit(CFG.EMBRULHO_FATOR_LENTO, CFG.EMBRULHO_LENTO_SEG)
		"oleo":
			if dentro:
				Eventos.jogador_escorregou.emit(CFG.OLEO_ESCORREGAR_SEG)
		"mare":
			_andar_mare(delta)


## Vento: gemas e tampinhas no chão dentro do cone voam para longe do chefe. Assim a
## rajada "rouba" a recompensa de quem fica parado na frente do Sacolão.
func _arrastar_coletaveis(delta: float) -> void:
	for c in get_tree().get_nodes_in_group(ARTE.GRUPO_COLETAVEIS_CHAO):
		var n := c as Node2D
		if n and contem(n.global_position) and n.get("atraida") != true:
			n.global_position += global_position.direction_to(n.global_position) * CFG.VENTO_VELOCIDADE_ARRASTO * delta


## Maré: a frente da onda atravessa a faixa; acerta o jogador (1 vez) quando passa por ele.
func _andar_mare(delta: float) -> void:
	_frente_anterior = frente_x
	frente_x += direcao.x * CFG.MARE_VELOCIDADE * delta
	if atingiu or not is_instance_valid(alvo) or not contem(alvo.global_position):
		return
	var meia: float = CFG.MARE_LARGURA_ONDA * 0.5
	var x: float = alvo.global_position.x
	if x >= minf(_frente_anterior, frente_x) - meia and x <= maxf(_frente_anterior, frente_x) + meia:
		_atingir(Vector2(direcao.x * CFG.MARE_EMPURRAO, 0.0))


# --- Desenho (só aparência) ---

func _draw() -> void:
	if fase == Fase.AVISO:
		_desenhar_aviso()
	elif fase == Fase.ATIVO:
		_desenhar_ativo()


## Pisca entre AVISO_ALFA_MIN e 1 e "enche" a área conforme o golpe se aproxima.
func _desenhar_aviso() -> void:
	var pisca: float = lerpf(CFG.AVISO_ALFA_MIN, 1.0, 0.5 + 0.5 * sin(TAU * CFG.AVISO_PISCA_HZ * _t))
	var cor: Color = CFG.COR_AVISO
	cor.a *= pisca
	var borda: Color = CFG.COR_AVISO_BORDA
	borda.a *= pisca
	var p: float = progresso_aviso()
	match forma:
		Forma.CIRCULO:
			draw_circle(Vector2.ZERO, raio, CFG.COR_AVISO_FUNDO)
			draw_circle(Vector2.ZERO, raio * p, cor)
			draw_arc(Vector2.ZERO, raio, 0.0, TAU, CFG.SEGMENTOS_CIRCULO, borda, CFG.ESPESSURA_AVISO_PX)
			if tipo in ["chuva", "embrulho"]:
				# O objeto caindo do alto: chega ao chão junto com o golpe
				var cor_obj: Color = CFG.COR_LIXO_CAINDO if tipo == "chuva" else CFG.COR_GRUDENTO
				draw_circle(Vector2(0.0, -CFG.QUEDA_ALTURA * (1.0 - p)), CFG.QUEDA_TAMANHO, cor_obj)
		Forma.CONE:
			draw_colored_polygon(_pontos_cone(raio), CFG.COR_AVISO_FUNDO)
			draw_colored_polygon(_pontos_cone(raio * maxf(p, 0.05)), cor)
			draw_polyline(_pontos_cone(raio, true), borda, CFG.ESPESSURA_AVISO_PX)
		Forma.FAIXA:
			var meia: float = altura_faixa * 0.5
			var largura: float = Config.ARENA.LARGURA
			draw_rect(Rect2(-global_position.x, -meia, largura, altura_faixa), cor)
			draw_line(Vector2(-global_position.x, -meia), Vector2(largura - global_position.x, -meia), borda, CFG.ESPESSURA_AVISO_PX)
			draw_line(Vector2(-global_position.x, meia), Vector2(largura - global_position.x, meia), borda, CFG.ESPESSURA_AVISO_PX)


func _desenhar_ativo() -> void:
	match tipo:
		"embrulho":
			draw_circle(Vector2.ZERO, raio, CFG.COR_GRUDENTO)
			draw_arc(Vector2.ZERO, raio * 0.6, 0.0, TAU, CFG.SEGMENTOS_CIRCULO, CFG.COR_AVISO_BORDA, 1.0)
		"oleo":
			draw_circle(Vector2.ZERO, raio, CFG.COR_OLEO)
			draw_circle(Vector2(-raio * 0.3, -raio * 0.25), raio * 0.25, CFG.COR_OLEO_BRILHO)
		"quique", "chuva":
			var f: float = clampf(_t / maxf(tempo_ativo, 0.001), 0.0, 1.0)
			var cor: Color = CFG.COR_IMPACTO
			cor.a *= 1.0 - f
			draw_arc(Vector2.ZERO, raio * (0.5 + 0.5 * f), 0.0, TAU, CFG.SEGMENTOS_CIRCULO, cor, CFG.ESPESSURA_AVISO_PX * 2.0)
		"vento":
			var cor_v: Color = CFG.COR_VENTO
			cor_v.a *= 1.0 - clampf(_t / maxf(tempo_ativo, 0.001), 0.0, 1.0)
			draw_colored_polygon(_pontos_cone(raio), cor_v)
		"mare":
			var x: float = frente_x - global_position.x
			var meia: float = altura_faixa * 0.5
			var onda := Rect2(x - CFG.MARE_LARGURA_ONDA * 0.5, -meia, CFG.MARE_LARGURA_ONDA, altura_faixa)
			draw_rect(onda, CFG.COR_MARE)
			var lado: float = onda.end.x if direcao.x > 0.0 else onda.position.x
			draw_line(Vector2(lado, -meia), Vector2(lado, meia), CFG.COR_ESPUMA, CFG.ESPESSURA_AVISO_PX * 2.0)


## Pontos do cone (leque) em coordenadas locais. "aberto" = só o contorno (sem fechar).
func _pontos_cone(alcance: float, aberto: bool = false) -> PackedVector2Array:
	var pontos := PackedVector2Array([Vector2.ZERO])
	@warning_ignore("integer_division")
	var passos: int = CFG.SEGMENTOS_CIRCULO / 2
	var inicio: float = direcao.angle() - abertura_rad * 0.5
	for i in passos + 1:
		pontos.append(Vector2.from_angle(inicio + abertura_rad * i / passos) * alcance)
	if aberto:
		pontos.append(Vector2.ZERO)
	return pontos
