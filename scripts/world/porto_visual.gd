extends Node3D
## Câmera e volumes do porto. A missão e a física usam o mesmo chão isométrico.
const MAPA := preload("res://assets/porto_3d/fortaleza.glb")
const PIXELS_POR_METRO := 45.254834
var camera_mundo: Camera2D
var grade: TileMapLayer
var camera := Camera3D.new()
var sol := DirectionalLight3D.new()
var ambiente := Environment.new()
var elenco: Dictionary = {}
const FIGURA_NO_PISO := preload("res://assets/porto_3d/figura_no_piso.gdshader")
const PROJECAO := preload("res://assets/porto_3d/sombra_projetada.gdshader")
const CONTATO := preload("res://assets/porto_3d/sombra_contato.gdshader")
var plano_contato := PlaneMesh.new()
var tinta_projecao := 0.21
var luzes_patio: Array[OmniLight3D] = []
var origem: Vector2
var _mundo: Node2D

func montar(nivel: Level, mundo: Node2D, controle: Camera2D) -> void:
	camera_mundo = controle
	grade = nivel.ground
	origem = nivel.cell_pos(Vector2i.ZERO)
	process_priority = 90
	var cenario := MAPA.instantiate()
	add_child(cenario)
	var mar := cenario.find_child("Mar", true, false) as MeshInstance3D
	if mar:
		var material_agua := ShaderMaterial.new()
		material_agua.shader = preload("res://assets/porto_3d/mare.gdshader")
		mar.material_override = material_agua
	var ceu := WorldEnvironment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("#719894")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("#acbdd7")
	ambiente.ambient_light_energy = 0.63
	ceu.environment = ambiente
	add_child(ceu)
	sol.rotation_degrees = Vector3(-53, -29, 0)
	sol.light_color = Color("#d5c8ca")
	sol.light_energy = 0.69
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 58.0
	add_child(sol)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 160.0
	add_child(camera)
	camera.current = true
	grade.visible = false
	for objeto in mundo.get_children():
		if objeto is Sprite2D:
			objeto.hide()
		else:
			_registrar(objeto)
	_mundo = mundo
	mundo.child_entered_tree.connect(_entrada)
	for z in nivel.size.y:
		for x in nivel.size.x:
			if nivel.grid[z][x] == "L":
				var lampiao := OmniLight3D.new()
				lampiao.position = Vector3(x + 0.26, 1.72, z)
				lampiao.light_color = Color("#ffdbac")
				lampiao.light_energy = 0.8
				lampiao.omni_range = 4.3
				add_child(lampiao)
				if x >= 28 and z <= 12:
					luzes_patio.append(lampiao)
	_atualizar_camera()

func _entrada(objeto: Node) -> void:
	if objeto is Actor or objeto is Npc or objeto is Fauna or objeto.has_method("figuras_da_manada"):
		objeto.ready.connect(_registrar.bind(objeto), CONNECT_ONE_SHOT)

func _material_sombra(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

func _sincronizar_figura(fonte: Sprite2D, recorte: Sprite3D, projecao: Sprite3D) -> void:
	var escala := Vector3(fonte.scale.x, fonte.scale.y, 1.0)
	var tamanho := fonte.texture.get_size() / Vector2(fonte.hframes, fonte.vframes)
	var centro := fonte.offset if fonte.centered else fonte.offset + tamanho * 0.5
	for plano: Sprite3D in [recorte, projecao]:
		plano.frame = 0
		plano.texture = fonte.texture
		plano.hframes = fonte.hframes
		plano.vframes = fonte.vframes
		plano.offset = Vector2(centro.x, -centro.y)
		plano.frame = fonte.frame
	recorte.scale = escala
	var figura := recorte.material_override as ShaderMaterial
	if figura != null:
		figura.set_shader_parameter("folha", fonte.texture)
	var luz := -sol.global_transform.basis.z
	var deslocamento := Vector3(luz.x, 0, luz.z) / maxf(0.1, -luz.y)
	var lateral := Vector3(1, 0, -1).normalized()
	# Cada pixel acima do pé se afasta pela direção em que os raios atingem o chão.
	projecao.basis = Basis(lateral * escala.x, deslocamento * escala.y, Vector3.UP)
	var material := projecao.material_override as ShaderMaterial
	material.set_shader_parameter("folha", fonte.texture)

## A figura 3D copia `sprite_exibido()`: a folha do corpo ou, com camadas de equipamento
## (scripts/actors/visual_equipamento.gd), a figura composta num SubViewport, com chapeu,
## arma e capa; a sombra projetada sai da mesma textura. _process troca a fonte quando ela muda.
func _registrar(objeto: Node) -> void:
	if objeto.has_method("figuras_da_manada"):
		for figura in objeto.figuras_da_manada():
			_registrar(figura)
		return
	var fonte: Sprite2D
	if objeto.has_method("sprite_exibido"):
		fonte = objeto.sprite_exibido()
	elif objeto is Fauna:
		fonte = objeto.sprite.sprite_unico()
	if fonte == null:
		return  # conjunto em camadas sem folha unica: fica desenhado em 2D
	objeto.no_porto_3d = true
	var suporte := Node3D.new()
	var recorte := Sprite3D.new()
	recorte.pixel_size = 1.0 / PIXELS_POR_METRO
	recorte.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	recorte.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	recorte.shaded = true
	recorte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	recorte.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	var figura := ShaderMaterial.new()
	figura.shader = FIGURA_NO_PISO
	recorte.material_override = figura

	var projecao := Sprite3D.new()
	projecao.pixel_size = recorte.pixel_size
	projecao.material_override = _material_sombra(PROJECAO)
	projecao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	projecao.position.y = 0.060

	var pe := MeshInstance3D.new()
	plano_contato.size = Vector2(0.67, 0.45)
	pe.mesh = plano_contato
	pe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pe.material_override = _material_sombra(CONTATO)
	pe.position.y = 0.061
	pe.scale = Vector3(fonte.scale.x, 1, fonte.scale.y)
	suporte.add_child(pe)
	suporte.add_child(projecao)
	suporte.add_child(recorte)
	add_child(suporte)
	_sincronizar_figura(fonte, recorte, projecao)
	suporte.position = _chao(objeto.global_position)
	fonte.hide()
	elenco[objeto] = [suporte, recorte, fonte, projecao, pe]
	objeto.tree_exiting.connect(func():
		elenco.erase(objeto)
		suporte.queue_free(), CONNECT_ONE_SHOT)

func _chao(p: Vector2) -> Vector3:
	var d := p - origem
	return Vector3(d.x / 64.0 + d.y / 32.0, 0.0, d.y / 32.0 - d.x / 64.0)

func _atualizar_camera() -> void:
	var tela := get_viewport().get_visible_rect().size
	var centro := get_viewport().get_canvas_transform().affine_inverse() * (tela * 0.5)
	var alvo := _chao(centro)
	camera.size = tela.y / (PIXELS_POR_METRO * camera_mundo.zoom.y)
	camera.position = alvo + Vector3(25.0, 20.412415, 25.0)
	camera.look_at(alvo, Vector3.UP)

func _process(_delta: float) -> void:
	if camera_mundo == null:
		return
	_atualizar_camera()
	for objeto: Node2D in elenco:
		var itens: Array = elenco[objeto]
		var suporte: Node3D = itens[0]
		var recorte: Sprite3D = itens[1]
		var fonte: Sprite2D = itens[2]
		suporte.position = _chao(objeto.global_position)
		suporte.visible = objeto.is_visible_in_tree()
		if objeto is Actor:
			var exibido: Sprite2D = objeto.sprite_exibido()
			if exibido != null:
				fonte = exibido
				itens[2] = fonte
		var projecao: Sprite3D = itens[3]
		var pe: MeshInstance3D = itens[4]
		if recorte.texture != fonte.texture or recorte.hframes != fonte.hframes:
			_sincronizar_figura(fonte, recorte, projecao)
		var contato := 1.0
		if objeto is Fauna or (objeto is Invocacao and objeto.voa):
			var centro := fonte.offset + fonte.texture.get_size() / Vector2(fonte.hframes, fonte.vframes) * 0.5
			var elevacao: float = maxf(-objeto.sprite.position.y, 0.0)
			recorte.offset.y = -centro.y + elevacao
			# Converte a altura desenhada em altura de mundo para projetar a ave no chão.
			var altura := elevacao * recorte.pixel_size * recorte.scale.y / camera.global_transform.basis.y.y
			var raio := -sol.global_transform.basis.z
			projecao.position.x = altura * raio.x / -raio.y
			projecao.position.z = altura * raio.z / -raio.y
			contato = 1.0 - smoothstep(0.0, 12.0, elevacao)
		recorte.frame = fonte.frame
		projecao.frame = fonte.frame
		recorte.modulate = fonte.modulate * objeto.modulate
		if objeto.get_parent().has_method("figuras_da_manada"):
			recorte.modulate *= objeto.get_parent().modulate
		var opacidade := recorte.modulate.a
		(projecao.material_override as ShaderMaterial).set_shader_parameter("intensidade", tinta_projecao * opacidade)
		(pe.material_override as ShaderMaterial).set_shader_parameter("intensidade", 0.34 * opacidade * contato)

## Devolve ao 2D quem ainda existe (o jogador e o mascote atravessam os mapas).
func desmontar() -> void:
	for objeto in elenco.keys():
		if not is_instance_valid(objeto):
			continue
		var fonte: Sprite2D = elenco[objeto][2]
		objeto.no_porto_3d = false
		if objeto is Actor and objeto.anime:
			objeto.apply_look(objeto.look)
			if objeto.equipamento_visual:
				# camadas de equipamento: a figura composta volta a aparecer no lugar do corpo
				objeto.equipamento_visual.atualizar()
		elif is_instance_valid(fonte):
			fonte.show()
		objeto.queue_redraw()
	elenco.clear()
	if _mundo and is_instance_valid(_mundo) and _mundo.child_entered_tree.is_connected(_entrada):
		_mundo.child_entered_tree.disconnect(_entrada)
	if grade and is_instance_valid(grade):
		grade.visible = true
	camera.current = false

func escurecer(ativo: bool) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(self, "tinta_projecao", 0.12 if ativo else 0.21, 1.2)
	t.tween_property(sol, "light_color", Color("#cf94b0") if ativo else Color("#d5c8ca"), 1.2)
	t.tween_property(ambiente, "ambient_light_energy", 0.32 if ativo else 0.63, 1.2)
	for luz in luzes_patio:
		t.tween_property(luz, "light_energy", 0.0 if ativo else 0.8, 1.2)
