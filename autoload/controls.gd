extends Node
## Mapa de controles da demo (registrado em codigo para ficar legivel e editavel).
## Estilo Lost Ark adaptado: WASD ou botao direito para andar, mouse mira.

const MAP := {
	"mover_cima": [KEY_W, KEY_UP],
	"mover_baixo": [KEY_S, KEY_DOWN],
	"mover_esq": [KEY_A, KEY_LEFT],
	"mover_dir": [KEY_D, KEY_RIGHT],
	"esquiva": [KEY_SPACE],
	"hab_1": [KEY_Q],
	"hab_2": [KEY_E],
	"hab_3": [KEY_F],
	"recarregar": [KEY_R],
	"pocao": [KEY_1],
	"interagir": [KEY_G],
	"sentar": [KEY_X],
	"avancar_dialogo": [KEY_ENTER, KEY_KP_ENTER],
	"pausa": [KEY_ESCAPE],
	"guarda_roupa": [KEY_C],
	"hab_4": [KEY_T],
	"ficha": [KEY_P],
	"habilidades": [KEY_K],
	"nivel_teste": [KEY_F9],
	"vista": [KEY_V],      # segurar: a Vista do Desperto (realca pistas, sem dano)
	"diario": [KEY_J],     # diario de missoes, escolhas, Gazeta e itens de historia
	"suprema": [KEY_Z],    # suprema da vertente (nivel 20)
	"item_2": [KEY_2],     # atalhos de consumivel (o 1 e a "pocao", a Garrafada)
	"item_3": [KEY_3],
	"item_4": [KEY_4],
	"inventario": [KEY_I], # bolsa e equipamento
}

func _ready() -> void:
	for action in MAP:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in MAP[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
	_mouse("atirar", MOUSE_BUTTON_LEFT)
	_mouse("mover_clique", MOUSE_BUTTON_RIGHT)

func _mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
