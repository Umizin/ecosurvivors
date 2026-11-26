extends RefCounted
## Sons e música (ESCOPO §6 "som plim que sobe de tom no combo"; Etapa 1.5 "Som e efeitos").
## Os arquivos são da arte (CREDITOS.md). Sem o arquivo, o jogo fica mudo naquele som,
## sem erro (ResourceLoader.exists).

const PASTA_SFX := "res://assets/audio/sfx/"
const PASTA_MUSICA := "res://assets/audio/musica/"
# A música pode vir em .ogg (preferido, menor) ou .wav com o mesmo nome
const EXTENSOES_MUSICA: Array[String] = [".ogg", ".wav"]
const EXTENSAO_SFX := ".wav"

# Nomes dos efeitos (= nome do arquivo sem extensão)
const SFX: Array[String] = [
	"acerto", "erro", "gema", "level_up", "carta", "carta_escolhida", "mare", "mare_perfeita",
	"intruso_dourado_aparece", "intruso_dourado_acerto", "evolucao", "moeda", "botao",
	"botao_hover", "poluicao_alerta", "vitoria", "derrota", "passo",
	# ESCOPO §5 Etapa 2e/2f/2g/2i
	"carta_lendaria", "bueiro_carregando", "bueiro_consertado", "tampinha", "ecoponto_abre",
	"item_obtido", "chefe_aparece", "chefe_derrotado",
	# ESCOPO §5 Etapa 2d e 2h
	"fusao", "pet",
	# 2026-11-25: golpe e morte POR MATERIAL (o som também ajuda a reconhecer o material),
	# chefes e avisos das habilidades
	"hit_papel", "hit_plastico", "hit_vidro", "hit_metal", "hit_organico", "hit_rejeito",
	"morte_papel", "morte_plastico", "morte_vidro", "morte_metal", "morte_organico", "morte_rejeito",
	"chefe_hit", "chefe_rugido", "chefe_morte",
	"aviso_vento", "aviso_quique", "aviso_chuva", "aviso_mare", "oleo_escorregar",
	# ESCOPO §5 Etapa 2.5: itens que "ativam" (som próprio de cada um)
	"chinelada", "pimenta", "aspirador",
	# ESCOPO §5 Etapa 2.6: campainha dos ciclistas da ciclovia (decoração)
	"bike_campainha",
]
# Som de cada item que ativa (Eventos.item_ativou). 2026-11-25: chinelada, pimenta e
# aspirador ganharam som próprio (tools/audio/gerar_sfx.py) no lugar das reservas antigas
# (chefe_hit, morte_rejeito, tampinha).
const SOM_ITEM_ATIVOU := {
	"chinelada": "chinelada",
	"pimenta": "pimenta",
	"aspirador": "aspirador",
	"chave_ecoponto": "moeda",
	"guarda_sol": "gema",
}
# Material do som pela COR da lixeira do item (campo "cor" de dados/residuos.json). Pela cor
# e não pelo texto do material: "rejeito (papel sujo)" soa como rejeito, que é a resposta certa.
const MATERIAL_POR_COR := {
	"azul": "papel", "vermelho": "plastico", "verde": "vidro",
	"amarelo": "metal", "marrom": "organico", "cinza": "rejeito",
}
# Sem cor conhecida: o "tum" neutro
const MATERIAL_PADRAO := "rejeito"
const PREFIXO_HIT := "hit_"
const PREFIXO_MORTE := "morte_"
# Golpes tocam o tempo todo: pitch levemente sorteado (±isto) para não cansar o ouvido
const VARIACAO_PITCH_HIT: float = 0.08
# Aviso de cada habilidade de chefe (o embrulho também "cai do alto", como a chuva)
const AVISO_POR_HABILIDADE := {
	"vento": "aviso_vento", "embrulho": "aviso_chuva", "quique": "aviso_quique",
	"chuva": "aviso_chuva", "mare": "aviso_mare",
}
# Sons em LOOP enquanto algo acontece (tocar_loop / parar_loop)
const SOM_CARGA_BUEIRO := "bueiro_carregando"

# Nomes dos buses (default_bus_layout.tres)
const BUS_MUSICA := "Musica"
const BUS_SFX := "SFX"

# Tocadores de efeito simultâneos (pool). Com a horda, dezenas de acertos por segundo:
# acima disso o som mais antigo é cortado.
const TAMANHO_POOL: int = 16

# Etapa 1.5: o "plim" do acerto sobe de tom a cada acerto do combo, até o teto
const PITCH_BASE_ACERTO: float = 1.0
# Ciclo de 2026-11-22: o combo agora é de triagem (3 a 5 acertos por triagem), então o passo
# é maior para cada acerto soar claramente mais agudo.
const PASSO_PITCH_COMBO: float = 0.06
const PITCH_MAX_ACERTO: float = 1.6

# Etapa 1.5 "limitar sons repetidos por frame": o mesmo som não toca 2 vezes no mesmo
# quadro e espera este intervalo mínimo (ms) para tocar de novo. A gema é o caso crítico:
# com o ímã, 20 gemas podem encostar no mesmo instante.
const INTERVALO_MIN_MS_PADRAO: int = 30
const INTERVALO_MIN_MS := {
	"gema": 45,
	"acerto": 35,
	"erro": 120,
	"passo": 200,
	"botao_hover": 60,
	"poluicao_alerta": 4000,
	"tampinha": 60,
	# 2026-11-25: com a horda, dezenas de golpes por segundo
	"hit_papel": 70, "hit_plastico": 70, "hit_vidro": 70, "hit_metal": 70, "hit_organico": 70, "hit_rejeito": 70,
	"morte_papel": 60, "morte_plastico": 60, "morte_vidro": 60, "morte_metal": 60, "morte_organico": 60, "morte_rejeito": 60,
	"chefe_hit": 110,
	"oleo_escorregar": 900,
}

# Volume de cada efeito em dB (o "passo" é baixinho para não cansar)
const VOLUME_DB_PADRAO: float = 0.0
const VOLUME_DB := {
	"passo": -14.0,
	"gema": -6.0,
	"botao_hover": -8.0,
	"acerto": -3.0,
	# Golpes baixinhos (tocam muito); mortes um pouco mais altas
	"hit_papel": -12.0, "hit_plastico": -12.0, "hit_vidro": -12.0, "hit_metal": -12.0, "hit_organico": -12.0, "hit_rejeito": -12.0,
	"morte_papel": -8.0, "morte_plastico": -8.0, "morte_vidro": -8.0, "morte_metal": -8.0, "morte_organico": -8.0, "morte_rejeito": -8.0,
	"chefe_hit": -7.0,
	# Ambiente (Etapa 2.6): a campainha é fundo, não pode competir com o acerto
	"bike_campainha": -10.0,
}

# Volumes iniciais (0 a 1) antes de o jogador mexer nos controles
const VOLUME_MUSICA_PADRAO: float = 0.6
const VOLUME_SFX_PADRAO: float = 0.8
# Volume em dB do bus quando o controle está no mínimo (silêncio)
const DB_SILENCIO: float = -80.0

# Onde ficam os volumes escolhidos (ConfigFile)
const ARQUIVO_CONFIG := "user://config.cfg"
const SECAO_CONFIG := "audio"

# Alerta de Poluição: toca quando a barra cruza esta fração subindo
const FRACAO_ALERTA_POLUICAO: float = 0.75

# Música de cada tela
const MUSICA_MENU := "menu"
const MUSICA_JOGO := "jogo"
