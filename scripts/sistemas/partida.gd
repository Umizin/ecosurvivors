class_name Partida
extends Node
## Relógio da fase, barra de Poluição, vitória e derrota (ESCOPO §3 "Fim de partida").

const CFG = preload("res://scripts/config/partida.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")
const CFG_CHEFES = preload("res://scripts/config/chefes.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")

var tempo_decorrido: float = 0.0
var poluicao: float = 0.0
var em_andamento: bool = false
var duracao: float = CFG.DURACAO_PARTIDA_SEG
## Loja (ESCOPO §5 Etapa 1.5): "Orla resistente" soma à Poluição máxima e "Barreira de
## areia" reduz a Poluição de cada item que escapa. Perfil zerado = valores do ESCOPO §3.
var poluicao_max: float = CFG.POLUICAO_MAX
var fator_poluicao: float = 1.0
## Itens dos ecopontos (ESCOPO §5 Etapa 2g): protetor solar (fração a menos de Poluição
## quando algo ENCOSTA) e garrafinha (Poluição limpa por segundo). Nunca mexem no erro da triagem.
var protecao_encostar: float = 0.0
var limpeza_por_seg: float = 0.0
## Guarda-sol (ESCOPO §5 Etapa 2.5): Poluição limpa por segundo PARADO há >= 1 s
var sombra_por_seg: float = 0.0
## Quem a Partida olha para saber se o jogador está parado (grupo "jogador"; o teste troca)
var jogador: Node = null
var _na_sombra: bool = false
## Os testes GUT de fluxo desligam isto: trocar de cena dentro do GUT apagaria o próprio teste.
@export var trocar_cena: bool = true


func _ready() -> void:
	duracao = Config.duracao_partida()
	var bonus: Dictionary = Perfil.bonus_partida()
	poluicao_max = CFG.POLUICAO_MAX + float(bonus.get("poluicao_max", 0.0))
	fator_poluicao = maxf(0.0, 1.0 - float(bonus.get("poluicao_escape", 0.0)))
	Eventos.residuo_escapou.connect(_on_residuo_escapou)
	Eventos.triagem_resposta.connect(_on_triagem_resposta)
	Eventos.itens_mudaram.connect(_on_itens_mudaram)
	Eventos.chefe_afundou.connect(func(_id: String) -> void: somar_poluicao(CFG_CHEFES.POLUICAO_AFUNDOU))
	Eventos.chefe_encostou.connect(func() -> void: somar_poluicao(CFG_CHEFES.POLUICAO_ENCOSTAR_CHEFE * (1.0 - protecao_encostar)))
	# Habilidade de chefe que acertou o jogador (só dentro da área avisada): a mesma
	# proteção de "encostar" vale aqui (o golpe é um encontrão com o lixo do chefe)
	Eventos.perigo_atingiu.connect(func(_tipo: String, valor: float) -> void: somar_poluicao(valor * (1.0 - protecao_encostar)))
	em_andamento = true
	Eventos.partida_iniciada.emit()
	Eventos.poluicao_mudou.emit.call_deferred(poluicao, poluicao_max)


# --- Funções puras (testadas no GUT) ---

## Etapa da progressão (0 a 4). Com 300 s, cada etapa = 1 minuto exato (ESCOPO §4).
## Dividir pela duração (e não por 60) mantém as 5 etapas no modo de teste curto.
static func etapa_por_tempo(decorrido: float, duracao_total: float) -> int:
	if duracao_total <= 0.0:
		return 0
	var etapa: int = int(floor(decorrido / duracao_total * CFG.NUM_ETAPAS))
	return clampi(etapa, 0, CFG.NUM_ETAPAS - 1)


## "protecao" = protetor solar: reduz só o "encostou" (o que escapa para a lagoa polui igual).
static func poluicao_do_escape(motivo: String, protecao: float = 0.0) -> float:
	if motivo == "encostou":
		return CFG.POLUICAO_POR_ENCOSTAR * (1.0 - clampf(protecao, 0.0, 1.0))
	return CFG.POLUICAO_POR_ESCAPE


func etapa_atual() -> int:
	return etapa_por_tempo(tempo_decorrido, duracao)


func _process(delta: float) -> void:
	if not em_andamento:
		return
	tempo_decorrido = minf(tempo_decorrido + delta, duracao)
	_limpar(delta)
	Eventos.tempo_mudou.emit(tempo_decorrido, duracao - tempo_decorrido)
	if tempo_decorrido >= duracao:
		terminar(true)


func _on_residuo_escapou(_dados: Dictionary, motivo: String) -> void:
	somar_poluicao(poluicao_do_escape(motivo, protecao_encostar) * fator_poluicao)


func _on_itens_mudaram(_stacks: Dictionary, bonus: Dictionary) -> void:
	protecao_encostar = float(bonus.get("protecao", 0.0))
	limpeza_por_seg = float(bonus.get("limpeza", 0.0))
	sombra_por_seg = float(bonus.get("sombra", 0.0))


## Função pura (testada): Poluição limpa por segundo agora. Garrafinha sempre; guarda-sol
## só com o jogador parado há GUARDA_SOL_PARADO_SEG (ficar parado na horda é o risco).
static func limpeza_atual(garrafinha: float, sombra: float, tempo_parado: float) -> float:
	var total: float = garrafinha
	if sombra > 0.0 and tempo_parado >= CFG_ITENS.GUARDA_SOL_PARADO_SEG:
		total += sombra
	return total


## Garrafinha e guarda-sol: limpam a Poluição devagar (nunca abaixo de zero).
func _limpar(delta: float) -> void:
	if jogador == null and sombra_por_seg > 0.0:
		jogador = get_tree().get_first_node_in_group("jogador")
	var parado: float = float(jogador.get("tempo_parado")) if is_instance_valid(jogador) else 0.0
	var taxa: float = limpeza_atual(limpeza_por_seg, sombra_por_seg, parado)
	_avisar_sombra(taxa > limpeza_por_seg)
	if taxa <= 0.0 or poluicao <= 0.0:
		return
	poluicao = maxf(0.0, poluicao - taxa * delta)
	Eventos.poluicao_mudou.emit(poluicao, poluicao_max)


## O texto "na sombra" aparece uma vez cada vez que o guarda-sol começa a limpar.
func _avisar_sombra(ativo: bool) -> void:
	if ativo and not _na_sombra and is_instance_valid(jogador):
		Eventos.item_ativou.emit("guarda_sol", jogador.global_position)
	_na_sombra = ativo


## ESCOPO §3 item 3: erro ou tempo esgotado na triagem polui ("reciclável no lugar errado
## contamina a coleta"). A "Barreira de areia" da loja NÃO reduz isto: a loja nunca pode
## tirar o peso da decisão certa.
func _on_triagem_resposta(registro: Dictionary) -> void:
	if not bool(registro.get("acerto", false)):
		somar_poluicao(CFG_TRIAGEM.POLUICAO_POR_ERRO_TRIAGEM)


func somar_poluicao(valor: float) -> void:
	if not em_andamento:
		return
	poluicao = minf(poluicao + valor, poluicao_max)
	Eventos.poluicao_mudou.emit(poluicao, poluicao_max)
	if poluicao >= poluicao_max:
		terminar(false)


func terminar(vitoria: bool) -> void:
	if not em_andamento:
		return
	em_andamento = false
	get_tree().paused = false # a tela de resultado nunca pode começar pausada
	Eventos.partida_terminou.emit(vitoria)
	# deferred: trocar de cena no meio de um sinal de física pode apagar nós ainda em uso
	if trocar_cena:
		get_tree().change_scene_to_file.call_deferred(Config.CENAS.RESULTADO)
