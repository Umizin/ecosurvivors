"""Gera TODA a arte própria do Lixo Survivors e a prancha de prévia.

Uso (na raiz do projeto):
    python tools/pixelart/gerar_tudo.py

Saídas (todas em 32 px de densidade, sem escala: o Godot amplia com Nearest):
    assets/residuos/<id>.png            sprite parado 32×32
    assets/residuos/<id>_anim.png       2 quadros (quique) em folha horizontal 64×32
    assets/jogador/jogador.png          parado, de frente
    assets/jogador/jogador_anim.png     2 quadros de andar de frente (formato que visual_jogador.gd lê)
    assets/jogador/jogador_folha.png    folha completa 5×4 (parado + 4 de andar × baixo/esquerda/direita/cima)
    assets/cenario/...                  atlas de tiles, mar e beira animados, objetos
    assets/ui/lixeiras/...              6 lixeiras e 6 símbolos
    assets/efeitos/...                  estrela, confete, gosma, gema de XP
    assets/ui/...                       painel, botões, barra de XP, cartas, medalhas
    assets/armas/...                    jato, vassoura, rede (+ impacto), pá, drone, onda
    assets/efeitos/contaminado_overlay.png  gosma sobre o item contaminado
    assets/ui/icones/<id>.png           ícones 16×16 das cartas de upgrade
    assets/residuos/saco_misturado*.png inimigo forte da etapa 2
    assets/jogador/jogador_disparo.png  4 quadros de disparo (baixo, esquerda, direita, cima)
    --- Etapa 1.5 (2026-11-22) ---
    assets/armas/evolucoes/...          mangueira, furacão, rede de arrasto (+ animações brancas)
    assets/ui/icones/<evolução>.png     ícones 16×16 com moldura dourada; loja_*.png
    assets/ui/carta_evolucao.png        carta dourada 48×64
    assets/efeitos/brilho_dourado_anim.png, faisca_dourada_anim.png
    assets/ui/medalha_mare_perfeita.png, moeda.png, moeda_anim.png, loja_fundo.png
    assets/ui/album/...                 moldura, figurinha bloqueada, capa, faixas de cor
    assets/personagens/...              folhas 160×128 (gari, salva_vidas, catadora) e retratos 32×32
    docs/arte/preview.png               prancha para o grupo avaliar
    --- Etapa 2 (2026-11-24): "bem Megabonk" + orla da lagoa de Maricá ---
    assets/cenario/marica/...           tileset_marica (+ .txt), lagoa/beira animadas, letreiro MARICÁ, props
    assets/residuos/monstros/...        <id>_monstro_anim.png (4×32×32) e <id>_monstro_dano.png
    assets/efeitos/puf_anim.png, poeira_passo_anim.png
    assets/chefes/...                   sacolão, sacolinha, pneu rolante, ilha de lixo, barra de chefe, relógio
    assets/mapa/...                     bueiro, círculo de carga, ecoponto, tampinha
    assets/personagens/...              jogadora_volei, surfista, ciclista (+ retratos) e <id>_idle_anim
    assets/armas/...                    boia, bola de vôlei (+ rastro), sino, onda de cima, 3 fusões
    assets/ui/carta_<raridade>.png      5 raridades + brilho_lendario_anim + carta_verso
    assets/itens/, assets/pets/         8 itens 16×16, 4 pets animados + retratos
    docs/arte/preview_etapa2.png        prancha só da Etapa 2

Código escrito pelo agent arte-audio-creditos (Claude, Anthropic), 2026-11-19.
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "..", ".."))
sys.path.insert(0, AQUI)

from base import matriz_para_imagem, montar_no_quadro, folha_horizontal  # noqa: E402
import residuos  # noqa: E402
import personagem  # noqa: E402
import cenario  # noqa: E402
import ui  # noqa: E402
import armas  # noqa: E402
import evolucoes  # noqa: E402
import meta  # noqa: E402
import personagens  # noqa: E402
import preview  # noqa: E402
import marica  # noqa: E402
import monstros  # noqa: E402
import chefes  # noqa: E402
import mapa_objetos  # noqa: E402
import personagens2  # noqa: E402
import armas2  # noqa: E402
import cartas  # noqa: E402
import itens_pets  # noqa: E402
import preview_etapa2  # noqa: E402
import shutil  # noqa: E402


def salvar(img, *partes):
    caminho = os.path.join(RAIZ, *partes)
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    img.save(caminho)
    return caminho


def gerar_residuos():
    with open(os.path.join(RAIZ, "dados", "residuos.json"), encoding="utf-8") as f:
        ids = [r["id"] for r in json.load(f)]
    faltando = [i for i in ids if i not in residuos.SPRITES]
    if faltando:
        raise SystemExit(f"Sem sprite para: {faltando}")
    quadros = {}
    for id_ in ids:
        linhas, paleta, sombra = residuos.SPRITES[id_]
        sprite = matriz_para_imagem(linhas, paleta)
        parado = montar_no_quadro(sprite, sombra=sombra)
        # quadro 2: objeto 1 px acima e sombra menor = quique de quem é arrastado pela maré
        pulo = montar_no_quadro(sprite, sombra=sombra, subir=1, encolher_sombra=1)
        salvar(parado, "assets", "residuos", f"{id_}.png")
        salvar(folha_horizontal([parado, pulo]), "assets", "residuos", f"{id_}_anim.png")
        quadros[id_] = parado
    return quadros


def gerar_jogador():
    frente = personagem.quadros_direcao("baixo")
    salvar(frente[0], "assets", "jogador", "jogador.png")
    salvar(folha_horizontal([frente[1], frente[3]]), "assets", "jogador", "jogador_anim.png")
    folha = personagem.folha_completa()
    salvar(folha, "assets", "jogador", "jogador_folha.png")
    return folha


def gerar_cenario():
    salvar(cenario.atlas(), "assets", "cenario", "tileset_orla.png")
    salvar(folha_horizontal([cenario.tile(f"mar_{i}") for i in range(4)]), "assets", "cenario", "mar_anim.png")
    salvar(folha_horizontal([cenario.tile(f"beira_{i}") for i in range(4)]), "assets", "cenario", "beira_anim.png")
    for nome, f in cenario.OBJETOS.items():
        salvar(f(), "assets", "cenario", f"{nome}.png")


def gerar_ui():
    for cor in ui.CORES_LIXEIRA:
        salvar(ui.lixeira(cor), "assets", "ui", "lixeiras", f"lixeira_{cor}.png")
        salvar(ui.simbolo_16(cor), "assets", "ui", "lixeiras", f"simbolo_{cor}.png")
    salvar(folha_horizontal(ui.estrela_anim()), "assets", "efeitos", "estrela_anim.png")
    salvar(folha_horizontal(ui.confete_anim()), "assets", "efeitos", "confete_anim.png")
    salvar(folha_horizontal(ui.splash_gosma_anim()), "assets", "efeitos", "gosma_anim.png")
    salvar(folha_horizontal(ui.gema_xp_anim()), "assets", "efeitos", "gema_xp_anim.png")
    salvar(ui.painel(), "assets", "ui", "painel.png")
    for estado in ("normal", "hover", "pressionado"):
        salvar(ui.botao(estado), "assets", "ui", f"botao_{estado}.png")
    fundo, cheia = ui.barra_xp()
    salvar(fundo, "assets", "ui", "barra_xp_fundo.png")
    salvar(cheia, "assets", "ui", "barra_xp_cheia.png")
    for r in ui.RARIDADE:
        salvar(ui.carta(r), "assets", "ui", f"carta_{r}.png")
    for m in ui.MEDALHA:
        salvar(ui.medalha(m), "assets", "ui", f"medalha_{m}.png")


def gerar_armas():
    """Armas, contaminação, ícones de carta, saco misturado e quadros de disparo.
    Nomes de arquivo EXATOS: o código do jogo procura por eles."""
    salvar(armas.jato_projetil(), "assets", "armas", "jato_projetil.png")
    salvar(armas.vassoura(), "assets", "armas", "vassoura.png")
    salvar(armas.rede_voo(), "assets", "armas", "rede.png")
    salvar(folha_horizontal(armas.rede_impacto_anim()), "assets", "armas", "rede_impacto_anim.png")
    salvar(armas.pa(), "assets", "armas", "pa.png")
    salvar(armas.drone(), "assets", "armas", "drone.png")
    salvar(folha_horizontal(armas.drone_anim()), "assets", "armas", "drone_anim.png")
    salvar(folha_horizontal(armas.onda_anim()), "assets", "armas", "onda_anim.png")
    salvar(armas.contaminado_overlay(), "assets", "efeitos", "contaminado_overlay.png")
    for id_ in armas.ICONES:
        salvar(armas.icone(id_), "assets", "ui", "icones", f"{id_}.png")
    parado, pulo = armas.saco_misturado_quadros()
    salvar(parado, "assets", "residuos", "saco_misturado.png")
    salvar(folha_horizontal([parado, pulo]), "assets", "residuos", "saco_misturado_anim.png")
    salvar(folha_horizontal(personagem.quadros_disparo()), "assets", "jogador", "jogador_disparo.png")


def gerar_etapa15():
    """Evoluções, intruso dourado, maré perfeita, moedas, loja, álbum e personagens.
    Nomes de arquivo EXATOS: o código do jogo procura por eles."""
    ev = ("assets", "armas", "evolucoes")
    salvar(evolucoes.mangueira(), *ev, "mangueira.png")
    salvar(folha_horizontal(evolucoes.mangueira_jato_anim()), *ev, "mangueira_jato_anim.png")
    salvar(evolucoes.furacao(), *ev, "furacao.png")
    salvar(folha_horizontal(evolucoes.furacao_anim()), *ev, "furacao_anim.png")
    salvar(evolucoes.rede_arrasto(), *ev, "rede_arrasto.png")
    salvar(folha_horizontal(evolucoes.rede_arrasto_anim()), *ev, "rede_arrasto_anim.png")
    for id_ in evolucoes.ICONES_EVOLUCAO:
        salvar(evolucoes.icone_evolucao(id_), "assets", "ui", "icones", f"{id_}.png")
    salvar(evolucoes.carta_evolucao(), "assets", "ui", "carta_evolucao.png")

    salvar(folha_horizontal(meta.brilho_dourado_anim()), "assets", "efeitos", "brilho_dourado_anim.png")
    salvar(folha_horizontal(meta.faisca_dourada_anim()), "assets", "efeitos", "faisca_dourada_anim.png")
    salvar(meta.medalha_mare_perfeita(), "assets", "ui", "medalha_mare_perfeita.png")
    salvar(meta.moeda(), "assets", "ui", "moeda.png")
    salvar(folha_horizontal(meta.moeda_anim()), "assets", "ui", "moeda_anim.png")
    for id_ in meta.ICONES_LOJA:
        salvar(meta.icone_loja(id_), "assets", "ui", "icones", f"{id_}.png")
    salvar(meta.loja_fundo(), "assets", "ui", "loja_fundo.png")
    salvar(meta.moldura_figurinha(), "assets", "ui", "album", "moldura_figurinha.png")
    salvar(meta.figurinha_bloqueada(), "assets", "ui", "album", "figurinha_bloqueada.png")
    salvar(meta.capa_album(), "assets", "ui", "album", "capa_album.png")
    for cor in ui.CORES_LIXEIRA:
        salvar(meta.faixa(cor), "assets", "ui", "album", f"faixa_{cor}.png")

    pasta = os.path.join(RAIZ, "assets", "personagens")
    os.makedirs(pasta, exist_ok=True)
    # o gari é o protagonista de sempre: cópia idêntica da folha do jogador
    shutil.copyfile(os.path.join(RAIZ, "assets", "jogador", "jogador_folha.png"),
                    os.path.join(pasta, "gari_folha.png"))
    salvar(personagens.SALVA_VIDAS.folha(), "assets", "personagens", "salva_vidas_folha.png")
    salvar(personagens.CATADORA.folha(), "assets", "personagens", "catadora_folha.png")
    for id_ in ("gari", "salva_vidas", "catadora"):
        salvar(personagens.retrato(id_), "assets", "personagens", f"{id_}_retrato.png")


def gerar_etapa2():
    """Etapa 2: mapa de Maricá, monstrinhos, chefes, bueiro, ecoponto,
    personagens, armas, cartas, itens e pets. Nomes de arquivo EXATOS: o
    código do jogo procura por eles."""
    fh = folha_horizontal
    # 1. mapa
    mc = ("assets", "cenario", "marica")
    salvar(marica.atlas(), *mc, "tileset_marica.png")
    with open(os.path.join(RAIZ, *mc, "tileset_marica.txt"), "w", encoding="utf-8") as f:
        f.write(marica.atlas_txt())
    salvar(fh(marica.lagoa_anim()), *mc, "lagoa_anim.png")
    salvar(fh(marica.beira_lagoa_anim()), *mc, "beira_lagoa_anim.png")
    salvar(marica.letreiro(), *mc, "letreiro_marica.png")
    salvar(fh(marica.poste_bandeira_anim()), *mc, "poste_bandeira_anim.png")
    for nome, f in marica.PROPS.items():
        salvar(f(), *mc, f"{nome}.png")
    # 2. monstrinhos e efeitos
    with open(os.path.join(RAIZ, "dados", "residuos.json"), encoding="utf-8") as f:
        ids = [r["id"] for r in json.load(f)]
    faltando = [i for i in ids if i not in monstros.ROSTO]
    if faltando:
        raise SystemExit(f"Sem monstrinho para: {faltando}")
    for id_ in ids:
        salvar(fh(monstros.quadros(id_)), "assets", "residuos", "monstros", f"{id_}_monstro_anim.png")
        salvar(monstros.quadro_dano(id_), "assets", "residuos", "monstros", f"{id_}_monstro_dano.png")
    salvar(fh(monstros.puf_anim()), "assets", "efeitos", "puf_anim.png")
    salvar(fh(monstros.poeira_passo_anim()), "assets", "efeitos", "poeira_passo_anim.png")
    # 3. chefes
    ch = ("assets", "chefes")
    salvar(fh(chefes.sacolao_anim()), *ch, "sacolao_anim.png")
    salvar(fh(chefes.sacolinha_anim()), *ch, "sacolinha_anim.png")
    salvar(fh(chefes.pneu_rolante_anim()), *ch, "pneu_rolante_anim.png")
    salvar(fh(chefes.ilha_de_lixo_anim()), *ch, "ilha_de_lixo_anim.png")
    salvar(chefes.barra_chefe_fundo(), *ch, "barra_chefe_fundo.png")
    salvar(chefes.barra_chefe_cheia(), *ch, "barra_chefe_cheia.png")
    salvar(chefes.icone_relogio(), *ch, "icone_relogio.png")
    # 4. bueiro e ecoponto
    mp = ("assets", "mapa")
    salvar(fh(mapa_objetos.bueiro_entupido_anim()), *mp, "bueiro_entupido_anim.png")
    salvar(mapa_objetos.bueiro_consertado(), *mp, "bueiro_consertado.png")
    salvar(fh(mapa_objetos.circulo_carga_anim()), *mp, "circulo_carga_anim.png")
    salvar(mapa_objetos.ecoponto_fechado(), *mp, "ecoponto_fechado.png")
    salvar(fh(mapa_objetos.ecoponto_abrindo_anim()), *mp, "ecoponto_abrindo_anim.png")
    salvar(mapa_objetos.ecoponto_aberto(), *mp, "ecoponto_aberto.png")
    salvar(fh(mapa_objetos.tampinha_anim()), *mp, "tampinha_anim.png")
    # 5. personagens
    for id_, p in personagens2.FOLHAS.items():
        salvar(p.folha(), "assets", "personagens", f"{id_}_folha.png")
        salvar(personagens2.retrato(id_), "assets", "personagens", f"{id_}_retrato.png")
    for id_ in personagens2.DADOS_IDLE:
        salvar(fh(personagens2.idle_anim(id_)), "assets", "personagens", f"{id_}_idle_anim.png")
    # 6. armas
    ar = ("assets", "armas")
    salvar(armas2.boia(), *ar, "boia.png")
    salvar(armas2.bola_volei(), *ar, "bola_volei.png")
    salvar(fh(armas2.bola_volei_rastro_anim()), *ar, "bola_volei_rastro_anim.png")
    salvar(fh(armas2.sino_pulso_anim()), *ar, "sino_pulso_anim.png")
    salvar(fh(armas2.onda_topo_anim()), *ar, "onda_topo_anim.png")
    salvar(fh(armas2.tsunami_anim()), *ar, "tsunami_anim.png")
    salvar(fh(armas2.cortada_relampago_anim()), *ar, "cortada_relampago_anim.png")
    salvar(fh(armas2.ciclone_sonoro_anim()), *ar, "ciclone_sonoro_anim.png")
    for id_ in armas2.ICONES:
        salvar(armas2.icone(id_), "assets", "ui", "icones", f"{id_}.png")
    for id_ in armas2.ICONES_FUSAO:
        salvar(armas2.icone_fusao(id_), "assets", "ui", "icones", f"{id_}.png")
    # 7. cartas (substituem as carta_comum/rara/epica antigas de ui.py)
    for r in cartas.RARIDADES_ORDEM:
        salvar(cartas.carta(r), "assets", "ui", f"carta_{r}.png")
    salvar(fh(cartas.brilho_lendario_anim()), "assets", "ui", "brilho_lendario_anim.png")
    salvar(cartas.carta_verso(), "assets", "ui", "carta_verso.png")
    # 8. itens e pets
    for id_ in itens_pets.ITENS:
        salvar(itens_pets.item(id_), "assets", "itens", f"{id_}.png")
    for id_ in itens_pets.PETS:
        salvar(fh(itens_pets.pet_anim(id_)), "assets", "pets", f"{id_}_anim.png")
        salvar(itens_pets.pet_retrato(id_), "assets", "pets", f"{id_}_retrato.png")
    fonte = os.path.join(RAIZ, "assets", "terceiros", "pixelify_sans", "PixelifySans-wght.ttf")
    print("prévia etapa 2:", salvar(preview_etapa2.prancha(fonte), "docs", "arte", "preview_etapa2.png"))


def main():
    quadros = gerar_residuos()
    folha = gerar_jogador()
    gerar_cenario()
    gerar_ui()
    gerar_armas()
    gerar_etapa15()
    gerar_etapa2()   # depois de gerar_ui: as cartas de 5 raridades sobrescrevem as antigas
    # 2ª versão (2026-11-24): mapa de Maricá, itens, ícones, cartas, UI, bueiro,
    # ecoponto e efeitos refeitos com sombreamento em rampas. Roda POR ÚLTIMO
    # para a 1ª versão (scripts acima) não sobrescrever a 2ª.
    import melhorias
    melhorias.main()
    with open(os.path.join(RAIZ, "dados", "residuos.json"), encoding="utf-8") as f:
        itens = json.load(f)
    fonte = os.path.join(RAIZ, "assets", "terceiros", "pixelify_sans", "PixelifySans-wght.ttf")
    img = preview.prancha(itens, quadros, folha, fonte, os.path.join(RAIZ, "docs", "arte", "antes"))
    print("prévia:", salvar(img, "docs", "arte", "preview.png"))


if __name__ == "__main__":
    main()
