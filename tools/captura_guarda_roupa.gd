extends SceneTree
## Capturas do guarda-roupa e dos mascotes (usado para documentar o sistema de cosmeticos).
## Uso: xvfb-run godot --path . -s tools/captura_guarda_roupa.gd -- <pasta_saida>

var out := "user://capturas_cosmeticos"
var main: Node

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func shot(name: String) -> void:
	for i in 3:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(out + "/" + name + ".png")
	print("captura ", name)

func _run() -> void:
	await create_timer(0.5).timeout
	main.comecar_rapido()  # pula a tela de criacao de personagem e o prologo (vai a greve)
	await create_timer(1.2).timeout  # a troca de mapa para o porto escurece a tela
	main.dialogue.visible = false
	main.open_wardrobe()
	await create_timer(0.4).timeout
	await shot("10_guarda_roupa_padrao")
	var gr: GuardaRoupa = main._wardrobe
	gr.look = {"visual": "camadas", "corpo": "mago", "cabeca": "mago", "topo": "cartola", "meio": "oculos", "baixo": "bigode",
		"costas": "capa_mago", "arma": "garrucha", "tinta": {"corpo": "#5a3470", "costas": "#a8322a", "cabeca": "#d8d2c4"}, "pele": 1}
	gr.mascote = "carcara"
	gr._apply()
	gr._refresh_rows()
	gr._dir = 1
	await create_timer(0.3).timeout
	await shot("11_guarda_roupa_barao")
	gr.look = {"visual": "camadas", "corpo": "barbaro", "cabeca": "barbaro", "topo": "chapeu_palha", "baixo": "lenco",
		"costas": "capa_barbaro", "arma": "garrucha", "tinta": {"corpo": "#d8d2c4", "topo": "#d0a23a"}, "pele": 5}
	gr.mascote = "cachorro"
	gr._apply()
	gr._refresh_rows()
	gr._dir = 3
	await create_timer(0.3).timeout
	await shot("12_guarda_roupa_jangadeiro")
	gr.close()
	await create_timer(0.8).timeout
	main.player.position += Vector2(120, 60)
	await create_timer(1.2).timeout
	await shot("13_mascote_no_mundo")
	quit()
