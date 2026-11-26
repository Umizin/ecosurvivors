extends RefCounted
## Chefes com tempo (ESCOPO §5 Etapa 2i, 2026-11-24). Cada chefe surge num momento fixo,
## tem 60 s para ser derrotado e, se o tempo acabar, "afunda na lagoa" e soma muita Poluição.
## Derrotado: chuva de gemas, 1 ecoponto grátis onde caiu e vários resíduos entram na
## SACOLA (vão para a triagem: o chefe também alimenta o treino de reconhecimento).

const ORDEM: Array[String] = ["sacolao", "pneu_rolante", "ilha_de_lixo"]
# tempo_seg = quando surge (numa partida de 300 s; no modo curto, proporcional)
# vida = vida na etapa 0; a etapa em que ele surge multiplica (MULT_VIDA_POR_ETAPA)
# Balanceamento 2026-11-24 (bot "certo", 3 sementes): Sacolão 200 de vida cai em 20-33 s,
# Pneu 280 em 24-35 s, Ilha 450 em 23-27 s (ela só tem os 30 s até o fim: com 550 o bot
# nunca vencia, com 400 vencia fácil). O "aleatorio" perde antes do Sacolão afundar.
# raio = colisão e alcance das armas (px do mundo); lado_px = lado do quadro da arte
# arte = folha antiga (reserva, usada só sem o PNG do PixelLab em ARTE.PASTA_CHEFES_PIXELLAB)
# escala_pixellab = escala da arte PixelLab no mundo (múltiplo de ARTE.ESCALA_ARTE_MUNDO,
# para os pixels continuarem inteiros no buffer de scripts/ui/mundo_pixel.gd).
# Lote 2 (2026-11-25): o pneu novo ocupa 55 px do canvas (o antigo 88), então o raio caiu de
# 72 para 54 para a colisão bater com o desenho. A ilha ocupa só 67 px: na escala 2 ficaria do
# tamanho do Sacolão e menor que o próprio raio, então ela vai em escala 4 (pixel maior, mas
# inteiro) e mantém o raio 120 do balanceamento.
const CHEFES := {
	"sacolao": {"nome": "Sacolão", "tempo_seg": 90.0, "vida": 100, "velocidade": 50.0, "raio": 70.0,
		"arte": "res://assets/chefes/sacolao_anim.png", "quadros": 4, "lado_px": 96, "escala_pixellab": 2},
	"pneu_rolante": {"nome": "Pneu Rolante", "tempo_seg": 180.0, "vida": 70, "velocidade": 40.0, "raio": 54.0,
		"arte": "res://assets/chefes/pneu_rolante_anim.png", "quadros": 4, "lado_px": 96, "escala_pixellab": 2},
	"ilha_de_lixo": {"nome": "Ilha de Lixo", "tempo_seg": 270.0, "vida": 90, "velocidade": 28.0, "raio": 120.0,
		"arte": "res://assets/chefes/ilha_de_lixo_anim.png", "quadros": 4, "lado_px": 160, "escala_pixellab": 4},
}
# "Vida alta que escala com a etapa": vida = vida do chefe × isto[etapa]
const MULT_VIDA_POR_ETAPA: Array[float] = [1.0, 2.0, 3.0, 4.0, 5.0]
const ID_CHEFE_FINAL: String = "ilha_de_lixo"

# ESCOPO §5 Etapa 2i: 60 s para derrotar
const TEMPO_LIMITE_SEG: float = 60.0
# Não derrotado a tempo: afunda e soma esta Poluição (de 100)
const POLUICAO_AFUNDOU: float = 25.0
# Encostar no chefe polui (com intervalo, senão encostar 1 s poluiria 60 vezes)
const POLUICAO_ENCOSTAR_CHEFE: float = 3.0
const INTERVALO_ENCOSTAR_CHEFE_SEG: float = 1.0
# Distância do jogador em que o chefe nasce (fora da tela, como a horda)
const DISTANCIA_SURGIR: float = 700.0

# --- Recompensas da vitória sobre o chefe ---
const XP_CHUVA_CHEFE: int = 150
const GEMAS_CHUVA_CHEFE: int = 14
# Resíduos que entram na sacola (vão para a próxima triagem)
const ITENS_SACOLA_CHEFE: int = 4

# --- Sacolão: estoura em 4-6 sacolinhas ---
const SACOLINHAS_MIN: int = 4
const SACOLINHAS_MAX: int = 6
# As sacolinhas são resíduos "sacola plástica" de verdade (vão para a sacola e a triagem)
const ID_ITEM_SACOLINHA: String = "sacola_plastica"
const RESISTENCIA_SACOLINHA: int = 3
const VELOCIDADE_SACOLINHA: float = 90.0
const RAIO_ESTOURO_SACOLINHAS: float = 50.0
# Fica a folha antiga de 32 px (decisão do lote 2): reduzir o sacolao.png de 96 px para o
# tamanho de um monstrinho pede escala 1/3 ou 1/4, que no buffer de pixel inteiro some com
# pixels e tremeluz. Escala inteira só aumenta, então o "sacolão reduzido" não é possível.
const SACOLINHA_ANIM := "res://assets/chefes/sacolinha_anim.png"
const SACOLINHA_QUADROS: int = 4

# --- Pneu Rolante: atravessa o mapa em linha reta várias vezes ---
# Aviso (linha no chão) antes de cada carga; depois rola reto até sair da areia
const AVISO_CARGA_SEG: float = 1.1
const VELOCIDADE_CARGA: float = 560.0
const PAUSA_ENTRE_CARGAS_SEG: float = 1.0
const COR_AVISO_CARGA := Color(1.0, 0.25, 0.2, 0.55)
const LARGURA_AVISO_CARGA: float = 10.0
# Distância que o pneu rola em cada carga (a linha de aviso tem este comprimento)
const DISTANCIA_CARGA: float = 1200.0
# Giro do pneu rolando (rad/s, só visual)
const GIRO_PNEU: float = 10.0

# --- Ilha de Lixo: solta ondas de monstrinhos ---
const INTERVALO_INVOCACAO_SEG: float = 5.0
const QTD_INVOCACAO: int = 8
const RAIO_INVOCACAO: float = 200.0

# --- Visual ---
const FPS_CHEFE: float = 6.0
# Arte PixelLab parada, animada por código (ESCOPO §6). Ângulos em graus, alturas em px de arte.
# Sacolão: flutua (sobe e desce), balança e infla (estica um pouco e volta)
const SACOLAO_FLUTUA_PX: float = 4.0
const SACOLAO_FLUTUA_SEG: float = 1.8
const SACOLAO_BALANCO_GRAUS: float = 6.0
const SACOLAO_INFLA: float = 0.06
const SACOLAO_INFLA_SEG: float = 1.2
# Pneu parado (mirando ou tonto): treme de lado, em px de arte, rápido
const PNEU_TREME_PX: float = 1.0
const PNEU_TREME_HZ: float = 14.0
# Ilha: boia (sobe e desce devagar) e pulsa (cresce e encolhe de leve)
const ILHA_BOIA_PX: float = 3.0
const ILHA_BOIA_SEG: float = 2.6
const ILHA_PULSO: float = 0.04
const ILHA_PULSO_SEG: float = 1.4
const COR_CHEFE_PROVISORIO := Color(0.75, 0.75, 0.8)
const COR_PISCADA_CHEFE := Color(1.8, 1.8, 1.8)
const DURACAO_PISCADA_CHEFE_SEG: float = 0.08
const DURACAO_AFUNDAR_CHEFE_SEG: float = 1.2
const DURACAO_DERROTA_CHEFE_SEG: float = 0.5
const ESCALA_ESTOURO_CHEFE: float = 1.3
# Afundando: achata e escurece até sumir
const ESCALA_Y_AFUNDADO: float = 0.2
const COR_AFUNDADO := Color(0.3, 0.4, 0.6, 0.0)
const COR_SETA_CHEFE := Color(1.0, 0.35, 0.3)
# Barra de chefe no topo da HUD
const BARRA_CHEFE_FUNDO := "res://assets/chefes/barra_chefe_fundo.png"
const BARRA_CHEFE_CHEIA := "res://assets/chefes/barra_chefe_cheia.png"
const ICONE_RELOGIO := "res://assets/chefes/icone_relogio.png"
const MARGEM_BARRA_CHEFE_PX: int = 4
const LARGURA_BARRA_CHEFE: float = 560.0
const ALTURA_BARRA_CHEFE: float = 36.0
const TOPO_BARRA_CHEFE: float = 76.0
const FONTE_NOME_CHEFE: int = 24
# Relógio fica vermelho nos últimos segundos
const SEGUNDOS_ALERTA_CHEFE: float = 10.0
const COR_RELOGIO_ALERTA := Color(1.0, 0.4, 0.35)
const TEXTO_SUBTITULO_CHEFE: String = "60 s para derrotar, senão ele afunda na lagoa e polui tudo!"

# =====================================================================================
# Habilidades dos chefes (ESCOPO §5 Etapa 2i, 2026-11-25). Todas TELEGRAFADAS: primeiro um
# aviso vermelho piscando no chão (onde vai acontecer), só depois o efeito. O "dano" ao
# jogador neste jogo é Poluição (de 100). Quem sai da área marcada não sofre nada: o chefe
# exige atenção e movimento, e a vitória continua vindo da triagem (o chefe derrotado enche
# a sacola). Execução: scripts/entidades/chefe.gd (quando usar) + scripts/entidades/perigo.gd
# (aviso, área e efeito). Efeitos no corpo do jogador: scripts/entidades/jogador.gd.
# =====================================================================================
# Habilidades de cada chefe, na ordem em que ele prefere usar (a próxima pronta vence).
# "oleo" e "quique" do pneu entram no ciclo da investida (ver _mover_pneu).
const HABILIDADES := {
	"sacolao": ["vento", "embrulho"],
	"pneu_rolante": ["oleo", "quique"],
	"ilha_de_lixo": ["chuva", "mare"],
}
# Recarga de cada habilidade (s) depois de usada
const RECARGA_HABILIDADE_SEG := {
	"vento": 7.0, "embrulho": 9.0, "oleo": 8.0, "quique": 10.0, "chuva": 8.0, "mare": 12.0,
}
# Primeira habilidade só depois disto (s): o jogador vê o chefe antes de levar o 1º golpe
const ESPERA_PRIMEIRA_HABILIDADE_SEG: float = 4.0
# Intervalo mínimo entre duas habilidades quaisquer do mesmo chefe (não empilha avisos)
const INTERVALO_ENTRE_HABILIDADES_SEG: float = 3.0
# Duração do aviso (piscando) antes do efeito, por habilidade (s). Pedido: ~0,8 a 1 s.
const AVISO_HABILIDADE_SEG := {
	"vento": 0.9, "embrulho": 1.0, "quique": 1.0, "chuva": 1.0, "mare": 1.0,
}
# Poluição de cada golpe que ACERTA o jogador (só dentro da área)
const POLUICAO_HABILIDADE := {
	"vento": 0.0, "embrulho": 2.0, "quique": 5.0, "chuva": 2.5, "mare": 4.0, "oleo": 0.0,
}

# --- Sacolão: Rajada de vento (cone à frente, na direção do jogador) ---
const VENTO_ALCANCE: float = 340.0
const VENTO_ABERTURA_GRAUS: float = 70.0 # abertura TOTAL do cone
# Empurrão no jogador (px/s iniciais, somados ao andar e freando sozinhos)
const VENTO_EMPURRAO: float = 760.0
# Gemas e tampinhas no chão dentro do cone são arrastadas para longe por este tempo
const VENTO_DURACAO_SEG: float = 1.5
const VENTO_VELOCIDADE_ARRASTO: float = 170.0

# --- Sacolão: Embrulho (3 sacolas arremessadas em pontos marcados) ---
const EMBRULHO_QTD: int = 3
# A 1ª cai onde o jogador estava; as outras a esta distância dela (espalhadas)
const EMBRULHO_ESPALHAR: float = 150.0
const EMBRULHO_RAIO: float = 64.0
# Depois de cair, vira "plástico grudento" por este tempo (s)
const EMBRULHO_ZONA_SEG: float = 5.0
# Dentro da zona: velocidade × isto, e dura mais este tempo depois de sair
const EMBRULHO_FATOR_LENTO: float = 0.45
const EMBRULHO_LENTO_SEG: float = 1.2

# --- Pneu Rolante: Rastro de óleo (a investida "suja" deixa poças) ---
# O aviso é a própria linha da investida, em cor de óleo (o jogador vê antes que esta
# carga vai sujar o chão); as poças aparecem atrás do pneu, já visíveis.
const OLEO_DISTANCIA_ENTRE_POCAS: float = 120.0
const OLEO_RAIO: float = 46.0
const OLEO_POCA_SEG: float = 6.0
# Pisou no óleo: escorrega (aceleração e freada lentas = inércia) por este tempo após sair
const OLEO_ESCORREGAR_SEG: float = 0.9
# Tempo de acelerar/frear multiplicado por isto enquanto escorrega
const OLEO_FATOR_INERCIA: float = 12.0
const COR_AVISO_OLEO := Color(0.35, 0.2, 0.45, 0.65)

# --- Pneu Rolante: Quique pesado (salta e cai onde o jogador estava) ---
const QUIQUE_RAIO: float = 150.0
const QUIQUE_EMPURRAO: float = 520.0
# Altura do salto (px de arte) no meio do aviso: o pneu "some para o alto" e a sombra cresce
const QUIQUE_ALTURA_PX: float = 60.0

# --- Ilha de Lixo: Chuva de lixo ---
const CHUVA_QTD: int = 5
# 1 ponto no jogador + os outros num círculo em volta (distância sorteada até isto)
const CHUVA_ESPALHAR: float = 260.0
const CHUVA_RAIO: float = 54.0
# O lixo que cai e ninguém pegou vira 1 monstrinho no ponto (resíduo do catálogo, da maré
# atual): o que a ilha "joga" também vira treino de triagem quando o jogador o destrói.
# Decisão de justiça: monstrinho pequeno (não item direto na sacola, que seria de graça).
const CHUVA_VIRA_MONSTRO: bool = true

# --- Ilha de Lixo: Maré suja (faixa horizontal atravessada por uma onda) ---
const MARE_ALTURA_FAIXA: float = 130.0
const MARE_VELOCIDADE: float = 1500.0
const MARE_EMPURRAO: float = 600.0
const MARE_LARGURA_ONDA: float = 90.0

# --- Visual dos avisos (scripts/entidades/perigo.gd) ---
const COR_AVISO := Color(1.0, 0.2, 0.15, 0.55)
const COR_AVISO_BORDA := Color(1.0, 0.3, 0.2, 0.95)
# Fundo fixo da área inteira (a parte que "enche" vem por cima): a área toda fica legível
const COR_AVISO_FUNDO := Color(1.0, 0.2, 0.15, 0.18)
const AVISO_PISCA_HZ: float = 6.0
const AVISO_ALFA_MIN: float = 0.35
const ESPESSURA_AVISO_PX: float = 3.0
const COR_VENTO := Color(0.85, 0.95, 1.0, 0.45)
const COR_GRUDENTO := Color(0.85, 0.85, 0.95, 0.55)
const COR_OLEO := Color(0.12, 0.08, 0.16, 0.8)
const COR_OLEO_BRILHO := Color(0.55, 0.4, 0.8, 0.6)
const COR_IMPACTO := Color(1.0, 0.85, 0.5, 0.7)
const COR_LIXO_CAINDO := Color(0.55, 0.45, 0.35)
const COR_MARE := Color(0.35, 0.4, 0.25, 0.75)
const COR_ESPUMA := Color(0.85, 0.9, 0.75, 0.9)
# Altura de onde o lixo/sacola cai durante o aviso (px do mundo) e tamanho do objeto
const QUEDA_ALTURA: float = 260.0
const QUEDA_TAMANHO: float = 14.0
# O impacto (anel que abre) fica visível este tempo depois do golpe
const IMPACTO_VISIVEL_SEG: float = 0.35
const SEGMENTOS_CIRCULO: int = 40

# --- Animação real (quadros PixelLab) dos chefes ---
# <PASTA_CHEFES_PIXELLAB><id>_idle_frames.png e <id>_ataque_frames.png: tira horizontal,
# quadros quadrados do tamanho da imagem base (nº de quadros = largura / altura)
const FPS_IDLE_CHEFE: float = 6.0
const FPS_ATAQUE_CHEFE: float = 10.0
# Com quadros reais, o movimento por código (flutuar, inflar, balançar) fica só nesta fração,
# para não somar dois movimentos
const FATOR_POSE_COM_QUADROS: float = 0.35
