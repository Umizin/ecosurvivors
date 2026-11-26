# Regra: jogo sério antes de jogo divertido

Vale para qualquer decisão de design, conteúdo ou código de gameplay.

## Teste obrigatório antes de aceitar uma mecânica nova

Responder por escrito (no GDD ou na descrição da tarefa):

1. **Que parte do problema isso treina?** Reconhecer o material, decidir a cor ou decidir rápido.
2. **Teste da troca de tema:** se trocássemos "resíduos" por "frutas", a mecânica continuaria igual? Se **sim**, ela é enfeite: rejeitar ou religar ao problema.
3. **Jogar bem exige fazer a coisa certa?** O caminho ótimo do jogo precisa coincidir com o descarte correto. Nenhuma estratégia pode vencer ignorando a classificação: a triagem relâmpago precisa pesar na sobrevivência (cartas + Poluição). Um upgrade que pula ou resolve a triagem sozinho quebra o jogo sério.
4. **Que métrica mostra o efeito?** Se não muda nenhuma métrica da Telemetria, explicar por que existe.

## Proibido

- Telas de pergunta e resposta como mecânica central (quiz com cenário).
- Texto de "conscientização" genérico ("recicle!", "salve o planeta") no lugar de feedback específico.
- Feedback de erro que só diz "errado". Todo erro mostra **material real + cor certa + motivo curto**.
- Upgrades que pulam ou resolvem a triagem pelo jogador.

## Permitido e incentivado

- Melhorias que aumentam a pressão ou a recompensa *da decisão certa* (ex.: combo de acertos seguidos).
- Introduzir materiais aos poucos (canal de fluxo).
- Itens ambíguos no fim da curva, com explicação no erro.
