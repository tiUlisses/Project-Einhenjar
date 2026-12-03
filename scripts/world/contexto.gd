class_name Contexto
extends RefCounted
## Le o estado do mundo para os dados de quest e dialogo:
##  - marcadores de texto ({o_desperto}, {moco}, {escola}...), ver texto()
##  - condicoes "se" no formato da arquitetura de quests (estado + operador + valor), ver cond()
## Tudo estatico e somente leitura: quem muda o mundo e o WorldState.

const DATA_PROMISSORIA := "12 de março de 1847"  # proposta (docs/design/prologo.md)

static var _escolas: Dictionary = {}
static var _itens: Dictionary = {}
static var _quests: Dictionary = {}

static func _ler(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	return d if d is Dictionary else {}

## Le `base` e junta os .json de `pasta` em ordem alfabetica: uma chave repetida na pasta
## vale no lugar da base. E onde cada escola guarda suas variantes ("<id>@<classe>") sem
## mexer no arquivo comum: data/npcs/classe_<classe>.json, data/itens/classe_<classe>.json.
static func ler_banco(base: String, pasta: String) -> Dictionary:
	var d := _ler(base)
	if DirAccess.dir_exists_absolute(pasta):
		var arquivos := DirAccess.get_files_at(pasta)
		arquivos.sort()
		for f in arquivos:
			if not f.ends_with(".json"):
				continue
			var extra := _ler(pasta.path_join(f))
			for k in extra:
				if not String(k).begins_with("_"):
					d[k] = extra[k]
	return d

static func escolas() -> Dictionary:
	if _escolas.is_empty():
		_escolas = _ler("res://data/escolas.json")
	return _escolas

## Escola da classe do personagem (a do Atirador se a da classe ainda nao for jogavel).
static func escola(classe := "") -> Dictionary:
	var e := escolas()
	var c: String = classe if classe != "" else Personagem.data.get("classe", "atirador")
	var da_classe: Dictionary = e.get(c, {})
	return da_classe if da_classe.get("jogavel", false) else e.get("atirador", {})

## Variante de um dado para a classe atual: o id "<id>@<classe>" (dialogos, elenco de
## data/npcs.json, itens) vale no lugar de "<id>" quando existe. E assim que o prologo
## troca o mestre, os colegas e as falas de cada escola sem mexer nas quests.
static func por_classe(banco: Dictionary, id: String, classe := "") -> Variant:
	var variante := id + "@" + (classe if classe != "" else String(Personagem.data.get("classe", "")))
	return banco.get(variante, banco.get(id))

static func itens() -> Dictionary:
	if _itens.is_empty():
		_itens = ler_banco("res://data/itens.json", "res://data/itens")
	return _itens

static func quests() -> Dictionary:
	if _quests.is_empty():
		for f in DirAccess.get_files_at("res://data/missoes"):
			if f.ends_with(".json") and not f.begins_with("_"):
				var q := _ler("res://data/missoes/" + f)
				if q.has("id"):
					_quests[q.id] = q
	return _quests

static func ela() -> bool:
	return String(Personagem.data.get("tratamento", "ele")) == "ela"

## Troca os marcadores. O nome do jogador so entra em texto escrito (regra do guia de voz).
static func texto(t: String, classe := "") -> String:
	if not "{" in t:
		return t
	var e := escola(classe)
	var ficha_classe := Personagem.classe(classe) if classe != "" else Personagem.classe_atual()
	var treino: Dictionary = ficha_classe.get("treino", {})
	var f := ela()
	var trocas := {
		"{nome}": String(Personagem.data.get("nome", "")),
		"{o_desperto}": "a Desperta" if f else "o Desperto",
		"{O_desperto}": "A Desperta" if f else "O Desperto",
		"{Desperto}": "Desperta" if f else "Desperto",
		"{moco}": "moça" if f else "moço",
		"{o}": "a" if f else "o",
		"{ele}": "ela" if f else "ele",
		"{escola}": e.get("escola", ""),
		"{a_escola}": e.get("curta", e.get("escola", "")),
		"{mestre}": e.get("mestre", ""),
		"{mestre_curto}": e.get("mestre_curto", ""),
		"{Mestre_curto}": _maiuscula(e.get("mestre_curto", "")),
		"{lugar_escola}": e.get("lugar", ""),
		"{no_portao}": e.get("no_portao", "no portão da escola"),
		"{na_escola}": e.get("na_escola", "na " + String(e.get("escola", ""))),
		"{da_escola}": e.get("da_escola", "da " + String(e.get("escola", ""))),
		"{data_promissoria}": DATA_PROMISSORIA,
		"{treino_basico}": String(treino.get("basico", "")),
		"{treino_mecanica}": String(treino.get("mecanica", "")),
		"{recurso}": String(ficha_classe.get("recurso", {}).get("nome", "")),
	}
	for k in trocas:
		t = t.replace(k, trocas[k])
	return t

static func _maiuscula(s: String) -> String:
	return s.substr(0, 1).to_upper() + s.substr(1) if s != "" else s

## Valor de um estado para as condicoes. Estados com prefixo:
##   quest:<id>  -> "nao_vista", "ativa" ou "concluida"
##   etapa:<id>  -> id da etapa atual da quest (ou "" se nao estiver ativa)
##   classe      -> classe do personagem
## O resto e uma escolha salva no mundo (WorldState.choice).
static func estado(nome: String) -> String:
	if nome == "classe":
		return String(Personagem.data.get("classe", ""))
	if nome.begins_with("quest:"):
		var q: Dictionary = WorldState.data.quests.get(nome.substr(6), {})
		if q.is_empty():
			return "nao_vista"
		return "concluida" if q.get("concluida", false) else "ativa"
	if nome.begins_with("etapa:"):
		var qid := nome.substr(6)
		var q: Dictionary = WorldState.data.quests.get(qid, {})
		if q.is_empty() or q.get("concluida", false):
			return ""
		var def: Dictionary = quests().get(qid, {})
		var etapas: Array = def.get("etapas", [])
		var i := int(q.get("etapa", 0))
		return etapas[i].id if i >= 0 and i < etapas.size() else str(i)
	return WorldState.choice(nome)

## Condicao "se": vazia passa; lista e E; {"ou": [...]} e OU;
## {"estado", "operador" ("==" ou "!="), "valor"}; {"flag", "valor"}; {"tem_item", "valor"}.
static func cond(c) -> bool:
	if c == null:
		return true
	if c is Array:
		for x in c:
			if not cond(x):
				return false
		return true
	if not c is Dictionary or c.is_empty():
		return true
	if c.has("ou"):
		for x in c.ou:
			if cond(x):
				return true
		return false
	var igual := String(c.get("operador", "==")) != "!="
	if c.has("flag"):
		return (WorldState.flag(c.flag) == bool(c.get("valor", true))) == igual
	if c.has("tem_item"):
		return ((WorldState.item_count(c.tem_item) > 0) == bool(c.get("valor", true))) == igual
	if c.has("estado"):
		return (estado(c.estado) == String(c.get("valor", ""))) == igual
	return true

## Nome e descricao de item de historia (data/itens.json) com marcadores trocados.
static func item(id: String, classe := "") -> Dictionary:
	var achado = por_classe(itens(), id, classe)
	var it: Dictionary = achado if achado is Dictionary else {}
	if it.is_empty():
		return {}
	return {"nome": texto(it.get("nome", id), classe), "desc": texto(it.get("desc", ""), classe), "historia": it.get("historia", false)}
