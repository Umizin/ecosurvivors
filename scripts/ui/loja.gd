extends Control
## Tela da Loja (ESCOPO §5 Etapa 1.5): melhorias permanentes PEQUENAS com níveis e preço
## crescente, personagens desbloqueáveis e o botão "Zerar progresso" (com confirmação).
## Etapa 2g: aba "Itens", onde se liberam os itens que podem sair nos ecopontos.
## Sem dinheiro real, sem anúncio, sem cronômetro de "volte amanhã": as moedas só vêm do
## desempenho nas partidas. Só MOSTRA e repassa: a regra de compra está em sistemas/loja.gd.

const ARTE = preload("res://scripts/config/arte.gd")
const CFG_META = preload("res://scripts/config/meta.gd")
const CFG_ITENS = preload("res://scripts/config/itens.gd")
const CFG_UP = preload("res://scripts/config/upgrades.gd")
const CFG_ARMAS = preload("res://scripts/config/armas.gd")
const JUICE = preload("res://scripts/config/juice.gd")
const TEMA = preload("res://scripts/autoload/tema.gd")
const FONTE_TITULO: int = 44
const ESPACO: int = 10
const LARGURA_LINHA: float = 560.0

var _rotulo_moedas: Label = null
var _lista_melhorias: VBoxContainer = null
var _lista_personagens: VBoxContainer = null
var _lista_itens: VBoxContainer = null
var _lista_pets: VBoxContainer = null
var _confirmar: ConfirmationDialog = null
## Uma rolagem por lista (melhorias, personagens, itens, pets); o teste usa esta lista
var rolagens: Array[ScrollContainer] = []


func _ready() -> void:
	_montar()
	atualizar()


func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = JUICE.COR_FUNDO_META
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, ESPACO * 2)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", ESPACO)
	margem.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.alignment = BoxContainer.ALIGNMENT_CENTER
	topo.add_theme_constant_override("separation", ESPACO * 4)
	topo.add_child(_rotulo("Loja da orla", FONTE_TITULO, Color(1, 0.82, 0.05)))
	_rotulo_moedas = _rotulo("", FONTE_TITULO * 0.7, JUICE.COR_TEXTO_DOURADO)
	topo.add_child(_icone(ARTE.textura(ARTE.preferir(ARTE.MOEDA_PIXELLAB, ARTE.MOEDA)), JUICE.ESCALA_ICONE_LOJA))
	topo.add_child(_rotulo_moedas)
	coluna.add_child(topo)
	# Abas: "Melhorias e personagens" e "Itens" (ESCOPO §5 Etapa 2g)
	var abas := TabContainer.new()
	abas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	abas.add_theme_font_size_override("font_size", JUICE.FONTE_LOJA + 4)
	coluna.add_child(abas)
	var meio := HBoxContainer.new()
	meio.name = "Melhorias e personagens"
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", ESPACO * 2)
	abas.add_child(meio)
	_lista_melhorias = _painel(meio, "Melhorias (pequenas: a habilidade continua decidindo)")
	_lista_personagens = _painel(meio, "Personagens")
	var aba_itens := HBoxContainer.new()
	aba_itens.name = "Itens"
	aba_itens.alignment = BoxContainer.ALIGNMENT_CENTER
	abas.add_child(aba_itens)
	_lista_itens = _painel(aba_itens, "Itens dos ecopontos (liberados entram no sorteio)")
	# ESCOPO §5 Etapa 2h: pets da fauna da lagoa (escolhidos na tela de seleção)
	var aba_pets := HBoxContainer.new()
	aba_pets.name = "Pets"
	aba_pets.alignment = BoxContainer.ALIGNMENT_CENTER
	abas.add_child(aba_pets)
	_lista_pets = _painel(aba_pets, "Pets da lagoa (fraquinhos; escolha 1 antes da partida)")
	coluna.add_child(_rodape())


func _rodape() -> Control:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", ESPACO * 3)
	var voltar := _botao("Voltar", func() -> void: get_tree().change_scene_to_file(Config.CENAS.MENU))
	linha.add_child(voltar)
	linha.add_child(_botao("Zerar progresso", func() -> void: _confirmar.popup_centered()))
	_confirmar = ConfirmationDialog.new()
	_confirmar.title = "Zerar progresso"
	_confirmar.dialog_text = "Apagar moedas, compras, personagens, itens e figurinhas do álbum?\nNão dá para desfazer."
	_confirmar.ok_button_text = "Zerar"
	_confirmar.cancel_button_text = "Cancelar"
	_confirmar.confirmed.connect(func() -> void:
		Perfil.zerar()
		atualizar())
	add_child(_confirmar)
	voltar.grab_focus.call_deferred()
	return linha


## Painel com o fundo da loja (9-slice) e uma lista vertical dentro.
func _painel(pai: Control, titulo: String) -> VBoxContainer:
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(LARGURA_LINHA, 0)
	var caixa_fundo: StyleBoxTexture = TEMA.caixa_9_slice(ARTE.LOJA_FUNDO, ARTE.MARGEM_LOJA_FUNDO_PX)
	if caixa_fundo:
		caixa_fundo.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		painel.add_theme_stylebox_override("panel", caixa_fundo)
	pai.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", ESPACO)
	painel.add_child(caixa)
	caixa.add_child(_rotulo(titulo, JUICE.FONTE_LOJA + 4, Color.WHITE))
	# Bug "não consigo dar scroll" (2026-11-25): a lista ficava solta na caixa e as linhas
	# a mais saíam da tela. Dentro do ScrollContainer, a roda do mouse, a barra e o foco
	# do teclado/controle rolam a lista; o título fica fixo em cima.
	var rolagem: ScrollContainer = TEMA.rolagem_vertical()
	caixa.add_child(rolagem)
	rolagens.append(rolagem)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", ESPACO)
	# Ocupa a largura toda (a barra fica à direita, sem cobrir os botões)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(lista)
	return lista


## Remonta as duas listas (depois de comprar, escolher ou zerar).
func atualizar() -> void:
	_rotulo_moedas.text = "%d moedas" % Perfil.moedas()
	for filho in _lista_melhorias.get_children() + _lista_personagens.get_children() + _lista_itens.get_children() + _lista_pets.get_children():
		filho.queue_free()
	for id in CFG_META.ORDEM_PETS:
		_lista_pets.add_child(_linha_pet(id))
	for id in CFG_ITENS.ORDEM:
		_lista_itens.add_child(_linha_item(id))
	for id in CFG_META.ORDEM_LOJA:
		_lista_melhorias.add_child(_linha_melhoria(id))
	for id in CFG_META.ORDEM_PERSONAGENS:
		_lista_personagens.add_child(_linha_personagem(id))


func _linha_melhoria(id: String) -> Control:
	var dados: Dictionary = CFG_META.LOJA[id]
	var nv: int = Loja.nivel(Perfil.dados, id)
	var maximo: int = Loja.nivel_max(id)
	var texto: String = "%s  (nível %d/%d)\n%s" % [dados["nome"], nv, maximo, dados["descricao"]]
	var botao_texto: String = "MÁXIMO" if nv >= maximo else "%d moedas" % Loja.preco(id, nv)
	var botao := _botao(botao_texto, func() -> void:
		if Perfil.comprar_melhoria(id):
			Audio.tocar("moeda")
			atualizar())
	botao.disabled = Loja.motivo_bloqueio(Perfil.dados, id) != ""
	return _linha(ARTE.PASTA_ICONES + ARTE.PREFIXO_ICONE_LOJA + id + ".png", JUICE.ESCALA_ICONE_LOJA, texto, botao)


## Item dos ecopontos: liberado (entra no sorteio) ou o preço para liberar.
func _linha_item(id: String) -> Control:
	var texto: String = "%s\nEfeito (comum): %s" % [CFG_ITENS.ITENS[id]["nome"], Itens.descricao_item(id, "comum")]
	# ESCOPO §5 Etapa 2.5: item novo tem raridade fixa e máximo de cópias
	if Itens.raridade_fixa(id):
		var rar: String = Itens.raridade_base(id)
		texto = "%s (%s, até %d)\nEfeito: %s" % [CFG_ITENS.ITENS[id]["nome"], CFG_UP.NOME_RARIDADE.get(rar, rar), int(CFG_ITENS.MAX_COPIAS.get(id, 1)), Itens.descricao_item(id, rar)]
	var botao: Button
	if Loja.item_desbloqueado(Perfil.dados, id):
		botao = _botao("Liberado", func() -> void: pass)
		botao.disabled = true
	else:
		botao = _botao("%d moedas" % Loja.preco_item(id), func() -> void:
			if Perfil.desbloquear_item(id):
				Audio.tocar("moeda")
				atualizar())
		botao.disabled = Perfil.moedas() < Loja.preco_item(id)
	return _linha(CFG_ITENS.PASTA + id + ".png", JUICE.ESCALA_ICONE_LOJA, texto, botao)


func _linha_pet(id: String) -> Control:
	var dados: Dictionary = CFG_META.PETS[id]
	var texto: String = "%s\n%s" % [dados["nome"], dados["descricao"]]
	var botao: Button
	if Loja.tem_pet(Perfil.dados, id):
		botao = _botao("Liberado", func() -> void: pass)
		botao.disabled = true
	else:
		botao = _botao("%d moedas" % int(dados["preco"]), func() -> void:
			if Perfil.comprar_pet(id):
				Audio.tocar("moeda")
				Perfil.escolher_pet(id)
				atualizar())
		botao.disabled = Perfil.moedas() < int(dados["preco"])
	# Retrato = o south PixelLab recortado (o mesmo bicho do jogo); sem ele, o retrato antigo
	var tex: Texture2D = Pet.retrato(id)
	return _linha_textura(tex, Pet.escala_retrato(tex), texto, botao)


## ESCOPO §5 Etapa 2d: o texto mostra a arma inicial (destravar põe a arma no sorteio de todos).
func _linha_personagem(id: String) -> Control:
	var dados: Dictionary = CFG_META.PERSONAGENS[id]
	var arma: String = str(dados.get("arma", ""))
	var texto: String = "%s · arma: %s\n%s" % [dados["nome"], CFG_ARMAS.NOME.get(arma, arma), dados["descricao"]]
	var botao: Button
	if Perfil.personagem() == id:
		botao = _botao("Escolhido", func() -> void: pass)
		botao.disabled = true
	elif Loja.tem_personagem(Perfil.dados, id):
		botao = _botao("Escolher", func() -> void:
			Perfil.escolher_personagem(id)
			atualizar())
	else:
		botao = _botao("%d moedas" % int(dados["preco"]), func() -> void:
			if Perfil.comprar_personagem(id):
				Audio.tocar("moeda")
				Perfil.escolher_personagem(id)
				atualizar())
		botao.disabled = Perfil.moedas() < int(dados["preco"])
	return _linha(CFG_META.PASTA_PERSONAGENS + id + "_retrato.png", JUICE.ESCALA_RETRATO, texto, botao)


func _linha(caminho_icone: String, escala: float, texto: String, botao: Button) -> Control:
	return _linha_textura(ARTE.textura(caminho_icone), escala, texto, botao)


func _linha_textura(tex: Texture2D, escala: float, texto: String, botao: Button) -> Control:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", ESPACO)
	linha.add_child(_icone(tex, escala))
	var rotulo := _rotulo(texto, JUICE.FONTE_LOJA, Color.WHITE)
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	linha.add_child(rotulo)
	botao.custom_minimum_size = Vector2(150, 44)
	botao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(botao)
	return linha


func _icone(tex: Texture2D, escala: float) -> Control:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = (tex.get_size() if tex else Vector2(16, 16)) * escala
	return r


func _botao(texto: String, ao_clicar: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", JUICE.FONTE_LOJA)
	b.pressed.connect(ao_clicar)
	return b


func _rotulo(texto: String, tamanho: float, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", int(tamanho))
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", JUICE.COR_CONTORNO)
	l.add_theme_constant_override("outline_size", JUICE.CONTORNO_TEXTO)
	return l
