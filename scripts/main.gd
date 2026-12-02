extends Node2D
## Monta o jogo: mapas (escola, centro, Passeio Publico e porto), jogador, NPCs, camera,
## interface, o prologo em dados (Missoes) e a greve do porto (QuestGreve). A criacao
## abre as campanhas de Fortaleza (pelo prologo ou pela greve) e o ensaio.

signal mapa_carregado(id: String)

const PortoVisual = preload("res://scripts/world/porto_visual.gd")
var porto: PortoVisual
var level: Level
var world: Node2D
var player: Player
var camera: Camera2D
var hud: Hud
var dialogue: DialogueBox
var quest: QuestGreve
var missoes: Missoes
var night: CanvasModulate
var _shake := 0.0
var _started := false
const Criacao = preload("res://scripts/ui/criacao_personagem.gd")
var _title: Criacao
# As ferramentas de captura consultam a tela de criação atualmente aberta.
var _criacao: Criacao:
	get:
		return _title
var _help: CanvasLayer

const NIGHT := Color(0.22, 0.24, 0.38)
const DARK := Color(0.24, 0.15, 0.26)

## Luz de cada hora (Fortaleza: sol branco de dia, entardecer de poeira, noite de Lume).
const LUZES := {"dia": Color(1.0, 0.97, 0.9), "tarde": Color(0.93, 0.74, 0.6), "noite": NIGHT}

var mapa_atual := ""
var npcs_mapa := {}       # id -> Npc no mapa atual (do mapa e das quests)
var falas := {}           # id do NPC -> dialogo de conversa (data/mapas/<id>.json)
var saidas: Array = []    # Interactables de saida do mapa atual
var vista_ativa := false
var _npcs_db: Dictionary = {}
var _modo_inicio := "prologo"
var _fade: ColorRect
var _vista_tela: ColorRect
var _diario: Diario

func _ready() -> void:
	randomize()
	night = CanvasModulate.new()
	night.color = NIGHT
	add_child(night)

	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	add_child(world)
	_npcs_db = Contexto.ler_banco("res://data/npcs.json", "res://data/npcs")

	player = Player.new()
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

	WorldState.aparencia_mudou.connect(_atualizar_aparencia)

	hud = Hud.new()
	hud.player = player
	hud.inventario_solicitado.connect(abrir_ficha.bind(FichaPersonagem.ABA_INVENTARIO))
	add_child(hud)
	dialogue = DialogueBox.new()
	add_child(dialogue)

	quest = QuestGreve.new()
	add_child(quest)
	quest.setup(self)
	missoes = Missoes.new()
	add_child(missoes)
	missoes.setup(self)
	_make_overlays()
	carregar_mapa("escola", "", false)  # a escola do prologo e o fundo da tela de titulo

	Events.screen_shake.connect(func(s): _shake = maxf(_shake, s))
	Events.dialogue_requested.connect(_on_dialogo_comecou)
	Events.actor_damaged.connect(_on_damage_number)
	_make_title()
	var pk := _PauseKey.new()
	pk.cb = _toggle_pause
	add_child(pk)
	set_controls(false)

var _npcs := {}
var _mesa: Interactable
var _pet: Fauna
var _wardrobe: GuardaRoupa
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

func _atualizar_aparencia() -> void:
	var look := WorldState.aparencia()
	if player.look != look:
		player.apply_look(look)
	_update_pet()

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
	if _wardrobe != null or not _started or _ficha != null or _end_card != null or dialogue.active or _diario != null or (_help and _help.visible):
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
## A tela de criacao e a tela de titulo (scripts/ui/criacao_personagem.gd): classe,
## figurino, nome, origem e atributos. "Entrar" abre a campanha salva da classe (ou cria
## uma e comeca o prologo); "Testar do inicio" joga uma sessao temporaria, sem tocar no
## save. Cada classe tem a sua campanha (WorldState.abrir_personagem).
## modo: "prologo" ou "greve", o ponto de partida que a criacao propoe para a campanha nova.
func abrir_criacao(modo := "prologo") -> void:
	if not _started and _title:
		_modo_inicio = modo
		_title.definir_inicio(modo)
		_title.show()

## Atalho para ferramentas e testes: cria com as sugestoes, sem passar pela tela.
## modo "greve" pula o prologo (vai direto a greve do porto); "prologo" comeca da escola.
## ensaio = sessao temporaria (o save da classe nao muda).
func comecar_rapido(nome := "Benedito", origem := "jangadeiro", modo := "greve", classe := "atirador", ensaio := true) -> void:
	var ficha := {"nome": nome, "classe": classe, "origem": origem, "casa_de_fora": "studart",
		"atributos": Personagem.classe(classe).sugestao.duplicate(), "modo": modo}
	iniciar_personagem(classe, 0, 0, nome, ensaio, ficha)

## Compatibilidade com a criacao antiga, que entregava (ficha, aparencia).
func comecar(ficha_criada: Dictionary, look: Dictionary) -> void:
	var ficha := ficha_criada.duplicate(true)
	ficha.aparencia = look
	iniciar_personagem(ficha.classe, int(ficha.get("cabelo", 0)), int(ficha.get("roupa", 0)), ficha.nome, false, ficha)

## Abre (ou cria) a campanha da classe e entra no jogo. Campanha com missoes feitas
## continua de onde parou; campanha nova comeca no "modo" da ficha: o prologo ou a greve
## (escolhida no Percurso da criacao ou no atalho de teste).
func iniciar_personagem(id: String, cabelo: int, roupa: int, nome: String, ensaio := false, ficha: Dictionary = {}) -> void:
	if _started or not Personagem.classe(id).get("jogavel", false):
		return
	var perfil := ficha.duplicate(true)
	perfil.nome = nome.strip_edges().left(28)
	perfil.cabelo = clampi(cabelo, 0, 1)
	perfil.roupa = clampi(roupa, 0, 1)
	var salvo_antes := {} if ensaio else WorldState.dados_da_classe(id)
	var continua: bool = not salvo_antes.get("quests", {}).is_empty()
	var erro := WorldState.abrir_personagem(id, perfil, ensaio)
	if erro != OK:
		if _title:
			_title.apresentar_erro("Não foi possível abrir o progresso. Você pode testar do início.")
		return
	_entrar_no_mundo()
	if continua:
		missoes.adaptar_save_antigo()
		await carregar_mapa(missoes.mapa_para_continuar(), "", false)
		_started = true
		set_controls(true)
		missoes.continuar()
	else:
		_modo_inicio = str(perfil.get("modo", perfil.get("inicio", "prologo")))
		# o mapa do titulo foi montado para a classe da tela; a campanha monta o seu (os
		# moradores da escola mudam com a classe)
		await carregar_mapa("porto" if _modo_inicio == "greve" else "escola", "", false)
		_started = true
		set_controls(true)
		var com_bolsa: bool = ensaio and _modo_inicio == "greve" and perfil.get("bolsa_de_ensaio", false)
		var amostra: Dictionary = Catalogo.regras().get("ensaio_greve", {}) if com_bolsa else {}
		missoes.iniciar(_modo_inicio, int(amostra.get("nivel", 3)))
		if com_bolsa:
			var arma_de_ensaio := String(amostra.arma_por_classe[id])
			if Inventario.quantidade(arma_de_ensaio) == 0:
				Inventario.adicionar(arma_de_ensaio)
			for item: String in amostra.itens:
				Inventario.adicionar(item, int(amostra.itens[item]))

## Jogador com a classe, o figurino e a aparencia da campanha aberta; fecha o titulo.
func _entrar_no_mundo() -> void:
	var salvo: Dictionary = WorldState.data.get("personagem", {})
	player.configurar_classe(WorldState.classe_atual, int(salvo.get("cabelo", 0)), int(salvo.get("roupa", 0)))
	_atualizar_aparencia()
	player.atualizar_ficha()
	player.hp = player.max_hp
	if not String(Personagem.data.nome).is_empty():
		player.display_name = Personagem.data.nome
	Session.players[player.player_id] = {"nome": player.display_name, "classe": WorldState.classe_atual}
	if not player.aparencia_alterada.is_connected(_salvar_figurino):
		player.aparencia_alterada.connect(_salvar_figurino)
	if _title:
		_title.hide()
		_title.queue_free()
		_title = null
	if _help:
		_help.queue_free()
	_make_help()
	hud.show()

func _salvar_figurino() -> void:
	if _started and WorldState.data.has("personagem"):
		WorldState.data.personagem.cabelo = player.cabelo
		WorldState.data.personagem.roupa = player.roupa
		WorldState.save()

## Salva e volta para a tela de criacao (outra classe, outra campanha).
func trocar_personagem() -> void:
	if not _started:
		return
	if WorldState.save() != OK:
		Events.toast.emit("Não foi possível salvar a partida atual.")
		return
	get_tree().paused = false
	set_controls(false)
	_started = false
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()
	else:
		# Um simulador ou teste pode hospedar o jogo como filho de outra cena.
		var pai := get_parent()
		var proxima := load("res://scenes/main.tscn").instantiate() as Node
		pai.remove_child(self)
		pai.add_child(proxima)
		queue_free()
## Ficha do personagem: aba 0 = atributos (P), aba 1 = habilidades (K), vertente, status e
## inventario (I) (as constantes ABA_* de FichaPersonagem).
## Pausa o jogo enquanto esta aberta (so no modo offline; no coop o mundo segue).
func abrir_ficha(aba := 0) -> void:
	if not _started or _ficha != null or _wardrobe != null or _end_card != null or dialogue.active or (_help and _help.visible) or _diario != null:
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
	set_controls(not dialogue.active and _end_card == null and _ficha == null and _wardrobe == null and _diario == null)

## Um dialogo que comeca (ex.: depois de um temporizador) fecha a ficha e o guarda-roupa.
func _on_dialogo_comecou(_id: String) -> void:
	if _ficha:
		_ficha.close()
	if _wardrobe:
		_wardrobe.close()
	if _diario:
		_diario.close()
	if _help and _help.visible:
		_help.visible = false
		get_tree().paused = false

# --- mapas ------------------------------------------------------------------------
## Troca o mapa: limpa o mundo (ficam o jogador e o mascote), monta o novo, poe o jogador
## no ponto de chegada e cria NPCs, saidas e bichos do mapa. "porto" e o mapa da greve.
func carregar_mapa(id: String, ponto := "", fade := true) -> void:
	if fade and _started:
		await _escurecer(true)
	_desmontar_porto()
	for c in world.get_children():
		if c == player or c == _pet:
			continue
		world.remove_child(c)
		c.queue_free()
	if level:
		remove_child(level)
		level.queue_free()
	_npcs = {}
	_mesa = null
	npcs_mapa.clear()
	falas.clear()
	saidas.clear()
	level = Level.new()
	add_child(level)
	move_child(level, world.get_index())
	mapa_atual = id
	if id == "porto":
		level.build("res://data/porto.txt", world)
	else:
		level.build_mapa(id, world)
	var pos := posicao_do_ponto(ponto if ponto != "" else ("S" if id == "porto" else "inicio"))
	if pos == Vector2.INF:
		pos = level.cell_pos(level.size / 2)
	player.global_position = pos
	player.respawn_point = pos
	player.velocity = Vector2.ZERO
	camera.reset_smoothing()
	if id == "porto":
		_spawn_npcs()
		_spawn_fauna()
		quest.npcs = _npcs
		quest.mesa = _mesa
		var saida := Interactable.new()
		saida.interact_id = "saida:centro"
		saida.prompt = "Ir para a rua do Comércio"
		saida.set_meta("para", "centro")
		saida.set_meta("chegada", "chegada_porto")
		saida.position = level.markers.E[0] + Vector2(-40, 0)
		world.add_child(saida)
		saidas.append(saida)
		night.color = NIGHT
		# o porto do Codex: cenario em 3D com as figuras do elenco projetadas no piso
		porto = PortoVisual.new()
		add_child(porto)
		porto.montar(level, world, camera)
	else:
		_spawn_npcs_mapa()
		_spawn_saidas()
		for f in level.meta.get("fauna", []):
			var bicho := Fauna.new()
			bicho.especie = f[0]
			bicho.modo = f[1]
			bicho.position = posicao_do_ponto(f[2]) + Vector2(30, -10)
			world.add_child(bicho)
		set_luz(level.meta.get("luz", "dia"), false)
	if _pet and is_instance_valid(_pet):
		_pet.global_position = pos + Vector2(-30, 14)
	mapa_carregado.emit(id)
	if fade and _started:
		await _escurecer(false)

## Sai do porto em 3D: quem continua no mundo (jogador, mascote) volta a ser desenhado em 2D.
func _desmontar_porto() -> void:
	if porto == null:
		return
	porto.desmontar()
	porto.queue_free()
	porto = null

## Posicao de um ponto com nome (ou letra) no mapa atual; Vector2.INF se nao houver.
func posicao_do_ponto(nome: String) -> Vector2:
	if mapa_atual == "porto":
		var lista: Array = level.markers.get(nome, [])
		return lista[0] if lista.size() > 0 else Vector2.INF
	return level.ponto(nome)

func _spawn_npcs_mapa() -> void:
	for n in level.meta.get("npcs", []):
		if not Contexto.cond(n.get("se")):
			continue
		var lugares: Array = level.pontos(n.ponto) if n.get("todos", false) else [level.ponto(n.ponto)]
		for indice in lugares.size():
			var pos: Vector2 = lugares[indice]
			if pos != Vector2.INF:
				var npc := spawn_npc(n.id, pos, indice)
				if n.has("fala"):
					falas[n.id] = n.fala
				else:
					npc.enabled = false

## Cria (ou move) um NPC do elenco de data/npcs.json.
func spawn_npc(id: String, pos: Vector2, indice := 0) -> Npc:
	# O primeiro marcador continua sendo a referência das missões. Os figurantes
	# repetidos compartilham arte e interação, mas ocupam seus próprios pontos.
	var chave := id if indice == 0 else "%s:%d" % [id, indice]
	var velho = npcs_mapa.get(chave)
	if velho and is_instance_valid(velho):
		velho.position = pos
		return velho
	var achado = Contexto.por_classe(_npcs_db, id)  # "<id>@<classe>": o mestre e os colegas de cada escola
	var d: Dictionary = achado if achado is Dictionary else {}
	var n := Npc.new()
	n.interact_id = id
	var variante := id + "@" + String(Personagem.data.get("classe", ""))
	n.atlas_morador = variante.replace("@", "_") if _npcs_db.has(variante) else id
	n.display_name = d.get("nome", "")
	n.sheet = d.get("folha", "jangadeiro")
	n.look = d.get("look", {})
	n.escala = float(d.get("escala", 1.0))
	n.brilho = bool(d.get("brilho", false))
	n.prompt = "Falar com " + n.display_name if n.display_name != "" else "Falar"
	n.position = pos
	world.add_child(n)
	npcs_mapa[chave] = n
	return n

func remover_npc(id: String) -> void:
	var n = npcs_mapa.get(id)
	npcs_mapa.erase(id)
	if n and is_instance_valid(n):
		n.enabled = false
		n.marked = false
		var tw: Tween = n.create_tween()
		tw.tween_property(n, "modulate:a", 0.0, 0.8)
		tw.tween_callback(n.queue_free)

func _spawn_saidas() -> void:
	for sd in level.meta.get("saidas", []):
		var it := Interactable.new()
		it.interact_id = "saida:" + sd.para
		it.prompt = "Ir para " + Contexto.texto(sd.get("nome", sd.para))
		it.radius = 80.0
		it.marker_height = 70.0
		it.set_meta("para", sd.para)
		it.set_meta("chegada", sd.get("chegada", ""))
		it.position = level.ponto(sd.ponto)
		world.add_child(it)
		saidas.append(it)

## Luz da hora: "dia", "tarde" ou "noite".
func set_luz(nome: String, suave := true) -> void:
	var c: Color = LUZES.get(nome, NIGHT)
	if not suave:
		night.color = c
		return
	var tw := create_tween()
	tw.tween_property(night, "color", c, 1.5)

## A greve do porto (quest em codigo) dentro da cadeia do prologo.
func iniciar_greve() -> void:
	if mapa_atual != "porto":
		await carregar_mapa("porto", "S")
	hud.quest_title = "Terra da Luz: A Greve do Porto"
	night.color = NIGHT
	quest.start()

func _escurecer(fechar: bool) -> void:
	_fade.visible = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0 if fechar else 0.0, 0.35)
	await tw.finished
	if not fechar:
		_fade.visible = false

func _make_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 15
	add_child(cl)
	_vista_tela = ColorRect.new()
	_vista_tela.color = Color(0.3, 0.55, 1.0, 0.16)
	_vista_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vista_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista_tela.visible = false
	cl.add_child(_vista_tela)
	var cf := CanvasLayer.new()
	cf.layer = 40
	add_child(cf)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.visible = false
	cf.add_child(_fade)

## Continuar: carrega a ficha e o mundo salvos e volta para a etapa onde parou.
## Recarrega do disco a campanha da classe atual (ficha e mundo) e volta para onde
## parou (o teste de fumaca usa para conferir a retomada no meio de cada etapa).
func continuar() -> bool:
	if WorldState.ensaio or not WorldState.load_save() or not Personagem.load_save() or not Personagem.data.get("criado", false):
		return false
	_entrar_no_mundo()
	missoes.adaptar_save_antigo()
	await carregar_mapa(missoes.mapa_para_continuar(), "", false)
	_started = true
	set_controls(true)
	missoes.continuar()
	return true

func abrir_diario() -> void:
	if not _started or _diario != null or _ficha != null or _wardrobe != null or _end_card != null or dialogue.active or (_help and _help.visible):
		return
	_diario = Diario.new()
	_diario.missoes = missoes
	_diario.fechou.connect(func():
		_diario = null
		get_tree().paused = false
		_devolver_controles())
	set_controls(false)
	add_child(_diario)
	get_tree().paused = Session.mode == Session.Mode.OFFLINE

func _spawn_npcs() -> void:
	_npcs.simoa = _npc("simoa", "tia_simoa", "Tia Simoa", level.markers.T[0], 0, "Falar com Tia Simoa")
	_npcs.dragao = _npc("dragao", "dragao", "Francisco, o Dragão do Mar", level.markers.D[0], 0, "Falar com o Dragão do Mar")
	_npcs.joana = _npc("joana", "joana", "Joana Quitéria", level.markers.O[0], 1, "Falar com Joana")
	var i := 0
	for pos in level.markers.j:
		_npc("jangadeiro", "jangadeiro", "Jangadeiro", pos, [0, 1, 4, 2, 7][i % 5], "Falar com o jangadeiro")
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
	if porto:
		porto.escurecer(dark)
	var tw := create_tween()
	tw.tween_property(night, "color", DARK if dark else NIGHT, 1.2)

func say_bark(id: String) -> void:
	var d: Dictionary = dialogue.db.get(id, {})
	for l in d.get("linhas", []):
		Events.toast.emit("%s: \"%s\"" % [l.quem, l.texto])

func _process(delta: float) -> void:
	# a Vista: segurar V realca pistas (sem dano)
	var v := _started and player.controls_enabled and Input.is_action_pressed("vista")
	if v != vista_ativa:
		vista_ativa = v
		hud.vista = v
		_vista_tela.visible = v
		for p in get_tree().get_nodes_in_group("pistas"):
			p.set_vista(v)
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
	if not _started or _ficha or _wardrobe or _end_card or _diario or dialogue.active or not player.controls_enabled or not _help:
		return
	_help.visible = not _help.visible
	get_tree().paused = _help.visible
	if _help.visible:
		_help.get_node("Conteudo").find_child("VoltarAoCais", true, false).grab_focus()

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
	if _started and _ficha == null and _diario == null and not get_tree().paused and event.is_action_pressed("diario"):
		abrir_diario()
		get_viewport().set_input_as_handled()
		return
	if _started and _ficha == null and _diario == null and not get_tree().paused:
		if event.is_action_pressed("ficha") or event.is_action_pressed("habilidades"):
			abrir_ficha(FichaPersonagem.ABA_ATRIBUTOS if event.is_action_pressed("ficha") else FichaPersonagem.ABA_HABILIDADES)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("inventario"):
			abrir_ficha(FichaPersonagem.ABA_INVENTARIO)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("nivel_teste"):
			# so para testar a progressao no prototipo: sobe 1 nivel (passa do teto da fase)
			Personagem.liberar_teto = true
			Personagem.ganhar_xp(Personagem.xp_para_proximo() - int(Personagem.data.xp), "teste (F9)")
			Personagem.liberar_teto = false
			get_viewport().set_input_as_handled()
			return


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
	var topo: float = actor.altura() + 4.0 if actor.has_method("altura") else 112.0
	l.position = actor.global_position + Vector2(randf_range(-18, 6), -topo)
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
	vb.name = "Conteudo"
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
	_title = Criacao.new()
	add_child(_title)
	_title.montar(player.cabelo, player.roupa)
	_title.entrar.connect(iniciar_personagem)
	hud.hide()

## Pausa (Esc): controles da classe, figurino (cabelo e traje) e trocar de personagem.
func _make_help() -> void:
	var nomes := []
	for acao in ["hab_1", "hab_2", "hab_3"]:
		var hab := Personagem.habilidade_no_slot(acao)
		nomes.append(Personagem.habilidade(hab).get("nome", "livre") if hab != "" else "livre")
	var mecanica := ""
	var basico := "Ataque"
	for h in Personagem.classe_atual().get("habilidades", []):
		if h.get("tipo", "") == "mecanica":
			mecanica = h.get("nome", "")
		elif h.get("tipo", "") == "basico":
			basico = h.get("nome", basico)
	var linhas := [
		["Pausado", 30, GOLD],
		["%s  ·  %s" % [Personagem.titulo_classe(), player.kit.recurso_nome() if player.kit else ""], 18, PALE],
		["WASD ou botão direito · Andar     Mouse · Mirar     Botão esquerdo · %s" % basico, 15, PALE],
		["Q · %s     E · %s     F · %s     T · quarta tecla no nível 10     Z · suprema no nível 20" % nomes, 15, PALE],
		["R · %s     Espaço · Esquiva (invulnerável)     1 a 4 · Itens (1 · Garrafada)     G · Interagir     X · Sentar" % (mecanica if mecanica != "" else "mecânica da classe"), 15, GREY],
		["P · Ficha e atributos     K · Árvore de habilidades     I · Inventário     C · Guarda-roupa     J · Diário     V (segurar) · Vista", 15, GREY],
		["Áreas no chão avisam golpes: saia delas!     F9 · sobe 1 nível (teste)", 13, GREY],
	]
	_help = _panel_layer(linhas)
	var conteudo := _help.get_node("Conteudo") as VBoxContainer
	var figurino := preload("res://scripts/ui/figurino.gd").new()
	conteudo.add_child(figurino)
	figurino.montar(player)
	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	conteudo.add_child(botoes)
	var voltar := Button.new()
	voltar.name = "VoltarAoCais"
	voltar.text = "Voltar ao jogo · Esc"
	voltar.pressed.connect(_toggle_pause)
	botoes.add_child(voltar)
	var trocar := Button.new()
	trocar.name = "TrocarPersonagem"
	trocar.text = "Trocar de personagem"
	trocar.pressed.connect(trocar_personagem)
	botoes.add_child(trocar)
	_help.visible = false

func show_end_card() -> void:
	var escolha := "o jornal da Sociedade Libertadora" if WorldState.choice("greve_livro_caixa") == "jornal" else "Dona Henriqueta Studart"
	var rep: Dictionary = WorldState.data.reputacao
	var aviso := "Esta escolha vale para este teste." if WorldState.ensaio else "Esta escolha fica salva no seu mundo."
	var card := _panel_layer([
		["\"No porto do Ceará não se embarcam mais escravos.\"", 22, GOLD],
		["A greve terminou · o prólogo continua", 16, PALE],
		["O livro-caixa foi para %s." % escolha, 15, PALE],
		["Reputação: Jangadeiros %+d · Sociedade Libertadora %+d · Casa Studart %+d" % [rep.jangadeiros, rep.sociedade_libertadora, rep.casa_studart], 14, GREY],
		["Réis: %d · Lume: %d" % [WorldState.item_count("reis"), WorldState.item_count("lume")], 14, GREY],
		[aviso + " Clique para continuar explorando.", 13, GREY],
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
	_devolver_controles()

## Cartao do fim do prologo: o que ficou decidido e para onde a estrada vai.
func fim_do_prologo() -> void:
	var abrigo := {"escola": "na escola", "brigada": "com a Brigada do Oculto", "gabinete": "no Gabinete"}
	var livro := "com o jornal da Sociedade Libertadora" if WorldState.choice("greve_livro_caixa") == "jornal" else "com Dona Henriqueta Studart"
	var card := _panel_layer([
		["Fim do prólogo", 34, GOLD],
		["Fortaleza, 1850. Mais um Desperto entra na roda.", 16, PALE],
		["Na noite dos tocados você dormiu %s. O livro-caixa ficou %s." % [abrigo.get(WorldState.choice("prologo_abrigo"), "na escola"), livro], 15, PALE],
		["Nível %d · cartas no diário (J) · carta de ofício com o verso em branco" % int(Personagem.data.nivel), 14, GREY],
		["Trem de Lume para Quixadá e Baturité, barco para Aracati, estrada para o sertão: nas próximas versões.", 14, GREY],
		["Coop e hub abrem aqui, no Mercado Central (proposta; ainda não implementado).", 13, GREY],
		["Clique para continuar explorando a cidade.", 13, GREY],
	], 0.72)
	_end_card = card
	set_controls(false)
	print("prologo ok: nivel ", Personagem.data.nivel, " abrigo ", WorldState.choice("prologo_abrigo"), " livro ", WorldState.choice("greve_livro_caixa"))
	await get_tree().create_timer(0.6).timeout
	while true:
		await get_tree().process_frame
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_SPACE):
			break
	card.queue_free()
	_end_card = null
	_devolver_controles()
