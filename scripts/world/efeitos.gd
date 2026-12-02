class_name Efeitos
extends RefCounted
## Efeitos de cena do prologo: chuva fora de epoca, brilho de chuva, lampioes que tremem.
## Tudo procedural (particulas e tweens), sem arte nova.

## Chuva fina so sobre quem despertou: um pedaco de ceu molhado em cima do ator.
static func chuva_sobre() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Chuva"
	p.amount = 70
	p.lifetime = 0.55
	p.preprocess = 0.6
	p.position = Vector2(0, -190)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(46, 6)
	p.direction = Vector2(0.12, 1)
	p.spread = 3.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 330.0
	p.initial_velocity_max = 380.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.6
	p.color = Color(0.75, 0.88, 1.0, 0.75)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = mat
	# gota alongada: textura de 1x6
	var img := Image.create(1, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.9))
	p.texture = ImageTexture.create_from_image(img)
	p.z_index = 2
	return p

## Brilho de chuva nos ombros (o povo nao ve; um Desperto ve no outro).
static func brilho_de_chuva() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Brilho"
	p.amount = 10
	p.lifetime = 1.1
	p.preprocess = 1.0
	p.position = Vector2(0, -86)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(16, 3)
	p.direction = Vector2.DOWN
	p.spread = 10.0
	p.gravity = Vector2(0, 30)
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 18.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.5
	p.color = Color(0.6, 0.9, 1.0, 0.85)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = mat
	return p

## Lampioes que tremem quando um Desperto acorda por perto.
static func tremer_lampioes(level: Level, segundos := 3.0) -> void:
	for l in level.lamps:
		if not is_instance_valid(l):
			continue
		var base := l.energy
		var tw := l.create_tween()
		var passos := int(segundos / 0.12)
		for i in passos:
			tw.tween_property(l, "energy", base * randf_range(0.15, 1.3), 0.06)
			tw.tween_property(l, "energy", base, 0.06)
