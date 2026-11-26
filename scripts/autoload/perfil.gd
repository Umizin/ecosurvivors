extends Node
## Autoload "Perfil": guarda o progresso ENTRE partidas em user://perfil.json (moedas,
## compras da loja, personagem, figurinhas do álbum, erros por item na triagem e recordes).
## ESCOPO §5 Etapa 1.5 e §3 item 8 (repetição espaçada entre partidas).
## As regras (preço, compra, bônus, figurinha nova) estão em scripts/sistemas/loja.gd e
## album.gd, como funções puras; aqui só ficam o arquivo e a escuta dos sinais.
##
## Por que um arquivo separado para testes: os testes GUT e o bot de simulação rodam com
## "-s res://addons/gut/..." ou "-s res://tests/...". Nesses casos o Perfil usa
## perfil_teste.json e começa ZERADO, então um teste nunca apaga (nem usa) o perfil real
## do jogador, e o bot joga sem bônus da loja.

const CFG = preload("res://scripts/config/meta.gd")
const CFG_TRIAGEM = preload("res://scripts/config/triagem.gd")

var caminho: String = CFG.ARQUIVO_PERFIL
var dados: Dictionary = Loja.perfil_vazio()
## Figurinhas desbloqueadas NESTA partida (a tela de resultado mostra)
var figurinhas_novas_partida: Array[String] = []
## Moedas ganhas na última partida (a tela de resultado mostra)
var moedas_ultima_partida: int = 0
var modo_teste: bool = false


func _ready() -> void:
	modo_teste = e_execucao_de_teste(OS.get_cmdline_args())
	if modo_teste:
		usar_caminho(CFG.ARQUIVO_PERFIL_TESTE)
		zerar()
	else:
		carregar()
	Eventos.partida_iniciada.connect(_on_partida_iniciada)
	Eventos.triagem_resposta.connect(_on_triagem_resposta)
	Eventos.triagem_terminou.connect(func(_r: Dictionary) -> void: salvar())
	Eventos.partida_finalizada.connect(_on_partida_finalizada)


## Rodando pelo GUT ou por um script de tests/ (bot, capturas)?
static func e_execucao_de_teste(argumentos: PackedStringArray) -> bool:
	for arg in argumentos:
		if arg.contains("gut_cmdln.gd") or arg.begins_with("res://tests/"):
			return true
	return false


func usar_caminho(novo: String) -> void:
	caminho = novo


# --- Arquivo ---

func carregar() -> void:
	if not FileAccess.file_exists(caminho):
		dados = Loja.perfil_vazio()
		return
	dados = Loja.normalizar(JSON.parse_string(FileAccess.get_file_as_string(caminho)))


func salvar() -> bool:
	var arquivo := FileAccess.open(caminho, FileAccess.WRITE)
	if arquivo == null:
		push_warning("Perfil: não consegui gravar %s" % caminho)
		return false
	arquivo.store_string(JSON.stringify(dados, "\t"))
	return true


## "Zerar progresso" (botão da loja, útil no playtest do grupo).
func zerar() -> void:
	dados = Loja.perfil_vazio()
	figurinhas_novas_partida = []
	moedas_ultima_partida = 0
	salvar()


# --- Atalhos usados pelas telas ---

func moedas() -> int:
	return int(dados.get("moedas", 0))


func comprar_melhoria(id: String) -> bool:
	var ok: bool = Loja.comprar_melhoria(dados, id)
	if ok:
		salvar()
	return ok


func comprar_personagem(id: String) -> bool:
	var ok: bool = Loja.comprar_personagem(dados, id)
	if ok:
		salvar()
	return ok


func escolher_personagem(id: String) -> bool:
	var ok: bool = Loja.escolher_personagem(dados, id)
	if ok:
		salvar()
	return ok


## ESCOPO §5 Etapa 2g: libera um item para os ecopontos (pontos de reciclagem).
func desbloquear_item(id: String) -> bool:
	var ok: bool = Loja.desbloquear_item(dados, id)
	if ok:
		salvar()
	return ok


func itens_desbloqueados() -> Array[String]:
	var saida: Array[String] = []
	for id in dados.get("itens", []):
		saida.append(str(id))
	return saida


func personagem() -> String:
	return str(dados.get("personagem", CFG.PERSONAGEM_INICIAL))


func bonus_partida() -> Dictionary:
	return Loja.bonus_partida(dados)


func armas_liberadas() -> Array[String]:
	return Loja.armas_liberadas(dados)


func arma_inicial() -> String:
	return Loja.arma_inicial(dados)


## ESCOPO §5 Etapa 2h: pet escolhido para a partida ("" = nenhum).
func pet() -> String:
	return str(dados.get("pet", CFG.SEM_PET))


func comprar_pet(id: String) -> bool:
	var ok: bool = Loja.comprar_pet(dados, id)
	if ok:
		salvar()
	return ok


func escolher_pet(id: String) -> bool:
	var ok: bool = Loja.escolher_pet(dados, id)
	if ok:
		salvar()
	return ok


## Folha de sprites do personagem escolhido ("" = usar a do jogador padrão).
func folha_personagem() -> String:
	var c: String = CFG.PASTA_PERSONAGENS + personagem() + "_folha.png"
	return c if ResourceLoader.exists(c) else ""


## id do item -> erros na triagem em todas as partidas (a Triagem usa no sorteio).
func erros_itens() -> Dictionary:
	return dados.get("erros_itens", {})


## ESCOPO §3 item 8: erro soma 1 no item; acerto desconta (ele volta ao peso normal aos poucos).
static func atualizar_erros(erros: Dictionary, id: String, acerto: bool) -> void:
	var atual: int = int(erros.get(id, 0))
	if acerto:
		atual = maxi(0, atual - CFG_TRIAGEM.ACERTO_DESCONTA_ERRO_PERFIL)
	else:
		atual += 1
	if atual > 0:
		erros[id] = atual
	else:
		erros.erase(id)


## Desbloqueia a figurinha se o registro da triagem é um acerto. true se foi a 1ª vez.
func registrar_acerto_item(registro: Dictionary) -> bool:
	if not Album.conta_para_figurinha(registro):
		return false
	var id: String = str(registro.get("id", ""))
	var item: Dictionary = registro.get("item", registro)
	if not Album.desbloquear(dados, id):
		return false
	figurinhas_novas_partida.append(id)
	salvar()
	Eventos.figurinha_desbloqueada.emit(item)
	return true


# --- Escuta dos sinais ---

func _on_partida_iniciada() -> void:
	figurinhas_novas_partida = []
	moedas_ultima_partida = 0


## Grava o erro/acerto do item (repetição espaçada) e desbloqueia a figurinha no acerto.
## Salva no fim de cada triagem (não a cada resposta), para não gravar o arquivo 5× seguidas.
func _on_triagem_resposta(registro: Dictionary) -> void:
	var erros: Dictionary = dados.get("erros_itens", {})
	atualizar_erros(erros, str(registro.get("id", "")), bool(registro.get("acerto", false)))
	dados["erros_itens"] = erros
	registrar_acerto_item(registro)


## Credita as moedas e atualiza os recordes (resumo vem da Telemetria).
func _on_partida_finalizada(resumo: Dictionary) -> void:
	moedas_ultima_partida = Moedas.calcular(resumo)
	dados["moedas"] = moedas() + moedas_ultima_partida
	var r: Dictionary = dados["recordes"]
	r["partidas"] = int(r.get("partidas", 0)) + 1
	if bool(resumo.get("vitoria", false)):
		r["vitorias"] = int(r.get("vitorias", 0)) + 1
	r["maior_combo"] = maxi(int(r.get("maior_combo", 0)), int(resumo.get("combo_maximo", 0)))
	r["mais_acertos"] = maxi(int(r.get("mais_acertos", 0)), int(resumo.get("acertos", 0)))
	r["triagens_perfeitas"] = int(r.get("triagens_perfeitas", 0)) + int(resumo.get("triagens_perfeitas", 0))
	r["dourados"] = int(r.get("dourados", 0)) + int(resumo.get("dourados_acertados", 0))
	r["moedas_ganhas"] = int(r.get("moedas_ganhas", 0)) + moedas_ultima_partida
	salvar()
