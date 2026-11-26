class_name Moedas
extends RefCounted
## Moedas de reciclagem ganhas no fim da partida (ESCOPO §5 Etapa 1.5).
## Função pura: a Telemetria usa para o JSON e o Perfil usa para creditar; os dois chegam
## no mesmo número porque é a mesma conta.
## Só o desempenho conta (acertos na triagem, tempo, triagens perfeitas, dourados, vitória):
## não existe outro jeito de ganhar moeda (sem compra, sem bônus diário).

const CFG = preload("res://scripts/config/meta.gd")


## resumo = {acertos (da triagem), tempo_seg, triagens_perfeitas, dourados_acertados, vitoria,
## chefes_derrotados, chefe_final_derrotado}
@warning_ignore("integer_division") # moeda é inteira: sobra de acertos/segundos não vira moeda
static func calcular(resumo: Dictionary) -> int:
	var acertos: int = maxi(0, int(resumo.get("acertos", 0)))
	var segundos: int = maxi(0, int(resumo.get("tempo_seg", 0.0)))
	var total: int = acertos / CFG.ACERTOS_POR_MOEDA
	total += segundos / CFG.SEGUNDOS_POR_MOEDA
	total += maxi(0, int(resumo.get("triagens_perfeitas", 0))) * CFG.MOEDAS_POR_TRIAGEM_PERFEITA
	total += maxi(0, int(resumo.get("dourados_acertados", 0))) * CFG.MOEDAS_POR_DOURADO
	if bool(resumo.get("vitoria", false)):
		total += CFG.BONUS_VITORIA
	# ESCOPO §5 Etapa 2i: chefes derrotados e o bônus grande do chefe final
	total += maxi(0, int(resumo.get("chefes_derrotados", 0))) * CFG.MOEDAS_POR_CHEFE
	if bool(resumo.get("chefe_final_derrotado", false)):
		total += CFG.BONUS_CHEFE_FINAL
	return total
