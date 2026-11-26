extends RefCounted
## Itens dos ecopontos (ESCOPO §5 Etapa 2g, 2026-11-24). Cada item é um objeto da praia que
## dá um bônus pequeno; itens ACUMULAM (stacks) e cada cópia vale
## bonus × multiplicador da raridade (config/upgrades.gd MULT_RARIDADE).
## Nenhum item faz a triagem pelo jogador: todos mexem só no combate e na Poluição do
## combate (.claude/rules/jogo-serio.md). O erro da triagem continua poluindo igual.

const PASTA := "res://assets/itens/"
# Ordem na HUD, na loja e no sorteio
const ORDEM: Array[String] = [
	"chinelo", "protetor_solar", "garrafinha", "bone", "oculos_sol", "luva", "sacola_retornavel", "apito",
	# ESCOPO §5 Etapa 2.5 (2026-11-25): 12 itens novos, com raridade BASE fixa
	"relogio", "cofrinho", "megafone", "chave_grifo", "chave_ecoponto", "figa", "peneira",
	"guarda_sol", "mochila", "pimenta", "chinelada", "aspirador",
]
# efeito = chave do bônus (Itens.bonus_dos_itens). bonus = valor de 1 cópia comum.
#   velocidade/area/cadencia/ima/dano: fração somada (0,06 = +6%)
#   protecao: fração a menos de Poluição quando um monstrinho ou chefe encosta
#   limpeza: Poluição limpa por segundo
#   critico: chance de golpe crítico (dano × MULT_CRITICO)
const ITENS := {
	"chinelo": {"nome": "Chinelo", "efeito": "velocidade", "bonus": 0.06},
	"protetor_solar": {"nome": "Protetor solar", "efeito": "protecao", "bonus": 0.12},
	"garrafinha": {"nome": "Garrafinha reutilizável", "efeito": "limpeza", "bonus": 0.04},
	"bone": {"nome": "Boné", "efeito": "area", "bonus": 0.08},
	"oculos_sol": {"nome": "Óculos de sol", "efeito": "critico", "bonus": 0.06},
	"luva": {"nome": "Luva de coleta", "efeito": "dano", "bonus": 0.12},
	"sacola_retornavel": {"nome": "Sacola retornável", "efeito": "ima", "bonus": 0.15},
	"apito": {"nome": "Apito", "efeito": "cadencia", "bonus": 0.06},
	# --- ESCOPO §5 Etapa 2.5: itens novos. "raridade" = raridade BASE fixa: o item não sorteia
	# raridade, cada cópia vale exatamente "bonus" e o sorteio do ecoponto usa a raridade base
	# como peso (lendários são raros). Nenhum deles toca na triagem.
	#   sorte: mais peso para as raridades altas (cartas e itens), ver Upgrades.pesos_com_sorte
	#   xp: fração a mais de XP das gemas
	#   bueiro: fração a mais na velocidade da carga do bueiro (e a carta vem melhor)
	#   ecoponto_gratis: chance de o ecoponto pago abrir sem cobrar
	#   tampinhas: fração a mais na chance de o monstrinho soltar tampinha
	#   projeteis: +N projéteis nas armas (o que é projétil em cada arma: config/armas.gd)
	#   dano_chefe: fração a mais de dano nos chefes
	#   gema_extra: chance de o monstrinho soltar uma 2ª gema igual
	#   sombra: Poluição limpa por segundo PARADO há pelo menos GUARDA_SOL_PARADO_SEG
	#   explosao: chance de o golpe explodir em área (PIMENTA_RAIO)
	#   chinelada: chance de o golpe dar dano × MULT_CHINELADA
	#   aspirador: cópias; a cada ASPIRADOR_INTERVALO_SEG / cópias puxa todas as gemas e tampinhas
	"relogio": {"nome": "Relógio de pulso", "efeito": "xp", "bonus": 0.08, "raridade": "comum"},
	"cofrinho": {"nome": "Cofrinho", "efeito": "tampinhas", "bonus": 0.15, "raridade": "comum"},
	"megafone": {"nome": "Megafone", "efeito": "dano_chefe", "bonus": 0.15, "raridade": "comum"},
	"chave_grifo": {"nome": "Chave de grifo", "efeito": "bueiro", "bonus": 0.25, "raridade": "comum"},
	"chave_ecoponto": {"nome": "Chave do ecoponto", "efeito": "ecoponto_gratis", "bonus": 0.10, "raridade": "comum"},
	"figa": {"nome": "Figa", "efeito": "sorte", "bonus": 0.20, "raridade": "incomum"},
	"peneira": {"nome": "Peneira", "efeito": "gema_extra", "bonus": 0.12, "raridade": "incomum"},
	"guarda_sol": {"nome": "Guarda-sol", "efeito": "sombra", "bonus": 0.3, "raridade": "incomum"},
	"mochila": {"nome": "Mochila", "efeito": "projeteis", "bonus": 1.0, "raridade": "rara"},
	"pimenta": {"nome": "Pimenta biquinho", "efeito": "explosao", "bonus": 0.25, "raridade": "lendaria"},
	"chinelada": {"nome": "Chinelada", "efeito": "chinelada", "bonus": 0.02, "raridade": "lendaria"},
	"aspirador": {"nome": "Aspirador de pó", "efeito": "aspirador", "bonus": 1.0, "raridade": "lendaria"},
}
# Texto do efeito; %s recebe o valor já multiplicado pela raridade
const TEXTO_EFEITO := {
	"velocidade": "+%s de velocidade",
	"protecao": "-%s de Poluição quando o lixo encosta",
	"limpeza": "limpa %s de Poluição por segundo",
	"area": "+%s de área das armas",
	"critico": "+%s de chance de crítico (dano x2)",
	"dano": "+%s de dano",
	"ima": "+%s de alcance do ímã",
	"cadencia": "+%s de cadência",
	"sorte": "+%s de sorte (cartas e itens raros)",
	"xp": "+%s de XP",
	"bueiro": "bueiro carrega %s mais rápido e dá carta melhor",
	"ecoponto_gratis": "%s de chance de abrir o ecoponto de graça",
	"tampinhas": "+%s de tampinhas",
	"projeteis": "+%s projétil em todas as armas",
	"dano_chefe": "+%s de dano nos chefes",
	"gema_extra": "%s de chance de gema extra",
	"sombra": "parado por 1 s, limpa %s de Poluição por segundo",
	"explosao": "%s de chance de o golpe explodir em área",
	"chinelada": "%s de chance de CHINELADA (dano x20)",
	"aspirador": "a cada %s s puxa todas as gemas e tampinhas",
}
# Efeitos mostrados como porcentagem (os outros como número com 2 casas)
const EFEITOS_PORCENTAGEM: Array[String] = ["velocidade", "protecao", "area", "critico", "dano", "ima", "cadencia",
	"sorte", "xp", "bueiro", "ecoponto_gratis", "tampinhas", "dano_chefe", "gema_extra", "explosao", "chinelada"]
# Efeitos mostrados como número inteiro (o aspirador mostra o intervalo, ver descricao_item)
const EFEITOS_INTEIROS: Array[String] = ["projeteis", "aspirador"]
# Tetos: muitos itens iguais não podem zerar a Poluição do combate nem virar crítico sempre
const TETO := {
	"protecao": 0.6,
	"critico": 0.5,
	"limpeza": 0.3,
}
# ESCOPO §5 Etapa 2.5: máximo de cópias de cada item novo. Chegou no máximo, o item SAI do
# sorteio do ecoponto (vem outro). Os números seguram os efeitos fortes: chinelada 3 cópias
# = 6% dos golpes; pimenta 2 = 50%; mochila 2 = +2 projéteis; sorte 3 = +60%.
const MAX_COPIAS := {
	"relogio": 5, "cofrinho": 4, "megafone": 4, "chave_grifo": 3, "chave_ecoponto": 3,
	"figa": 3, "peneira": 4, "guarda_sol": 2, "mochila": 2, "pimenta": 2, "chinelada": 3,
	"aspirador": 2,
}

# --- Sorteio do item no ecoponto (ESCOPO §5 Etapa 2.5) ---
# Peso de cada item pela raridade BASE (os 8 itens antigos contam como "comum"; a raridade
# deles continua sorteada depois, como antes). Lendário = 1/5 da chance de um comum.
const RARIDADE_BASE_ANTIGOS: String = "comum"
const PESO_ITEM_POR_RARIDADE := {"comum": 10.0, "incomum": 6.0, "rara": 4.0, "epica": 3.0, "lendaria": 2.0}
# Ecoponto GRÁTIS do chefe: soma esta sorte ao sorteio do item (o chefe é o lugar do lendário)
const SORTE_ECOPONTO_CHEFE: float = 1.0
# Bueiro com a chave de grifo: a rodada de cartas usa estes pesos (config/upgrades.gd)
const QUALIDADE_BUEIRO_GRIFO: String = "bueiro_grifo"

# --- Números dos efeitos novos ---
# Guarda-sol: precisa estar parado (sem apertar direção) há este tempo
const GUARDA_SOL_PARADO_SEG: float = 1.0
# Pimenta: raio da explosão em volta do monstrinho golpeado (px)
const PIMENTA_RAIO: float = 70.0
# Chinelada: dano do golpe × isto
const MULT_CHINELADA: float = 20.0
const TREMOR_CHINELADA: float = 6.0
const DURACAO_TREMOR_CHINELADA_SEG: float = 0.2
# Aspirador: intervalo com 1 cópia (2 cópias = metade)
const ASPIRADOR_INTERVALO_SEG: float = 24.0
# Peneira: a 2ª gema nasce um pouco ao lado da 1ª (px)
const PENEIRA_DESLOCAMENTO := Vector2(14.0, -8.0)
# Texto que aparece no mundo quando um item "ativa" (Eventos.item_ativou)
const TEXTO_ATIVOU := {
	"chinelada": "CHINELADA!",
	"pimenta": "ARDEU!",
	"chave_ecoponto": "DE GRAÇA!",
	"aspirador": "VRUUUM!",
	"guarda_sol": "Na sombra: limpando a orla",
}
const COR_TEXTO_CHINELADA := Color(1.0, 0.95, 0.35)
const TAMANHO_FONTE_CHINELADA: int = 44
# Laranja-pimenta: não é cor de lixeira do jogo (as 6 cores da triagem ficam só na triagem)
const COR_PIMENTA := Color(1.0, 0.5, 0.15)
const PARTICULAS_PIMENTA: int = 14
const VELOCIDADE_PARTICULAS_PIMENTA: float = 220.0
# ESCOPO §5 Etapa 2g: crítico simples = dano × 2
const MULT_CRITICO: float = 2.0

# Popup "Item obtido!" na HUD
const DURACAO_POPUP_ITEM_SEG: float = 2.8
const ESCALA_ICONE_POPUP: float = 4.0
const ESCALA_ICONE_HUD_ITEM: float = 2.0
const FONTE_POPUP_TITULO: int = 26
const FONTE_POPUP_TEXTO: int = 18
const FONTE_CONTADOR_ITEM: int = 14
