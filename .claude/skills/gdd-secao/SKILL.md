---
name: gdd-secao
description: Formato e checklist para escrever ou revisar qualquer uma das 16 seções do GDD do Desafio P2. Use ao criar docs/GDD.md, ao preencher uma seção ou ao revisar se uma seção atende ao item da rubrica.
---

# Escrever uma seção do GDD

O GDD fica em `docs/GDD.md` e segue o modelo da aula, na ordem. Seção que não se aplica: escrever "Não se aplica" + justificativa em **uma frase**.

## Seções, conteúdo mínimo e item da rubrica

| § | Seção | Tem que conter | Rubrica |
|---|---|---|---|
| 1 | O problema | quem, situação, o que não consegue fazer, **evidência** (própria, com data) | 01 |
| 2 | Público-alvo | idade, contexto, familiaridade com jogos, dispositivo | 01 |
| 3 | Objetivo de impacto | resultado **observável**, métrica, **hipótese de mudança** | 02 |
| 4 | Conceito do jogo | pitch de 2 frases, gênero, por que esse estilo/motor serve ao problema | 03 |
| 5 | MDA | tabela Mecânica → Dinâmica → Estética, com a coluna "o que ensina" | 03 |
| 6 | Regras e jogabilidade | regras **com números**, ciclo central, controles, vitória/derrota | 04 |
| 7 | Progressão e dificuldade | curva por minuto/onda, canal de fluxo, parâmetros | 05 |
| 8 | Motivação e ética | por que continuar jogando; decisões éticas (sem culpar, sem estereótipo, privacidade da telemetria) | 05 |
| 9 | Mundo e personagens | cenário (orla de Maricá), protagonista, catálogo de resíduos | 06 |
| 10 | Level design | mapa da arena, spawns, zonas de areia/água | 06 |
| 11 | Arte, interface e áudio | estilo, HUD, acessibilidade de cor, sons, **origem dos assets** | 06 |
| 12 | Arquitetura técnica | motor, diagrama de módulos, eventos, **passo a passo para executar** | 07 |
| 13 | Rastreabilidade | tabela regra → seção → `arquivo · método` → situação | 14 |
| 14 | Testes e validação | pessoas de fora, roteiro, métricas antes/depois | 08 |
| 15 | Riscos e limitações | o que não foi feito, por quê, riscos de conteúdo | 08 |
| 16 | Equipe, IA e créditos | integrantes e papéis, tabela de assets, uso de IA | 08 |

Ao final do GDD: anexo com a **checklist de 16 itens** da rubrica.

## Padrão de escrita
- Frases curtas, voz ativa, português do Brasil.
- Todo número também aparece em `scripts/config/` (ver `.claude/rules/gdd-codigo-sincronizados.md`).
- Nada de estatística sem fonte: use `⚠️ PENDENTE: ...`.
- Descreva o **jogo entregue**, não o sonhado.

## Autochecagem antes de entregar a seção
- [ ] Atende ao conteúdo mínimo da tabela?
- [ ] Algum número novo? Já foi pedida a constante e a linha na §13?
- [ ] O professor entenderia sem conversar com o grupo?
