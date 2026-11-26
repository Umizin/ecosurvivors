# Lixo Survivors: escopo inicial (proposta para validação)

> Desafio P2 · Desenvolvimento de Jogos Digitais · Prof. Tiago Ruiz de Castro
> Tema do guarda-chuva: **03 · Meio ambiente e cidade limpa**
> Status: **RASCUNHO**. Os pontos marcados com ⚠️ dependem de decisão ou de evidência do grupo.

---

## 1. A frase do problema (passo 3 da aula)

> **Frequentadores da orla e moradores de Maricá descartam o resíduo na lixeira errada porque não reconhecem rapidamente de que material ele é feito (e quais itens "parecem" recicláveis mas são rejeito). O jogo treina esse reconhecimento sob pressão de tempo.**

- **Quem:** morador ou frequentador da orla e da lagoa, de 14 anos ou mais, diante de um conjunto de lixeiras coloridas.
- **Situação:** o descarte acontece em segundos, de pé, sem tempo para ler a placa.
- **O que não consegue fazer:** associar o item ao material e à cor certa, principalmente nos itens ambíguos: isopor, caixa de pizza engordurada, espelho, cupom fiscal, embalagem metalizada de salgadinho.
- ⚠️ **Evidência (item 01 da rubrica):** o professor cobra "problema com dono, situação **e evidência**", ou seja, uma prova de que o problema existe de verdade. Não pode ser um número tirado da internet sem fonte nem inventado. Plano simples (cerca de 1 hora):
  1. Imprimir ou mostrar no celular 10 fotos de resíduos comuns (garrafa PET, isopor, caixa de pizza, lata, espelho…).
  2. Pedir a 10–15 pessoas do campus que digam a cor da lixeira de cada um em até 30 segundos.
  3. Anotar acertos e erros numa planilha, com data e local.
  4. Resultado esperado: algo como "das 12 pessoas, 9 erraram o isopor e 11 erraram a caixa de pizza". Esse número **real** entra na seção 1 do GDD e mostra quais itens o jogo deve treinar mais.
  Bônus: o mesmo teste repetido **depois** de jogar vira prova de impacto para a seção 14.

## 2. Objetivo de impacto (como saber que ajudou)

Resultado observável: **os erros de separação por minuto caem ao longo da partida, e o tempo entre o item aparecer e ser coletado corretamente diminui.**

O jogo registra automaticamente:
| Métrica | Como mede |
|---|---|
| Erros por minuto | coletas com a cor errada, agrupadas por minuto |
| Tempo de reconhecimento | tempo entre o item entrar na tela e ser coletado com a cor certa |
| Matriz de confusão | material real × cor usada (ex.: "isopor → azul" 7×) |
| Itens que escaparam | itens que chegaram na areia ou na água sem coleta |

A tela final mostra esses números e permite exportar um JSON para a seção 14 (Testes).

**Hipótese de mudança:** quem joga 2 partidas reduz os erros por minuto do 1º para o 5º minuto, e os erros com itens ambíguos caem da 1ª para a 2ª partida.

## 3. Conceito do jogo: "survivors-like" de triagem

Gênero inspirado em *bullet heaven* (horda que cresce, arma automática, upgrades a cada nível). **É um jogo do gênero, não uma cópia:** nome, personagens, arte, sons e fases são nossos.

**Ciclo central**, revisado em 2026-11-22 após playtest do usuário: trocar de cor durante o combate deixava o jogo difícil e pouco divertido. Agora **a ação e a triagem são momentos separados**.

1. **Combate (sem cor):** o jogador anda pela orla (WASD/setas) e as armas disparam sozinhas, destruindo qualquer resíduo, como nos jogos do gênero. A horda vem em **marés por material** (aviso "MARÉ DE PLÁSTICO!"). Item que encosta no jogador ou é levado pela maré sobe a **Poluição** (a "vida").
2. **Sacola:** cada item destruído vai para a sacola do jogador e solta uma **gema de XP**, puxada pelo ímã.
3. **Level-up → TRIAGEM RELÂMPAGO** (jogo pausado, ~5 s): alguns itens da sacola aparecem **um de cada vez**, grandes, e o jogador aperta a lixeira certa (`1`–`6` ou clique nas 6 lixeiras). Há tempo-limite por item.
   - **Acerto:** o item voa para a lixeira com som e brilho.
   - **Erro ou tempo esgotado:** mostra o motivo ("Isopor é um tipo de plástico (EPS)…") e a lixeira certa, e **soma Poluição** (reciclável no lugar errado contamina a coleta).
4. **Resultado da triagem → cartas:**
   - **Triagem perfeita:** escolhe **2 cartas** (e chuva de gemas).
   - **Metade ou mais certa:** escolhe 1 entre 3 cartas (normal).
   - **Menos da metade:** escolhe 1 entre só 2 cartas.
5. **Cartas:** arma nova, subir arma (até nível 5), passiva ou evolução, como antes.
6. **Combo de triagem:** acertos seguidos entre triagens aumentam um multiplicador de XP; um erro zera.
7. **Intruso dourado:** item raro e brilhante no combate; se aparecer na triagem e for acertado, vale um bônus grande.
8. **Repetição espaçada:** os itens que o jogador errou voltam com mais frequência nas próximas triagens, e os ambíguos entram mais no fim da partida. O tempo-limite por item diminui ao longo da partida.

**Telemetria:** cada item da triagem registra acerto, tempo de resposta e minuto. É uma medida limpa de reconhecimento, sem ruído de mira ou posicionamento.

**Por que a mecânica é o aprendizado:** não dá para jogar bem sem reconhecer o material: a triagem decide quantas cartas você ganha e quanta Poluição você leva. Decidir a lixeira em menos de 2 segundos é exatamente a habilidade que falta na vida real. Se trocar o tema, a mecânica deixa de fazer sentido, o que passa no teste "o problema não é enfeite" do slide 15.

**Fim de partida:**
- **Vitória:** sobreviver aos 5 minutos da fase.
- **Derrota:** barra de Poluição chega a 100%.
- **Resultado:** tela de métricas (erros/min, matriz de confusão, itens mais confundidos com a explicação certa).

## 4. Progressão (canal de fluxo)

Os materiais entram **um de cada vez**, para o jogador não ser soterrado logo no início:

| Minuto | O que entra | Pressão |
|---|---|---|
| 0–1 | papel (azul) e plástico (vermelho) | lenta, poucos itens |
| 1–2 | + metal (amarelo) | densidade sobe |
| 2–3 | + vidro (verde) | velocidade +10% |
| 3–4 | + orgânico (marrom) | ondas em "maré" |
| 4–5 | + **itens ambíguos e rejeito (cinza)** | pico final |

Todos os números ficam em `scripts/config/` e são ajustados pelo agente de balanceamento.

## 5. Escopo: o que está dentro e fora

**Etapa 1: loop do gênero (MVP, em andamento)**
- [x] Tela inicial + instruções, 1 fase de 5 min na orla, 6 cores, 26 itens com fonte
- [x] Troca de cor, contaminação com explicação, Poluição, vitória e derrota, combo
- [ ] Gemas de XP com ímã
- [ ] Level-up com 1 de 3 cartas; 3 armas (jato, vassoura, rede) com níveis 1–5; 4 passivas
- [ ] Resistência dos itens + contaminação que vira rejeito (cinza)
- [ ] Horda maior (centenas no fim) sem travar
- [ ] Cenário e personagem em pixel art integrados
- [ ] Tela final com métricas + exportação JSON
- [ ] Sons de acerto, erro e level-up

**Etapa 1.5: diversão (escolha do usuário, 2026-11-22)**
- [x] Som e efeitos: plim que sobe de tom no combo, música de praia, estouros, pausa de impacto, tremor de tela, chuva de gemas no level-up
- [x] **Intruso dourado:** intruso raro e brilhante que vale 10× XP se acertado na cor certa (torna reconhecer intrusos uma caça ao tesouro)
- [x] ~~Maré perfeita~~ → substituída pela **triagem perfeita** (2 cartas + chuva de gemas) em 2026-11-22
- [x] **Evoluções de arma** (arma nível 5 + passiva nível ≥ 1 → carta de evolução):
  - Jato + Cadência → **Mangueira de pressão** (jato contínuo)
  - Vassoura + Área → **Furacão de vassouras**
  - Rede + Ímã → **Rede de arrasto** (puxa itens da cor ativa)
- [x] **Álbum de resíduos:** cada item acertado pela 1ª vez vira uma figurinha com uma curiosidade real e com fonte (aprende fora da partida)
- [x] **Moedas de reciclagem + loja** entre partidas: melhorias permanentes pequenas e personagens (salva-vidas: mais rápida; catadora: ímã maior). Sem dinheiro real. Salvo em `user://`.

**Etapa 2: "bem Megabonk" + tema Maricá (pedido do usuário, 2026-11-24)**

*2a. Correções urgentes*
- [x] Jogo trava ao escolher cartas (reproduzir em todos os fluxos: triagem perfeita com 2 rodadas, vários level-ups seguidos, troca de cartas, clique × tecla)
- [x] Movimento "travado": interpolação de física, movimento suave com aceleração, câmera sem tremor de pixel snap

- [x] *2b. Mapa com a cara de Maricá* (referência: foto da orla da lagoa enviada pelo usuário). **Lagoa** calma no topo com montanhas ao fundo (no lugar do mar), areia com **redes de vôlei**, **calçadão com "MARICÁ" escrito no piso**, **ciclovia vermelha**, **postes com bandeirinhas vermelhas**, árvores amendoeiras e quiosques. Cores da orla (vermelho, branco, amarelo). Sem brasão ou logotipo oficial da prefeitura: só o nome da cidade e as cores.

*2c. Lixo-monstrinho*: no combate, cada resíduo é um **monstrinho** feito do próprio objeto (olhos, boca, perninhas), ainda reconhecível. Ao ser destruído, vira o **objeto real**, que cai na sacola. A triagem mostra o objeto real.

- [x] *2d. Personagens, cada um com a sua arma inicial* (desbloqueados na loja com **pontos de reciclagem**, a moeda entre partidas):
| Personagem | Arma inicial | Ideia |
|---|---|---|
| Gari | Jato de coleta | inicial, grátis |
| Catadora | Rede de coleta | ímã maior |
| Salva-vidas | **Boia bumerangue** (nova) | mais rápida |
| Jogadora de vôlei | **Bola de vôlei** quicante entre inimigos (nova) | mais área |
| Surfista | **Onda da maré** (nova; arte já existe) | mais dano |
| Ciclista | **Sino da bike**, pulso em volta (nova) | mais velocidade |
Destravar um personagem coloca a arma dele no sorteio de cartas de todos os personagens.
**Fusões** (duas armas no nível máximo → arma fundida, carta lendária): Jato + Onda → **Tsunami de limpeza**; Bola de vôlei + Boia → **Cortada relâmpago**; Vassoura + Sino → **Ciclone sonoro**. As evoluções atuais (arma + passiva) continuam.

- [x] *2e. Raridade das cartas em 5 níveis*: comum, incomum, rara, épica, lendária. A raridade multiplica a força da melhoria (×1, ×1,3, ×1,6, ×2, ×2,5). **A triagem perfeita aumenta a chance de raridade alta** (liga o aprendizado à recompensa).

- [x] *2f. Bueiro entupido (esgoto)*: aparece no mapa de tempos em tempos; o jogador fica dentro do círculo por alguns segundos (a horda continua vindo) → ganha uma carta de raridade aleatória (com peso para as altas), e o bueiro é consertado e some.

- [x] *2g. Ecopontos (baús)*: os monstrinhos às vezes soltam **tampinhas** (moeda da partida). Ecopontos espalhados pelo mapa abrem com tampinhas (preço sobe a cada abertura) e dão um **item** aleatório com raridade. Itens são liberados na loja. Itens iniciais: Chinelo (velocidade), Protetor solar (menos poluição por encostar), Garrafinha reutilizável (limpa poluição devagar), Boné (área), Óculos de sol (crítico), Luva de coleta (dano), Sacola retornável (ímã), Apito (cadência).

- [x] *2h. Pets fraquinhos* (fauna da lagoa, liberados na loja, escolhe 1 antes da partida): **Capivara** (dá cabeçada devagar), **Garça** (bica de longe), **Caranguejo** (belisca quem chega perto), **Tartaruga** (busca gemas).

- [x] *2i. Chefes com tempo*: 1:30 **Sacolão** (estoura em sacolas menores), 3:00 **Pneu Rolante** (atravessa o mapa), 4:30 **Ilha de Lixo** (chefe final). Cada chefe tem 60 s; se não for derrotado, afunda na lagoa e soma muita Poluição. Derrotado, solta um ecoponto grátis e itens para a sacola.

- [x] *2j. Mais animações*: respiração parado, poeira ao andar, piscada de dano, "puf" na morte, brilho na lagoa, carta virando, ecoponto abrindo.

**Etapa 2.5: mais conteúdo (pedido do usuário, 2026-11-25)**

- [x] *Gari começa com a vassoura* (combina com o personagem); o jato continua sempre liberado no sorteio.

- [x] *Uma evolução para cada arma* (arma nível 5 + passiva nível ≥ 1 → carta de evolução). **Evolução × fusão são caminhos alternativos:** a arma que evolui sai do arsenal e não entra mais em fusão; a que entra numa fusão não evolui. Se as duas cartas aparecem juntas, o jogador escolhe um caminho.
| Arma | Passiva | Evolução | Ideia |
|---|---|---|---|
| Jato | Cadência | Mangueira de pressão | (já existe) |
| Vassoura | Área | Furacão de vassouras | (já existe) |
| Rede | Ímã | Rede de arrasto | (já existe) |
| Boia | Velocidade | **Jet ski de resgate** (`jet_ski`) | várias boias numa órbita larga que ricocheteiam |
| Bola de vôlei | Área | **Bola de praia gigante** (`bola_gigante`) | bola enorme que quica e esmaga em área |
| Onda | Ímã | **Ressaca** (`ressaca`) | onda que puxa os monstrinhos para o centro e golpeia |
| Sino | Cadência | **Trio elétrico** (`trio_eletrico`) | pulsos sonoros contínuos e maiores |

- [x] *Itens novos dos ecopontos* (inspirados nas MECÂNICAS do gênero, com nomes, arte e tema nossos; nada copiado). Raridade base fixa (não sorteiam raridade; cada cópia vale o bônus cheio), máximo de cópias por item (cheio = sai do sorteio), sorteio do ecoponto com peso pela raridade base (comum 10, incomum 6, rara 4, lendária 2; o grátis do chefe soma sorte). Já liberados: relógio, cofrinho, megafone; os outros na aba Itens da loja. Mochila nas armas de pulso/aura (sino, trio, ciclone, furacão, rede de arrasto) = +12% de raio por cópia. A chave do ecoponto só vale quando o jogador já tem as tampinhas (abre sem cobrar).
| id | Item | Efeito | Raridade base |
|---|---|---|---|
| figa | Figa | +sorte: mais chance de cartas e itens raros | incomum |
| relogio | Relógio de pulso | +8% XP | comum |
| chave_grifo | Chave de grifo | bueiro carrega 25% mais rápido e dá carta melhor | comum |
| chave_ecoponto | Chave do ecoponto | +10% de chance de abrir ecoponto de graça | comum |
| cofrinho | Cofrinho | +15% tampinhas | comum |
| mochila | Mochila | +1 projétil em todas as armas | rara |
| megafone | Megafone | +15% de dano em chefes | comum |
| peneira | Peneira | +12% de chance de gema extra | incomum |
| guarda_sol | Guarda-sol | parado por 1 s, limpa Poluição aos poucos | incomum |
| pimenta | Pimenta biquinho | 25% de chance do golpe explodir em área | lendária |
| chinelada | Chinelada | 2% de chance de golpe com dano ×20 | lendária |
| aspirador | Aspirador de pó | de tempos em tempos puxa todas as gemas da tela | lendária |
Nenhum item pode pular ou resolver a triagem (regra do jogo sério).

- [x] *Pets mais soltos*: seguem o jogador de mais longe (folga 90-140 px) e passeiam ao redor, sem grudar (espaço pessoal de 56 px; correm de volta acima de 220 px).

- [x] *Tela principal remodelada* (por último): cena da orla de Maricá ao fundo com personagens e monstrinhos animados, logo "LIXO SURVIVORS" em pixel art, botões no tema. (2026-11-25: fundo em escala inteira, nuvens em parallax, desfile na areia, Jogar/Loja/Álbum/Instruções/Opções/Sair, moedas e álbum no canto, fade; seletor de personagem saiu do menu.)

**Etapa 2.6: mapa remodelado e vivo (pedido do usuário, 2026-11-25)**
- [x] Chão e objetos do mapa refeitos no PixelLab (estilo aprovado); ecoponto, bueiro, tampinha, gema e moeda refeitos. (2026-11-25: chão em tiles Wang + letreiro MARICÁ 3D na grama. O usuário ainda vai escolher entre a arte nova e a antiga vendo no jogo: 3 chaves independentes em `config/arena.gd`, CHAO_/OBJETOS_/COLETAVEIS_PIXELLAB, padrão tudo novo.)
- [x] **Ciclo de dia e noite** durante a partida (começa à tarde, entardece e anoitece até o fim dos 5 min); à noite os **postes acendem** (luz amarelada no chão em volta). (Noite completa às 3:54; monstrinhos e jogador escurecem pouco, para continuarem fáceis de reconhecer.)
- [x] **Vento:** redes de vôlei, bandeiras, árvores e coqueiros balançando
- [x] **Pedestres de bike** passando de vez em quando pela ciclovia numa bicicleta pública vermelha com cestinha (sem logo), só decoração (não atrapalha nem é atacado)

**Etapa 3: meta-progressão**
- [ ] Moedas de reciclagem entre partidas, loja de melhorias permanentes, personagens desbloqueáveis (sem dinheiro real)
- [ ] `.exe` exportado e README final

**Se sobrar tempo:**
- 2ª fase (lagoa), modo de revisão dos itens mais errados

**Fora do escopo (declarado como limitação):**
- Multiplayer, mobile, save na nuvem, ranking online

## 6. Direção de arte: pixel art colorida e caprichada

Para atrair o público jovem, o visual é **pixel art bonita, saturada e cheia de recompensa**, longe do "jogo educativo sem graça". (Revisado em 2026-11-19 a pedido do usuário: nada de formas geométricas provisórias, nada de "bichinho com carinha".)

- **Estilo:** pixel art top-down de alta qualidade (referência de nível: packs CC0 caprichados, tipo RPG 16-bit), com paleta viva, sombra e animação.
- **Personagens reais:** o protagonista é uma pessoa (ex.: jovem agente de limpeza da orla), com animação de andar nas 4 direções e de "disparo". NPCs opcionais (banhistas) dão vida à orla.
- **Objetos reais:** cada resíduo é desenhado como **o objeto de verdade** (garrafa PET com rótulo, lata amassada, copo de isopor, bituca), reconhecível em 32×32. Eles se movem pela areia (arrastados pela maré e pelo vento, quicando), sem carinha.
- **Cenário:** orla com areia, mar animado, calçadão, quiosques, coqueiros, guarda-sol.
- **Regra de ouro da cor:** cenário em tons pastel, **lixeiras nas cores mais fortes da tela**. O colorido decora; a cor da lixeira informa. Cada cor também tem um ícone, para daltônicos.
- **Recompensas "dopaminérgicas"**, todas ligadas ao acerto:
  - confete na cor da lixeira + "+10" pulando + som "plim" que sobe de tom no combo;
  - contador de combo gigante ("x10! Separação perfeita!");
  - level-up com cartas brilhantes de raridade comum, rara e épica;
  - medalhas de bronze, prata e ouro no fim, por erros/min e combo máximo.
- **Ética (vai para a seção 8 do GDD):** a recompensa vem só da habilidade. Sem loot box, sem compra, sem "volte amanhã ou perde", sem sessão infinita. A partida tem 5 minutos e acaba.

## 7. Tecnologia

| Item | Escolha | Por quê |
|---|---|---|
| Motor | **Godot 4 (GDScript)** | gratuito e leve; tem sistema de partículas, tweens e animação prontos, o que dá o "juice" cartoon com pouco código; exporta `.exe` para o laboratório |
| Testes | GUT (Godot Unit Test, MIT) | testa as regras de coleta, combo e ondas |
| Arte | Kenney (CC0) + sprites próprios/IA declarada | licença livre, origem fácil de declarar |
| Áudio | Kenney / jsfxr (CC0) | sons cartoon curtos |
| Métricas | autoload `Telemetria` → JSON em `user://` | alimenta as seções 3 e 14 do GDD |

**Por que Godot e não Pygame:** o Pygame também serviria, mas cada partícula, tween, câmera tremendo e tela de level-up teria que ser programado à mão. Como o visual dopaminérgico é central nesta proposta, o Godot entrega mais com menos risco de prazo. ⚠️ Se o grupo já domina Pygame e não conhece Godot, vale reavaliar: só o `programador-gameplay` e as regras de código mudam.

## 8. Riscos já conhecidos

- **Fofo demais esconde o material:** se a garrafa virar só um bichinho, o jogador acerta pela cor do bicho e não pelo material. Cada sprite passa pelo `especialista-residuos` e pelo teste "dá para reconhecer o objeto real?".
- **Efeitos demais poluem a tela:** com 50 itens, confete vira ruído. O juice tem limite configurável em `scripts/config/juice.gd`.

- **Regras locais de coleta:** muitas cidades usam só "reciclável seco × orgânico × rejeito", não as cores da Resolução CONAMA 275/2001. ⚠️ Confirmar como funciona em Maricá e explicar a escolha no GDD.
- **Itens ambíguos:** a classificação depende de limpeza e contaminação (papel engordurado, por exemplo). Cada item ambíguo precisa de uma fonte no catálogo.
- **Virar só um jogo de reflexo:** se os itens forem fáceis demais, o aprendizado some. A matriz de confusão é o alarme.
- **Escopo:** 5 minutos completos valem mais que 3 fases pela metade.

## 9. Equipe de agents (ver `.claude/`)

| Agent | Papel | Seções do GDD | Itens da rubrica |
|---|---|---|---|
| (sessão principal) | Produtor: orquestra, decide a ordem, aplica as regras | – | todos |
| `designer-gdd` | Escreve e mantém o GDD | 1–11, 15 | 01–06 |
| `especialista-residuos` | Catálogo de itens, classificação, fontes, texto de erro | 1, 6, 9 | 01, 03, 11 |
| `programador-gameplay` | Implementa o jogo em Godot 4 | 12 | 09–13, 15 |
| `balanceamento` | Curva de dificuldade, números em `config/` | 6, 7 | 04, 05, 13 |
| `arte-audio-creditos` | Assets, UI, áudio e tabela de créditos | 11, 16 | 06, 08 |
| `qa-testador` | Roda o jogo, testa, sessões com gente de fora | 14 | 08, 09, 10, 16 |
| `auditor-rastreabilidade` | Confere GDD × código, avalia pela rubrica | 13 | 14, todos |
