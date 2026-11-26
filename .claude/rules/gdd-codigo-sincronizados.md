# Regra: o que o GDD promete, o código cumpre

A correção abre GDD e código lado a lado (item 14 da rubrica).

1. **Toda regra com número no GDD** (dano, tempo, velocidade, %) tem uma constante correspondente em `scripts/config/`, com o **mesmo valor**.
2. **Toda regra nova ou alterada** gera, no mesmo passo:
   - atualização da seção correspondente em `docs/GDD.md`;
   - uma linha na tabela da seção 13: `Regra | Seção | arquivo.gd · funcao() | Situação`.
3. **Situação** só pode ser: `Implementado`, `Parcial (motivo)` ou `Não implementado: declarado como limitação`.
4. **Está no jogo e não está no GDD?** Atualizar o GDD. O documento descreve o jogo entregue, não o sonhado.
5. **Prometeu e não entregou?** Mover para a seção 15 (Riscos e limitações) com honestidade. Isso custa menos nota do que esconder.
6. Constantes de `config/` levam um comentário com a seção do GDD: `# GDD §7: a maré acelera 10% por minuto`.
