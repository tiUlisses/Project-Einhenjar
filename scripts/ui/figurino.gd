extends HBoxContainer
## Guarda-roupa do menu de pausa. A prévia usa a mesma textura do personagem no cais.

const OPCOES := {
	"capoeirista": {"cabelos": ["Crespo curto", "Tranças rentes"], "roupas": ["Camisa de algodão cru", "Camisa de anil"]},
	"espadachim": {"cabelos": ["Coque alto com fita", "Trança lateral"], "roupas": ["Dólmã da Academia", "Gibão de estrada"]},
	"mago": {"cabelos": ["Cachos de cobre", "Risca lateral"], "roupas": ["Casaca do Gabinete", "Pelerine de pesquisador"]},
	"arqueiro": {"cabelos": ["Trança baixa", "Coque baixo"], "roupas": ["Trama verde-mata", "Trama de urucum"]},
	"acolito": {"cabelos": ["Ondas prateadas", "Crespo rente"], "roupas": ["Hábito e estola", "Sobrepeliz de romaria"]},
	"atirador": {"cabelos": ["Coque cacheado baixo", "Cachos soltos curtos"], "roupas": ["Colete do cais", "Jaqueta de viagem"]},
}

var jogador: Player
const PreviaFigurino := preload("res://scripts/ui/previa_figurino.gd")
var _amostra := PreviaFigurino.new()

func montar(ator: Player) -> void:
	jogador = ator
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 16)
	var palco := Control.new()
	palco.custom_minimum_size = Vector2(145, 145)
	add_child(palco)
	_amostra.position = Vector2(72, 119)
	palco.add_child(_amostra)
	_amostra.visual.seguir_inventario()
	WorldState.aparencia_mudou.connect(_atualizar)
	var seletores := VBoxContainer.new()
	seletores.alignment = BoxContainer.ALIGNMENT_CENTER
	seletores.add_theme_constant_override("separation", 5)
	add_child(seletores)
	var cabelo := _seletor(seletores, "Cabelo", OPCOES[ator.classe_id].cabelos, ator.cabelo)
	var roupa := _seletor(seletores, "Traje", OPCOES[ator.classe_id].roupas, ator.roupa)
	cabelo.item_selected.connect(func(indice: int): ator.escolher_figurino(indice, ator.roupa))
	roupa.item_selected.connect(func(indice: int): ator.escolher_figurino(ator.cabelo, indice))
	ator.aparencia_alterada.connect(_atualizar)
	_atualizar()

func _seletor(pai: Control, nome: String, opcoes: Array, indice: int) -> OptionButton:
	var rotulo := Label.new()
	rotulo.text = nome
	rotulo.add_theme_font_size_override("font_size", 13)
	pai.add_child(rotulo)
	var lista := OptionButton.new()
	lista.name = nome
	for opcao in opcoes:
		lista.add_item(opcao)
	lista.select(indice)
	lista.custom_minimum_size.x = 210
	pai.add_child(lista)
	return lista

func _atualizar() -> void:
	_amostra.figurino(jogador.classe_id, jogador.cabelo, jogador.roupa)
	_amostra.set_look(jogador.look)
	_amostra.tocar(1, "repouso", 0.0)
