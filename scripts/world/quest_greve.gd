class_name QuestGreve
extends Node
## Questline "Terra da Luz: A Greve do Porto".
## Etapas ficam no WorldState (mundo do jogador); este no so encena cada etapa.

const QID := "terra_da_luz_greve_do_porto"

enum Etapa { FALAR_SIMOA, DEFENDER, FALAR_DRAGAO, ARMAZEM, CHEFE, VOLTAR, CONCLUIDA }

const XP_GREVE_ISOLADA := {
	Etapa.DEFENDER: 40,       # aceitou ficar na linha
	Etapa.FALAR_DRAGAO: 250,  # o bloqueio aguentou
	Etapa.ARMAZEM: 60,
	Etapa.CHEFE: 150,         # achou o livro-caixa
	Etapa.CONCLUIDA: 600,
}

# O Chamado fica concluído tanto na campanha da escola quanto no atalho que
# concede o nível 3. Saves antigos da greve isolada não têm essa missão.
## XP ao entrar em cada etapa, na campanha com o prologo. O prologo (data/missoes) leva ao
## nivel 3 com 460 de XP (o atalho da 400); a greve leva do 3 ao 5: so com o obrigatorio
## (as tres levas e a guarda do armazem, chefe e etapas) da 1.950, o que fecha de 2.350 a
## 2.410 (o nivel 5 pede 2.000; o 6, 3.500). Devedores do chefe sao bonus.
## Ver docs/design/personagem-e-progressao.md, secao 3.
const CHAMADO := "fortaleza_prologo_chamado"
const XP_GREVE_PROLOGO := {
	Etapa.DEFENDER: 20,
	Etapa.FALAR_DRAGAO: 150,
	Etapa.ARMAZEM: 40,
	Etapa.CHEFE: 100,
	Etapa.CONCLUIDA: 360,
}

const OBJETIVOS := {
	Etapa.FALAR_SIMOA: "Fale com Tia Simoa no cais",
	Etapa.DEFENDER: "Defenda o bloqueio dos jangadeiros",
	Etapa.FALAR_DRAGAO: "Fale com Francisco, o Dragão do Mar, no trapiche",
	Etapa.ARMAZEM: "Ache o livro-caixa no Armazém Studart (leste)",
	Etapa.CHEFE: "Derrote O Cobrador",
	Etapa.VOLTAR: "Leve o livro-caixa ao Dragão do Mar",
	Etapa.CONCLUIDA: "Concluída. Explore o cais à vontade",
}

## ondas: lista de [tipo, quantidade]
const ONDAS := [
	[["capanga", 5]],
	[["capanga", 3], ["capanga_rifle", 2], ["fuliginoso", 2]],
	[["capanga", 3], ["capanga_rifle", 2], ["fuliginoso", 4], ["automato_de_lume", 1]],
]

var main: Node        # main.gd (acesso a level, world, player, dialogo)
var npcs := {}        # id -> Npc
var mesa: Interactable
var _wave := -1
var _alive_wave: Array = []
var _guards: Array = []
var _boss: BossCobrador

func setup(m: Node) -> void:
	main = m
	Events.interacted.connect(_on_interacted)

func stage() -> int:
	return WorldState.quest_stage(QID)

func start() -> void:
	var etapa := stage()
	if etapa >= Etapa.CHEFE:
		mesa.enabled = false
	if etapa == Etapa.CHEFE:
		_lights(false)
	_enter(etapa)

func _go(e: int) -> void:
	WorldState.set_quest_stage(QID, e)
	var no_prologo: bool = WorldState.data.quests.get(CHAMADO, {}).get("concluida", false)
	var recompensas := XP_GREVE_PROLOGO if no_prologo else XP_GREVE_ISOLADA
	if recompensas.has(e):
		Personagem.ganhar_xp(recompensas[e], "Terra da Luz: A Greve do Porto")
	WorldState.save()
	_enter(e)

func _enter(e: int) -> void:
	Events.objective_changed.emit(OBJETIVOS[e])
	for n in npcs.values():
		n.marked = false
	if mesa:
		mesa.marked = false
	match e:
		Etapa.FALAR_SIMOA:
			npcs.simoa.marked = true
		Etapa.DEFENDER:
			while _wave + 1 < ONDAS.size() and WorldState.flag(QID + "_leva_%d" % (_wave + 1)):
				_wave += 1
			main.player.respawn_point = main.level.markers.S[0]
			_next_wave()
		Etapa.FALAR_DRAGAO:
			npcs.dragao.marked = true
		Etapa.ARMAZEM:
			mesa.enabled = WorldState.flag(QID + "_armazem_livre")
			mesa.marked = mesa.enabled
			if not mesa.enabled:
				_spawn_guards()
		Etapa.CHEFE:
			_spawn_boss()
		Etapa.VOLTAR:
			npcs.dragao.marked = true
		Etapa.CONCLUIDA:
			pass
	_update_objective_detail()

func _update_objective_detail() -> void:
	if stage() == Etapa.DEFENDER and _wave >= 0:
		var vivos := _alive_wave.filter(func(a): return is_instance_valid(a) and a.alive).size()
		Events.objective_changed.emit("%s: leva %d de %d, restam %d" % [OBJETIVOS[Etapa.DEFENDER], _wave + 1, ONDAS.size(), vivos])
	elif stage() == Etapa.ARMAZEM:
		if _guards.is_empty():
			Events.objective_changed.emit("Examine o livro-caixa na mesa do armazém")
		else:
			Events.objective_changed.emit("Derrote a guarda do Armazém Studart. Restam %d" % _guards.size())

# --- interacoes ---------------------------------------------------------------
func _on_interacted(_pid: int, id: String) -> void:
	if main.dialogue.active:
		return
	var e := stage()
	match id:
		"simoa":
			if e == Etapa.FALAR_SIMOA:
				await _talk("simoa_intro")
				_go(Etapa.DEFENDER)
			elif e >= Etapa.FALAR_DRAGAO and e < Etapa.CONCLUIDA:
				await _talk("simoa_espera")
			else:
				await _talk("jangadeiro")
		"dragao":
			if e == Etapa.FALAR_DRAGAO:
				await _talk("dragao_apos_greve")
				_go(Etapa.ARMAZEM)
			elif e == Etapa.VOLTAR:
				await _final()
			elif e == Etapa.ARMAZEM:
				await _talk("dragao_espera")
		"joana":
			await _talk("joana_espera")
		"jangadeiro":
			await _talk("jangadeiro")
		"mesa":
			if e == Etapa.ARMAZEM and mesa.enabled:
				mesa.enabled = false
				WorldState.add_item("livro_caixa")
				_lights(false)
				await _talk("livro_caixa")
				_go(Etapa.CHEFE)

func _talk(id: String) -> String:
	main.set_controls(false)
	var c: String = await main.dialogue.play(id)
	main.set_controls(true)
	return c

# --- ondas --------------------------------------------------------------------
func _next_wave() -> void:
	_wave += 1
	if _wave >= ONDAS.size():
		Events.toast.emit("A rua está livre. O bloqueio aguentou!")
		WorldState.add_rep("jangadeiros", 10)
		_go(Etapa.FALAR_DRAGAO)
		return
	main.say_bark("onda_%d" % (_wave + 1))
	_alive_wave.clear()
	var entradas: Array = main.level.markers.E
	var k := 0
	for grupo in ONDAS[_wave]:
		for i in grupo[1]:
			var entrada: Vector2 = entradas[k % entradas.size()]
			var pos: Vector2 = main.level.ponto_livre(entrada + Vector2(randf_range(-30, 30), randf_range(-15, 15)), entrada)
			k += 1
			var en: Enemy = main.spawn_enemy(grupo[0], pos)
			en.always_aggro = true
			_alive_wave.append(en)
	_update_objective_detail()

func _process(_delta: float) -> void:
	if stage() == Etapa.DEFENDER and _wave >= 0 and _wave < ONDAS.size():
		var vivos := _alive_wave.filter(func(a): return is_instance_valid(a) and a.alive)
		if vivos.size() != _alive_wave.size():
			_alive_wave = vivos
			_update_objective_detail()
			if vivos.is_empty():
				WorldState.set_flag(QID + "_leva_%d" % _wave)
				WorldState.save()
				_next_wave()
	elif stage() == Etapa.ARMAZEM and not _guards.is_empty():
		var vivos := _guards.filter(func(a): return is_instance_valid(a) and a.alive)
		if vivos.size() != _guards.size():
			_guards = vivos
			if _guards.is_empty():
				WorldState.set_flag(QID + "_armazem_livre")
				WorldState.save()
				mesa.enabled = true
				mesa.marked = true
			_update_objective_detail()

# --- armazem e chefe ------------------------------------------------------------
func _spawn_guards() -> void:
	var kinds := ["devedor", "capanga_rifle", "fuliginoso", "automato_de_lume"]
	var i := 0
	for pos in main.level.markers.G:
		_guards.append(main.spawn_enemy(kinds[i % kinds.size()], pos))
		i += 1

func _spawn_boss() -> void:
	_boss = BossCobrador.new()
	_boss.position = main.level.markers.B[0]
	_boss.modulate.a = 0.0
	main.world.add_child(_boss)
	_boss.face(main.player.global_position - _boss.global_position)
	var tw := _boss.create_tween()
	tw.tween_property(_boss, "modulate:a", 1.0, 1.2)
	tw.tween_callback(func(): _boss.active = true)
	main.player.respawn_point = main.level.cell_pos(Vector2i(30, 6))
	_boss.defeated.connect(_on_boss_defeated)

func _on_boss_defeated() -> void:
	# limpa devedores que sobraram
	for en in get_tree().get_nodes_in_group("inimigos"):
		if en is Enemy and en.kind == "devedor" and en.alive:
			en.die(null)
	await get_tree().create_timer(1.4, false).timeout
	await _talk("cobrador_morre")
	_lights(true)
	_go(Etapa.VOLTAR)

func _lights(on: bool) -> void:
	main.set_darkness(not on)
	for l in main.level.yard_lamps:
		var tw: Tween = l.create_tween()
		tw.tween_property(l, "energy", 0.95 if on else 0.08, 1.0)

# --- final e escolha -----------------------------------------------------------
func _final() -> void:
	var c := await _talk("final")
	WorldState.choose("greve_livro_caixa", c)
	WorldState.add_rep("jangadeiros", 15)
	WorldState.add_rep("casa_studart", -20)
	if c == "jornal":
		WorldState.add_rep("sociedade_libertadora", 20)
		await _talk("final_jornal")
	else:
		WorldState.set_flag("henriqueta_aliada")
		await _talk("final_henriqueta")
	WorldState.complete_quest(QID)
	_go(Etapa.CONCLUIDA)
	main.show_end_card()
