---
name: rastreabilidade
description: Gera e confere a tabela da seção 13 do GDD (regra → seção → onde está no código → situação), comparando os números do GDD com scripts/config/. Use ao final de cada feature e antes da entrega.
---

# Conferir a rastreabilidade GDD × código

## Passo a passo
1. **Extrair regras do GDD:** ler as seções 6, 7 e 9 de `docs/GDD.md`. Cada frase com regra ou número vira uma linha candidata.
2. **Localizar no código:** para cada regra, usar Grep em `scripts/` pelo nome da constante ou pelo evento. Anotar `arquivo.gd · funcao()`.
3. **Conferir valores:** o número do GDD é igual ao de `scripts/config/`? Se divergir, marcar ❌ e citar os dois valores.
4. **Busca reversa:** listar os sistemas em `scripts/sistemas/` e as constantes em `scripts/config/`. Alguma sem regra no GDD? Marcar "⚠️ no código, fora do GDD".
5. **Reescrever a §13** com a tabela:

```markdown
| Regra no GDD | Seção | Onde está no código | Situação |
|---|---|---|---|
| Cor errada contamina e reduz a velocidade em 30% por 2 s | 6 | scripts/sistemas/coleta.gd · aplicar_contaminacao() | Implementado |
| A maré acelera 10% por minuto | 7 | scripts/config/ondas.gd · ACELERACAO_POR_MIN | Implementado |
| Fase 2 na lagoa | 10 | Não implementado | Declarado como limitação (§15) |
```

6. **Relatório ao Produtor:** contagem de ✅ / ❌ / ⚠️ e a lista do que corrigir, com o responsável (GDD → designer-gdd; código → programador-gameplay).

## Regras
- Situação válida: `Implementado`, `Parcial (motivo)`, `Não implementado: declarado como limitação (§15)`.
- Nunca marcar "Implementado" sem ter aberto o arquivo e visto o método.
