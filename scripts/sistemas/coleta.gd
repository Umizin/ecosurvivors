class_name Coleta
extends Node
## Combate SEM cor (ESCOPO §3 itens 1 e 2, ciclo revisado em 2026-11-22).
## Todo golpe de toda arma chega aqui (Eventos.golpe) e só este script decide o que acontece:
## tira resistência; zerou = item destruído -> vai para a sacola e solta uma gema de XP.
## Por que não existe mais "cor errada" aqui: o playtest mostrou que trocar de cor no meio
## da horda era difícil e pouco divertido. A decisão de lixeira foi para a TRIAGEM
## (scripts/sistemas/triagem.gd), onde ela é medida sem ruído de mira.
##
## Etapa 2 (2026-11-24): o dano passa pelos multiplicadores (luva, raridade das cartas da
## arma) e pelo crítico (óculos de sol); o monstrinho destruído pode soltar uma TAMPINHA; o
## CHEFE zerado não vai para a sacola: vira "chefe derrotado" (Chefes paga a recompensa).
##
## Etapa 2.5 (2026-11-25), itens novos que mexem no golpe: megafone (+dano em chefe),
## chinelada (chance de dano x20), pimenta (chance de o golpe explodir em área) e cofrinho
## (+chance de tampinha). Todos são do COMBATE: nenhum decide a lixeira.

const CFG_ITENS = preload("res://scripts/config/itens.gd")
const CFG_MAPA = preload("res://scripts/config/mapa.gd")
## Origem dos golpes da explosão da pimenta (aparece na Telemetria como "destruído por")
const ORIGEM_PIMENTA: String = "pimenta"

## Atributos atuais (Upgrades.calcular_atributos): dano, critico, dano_arma
var mult_dano: float = 1.0
var chance_critico: float = 0.0
var mult_dano_arma: Dictionary = {}
## Bônus dos itens dos ecopontos (Itens.bonus_dos_itens): dano_chefe, chinelada, explosao, tampinhas
var bonus_itens: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	Eventos.golpe.connect(processar_impacto)
	Eventos.atributos_mudaram.connect(_on_atributos_mudaram)
	Eventos.itens_mudaram.connect(func(_s: Dictionary, bonus: Dictionary) -> void: bonus_itens = bonus)


## Usado pelo bot de simulação para repetir a mesma partida.
func definir_semente(semente: int) -> void:
	_rng.seed = semente


# --- Funções puras (testadas no GUT) ---

## Dano final de um golpe. O dano das armas é inteiro (1, 2...) e os bônus são frações
## (+12%): a parte quebrada vira +1 de dano COM essa chance (1,3 = 1 sempre e +1 em 30%
## dos golpes). Assim a média é exata sem mudar a resistência para número quebrado.
## Devolve {dano, critico}.
static func dano_final(base: int, mult: float, chance_crit: float, rng: RandomNumberGenerator) -> Dictionary:
	var valor: float = base * maxf(mult, 0.0)
	var critico: bool = chance_crit > 0.0 and rng.randf() < chance_crit
	if critico:
		valor *= CFG_ITENS.MULT_CRITICO
	var inteiro: int = int(floor(valor))
	var resto: float = valor - inteiro
	if resto > 0.0 and rng.randf() < resto:
		inteiro += 1
	return {"dano": maxi(1, inteiro), "critico": critico}


static func solta_tampinha(rng: RandomNumberGenerator, chance: float = CFG_MAPA.CHANCE_TAMPINHA) -> bool:
	return rng.randf() < chance


## Sorteio de uma chance de item. Chance zero NÃO gasta o rng: sem o item, as partidas com
## semente fixa continuam iguais às de antes.
static func rolar(chance: float, rng: RandomNumberGenerator) -> bool:
	return chance > 0.0 and rng.randf() < chance


## Multiplicador do golpe vindo dos itens: megafone (só em chefe) e chinelada (sorteada).
## Devolve {mult, chinelada}.
static func mult_itens(e_chefe: bool, bonus: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var mult: float = 1.0
	if e_chefe:
		mult *= 1.0 + float(bonus.get("dano_chefe", 0.0))
	var chinelada: bool = rolar(float(bonus.get("chinelada", 0.0)), rng)
	if chinelada:
		mult *= CFG_ITENS.MULT_CHINELADA
	return {"mult": mult, "chinelada": chinelada}


# --- Golpes ---

func processar_impacto(residuo: Node2D, origem: String, dano: int) -> void:
	var item := residuo as Residuo
	if item == null or not item.pode_ser_coletado():
		return
	var mult: float = mult_dano * float(mult_dano_arma.get(origem, 1.0))
	# A explosão da pimenta não dispara chinelada nem outra pimenta (sem reação em cadeia)
	var da_pimenta: bool = origem == ORIGEM_PIMENTA
	var bonus: Dictionary = {"dano_chefe": bonus_itens.get("dano_chefe", 0.0)} if da_pimenta else bonus_itens
	var extra: Dictionary = mult_itens(item is Chefe, bonus, _rng)
	mult *= float(extra["mult"])
	var golpe: Dictionary = dano_final(dano, mult, chance_critico, _rng)
	if golpe["critico"]:
		Eventos.golpe_critico.emit(item.global_position)
	if extra["chinelada"]:
		Eventos.item_ativou.emit("chinelada", item.global_position)
	var pos: Vector2 = item.global_position
	if item.receber_dano(int(golpe["dano"])):
		_destruir(item, origem)
	if not da_pimenta and rolar(float(bonus_itens.get("explosao", 0.0)), _rng):
		explodir_pimenta(pos, dano, item)


## Pimenta biquinho: o golpe explode e acerta todos em volta (menos quem levou o golpe).
## O dano da explosão é o dano BASE do golpe (os bônus entram de novo em processar_impacto).
func explodir_pimenta(centro: Vector2, dano: int, quem_levou: Node2D = null) -> int:
	Eventos.item_ativou.emit("pimenta", centro)
	var atingidos: int = 0
	for r in ArmaBase.dentro_do_raio(centro, get_tree().get_nodes_in_group("residuos"), CFG_ITENS.PIMENTA_RAIO):
		if r == quem_levou:
			continue
		processar_impacto(r, ORIGEM_PIMENTA, dano)
		atingidos += 1
	return atingidos


func _destruir(item: Residuo, origem: String) -> void:
	if item is Chefe:
		# O chefe não vai para a sacola: a recompensa dele é paga pelo sistema Chefes
		var chefe := item as Chefe
		Eventos.chefe_derrotado.emit(chefe.id_chefe, chefe.global_position)
		chefe.recolher()
		return
	# dados_efetivos: leva a marca "dourado" para a sacola (o bônus é pago na triagem)
	Eventos.residuo_destruido.emit(item.dados_efetivos(), item.global_position, origem, item.xp_valor())
	# Cofrinho: +X% na chance de tampinha
	if solta_tampinha(_rng, CFG_MAPA.CHANCE_TAMPINHA * (1.0 + float(bonus_itens.get("tampinhas", 0.0)))):
		Eventos.tampinha_solta.emit(item.global_position)
	item.recolher()


func _on_atributos_mudaram(atributos: Dictionary) -> void:
	mult_dano = float(atributos.get("dano", 1.0))
	chance_critico = float(atributos.get("critico", 0.0))
	mult_dano_arma = atributos.get("dano_arma", {})
