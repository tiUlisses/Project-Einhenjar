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
var classe_atual := "atirador"
var ensaio := false

## A silhueta, o cabelo e a roupa vêm da classe. A origem pode acrescentar um acessório.
const APARENCIA_PADRAO := {"tinta": {}}

func _ready() -> void:
	reset()

func reset() -> void:
	data = _mundo_novo()

func _mundo_novo() -> Dictionary:
	return {
		"versao": VERSION,
		"dono_id": 1,
		"quests": {},          # quest_id -> {"etapa": int, "concluida": bool}
		"escolhas": {},        # escolha_id -> opcao
		"reputacao": {"jangadeiros": 0, "casa_studart": 0, "sociedade_libertadora": 0},
		"inventario": {},      # item_id -> quantidade (pessoal; ver Loot)
		"flags": {},
		"aparencia": APARENCIA_PADRAO.duplicate(true),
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
# O arquivo antigo continua sendo o mundo da Atiradora.
func _caminho(classe: String) -> String:
	return SAVE_PATH if classe == "atirador" else "user://mundo_%s.json" % classe

func dados_da_classe(classe: String) -> Dictionary:
	var caminho := _caminho(classe)
	if not FileAccess.file_exists(caminho):
		var ficha := Personagem.ficha_legada(classe)
		if ficha.is_empty():
			return {}
		var mundo := _mundo_novo()
		mundo["ficha"] = ficha
		mundo["personagem"] = {"nome": ficha.get("nome", "")}
		return mundo
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(parsed) != TYPE_DICTIONARY or parsed.get("versao", 0) != VERSION:
		return {}
	for chave in ["quests", "escolhas", "inventario", "reputacao", "flags"]:
		if typeof(parsed.get(chave)) != TYPE_DICTIONARY:
			return {}
	# Godot decodifica números de JSON como float. Estados da campanha usam inteiros.
	parsed.versao = VERSION
	parsed.dono_id = int(parsed.get("dono_id", 1))
	for grupo in [parsed.reputacao, parsed.inventario]:
		for id in grupo:
			grupo[id] = int(grupo[id])
	for etapa in parsed.quests.values():
		if typeof(etapa) != TYPE_DICTIONARY:
			return {}
		etapa["etapa"] = int(etapa.get("etapa", 0))
	if typeof(parsed.get("personagem", {})) != TYPE_DICTIONARY or typeof(parsed.get("ficha", {})) != TYPE_DICTIONARY:
		return {}
	if not parsed.has("ficha"):
		var ficha := Personagem.ficha_legada(classe)
		if not ficha.is_empty():
			parsed["ficha"] = ficha
			if not parsed.has("personagem"):
				parsed["personagem"] = {"nome": ficha.get("nome", "")}
	# As campanhas antigas podiam vestir um segundo corpo. Conserva preferências,
	# acessórios e mascote ao passar para o figurino anime da própria escola.
	var antiga = parsed.get("aparencia", {})
	if antiga is Dictionary and antiga.get("visual", "") == "camadas":
		var figura: Dictionary = parsed.get("personagem", {})
		if antiga.has("cabeca"):
			figura.cabelo = 0 if antiga.cabeca in ["ladino", "barbaro"] else 1
		if antiga.has("corpo"):
			figura.roupa = 0 if antiga.corpo in ["ladino", "cavaleiro"] else 1
		parsed["personagem"] = figura
		antiga.erase("visual")
	return parsed

func abrir_personagem(classe: String, perfil: Dictionary, temporario: bool) -> Error:
	if not Personagem.ORDEM_CLASSES.has(classe):
		return ERR_INVALID_PARAMETER
	if Personagem.tem_gravacao_pendente() and save() != OK:
		return ERR_CANT_CREATE
	var campanha := {} if temporario else dados_da_classe(classe)
	if not temporario and campanha.is_empty() and FileAccess.file_exists(_caminho(classe)):
		return ERR_FILE_CORRUPT
	var ficha_salva: Dictionary = campanha.get("ficha", {})
	if not ficha_salva.is_empty() and (ficha_salva.get("classe") != classe or int(ficha_salva.get("versao", 0)) != Personagem.VERSION):
		return ERR_FILE_CORRUPT
	var identidade := {
		"classe": classe, "nome": str(perfil.get("nome", "")).strip_edges(),
		"tratamento": perfil.get("tratamento", Personagem.classe(classe).get("tratamento_inicial", "ele")), "origem": perfil.get("origem", "jangadeiro"),
		"casa_de_fora": perfil.get("casa_de_fora", ""),
		"atributos": perfil.get("atributos", Personagem.classe(classe).sugestao),
	}
	if identidade.nome == "":
		identidade.nome = Personagem.classe(classe).nome
	var nome_antigo: String = campanha.get("personagem", {}).get("nome", "")
	# Campanhas da primeira demo admitiam nomes de até 28 caracteres.
	if ficha_salva.is_empty() and nome_antigo != "" and identidade.nome == nome_antigo:
		identidade.nome = Personagem.classe(classe).nome
	if ficha_salva.is_empty() and Personagem.validar_criacao(identidade) != "":
		return ERR_INVALID_DATA
	classe_atual = classe
	ensaio = temporario
	Inventario.reiniciar_sessao()  # buffs e recargas sao da sessao, nao passam de uma campanha a outra
	data = _mundo_novo() if campanha.is_empty() else campanha
	if ficha_salva.is_empty():
		Personagem.criar(identidade)
		if nome_antigo != "" and str(perfil.get("nome", "")) == nome_antigo:
			Personagem.data.nome = nome_antigo
	else:
		Personagem.restaurar(ficha_salva)
	data["personagem"] = {"nome": Personagem.data.nome, "cabelo": perfil.get("cabelo", 0), "roupa": perfil.get("roupa", 0)}
	if campanha.is_empty() and perfil.has("aparencia"):
		data["aparencia"] = perfil.aparencia.duplicate(true)
	if choice("protagonista_origem") == "":
		Personagem.aplicar_no_mundo()
	Session.players[Session.local_player_id] = {"nome": Personagem.data.nome, "classe": classe}
	return save()

func save() -> Error:
	if ensaio:
		return OK
	if Personagem.data.get("criado", false) and Personagem.data.get("classe") == classe_atual:
		data["ficha"] = Personagem.snapshot()
	var destino := _caminho(classe_atual)
	var temporario := destino + ".tmp"
	var arquivo := FileAccess.open(temporario, FileAccess.WRITE)
	if not arquivo:
		return FileAccess.get_open_error()
	arquivo.store_string(JSON.stringify(data, "\t"))
	arquivo.flush()
	var erro := arquivo.get_error()
	arquivo.close()
	if erro == OK:
		erro = DirAccess.rename_absolute(temporario, destino)
	if erro != OK:
		push_warning("Não foi possível salvar o progresso de " + classe_atual)
	return erro

func load_save() -> bool:
	var salvo := dados_da_classe(classe_atual)
	if salvo.is_empty():
		return false
	data = salvo
	return true

## Retrato do mundo para enviar a um parceiro de coop (somente leitura do lado dele).
func snapshot() -> Dictionary:
	var s := data.duplicate(true)
	s.erase("ficha")
	s.erase("inventario")  # inventario e privado
	return s
# --- aparencia (cosmeticos) ---------------------------------------------------
signal aparencia_mudou

func aparencia() -> Dictionary:
	return data.get("aparencia", APARENCIA_PADRAO).duplicate(true)

func set_aparencia(look: Dictionary) -> void:
	data["aparencia"] = look.duplicate(true)
	data.aparencia.erase("visual")
	changed.emit("aparencia")
	aparencia_mudou.emit()
	save()
