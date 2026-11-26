extends Node
## Autoload "Telemetria": ÚNICO lugar que grava as métricas da partida (ESCOPO §2 e §3
## "Telemetria"). Só escuta sinais de Eventos; nenhum sistema escreve aqui direto. Assim os
## números mostrados no fim são confiáveis (ninguém "esquece" de contar).
##
## Ciclo revisado em 2026-11-22: a medida de aprendizado vem da TRIAGEM. Cada item triado
## vira um registro {id, cor certa, cor respondida (ou "tempo"), acerto, tempo de resposta,
## minuto, dourado, ambiguidade}. É uma medida limpa de reconhecimento: sem ruído de mira,
## de posicionamento ou de arma de área.
## Métricas principais: taxa de acerto por minuto, tempo médio de resposta por minuto,
## matriz de confusão (item × cor respondida) e itens mais errados.
## Do combate grava só o necessário (destruídos, escapados, dourados vistos).
## No fim fecha um RESUMO, avisa o Perfil (moedas) e grava user://partidas/<data>.json.

const SEG_POR_MINUTO: float = 60.0
const CFG_META = preload("res://scripts/config/meta.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")
## Quantos itens a tela de resultado mostra em "mais errados"
const QTD_MAIS_ERRADOS: int = 3

# --- Triagem ---
## Um dicionário por item triado (ver _on_triagem_resposta)
var registros_triagem: Array[Dictionary] = []
var acertos_por_minuto: Array[int] = []
var respostas_por_minuto: Array[int] = []
## Soma dos tempos de resposta por minuto (para a média por minuto)
var soma_tempo_por_minuto: Array[float] = []
## chave "id_item>cor_respondida" -> quantidade (ex.: "copo_isopor>azul": 3, "bituca>tempo": 1)
var matriz_confusao: Dictionary = {}
## id do item -> quantidade de erros (inclui tempo esgotado)
var erros_por_item: Dictionary = {}
## id do item -> dicionário do catálogo (para mostrar o texto certo no fim)
var dados_por_item: Dictionary = {}
var tempos_esgotados: int = 0
var triagens: int = 0
var triagens_perfeitas: int = 0
var combo_maximo: int = 0

# --- Combate ---
var destruidos: int = 0
## id da arma -> itens destruídos
var destruidos_por_origem: Dictionary = {}
var escapados: int = 0
var escapados_lagoa: int = 0
var escapados_encostou: int = 0
var dourados_vistos: int = 0
var dourados_acertados: int = 0

# --- Etapa 2: raridade, mapa e chefes (ESCOPO §5 Etapa 2e, 2f, 2g, 2i) ---
## raridade -> cartas ESCOLHIDAS com ela (mostra se a triagem boa trouxe cartas melhores)
var raridades_cartas: Dictionary = {}
## Itens obtidos nos ecopontos, ex.: ["luva rara", "chinelo comum"]
var itens_obtidos: Array[String] = []
var tampinhas_coletadas: int = 0
var ecopontos_abertos: int = 0
var bueiros_consertados: int = 0
var chefes_derrotados: Array[String] = []
var chefes_afundados: Array[String] = []

# --- Partida ---
## Cartas escolhidas na ordem, ex.: ["vassoura 1", "area 1", "jato 2"]
var upgrades_escolhidos: Array[String] = []
var nivel_final: int = 1
var tempo_jogado: float = 0.0
var vitoria: bool = false
## ids das figurinhas desbloqueadas nesta partida
var figurinhas_novas: Array[String] = []
var moedas_ganhas: int = 0
## Caminho do último JSON gravado ("" se não gravou)
var ultimo_arquivo_json: String = ""
## Evita fechar a mesma partida duas vezes
var _finalizada: bool = false


func _ready() -> void:
	Eventos.partida_iniciada.connect(resetar)
	Eventos.tempo_mudou.connect(_on_tempo_mudou)
	Eventos.triagem_resposta.connect(_on_triagem_resposta)
	Eventos.triagem_terminou.connect(_on_triagem_terminou)
	Eventos.residuo_destruido.connect(_on_residuo_destruido)
	Eventos.residuo_escapou.connect(_on_residuo_escapou)
	Eventos.combo_mudou.connect(func(combo: int, _m: int) -> void: combo_maximo = maxi(combo_maximo, combo))
	Eventos.nivel_subiu.connect(func(nivel: int) -> void: nivel_final = nivel)
	Eventos.upgrade_aplicado.connect(_on_upgrade_aplicado)
	Eventos.partida_terminou.connect(_on_partida_terminou)
	Eventos.dourado_apareceu.connect(func(_d: Dictionary) -> void: dourados_vistos += 1)
	Eventos.dourado_acertado.connect(func(_d: Dictionary, _x: int) -> void: dourados_acertados += 1)
	Eventos.figurinha_desbloqueada.connect(func(d: Dictionary) -> void: figurinhas_novas.append(str(d.get("id", ""))))
	Eventos.item_obtido.connect(func(i: Dictionary) -> void: itens_obtidos.append("%s %s" % [i.get("id", "?"), i.get("raridade", "?")]))
	Eventos.tampinha_coletada.connect(func(v: int) -> void: tampinhas_coletadas += v)
	Eventos.ecoponto_aberto.connect(func(_p: Vector2, _g: bool) -> void: ecopontos_abertos += 1)
	Eventos.bueiro_consertado.connect(func(_p: Vector2) -> void: bueiros_consertados += 1)
	Eventos.chefe_derrotado.connect(func(id: String, _p: Vector2) -> void: chefes_derrotados.append(id))
	Eventos.chefe_afundou.connect(func(id: String) -> void: chefes_afundados.append(id))


func resetar() -> void:
	registros_triagem = []
	acertos_por_minuto = []
	respostas_por_minuto = []
	soma_tempo_por_minuto = []
	matriz_confusao = {}
	erros_por_item = {}
	dados_por_item = {}
	tempos_esgotados = 0
	triagens = 0
	triagens_perfeitas = 0
	combo_maximo = 0
	destruidos = 0
	destruidos_por_origem = {}
	escapados = 0
	escapados_lagoa = 0
	escapados_encostou = 0
	dourados_vistos = 0
	dourados_acertados = 0
	upgrades_escolhidos = []
	raridades_cartas = {}
	itens_obtidos = []
	tampinhas_coletadas = 0
	ecopontos_abertos = 0
	bueiros_consertados = 0
	chefes_derrotados = []
	chefes_afundados = []
	nivel_final = 1
	tempo_jogado = 0.0
	vitoria = false
	figurinhas_novas = []
	moedas_ganhas = 0
	ultimo_arquivo_json = ""
	_finalizada = false


# --- Consultas usadas pela tela de resultado e pelo bot ---

func total_acertos() -> int:
	return somar(acertos_por_minuto)


func total_respostas() -> int:
	return somar(respostas_por_minuto)


func total_erros() -> int:
	return total_respostas() - total_acertos()


func taxa_acerto_geral() -> float:
	return taxa(total_acertos(), total_respostas())


## Fração de acerto em cada minuto (minuto sem triagem = -1, para não confundir com 0%).
func taxa_acerto_por_minuto() -> Array[float]:
	var saida: Array[float] = []
	for i in respostas_por_minuto.size():
		var a: int = acertos_por_minuto[i] if i < acertos_por_minuto.size() else 0
		saida.append(taxa(a, respostas_por_minuto[i]) if respostas_por_minuto[i] > 0 else -1.0)
	return saida


## Tempo médio de resposta (s) em cada minuto (minuto sem triagem = -1).
func tempo_medio_resposta_por_minuto() -> Array[float]:
	var saida: Array[float] = []
	for i in respostas_por_minuto.size():
		saida.append(soma_tempo_por_minuto[i] / respostas_por_minuto[i] if respostas_por_minuto[i] > 0 else -1.0)
	return saida


func tempo_medio_resposta() -> float:
	var soma: float = 0.0
	for t in soma_tempo_por_minuto:
		soma += t
	return soma / total_respostas() if total_respostas() > 0 else 0.0


## Os "qtd" itens mais errados: [{dados, erros}], do mais errado ao menos.
func itens_mais_errados(qtd: int = QTD_MAIS_ERRADOS) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for id in erros_por_item:
		lista.append({"dados": dados_por_item.get(id, {"id": id}), "erros": int(erros_por_item[id])})
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["erros"] > b["erros"])
	return lista.slice(0, mini(qtd, lista.size()))


## (primeiro, último) minuto que tiveram triagem: a tela compara a taxa de acerto deles.
func minutos_extremos() -> Vector2i:
	var primeiro: int = -1
	var ultimo: int = -1
	for i in respostas_por_minuto.size():
		if respostas_por_minuto[i] > 0:
			if primeiro < 0:
				primeiro = i
			ultimo = i
	return Vector2i(primeiro, ultimo)


# --- Funções puras (testadas no GUT) ---

## Em que minuto (0, 1, 2...) caiu um evento que aconteceu em "tempo_seg".
static func indice_minuto(tempo_seg: float) -> int:
	return maxi(0, int(floor(tempo_seg / SEG_POR_MINUTO)))


## Soma 1 na posição "indice", aumentando o array se preciso.
static func contar_no_minuto(lista: Array[int], indice: int) -> void:
	while lista.size() <= indice:
		lista.append(0)
	lista[indice] += 1


static func somar_no_minuto(lista: Array[float], indice: int, valor: float) -> void:
	while lista.size() <= indice:
		lista.append(0.0)
	lista[indice] += valor


## Eventos por minuto de jogo. Partida de 0 s devolve 0 para não dividir por zero.
static func calcular_taxa_por_minuto(quantidade: int, tempo_seg: float) -> float:
	if tempo_seg <= 0.0:
		return 0.0
	return quantidade / (tempo_seg / SEG_POR_MINUTO)


## parte / total, sem dividir por zero.
static func taxa(parte: int, total: int) -> float:
	return float(parte) / total if total > 0 else 0.0


static func somar(lista: Array[int]) -> int:
	var total: int = 0
	for v in lista:
		total += v
	return total


# --- Escuta dos sinais ---

func _on_tempo_mudou(decorrido: float, _restante: float) -> void:
	tempo_jogado = decorrido


## ESCOPO §3 "Telemetria": cada item da triagem vira um registro.
func _on_triagem_resposta(registro: Dictionary) -> void:
	var minuto: int = indice_minuto(float(registro.get("decorrido_seg", tempo_jogado)))
	var acerto: bool = bool(registro.get("acerto", false))
	var tempo: float = float(registro.get("tempo_resposta", 0.0))
	contar_no_minuto(respostas_por_minuto, minuto)
	somar_no_minuto(soma_tempo_por_minuto, minuto, tempo)
	while acertos_por_minuto.size() < respostas_por_minuto.size():
		acertos_por_minuto.append(0)
	if acerto:
		acertos_por_minuto[minuto] += 1
	var id: String = str(registro.get("id", "?"))
	var resposta: String = str(registro.get("cor_respondida", CFG_TRIAGEM.RESPOSTA_TEMPO_ESGOTADO))
	registros_triagem.append({
		"id": id, "cor_certa": registro.get("cor_certa", ""), "cor_respondida": resposta,
		"acerto": acerto, "tempo_esgotado": bool(registro.get("tempo_esgotado", false)),
		"tempo_resposta": snappedf(tempo, 0.01), "minuto": minuto,
		"dourado": bool(registro.get("dourado", false)), "ambiguidade": int(registro.get("ambiguidade", 1)),
	})
	if acerto:
		return
	if bool(registro.get("tempo_esgotado", false)):
		tempos_esgotados += 1
	var chave: String = "%s>%s" % [id, resposta]
	matriz_confusao[chave] = int(matriz_confusao.get(chave, 0)) + 1
	erros_por_item[id] = int(erros_por_item.get(id, 0)) + 1
	dados_por_item[id] = registro.get("item", {"id": id})


func _on_triagem_terminou(resultado: Dictionary) -> void:
	triagens += 1
	if bool(resultado.get("perfeita", false)):
		triagens_perfeitas += 1


func _on_residuo_destruido(_dados: Dictionary, _pos: Vector2, origem: String, _xp: int) -> void:
	destruidos += 1
	destruidos_por_origem[origem] = int(destruidos_por_origem.get(origem, 0)) + 1


func _on_residuo_escapou(_dados: Dictionary, motivo: String) -> void:
	escapados += 1
	if motivo == "lagoa":
		escapados_lagoa += 1
	else:
		escapados_encostou += 1


func _on_upgrade_aplicado(carta: Dictionary) -> void:
	upgrades_escolhidos.append("%s %d" % [carta.get("id", "?"), int(carta.get("nivel_novo", 0))])
	var r: String = str(carta.get("raridade", "comum"))
	raridades_cartas[r] = int(raridades_cartas.get(r, 0)) + 1


func _on_partida_terminou(venceu: bool) -> void:
	vitoria = venceu
	# deferred: outros sistemas ainda reagem a este sinal. O resumo só fecha depois de
	# todos, e antes da troca de cena (que também é deferred, mas foi pedida depois).
	finalizar.call_deferred()


## Fecha a partida: resumo -> Perfil (moedas) -> JSON. Só uma vez por partida.
func finalizar() -> void:
	if _finalizada:
		return
	_finalizada = true
	var resumo: Dictionary = resumo_partida()
	moedas_ganhas = Moedas.calcular(resumo)
	Eventos.partida_finalizada.emit(resumo)
	exportar_json(CFG_META.PASTA_PARTIDAS_TESTE if Perfil.modo_teste else CFG_META.PASTA_PARTIDAS)


## Números principais da partida (entrada da fórmula de moedas e do recorde).
func resumo_partida() -> Dictionary:
	return {
		"acertos": total_acertos(),
		"erros": total_erros(),
		"tempo_seg": tempo_jogado,
		"vitoria": vitoria,
		"combo_maximo": combo_maximo,
		"triagens": triagens,
		"triagens_perfeitas": triagens_perfeitas,
		"dourados_vistos": dourados_vistos,
		"dourados_acertados": dourados_acertados,
		"destruidos": destruidos,
		"chefes_derrotados": chefes_derrotados.size(),
		"chefe_final_derrotado": chefes_derrotados.has(CFG_CHEFES.ID_CHEFE_FINAL),
	}


## Tudo que a Telemetria gravou, pronto para JSON (alimenta GDD §3 e §14).
func para_dicionario() -> Dictionary:
	var d: Dictionary = resumo_partida()
	var mais_errados: Array = itens_mais_errados().map(func(e: Dictionary) -> Dictionary: return {"id": e["dados"].get("id", "?"), "erros": e["erros"]})
	d.merge({
		"data": Time.get_datetime_string_from_system(),
		"nivel_final": nivel_final,
		"taxa_acerto": taxa_acerto_geral(),
		"taxa_acerto_por_minuto": taxa_acerto_por_minuto(),
		"tempo_medio_resposta": tempo_medio_resposta(),
		"tempo_medio_resposta_por_minuto": tempo_medio_resposta_por_minuto(),
		"acertos_por_minuto": acertos_por_minuto,
		"respostas_por_minuto": respostas_por_minuto,
		"tempos_esgotados": tempos_esgotados,
		"matriz_confusao": matriz_confusao,
		"erros_por_item": erros_por_item,
		"itens_mais_errados": mais_errados,
		"registros_triagem": registros_triagem,
		"destruidos_por_origem": destruidos_por_origem,
		"escapados": escapados, "escapados_lagoa": escapados_lagoa, "escapados_encostou": escapados_encostou,
		"upgrades_escolhidos": upgrades_escolhidos,
		"figurinhas_novas": figurinhas_novas,
		"moedas_ganhas": moedas_ganhas,
		"raridades_cartas": raridades_cartas,
		"itens_obtidos": itens_obtidos,
		"tampinhas_coletadas": tampinhas_coletadas,
		"ecopontos_abertos": ecopontos_abertos,
		"bueiros_consertados": bueiros_consertados,
		"lista_chefes_derrotados": chefes_derrotados,
		"chefes_afundados": chefes_afundados,
	})
	return d


## Grava user://partidas/<data>.json. Devolve o caminho ("" se falhou).
func exportar_json(pasta: String) -> String:
	DirAccess.make_dir_recursive_absolute(pasta)
	# ":" não é aceito em nome de arquivo no Windows
	var nome: String = Time.get_datetime_string_from_system().replace(":", "-")
	var caminho: String = pasta + nome + ".json"
	var arquivo := FileAccess.open(caminho, FileAccess.WRITE)
	if arquivo == null:
		push_warning("Telemetria: não consegui gravar %s" % caminho)
		return ""
	arquivo.store_string(JSON.stringify(para_dicionario(), "\t"))
	ultimo_arquivo_json = caminho
	return caminho
