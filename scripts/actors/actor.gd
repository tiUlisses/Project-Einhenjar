class_name Actor
extends CharacterBody2D
## Base de tudo que luta: vida, time, sprite de 8 direcoes, dano, estados e morte.
##
## Sprite: a folha "anime compacto" do Codex (AnimeSprite, assets/visuais/) quando ela
## existe; senao a folha antiga 8x8 de 96x128 (LayeredSprite, assets/sprites/), que
## fica como reserva para quem ainda nao tem arte nova (fauna, alvo de treino).
## Estados de combate (lento, atordoado, escudo...): ver scripts/combat/estados.gd.

const FRAME_IDLE := 0
const FRAMES_WALK := [1, 2, 3, 4]
const FRAME_ATK_A := 5
const FRAME_ATK_B := 6
const FRAME_HURT := 7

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
	sprite.frame = facing * 8 + col

## Troca a aparencia em camadas em tempo real (reserva antiga; o anime troca de folha).
func apply_look(new_look: Dictionary) -> void:
	look = new_look.duplicate(true)
	if sprite is LayeredSprite:
		sprite.set_look(look)
		sprite.frame = sprite.frame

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

func face(v: Vector2) -> void:
	if v.length_squared() > 0.01:
		facing = Combat.dir_index(v)

func _draw() -> void:
	# sombra de contato (por baixo do sprite)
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
	var e: Dictionary = estados.get(id, {})
	if e.is_empty():
		estados[id] = {"t": segundos, "valor": valor, "fonte": fonte}
	else:
		e.t = maxf(e.t, segundos)
		e.valor = maxf(e.valor, valor) if id != "escudo" else e.valor + valor
		if fonte:
			e.fonte = fonte
	if id in ["atordoado", "derrubado"]:
		_ao_ser_controlado()
	estado_aplicado.emit(id)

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
		var e: Dictionary = estados[id]
		e.t -= delta
		if tique and id in Estados.DANO_CONTINUO and alive:
			var dano := int(round(e.valor * 0.5))
			if dano > 0:
				var f = e.fonte if e.fonte != null and is_instance_valid(e.fonte) else null
				take_damage(dano, f, false, Vector2.ZERO, true)
		if e.t <= 0.0 or (id == "escudo" and e.valor <= 0.0):
			estados.erase(id)

func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO, continuo := false) -> void:
	if not alive or invulnerable:
		return
	if not Session.is_world_authority() and team == Combat.TEAM_INIMIGO:
		return  # no coop, o anfitriao decide o dano em inimigos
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
