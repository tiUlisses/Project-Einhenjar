extends Node
## Prova renderizada de profundidade no apoio dos pés. Execute a cena com o renderer GL.
## godot --path . res://tools/testes/piso_dos_combatentes.tscn -- /tmp/einhenhar-piso

const VISTAS := [2, 6, 1, 0]
const MARGEM_HORIZONTAL := 44
const AMOSTRA := Vector2i(196, 259)
const PIVO := Vector2i(98, 232)
const TOLERANCIA_PX := 1
var medidas: Array[Dictionary] = []
var erros := PackedStringArray()
var pasta: String

func _ready() -> void:
	call_deferred("_rodar")

func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	pasta = args[0] if args.size() > 0 else OS.get_cache_dir().path_join("Einhenhar-piso")
	if DirAccess.make_dir_recursive_absolute(pasta) != OK:
		push_error("Não foi possível criar " + pasta)
		get_tree().quit(2)
		return
	for classe: String in Personagem.ORDEM_CLASSES:
		await _provar_classe(classe)
	var arquivo := FileAccess.open(pasta.path_join("medidas.json"), FileAccess.WRITE)
	if not arquivo:
		erros.append("Não foi possível registrar as medidas")
	else:
		arquivo.store_string(JSON.stringify({"vistas": medidas, "erros": erros}, "  "))
		arquivo.close()
	print("Piso: %d amostras, %d falhas. %s" % [medidas.size(), erros.size(), pasta])
	for erro in erros:
		push_error(erro)
	get_tree().quit(0 if erros.is_empty() else 1)

func _provar_classe(classe: String) -> void:
	var jogo = preload("res://scenes/main.tscn").instantiate()
	add_child(jogo)
	await get_tree().process_frame
	# ensaio direto na greve: o porto em 3D so existe no mapa do porto
	jogo.iniciar_personagem(classe, 1, 1, classe, true, {"modo": "greve", "bolsa_de_ensaio": classe in ["arqueiro", "capoeirista"]})
	for i in 240:
		if jogo.porto != null and jogo.mapa_atual == "porto" and not jogo._fade.visible:
			break
		await get_tree().process_frame
	if classe == Personagem.ORDEM_CLASSES[0]:
		_pontos_de_nascer(jogo.level)
	var p: Player = jogo.player
	var entrada_do_porto := p.position
	p.controls_enabled = false
	p.set_process(false)
	p.set_physics_process(false)
	p.velocity = Vector2.ZERO
	jogo.camera.position_smoothing_enabled = false
	jogo.camera.zoom = Vector2(2.6, 2.6)
	jogo.camera.force_update_scroll()
	await get_tree().process_frame
	await preload("res://tools/testes/passos_no_cais.gd").conferir(jogo, p, pasta, erros)
	var figura: Sprite3D = jogo.porto.elenco[p][1]
	var material_original := figura.material_override as ShaderMaterial
	var sem_profundidade: ShaderMaterial
	if material_original:
		# Preserva a mesma arte, vértices e iluminação. Só a comparação de profundidade muda.
		sem_profundidade = material_original.duplicate() as ShaderMaterial
		var shader := Shader.new()
		shader.code = material_original.shader.code.replace("render_mode ", "render_mode depth_test_disabled, ")
		sem_profundidade.shader = shader
		for uniform in material_original.shader.get_shader_uniform_list():
			sem_profundidade.set_shader_parameter(uniform.name, material_original.get_shader_parameter(uniform.name))
	var casos := VISTAS.duplicate()
	if classe == "espadachim":
		casos.append(-1)
	for caso: int in casos:
		if caso == -1:
			# Caixote e toldo diante da célula (14,3) do porto.
			p.position = jogo.level.cell_pos(Vector2i(14,3)) + Vector2(0,-15)
			jogo.camera.force_update_scroll()
		p.facing = 2 if caso == -1 else caso
		p.sprite.frame = p.facing * p.sprite.hframes
		await get_tree().process_frame
		await get_tree().process_frame
		var centro: Vector2 = jogo.porto.camera.unproject_position(jogo.porto.elenco[p][0].global_position)
		var regiao := Rect2i(Vector2i(centro) - PIVO, AMOSTRA)
		var real := await _recortar(regiao)
		if sem_profundidade:
			figura.material_override = sem_profundidade
		else:
			figura.no_depth_test = true
		var integral := await _recortar(regiao)
		figura.material_override = material_original
		figura.no_depth_test = false
		figura.visible = false
		var piso := await _recortar(regiao)
		figura.visible = true
		var registro := _medir(real, integral, piso)
		registro.classe = classe
		registro.vista = caso
		medidas.append(registro)
		var id := "%s-%s" % [classe, "caixote" if caso == -1 else str(caso)]
		# Todas as figuras devem aparecer no controle, inclusive na prova atrás do caixote.
		if registro.integral < 0:
			erros.append(id + ": figura ausente na imagem de referência")
		elif caso == -1:
			if registro.ocultos < 100:
				erros.append(id + ": o volume do cenário deveria cobrir parte do personagem")
		elif registro.real < 0 or absi(registro.integral - registro.real) > TOLERANCIA_PX:
			erros.append(id + ": sola cortada no piso")
		for imagem in [[real, "real"], [integral, "integral"], [piso, "piso"]]:
			if imagem[0].save_png(pasta.path_join(id + "-" + imagem[1] + ".png")) != OK:
				erros.append(id + ": falha ao salvar " + imagem[1])
	p.position = entrada_do_porto
	jogo.camera.force_update_scroll()
	if classe in ["arqueiro", "capoeirista"]:
		await _conferir_gestos_no_cais(jogo, p)
	if classe != "capoeirista":
		jogo.hud.hide()
		await _conferir_empunhadura(jogo, p)
		if classe in ["mago", "acolito"]:
			preload("res://tools/testes/instrumentos_do_oficio.gd").conferir(p, erros)
	jogo.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

## O básico do kit escolhe o atlas, a orientação e o quadro projetado no cais.
func _conferir_empunhadura(jogo, p: Player) -> void:
	var instrumentos := {"mago": "cajado_de_aprendiz", "acolito": "bordao_de_romeiro"}
	if instrumentos.has(p.classe_id):
		var instrumento := String(instrumentos[p.classe_id])
		Inventario.desequipar("mao_secundaria")
		var peca: Dictionary = {}
		for atual: Dictionary in Inventario.pecas():
			if atual.id == instrumento:
				peca = atual
				break
		if peca.is_empty():
			peca = Inventario.criar_peca(instrumento, false)
		if peca.is_empty() or not Inventario.equipar(int(peca.uid), "arma").is_empty():
			erros.append(p.classe_id + ": falha ao equipar " + instrumento + " na mochila.")
			return
	var entrada := PlayerInput.new()
	for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		p._update_anim(2.0)
		p.kit.tick(2.0, entrada)
		p.kit.basico(dir, entrada)
		var lado := "leste" if dir.x > 0.0 else "oeste"
		var nome := "punho-%s-%s" % [p.classe_id, lado]
		await _capturar_gesto(jogo, p, "equipado", nome)
		if p.anime == null or p.anime.frame_coords.y != Combat.dir_index(dir):
			erros.append(nome + ": o impacto foi desenhado na direção incorreta.")

## Compara a folha escolhida pelo kit e a figura realmente projetada sobre o chão.
## Cada foto usa a roupa vestida pela mesma API da mochila.
func _conferir_gestos_no_cais(jogo, p: Player) -> void:
	jogo.hud.hide()
	var arma := "navalha_de_roda" if p.classe_id == "capoeirista" else "arco_de_marmeleiro"
	for id in ["chapeu_de_palha_de_carnauba", "camisa_de_algodao_cru", "alpercatas_de_romeiro", arma]:
		var achou := false
		for peca: Dictionary in Inventario.pecas():
			if peca.id == id and Inventario.equipar(int(peca.uid)).is_empty():
				achou = true
				break
		if not achou:
			erros.append("Peça ausente no ensaio de " + p.classe_id + ": " + id)
			return
	var entrada := PlayerInput.new()
	if p.classe_id == "arqueiro":
		p.kit.basico(Vector2.RIGHT, entrada)
		await _capturar_gesto(jogo, p, "equipado", "arqueira-soltura")
		return
	for i in 3:
		p.kit.tick(0.4, entrada)
		p.kit.basico(Vector2.RIGHT, entrada)
	await _capturar_gesto(jogo, p, "equipado", "estiva-navalha")
	if not p.kit.usar("meia_lua_da_estiva", "hab_1", Vector2.RIGHT, Vector2.RIGHT, p.position, entrada):
		erros.append("Meia-lua da Estiva indisponível no ensaio.")
		return
	await _capturar_gesto(jogo, p, "livre", "estiva-meia-lua")
	Inventario.desequipar("arma")
	p.kit.tick(1.0, entrada)
	p.kit.basico(Vector2.RIGHT, entrada)
	await _capturar_gesto(jogo, p, "livre", "estiva-desarmado")

func _capturar_gesto(jogo, p: Player, modo: String, nome: String) -> void:
	if p.attack_anim <= 0:
		erros.append(nome + ": o ataque não iniciou.")
		return
	p._update_anim(p.attack_anim * 0.52)
	if p.anime == null or p.anime.folha != p.prefixo_atlas + "_" + modo:
		erros.append(nome + ": o golpe chamou a folha de corpo incorreta.")
		return
	if p.anime.pose != "acao" or p.anime.frame_coords.x != 16:
		erros.append(nome + ": o golpe não alcançou a pose de impacto.")
	var centro: Vector2 = jogo.porto.camera.unproject_position(jogo.porto.elenco[p][0].global_position)
	# O aviso de nível e as partículas usam o mesmo espaço da face e da perna levantada.
	for efeito in jogo.world.get_children():
		if efeito is EfeitoAnime or efeito is GPUParticles2D or efeito is CPUParticles2D:
			efeito.hide()
	var largura := 320
	var regiao := Rect2i(Vector2i(centro) - Vector2i(largura / 2, PIVO.y), Vector2i(largura, AMOSTRA.y))
	var foto := await _recortar(regiao)
	var figura := jogo.porto.elenco[p][1] as Sprite3D
	if figura.texture != p.sprite_exibido().texture or not figura.visible:
		erros.append(nome + ": o cais perdeu a figura composta com o vestuário.")
	if foto.save_png(pasta.path_join(nome + ".png")) != OK:
		erros.append(nome + ": falha ao salvar a pose.")

## Os inimigos das ondas nascem em volta dos marcadores E (sorteio de +-30 x +-15 px), dois deles
## na beira do mapa. O ponto escolhido e a volta do corpo ficam em celulas livres: dentro da
## borda o inimigo ficava preso e sem levar tiro (falha da greve no CI, em 647,977).
func _pontos_de_nascer(level: Level) -> void:
	var sorteios := 0
	for m: Vector2 in level.markers.E:
		for ox in range(-30, 31, 3):
			for oy in range(-15, 16, 3):
				sorteios += 1
				var q := level.ponto_livre(m + Vector2(ox, oy), m)
				if not level._cabe(q):
					erros.append("Inimigo nasceria fora do mapa perto de %s: %s" % [m, q])
	var falha := level.ponto_livre(Vector2(647.7076, 977.2375), level.markers.E[0])
	if not level._cabe(falha):
		erros.append("O ponto da falha da greve continua na borda: %s" % falha)
	print("Nascer: %d sorteios em volta das entradas conferidos" % sorteios)

func _recortar(regiao: Rect2i) -> Image:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image().get_region(regiao)

func _contraste(a: Color, b: Color) -> bool:
	return maxf(absf(a.r-b.r), maxf(absf(a.g-b.g), absf(a.b-b.b))) > 17.0/255.0

func _medir(real: Image, integral: Image, piso: Image) -> Dictionary:
	var ultima_real := -1
	var ultima_integral := -1
	var ocultos := 0
	# Três pixels visíveis na linha eliminam variações isoladas de luz.
	for y in range(PIVO.y-57, PIVO.y+20):
		var preenchidos := 0
		var esperados := 0
		for x in range(PIVO.x-MARGEM_HORIZONTAL, PIVO.x+MARGEM_HORIZONTAL):
			var chao := piso.get_pixel(x,y)
			var existe := _contraste(real.get_pixel(x,y), chao)
			var referencia := _contraste(integral.get_pixel(x,y), chao)
			preenchidos += int(existe)
			esperados += int(referencia)
			ocultos += int(referencia and not existe)
		if preenchidos >= 3:
			ultima_real = y
		if esperados >= 3:
			ultima_integral = y
	return {"real": ultima_real, "integral": ultima_integral, "ocultos": ocultos}
