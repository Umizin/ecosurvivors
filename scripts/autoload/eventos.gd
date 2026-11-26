extends Node
## Autoload "Eventos": barramento de sinais do jogo.
## Por que existe: quem faz a regra só AVISA o que aconteceu; HUD, efeitos e Telemetria
## escutam. Assim nenhuma cena precisa conhecer o caminho de outra (sem get_node("../..")).

# --- Partida ---
signal partida_iniciada()
## decorrido e restante em segundos
signal tempo_mudou(decorrido: float, restante: float)
signal poluicao_mudou(valor: float, maximo: float)
signal partida_terminou(vitoria: bool)
## ESCOPO §3 item 1: começou uma maré nova (Ondas avisa; HUD mostra o aviso, Telemetria grava).
## mare = {indice, dominante ("" na maré misturada), misturada, etapa, inicio_seg, fim_seg}
signal mare_mudou(mare: Dictionary)
## Pausa do jogador (ESC): aberta = true quando o painel aparece
signal pausa_mudou(aberta: bool)

# --- Combate (sem cor, ESCOPO §3 item 1) ---
## Uma arma encostou num resíduo. "origem" = id da arma (jato, vassoura, rede...).
## Quem tira a resistência e decide a destruição é a Coleta (scripts/sistemas/coleta.gd).
signal golpe(residuo: Node2D, origem: String, dano: int)
## ESCOPO §3 item 2: item destruído no combate. dados = dicionário do catálogo (com
## "dourado": true se era o intruso dourado). Vai para a sacola e solta uma gema.
## xp_item = XP do item antes do combo (a Progressao aplica o combo de triagem).
signal residuo_destruido(dados: Dictionary, posicao: Vector2, origem: String, xp_item: int)
## motivo: "lagoa" (a maré levou para a lagoa) ou "encostou" (tocou o jogador)
signal residuo_escapou(dados: Dictionary, motivo: String)
## A sacola mudou de tamanho (HUD mostra)
signal sacola_mudou(quantidade: int)

# --- Triagem relâmpago (ESCOPO §3 itens 3, 4, 6 e 8) ---
## Começou uma triagem (jogo pausado). itens = dicionários do catálogo (+ "dourado").
signal triagem_iniciada(itens: Array, tempo_por_item: float, primeira: bool)
## O item "indice" entrou na tela
signal triagem_item(indice: int, item: Dictionary)
## A tela (ou o bot) respondeu: cor da lixeira escolhida
signal triagem_responder(cor: String)
## Clique/tecla para pular o balão do erro
signal triagem_pular()
## Resposta avaliada. registro = {id, nome, cor_certa, cor_respondida, acerto, tempo_esgotado,
## tempo_resposta, minuto, dourado, ambiguidade, xp, item}. Só a Telemetria grava.
signal triagem_resposta(registro: Dictionary)
## Fim da triagem: {acertos, total, perfeita, cartas, escolhas, xp}
signal triagem_terminou(resultado: Dictionary)
## A triagem acabou de pedir as cartas: qtd por rodada e quantas rodadas (escolhas)
signal cartas_pedidas(qtd: int, escolhas: int)

# --- Progressão ---
## Uma gema de XP caiu no chão (valor já com o combo)
signal gema_solta(valor: int, posicao: Vector2)
## A gema encostou no jogador: agora o XP conta
signal gema_coletada(valor: int)
signal xp_mudou(xp_atual: int, xp_proximo_nivel: int, nivel: int)
## ESCOPO §3 item 6: combo de TRIAGEM (acertos seguidos entre triagens)
signal combo_mudou(combo: int, multiplicador: int)
signal nivel_subiu(nivel: int)

# --- Level-up com cartas ---
## cartas = lista de dicionários {tipo, id, nivel_novo, raridade}
signal cartas_oferecidas(cartas: Array)
signal carta_escolhida(indice: int)
## Uma rodada de cartas terminou (todas as escolhas feitas)
signal cartas_fechadas()
## Todo o level-up (triagens + cartas) acabou e o jogo vai despausar
signal levelup_concluido()
signal upgrade_aplicado(carta: Dictionary)
## Multiplicadores das passivas: {area, cadencia, ima, velocidade}
signal atributos_mudaram(atributos: Dictionary)
## Upgrades avisa quantas trocas de cartas (reroll da loja) ainda restam na partida
signal rerolls_mudou(restantes: int)
## A tela de cartas pede para trocar as cartas (tecla R ou botão)
signal reroll_pedido()

# --- Recompensas da decisão certa ---
## Ondas criou um intruso dourado (ESCOPO §3 item 7)
signal dourado_apareceu(dados: Dictionary)
## O dourado foi acertado NA TRIAGEM (xp = bônus já multiplicado)
signal dourado_acertado(dados: Dictionary, xp: int)
## Várias gemas de uma vez em volta de "posicao" (a soma dos valores = valor_total).
signal chuva_gemas(valor_total: int, posicao: Vector2, qtd: int)

# --- Meta-progressão (Perfil) ---
## Item acertado pela 1ª vez na triagem, na vida do perfil: nova figurinha no álbum
signal figurinha_desbloqueada(dados: Dictionary)
## A partida acabou e a Telemetria fechou o resumo (o Perfil credita as moedas)
signal partida_finalizada(resumo: Dictionary)

# --- Mapa: bueiro, tampinhas, ecopontos e itens (ESCOPO §5 Etapa 2f e 2g) ---
signal bueiro_surgiu(posicao: Vector2)
## O jogador entrou (true) ou saiu (false) do círculo do bueiro: liga/desliga o som de carga
signal bueiro_carga_mudou(carregando: bool)
signal bueiro_consertado(posicao: Vector2)
## Algo (bueiro) pede 1 rodada de cartas SEM triagem. A Triagem, dona da pausa, abre.
signal carta_bonus_pedida(origem: String)
## A Triagem abriu a rodada bônus: Upgrades sorteia (pesos de "origem") e a tela mostra
signal cartas_bonus_pedidas(qtd: int, origem: String)
signal tampinha_solta(posicao: Vector2)
signal tampinha_coletada(valor: int)
## Tampinhas no bolso e o preço do próximo ecoponto (HUD e os preços flutuantes)
signal tampinhas_mudou(quantidade: int, preco_proximo: int)
signal ecoponto_aberto(posicao: Vector2, gratis: bool)
## item = {id, nome, raridade, mult, qtd (cópias agora), descricao}
signal item_obtido(item: Dictionary)
## stacks = id -> {qtd, forca}; bonus = efeito -> valor somado (Itens.bonus_dos_itens)
signal itens_mudaram(stacks: Dictionary, bonus: Dictionary)
## Golpe crítico (óculos de sol): só para o efeito visual
signal golpe_critico(posicao: Vector2)
## ESCOPO §5 Etapa 2.5: um item "ativou" (chinelada, pimenta, chave do ecoponto, aspirador,
## guarda-sol). Só para o texto/som no mundo; a regra já foi aplicada por quem emitiu.
signal item_ativou(id: String, posicao: Vector2)

# --- Chefes com tempo (ESCOPO §5 Etapa 2i) ---
## info = {id, nome, vida_max, tempo_limite}
signal chefe_apareceu(info: Dictionary)
signal chefe_vida_mudou(vida: int, vida_max: int)
signal chefe_tempo_mudou(restante: float)
signal chefe_derrotado(id: String, posicao: Vector2)
## O tempo acabou: o chefe afundou na lagoa (a Partida soma Poluição)
signal chefe_afundou(id: String)
## O chefe encostou no jogador (a Partida soma Poluição)
signal chefe_encostou()
## A Ilha de Lixo solta uma onda de monstrinhos em volta dela (Ondas cria)
signal chefe_invocou(posicao: Vector2, qtd: int)
## Resíduos que entram direto na sacola (recompensa do chefe): a Triagem guarda
signal itens_para_sacola(itens: Array)

# --- Habilidades dos chefes (ESCOPO §5 Etapa 2i, 2026-11-25) ---
## O chefe começou uma habilidade (o aviso aparece agora): Audio toca rugido + aviso
signal chefe_habilidade(id_chefe: String, habilidade: String)
## Um golpe de habilidade acertou o jogador DENTRO da área: a Partida soma a Poluição
signal perigo_atingiu(tipo: String, poluicao: float)
## Efeitos no corpo do jogador (o Jogador aplica): empurrão, lentidão e escorregão
signal jogador_empurrado(impulso: Vector2)
signal jogador_lento(fator: float, segundos: float)
signal jogador_escorregou(segundos: float)
## Chuva de lixo da Ilha: o lixo que caiu ali vira 1 monstrinho (Ondas cria)
signal lixo_caiu(posicao: Vector2)

# --- Ambiente (ESCOPO §5 Etapa 2.6): só aparência ---
## Ciclo de dia e noite (scripts/sistemas/ciclo_dia.gd). fracao = 0 a 1 da partida; noite = 0
## a 1 (brilho das luzes). O mapa (arena) tinge o cenário e a lagoa e acende os postes.
signal ambiente_mudou(cor_cenario: Color, cor_lagoa: Color, noite: float, fracao: float)
