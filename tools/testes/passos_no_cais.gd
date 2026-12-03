extends RefCounted
## Percorre um ciclo por direção com o jogador real. Fotografa os dois apoios opostos.
class EntradaDePasso extends LocalInput:
	var entrada := PlayerInput.new()
	func poll(_world: Node2D) -> PlayerInput:
		return entrada

const RECORTE := Vector2i(180, 246)
const PIVO := Vector2i(90, 222)

static func conferir(jogo, p: Player, pasta: String, erros: PackedStringArray) -> void:
	var origem := p.position
	var orientacao := p.facing
	var fonte_original := p.input_source
	var comando_original := p.current_input
	var controles := p.controls_enabled
	var hud_visivel: bool = jogo.hud.visible
	jogo.hud.hide()
	var comando := EntradaDePasso.new()
	p.input_source = comando
	p.controls_enabled = true
	var centro_do_ensaio: Vector2 = jogo.level.cell_pos(Vector2i(20, 19))
	var prancha := Image.create(RECORTE.x * 8, RECORTE.y * 2, false, Image.FORMAT_RGBA8)
	for direcao in 8:
		p.position = centro_do_ensaio
		comando.entrada.move = Vector2.from_angle(direcao * PI / 4.0)
		p._physics_process(1.0 / 60.0)
		jogo.camera.force_update_scroll()
		p._update_anim(0.0)
		if p.anime == null or p.anime.pose != "andar" or p.facing != direcao:
			erros.append("%s: o comando de marcha %d não abriu a pose correspondente." % [p.classe_id, direcao])
			continue
		var ciclo: Vector3i = AnimeSprite.POSES["andar"]
		var periodo := ciclo.z / 1000.0
		var ritmo := clampf(p.velocity.length() / 140.0, 0.6, 1.8)
		p._update_anim(fposmod(periodo * 0.5 - p.anime._t, periodo) / ritmo)
		var vistos := {}
		for i in ciclo.y:
			p._update_anim(periodo / ritmo)
			var celula := p.anime.frame_coords
			var fase := celula.x - ciclo.x
			if celula.y != direcao or fase < 0 or fase >= ciclo.y:
				erros.append("%s: quadro %s fora da passada %d." % [p.classe_id, celula, direcao])
				break
			vistos[fase] = true
			if fase != 0 and fase != 3:
				continue
			await p.get_tree().process_frame
			await p.get_tree().process_frame
			await RenderingServer.frame_post_draw
			var figura: Sprite3D = jogo.porto.elenco[p][1]
			var fonte := p.sprite_exibido()
			if not figura.is_visible_in_tree() or figura.texture != fonte.texture or figura.frame != fonte.frame:
				erros.append("%s: a figura projetada divergiu do ator em %s." % [p.classe_id, celula])
				continue
			var apoio: Vector2 = jogo.porto.camera.unproject_position(jogo.porto.elenco[p][0].global_position)
			var regiao := Rect2i(Vector2i(apoio) - PIVO, RECORTE)
			var tela: Image = jogo.get_viewport().get_texture().get_image()
			if not Rect2i(Vector2i.ZERO, tela.get_size()).encloses(regiao):
				erros.append("%s: figura fora do enquadramento na vista %d." % [p.classe_id, direcao])
				continue
			var recorte := tela.get_region(regiao)
			recorte.convert(Image.FORMAT_RGBA8)
			prancha.blit_rect(recorte, Rect2i(Vector2i.ZERO, RECORTE), Vector2i(direcao * RECORTE.x, 0 if fase == 0 else RECORTE.y))
		if vistos.size() != ciclo.y:
			erros.append("%s: ciclo incompleto na vista %d." % [p.classe_id, direcao])
	if prancha.save_png(pasta.path_join("marcha-" + p.classe_id + ".png")) != OK:
		erros.append("Falha ao gravar a caminhada de " + p.classe_id)
	p.position = origem
	p.velocity = Vector2.ZERO
	p.facing = orientacao
	p.input_source = fonte_original
	p.current_input = comando_original
	p.controls_enabled = controles
	p._update_anim(0.0)
	jogo.camera.force_update_scroll()
	jogo.hud.visible = hud_visivel
