class_name Loot
extends RefCounted
## Drops. Modelo de coop "drop compartilhado": quando um inimigo morre, CADA
## jogador presente ganha sua propria rolagem, e so ele ve e pega o seu item.
## Ninguem rouba drop de ninguem e ninguem precisa dividir.

const TABLES := {
	"capanga": [["reis", 1.0, 3, 8], ["polvora_fina", 0.25, 1, 1]],
	"rifle": [["reis", 1.0, 4, 9], ["polvora_fina", 0.4, 1, 2]],
	"fuliginoso": [["lume", 0.35, 1, 1]],
	"automato_de_lume": [["lume", 1.0, 1, 3]],
	"devedor": [["lume", 0.6, 1, 1]],
	"cobrador": [["reis", 1.0, 80, 120], ["lume", 1.0, 5, 5], ["pagina_cobrador", 1.0, 1, 1]],
}

## Tabela da demo (TABLES) mais a do catalogo (data/catalogo/loot.json) com o mesmo nome.
static func roll(table: String) -> Array:
	var out: Array = Inventario.rolar_tabela(table)
	for entry in TABLES.get(table, []):
		if randf() <= entry[1]:
			out.append([entry[0], randi_range(entry[2], entry[3])])
	return out

static func drop(parent: Node, pos: Vector2, table: String) -> void:
	if not Session.is_world_authority():
		return
	for pid in Session.loot_recipients():
		for item in roll(table):
			var p := Pickup.new()
			p.owner_id = pid
			p.item_id = item[0]
			p.amount = item[1]
			p.position = pos + Vector2(randf_range(-24, 24), randf_range(-12, 12))
			parent.call_deferred("add_child", p)
