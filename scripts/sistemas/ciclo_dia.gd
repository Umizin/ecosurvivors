class_name CicloDia
extends Node
## Ciclo de dia e noite da partida (ESCOPO §5 Etapa 2.6). Só aparência: nenhuma regra muda
## com a hora. Começa à tarde, entardece (laranja/rosado) e anoitece (azul) até o fim.
## Lê o relógio da partida (Eventos.tempo_mudou) e avisa o mapa (Eventos.ambiente_mudou), que
## tinge o chão, a lagoa e acende os postes. Os monstrinhos, gemas, objetos do mapa, pets e o
## jogador (grupo "luz_entidades" em cenas/jogo.tscn) escurecem BEM menos que o cenário: o
## jogo é de reconhecer objetos, e eles precisam continuar fáceis de ver à noite.
## Menu, HUD e triagem ficam em CanvasLayers próprias: não são afetados.
## Por que modulate nos nós e não um CanvasModulate: o CanvasModulate tinge o canvas inteiro
## (inclusive os textos "+10" e o brilho das luzes); com modulate, cada camada tem a sua cor.

const AMB = preload("res://scripts/config/ambiente.gd")

var fracao: float = 0.0


func _ready() -> void:
	Eventos.tempo_mudou.connect(_on_tempo_mudou)
	aplicar.call_deferred(0.0) # o mapa já nasce na luz da tarde


func _on_tempo_mudou(decorrido: float, restante: float) -> void:
	var total: float = decorrido + restante
	aplicar(decorrido / total if total > 0.0 else 0.0)


func aplicar(nova_fracao: float) -> void:
	fracao = clampf(nova_fracao, 0.0, 1.0)
	var cor_ent: Color = cor_na_curva(AMB.CORES_ENTIDADES, fracao)
	for n in get_tree().get_nodes_in_group(AMB.GRUPO_LUZ_ENTIDADES):
		if n is CanvasItem:
			(n as CanvasItem).modulate = cor_ent
	Eventos.ambiente_mudou.emit(cor_na_curva(AMB.CORES_CENARIO, fracao), cor_na_curva(AMB.CORES_LAGOA, fracao), noite(fracao), fracao)


# --- Funções puras (testadas no GUT) ---

## Cor na curva por fração da partida: interpola em linha reta entre as duas chaves vizinhas
## (AMB.CHAVES_CICLO). Antes da 1ª chave, a 1ª cor; depois da última, a última.
static func cor_na_curva(cores: Array[Color], f: float) -> Color:
	var chaves: Array[float] = AMB.CHAVES_CICLO
	if f <= chaves[0]:
		return cores[0]
	for i in range(1, chaves.size()):
		if f <= chaves[i]:
			var t: float = (f - chaves[i - 1]) / (chaves[i] - chaves[i - 1])
			return cores[i - 1].lerp(cores[i], t)
	return cores[cores.size() - 1]


## "Quanto é noite" (0 a 1): 0 até INICIO_NOITE, 1 a partir de NOITE_COMPLETA.
static func noite(f: float) -> float:
	return clampf((f - AMB.INICIO_NOITE) / (AMB.NOITE_COMPLETA - AMB.INICIO_NOITE), 0.0, 1.0)


## O poste de número "indice" (da esquerda para a direita) já está aceso nesta fração?
## Acendem em sequência ao longo da orla, a partir de LIMIAR_POSTES.
static func poste_aceso(f: float, indice: int) -> bool:
	return f >= AMB.LIMIAR_POSTES + indice * AMB.ATRASO_ENTRE_POSTES
