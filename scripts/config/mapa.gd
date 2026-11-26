extends RefCounted
## Objetos do mapa (ESCOPO §5 Etapa 2f e 2g, 2026-11-24): bueiro entupido, tampinhas e
## ecopontos. Arte em assets/mapa/ (sem o PNG, desenho por código).

# --- Bueiro entupido (ESCOPO §5 Etapa 2f) ---
# Um bueiro novo surge a cada 60-75 s (sorteado nesse intervalo), no máximo 1 ativo: o
# sistema Bueiros guarda UM bueiro_atual e só sorteia o próximo depois do conserto (por isso
# não existe mais a constante MAX_BUEIROS_ATIVOS, que não era lida; 2026-11-25).
const INTERVALO_BUEIRO_MIN_SEG: float = 60.0
const INTERVALO_BUEIRO_MAX_SEG: float = 75.0
# O primeiro aparece mais cedo, para o jogador conhecer a mecânica no 1º minuto
const PRIMEIRO_BUEIRO_SEG: float = 40.0

# Raio do círculo de carga (px do mundo). A arte circulo_carga_anim.png tem o círculo com
# raio RAIO_CIRCULO_ARTE_PX num quadro de 96: a escala faz os dois baterem.
const RAIO_BUEIRO: float = 84.0
const RAIO_CIRCULO_ARTE_PX: float = 42.0
# Segundos DENTRO do círculo para consertar. Sair pausa (não zera).
const TEMPO_CARGA_BUEIRO_SEG: float = 3.0
# Depois de consertado, o bueiro fica limpo este tempo e some
const TEMPO_SUMIR_BUEIRO_SEG: float = 2.0
# Onde o bueiro pode nascer: longe o bastante para exigir uma caminhada pela horda
const DISTANCIA_MIN_BUEIRO_JOGADOR: float = 450.0
const DISTANCIA_MAX_BUEIRO_JOGADOR: float = 1000.0
# Cor do círculo de carga (sprite branco tingido) e da seta da borda
const COR_CARGA_BUEIRO := Color(0.35, 0.9, 1.0, 0.85)
const COR_CARGA_BUEIRO_PAUSADA := Color(1.0, 1.0, 1.0, 0.45)
const COR_SETA_BUEIRO := Color(0.35, 0.9, 1.0)
# Barra de progresso desenhada acima do bueiro (px do mundo)
const LARGURA_BARRA_BUEIRO: float = 80.0
const ALTURA_BARRA_BUEIRO: float = 8.0
const SUBIDA_BARRA_BUEIRO: float = 64.0

# --- Tampinhas (ESCOPO §5 Etapa 2g: moeda da PARTIDA, some no fim) ---
# Chance de um monstrinho destruído soltar uma tampinha
const CHANCE_TAMPINHA: float = 0.06
const FPS_TAMPINHA: float = 8.0
const RAIO_TAMPINHA_PROVISORIA: float = 6.0
const COR_TAMPINHA_PROVISORIA := Color(0.95, 0.3, 0.25)

# --- Ecopontos (ESCOPO §5 Etapa 2g: os "baús") ---
const QTD_ECOPONTOS_MIN: int = 3
const QTD_ECOPONTOS_MAX: int = 4
# Ajuste de 2026-11-25 (o bot juntava ~150 tampinhas e gastava ~74: os ecopontos pagos
# acabavam). Sempre que houver MENOS que este número de ecopontos pagos FECHADOS no mapa, um
# novo surge depois de INTERVALO_NOVO_ECOPONTO_SEG. Assim as tampinhas sempre têm uso.
const MIN_ECOPONTOS_FECHADOS: int = 2
const INTERVALO_NOVO_ECOPONTO_SEG: float = 25.0
# Preço da 1ª abertura e crescimento a cada abertura paga (o grátis do chefe não conta)
const PRECO_ECOPONTO_INICIAL: int = 8
const CRESCIMENTO_PRECO_ECOPONTO: float = 1.6
# Encostar = chegar a esta distância do centro
const RAIO_ECOPONTO: float = 56.0
# Ecopontos longe do ponto de nascimento do jogador (não abrem no 1º segundo)
const DISTANCIA_MIN_ECOPONTO_JOGADOR: float = 350.0
const FPS_ECOPONTO_ABRINDO: float = 10.0
const QUADROS_ECOPONTO_ABRINDO: int = 6
# Preço flutuando acima do ecoponto (px do mundo)
const SUBIDA_PRECO_ECOPONTO: float = 70.0
const FONTE_PRECO_ECOPONTO: int = 22
const COR_PRECO_PODE := Color(1.0, 0.92, 0.4)
const COR_PRECO_NAO_PODE := Color(1.0, 0.45, 0.4)
const TEXTO_GRATIS: String = "GRÁTIS!"
# Desenho por código (sem o PNG)
const COR_ECOPONTO := Color(0.3, 0.7, 0.35)
const LADO_ECOPONTO_PROVISORIO: float = 64.0

# --- Pontos livres (bueiro e ecopontos) ---
const DISTANCIA_MIN_ENTRE_OBJETOS: float = 260.0
const TENTATIVAS_PONTO_LIVRE: int = 40
# Margem extra da borda da areia (o objeto inteiro fica dentro do mapa)
const MARGEM_OBJETOS: float = 90.0

# --- Arte ---
const BUEIRO_ENTUPIDO_ANIM := "res://assets/mapa/bueiro_entupido_anim.png"
const BUEIRO_QUADROS: int = 4
const BUEIRO_CONSERTADO := "res://assets/mapa/bueiro_consertado.png"
const CIRCULO_CARGA_ANIM := "res://assets/mapa/circulo_carga_anim.png"
const CIRCULO_QUADROS: int = 4
const FPS_MAPA: float = 6.0
const TAMPINHA_ANIM := "res://assets/mapa/tampinha_anim.png"
const TAMPINHA_QUADROS: int = 4
const ECOPONTO_FECHADO := "res://assets/mapa/ecoponto_fechado.png"
const ECOPONTO_ABRINDO_ANIM := "res://assets/mapa/ecoponto_abrindo_anim.png"
const ECOPONTO_ABERTO := "res://assets/mapa/ecoponto_aberto.png"
# ESCOPO §5 Etapa 2.6: versões do PixelLab (lote 5), mesmos tamanhos e quadros das antigas.
# Escolha em ARTE.preferir (com a antiga como fallback).
const PASTA_PIXELLAB := "res://assets/mapa/pixellab/"
const BUEIRO_ENTUPIDO_PIXELLAB := PASTA_PIXELLAB + "bueiro_entupido_frames.png"
const BUEIRO_CONSERTADO_PIXELLAB := PASTA_PIXELLAB + "bueiro_consertado.png"
const TAMPINHA_PIXELLAB := PASTA_PIXELLAB + "tampinha_frames.png"
const ECOPONTO_FECHADO_PIXELLAB := PASTA_PIXELLAB + "ecoponto_fechado.png"
const ECOPONTO_ABRINDO_PIXELLAB := PASTA_PIXELLAB + "ecoponto_abrindo_frames.png"
const ECOPONTO_ABERTO_PIXELLAB := PASTA_PIXELLAB + "ecoponto_aberto.png"
const COR_BUEIRO_PROVISORIO := Color(0.3, 0.3, 0.32)
const LADO_BUEIRO_PROVISORIO: float = 64.0
