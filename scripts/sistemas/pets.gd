class_name Pets
extends Node
## Põe na partida o pet escolhido na tela de seleção (ESCOPO §5 Etapa 2h). Só cria: o
## comportamento mora em scripts/entidades/pet.gd.

const CFG_META = preload("res://scripts/config/meta.gd")

@export var jogador: Node2D
## Camada do mundo em pixel art onde o pet anda
@export var camada: Node2D

var pet_atual: Pet = null


func _ready() -> void:
	criar.call_deferred(Perfil.pet())


## Cria o pet (id "" = sem pet). Devolve o nó criado ou null.
func criar(id: String) -> Pet:
	if id == CFG_META.SEM_PET or not CFG_META.PETS.has(id) or camada == null:
		return null
	if is_instance_valid(pet_atual):
		pet_atual.queue_free()
	pet_atual = Pet.new()
	pet_atual.configurar(id, jogador)
	camada.add_child(pet_atual)
	return pet_atual
