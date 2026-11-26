extends RefCounted
## Meta-progressão entre partidas (ESCOPO §5 Etapa 1.5): perfil salvo, moedas de
## reciclagem, loja de melhorias permanentes, personagens e álbum de figurinhas.
## Ética (ESCOPO §6, GDD §8): sem dinheiro real, sem anúncio, sem "volte amanhã".
## As moedas vêm SÓ do desempenho na partida (acertos na triagem, tempo, triagens perfeitas,
## dourados).
## Os efeitos da loja são PEQUENOS (<= 5% por nível): a habilidade de separar continua
## sendo o que decide a partida (o bot "certo" sem loja já vence).

# --- Perfil ---
const ARQUIVO_PERFIL := "user://perfil.json"
# Testes GUT e o bot de simulação usam OUTRO arquivo (nunca apagam o perfil real)
const ARQUIVO_PERFIL_TESTE := "user://perfil_teste.json"
const VERSAO_PERFIL: int = 1
# Pasta onde a Telemetria grava o JSON de cada partida (ESCOPO §7 "Métricas")
const PASTA_PARTIDAS := "user://partidas/"
# Partidas do bot de simulação e dos testes (não misturam com as partidas de gente)
const PASTA_PARTIDAS_TESTE := "user://partidas_teste/"

# --- Moedas ganhas no fim da partida (ESCOPO §5 Etapa 1.5) ---
# moedas = acertos na triagem / ACERTOS_POR_MOEDA + segundos / SEGUNDOS_POR_MOEDA
#        + triagens perfeitas × MOEDAS_POR_TRIAGEM_PERFEITA + dourados × MOEDAS_POR_DOURADO
#        + BONUS_VITORIA (se venceu), arredondado para baixo
# Erro não tira moeda (sem punição dupla: o erro já zera o combo e polui).
# Ciclo de 2026-11-22: os acertos agora são da triagem (~40-70 por partida, antes eram
# centenas de itens recolhidos), por isso 2 acertos por moeda e não 10.
const ACERTOS_POR_MOEDA: int = 2
const SEGUNDOS_POR_MOEDA: int = 10
const MOEDAS_POR_TRIAGEM_PERFEITA: int = 5
const MOEDAS_POR_DOURADO: int = 5
const BONUS_VITORIA: int = 30
# ESCOPO §5 Etapa 2i: cada chefe derrotado dá moedas; o chefe final (Ilha de Lixo, aos
# 4:30) derrotado antes do fim dá um bônus grande
const MOEDAS_POR_CHEFE: int = 15
const BONUS_CHEFE_FINAL: int = 40

# --- Loja: melhorias permanentes ---
# preço do próximo nível = PRECO_BASE × CRESCIMENTO_PRECO ^ nível_atual (arredondado)
const CRESCIMENTO_PRECO: float = 1.5
# Ordem em que aparecem na loja (= id do ícone assets/ui/icones/loja_<id>.png)
const ORDEM_LOJA: Array[String] = ["velocidade", "ima", "xp", "poluicao", "vida", "reroll"]
# bonus_por_nivel: somado por nível comprado (velocidade 0,03 = +3% por nível)
const LOJA := {
	"velocidade": {"nome": "Chinelo veloz", "descricao": "+3% de velocidade por nível.",
		"preco_base": 80, "nivel_max": 5, "bonus_por_nivel": 0.03},
	"ima": {"nome": "Ímã reforçado", "descricao": "+5% de alcance do ímã por nível.",
		"preco_base": 80, "nivel_max": 5, "bonus_por_nivel": 0.05},
	"xp": {"nome": "Olho treinado", "descricao": "+4% de XP das gemas por nível.",
		"preco_base": 100, "nivel_max": 5, "bonus_por_nivel": 0.04},
	"poluicao": {"nome": "Barreira de areia", "descricao": "Lixo que escapa polui 4% menos por nível.",
		"preco_base": 120, "nivel_max": 3, "bonus_por_nivel": 0.04},
	"vida": {"nome": "Orla resistente", "descricao": "+5 de Poluição máxima por nível (base 100).",
		"preco_base": 120, "nivel_max": 3, "bonus_por_nivel": 5.0},
	"reroll": {"nome": "Trocar cartas", "descricao": "+1 troca das cartas de level-up por partida (tecla R).",
		"preco_base": 150, "nivel_max": 3, "bonus_por_nivel": 1.0},
}

# --- Itens dos ecopontos (ESCOPO §5 Etapa 2g) ---
# Só os itens DESBLOQUEADOS entram no sorteio dos ecopontos. Estes já vêm liberados
# (ESCOPO §5 Etapa 2.5: + relógio, cofrinho e megafone, os comuns mais simples).
const ITENS_INICIAIS: Array[String] = ["chinelo", "luva", "sacola_retornavel", "relogio", "cofrinho", "megafone"]
# Preço (pontos de reciclagem = moedas) para desbloquear os outros
const PRECO_ITEM := {
	"protetor_solar": 120,
	"garrafinha": 150,
	"bone": 120,
	"oculos_sol": 180,
	"apito": 150,
	# ESCOPO §5 Etapa 2.5: itens novos (mais caros quanto maior a raridade base)
	"chave_grifo": 150,
	"chave_ecoponto": 150,
	"figa": 220,
	"peneira": 200,
	"guarda_sol": 200,
	"mochila": 300,
	"pimenta": 400,
	"chinelada": 400,
	"aspirador": 380,
}

# --- Personagens (ESCOPO §5 Etapa 1.5 e 2d) ---
# Cada personagem começa com a SUA arma ("arma", id de config/armas.gd) e tem um bônus
# passivo pequeno. Destravar um personagem coloca a arma dele no sorteio de cartas de TODOS
# (Loja.armas_liberadas). Os bônus somam ao multiplicador (0,06 = +6%) e ficam pequenos:
# a triagem continua decidindo a partida.
const PERSONAGEM_INICIAL := "gari"
const ORDEM_PERSONAGENS: Array[String] = ["gari", "catadora", "salva_vidas", "jogadora_volei", "surfista", "ciclista"]
const PERSONAGENS := {
	# ESCOPO §5 Etapa 2.5: o gari começa com a vassoura (o jato continua sempre no sorteio)
	"gari": {"nome": "Gari da orla", "descricao": "Equilibrado. Começa varrendo a areia com a vassoura.",
		"preco": 0, "arma": "vassoura", "bonus": {}},
	"catadora": {"nome": "Catadora", "descricao": "Ímã maior: +20% de alcance para as gemas.",
		"preco": 300, "arma": "rede", "bonus": {"ima": 0.20}},
	"salva_vidas": {"nome": "Salva-vidas", "descricao": "Reflexo rápido: armas disparam 8% mais rápido.",
		"preco": 300, "arma": "boia", "bonus": {"cadencia": 0.08}},
	"jogadora_volei": {"nome": "Jogadora de vôlei", "descricao": "Mais área: +10% no tamanho dos golpes de área.",
		"preco": 400, "arma": "bola_volei", "bonus": {"area": 0.10}},
	"surfista": {"nome": "Surfista", "descricao": "Mais dano: +10% de dano em todas as armas.",
		"preco": 450, "arma": "onda", "bonus": {"dano": 0.10}},
	"ciclista": {"nome": "Ciclista", "descricao": "Mais velocidade: +10% para andar.",
		"preco": 400, "arma": "sino", "bonus": {"velocidade": 0.10}},
}
# Texto do bônus na tela de seleção (chave do bônus -> nome curto)
const NOME_BONUS := {"ima": "ímã", "cadencia": "cadência", "area": "área", "dano": "dano", "velocidade": "velocidade"}
# Arte do personagem: <pasta><id>_folha.png (layout 160x128 do jogador) e <id>_retrato.png
const PASTA_PERSONAGENS := "res://assets/personagens/"

# --- Pets (ESCOPO §5 Etapa 2h): fauna da lagoa, fraquinhos. Comprados na loja; 1 por
# partida, escolhido na tela de seleção (ou nenhum). Comportamento em config/pets.gd.
const ORDEM_PETS: Array[String] = ["capivara", "garca", "caranguejo", "tartaruga"]
const SEM_PET: String = ""
const PETS := {
	"capivara": {"nome": "Capivara", "descricao": "Dá uma cabeçada devagar no monstrinho mais perto.", "preco": 150},
	"garca": {"nome": "Garça", "descricao": "Bica de longe um monstrinho por vez.", "preco": 200},
	"caranguejo": {"nome": "Caranguejo", "descricao": "Belisca quem chega perto de você.", "preco": 150},
	"tartaruga": {"nome": "Tartaruga", "descricao": "Busca gemas e tampinhas para você.", "preco": 250},
}

# --- Álbum de resíduos ---
const ARQUIVO_CURIOSIDADES := "res://dados/curiosidades.json"
# Limites de texto combinados com o especialista-residuos
const MAX_CHARS_CURIOSIDADE: int = 140
const MAX_CHARS_DICA: int = 70
const TEXTO_SEM_CURIOSIDADE := "Curiosidade em breve."
