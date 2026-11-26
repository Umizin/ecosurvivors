extends RefCounted
## As armas do jogador (ESCOPO §3 itens 1 e 5).
## Ciclo revisado em 2026-11-22: no combate as armas atingem QUALQUER resíduo (sem cor).
## A decisão de lixeira mora na triagem; as cartas (e por isso as armas) dependem do
## resultado dela, então a arma forte continua sendo fruto de separar certo.
## Arrays "por nível": índice 0 = nível 1 ... índice 4 = nível 5.

# ESCOPO §3 item 6: uma arma sobe até o nível 5
const NIVEL_MAX: int = 5
# ESCOPO §3 item 6: quantas armas diferentes o jogador pode carregar ao mesmo tempo.
# Na Etapa 1 existem 3 armas, então o limite só passa a valer na Etapa 2 (pá, drone, maré).
const LIMITE_ARMAS: int = 3
# ESCOPO §5 Etapa 2.5 (2026-11-25): o gari passou a começar com a VASSOURA (combina com o
# personagem). Cada personagem tem a sua (config/meta.gd PERSONAGENS "arma"); esta é só a
# reserva quando o perfil aponta um personagem que não existe.
const ARMA_INICIAL: String = "vassoura"
# Ordem em que as armas aparecem nas cartas e no HUD (= id usado em todo o código)
const ORDEM: Array[String] = ["jato", "vassoura", "rede", "boia", "bola_volei", "onda", "sino"]
# Armas que estão SEMPRE no sorteio das cartas. As outras (as armas iniciais dos personagens
# novos) só entram quando o personagem dono é destravado na loja (ESCOPO §5 Etapa 2d).
const ARMAS_SEMPRE_LIBERADAS: Array[String] = ["jato", "vassoura", "rede"]
# Cor PRÓPRIA de cada arma (projéteis e efeitos). Nenhuma é cor de lixeira de propósito:
# a cor de lixeira só aparece na triagem, onde ela é a informação que importa.
const COR_ARMA := {
	"jato": Color(0.55, 0.95, 1.0),         # água (ciano claro)
	"mangueira": Color(0.55, 0.95, 1.0),
	"vassoura": Color(1.0, 0.96, 0.82),     # creme
	"furacao": Color(1.0, 0.96, 0.82),
	"rede": Color(1.0, 0.62, 0.86),         # rosa
	"rede_arrasto": Color(1.0, 0.62, 0.86),
	# ESCOPO §5 Etapa 2d: armas dos personagens novos e fusões (tons claros, longe das lixeiras)
	"boia": Color(1.0, 0.72, 0.5),          # laranja-claro (a boia em si tem cor fixa)
	"bola_volei": Color(0.82, 0.74, 1.0),   # lilás
	"onda": Color(0.72, 0.92, 1.0),         # espuma
	"sino": Color(0.86, 1.0, 0.92),         # menta claríssimo
	"tsunami": Color(0.72, 0.92, 1.0),
	"cortada_relampago": Color(1.0, 1.0, 1.0), # arte com cores fixas: não tinge
	"ciclone_sonoro": Color(0.86, 1.0, 0.92),
	# ESCOPO §5 Etapa 2.5: as 4 evoluções novas herdam o tom da arma base
	"jet_ski": Color(1.0, 0.72, 0.5),
	"bola_gigante": Color(0.82, 0.74, 1.0),
	"ressaca": Color(0.72, 0.92, 1.0),
	"trio_eletrico": Color(0.86, 1.0, 0.92),
}
# Evoluções cuja arte já vem com as cores certas (boia laranja e branca, bola de praia
# colorida): o sprite NÃO é tingido. O rastro/disco desenhado por código continua na COR_ARMA.
const ARTE_COR_FIXA: Array[String] = ["jet_ski", "bola_gigante", "cortada_relampago"]

const NOME := {
	"jato": "Jato de coleta",
	"vassoura": "Vassoura giratória",
	"rede": "Rede de coleta",
	"mangueira": "Mangueira de pressão",
	"furacao": "Furacão de vassouras",
	"rede_arrasto": "Rede de arrasto",
	"boia": "Boia bumerangue",
	"bola_volei": "Bola de vôlei",
	"onda": "Onda da maré",
	"sino": "Sino da bike",
	"tsunami": "Tsunami de limpeza",
	"cortada_relampago": "Cortada relâmpago",
	"ciclone_sonoro": "Ciclone sonoro",
	"jet_ski": "Jet ski de resgate",
	"bola_gigante": "Bola de praia gigante",
	"ressaca": "Ressaca",
	"trio_eletrico": "Trio elétrico",
}

# Texto da carta: o que o nível NOVO dá (índice 0 = carta "arma nova")
const DESCRICAO_NIVEL := {
	"jato": [
		"Dispara sozinho no lixo mais próximo.",
		"Dispara mais rápido.",
		"+1 jato por disparo.",
		"+1 de dano por jato.",
		"+1 jato por disparo e mais rápido.",
	],
	"vassoura": [
		"Uma vassoura gira em volta de você.",
		"+1 vassoura.",
		"Gira mais longe de você.",
		"Gira mais rápido.",
		"+1 vassoura e gira mais longe.",
	],
	"rede": [
		"Arremessa uma rede onde há muito lixo junto.",
		"Rede maior.",
		"Arremessa com mais frequência.",
		"+1 de dano na área.",
		"Rede maior e mais frequente.",
	],
	"boia": [
		"Arremessa uma boia que vai e VOLTA, acertando na ida e na volta.",
		"Vai mais longe.",
		"+1 boia por arremesso.",
		"+1 de dano.",
		"+1 boia e arremessa mais rápido.",
	],
	"bola_volei": [
		"Uma bola que quica de monstrinho em monstrinho.",
		"+1 quique.",
		"+1 de dano.",
		"+1 bola e +1 quique.",
		"+1 quique e saca mais rápido.",
	],
	"onda": [
		"Uma onda da maré varre tudo no caminho.",
		"Onda mais larga.",
		"Mais frequente.",
		"+1 de dano.",
		"Duas ondas (frente e trás), mais largas.",
	],
	"sino": [
		"Trim-trim! Um pulso de som em volta de você.",
		"Pulso maior.",
		"Mais frequente.",
		"+1 de dano.",
		"Pulso maior e mais frequente.",
	],
}

# --- Jato de coleta (ESCOPO §3 item 1: projétil no item mais próximo) ---
# Níveis: +cadência, +projéteis, +dano
const JATO_PROJETEIS: Array[int] = [1, 1, 2, 2, 3]
const JATO_INTERVALO_SEG: Array[float] = [0.9, 0.7, 0.7, 0.7, 0.55]
const JATO_DANO: Array[int] = [1, 1, 1, 2, 2]
# Só mira resíduos dentro deste raio (pixels)
const JATO_ALCANCE: float = 360.0
const JATO_VELOCIDADE_PROJETIL: float = 650.0
# Distância máxima do projétil antes de sumir (evita projéteis eternos)
const JATO_DISTANCIA_MAX: float = 700.0
# Tamanho do projétil (colisão e desenho)
const JATO_RAIO: float = 9.0

# --- Vassoura giratória (ESCOPO §3: orbita o jogador) ---
# Níveis: +quantidade, +raio, +velocidade
const VASSOURA_QTD: Array[int] = [1, 2, 2, 2, 3]
const VASSOURA_RAIO_ORBITA: Array[float] = [80.0, 80.0, 105.0, 105.0, 125.0]
# radianos por segundo (2,6 rad/s ~ uma volta a cada 2,4 s)
const VASSOURA_VEL_ANGULAR: Array[float] = [2.6, 2.6, 2.6, 3.4, 3.4]
const VASSOURA_DANO: int = 1
# Tamanho da área de golpe de cada vassoura (pixels)
const VASSOURA_RAIO_GOLPE: float = 22.0
# A mesma vassoura só golpeia o mesmo item de novo depois deste tempo (sem "moedor")
const VASSOURA_INTERVALO_REGOLPE_SEG: float = 0.6
# Quantos golpes recentes a vassoura lembra antes de limpar o registro (memória)
const VASSOURA_MAX_REGISTROS: int = 200

# --- Rede de coleta (ESCOPO §3: arremesso que atinge uma área) ---
# Níveis: +área, +cadência, +dano
const REDE_INTERVALO_SEG: Array[float] = [3.0, 3.0, 2.4, 2.4, 1.9]
const REDE_RAIO_AREA: Array[float] = [70.0, 90.0, 90.0, 90.0, 110.0]
const REDE_DANO: Array[int] = [1, 1, 1, 2, 2]
# Só arremessa em itens dentro deste raio
const REDE_ALCANCE: float = 420.0
const REDE_VELOCIDADE: float = 520.0
# Para achar "onde tem muito lixo junto", olha só os N itens mais próximos (desempenho)
const REDE_MAX_CANDIDATOS: int = 60


# --- Evoluções (ESCOPO §5 Etapa 1.5) ---
# Arma no nível máximo + passiva par com nível >= 1 -> carta de EVOLUÇÃO (garantida no
# level-up seguinte enquanto a condição valer). A evolução SUBSTITUI a arma.
const NIVEL_PASSIVA_PARA_EVOLUIR: int = 1
# ESCOPO §5 Etapa 2.5 (2026-11-25): uma evolução para CADA arma (as 4 últimas são novas).
# Evolução × fusão: são caminhos ALTERNATIVOS. A arma que evoluiu sai do arsenal, então não
# conta mais para nenhuma fusão; a que entrou numa fusão sai também e não evolui. Se as duas
# cartas aparecerem juntas, o jogador escolhe um caminho (Upgrades.arma_consumida).
const EVOLUCOES := {
	"mangueira": {"arma": "jato", "passiva": "cadencia"},
	"furacao": {"arma": "vassoura", "passiva": "area"},
	"rede_arrasto": {"arma": "rede", "passiva": "ima"},
	"jet_ski": {"arma": "boia", "passiva": "velocidade"},
	"bola_gigante": {"arma": "bola_volei", "passiva": "area"},
	"ressaca": {"arma": "onda", "passiva": "ima"},
	"trio_eletrico": {"arma": "sino", "passiva": "cadencia"},
}
# Ordem das evoluções no HUD e nas cartas
const ORDEM_EVOLUCOES: Array[String] = ["mangueira", "furacao", "rede_arrasto", "jet_ski", "bola_gigante", "ressaca", "trio_eletrico"]
# A evolução tem um nível só (já é o "nível final" da arma)
const NIVEL_EVOLUCAO: int = 1
const DESCRICAO_EVOLUCAO := {
	"mangueira": "Jato contínuo: 2 feixes que seguem o lixo mais próximo.",
	"furacao": "Um redemoinho de vassouras gira em volta de você e golpeia tudo que pega.",
	"rede_arrasto": "Rede gigante: puxa o lixo em volta para o centro e golpeia tudo lá dentro.",
	"jet_ski": "Várias boias numa órbita larga: saem, batem nos monstrinhos e voltam.",
	"bola_gigante": "Uma bola de praia enorme quica pela tela e esmaga tudo em volta a cada quique.",
	"ressaca": "A ressaca puxa os monstrinhos para uma linha no meio e golpeia todos de uma vez.",
	"trio_eletrico": "Pulsos de som sem parar, maiores, e uma batida forte a cada poucos pulsos.",
}

# Mangueira de pressão (jato + cadência): feixes contínuos, dano em "ticks"
const MANGUEIRA_FEIXES: int = 2
const MANGUEIRA_INTERVALO_TICK_SEG: float = 0.15
const MANGUEIRA_DANO: int = 1
const MANGUEIRA_ALCANCE: float = 400.0
# Largura do feixe desenhado (px de tela) quando o sprite não existe
const MANGUEIRA_LARGURA_FEIXE: float = 12.0

# Furacão de vassouras (vassoura + área): um redemoinho grande orbita o jogador e golpeia
# todos os itens dentro dele a cada intervalo
const FURACAO_RAIO_ORBITA: float = 140.0
const FURACAO_VEL_ANGULAR: float = 2.2
const FURACAO_RAIO_GOLPE: float = 64.0
const FURACAO_INTERVALO_GOLPE_SEG: float = 0.3
const FURACAO_DANO: int = 2
# Vassouras desenhadas girando em volta do centro do redemoinho (só visual)
const FURACAO_QTD_VASSOURAS: int = 4
const FURACAO_VEL_VASSOURAS: float = 8.0

# Rede de arrasto (rede + ímã): arremessa onde há mais itens, puxa os itens do raio de
# puxão para o centro e então golpeia todos dentro do raio final
const REDE_ARRASTO_INTERVALO_SEG: float = 2.2
const REDE_ARRASTO_RAIO_PUXAO: float = 170.0
const REDE_ARRASTO_RAIO_GOLPE: float = 80.0
const REDE_ARRASTO_DURACAO_PUXAO_SEG: float = 0.6
# Velocidade com que o item é arrastado para o centro (px/s)
const REDE_ARRASTO_VELOCIDADE_PUXAO: float = 320.0
const REDE_ARRASTO_DANO: int = 2
const REDE_ARRASTO_ALCANCE: float = 460.0


# --- Armas dos personagens novos (ESCOPO §5 Etapa 2d, 2026-11-25) ---
# Boia bumerangue (salva-vidas): vai até a distância e VOLTA ao jogador; acerta cada
# monstrinho uma vez na ida e uma vez na volta. Níveis: +distância, +boias, +dano, cadência.
const BOIA_QTD: Array[int] = [1, 1, 2, 2, 3]
const BOIA_INTERVALO_SEG: Array[float] = [2.2, 2.2, 2.2, 2.2, 1.7]
const BOIA_DANO: Array[int] = [1, 1, 1, 2, 2]
const BOIA_DISTANCIA: Array[float] = [260.0, 330.0, 330.0, 330.0, 360.0]
# Só arremessa se houver monstrinho dentro deste raio (mira no mais próximo)
const BOIA_MIRA_ALCANCE: float = 420.0
const BOIA_VELOCIDADE: float = 480.0
const BOIA_RAIO: float = 22.0
# Boias de um mesmo arremesso saem abertas em leque (radianos entre elas)
const BOIA_LEQUE_RAD: float = 0.5
# Giro do sprite em voo (rad/s)
const BOIA_GIRO_RAD_SEG: float = 10.0
# Segurança: a boia some se voar mais que isto (ida + volta, px)
const BOIA_DISTANCIA_MAX: float = 1600.0
# Voltou: some quando chega a esta distância do jogador
const BOIA_DISTANCIA_PEGAR: float = 24.0

# Bola de vôlei (jogadora de vôlei): vai no mais próximo e QUICA para o mais próximo ainda
# não atingido, até acabar os quiques. Níveis: +quique, +dano, +bola, cadência.
const BOLA_QTD: Array[int] = [1, 1, 1, 2, 2]
const BOLA_QUIQUES: Array[int] = [2, 3, 3, 4, 5]
const BOLA_DANO: Array[int] = [1, 1, 2, 2, 2]
const BOLA_INTERVALO_SEG: Array[float] = [1.6, 1.6, 1.6, 1.6, 1.2]
const BOLA_MIRA_ALCANCE: float = 380.0
# Distância máxima de um quique para o próximo monstrinho
const BOLA_ALCANCE_QUIQUE: float = 230.0
const BOLA_VELOCIDADE: float = 620.0
# Encostou = chegou a esta distância do centro do alvo
const BOLA_DISTANCIA_ACERTO: float = 20.0
const BOLA_DISTANCIA_MAX: float = 2400.0

# Onda da maré (surfista): anda reto e acerta UMA vez cada monstrinho que ela cobre.
# A área é um retângulo virado para a direção: meia largura (de lado) e meia profundidade.
const ONDA_QTD: Array[int] = [1, 1, 1, 1, 2]
const ONDA_INTERVALO_SEG: Array[float] = [2.6, 2.6, 2.1, 2.1, 2.1]
const ONDA_DANO: Array[int] = [1, 1, 1, 2, 2]
const ONDA_MEIA_LARGURA: Array[float] = [56.0, 72.0, 72.0, 72.0, 88.0]
const ONDA_MEIA_PROFUNDIDADE: float = 26.0
const ONDA_VELOCIDADE: float = 360.0
const ONDA_DISTANCIA: float = 560.0
const ONDA_MIRA_ALCANCE: float = 500.0
# Meia altura da onda desenhada em onda_topo_anim.png (px de arte, quadro 64): a escala do
# sprite faz a arte bater com a meia largura do config
const ONDA_MEIA_LARGURA_ARTE_PX: float = 30.0

# Sino da bike (ciclista): a cada intervalo, um pulso circular em volta do jogador acerta
# todos dentro do raio. Níveis: +raio, cadência, +dano.
const SINO_INTERVALO_SEG: Array[float] = [2.0, 2.0, 1.6, 1.6, 1.3]
const SINO_RAIO: Array[float] = [110.0, 135.0, 135.0, 135.0, 160.0]
const SINO_DANO: Array[int] = [1, 1, 1, 2, 2]
# Raio do círculo no último quadro de sino_pulso_anim.png (px de arte, quadro 96)
const SINO_RAIO_ARTE_PX: float = 46.0
const SINO_DURACAO_PULSO_SEG: float = 0.3

# --- Fusões (ESCOPO §5 Etapa 2d): 2 armas no nível máximo -> carta LENDÁRIA de fusão,
# garantida no level-up seguinte (como a evolução). A fusão SUBSTITUI as duas armas.
const FUSOES := {
	"tsunami": ["jato", "onda"],
	"cortada_relampago": ["bola_volei", "boia"],
	"ciclone_sonoro": ["vassoura", "sino"],
}
const ORDEM_FUSOES: Array[String] = ["tsunami", "cortada_relampago", "ciclone_sonoro"]
const NIVEL_FUSAO: int = 1
# A carta de fusão é sempre lendária (moldura dourada + brilho)
const RARIDADE_FUSAO: String = "lendaria"
const DESCRICAO_FUSAO := {
	"tsunami": "Ondas gigantes varrem a orla nas duas direções.",
	"cortada_relampago": "Bolas caem do alto com um raio que atinge a área toda.",
	"ciclone_sonoro": "Um ciclone de som gira em volta de você e golpeia sem parar.",
}

# Tsunami (jato + onda): onda larga, nas duas direções, bem mais longe
const TSUNAMI_INTERVALO_SEG: float = 2.4
const TSUNAMI_DANO: int = 3
const TSUNAMI_MEIA_LARGURA: float = 120.0
const TSUNAMI_MEIA_PROFUNDIDADE: float = 60.0
const TSUNAMI_VELOCIDADE: float = 420.0
const TSUNAMI_DISTANCIA: float = 900.0
# Meia altura da onda em tsunami_anim.png (px de arte, quadro 128x64)
const TSUNAMI_MEIA_LARGURA_ARTE_PX: float = 30.0

# Cortada relâmpago (bola + boia): N bolas caem do alto nos pontos com mais monstrinhos
const CORTADA_INTERVALO_SEG: float = 1.8
const CORTADA_QTD: int = 3
const CORTADA_DANO: int = 3
const CORTADA_RAIO: float = 90.0
const CORTADA_ALCANCE: float = 460.0
const CORTADA_MAX_CANDIDATOS: int = 60
# Ponto de impacto dentro do quadro de cortada_relampago_anim.png (px de arte, quadro 64)
const CORTADA_PONTO_IMPACTO_ARTE := Vector2(48, 40)
const CORTADA_DURACAO_QUEDA_SEG: float = 0.35

# Ciclone sonoro (vassoura + sino): aura grande girando em volta do jogador, golpeia todos
# dentro a cada intervalo
const CICLONE_RAIO: float = 150.0
const CICLONE_INTERVALO_GOLPE_SEG: float = 0.45
const CICLONE_DANO: int = 2
const CICLONE_GIRO_RAD_SEG: float = 3.0
# Raio do anel externo em ciclone_sonoro_anim.png (px de arte, quadro 96)
const CICLONE_RAIO_ARTE_PX: float = 44.0


# --- Evoluções novas (ESCOPO §5 Etapa 2.5, 2026-11-25) ---
# Jet ski de resgate (boia + velocidade): N boias numa órbita LARGA. O raio da órbita vai e
# volta (seno) entre o mínimo e o máximo, com cada boia numa fase: elas "saem", batem nos
# monstrinhos e voltam para perto. Cada boia golpeia quem encosta, com tempo de regolpe.
const JET_SKI_QTD: int = 3
const JET_SKI_RAIO_MIN: float = 90.0
const JET_SKI_RAIO_MAX: float = 230.0
# Voltas por segundo da ida e volta do raio (0,5 = sai e volta a cada 2 s)
const JET_SKI_FREQ_VAIVEM: float = 0.5
const JET_SKI_VEL_ANGULAR: float = 2.0
const JET_SKI_RAIO_GOLPE: float = 26.0
const JET_SKI_DANO: int = 2
const JET_SKI_INTERVALO_REGOLPE_SEG: float = 0.5

# Bola de praia gigante (bola de vôlei + área): UMA bola grande anda reta pela tela e
# rebate nas bordas de um retângulo em volta do jogador ("a tela"). A cada quique (no chão,
# de tempos em tempos, e em cada rebatida na borda) esmaga todos no raio.
const BOLA_GIGANTE_QTD: int = 1
const BOLA_GIGANTE_VELOCIDADE: float = 300.0
# Meia largura e meia altura do retângulo em volta do jogador onde a bola rebate (px)
const BOLA_GIGANTE_MEIA_CAIXA := Vector2(380.0, 220.0)
const BOLA_GIGANTE_INTERVALO_QUIQUE_SEG: float = 0.7
const BOLA_GIGANTE_RAIO_ESMAGAR: float = 85.0
const BOLA_GIGANTE_DANO: int = 3
# Tamanho da bola desenhada (raio, px de tela) e o "pulo" visual entre os quiques
const BOLA_GIGANTE_RAIO_VISUAL: float = 40.0
const BOLA_GIGANTE_ALTURA_PULO_PX: float = 26.0
# Raio da bola na arte bola_gigante.png (px de arte): a escala faz bater com o raio visual
const BOLA_GIGANTE_RAIO_ARTE_PX: float = 14.0
const BOLA_GIGANTE_GIRO_RAD_SEG: float = 3.0
# Anel do impacto em bola_gigante_anim.png: raio do anel no último quadro (px de arte, quadro
# 64) e a velocidade da animação (os 4 quadros cabem num quique)
const BOLA_GIGANTE_RAIO_IMPACTO_ARTE_PX: float = 28.0
const BOLA_GIGANTE_FPS_IMPACTO: float = 10.0

# Ressaca (onda + ímã): a cada intervalo, uma LINHA passa pelo jogador na direção do
# monstrinho mais próximo. Quem está perto da linha é PUXADO para ela durante um tempo
# curto; no fim, todos sobre a linha levam o golpe.
const RESSACA_INTERVALO_SEG: float = 2.4
const RESSACA_MEIA_COMPRIMENTO: float = 380.0
# Distância (de lado) até onde a ressaca puxa e a meia largura do golpe final
const RESSACA_DISTANCIA_PUXAO: float = 140.0
const RESSACA_MEIA_LARGURA_GOLPE: float = 36.0
const RESSACA_DURACAO_PUXAO_SEG: float = 0.6
const RESSACA_VELOCIDADE_PUXAO: float = 300.0
const RESSACA_DANO: int = 3
const RESSACA_MIRA_ALCANCE: float = 500.0
# Meia altura da faixa em ressaca_anim.png (px de arte): a escala faz bater com o golpe
const RESSACA_MEIA_LARGURA_ARTE_PX: float = 12.0

# Trio elétrico (sino + cadência): pulsos contínuos, maiores; a cada N pulsos, uma BATIDA
# (raio e dano maiores) com tremor de câmera.
const TRIO_INTERVALO_SEG: float = 0.6
const TRIO_RAIO: float = 185.0
const TRIO_DANO: int = 2
const TRIO_PULSOS_POR_BATIDA: int = 4
const TRIO_MULT_RAIO_BATIDA: float = 1.3
const TRIO_DANO_EXTRA_BATIDA: int = 1
const TRIO_TREMOR_BATIDA: float = 3.0
const TRIO_DURACAO_TREMOR_SEG: float = 0.12
# Raio do anel no último quadro de trio_eletrico_anim.png (px de arte, quadro 96)
const TRIO_RAIO_ARTE_PX: float = 46.0

# --- Mochila (item dos ecopontos, ESCOPO §5 Etapa 2.5): +1 "projétil" por cópia ---
# O que é "projétil" em cada arma:
#   jato/mangueira: +1 jato/feixe; vassoura: +1 vassoura; rede: +1 rede (no 2º ponto mais
#   cheio); boia/jet ski: +1 boia; bola de vôlei/bola gigante/cortada: +1 bola;
#   onda/tsunami/ressaca: +1 onda/linha (espalhadas em volta).
# Armas de PULSO ou AURA (sino, trio, ciclone, furacão, rede de arrasto) não lançam nada:
# cada projétil extra vira +MOCHILA_AREA_PULSO de raio nelas.
const MOCHILA_AREA_PULSO: float = 0.12


## Valor do nível num array "por nível", sem estourar o índice.
static func do_nivel(valores: Array, nivel: int) -> Variant:
	return valores[clampi(nivel - 1, 0, valores.size() - 1)]
