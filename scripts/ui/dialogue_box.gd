class_name DialogueBox
extends CanvasLayer
## Caixa de dialogo com efeito de maquina de escrever e escolhas.
## Uso: var escolha := await dialogue_box.play("id")
##
## Banco: data/dialogos.json mais todos os arquivos de data/dialogos/ (um ID repetido
## num arquivo de data/dialogos/ substitui o de data/dialogos.json).
## Cada dialogo: "linhas", "escolhas", "variantes" (a primeira cuja condicao passa),
## "gazeta" (manchete para o diario). Linhas, escolhas e variantes aceitam "se"
## (ver Contexto.cond). Escolhas aceitam "segue" (dialogo de resposta), "volta" (o menu
## volta sem a opcao) e "eco" (false: a opcao nao aparece como fala do protagonista).

signal _advanced
signal _chosen(choice: String)
signal gazeta(texto: String)

var db: Dictionary = {}
var active := false
var _panel: PanelContainer
var _name: Label
var _text: RichTextLabel
var _hint: Label
var _choices: VBoxContainer
var _typing := false
var _retrato: TextureRect
const RETRATOS := {
	"Tia Simoa": preload("res://assets/interface/tia_simoa.png"),
	"Joana Quitéria": preload("res://assets/interface/joana.png"),
	"Francisco, o Dragão do Mar": preload("res://assets/interface/dragao.png"),
	"Jangadeiro": preload("res://assets/interface/jangadeiro.png"),
	"O Cobrador": preload("res://assets/interface/cobrador.png"),
	"Sargento Hipólito Moreira": preload("res://assets/interface/prologo/hipolito.png"),
	"Damiana Rabelo": preload("res://assets/interface/prologo/damiana.png"),
	"Dr. Querino Bastos": preload("res://assets/interface/prologo/querino.png"),
	"Venâncio Sá": preload("res://assets/interface/prologo/venancio.png"),
	"Inspetor da Brigada": preload("res://assets/interface/prologo/inspetor.png"),
	"Olímpia Sales": preload("res://assets/interface/prologo/olimpia.png"),
	"Nicolau Sobreira": preload("res://assets/interface/prologo/nicolau.png"),
	"Dona Henriqueta Studart": preload("res://assets/interface/prologo/henriqueta.png"),
	"Menino do Mucuripe": preload("res://assets/interface/prologo/menino.png"),
	"Moradora do bairro": preload("res://assets/interface/prologo/moradora.png"),
	"Higino Portela": preload("res://assets/interface/prologo/higino.png"),
	"Jornaleiro da Gazeta": preload("res://assets/interface/prologo/jornaleiro.png"),
	"Feirante": preload("res://assets/interface/prologo/feirante.png"),
	"Crispim": preload("res://assets/interface/prologo/aluno_pouso.png"),
	"Macário": preload("res://assets/interface/prologo/aluno_seminario.png"),
	"Diógenes Cunha": preload("res://assets/interface/prologo/diogenes.png"),
}

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	db = carregar_banco()
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#172e33f8")
	sb.border_color = Color("#c5a46d")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -420
	_panel.offset_right = 420
	_panel.offset_top = -210
	_panel.offset_bottom = -40
	add_child(_panel)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	_panel.add_child(fila)
	_retrato = TextureRect.new()
	_retrato.custom_minimum_size = Vector2(96, 96)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(_retrato)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	fila.add_child(vb)
	_name = Label.new()
	_name.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	_name.add_theme_font_size_override("font_size", 18)
	vb.add_child(_name)
	_text = RichTextLabel.new()
	_text.fit_content = true
	_text.bbcode_enabled = true
	_text.custom_minimum_size = Vector2(0, 60)
	_text.add_theme_font_size_override("normal_font_size", 17)
	_text.add_theme_color_override("default_color", Color(0.92, 0.9, 0.85))
	var italico := FontVariation.new()
	italico.base_font = ThemeDB.fallback_font
	italico.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.2, 1), Vector2.ZERO)
	_text.add_theme_font_override("italics_font", italico)
	_text.add_theme_font_size_override("italics_font_size", 17)
	vb.add_child(_text)
	_choices = VBoxContainer.new()
	vb.add_child(_choices)
	_hint = Label.new()
	_hint.text = "Enter, Espaço ou clique para continuar"
	_hint.add_theme_font_size_override("font_size", 12)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_hint)
	_panel.visible = false

static func carregar_banco() -> Dictionary:
	var out: Dictionary = {}
	var base = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos.json"))
	if base is Dictionary:
		out = base
	var arquivos := DirAccess.get_files_at("res://data/dialogos")
	arquivos.sort()
	for f in arquivos:
		if not f.ends_with(".json"):
			continue
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/" + f))
		if not d is Dictionary:
			push_error("dialogos: JSON invalido em " + f)
			continue
		for k in d:
			if not String(k).begins_with("_"):
				out[k] = d[k]
	return out

## A entrada que vale agora: a primeira variante cuja condicao passa, ou a raiz.
## Um id "<id>@<classe>" (data/dialogos/classe_<classe>.json) substitui o dialogo na
## classe do personagem.
func _entrada(id: String) -> Dictionary:
	var achado = Contexto.por_classe(db, id)
	var d: Dictionary = achado if achado is Dictionary else {}
	for v in d.get("variantes", []):
		if Contexto.cond(v.get("se")):
			return v
	return d

func play(id: String) -> String:
	var d := _entrada(id)
	if d.is_empty() or (d.get("linhas", []).is_empty() and d.get("escolhas", []).is_empty()):
		push_warning("dialogo inexistente: " + id)
		return ""
	active = true
	_panel.visible = true
	Events.dialogue_requested.emit(id)
	var choice: String = await _tocar(d)
	_panel.visible = false
	active = false
	Events.dialogue_finished.emit(id, choice)
	return choice

## Toca linhas e escolhas de uma entrada; devolve o id da ultima escolha feita.
func _tocar(d: Dictionary) -> String:
	if d.has("gazeta") and Contexto.cond(d.get("gazeta_se")):
		gazeta.emit(Contexto.texto(d.gazeta))
	for line in d.get("linhas", []):
		if not Contexto.cond(line.get("se")):
			continue
		_show_line(line)
		await _advanced
	var opts: Array = d.get("escolhas", []).filter(func(o): return Contexto.cond(o.get("se")))
	var choice := ""
	while opts.size() > 0:
		var o: Dictionary = await _escolher(opts)
		choice = o.id
		if o.get("eco", true):
			_show_line({"quem": "{nome}", "texto": _sem_marca(Contexto.texto(o.texto))})
			await _advanced
		var seg: String = o.get("segue", "")
		if seg != "" and db.has(seg):
			var c2: String = await _tocar(_entrada(seg))
			if c2 != "":
				choice = c2
		if o.get("volta", false):
			opts.erase(o)
			continue
		break
	return choice

func _escolher(opts: Array) -> Dictionary:
	_hint.text = "Escolha uma opção (clique ou teclas 1 a %d)" % opts.size()
	for i in opts.size():
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, Contexto.texto(opts[i].texto)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var oid: String = opts[i].id
		b.pressed.connect(func(): _chosen.emit(oid))
		_choices.add_child(b)
	var escolhido: String = await _chosen
	for c in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()
	_hint.text = "Enter, Espaço ou clique para continuar"
	for o in opts:
		if o.id == escolhido:
			return o
	return opts[0]

## "[Vaqueiro] No sertao..." vira "No sertao..." quando a opcao aparece como fala.
static func _sem_marca(t: String) -> String:
	var r := RegEx.create_from_string("^\\[[^\\]]+\\]\\s*")
	return r.sub(t, "")

## Retrato de quem fala: os do Codex (assets/interface), os do elenco pelo nome do
## arquivo (ver _retrato_do_elenco) e, nas falas do protagonista, o rosto da folha da
## classe. Sem retrato, a caixa fica so com o nome.
func _retrato_de(quem: String, protagonista := false) -> Texture2D:
	if protagonista:
		var jogadores := get_tree().get_nodes_in_group("jogadores")
		if not jogadores.is_empty() and jogadores[0].get("retrato") is Texture2D:
			return jogadores[0].retrato
		return null
	var do_elenco := _retrato_do_elenco(quem)
	return do_elenco if do_elenco else RETRATOS.get(quem)

static var _elenco: Dictionary = {}
static var _retratos_achados: Dictionary = {}

## Retrato de um NPC do elenco (data/npcs.json e data/npcs/) sem mexer em codigo: o
## arquivo do campo "retrato" do NPC ou, sem ele, assets/interface/retrato_<id>.png.
## A variante da escola vem antes: Damiana no Seminario procura retrato_damiana_acolito
## e depois retrato_damiana; o mestre da Academia, so retrato_hipolito_espadachim.
## Pedido de arte em docs/arte/pedidos/npcs.md.
func _retrato_do_elenco(quem: String) -> Texture2D:
	if quem == "":
		return null
	var classe := String(Personagem.data.get("classe", ""))
	var chave := quem + "@" + classe
	if _retratos_achados.has(chave):
		return _retratos_achados[chave]
	if _elenco.is_empty():
		_elenco = Contexto.ler_banco("res://data/npcs.json", "res://data/npcs")
	var ids: Array = []
	for k in _elenco:
		var id := String(k)
		var v = _elenco[k]
		if not (v is Dictionary) or String(v.get("nome", "")) != quem:
			continue
		if "@" in id and not id.ends_with("@" + classe):
			continue
		if id.ends_with("@" + classe):
			ids.push_front(id)
		else:
			ids.append(id)
	var tex: Texture2D = null
	for item in ids:
		var id: String = String(item)
		var npc: Dictionary = _elenco[id]
		var arquivos: Array = []
		if npc.has("retrato"):
			arquivos.append(String(npc["retrato"]))
		arquivos.append("retrato_" + id.replace("@", "_"))
		# o retrato da base so vale para a mesma pessoa (Damiana), nao para o outro mestre
		var base: String = id.get_slice("@", 0)
		if base != id and String(_elenco.get(base, {}).get("nome", "")) == quem:
			arquivos.append("retrato_" + base)
		for a in arquivos:
			var caminho := String(a)
			if not caminho.begins_with("res://"):
				caminho = "res://assets/interface/%s.png" % caminho
			if ResourceLoader.exists(caminho) or FileAccess.file_exists(caminho):
				tex = Actor.carregar_textura(caminho)
				break
		if tex:
			break
	_retratos_achados[chave] = tex
	return tex

func _show_line(line: Dictionary) -> void:
	var falante: String = line.get("quem", "")
	var who := Contexto.texto(falante)
	_retrato.texture = _retrato_de(who, falante == "{nome}")
	_retrato.visible = _retrato.texture != null
	_name.text = who if who != "" else "—"
	_name.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35) if who != "" else Color(0.6, 0.7, 0.8))
	_text.text = Contexto.texto(line.get("texto", ""))
	if who == "":
		_text.text = "[i]" + _text.text + "[/i]"
	_text.visible_ratio = 0.0
	_typing = true
	var tw := create_tween()
	tw.tween_property(_text, "visible_ratio", 1.0, clampf(_text.get_parsed_text().length() / 55.0, 0.3, 2.5))
	tw.finished.connect(func(): _typing = false)

func _unhandled_input(event: InputEvent) -> void:
	if not active or _choices.get_child_count() > 0:
		if active and event is InputEventKey and event.pressed and not event.echo:
			var n: int = event.physical_keycode - KEY_1
			if n >= 0 and n < _choices.get_child_count():
				_choices.get_child(n).pressed.emit()
				get_viewport().set_input_as_handled()
		return
	var adv := false
	if event is InputEventKey and event.pressed and not event.echo:
		adv = event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_G]
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		adv = true
	if adv:
		get_viewport().set_input_as_handled()
		if _typing:
			_text.visible_ratio = 1.0
			_typing = false
		else:
			_advanced.emit()
