extends RefCounted
## Curva de ondas e liberação de materiais (ESCOPO §4 Progressão / canal de fluxo).
## Os arrays têm 1 valor por etapa (etapa 0 = minuto 0-1 ... etapa 4 = minuto 4-5).

# ESCOPO §4: cores que ENTRAM em cada etapa (a lista é acumulativa)
const CORES_NOVAS_POR_ETAPA: Array = [
	["azul", "vermelho"], # 0-1: papel e plástico
	["amarelo"],          # 1-2: + metal
	["verde"],            # 2-3: + vidro
	["marrom"],           # 3-4: + orgânico
	["cinza"],            # 4-5: + rejeito (e itens ambíguos, via campo "minuto" do catálogo)
]

# ESCOPO §3 item 8 "horda crescente: dezenas no início, centenas no fim".
# Segundos entre um spawn e outro (menor = mais denso)
const INTERVALO_SPAWN_SEG: Array[float] = [1.6, 1.3, 1.0, 0.8, 0.7]
# Resíduos criados por spawn (ESCOPO §4 "ondas em maré" a partir da etapa 3)
# Balanceamento 2026-11-22 (ciclo sem cor): [1,2,2,3,4] -> [3,6,9,13,16]. Sem cor, as
# armas destroem tudo e a horda antiga não ameaçava ninguém (0 escapes). Agora o combate
# pesa: com as cartas da triagem certa o bot "certo" vence (6 de 6 sementes, Poluição final 0-41); com as
# cartas ruins do "aleatorio"/"lento" a horda encosta e ajuda a perder em ~90-130 s.
const QTD_POR_SPAWN: Array[int] = [3, 6, 9, 13, 16]
# ESCOPO §4 "velocidade +10%" a partir da etapa 2: multiplicador da velocidade base
const MULT_VELOCIDADE: Array[float] = [1.0, 1.0, 1.1, 1.1, 1.2]
# ESCOPO §3 item 1: golpes para destruir o item (resistência), por etapa.
# Balanceamento 2026-11-22: [1,1,1,1,2] -> [1,2,3,4,6] (mesmo motivo da horda acima).
const RESISTENCIA_POR_ETAPA: Array[int] = [1, 2, 3, 4, 6]

# Velocidade base do resíduo andando até o jogador (pixels por segundo)
const VELOCIDADE_RESIDUO_BASE: float = 55.0
# ESCOPO §3 item 8: teto de resíduos vivos (centenas no fim, sem travar o PC do laboratório)
const MAX_RESIDUOS_VIVOS: int = 300
# Distância do jogador em que o resíduo nasce (fora da tela 1280x720: meia-diagonal ~734)
const DISTANCIA_SPAWN: float = 760.0
# Perto da borda da arena o ponto é "puxado" para dentro; se ficar mais perto que esta
# fração da DISTANCIA_SPAWN, sorteia outro ângulo (evita item nascendo na cara do jogador)
const FRACAO_DISTANCIA_MINIMA: float = 0.6
const TENTATIVAS_SPAWN: int = 8

# ESCOPO §3 item 5: depois deste tempo sem ser coletado, a maré leva o item para a lagoa.
# Maior que o tempo de caminhada até o jogador (DISTANCIA_SPAWN / VELOCIDADE ~ 14 s),
# senão o item fugiria bem quando chega perto. Com a horda, um tempo maior deixa a orla
# encher (centenas de itens) antes de a maré cobrar a Poluição.
const TEMPO_ATE_FUGIR_SEG: float = 40.0
# Velocidade do item sendo levado para a lagoa (pixels por segundo)
const VELOCIDADE_FUGA: float = 160.0

# --- Marés por material (ESCOPO §3 item 1, decisão do usuário em 2026-11-20) ---
# A horda vem em marés dominadas por UM material: o que enche a sacola (e cai na triagem)
# segue a maré. Os intrusos de outros materiais podem nascer dourados.

# ESCOPO §3 item 1: duração de cada maré ("marés de ~15 s"). 300 s / 15 s = 20 marés,
# 4 por etapa: a troca de etapa cai sempre no começo de uma maré.
const DURACAO_MARE_SEG: float = 15.0
# ESCOPO §3 item 1: no começo de cada maré não nasce nada por este tempo (respiro para ler
# o aviso). Fica DENTRO dos 15 s da maré.
const PAUSA_ENTRE_MARES_SEG: float = 1.5
# ESCOPO §3 item 1: fração dos itens da maré que são INTRUSOS (outro material liberado),
# por etapa. Cresce ao longo da partida (canal de fluxo: a leitura fica mais exigente).
# A etapa 4 é a maré misturada (não tem dominante), então o último valor não é usado lá.
# Balanceamento 2026-11-20 (ainda no ciclo com cor): 0,06-0,15. Mantido no ciclo sem cor:
# os intrusos variam o que cai na sacola e são os únicos que podem nascer dourados.
const FRACAO_INTRUSOS: Array[float] = [0.06, 0.08, 0.10, 0.12, 0.15]
# ESCOPO §3 item 1 + §4 (minuto 4-5): a partir desta etapa a maré é MISTURADA, sem
# material dominante, e os itens ambíguos e o rejeito entram.
const ETAPA_MARE_MISTURADA: int = 4
# ESCOPO §4 "itens ambíguos no fim": na maré misturada, chance de o item sorteado vir da
# lista dos que só entram nessa etapa (campo "minuto" = ETAPA_MARE_MISTURADA: ambíguos e
# rejeito). O resto vem de todos os liberados.
const FRACAO_AMBIGUOS_MARE_MISTURADA: float = 0.35

# ESCOPO §3 item 1: o aviso diz o MATERIAL, nunca a cor nem a lixeira.
# Traduzir "plástico" -> lixeira vermelha é justamente o que a triagem treina.
const TEXTO_MARE := {
	"azul": "MARÉ DE PAPEL!",
	"vermelho": "MARÉ DE PLÁSTICO!",
	"verde": "MARÉ DE VIDRO!",
	"amarelo": "MARÉ DE METAL!",
	"marrom": "MARÉ ORGÂNICA!",
	"cinza": "MARÉ DE REJEITO!",
}
const TEXTO_MARE_MISTURADA: String = "MARÉ MISTURADA!"
# Linha menor do aviso: lembra a tarefa sem dar a resposta
const SUBTITULO_MARE: String = "Encha a sacola! E fique de olho nos intrusos dourados."
const SUBTITULO_MARE_MISTURADA: String = "Tudo junto, até os itens difíceis. A triagem vai ser dura!"
# Nome curto do material no rótulo fixo do HUD ("Maré: plástico · 8 s")
const NOME_CURTO_MARE := {
	"azul": "papel",
	"vermelho": "plástico",
	"verde": "vidro",
	"amarelo": "metal",
	"marrom": "orgânico",
	"cinza": "rejeito",
}
const NOME_CURTO_MARE_MISTURADA: String = "misturada"
