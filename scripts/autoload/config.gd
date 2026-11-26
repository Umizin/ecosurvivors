extends Node
## Autoload "Config": porta de entrada única para as constantes de scripts/config/.
## Uso: Config.ARMAS.JATO_ALCANCE, Config.CORES.RGB["azul"].
## Os scripts de regra pura (coleta, ondas, catalogo) fazem preload direto do arquivo de
## config, porque funções "static" são testadas no GUT sem depender de autoload.

const ARENA = preload("res://scripts/config/arena.gd")
const ARMAS = preload("res://scripts/config/armas.gd")
const ARTE = preload("res://scripts/config/arte.gd")
const CENAS = preload("res://scripts/config/cenas.gd")
const TRIAGEM = preload("res://scripts/config/triagem.gd")
const CORES = preload("res://scripts/config/cores.gd")
const FISICA = preload("res://scripts/config/fisica.gd")
const JOGADOR = preload("res://scripts/config/jogador.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const ONDAS = preload("res://scripts/config/ondas.gd")
const PARTIDA = preload("res://scripts/config/partida.gd")
const PROGRESSAO = preload("res://scripts/config/progressao.gd")
const UPGRADES = preload("res://scripts/config/upgrades.gd")


## Duração real da partida. Existe para o modo de teste curto não espalhar "if" pelo código.
func duracao_partida() -> float:
	if PARTIDA.MODO_DEBUG_PARTIDA_CURTA:
		return PARTIDA.DURACAO_DEBUG_SEG
	return PARTIDA.DURACAO_PARTIDA_SEG


func cor_rgb(cor: String) -> Color:
	return CORES.RGB.get(cor, Color.WHITE)
