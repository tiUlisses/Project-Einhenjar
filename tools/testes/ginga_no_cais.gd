extends Node
## Ensaio de jogador, kit e figura 3D. O dublê substitui apenas teclado e mouse.
## Cada PNG reúne seis quadros consecutivos de uma mesma passada no porto.
class ComandosDaRoda extends LocalInput:
	var entrada := PlayerInput.new()

	func poll(_world: Node2D) -> PlayerInput:
		return entrada

const QUADRO := Vector2i(196, 210)
const ANCORAS := preload("res://scripts/actors/visual_equipamento.gd")
var erros := PackedStringArray()
var saida: String

func _ready() -> void:
	call_deferred("_rodar")

func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() else OS.get_cache_dir().path_join("Einhenhar-ginga")
	if DirAccess.make_dir_recursive_absolute(saida) != OK:
		push_error("Falha ao criar a pasta de capturas da ginga.")
		get_tree().quit(1)
		return
	var jogo = preload("res://scenes/main.tscn").instantiate()
	add_child(jogo)
	await get_tree().process_frame
	jogo.iniciar_personagem("capoeirista", 0, 1, "Estiva", true, {"modo": "greve", "bolsa_de_ensaio": true})
	for i in 240:
		if jogo._started and jogo.mapa_atual == "porto" and jogo.porto and not jogo._fade.visible:
			break
		await get_tree().process_frame
	if not jogo._started or jogo.porto == null or not jogo.porto.elenco.has(jogo.player):
		push_error("O ensaio não entrou no cais 3D.")
		get_tree().quit(1)
		return
	var p: Player = jogo.player
	var comandos := ComandosDaRoda.new()
	p.input_source = comandos
	p.set_physics_process(false)
	p.set_process(false)
	p.controls_enabled = true
	jogo.hud.hide()
	jogo.camera.position_smoothing_enabled = false
	jogo.camera.zoom = Vector2(2.1, 2.1)
	p.position = jogo.level.cell_pos(Vector2i(20, 19))
	jogo.camera.force_update_scroll()
	# A frente da figura aponta para o sul. O passo à esquerda cruza a tela para leste.
	var origem := p.position
	Inventario.desequipar("arma")
	for modo: String in ["livre", "equipado"]:
		if modo == "equipado":
			for peca: Dictionary in Inventario.pecas():
				if peca.id == "navalha_de_roda":
					Inventario.equipar(int(peca.uid))
					break
			if not p.tem_navalha():
				erros.append("O ensaio não vestiu a navalha da mochila.")
		# R inicia a guarda. Trocamos o lado sem soltar a mira.
		comandos.entrada.aim = origem + Vector2.DOWN * 400.0
		comandos.entrada.pressed = {"recarregar": true}
		p._physics_process(1.0 / 60)
		comandos.entrada.pressed.clear()
		# O aviso de nível e a faísca de R ficariam sobre os punhos na primeira foto.
		for efeito in jogo.world.get_children():
			if efeito is EfeitoAnime or efeito is GPUParticles2D or efeito is CPUParticles2D:
				efeito.hide()
		for lado: String in ["esquerda", "direita"]:
			p.position = origem
			comandos.entrada.move = Vector2.RIGHT if lado == "esquerda" else Vector2.LEFT
			p._physics_process(1.0 / 60)
			if (p.position - origem).dot(comandos.entrada.move) <= 0.0:
				erros.append(modo + "/" + lado + ": não ocorreu deslocamento pelo comando lateral.")
			await _capturar(jogo, p, modo, lado)
		comandos.entrada.move = Vector2.ZERO
		p.kit.tick(3.0, comandos.entrada)
	for erro in erros:
		push_error(erro)
	print("Ginga no cais: 2 lados, 2 equipamentos, 24 poses, %d falhas." % erros.size())
	get_tree().quit(0 if erros.is_empty() else 1)

func _capturar(jogo, p: Player, modo: String, lado: String) -> void:
	var pose := "ginga_" + lado
	var folha := p.prefixo_atlas + "_ginga_" + modo
	var prancha := Image.create(QUADRO.x * 6, QUADRO.y, false, Image.FORMAT_RGBA8)
	var vistos := {}
	p._update_anim(0.0)
	if p.anime == null or p.anime.pose != pose or p.anime.folha != folha or p.facing != 2:
		erros.append(modo + "/" + lado + ": orientação, pose ou folha incorreta ao entrar no passo.")
		return
	var atlas := p.anime.texture.get_image()
	if atlas.is_compressed() and atlas.decompress() != OK:
		erros.append(folha + ": falha ao ler a textura importada.")
		return
	var ritmo := clampf(p.velocity.length() / p.speed, 0.65, 1.5)
	# Amostrar no meio do quadro evita arredondar sua fronteira para o vizinho.
	p._update_anim(fposmod(0.055 - p.anime._t, 0.11) / ritmo)
	for i in 6:
		p._update_anim(0.11 / ritmo)
		var celula := p.anime.frame_coords
		vistos[celula.x] = true
		var inicio := 12 if lado == "esquerda" else 18
		if celula.x < inicio or celula.x >= inicio + 6 or celula.y != 2:
			erros.append(folha + ": quadro alheio ao ciclo lateral.")
			return
		for mao in ["mao_direita", "mao_esquerda"]:
			var ponto := Vector2i(ANCORAS.ancora(folha, mao, celula.y, celula.x, pose))
			var recorte := Rect2i(celula * AnimeSprite.CELULA + ponto - Vector2i(3,3), Vector2i(7,7))
			if atlas.get_region(recorte).get_used_rect().size == Vector2i.ZERO:
				erros.append("%s, quadro %s: %s fora da figura." % [folha, celula, mao])
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var figura: Sprite3D = jogo.porto.elenco[p][1]
		var fonte := p.sprite_exibido()
		if not figura.is_visible_in_tree() or figura.texture != fonte.texture or figura.frame != fonte.frame:
			erros.append(folha + ": a projeção do cais divergiu do jogador.")
			return
		var centro: Vector2 = jogo.porto.camera.unproject_position(jogo.porto.elenco[p][0].global_position)
		var regiao := Rect2i(Vector2i(centro) - Vector2i(QUADRO.x / 2, QUADRO.y - 24), QUADRO)
		var tela := get_viewport().get_texture().get_image()
		if not Rect2i(Vector2i.ZERO, tela.get_size()).encloses(regiao):
			erros.append(folha + ": figura fora do enquadramento.")
			return
		var quadro := tela.get_region(regiao)
		quadro.convert(Image.FORMAT_RGBA8)
		prancha.blit_rect(quadro, Rect2i(Vector2i.ZERO, QUADRO), Vector2i(i * QUADRO.x, 0))
	if vistos.size() != 6:
		erros.append(folha + ": o passo não percorreu todos os seis quadros.")
	if prancha.save_png(saida.path_join("cais-ginga-%s-%s.png" % [lado, modo])) != OK:
		erros.append(folha + ": falha ao gravar captura.")
