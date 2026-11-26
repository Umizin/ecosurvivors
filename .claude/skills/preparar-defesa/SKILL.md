---
name: preparar-defesa
description: Gera material de estudo para que todo integrante do grupo saiba explicar qualquer parte do projeto (regra da P2). Use depois de cada marco ou quando o usuário pedir "me explica o código", "prepara a apresentação" ou "o que o professor pode perguntar?".
---

# Preparar a defesa do projeto

"Todo mundo precisa saber explicar qualquer parte do projeto." "O que o grupo não consegue explicar não conta." (slides 2 e 9)

## Gerar `docs/defesa/<marco>.md` com:

1. **Mapa em 1 parágrafo:** o que mudou neste marco e por quê.
2. **Tour pelo código:** para cada arquivo novo ou alterado, 2–3 frases: responsabilidade, de quem recebe dados, para quem emite eventos.
3. **Fluxo de um acerto e de um erro:** passo a passo desde a tecla até a tela, citando `arquivo · método`.
4. **10 perguntas prováveis do professor**, com respostas curtas. Misturar:
   - design ("por que essa mecânica resolve o problema?", "e se trocar o tema?");
   - código ("onde está a regra X?", "como a dificuldade cresce?", "o que acontece se mudar `Y` no config?");
   - processo ("o que foi feito com IA e como vocês revisaram?").
5. **Exercício prático:** uma alteração pequena para cada integrante fazer sozinho (ex.: "mude a contaminação para 3 s e veja o efeito"), provando domínio do código.

## Regras
- Linguagem de estudante de Engenharia de Software, sem jargão desnecessário.
- Não esconder o uso de IA: a resposta certa é "usamos assim e revisamos assim".
