class_name ChaoWang
extends RefCounted
## Monta o CHÃO da orla com os tilesets Wang de cantos do PixelLab (ESCOPO §5 Etapa 2.6).
## Só aparência. Como funciona (assets/cenario/marica_pixellab/tiles/LEIAME.md):
## 1. Cada VÉRTICE da grade recebe um terreno (lagoa, areia molhada, areia seca, calçadão,
##    ciclovia, grama, asfalto), de cima para baixo, com a beira da lagoa irregular.
## 2. Cada célula de 32 px olha os 4 cantos. Se todos têm o mesmo terreno, usa o tile "cheio"
##    (às vezes espelhado, para não parecer carimbo). Se tem 2 terrenos, acha o par (folha) que
##    tem os dois e calcula índice = 8*NW + 4*NE + 2*SW + SE (1 = terreno "upper" do par).
## 3. O índice diz em que posição da folha 4x4 está o tile (CFG.GRADE_WANG).
## Escolha por código (e não Terrain "Match Corners" do editor) porque são 7 folhas e o
## encaixe cabe numa conta de uma linha, fácil de testar e de explicar.

const CFG = preload("res://scripts/config/arena.gd")

## Variações do tile cheio: id da alternativa -> espelhamento [flip_h, flip_v]
const ESPELHOS: Array = [[false, false], [true, false], [false, true], [true, true]]


# --- Funções puras (testadas no GUT) ---

## Terreno do vértice (vx, vy). "beira_molhada"/"beira_seca" = linha onde a areia molhada /
## a areia seca começa em cada coluna de vértices (sorteadas uma vez por mapa).
static func terreno_vertice(vx: int, vy: int, beira_molhada: Array[int], beira_seca: Array[int]) -> int:
	if vy < beira_molhada[vx]:
		return CFG.Terreno.LAGOA
	if vy < beira_seca[vx]:
		return CFG.Terreno.MOLHADA
	if vy < CFG.VERTICE_INICIO_CALCADAO:
		return CFG.Terreno.SECA
	if vy < CFG.VERTICE_INICIO_CICLOVIA:
		return CFG.Terreno.CALCADAO
	if vy < CFG.VERTICE_INICIO_GRAMA:
		return CFG.Terreno.CICLOVIA
	if vy < CFG.VERTICE_INICIO_ASFALTO:
		return CFG.Terreno.GRAMA
	return CFG.Terreno.ASFALTO


## Índice Wang da célula: cada canto que é o terreno "upper" vale o seu peso.
static func indice_wang(nw: int, ne: int, sw: int, se: int, upper: int) -> int:
	return 8 * int(nw == upper) + 4 * int(ne == upper) + 2 * int(sw == upper) + int(se == upper)


## Coluna e linha do tile na folha 4x4 a partir do índice Wang.
static func posicao_na_folha(indice: int) -> Vector2i:
	for linha in CFG.GRADE_WANG.size():
		var col: int = (CFG.GRADE_WANG[linha] as Array).find(indice)
		if col >= 0:
			return Vector2i(col, linha)
	return Vector2i(-1, -1)


## Tile de uma célula pelos 4 cantos [NW, NE, SW, SE]. Devolve {"par": índice em
## CFG.PARES_WANG, "coord": posição na folha, "cheio": true se é um terreno só} ou {} se a
## célula mistura terrenos que não têm folha (o mapa foi desenhado para isso não acontecer).
static func escolher_tile(cantos: Array) -> Dictionary:
	var tipos: Array = []
	for c in cantos:
		if not tipos.has(c):
			tipos.append(c)
	if tipos.size() == 1:
		return _tile_cheio(tipos[0])
	if tipos.size() != 2:
		return {}
	for i in CFG.PARES_WANG.size():
		var par: Dictionary = CFG.PARES_WANG[i]
		if tipos.has(par["lower"]) and tipos.has(par["upper"]):
			var idx: int = indice_wang(cantos[0], cantos[1], cantos[2], cantos[3], par["upper"])
			return {"par": i, "coord": posicao_na_folha(idx), "cheio": false}
	return {}


static func _tile_cheio(terreno: int) -> Dictionary:
	for i in CFG.PARES_WANG.size():
		var par: Dictionary = CFG.PARES_WANG[i]
		if par["lower"] == terreno:
			return {"par": i, "coord": posicao_na_folha(CFG.INDICE_TODO_LOWER), "cheio": true}
		if par["upper"] == terreno:
			return {"par": i, "coord": posicao_na_folha(CFG.INDICE_TODO_UPPER), "cheio": true}
	return {}


## Todas as folhas existem? (sem elas, o mapa usa a arte antiga)
static func folhas_existem() -> bool:
	for par in CFG.PARES_WANG:
		if not ResourceLoader.exists(CFG.PASTA_TILES_PIXELLAB + str(par["folha"])):
			return false
	return true


## Linha de início sorteada por coluna de vértice: a 1ª opção com peso PESO_BORDA_PRINCIPAL.
static func sortear_beira(rng: RandomNumberGenerator, opcoes: Array[int]) -> Array[int]:
	var linhas: Array[int] = []
	for vx in CFG.COLUNAS + 1:
		linhas.append(opcoes[0] if rng.randf() < CFG.PESO_BORDA_PRINCIPAL else opcoes[rng.randi_range(1, opcoes.size() - 1)])
	return linhas


# --- Montagem ---

## Monta as duas camadas: "lagoa" (células com água, tingidas com a cor do céu à parte) e
## "chao" (o resto). Devolve {} se faltar alguma folha.
static func montar(rng: RandomNumberGenerator) -> Dictionary:
	if not folhas_existem():
		return {}
	var ts := _criar_tileset()
	var lagoa := _nova_camada(ts)
	var chao := _nova_camada(ts)
	var beira_molhada: Array[int] = sortear_beira(rng, CFG.VERTICES_INICIO_MOLHADA)
	var beira_seca: Array[int] = sortear_beira(rng, CFG.VERTICES_INICIO_SECA)
	var cheias_grama: Array[Vector2i] = []
	for y in CFG.LINHAS:
		for x in CFG.COLUNAS:
			var cantos: Array = [
				terreno_vertice(x, y, beira_molhada, beira_seca), terreno_vertice(x + 1, y, beira_molhada, beira_seca),
				terreno_vertice(x, y + 1, beira_molhada, beira_seca), terreno_vertice(x + 1, y + 1, beira_molhada, beira_seca),
			]
			var t: Dictionary = escolher_tile(cantos)
			if t.is_empty():
				continue
			var alt: int = 0
			if t["cheio"] and CFG.TERRENOS_ESPELHAVEIS.has(cantos[0]):
				alt = rng.randi_range(0, ESPELHOS.size() - 1)
			var camada: TileMapLayer = lagoa if cantos.has(CFG.Terreno.LAGOA) else chao
			camada.set_cell(Vector2i(x, y), t["par"], t["coord"], alt)
			if t["cheio"] and cantos[0] == CFG.Terreno.GRAMA:
				cheias_grama.append(Vector2i(x, y))
	return {"lagoa": lagoa, "chao": chao, "grama": cheias_grama}


## Uma fonte por folha (o id da fonte = índice do par), 16 tiles cada, e os tiles cheios com 3
## alternativas espelhadas.
static func _criar_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
	for i in CFG.PARES_WANG.size():
		var fonte := TileSetAtlasSource.new()
		fonte.texture = load(CFG.PASTA_TILES_PIXELLAB + str(CFG.PARES_WANG[i]["folha"]))
		fonte.texture_region_size = Vector2i(CFG.TAMANHO_TILE, CFG.TAMANHO_TILE)
		for linha in CFG.GRADE_WANG.size():
			for col in (CFG.GRADE_WANG[linha] as Array).size():
				fonte.create_tile(Vector2i(col, linha))
		for idx in [CFG.INDICE_TODO_LOWER, CFG.INDICE_TODO_UPPER]:
			var c: Vector2i = posicao_na_folha(idx)
			for e in range(1, ESPELHOS.size()):
				var alt: int = fonte.create_alternative_tile(c)
				var dados: TileData = fonte.get_tile_data(c, alt)
				dados.flip_h = ESPELHOS[e][0]
				dados.flip_v = ESPELHOS[e][1]
		ts.add_source(fonte, i)
	return ts


static func _nova_camada(ts: TileSet) -> TileMapLayer:
	var camada := TileMapLayer.new()
	camada.tile_set = ts
	camada.scale = Vector2.ONE * CFG.ESCALA_CENARIO
	camada.z_index = -10 # sempre embaixo de itens, gemas e props
	return camada
