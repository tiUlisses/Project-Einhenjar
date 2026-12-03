class_name Catalogo
extends RefCounted
## O catalogo de itens: regras (slots, raridades, tipos de arma, chaves de status, refino,
## cordeis) e todos os itens cadastrados em data/catalogo/*.json.
##
## Cada arquivo da pasta tem uma lista "itens" (e conjuntos.json tem "conjuntos"; loot.json
## tem "tabelas"). A categoria vem do item ou do nome do arquivo (equipamentos -> equipamento,
## cordeis -> cordel, consumiveis -> consumivel, materiais -> material).
## Itens antigos da demo (Items.DB: reis, lume, polvora_fina...) e de historia (Contexto)
## aparecem em info() para a bolsa poder mostrar tudo o que o jogador carrega.
##
## Design: docs/design/status-e-equipamentos.md. Pedidos de arte: docs/arte/pedidos/equipamentos.md.

const PASTA := "res://data/catalogo"
const CATEGORIA_DO_ARQUIVO := {
	"equipamentos": "equipamento", "cordeis": "cordel", "consumiveis": "consumivel",
	"materiais": "material", "chapeus": "equipamento", "armas": "equipamento",
}
const ITENS_ANTIGOS := {"reis": "moeda", "lume": "material", "polvora_fina": "material"}

static var _regras: Dictionary = {}
static var _itens: Dictionary = {}
static var _conjuntos: Dictionary = {}
static var _loot: Dictionary = {}
static var _erros: Array[String] = []
static var _avisos: Array[String] = []
static var _carregado := false

static func _carregar() -> void:
	if _carregado:
		return
	_carregado = true
	_erros.clear()
	_avisos.clear()
	_regras = _ler(PASTA.path_join("regras.json"))
	if _regras.is_empty():
		_erros.append("data/catalogo/regras.json ausente ou invalido")
	if not DirAccess.dir_exists_absolute(PASTA):
		return
	var arquivos := DirAccess.get_files_at(PASTA)
	arquivos.sort()
	for f in arquivos:
		if not f.ends_with(".json") or f == "regras.json" or f.begins_with("_"):
			continue
		var d := _ler(PASTA.path_join(f))
		var base := f.get_basename()
		for it in d.get("itens", []):
			if typeof(it) != TYPE_DICTIONARY or String(it.get("id", "")) == "":
				_erros.append("%s: item sem id" % f)
				continue
			if _itens.has(it.id):
				_erros.append("%s: id de item repetido: %s" % [f, it.id])
				continue
			var item: Dictionary = it.duplicate(true)
			if not item.has("categoria"):
				item.categoria = CATEGORIA_DO_ARQUIVO.get(base, "material")
			item["_arquivo"] = f
			_itens[item.id] = item
		for c in d.get("conjuntos", []):
			if typeof(c) == TYPE_DICTIONARY and c.has("id"):
				_conjuntos[c.id] = c
		var tabelas = d.get("tabelas", {})
		if typeof(tabelas) == TYPE_DICTIONARY:
			for t in tabelas:
				if not String(t).begins_with("_"):
					_loot[t] = tabelas[t]
	_validar()

static func _ler(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		return {}
	var p = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(p) != TYPE_DICTIONARY:
		_erros.append("JSON invalido: " + caminho)
		return {}
	return p

## Relê tudo (testes e ferramentas).
static func recarregar() -> void:
	_carregado = false
	_regras = {}
	_itens = {}
	_conjuntos = {}
	_loot = {}
	_carregar()

## Problemas nos arquivos (vazio = tudo certo). O teste de inventario falha se houver algum.
static func erros() -> Array[String]:
	_carregar()
	return _erros.duplicate()

## Itens que passam muito do orcamento de regras.json (nao impedem o jogo; o teste mostra).
static func avisos() -> Array[String]:
	_carregar()
	return _avisos.duplicate()

# --- regras ------------------------------------------------------------------------------
static func regras() -> Dictionary:
	_carregar()
	return _regras

static func slots() -> Array:
	return regras().get("slots", [])

static func slot(id: String) -> Dictionary:
	for s in slots():
		if s.id == id:
			return s
	return {}

## Ids dos slots que aceitam esse tipo de peca ("acessorio" cabe em acessorio_1 e _2).
static func slots_que_aceitam(aceita: String) -> Array:
	var out: Array = []
	for s in slots():
		if s.get("aceita", s.id) == aceita:
			out.append(s.id)
	return out

static func raridades() -> Array:
	return regras().get("raridades", [])

static func raridade(id: String) -> Dictionary:
	for r in raridades():
		if r.id == id:
			return r
	return raridades()[0] if not raridades().is_empty() else {}

static func cor_raridade(id: String) -> Color:
	return Color(String(raridade(id).get("cor", "#d8d2c4")))

static func tipo_arma(id: String) -> Dictionary:
	return regras().get("tipos_arma", {}).get(id, {})

static func tipo_secundaria(id: String) -> Dictionary:
	return regras().get("tipos_secundaria", {}).get(id, {})

static func peso(id: String) -> Dictionary:
	return regras().get("pesos_traje", {}).get(id, {})

static func familias() -> Dictionary:
	var f: Dictionary = regras().get("familias", {}).duplicate()
	f.erase("_nota")
	return f

static func chaves() -> Dictionary:
	return regras().get("chaves", {})

## Informacao de uma chave de status (nome, formato). Entende dano_contra_<familia> e res_<estado>.
static func chave(k: String) -> Dictionary:
	var c: Dictionary = chaves().get(k, {})
	if not c.is_empty():
		return c
	if k.begins_with("dano_contra_"):
		var fam := k.trim_prefix("dano_contra_")
		if familias().has(fam):
			return {"nome": "Dano contra " + String(familias()[fam]).split(" (")[0].to_lower(), "formato": "pct", "grupo": "ataque"}
	if k.begins_with("res_"):
		var est := k.trim_prefix("res_")
		if Status.categoria_do_estado(est) != "":
			return {"nome": "Resistência a " + est, "formato": "pct", "grupo": "resistencia"}
	return {}

static func chave_valida(k: String) -> bool:
	return not chave(k).is_empty()

static func efeito_valido(tipo: String) -> bool:
	return regras().get("efeitos", {}).has(tipo) and tipo != "_nota"

## "+12 Ataque", "+5% Dano físico", "+18 Crítico".
static func texto_status(k: String, v: float) -> String:
	var c := chave(k)
	var nome: String = c.get("nome", k)
	var sinal := "+" if v >= 0.0 else "−"
	match c.get("formato", "int"):
		"pct":
			return "%s%s%% %s" % [sinal, _num(absf(v) * 100.0), nome]
		_:
			return "%s%s %s" % [sinal, _num(absf(v)), nome]

static func _num(v: float) -> String:
	if is_equal_approx(v, round(v)):
		return str(int(round(v)))
	return ("%.1f" % v).replace(".", ",")

# --- itens -------------------------------------------------------------------------------
static func itens() -> Dictionary:
	_carregar()
	return _itens

static func existe(id: String) -> bool:
	return itens().has(id)

## Item do catalogo (vazio se nao existe). Para qualquer id (inclusive os antigos), use info().
static func item(id: String) -> Dictionary:
	return itens().get(id, {})

## Identidades do catálogo para consulta. As cinco versões de uma carta são um só item.
static func ids_consulta() -> Array[String]:
	var identidades := {}
	for banco: Dictionary in [itens(), Items.DB, Contexto.itens()]:
		for chave: String in banco:
			if not chave.begins_with("_"):
				identidades[chave.get_slice("@", 0)] = true
	var ids: Array[String] = []
	ids.assign(identidades.keys())
	ids.sort()
	return ids

## A consulta também apresenta objetos exclusivos de outras escolas, com o texto da escola
## de origem. O inventário e as missões continuam usando a identidade da campanha atual.
static func info_consulta(id: String) -> Dictionary:
	var registro := info(id)
	if not registro.is_empty():
		return registro
	for chave: String in Contexto.itens():
		if chave.begins_with(id + "@"):
			var h := Contexto.item(id, chave.get_slice("@", 1))
			return {"id": id, "nome": h.nome, "desc": h.desc, "categoria": "historia"}
	return {}

## Item do catalogo ou, se nao for, os itens antigos da demo e os de historia.
static func info(id: String) -> Dictionary:
	var it := item(id)
	if not it.is_empty():
		return it
	if Items.DB.has(id):
		var d: Dictionary = Items.DB[id]
		return {"id": id, "nome": d.nome, "desc": d.get("desc", ""), "categoria": ITENS_ANTIGOS.get(id, "historia"), "icone_antigo": d.get("icone", id)}
	var h := Contexto.item(id)
	if not h.is_empty():
		return {"id": id, "nome": h.get("nome", id), "desc": h.get("desc", ""), "categoria": "historia"}
	return {}

static func nome(id: String) -> String:
	return String(info(id).get("nome", id))

static func categoria(id: String) -> String:
	return String(info(id).get("categoria", ""))

## true se o item e guardado por quantidade (pilha); false se cada unidade e uma peca.
static func empilha(id: String) -> bool:
	var cat := categoria(id)
	if cat == "":
		return true
	return regras().get("categorias", {}).get(cat, {}).get("guarda", "pilha") == "pilha"

static func por_categoria(cat: String) -> Array:
	var out: Array = []
	for id in itens():
		if itens()[id].categoria == cat:
			out.append(itens()[id])
	return out

## Os slots onde a peca entra ("acessorio" -> os dois de acessorio).
static func slots_do_item(it: Dictionary) -> Array:
	return slots_que_aceitam(String(it.get("slot", "")))

## Slots que a peca ocupa alem do proprio (arma de duas maos tira a mao secundaria; o
## chapeu inteiro pode tapar o rosto).
static func ocupa_extra(it: Dictionary) -> Array:
	var out: Array = []
	for s in it.get("ocupa", []):
		if s != it.get("slot", ""):
			out.append(s)
	if it.get("slot", "") == "arma" and int(tipo_arma(it.get("tipo", "")).get("maos", 1)) >= 2 and not "mao_secundaria" in out \
			and not _secundaria_com_duas_maos(classes_do_item(it)):
		out.append("mao_secundaria")
	return out

## true se a classe tem uma mao secundaria que convive com arma de duas maos (a aljava
## com o arco, o polvarinho com o bacamarte e o rifle): a arma nao tapa a mao secundaria.
static func _secundaria_com_duas_maos(classes: Array) -> bool:
	var tipos: Dictionary = regras().get("tipos_secundaria", {})
	for t in tipos:
		var d = tipos[t]
		if typeof(d) != TYPE_DICTIONARY or not d.get("com_duas_maos", false):
			continue
		for c in d.get("classes", []):
			if c in classes:
				return true
	return false

## Classes que podem usar a peca (vazio = todas): do item, do tipo de arma ou do peso.
static func classes_do_item(it: Dictionary) -> Array:
	var c: Array = it.get("classes", [])
	if not c.is_empty():
		return c
	if it.get("slot", "") == "arma":
		return tipo_arma(it.get("tipo", "")).get("classes", [])
	if it.get("slot", "") == "mao_secundaria":
		return tipo_secundaria(it.get("tipo", "")).get("classes", [])
	if it.has("peso"):
		return peso(it.peso).get("classes", [])
	return []

# --- conjuntos ----------------------------------------------------------------------------
static func conjuntos() -> Dictionary:
	_carregar()
	return _conjuntos

static func conjunto(id: String) -> Dictionary:
	return conjuntos().get(id, {})

# --- drops --------------------------------------------------------------------------------
## Tabela de drop (data/catalogo/loot.json, "tabelas"): lista de entradas
## {"id", "chance", "min", "max"} ou {"grupo": [...ids], "chance"}.
static func tabela_loot(id: String) -> Array:
	_carregar()
	return _loot.get(id, [])

static func tabelas_loot() -> Dictionary:
	_carregar()
	return _loot

## Ids dos equipamentos que passam no filtro de uma entrada de drop:
## {"nivel_min", "nivel_max", "raridade": [ids], "slot": "chapeu" (ou lista), "conjunto",
##  "classe": "jogador" (so os que a classe `classe_jogador` usa) ou o id de uma classe}.
static func equipamentos_do_filtro(f: Dictionary, classe_jogador := "") -> Array:
	var out: Array = []
	var slots_ok = f.get("slot", [])
	if typeof(slots_ok) == TYPE_STRING:
		slots_ok = [slots_ok]
	var classe := String(f.get("classe", ""))
	if classe == "jogador":
		classe = classe_jogador
	for id in itens():
		var it: Dictionary = itens()[id]
		if it.categoria != "equipamento" or it.get("nao_cai", false):
			continue
		var nv := int(it.get("nivel", 1))
		if nv < int(f.get("nivel_min", 1)) or nv > int(f.get("nivel_max", 999)):
			continue
		if f.has("raridade") and not String(it.get("raridade", "comum")) in f.raridade:
			continue
		if not slots_ok.is_empty() and not String(it.get("slot", "")) in slots_ok:
			continue
		if f.has("conjunto") and String(it.get("conjunto", "")) != String(f.conjunto):
			continue
		if classe != "":
			var cls := classes_do_item(it)
			if not cls.is_empty() and not classe in cls:
				continue
		out.append(id)
	out.sort()
	return out

# --- cordeis --------------------------------------------------------------------------------
static func niveis_cordel() -> Array:
	return regras().get("cordeis", {}).get("niveis", [])

static func nivel_cordel(indice: int) -> Dictionary:
	var n := niveis_cordel()
	return n[clampi(indice, 0, n.size() - 1)] if not n.is_empty() else {"nome": "", "mult": 1.0}

## Status de um cordel no nivel dele (o cadastro e o do Folheto de Feira; o nivel multiplica).
static func status_cordel(id: String) -> Dictionary:
	var it := item(id)
	var mult := float(nivel_cordel(int(it.get("nivel_cordel", 0))).get("mult", 1.0))
	var out := {}
	var st: Dictionary = it.get("status", {})
	for k in st:
		out[k] = float(st[k]) * mult
	return out

## O mesmo cordel no nivel acima (id do cadastro em "proximo") ou "".
static func cordel_acima(id: String) -> String:
	return String(item(id).get("proximo", ""))

# --- validacao --------------------------------------------------------------------------------
## Aviso (nao erro) quando o ataque ou os atributos da peca passam de 25% acima do
## orcamento de regras.json para o nivel e a raridade dela.
static func _conferir_orcamento(it: Dictionary, onde: String) -> void:
	var orc: Dictionary = regras().get("orcamento", {})
	var nivel := int(it.get("nivel", 1))
	var mult := float(raridade(String(it.get("raridade", "comum"))).get("orcamento", 1.0))
	var folga := 1.25
	var st: Dictionary = it.get("status", {})
	if it.get("slot", "") == "arma":
		var a: Dictionary = orc.get("ataque_arma", {})
		# o ataque do nivel vale para a comum; raridades acima podem passar dele
		var teto := (float(a.get("base", 8)) + float(a.get("por_nivel", 2.2)) * nivel) * maxf(1.0, mult)
		if int(tipo_arma(it.get("tipo", "")).get("maos", 1)) >= 2:
			teto *= float(a.get("duas_maos", 1.35))
		for k in ["ataque", "ataque_lume"]:
			if float(st.get(k, 0)) > teto * folga:
				_avisos.append("%s: %s %d passa do orcamento (%d)" % [onde, k, int(st[k]), int(teto)])
	var at: Dictionary = orc.get("atributos", {})
	var soma := 0.0
	for k in ["for", "agi", "vit", "int", "des", "sor"]:
		soma += maxf(0.0, float(st.get(k, 0)))
	var teto_at := (float(at.get("base", 1)) + float(at.get("por_nivel", 0.125)) * nivel) * mult
	if it.get("slot", "") in ["arma", "traje"]:
		teto_at *= 1.5
	if soma > ceilf(teto_at * folga) + 1.0:
		_avisos.append("%s: %d pontos de atributo passam do orcamento (%d)" % [onde, int(soma), int(ceilf(teto_at))])

static func _validar() -> void:
	var slots_ok: Array = []
	for s in slots():
		slots_ok.append(s.get("aceita", s.id))
		slots_ok.append(s.id)
	for id in _itens:
		var it: Dictionary = _itens[id]
		var onde: String = "%s (%s)" % [id, it.get("_arquivo", "")]
		if String(it.get("nome", "")) == "":
			_erros.append(onde + ": sem nome")
		if String(it.get("desc", "")).strip_edges().is_empty():
			_erros.append(onde + ": sem descrição para o inventário")
		if not regras().get("categorias", {}).has(it.categoria):
			_erros.append(onde + ": categoria desconhecida " + str(it.categoria))
		for grupo in ["status", "status_por_refino"]:
			for k in it.get(grupo, {}):
				if not chave_valida(k):
					_erros.append(onde + ": chave de status desconhecida " + k)
		for e in it.get("efeitos", []):
			if not efeito_valido(String(e.get("tipo", ""))):
				_erros.append(onde + ": efeito desconhecido " + str(e.get("tipo", "")))
			for k in e.get("status", {}):
				if not chave_valida(k):
					_erros.append(onde + ": chave de status desconhecida no efeito " + k)
		match it.categoria:
			"equipamento":
				if not it.get("slot", "") in slots_ok:
					_erros.append(onde + ": slot desconhecido " + str(it.get("slot", "")))
				if it.get("slot", "") == "arma" and tipo_arma(it.get("tipo", "")).is_empty():
					_erros.append(onde + ": tipo de arma desconhecido " + str(it.get("tipo", "")))
				if it.get("slot", "") == "mao_secundaria" and tipo_secundaria(it.get("tipo", "")).is_empty():
					_erros.append(onde + ": tipo de mao secundaria desconhecido " + str(it.get("tipo", "")))
				if it.has("peso") and peso(it.peso).is_empty():
					_erros.append(onde + ": peso desconhecido " + str(it.peso))
				if raridade(it.get("raridade", "")).get("id", "") != it.get("raridade", "comum"):
					_erros.append(onde + ": raridade desconhecida " + str(it.get("raridade", "")))
				if int(it.get("encaixes", 0)) > int(raridade(it.get("raridade", "comum")).get("encaixes_max", 1)):
					_erros.append(onde + ": encaixes acima do maximo da raridade")
				if it.has("conjunto") and String(it.conjunto) != "" and not _conjuntos.has(it.conjunto):
					_erros.append(onde + ": conjunto inexistente " + str(it.conjunto))
				for s in it.get("ocupa", []):
					if slot(s).is_empty():
						_erros.append(onde + ": ocupa slot inexistente " + str(s))
				if int(it.get("nivel", 1)) < 1:
					_erros.append(onde + ": nivel invalido")
				_conferir_orcamento(it, onde)
			"cordel":
				for s in it.get("encaixa_em", []):
					if not s in slots_ok:
						_erros.append(onde + ": encaixa_em slot desconhecido " + str(s))
				var acima := String(it.get("proximo", ""))
				if acima != "" and not _itens.has(acima):
					_erros.append(onde + ": proximo inexistente " + acima)
			"consumivel":
				var uso: Dictionary = it.get("uso", {})
				if uso.is_empty():
					_erros.append(onde + ": consumivel sem 'uso'")
				for k in uso.get("status", {}):
					if not chave_valida(k):
						_erros.append(onde + ": chave de status desconhecida no uso " + k)
	for cid in _conjuntos:
		var c: Dictionary = _conjuntos[cid]
		var pecas: Array = c.get("pecas", [])
		if pecas.size() < 2:
			_erros.append("conjunto %s: menos de 2 pecas" % cid)
		for p in pecas:
			if not _itens.has(p):
				_erros.append("conjunto %s: peca inexistente %s" % [cid, p])
			elif _itens[p].get("conjunto", "") != cid:
				_erros.append("conjunto %s: a peca %s nao diz 'conjunto': '%s'" % [cid, p, cid])
		for b in c.get("bonus", []):
			if int(b.get("pecas", 0)) < 2 or int(b.get("pecas", 0)) > pecas.size():
				_erros.append("conjunto %s: bonus com numero de pecas invalido" % cid)
			for k in b.get("status", {}):
				if not chave_valida(k):
					_erros.append("conjunto %s: chave de status desconhecida %s" % [cid, k])
			for e in b.get("efeitos", []):
				if not efeito_valido(String(e.get("tipo", ""))):
					_erros.append("conjunto %s: efeito desconhecido %s" % [cid, e.get("tipo", "")])
	for t in _loot:
		for e in _loot[t]:
			if e.has("equipamento"):
				if typeof(e.equipamento) != TYPE_DICTIONARY:
					_erros.append("loot %s: filtro de equipamento invalido" % t)
				continue
			var ids: Array = e.get("grupo", [e.get("id", "")])
			for i in ids:
				if not _itens.has(i) and not Items.DB.has(i):
					_erros.append("loot %s: item inexistente %s" % [t, i])
