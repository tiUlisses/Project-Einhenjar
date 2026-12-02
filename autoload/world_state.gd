extends Node
## O MUNDO DO JOGADOR (modelo "cada um tem seu mundo").
##
## Tudo que e decisao ou progresso pessoal mora aqui: etapas de quest, escolhas,
## reputacao, inventario. E dado puro (Dictionary serializavel), sem referencia a
## nos da cena, para que no coop o dono do mundo possa enviar um retrato dele aos
## parceiros e no online o servidor possa guardar e validar.
##
## Regra do coop (ver docs/rede.md): so o DONO do mundo muda quest e escolhas.
## Parceiros recebem loot e XP proprios, mas nao avancam a historia do anfitriao.

signal changed(key: String)

const SAVE_PATH := "user://mundo_local.json"
const VERSION := 1

var data: Dictionary = {}

## Visual inicial do Atirador. "tinta" guarda a cor de cada camada tingivel; "pele" e o indice do tom.
const APARENCIA_PADRAO := {
	"corpo": "ladino", "cabeca": "ladino", "topo": "chapeu_couro", "baixo": "lenco", "arma": "garrucha",
	"tinta": {"corpo": "#3a3f55", "topo": "#73472a", "cabeca": "#2e1f19"},  # cores em hex para o save em JSON
	"pele": 3,
	"cabelo": 0, "roupa": 0,  # variantes da folha anime da classe (<classe>_c<cabelo>_r<roupa>)
}

func _ready() -> void:
	reset()

func reset() -> void:
	data = {
		"versao": VERSION,
		"dono_id": 1,
		"quests": {},          # quest_id -> {"etapa": int, "concluida": bool}
		"escolhas": {},        # escolha_id -> opcao
		"reputacao": {"jangadeiros": 0, "casa_studart": 0, "sociedade_libertadora": 0},
		"inventario": {},      # item_id -> quantidade (pessoal; ver Loot)
		"flags": {},
		"aparencia": APARENCIA_PADRAO.duplicate(true),  # cosmeticos do jogador (ver data/cosmeticos.json)
	}

# --- quests -----------------------------------------------------------------
func quest_stage(quest_id: String) -> int:
	return data.quests.get(quest_id, {}).get("etapa", 0)

func set_quest_stage(quest_id: String, stage: int) -> void:
	if not Session.can_change_world():
		return
	var q: Dictionary = data.quests.get(quest_id, {"etapa": 0, "concluida": false})
	q.etapa = stage
	data.quests[quest_id] = q
	changed.emit("quests")

func complete_quest(quest_id: String) -> void:
	if not Session.can_change_world():
		return
	var q: Dictionary = data.quests.get(quest_id, {"etapa": 0})
	q.concluida = true
	data.quests[quest_id] = q
	changed.emit("quests")

# --- escolhas e reputacao ---------------------------------------------------
func choose(choice_id: String, option: String) -> void:
	if not Session.can_change_world():
		return
	data.escolhas[choice_id] = option
	changed.emit("escolhas")

func choice(choice_id: String) -> String:
	return data.escolhas.get(choice_id, "")

func add_rep(faction: String, amount: int) -> void:
	if not Session.can_change_world():
		return
	data.reputacao[faction] = data.reputacao.get(faction, 0) + amount
	changed.emit("reputacao")

# --- inventario (pessoal de cada jogador; no coop cada um tem o seu) ---------
func add_item(item_id: String, amount: int = 1) -> void:
	data.inventario[item_id] = data.inventario.get(item_id, 0) + amount
	changed.emit("inventario")

func item_count(item_id: String) -> int:
	return data.inventario.get(item_id, 0)

func flag(name: String) -> bool:
	return data.flags.get(name, false)

func set_flag(name: String, value: bool = true) -> void:
	if not Session.can_change_world():
		return
	data.flags[name] = value
	changed.emit("flags")

# --- persistencia -------------------------------------------------------------
func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))

func load_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) == TYPE_DICTIONARY and parsed.get("versao", 0) == VERSION:
		data = parsed
		return true
	return false

## Retrato do mundo para enviar a um parceiro de coop (somente leitura do lado dele).
func snapshot() -> Dictionary:
	var s := data.duplicate(true)
	s.erase("inventario")  # inventario e privado
	return s


# --- aparencia (cosmeticos) ---------------------------------------------------
signal aparencia_mudou

func aparencia() -> Dictionary:
	return data.get("aparencia", APARENCIA_PADRAO).duplicate(true)

func set_aparencia(look: Dictionary) -> void:
	data["aparencia"] = look.duplicate(true)
	changed.emit("aparencia")
	aparencia_mudou.emit()
