extends SceneTree
## Teste dos kits de classe. Cria a classe (ensaio, direto no porto), sobe ao nivel 35 e,
## para a base e para cada linha com cada especializacao, aprende tudo no grau maximo e
## usa o basico, a mecanica (R) e cada ativa e variante do Espaco em bonecos de treino.
## Conta dano, cura, estados aplicados, deslocamento e recurso gasto, e salva uma captura
## por habilidade (para conferir o efeito provisorio contra o pedido de arte).
##
## Uso: xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 \
##        -s tools/testes/kits.gd -- <pasta_saida> <classe> [--rapido] [--so=<linha>]
##   --rapido: sem capturas. --so: so a base e as combinacoes dessa linha.
## Uma linha por habilidade ("hab <combo> <id>: ...") e no fim
## "kits ok: <classe> ..." ou "kits FALHOU: <classe> ...". Procure tambem "SCRIPT ERROR"
## no log: erro de script nao derruba o teste, mas reprova o kit.
##
## Habilidade que precisa de mais que um toque (segurar, canalizar, combo) pode ser
## testada pelo proprio kit: Kit.teste_habilidade(id, alvo) devolve true se cuidou do uso.

## O boneco (tools/testes/boneco.gd) e o tiro (Projectile) estendem o Actor, que usa os
## autoloads: carregados em tempo de execucao para o script do -s compilar sem eles.
const BONECO := "res://tools/testes/boneco.gd"
const PROJETIL := "res://scripts/combat/projectile.gd"

class EntradaDaRoda extends LocalInput:
	var quadro := PlayerInput.new()

	func poll(_world: Node2D) -> PlayerInput:
		return quadro

var out := ""
var classe := "atirador"
var rapido := false
var so_linha := ""
var main: Node
var P: Node
var p
var bonecos: Array = []
var _dano := 0
var _estados: Array = []
var _falhas: Array = []
var _avisos: Array = []
var _testadas := 0
var _em_breve: Array = []
var origem := Vector2.ZERO
## Direcao dos bonecos: ao longo da fileira 14 do cais, que fica livre ate a coluna 24.
var DIR := Vector2.RIGHT

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0] if args.size() > 0 else "user://kits"
	for a in args.slice(1):
		if a == "--rapido":
			rapido = true
		elif a.begins_with("--so="):
			so_linha = a.trim_prefix("--so=")
		elif not a.begins_with("--"):
			classe = a
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func wait(s: float) -> void:
	await create_timer(s).timeout

func shot(nome: String) -> void:
	if rapido:
		return
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out.path_join(nome + ".png"))

func _run() -> void:
	P = root.get_node("Personagem")
	var E := root.get_node("Events")
	E.actor_damaged.connect(func(a, qtd, _c):
		if a in bonecos:
			_dano += int(qtd))
	await wait(0.5)
	if not P.classe(classe).get("jogavel", false):
		print("kits FALHOU: ", classe, " nao e jogavel")
		quit(1)
		return
	main.comecar_rapido("Teste", "jangadeiro", "greve", classe, true)
	for i in 200:
		if main._started and main.mapa_atual == "porto" and not main._fade.visible:
			break
		await wait(0.05)
	p = main.player
	origem = main.level.cell_pos(Vector2i(13, 14))
	DIR = (main.level.cell_pos(Vector2i(20, 14)) - origem).normalized()
	p.global_position = origem
	main.camera.global_position = origem
	for i in 4:
		var b = load(BONECO).new()
		main.world.add_child(b)
		b.estado_aplicado.connect(func(id): _estados.append(id))
		bonecos.append(b)
	p.estado_aplicado.connect(func(id): _estados.append("jogador:" + id))
	P.liberar_teto = true  # o teste passa do teto de nivel da fase (20)
	while int(P.data.nivel) < 35:
		P.ganhar_xp(P.xp_para_proximo(), "teste dos kits")
	await wait(0.3)
	if classe == "capoeirista":
		await _testar_jogo_da_estiva()
	# a Garapa devolve recurso de verdade (a Polvora do Atirador sao as cargas do tambor)
	var I := root.get_node("Inventario")
	p.kit.recurso = 0.0
	if "ammo" in p.kit:
		p.kit.ammo = 0
	await process_frame
	I.recargas.clear()
	I.definir_quantidade("garapa", 1)
	var bebeu: bool = I.usar("garapa", p, false)
	await process_frame
	await process_frame
	print("garapa: usou=%s recurso=%.1f de %.0f" % [bebeu, p.kit.recurso, p.kit.recurso_max()])
	if not bebeu or p.kit.recurso < 0.99:
		_falhas.append("garapa nao devolveu %s" % p.kit.recurso_nome())
	var combos: Array = [["", ""]]
	for ln in P.classe_atual().get("linhas", []):
		if so_linha != "" and ln.id != so_linha:
			continue
		for fi in ln.get("finais", []):
			combos.append([ln.id, fi.id])
	for c in combos:
		await _testar_combo(c[0], c[1])
	# cada vertente com todos os talentos e a suprema (sem linha, para isolar o efeito)
	for vt in P.classe_atual().get("vertentes", []):
		if so_linha == "" or so_linha == vt.id:
			await _testar_combo("", "", vt.id)
	_em_breve.sort()
	print("em breve (sem codigo): ", _em_breve.size(), " ", _em_breve)
	for a in _avisos:
		print("  aviso: ", a)
	if _falhas.is_empty():
		print("kits ok: %s (%d usos testados, %d avisos)" % [classe, _testadas, _avisos.size()])
		quit(0)
	else:
		for f in _falhas:
			print("  falha: ", f)
		print("kits FALHOU: %s (%d falhas de %d usos)" % [classe, _falhas.size(), _testadas])
		quit(1)

## Uma ficha nova começa de mãos livres. Guarda e golpe seguem o item que está
## vestido agora, até quando o jogador troca de arma durante a mesma luta.
func _testar_jogo_da_estiva() -> void:
	var inv := root.get_node("Inventario")
	var navalha := 0
	for peca in inv.pecas():
		if peca.id == "navalha_de_roda":
			navalha = int(peca.uid)
	if inv.quantidade("navalha_de_roda") != 1 or navalha <= 0 or not inv.no_slot("arma").is_empty():
		_falhas.append("o início deve dar uma navalha guardada na bolsa")
		return
	_testar_passos_de_ginga(navalha)
	for armada in [false, true, false]:
		if armada:
			if inv.equipar(navalha) != "":
				_falhas.append("a navalha não pôde ser equipada")
				return
		else:
			inv.desequipar("arma")
		_preparar()
		p.kit.configurar()
		for i in 3:
			bonecos[0].global_position = origem + DIR * 46.0
			p.kit.basico(DIR, PlayerInput.new())
			var sufixo := "_equipado" if armada and i == 2 else "_livre"
			if not p._folha_do_corpo().ends_with(sufixo):
				_falhas.append("postura do golpe %s da sequência (navalha equipada=%s): esperava %s" % [i + 1, armada, sufixo])
			if i < 2:
				await wait(0.42)
		var folha: String = p._folha_do_corpo()
		if _dano <= 0 or ("sangrando" in _estados) != armada or p.tem_navalha() != armada or not folha.ends_with("_equipado" if armada else "_livre"):
			_falhas.append("o terceiro golpe e o corpo não acompanharam a navalha (equipada=%s, dano=%s, estados=%s, folha=%s)" % [armada, _dano, _estados, folha])
		if armada:
			p.cds.clear()
			var meia_lua: bool = p.usar_habilidade("meia_lua_da_estiva", DIR, DIR, origem + DIR * 50)
			if not meia_lua or not p._folha_do_corpo().ends_with("_livre"):
				_falhas.append("Meia-lua equipada deve usar o chute de mãos livres")
	p.kit.configurar()
	p.kit.recurso = 0
	var input_roda := PlayerInput.new()
	input_roda.pressed["recarregar"] = true
	p.kit.tick(0.0, input_roda)
	var cadencia: float = p.kit.recurso
	p.kit.tick(0.0, input_roda)
	var ganho_esperado := float(P.param("ginga_da_roda", "ganho"))
	if P.grau("ouvido_da_roda") > 0:
		ganho_esperado += float(P.param("ouvido_da_roda", "ganho"))
	if not is_equal_approx(cadencia, ganho_esperado) or not is_equal_approx(cadencia, p.kit.recurso):
		_falhas.append("R deveria devolver %.1f uma vez por troca (primeiro %.1f, repetido %.1f)" % [ganho_esperado, cadencia, p.kit.recurso])
	print("Roda da Estiva: três sequências com e sem navalha, troca de folha, sangramento e Ginga")

## Percorre os mesmos caminhos de física, orientação, quadros e equipamento da cena.
## Cada variante verifica as oito vistas e os quatro deslocamentos na mesma orientação.
func _testar_passos_de_ginga(navalha: int) -> void:
	var real: LocalInput = p.input_source
	var controles_antes: bool = p.controls_enabled
	var ensaio := EntradaDaRoda.new()
	var inv := root.get_node("Inventario")
	var poses := ["ginga_avancar", "ginga_recuar", "ginga_esquerda", "ginga_direita"]
	var falhas_antes := _falhas.size()
	_preparar()
	p.input_source = ensaio
	p.controls_enabled = true
	p.attack_anim = 0.0
	p.hurt_anim = 0.0
	p._desde_luta = 99.0
	p._guarda_restante = 0.0
	p.kit.configurar()
	for armada in [false, true]:
		if armada:
			inv.equipar(navalha)
		else:
			inv.desequipar("arma")
		for vista in 8:
			var frente := Vector2.from_angle(vista * TAU / 8.0)
			var esquerda := frente.orthogonal()
			var movimentos: Array[Vector2] = [frente, -frente, esquerda, -esquerda]
			for i in movimentos.size():
				ensaio.quadro = PlayerInput.new()
				ensaio.quadro.aim = origem + frente * 400.0
				ensaio.quadro.move = movimentos[i]
				p.global_position = origem
				if vista == 0 and i == 0:
					ensaio.quadro.pressed["recarregar"] = true
				_passo_do_jogador()
				var sufixo := "_ginga_equipado" if armada else "_ginga_livre"
				var desenho_certo: bool = p.anime.pose == poses[i] and p.atlas.ends_with(sufixo)
				if not desenho_certo or p.facing != vista or p.velocity.dot(movimentos[i]) <= 0:
					_falhas.append("passo %s vista %d %s: pose %s folha %s quadro %d" % [poses[i], vista, sufixo, p.anime.pose, p.atlas, p.anime.frame])
					continue
				var ritmo := clampf(p.velocity.length() / p.speed, 0.65, 1.5)
				var apoio: int = p.anime.frame_coords.x % 6
				for fase in 6:
					if p.anime.frame_coords != Vector2i(i * 6 + (apoio + fase) % 6, vista):
						_falhas.append("quadro %d da %s na vista %d: recebeu %s" % [fase, poses[i], vista, p.anime.frame_coords])
					p._quadro_anime(0.110 / ritmo)

	# Sem posição nova do mouse, recuar conserva a última mira. A origem do mundo é mira válida.
	var frente_final := Vector2.from_angle(p.facing * TAU / 8.0)
	var sem_mira := PlayerInput.new()
	sem_mira.move = -frente_final
	ensaio.quadro = PlayerInput.from_dict(sem_mira.to_dict())
	_passo_do_jogador()
	var mira_origem := PlayerInput.new()
	mira_origem.aim = Vector2.ZERO
	if ensaio.quadro.tem_mira or p.facing != 7 or p.anime.pose != "ginga_recuar":
		_falhas.append("a última orientação deve sobreviver ao quadro sem mira")
	if not PlayerInput.from_dict(mira_origem.to_dict()).tem_mira or not PlayerInput.from_dict({"a": Vector2.ZERO}).tem_mira:
		_falhas.append("a mira na origem deve ser válida em pacotes novos e antigos")

	ensaio.quadro = PlayerInput.new()
	_passo_do_jogador()
	if p.anime.pose != "guarda" or not p.atlas.ends_with("_equipado"):
		_falhas.append("ao parar, a ginga deve assentar na guarda com a navalha vestida")
	ensaio.quadro.move = Vector2.LEFT
	ensaio.quadro.aim = p.global_position + Vector2.UP * 400.0
	ensaio.quadro.pressed["esquiva"] = true
	_passo_do_jogador()
	if not p.dashing() or p.facing != 4 or "ginga_" in p.atlas:
		_falhas.append("a esquiva deve acompanhar o deslocamento para a esquerda")
	ensaio.quadro.pressed.clear()
	for i in 20:
		_passo_do_jogador()
	if p.dashing() or p.facing != 6 or p.anime.pose != "ginga_esquerda":
		_falhas.append("ao concluir a esquiva, a guarda deve retomar a mira para cima")
	ensaio.quadro.fire = true
	_passo_do_jogador()
	if p.anime.pose != "acao" or not p.atlas.ends_with("_livre"):
		_falhas.append("o chute inicial deve mostrar a pose de ataque com a mão livre")
	ensaio.quadro.aim = p.global_position + Vector2.RIGHT * 400.0
	_passo_do_jogador()
	if p.facing != 6 or p.anime.pose != "acao":
		_falhas.append("uma nova mira só deve girar o tronco depois do impacto do chute")
	p.hurt_anim = 0.12
	_passo_do_jogador()
	if p.anime.pose != "dano":
		_falhas.append("o impacto deve interromper a figura de ataque e ginga")
	p.hurt_anim = 0.0
	p.attack_anim = 0.0
	ensaio.quadro = PlayerInput.new()
	ensaio.quadro.aim = p.global_position + Vector2.UP * 400.0
	ensaio.quadro.move_target = p.global_position + Vector2.RIGHT * 100.0
	_passo_do_jogador()
	if p.facing != 0 or p.anime.pose != "andar":
		_falhas.append("o clique no chão deve andar naturalmente até o ponto")
	ensaio.quadro = PlayerInput.new()
	for i in 320:
		_passo_do_jogador()
	if p.anime.pose != "repouso" or not p.atlas.ends_with("_livre"):
		_falhas.append("o fim da luta deve recolher a navalha e devolver o repouso")
	ensaio.quadro.move = Vector2.DOWN
	ensaio.quadro.aim = p.global_position + Vector2.UP * 400.0
	_passo_do_jogador()
	if p.facing != 2 or p.anime.pose != "andar":
		_falhas.append("fora da roda, a orientação deve acompanhar a caminhada")
	ensaio.quadro = PlayerInput.new()
	ensaio.quadro.pressed["sentar"] = true
	_passo_do_jogador()
	if p.anime.pose != "sentar":
		_falhas.append("o descanso sentado deve permanecer acessível ao fim da roda")
	p.sentado = false
	p.input_source = real
	p.controls_enabled = controles_antes
	inv.desequipar("arma")
	p.kit.configurar()
	_preparar()
	if _falhas.size() == falhas_antes:
		print("ginga direcional ok: 64 combinações, 384 quadros, mira, chute, impacto, esquiva, navegação e repouso")

func _passo_do_jogador() -> void:
	p._physics_process(1.0 / 60.0)
	p._update_anim(1.0 / 60.0)

## Aprende tudo o que a etapa abre (no grau maximo) e testa o kit.
func _testar_combo(linha: String, final: String, vertente := "") -> void:
	var nome := "base" if linha == "" else "%s.%s" % [linha, final]
	if vertente != "":
		nome = "vertente." + vertente
	P.data.linha = linha
	P.data.final = final
	P.data.vertente = vertente
	P.data.habilidades = {}
	for id in P.arvore_ids():
		var info: Dictionary = P.info_habilidade(id)
		if P.estado(id) == "etapa":
			continue
		if not info.def.get("implementada", false):
			if not (id in _em_breve):
				_em_breve.append(id)
			continue
		P.data.habilidades[id] = P.grau_max(id)
	for acao in ["hab_1", "hab_2", "hab_3", "hab_4", "suprema"]:
		P.data.barra[acao] = ""
	P.data.barra["esquiva"] = "esquiva"
	P.mudou.emit()
	p.atualizar_ficha()
	await _limpar_mundo()
	print("combo ", nome, ": ", P.titulo_classe(), " habilidades ", P.data.habilidades.size(), " recurso ", p.kit.recurso_nome(), " ", p.kit.recurso_max())
	# basico
	_preparar()
	var r0: float = p.kit.recurso
	var t := 0.0
	while t < 1.6:
		p.kit.basico(DIR, PlayerInput.new())
		await wait(0.05)
		t += 0.05
	await wait(0.4)
	_registrar(nome, "basico", true, r0)
	# mecanica
	_preparar()
	r0 = p.kit.recurso
	var praticou := [false]
	var cb := func(_tipo): praticou[0] = true
	p.mecanica_praticada.connect(cb)
	p.kit.teste_mecanica()
	await wait(0.6)
	p.mecanica_praticada.disconnect(cb)
	_registrar(nome, "mecanica", praticou[0], r0)
	await shot("%s_%s_mecanica" % [classe, nome])
	# ativas e variantes do Espaco
	for id in P.data.habilidades:
		var tipo: String = P.habilidade(id).get("tipo", "")
		if not (tipo in ["ativa", "posicionamento", "suprema"]):
			continue
		_preparar()
		r0 = p.kit.recurso
		var alvo: Vector2 = bonecos[0].global_position
		var usou := false
		if p.kit.has_method("teste_habilidade") and p.kit.teste_habilidade(id, alvo):
			usou = true
		else:
			usou = p.usar_habilidade(id, DIR, DIR, alvo)
		await wait(0.22)
		if tipo == "suprema":
			# com o jogo pausado (ficha, Esc) a suprema para: nenhum dano ate despausar
			await wait(0.12)
			var antes := _dano
			paused = true
			await wait(0.6)
			var parado := _dano - antes
			paused = false
			if parado > 0:
				_falhas.append("%s %s: causou %d de dano com o jogo pausado" % [nome, id, parado])
		await shot("%s_%s_%s" % [classe, nome, id])
		await wait(1.5)
		_registrar(nome, id, usou, r0)

## Bonecos de volta no lugar e cheios; jogador no ponto de partida, com recurso cheio,
## meia vida (para as curas aparecerem) e sem recargas.
## Entre um combo e outro: o que o combo anterior deixou no mundo (invocacoes, armadilhas,
## estandartes, tiros e avisos no ar, tiros reforcados) nao entra na medida do seguinte.
func _limpar_mundo() -> void:
	p.kit.configurar()
	if "empowered" in p.kit:
		p.kit.empowered = 0
	for g in ["invocacoes", "armadilhas_arqueiro", "estandartes"]:
		for n in get_nodes_in_group(g):
			n.queue_free()
	var projetil: Script = load(PROJETIL)
	for n in main.world.get_children():
		if _herda(n, projetil) or n is Telegraph:
			n.queue_free()
	await wait(0.1)

## O script do no e o dado ou herda dele (a flecha do Arqueiro estende o Projectile).
func _herda(n: Node, base: Script) -> bool:
	var s: Script = n.get_script()
	while s != null:
		if s == base:
			return true
		s = s.get_base_script()
	return false

func _preparar() -> void:
	var lado := DIR.orthogonal()
	var offs := [DIR * 120.0, DIR * 170.0 + lado * 28.0, DIR * 230.0 - lado * 22.0, DIR * 60.0 + lado * 55.0]
	for i in bonecos.size():
		var b = bonecos[i]
		b.global_position = origem + offs[i]
		b.hp = b.max_hp
		b.alive = true
		b.knockback = Vector2.ZERO
		for e in b.estados.keys():
			b.remover_estado(e)
	p.global_position = origem
	p.velocity = Vector2.ZERO
	p.cds.clear()
	for e in p.estados.keys():
		p.remover_estado(e)
	p.kit.recurso = p.kit.recurso_max()
	if p.kit.has_method("atualizar"):
		p.kit.atualizar()
	p.hp = int(p.max_hp * 0.5)
	p.invulnerable = false
	_dano = 0
	_estados = []

func _registrar(combo: String, id: String, usou: bool, recurso_antes: float) -> void:
	_testadas += 1
	var cura: int = p.hp - int(p.max_hp * 0.5)
	var moveu: float = p.global_position.distance_to(origem)
	var gasto: float = recurso_antes - p.kit.recurso
	print("hab %s %s: usou=%s dano=%d cura=%d estados=%s moveu=%d recurso=%+.0f" % [combo, id, usou, _dano, cura, _estados, int(moveu), -gasto])
	if not usou:
		_falhas.append("%s %s: nao saiu" % [combo, id])
	elif _dano <= 0 and cura <= 0 and _estados.is_empty() and moveu < 5.0 and absf(gasto) < 0.01 and not (id in ["basico", "mecanica"]):
		_avisos.append("%s %s: saiu sem efeito medido (dano, cura, estado, movimento ou recurso)" % [combo, id])
	elif id == "basico" and _dano <= 0:
		_falhas.append("%s basico: nao causou dano" % combo)
