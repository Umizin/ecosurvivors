# Catálogo de resíduos (fonte da verdade)

> Mantido pelo `especialista-residuos`. O arquivo `dados/residuos.json` é gerado a partir desta tabela: **mesmo id, mesmos valores**. Mudou aqui, muda lá no mesmo passo.
> Versão inicial do MVP: 2026-11-19. Revisão humana: ⚠️ PENDENTE (integrante).

## Legenda

- **cor** (Resolução CONAMA nº 275/2001): azul = papel/papelão · vermelho = plástico · verde = vidro · amarelo = metal · marrom = orgânico · cinza = rejeito / não reciclável / contaminado.
- **ambiguidade:** 1 = óbvio · 2 = exige atenção · 3 = enganoso (**exige fonte pesquisada**).
- **minuto:** primeiro minuto em que o item pode aparecer (ESCOPO §4): azul e vermelho ≥ 0; amarelo ≥ 1; verde ≥ 2; marrom ≥ 3; cinza e todo item de ambiguidade 3 = 4.
- **texto de erro:** no máximo 70 caracteres, sem bronca. Desde 2026-11-22 traz só o **motivo ou a pista de reconhecimento**, sem repetir a cor: o balão do jogo (`scripts/ui/hud.gd`) já escreve antes "Nome é MATERIAL → lixeira COR" a partir dos campos `nome`, `material` e `cor`.
- **Álbum de resíduos:** curiosidade (≤ 140), dica (≤ 70) e fonte de cada item ficam em `dados/curiosidades.json` (mesmos 26 `id`).
- **fonte no JSON:** o campo `fonte` do JSON leva a URL das fontes principais; nos itens de ambiguidade 1 e 2 pode trazer só uma das siglas listadas aqui.

## Fontes (siglas usadas na tabela)

| Sigla | Fonte | Tipo |
|---|---|---|
| [CONAMA] | Resolução CONAMA nº 275/2001 (código de cores): https://www.legisweb.com.br/legislacao/?id=97507 · cópia em PDF hospedada pela Comlurb: https://comlurb.prefeitura.rio/wp-content/uploads/sites/74/2023/04/RESOLUCAO-No275DE25ABRIL2001.pdf | norma federal |
| [PMSP] | Prefeitura de São Paulo, "Cuide da cidade": lista de recicláveis e rejeitos por material: https://prefeitura.sp.gov.br/web/comunicacao/w/cuide_da_cidade/noticias/276264 | prefeitura |
| [SJC] | Prefeitura de São José dos Campos, Resíduos sólidos: https://sjc.sp.gov.br/servicos/manutencao-da-cidade/simisa/residuos-solidos/ | prefeitura |
| [SEMIL] | SEMIL-SP (Secretaria de Meio Ambiente, Infraestrutura e Logística do Estado de SP), Portal de Educação Ambiental, 12/04/2021: https://semil.sp.gov.br/educacaoambiental/2021/04/12/e-se-nao-for-vidro-papel-metal-ou-lata-conheca-outros-residuos-reciclaveis/ | órgão ambiental estadual |
| [COMIECO] | Comieco (consórcio nacional italiano de recuperação de embalagens de celulose), "Where to throw away receipts": https://www.comieco.org/about-comieco/where-throw-away-receipts/ | associação da indústria (Itália) |
| [CTBA] | Prefeitura de Curitiba, notícia "Associada do Ecocidadão ensina como separar…": https://www.curitiba.pr.gov.br/noticias/associada-do-ecocidadao-ensina-como-separar-corretamente-o-lixo-domestico-para-o-descarte/77065 (página bloqueou leitura automática; conteúdo confirmado só pelo resumo do buscador) | prefeitura |
| [POA] | Prefeitura de Porto Alegre, DMLU, Coleta Seletiva: https://prefeitura.poa.br/dmlu/coleta-seletiva | prefeitura |
| [NOAA] | NOAA Office of Response and Restoration: filtro de cigarro é acetato de celulose, um plástico: https://response.restoration.noaa.gov/node/426 | órgão ambiental (EUA) |
| [SEMIL-VIDRO] | SEMIL-SP, Portal de Educação Ambiental, "Vidro" (12/03/2025): espelhos e vidros de automóveis não são recicláveis com o vidro comum: https://semil.sp.gov.br/educacaoambiental/?p=17278 | órgão ambiental estadual |

## Tabela (itens liberados para o jogo: 26)

| id | nome | material | cor | ambiguidade | minuto | texto de erro | fonte |
|---|---|---|---|---|---|---|---|
| `jornal` | Jornal | papel | azul | 1 | 0 | "Tinta não muda o material: a folha continua sendo papel." | [CONAMA] |
| `caixa_papelao` | Caixa de papelão | papelão | azul | 1 | 0 | "Papelão é só papel em camadas grossas, mesmo sendo duro." | [CONAMA] |
| `panfleto` | Panfleto | papel | azul | 1 | 0 | "Papel de propaganda, mesmo colorido, continua sendo papel." | [CONAMA] |
| `revista` | Revista | papel | azul | 1 | 1 | "Brilho e grampo não mudam nada: as páginas são de papel." | [CONAMA] |
| `garrafa_pet` | Garrafa PET | plástico (PET) | vermelho | 1 | 0 | "PET é um plástico: veja o número 1 no triângulo do fundo." | [CONAMA] |
| `copo_plastico` | Copo plástico | plástico | vermelho | 1 | 0 | "Fino, leve e transparente: copo descartável é feito de plástico." | [CONAMA]; [PMSP] |
| `sacola_plastica` | Sacola plástica | plástico | vermelho | 1 | 0 | "Sacola fina de mercado é um filme de plástico." | [CONAMA]; [PMSP] |
| `canudo` | Canudo | plástico | vermelho | 2 | 1 | "Canudo pequeno também conta: é um tubinho de plástico." | [PMSP] |
| `copo_isopor` | Copo de isopor | plástico (EPS, isopor) | vermelho | 3 | 4 | "Isopor é um tipo de plástico (EPS), mesmo parecendo espuma." | [SEMIL]; [SJC]; [POA] |
| `lata_refri` | Lata de refri | metal (alumínio) | amarelo | 1 | 1 | "Latinha de bebida é feita de alumínio, um metal." | [CONAMA]; [PMSP] |
| `marmita_aluminio` | Marmita alumínio | metal (alumínio) | amarelo | 1 | 1 | "Marmitex limpa de alumínio é metal, mesmo sendo fina." | [PMSP] |
| `tampinha_metal` | Tampinha de metal | metal (aço) | amarelo | 2 | 2 | "Tampinha de metal é de aço: o ímã gruda nela." | [CONAMA] |
| `papel_aluminio` | Papel-alumínio | metal (alumínio) | amarelo | 2 | 2 | "Tem papel no nome, mas é uma folha fina de alumínio." | [PMSP] |
| `garrafa_long_neck` | Garrafa long neck | vidro | verde | 1 | 2 | "Garrafinha long neck é feita de vidro, mesmo sendo pequena." | [CONAMA]; [PMSP] |
| `pote_vidro` | Pote de vidro | vidro | verde | 1 | 2 | "Pote de conserva é de vidro, mesmo com tampa de metal." | [CONAMA]; [PMSP] |
| `frasco_perfume` | Frasco de perfume | vidro | verde | 2 | 3 | "Frasco de perfume é vidro; tire o resto do líquido antes." | [PMSP] |
| `casca_banana` | Casca de banana | orgânico | marrom | 1 | 3 | "Restos de fruta são orgânicos e viram adubo na compostagem." | [CONAMA] |
| `sabugo_milho` | Sabugo de milho | orgânico | marrom | 1 | 3 | "Sabugo é a parte do milho que sobra: resto vegetal." | [CONAMA] |
| `casca_melancia` | Casca de melancia | orgânico | marrom | 1 | 3 | "Casca grossa ainda é resto de fruta, então é orgânica." | [CONAMA] |
| `coco_verde` | Coco verde | orgânico | marrom | 2 | 3 | "Coco é fruto: casca e fibra são orgânicas, mesmo duras." | [CONAMA] |
| `bituca` | Bituca de cigarro | rejeito (filtro de cigarro) | cinza | 3 | 4 | "Parece papel, mas o filtro é plástico sujo de tabaco: rejeito." | [SJC]; [SEMIL]; [CTBA]; [NOAA] |
| `guardanapo_usado` | Guardanapo usado | rejeito (papel sujo) | cinza | 3 | 4 | "Papel sujo de gordura ou comida não vira papel novo." | [SJC] |
| `espelho` | Espelho | rejeito (vidro com camada metálica) | cinza | 3 | 4 | "Atrás do vidro há metal e tinta: não recicla com o vidro." | [SJC]; [SEMIL-VIDRO] |
| `cupom_fiscal` | Cupom fiscal | rejeito (papel térmico) | cinza | 3 | 4 | "Papel térmico leva química sensível ao calor e não recicla." | [PMSP]; [COMIECO] |
| `pacote_salgadinho` | Pacote salgadinho | rejeito (plástico metalizado) | cinza | 3 | 4 | "Brilha como metal, mas é plástico e alumínio grudados." | [PMSP] |
| `fralda_usada` | Fralda usada | rejeito | cinza | 2 | 4 | "Fralda usada mistura gel, plástico e dejetos: não recicla." | [CTBA] |

### Itens bloqueados (⚠️ VERIFICAR, fora do JSON)

| id | nome | cor provável | motivo do bloqueio |
|---|---|---|---|
| `caixa_pizza_engordurada` | Caixa de pizza | ⚠️ VERIFICAR | **Prefeituras divergem.** Curitiba e Jacareí (segundo resumo do buscador; PDFs/páginas não puderam ser lidos) aceitam caixa de pizza com gordura e sem restos de comida como papel reciclável (azul). Porto Alegre [POA] lista só "caixa de pizza sem gordura". Ensinar "cinza" pode estar errado na cidade do jogador; ensinar "azul" também. Liberar só após confirmar a regra da cooperativa/Somar em Maricá. |
| `caixa_longa_vida` | Caixa longa vida | ⚠️ VERIFICAR (azul em [PMSP]) | [PMSP] lista "embalagens longa vida" em **Papéis**, mas a CONAMA 275 não define cor para multicamada e outros programas a recolhem misturada aos plásticos. Cor depende do programa local. |
| `copo_papel_plastificado` | Copo de papel | ⚠️ VERIFICAR | Nenhuma fonte oficial encontrada sobre copo de papel com filme plástico. Não incluir sem fonte. |

## Notas (decisões e divergências)

1. **Base de cores: CONAMA 275/2001, não a prática municipal.** O jogo ensina as 6 cores da norma. Em muitos municípios a coleta real é só "reciclável seco × orgânico/úmido × rejeito". **Maricá:** a busca encontrou o termo de referência da Somar (2024) prevendo coleta seletiva porta a porta e o Decreto municipal nº 194/2025, que, segundo o resumo do buscador, determina a **ampliação progressiva** da coleta seletiva para separar o reciclável seco em frações específicas. O PDF do decreto não pôde ser lido diretamente: ⚠️ PENDENTE confirmar o texto literal e qual separação vale hoje na orla. Links: https://transparencia.marica.rj.gov.br/storage/files/subcategory-files/2025-09-decreto-no-194.pdf · https://www.marica.rj.gov.br/wp-content/uploads/2024/10/TR_90012-2024_SOMAR.pdf. **Vai para a seção 15 do GDD.**
2. **"Reciclável na teoria" × "aceito na prática".** O jogo segue a classificação por **material** quando há fonte oficial dizendo que o item é reciclável, e cinza quando fonte oficial diz que é rejeito.
   - **Isopor → vermelho.** É plástico (poliestireno expandido). [SEMIL] diz que é reciclável e que já há tecnologia acessível para cooperativas; [SJC] e [POA] o listam entre os recicláveis. Porém muitas cooperativas não o aceitam por ser leve e volumoso (baixo valor). Isopor **sujo de comida** precisa ser limpo antes; por isso o item do jogo é um **copo** de isopor, não uma marmita suja.
   - **Pacote de salgadinho → cinza.** Tecnicamente é plástico (BOPP metalizado) e há estudos dizendo que é reciclável, mas [PMSP] lista "embalagens plásticas metalizadas" como **rejeito**. Escolhemos cinza porque é a fonte oficial encontrada. O balão mostra o material "plástico metalizado" e o texto de erro ("Brilha como metal, mas é plástico e alumínio grudados.") reforça que **não é metal**, o principal engano.
3. **Cupom fiscal → cinza, por analogia documentada.** [PMSP] lista "extratos bancários (termo-sensíveis)" como rejeito; o cupom fiscal usa o mesmo tipo de papel (termossensível). [COMIECO] (Itália) só aceita recibo térmico no papel se o verso disser que é reciclável. Nenhuma prefeitura brasileira citando "cupom fiscal" pelo nome foi encontrada. Ponto fraco: se o grupo achar fonte local contrária, rever.
4. **Guardanapo usado → cinza, não marrom.** [SJC] coloca guardanapos e papéis sujos na coleta comum. Em programas de compostagem o papel sujo pode ir ao orgânico, mas isso não foi pesquisado: o jogo segue a fonte encontrada.
5. **Bituca → cinza.** [SJC] lista pontas de cigarro na coleta comum; [SEMIL] diz que só é reciclável via pontos de coleta específicos, senão vai ao lixo comum. O engano típico é achar que o filtro é papel (azul).
6. **Espelho → cinza.** [SJC] lista "espelhos e vidros planos" na coleta comum e diz que espelho não é reciclável. [PMSP] também lista vidros de janela como rejeito. O engano típico é colocá-lo no verde.
7. **Papel-alumínio e marmita de alumínio → amarelo** só se **limpos** ([PMSP]: "folhas de alumínio limpas", "embalagens de marmitex"). O jogo mostra sprites limpos. O nome "papel" é a armadilha didática.
8. **Coco verde → marrom.** É orgânico pela CONAMA. Na prática, coco verde de praia costuma ter destinação própria (volume grande, decomposição lenta); isso não muda a cor na norma.
9. **Fralda usada → cinza**, fonte [CTBA] confirmada apenas pelo resumo do buscador (a página bloqueou a leitura). Ambiguidade 2, então não bloqueia, mas vale confirmar.
10. **Cores fora do MVP:** preto (madeira) não entra. Por isso o palito de picolé (madeira) ficou de fora.
11. Nenhuma estatística foi usada na classificação. As estatísticas do Álbum estão só em `dados/curiosidades.json`, cada uma com fonte. "Tempos de decomposição" foram evitados de propósito: não foi achada fonte primária confiável.
12. **Curiosidades com fonte mais fraca** (revisar se der tempo): `tampinha_metal` (apostila USP e currículo escolar de Moçambique, nenhuma fonte de reciclagem brasileira), `sabugo_milho` (Embrapa, mas a página HTML não abriu; o conteúdo foi confirmado pelo resumo do buscador e pelo título dos PDFs), `caixa_papelao` (definição da ABPO citada em material didático da USP), `marmita_aluminio` (os 95% são a fala de uma diretora da Novelis num texto da SEMIL-SP, ou seja, dado da indústria), `coco_verde` (estimativa da Embrapa de 2004, só para as praias do Nordeste), `espelho` (a composição vem da Infopédia; a regra de não reciclar vem da SEMIL-SP e de SJC).

## Distribuição

| cor | itens | | minuto | itens (amb 1 / 2 / 3) |
|---|---|---|---|---|
| azul | 4 | | 0 | 6 (6/0/0) |
| vermelho | 5 | | 1 | 4 (3/1/0) |
| amarelo | 4 | | 2 | 4 (2/2/0) |
| verde | 3 | | 3 | 5 (3/2/0) |
| marrom | 4 | | 4 | 7 (0/1/6) |
| cinza | 6 | | **total** | **26** (14/6/6) |
