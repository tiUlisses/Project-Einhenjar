extends Node2D
## Mesma folha e composição do mapa, com direção e pose controladas pela interface.

const Composicao := preload("res://scripts/actors/visual_equipamento.gd")

var no_porto_3d := false
var corpo := AnimeSprite.new()
var visual := Composicao.new()

func _ready() -> void:
	add_child(corpo)
	add_child(visual)
	visual.montar(corpo)

func figurino(classe: String, cabelo: int, roupa: int, armado := false, ginga := false) -> void:
	visual.definir_classe(classe)
	var folha := Player.prefixo_da_figura(classe, cabelo, roupa)
	if ginga and classe == "capoeirista":
		folha += "_ginga"
	corpo.usar(folha + ("_equipado" if armado else "_livre"))
	visual.atualizar()

func set_look(look: Dictionary) -> void:
	visual.vestir_cosmeticos(look)

func tocar(direcao: int, pose: String, delta: float) -> void:
	corpo.facing = direcao
	corpo.tocar(pose, delta)
	visual.atualizar()
