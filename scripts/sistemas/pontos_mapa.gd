class_name PontosMapa
extends RefCounted
## Sorteio de um ponto LIVRE na areia para o bueiro e os ecopontos (ESCOPO §5 Etapa 2f/2g).
## Função pura (testada no GUT): longe dos outros objetos do mapa e a uma distância do
## jogador dentro da faixa pedida.

const CFG = preload("res://scripts/config/mapa.gd")
const CFG_ARENA = preload("res://scripts/config/arena.gd")


## Ponto dentro da areia (com margem), a [dist_min, dist_max] de "perto_de" e a pelo menos
## DISTANCIA_MIN_ENTRE_OBJETOS de cada ponto em "ocupados". Se nenhuma tentativa serve,
## devolve a última (melhor um objeto meio perto do que nenhum).
static func ponto_livre(rng: RandomNumberGenerator, ocupados: Array, perto_de: Vector2, dist_min: float, dist_max: float) -> Vector2:
	var p: Vector2 = perto_de
	for tentativa in CFG.TENTATIVAS_PONTO_LIVRE:
		var angulo: float = rng.randf_range(0.0, TAU)
		p = dentro_do_mapa(perto_de + Vector2.from_angle(angulo) * rng.randf_range(dist_min, dist_max))
		var d: float = p.distance_to(perto_de)
		if d < dist_min or d > dist_max:
			continue
		if _longe_de_todos(p, ocupados):
			return p
	return p


static func dentro_do_mapa(p: Vector2) -> Vector2:
	return CFG_ARENA.limitar_jogavel(p, CFG.MARGEM_OBJETOS)


static func _longe_de_todos(p: Vector2, ocupados: Array) -> bool:
	for o in ocupados:
		if p.distance_to(o) < CFG.DISTANCIA_MIN_ENTRE_OBJETOS:
			return false
	return true
