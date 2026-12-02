class_name Diario
extends CanvasLayer
## Diario (J): a quest atual e o objetivo, o que ja foi feito, as escolhas que ficaram
## salvas no mundo, as manchetes da Gazeta do Lume e os itens de historia.

signal fechou

var missoes: Missoes
var _texto: RichTextLabel

const NOMES_ESCOLHA := {
	"prologo_abrigo": "Onde passou a noite dos tocados",
	"greve_livro_caixa": "Para onde foi o livro-caixa",
}
const VALORES := {
	"escola": "na escola", "brigada": "na Chefatura, com a Brigada do Oculto", "gabinete": "no Gabinete",
	"jornal": "o jornal da Sociedade Libertadora", "henriqueta": "Dona Henriqueta Studart",
}

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.04, 0.82)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var painel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.07, 0.97)
	sb.border_color = Color(0.75, 0.6, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	painel.add_theme_stylebox_override("panel", sb)
	painel.custom_minimum_size = Vector2(880, 600)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	cc.add_child(painel)
	_texto = RichTextLabel.new()
	_texto.bbcode_enabled = true
	_texto.scroll_active = true
	_texto.custom_minimum_size = Vector2(820, 560)
	_texto.add_theme_font_size_override("normal_font_size", 15)
	_texto.add_theme_font_size_override("bold_font_size", 17)
	_texto.add_theme_color_override("default_color", Color(0.9, 0.88, 0.82))
	painel.add_child(_texto)
	_texto.text = montar()

func montar() -> String:
	var t := "[b][color=#f2c060]Diário[/color][/b]   [color=#888](J ou Esc para fechar)[/color]\n\n"
	if missoes and missoes.titulo_atual() != "":
		t += "[b]Agora[/b]\n%s\n  • %s\n\n" % [missoes.titulo_atual(), missoes.objetivo_atual()]
	var feitas := missoes.concluidas() if missoes else []
	if feitas.size() > 0:
		t += "[b]Feito[/b]\n"
		for titulo in feitas:
			t += "  ✓ %s\n" % titulo
		t += "\n"
	var esc := ""
	for k in NOMES_ESCOLHA:
		var v := WorldState.choice(k)
		if v != "":
			esc += "  %s: %s\n" % [NOMES_ESCOLHA[k], VALORES.get(v, v)]
	if esc != "":
		t += "[b]Escolhas salvas no seu mundo[/b]\n" + esc + "\n"
	var manchetes: Array = WorldState.data.get("diario", {}).get("gazeta", [])
	if manchetes.size() > 0:
		t += "[b]Gazeta do Lume[/b]\n"
		for m in manchetes:
			t += "  [i]\"%s\"[/i]\n" % m
		t += "\n"
	var hist := ""
	for id in WorldState.data.inventario:
		var it := Contexto.item(id)
		if not it.is_empty() and int(WorldState.data.inventario[id]) > 0:
			hist += "  [b]%s[/b]: %s\n" % [it.nome, it.desc]
	if hist != "":
		t += "[b]Itens de história[/b]\n" + hist + "\n"
	var rep := ""
	for f in WorldState.data.reputacao:
		var v := int(WorldState.data.reputacao[f])
		if v != 0:
			rep += "  %s: %+d\n" % [Personagem.nome_faccao(f), v]
	if rep != "":
		t += "[b]Reputação[/b]\n" + rep
	return t

func close() -> void:
	fechou.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("diario") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		close()
