extends Control
## Tela de seleção antes da partida (ESCOPO §5 Etapa 2d e 2h): escolher o personagem (retrato,
## arma inicial e bônus) e o pet (ou nenhum). Só os já destravados na loja podem ser
## escolhidos; os outros aparecem apagados com o preço. Só MOSTRA e repassa: a regra de
## escolha está em sistemas/loja.gd (via Perfil).

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const CFG_PETS = preload("res://scripts/config/pets.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const TEMA = preload("res://scripts/autoload/tema.gd")
const FONTE_TITULO: int = 34
const FONTE_CARTAO: int = 15
const ESPACO: int = 10
const LARGURA_CARTAO: float = 190.0
const ALTURA_CARTAO_PERSONAGEM: float = 230.0
const ALTURA_CARTAO_PET: float = 215.0
## Cartão bloqueado fica apagado; o escolhido ganha a cor da raridade lendária
const ALFA_BLOQUEADO: float = 0.45
const COR_ESCOLHIDO := Color(1.0, 0.82, 0.2)
const PORCENTAGEM: float = 100.0

var _linha_personagens: HBoxContainer = null
var _linha_pets: HBoxContainer = null
var rolagem: ScrollContainer = null


func _ready() -> void:
	_montar()
	atualizar()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = JUICE.COR_FUNDO_META
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	# Rolagem (2026-11-25): com mais personagens/pets a tela passa da altura da janela.
	# A coluna preenche a rolagem (EXPAND_FILL), então continua centralizada quando cabe.
	rolagem = TEMA.rolagem_vertical()
	rolagem.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rolagem)
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", ESPACO)
	rolagem.add_child(coluna)
	coluna.add_child(_rotulo("Escolha quem vai limpar a orla", FONTE_TITULO, COR_ESCOLHIDO))
	_linha_personagens = _linha(coluna)
	coluna.add_child(_rotulo("Pet da lagoa (opcional)", FONTE_TITULO * 0.7, Color.WHITE))
	_linha_pets = _linha(coluna)
	var botoes := _linha(coluna)
	botoes.add_child(_botao("Voltar", func() -> void: get_tree().change_scene_to_file(Config.CENAS.MENU)))
	var jogar := _botao("Começar!", func() -> void: get_tree().change_scene_to_file(Config.CENAS.JOGO))
	botoes.add_child(jogar)
	jogar.grab_focus.call_deferred() # Enter começa a partida


func _linha(pai: Control) -> HBoxContainer:
	var l := HBoxContainer.new()
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	l.add_theme_constant_override("separation", ESPACO)
	pai.add_child(l)
	return l


## Remonta os cartões (depois de escolher).
func atualizar() -> void:
	for filho in _linha_personagens.get_children() + _linha_pets.get_children():
		filho.queue_free()
	for id in CFG_META.ORDEM_PERSONAGENS:
		_linha_personagens.add_child(_cartao_personagem(id))
	_linha_pets.add_child(_cartao_pet(CFG_META.SEM_PET))
	for id in CFG_META.ORDEM_PETS:
		_linha_pets.add_child(_cartao_pet(id))


func _cartao_personagem(id: String) -> Control:
	var dados: Dictionary = CFG_META.PERSONAGENS[id]
	var tem: bool = Loja.tem_personagem(Perfil.dados, id)
	var arma: String = str(dados["arma"])
	var texto: String = "%s\nArma: %s\n%s" % [dados["nome"], CFG_ARMAS.NOME.get(arma, arma), texto_bonus(dados.get("bonus", {}))]
	if not tem:
		texto += "\nDestrave na loja: %d moedas" % int(dados["preco"])
	var cartao := _cartao(ARTE.textura(CFG_META.PASTA_PERSONAGENS + id + "_retrato.png"), CFG_PETS.ESCALA_RETRATO_PET, ARTE.PASTA_ICONES + arma + ".png", texto, ALTURA_CARTAO_PERSONAGEM, tem, Perfil.personagem() == id)
	cartao.pressed.connect(func() -> void:
		if Perfil.escolher_personagem(id):
			Audio.tocar("botao")
			atualizar())
	return cartao


func _cartao_pet(id: String) -> Control:
	var sem: bool = id == CFG_META.SEM_PET
	var dados: Dictionary = CFG_META.PETS.get(id, {"nome": "Sem pet", "descricao": "Só você e as suas armas."})
	var tem: bool = sem or Loja.tem_pet(Perfil.dados, id)
	var texto: String = "%s\n%s" % [dados["nome"], dados["descricao"]]
	if not tem:
		texto += "\nDestrave na loja: %d moedas" % int(dados["preco"])
	# Retrato = o south PixelLab recortado (o mesmo bicho do jogo); sem ele, o retrato antigo
	var retrato: Texture2D = null if sem else Pet.retrato(id)
	var cartao := _cartao(retrato, Pet.escala_retrato(retrato), "", texto, ALTURA_CARTAO_PET, tem, Perfil.pet() == id)
	cartao.pressed.connect(func() -> void:
		if Perfil.escolher_pet(id):
			Audio.tocar("botao")
			atualizar())
	return cartao


## "+20% ímã" a partir do dicionário de bônus do personagem ("Equilibrado" se vazio).
static func texto_bonus(bonus: Dictionary) -> String:
	if bonus.is_empty():
		return "Equilibrado"
	var partes: Array = []
	for chave in bonus:
		partes.append("+%d%% %s" % [int(round(float(bonus[chave]) * PORCENTAGEM)), CFG_META.NOME_BONUS.get(chave, chave)])
	return ", ".join(partes)


func _cartao(retrato: Texture2D, escala_retrato: float, icone: String, texto: String, altura: float, liberado: bool, escolhido: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(LARGURA_CARTAO, altura)
	b.disabled = not liberado
	b.modulate.a = 1.0 if liberado else ALFA_BLOQUEADO
	if escolhido:
		b.self_modulate = COR_ESCOLHIDO
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(caixa)
	var linha_img := HBoxContainer.new()
	linha_img.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(linha_img)
	if retrato != null:
		linha_img.add_child(_imagem(retrato, escala_retrato))
	if icone != "":
		linha_img.add_child(_imagem(ARTE.textura(icone), JUICE.ESCALA_ICONE_LOJA))
	var r := _rotulo(texto, FONTE_CARTAO, COR_ESCOLHIDO if escolhido else Color.WHITE)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = LARGURA_CARTAO - ESPACO
	caixa.add_child(r)
	return b


func _imagem(tex: Texture2D, escala: float) -> Control:
	var r := TextureRect.new()
	r.texture = tex
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = (tex.get_size() if tex else Vector2(16, 16)) * escala
	return r


func _rotulo(texto: String, tamanho: float, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", int(tamanho))
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)
	return l


func _botao(texto: String, ao_clicar: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(220, 54)
	b.add_theme_font_size_override("font_size", JUICE.FONTE_LOJA + 6)
	b.pressed.connect(ao_clicar)
	return b
