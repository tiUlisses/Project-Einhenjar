extends Node
## Prova das camadas visuais dos equipamentos (scripts/actors/visual_equipamento.gd).
##
## Compara os adornos com uma montagem de referência quadro a quadro e verifica
## os dois pilotos de chapelaria. Equipamentos de outros slots preservam corpo e arma de classe.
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

func _registrar_itens() -> void:
	Catalogo.itens()  # carrega o catalogo antes de por os itens de teste
	var base := {"categoria": "equipamento", "raridade": "comum", "nivel": 1, "_arquivo": "teste"}
	var itens := {
		"teste_oculos": {"nome": "Óculos de teste", "slot": "rosto", "visual": {"folha": PASTA_TESTE.path_join("oculos_teste"), "modo": "ancorada"}},
		"teste_lenco": {"nome": "Lenço de teste", "slot": "pescoco", "visual": {"folha": PASTA_TESTE.path_join("lenco_teste"), "modo": "ancorada", "tinta": "#80c0ff"}},
		"teste_sem_arte": {"nome": "Óculos sem arte", "slot": "rosto", "visual": {"folha": PASTA_TESTE.path_join("nao_existe")}},
	}
	for id in itens:
		var it: Dictionary = base.duplicate()
		it.merge(itens[id], true)
		it["id"] = id
		Catalogo._itens[id] = it
	# o que o teste espera de cada camada (independente do codigo do jogo)
	var camadas: Dictionary = _dados.camadas
	var esperado := [
		["rosto", "oculos_teste", "ancorada", Color.WHITE],
		["pescoco", "lenco_teste", "ancorada", Color("#80c0ff")],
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
	await jogo.iniciar_personagem(CLASSE, 0, 0, CLASSE, true, {"modo": "greve", "bolsa_de_ensaio": true})
	_testar(Personagem.data.nivel == int(Catalogo.regras().ensaio_greve.nivel), "O ensaio de camadas começa no nível do kit do cais")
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
	if not _testar(v != null, "O ator deve usar o compositor da classe"):
		return
	var prefixo := p.prefixo_atlas
	var livre := prefixo + "_livre"
	var armado := prefixo + "_equipado"
	_pose(livre, 2, 0)
	await _quadros(2)
	_testar(not v.ativo() and p.sprite_exibido() == p.anime, "A classe começa com o próprio corpo")
	_testar(jogo.porto.elenco[p][2] == p.anime, "O porto começa com a mesma figura")
	var base_3d := await _recorte_3d()
	_salvar(base_3d, "porto-sem-camadas")
	_vestir("teste_sem_arte")
	_testar(not v.ativo(), "Sem a folha o compositor mantém o corpo")
	for id: String in ["camisa_de_algodao_cru", "alpercatas_de_romeiro", "capa_de_oleado"]:
		var uid := _vestir(id)
		_testar(Inventario.no_slot(Catalogo.item(id).slot).get("uid", 0) == uid, "O equipamento deve manter a posse e o slot: " + id)
	_testar(not v.ativo() and p.sprite_exibido() == p.anime, "A roupa de classe continua visível com equipamentos")
	var vestido_3d := await _recorte_3d()
	_testar(_diferenca_tela(base_3d, vestido_3d) <= 4, "As roupas equipadas alteraram a figura do porto")
	p._guarda_restante = 1.0
	p._update_anim(0.0)
	_testar(p.atlas == armado, "A guarda usa a arma desenhada da classe")
	p._guarda_restante = 0.0
	p._update_anim(0.0)
	_testar(p.atlas == livre, "Em repouso as mãos ficam livres")
	p.anime.modulate = Color.WHITE
	var uid_oculos := _vestir("teste_oculos")
	_vestir("teste_lenco")
	_pose(armado, 2, 0)
	await _quadros(3)
	_testar(v.ativo() and v.partes().size() == 2, "Somente óculos e lenço devem estar visíveis")
	_testar(p.sprite_exibido() == v.tela() and jogo.porto.elenco[p][1].texture == v.tela().texture, "O porto usa as mesmas camadas do ator")
	await _varrer(armado, [0, 15], "provador-porto")
	var copia := p.copia_do_sprite()
	var visiveis := v.partes().filter(func(x): return x.sprite.visible).size()
	_testar(copia.get_child_count() == 1 + visiveis, "A esquiva copia o corpo e os adornos visíveis")
	copia.free()
	Inventario.desequipar("rosto")
	_testar(v.partes().size() == 1 and v.partes()[0].slot == "pescoco", "Tirar os óculos deve mostrar apenas o lenço")
	Inventario.equipar(uid_oculos)
	var vistas: Array[Image] = []
	for d in 8:
		_pose(armado, d, 11)
		await _quadros(2)
		vistas.append(await _recorte_3d())
	_salvar(_prancha(vistas, 8), "porto-vestido")
	jogo._desmontar_porto()
	_pose(armado, 2, 11)
	await _quadros(2)
	_testar(v.tela().visible and not p.anime.visible, "O mapa em 2D mostra a mesma figura composta")
	vistas.clear()
	for d in 8:
		_pose(armado, d, 11)
		await _quadros(2)
		vistas.append(await _recorte_2d())
	_salvar(_prancha(vistas, 8), "mapa-vestido")
	await _varrer(armado, range(30), "provador-equipado")
	await _varrer(livre, AMOSTRAS, "provador-livre")
	for slot in ["rosto", "pescoco"]:
		Inventario.desequipar(slot)
	_testar(not v.ativo() and p.sprite_exibido() == p.anime, "Tirar os adornos restaura o corpo sozinho")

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
	var camadas_reais := ["chapeu", "rosto", "pescoco"]
	var visual := p.visual_do_equipamento()
	visual.vestir_cosmeticos({})
	var contagem := {}
	var pecas := {}
	for id in Catalogo.itens():
		var it := Catalogo.item(id)
		var slot := String(it.get("slot", ""))
		if slot.is_empty() or String(id).begins_with("teste_"):
			continue
		if slot not in camadas_reais or (slot == "chapeu" and id != "chapeu_de_palha_de_carnauba"):
			visual.vestir({slot: id})
			_testar(not visual.ativo(), "O equipamento deve preservar o figurino original: " + id)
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
	var conjunto := {"chapeu": "chapeu_de_palha_de_carnauba", "traje": "casaca_de_ensaio",
		"calcado": "alpercatas_de_romeiro", "capa": "capote_de_faroleiro"}
	for classe in Personagem.ORDEM_CLASSES:
		var folha := Player.prefixo_da_figura(classe, 0, 0) + "_livre"
		if not _testar(p.usar_atlas(folha), "Sem corpo na prova: " + folha):
			continue
		visual.definir_classe(classe)
		var corpo := p.anime.texture.get_image()
		visual.vestir_cosmeticos({})
		for id in pecas:
			var slot: String = pecas[id]
			var d := 2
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
		visual.vestir_cosmeticos({})
		visual.vestir(conjunto)
		_testar(visual.partes().size() == 1 and visual.partes()[0].slot == "chapeu", "Só o chapéu do conjunto aparece em " + classe)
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
	visual.vestir({"chapeu": "chapeu_de_couro_de_vaqueiro"})
	_testar(visual.partes().size() == 1 and visual.partes()[0].item == "flor", "Chapéu antigo conserva a flor e os atributos do equipamento")
	visual.vestir_cosmeticos({"topo": "cartola", "costas": "capa_mago"})
	_testar(not visual.ativo(), "Aparências antigas devem respeitar o figurino atual")
	visual.vestir_cosmeticos({})
	_testar(not visual.ativo(), "Tirar o enfeite deve restaurar o corpo da classe")
	print("Vestuário do catálogo verificado por slot: %s · %d classes" % [contagem, Personagem.ORDEM_CLASSES.size()])

## A faixa e o grampo devem compartilhar tinta com a cabeça também durante o giro da queda.
func _conferir_chapelaria(visual, folha: String, pecas: Dictionary) -> void:
	var palha := Actor.VisualEquipamento.CHAPEU_DE_PALHA
	_testar(pecas.has(palha), "O inventário perdeu o chapéu piloto")
	var atlas := _corpo(folha)
	for modelo in [palha, "flor"]:
		_vestir_piloto(visual, modelo)
		var partes: Array = visual.partes()
		if not _testar(partes.size() == 1, "Peça ausente ou duplicada: " + str(modelo)):
			continue
		var s := partes[0].sprite as Sprite2D
		var arte := s.texture.get_image()
		for d in 8:
			var faixa := arte.get_region(Rect2i(64 * d, 0, 64, 64))
			var forma := Actor.VisualEquipamento.MODELAGEM.medidas(folha, modelo, d)
			var px := faixa.get_used_rect().size
			for col in [0, 7, 15, 23, 24, 25, 28]:
				_pose(folha, d, col)
				var titulo := "%s/%s/%d/%d" % [folha, modelo, d, col]
				var apoio := Vector2i((s.position - Vector2(MARGEM)).round())
				var celula := Vector2i(128 * col, 128 * d)
				var contato := 0
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var q := apoio + Vector2i(dx, dy)
						var uv := Vector2i((s.transform.affine_inverse() * (Vector2(q + MARGEM) + Vector2(0.5, 0.5)) - s.offset).floor())
						if Rect2i(0, 0, 64, 64).has_point(uv) and faixa.get_pixelv(uv).a >= 0.37 and atlas.get_pixelv(q + celula).a >= 0.37:
							contato += 1
				_testar(contato >= 3, "Falta contato entre peça e cabeça: " + titulo)
				_testar(px.x * s.scale.x <= float(forma.limite_x) + 0.01 and px.y * s.scale.y <= float(forma.limite_y) + 0.01, "Peça maior que o molde: " + titulo)
				_testar((s.z_index < 0) == (modelo == "flor" and d in [3, 4, 5]), "Lado da presilha incorreto: " + titulo)
				if col >= 23 and col <= 25:
					var giro: Array = _dados.chapeus_na_queda[folha][d][col - 23]
					_testar(is_equal_approx(s.rotation_degrees, float(giro[2])), "A peça soltou na queda: " + titulo)
				_medidas["provas_chapelaria"] = int(_medidas.get("provas_chapelaria", 0)) + 1
	visual.vestir({})
	visual.vestir_cosmeticos({})

func _vestir_piloto(visual, modelo: String) -> void:
	visual.vestir({})
	visual.vestir_cosmeticos({"topo": "flor"} if modelo == "flor" else {})
	if modelo == Actor.VisualEquipamento.CHAPEU_DE_PALHA:
		visual.vestir({"chapeu": modelo})

## Verifica o rosto na composição compartilhada pelo porto, jogo e provador.
func _conferir_copa_renderizada(visual, folha: String, corpo: Image) -> void:
	var cabelo_recolhido := 0
	for modelo in [Actor.VisualEquipamento.CHAPEU_DE_PALHA, "flor"]:
		_vestir_piloto(visual, modelo)
		for dir in [0, 1, 2, 4]:
			_pose(folha, dir, 0)
			await _quadros(2)
			var figura: Image = visual.visor().get_texture().get_image()
			var base := corpo.get_region(Rect2i(0, dir * 128, 128, 128))
			var s := visual.partes()[0].sprite as Sprite2D
			var testa := Vector2i((s.position - Vector2(MARGEM)).round())
			var olho := _ancora(folha, "rosto", dir, 0)
			var amostras := [4] if dir == 0 else ([-4] if dir == 4 else [-3, 2])
			for dx in amostras:
				var q := olho + Vector2i(dx, 0)
				var original := base.get_pixelv(q)
				var vestido := figura.get_pixelv(MARGEM + q)
				_testar(absf(original.a - vestido.a) < 0.02, "Rosto apagado: %s/%s/%d" % [folha, modelo, dir])
			var mudou := false
			for y in range(testa.y - 20, testa.y + 4):
				for x in range(testa.x - 18, testa.x + 19):
					var q := Vector2i(x, y)
					if not Rect2i(0, 0, 128, 128).has_point(q):
						continue
					var original := base.get_pixelv(q)
					var vestido := figura.get_pixelv(MARGEM + q)
					if original.a > 0.65 and vestido.a < 0.1:
						if modelo == "flor":
							_testar(false, "O grampo cortou uma mecha: " + folha)
						else:
							cabelo_recolhido += 1
					if absf(original.a - vestido.a) > 0.3 or (original.a > 0.9 and vestido.a > 0.9 and absf(original.r - vestido.r) > 0.18):
						mudou = true
			if modelo != "flor" or dir != 4:
				_testar(mudou, "A peça não apareceu no provador: %s/%s/%d" % [folha, modelo, dir])
	_testar(cabelo_recolhido > 0, "Nenhum fio alto recolhido sob a copa: " + folha)
	_medidas["cabelo_sob_copa_px"] = int(_medidas.get("cabelo_sob_copa_px", 0)) + cabelo_recolhido
	visual.vestir({})
	visual.vestir_cosmeticos({})
