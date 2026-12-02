class_name Level
extends Node2D
## Monta um mapa isometrico a partir de um arquivo ASCII (data/porto.txt).
##
## Mapas com arquivo de dados ao lado (data/mapas/<id>.json, ver build_mapa) usam a
## legenda de CHAO_PROLOGO e OBJETOS_PROLOGO; o porto continua com a legenda antiga abaixo.
##
## Legenda do mapa do porto:
##   ~ agua   = trapiche (tabua)   , areia   . pedra (rua)   : terra   p piso do armazem
##   W muro   c caixote   b barril   L poste de Lume   J jangada (na agua)   M mesa do livro-caixa
##   S inicio do jogador   T Tia Simoa   D Dragao do Mar   O Joana   j jangadeiro
##   E entrada das ondas   G guarda do armazem   B surgimento do chefe

const TILE := {"pedra": 0, "tabua": 1, "areia": 2, "agua": 3, "terra": 4, "piso": 5}
const GROUND_OF := {"~": "agua", "=": "tabua", ",": "areia", ".": "pedra", ":": "terra", "p": "piso",
	"W": "piso", "J": "agua", "D": "tabua", "j": "areia"}
const BLOCKED := ["~", "W", "c", "b", "M", "J"]

## Legenda dos mapas novos (escola, centro, Passeio Publico). Chao: as mesmas letras do
## porto mais g (grama) e _ (calcamento). Objetos: [sprite, bloqueia, deslocamento].
## Qualquer outro caractere e um marcador (ponto com nome no .json do mapa) e fica
## sobre o chao padrao do mapa ou o da zona que o cobre.
const CHAO_PROLOGO := {"~": "agua", "=": "tabua", ",": "areia", ".": "pedra", ":": "terra", "p": "piso",
	"g": "grama", "_": "calcada"}
const OBJETOS_PROLOGO := {
	"W": ["parede", true, Vector2(-32, -72)],
	"c": ["caixote", true, Vector2(-32, -42)],
	"b": ["barril", true, Vector2(-20, -48)],
	"A": ["prologo/arvore", true, Vector2(-55, -122)],
	"n": ["prologo/banca", true, Vector2(-32, -72)],
	"Z": ["prologo/lousa", true, Vector2(-22, -58)],
	"k": ["prologo/banco", true, Vector2(-32, -36)],
	"Y": ["prologo/palanque", true, Vector2(-32, -58)],
	"C": ["prologo/cadeira", true, Vector2(-18, -58)],
	"H": ["prologo/sobrado", true, Vector2(-32, -80)],
	"h": ["prologo/sobrado_porta", true, Vector2(-32, -80)],
	"V": ["prologo/vitrine", true, Vector2(-32, -80)],
	"o": ["prologo/bueiro", false, Vector2(-32, -16)],
	"m": ["mesa_livro", true, Vector2(-32, -32)],
}
## Tiles do atlas extra (assets/tiles/chao_prologo.png).
const TILE_EXTRA := {"grama": 0, "calcada": 1}

var ground: TileMapLayer
var world: Node2D           # no com y-sort onde vivem atores e objetos
var markers := {}           # letra -> Array[Vector2] (posicoes no mundo)
var lamps: Array[PointLight2D] = []
var yard_lamps: Array[PointLight2D] = []
var grid: Array[String] = []
var astar := AStarGrid2D.new()
static var current: Level
var size := Vector2i.ZERO
var meta: Dictionary = {}   # dados do mapa (vazio no porto)
var _zonas: Array = []

## Mapa novo: data/mapas/<id>.txt com data/mapas/<id>.json (chao padrao, zonas e pontos).
func build_mapa(id: String, world_node: Node2D) -> void:
	var m = JSON.parse_string(FileAccess.get_file_as_string("res://data/mapas/%s.json" % id))
	meta = m if m is Dictionary else {}
	meta["id"] = id
	if meta.get("chao", "") == "":
		meta["chao"] = "."
	_zonas = meta.get("zonas", [])
	build("res://data/mapas/%s.txt" % id, world_node)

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
			if _bloqueia(grid[y][x]):
				astar.set_point_solid(Vector2i(x, y), true)

func _bloqueia(ch: String) -> bool:
	if meta.is_empty():
		return ch in BLOCKED or ch == "L"
	if ch == "~" or ch == "L":
		return true
	return OBJETOS_PROLOGO.has(ch) and OBJETOS_PROLOGO[ch][1]

func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var a := ground.local_to_map(from)
	var b := ground.local_to_map(to)
	if not astar.is_in_boundsv(a) or not astar.is_in_boundsv(b):
		return PackedVector2Array()
	# destino numa celula solida (alvo encostado num caixote ou jogado em cima dele pelo
	# empurrao): o A* nao acha caminho; mira a celula livre mais perto em volta
	if astar.is_point_solid(b):
		b = _livre_perto(b, to)
	var cells := astar.get_id_path(a, b, true)
	var out := PackedVector2Array()
	for c in cells:
		out.append(cell_pos(c))
	return out

func _livre_perto(c: Vector2i, alvo: Vector2) -> Vector2i:
	var melhor := c
	var melhor_d := INF
	for r in [1, 2]:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var n := c + Vector2i(dx, dy)
				if astar.is_in_boundsv(n) and not astar.is_point_solid(n):
					var d := cell_pos(n).distance_squared_to(alvo)
					if d < melhor_d:
						melhor = n
						melhor_d = d
		if melhor != c:
			return melhor
	return c

## Ponto para um ator nascer: `pos` (marcador mais um sorteio) quando ele e a volta do corpo
## caem em celulas livres do mapa; senao o sorteio encolhido para perto do marcador `base`;
## senao o proprio marcador; senao a celula livre mais perto. O sorteio em volta de um
## marcador na beira do mapa podia por o inimigo dentro da borda: ele ficava preso, sem
## caminho no A* e sem levar tiro (a borda segura as balas).
func ponto_livre(pos: Vector2, base: Vector2) -> Vector2:
	for f in [1.0, 0.5, 0.25, 0.0]:
		var q: Vector2 = base + (pos - base) * float(f)
		if _cabe(q):
			return q
	var c := ground.local_to_map(base).clamp(Vector2i.ZERO, size - Vector2i.ONE)
	return cell_pos(_livre_perto(c, base))

## O ponto e a volta do corpo de um ator (raio de uns 12 px) em celulas livres dentro do mapa.
func _cabe(p: Vector2) -> bool:
	for d in [Vector2.ZERO, Vector2(12, 0), Vector2(-12, 0), Vector2(0, 7), Vector2(0, -7)]:
		var c := ground.local_to_map(p + d)
		if not astar.is_in_boundsv(c) or astar.is_point_solid(c):
			return false
	return true

func cell_pos(c: Vector2i) -> Vector2:
	return ground.map_to_local(c)

func _ground_for(ch: String, c: Vector2i) -> String:
	if not meta.is_empty():
		if CHAO_PROLOGO.has(ch):
			return CHAO_PROLOGO[ch]
		for z in _zonas:
			if c.x >= int(z.x) and c.y >= int(z.y) and c.x < int(z.x) + int(z.w) and c.y < int(z.y) + int(z.h):
				return CHAO_PROLOGO.get(z.chao, "pedra")
		return CHAO_PROLOGO.get(meta.chao, "pedra")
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
	if not meta.is_empty():
		var extra := TileSetAtlasSource.new()
		extra.texture = load("res://assets/tiles/chao_prologo.png")
		extra.texture_region_size = Vector2i(64, 32)
		for i in TILE_EXTRA.size():
			extra.create_tile(Vector2i(i, 0))
		ts.add_source(extra, 1)
	ground.tile_set = ts
	ground.z_index = -10
	add_child(ground)
	for y in size.y:
		for x in size.x:
			var ch := grid[y][x]
			var g := _ground_for(ch, Vector2i(x, y))
			if TILE_EXTRA.has(g):
				ground.set_cell(Vector2i(x, y), 1, Vector2i(TILE_EXTRA[g], 0))
			else:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(TILE[g], 0))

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
	if not meta.is_empty():
		_place_mapa(ch, c)
		return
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

## Objetos e marcadores dos mapas novos.
func _place_mapa(ch: String, c: Vector2i) -> void:
	var pos := cell_pos(c)
	if CHAO_PROLOGO.has(ch):
		if ch == "~":
			_block(c)
		return
	if ch == "L":
		_block(c, 0.3)
		_sprite("poste_lume", pos, Vector2(-10, -88))
		var l := _lamp(pos + Vector2(0, -60))
		var r: Dictionary = meta.get("lume_racionado", {})
		if not r.is_empty() and Rect2i(int(r.x), int(r.y), int(r.w), int(r.h)).has_point(c):
			# bairro com Lume racionado: o poste queima fraco e amarelado
			l.energy = 0.35
			l.color = Color(0.85, 0.8, 0.55)
			l.texture_scale = 1.3
		return
	if OBJETOS_PROLOGO.has(ch):
		var o: Array = OBJETOS_PROLOGO[ch]
		if o[1]:
			_block(c)
		var s := _sprite(o[0], pos, o[2])
		if not o[1]:
			s.z_index = -9  # no chao, por baixo de quem passa
		return
	if not markers.has(ch):
		markers[ch] = []
	markers[ch].append(pos)

## Posicao de um ponto com nome (data/mapas/<id>.json "pontos": {"letra": "nome"}).
## Aceita tambem a propria letra. Devolve Vector2.INF se nao existir.
func ponto(nome: String, i := 0) -> Vector2:
	var letra := nome
	var pontos: Dictionary = meta.get("pontos", {})
	for k in pontos:
		if pontos[k] == nome:
			letra = k
			break
	var lista: Array = markers.get(letra, [])
	if lista.is_empty():
		return Vector2.INF
	return lista[i % lista.size()]

## Todas as posicoes de um ponto com nome (ex.: entradas de inimigos).
func pontos(nome: String) -> Array:
	var letra := nome
	var p: Dictionary = meta.get("pontos", {})
	for k in p:
		if p[k] == nome:
			letra = k
	return markers.get(letra, [])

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
