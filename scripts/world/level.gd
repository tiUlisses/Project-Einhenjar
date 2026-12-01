class_name Level
extends Node2D
## Monta um mapa isometrico a partir de um arquivo ASCII (data/porto.txt).
##
## Legenda do mapa:
##   ~ agua   = trapiche (tabua)   , areia   . pedra (rua)   : terra   p piso do armazem
##   W muro   c caixote   b barril   L poste de Lume   J jangada (na agua)   M mesa do livro-caixa
##   S inicio do jogador   T Tia Simoa   D Dragao do Mar   O Joana   j jangadeiro
##   E entrada das ondas   G guarda do armazem   B surgimento do chefe

const TILE := {"pedra": 0, "tabua": 1, "areia": 2, "agua": 3, "terra": 4, "piso": 5}
const GROUND_OF := {"~": "agua", "=": "tabua", ",": "areia", ".": "pedra", ":": "terra", "p": "piso",
	"W": "piso", "J": "agua", "D": "tabua", "j": "areia"}
const BLOCKED := ["~", "W", "c", "b", "M", "J"]

var ground: TileMapLayer
var world: Node2D           # no com y-sort onde vivem atores e objetos
var markers := {}           # letra -> Array[Vector2] (posicoes no mundo)
var lamps: Array[PointLight2D] = []
var yard_lamps: Array[PointLight2D] = []
var grid: Array[String] = []
var astar := AStarGrid2D.new()
static var current: Level
var size := Vector2i.ZERO

func build(map_path: String, world_node: Node2D) -> void:
	world = world_node
	var txt := FileAccess.get_file_as_string(map_path)
	for line in txt.split("\n"):
		if line.strip_edges() != "":
			grid.append(line)
	size = Vector2i(grid[0].length(), grid.size())
	_make_ground()
	for y in size.y:
		for x in size.x:
			_place(grid[y][x], Vector2i(x, y))
	_make_border()
	_make_nav()
	current = self

## Navegacao: A* na grade isometrica para inimigos contornarem muros e caixotes.
func _make_nav() -> void:
	astar.region = Rect2i(Vector2i.ZERO, size)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for y in size.y:
		for x in size.x:
			if grid[y][x] in BLOCKED or grid[y][x] == "L":
				astar.set_point_solid(Vector2i(x, y), true)

func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var a := ground.local_to_map(from)
	var b := ground.local_to_map(to)
	if not astar.is_in_boundsv(a) or not astar.is_in_boundsv(b):
		return PackedVector2Array()
	var cells := astar.get_id_path(a, b, true)
	var out := PackedVector2Array()
	for c in cells:
		out.append(cell_pos(c))
	return out

func cell_pos(c: Vector2i) -> Vector2:
	return ground.map_to_local(c)

func _ground_for(ch: String, c: Vector2i) -> String:
	if GROUND_OF.has(ch):
		return GROUND_OF[ch]
	if c.x >= 28 and c.y <= 12:
		return "piso"
	if c.x >= 28 and ch != "E":
		return "terra"
	return "pedra"

func _make_ground() -> void:
	ground = TileMapLayer.new()
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	ts.tile_size = Vector2i(64, 32)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tiles/chao.png")
	src.texture_region_size = Vector2i(64, 32)
	for i in TILE.size():
		src.create_tile(Vector2i(i, 0))
	ts.add_source(src, 0)
	ground.tile_set = ts
	ground.z_index = -10
	add_child(ground)
	for y in size.y:
		for x in size.x:
			var ch := grid[y][x]
			ground.set_cell(Vector2i(x, y), 0, Vector2i(TILE[_ground_for(ch, Vector2i(x, y))], 0))

func _block(c: Vector2i, scale_k := 0.95) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = Combat.LAYER_MUNDO
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	var poly := ConvexPolygonShape2D.new()
	var hw := 32.0 * scale_k
	var hh := 16.0 * scale_k
	poly.points = PackedVector2Array([Vector2(0, -hh), Vector2(hw, 0), Vector2(0, hh), Vector2(-hw, 0)])
	cs.shape = poly
	body.add_child(cs)
	body.position = cell_pos(c)
	add_child(body)

func _sprite(tex: String, pos: Vector2, offset: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/sprites/%s.png" % tex)
	s.centered = false
	s.offset = offset
	s.position = pos
	world.add_child(s)
	return s

func _place(ch: String, c: Vector2i) -> void:
	var pos := cell_pos(c)
	if ch in BLOCKED:
		_block(c)
	match ch:
		"W":
			_sprite("parede", pos, Vector2(-32, -72))
		"c":
			_sprite("caixote", pos, Vector2(-32, -42))
		"b":
			_sprite("barril", pos, Vector2(-20, -48))
		"M":
			_sprite("mesa_livro", pos, Vector2(-32, -32))
		"J":
			var j := _sprite("jangada", pos, Vector2(-55, -95))
			j.z_index = -5
		"L":
			_block(c, 0.3)
			_sprite("poste_lume", pos, Vector2(-10, -88))
			var l := _lamp(pos + Vector2(0, -60))
			if c.x >= 28 and c.y <= 12:
				yard_lamps.append(l)
	if ch in ["S", "T", "D", "O", "j", "E", "G", "B", "M"]:
		if not markers.has(ch):
			markers[ch] = []
		markers[ch].append(pos)

func _lamp(pos: Vector2) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = _light_texture()
	l.color = Color(0.55, 0.9, 1.0)
	l.energy = 0.95
	l.texture_scale = 2.0
	l.position = pos
	add_child(l)
	lamps.append(l)
	return l

static var _tex_cache: Texture2D
static func _light_texture() -> Texture2D:
	if _tex_cache:
		return _tex_cache
	var g := GradientTexture2D.new()
	g.width = 256
	g.height = 256
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	g.gradient = gr
	_tex_cache = g
	return g

func _make_border() -> void:
	for x in range(-1, size.x + 1):
		_block(Vector2i(x, -1))
		_block(Vector2i(x, size.y))
	for y in range(0, size.y):
		_block(Vector2i(-1, y))
		_block(Vector2i(size.x, y))
