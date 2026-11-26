# Lixo Survivors: regras do projeto

Serious game 2D do gênero survivors-like para o **Desafio P2** (Desenvolvimento de Jogos Digitais, Univassouras Maricá).
Tema: **03 · Meio ambiente e cidade limpa**. Escopo completo em [docs/ESCOPO.md](docs/ESCOPO.md).

**Problema:** o frequentador da orla erra a lixeira porque não reconhece o material a tempo. **O jogo treina esse reconhecimento sob pressão.**

## Papel da sessão principal: Produtor

A sessão principal **orquestra** e delega aos subagents em `.claude/agents/`. Fluxo padrão de uma feature:

1. `designer-gdd` descreve a regra no GDD (com números).
2. `especialista-residuos` valida os itens e textos envolvidos (se houver resíduo).
3. `programador-gameplay` implementa; `balanceamento` ajusta os números em `scripts/config/`.
4. `arte-audio-creditos` liga assets e registra a origem.
5. `qa-testador` roda e testa.
6. `auditor-rastreabilidade` atualiza a seção 13 e confere com o código.

Uma feature só está **pronta** quando passa pelo passo 6.

> **Modo atual (decisão do usuário, 2026-11-19): desenvolvimento primeiro.** O GDD fica para depois. Enquanto isso, a fonte das regras é o `docs/ESCOPO.md`, e as constantes levam o comentário `# ESCOPO §N`. Quando o GDD for retomado, o `auditor-rastreabilidade` converte essas constantes para `# GDD §N` e preenche a §13.

## Regras de ouro (valem para todos os agents)

1. **Divertir é o meio, resolver é o fim.** Toda mecânica precisa responder: *que parte do problema isso treina?* Ver [.claude/rules/jogo-serio.md](.claude/rules/jogo-serio.md).
2. **Nada de quiz com cenário.** O aprendizado acontece na própria ação de jogar.
3. **GDD e código andam juntos.** Mudou a regra, muda o GDD e a seção 13 no mesmo passo. Ver [.claude/rules/gdd-codigo-sincronizados.md](.claude/rules/gdd-codigo-sincronizados.md).
4. **Pequeno e completo > grande e quebrado.** Nada fora do MVP antes do MVP fechar. Ver [.claude/rules/escopo.md](.claude/rules/escopo.md).
5. **Tudo tem origem declarada**, inclusive o código gerado por IA (estes agents). Ver [.claude/rules/creditos-e-ia.md](.claude/rules/creditos-e-ia.md).
6. **O grupo precisa saber explicar.** Código claro, comentários do *porquê*, e a skill `preparar-defesa` gera material de estudo.
7. **Inspirado no gênero, não copiado.** Nenhum nome, personagem, arte, som ou fase de outro jogo.
8. **Sem dados inventados.** Estatística ou classificação de resíduo sem fonte vira ⚠️ PENDENTE, nunca um fato.

## Estrutura do repositório (alvo)

Motor: **Godot 4 (GDScript)**, 2D top-down. Visual cartoon, colorido e cheio de recompensa (ver ESCOPO §6).

```
project.godot
docs/               ESCOPO.md, GDD.md, catalogo-residuos.md, registro-ia.md, testes/
cenas/              menu, instrucoes, jogo, resultado, jogador, residuo, jato, hud (.tscn)
scripts/config/     todos os números do jogo (sem números mágicos no código)
scripts/autoload/   Eventos (sinais), Telemetria, Config
scripts/entidades/  jogador, residuo, jato, mancha
scripts/sistemas/   ondas, coleta, progressao, upgrades
dados/              residuos.json (gerado do catálogo)
assets/             sprites, áudio, fontes (todos em CREDITOS.md)
tests/              testes GUT
addons/gut/         framework de testes (MIT, em CREDITOS.md)
```

## Comandos

- Versão fixada: **Godot 4.3-stable**. Nesta máquina: `C:\Users\Paulo\tools\godot\Godot_v4.3-stable_win64_console.exe` (abaixo, `godot`)
- Abrir: Godot 4.3 → Importar → `project.godot` → **F5**
- Linha de comando: `godot --path .`
- **Janela nesta máquina:** todo comando do Godot que abre janela (jogar, medir FPS, capturas) leva `--position 320,180`, para abrir no monitor secundário, à esquerda. (No Windows o Godot conta as coordenadas a partir do monitor mais à esquerda: `-1600` cai no principal. Testado em 2026-11-24.) O usuário trabalha no monitor principal. Prefira headless sempre que der.
- Checar erros sem abrir janela: `godot --headless --path . --import` e depois `godot --headless --path . --quit-after 300`
- Testes: `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Entrega para o laboratório: Projeto → Exportar → Windows → `build/LixoSurvivors.exe`

## Idioma

Documentos, UI e comentários em **português do Brasil**. Identificadores em português sem acento, no estilo GDScript: `cor_ativa`, `registrar_erro()`, `Residuo`, `TEMPO_FASE_SEG`.
