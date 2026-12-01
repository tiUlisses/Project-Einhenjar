extends SceneTree
## Teste de fumaca: roda a demo inteira de forma automatica e salva capturas.
## Uso: xvfb-run godot --path . -s tools/smoke_test.gd -- <pasta_saida>

var out := "user://smoke"
var main: Node
var frame := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func shot(name: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out + "/" + name + ".png")
	print("captura ", name)

func wait(s: float) -> void:
	await create_timer(s).timeout

func key(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)

func advance_dialogue() -> void:
	var d = main.dialogue
	var guard := 0
	while d.active and guard < 80:
		guard += 1
		if d._choices.get_child_count() > 0:
			d._choices.get_child(0).pressed.emit()
		else:
			d._typing = false
			d._advanced.emit()
		await process_frame

func _run() -> void:
	await wait(0.5)
	await shot("01_titulo")
	await key(KEY_ENTER)
	await wait(0.6)
	await shot("02_cais")
	var p = main.player
	p.global_position = main.level.markers.T[0] + Vector2(40, 10)
	await wait(0.3)
	root.get_node("Events").interacted.emit(1, "simoa")
	await wait(0.6)
	await shot("03_dialogo")
	await advance_dialogue()
	await wait(1.0)
	# combate: atira no inimigo mais proximo ate a onda acabar
	var t := 0.0
	var shots_taken := 0
	while main.quest.stage() == QuestGreve.Etapa.DEFENDER and t < 90.0:
		var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
		p.hp = p.max_hp
		if alvo.size() > 0:
			var a = alvo[0]
			if p.global_position.distance_to(a.global_position) > 250:
				p.global_position = p.global_position.move_toward(a.global_position, 12.0)
			p._try_fire((a.global_position - p.global_position).normalized())
			if shots_taken == 0 and t > 2.0:
				p._buckshot((a.global_position - p.global_position).normalized())
				await wait(0.05)
				await shot("04_combate")
				shots_taken += 1
		await wait(0.1)
		t += 0.1
	print("etapa apos ondas: ", main.quest.stage(), " tempo ", t)
	for e in get_nodes_in_group("inimigos"):
		if e.alive: print("  vivo: ", e.kind, " ", e.global_position, " estado ", e.state)
	await wait(0.5)
	p.global_position = main.level.markers.D[0] + Vector2(40, 0)
	root.get_node("Events").interacted.emit(1, "dragao")
	await wait(0.3)
	await advance_dialogue()
	await wait(0.5)
	print("etapa: ", main.quest.stage())
	# armazem
	p.global_position = main.level.cell_pos(Vector2i(30, 6))
	t = 0.0
	while t < 30.0 and get_nodes_in_group("inimigos").filter(func(e): return e.alive).size() > 0:
		var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
		p.hp = p.max_hp
		if alvo.size() > 0:
			p._try_fire((alvo[0].global_position - p.global_position).normalized())
		await wait(0.1)
		t += 0.1
	await shot("05_armazem")
	p.global_position = main.level.markers.M[0] + Vector2(-40, 20)
	root.get_node("Events").interacted.emit(1, "mesa")
	await wait(0.4)
	await advance_dialogue()
	await wait(2.0)
	await shot("06_chefe")
	t = 0.0
	var boss = main.quest._boss
	var took := false
	while is_instance_valid(boss) and boss.alive and t < 120.0:
		p.hp = p.max_hp
		var bd: Vector2 = (boss.global_position - p.global_position).normalized()
		p._try_fire(bd)
		p._buckshot(bd)
		p._lume_cartridge(boss.global_position)
		if not took and boss.hp < boss.max_hp * 0.55:
			await shot("07_chefe_meio")
			took = true
		if p.global_position.distance_to(boss.global_position) < 120:
			p.global_position += (p.global_position - boss.global_position).normalized() * 6
		await wait(0.1)
		t += 0.1
	print("chefe morto? ", not is_instance_valid(boss) or not boss.alive, " em ", t)
	await wait(2.0)
	await advance_dialogue()
	await wait(0.5)
	p.global_position = main.level.markers.D[0] + Vector2(40, 0)
	root.get_node("Events").interacted.emit(1, "dragao")
	await wait(0.3)
	await advance_dialogue()
	await wait(1.0)
	await shot("08_final")
	print("etapa final: ", main.quest.stage(), " escolha: ", root.get_node("WorldState").choice("greve_livro_caixa"), " inv: ", root.get_node("WorldState").data.inventario)
	quit()
