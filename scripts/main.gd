extends Node2D
## Monta a demo: mapa do porto, jogador, NPCs, camera, interface e questline.

var level: Level
var world: Node2D
var player: Player
var camera: Camera2D
var hud: Hud
var dialogue: DialogueBox
var quest: QuestGreve
var night: CanvasModulate
var _shake := 0.0
var _started := false
var _title: CanvasLayer
var _help: CanvasLayer

const NIGHT := Color(0.22, 0.24, 0.38)
const DARK := Color(0.24, 0.15, 0.26)

func _ready() -> void:
	randomize()
	WorldState.reset()  # a demo sempre comeca do zero (o save existe para o coop/online)
	Personagem.reset()  # e com personagem novo (criado na tela de criacao)
	night = CanvasModulate.new()
	night.color = NIGHT
	add_child(night)

	level = Level.new()
	add_child(level)
	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	add_child(world)
	level.build("res://data/porto.txt", world)

	player = Player.new()
	player.position = level.markers.S[0]
	world.add_child(player)
	var pl := PointLight2D.new()
	pl.texture = Level._light_texture()
	pl.color = Color(1.0, 0.85, 0.6)
	pl.energy = 0.55
	pl.texture_scale = 1.4
	pl.position = Vector2(0, -30)
	player.add_child(pl)

	camera = Camera2D.new()
	camera.zoom = Vector2(1.5, 1.5)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)

	_spawn_npcs()
	_spawn_fauna()
	_update_pet()
	WorldState.aparencia_mudou.connect(_update_pet)

	hud = Hud.new()
	hud.player = player
	add_child(hud)
	dialogue = DialogueBox.new()
	add_child(dialogue)

	quest = QuestGreve.new()
	add_child(quest)
	quest.setup(self)
	quest.npcs = _npcs
	quest.mesa = _mesa

	Events.screen_shake.connect(func(s): _shake = maxf(_shake, s))
	Events.dialogue_requested.connect(_on_dialogo_comecou)
	Events.actor_damaged.connect(_on_damage_number)
	_make_title()
	_make_help()
	var pk := _PauseKey.new()
	pk.cb = _toggle_pause
	add_child(pk)
	set_controls(false)

var _npcs := {}
var _mesa: Interactable
var _pet: Fauna
var _wardrobe: GuardaRoupa
var _criacao: CriacaoPersonagem
var _ficha: FichaPersonagem
var _end_card: CanvasLayer

## Animais do porto: um vira-lata caramelo com os jangadeiros, um carcara rondando o cais
## e um bode perto da Tia Simoa. Sao so ambientacao (sem combate) nesta demo.
func _spawn_fauna() -> void:
	var spots := [
		["cachorro", "vagar", level.markers.j[0] + Vector2(60, 30)],
		["carcara", "voar", level.markers.D[0] + Vector2(-40, -20)],
		["bode", "vagar", level.markers.T[0] + Vector2(110, 40)],
	]
	for s in spots:
		var f := Fauna.new()
		f.especie = s[0]
		f.modo = s[1]
		f.position = s[2]
		world.add_child(f)

## Mascote cosmetico: segue o jogador conforme a aparencia escolhida no guarda-roupa.
func _update_pet() -> void:
	var especie: String = WorldState.aparencia().get("mascote", "")
	if _pet and is_instance_valid(_pet) and (_pet.especie != especie):
		_pet.queue_free()
		_pet = null
	if especie != "" and _pet == null:
		_pet = Fauna.new()
		_pet.especie = especie
		_pet.modo = "mascote"
		_pet.dono = player
		_pet.position = player.position + Vector2(-30, 14)
		world.add_child(_pet)

func open_wardrobe() -> void:
	if _wardrobe != null or not _started or _ficha != null or _end_card != null or dialogue.active:
		return
	_wardrobe = GuardaRoupa.new()
	_wardrobe.player = player
	_wardrobe.fechou.connect(func():
		_wardrobe = null
		get_tree().paused = false
		_devolver_controles())
	set_controls(false)
	add_child(_wardrobe)
	get_tree().paused = Session.mode == Session.Mode.OFFLINE  # como a ficha: ninguem apanha parado

# --- personagem ----------------------------------------------------------------
## Tela de criacao (depois da tela de titulo). Ao confirmar, a demo comeca.
func abrir_criacao() -> void:
	if _started or _criacao != null:
		return
	if _title:
		_title.queue_free()
		_title = null
	_criacao = CriacaoPersonagem.new()
	_criacao.confirmada.connect(comecar)
	add_child(_criacao)

## Aplica o personagem criado no mundo e comeca a questline.
func comecar(_ficha_criada: Dictionary, look: Dictionary) -> void:
	_criacao = null
	if _title:
		_title.queue_free()
		_title = null
	WorldState.set_aparencia(look)
	player.apply_look(WorldState.aparencia())
	Personagem.aplicar_no_mundo()
	Personagem.save()
	player.atualizar_ficha()
	player.hp = player.max_hp
	_started = true
	set_controls(true)
	quest.start()

## Atalho para ferramentas e testes: cria com as sugestoes e comeca (sem a tela).
func comecar_rapido(nome := "Benedito", origem := "jangadeiro") -> void:
	var ficha := {"nome": nome, "tratamento": "ele", "classe": "atirador", "origem": origem, "casa_de_fora": "studart", "atributos": Personagem.classe("atirador").sugestao.duplicate()}
	var erro := Personagem.criar(ficha)
	if erro != "":
		push_error("comecar_rapido: " + erro)
		return
	if _criacao:
		_criacao.queue_free()
	comecar(ficha, WorldState.aparencia())

## Ficha do personagem: aba 0 = atributos (P), aba 1 = habilidades (K).
## Pausa o jogo enquanto esta aberta (so no modo offline; no coop o mundo segue).
func abrir_ficha(aba := 0) -> void:
	if not _started or _ficha != null or _wardrobe != null or _end_card != null or dialogue.active or _help.visible:
		return
	_ficha = FichaPersonagem.new()
	_ficha.aba_inicial = aba
	_ficha.fechou.connect(func():
		_ficha = null
		get_tree().paused = false
		_devolver_controles())
	set_controls(false)
	add_child(_ficha)
	get_tree().paused = Session.mode == Session.Mode.OFFLINE

## Devolve o controle ao fechar uma janela, a nao ser que um dialogo ou o cartao final esteja na tela.
func _devolver_controles() -> void:
	set_controls(not dialogue.active and _end_card == null and _ficha == null and _wardrobe == null)

## Um dialogo que comeca (ex.: depois de um temporizador) fecha a ficha e o guarda-roupa.
func _on_dialogo_comecou(_id: String) -> void:
	if _ficha:
		_ficha.close()
	if _wardrobe:
		_wardrobe.close()
	if _help.visible:
		_help.visible = false
		get_tree().paused = false

func _spawn_npcs() -> void:
	_npcs.simoa = _npc("simoa", "tia_simoa", "Tia Simoa", level.markers.T[0], 0, "Falar com Tia Simoa")
	_npcs.dragao = _npc("dragao", "dragao", "Francisco, o Dragão do Mar", level.markers.D[0], 0, "Falar com o Dragão do Mar")
	_npcs.joana = _npc("joana", "joana", "Joana Quitéria", level.markers.O[0], 1, "Falar com Joana")
	var i := 0
	for pos in level.markers.j:
		_npc("jangadeiro", "jangadeiro", "Jangadeiro", pos, 0, "Falar com o jangadeiro")
		i += 1
	_mesa = Interactable.new()
	_mesa.interact_id = "mesa"
	_mesa.prompt = "Ler o livro-caixa"
	_mesa.marker_height = 60.0
	_mesa.position = level.markers.M[0]
	world.add_child(_mesa)

func _npc(id: String, sheet: String, nome: String, pos: Vector2, facing: int, prompt: String) -> Npc:
	var n := Npc.new()
	n.interact_id = id
	n.sheet = sheet
	n.display_name = nome
	n.base_facing = facing
	n.prompt = prompt
	n.position = pos
	world.add_child(n)
	return n

func spawn_enemy(kind: String, pos: Vector2) -> Enemy:
	var e := Enemy.new()
	e.kind = kind
	e.loot_table = "rifle" if kind == "capanga_rifle" else kind
	e.position = pos
	world.add_child(e)
	return e

var _controles_pedidos := false

## Liga ou desliga o controle do jogador. Ao ligar, espera um quadro: a tecla que fechou
## um dialogo ou uma janela (G, Espaco, clique) nao pode virar acao no jogo.
func set_controls(on: bool) -> void:
	_controles_pedidos = on
	if not on:
		player.controls_enabled = false
		return
	await get_tree().process_frame
	await get_tree().physics_frame
	if _controles_pedidos:
		player.controls_enabled = _started

func set_darkness(dark: bool) -> void:
	var tw := create_tween()
	tw.tween_property(night, "color", DARK if dark else NIGHT, 1.2)

func say_bark(id: String) -> void:
	var d: Dictionary = dialogue.db.get(id, {})
	for l in d.get("linhas", []):
		Events.toast.emit("%s: \"%s\"" % [l.quem, l.texto])

func _process(delta: float) -> void:
	# tremida de tela
	if _shake > 0.0:
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
		_shake = maxf(0.0, _shake - delta * 30.0)
	else:
		camera.offset = Vector2.ZERO

func _physics_process(_delta: float) -> void:
	# interacao mais proxima (no passo de fisica, junto com a leitura de entrada)
	hud.prompt = ""
	if player.controls_enabled and player.alive:
		var best: Interactable = null
		for it in get_tree().get_nodes_in_group("interagiveis"):
			if it.in_range(player.global_position):
				best = it
				break
		if best:
			hud.prompt = best.prompt
			if player.current_input.just("interagir"):
				Events.interacted.emit(player.player_id, best.interact_id)

func _toggle_pause() -> void:
	if not _started or _ficha != null or _wardrobe != null or _end_card != null or dialogue.active:
		return
	_help.visible = not _help.visible
	get_tree().paused = _help.visible

class _PauseKey extends Node:
	var cb: Callable
	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("pausa"):
			cb.call()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _started and _wardrobe == null and _ficha == null and event.is_action_pressed("guarda_roupa") and not get_tree().paused:
		open_wardrobe()
		get_viewport().set_input_as_handled()
		return
	if _started and _ficha == null and not get_tree().paused:
		if event.is_action_pressed("ficha") or event.is_action_pressed("habilidades"):
			abrir_ficha(0 if event.is_action_pressed("ficha") else 1)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("nivel_teste"):
			# so para testar a progressao no prototipo: sobe 1 nivel
			Personagem.ganhar_xp(Personagem.xp_para_proximo() - int(Personagem.data.xp), "teste (F9)")
			get_viewport().set_input_as_handled()
			return
	if not _started and _criacao == null and (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		abrir_criacao()
		get_viewport().set_input_as_handled()

# --- numeros de dano ------------------------------------------------------------
func _on_damage_number(actor: Node, amount: int, crit: bool) -> void:
	if amount <= 0:
		return
	var l := Label.new()
	l.text = str(amount) + ("!" if crit else "")
	var col := Color(1, 0.35, 0.3) if actor == player else (Color(1, 0.8, 0.2) if crit else Color(1, 1, 1))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_font_size_override("font_size", 18 if crit else 14)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	l.material = mat
	l.z_index = 20
	l.position = actor.global_position + Vector2(randf_range(-18, 6), -112)
	add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 30, 0.7)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)

# --- telas ------------------------------------------------------------------------
func _panel_layer(lines: Array, bg := 0.75) -> CanvasLayer:
	var cl := CanvasLayer.new()
	cl.layer = 30
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	var rect := ColorRect.new()
	rect.color = Color(0.02, 0.02, 0.04, bg)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(rect)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	vb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vb.grow_vertical = Control.GROW_DIRECTION_BOTH
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(vb)
	for ln in lines:
		var l := Label.new()
		l.text = ln[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", ln[1])
		l.add_theme_color_override("font_color", ln[2])
		vb.add_child(l)
	add_child(cl)
	return cl

const GOLD := Color(0.95, 0.75, 0.35)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)

func _make_title() -> void:
	_title = _panel_layer([
		["EINHENHAR SAGA", 46, GOLD],
		["Terra da Luz: A Greve do Porto", 22, PALE],
		["Fortaleza, 1850. Um Ceará onde os deuses antigos morreram e viraram combustível.", 15, GREY],
		["", 10, GREY],
		["WASD ou botão direito: andar     Mouse: mirar     Botão esquerdo: atirar", 15, PALE],
		["Espaço: esquiva     Q, E, F (e T no nível 10): habilidades     R: recarregar (de novo na faixa dourada = perfeita)", 15, PALE],
		["1: Garrafada (cura)     G: falar e interagir     P: ficha     K: habilidades     Esc: controles", 15, PALE],
		["", 10, GREY],
		["Aperte qualquer tecla ou clique para criar seu personagem", 18, GOLD],
		["Demo de protótipo · arte provisória", 12, GREY],
	], 0.82)

func _make_help() -> void:
	_help = _panel_layer([
		["Pausado", 30, GOLD],
		["WASD ou botão direito: andar · Mouse: mirar · Botão esquerdo: atirar", 15, PALE],
		["Espaço: esquiva (fica invulnerável) · Q, E, F: habilidades da barra (T abre no nível 10)", 15, PALE],
		["P: ficha e atributos · K: árvore de habilidades (novas abrem a cada nível) · F9: sobe 1 nível (teste)", 15, PALE],
		["R: recarregar. Aperte R de novo quando o marcador passar na faixa dourada para a recarga perfeita.", 15, PALE],
		["1: Garrafada · G: interagir · C: guarda-roupa · Áreas vermelhas no chão avisam golpes: saia delas!", 15, PALE],
		["Esc para voltar", 15, GREY],
	])
	_help.visible = false

func show_end_card() -> void:
	var escolha := "o jornal da Sociedade Libertadora" if WorldState.choice("greve_livro_caixa") == "jornal" else "Dona Henriqueta Studart"
	var rep: Dictionary = WorldState.data.reputacao
	var card := _panel_layer([
		["\"No porto do Ceará não se embarcam mais escravos.\"", 22, GOLD],
		["Fim da demo · Terra da Luz continua", 16, PALE],
		["O livro-caixa foi para %s." % escolha, 15, PALE],
		["Reputação: Jangadeiros %+d · Sociedade Libertadora %+d · Casa Studart %+d" % [rep.jangadeiros, rep.sociedade_libertadora, rep.casa_studart], 14, GREY],
		["Réis: %d · Lume: %d" % [WorldState.item_count("reis"), WorldState.item_count("lume")], 14, GREY],
		["Esta escolha fica salva no seu mundo. Clique para continuar explorando.", 13, GREY],
	], 0.7)
	_end_card = card
	set_controls(false)
	await get_tree().create_timer(0.6).timeout
	while true:
		await get_tree().process_frame
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_SPACE):
			break
	card.queue_free()
	_end_card = null
	set_controls(not dialogue.active)
