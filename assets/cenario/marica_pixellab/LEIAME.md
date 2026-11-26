# Cenário de Maricá (PixelLab, Lote 5, 2026-11-25)

Substitui os objetos feitos por script em `assets/cenario/marica/`. Todos com fundo transparente, 1 direção, câmera low top-down. **Pé (âncora)** = ponto do sprite que encosta no chão, em pixels a partir do canto superior esquerdo: use como `offset` do Sprite2D (`offset = -pé`, com `centered = false`) e para ordenar por Y.

| Arquivo | Tamanho | Pé (x, y) | Ferramenta / nota |
|---|---|---|---|
| `amendoeira.png` | 112×128 | (61, 121) | `create_map_object`; copa larga |
| `coqueiro.png` | 96×128 | (47, 119) | `create_map_object` |
| `poste.png` | 48×128 | (22, 122) | `create_map_object` + azul escurecido por script |
| `poste_aceso.png` | 48×128 | (22, 122) | mesma imagem + luminária amarela e halo (script). Trocar a textura à noite / em evento |
| `rede_volei.png` | 128×64 | (64, 51) | `create_map_object`; malha redesenhada por script. Postes em x≈19–24 e 105–110 |
| `quadra_volei_linhas.png` | 88×136 | (overlay de chão) | script; colocar ~44 px acima/abaixo do pé da rede |
| `banco.png` | 64×48 | (32, 38) | `create_map_object` |
| `lixeira_orla.png` | 32×48 | (16, 43) | `create_map_object`; verde-escura, sem símbolo (não confunde com as 6 lixeiras do jogo) |
| `bicicletario.png` | 64×40 | (32, 31) | `create_map_object` |
| `quiosque.png` | 96×96 | (48, 71) | `create_map_object`; sem texto/logo |
| `barco_pesca.png` | 96×48 | (47, 43) | `create_map_object`; já tem a marola embaixo (vai NA lagoa) |
| `arbusto_1.png` | 48×40 | (24, 33) | `create_map_object` (moita com flor rosa) |
| `arbusto_2.png` | 56×40 | (28, 34) | `create_map_object` (restinga com flor amarela) |
| `pedras_lagoa.png` | 56×40 | (23, 30) | `create_map_object`; com mancha de água/alga, para a beira |
| `letreiro_marica_3d.png` | 518×163 | (259, 140) | **script** (a IA escreveu "marai ctà"; tentativa em `brutos/`). Letras brancas 3D soltas, lateral cinza, sombra no chão; face da letra com 96 px (~2× o gari), com topo e acento ~3×. Sem brasão/logo |
| `marica_piso.png` | 235×50 | (overlay de chão) | script; "MARICÁ" pintado no calçadão |
| `decalques/tufo_grama.png` | 32×32 | (16, 25) | `create_map_object` |

`brutos/` (com `.gdignore`): primeiras tentativas e versões antes do ajuste por script, só para documentação. Tiles do chão: `tiles/LEIAME.md`.

## Outras pastas do lote

- `assets/mapa/pixellab/`: `ecoponto_fechado.png`, `ecoponto_aberto.png` (48×48, pé (24, 44); a tampa aberta encosta na borda de cima), `ecoponto_abrindo_frames.png` (tira 6×48×48), `bueiro_entupido_frames.png` (tira 4×48×48, pé (24, 39)), `bueiro_consertado.png` (48×48, mesma grade do entupido), `tampinha_frames.png` e `gema_xp_frames.png` (tiras 4×16×16), `moeda.png` (16×16).
- `assets/npc/pixellab/`: `ciclista_bike_leste_frames.png` (tira 4×43×62, pé ≈ (21, 60)) e `ciclista_bike2_leste_frames.png` (tira 4×54×65, pé ≈ (27, 63)); indo para a direita; para a esquerda, `flip_h`. Bicicleta pública vermelha sem logo nem texto.
