---
name: novo-item-residuo
description: Procedimento para adicionar ou alterar um item de resíduo no jogo, do catálogo até o sprite e o teste. Use quando alguém pedir "adiciona o item X", "muda a cor do Y" ou ao montar o catálogo inicial.
---

# Adicionar um item de resíduo

## 1. Catálogo (`docs/catalogo-residuos.md`), feito pelo especialista-residuos
Adicionar uma linha:

| id | nome | material | cor | ambiguidade | minuto | texto de erro | fonte |
|---|---|---|---|---|---|---|---|
| `copo_isopor` | Copo de isopor | plástico (EPS) | vermelho | 3 | 4 | "Isopor é um tipo de plástico (EPS), mesmo parecendo espuma." | <link> |

- `cor`: azul, vermelho, verde, amarelo, marrom ou cinza.
- `ambiguidade`: 1 óbvio, 2 exige atenção, 3 enganoso. **Nível 3 exige fonte.**
- `minuto`: o primeiro minuto em que pode aparecer. Precisa ser ≥ o minuto de entrada da cor (ESCOPO §4).
- Texto de erro: no máximo 70 caracteres, com o **motivo** ou a pista, sem repetir a cor (o jogo já mostra "Nome é MATERIAL → lixeira COR" na 1ª linha do balão). Sem bronca.
- Curiosidade do álbum: acrescentar o item em `dados/curiosidades.json` (curiosidade ≤ 140, dica ≤ 70, fonte obrigatória).

## 2. Dados (`dados/residuos.json`)
Espelhar a linha (mesmo `id`), com o campo `sprite` apontando para `assets/residuos/<id>.png`.

## 3. Sprite, feito pelo arte-audio-creditos
- 32×32 px, silhueta reconhecível, sem a cor da lixeira "entregando" a resposta (uma garrafa PET não pode vir pintada de vermelho).
- Linha em `CREDITOS.md`.

## 4. Teste
Em `tests/test_residuos.gd`, o teste de catálogo já valida automaticamente: cor válida, `minuto` coerente, texto ≤ 70 caracteres, fonte presente se ambiguidade = 3. Rodar os testes GUT.

## 5. GDD
Se for o primeiro item de um novo tipo ou nível de ambiguidade, avisar o `designer-gdd` (seção 9).
