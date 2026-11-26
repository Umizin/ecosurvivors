# Lixo Survivors: Game Design Document

> **Disciplina:** Desenvolvimento de Jogos Digitais · Prof. Tiago Ruiz de Castro
> **Instituição:** Univassouras Maricá · Engenharia de Software, 7º período · Avaliação P2 (Desafio P2)
> **Tema:** 03 · Meio ambiente e cidade limpa
> **Versão do documento:** 0.1 (2026-11-19) · Seções 1 a 3 completas, demais em rascunho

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

- **Idade:** 14 a 24 anos.
- **Perfil:** estudantes do ensino médio e da universidade que frequentam a orla e as lagoas de Maricá.
- **Contexto de uso:** sessões curtas, no laboratório da faculdade, em sala de aula ou em casa. Uma partida dura 5 minutos.
- **Por que esse público:** é o grupo que mais circula na orla em lazer, que mais consome itens embalados (lanche, bebida) nesse ambiente e que tem mais contato com jogos digitais.

### 2.2 Público secundário

- Moradores e frequentadores da orla acima de 24 anos.
- Professores e educadores ambientais que queiram usar o jogo como atividade curta em sala.

### 2.3 Familiaridade com jogos

- O público principal joga principalmente **jogos casuais e de celular**: partidas curtas, controle simples, recompensa frequente.
- O jogo **não exige experiência** com o gênero survivors-like. O ataque é automático. O jogador só precisa **andar** e **escolher a cor**.
- A tela de instruções basta para começar a jogar sem ajuda do grupo.

### 2.4 Dispositivo e controle

- **Dispositivo:** PC com Windows do laboratório da faculdade (executável `.exe` exportado).
- **Controle:** teclado. Movimento com WASD ou setas. Troca de cor com as teclas `1` a `6` ou `Q`/`E`.
- Não há suporte a celular nem a controle neste escopo (ver §15).

### 2.5 Por que o estilo cartoon colorido serve a esse público

- **Atrai em vez de afastar.** O visual fofo, saturado e cheio de efeitos se afasta da imagem de "jogo educativo sem graça", que o público jovem tende a rejeitar.
- **Recompensa frequente, ligada ao acerto.** Confete, combo e level-up reproduzem o ritmo dos jogos casuais que esse público já conhece. Toda recompensa vem de separar certo (detalhes éticos na §8).
- **A cor continua informando.** O cenário fica em tons pastel e as lixeiras usam as cores mais fortes da tela. Cada cor também tem um ícone, para jogadores com daltonismo.
- **O objeto continua reconhecível.** Os resíduos ganham carinha, mas mantêm a forma do item real. Se o jogador acertar pela "cor do bichinho" e não pelo material, o aprendizado se perde (risco tratado na §15).

---

## 3. Objetivo de impacto

### 3.1 Resultado observável

> **Ao longo da partida e entre partidas, o jogador erra menos a cor da lixeira e reconhece o material mais rápido, inclusive nos itens ambíguos.**

Isso é observável de duas formas:
1. **Dentro do jogo:** os números registrados pela Telemetria (abaixo).
2. **Fora do jogo:** o teste de fotos da §1.5, aplicado antes e depois de jogar.

### 3.2 Métricas

| Métrica | Definição | Como é coletada | Passo do teste (§14) |
|---|---|---|---|
| **Erros por minuto** | Coletas com a cor errada, agrupadas por minuto de partida (minuto 1 a 5). | Autoload `Telemetria` registra cada coleta errada com o tempo da partida. | Passo 3: comparar 1º e 5º minuto de cada partida. |
| **Tempo de reconhecimento** | Tempo, em segundos, entre o item entrar na tela e ser coletado com a cor certa. Média por material. | `Telemetria` guarda o instante em que o item aparece e o instante da coleta correta. | Passo 3: comparar a média do início e do fim da partida. |
| **Matriz de confusão** | Tabela material real × cor usada (ex.: "isopor → azul: 7 vezes"). | `Telemetria` soma cada coleta no par (material, cor usada). | Passo 4: comparar os erros em itens ambíguos na 1ª e na 2ª partida. |
| **Itens que escaparam** | Itens que chegaram à areia ou à água sem coleta, por material. | `Telemetria` registra o evento de item escapado. | Passo 3: indica se o jogador está evitando itens que não reconhece. |
| **Combo máximo** | Maior sequência de acertos seguidos sem erro na partida. | `Telemetria` guarda o maior valor do contador de combo. | Passo 3: mostra consistência, não só velocidade. |

**Coleta e armazenamento:**
- Tudo é registrado pelo autoload `Telemetria` durante a partida.
- No fim, a tela de Resultado mostra os números e exporta um arquivo **JSON em `user://`** (pasta de dados do usuário do Godot no Windows).
- O JSON não guarda nome nem dado pessoal. Cada partida recebe um identificador anônimo (detalhes de privacidade na §8).
- O grupo copia os JSONs das sessões de teste para `docs/testes/` e consolida os resultados na §14.

### 3.3 Hipóteses de mudança

As metas abaixo são **hipóteses a testar**, não resultados. A confirmação (ou não) entra na §14 com os dados reais.

| # | Hipótese | Como verificar | Meta proposta |
|---|---|---|---|
| H1 | **Dentro da partida**, o jogador erra menos no fim do que no início. | Erros/min do 1º minuto × erros/min do 5º minuto, na mesma partida. | Erros/min do 5º minuto menores que os do 1º, apesar de a pressão ser maior no fim. ⚠️ PENDENTE: o grupo definir o percentual de queda esperado. |
| H2 | **Entre partidas**, o jogador erra menos nos itens ambíguos. | Matriz de confusão: erros em itens ambíguos na 1ª × na 2ª partida. | Menos erros em itens ambíguos na 2ª partida. ⚠️ PENDENTE: percentual de queda esperado. |
| H3 | O jogador **reconhece mais rápido**. | Tempo médio de reconhecimento na 1ª × na 2ª partida, por material. | Tempo médio menor na 2ª partida. |
| H4 | **O aprendizado sai do jogo.** | Teste de fotos (§1.5) antes de jogar × depois de 2 partidas, com os mesmos participantes. | Mais acertos no teste depois de jogar, principalmente nos itens ambíguos. |

**Observação sobre H1:** a pressão do jogo aumenta a cada minuto (§7), e os itens ambíguos só entram no último minuto. Por isso a comparação justa de H1 usa os materiais que aparecem nos dois momentos (papel e plástico). A análise separa esses materiais na matriz de confusão.

**Limite honesto:** com 10 a 15 participantes, o teste mostra uma tendência, não uma prova estatística. Isso será declarado na §15.

---

## 4. Conceito do jogo

🚧 Rascunho, a detalhar.
Pitch: survivors-like de triagem na orla de Maricá. O jato de coleta dispara sozinho; o jogador escolhe a cor certa para cada resíduo antes que ele polua a areia e a água.
Gênero inspirado em *bullet heaven* (horda crescente, ataque automático, melhorias por nível), sem copiar nome, arte, som ou fase de outro jogo. Motor Godot 4, escolhido pelo "juice" visual com pouco código (ver §12).

## 5. MDA

🚧 Rascunho, a detalhar.

| Mecânica | Dinâmica | Estética | O que ensina |
|---|---|---|---|
| Jato com cor ativa (6 cores) | Trocar de cor rápido conforme o item que se aproxima | Desafio, tensão | Associar material → cor sob pressão |
| Contaminação ao errar, com explicação | Evitar chutar; prestar atenção no material | Desafio | Por que o item vai em outra cor |
| Combo de acertos | Buscar sequências sem erro | Sensação de domínio, prazer | Consistência na classificação |

⚠️ PENDENTE: completar com XP/nível, barra de Poluição e melhorias.

## 6. Regras e jogabilidade

🚧 Rascunho, a detalhar.
Ciclo: andar (WASD/setas) → jato automático no item mais próximo → cor certa vira XP, cor errada contamina (mancha que deixa lento, zera o combo e mostra o motivo) → item não coletado sobe a barra de Poluição.
Vitória: sobreviver 5 minutos. Derrota: Poluição em 100%.
⚠️ PENDENTE: números de dano, lentidão, XP por item, Poluição por item escapado (definidos com o `balanceamento`).

## 7. Progressão e dificuldade

🚧 Rascunho, a detalhar.
Materiais entram um por minuto: 0–1 papel e plástico; 1–2 + metal; 2–3 + vidro (velocidade +10%); 3–4 + orgânico (ondas em "maré"); 4–5 + itens ambíguos e rejeito (pico final).
⚠️ PENDENTE: densidade de itens por minuto e parâmetros das ondas.

## 8. Motivação e ética

🚧 Rascunho, a detalhar.
Recompensas (confete, combo, level-up, medalhas) vêm só do acerto. Sem loot box, sem compra, sem "volte amanhã", sem sessão infinita: a partida tem 5 minutos e acaba.
O erro ensina (material real + cor certa + motivo curto) em vez de punir ou culpar. Sem estereótipo sobre quem suja a praia. Telemetria anônima e local.

## 9. Mundo e personagens

🚧 Rascunho, a detalhar.
Cenário: orla de Maricá, câmera top-down, areia e água. Resíduos são "bichinhos" com carinha, mas reconhecíveis como o objeto real.
⚠️ PENDENTE: protagonista (nome e visual) e catálogo de cerca de 25 itens (`docs/catalogo-residuos.md`, pelo `especialista-residuos`).

## 10. Level design

⚠️ PENDENTE: mapa da arena (1 fase de 5 minutos na orla), pontos de spawn e zonas de areia e água.

## 11. Arte, interface e áudio

🚧 Rascunho, a detalhar.
Cartoon de contorno grosso; cenário pastel e lixeiras nas cores mais fortes da tela; ícone por cor para daltônicos. Sons curtos de acerto ("plim" que sobe de tom no combo) e de erro.
Assets Kenney (CC0), jsfxr (CC0) e próprios. ⚠️ PENDENTE: HUD detalhado e tabela de origem dos assets (ver `CREDITOS.md`).

## 12. Arquitetura técnica

🚧 Rascunho, a detalhar.
Godot 4 (GDScript); testes com GUT; autoload `Telemetria` exportando JSON em `user://`; números do jogo em `scripts/config/`.
⚠️ PENDENTE: diagrama de módulos, eventos e passo a passo para executar.

## 13. Rastreabilidade

Tabela preenchida pelo `auditor-rastreabilidade` conforme a implementação.

| Regra | Seção | Onde está no código | Situação |
|---|---|---|---|

## 14. Testes e validação

⚠️ PENDENTE: roteiro com pessoas de fora do grupo. Esboço dos passos citados na §3: (1) teste de fotos antes; (2) explicação mínima e tela de instruções; (3) 1ª partida com coleta do JSON; (4) 2ª partida com coleta do JSON; (5) teste de fotos depois.

## 15. Riscos e limitações

🚧 Rascunho, a detalhar.
Riscos: fofo demais esconder o material; efeitos poluírem a tela; regra local de coleta diferente da CONAMA; itens ambíguos dependentes de limpeza; virar só jogo de reflexo. Limitação: amostra pequena no teste (tendência, não prova).
Fora do escopo: multiplayer, mobile, save na nuvem, ranking online.

## 16. Equipe, IA e créditos

⚠️ PENDENTE: papéis dos integrantes, tabela de assets e seção de uso de IA. O uso de IA (agents do Claude Code) é registrado arquivo a arquivo em `docs/registro-ia.md` e resumido em `CREDITOS.md`.

---

## Anexo A: checklist da rubrica (16 itens, 0,5 cada)

| Item | Critério (texto oficial, slide 14) | Onde | Situação |
|---|---|---|---|
| 01 | Problema com dono, situação e evidência | §1, §2 | Parcial (falta coletar a evidência) |
| 02 | Objetivo de impacto observável e hipótese de mudança | §3 | Completo no documento; aguarda teste |
| 03 | Mecânica central ligada ao problema, MDA coerente | §4, §5 | Rascunho |
| 04 | Regras com números, ciclo central e controles | §6 | Rascunho |
| 05 | Progressão, motivação e decisões éticas | §7, §8 | Rascunho |
| 06 | Mundo, fases, arte e áudio, com origem dos assets | §9, §10, §11 | Rascunho |
| 07 | Arquitetura técnica e passo a passo para executar | §12 + README | Rascunho |
| 08 | Testes com alguém de fora, métricas, riscos e créditos | §14, §15, §16 | Pendente |
| 09 | Executa seguindo o README, sem erro | jogo + README | Pendente |
| 10 | Ciclo completo: começa, tem objetivo e termina | jogo | Pendente |
| 11 | Mecânica central implementada e atacando o problema | jogo · coleta.gd | Pendente |
| 12 | Retorno ao jogador, tela inicial e instruções | jogo | Pendente |
| 13 | Dificuldade crescente implementada | jogo · scripts/config/ondas.gd | Pendente |
| 14 | Rastreabilidade confere: a seção 13 bate com o código | §13 + código | Pendente |
| 15 | Código organizado: responsabilidades, nomes, parâmetros | código | Pendente |
| 16 | Evidências: vídeo e, em motor visual, prints dos grafos | vídeo de 1 a 3 min | Pendente |

Cada item: atende (0,5), atende em parte (0,25) ou não atende (0). Total: 8,0.
