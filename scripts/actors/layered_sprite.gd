class_name LayeredSprite
extends Node2D
## Boneco em camadas estilo Ragnarok: cada encaixe (corpo, cabeca, chapeu, arma...)
## e uma folha propria 8x8 empilhada em ordem fixa. As camadas foram renderizadas
## com o corpo e a cabeca como "holdout", entao o que fica atras ja vem recortado
## e a ordem de desenho nao depende da direcao.
##
## Folha: 8 linhas (direcoes) x 8 colunas (quadros), quadro 96x128, pes em (48, 116).
## Camadas em res://assets/sprites/camadas/<conjunto>/<encaixe>/<id>.png, com
## <id>_mask.png opcional para tingimento (ver assets/shaders/tingir.gdshader).

const FRAME_SIZE := Vector2i(96, 128)
const FOOT := Vector2(48, 116)
const ORDER := ["corpo", "cabeca", "costas", "baixo", "meio", "topo", "mao_esq", "arma"]
const LAYER_DIR := "res://assets/sprites/camadas/%s/%s/%s.png"
const SHADER := preload("res://assets/shaders/tingir.gdshader")

## Tons de pele (multiplicadores sobre a pele clara original dos modelos).
const PELES := [
	Color(1.0, 1.0, 1.0), Color(0.93, 0.82, 0.72), Color(0.8, 0.62, 0.5),
	Color(0.66, 0.48, 0.36), Color(0.52, 0.37, 0.28), Color(0.4, 0.28, 0.22),
]

var animset := "pistola"
var frame := 0:
	set(v):
		frame = v
		for s in _sprites.values():
			s.frame = v

var _sprites := {}

## Folha unica (NPCs e inimigos ja compostos).
func set_single(sheet: String) -> void:
	_clear()
	var s := _make_sprite(load("res://assets/sprites/%s.png" % sheet))
	_sprites["unica"] = s

func sprite_unico() -> Sprite2D:
	return _sprites.get("unica") as Sprite2D

## look = {"corpo": "ladino", "cabeca": "ladino", "topo": "chapeu_couro", ...,
##         "tinta": {"corpo": Color, "cabeca": Color, ...}, "pele": int}
func set_look(look: Dictionary) -> void:
	_clear()
	var tintas: Dictionary = look.get("tinta", {})
	var pele: Color = PELES[clampi(int(look.get("pele", 0)), 0, PELES.size() - 1)]
	for slot in ORDER:
		var id: String = look.get(slot, "")
		if id == "":
			continue
		var path := LAYER_DIR % [animset, slot, id]
		if not ResourceLoader.exists(path):
			push_warning("camada nao encontrada: " + path)
			continue
		var s := _make_sprite(load(path))
		var mask_path := path.replace(".png", "_mask.png")
		if ResourceLoader.exists(mask_path):
			var m := ShaderMaterial.new()
			m.shader = SHADER
			m.set_shader_parameter("mask_tex", load(mask_path))
			m.set_shader_parameter("use_mask", true)
			m.set_shader_parameter("pele", pele)
			if tintas.get(slot, null) != null:
				var t = tintas[slot]
				m.set_shader_parameter("tinta", Color(t) if t is String else t)
				m.set_shader_parameter("tinta_forca", 1.0)
			s.material = m
		_sprites[slot] = s

func _make_sprite(tex: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = 8
	s.vframes = 8
	s.centered = false
	s.offset = -FOOT
	s.frame = frame
	add_child(s)
	return s

func _clear() -> void:
	for s in _sprites.values():
		s.queue_free()
	_sprites.clear()
