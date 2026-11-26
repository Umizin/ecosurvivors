---
name: avaliar-rubrica
description: Simula a correção da P2 pelos 16 itens da checklist (0, 0,25 ou 0,5 cada; total 8,0), com evidência e plano de ação. Use antes de marcos e da entrega final, ou quando o usuário perguntar "quanto tiraríamos?".
---

# Correção simulada: Desafio P2

Para cada item: nota (0 / 0,25 / 0,5), **evidência** (arquivo, seção ou comando) e **o que falta** para 0,5. Na dúvida, a nota menor.

## No GDD (4,0)
| # | Item | Onde olhar |
|---|---|---|
| 01 | Problema com dono, situação e evidência | GDD §1–2; evidência é própria e datada? |
| 02 | Objetivo de impacto observável e hipótese de mudança | §3; a métrica existe na Telemetria? |
| 03 | Mecânica central ligada ao problema, MDA coerente | §4–5; aplicar o teste da troca de tema |
| 04 | Regras com números, ciclo central e controles | §6 |
| 05 | Progressão, motivação e decisões éticas | §7–8 |
| 06 | Mundo, fases, arte e áudio, com origem dos assets | §9–11 + CREDITOS.md |
| 07 | Arquitetura técnica e passo a passo para executar | §12 + README |
| 08 | Testes com alguém de fora, métricas, riscos e créditos | §14–16; participantes reais? |

## No jogo e no código (4,0)
| # | Item | Como verificar |
|---|---|---|
| 09 | Executa seguindo o README, sem erro | rodar o README literalmente |
| 10 | Ciclo completo | jogar até vencer **e** até perder |
| 11 | Mecânica central implementada e atacando o problema | `scripts/sistemas/coleta.gd` + jogar |
| 12 | Retorno ao jogador, tela inicial e instruções | acerto/erro com imagem+som+texto; jogador novo começa sozinho? |
| 13 | Dificuldade crescente implementada | `scripts/config/ondas.gd` + observar o minuto 4 vs. o minuto 1 |
| 14 | Rastreabilidade confere | rodar a skill `rastreabilidade` |
| 15 | Código organizado | `.claude/rules/codigo.md`; números mágicos? módulos gigantes? |
| 16 | Evidências: vídeo | o vídeo existe? 1–3 min? mostra do início ao fim? |

## Também conferir (derrubam nota, slide 15)
Jogo sem problema · problema vago · quiz com cenário · GDD ≠ código · escopo maior que o prazo · material sem origem.

## Formato da saída
Tabela com os 16 itens + total + **top 3 ações de maior ganho por esforço**.
