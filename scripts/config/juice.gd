extends RefCounted
## Efeitos de recompensa e de erro (ESCOPO §6). Todo valor visual mora aqui.

# ESCOPO §6: confete na cor da lixeira no acerto (na triagem)
const PARTICULAS_ACERTO_TRIAGEM: int = 24
# Estouro do item destruído no combate: cor NEUTRA (nunca cor de lixeira), menos partículas
const PARTICULAS_ESTOURO: int = 8
const COR_ESTOURO_COMBATE := Color(1.0, 1.0, 0.92)
const DURACAO_PARTICULAS_SEG: float = 0.6
const VELOCIDADE_PARTICULAS: float = 220.0
# Escala do confete (sprite branco de 8 px tingido na cor da lixeira)
const ESCALA_PARTICULA: float = 2.0
# Tamanho do confete desenhado por código, se o sprite não existir
const TAMANHO_PARTICULA: float = 6.0
# ESCOPO §8 (riscos): limite de efeitos simultâneos para o confete não virar ruído
const MAX_EFEITOS_SIMULTANEOS: int = 40

# ESCOPO §6: "+10" pulando
const DURACAO_TEXTO_FLUTUANTE_SEG: float = 0.8
const SUBIDA_TEXTO_FLUTUANTE: float = 60.0
const TAMANHO_FONTE_TEXTO_FLUTUANTE: int = 26
const CONTORNO_TEXTO: int = 8

# Animação do resíduo coletado (encolhe) e afundando na lagoa
const DURACAO_COLETA_SEG: float = 0.15
const DURACAO_AFUNDAR_SEG: float = 0.5
# Piscada branca quando o golpe tira resistência mas não recolhe o item
const DURACAO_PISCADA_DANO_SEG: float = 0.12
const COR_PISCADA_DANO := Color(1.8, 1.8, 1.8)
# Contorno grosso dos desenhos por código (fallback) e dos textos
const ESPESSURA_CONTORNO: float = 3.0
const COR_CONTORNO := Color(0.12, 0.10, 0.10)
# Resíduo NEUTRO no desenho provisório: creme, para reconhecer pelo material e não pela cor
const COR_RESIDUO := Color(1.0, 0.98, 0.90)
const RAIO_RESIDUO: float = 20.0
const COR_JOGADOR := Color(1.0, 0.80, 0.62)

# ESCOPO §6 (pixel art). Altura-alvo na tela; o sprite é ampliado em escala
# INTEIRA mais próxima disso, para os pixels ficarem todos do mesmo tamanho.
const ALTURA_SPRITE_RESIDUO: float = 48.0
const ALTURA_SPRITE_JOGADOR: float = 64.0
# Quadros por segundo das animações
const FPS_ANIM_RESIDUO: float = 4.0
const FPS_ANIM_JOGADOR: float = 8.0
# --- Armas (sprites brancos tingidos na cor própria de cada arma, config/armas.gd) ---
const ESCALA_SPRITE_ARMA: float = 2.0
# Vassoura e evoluções de área: disco claro embaixo do sprite mostra a área de golpe
const ALFA_DISCO_COR_ARMA: float = 0.55
const GIRO_VASSOURA_RAD_SEG: float = 9.0
# Rede: giro no voo e duração da animação de impacto
const GIRO_REDE_RAD_SEG: float = 6.0
const DURACAO_IMPACTO_REDE_SEG: float = 0.35

# --- Gemas de XP (ESCOPO §3 item 3) ---
# Escala inteira por faixa de valor (config/progressao.gd FAIXAS_VALOR_GEMA)
const ESCALA_GEMA: Array[float] = [2.0, 3.0, 4.0]
# Tom por faixa (multiplica o violeta do sprite). Nenhuma cor de lixeira, para não confundir.
const TINTA_GEMA: Array[Color] = [Color(1, 1, 1), Color(0.7, 1.0, 1.0), Color(1.0, 0.75, 0.9)]
const FPS_GEMA: float = 8.0
const RAIO_GEMA_PROVISORIA: float = 6.0
const COR_GEMA_PROVISORIA := Color(0.62, 0.35, 0.95)

# --- Cartas de level-up (ESCOPO §6: cartas brilhantes comum, rara e épica) ---
# A moldura de 48x64 px é ampliada em escala inteira
const ESCALA_CARTA: int = 5
const ESCALA_ICONE_CARTA: float = 4.0
const FONTE_TITULO_CARTA: int = 22
const FONTE_TEXTO_CARTA: int = 17
const ESPACO_ENTRE_CARTAS: int = 28
const DURACAO_ENTRADA_CARTA_SEG: float = 0.18
# ESCOPO §5 Etapa 2e/2j: a carta entra de COSTAS (carta_verso.png) e vira. Uma carta depois
# da outra. Entrada + atrasos + virada < ATRASO_ACEITAR_CARTA_SEG (0,4 s): o jogador nunca
# escolhe uma carta que ainda não viu.
const DURACAO_VIRAR_CARTA_SEG: float = 0.16
const ATRASO_VIRAR_ENTRE_CARTAS_SEG: float = 0.02
# Brilho da lendária (brilho_lendario_anim.png: quadro 64x80 com a carta em 8,8)
const BORDA_BRILHO_LENDARIO_PX: int = 8
const QUADROS_BRILHO_LENDARIO: int = 4
const FPS_BRILHO_LENDARIO: float = 8.0
const FONTE_RARIDADE_CARTA: int = 16
# Texto "CRÍTICO!" do óculos de sol (pequeno: acontece muito)
const TAMANHO_FONTE_CRITICO: int = 18
const COR_TEXTO_CRITICO := Color(1.0, 0.55, 0.25)
# Quase opaco: o que está atrás (balão de erro, textos do mundo) não pode brigar com as cartas
const COR_FUNDO_LEVEL_UP := Color(0.08, 0.06, 0.15, 0.9)
const COR_TEXTO_CARTA := Color(0.16, 0.12, 0.2)

# --- Tema da interface (assets/ui/, 9-slice ampliado em escala inteira) ---
const ESCALA_UI: int = 3
const MARGEM_PAINEL_PX: int = 8
const MARGEM_BOTAO_PX: int = 6
const MARGEM_BARRA_XP_PX: int = 3
const FONTE_PADRAO_TAMANHO: int = 20
# Barra de rolagem das listas (loja, seleção, álbum), 2026-11-25: grossa o bastante para
# arrastar com o mouse, nas cores do jogo (trilho escuro, alça dourada)
const LARGURA_BARRA_ROLAGEM_PX: int = 14
const RAIO_BARRA_ROLAGEM_PX: int = 6
const COR_TRILHO_ROLAGEM := Color(0.08, 0.06, 0.15, 0.55)
const COR_ALCA_ROLAGEM := Color(1.0, 0.82, 0.2)
const COR_ALCA_ROLAGEM_REALCE := Color(1.0, 0.9, 0.5)
const COR_ALCA_ROLAGEM_PRESSIONADA := Color(0.9, 0.62, 0.1)
const ESCALA_ICONE_HUD: float = 2.0

# --- Aviso de maré (ESCOPO §3 item 1): banner grande no centro-topo ---
# Tempo total na tela (entrada + parado + saída) e as fases da animação
const DURACAO_BANNER_MARE_SEG: float = 2.0
const ENTRADA_BANNER_MARE_SEG: float = 0.25
const SAIDA_BANNER_MARE_SEG: float = 0.4
# "Pulo" de entrada: começa maior e assenta no tamanho normal
const ESCALA_INICIAL_BANNER_MARE: float = 1.6
const TAMANHO_FONTE_BANNER_MARE: int = 64
const TAMANHO_FONTE_SUBTITULO_MARE: int = 24
const CONTORNO_BANNER_MARE: int = 16
# Cores NEUTRAS de propósito: nada de cor de lixeira no aviso, para não entregar a resposta
const COR_TEXTO_BANNER_MARE := Color(1.0, 1.0, 1.0)
const COR_CONTORNO_BANNER_MARE := Color(0.05, 0.18, 0.32)
# Rótulo fixo da maré no HUD ("Maré: plástico · 8 s")
const TAMANHO_FONTE_ROTULO_MARE: int = 22

# --- Pausa (ESC) ---
const COR_FUNDO_PAUSA := Color(0.05, 0.04, 0.10, 0.92)

# --- Etapa 1.5: juice extra ---
# Pausa de impacto (hit-stop): o tempo do jogo quase para por um instante nos golpes
# fortes. Usa Engine.time_scale; o temporizador ignora a escala de tempo para voltar certo.
const HIT_STOP_ESCALA_TEMPO: float = 0.05
const HIT_STOP_EVOLUCAO_SEG: float = 0.06
# Tremor de tela quando a evolução entra em jogo
const TREMOR_EVOLUCAO_PIXELS: float = 12.0
const TREMOR_EVOLUCAO_SEG: float = 0.35
# Texto grande do combo de triagem nos marcos (ESCOPO §6 "x10! Separação perfeita!").
# Marcos menores que antes: o combo agora conta itens da triagem (3 a 5 por level-up).
const TEXTO_MARCO_COMBO := {
	5: "x5! Olho treinado!",
	10: "x10! Separação perfeita!",
	20: "x20! Mestre da triagem!",
}
const ESCALA_POP_COMBO: float = 1.6
const DURACAO_POP_COMBO_SEG: float = 0.3
# "+XP" pulando: começa maior e assenta
const ESCALA_POP_TEXTO: float = 1.5
const DURACAO_POP_TEXTO_SEG: float = 0.15
# Barra de XP: brilho pulsando quando está quase cheia
const FRACAO_BRILHO_XP: float = 0.85
const COR_BRILHO_XP := Color(1.5, 1.5, 1.2)
const DURACAO_PULSO_XP_SEG: float = 0.35
const ESCALA_PULO_BARRA_XP: float = 1.06
const DURACAO_PULO_BARRA_XP_SEG: float = 0.1

# --- Intruso dourado ---
const COR_DOURADA := Color(1.0, 0.82, 0.2)
const COR_TEXTO_DOURADO := Color(1.0, 0.86, 0.25)
# Aura desenhada por código se o sprite do brilho não existir
const RAIO_AURA_DOURADA: float = 30.0
const ALFA_AURA_DOURADA: float = 0.45
const FPS_BRILHO_DOURADO: float = 10.0
const ESCALA_BRILHO_DOURADO: float = 1.0
const PARTICULAS_DOURADO: int = 40
const VELOCIDADE_PARTICULAS_DOURADO: float = 320.0
const TAMANHO_FONTE_JACKPOT: int = 40

# --- Avisos rápidos (toasts) ---
const DURACAO_TOAST_SEG: float = 2.5
const TAMANHO_FONTE_TOAST: int = 22
const MAX_TOASTS: int = 4

# --- Telas da meta-progressão (álbum, loja) ---
const ESCALA_FIGURINHA: int = 2
const ESCALA_SPRITE_DETALHE: int = 5
const COLUNAS_ALBUM: int = 6
const ESCALA_ICONE_LOJA: float = 3.0
const ESCALA_RETRATO: float = 3.0
const FONTE_LOJA: int = 18
const COR_FUNDO_META := Color(0.62, 0.85, 0.93, 1)
const DURACAO_CONTAGEM_MOEDAS_SEG: float = 1.0
# Quadros por segundo das armas evoluídas (feixe, redemoinho, rede de arrasto)
const FPS_ARMA_EVOLUCAO: float = 12.0
# Rede de arrasto: tempo que a rede some depois do golpe final
const DURACAO_SUMIR_REDE_ARRASTO_SEG: float = 0.25
# Pilha de avisos ("Nova figurinha", bueiro, chefe derrotado...). Ajuste de 2026-11-25: saiu do
# canto superior direito (batia no combo e na barra do chefe) para o canto INFERIOR direito,
# crescendo para cima, num lugar fixo onde nada mais da HUD aparece.
const TOAST_BASE_PX: float = 24.0
const TOAST_MARGEM_PX: float = 20.0
# Largura máxima de um aviso (texto maior quebra a linha em vez de invadir o meio da tela)
const LARGURA_TOAST_PX: float = 420.0
# Controle de volume (menu e pausa)
const LARGURA_SLIDER_VOLUME: float = 160.0
const PASSO_SLIDER_VOLUME: float = 0.05
const FONTE_CONTROLE_VOLUME: int = 18

# --- Triagem relâmpago (ESCOPO §3 itens 3 e 4): rápida e gostosa ---
# Item grande no centro: arte de 32 px × 5 (escala inteira, pixels nítidos)
const TAMANHO_ITEM_TRIAGEM: float = 160.0
# Entrada do item com "pulo" e o voo até a lixeira no acerto
const ESCALA_INICIAL_ITEM_TRIAGEM: float = 0.4
const DURACAO_ENTRADA_ITEM_SEG: float = 0.12
const DURACAO_VOO_ITEM_SEG: float = 0.25
const ESCALA_FINAL_VOO: float = 0.3
# Aura do dourado: círculo atrás do item, pulsando
const ESCALA_AURA_TRIAGEM: float = 1.4
const PULSO_AURA_TRIAGEM: float = 1.12
const DURACAO_PULSO_AURA_SEG: float = 0.3
# As 6 lixeiras (lixeira_<cor>.png 32 px × 3) em botões da cor da lixeira
const TAMANHO_BOTAO_LIXEIRA := Vector2(150, 140)
const ESCALA_LIXEIRA_TRIAGEM: float = 3.0
const RAIO_CANTO_LIXEIRA: int = 14
const BORDA_LIXEIRA: int = 4
const FONTE_LIXEIRA_TRIAGEM: int = 18
# Lixeira que recebe o item dá um pulinho
const ESCALA_PULO_LIXEIRA: float = 1.12
# Erro: a lixeira errada balança e a certa pisca
const TREMOR_LIXEIRA_GRAUS: float = 8.0
const DURACAO_TREMOR_LIXEIRA_SEG: float = 0.3
const PISCADAS_LIXEIRA_CERTA: int = 3
const DURACAO_PISCADA_LIXEIRA_SEG: float = 0.12
const COR_BRILHO_LIXEIRA_CERTA := Color(1.8, 1.8, 1.8)
# Confete do acerto cai um pouco (gravidade) para parecer festa
const GRAVIDADE_CONFETE_TRIAGEM: float = 300.0
const TAMANHO_FONTE_XP_TRIAGEM: int = 30
# Barra de tempo: fica rosada quando falta pouco (rosa, não vermelho: vermelho é lixeira)
const FRACAO_BARRA_TEMPO_ALERTA: float = 0.3
const COR_BARRA_TEMPO_FIM := Color(1.0, 0.55, 0.8)
# Medalha no resumo da triagem perfeita (32 px de arte × 3)
const ESCALA_MEDALHA: float = 3.0
# Posição horizontal da medalha no palco da triagem (fração da largura)
const FRACAO_X_MEDALHA_TRIAGEM: float = 0.04

# --- Monstrinhos PixelLab no combate (2026-11-24): animação POR CÓDIGO ---
# Os sprites são parados (1 pose por direção); o "andar" vem destes números, aplicados num
# pivô nos PÉS do sprite (o achatamento não faz o monstro flutuar). Tudo em pixels de ARTE:
# dentro do SubViewport do mundo o movimento cai em pixels inteiros (nítido).
# Passos por segundo do quique (cada passo = 1 pulinho)
const PASSOS_SEG_MONSTRO: float = 3.2
# Altura do pulinho a cada passo (pixels de arte)
const QUIQUE_MONSTRO_PX: float = 1.5
# Squash & stretch: no chão achata (mais largo, mais baixo); no ar estica
const SQUASH_MONSTRO: float = 0.08
# Balanço lateral (gingado), em graus, no ritmo dos passos
const BALANCO_MONSTRO_GRAUS: float = 5.0
# Variação aleatória do ritmo por monstro (±fração): a horda não anda sincronizada
const VARIACAO_RITMO_MONSTRO: float = 0.2
# Quadros REAIS de andar (2026-11-25): monstros_pixellab/<id>_andar_<sul|leste|norte>_frames.png
# (grade 2x2 de 40 px). Quadros por segundo do andar desenhado:
const FPS_ANDAR_MONSTRO: float = 8.0
# Com quadros reais o quique/squash/gingado por código fica só nesta fração (suave), para
# o pé desenhado e o pulinho por código não somarem dois movimentos
const FATOR_POSE_COM_QUADROS_MONSTRO: float = 0.35
# Piscada de dano BRANCA: modulate bem acima de 1 estoura as cores para branco (o contorno
# escuro continua, então a silhueta fica legível)
const COR_PISCADA_DANO_MONSTRO := Color(6.0, 6.0, 6.0)
# Linha dos pés dentro do quadro de 40 px (medida nos sprites: o corpo termina em y ≈ 36-38)
const PES_MONSTRO_PX: float = 37.0
# "Puf" ao destruir: quadros por segundo e escala (arte de 32 px, igual à do mundo)
const FPS_PUF: float = 16.0

# --- Personagem PixelLab (gari, 48x48) ---
# Linha dos pés dentro do quadro de 48 px e quanto o desenho sobe em relação ao centro do
# corpo (o círculo de colisão fica na cintura/pernas, como num jogo visto de cima)
const PES_PERSONAGEM_PX: float = 47.0
const ELEVAR_PERSONAGEM_PX: float = 8.0
# Buffer de pixel art do personagem (o sprite é desenhado aqui em 1:1 e ampliado): cabe o
# quadro de 48 px com folga para o quique e a inclinação
const BUFFER_PERSONAGEM_PX: int = 72
# Passo por código nas direções sem animação de andar (bob + leve inclinação)
const PASSOS_SEG_PERSONAGEM: float = 4.0
const QUIQUE_PERSONAGEM_PX: float = 1.5
const INCLINACAO_PERSONAGEM_GRAUS: float = 4.0
# Quadros por segundo do andar desenhado no PixelLab (4 quadros = 2 passos)
const FPS_ANDAR_PERSONAGEM: float = 8.0
# Troca de direção do sprite só quando o outro eixo passa este fator: andando na diagonal
# (perto de 45°) o monstro não fica piscando entre "de lado" e "de frente"
const HISTERESE_DIRECAO: float = 1.25

# --- Animações extras do personagem (ESCOPO §5 Etapa 2j, 2026-11-25) ---
# Respiração parado: o corpo "encolhe" 1 px de arte a partir dos pés a cada meio ciclo
const RESPIRACAO_PERIODO_SEG: float = 1.6
const RESPIRACAO_PX: float = 1.0
# Folha antiga: <id>_idle_anim.png (4 quadros, olhando para baixo) no lugar do quadro parado
const FPS_IDLE_PERSONAGEM: float = 4.0
# Poeira de areia a cada passo (poeira_passo_anim.png, 4 quadros de 16 px)
const FPS_POEIRA: float = 12.0
# Onde a poeira nasce: abaixo do centro do corpo (nos pés), px do mundo
const POEIRA_ABAIXO_PX: float = 20.0
# Fica acima do chão e dos props, abaixo dos monstrinhos
const Z_POEIRA: int = -4
