---
paths:
  - "scripts/**"
  - "cenas/**"
  - "tests/**"
---

# Regra: organização do código (item 15 da rubrica)

- **Sem números mágicos.** Velocidade, tempo, dano, XP, probabilidades, efeitos de juice: tudo em `scripts/config/*.gd`. Nada de valor de regra digitado só no Inspector: se aparece no Inspector, vem de uma constante.
- **Uma responsabilidade por script.** A cena compõe; a entidade guarda estado e animação; o sistema aplica a regra. A regra da triagem (acerto, erro, cartas, poluição) mora em `scripts/sistemas/triagem.gd`, não espalhada em várias cenas.
- **Dados fora do código.** Os resíduos vêm de `dados/residuos.json`; nenhum item é escrito direto numa cena.
- **Nomes em português sem acento**, no estilo GDScript: `snake_case` para variáveis e funções (`cor_ativa`, `registrar_erro()`), `PascalCase` para classes e cenas (`Residuo`), `UPPER_CASE` para constantes (`TEMPO_FASE_SEG`).
- **Tipagem estática** sempre que possível (`var velocidade: float`): pega erros cedo e ajuda o grupo a ler o código.
- **Telemetria por sinais.** Os sistemas emitem sinais no autoload `Eventos` (`residuo_destruido`, `triagem_resposta`, `residuo_escapou`); só `Telemetria` grava. Isso mantém as métricas confiáveis.
- **Sem caminhos frágeis.** Use `@onready var x = $Filho` ou `@export`; nunca `get_node("../../..")`.
- **Regras críticas com teste** (GUT, Godot Unit Test): sorteio e resultado da triagem, taxa de acerto por minuto, curva de ondas, catálogo de resíduos válido.
- Funções com até cerca de 40 linhas; acima disso, quebrar.
