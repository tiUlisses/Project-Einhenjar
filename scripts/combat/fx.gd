class_name Fx
extends RefCounted
## Efeitos visuais. Puramente cosmeticos: no coop cada cliente desenha os seus,
## nada disso precisa ir pela rede.
##
## Efeitos das tecnicas (anime compacto do Codex, data/efeitos.json):
##   Fx.preparar(pai, id, pos, dir, largura, duracao)  aviso do golpe (preparo)
##   Fx.tecnica(pai, id, pos, dir, largura)            contato e dissipacao (0,36 s)
##   Fx.manter(pai, id, pos, dir, largura, segundos)   zona/canal: contato em laco
## `pos` e global. Efeito sem linha na prancha vira o clarao generico (burst) na `cor`.

static func preparar(parent: Node, id: String, pos: Vector2, dir: Vector2, largura: float, duracao: float, cor := Color(1, 0.9, 0.6)) -> Node2D:
	return _efeito(parent, id, pos, dir, largura, "preparo", duracao, cor)

static func tecnica(parent: Node, id: String, pos: Vector2, dir: Vector2, largura: float, cor := Color(1, 0.9, 0.6), duracao := 0.36) -> Node2D:
	return _efeito(parent, id, pos, dir, largura, "tecnica", duracao, cor)

static func manter(parent: Node, id: String, pos: Vector2, dir: Vector2, largura: float, segundos: float, cor := Color(1, 0.9, 0.6)) -> Node2D:
	return _efeito(parent, id, pos, dir, largura, "manter", segundos, cor)

static func _efeito(parent: Node, id: String, pos: Vector2, dir: Vector2, largura: float, modo: String, segundos: float, cor: Color) -> Node2D:
	if parent == null or not is_instance_valid(parent):
		return null
	if not EfeitoAnime.tem(id):
		if modo == "preparo":
			return null  # sem desenho de preparo: o aviso no chao ja basta
		return burst(parent, pos, cor, largura * 0.5)
	var e := EfeitoAnime.new()
	e.montar(id, dir, largura, modo, segundos)
	parent.add_child(e)
	e.global_position = pos
	return e

static func burst(parent: Node, pos: Vector2, color: Color, radius: float) -> Node2D:
	var n := _Burst.new()
	n.color = color
	n.radius = radius
	parent.add_child(n)
	n.global_position = pos
	return n

## Numero ou palavra que sobe da cabeca (cura, Foco cheio, "Faixa azul!").
static func texto(parent: Node, pos: Vector2, t: String, cor: Color, tamanho := 14) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_font_size_override("font_size", tamanho)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	l.material = mat
	l.z_index = 20
	parent.add_child(l)
	l.global_position = pos + Vector2(-20, 0)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 26, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.35)
	tw.chain().tween_callback(l.queue_free)

class _Burst extends Node2D:
	var color := Color.WHITE
	var radius := 60.0
	var t := 0.0
	func _ready() -> void:
		z_index = 3
		var mat := CanvasItemMaterial.new()
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	func _process(delta: float) -> void:
		t += delta * 2.8
		if t >= 1.0:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
		draw_circle(Vector2.ZERO, radius * (0.4 + t * 0.7), Color(color, 0.6 * (1.0 - t)))
		draw_arc(Vector2.ZERO, radius * (0.5 + t * 0.6), 0, TAU, 40, Color(1, 1, 1, 1.0 - t), 3.0)
