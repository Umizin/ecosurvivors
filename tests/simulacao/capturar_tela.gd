extends SceneTree
## Captura de tela das telas da meta-progressão (ferramenta do grupo, não vai no jogo).
## Usa o perfil de TESTE (o Perfil detecta "-s res://tests/..."), preenche um progresso de
## exemplo e salva a tela. Precisa rodar SEM --headless (sem janela não há imagem).
##
## Uso:
##   Godot_v4.3-stable_win64_console.exe --path . -s res://tests/simulacao/capturar_tela.gd -- cena=album
##   Godot_v4.3-stable_win64_console.exe --path . -s res://tests/simulacao/capturar_tela.gd -- cena=loja
##   ... -- cena=menu      (tela principal, 2026-11-25)
##   ... -- cena=selecao   (personagem e pet antes da partida, ESCOPO §5 Etapa 2d/2h)
## Saída: docs/arte/captura_<cena>.png

const CENAS := {"menu": "res://cenas/menu.tscn", "album": "res://cenas/album.tscn", "loja": "res://cenas/loja.tscn", "selecao": "res://cenas/selecao.tscn"}
# 60: o menu tem fade de entrada (0,35 s) e "pop" do logo (0,6 s) antes de assentar
const QUADROS_ATE_CAPTURA: int = 60
## Progresso de exemplo: quantas figurinhas, moedas e compras
const FIGURINHAS_EXEMPLO: int = 17
const MOEDAS_EXEMPLO: int = 420
const COMPRAS_EXEMPLO := {"velocidade": 2, "ima": 1, "xp": 3, "reroll": 1}
const SELECIONAR_NO_ALBUM := "garrafa_pet"

var cena: String = "album"
var _quadro: int = 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var partes: PackedStringArray = arg.split("=")
		if partes.size() == 2 and partes[0] == "cena":
			cena = partes[1]


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 2:
		# 2º quadro: o _ready do Perfil (que zera o perfil de teste) já rodou
		_preencher_perfil()
		change_scene_to_file(CENAS[cena])
	elif _quadro == 2 + QUADROS_ATE_CAPTURA / 2 and cena == "album":
		current_scene.selecionar(SELECIONAR_NO_ALBUM)
	elif _quadro == 2 + QUADROS_ATE_CAPTURA:
		var arquivo: String = "res://docs/arte/captura_%s.png" % cena
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(arquivo))
		print("captura salva: %s" % arquivo)
		return true
	return false


func _preencher_perfil() -> void:
	var perfil: Node = root.get_node("Perfil")
	var dados: Dictionary = perfil.dados
	dados["moedas"] = MOEDAS_EXEMPLO
	for id in COMPRAS_EXEMPLO:
		dados["loja"][id] = COMPRAS_EXEMPLO[id]
	dados["personagens"].append("salva_vidas")
	# Etapa 2d/2h: seleção com personagem novo e pet escolhidos
	dados["personagens"].append("surfista")
	dados["personagem"] = "surfista"
	dados["pets"] = ["capivara", "garca"]
	dados["pet"] = "garca"
	var catalogo: Array = Catalogo.carregar("res://dados/residuos.json")
	dados["figurinhas"] = [SELECIONAR_NO_ALBUM]
	for item in catalogo:
		if dados["figurinhas"].size() >= FIGURINHAS_EXEMPLO:
			break
		if not dados["figurinhas"].has(item["id"]):
			dados["figurinhas"].append(item["id"])
