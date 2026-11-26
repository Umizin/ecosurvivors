# Lixo Survivors

Serious game 2D (survivors-like) para o Desafio P2 · Desenvolvimento de Jogos Digitais · Univassouras Maricá.
Tema 03 · Meio ambiente e cidade limpa. O jogo treina **reconhecer o material do resíduo e a cor da lixeira sob pressão de tempo**, na triagem relâmpago de cada level-up.
Escopo em [docs/ESCOPO.md](docs/ESCOPO.md); regras em [docs/GDD.md](docs/GDD.md).

## Versão do motor (fixada)

**Godot 4.3-stable** (versão padrão, GDScript, sem .NET). Renderer **Compatibility** (OpenGL 3.3), para rodar nos PCs do laboratório.
Não abra o projeto em versões mais novas e salve: o Godot converte os arquivos e o grupo perde compatibilidade.

## Como abrir

1. Baixe o Godot 4.3-stable: https://godotengine.org/download/archive/4.3-stable/ (é portátil, não precisa instalar).
2. Abra o Godot, clique em **Importar**, escolha a pasta do projeto (o arquivo `project.godot`).
3. Na primeira abertura o Godot importa os arquivos. Se aparecer o aviso do GUT "got some new images", feche e abra o projeto de novo (acontece só uma vez).
4. Aperte **F5** para jogar (a cena inicial é `cenas/menu.tscn`).

## Menu

**Jogar** (abre a tela de seleção: personagem e pet) · **Loja** · **Álbum** · **Instruções** · **Opções** (volume: música, efeitos, mudo, salvo em `user://config.cfg`; a pausa tem o mesmo controle) · **Sair**.

Tela principal (2026-11-25): orla da lagoa de Maricá ao pôr do sol em escala inteira (×2 em 1280×720, ×3 em 1920×1080; bordas na cor do céu/chão), nuvens em parallax, logo com "pop" e flutuação, monstrinhos andando na areia com um personagem perseguindo de vez em quando e um pet passeando (sorteados entre os que têm PNG). Moedas e progresso do álbum discretos no canto. Navegação por teclado/controle com foco visível (o botão focado cresce); fade ao sair. Números em `scripts/config/menu.gd`; código em `scripts/ui/menu.gd` (botões), `cenario_menu.gd` (fundo, nuvens, logo) e `desfile_menu.gd` (bichos). Captura (sem `--headless`, com `--position 320,180`): `-s res://tests/simulacao/capturar_tela.gd -- cena=menu` → `docs/arte/captura_menu.png`.

## Controles

| Ação | Teclas |
|---|---|
| Andar | WASD ou setas |
| Responder a triagem (lixeira) | `1` azul (papel) · `2` vermelho (plástico) · `3` verde (vidro) · `4` amarelo (metal) · `5` marrom (orgânico) · `6` cinza (rejeito), ou clique na lixeira |
| Pular o balão de erro da triagem | qualquer tecla `1`–`6` ou clique |
| Escolher carta | `1`, `2`, `3` ou clique |
| Trocar as cartas (só com a melhoria "Trocar cartas" da loja) | `R` |
| Pausar (Continuar / Instruções / volume / Menu) | `ESC` ou `P` |
| Menus | mouse, ou Enter no botão em foco |

## Ciclo central: "Triagem relâmpago" (ESCOPO §3, revisado em 2026-11-22)

Depois do playtest (trocar de cor no meio da horda era difícil e pouco divertido), **ação e triagem são momentos separados**:

1. **Combate sem cor:** você anda; as armas (jato, vassoura, rede e as evoluções) disparam sozinhas e destroem **qualquer** resíduo. A horda vem em marés por material ("MARÉ DE PLÁSTICO!"). Lixo que encosta em você ou que o mar leva sobe a **Poluição**.
2. **Sacola:** cada item destruído entra na sacola (contador no HUD) e solta uma gema de XP.
3. **Level-up → TRIAGEM** (jogo pausado, ~5 s): 3 a 5 itens da sacola aparecem **um de cada vez**, grandes, com as 6 lixeiras sempre na mesma ordem e uma barra de tempo (3,0 s por item no 1º minuto → 1,8 s no último). Acerto: o item voa para a lixeira com confete e "+XP". Erro ou tempo esgotado: a lixeira errada treme, a certa pisca, o balão explica ("Copo de isopor é PLÁSTICO (EPS, ISOPOR) → lixeira VERMELHO" + motivo) e a Poluição sobe **4**.
4. **Cartas pelo resultado:** triagem perfeita = **2 cartas** (duas rodadas) + chuva de gemas; metade ou mais = 1 de 3; menos da metade = 1 de 2. Subiu vários níveis de uma vez: uma triagem por nível, em sequência.
5. **Combo de triagem:** acertos seguidos (através das triagens) multiplicam o XP das gemas do combate (x2 a partir de 3, x3 a partir de 6); um erro zera.
6. **Intruso dourado:** 4% dos intrusos nascem com aura dourada. Destruído, vai para a sacola e entra **garantido** na próxima triagem; acertado, vale 10× o XP do acerto (jackpot).
7. **Repetição espaçada:** itens errados nesta partida e em partidas anteriores (salvo no perfil) voltam com mais frequência; os ambíguos ganham peso no fim da partida.

Números em `scripts/config/triagem.gd` (todos com `# ESCOPO §3`), `progressao.gd`, `ondas.gd` e `recompensas.gd`.

## Recompensas e meta-progressão

- **Álbum:** cada item acertado **na triagem** pela 1ª vez vira figurinha (curiosidade, dica e fonte em `dados/curiosidades.json`).
- **Moedas e loja:** no fim da partida, moedas = acertos na triagem/2 + segundos/10 + 5 por triagem perfeita + 5 por dourado acertado + 30 se venceu. A loja vende melhorias pequenas (até 5% por nível) e os personagens salva-vidas e catadora. Sem dinheiro real, sem anúncio, sem "volte amanhã". A "Barreira de areia" reduz só a Poluição do lixo que escapa, nunca a do erro de triagem.
- **Evoluções:** arma no nível 5 + passiva par ≥ 1 libera a carta dourada de evolução (Jato + Cadência → Mangueira; Vassoura + Área → Furacão; Rede + Ímã → Rede de arrasto).
- O progresso fica em `user://perfil.json` (inclui os erros por item, usados na repetição espaçada); cada partida grava `user://partidas/<data>.json` com todos os registros da triagem (item, cor certa, cor respondida ou "tempo", acerto, tempo de resposta, minuto, dourado, ambiguidade), taxa de acerto e tempo médio de resposta por minuto, matriz de confusão e itens mais errados. Testes GUT e o bot usam `user://perfil_teste.json` e `user://partidas_teste/`.

## Etapa 2, parte 1: raridade, bueiro, ecopontos e chefes (2026-11-24)

- **Raridade das cartas (ESCOPO §5 Etapa 2e):** comum, incomum, rara, épica e lendária multiplicam a força da melhoria (×1; ×1,3; ×1,6; ×2; ×2,5). Passiva: o bônus × multiplicador; arma: +dano naquela arma ((mult − 1) × 50%). O sorteio usa **pesos pela qualidade da última triagem**: perfeita puxa para as altas, ruim para as baixas (`PESOS_RARIDADE` em `scripts/config/upgrades.gd`). A carta entra de costas e vira; a lendária brilha e tem som próprio. A evolução continua com a carta dourada.
- **Bueiro entupido (2f):** o 1º aos 40 s, depois a cada 60-75 s, no máximo 1, com seta na borda da tela. Fique 3 s dentro do círculo (sair pausa, não zera) → 1 carta bônus entre 3, sem triagem, com peso para as raridades altas. Números em `scripts/config/mapa.gd`.
- **Tampinhas e ecopontos (2g):** monstrinhos soltam tampinha (6%), puxada pelo ímã. 3-4 ecopontos no mapa; encostar com tampinhas suficientes paga o preço (8, cresce ×1,6 por abertura) e dá **1 item** com raridade (pesos da última triagem). Itens acumulam: Chinelo (velocidade), Protetor solar (menos Poluição quando o lixo encosta), Garrafinha (limpa Poluição devagar), Boné (área), Óculos de sol (crítico: dano ×2), Luva (dano), Sacola retornável (ímã), Apito (cadência). Na loja, aba **Itens**: só os liberados entram no sorteio (Chinelo, Luva e Sacola já vêm liberados). Números em `scripts/config/itens.gd` e `meta.gd`.
- **Chefes com tempo (2i):** 1:30 Sacolão (estoura em 4-6 sacolinhas de verdade), 3:00 Pneu Rolante (linha de aviso e carga em linha reta), 4:30 Ilha de Lixo (solta ondas de monstrinhos). Barra no topo com nome e relógio: **60 s** para derrotar, senão afunda na lagoa e soma +25 de Poluição. Derrotado: chuva de gemas, ecoponto grátis onde caiu e 4 resíduos direto na sacola (vão para a triagem). Moedas: +15 por chefe, +40 pela Ilha de Lixo. Números em `scripts/config/chefes.gd`.
- **Jogo sério:** nada disso faz a triagem pelo jogador. Os itens mexem só no combate e na Poluição do combate (o erro da triagem continua +4); a raridade das cartas e dos itens pagos melhora com a triagem perfeita; os resíduos do chefe caem na triagem.
- **Resultado e telemetria:** chefes derrotados/afundados, bueiros consertados, ecopontos abertos, tampinhas, itens (id + raridade) e cartas por raridade (também no JSON da partida).

## Etapa 2, parte 2: Maricá, personagens, fusões e pets (2026-11-25)

- **Mapa (2b):** a orla da LAGOA de Maricá: montanhas ao fundo com parallax, lagoa animada (variação sorteada por célula), areia com 2 quadras de vôlei, calçadão com "MARICÁ" no piso, ciclovia vermelha e rua. Postes com bandeirinha, amendoeiras, quiosques, bancos, lixeiras, bicicletário e barcos. O personagem passa atrás dos props altos. Joga-se da beira da lagoa até o fim do calçadão; o lixo que escapa vai para a lagoa. A praia antiga continua em `scripts/config/arena.gd` (`USAR_MAPA_MARICA = false`).
- **Personagens (2d):** gari (jato; desde a Etapa 2.5, vassoura), catadora (rede), salva-vidas (boia bumerangue), jogadora de vôlei (bola que quica), surfista (onda da maré) e ciclista (sino da bike). Cada um tem um bônus pequeno (`scripts/config/meta.gd`). Destravar um personagem na loja coloca a arma dele nas cartas de todos. **Jogar** abre a seleção de personagem e pet.
- **Fusões (2d):** duas armas no nível 5 liberam uma carta LENDÁRIA garantida que substitui as duas: Jato + Onda = Tsunami de limpeza; Bola + Boia = Cortada relâmpago; Vassoura + Sino = Ciclone sonoro.
- **Pets (2h):** capivara, garça, caranguejo e tartaruga (aba "Pets" da loja; escolha na seleção). Fraquinhos; nenhum mexe na triagem.
- **Animações (2j):** respiração parado e poeira a cada passo.
- **Ajustes:** um ecoponto novo surge 25 s depois que sobram menos de 2 pagos fechados; avisos no canto inferior direito.
- Bot: `personagem=ciclista pet=caranguejo`; capturas `captura_etapa2=fusao`, `capturar_tela.gd -- cena=selecao`.

## Habilidades dos chefes, animação real e sons por material (2026-11-25)
- Cada chefe tem habilidades **telegrafadas**: a área pisca em vermelho no chão por 0,9-1 s e só quem continua DENTRO é atingido (o "dano" é Poluição). Sacolão: **Rajada de vento** (cone; empurra o jogador e arrasta gemas/tampinhas por 1,5 s) e **Embrulho** (3 sacolas caem em pontos marcados e viram plástico grudento que deixa lento). Pneu Rolante: **Investida** (linha de aviso), **Rastro de óleo** (a linha fica roxa: essa investida deixa poças que fazem escorregar com inércia) e **Quique pesado** (sombra onde vai cair + anel de impacto que empurra). Ilha de Lixo: **Ondas de monstrinhos**, **Chuva de lixo** (5 pontos; o lixo que cai vira 1 monstrinho do catálogo, que vai para a triagem quando destruído) e **Maré suja** (faixa horizontal atravessada por uma onda que empurra). Números em `scripts/config/chefes.gd`; áreas em `scripts/entidades/perigo.gd`.
- Animação real: se existir `assets/residuos/monstros_pixellab/<id>_andar_<sul|leste|norte>_frames.png` (grade 2x2 de 40 px) o monstrinho usa os quadros (oeste = leste espelhado) e o quique por código fica suave; sem o arquivo, a animação por código de antes. Chefes: `assets/chefes/pixellab/<id>_idle_frames.png` (loop) e `<id>_ataque_frames.png` (toca ao usar habilidade).
- Sons: golpe e morte com o timbre do MATERIAL (pela cor da lixeira certa), grunhido/rugido/explosão dos chefes, um aviso por habilidade. Gerar só os novos: `python tools/audio/gerar_sfx.py hit_papel ...` (sem argumentos gera todos).
- Captura (sem `--headless`): `-- captura_etapa2=habilidades chefe=ilha_de_lixo habilidade=chuva captura_nome=captura_habilidades` → `docs/arte/captura_habilidades.png`. O bot desvia dos avisos (igual em todos os modos) e o resumo imprime quantos golpes de habilidade o acertaram.

## Etapa 2.5: mais conteúdo (2026-11-25)
- **Gari começa com a vassoura** (o jato continua sempre nas cartas).
- **Uma evolução para cada arma** (arma nível 5 + passiva ≥ 1 → carta dourada garantida, substitui a arma): Boia + Velocidade → **Jet ski de resgate** (3 jet skis numa órbita larga que vai e volta, golpeando quem está no caminho); Bola de vôlei + Área → **Bola de praia gigante** (rebate nas bordas da tela e esmaga em área a cada quique); Onda + Ímã → **Ressaca** (linha que puxa os monstrinhos para ela e golpeia todos); Sino + Cadência → **Trio elétrico** (pulsos a cada 0,6 s, maiores, com uma batida forte a cada 4). Números em `scripts/config/armas.gd`.
- **Evolução × fusão são caminhos alternativos:** a arma que evolui sai do arsenal e não entra mais em fusão; a que entra numa fusão não evolui (`Upgrades.evoluir`/`fundir` conferem as armas base). Se as duas cartas aparecem juntas, o jogador escolhe.
- **12 itens novos** com raridade BASE fixa (cada cópia vale o bônus cheio) e máximo de cópias (cheio = sai do sorteio): Figa (sorte: mais peso nas raridades altas de cartas e itens), Relógio (+8% XP), Chave de grifo (bueiro 25% mais rápido e carta melhor), Chave do ecoponto (10% de abrir sem cobrar), Cofrinho (+15% tampinhas), Mochila (+1 projétil; nas armas de pulso/aura, +12% de raio), Megafone (+15% de dano em chefes), Peneira (12% de gema extra), Guarda-sol (parado 1 s limpa Poluição), Pimenta biquinho (25% de o golpe explodir em área), Chinelada (2% de dano ×20, "CHINELADA!" com tremor) e Aspirador de pó (a cada 24 s puxa todas as gemas e tampinhas). O ecoponto sorteia o item com peso pela raridade base (comum 10, incomum 6, rara 4, lendária 2); o grátis do chefe soma sorte. Relógio, cofrinho e megafone já vêm liberados; os outros na aba Itens. Números em `scripts/config/itens.gd` e preços em `meta.gd`. Nenhum mexe na triagem.
- **Pets mais soltos:** passeiam num anel de 90-140 px em volta do jogador, não entram no "espaço pessoal" (56 px) e correm de volta acima de 220 px (`scripts/config/pets.gd`).
- Captura (sem `--headless`, com `--position 320,180`): `-- captura_etapa2=evolucoes2 captura_seg=25` → `docs/arte/captura_evolucoes2.png`.
- **Sons próprios dos itens:** chinelada (tapa estalado), pimenta ("fsss-pá") e aspirador (sucção de 0,6 s), em `tools/audio/gerar_sfx.py` (`python tools/audio/gerar_sfx.py chinelada pimenta aspirador`).
- **Tela principal remodelada** (ver a seção Menu acima).

## Etapa 2.6: mapa remodelado e vivo (2026-11-25)
- **Arte do mapa: escolha por parte** em `scripts/config/arena.gd`: `CHAO_PIXELLAB` (tiles Wang de cantos do PixelLab × tileset antigo com montanhas), `OBJETO_NOVO` (dicionário **objeto a objeto**: `poste`, `quiosque`, `rede_volei`, `coqueiro`, `amendoeira`, `banco`, `lixeira`, `bicicletario`, `barco`, `pedras`, `arbustos`, `letreiro_3d`; true = PixelLab, false = antigo) e `COLETAVEIS_PIXELLAB` (ecoponto, bueiro, tampinha, gema e moeda). Sem o PNG novo, cada parte volta sozinha para a antiga. **Escolha atual (usuário, 2026-11-25):** chão ANTIGO; quiosque, postes, rede de vôlei e coqueiros ANTIGOS (o coqueiro antigo é o da praia de mar, `assets/cenario/coqueiro.png`, porque o mapa antigo de Maricá não tinha coqueiro); ecoponto, bueiro e os demais objetos NOVOS. Pedras, arbustos e letreiro 3D não têm versão antiga (false = não aparecem); os arbustos só existem com o chão novo (precisam da grama). O **letreiro MARICÁ 3D**: com o chão novo, o grande na grama; com o chão antigo, uma versão a 1/3 (`letreiro_marica_3d_pequeno.png`, reduzida por script) de pé na borda de baixo do calçadão, coluna 29,5, no lugar do 2º letreiro pintado no piso. Capturas: `docs/arte/captura_mapa_final_dia.png` e `captura_mapa_final_noite.png`.
- **Chão em tiles Wang** (`scripts/entidades/chao_wang.gd`): cada vértice da grade tem um terreno (lagoa → areia molhada → areia → calçadão → ciclovia → grama → asfalto) e cada célula escolhe o tile pelos 4 cantos (`8*NW + 4*NE + 2*SW + SE`). Beira da lagoa irregular; tiles cheios de textura sem direção espelhados ao acaso; tufos de grama. Mesma área jogável de antes.
- **Dia e noite** (`scripts/sistemas/ciclo_dia.gd`, curva em `scripts/config/ambiente.gd`): começa à tarde, entardece (laranja/rosado) por volta de 2:50 e anoitece (azul) entre 3:10 e 3:55. O cenário escurece bem; monstrinhos, gemas, objetos, pets e o jogador escurecem pouco (nunca abaixo de 80%), então à noite eles "saltam" do fundo. Brilho suave em volta do jogador. A lagoa reflete o céu (shader `shaders/lagoa_reflexo.gdshader`). **Postes acendem em sequência** a partir de ~3:18: `poste_aceso.png` (no antigo, a lâmpada é clareada por código) + halo amarelo no chão (sprite aditivo). HUD, menu e triagem não mudam. Só aparência: nenhuma regra depende da hora.
- **Vento** (`scripts/entidades/vento.gd` + `shaders/vento_*.gdshader`): árvores, coqueiros, arbustos e tufos inclinam com o pé parado; a bandeira do poste e a malha da rede ondulam em pixels inteiros; rajadas a cada 6–14 s.
- **Ciclistas** (`scripts/sistemas/ciclistas.gd`, `scripts/entidades/ciclista.gd`): a cada 10–20 s um dos 2 ciclistas atravessa a ciclovia (mão de direção: indo para a direita na faixa de baixo), às vezes com campainha (`bike_campainha.wav`). Só decoração: sem colisão, não é alvo, fora da área jogável; passa atrás do letreiro 3D. Ficam em escala inteira ×2 (~30% maiores que o gari): pessoa montada é mais alta, a ciclovia é fundo e reduzir quebraria a pixel art.
- Capturas (sem `--headless`, com `--position 320,180`): `-- captura_etapa2=mapa_dia captura_seg=3` → `docs/arte/captura_mapa_dia.png`; `captura_etapa2=mapa_noite` → `captura_mapa_noite.png`; `captura_etapa2=mapa_noite mapa_antigo=1 captura_nome=captura_mapa_antigo_noite` → arte antiga à noite, para comparar.

## Como rodar os testes (GUT)

No editor: menu inferior **GUT** → Run All.

No terminal (sem abrir o editor), dentro da pasta do projeto:

```
Godot_v4.3-stable_win64_console.exe --headless --path . --import
Godot_v4.3-stable_win64_console.exe --headless --path . -s addons/gut/gut_cmdln.gd
```

A configuração dos testes está em `.gutconfig.json` (pasta `tests/unit/`).
Os testes de catálogo imprimem 1 ERROR e 1 WARNING de propósito: eles conferem que um JSON quebrado não trava o jogo.

## Simulação com bot (balanceamento e desempenho)

`tests/simulacao/simular.gd` roda uma partida sem ninguém jogando. O movimento é igual em todos os modos (foge da horda e busca gemas); muda só a triagem.

```
Godot_v4.3-stable_win64_console.exe --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=certo semente=1
```

- `modo=certo` (responde a lixeira certa em 0,8 s, com 10% de erro nos itens ambíguos), `modo=aleatorio` (lixeira qualquer em 0,8 s) ou `modo=lento` (deixa o tempo estourar).
- `semente=N` define a semente do gerador do bot e dos sistemas explicitamente semeados pela simulação. Outros geradores podem permanecer fora desse controle; portanto, a semente não garante a repetição integral dos eventos e das estatísticas. `seg=N` limita o tempo (padrão 310). No fim sai uma linha `RESUMO` (vitória, triagens, perfeitas, taxa de acerto, tempo de resposta, Poluição total e da triagem, escapes, dourados, moedas).
- `estresse=300` mantém 300 itens vivos e desliga a Poluição (teste de desempenho).
- Capturas (sem `--headless`): `captura_triagem=130` → `docs/arte/captura_triagem.png`; `captura_combate=200` → `docs/arte/captura_combate.png`; `captura_evolucao=75` → `docs/arte/captura_evolucao.png`.
- Capturas da Etapa 2 (sem `--headless`, com `--position 320,180`): `captura_etapa2=chefe captura_seg=20` → `docs/arte/captura_chefe.png`; `captura_etapa2=ecoponto` → `captura_ecoponto.png`; `captura_etapa2=cartas_raridade` → `captura_cartas_raridade.png`. O bot também vai até o bueiro e até o ecoponto que consegue pagar (igual em todos os modos), e o fim imprime chefes, bueiros, tampinhas, itens e raridades.
- Capturas do álbum e da loja: `Godot_v4.3-stable_win64_console.exe --path . -s res://tests/simulacao/capturar_tela.gd -- cena=album` (ou `cena=loja`).

## Modo de teste curto

Em `scripts/config/partida.gd`, `MODO_DEBUG_PARTIDA_CURTA = true` encurta a partida para 60 s (as 5 etapas de progressão são comprimidas). **Deixar `false` na entrega.**

## Como trocar a arte

Coloque o PNG em `assets/residuos/<id>.png` (imagem parada) ou `assets/residuos/<id>_anim.png` (2 quadros lado a lado), com o `id` do item em `dados/residuos.json`. O personagem usa `assets/jogador/jogador_folha.png` (4 direções). Todos os caminhos de arte ficam em `scripts/config/arte.gd`; sem o arquivo, o jogo usa um desenho por código. O filtro de textura é Nearest (pixel art nítida) e a escala é sempre inteira. A fonte (Pixelify Sans) é definida em Projeto → Configurações → GUI → Tema → Fonte personalizada.

## Estrutura

```
cenas/              menu, instrucoes, jogo, resultado, album, loja, jogador, residuo, jato, hud, triagem, tela_cartas, pausa (.tscn)
scripts/autoload/   Eventos (sinais), Config (constantes), Telemetria (métricas + JSON), Tema (botões/painéis),
                    Perfil (user://perfil.json), Audio (efeitos, música, volume)
scripts/config/     todos os números do jogo, com comentário "# ESCOPO §N" (armas, upgrades, coleta, arte...)
scripts/armas/      arma_base (comum a todas, golpe sem cor) + arma_jato, arma_vassoura, arma_rede
                    + evoluções arma_mangueira, arma_furacao, arma_rede_arrasto, arma_jet_ski,
                    arma_bola_gigante, arma_ressaca (o trio elétrico usa arma_sino)
scripts/entidades/  jogador, residuo, jato, vassoura, rede, rede_arrasto, gema, arena (+ arena_marica, arena_viva,
                    chao_wang, vento, ciclista), visual_jogador, visual_residuo
shaders/            vento_vegetacao, vento_tecido, lagoa_reflexo (.gdshader, só aparência)
scripts/sistemas/   triagem (sacola + triagem relâmpago: a regra central), coleta (dano e destruição, sem cor),
                    ondas (+ intruso dourado), progressao, gemas, upgrades (+ evoluções), partida, catalogo,
                    moedas, loja, album, ciclo_dia (dia e noite), ciclistas
scripts/ui/         hud, tela_triagem, tela_cartas, pausa, menu, instrucoes, resultado, efeitos, legenda_cores, impacto
                    (pausa de impacto e tremor), controle_volume, album, loja
default_bus_layout.tres  buses de áudio Master / Musica / SFX
dados/residuos.json catálogo de resíduos (mantido pelo especialista-residuos)
dados/curiosidades.json curiosidade, dica e fonte de cada item (álbum)
tests/unit/         testes GUT
tests/simulacao/    bot de simulação (não é teste GUT)
addons/gut/         GUT 9.3.1 (MIT)
```
