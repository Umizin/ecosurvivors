# Tiles do chão da orla (PixelLab, Lote 5, 2026-11-25)

Gerados com `create_topdown_tileset` (modo standard, tiles de **32×32**, 1 geração cada). Cada par de terrenos é um **tileset Wang de cantos** com 16 tiles numa folha 128×128 (4×4). Os pares são encadeados (o terreno de cima de um par é o de baixo do próximo, reaproveitando o mesmo tile-base), então as emendas entre pares batem.

Ordem da orla, de cima (lagoa) para baixo (rua):

| Arquivo | lower (0) | upper (1) | Observação |
|---|---|---|---|
| `lagoa_areia_molhada.png` | lagoa (água verde-azulada) | areia molhada | lagoa: `walkable=false` no metadata |
| `areia_molhada_areia_seca.png` | areia molhada | areia seca clara | borda arredondada e irregular |
| `areia_calcadao.png` | areia seca | calçadão de cimento claro | borda reta (`square`) |
| `calcadao_ciclovia.png` (+ `_cor.png`) | calçadão | ciclovia | **use o `_cor`**: vermelho-tijolo (o bruto saiu vinho) |
| `ciclovia_grama.png` (+ `_cor.png`) | ciclovia | grama | **use o `_cor`** (tijolo + grama menos limão) |
| `asfalto_grama.png` (+ `_cor.png`) | asfalto | grama | **use o `_cor`** (mesma grama recolorida) |
| `asfalto_calcadao.png` | asfalto | calçadão | meio-fio entre rua e calçada |

Cada `.png` vem com o `.json` bruto da API (ids, descrições, `base_tile_ids`, e por tile: `corners`, `pattern_4x4`, `bounding_box`). Os `_cor.png` saem de `docs/arte/scripts_lote5/pos_lote5.py` (só troca matiz/brilho; mesma geometria, então o `.json` do bruto vale para eles).

## Como encaixar (Wang de cantos)

Pense no mapa como uma grade de **vértices**: cada vértice tem um terreno. Cada célula 32×32 olha os seus 4 cantos (NW, NE, SW, SE). Num par (lower, upper):

```
indice = 8*NW + 4*NE + 2*SW + 1*SE      (1 = canto é o terreno "upper", 0 = "lower")
```

Posição do tile na folha (coluna, linha), **igual nas 7 folhas** (conferido nos `.json`):

```
linha 0:  13  10   4  12
linha 1:   6   8   0   1
linha 2:  11   3   2   5
linha 3:  15  14   9   7
```

- índice 0 = célula toda "lower" (coluna 2, linha 1); índice 15 = toda "upper" (coluna 0, linha 3).
- Região no atlas: `Rect2(coluna*32, linha*32, 32, 32)` (é o `bounding_box` do `.json`).
- Uma célula só pode misturar **2 terrenos vizinhos na cadeia**. Se a faixa de areia molhada for fina demais e uma célula pegar lagoa + molhada + seca, não há tile. Regra prática: entre duas fronteiras, deixe pelo menos 2 linhas de vértices.
- Célula com um terreno só: use o índice 0 ou 15 de qualquer folha que tenha esse terreno.

No Godot 4 dá para montar como TileSet com **Terrain Set no modo "Match Corners"** (um terrain por material) ou escolher o tile por código com a fórmula acima. Exemplo pronto em Python: `docs/arte/scripts_lote5/prancha_lote5.py` (`montar_chao`).

## Overlays (transparentes, por cima do chão)

| Arquivo | Tamanho | Uso |
|---|---|---|
| `ciclovia_faixa_h.png` / `ciclovia_faixa_v.png` | 32×32 | Faixa amarela tracejada central da ciclovia (período de 16 px, emenda com qualquer vizinho). Horizontal: traço em y=15..17 |
| `../quadra_volei_linhas.png` | 88×136 | Fita azul da quadra; a rede (`rede_volei.png`) cruza no meio (y≈68) |
| `../marica_piso.png` | 235×50 | "MARICÁ" pintado no chão do calçadão (vermelho/amarelo com borda branca, tinta gasta); só o nome, sem brasão |
| `../decalques/tufo_grama.png` | 32×32 | Tufo de grama com florzinhas para quebrar a repetição da grama |

## Variação

O modo standard gera **um** tile-base por terreno. Para quebrar a repetição sem gastar geração: espalhar `decalques/tufo_grama.png`, as pedras e as folhas; e, em areia/água/grama/asfalto (texturas sem direção), sortear `flip_h`/`flip_v` do tile cheio por célula (a emenda fica quase invisível nessas texturas; NÃO fazer no calçadão, que tem juntas de placa).
