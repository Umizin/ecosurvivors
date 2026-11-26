# Lixo Survivors: Game Design Document

> **Disciplina:** Desenvolvimento de Jogos Digitais · Prof. Tiago Ruiz de Castro
> **Instituição:** Univassouras Maricá · Engenharia de Software, 7º período · Avaliação P2 (Desafio P2)
> **Tema:** 03 · Meio ambiente e cidade limpa
> **Versão do documento:** 0.1 (2026-11-26) · Documento em revisão; as seções foram desenvolvidas em etapas e mantêm pendências de confirmação e validação indicadas no texto.

| # | Integrante | Papel principal |
|---|---|---|
| 1 | ⚠️ PENDENTE: nome | ⚠️ PENDENTE: papel |
| 2 | ⚠️ PENDENTE: nome | ⚠️ PENDENTE: papel |
| 3 | ⚠️ PENDENTE: nome | ⚠️ PENDENTE: papel |
| 4 | ⚠️ PENDENTE: nome | ⚠️ PENDENTE: papel |
| 5 | ⚠️ PENDENTE: nome | ⚠️ PENDENTE: papel |

Legenda: **⚠️ PENDENTE** = depende de decisão ou de dado coletado pelo grupo. **🚧 Rascunho, a detalhar** = texto provisório tirado do `docs/ESCOPO.md`.

---

## 1. O problema

### 1.1 Frase do problema

> **Frequentadores da orla e moradores de Maricá descartam o resíduo na lixeira errada porque não reconhecem rapidamente de que material ele é feito, nem quais itens "parecem" recicláveis mas são rejeito. O Lixo Survivors treina esse reconhecimento sob pressão de tempo.**

| Elemento | Descrição |
|---|---|
| **Quem** | Morador ou frequentador da orla e da lagoa, com 14 anos ou mais. |
| **Situação** | Está de pé, diante de um conjunto de lixeiras coloridas, com o resíduo na mão. O descarte leva poucos segundos. Ninguém para e lê a placa. |
| **O que não consegue fazer** | Associar o item ao material e o material à cor certa, a tempo. |

### 1.2 Por que o erro acontece

1. **O descarte é rápido.** A decisão acontece em segundos, de passagem. Quem não reconhece o material na hora chuta a cor ou usa a lixeira mais próxima.
2. **Muitos itens são ambíguos.** A aparência engana. Exemplos que o jogo trata como prioridade:
   - **Isopor:** parece "nada", mas é plástico (poliestireno expandido).
   - **Caixa de pizza engordurada:** parece papel, mas a gordura atrapalha a reciclagem do papel.
   - **Espelho:** parece vidro, mas não vai junto com o vidro de embalagem.
   - **Cupom fiscal:** parece papel comum, mas o papel térmico tem tratamento químico.
   - **Embalagem metalizada de salgadinho:** parece metal, mas é filme plástico com camada metálica.
3. **A regra de cor não é intuitiva.** A associação "azul = papel, vermelho = plástico, verde = vidro, amarelo = metal, marrom = orgânico, cinza = rejeito" precisa ser decorada. Não é óbvia para quem não convive com ela.

A classificação final de cada item ambíguo é definida pelo `especialista-residuos` no catálogo (`docs/catalogo-residuos.md`), sempre com fonte. Os exemplos acima descrevem a dúvida, não a resposta oficial.
⚠️ PENDENTE: fonte citada para a classificação de cada item ambíguo no catálogo.

### 1.3 Referência das cores

O jogo usa o código de cores da **Resolução CONAMA nº 275/2001**, que estabelece as cores para a coleta seletiva no Brasil. O jogo usa 6 dessas cores: azul (papel), vermelho (plástico), verde (vidro), amarelo (metal), marrom (orgânico) e cinza (rejeito, não reciclável).

⚠️ PENDENTE: confirmar como a coleta funciona em Maricá (cores CONAMA ou apenas "reciclável seco × orgânico × rejeito") e explicar aqui por que o jogo adota as 6 cores. Não há, neste documento, nenhuma estatística sobre descarte em Maricá. Qualquer dado local precisa de fonte.

### 1.4 Contexto: Maricá e a orla

A orla e as lagoas de Maricá recebem visitantes e moradores, principalmente nos fins de semana e no verão. Nesse ambiente o descarte é feito com pressa: entre um mergulho e outro, segurando criança, comida ou bolsa. É essa situação que o jogo reproduz: muitos itens, pouco tempo, decisão imediata.

⚠️ PENDENTE: foto própria das lixeiras da orla de Maricá (data e local) para mostrar o cenário real.

### 1.5 Evidência: pesquisa de campo própria

O grupo **não usa números da internet sem fonte** nem números estimados. A evidência vem de um teste curto feito pelo próprio grupo.

**Protocolo (cerca de 1 hora):**

1. **Material:** 10 fotos de resíduos comuns, impressas ou no celular. Mistura de itens fáceis e ambíguos: garrafa PET, lata, jornal, garrafa de vidro, casca de fruta, isopor, caixa de pizza engordurada, espelho, cupom fiscal, embalagem metalizada de salgadinho.
2. **Participantes:** 10 a 15 pessoas do campus, sem ligação com o projeto.
3. **Tarefa:** para cada foto, a pessoa diz a cor da lixeira. Tempo total de 30 segundos para as 10 fotos.
4. **Registro:** planilha com data, local, participante (anônimo: P01, P02...), item, resposta e acerto/erro.
5. **Análise:** taxa de erro por item. Os itens mais errados viram prioridade no catálogo e na curva de dificuldade (§7).
6. **Reaplicação:** o mesmo teste é repetido depois de 2 partidas, como medida de impacto (§3 e §14).

**Resultado:** ⚠️ PENDENTE: coletar

| Item | Cor correta (catálogo) | Pessoas que acertaram | Pessoas que erraram | Erro mais comum |
|---|---|---|---|---|
| Garrafa PET | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Lata de alumínio | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Jornal | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Garrafa de vidro | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Casca de fruta | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Isopor | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Caixa de pizza engordurada | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Espelho | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Cupom fiscal | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |
| Embalagem metalizada | ⚠️ PENDENTE | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar | ⚠️ PENDENTE: coletar |

- Data da coleta: ⚠️ PENDENTE
- Local: ⚠️ PENDENTE
- Número de participantes: ⚠️ PENDENTE
- Planilha original: ⚠️ PENDENTE: anexar em `docs/testes/`

**Conclusão da evidência:** ⚠️ PENDENTE: escrever em 2 frases depois da coleta (ex.: quais itens a maioria errou e o que isso muda no jogo).

---

## 2. Público-alvo

### 2.1 Público principal

- **Idade e perfil propostos:** pessoas de 14 a 24 anos, incluindo estudantes do ensino médio e universitários que frequentam a orla e as lagoas de Maricá. A faixa e o perfil são escolhas de projeto, não resultado de pesquisa com o público: [PENDENTE — confirmar com os integrantes e, se possível, validar com o público].
- **Contexto de uso proposto:** sessão curta em contexto educacional ou doméstico. A duração configurada da partida é de 5 minutos; o local e o dispositivo de uso ainda não foram validados: [PENDENTE — confirmar com os integrantes].
- **Justificativa do público:** a relação entre esse grupo, a frequência à orla, o consumo de embalagens e a familiaridade com jogos digitais é uma hipótese do projeto, sem evidência de pesquisa registrada: [PENDENTE — apresentar fonte ou identificar explicitamente como suposição do grupo].

### 2.2 Público secundário

- Moradores e frequentadores da orla acima de 24 anos.
- Professores e educadores ambientais que queiram usar o jogo como atividade curta em sala.

Esses públicos são possibilidades de uso, não perfis validados por teste ou consulta: [PENDENTE — confirmar com os integrantes se permanecem como público secundário].

### 2.3 Familiaridade com jogos

- A familiaridade do público principal com jogos casuais ou de celular não foi pesquisada e permanece [PENDENTE — confirmar com os integrantes ou validar com o público].
- No combate, as armas atacam automaticamente e o jogador movimenta o personagem com WASD ou setas. A classificação não ocorre durante esse combate: ela começa nas pausas de triagem acionadas pelo level-up. Nessa tela, o jogador identifica cada resíduo e escolhe uma das seis lixeiras usando as teclas `1` a `6` ou clicando no botão correspondente.
- Há uma tela de instruções que apresenta movimento, ataques automáticos, sacola, triagem e consequência geral do erro. Se ela permite que uma pessoa sem ajuda comece a jogar permanece [PENDENTE — validar em teste com alguém de fora do grupo].

### 2.4 Dispositivo e controle

- **Plataforma de entrega:** [PENDENTE — confirmar com os integrantes]. O projeto está configurado para Godot 4.3; isso não comprova uma exportação final para Windows ou outra plataforma.
- **Controles confirmados na configuração e nos documentos atuais:** WASD ou setas movem o personagem; `1`–`6` escolhem as lixeiras na triagem; clique também escolhe uma lixeira; `ESC` ou `P` pausa; `R` troca cartas somente quando o jogador tem a melhoria correspondente. Menus aceitam mouse e navegação por foco/teclado.
- **`Q` e `E`:** não foram encontrados mapeamentos atuais para trocar cor/lixeira; essa ação não faz parte do fluxo de combate. Não manter esse controle como instrução do jogo.
- O README e `project.godot` não estabelecem uma plataforma de entrega exportada. O suporte pretendido a celular ou controle físico também não está confirmado: [PENDENTE — confirmar plataforma e dispositivos com os integrantes].

### 2.5 Por que o estilo cartoon colorido serve a esse público

- **Direção visual:** o projeto usa pixel art/cartoon, cenário em tons mais suaves e lixeiras de cores distintas. A justificativa de que esse estilo atrai o público é uma intenção de design, não uma preferência confirmada por pesquisa: [PENDENTE — validar com o público].
- **Feedback e progressão:** a triagem oferece feedback visual/sonoro; acertos afetam combo, XP e cartas. Outras fontes também contribuem para progressão, como gemas obtidas no combate e moedas calculadas ao fim da partida. Portanto, não se afirma que toda recompensa depende exclusivamente de classificar corretamente (ver §§5, 6 e 8).
- **Informação além da cor:** na tela de triagem, as opções combinam cor com número da tecla, nome do material e símbolo/arte quando o asset correspondente está disponível; a interface prevê siglas como alternativa ao símbolo. Esses recursos fornecem pistas visuais e textuais redundantes, mas não comprovam acessibilidade para pessoas com daltonismo, contraste suficiente ou compreensão por todos os usuários: [PENDENTE — validar em teste de acessibilidade/usabilidade].
- **Representação do resíduo:** os resíduos aparecem como sprites com elementos de personagem, e na triagem a interface também apresenta o nome do item. A legibilidade de cada material e o risco de alguém responder por pistas visuais inadequadas precisam ser avaliados com participantes; não se presume que a forma atual garanta aprendizagem (ver §15).

---

## 3. Objetivo de impacto

### 3.1 Objetivo de impacto

O objetivo do jogo é oferecer prática de classificação de resíduos: diante de cada item apresentado na triagem de level-up, o jogador escolhe a categoria de lixeira correspondente antes do limite de tempo. A avaliação pretende observar o desempenho nessa tarefa durante o jogo e, por meio de um procedimento externo ainda não realizado, verificar se os participantes identificam as categorias em imagens de resíduos fora do jogo. Não há resultados que permitam afirmar que o jogo já melhorou a aprendizagem ou o comportamento de descarte.

### 3.2 Métricas disponíveis na implementação

O autoload `Telemetria` escuta sinais do jogo. Para cada resposta de triagem, armazena ID do item, categoria correta, resposta escolhida (ou `tempo`), acerto/erro, timeout, tempo entre a apresentação do item e a resposta, minuto de jogo, ambiguidade e se o item era dourado. Calcula/agrupa resultados por partida. Os dados de combate são agregados separadamente; não são registros de acerto/erro de classificação durante o combate.

| Métrica | O que a implementação permite observar | Onde aparece |
|---|---|---|
| Total e taxa geral de acertos/erros da triagem | Respostas e acertos por partida; taxa geral calculável a partir desses totais. | Tela de Resultado e JSON da partida. |
| Taxa de acerto por minuto de jogo | Respostas e acertos agrupados pelo minuto em que a resposta de triagem ocorreu; minutos sem resposta são representados como sem dado, não como 0% de acerto. | Taxas por minuto na tela; arrays por minuto no JSON. |
| Tempo de resposta da triagem | Tempo contado desde a apresentação do item na tela de triagem até a resposta/timeout. Há média geral e média por minuto calculável; isto não é tempo desde a entrada do resíduo no combate nem medida direta de reconhecimento fora do jogo. | Média geral na tela; médias por minuto no JSON. |
| Erros por item e resposta incorreta | Registros incluem item, cor correta e resposta. A agregação `matriz_confusao` é formada por erros, na chave item × resposta; não é uma matriz completa de acertos e erros por material × cor. Itens ambíguos podem ser separados usando o campo de ambiguidade do registro. É possível calcular acertos/erros por material em pós-processamento, associando o ID do item ao catálogo; não há esse agregado pronto na telemetria. | Até três itens mais errados e explicação na tela; registros e agregações no JSON. |
| Itens que escaparam | Conta escapes totais e separa o motivo (lagoa ou encostou); o evento recebe dados do item, mas o agregador não conserva o ID/material do item escapado. Portanto, escape por material não está disponível. | Totais e motivos na tela; totais no JSON. |
| Combo máximo | Maior número de acertos consecutivos na triagem durante a partida. | Tela de Resultado e JSON. |
| Outros eventos/resumos | Telemetria também registra, entre outros, resíduos destruídos por origem, nível final, tempo jogado, resultado, triagens perfeitas, dourados, melhorias/cartas, itens, ecopontos, bueiros e chefes. | Parte na tela de Resultado; resumo mais amplo no JSON. |

A tela de Resultado mostra vitória/derrota; acertos de triagem sobre total, combo máximo, comparação de taxa entre primeiro e último minuto com respostas, tempo médio de resposta e timeouts; taxa de acerto por minuto; destruídos e escapes separados por motivo; tempo jogado e nível final; até três itens mais errados com explicação; e resumo de moedas, triagens perfeitas, dourados, figurinhas, chefes, mapa/itens e raridade das cartas. A matriz de erros por item/resposta e os registros individuais completos ficam no JSON, não como tabela completa na tela.

### 3.3 Armazenamento e limites de comparação

Ao encerrar a partida, `Telemetria` tenta gravar um JSON em `user://partidas/`, com data/hora no nome e no conteúdo. O código cria o diretório e verifica falha ao abrir o arquivo, mas esta auditoria estática não executou o jogo nem confirmou uma gravação real. A tela de Resultado apresenta um subconjunto dos dados; a telemetria exporta também registros e agregações que não são todos exibidos na tela.

Não foi identificado no registro da partida um nome nem um identificador estável de jogador/participante. O campo de data/hora identifica o momento do registro, não a pessoa. Os arquivos têm uma entrada por partida e podem ser comparados manualmente; não há, na tela de Resultado, comparação automática entre partidas nem vínculo automático entre uma pessoa e seus arquivos. O perfil persistente em `user://perfil.json` guarda progresso e erros por item para a repetição espaçada, mas não fornece ao JSON da partida um identificador de participante. Se um estudo externo associar sessões, usar códigos anônimos em uma planilha de pesquisa separada e manter essa associação fora do jogo: [PENDENTE — confirmar procedimento de registro e proteção dos dados com os integrantes].

### 3.4 Hipóteses e procedimento de avaliação

As hipóteses abaixo ainda não foram testadas. Métricas do jogo descrevem comportamento dentro da triagem; somente um instrumento externo pode fornecer evidência inicial sobre desempenho fora do jogo.

| Hipótese | Como verificar | Situação |
|---|---|---|
| H1 — O desempenho de classificação durante a partida pode variar entre o primeiro e o último minuto em que houve respostas de triagem. | Para cada JSON, comparar a taxa de acerto nos minutos extremos com respostas. Interpretar como observação exploratória: etapas têm itens e dificuldade diferentes, então a comparação não isola aprendizagem. | [PENDENTE — validar em teste; definir previamente critério de sucesso.] |
| H2 — Após jogar, participantes podem identificar melhor a categoria de resíduos em imagens fora do jogo. | Aplicar o teste de fotos descrito na §1.5 antes de jogar e depois de duas partidas, às mesmas pessoas, com o mesmo conjunto e regra de correção; registrar perfil anônimo e resultados reais. | Proposta de avaliação externa; ainda sem participantes ou resultados. [PENDENTE — validar em teste.] |
| H3 — O tempo de resposta da triagem pode mudar entre sessões. | Comparar o tempo de resposta armazenado nos JSONs de partidas dos mesmos participantes, associados manualmente por código anônimo em registro externo. Esse tempo começa quando o item aparece na triagem e não deve ser chamado de tempo de reconhecimento no mundo real. | Proposta exploratória. [PENDENTE — confirmar procedimento com os integrantes e validar em teste.] |

O critério de sucesso, a amostra, o protocolo final, o registro anonimizado e os resultados ficam [PENDENTE — definir/registrar antes e depois do teste na §14]. Não apresentar hipóteses, valores de simulação ou métricas automáticas como prova de aprendizagem.

---

## 4. Conceito do jogo

### Conceito em duas frases

Em uma partida de ação e sobrevivência ambientada na orla de Maricá, o jogador movimenta um personagem enquanto armas atacam automaticamente os resíduos que avançam pelo mapa. Quando sobe de nível, a partida é pausada para uma triagem relâmpago: o jogador identifica cada resíduo e escolhe, por tecla ou clique, a lixeira correspondente; acertos e erros afetam XP, combo, cartas e Poluição.

### Características do jogo

| Campo | Descrição confirmada |
|---|---|
| Gênero | Ação/survivors-like com combate automático e etapas de classificação de resíduos. |
| Dimensão e câmera | 2D, visão superior (top-down), conforme a estrutura do jogo e as cenas. |
| Número de jogadores | Um jogador, conforme o fluxo individual de movimento e triagem implementado. |
| Duração de uma partida | 300 segundos (5 minutos) na configuração normal. |
| Plataforma de execução | [PENDENTE — confirmar a plataforma e a build final de entrega; o README descreve abertura do projeto no editor Godot.] |
| Jogos de referência | [PENDENTE — confirmar referências escolhidas pelo grupo e quais elementos inspiraram o projeto.] |
| Três pilares de design | [PENDENTE — definir com os integrantes; não inferir pilares apenas a partir das funcionalidades existentes.] |

### Justificativa de estilo e motor

O projeto está configurado em Godot 4.3, com GDScript, dimensão 2D e renderizador Compatibility (`project.godot`). A justificativa de adequação ao problema, ao público e ao prazo deve ser confirmada pelos integrantes: [PENDENTE — registrar a justificativa adotada pelo grupo e o hardware de referência]. A configuração técnica não comprova, por si, que a versão exportada roda na plataforma de entrega.

## 5. MDA

As relações abaixo descrevem o funcionamento identificado na implementação. A experiência indicada é pretendida, não resultado de validação com participantes.

| Mecânica implementada | Dinâmica durante a partida | Experiência pretendida | Relação com o problema |
|---|---|---|---|
| Armas atacam resíduos automaticamente, sem seleção de cor no combate; o jogador movimenta o personagem para sobreviver e buscar gemas. | O jogador administra posicionamento e deslocamento enquanto as armas reduzem a horda. | Manter a ação em movimento e deixar a decisão de classificação concentrada em outro momento. | O combate cria o contexto da orla e fornece resíduos para a triagem, mas não exige acertar a lixeira. Isoladamente, não treina a classificação. |
| Resíduos destruídos são registrados na sacola da triagem; no level-up, itens da sacola são sorteados e apresentados um por vez. | O jogador alterna entre combate e uma pausa focada em reconhecer materiais e escolher lixeiras. | Dar contraste entre pressão do combate e atenção à decisão de descarte. | A classificação material–lixeira acontece na triagem e é a mecânica diretamente ligada ao problema escolhido. |
| Cada item mostra seis opções de lixeira na ordem fixa, com tecla, nome do material e símbolo/arte; teclado `1`–`6` ou clique envia a resposta. | O jogador observa o resíduo e escolhe uma categoria antes do limite de tempo. | Tornar a tarefa explícita, com resposta visual e entrada direta. | Exercita a associação entre resíduo e categoria de descarte; o efeito sobre a habilidade real ainda precisa ser avaliado externamente. |
| Acerto concede 5 XP de triagem, aumenta o combo e apresenta feedback positivo. Triagem perfeita acrescenta 20 XP. | O jogador pode buscar acertos consecutivos e uma classificação perfeita. | Comunicar acerto e oferecer sensação de progresso. | A recompensa está vinculada à classificação correta; não é evidência de aprendizagem por si só. |
| Erro ou tempo esgotado zera o combo, soma 4 pontos de Poluição e apresenta feedback que indica a lixeira correta e a explicação do material. | O jogador recebe a correção e enfrenta maior risco de derrota. | Tornar o erro legível e permitir reflexão sobre a resposta. | Explica a associação esperada para aquele item. Não comprova retenção nem transferência para situações fora do jogo. |
| Gemas de XP do combate precisam ser coletadas; XP suficiente eleva o nível e inicia triagem. O combo de triagem multiplica o XP das gemas de combate: x2 a partir de 3 acertos seguidos e x3 a partir de 6 (teto x3). | Acertos na triagem podem acelerar a progressão no combate seguinte; o erro reinicia o combo. | Criar conexão entre a decisão de classificação e as melhorias disponíveis depois. | A recompensa torna a classificação relevante para avançar, mas a eficácia motivacional é uma hipótese até avaliação com jogadores. |
| O resultado da triagem define a quantidade de cartas: perfeita, duas escolhas em duas rodadas de 3; metade ou mais de acertos, uma escolha entre 3; abaixo da metade, uma escolha entre 2. | O jogador compara o desempenho de classificação com as opções de melhoria. | Fazer o resultado da tarefa produzir consequência perceptível na build. | Associa desempenho de classificação a recursos de progressão; não substitui medir o objetivo de impacto fora do jogo. |

O projeto não deve ser descrito como comprovadamente eficaz para aprendizagem antes de testes com participantes e medição de resultado. O código registra respostas e tempos de triagem, mas esses dados de jogo, sozinhos, não demonstram mudança de comportamento fora dele.

## 6. Regras e jogabilidade

### Objetivo e ciclo central

O objetivo da partida é sobreviver até o fim dos 300 segundos sem deixar a Poluição atingir 100. Durante o combate, o jogador se move, as armas atacam automaticamente os resíduos e os resíduos comuns destruídos entram na sacola e deixam gemas de XP. Chefes têm tratamento de derrota próprio e não entram na sacola como resíduos comuns. O jogador busca/coleta as gemas; quando o XP acumulado alcança o necessário, sobe de nível e a partida pausa para uma triagem. Na triagem, classifica itens um por um; em seguida recebe cartas conforme o resultado, retoma o combate e continua até vencer ou perder.

### Combate, sacola e triagem

- **Combate:** armas atacam resíduos sem exigir escolha de cor. O jogador pode mover-se com WASD ou setas. Os resíduos podem alcançar o jogador ou escapar para a lagoa; esses eventos aumentam a Poluição. As armas e melhorias determinam golpes/dano, com parâmetros em `scripts/config/armas.gd` e resistência/ondas em `scripts/config/ondas.gd`. Chefes derrotados geram eventos/recompensas próprios.
- **Sacola:** cada resíduo comum destruído é encaminhado à sacola (`scripts/sistemas/triagem.gd`). Quando ocorre level-up, o sistema sorteia itens da sacola; se necessário, completa a rodada com itens liberados para a etapa. A sacola é consumida pela triagem iniciada.
- **Triagem:** o jogo pausa e apresenta de 3 a 5 itens, um por vez, conforme a etapa. O limite de resposta varia de 3,0 a 1,8 segundos por item. As seis lixeiras aparecem na ordem fixa azul/papel, vermelha/plástico, verde/vidro, amarela/metal, marrom/orgânico e cinza/rejeito. Responde-se com `1` a `6` ou clicando na lixeira correspondente. Tempo esgotado conta como erro.
- **Resposta correta:** soma 5 XP de triagem ao total pendente, aumenta o combo e apresenta retorno visual/sonoro. Uma triagem perfeita soma 20 XP adicionais. O XP pendente é convertido em gemas ao retomar o jogo; as gemas precisam ser coletadas.
- **Resposta incorreta ou tempo esgotado:** zera o combo, aumenta a Poluição em 4 pontos e mostra a categoria correta e uma explicação do item. A proteção que reduz Poluição de itens que encostam não reduz a Poluição do erro de triagem.
- **Cartas:** triagem perfeita oferece 2 rodadas de 3 cartas; resultado com pelo menos metade de acertos oferece 1 rodada de 3; resultado abaixo da metade oferece 1 rodada de 2. A escolha de carta concede/atualiza melhorias. Se vários níveis forem alcançados, ocorre uma triagem por nível, em sequência.
- **Combo:** acertos consecutivos através das triagens multiplicam o XP das gemas de combate. O multiplicador é x2 a partir de 3 acertos, x3 a partir de 6, limitado a x3; erro zera a sequência.

### Condições de encerramento e recursos

| Elemento | Regra configurada |
|---|---|
| Vitória | O relógio alcança 300 segundos de partida (`scripts/config/partida.gd`). |
| Derrota | A Poluição alcança 100 pontos (`scripts/config/partida.gd`). |
| Resíduo que escapa | Soma 1 ponto de Poluição; o código pode aplicar fator de perfil (`scripts/sistemas/partida.gd`). |
| Resíduo que encosta no jogador | Soma 1 ponto de Poluição antes de possíveis efeitos de proteção (`scripts/config/partida.gd`). |
| Erro/timeout da triagem | Soma 4 pontos de Poluição (`scripts/config/triagem.gd`). |
| XP para o primeiro level-up | 60 XP; o custo do nível seguinte cresce por fator 1,55 (`scripts/config/progressao.gd`). |
| XP por resposta certa na triagem | 5 XP; triagem perfeita acrescenta 20 XP (`scripts/config/triagem.gd`). |
| XP de combate | Cada resíduo destruído gera uma gema com valor relacionado ao XP do item e ao multiplicador do combo; a gema só vira XP quando coletada (`scripts/sistemas/progressao.gd`). |
| Poluição | Recurso/risco de sobrevivência; chega a 100 e encerra a partida em derrota. |
| Moedas | Calculadas ao fim da partida por acertos, tempo, triagens perfeitas, dourados e vitória; valores e fórmula estão em `scripts/config/meta.gd` e `scripts/sistemas/moedas.gd`. O grupo deve manter esta regra sincronizada com o README. |

### Controles

| Entrada | Ação | Contexto |
|---|---|---|
| WASD ou setas | Mover o personagem | Combate |
| Teclas `1`–`6` | Escolher lixeira azul, vermelha, verde, amarela, marrom ou cinza, respectivamente | Triagem |
| Clique na lixeira | Escolher a lixeira selecionada | Triagem |
| `ESC` ou `P` | Pausar/retomar | Combate |
| `R` | Trocar as cartas, quando a melhoria correspondente foi adquirida | Tela de cartas |
| Mouse ou Enter no botão em foco | Navegar/acionar botões | Menus e telas compatíveis |

Os controles estão descritos no `README.md` e mapeados em `project.godot`; sua adequação e funcionamento na build de entrega ainda dependem de teste em execução.

## 7. Progressão e dificuldade

### Etapas da partida e triagem

A partida normal dura 300 segundos e é dividida em cinco etapas de 60 segundos. As cores/materiais são liberados cumulativamente; itens cujo campo `minuto` os reserva para o fim só entram na etapa definida no catálogo. A dificuldade abaixo corresponde a valores configurados, não a uma avaliação comprovada de fluxo ou diversão.

| Etapa | Tempo | Materiais/itens liberados | Itens por triagem | Tempo por item | Parâmetros de ondas por etapa |
|---:|---|---|---:|---:|---|
| 1 | 0–1 min | Papel e plástico | 3 | 3,0 s | Spawn a cada 1,6 s; 3 resíduos por spawn; velocidade ×1,0; resistência 1 golpe. |
| 2 | 1–2 min | Acrescenta metal | 3 | 2,7 s | Spawn a cada 1,3 s; 6 resíduos por spawn; velocidade ×1,0; resistência 2 golpes. |
| 3 | 2–3 min | Acrescenta vidro | 4 | 2,4 s | Spawn a cada 1,0 s; 9 resíduos por spawn; velocidade ×1,1; resistência 3 golpes. |
| 4 | 3–4 min | Acrescenta orgânico | 4 | 2,1 s | Spawn a cada 0,8 s; 13 resíduos por spawn; velocidade ×1,1; resistência 4 golpes. |
| 5 | 4–5 min | Acrescenta rejeito e itens ambíguos definidos no catálogo | 5 | 1,8 s | Spawn a cada 0,7 s; 16 resíduos por spawn; velocidade ×1,2; resistência 6 golpes; maré misturada. |

Valores das etapas e da triagem: `scripts/config/ondas.gd` e `scripts/config/triagem.gd`. A velocidade base de resíduo é 55 px/s, o limite é 300 resíduos vivos e as marés duram 15 s, com intervalo de 1,5 s sem spawn no início de cada maré. Na etapa final, a seleção de itens ambíguos/rejeito tem fração configurada em 0,35; a composição concreta depende do catálogo. Esses parâmetros indicam aumento de densidade, resistência, variedade e pressão de tempo. Não provam que a dificuldade esteja calibrada para a habilidade real dos jogadores.

### Level-up, XP e recompensas

O primeiro nível exige 60 XP; o custo cresce em fator 1,55 a cada nível (`scripts/config/progressao.gd`). Resíduos destruídos soltam gemas de XP no combate; o jogador precisa coletá-las. Ao subir de nível, a triagem interrompe a partida. Acertos concedem XP de triagem e podem elevar o multiplicador das gemas de combate; a triagem perfeita também recebe bônus de XP e melhores oportunidades de carta. Erros/timeout reduzem o combo, aumentam a Poluição e diminuem a quantidade de cartas oferecidas conforme a regra da seção 6.

Após a sequência de triagem e cartas, o XP pendente da triagem é emitido como gemas; coletá-las pode contribuir para novos níveis. Itens errados podem receber maior peso em sorteios posteriores, conforme erros da partida/perfil, e itens ambíguos ganham peso na etapa final (`scripts/sistemas/triagem.gd`). Esse mecanismo é uma regra implementada; seu efeito sobre retenção e transferência de aprendizagem permanece [PENDENTE — avaliar com participantes externos].

### Parâmetros de dificuldade

Os valores efetivamente configurados e caminhos dos arquivos estão listados na tabela de etapas acima. Parâmetros centrais adicionais incluem a velocidade base, limite de resíduos vivos, duração/pausa das marés e custos crescentes de XP. Qualquer alteração da build deve ser conferida com estas tabelas antes da entrega. A adequação da curva ao canal de fluxo depende de playtest e permanece [PENDENTE — registrar evidência de calibração com jogadores].

## 8. Motivação e ética

### 8.1 Motivação e recompensas

As respostas corretas na triagem concedem 5 XP pendentes; uma triagem perfeita acrescenta 20 XP. Acertos consecutivos formam combo e elevam, em degraus, o multiplicador do XP das gemas de combate (x2 a partir de 3 acertos e x3 a partir de 6, limitado a x3). O XP do combate exige coletar gemas para subir de nível. O resultado da triagem também define as cartas disponíveis: uma triagem perfeita dá duas escolhas em duas rodadas de três cartas; acerto em pelo menos metade dos itens dá uma escolha entre três; abaixo da metade dá uma escolha entre duas. Essas regras ligam a classificação à progressão do jogo.

### 8.2 Erro, pressão e retorno

Resposta incorreta ou timeout zera o combo e aumenta a Poluição em 4 pontos. O jogo exibe a lixeira correta e uma explicação do item; no resultado, mostra os itens mais errados e a explicação correspondente. A penalidade também reduz as opções de cartas conforme o desempenho. Portanto, o erro tem consequência real dentro da partida, além de feedback corretivo. O grupo deve avaliar em playtest se a combinação de tempo limitado, Poluição e menos cartas incentiva atenção sem desencorajar o jogador ou transformar a classificação em mero teste de reflexo: [PENDENTE — validar em teste]. A classificação ocorre durante pausas de level-up, e não no combate automático; ainda assim, cada resposta de triagem tem limite de 3,0 a 1,8 segundos conforme a etapa.

### 8.3 Duração, economia e aleatoriedade

A partida normal termina por vitória aos 300 segundos ou por derrota quando a Poluição chega ao limite configurado. O jogo tem progressão entre partidas e uma loja interna de melhorias, personagens, pets e desbloqueios, paga com moedas obtidas no jogo. A configuração e o README descrevem ausência de pagamento com dinheiro real, anúncios e bônus diário de retorno; a inspeção do projeto não encontrou integração de monetização externa. A confirmação de que a build final não inclui serviços ou componentes externos deve ser feita pelo grupo: [PENDENTE — confirmar com os integrantes].

Há sorteio de itens para a triagem, seleção de cartas e raridades, e recompensas de ecopontos. Essas escolhas aleatórias fazem parte da progressão; não foi encontrada compra de caixas aleatórias com dinheiro real ou moeda premium. Esta descrição distingue sorteio no jogo de monetização, sem afirmar que não há aleatoriedade.

### 8.4 Privacidade e dados

O registro de telemetria é gravado localmente em `user://partidas/` como um JSON por partida; o perfil de progressão também é salvo localmente em `user://perfil.json`. Os campos inspecionados incluem dados de respostas e tempos da triagem, desempenho agregado, escapes e eventos de progressão. Não foi identificado campo para nome ou ID estável de jogador, mas há timestamp e os dados podem conter padrões de desempenho. A implementação não mostra uma ferramenta de envio/compartilhamento ao professor; o grupo deve decidir e informar como os arquivos serão coletados, armazenados, associados a participantes e apagados após a avaliação: [PENDENTE — confirmar com os integrantes]. Não chamar os dados de “anônimos” sem estabelecer e documentar o procedimento de coleta externa.

### 8.5 Cuidado com o tema e frameworks de motivação

O conteúdo de classificação deve ser coerente com as fontes do catálogo e com a prática de coleta relevante ao público. A confirmação da regra local em Maricá e das fontes dos itens ambíguos continua pendente na §1 e em `docs/catalogo-residuos.md`. A intenção do projeto é tratar o descarte como problema de contexto e decisão, sem atribuir culpa ou estereótipos a moradores ou frequentadores; os integrantes devem revisar textos, imagens e feedback da build para confirmar que essa intenção se mantém: [PENDENTE — confirmar com os integrantes].

| Elemento solicitado pelo modelo | Estado para esta versão |
|---|---|
| Impulsos Octalysis (2–3), classificação white/black hat e ligação às mecânicas | Há progressão, combo, feedback e recompensas descritos acima, mas a seleção e classificação formal dos impulsos não pode ser inferida do código. [PENDENTE — escolher e justificar com os integrantes.] |
| Perfis Bartle atendidos e respectivas mecânicas | Não há declaração de perfis validada pelo grupo. [PENDENTE — escolher perfis e justificar com evidências do design.] |
| Decisões éticas | Recompensas não exigem pagamento real segundo o projeto; erros têm punições no jogo e feedback corretivo. Aceitabilidade dessa pressão e adequação das mensagens dependem de revisão e playtest. |

## 9. Mundo e personagens

### Ambientação

O jogo usa uma arena 2D de visão superior inspirada na orla da lagoa de Maricá. A cena organiza, de cima para baixo, montanhas ao fundo, lagoa, beira e areia molhada, faixa de areia com quadras de vôlei, meio-fio, calçadão, ciclovia e asfalto. O letreiro “MARICÁ” e os elementos de mobiliário identificam a intenção de ambientação local; a inspeção dos assets e da montagem do mapa não comprova fidelidade geográfica ou visual à orla real. Essa correspondência precisa de referência local ou validação dos integrantes: [PENDENTE — confirmar com os integrantes].

Na configuração atual, o chão usa o tileset antigo de Maricá; objetos são selecionados individualmente entre arte antiga e arte PixelLab. Estão configurados como antigos os postes, quiosques, rede e coqueiros; amendoeiras, bancos, lixeiras, bicicletário, barcos, pedras e letreiro 3D usam arte nova quando o recurso está disponível. Os arbustos estão marcados como novos, mas a configuração documenta que só aparecem com o chão novo, que está desativado. O mapa também recebe um ciclo visual de iluminação e vento; esses efeitos não alteram as regras da arena. A identificação decorre de inspeção estática de `scripts/config/arena.gd`, `scripts/entidades/arena_marica.gd`, `scripts/entidades/arena_viva.gd` e dos assets em `assets/cenario/marica/` e `assets/cenario/marica_pixellab/`; não houve execução do jogo nesta etapa.

### Personagem do jogador

O personagem inicial configurado é **Gari da orla**, com aparência pixel art nas folhas e retratos de `assets/personagens/`. O projeto também define Catadora, Salva-vidas, Jogadora de vôlei, Surfista e Ciclista como personagens selecionáveis/desbloqueáveis, cada qual com retrato, folha de animação e arma inicial descrita em `scripts/config/meta.gd`. Esses nomes e atributos são dados do jogo; não há história pessoal ou nome próprio adicional estabelecido nas fontes consultadas. A seleção de personagem e a presença das artes foram confirmadas por inspeção estática, sem validação em execução.

### Resíduos e chefes

Os resíduos comuns são representados no combate como criaturas baseadas na forma do próprio objeto, com elementos de rosto e membros para animá-lo; ao entrar na triagem, a interface apresenta o item para classificação. O catálogo de jogo contém 26 itens, distribuídos nas categorias de papel/azul, plástico/vermelho, metal/amarelo, vidro/verde, orgânico/marrom e rejeito/cinza. A intenção documentada é preservar o reconhecimento do objeto; não há personalidades ou narrativas individuais atribuídas aos resíduos. A referência para itens e categorias é `dados/residuos.json` e `docs/catalogo-residuos.md`; a arte está em `assets/residuos/monstros/` e `assets/residuos/monstros_pixellab/`.

Há três chefes configurados, com aparições previstas aos 90, 180 e 270 segundos: **Sacolão**, **Pneu Rolante** e **Ilha de Lixo** (`scripts/config/chefes.gd`). Seus nomes e formas partem de resíduos/agrupamentos de resíduos; o código e o README descrevem, respectivamente, sacolinhas liberadas ao ser derrotado, investidas do pneu e invocação de resíduos pela ilha. As artes correspondentes estão em `assets/chefes/` e `assets/chefes/pixellab/`. São entidades de combate e não possuem biografias documentadas. Os tempos e comportamentos foram identificados estaticamente, não observados em execução.

O vínculo temático ocorre ao transformar resíduos em inimigos no combate e solicitar a classificação do item na triagem. A aparência de criatura não substitui a identificação do material nem constitui evidência de aprendizagem. A confirmação de que cenário e imagens são reconhecidos pelo público como representações adequadas da orla e dos resíduos permanece [PENDENTE — validar em teste].

## 10. Level design

### Arena e espaço jogável

A configuração seleciona um único mapa da orla da lagoa de Maricá durante a partida. Os cinco intervalos de progressão são etapas temporais da mesma arena, não cinco fases ou mapas distintos. A estrutura é montada por `ArenaMarica` e `ArenaViva` (`scripts/entidades/arena_marica.gd`, `scripts/entidades/arena_viva.gd`), escolhidas por `scripts/entidades/arena.gd`.

Em `scripts/config/arena.gd`, a arena tem 40 colunas por 33 linhas de tiles. Cada tile tem 32 pixels de arte e escala 2, equivalendo a 64 unidades do mundo; o retângulo total é, portanto, 2560 × 2112 unidades. Essa dimensão inclui fundo e faixas que não são jogáveis. A composição transversal é: montanhas de fundo, lagoa, beira, areia molhada, 15 linhas de areia com quadras de vôlei, meio-fio, três linhas de calçadão, ciclovia e asfalto. A área permitida ao jogador e aos spawns estende-se horizontalmente entre margens de 30 unidades e, verticalmente, da margem interna da lagoa até o início da ciclovia. Assim, a movimentação ocorre na areia e no calçadão; ciclovia e rua compõem a moldura visual, fora da área jogável. A lagoa é o limite de fuga dos resíduos.

O personagem começa no centro horizontal e aproximadamente no meio da faixa jogável, segundo `Config.ARENA.NASCIMENTO`; a cena `cenas/jogo.tscn` instancia a arena e o jogador. A configuração espacial limita a posição do jogador, dos resíduos e de pontos de objetos de jogo à área jogável. As quadras, divisões de piso e decorações identificadas nas cenas/scripts são elementos visuais; não foi encontrada evidência, nos arquivos consultados, de que funcionem como obstáculos sólidos que bloqueiem o movimento. Não se afirma que cada objeto decorativo tenha sido verificado visualmente em execução.

### Spawns, ondas e mudanças durante a partida

Os resíduos surgem em pontos aleatórios ao redor do jogador, a uma distância nominal de 760 unidades, e são ajustados para dentro da área jogável (`scripts/config/ondas.gd` e `scripts/sistemas/ondas.gd`). O sistema limita a quantidade simultânea a 300. Os resíduos perseguem o jogador; se não forem recolhidos, após 40 segundos iniciam a fuga em direção à lagoa. Esses pontos não são posições fixas no mapa.

A partida normal dura 300 segundos, divididos em cinco etapas de 60 segundos. A configuração de ondas aumenta a densidade e a resistência, além de introduzir materiais progressivamente. Os parâmetros confirmados em `scripts/config/ondas.gd` são:

| Etapa (tempo) | Materiais que entram | Intervalo entre spawns | Resíduos por spawn | Multiplicador de velocidade | Resistência |
|---|---|---:|---:|---:|---:|
| 1 (0–60 s) | Papel e plástico | 1,6 s | 3 | 1,0× | 1 |
| 2 (60–120 s) | + metal | 1,3 s | 6 | 1,0× | 2 |
| 3 (120–180 s) | + vidro | 1,0 s | 9 | 1,1× | 3 |
| 4 (180–240 s) | + orgânico | 0,8 s | 13 | 1,1× | 4 |
| 5 (240–300 s) | + rejeito e itens ambíguos | 0,7 s | 16 | 1,2× | 6 |

As ondas são organizadas em marés de 15 segundos, com 1,5 segundo inicial sem novos spawns para exibir o aviso. Nas quatro primeiras etapas, uma maré tem material dominante e uma fração de intrusos; na etapa final, a maré é misturada. O código define 35% de chance de seleção de item da lista de entrada tardia na etapa misturada. A velocidade base configurada do resíduo é 55 unidades por segundo; a velocidade efetiva é combinada com o multiplicador da etapa. A triagem que pausa o combate mantém a progressão de 3, 3, 4, 4 e 5 itens por rodada, com limites por item de 3,0 a 1,8 segundos, conforme `scripts/config/triagem.gd`.

Os chefes surgem na mesma arena aos 90, 180 e 270 segundos, a 700 unidades do jogador e dentro da área jogável; cada um tem limite configurado de 60 segundos para ser derrotado (`scripts/config/chefes.gd`, `scripts/sistemas/chefes.gd`). A posição de surgimento é calculada em torno do jogador, não é um ponto fixo do cenário.

Não há mudança de mapa ou troca de arena entre etapas. O que muda são os materiais disponíveis, o ritmo e volume de spawns, a resistência e os chefes. O ciclo de iluminação/ambiente constitui mudança visual, sem alterar a geometria ou as zonas jogáveis. Os parâmetros e comportamentos acima foram confirmados por inspeção estática; sua apresentação visual e funcionamento em uma partida permanecem [PENDENTE — validar em teste].

## 11. Arte, interface e áudio

### 11.1 Direção de arte

A linguagem visual predominante é pixel art 2D, com sprites em folhas de animação e ampliação inteira para manter pixels nítidos. A interface usa a fonte Pixelify Sans; `project.godot` define filtro de textura Nearest e a fonte personalizada. Há elementos estilizados de cartoon, como resíduos com rosto e membros, animações exageradas e efeitos de impacto, mas a inspeção dos arquivos não sustenta uma classificação única de todo o projeto como cartoon.

A arena combina faixas de piso e mobiliário em cores relativamente suaves com personagens, itens e efeitos mais destacados. Os resíduos no combate preservam a forma do objeto e não recebem a cor da lixeira; as seis opções da triagem usam cores de categoria, texto e, conforme disponibilidade do asset, símbolo. As lixeiras de jogo se distinguem das lixeiras decorativas da orla. O cenário atual combina o tileset antigo de Maricá com objetos escolhidos individualmente entre a arte antiga e a arte PixelLab, conforme `scripts/config/arena.gd`; os personagens, resíduos, chefes, interface e efeitos também têm conjuntos e datas de produção diferentes. Portanto, há convenções comuns de pixel art e escala, mas a consistência estética integral não foi validada. A seleção de recursos foi identificada estaticamente e sua aparência na build permanece [PENDENTE — validar em execução].

### 11.2 Personagens, resíduos e elementos visuais

As folhas e animações de personagens ficam em `assets/personagens/` e `assets/personagens/pixellab/`. `scripts/entidades/visual_jogador.gd` seleciona a arte disponível e mantém alternativas por desenho/animação em código quando faltam arquivos; as folhas contemplam direções de movimento e há animações de repouso para os personagens listados nos créditos. Isso descreve os recursos e caminhos configurados, não confirma todas as combinações em execução.

No combate, os resíduos usam sprites de monstrinhos baseados na forma do item, com olhos, boca e membros; o sistema pode usar folhas de movimento do PixelLab, arte animada anterior ou fallback. Na triagem, a interface mostra a imagem do resíduo e seu nome. Os chefes têm artes e animações próprias: Sacolão, Pneu Rolante e Ilha de Lixo; os caminhos em `scripts/entidades/chefe.gd` permitem animações de repouso e ataque, com fallback. O projeto inclui animações e efeitos visuais de acerto, destruição, confete, gemas, aura dourada, avisos de perigos, cartas e feedback da triagem, descritos nos scripts e em `assets/efeitos/`, `assets/chefes/` e `assets/ui/`.

O cenário contém tiles de lagoa, beira, areia, quadras, calçadão, ciclovia e rua, além de montanhas ao fundo e objetos decorativos. A versão atual usa o chão antigo; parte dos objetos selecionados usa artes novas do PixelLab. Efeitos de iluminação do ciclo de dia/noite, reflexo da lagoa, vento e iluminação de postes são componentes previstos no código do mapa vivo. A existência dos arquivos e a configuração foram confirmadas estaticamente; [PENDENTE — validar em execução] a apresentação de cada asset e fallback na build.

### 11.3 Interface e HUD

As cenas configuradas incluem menu, seleção de personagem e pet, instruções, jogo, HUD, triagem, cartas, pausa, resultado, loja e álbum. Seus scripts associados estão em `scripts/ui/`. A descrição abaixo corresponde à estrutura e às conexões encontradas nos arquivos, não a uma validação visual de todas as telas.

Durante a partida, o HUD apresenta tempo, barra de Poluição, nível e barra de XP, armas e níveis, sacola, combo de triagem e avisos de maré; há também componentes para chefe, itens e indicadores de borda. O HUD se oculta durante triagem e cartas. Na triagem pausada, um item ampliado, nome, contador, barra de tempo e seis lixeiras permitem responder por tecla ou clique; os scripts descrevem animação de acerto e, no erro/timeout, destaque da lixeira correta e texto explicativo. A tela de cartas apresenta as opções após a triagem ou uma rodada bônus; a pausa oferece continuação, instruções resumidas, volume e retorno ao menu. A tela de resultado apresenta vitória/derrota, métricas da partida e recompensas.

O menu encaminha para jogar, loja, álbum, instruções, opções e saída; “Jogar” abre a seleção de personagem/pet. Loja e álbum exibem a progressão entre partidas. Essas cenas e seus fluxos estão referenciados em `scripts/config/cenas.gd` e `cenas/`; o funcionamento real de todas as transições continua [PENDENTE — validar em execução].

### 11.4 Acessibilidade e legibilidade

Na triagem, cada lixeira combina cor com número de tecla, nome do material e símbolo quando o PNG está disponível; se o símbolo não estiver disponível, a interface prevê uma sigla. A legenda da tela de instruções também é gerada a partir da configuração de cores, para manter ordem, número e rótulo coerentes. Os elementos textuais oferecem pistas que não dependem exclusivamente da cor. Há navegação por foco documentada para menus e controles de teclado/mouse.

Esses elementos não comprovam conformidade com padrão de acessibilidade, contraste adequado, legibilidade em diferentes tamanhos de tela ou usabilidade por pessoas com daltonismo. A avaliação de símbolos, contraste, tamanho de fonte, leitura das explicações e operação integral por teclado/controle permanece [PENDENTE — validar em execução] e [PENDENTE — validar em teste com usuários].

### 11.5 Áudio

O autoload `Audio` carrega os efeitos encontrados em `assets/audio/sfx/`, escuta sinais do autoload `Eventos` e seleciona sons para respostas da triagem, gemas, level-up, cartas, combate por material, chefes, itens, interface e encerramento. A configuração prevê um som de acerto cujo tom sobe com o combo, som de erro, sons de golpe e destruição por material, alertas de habilidades, vitória/derrota e efeitos de interface. A música usa `assets/audio/musica/menu.ogg` e `jogo.ogg`; as configurações do autoload preveem repetição e controles separados de volume de música e efeitos, além de mudo. `scripts/ui/controle_volume.gd` é usado no menu e na pausa. A implementação e referências a arquivos foram identificadas estaticamente; reprodução, mixagem e inteligibilidade não foram ouvidas nesta etapa: [PENDENTE — validar em execução].

### 11.6 Origem dos assets e créditos

`CREDITOS.md` e `docs/arte/creditos-arte.md` registram recursos criados pelo grupo por scripts, recursos gerados com PixelLab, fonte Pixelify Sans sob SIL Open Font License 1.1 e duas músicas de terceiros declaradas como CC0. O documento de créditos também lista scripts de síntese própria para efeitos sonoros e atribui pendências de revisão humana a parte dos recursos de IA e do áudio. Esta seção resume o que está declarado nos registros; não constitui verificação jurídica independente de cada licença ou autoria.

Os dois arquivos de créditos têm finalidades diferentes: `CREDITOS.md` se apresenta como tabela copiada e atualizada para uso do projeto, enquanto `docs/arte/creditos-arte.md` se identifica como rascunho de apoio que não substitui o primeiro. Há referências históricas e listagens de conjuntos antigos junto às atualizações de arte mais recentes, e o próprio registro marca confirmações/assinaturas de integrantes como pendentes. Recomenda-se revisar a correspondência asset a asset entre build, créditos e comprovantes antes da entrega: [PENDENTE — confirmar com os integrantes].

## 12. Arquitetura técnica

### 12.1 Tecnologias

`project.godot` identifica Godot 4.3, projeto sem .NET, GDScript, renderizador Compatibility e viewport base de 1280 × 720. Também registra GUT como plugin do editor. O README fixa Godot 4.3-stable como versão de trabalho. Isso descreve a configuração-fonte; não foi identificada nem validada aqui uma build exportada. O README informa que o projeto deve ser importado no editor Godot e iniciado com F5, usando `cenas/menu.tscn` como cena inicial.

### 12.2 Organização dos módulos

- `cenas/` contém as cenas Godot de menu, instruções, jogo, jogador, resíduo, HUD, triagem, cartas, pausa, resultado e progressão entre partidas (seleção, loja e álbum).
- `scripts/entidades/` implementa entidades e elementos do mundo, incluindo jogador, resíduos, armas/efeitos, chefes, pets e arena. `scripts/armas/` contém os comportamentos de armas; `scripts/sistemas/` organiza regras de partida, ondas, combate/coleta, progressão, triagem, melhorias, chefes, mapa e meta-progressão.
- `scripts/ui/` contém scripts de telas e componentes de interface. `scripts/config/` concentra parâmetros e caminhos de dados, arte, cenas, áudio, arena, combate e progressão.
- `scripts/autoload/` contém singletons registrados em `project.godot`: `Eventos` como barramento de sinais, `Config` como acesso a configurações, `Telemetria`, `Tema`, `Perfil` e `Audio`.
- `dados/` contém o catálogo de resíduos e curiosidades em JSON. `assets/` contém recursos visuais, fontes, músicas e efeitos sonoros. `shaders/` contém shaders de ambiente identificados no cenário.
- `tests/unit/` contém testes GUT; `tests/simulacao/` contém scripts auxiliares de simulação/captura, que o README diferencia dos testes unitários. `addons/gut/` contém o plugin GUT, configurado em `.gutconfig.json` para a pasta `tests/unit/`.
- `tools/` reúne ferramentas de geração e apoio descritas pelo README/créditos; a presença desses scripts não significa que sejam executados durante a partida.

### 12.3 Fluxo arquitetural

O projeto usa sinais em `scripts/autoload/eventos.gd` para desacoplar sistemas, HUD, efeitos, áudio e telemetria. A árvore principal e as conexões explícitas de `cenas/jogo.tscn`, junto às responsabilidades descritas nos scripts, sustentam o fluxo estático abaixo:

```mermaid
flowchart TD
    M[Menu e seleção] --> J[Cena jogo: arena, jogador, HUD e sistemas]
    J --> O[Ondas criam resíduos]
    O --> C[Armas emitem golpes]
    C --> CO[Coleta processa dano e destruição]
    CO --> S[Resíduo destruído: sacola e gema de XP]
    S --> P[Progressão ao coletar gema]
    P -->|level-up| T[Triagem pausa a partida]
    T --> E[Resposta e feedback]
    E --> U[Cartas e melhorias]
    U --> J
    J --> F[Vitória ou derrota]
    F --> R[Resultado e gravação local]
    EV[Eventos] -. sinais .-> T
    EV -. sinais .-> A[HUD, efeitos, Audio e Telemetria]
    PR[Perfil] -. progresso entre partidas .-> M
```

O fluxo de respostas e progresso passa por `scripts/sistemas/triagem.gd`, `progressao.gd` e `upgrades.gd`; a coleta e os eventos de combate passam por `coleta.gd`; `Telemetria` escuta os sinais para compor o resumo e registrar a partida. O diagrama representa relações inferidas da cena e dos sinais conectados estaticamente, não uma captura de execução: [PENDENTE — validar em execução].

### 12.4 Configurações e dados

Os parâmetros são distribuídos em `scripts/config/` por domínio. Entre os arquivos centrais estão `partida.gd` (duração e limites), `ondas.gd` (etapas e spawns), `triagem.gd` (itens, tempo e consequências), `progressao.gd` (XP e níveis), `armas.gd`/`upgrades.gd` (armas e cartas), `arena.gd` (mapa e limites), `audio.gd` (caminhos e volumes) e `cenas.gd` (rotas de cena e catálogo). O autoload `Config` agrega parte dessas configurações; sistemas também carregam diretamente configurações próprias.

O catálogo é lido de `dados/residuos.json` por `scripts/sistemas/catalogo.gd`; `dados/curiosidades.json` é associado ao álbum. `scripts/config/arte.gd` centraliza caminhos de recursos visuais e prevê alternativas/fallbacks em alguns componentes. A disponibilidade do arquivo não garante que toda alternativa visual ou JSON esteja íntegro em execução.

### 12.5 Persistência e telemetria

O autoload `Perfil` persiste localmente o progresso entre partidas em `user://perfil.json`, incluindo moedas, compras/desbloqueios, personagem/pet selecionado, figurinhas, erros por item e recordes, conforme a implementação. O autoload `Telemetria` agrega respostas e tempos de triagem, desempenho, destruições/escapes, progressão, cartas e eventos de mapa/chefes; ao encerrar a partida, grava um JSON em `user://partidas/`. A configuração de áudio salva volumes e estado de mudo em `user://config.cfg`.

Os caminhos `user://perfil_teste.json` e `user://partidas_teste/` separam dados de teste/simulação, de acordo com os autoloads e README. A persistência é local: não foi identificado serviço de sincronização em nuvem ou envio automático. A gravação efetiva em uma instalação, o tratamento de falhas e o procedimento de coleta/guarda dos arquivos para avaliação não foram verificados em execução: [PENDENTE — validar em execução] e [PENDENTE — confirmar com os integrantes].

### 12.6 Testes e execução

O projeto inclui GUT 9.3.1, habilitado como plugin, configuração em `.gutconfig.json` e testes em `tests/unit/`. `tests/simulacao/` contém bot e ferramentas de captura; não são substitutos para testes com participantes externos. Conforme README, para executar, importar/abrir a pasta `ecosurvivors` no Godot 4.3-stable e pressionar F5. O README também documenta estes comandos para Windows:

```text
Godot_v4.3-stable_win64_console.exe --headless --path . --import
Godot_v4.3-stable_win64_console.exe --headless --path . -s addons/gut/gut_cmdln.gd
```

Também é possível usar “Run All” no painel GUT do editor. Na validação técnica, foi usado exclusivamente o Godot `4.3.stable.official.77dcf97d8` instalado em `~/.local/opt/godot-4.3/Godot_v4.3-stable_linux.x86_64`; não foi utilizado Godot 4.7.2. A importação headless terminou com código 0 após redirecionar os diretórios XDG de dados, configuração e cache para `/tmp`, pois o ambiente não permitiu escrita nos diretórios correspondentes da home. A abertura headless da cena principal também terminou com código 0. O GUT executou 30 scripts e 278 testes, com 33.777 asserts aprovados em aproximadamente 39 s. As simulações automatizadas documentadas na §14.1 percorreram os caminhos de vitória e derrota; não substituem interação gráfica nem playtests.

Os dois avisos do GUT foram investigados. Em `test_coleta.gd`, permaneceram na árvore efeitos `AnimatedSprite2D` de fumaça criados na destruição dos resíduos; em `test_habilidades_chefes.gd`, permaneceram nós `Perigo` gerados pelas habilidades dos chefes. O detalhamento também inclui o nó auxiliar `awaiter` do GUT. Os oito nós contabilizados como órfãos foram associados aos efeitos de fumaça e aos nós `Perigo` deixados por esses testes. Isso indica pendência de limpeza dos fixtures de teste; não demonstra, por si só, vazamento durante uma partida. Nenhuma correção foi realizada nesta validação.

Também foram observados recursos ainda referenciados no encerramento do processo. Os registros listam recursos do GUT, do projeto e assets, mas não permitem determinar integralmente as referências responsáveis nem demonstram crescimento persistente de memória; portanto, não há evidência suficiente para classificar o caso como vazamento persistente. Durante importação/editor headless apareceram erros de criação de sockets. A criação de sockets foi bloqueada pelas restrições do ambiente; a atribuição exata de cada tentativa a um serviço do editor permanece inconclusiva. As mensagens de erro/aviso de JSON inválido são saídas intencionais dos testes de robustez do catálogo, documentadas no README, e os testes correspondentes foram aprovados. Esses avisos e mensagens não foram contabilizados como testes reprovados.

A interação gráfica manual, a percepção de usabilidade e a execução em uma build distribuída continuam [PENDENTE — validar em execução]. A análise dos avisos não altera essa pendência nem constitui playtest.

## 13. Rastreabilidade

As correspondências abaixo foram verificadas por inspeção estática dos scripts, cenas, configurações e dados citados. “Identificado estaticamente” descreve presença e conexão de lógica no projeto; não significa que a build tenha sido executada ou que a mecânica tenha sido validada com jogadores.

| ID | Regra ou funcionalidade | Seção do GDD | Implementação identificada | Situação e observações |
|---|---|---|---|---|
| R01 | Movimento do jogador e controles | §§2, 6, 10 | `project.godot` (ações `mover_*`); `scripts/entidades/jogador.gd` (`_physics_process`, `_limitar_na_areia`); `scripts/config/jogador.gd`; `scripts/config/arena.gd` (`limitar_jogavel`) | **Implementado — identificado estaticamente.** WASD/setas movem o personagem; a posição é limitada à faixa jogável. A sensação e resposta dos controles não foram verificadas em execução. |
| R02 | Combate automático | §§4–6 | `scripts/armas/arma_base.gd` (`golpear`, seleção de alvos); `scripts/armas/arma_jato.gd`, `scripts/armas/arma_vassoura.gd`, `scripts/armas/arma_rede.gd`; `scripts/sistemas/upgrades.gd` (`_criar_no_arma`); `cenas/jogo.tscn` (nós Arsenal e Projeteis) | **Implementado — identificado estaticamente.** Armas configuradas executam seus ciclos de ataque sem comando de mira; os alvos são resíduos elegíveis. Cobertura das demais armas segue a mesma arquitetura, mas não foi observada em execução. |
| R03 | Geração, perseguição e fuga dos resíduos | §§6, 9, 10 | `scripts/sistemas/ondas.gd` (`_process`, `_criar_residuo`, `_ponto_de_spawn`); `scripts/config/ondas.gd`; `scripts/entidades/residuo.gd` (`_physics_process`, `escapar`); `scripts/autoload/eventos.gd` (sinais de resíduo) | **Implementado — identificado estaticamente.** Spawns aleatórios são limitados à área jogável; resíduos perseguem o jogador e podem escapar para a lagoa ou ao tocá-lo. Parâmetros estão configurados, sem verificação em partida. |
| R04 | Resistência, dano e destruição | §§6–7 | `scripts/entidades/residuo.gd` (`configurar`, `receber_dano`); `scripts/sistemas/coleta.gd` (`processar_impacto`, `dano_final`, `_destruir`); `scripts/config/ondas.gd` (`RESISTENCIA_POR_ETAPA`); `scripts/autoload/eventos.gd` (`golpe`, `residuo_destruido`) | **Implementado — identificado estaticamente.** A resistência nasce conforme a etapa; golpes aplicam dano e a destruição emite evento consumido pelos sistemas ligados à sacola e XP. Não equivale a teste de balanceamento. |
| R05 | Resíduos destruídos encaminhados à sacola | §§4–6 | `scripts/sistemas/triagem.gd` (`_on_residuo_destruido`, `sacola`); `scripts/sistemas/coleta.gd` (`_destruir`); `scripts/autoload/eventos.gd` (`residuo_destruido`, `sacola_mudou`); `cenas/jogo.tscn` (sistemas Coleta e Triagem) | **Implementado — identificado estaticamente.** A destruição de resíduo comum alimenta a sacola; recompensas de chefe também podem inserir itens nela por `itens_para_sacola`. |
| R06 | Geração e coleta de gemas de XP | §§6–7 | `scripts/sistemas/progressao.gd` (`_on_residuo_destruido`, `somar_xp`); `scripts/sistemas/gemas.gd` (`criar_gema`, coleta física); `scripts/entidades/gema.gd`; `cenas/jogo.tscn` (Progressao e Gemas) | **Implementado — identificado estaticamente.** Destruição cria gema; XP entra quando a gema é coletada pelo jogador. O valor usa a resistência inicial e multiplicadores configurados. |
| R07 | Level-up aciona triagem e pausa | §§4, 6–7 | `scripts/sistemas/progressao.gd` (`somar_xp`); `scripts/sistemas/triagem.gd` (`_on_nivel_subiu`, `iniciar`, `_pausar`); `scripts/autoload/eventos.gd` (`nivel_subiu`, `triagem_iniciada`); `cenas/jogo.tscn` | **Implementado — identificado estaticamente.** O evento de nível inicia a triagem, que pausa a árvore e processa níveis pendentes. A sequência completa não foi observada em execução. |
| R08 | Apresentação do item e opções de lixeira | §§2, 6, 11 | `scripts/ui/tela_triagem.gd` (`_on_item`, `_montar_lixeiras`, `_conteudo_lixeira`, `textura_item`); `scripts/config/cores.gd`; `cenas/triagem.tscn`; `project.godot` (ações `opcao_1`–`opcao_6`) | **Implementado — identificado estaticamente.** A tela monta seis opções na ordem configurada, com texto/tecla e símbolo ou sigla quando disponível; resposta por tecla ou clique. Layout e legibilidade não foram avaliados em execução/usuários. |
| R09 | Resposta correta, incorreta e timeout | §6 | `scripts/sistemas/triagem.gd` (`responder`, `avancar`, `_registrar`, `_montar_registro`); `scripts/ui/tela_triagem.gd` (`_on_resposta`, `_mostrar_balao`, `texto_erro`); `scripts/autoload/eventos.gd` (`triagem_resposta`) | **Implementado — identificado estaticamente.** A cor escolhida é comparada à cor do catálogo; a expiração registra resposta `tempo`; a interface encaminha resposta e apresenta retorno previsto. Apresentação não confirmada em execução. |
| R10 | Combo e multiplicadores de XP | §§5–8 | `scripts/sistemas/triagem.gd` (`_registrar`); `scripts/sistemas/progressao.gd` (`multiplicador_combo`, `valor_gema`, `_on_combo_mudou`); `scripts/ui/hud.gd` (`_on_combo_mudou`); `scripts/autoload/audio.gd` (`pitch_do_combo`) | **Implementado — identificado estaticamente.** Acertos sequenciais elevam o multiplicador de XP das gemas; erro zera combo. O feedback previsto inclui HUD e variação de tom do acerto. |
| R11 | Penalidade de Poluição | §§6, 8 | `scripts/config/triagem.gd` (`POLUICAO_POR_ERRO_TRIAGEM`); `scripts/sistemas/partida.gd` (`_on_triagem_resposta`, `somar_poluicao`, `_on_residuo_escapou`); `scripts/ui/hud.gd` (`_on_poluicao_mudou`) | **Implementado — identificado estaticamente.** Erro/timeout e eventos de escape/ameaça alteram Poluição conforme configuração; o HUD recebe o valor por sinal. O efeito percebido não foi testado. |
| R12 | Cartas, melhorias e recompensas | §§6–8 | `scripts/sistemas/upgrades.gd` (`oferecer_rodada`, `escolher`, `aplicar`, `evoluir`, `fundir`); `scripts/config/upgrades.gd`, `scripts/config/recompensas.gd`, `scripts/config/meta.gd`; `scripts/ui/tela_cartas.gd`; `scripts/sistemas/moedas.gd`, `scripts/sistemas/loja.gd`; `scripts/autoload/perfil.gd` | **Implementado — identificado estaticamente.** O resultado da triagem determina opções/rodadas de carta; sistemas aplicam melhorias e recompensas. Loja e meta-progressão persistem pelo Perfil. Balanceamento e experiência de uso não verificados. |
| R13 | Ondas e etapas temporais | §§6–7, 10 | `scripts/config/partida.gd` (`DURACAO_PARTIDA_SEG`, `NUM_ETAPAS`); `scripts/config/ondas.gd`; `scripts/sistemas/partida.gd` (`etapa_por_tempo`); `scripts/sistemas/ondas.gd` (`_process`, `_atualizar_mare`, `itens_liberados`) | **Implementado — identificado estaticamente.** Configuração e sistema descrevem cinco etapas temporais na mesma arena, marés e aumento de densidade/resistência. Execução e curva de dificuldade não foram avaliadas. |
| R14 | Aparecimento, ataques e consequências dos chefes | §§6–7, 9–10 | `scripts/config/chefes.gd`; `scripts/sistemas/chefes.gd` (`_process`, `surgir`, `avancar`, `_afundar`, `_on_chefe_derrotado`); `scripts/entidades/chefe.gd` (`_physics_process`, `usar_habilidade`); `scripts/entidades/perigo.gd`; `scripts/ui/barra_chefe.gd` | **Implementado — identificado estaticamente.** Três chefes são agendados; há temporizador, habilidades/avisos, derrota e afundamento com consequências/recompensas configuradas. Apresentação em partida não observada. |
| R15 | Condições de vitória e derrota | §§4, 6, 14 | `scripts/config/partida.gd`; `scripts/sistemas/partida.gd` (`_process`, `somar_poluicao`, `terminar`); `scripts/config/cenas.gd` (`RESULTADO`); `scripts/ui/resultado.gd`; `docs/testes/simulacoes_automatizadas_2026-11-26.txt` | **Implementado — simulações automatizadas executadas; implementação identificada estaticamente.** Com Godot 4.3 e semente 1, as duas execuções `modo=certo` terminaram em vitória aos 300 s e as duas `modo=aleatorio` terminaram em derrota por Poluição (113,7 s e 114,6 s). As estatísticas variaram entre execuções do mesmo modo/semente; consulte §14.1 e o arquivo de evidências. Validação gráfica manual e observação de participantes iniciando e concluindo partidas sem ajuda permanecem pendentes; as simulações não são testes de usabilidade ou avaliação educacional. |
| R16 | HUD, menus, telas e feedback | §§2, 6, 11 | `cenas/menu.tscn`, `cenas/instrucoes.tscn`, `cenas/jogo.tscn`, `cenas/hud.tscn`, `cenas/triagem.tscn`, `cenas/tela_cartas.tscn`, `cenas/pausa.tscn`, `cenas/resultado.tscn`, `cenas/selecao.tscn`, `cenas/loja.tscn`, `cenas/album.tscn`; scripts correspondentes em `scripts/ui/` | **Parcial — identificado estaticamente.** Cenas, scripts e conexões para telas e feedback estão presentes; inspeção estática não comprova que todas as telas/transições estejam livres de erro ou legíveis em build. |
| R17 | Persistência do perfil | §§8, 12 | `scripts/autoload/perfil.gd` (`carregar`, `salvar`, `registrar_acerto_item`); `scripts/config/meta.gd` (`ARQUIVO_PERFIL`); `project.godot` (autoload `Perfil`) | **Implementado — identificado estaticamente.** Perfil local em `user://perfil.json`; há caminho separado para testes. Gravação/recuperação real não executada nesta etapa. |
| R18 | Telemetria e armazenamento da partida | §§3, 12 | `scripts/autoload/telemetria.gd` (`_on_triagem_resposta`, `finalizar`, `resumo_partida`, `para_dicionario`, `exportar_json`); `scripts/config/meta.gd` (`PASTA_PARTIDAS`); `scripts/ui/resultado.gd`; `project.godot` (autoload `Telemetria`) | **Configurado — execução não verificada.** Código agrega registros e tenta exportar JSON local em `user://partidas/`; resultado exibe um subconjunto. Arquivo efetivamente gravado não foi confirmado nesta etapa. |
| R19 | Áudio e controles de volume | §11 | `scripts/autoload/audio.gd` (`tocar`, `tocar_musica`, `definir_volume_*`, `salvar_config`); `scripts/config/audio.gd`; `scripts/ui/controle_volume.gd`; `default_bus_layout.tres`; `assets/audio/` | **Configurado — execução não verificada.** Referências a música/SFX, buses, controles de volume e persistência local estão no código; reprodução e mixagem não foram ouvidas. |
| R20 | Catálogo e informações de classificação | §§1, 3, 6, 9, 12 | `dados/residuos.json`; `dados/curiosidades.json`; `scripts/sistemas/catalogo.gd` (`carregar`, `validar_item`); `scripts/config/cores.gd`; `scripts/ui/tela_triagem.gd` (`_mostrar_balao`, `texto_erro`) | **Parcial — identificado estaticamente.** O sistema carrega dados de item, categoria e explicação usados na triagem. Correção das classificações para a coleta local e fontes de itens ambíguos permanecem pendentes no GDD/catálogo. |
| R21 | Cenário e limites da arena | §§9–10 | `scripts/config/arena.gd` (`USAR_MAPA_MARICA`, limites e dimensões); `scripts/entidades/arena.gd`; `scripts/entidades/arena_marica.gd`; `scripts/entidades/arena_viva.gd`; `cenas/jogo.tscn` | **Configurado — execução não verificada.** Um mapa de Maricá está selecionado e limites/faixas estão definidos no código. Fidelidade à orla real e apresentação visual não foram comprovadas. |
| R22 | Impacto educacional, pesquisa e acessibilidade com usuários | §§1–3, 8, 11, 14–15 | Não há componente de código que prove aprendizagem, resultado de pesquisa ou acessibilidade para usuários; procedimentos e hipóteses estão documentados no GDD | **Pendente.** Exige teste externo e validação com participantes. Métricas internas e recursos visuais/textuais não comprovam esses resultados. |

Esta tabela não substitui execução da build, playtests externos, análise de acessibilidade nem revisão humana das fontes e créditos. As referências indicam correspondências estáticas; as pendências acima continuam abertas até que haja evidência apropriada.

## 14. Testes e validação

### 14.1 Objetivo e tipos de avaliação

A validação proposta deve verificar se participantes conseguem classificar os resíduos apresentados e examinar se o desempenho em imagens fora do jogo difere antes e depois de jogar. A hipótese de mudança e as métricas previstas estão na §3.4. Nenhuma coleta ou sessão com participantes foi realizada; participantes, datas, respostas e resultados permanecem [PENDENTE — validar em teste].

O plano distingue quatro atividades que respondem a perguntas diferentes:

- **Testes técnicos:** verificar regras e componentes do código com GUT e conferir a abertura e o fluxo da build conforme o README. Na execução de 26/11/2026, o Godot 4.3 importou os recursos em modo headless e o GUT 9.3.1 aprovou 278/278 testes (30 scripts, 33.777 asserts). O carregamento headless da cena principal terminou com código 0. A execução do GUT registrou 2 avisos, nós órfãos e recursos ainda em uso no encerramento; os detalhes e a limitação de ambiente estão descritos na §12.6. Esses resultados técnicos não substituem avaliação com pessoas nem confirmação gráfica/manual.
- **Simulação automatizada:** o bot de `tests/simulacao/simular.gd` foi executado duas vezes por modo, com Godot `4.3.stable.official.77dcf97d8`, `--fixed-fps 60` e semente 1. Os quatro comandos completos, executados com diretório de trabalho na raiz do projeto `ecosurvivors`, foram:

  ```sh
  env XDG_DATA_HOME=/tmp/ecosurv-sim-xdg-data XDG_CONFIG_HOME=/tmp/ecosurv-sim-xdg-config XDG_CACHE_HOME=/tmp/ecosurv-sim-xdg-cache /home/danielc/.local/opt/godot-4.3/Godot_v4.3-stable_linux.x86_64 --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=certo semente=1
  env XDG_DATA_HOME=/tmp/ecosurv-sim-xdg-data XDG_CONFIG_HOME=/tmp/ecosurv-sim-xdg-config XDG_CACHE_HOME=/tmp/ecosurv-sim-xdg-cache /home/danielc/.local/opt/godot-4.3/Godot_v4.3-stable_linux.x86_64 --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=aleatorio semente=1
  env XDG_DATA_HOME=/tmp/ecosurv-sim-xdg-data XDG_CONFIG_HOME=/tmp/ecosurv-sim-xdg-config XDG_CACHE_HOME=/tmp/ecosurv-sim-xdg-cache /home/danielc/.local/opt/godot-4.3/Godot_v4.3-stable_linux.x86_64 --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=certo semente=1
  env XDG_DATA_HOME=/tmp/ecosurv-sim-xdg-data XDG_CONFIG_HOME=/tmp/ecosurv-sim-xdg-config XDG_CACHE_HOME=/tmp/ecosurv-sim-xdg-cache /home/danielc/.local/opt/godot-4.3/Godot_v4.3-stable_linux.x86_64 --headless --path . --fixed-fps 60 -s res://tests/simulacao/simular.gd -- modo=aleatorio semente=1
  ```

  Os comandos aparecem na ordem das duas execuções iniciais (`certo`, `aleatorio`) e de suas repetições (`certo`, `aleatorio`). Cada execução terminou com código de saída 0. No modo `certo`, ambas terminaram em vitória aos 300 s: a primeira teve 65 respostas/64 acertos, 18 triagens (17 perfeitas), Poluição total 11 (4 da triagem) e dois chefes derrotados; a repetição teve 63/63 respostas corretas, 18 triagens perfeitas, Poluição total 10 (nenhuma da triagem) e três chefes derrotados. No modo `aleatorio`, ambas terminaram em derrota por Poluição: a primeira aos 113,7 s e a repetição aos 114,6 s; as duas tiveram 21 respostas, 1 acerto, 7 triagens e Poluição 100 (80 da triagem). As saídas integrais, com mensagens de encerramento sobre ObjectDB/recursos ainda referenciados, estão em `docs/testes/simulacoes_automatizadas_2026-11-26.txt`.

- **Testes de usabilidade:** observar se pessoas conseguem entender instruções, mover o personagem, começar uma partida, responder na triagem e interpretar feedback sem ajuda. Registrar dificuldades e pontos de confusão, sem tratar isso como medida de aprendizagem.
- **Avaliação externa do objetivo educacional:** aplicar a atividade de classificação com imagens antes e depois de duas partidas, como previsto nas §§1.5 e 3.4. A telemetria do jogo complementa a descrição do comportamento durante a partida, mas, isoladamente, não prova aprendizagem ou transferência para o descarte real.

Os resultados históricos registrados anteriormente nesta seção (63/64 respostas, Poluição 35 e derrota aos 107,4 s, entre outros valores) divergem das quatro execuções atuais. Não há logs antigos no repositório que permitam reconstruir aqueles comandos ou identificar a causa exata da diferença. Além disso, repetir agora os mesmos comandos, modo e semente produziu estatísticas diferentes. A semente é aplicada ao bot e a sistemas específicos, mas a inspeção estática também encontrou chamadas ao gerador global, por exemplo na distribuição de gemas em `scripts/sistemas/gemas.gd`; isso é uma possível fonte de variação, mas não foi isolado como causa única. Portanto, os registros atuais comprovam os resultados finais de vitória/derrota nestas execuções, mas não uma repetibilidade determinística das métricas. Estes resultados não são playtests, não demonstram compreensão do jogo, usabilidade, aprendizagem ou balanceamento geral. A validação gráfica manual e a observação de participantes iniciando e concluindo partidas sem ajuda continuam [PENDENTE — validar em execução/teste].

### 14.2 Participantes e materiais previstos

A proposta é recrutar **10 a 15 pessoas do campus sem ligação com o projeto**. A amostra é uma proposta ainda não confirmada nem recrutada: [PENDENTE — confirmar com os integrantes]. O método de convite, consentimento, critérios de participação e tratamento dos dados deve ser definido antes da coleta: [PENDENTE — confirmar com os integrantes].

Materiais previstos: dez imagens de resíduos fáceis e ambíguos já indicados na §1.5; dispositivo com a build do jogo; instruções oficiais do jogo; cronômetro para o limite global provisório de 30 segundos da tarefa de imagens; planilha de registro com códigos P01, P02 etc.; e os arquivos JSON de telemetria produzidos nas partidas. Não há piloto ou evidência que valide se 30 segundos são suficientes para dez imagens; manter o parâmetro provisório até confirmação da equipe e teste de viabilidade: [PENDENTE — confirmar com os integrantes e validar em teste]. Confirmar origem/direito de uso das imagens e que a versão da build está identificada antes da sessão: [PENDENTE — confirmar com os integrantes].

Como o público proposto na §2 inclui pessoas a partir de 14 anos, a possibilidade de participação de menores deve ser resolvida antes do recrutamento. Critérios de idade, consentimento/assentimento, eventual autorização de responsável e demais medidas de proteção dependem de definição e aprovação da equipe; não há procedimento aprovado documentado nesta versão: [PENDENTE — confirmar com os integrantes].

### 14.3 Procedimento proposto

1. **Preparação:** registrar data, local, versão/build e responsável pela sessão; conferir os dez itens, suas categorias corretas conforme o catálogo e a planilha vazia. Definir previamente como serão explicados a tarefa, o consentimento e o armazenamento dos dados. Para preservar a comparação pareada, usar as mesmas dez imagens no pré e no pós; essa repetição pode aumentar a familiaridade com itens e tarefa, limitação a considerar na interpretação. A ordem de apresentação deve ser registrada e mantida consistente ou justificada: [PENDENTE — confirmar com os integrantes].
2. **Classificação inicial:** apresentar as dez imagens e solicitar a cor da lixeira para cada uma, dentro do total provisório de 30 segundos previsto na §1.5. Registrar código, item, resposta e acerto/erro; não fornecer correção durante esta etapa. O tempo ainda não foi validado experimentalmente.
3. **Instrução e observação de usabilidade:** apresentar a tela de instruções e pedir que a pessoa inicie e jogue sem ajuda dos desenvolvedores. Registrar dúvidas, pedidos de ajuda, erros de controle, compreensão das lixeiras e feedback percebido. Se for necessário intervir, anotar quando e por quê.
4. **Duas partidas:** solicitar duas partidas. Guardar, para cada partida, o JSON correspondente e registrar qual código de participante e número de sessão lhe correspondem numa planilha separada. O jogo não associa automaticamente uma identidade de participante ao registro (ver §3.3); a planilha de correspondência não deve conter identificadores diretos sem necessidade. Se uma chave que associe códigos a pessoas for criada, sua guarda separada, acesso restrito, responsável e prazo de eliminação precisam ser definidos antes da coleta: [PENDENTE — confirmar com os integrantes].
5. **Classificação posterior:** após a segunda partida, reaplicar as mesmas dez imagens e a regra de tempo da etapa inicial. Registrar as respostas sem antecipar a correção.
6. **Fechamento e organização:** conferir se as respostas e arquivos estão completos, evitar coletar dados identificáveis desnecessários, documentar perdas ou intervenções e preparar resumo descritivo. Nenhum resultado deve ser preenchido antes da coleta. Os JSONs são previstos em `user://partidas/`; procedimento de cópia, local de armazenamento, pessoas autorizadas a acessá-los, retenção e eliminação não estão definidos e permanecem [PENDENTE — confirmar com os integrantes].

### 14.4 Dados, métricas e análise

Na tarefa externa, registrar para cada imagem a categoria esperada segundo o catálogo, resposta antes e depois, acerto/erro, código de participante e momento da aplicação. Resumir acertos e erros por item e no conjunto, proporção de acertos antes e depois e diferença descritiva em pontos percentuais. Quando os registros permitirem, comparar as respostas pré e pós da mesma pessoa. Informar dados faltantes e não inferir causalidade a partir dessa comparação. O uso de códigos não garante anonimização se existir uma chave de correspondência.

Nos JSONs, as métricas disponíveis incluem quantidade e taxa de acerto/erro na triagem, taxas e tempos médios de resposta por minuto, timeouts, itens com mais erros, combo máximo e eventos de combate/progressão descritos na §3.2. Usá-las para caracterizar as partidas e a interação com a triagem; diferenças entre partidas podem refletir itens, etapas e condições de jogo. Não tratá-las como substituto do teste externo.

As métricas acima são propostas de observação; não são metas nem resultados. O critério de sucesso para a hipótese educacional, o tamanho final da amostra, o limiar de mudança considerado relevante e o plano de análise devem ser definidos antes de observar resultados: [PENDENTE — confirmar com os integrantes]. Não há metas aprovadas, taxas, conclusões ou resultados disponíveis nesta versão.

### 14.5 Limitações e evidências a arquivar

A amostra proposta é pequena e restrita ao campus, portanto não sustenta generalizações para outros públicos. O protocolo não prevê grupo de controle; eventual diferença pré/pós não pode ser atribuída exclusivamente ao jogo. A repetição das mesmas imagens pode produzir familiaridade com os itens ou com a tarefa, independentemente de aprendizagem transferível. A ordem, explicação dada pelo facilitador, experiência prévia e diferenças de item também podem afetar o desempenho. Essas limitações devem acompanhar qualquer análise.

Arquivar, sem dados pessoais desnecessários: protocolo e critério de sucesso definidos; versão do jogo; origem das imagens; planilha codificada com pré/pós e observações de usabilidade; cópias dos JSONs vinculadas por código e sessão; procedimento aprovado de consentimento e guarda; análise agregada; e registro de incidentes/intervenções. “Codificada” não significa anonimização comprovada se existir chave de correspondência. Local/responsável pelo arquivo, controle de acesso, retenção/eliminação e inclusão dos materiais em `docs/testes/` permanecem [PENDENTE — confirmar com os integrantes]. Os resultados ficam [PENDENTE — coletar após realização do protocolo].

## 15. Riscos e limitações

Os itens abaixo são riscos de projeto identificados na documentação, não defeitos comprovadamente observados. Não houve teste de usuário nem execução nesta etapa. A situação de cada risco deve ser atualizada quando houver evidência.

| Risco ou limitação | Consequência potencial | Prevenção ou mitigação prevista | Situação e evidência necessária |
|---|---|---|---|
| A aparência cartoon dos resíduos pode encobrir a forma ou o material do objeto. | A pessoa pode classificar por pistas visuais inadequadas ou não reconhecer o item. | Manter elementos que identifiquem o objeto; revisar o catálogo e os sprites; observar respostas e dúvidas na triagem e no teste externo. | Risco registrado no escopo e nos créditos de arte. Reconhecimento por participantes ainda [PENDENTE — validar em teste]. |
| Efeitos visuais e densidade de elementos podem reduzir a leitura de itens, HUD ou avisos. | Informações de jogo podem ficar difíceis de localizar ou interpretar durante combate/triagem. | Observar sessões, anotar elementos encobertos/confusos e revisar capturas ou interface após teste de legibilidade. | Risco a avaliar; não há resultado de teste de legibilidade nesta documentação. [PENDENTE — validar em teste]. |
| A regra de classificação usada pode não corresponder integralmente à coleta seletiva praticada em Maricá. | O jogo pode ensinar uma associação diferente da orientação local ou apresentar informação inadequada ao contexto. | Confirmar práticas locais com fonte responsável e revisar as categorias e os itens ambíguos do catálogo antes de afirmar adequação local. | A própria §1.3 mantém a prática municipal e a justificativa das seis cores pendentes. [PENDENTE — confirmar com os integrantes e fonte local]. |
| Alguns itens dependem de limpeza, contaminação ou outras condições para serem aceitos em reciclagem. | Uma resposta simplificada pode ocultar condições importantes e levar a generalização incorreta. | Manter explicação e fonte por item; explicitar a condição relevante no catálogo e no feedback quando ela altera a resposta. | Condições e fontes de itens ambíguos ainda exigem revisão documental. [PENDENTE — confirmar com os integrantes]. |
| O limite de tempo da triagem pode transformar a atividade em teste de reflexo. | Erros podem refletir pressão/velocidade de resposta em vez de reconhecimento do material. | No playtest, observar pressão percebida, timeouts e compreensão; comparar desempenho de jogo com a tarefa externa sem tratar tempo de jogo como prova de aprendizagem. | Hipótese de risco descrita na §8; aceitabilidade do limite ainda [PENDENTE — validar em teste]. |
| A amostra planejada de 10 a 15 pessoas é pequena e sem grupo de controle. | Resultados não permitem generalização e diferenças pré/pós não demonstram que o jogo causou a mudança. | Apresentar análise como exploratória e descritiva; informar amostra, perdas, limitações e ausência de controle. | Protocolo não executado. Participantes e resultados [PENDENTE — coletar]; limitação metodológica permanece. |
| Legibilidade, acessibilidade e compreensão das explicações não foram avaliadas com usuários. | Pistas por cor, símbolo, texto, fonte ou contraste podem não ser suficientes para diferentes pessoas. | Avaliar os elementos com participantes e registrar barreiras e pedidos de ajuda; não declarar conformidade ou suporte comprovado sem evidência. | Recursos visuais/textuais estão descritos na §11; eficácia e acessibilidade permanecem [PENDENTE — validar em teste]. |

**Limitações de escopo documentadas:** multiplayer, versão mobile, salvamento em nuvem e ranking online não fazem parte do escopo atual. A seção não presume implementação futura desses recursos.

## 16. Equipe, IA e créditos

### 16.1 Equipe e contribuições

Os documentos consultados não identificam nominalmente os integrantes, seus papéis ou a divisão humana das contribuições. Os cinco espaços do cabeçalho permanecem em aberto e devem ser completados pelos integrantes; não é possível atribuir tarefas humanas com base apenas no histórico de agentes e arquivos.

| Integrante | Papel | Contribuições confirmadas pelo grupo |
|---|---|---|
| [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] |
| [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] |
| [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] |
| [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] |
| [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] | [PENDENTE — confirmar com os integrantes] |

### 16.2 Uso de ferramentas de IA

`docs/registro-ia.md` registra contribuições atribuídas a agentes do Claude Code, incluindo elaboração documental, programação, arte por scripts e síntese de efeitos sonoros. `CREDITOS.md` também declara uso de PixelLab para conjuntos de sprites e elementos do mapa. O registro descreve arquivos e tarefas por data/agente e marca diversas revisões/assinaturas de integrantes como pendentes. Para detalhes de arquivos, consultar esses registros, em vez de reproduzir aqui o histórico completo.

O registro de uso de IA não significa que todos os resultados tenham sido aceitos sem revisão. Os próprios créditos solicitam inspeção humana de sprites, sons, integrações e capturas; as confirmações correspondentes não podem ser consideradas concluídas apenas porque estão registradas. Responsáveis humanos pela revisão, integração final e aceite de cada conjunto: [PENDENTE — confirmar com os integrantes]. Ferramentas e contribuições omitidas ou incorretamente atribuídas devem ser corrigidas pelo grupo: [PENDENTE — confirmar com os integrantes].

### 16.3 Créditos e licenças declaradas

Conforme `CREDITOS.md` e `docs/arte/creditos-arte.md`, os recursos incluem arte e efeitos produzidos pelo grupo por scripts, recursos gerados com PixelLab, a fonte Pixelify Sans e músicas de terceiros. Os créditos declaram Pixelify Sans sob SIL Open Font License 1.1 e as músicas “Beach Stage” (MintoDog) e “Flowerbed Fields” (Zane Little Music) sob CC0 1.0. `CREDITOS.md` também identifica GUT como código de terceiros sob MIT. Estas são as atribuições/licenças declaradas nos documentos consultados; não representam auditoria independente nem confirmação de que cada arquivo da versão final está corretamente listado e licenciado.

`docs/arte/creditos-arte.md` se identifica como rascunho de apoio que não substitui `CREDITOS.md`; o registro de IA e o documento de créditos contêm pedidos de revisão e assinatura ainda pendentes. A conferência asset a asset, dos comprovantes/avisos de licença e da atribuição final é [PENDENTE — confirmar com os integrantes].

---

## Matriz de avaliação da rubrica P2 (16 itens, 0,5 cada)

| Item | Critério (texto oficial, slide 14) | Onde | Situação |
|---|---|---|---|
| 01 | Problema com dono, situação e evidência | §1, §2 | Parcial — problema e público estão descritos; pesquisa/evidência de campo segue pendente. |
| 02 | Objetivo de impacto observável e hipótese de mudança | §3 | Parcial — objetivo e hipóteses verificáveis estão descritos; critério de sucesso e justificativa explícita de por que usar um jogo ainda precisam ser definidos. |
| 03 | Mecânica central ligada ao problema, MDA coerente | §4, §5 | Parcial — conceito e relação MDA com a triagem estão descritos; efeito educacional não foi validado externamente. |
| 04 | Regras com números, ciclo central e controles | §6 | Atende documentalmente — ciclo, regras numéricas e controles estão descritos no GDD; a execução da build não foi verificada e não é evidência deste critério documental. |
| 05 | Progressão, motivação e decisões éticas | §7, §8 | Parcial — progressão, recompensas, consequências e limites éticos estão descritos; seleção formal Octalysis/Bartle e validação com jogadores permanecem pendentes. |
| 06 | Mundo, fases, arte e áudio, com origem dos assets | §9, §10, §11, CREDITOS.md | Parcialmente atendido documentalmente — mundo, level design, arte, interface, áudio e origens declaradas estão descritos; conferência individual de assets/licenças e validação de apresentação em execução permanecem pendentes. |
| 07 | Arquitetura técnica e passo a passo para executar | §12 + README | Atende documentalmente — tecnologias, módulos e procedimento de execução/testes estão descritos; execução real da build continua [PENDENTE — validar em execução]. |
| 08 | Testes com alguém de fora, métricas, riscos e créditos | §14, §15, §16 | Parcial — métricas propostas e registros/créditos existem; teste externo, resultados, riscos finais e dados completos da equipe seguem pendentes. |
| 09 | Executa seguindo o README, sem erro | jogo + README | Parcial — importação headless, abertura headless da cena principal, suíte GUT e simulações automatizadas de vitória/derrota terminaram com código 0 ou resultado esperado; não houve validação gráfica manual completa nem comprovação de que um usuário seguiu integralmente o procedimento do README. Testes técnicos não comprovam compreensão ou eficácia educacional. **Estimativa: 0,25.** |
| 10 | Ciclo completo: começa, tem objetivo e termina | jogo | Parcial — as simulações automatizadas registradas na §14.1 percorreram os encerramentos por vitória e derrota; não houve validação gráfica manual completa nem observação de uma pessoa compreendendo o objetivo e iniciando/terminando uma partida sem ajuda. |
| 11 | Mecânica central implementada e atacando o problema | §§4–6, §13 + código | Parcial — triagem, feedback e relações de implementação estão identificados estaticamente (R05–R11, R20); execução e contribuição para impacto educacional não foram validadas. |
| 12 | Retorno ao jogador, tela inicial e instruções | jogo | Parcial — cenas e componentes de menu, instruções e feedback foram identificados estaticamente; apresentação/funcionamento na build não foi verificado. |
| 13 | Dificuldade crescente implementada | jogo · scripts/config/ondas.gd | Parcial — parâmetros progressivos e seu uso no sistema de ondas estão presentes no código; comportamento da build não foi executado/verificado nesta etapa. |
| 14 | Rastreabilidade confere: a seção 13 bate com o código | §13 + código | Parcial — a seção 13 contém R01–R22 com referências a arquivos e funções identificados estaticamente; isso demonstra correspondência documental, mas não comprova execução, telemetria gravada, áudio ouvido, acessibilidade ou impacto. R18–R21 têm limites de verificação explicitados e R22 permanece pendente de evidência externa. |
| 15 | Código organizado: responsabilidades, nomes, parâmetros | código | Parcial — há separação entre cenas, sistemas, entidades, UI e configurações; revisão técnica integral e manutenção/duplicação ainda precisam ser avaliadas. |
| 16 | Evidências: vídeo e, em motor visual, prints dos grafos | vídeo de 1 a 3 min; Anexos A–B | Não atende — o Anexo A contém trechos de GDScript e o Anexo B contém seis capturas reais selecionadas e legendadas. Ainda não foi localizado o vídeo de gameplay de 1–3 minutos; a validação da build de entrega e o teste externo também permanecem pendentes. As capturas não comprovam, por si só, execução sem erro ou eficácia educativa. **Estimativa: 0,00, mantida pela ausência do vídeo exigido.** |

Cada item vale: atende (0,50), atende em parte (0,25) ou não atende (0,00); total máximo: 8,00. Estimativa documental atual: 2 itens atendidos (2 × 0,50 = 1,00), 13 parcialmente atendidos (13 × 0,25 = 3,25) e 1 não atendido (1 × 0,00 = 0,00), totalizando **4,25/8,00 pontos**. Esta estimativa não é nota final e não substitui a avaliação do professor.

## Anexo A. Grafos e trechos de código

O projeto utiliza GDScript. Os fragmentos abaixo foram conferidos nos arquivos indicados e mostram partes de sistemas centrais; as explicações delimitam o que cada recorte demonstra e o que depende de outros componentes.

### A1 — Registro das respostas da triagem

**Arquivo:** `scripts/sistemas/triagem.gd`, linhas 284–303.

```gdscript
func _registrar(cor: String) -> void:
	var item: Dictionary = itens[indice]
	var acerto: bool = e_acerto(item, cor)
	var dourado: bool = bool(item.get("dourado", false))
	var xp: int = 0
	if acerto:
		combo += 1
		acertos += 1
		xp = xp_do_acerto(dourado)
		_xp_triagem += xp
	else:
		combo = 0
		erros_partida[item["id"]] = int(erros_partida.get(item["id"], 0)) + 1
	Eventos.combo_mudou.emit(combo, Progressao.multiplicador_combo(combo))
	Eventos.triagem_resposta.emit(_montar_registro(item, cor, acerto, xp))
	if acerto and dourado:
		Eventos.dourado_acertado.emit(item, xp)
	fase = Fase.FEEDBACK
	tempo_fase = CFG.PAUSA_APOS_ACERTO_SEG if acerto else CFG.PAUSA_APOS_ERRO_SEG
	_tempo_desde_resposta = 0.0
```

**Explicação:** a função compara a cor respondida com a categoria do item por meio de `e_acerto`. O acerto incrementa combo e XP; o erro reinicia o combo e registra o item. Em seguida, emite os sinais de combo e resposta e inicia a fase de feedback. A resposta incorreta só se torna Poluição em outro componente que escuta o sinal.

**Figura A1 —** Registro das respostas da triagem: acertos acumulam combo e XP; erros reiniciam o combo e são registrados; o resultado é enviado aos sistemas conectados e a fase de feedback é iniciada.

**Limitações:** o fragmento não mostra a interface que recebe a resposta, a implementação de `e_acerto` e `xp_do_acerto`, nem o consumidor do sinal que aplica a penalidade. Não comprova legibilidade, execução gráfica ou aprendizagem.

### A2 — Condições de encerramento da partida

**Arquivo:** `scripts/sistemas/partida.gd`. Os dois fragmentos a seguir pertencem ao mesmo arquivo, mas não são contíguos.

**Fragmento 1 — relógio e vitória (linhas 71–78):**

```gdscript
func _process(delta: float) -> void:
	if not em_andamento:
		return
	tempo_decorrido = minf(tempo_decorrido + delta, duracao)
	_limpar(delta)
	Eventos.tempo_mudou.emit(tempo_decorrido, duracao - tempo_decorrido)
	if tempo_decorrido >= duracao:
		terminar(true)
```

**Fragmento 2 — Poluição, derrota e finalização (linhas 128–145):**

```gdscript
func somar_poluicao(valor: float) -> void:
	if not em_andamento:
		return
	poluicao = minf(poluicao + valor, poluicao_max)
	Eventos.poluicao_mudou.emit(poluicao, poluicao_max)
	if poluicao >= poluicao_max:
		terminar(false)


func terminar(vitoria: bool) -> void:
	if not em_andamento:
		return
	em_andamento = false
	get_tree().paused = false # a tela de resultado nunca pode começar pausada
	Eventos.partida_terminou.emit(vitoria)
	# deferred: trocar de cena no meio de um sinal de física pode apagar nós ainda em uso
	if trocar_cena:
		get_tree().change_scene_to_file.call_deferred(Config.CENAS.RESULTADO)
```

**Explicação:** o relógio encerra a partida por vitória ao alcançar `duracao`. A Poluição é limitada a `poluicao_max`; ao atingir o limite, a partida termina por derrota. `terminar` impede finalização duplicada, emite o resultado e, se configurado, agenda a tela de resultado.

**Figura A2 —** O relógio encerra a partida em vitória ao alcançar a duração configurada; a Poluição no limite encerra em derrota. O sistema emite o resultado e agenda a tela final.

**Limitações:** a duração e o máximo de Poluição vêm de configuração; este recorte não mostra os valores, todas as origens de Poluição, a tela de resultado nem uma partida controlada por pessoa. As simulações automatizadas estão registradas na §14.1 e não substituem validação manual.

### A3 — Acúmulo de XP e progressão de nível

**Arquivo:** `scripts/sistemas/progressao.gd`, linhas 67–94.

```gdscript
func _on_residuo_destruido(_dados: Dictionary, posicao: Vector2, _origem: String, xp_item: int) -> void:
	Eventos.gema_solta.emit(valor_gema(xp_item, combo), posicao)
	if Coleta.rolar(chance_gema_extra, _rng):
		Eventos.gema_solta.emit(valor_gema(xp_item, combo), posicao + CFG_ITENS.PENEIRA_DESLOCAMENTO)


## Itens: relógio (+XP, soma com a loja) e peneira (gema extra).
func _on_itens_mudaram(_stacks: Dictionary, bonus: Dictionary) -> void:
	mult_xp = 1.0 + _xp_loja + float(bonus.get("xp", 0.0))
	chance_gema_extra = float(bonus.get("gema_extra", 0.0))


func _on_combo_mudou(novo: int, _mult: int) -> void:
	combo = novo


func _on_gema_coletada(valor: int) -> void:
	somar_xp(xp_com_bonus(valor, mult_xp))


## O XP só conta quando a gema encosta no jogador (é preciso ir buscar).
func somar_xp(ganho: int) -> void:
	xp += ganho
	while xp >= xp_para_proximo_nivel(nivel):
		xp -= xp_para_proximo_nivel(nivel)
		nivel += 1
		Eventos.nivel_subiu.emit(nivel)
	Eventos.xp_mudou.emit(xp, xp_para_proximo_nivel(nivel), nivel)
```

**Explicação:** a destruição de um resíduo emite uma gema cujo valor usa `valor_gema` e o combo; pode haver uma gema adicional conforme `chance_gema_extra`. A coleta soma XP com o multiplicador aplicável. Ao alcançar o limiar do nível, o sistema incrementa o nível e emite `nivel_subiu`.

**Figura A3 —** O sistema emite gemas de XP após a destruição de resíduos. A coleta dessas gemas acrescenta XP ao jogador e, quando o limiar do nível é alcançado, incrementa o nível e emite o evento correspondente.

**Limitações:** o cálculo de `valor_gema`, o movimento/coleta física das gemas e os sistemas que respondem a `nivel_subiu` estão em outros componentes. O fragmento não comprova equilíbrio da progressão, experiência percebida ou eficácia educativa.

## Anexo B: registro de evidências

As seis imagens abaixo são capturas reais já existentes em `docs/arte/`; não foram editadas nesta etapa. As legendas limitam-se ao conteúdo visual. Algumas capturas mostram explicitamente a janela “Lixo Survivors (DEBUG)”; a versão/build e a correspondência com a build de entrega não foram confirmadas. A captura de resultado apresenta uma sessão de 99 s, portanto não comprova a execução do modo padrão de 300 s. As imagens documentam telas e estados representados, mas não substituem o vídeo de gameplay nem, isoladamente, comprovam funcionamento sem erro, usabilidade ou eficácia educativa.

### Figura B1 — Menu inicial

![Figura B1 — Menu inicial do EcoSurvivors, com os botões Jogar, Loja, Álbum, Instruções, Opções e Sair.](arte/captura_menu.png)

**Legenda — Figura B1:** Menu inicial com as opções de navegação visíveis. Relaciona-se à entrada no jogo e à interface inicial; a captura, por si só, não demonstra as transições dos botões.

### Figura B2 — Gameplay em andamento

![Figura B2 — Arena em gameplay, com jogador, resíduos, elementos do cenário e HUD. O título da janela identifica a execução como DEBUG.](arte/captura_arena.png)

**Legenda — Figura B2:** Partida em andamento na arena, com jogador, resíduos, cenário e indicadores de tempo, nível e Poluição. A janela identifica esta captura como “DEBUG”; ela não comprova a configuração da build de entrega.

### Figura B3 — Triagem antes da resposta

![Figura B3 — Tela de triagem antes da resposta, mostrando o item, seu nome e as seis opções de lixeira.](arte/captura_triagem.png)

**Legenda — Figura B3:** Item apresentado para classificação, com nome e seis opções de lixeira. A imagem representa a etapa de escolha antes da resposta; não demonstra o resultado dessa escolha.

### Figura B4 — Feedback após resposta correta

![Figura B4 — Feedback positivo em item dourado, com indicação de JACKPOT e XP, item e opções de lixeira. A janela identifica a execução como DEBUG.](arte/captura_triagem_feedback_positivo.png)

**Legenda — Figura B4:** Tela de triagem em estado positivo, com indicação “DOURADO!” e “JACKPOT! +50 XP”. O estado demonstra o feedback visual mostrado nessa captura para um item dourado; a janela identifica a execução como “DEBUG”.

### Figura B5 — Feedback após timeout

![Figura B5 — Feedback de tempo esgotado: o jogo informa que Jornal é papel, aponta a lixeira azul e exibe a explicação. A janela identifica a execução como DEBUG.](arte/captura_triagem_feedback_negativo.png)

**Legenda — Figura B5:** Após o tempo esgotado, a tela identifica o item como papel, indica a lixeira azul e apresenta uma explicação. Esta captura demonstra o feedback de timeout, não uma resposta incorreta escolhida pelo jogador; a janela identifica a execução como “DEBUG”.

### Figura B6 — Resultado por derrota

![Figura B6 — Tela de resultado por derrota, com estatísticas de triagem, tempo jogado, recompensas e botões de navegação.](arte/captura_resultado.png)

**Legenda — Figura B6:** Resultado de uma partida encerrada por derrota, com título do desfecho, métricas e recompensas. O registro visual mostra 99 s de jogo; não comprova uma partida padrão de 300 s nem identifica por si só a versão/build.

### Inventário e pendências de evidência

| Estado | Arquivos ou evidência | Relação com a rubrica | Observação |
|---|---|---|---|
| Incorporadas — B1 a B6 | `arte/captura_menu.png`; `arte/captura_arena.png`; `arte/captura_triagem.png`; `arte/captura_triagem_feedback_positivo.png`; `arte/captura_triagem_feedback_negativo.png`; `arte/captura_resultado.png` | Itens 10–13 e 16, conforme o conteúdo visível | Imagens incorporadas e legendadas. Capturas B2, B4 e B5 exibem “DEBUG”; a build de origem não foi confirmada. B6 mostra 99 s. |
| Existentes, mas não selecionadas | `arte/captura_album.png`; `arte/captura_cartas_raridade.png`; `arte/captura_chefe.png`; `arte/captura_chefe2.png`; `arte/captura_combate.png`; `arte/captura_ecoponto.png`; `arte/captura_etapa1.png`; `arte/captura_evolucao.png`; `arte/captura_evolucoes2.png`; `arte/captura_fusao.png`; `arte/captura_habilidades.png`; `arte/captura_loja.png`; `arte/captura_lote2.png`; `arte/captura_mapa_antigo_noite.png`; `arte/captura_mapa_dia.png`; `arte/captura_mapa_final_dia.png`; `arte/captura_mapa_final_noite.png`; `arte/captura_mapa_noite.png`; `arte/captura_mares.png`; `arte/captura_marica.png`; `arte/captura_monstros.png`; `arte/captura_selecao.png`; `arte/captura_triagem2.png` | Mapas, chefes, cartas, loja, álbum, seleção, combate e outros estados de jogo | Inspecionadas visualmente; não selecionadas para estas seis figuras por redundância ou por não acrescentarem cobertura necessária ao conjunto. A build de origem também não foi confirmada. |
| Vídeo de gameplay de 1–3 minutos | Não localizado | Itens 9, 10 e 16 | [PENDENTE — produzir e anexar vídeo contínuo do início ao resultado]. |
| Evidência de execução da versão de entrega seguindo o README | Não localizada como registro de validação | Itens 9, 10 e 12 | [PENDENTE — validar em execução e registrar versão e procedimento]. |
| Teste externo, protocolo e resultados | Não localizado; protocolo da §14 ainda não executado | Itens 8, 11, 12 e 14 | [PENDENTE — realizar teste e registrar resultados reais, sem antecipá-los]. |
| Trechos de código centrais | `docs/GDD.md`, Anexo A (Figuras A1–A3) | Item 16 para implementação textual | Inseridos no Anexo A; não substituem vídeo ou capturas de tela. |
| Grafos de motor visual | Não aplicável à implementação textual em GDScript, conforme documentação atual | Item 16 | Confirmar com os integrantes se a build final não utiliza grafos visuais: [PENDENTE — confirmar com os integrantes]. |

O Anexo B agora contém seis capturas reais selecionadas, incorporadas e legendadas. Permanecem pendentes a confirmação da versão/build de origem, especialmente para as capturas marcadas “DEBUG”, e as evidências externas listadas acima. As imagens não foram criadas nem editadas nesta revisão.
