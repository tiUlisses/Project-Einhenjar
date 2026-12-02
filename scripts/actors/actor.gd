class_name Actor
extends CharacterBody2D
## Base de tudo que luta: vida, time, sprite de 8 direcoes, dano, estados e morte.
##
## Sprite: a folha "anime compacto" do Codex (AnimeSprite, assets/visuais/) quando ela
## existe; senao a folha antiga 8x8 de 96x128 (LayeredSprite, assets/sprites/), que
## fica como reserva para quem ainda nao tem arte nova (fauna, alvo de treino).
## Estados de combate (lento, atordoado, escudo...): ver scripts/combat/estados.gd.
##
## No porto em 3D (scripts/world/porto_visual.gd) o sprite 2D some e uma figura 3D
## copia o quadro de `sprite_exibido()`; barras, nomes e efeitos continuam em 2D.
##
## Equipamento no boneco (chapeu, rosto, pescoco, arma, mao secundaria, capa), como no
## Ragnarok: `equipamento_visual` (scripts/actors/visual_equipamento.gd) desenha as camadas
## sobre a folha anime. Sem arte de equipamento nada muda; com arte, `sprite_exibido()`
## devolve a figura composta (corpo + camadas). Guia: docs/arte/equipamentos-camadas.md.

const FRAME_IDLE := 0
const FRAMES_WALK := [1, 2, 3, 4]
const FRAME_ATK_A := 5
const FRAME_ATK_B := 6
const FRAME_HURT := 7
## Atalhos da folha anime (criacao, figurino e testes leem daqui).
const POSES := AnimeSprite.POSES
const CELULA_COMPACTA := AnimeSprite.CELULA
const ESCALA_COMPACTA := AnimeSprite.ESCALA
const VisualEquipamento := preload("res://scripts/actors/visual_equipamento.gd")

signal estado_aplicado(id: String)

@export var display_name := ""
@export var max_hp := 100
@export var speed := 160.0
@export var team := Combat.TEAM_INIMIGO
@export var sprite_sheet := "capanga"
@export var sprite_scale := 1.0
@export var show_hp_bar := true
## Folha anime (assets/visuais/<atlas>.png). Vazio: usa `sprite_sheet` se houver folha anime com esse nome.
var atlas := ""
## Aparencia em camadas (so na reserva antiga; vazio = folha unica `sprite_sheet`).
var look: Dictionary = {}
var animset := "pistola"
## Chefes e elites: controle (atordoar, derrubar, prender, puxar) dura metade.
var resiste_controle := false
## Status de combate (docs/design/status-e-equipamentos.md). `nivel`: o do inimigo (fura
## mais a armadura de quem esta abaixo); no Player, o da ficha. `mult_dano`: escala do dano
## de um inimigo nascido acima do nivel base (Status.escala_inimigo). `tipo_dano`: o que a
## defesa de quem leva usa ("fisico" = armadura, "lume" = resistencia). `familias`: para
## "dano_contra_<familia>" dos itens. `armadura`: segura os golpes do jogador (padrao 0).
var nivel := 1
var mult_dano := 1.0
var tipo_dano := "fisico"
var familias: Array = []
var armadura := 0.0

var hp := 100
var alive := true
var facing := 2
var hit_radius := 12.0
var invulnerable := false
var knockback := Vector2.ZERO
var attack_anim := 0.0   # >0 enquanto toca o golpe (pose "acao")
var hurt_anim := 0.0
var walk_time := 0.0
var sentado := false
var net_id := ""         # identidade estavel para sincronizar no coop (ver docs/rede.md)
## Estados de combate: id -> {"t": segundos, "valor": float, "fonte": Node}
var estados := {}

var sprite: Node2D       # AnimeSprite (anime compacto) ou LayeredSprite (reserva)
var anime: AnimeSprite   # o mesmo sprite, quando a folha e anime
var _flash := 0.0
var _duracao_golpe := 0.2
var _guarda_restante := 0.0
var _tique_dano := 0.0
## O porto em 3D desenha a figura (e a sombra); o 2D so guarda barras e efeitos.
var no_porto_3d := false
# Conjunto em camadas do guarda-roupa ("visual": "camadas"): desenhado num SubViewport
# e mostrado como uma textura unica, para o porto em 3D poder copiar o quadro.
var _provador: SubViewport
var _camadas: LayeredSprite
var _traje: Sprite2D
## Camadas dos equipamentos vestidos (so com folha anime). Criado por vestir_equipamento()
## ou, no jogador local, pelo Player (segue o Inventario).
var equipamento_visual: VisualEquipamento
var _equipamento_pendente = null   # vestir_equipamento() antes do _ready

## Carrega uma textura importada ou, sem importacao (ferramentas), direto do PNG.
static func carregar_textura(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		var importada := ResourceLoader.load(caminho, "Texture2D") as Texture2D
		if importada != null:
			return importada
	if FileAccess.file_exists(caminho):
		var imagem := Image.new()
		if imagem.load_png_from_buffer(FileAccess.get_file_as_bytes(caminho)) == OK:
			return ImageTexture.create_from_image(imagem)
	push_error("Textura de personagem indisponível: " + caminho)
	return null

func _ready() -> void:
	add_to_group("atores")
	hp = max_hp
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = 10.0 * sprite_scale
	hit_radius = circ.radius + 2.0
	shape.shape = circ
	add_child(shape)
	collision_layer = Combat.LAYER_JOGADOR if team == Combat.TEAM_JOGADOR else Combat.LAYER_INIMIGO
	collision_mask = Combat.LAYER_MUNDO | Combat.LAYER_INIMIGO | Combat.LAYER_JOGADOR
	_montar_sprite()
	if _equipamento_pendente != null:
		vestir_equipamento(_equipamento_pendente)
		_equipamento_pendente = null
	if net_id == "":
		net_id = "%s_%d" % [sprite_sheet, get_instance_id()]

func _montar_sprite() -> void:
	var folha := atlas if atlas != "" else ("" if not look.is_empty() else sprite_sheet)
	if AnimeSprite.existe(folha):
		anime = AnimeSprite.new()
		anime.usar(folha)
		anime.scale = Vector2.ONE * sprite_scale * AnimeSprite.ESCALA
		anime.facing = facing
		sprite = anime
		add_child(sprite)
		return
	var ls := LayeredSprite.new()
	ls.animset = animset
	ls.scale = Vector2.ONE * sprite_scale
	add_child(ls)
	if look.is_empty():
		ls.set_single(sprite_sheet)
	else:
		ls.set_look(look)
	sprite = ls

func _process(delta: float) -> void:
	_tick_estados(delta)
	_update_anim(delta)
	queue_redraw()

## Liga a pose de golpe por `d` segundos; depois o ator fica 1,8 s em guarda (arma a vista).
func animar_ataque(d: float) -> void:
	attack_anim = d
	_duracao_golpe = maxf(0.05, d)
	_guarda_restante = 1.8
	sentado = false

## Em guarda: arma em punho e pose de guarda quando parado.
func em_guarda() -> bool:
	return _guarda_restante > 0.0

## Altura da cabeca acima do ponto de chao (barra de vida, nome, numeros de dano).
func altura() -> float:
	if anime:
		return 94.0 * AnimeSprite.ESCALA * sprite_scale
	return 110.0 * sprite_scale

func _update_anim(delta: float) -> void:
	attack_anim = maxf(0.0, attack_anim - delta)
	hurt_anim = maxf(0.0, hurt_anim - delta)
	_guarda_restante = maxf(0.0, _guarda_restante - delta)
	_flash = maxf(0.0, _flash - delta)
	if anime:
		_quadro_anime(delta)
	else:
		_quadro_antigo(delta)
	var m := Color.WHITE
	if tem_estado("lento"):
		m = Color(0.75, 0.85, 1.0)
	if tem_estado("queimando"):
		m = m * Color(1.0, 0.82, 0.7)
	sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else m
	if invulnerable and alive:
		sprite.modulate.a = 0.55
	if _traje and _provador.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		_camadas.frame = facing * 8 + _coluna_antiga(delta)  # unica chamada que anda a caminhada
		_traje.modulate = sprite.modulate
	if equipamento_visual:
		equipamento_visual.atualizar()

func _quadro_anime(delta: float) -> void:
	var p := "repouso"
	var ritmo := 1.0
	var fr := -1.0
	var v := velocity.length()
	if not alive or tem_estado("derrubado"):
		p = "queda"
	elif hurt_anim > 0.0:
		p = "dano"
		fr = 1.0 - hurt_anim / 0.12
	elif attack_anim > 0.0:
		p = "acao"
		fr = 1.0 - attack_anim / _duracao_golpe
	elif v > 10.0:
		p = "andar"
		ritmo = clampf(v / 140.0, 0.6, 1.8)
		sentado = false
	elif sentado:
		p = "sentar"
	elif em_guarda():
		p = "guarda"
	anime.facing = facing
	anime.tocar(p, delta, ritmo, fr)

func _quadro_antigo(delta: float) -> void:
	sprite.frame = facing * 8 + _coluna_antiga(delta)

func _coluna_antiga(delta: float) -> int:
	var col := FRAME_IDLE
	if not alive:
		col = FRAME_HURT
	elif hurt_anim > 0.0:
		col = FRAME_HURT
	elif attack_anim > 0.0:
		col = FRAME_ATK_B if attack_anim < 0.12 else FRAME_ATK_A
	elif velocity.length() > 10.0:
		walk_time += delta * clampf(velocity.length() / 120.0, 0.6, 2.0)
		col = FRAMES_WALK[int(walk_time * 8.0) % 4]
	return col

## Troca a aparencia em camadas em tempo real. Na reserva antiga, o sprite e o proprio
## LayeredSprite; com folha anime, "visual": "camadas" veste o conjunto do guarda-roupa
## por cima (o anime volta quando a opcao sai).
func apply_look(new_look: Dictionary) -> void:
	look = new_look.duplicate(true)
	if sprite is LayeredSprite:
		sprite.set_look(look)
		sprite.frame = sprite.frame
		return
	var vestir: bool = look.get("visual", "") == "camadas"
	if vestir and not _provador:
		_provador = SubViewport.new()
		_provador.size = LayeredSprite.FRAME_SIZE
		_provador.transparent_bg = true
		_provador.disable_3d = true
		_provador.gui_disable_input = true
		_provador.world_2d = World2D.new()
		_provador.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(_provador)
		_camadas = LayeredSprite.new()
		_camadas.animset = animset
		_camadas.position = LayeredSprite.FOOT
		_provador.add_child(_camadas)
		_traje = Sprite2D.new()
		_traje.centered = false
		_traje.offset = -LayeredSprite.FOOT
		_traje.scale = Vector2.ONE * sprite_scale
		_traje.texture = _provador.get_texture()
		add_child(_traje)
		move_child(_traje, sprite.get_index() + 1)
	if vestir:
		_camadas.set_look(look)
		_camadas.frame = facing * 8
	if _provador:
		_provador.render_target_update_mode = SubViewport.UPDATE_ALWAYS if vestir else SubViewport.UPDATE_DISABLED
		_traje.visible = vestir and not no_porto_3d
	sprite.visible = not vestir and not no_porto_3d

func vestindo_camadas() -> bool:
	return _traje != null and look.get("visual", "") == "camadas"

## O Sprite2D que esta na tela (o porto em 3D copia textura e quadro dele).
func sprite_exibido() -> Sprite2D:
	if vestindo_camadas():
		return _traje
	if equipamento_visual and equipamento_visual.ativo():
		return equipamento_visual.tela()
	if sprite is Sprite2D:
		return sprite
	if sprite is LayeredSprite:
		return sprite.sprite_unico()
	return null

## Troca a folha anime em tempo real (guarda-roupa, classe). Devolve false se nao existe.
func usar_atlas(folha: String) -> bool:
	if anime == null:
		return false
	if anime.usar(folha):
		atlas = folha
		return true
	return false

## Copia do quadro atual (ecos da esquiva, fantasmas).
func copia_do_sprite() -> Node2D:
	if vestindo_camadas():
		var c := LayeredSprite.new()
		c.animset = animset
		c.set_look(look)
		c.frame = _camadas.frame
		c.scale = _traje.scale
		return c
	if equipamento_visual and equipamento_visual.ativo():
		return equipamento_visual.copia()
	if anime:
		var s := Sprite2D.new()
		s.texture = anime.texture
		s.hframes = anime.hframes
		s.vframes = anime.vframes
		s.frame = anime.frame
		s.centered = false
		s.offset = anime.offset
		s.scale = anime.scale
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		return s
	var g := LayeredSprite.new()
	g.animset = animset
	if look.is_empty():
		g.set_single(sprite_sheet)
	else:
		g.set_look(look)
	g.frame = sprite.frame
	g.scale = sprite.scale
	return g

## Veste as camadas de equipamento: slot -> id do item do catalogo (NPCs, o jogador remoto do
## coop, testes). O jogador local segue o Inventario sozinho. Sem folha anime nao faz nada.
func vestir_equipamento(itens: Dictionary) -> void:
	if sprite == null:
		_equipamento_pendente = itens.duplicate()  # ainda sem sprite: veste no _ready
		return
	var v := visual_do_equipamento()
	if v:
		v.vestir(itens)

## O no das camadas de equipamento (criado na primeira vez; null sem folha anime).
func visual_do_equipamento() -> VisualEquipamento:
	if anime == null:
		return null
	if equipamento_visual == null:
		equipamento_visual = VisualEquipamento.new()
		equipamento_visual.name = "VisualEquipamento"
		add_child(equipamento_visual)
		equipamento_visual.montar(anime, _classe_visual())
	return equipamento_visual

## Classe de quem veste (armas e capas podem ter folha por classe). O Player devolve a dele.
func _classe_visual() -> String:
	return ""

func face(v: Vector2) -> void:
	if v.length_squared() > 0.01:
		facing = Combat.dir_index(v)

func _draw() -> void:
	# sombra de contato (por baixo do sprite); no porto em 3D a sombra e do cenario
	if not no_porto_3d:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
		draw_circle(Vector2.ZERO, 15.0 * sprite_scale, Color(0, 0, 0, 0.42))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var y := -altura() - 10.0
	if show_hp_bar and alive and hp < max_hp:
		var w := 36.0 * sprite_scale
		draw_rect(Rect2(-w / 2 - 1, y - 1, w + 2, 6), Color(0, 0, 0, 0.8))
		var c := Color(0.85, 0.2, 0.2) if team == Combat.TEAM_INIMIGO else Color(0.3, 0.85, 0.4)
		draw_rect(Rect2(-w / 2, y, w * float(hp) / max_hp, 4), c)
		y -= 8.0
	if alive and not estados.is_empty():
		Estados.desenhar(self, Vector2(0, y - 4))

# --- estados de combate ------------------------------------------------------------
## Aplica (ou renova) um estado. Ver Estados.DADOS para os ids e o que cada um faz.
func aplicar_estado(id: String, segundos: float, valor := 0.0, fonte: Node = null) -> void:
	if not alive or segundos <= 0.0:
		return
	if resiste_controle and id in Estados.CONTROLE:
		segundos *= 0.5
	# controle de quem aplica (itens e maestria) e resistencia de quem recebe (Status)
	if fonte != null and is_instance_valid(fonte) and fonte != self and "team" in fonte and fonte.team != team:
		if "st" in fonte and id in Estados.CONTROLE:
			segundos *= 1.0 + float(fonte.st.get("controle", 0.0))
		var res := resistencia_a(id)
		if res > 0.0:
			segundos *= 1.0 - res
			if id in Estados.DANO_CONTINUO:
				valor *= 1.0 - res
		if segundos <= 0.05:
			return
	var e: Dictionary = estados.get(id, {})
	if e.is_empty():
		estados[id] = {"t": segundos, "valor": valor, "fonte": fonte}
	else:
		if id == "escudo" or is_equal_approx(valor, e.valor):
			e.t = maxf(e.t, segundos)
			if id == "escudo":
				e.valor = e.valor + valor
			if fonte:
				e.fonte = fonte
		elif valor > e.valor:
			# o mais forte vale agora, pela propria duracao; o que estava fica na fila
			if e.t > segundos:
				_enfileirar_estado(e, e.valor, e.t, e.get("fonte"))
			e.valor = valor
			e.t = segundos
			e.fonte = fonte
		elif segundos > e.t:
			# o mais fraco nao estica o forte: entra na fila e vale quando o forte acabar
			_enfileirar_estado(e, valor, segundos, fonte)
	if id in ["atordoado", "derrubado"]:
		_ao_ser_controlado()
	estado_aplicado.emit(id)

## Aplicacao mais fraca (ou a que foi superada) que ainda dura: "t" conta a partir de agora.
## Uma por valor; a renovacao do mesmo valor (aura que renova sempre) so estica a sua.
func _enfileirar_estado(e: Dictionary, valor: float, segundos: float, fonte) -> void:
	var fila: Array = e.get("fila", [])
	for item in fila:
		if is_equal_approx(float(item.valor), valor):
			if segundos >= float(item.t):
				item.t = segundos
				item.fonte = fonte
			e["fila"] = fila
			return
	fila.append({"t": segundos, "valor": valor, "fonte": fonte})
	e["fila"] = fila

## Quanto este ator resiste ao estado (0 a 0,8). O Player le da ficha; inimigos podem ter
## "resistencias" proprias.
func resistencia_a(_estado: String) -> float:
	return 0.0

func tem_estado(id: String) -> bool:
	return estados.has(id)

func valor_estado(id: String, padrao := 0.0) -> float:
	return float(estados.get(id, {}).get("valor", padrao))

func fonte_estado(id: String) -> Node:
	var f = estados.get(id, {}).get("fonte")
	return f if f != null and is_instance_valid(f) else null

func remover_estado(id: String) -> void:
	estados.erase(id)

## Nao age (nem anda) atordoado ou derrubado.
func pode_agir() -> bool:
	return alive and not (estados.has("atordoado") or estados.has("derrubado"))

func pode_andar() -> bool:
	return pode_agir() and not estados.has("preso")

func mult_velocidade() -> float:
	var m := 1.0
	if estados.has("lento"):
		m *= maxf(0.2, 1.0 - valor_estado("lento"))
	if estados.has("apressado"):
		m *= 1.0 + valor_estado("apressado")
	return m

## Gancho: atordoar e derrubar interrompem o golpe que estava sendo preparado.
func _ao_ser_controlado() -> void:
	if has_method("interromper"):
		call("interromper")

func _tick_estados(delta: float) -> void:
	if estados.is_empty():
		return
	_tique_dano += delta
	var tique := _tique_dano >= 0.5
	if tique:
		_tique_dano -= 0.5
	for id in estados.keys():
		# um tique que mata limpa os estados (die) no meio do laco
		if not alive:
			return
		if not estados.has(id):
			continue
		var e: Dictionary = estados[id]
		e.t -= delta
		var fila: Array = e.get("fila", [])
		for item in fila:
			item.t = float(item.t) - delta
		if tique and id in Estados.DANO_CONTINUO:
			var dano := int(round(e.valor * 0.5))
			if dano > 0:
				var f = e.fonte if e.fonte != null and is_instance_valid(e.fonte) else null
				take_damage(dano, f, false, Vector2.ZERO, true)
				if not alive:
					return
				if not estados.has(id):
					continue
		if id == "escudo" and e.valor <= 0.0:
			estados.erase(id)
		elif e.t <= 0.0:
			# acabou o mais forte: vale o mais forte da fila que ainda dura
			var proximo := {}
			for item in fila:
				if float(item.t) > 0.0 and (proximo.is_empty() or float(item.valor) > float(proximo.valor)):
					proximo = item
			if proximo.is_empty():
				estados.erase(id)
			else:
				fila.erase(proximo)
				e.t = float(proximo.t)
				e.valor = float(proximo.valor)
				e.fonte = proximo.get("fonte")
				e["fila"] = fila.filter(func(item): return float(item.t) > 0.0)

func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO, continuo := false) -> void:
	if not alive or invulnerable:
		return
	if not Session.is_world_authority() and team == Combat.TEAM_INIMIGO:
		return  # no coop, o anfitriao decide o dano em inimigos
	sentado = false
	if amount > 0 and source != null and is_instance_valid(source) and source != self and "st" in source and "team" in source and source.team != team:
		# golpe de um jogador: bonus contra a familia deste ator e a armadura dele
		var contra: Dictionary = source.st.get("dano_contra", {})
		var extra := 0.0
		for f in familias:
			extra += float(contra.get(f, 0.0))
		if extra != 0.0:
			amount = maxi(1, int(round(amount * (1.0 + extra))))
		if armadura > 0.0 and not continuo:
			amount = maxi(1, int(round(amount * (1.0 - Status.reducao(armadura, int(source.st.get("nivel", 1)))))))
	if amount > 0:
		if estados.has("vulneravel"):
			amount = int(round(amount * (1.0 + valor_estado("vulneravel"))))
		if estados.has("marcado") and source != null and source == fonte_estado("marcado"):
			amount = int(round(amount * (1.0 + valor_estado("marcado"))))
		if estados.has("protegido"):
			amount = maxi(1, int(round(amount * (1.0 - clampf(valor_estado("protegido"), 0.0, 0.9)))))
		if estados.has("escudo"):
			var e: Dictionary = estados.escudo
			var absorve := mini(amount, int(e.valor))
			e.valor -= absorve
			amount -= absorve
			if absorve > 0 and amount <= 0:
				Events.actor_damaged.emit(self, 0, false)
				return
	if estados.has("firme") or (estados.has("protegido") and valor_estado("protegido") >= 0.5):
		push *= 0.25
	hp = maxi(0, hp - amount)
	if amount > 0 and source != null and is_instance_valid(source) and source != self and source.has_method("ao_causar_dano"):
		source.ao_causar_dano(self, amount, crit, continuo)
	_flash = 0.08 if not continuo else 0.04
	knockback += push
	if amount >= max_hp * 0.08 and not continuo:
		hurt_anim = 0.12
	Events.actor_damaged.emit(self, amount, crit)
	_on_damaged(amount, source)
	if hp <= 0:
		die(source)

func heal(amount: int) -> void:
	if alive and amount > 0:
		var antes := hp
		hp = mini(max_hp, hp + amount)
		if hp > antes:
			Events.actor_healed.emit(self, hp - antes)

func die(killer: Node = null) -> void:
	if not alive:
		return
	alive = false
	velocity = Vector2.ZERO
	collision_layer = 0
	estados.clear()
	Events.actor_died.emit(self, killer)
	_on_died(killer)

func apply_knockback(delta: float) -> void:
	if knockback.length() > 1.0:
		velocity += knockback
		knockback = knockback.lerp(Vector2.ZERO, clampf(delta * 12.0, 0, 1))
	else:
		knockback = Vector2.ZERO

# ganchos para subclasses
func _on_damaged(_amount: int, _source: Node) -> void:
	pass

func _on_died(_killer: Node) -> void:
	var tw := create_tween()
	tw.tween_interval(0.6 if anime else 0.5)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(queue_free)
