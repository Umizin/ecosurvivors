class_name Vento
extends Node
## Vento suave da orla (ESCOPO §5 Etapa 2.6). Só aparência. Guarda 3 materiais de shader
## COMPARTILHADOS (vegetação, bandeira do poste novo e as duas redes de vôlei) e, a cada quadro, só atualiza
## a "rajada" (um número) neles: o balanço em si roda na placa de vídeo, então 40 árvores
## custam o mesmo que 1. A fase de cada objeto vem da posição dele no mundo (no shader).
## Números em scripts/config/ambiente.gd.

const AMB = preload("res://scripts/config/ambiente.gd")
const SHADER_VEGETACAO = preload("res://shaders/vento_vegetacao.gdshader")
const SHADER_TECIDO = preload("res://shaders/vento_tecido.gdshader")

var material_vegetacao: ShaderMaterial = null
var material_bandeira: ShaderMaterial = null
var material_rede: ShaderMaterial = null
## Rede da arte antiga (outro desenho: outra região de malha)
var material_rede_antiga: ShaderMaterial = null
## 0 a 1: força da rajada agora (envelope suave)
var rajada: float = 0.0
var _rng := RandomNumberGenerator.new()
var _proxima_rajada: float = 0.0
var _relogio: float = 0.0


func _init() -> void:
	_rng.seed = AMB.SEMENTE_VENTO
	material_vegetacao = ShaderMaterial.new()
	material_vegetacao.shader = SHADER_VEGETACAO
	material_vegetacao.set_shader_parameter("inclinacao", AMB.INCLINACAO_VENTO)
	material_vegetacao.set_shader_parameter("velocidade", AMB.VELOCIDADE_VENTO)
	material_vegetacao.set_shader_parameter("fase_por_px", AMB.FASE_POR_PX)
	material_vegetacao.set_shader_parameter("ganho_rajada", AMB.GANHO_RAJADA)
	material_bandeira = _material_tecido(AMB.REGIAO_BANDEIRA, AMB.ModoTecido.BANDEIRA)
	material_rede = _material_tecido(AMB.REGIAO_REDE, AMB.ModoTecido.REDE)
	material_rede_antiga = _material_tecido(AMB.REGIAO_REDE_ANTIGA, AMB.ModoTecido.REDE)
	_proxima_rajada = _rng.randf_range(AMB.RAJADA_MIN_SEG, AMB.RAJADA_MAX_SEG)


func _material_tecido(regiao: Vector4, modo: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER_TECIDO
	m.set_shader_parameter("regiao", regiao)
	m.set_shader_parameter("modo", modo)
	m.set_shader_parameter("amplitude_px", AMB.AMPLITUDE_TECIDO_PX)
	m.set_shader_parameter("velocidade", AMB.VELOCIDADE_TECIDO)
	m.set_shader_parameter("ondas", AMB.ONDAS_TECIDO)
	m.set_shader_parameter("fase_por_px", AMB.FASE_POR_PX)
	m.set_shader_parameter("ganho_rajada", AMB.GANHO_RAJADA_TECIDO)
	return m


func _process(delta: float) -> void:
	_relogio += delta
	if _relogio >= _proxima_rajada + AMB.RAJADA_DURACAO_SEG:
		_proxima_rajada = _relogio + _rng.randf_range(AMB.RAJADA_MIN_SEG, AMB.RAJADA_MAX_SEG)
	rajada = envelope_rajada(_relogio - _proxima_rajada)
	for m in [material_vegetacao, material_bandeira, material_rede, material_rede_antiga]:
		(m as ShaderMaterial).set_shader_parameter("rajada", rajada)


# --- Funções puras (testadas no GUT; espelham a conta do shader) ---

## Força da rajada "t" segundos depois de ela começar: 0 antes e depois; meia senoide durante
## (sobe e desce suave, sem tranco).
static func envelope_rajada(t: float) -> float:
	if t <= 0.0 or t >= AMB.RAJADA_DURACAO_SEG:
		return 0.0
	return sin(PI * t / AMB.RAJADA_DURACAO_SEG)


## Inclinação da copa no instante "tempo", para um objeto com a fase "fase" (= x * FASE_POR_PX).
static func inclinacao(tempo: float, fase: float, forca_rajada: float) -> float:
	return AMB.INCLINACAO_VENTO * sin(tempo * AMB.VELOCIDADE_VENTO + fase) + AMB.GANHO_RAJADA * forca_rajada


## Quanto um ponto "altura" px acima do pé anda para o lado. No pé (altura 0) é sempre 0:
## a árvore balança mas não sai do lugar.
static func deslocamento_x(altura: float, k: float) -> float:
	return maxf(altura, 0.0) * k
