extends Node
## Prova das camadas visuais dos equipamentos (scripts/actors/visual_equipamento.gd).
##
## Gera PNGs de teste em user://teste_camadas (nunca versionados), registra itens de teste no
## Catalogo em memoria e veste o Espadachim no porto da greve: chapeu, oculos e lenco
## (ancorados na cabeca, no rosto e no pescoco), capa e espada (folha inteira, a espada so
## com a folha <prefixo>_maos, que o teste cria) e broquel ancorado na mao esquerda.
## Confere:
##   - sem arte, o porto copia o corpo; vestir um traje cria a camada e tirá-lo restaura o corpo;
##   - a troca "_equipado" -> "_maos" so quando a arma tem camada e a folha existe;
##   - cada quadro das 8 direcoes da folha _maos (e amostras da _livre): a figura composta e
##     comparada pixel a pixel com a montagem esperada (ancoras do JSON, pivo (32, 48), z de
##     data/visual_equipamentos.json, variante "acao" do chapeu, tinta do lenco);
##   - no porto em 3D e no mapa 2D a figura composta com a espada guardada e igual a sem camadas;
##   - Inventario.mudou tira a camada na hora; a copia da esquiva leva as camadas;
##   - os JSON de âncoras das classes existem e têm a grade de cada animação.
## Salva as capturas na pasta do argumento. Execute com o renderer GL:
##   godot --path . --rendering-driver opengl3 res://tools/testes/camadas.tscn -- /tmp/einhenhar-camadas
## Termina com "camadas ok" (codigo 0) ou "camadas FALHOU" (codigo 1).

const CLASSE := "espadachim"
const PASTA_TESTE := "user://teste_camadas"
const MARGEM := Vector2i(32, 64)
const TAM := Vector2i(192, 208)
const PIVO := Vector2i(32, 48)
const POSES := {"repouso": [0, 4], "andar": [4, 6], "guarda": [10, 4], "acao": [14, 5], "dano": [19, 3], "queda": [22, 4], "sentar": [26, 4]}
const AMOSTRAS := [0, 5, 11, 15, 20, 24, 28]   # um quadro de cada pose
const TOLERANCIA := 4                          # 0-255, na cor pre-multiplicada e no alfa
const RECORTE := Vector2i(240, 320)
const PE_NO_RECORTE := Vector2i(120, 280)

var erros := PackedStringArray()
var pasta := ""
var jogo: Node
var p: Player
var _dados: Dictionary
var _partes: Array = []        # partes esperadas, na ordem dos slots
var _ancoras := {}
var _corpos := {}
var _medidas := {"quadros": 0, "pixels_diferentes": 0, "pior_quadro": ""}

func _ready() -> void:
	call_deferred("_rodar")

func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	pasta = args[0] if args.size() > 0 else OS.get_cache_dir().path_join("Einhenhar-camadas")
	if DirAccess.make_dir_recursive_absolute(pasta) != OK:
		push_error("Não foi possível criar " + pasta)
		get_tree().quit(2)
		return
	_dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/visual_equipamentos.json"))
	_conferir_jsons_de_ancoras()
	_gerar_pngs()
	_registrar_itens()
	await _abrir_porto()
	if p != null:
		await _provas()
		await _conferir_vestuario_real()
	jogo.queue_free()
	await get_tree().process_frame
	AnimeSprite.pastas_extras.clear()
	var arquivo := FileAccess.open(pasta.path_join("medidas.json"), FileAccess.WRITE)
	if arquivo:
		arquivo.store_string(JSON.stringify({"medidas": _medidas, "erros": erros}, "  "))
		arquivo.close()
	print("Camadas: %d quadros comparados, %d pixels fora da tolerância, %d falhas. %s" % [_medidas.quadros, _medidas.pixels_diferentes, erros.size(), pasta])
	for e in erros:
		printerr("FALHA: " + e)
	print("camadas ok" if erros.is_empty() else "camadas FALHOU")
	get_tree().quit(0 if erros.is_empty() else 1)

func _testar(ok: bool, o_que: String) -> bool:
	if not ok:
		erros.append(o_que)
	return ok

# --- arquivos de teste ---------------------------------------------------------------------------
func _conferir_jsons_de_ancoras() -> void:
	var faltam := 0
	for classe in Personagem.ORDEM_CLASSES:
		for c in 2:
			for r in 2:
				for tipo in ["livre", "equipado"]:
					var nome := "%s_c%d_r%d_%s" % [classe, c, r, tipo]
					var d := _json_ancoras(nome)
					if d.is_empty():
						faltam += 1
						continue
					var ok := int(d.get("colunas", 0)) == 30 and int(d.get("linhas", 0)) == 8
					for a in ["cabeca", "rosto", "pescoco", "mao_direita", "mao_esquerda", "costas", "cintura", "gola", "sola_esq", "sola_dir"]:
						var filas: Array = d.get("ancoras", {}).get(a, [])
						ok = ok and filas.size() == 8
						for f in filas:
							ok = ok and f.size() == 60
					_testar(ok, "ancoras de %s: grade diferente de 8 linhas x 30 quadros x 10 ancoras" % nome)
	_testar(faltam == 0, "faltam %d JSON de ancoras em assets/visuais/ancoras" % faltam)

func _json_ancoras(nome: String) -> Dictionary:
	if _ancoras.has(nome):
		return _ancoras[nome]
	var caminho := "res://assets/visuais/ancoras/%s.json" % nome
	var d = JSON.parse_string(FileAccess.get_file_as_string(caminho)) if FileAccess.file_exists(caminho) else null
	_ancoras[nome] = d if typeof(d) == TYPE_DICTIONARY else {}
	return _ancoras[nome]

## Ancora esperada (lida aqui, sem o codigo do jogo): JSON da folha; a _maos usa o da _equipado.
func _ancora(folha: String, nome: String, linha: int, coluna: int) -> Vector2i:
	var d := _json_ancoras(folha)
	if d.is_empty() and folha.ends_with("_maos"):
		d = _json_ancoras(folha.trim_suffix("_maos") + "_equipado")
	var fila: Array = d.get("ancoras", {}).get(nome, [])[linha]
	return Vector2i(int(fila[coluna * 2]), int(fila[coluna * 2 + 1]))

func _corpo(folha: String) -> Image:
	if not _corpos.has(folha):
		var caminho := AnimeSprite.caminho(folha)
		var img: Image
		if caminho.begins_with("res://"):
			img = (load(caminho) as Texture2D).get_image()
		else:
			img = Image.load_from_file(caminho)
		img.convert(Image.FORMAT_RGBA8)
		_corpos[folha] = img
	return _corpos[folha]

func _gerar_pngs() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA_TESTE)
	var prefixo := Player.prefixo_da_figura(CLASSE, 0, 0)
	# chapeu: copa, fita e aba; o pivo (32, 48) e o topo da cabeca; 2a linha = pose "acao"
	var chapeu := Image.create(512, 128, false, Image.FORMAT_RGBA8)
	for d in 8:
		for r in 2:
			var o := Vector2i(d * 64, r * 64)
			var copa := Color8(70 + d * 20, 44, 30) if r == 0 else Color8(40, 90 + d * 15, 40)
			chapeu.fill_rect(Rect2i(o + Vector2i(22, 36), Vector2i(20, 20)), copa)
			chapeu.fill_rect(Rect2i(o + Vector2i(22, 50), Vector2i(20, 3)), Color8(30, 22, 18))
			var aba := 38 if d % 4 != 0 else 26   # de perfil a aba aparece mais curta
			chapeu.fill_rect(Rect2i(o + Vector2i(32 - aba / 2, 54), Vector2i(aba, 4)), copa.darkened(0.3))
			chapeu.set_pixelv(o + PIVO, Color8(255, 0, 255))
	chapeu.save_png(PASTA_TESTE.path_join("chapeu_teste.png"))
	# oculos: duas lentes e a ponte na linha dos olhos (pivo)
	var oculos := Image.create(512, 64, false, Image.FORMAT_RGBA8)
	for d in 8:
		var o := Vector2i(d * 64, 0)
		oculos.fill_rect(Rect2i(o + Vector2i(23, 46), Vector2i(7, 5)), Color8(30, 40, 70))
		oculos.fill_rect(Rect2i(o + Vector2i(34, 46), Vector2i(7, 5)), Color8(30, 40, 70))
		oculos.fill_rect(Rect2i(o + Vector2i(30, 47), Vector2i(4, 1)), Color8(220, 180, 60))
		oculos.set_pixelv(o + PIVO, Color8(0, 255, 255))
	oculos.save_png(PASTA_TESTE.path_join("oculos_teste.png"))
	# lenco: triangulo claro que a tinta do item pinta de azul
	var lenco := Image.create(512, 64, false, Image.FORMAT_RGBA8)
	for d in 8:
		for y in range(46, 57):
			var meio := 56 - y
			lenco.fill_rect(Rect2i(d * 64 + 32 - meio, y, meio * 2 + 1, 1), Color8(240, 236, 228))
	lenco.save_png(PASTA_TESTE.path_join("lenco_teste.png"))
	# broquel: disco na mao esquerda
	var broquel := Image.create(512, 64, false, Image.FORMAT_RGBA8)
	for d in 8:
		for y in range(-9, 10):
			for x in range(-9, 10):
				var r2 := x * x + y * y
				if r2 <= 81:
					broquel.set_pixel(d * 64 + 32 + x, 48 + y, Color8(90, 60, 30) if r2 > 60 else (Color8(200, 170, 90) if r2 < 5 else Color8(150, 110, 60)))
	broquel.save_png(PASTA_TESTE.path_join("broquel_teste.png"))
	# capa (folha inteira): bloco nas costas e um marcador de quadro na linha 1
	var capa := Image.create(30 * 128, 8 * 128, false, Image.FORMAT_RGBA8)
	for linha in 8:
		for col in 30:
			var o := Vector2i(col * 128, linha * 128)
			capa.fill_rect(Rect2i(o + Vector2i(47, 52), Vector2i(34, 44)), Color8(120, 30 + linha * 15, 40))
			capa.fill_rect(Rect2i(o + Vector2i(4 + col * 4, 1), Vector2i(2, 2)), Color8(10 + col * 8, 200, 10 + linha * 30))
	capa.save_png(PASTA_TESTE.path_join("capa_teste.png"))
	# espada (folha inteira, so a variante da classe): lamina saindo da mao direita da folha
	# _equipado na direcao do olhar, guarda e marcador de quadro na linha 5
	var espada := Image.create(30 * 128, 8 * 128, false, Image.FORMAT_RGBA8)
	for linha in 8:
		var dir := Vector2.RIGHT.rotated(linha * PI / 4.0)
		for col in 30:
			var o := Vector2i(col * 128, linha * 128)
			var mao := Vector2(_ancora(prefixo + "_equipado", "mao_direita", linha, col))
			for t in range(-3, 30):
				var q := Vector2i((mao + dir * t).round())
				if q.x >= 0 and q.y >= 8 and q.x < 127 and q.y < 127:
					espada.fill_rect(Rect2i(o + q, Vector2i(2, 2)), Color8(200, 208, 216) if t > 2 else Color8(90, 55, 25))
			for t in range(-4, 5):
				var g := Vector2i((mao + dir * 3.0 + dir.orthogonal() * t).round())
				if g.x >= 0 and g.y >= 8 and g.x < 128 and g.y < 128:
					espada.set_pixelv(o + g, Color8(210, 170, 60))
			espada.fill_rect(Rect2i(o + Vector2i(4 + col * 4, 5), Vector2i(2, 2)), Color8(250 - col * 8, 60, 10 + linha * 30))
	espada.save_png(PASTA_TESTE.path_join("espada_teste_%s.png" % CLASSE))

func _registrar_itens() -> void:
	Catalogo.itens()  # carrega o catalogo antes de por os itens de teste
	var base := {"categoria": "equipamento", "raridade": "comum", "nivel": 1, "_arquivo": "teste"}
	var itens := {
		"teste_chapeu": {"nome": "Chapéu de teste", "slot": "chapeu", "visual": {"folha": PASTA_TESTE.path_join("chapeu_teste"), "modo": "ancorada"}},
		"teste_oculos": {"nome": "Óculos de teste", "slot": "rosto", "visual": {"folha": PASTA_TESTE.path_join("oculos_teste"), "modo": "ancorada"}},
		"teste_lenco": {"nome": "Lenço de teste", "slot": "pescoco", "visual": {"folha": PASTA_TESTE.path_join("lenco_teste"), "modo": "ancorada", "tinta": "#80c0ff"}},
		"teste_capa": {"nome": "Capa de teste", "slot": "capa", "visual": {"folha": PASTA_TESTE.path_join("capa_teste"), "modo": "folha_inteira"}},
		"teste_espada": {"nome": "Espada de teste", "slot": "arma", "tipo": "espada", "visual": {"folha": PASTA_TESTE.path_join("espada_teste"), "modo": "folha_inteira"}},
		"teste_broquel": {"nome": "Broquel de teste", "slot": "mao_secundaria", "tipo": "broquel", "visual": {"folha": PASTA_TESTE.path_join("broquel_teste"), "modo": "ancorada"}},
		"teste_sem_arte": {"nome": "Chapéu sem arte", "slot": "chapeu", "visual": {"folha": PASTA_TESTE.path_join("nao_existe"), "modo": "ancorada"}},
		"teste_traje": {"nome": "Traje com visual", "slot": "traje", "visual": {"folha": PASTA_TESTE.path_join("chapeu_teste"), "modo": "ancorada"}},
	}
	for id in itens:
		var it: Dictionary = base.duplicate()
		it.merge(itens[id], true)
		it["id"] = id
		Catalogo._itens[id] = it
	# o que o teste espera de cada camada (independente do codigo do jogo)
	var camadas: Dictionary = _dados.camadas
	var esperado := [
		["chapeu", "chapeu_teste", "ancorada", Color.WHITE],
		["rosto", "oculos_teste", "ancorada", Color.WHITE],
		["pescoco", "lenco_teste", "ancorada", Color("#80c0ff")],
		["arma", "espada_teste_%s" % CLASSE, "folha_inteira", Color.WHITE],
		["mao_secundaria", "broquel_teste", "ancorada", Color.WHITE],
		["capa", "capa_teste", "folha_inteira", Color.WHITE],
	]
	for e in esperado:
		var cfg: Dictionary = camadas[e[0]]
		var img := Image.load_from_file(ProjectSettings.globalize_path(PASTA_TESTE.path_join(e[1] + ".png")))
		img.convert(Image.FORMAT_RGBA8)
		var tinta: Color = e[3]
		if tinta != Color.WHITE:
			# a tinta multiplica a cor da camada (modulate)
			for y in img.get_height():
				for x in img.get_width():
					var c := img.get_pixel(x, y)
					if c.a > 0.0:
						img.set_pixel(x, y, Color(c.r * tinta.r, c.g * tinta.g, c.b * tinta.b, c.a))
		_partes.append({"slot": e[0], "img": img, "modo": e[2], "z": cfg.z,
			"quando": String(cfg.quando), "ancora": String(cfg.ancora)})

# --- o jogo ------------------------------------------------------------------------------------------
func _abrir_porto() -> void:
	jogo = preload("res://scenes/main.tscn").instantiate()
	add_child(jogo)
	await get_tree().process_frame
	jogo.iniciar_personagem(CLASSE, 0, 0, CLASSE, true, {"modo": "greve"})
	for i in 300:
		if jogo.porto != null and jogo.mapa_atual == "porto" and not jogo._fade.visible:
			break
		await get_tree().process_frame
	if not _testar(jogo.porto != null, "o porto em 3D nao abriu"):
		return
	p = jogo.player
	p.visual_do_equipamento().vestir_cosmeticos({})
	p.controls_enabled = false
	p.set_process(false)
	p.set_physics_process(false)
	p.velocity = Vector2.ZERO
	jogo.camera.position_smoothing_enabled = false
	jogo.camera.zoom = Vector2(2.6, 2.6)
	jogo.camera.force_update_scroll()
	# HUD, avisos e fade fora das capturas
	for camada in jogo.find_children("*", "CanvasLayer", true, false):
		camada.visible = false
	# o ensaio sobe de nivel ao entrar: espera o lirio da prece (e outros efeitos) sumir
	for i in 900:
		if not jogo.world.get_children().any(func(n): return n is EfeitoAnime or n is CPUParticles2D or n is GPUParticles2D):
			break
		await get_tree().process_frame
	await _quadros(30)

func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _vestir(id: String) -> int:
	var pc := Inventario.criar_peca(id, false)
	if not _testar(not pc.is_empty(), "nao criou a peca " + id):
		return 0
	var erro := Inventario.equipar(int(pc.uid))
	_testar(erro == "", "nao vestiu %s: %s" % [id, erro])
	return int(pc.uid)

## Poe o corpo num quadro (folha, direcao, coluna) e atualiza as camadas.
func _pose(folha: String, d: int, col: int) -> void:
	p.usar_atlas(folha)
	p.facing = d
	p.anime.facing = d
	var pose := "repouso"
	for nome in POSES:
		if col >= POSES[nome][0] and col < POSES[nome][0] + POSES[nome][1]:
			pose = nome
	p.anime.pose = pose
	p.anime.frame = d * p.anime.hframes + col
	if p.equipamento_visual:
		p.equipamento_visual.atualizar()

func _provas() -> void:
	var v = p.equipamento_visual
	var prefixo := p.prefixo_atlas
	_testar(prefixo == Player.prefixo_da_figura(CLASSE, 0, 0), "prefixo inesperado " + prefixo)
	# 1. sem equipamento com arte: nada muda
	_testar(v != null, "o jogador local nao montou o VisualEquipamento")
	if v == null:
		return
	_pose(prefixo + "_livre", 2, 0)
	await _quadros(2)
	_testar(not v.ativo() and v.visor() == null, "sem camadas nao deveria haver provador")
	_testar(p.sprite_exibido() == p.anime, "sem camadas o porto deveria copiar o corpo")
	_testar(jogo.porto.elenco[p][2] == p.anime, "o porto deveria seguir o corpo")
	var base_3d := await _recorte_3d()
	_salvar(base_3d, "porto-sem-camadas")
	# 2. Uma camada sem arquivo é ignorada; o traje acompanha a gola.
	_vestir("teste_sem_arte")
	_testar(v.partes().is_empty() and not v.ativo(), "item sem arte deveria estar oculto")
	_vestir("teste_traje")
	_testar(v.ativo() and v.partes().size() == 1 and v.partes()[0].ancora == "gola", "o traje deveria vestir a gola")
	Inventario.desequipar("traje")
	# 3. so a espada, guardada (folha _livre): figura composta igual ao corpo sozinho
	var uid_espada := _vestir("teste_espada")
	_testar(v.ativo() and v.partes().size() == 1 and v.arma_com_camada(), "a espada deveria criar uma camada")
	_pose(prefixo + "_livre", 2, 0)
	await _quadros(3)
	_testar(p.sprite_exibido() == v.tela(), "com camadas o ator deveria mostrar a figura composta")
	_testar(jogo.porto.elenco[p][2] == v.tela() and jogo.porto.elenco[p][1].texture == v.tela().texture, "o porto deveria copiar a figura composta")
	_testar(not p.anime.visible and not v.tela().visible, "no porto o corpo e a figura 2D ficam escondidos")
	var guardada_3d := await _recorte_3d()
	_salvar(guardada_3d, "porto-espada-guardada")
	var dif := _diferenca_tela(base_3d, guardada_3d)
	_testar(dif <= 4, "porto 3D: a figura composta sem camada visivel mudou %d pixels" % dif)
	# 4. troca de folha: sem a _maos a arma continua desenhada no corpo
	p._guarda_restante = 1.0
	p._update_anim(0.0)
	_testar(p.atlas == prefixo + "_equipado", "sem a folha _maos, em guarda deveria usar _equipado (usou %s)" % p.atlas)
	# a folha _maos de teste e uma copia da _equipado (as ancoras dela caem na da _equipado)
	_corpo(prefixo + "_equipado").save_png(PASTA_TESTE.path_join(prefixo + "_maos.png"))
	AnimeSprite.pastas_extras.append(PASTA_TESTE)
	p._maos_de = ""
	p._update_anim(0.0)
	_testar(p.atlas == prefixo + "_maos", "com a folha _maos e a espada com camada, deveria usar _maos (usou %s)" % p.atlas)
	p._guarda_restante = 0.0
	p.attack_anim = 0.0
	p._update_anim(0.0)
	_testar(p.atlas == prefixo + "_livre", "sem arma em punho deveria voltar a _livre")
	p.anime.modulate = Color.WHITE
	# 5. veste tudo; o Inventario avisa e as camadas aparecem na hora
	var uid_chapeu := _vestir("teste_chapeu")
	_vestir("teste_oculos")
	_vestir("teste_lenco")
	_vestir("teste_capa")
	_vestir("teste_broquel")
	_testar(v.partes().size() == 6, "deveria ter 6 camadas (tem %d)" % v.partes().size())
	# 6. amostras no porto, contra a montagem esperada (a varredura inteira e no 2D, mais leve)
	await _varrer(prefixo + "_maos", [0, 15], "provador-porto")
	# 7. copia da esquiva com as camadas
	_pose(prefixo + "_maos", 2, 0)
	var copia := p.copia_do_sprite()
	var visiveis := v.partes().filter(func(x): return x.sprite.visible).size()
	_testar(copia.get_child_count() == 1 + visiveis, "a copia da esquiva deveria ter corpo e %d camadas" % visiveis)
	copia.free()
	# 8. tirar o chapeu tira a camada na hora
	Inventario.desequipar("chapeu")
	_testar(v.partes().size() == 5 and not v.partes().any(func(x): return x.slot == "chapeu"), "desequipar o chapeu deveria tirar a camada")
	Inventario.equipar(uid_chapeu)
	_testar(v.partes().size() == 6, "vestir de novo deveria devolver a camada")
	# 9. porto em 3D vestido, nas 8 direcoes
	var vistas: Array[Image] = []
	for d in 8:
		_pose(prefixo + "_maos", d, 11)
		await _quadros(2)
		vistas.append(await _recorte_3d())
	_salvar(_prancha(vistas, 8), "porto-vestido")
	# 10. mapa em 2D (o porto desmontado): espada guardada igual a sem camadas e o vestido
	jogo._desmontar_porto()
	Inventario.desequipar("chapeu")
	for s in ["rosto", "pescoco", "capa", "mao_secundaria"]:
		Inventario.desequipar(s)
	_pose(prefixo + "_livre", 2, 0)
	await _quadros(2)
	_testar(v.tela().visible and not p.anime.visible, "no 2D a figura composta deveria aparecer no lugar do corpo")
	var com_espada_2d := await _recorte_2d()
	Inventario.desequipar("arma")
	_testar(not v.ativo() and p.anime.visible, "sem camadas o corpo deveria voltar")
	_pose(prefixo + "_livre", 2, 0)
	await _quadros(2)
	var base_2d := await _recorte_2d()
	_salvar(base_2d, "mapa-sem-camadas")
	_salvar(com_espada_2d, "mapa-espada-guardada")
	dif = _diferenca_tela(base_2d, com_espada_2d)
	_testar(dif <= 4, "mapa 2D: a figura composta sem camada visivel mudou %d pixels" % dif)
	for id in [uid_chapeu, uid_espada]:
		Inventario.equipar(id)
	for id in ["teste_oculos", "teste_lenco", "teste_capa", "teste_broquel"]:
		_vestir(id)
	_testar(v.partes().size() == 6, "no 2D deveria ter 6 camadas")
	vistas.clear()
	for d in 8:
		_pose(prefixo + "_maos", d, 11)
		await _quadros(2)
		vistas.append(await _recorte_2d())
	_salvar(_prancha(vistas, 8), "mapa-vestido")
	# 11. cada quadro da folha _maos e amostras da _livre contra a montagem esperada
	await _varrer(prefixo + "_maos", range(30), "provador-maos")
	await _varrer(prefixo + "_livre", AMOSTRAS, "provador-livre")

## Compara cada quadro pedido da folha com a montagem esperada e salva a prancha das amostras.
func _varrer(folha: String, colunas: Array, nome: String) -> void:
	var v = p.equipamento_visual
	var prancha: Array[Image] = []
	var corpo := _corpo(folha)
	for d in 8:
		for col in colunas:
			_pose(folha, d, col)
			await _quadros(1)
			var gpu: Image = v.visor().get_texture().get_image()
			gpu.convert(Image.FORMAT_RGBA8)
			var esperado := _esperado(folha, corpo, d, col)
			var ruins := _comparar(gpu, esperado)
			_medidas.quadros += 1
			_medidas.pixels_diferentes += ruins
			if ruins > 0:
				var id := "%s d%d c%d" % [folha, d, col]
				if erros.size() < 40:
					erros.append("%s: %d pixels diferentes da montagem esperada" % [id, ruins])
				if _medidas.pior_quadro == "":
					_medidas.pior_quadro = id
					_salvar(gpu, "falha-gpu")
					_salvar(esperado, "falha-esperado")
			if col in AMOSTRAS:
				prancha.append(gpu)
	_salvar(_prancha(prancha, AMOSTRAS.size()), nome)

func _pose_da_coluna(col: int) -> String:
	for nome in POSES:
		if col >= POSES[nome][0] and col < POSES[nome][0] + POSES[nome][1]:
			return nome
	return "repouso"

## Montagem esperada pelo formato do guia (docs/arte/equipamentos-camadas.md).
func _esperado(folha: String, corpo: Image, d: int, col: int) -> Image:
	var out := Image.create(TAM.x, TAM.y, false, Image.FORMAT_RGBA8)
	var tipo := "maos" if folha.ends_with("_maos") else ("livre" if folha.ends_with("_livre") else "")
	var pose := _pose_da_coluna(col)
	var pilha: Array = [[0, -1, corpo.get_region(Rect2i(col * 128, d * 128, 128, 128)), MARGEM]]
	var ordem := 0
	for parte in _partes:
		ordem += 1
		if not (parte.quando == "sempre" or parte.quando == tipo):
			continue
		var img: Image = parte.img
		var celula: Image
		var destino: Vector2i
		if parte.modo == "folha_inteira":
			celula = img.get_region(Rect2i(col * 128, d * 128, 128, 128))
			destino = MARGEM
		else:
			var r := 1 if pose == "acao" and img.get_height() >= 128 else 0
			celula = img.get_region(Rect2i(d * 64, r * 64, 64, 64))
			destino = MARGEM + _ancora(folha, parte.ancora, d, col) - PIVO
		pilha.append([int(parte.z[d]), ordem, celula, destino])
	pilha.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	for e in pilha:
		out.blend_rect(e[2], Rect2i(Vector2i.ZERO, e[2].get_size()), e[3])
	return out

## Pixels fora da tolerancia (cor pre-multiplicada e alfa), so na area usada.
func _comparar(a: Image, b: Image) -> int:
	var area := a.get_used_rect().merge(b.get_used_rect())
	var da := a.get_data()
	var db := b.get_data()
	var ruins := 0
	for y in range(area.position.y, area.end.y):
		var i := (y * TAM.x + area.position.x) * 4
		for x in range(area.position.x, area.end.x):
			var aa := da[i + 3]
			var ab := db[i + 3]
			if absi(aa - ab) > TOLERANCIA:
				ruins += 1
			else:
				for k in 3:
					if absi(da[i + k] * aa - db[i + k] * ab) > TOLERANCIA * 255:
						ruins += 1
						break
			i += 4
	return ruins

# --- capturas ---------------------------------------------------------------------------------------
func _tela_inteira() -> Image:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img

func _recorte_3d() -> Image:
	await get_tree().process_frame
	var centro: Vector2 = jogo.porto.camera.unproject_position(jogo.porto.elenco[p][0].global_position)
	var img := await _tela_inteira()
	return img.get_region(Rect2i(Vector2i(centro.round()) - PE_NO_RECORTE, RECORTE))

func _recorte_2d() -> Image:
	await get_tree().process_frame
	var centro: Vector2 = get_viewport().get_canvas_transform() * p.global_position
	var img := await _tela_inteira()
	return img.get_region(Rect2i(Vector2i(centro.round()) - PE_NO_RECORTE, RECORTE))

## Pixels diferentes na caixa da figura (o resto da tela tem mar e moradores que respiram).
func _diferenca_tela(a: Image, b: Image) -> int:
	var n := 0
	for y in range(PE_NO_RECORTE.y - 220, PE_NO_RECORTE.y + 20):
		for x in range(PE_NO_RECORTE.x - 45, PE_NO_RECORTE.x + 45):
			var c1 := a.get_pixel(x, y)
			var c2 := b.get_pixel(x, y)
			if maxf(absf(c1.r - c2.r), maxf(absf(c1.g - c2.g), absf(c1.b - c2.b))) > 6.0 / 255.0:
				n += 1
	return n

func _prancha(imagens: Array[Image], por_linha: int) -> Image:
	if imagens.is_empty():
		return Image.create(1, 1, false, Image.FORMAT_RGBA8)
	var t := imagens[0].get_size()
	var linhas := ceili(float(imagens.size()) / por_linha)
	var out := Image.create(t.x * por_linha, t.y * linhas, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.23, 0.23, 0.27))
	for i in imagens.size():
		out.blend_rect(imagens[i], Rect2i(Vector2i.ZERO, t), Vector2i(i % por_linha * t.x, i / por_linha * t.y))
	return out

func _salvar(img: Image, nome: String) -> void:
	if img.save_png(pasta.path_join(nome + ".png")) != OK:
		erros.append("falha ao salvar " + nome)

## A coleção de produção deve ter oito vistas com tinta, inclusive dentro do PCK.
func _conferir_vestuario_real() -> void:
	var camadas_reais := ["chapeu", "rosto", "pescoco", "traje", "capa", "calcado"]
	var contagem := {}
	var pecas := {}
	for id in Catalogo.itens():
		var it := Catalogo.item(id)
		var slot := String(it.get("slot", ""))
		if slot not in camadas_reais or String(id).begins_with("teste_"):
			continue
		contagem[slot] = int(contagem.get(slot, 0)) + 1
		pecas[id] = slot
		var artes = it.get("visual", [])
		var partes: Array = artes if artes is Array else [artes]
		_testar(not partes.is_empty(), "Sem desenho vestível para " + id)
		for parte in partes:
			var textura := Actor.VisualEquipamento.textura_do_item(str(parte.folha))
			if not _testar(textura != null, "Textura não exportada: " + str(parte.folha)):
				continue
			var img := textura.get_image()
			for direcao in 8:
				var quadro := img.get_region(Rect2i(direcao * 64, 0, 64, 64))
				_testar(quadro.get_used_rect().has_area(), "Vista vazia: %s / %d" % [parte.folha, direcao])
	for slot in camadas_reais:
		_testar(contagem.get(slot, 0) > 0, "O catálogo perdeu o slot " + slot)
	var visual := p.visual_do_equipamento()
	var conjunto := {"chapeu": "chapeu_de_couro_de_vaqueiro", "traje": "casaca_de_ensaio",
		"calcado": "alpercatas_de_romeiro", "capa": "capote_de_faroleiro"}
	for classe in Personagem.ORDEM_CLASSES:
		var folha := Player.prefixo_da_figura(classe, 0, 0) + "_livre"
		if not _testar(p.usar_atlas(folha), "Sem corpo na prova: " + folha):
			continue
		visual.definir_classe(classe)
		var corpo := p.anime.texture.get_image()
		for id in pecas:
			var slot: String = pecas[id]
			var d := 6 if slot == "capa" else 2
			var sem := Image.create(TAM.x, TAM.y, false, Image.FORMAT_RGBA8)
			var base := corpo.get_region(Rect2i(0, 128 * d, 128, 128))
			base.convert(Image.FORMAT_RGBA8)
			sem.blit_rect(base, Rect2i(0, 0, 128, 128), MARGEM)
			visual.vestir({slot: id})
			_pose(folha, d, 0)
			await _quadros(2)
			var vestida := visual.visor().get_texture().get_image()
			vestida.convert(Image.FORMAT_RGBA8)
			_testar(_comparar(sem, vestida) >= 5, "Peça invisível no provador: %s/%s" % [classe, id])
		_conferir_chapelaria(visual, folha, pecas)
		if classe in ["mago", "arqueiro"]:
			await _conferir_copa_renderizada(visual, folha, corpo)
		visual.vestir(conjunto)
		_testar(visual.partes().size() == 5, "Chapéu, casaca, capa e duas solas de " + classe)
		for d in 8:
			for coluna in AMOSTRAS:
				_pose(folha, d, coluna)
				for parte in visual.partes():
					var camada := parte.sprite as Sprite2D
					_testar(camada.visible and camada.frame_coords.x == d, "Peça perdeu a vista: %s/%s/%d/%d" % [classe, parte.item, d, coluna])
					var apoio := camada.position - Vector2(MARGEM)
					_testar(Rect2(-16, -16, 160, 152).has_point(apoio), "Peça perdeu o apoio: %s/%s/%s/%d/%d" % [classe, parte.item, apoio, d, coluna])
		_pose(folha, 1, 0)
		await _quadros(2)
		var foto := visual.visor().get_texture().get_image()
		_testar(foto.get_used_rect().has_area(), "Figura equipada vazia: " + classe)
		_salvar(foto, "figurino-" + classe)
	visual.vestir_cosmeticos({"topo": "flor"})
	_testar(visual.partes().all(func(parte): return parte.item != "flor"), "O chapéu vestido deve prevalecer sobre a flor do figurino")
	visual.vestir({})
	_testar(visual.partes().size() == 1 and visual.partes()[0].item == "flor", "Desequipar o chapéu deve revelar o enfeite escolhido")
	visual.vestir_cosmeticos({})
	_testar(not visual.ativo(), "Tirar o enfeite deve restaurar o corpo da classe")
	print("Vestuário do catálogo verificado por slot: %s · %d classes" % [contagem, Personagem.ORDEM_CLASSES.size()])

## Testa o tamanho pintado e a transparência na linha dos olhos usando a
## transformação real do Sprite2D, inclusive o giro do equipamento na queda.
func _conferir_chapelaria(visual, folha: String, pecas: Dictionary) -> void:
	var modelos := {}
	for id in pecas:
		if pecas[id] == "chapeu":
			modelos[id] = false
	_testar(modelos.size() == 15, "A coleção do inventário deve vestir seus 15 chapéus")
	var cosmeticos: Dictionary = Actor.VisualEquipamento.COSMETICOS.topo
	_testar(cosmeticos.size() == 7, "O figurino deve vestir seus sete adornos de cabeça")
	for id in cosmeticos:
		modelos[id] = true
	for id in modelos:
		if modelos[id]:
			visual.vestir({})
			visual.vestir_cosmeticos({"topo": id})
		else:
			visual.vestir_cosmeticos({})
			visual.vestir({"chapeu": id})
		var partes: Array = visual.partes()
		if not _testar(partes.size() == 1, "Chapéu ausente ou duplicado: " + String(id)):
			continue
		var s := partes[0].sprite as Sprite2D
		var modelo: String = partes[0].molde
		var arte := s.texture.get_image()
		for d in 8:
			var faixa := arte.get_region(Rect2i(64 * d, 0, 64, 64))
			var px := faixa.get_used_rect().size
			var forma := Actor.VisualEquipamento.MODELAGEM.medidas(folha, modelo, d)
			for col in [0, 7, 15, 23, 24, 25, 28]:
				_pose(folha, d, col)
				var titulo := "%s/%s/%d/%d" % [folha, id, d, col]
				var altura := 0.60
				if modelo in ["cartola_de_penhor", "chapeu_mago", "morriao_do_forte", "elmo"]:
					altura = 0.76
				if modelo == "capacete_de_escafandro":
					altura = 1.10
				_testar(px.x * s.scale.x <= forma.largura * 1.25 + 0.01 and px.y * s.scale.y <= forma.altura * altura + 0.01, "Chapéu fora de proporção: " + titulo)
				_testar(px.x * s.scale.x <= float(forma.limite_x) + 0.01 and px.y * s.scale.y <= float(forma.limite_y) + 0.01, "Chapéu excede o molde: " + titulo)
				if d > 4:
					continue  # As vistas posteriores não expõem os olhos.
				var olhos := Vector2(_ancora(folha, "rosto", d, col))
				if col >= 23 and col <= 25:
					var base := mini(21, col - 3) if folha.begins_with("capoeirista_") else 10
					var giro: Array = _dados.chapeus_na_queda[folha][d][col - 23]
					var olhos_base := Vector2(_ancora(folha, "rosto", d, base))
					var topo_base := Vector2(_ancora(folha, "cabeca", d, base))
					olhos = Vector2(giro[0], giro[1]) + (olhos_base - topo_base).rotated(deg_to_rad(float(giro[2]))).round()
					_testar(is_equal_approx(s.rotation_degrees, float(giro[2])), "Chapéu ignorou o giro da queda: " + titulo)
				var amostras := [4] if d == 0 else ([-4] if d == 4 else [-3, 2])
				for delta in amostras:
					var ponto := Vector2(MARGEM) + olhos + Vector2(delta, 0).rotated(s.rotation)
					var uv := Vector2i((s.transform.affine_inverse() * ponto - s.offset).floor())
					var bloqueia := Rect2i(0, 0, 64, 64).has_point(uv) and faixa.get_pixelv(uv).a > 0.1
					_testar(not bloqueia, "Peça encobre olho: " + titulo)
				_medidas["provas_chapelaria"] = int(_medidas.get("provas_chapelaria", 0)) + 1
	visual.vestir({})
	visual.vestir_cosmeticos({})

## Confere nos pixels da composição que os fios altos entram sob a copa e que
## o rosto da pintura de base continua visível. A mochila e o palco usam esse visor.
func _conferir_copa_renderizada(visual, folha: String, corpo: Image) -> void:
	var cabelo_recolhido := 0
	for item in ["chapeu_de_palha_de_carnauba", "quepe_da_guarda_nacional", "gorro_de_fundidor"]:
		visual.vestir({"chapeu": item})
		for dir in [0, 1, 2]:
			_pose(folha, dir, 0)
			await _quadros(2)
			var figura: Image = visual.visor().get_texture().get_image()
			var s := visual.partes()[0].sprite as Sprite2D
			var peca := s.texture.get_image().get_region(Rect2i(dir * 64, 0, 64, 64))
			var forma := Actor.VisualEquipamento.MODELAGEM.medidas(folha, item, dir)
			var base := corpo.get_region(Rect2i(0, dir * 128, 128, 128))
			var testa := s.position - Vector2(MARGEM)
			var inversa := s.transform.affine_inverse()
			var restos := 0
			for y in range(ceili(testa.y - forma.altura * 0.56), floori(testa.y - 8.0)):
				for x in range(ceili(testa.x - forma.largura * 0.58), floori(testa.x + forma.largura * 0.58)):
					var q := Vector2i(x, y)
					if base.get_pixelv(q).a < 0.65:
						continue
					var uv := Vector2i((inversa * (Vector2(q + MARGEM) + Vector2(0.5, 0.5)) - s.offset).floor())
					if _perto_da_copa(peca, uv):
						continue
					cabelo_recolhido += 1
					if figura.get_pixelv(q + MARGEM).a > 0.12:
						restos += 1
			_testar(restos == 0, "Cabelo atravessa a copa: %s/%s/%d (%d px)" % [folha, item, dir, restos])
			var olhos := _ancora(folha, "rosto", dir, 0)
			for seg in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var original := base.get_pixelv(olhos + seg)
				var vestido := figura.get_pixelv(MARGEM + olhos + seg)
				_testar(absf(original.a - vestido.a) < 0.02, "A copa apagou o rosto: %s/%s/%d" % [folha, item, dir])
	_testar(cabelo_recolhido > 0, "Prova sem cabelo recomposto: " + folha)
	_medidas["cabelo_sob_copa_px"] = int(_medidas.get("cabelo_sob_copa_px", 0)) + cabelo_recolhido
	visual.vestir({})

# Um texel de guarda evita tomar a borda da aba pela mecha que se quer medir.
func _perto_da_copa(peca: Image, uv: Vector2i) -> bool:
	for y in range(uv.y - 1, uv.y + 2):
		for x in range(uv.x - 1, uv.x + 2):
			if Rect2i(0, 0, 64, 64).has_point(Vector2i(x, y)) and peca.get_pixel(x, y).a > 0.01:
				return true
	return false
