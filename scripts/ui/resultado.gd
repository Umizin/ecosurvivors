extends Control
## Tela final: vitória/derrota e as métricas gravadas pela Telemetria (ESCOPO §2 e §3
## "Telemetria"). Ciclo de 2026-11-22: as métricas de aprendizado vêm da TRIAGEM
## (% de acerto do 1º × último minuto, tempo médio de resposta, itens mais errados com a
## explicação). Também mostra as recompensas (moedas contando, figurinhas novas, triagens
## perfeitas, dourados). O JSON da partida já foi gravado pela Telemetria em user://partidas/.

const CORES = preload("res://scripts/config/cores.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")
const PORCENTAGEM: float = 100.0

@onready var titulo: Label = $Centro/Caixa/Titulo
@onready var metricas: Label = $Centro/Caixa/Metricas
@onready var dica: Label = $Centro/Caixa/Dica
@onready var recompensas: Label = $Centro/Caixa/Recompensas
@onready var botao_de_novo: Button = $Centro/Caixa/Botoes/DeNovo
@onready var botao_menu: Button = $Centro/Caixa/Botoes/Menu

var _texto_base_recompensas: String = ""


func _ready() -> void:
	botao_de_novo.pressed.connect(func() -> void: get_tree().change_scene_to_file(Config.CENAS.JOGO))
	botao_menu.pressed.connect(func() -> void: get_tree().change_scene_to_file(Config.CENAS.MENU))
	botao_de_novo.grab_focus()
	_preencher()


func _preencher() -> void:
	var t := Telemetria
	titulo.text = "Orla limpa! Você venceu!" if t.vitoria else "A poluição tomou a orla..."
	var linhas: Array[String] = []
	linhas.append("Triagem: %d acertos de %d (%s)    Combo máximo: %d" % [
		t.total_acertos(), t.total_respostas(), _pct(t.taxa_acerto_geral()), t.combo_maximo])
	linhas.append(_linha_evolucao(t))
	linhas.append("Tempo médio de resposta: %.2f s    Tempo esgotado: %d vez(es)" % [t.tempo_medio_resposta(), t.tempos_esgotados])
	linhas.append("Acerto em cada minuto: %s" % _lista_por_minuto(t.taxa_acerto_por_minuto()))
	linhas.append("Lixo destruído: %d    Escapou: %d (lagoa: %d, encostou: %d)" % [t.destruidos, t.escapados, t.escapados_lagoa, t.escapados_encostou])
	linhas.append("Tempo jogado: %d s    Nível: %d" % [int(t.tempo_jogado), t.nivel_final])
	metricas.text = "\n".join(linhas)
	_preencher_dica(t.itens_mais_errados())
	_preencher_recompensas()


## ESCOPO §2: "os erros caem ao longo da partida": compara o 1º e o último minuto com triagem.
func _linha_evolucao(t: Node) -> String:
	var extremos: Vector2i = t.minutos_extremos()
	if extremos.x < 0:
		return "Nenhuma triagem nesta partida."
	var taxas: Array[float] = t.taxa_acerto_por_minuto()
	if extremos.x == extremos.y:
		return "Acerto no %dº minuto: %s" % [extremos.x + 1, _pct(taxas[extremos.x])]
	return "Acerto no %dº minuto: %s  →  no %dº minuto: %s" % [
		extremos.x + 1, _pct(taxas[extremos.x]), extremos.y + 1, _pct(taxas[extremos.y])]


func _preencher_recompensas() -> void:
	var t := Telemetria
	var nomes: Array[String] = []
	for item in Catalogo.carregar(Config.CENAS.CATALOGO_RESIDUOS):
		if Perfil.figurinhas_novas_partida.has(str(item.get("id", ""))):
			nomes.append(str(item.get("nome", "?")))
	var linha_figurinhas: String = "Figurinhas novas: %s" % (", ".join(nomes) if not nomes.is_empty() else "nenhuma")
	_texto_base_recompensas = "Triagens perfeitas: %d de %d    Dourados acertados: %d de %d\n%s\n%s\n%s" % [
		t.triagens_perfeitas, t.triagens, t.dourados_acertados, t.dourados_vistos, linha_figurinhas,
		_linha_chefes(t), _linha_mapa(t)]
	_mostrar_moedas(0)
	# Moedas contando para cima com o "tlim" (juice do fim de partida)
	var tween := create_tween()
	tween.tween_method(_mostrar_moedas, 0, Perfil.moedas_ultima_partida, Config.JUICE.DURACAO_CONTAGEM_MOEDAS_SEG)


## ESCOPO §5 Etapa 2i: chefes derrotados e os que afundaram na lagoa.
func _linha_chefes(t: Node) -> String:
	var derrotados: Array = t.chefes_derrotados.map(func(id: String) -> String: return _nome_chefe(id))
	var afundados: Array = t.chefes_afundados.map(func(id: String) -> String: return _nome_chefe(id))
	return "Chefes derrotados: %s    Afundaram na lagoa: %s" % [
		", ".join(derrotados) if not derrotados.is_empty() else "nenhum",
		", ".join(afundados) if not afundados.is_empty() else "nenhum"]


## ESCOPO §5 Etapa 2e/2f/2g: bueiros, ecopontos, itens e as raridades das cartas escolhidas.
func _linha_mapa(t: Node) -> String:
	var raridades: Array[String] = []
	for r in CFG_UP.RARIDADES + [CFG_UP.RARIDADE_EVOLUCAO]:
		if t.raridades_cartas.has(r):
			raridades.append("%s %d" % [CFG_UP.NOME_RARIDADE[r], int(t.raridades_cartas[r])])
	return "Bueiros consertados: %d    Ecopontos abertos: %d    Itens: %d    Cartas: %s" % [
		t.bueiros_consertados, t.ecopontos_abertos, t.itens_obtidos.size(),
		", ".join(raridades) if not raridades.is_empty() else "nenhuma"]


static func _nome_chefe(id: String) -> String:
	return str(CFG_CHEFES.CHEFES.get(id, {}).get("nome", id))


func _mostrar_moedas(v: int) -> void:
	recompensas.text = "Moedas ganhas: +%d  (total %d)\n%s" % [v, Perfil.moedas(), _texto_base_recompensas]
	if v > 0:
		Audio.tocar("moeda")


## Os itens mais errados com a explicação certa: o fim da partida também ensina.
func _preencher_dica(mais_errados: Array[Dictionary]) -> void:
	if mais_errados.is_empty():
		dica.text = "Nenhum erro na triagem. Separação perfeita!"
		return
	var linhas: Array[String] = ["Mais errados:"]
	for e in mais_errados:
		var item: Dictionary = e["dados"]
		var cor: String = str(item.get("cor", ""))
		linhas.append("%s (%d×) → lixeira %s (%s): %s" % [
			item.get("nome", "?"), int(e["erros"]), CORES.NOME.get(cor, "?"),
			CORES.MATERIAL.get(cor, "?"), item.get("texto_erro", "")])
	dica.text = "\n".join(linhas)


static func _pct(fracao: float) -> String:
	return "%d%%" % int(round(fracao * PORCENTAGEM))


func _lista_por_minuto(valores: Array[float]) -> String:
	var partes: Array[String] = []
	for i in valores.size():
		partes.append("%dº: %s" % [i + 1, _pct(valores[i]) if valores[i] >= 0.0 else "—"])
	return "  ".join(partes) if not partes.is_empty() else "nenhuma triagem"
