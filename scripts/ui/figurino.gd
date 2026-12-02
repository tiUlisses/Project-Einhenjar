extends HBoxContainer
## Guarda-roupa do menu de pausa. A prévia usa a mesma textura do personagem no cais.

const OPCOES := {
	"espadachim": {"cabelos": ["Coque alto com fita", "Trança lateral"], "roupas": ["Dólmã da Academia", "Gibão de estrada"]},
	"mago": {"cabelos": ["Cachos de cobre", "Risca lateral"], "roupas": ["Casaca do Gabinete", "Pelerine de pesquisador"]},
	"arqueiro": {"cabelos": ["Cachos com lenço", "Duas tranças"], "roupas": ["Capa de mateiro", "Jaleco de batedor"]},
	"acolito": {"cabelos": ["Ondas prateadas", "Crespo rente"], "roupas": ["Hábito e estola", "Sobrepeliz de romaria"]},
	"atirador": {"cabelos": ["Coque cacheado baixo", "Cachos soltos curtos"], "roupas": ["Colete do cais", "Jaqueta de viagem"]},
}

var jogador: Player
var _amostra := TextureRect.new()

func montar(ator: Player) -> void:
	jogador = ator
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 16)
	_amostra.custom_minimum_size = Vector2(145, 145)
	_amostra.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_amostra.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_amostra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_amostra)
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
	# a folha anime da classe: o primeiro quadro de repouso na vista sudeste
	if jogador.anime == null or jogador.anime.texture == null:
		return
	var quadro := AtlasTexture.new()
	quadro.atlas = jogador.anime.texture
	var lado := float(Actor.CELULA_COMPACTA)
	quadro.region = Rect2(0, lado, lado, lado)
	_amostra.texture = quadro
