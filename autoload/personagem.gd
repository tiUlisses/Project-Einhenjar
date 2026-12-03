extends Node
## PERSONAGEM: a ficha do jogador local. Identidade, classe, origem, nivel, XP,
## atributos (estilo Ragnarok) e arvore de habilidades.
##
## O WorldState guarda o MUNDO do jogador (quests, escolhas, reputacao). A ficha
## e da PESSOA: no coop o visitante leva a propria ficha para o mundo do anfitriao,
## ganha XP nela e evolui sem mexer no mundo de ninguem (ver docs/rede.md).
## E dado puro (Dictionary serializavel), sem referencia a nos da cena.
##
## Regras e numeros: data/progressao.json, data/habilidades_comuns.json,
## data/classe_<id>.json e data/origens.json. As contas do status (vida, defesa, poder,
## classificacoes dos itens) ficam em Status (data/status.json); o equipamento e a bolsa,
## no Inventario (data/catalogo/).
## Design: docs/design/personagem-e-progressao.md e docs/design/status-e-equipamentos.md
## (tudo proposta).
##
## Vertentes: o tipo de arvore que o jogador monta dentro da classe (data/classe_<id>.json,
## "vertentes"), com talentos (pontos de talento, 1 por nivel a partir do 5), uma maestria
## e as supremas (tecla Z, nivel 20).

signal mudou                                    ## qualquer mudanca na ficha
signal xp_ganho(quantidade: int, motivo: String)
signal nivel_subiu(nivel: int, pontos_atributo: int, pontos_habilidade: int)
signal habilidade_liberada(id: String)          ## o nivel novo abriu uma habilidade na arvore

const SAVE_PATH := "user://personagem.json"
const VERSION := 1
const ATRIBUTOS := ["for", "agi", "vit", "int", "des", "sor"]
const ORDEM_CLASSES := ["espadachim", "mago", "arqueiro", "acolito", "atirador", "capoeirista"]
const TIPOS_ATIVOS := ["ativa"]
## Tipos que vivem na arvore da vertente e gastam ponto de talento.
const TIPOS_TALENTO := ["talento", "suprema"]
## Chaves que uma passiva pode somar aos atributos derivados (ver derivados()).
const MODIFICADORES := ["critico", "recarga_arma", "faixa", "alivio", "reforco_bonus", "reforco_atravessa"]

var prog: Dictionary = {}
var comuns: Array = []
var classes: Dictionary = {}       ## id -> dados da classe (data/classe_<id>.json)
var origens_db: Dictionary = {}    ## data/origens.json
var data: Dictionary = {}

var _hab: Dictionary = {}          ## id -> {"def", "classe", "etapa", "linha", "final"} (vertente: etapa "vertente", linha = id da vertente)
var _erros: Array[String] = []
## F9 e os testes passam por cima do teto de nivel da fase (e do teto de refino da fase).
var liberar_teto := false
var _ajustes: Dictionary = {}      ## cache: id da habilidade -> chave -> {"mult", "soma"} dos talentos
var _ajustes_sujo := true

func _ready() -> void:
	_carregar_dados()
	reset()
	Events.actor_died.connect(_on_actor_died)
	mudou.connect(_salvar_depois)
	mudou.connect(_sujar_ajustes)

var _salvar_pendente := false

func _sujar_ajustes() -> void:
	_ajustes_sujo = true

func tem_gravacao_pendente() -> bool:
	return _salvar_pendente

## Toda mudanca numa ficha ja criada vai para o save (uma vez por quadro).
func _salvar_depois() -> void:
	if not data.get("criado", false) or _salvar_pendente:
		return
	_salvar_pendente = true
	(func():
		_salvar_pendente = false
		save()).call_deferred()

# --- dados --------------------------------------------------------------------------
func _ler_json(caminho: String) -> Variant:
	if not FileAccess.file_exists(caminho):
		return null
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if parsed == null:
		_erros.append("JSON invalido: " + caminho)
	return parsed

func _carregar_dados() -> void:
	_erros.clear()
	prog = _ler_json("res://data/progressao.json")
	if typeof(prog) != TYPE_DICTIONARY:
		prog = {}
		_erros.append("data/progressao.json ausente")
	var c = _ler_json("res://data/habilidades_comuns.json")
	comuns = c.get("habilidades", []) if typeof(c) == TYPE_DICTIONARY else []
	classes.clear()
	for id in ORDEM_CLASSES:
		var d = _ler_json("res://data/classe_%s.json" % id)
		if typeof(d) == TYPE_DICTIONARY:
			classes[id] = d
	var o = _ler_json("res://data/origens.json")
	origens_db = o if typeof(o) == TYPE_DICTIONARY else {"origens": [], "casas": [], "faccoes": {}}
	_indexar()
	for e in _erros:
		push_warning("Personagem: " + e)

func _indexar() -> void:
	_hab.clear()
	for h in comuns:
		_registrar(h, "", "comum", "", "")
	for cid in classes:
		var cl: Dictionary = classes[cid]
		for h in cl.get("habilidades", []):
			_registrar(h, cid, "base", "", "")
		for ln in cl.get("linhas", []):
			for h in ln.get("habilidades", []):
				_registrar(h, cid, "linha", ln.id, "")
			for fi in ln.get("finais", []):
				for h in fi.get("habilidades", []):
					_registrar(h, cid, "final", ln.id, fi.id)
		for vt in cl.get("vertentes", []):
			for h in vt.get("talentos", []):
				_registrar(h, cid, "vertente", vt.id, "")
			for h in vt.get("supremas", []):
				_registrar(h, cid, "vertente", vt.id, "")
			var m: Dictionary = vt.get("maestria", {})
			if not m.is_empty() and not String(m.get("efeito", "")) in Status.EFEITOS_MAESTRIA:
				_erros.append("%s/%s: efeito de maestria desconhecido %s" % [cid, vt.id, m.get("efeito", "")])
	for id in _hab:
		var d: Dictionary = _hab[id].def
		if d.get("graus", []).size() != int(d.get("grau_max", 1)):
			_erros.append("%s: graus (%d) diferente de grau_max (%d)" % [id, d.get("graus", []).size(), int(d.get("grau_max", 1))])
		for r in d.get("requisitos", []):
			if not _hab.has(r.get("id", "")):
				_erros.append("%s: requisito inexistente %s" % [id, r.get("id", "")])
	for cid in classes:
		var s: Dictionary = classes[cid].get("sugestao", {})
		var soma := 0
		for a in ATRIBUTOS:
			soma += int(s.get(a, 1)) - 1
		if soma != pontos_criacao():
			_erros.append("%s: sugestao de atributos soma %d, devia ser %d" % [cid, soma, pontos_criacao()])

func _registrar(h: Dictionary, classe: String, etapa: String, linha: String, final_id: String) -> void:
	var id: String = h.get("id", "")
	if id == "":
		_erros.append("habilidade sem id em " + classe)
		return
	if _hab.has(id):
		_erros.append("id de habilidade repetido: " + id)
		return
	_hab[id] = {"def": h, "classe": classe, "etapa": etapa, "linha": linha, "final": final_id}

## Problemas encontrados nos arquivos de dados (vazio = tudo certo).
func erros_de_dados() -> Array[String]:
	return _erros.duplicate()

# --- ficha ---------------------------------------------------------------------------
func reset() -> void:
	data = nova_ficha("atirador")

func nova_ficha(classe_id: String) -> Dictionary:
	var cl: Dictionary = classes.get(classe_id, {})
	var sug := {}
	for a in ATRIBUTOS:
		sug[a] = int(cl.get("sugestao", {}).get(a, 1))
	var f := {
		"versao": VERSION,
		"criado": false,
		"nome": "",
		"tratamento": cl.get("tratamento_inicial", "ele"),
		"classe": classe_id,
		"linha": "",
		"final": "",
		"origem": "",
		"casa_de_fora": "",
		"cosmetico_origem": "",
		"nivel": 1,
		"xp": 0,
		"atributos": sug.duplicate(),
		"atributos_criacao": sug.duplicate(),
		"pontos_atributo": 0,
		"habilidades": {},
		"pontos_habilidade": 0,
		"barra": {},
		"vertente": "",
		"pontos_talento": 0,
		"bolsa": [],
		"equipado": {},
		"proximo_uid": 1,
		"barra_itens": {},
		"inicial_recebido": false,
	}
	for s in Catalogo.regras().get("barra_itens", {}).get("slots", []):
		f.barra_itens[s.acao] = ""
	for slot in barra_slots():
		f.barra[slot.acao] = ""
	for id in _hab:
		var info: Dictionary = _hab[id]
		if info.def.get("inicial", false) and info.def.get("implementada", false) and (info.etapa == "comum" or (info.etapa == "base" and info.classe == classe_id)):
			f.habilidades[id] = 1
	f.barra["esquiva"] = "esquiva"
	# Cada técnica inicial executável ocupa o próximo atalho livre.
	for h in cl.get("habilidades", []):
		if h.get("inicial", false) and h.get("implementada", false) and h.get("tipo", "") in TIPOS_ATIVOS:
			for acao in ["hab_1", "hab_2", "hab_3"]:
				if f.barra[acao] == "":
					f.barra[acao] = h.id
					break
	return f

## Cria o personagem a partir da tela de criacao. Devolve "" ou a mensagem de erro.
## ficha = {"nome", "tratamento", "classe", "origem", "casa_de_fora", "atributos"}
func criar(ficha: Dictionary) -> String:
	var erro := validar_criacao(ficha)
	if erro != "":
		return erro
	data = nova_ficha(ficha.classe)
	data.nome = String(ficha.nome).strip_edges()
	data.tratamento = ficha.tratamento
	data.origem = ficha.origem
	data.casa_de_fora = ficha.get("casa_de_fora", "") if ficha.origem == "de_fora" else ""
	data.cosmetico_origem = origem(ficha.origem).get("cosmetico", {}).get("nome", "")
	for a in ATRIBUTOS:
		data.atributos[a] = int(ficha.atributos[a])
	data.atributos_criacao = data.atributos.duplicate()
	data.criado = true
	mudou.emit()
	return ""

func validar_criacao(ficha: Dictionary) -> String:
	var e := nome_valido(String(ficha.get("nome", "")))
	if e != "":
		return e
	if not ficha.get("tratamento", "") in ["ele", "ela"]:
		return "Escolha o tratamento: ele ou ela."
	var cl: Dictionary = classes.get(ficha.get("classe", ""), {})
	if cl.is_empty():
		return "Escolha uma classe."
	if not cl.get("jogavel", false):
		return "%s ainda não é jogável no protótipo." % cl.get("nome", "")
	var o := origem(ficha.get("origem", ""))
	if o.is_empty():
		return "Escolha uma origem."
	if o.get("escolhe_casa", false) and casa(ficha.get("casa_de_fora", "")).is_empty():
		return "Escolha a Casa do pai ou da mãe."
	var at: Dictionary = ficha.get("atributos", {})
	var gastos := 0
	for a in ATRIBUTOS:
		var v := int(at.get(a, 0))
		if v < int(prog.criacao.minimo) or v > int(prog.criacao.maximo):
			return "Cada atributo vai de %d a %d na criação." % [int(prog.criacao.minimo), int(prog.criacao.maximo)]
		gastos += v - int(prog.criacao.minimo)
	if gastos != pontos_criacao():
		return "Distribua todos os %d pontos de atributo (faltam %d)." % [pontos_criacao(), pontos_criacao() - gastos]
	return ""

## Nome do protagonista: 2 a 20 letras, sem os sobrenomes das 7 Casas
## (docs/lore/protagonista-e-origens.md, secao 6).
func nome_valido(nome: String) -> String:
	var n := nome.strip_edges()
	if n.length() < 2:
		return "Dê um nome com pelo menos 2 letras."
	if n.length() > 20:
		return "Use no máximo 20 letras no nome."
	var re := RegEx.new()
	re.compile("^[\\p{L}][\\p{L}' -]*[\\p{L}]$")
	if re.search(n) == null:
		return "Use só letras, espaço, hífen e apóstrofo (começando e terminando com letra)."
	var letras := RegEx.new()
	letras.compile("\\p{L}")
	if letras.search_all(n).size() < 2:
		return "Dê um nome com pelo menos 2 letras."
	var palavras := n.to_lower().replace("-", " ").replace("'", " ").split(" ", false)
	for c in origens_db.get("casas", []):
		if String(c.nome).to_lower() in palavras:
			return "O sobrenome %s é de uma das 7 Casas e fica reservado." % c.nome
	return ""

# --- consultas de dados -----------------------------------------------------------
func classe(id: String) -> Dictionary:
	return classes.get(id, {})

func classe_atual() -> Dictionary:
	return classes.get(data.get("classe", ""), {})

func lista_classes() -> Array:
	var out: Array = []
	for id in ORDEM_CLASSES:
		if classes.has(id):
			out.append(classes[id])
	return out

func origens() -> Array:
	return origens_db.get("origens", [])

func origem(id: String) -> Dictionary:
	for o in origens():
		if o.id == id:
			return o
	return {}

func casa(id: String) -> Dictionary:
	for c in origens_db.get("casas", []):
		if c.id == id:
			return c
	return {}

func nome_faccao(id: String) -> String:
	return origens_db.get("faccoes", {}).get(id, id)

func atributo_info(id: String) -> Dictionary:
	for a in prog.get("atributos", []):
		if a.id == id:
			return a
	return {}

func pontos_criacao() -> int:
	return int(prog.get("criacao", {}).get("pontos", 24))

func nivel_maximo() -> int:
	return int(prog.get("nivel_maximo", 99))

## Ate onde a historia desta fase leva (20 na fase 1). F9 e os testes passam por cima.
func teto_da_fase() -> int:
	return mini(nivel_maximo(), int(prog.get("teto_da_fase", {}).get("nivel", nivel_maximo())))

## Nivel ate onde a XP leva agora.
func nivel_teto() -> int:
	return nivel_maximo() if liberar_teto else teto_da_fase()

func nivel_da_etapa(etapa: String) -> int:
	for e in prog.get("etapas", []):
		if e.id == etapa:
			return int(e.nivel)
	return 1

# --- nivel e XP ---------------------------------------------------------------------
func xp_para_proximo(nivel := -1) -> int:
	var n := int(data.nivel) if nivel < 0 else nivel
	if n >= nivel_maximo():
		return 0
	return int(prog.xp.a) * n * n + int(prog.xp.b) * n

func pontos_atributo_no_nivel(nivel: int) -> int:
	var p: Dictionary = prog.pontos_atributo_por_nivel
	return int(p.base) + nivel / int(p.a_cada)

func pontos_atributo_ganhos_ate(nivel: int) -> int:
	var t := 0
	for n in range(2, nivel + 1):
		t += pontos_atributo_no_nivel(n)
	return t

func xp_do_inimigo(tipo: String) -> int:
	return int(prog.get("xp_inimigos", {}).get(tipo, 0))

func ganhar_xp(quantidade: int, motivo := "") -> void:
	if quantidade <= 0 or int(data.nivel) >= nivel_teto():
		return
	data.xp = int(data.xp) + quantidade
	xp_ganho.emit(quantidade, motivo)
	while int(data.nivel) < nivel_teto() and int(data.xp) >= xp_para_proximo():
		data.xp = int(data.xp) - xp_para_proximo()
		_subir_nivel()
	if int(data.nivel) >= nivel_teto():
		data.xp = 0
	mudou.emit()

func _subir_nivel() -> void:
	data.nivel = int(data.nivel) + 1
	var pa := pontos_atributo_no_nivel(data.nivel)
	var ph := int(prog.get("pontos_habilidade_por_nivel", 1))
	data.pontos_atributo = int(data.pontos_atributo) + pa
	data.pontos_habilidade = int(data.pontos_habilidade) + ph
	data.pontos_talento = int(data.get("pontos_talento", 0)) + pontos_talento_no_nivel(data.nivel)
	_preencher_slots_vazios()
	nivel_subiu.emit(data.nivel, pa, ph)
	for id in liberadas_no_nivel(data.nivel):
		habilidade_liberada.emit(id)

## Habilidades da arvore atual que abrem exatamente neste nivel e ja tem codigo.
func liberadas_no_nivel(nivel: int) -> Array:
	var out: Array = []
	for id in _hab:
		var info: Dictionary = _hab[id]
		if int(info.def.get("nivel", 1)) == nivel and _etapa_aberta(info) and info.def.get("implementada", false) and grau(id) == 0 and requisitos_ok(id):
			out.append(id)
	return out

## XP por inimigo derrotado no mundo (cada jogador presente ganha o seu; aqui, o local).
func _on_actor_died(actor: Node, killer: Node) -> void:
	if actor == null or not ("team" in actor) or actor.team != Combat.TEAM_INIMIGO:
		return
	if killer == null:
		return  # removido pelo roteiro (ex.: Devedores que sobram quando o chefe cai), nao derrotado
	var xp = actor.get("xp_valor")
	if xp != null and int(xp) > 0:
		ganhar_xp(int(xp), actor.get("display_name") if actor.get("display_name") else "")

# --- atributos ------------------------------------------------------------------------
func custo_subir(valor: int) -> int:
	var c: Dictionary = prog.custo_atributo
	return int(c.base) + (valor - 1) / int(c.a_cada)

func custo_ate(de: int, ate: int) -> int:
	var t := 0
	for v in range(de, ate):
		t += custo_subir(v)
	return t

func teto_atributo() -> int:
	return int(prog.get("teto_atributo", 99))

func atributo(id: String) -> int:
	return int(data.atributos.get(id, 1))

## Aplica uma distribuicao nova (cada valor >= o atual). Devolve "" ou o erro.
func aplicar_atributos(novos: Dictionary) -> String:
	var custo := 0
	for a in ATRIBUTOS:
		var atual := atributo(a)
		var v := int(novos.get(a, atual))
		if v < atual:
			return "Não dá para tirar pontos já aplicados."
		if v > teto_atributo():
			return "O teto de cada atributo é %d." % teto_atributo()
		custo += custo_ate(atual, v)
	if custo > int(data.pontos_atributo):
		return "Pontos insuficientes."
	for a in ATRIBUTOS:
		data.atributos[a] = int(novos.get(a, atributo(a)))
	data.pontos_atributo = int(data.pontos_atributo) - custo
	mudou.emit()
	return ""

## Devolve todos os pontos ganhos por nivel (na demo e de graca).
func redistribuir_atributos() -> void:
	data.atributos = data.atributos_criacao.duplicate()
	data.pontos_atributo = pontos_atributo_ganhos_ate(int(data.nivel))
	mudou.emit()

# --- habilidades --------------------------------------------------------------------
func habilidade(id: String) -> Dictionary:
	return _hab.get(id, {}).get("def", {})

func info_habilidade(id: String) -> Dictionary:
	return _hab.get(id, {})

func grau(id: String) -> int:
	return int(data.habilidades.get(id, 0))

func grau_max(id: String) -> int:
	return int(habilidade(id).get("grau_max", 1))

## Parametro numerico do grau atual (ou do grau 1 se ainda nao aprendeu).
func param(id: String, chave: String, padrao = null) -> Variant:
	var graus: Array = habilidade(id).get("graus", [])
	if graus.is_empty():
		return padrao
	var g := clampi(grau(id), 1, graus.size())
	var v = graus[g - 1].get(chave, padrao)
	if typeof(v) in [TYPE_INT, TYPE_FLOAT]:
		var aj: Dictionary = ajustes_de_talento().get(id, {}).get(chave, {})
		if not aj.is_empty():
			var novo := float(v) * (1.0 + float(aj.get("mult", 0.0))) + float(aj.get("soma", 0.0))
			return int(round(novo)) if typeof(v) == TYPE_INT else novo
	return v

## Ajustes dos talentos aprendidos nas habilidades: {id: {chave: {"mult", "soma"}}}.
## No grau do talento: "ajustes": [{"hab": "vela_de_novena", "chave": "dano", "mult": 0.15}].
func ajustes_de_talento() -> Dictionary:
	if not _ajustes_sujo:
		return _ajustes
	_ajustes = {}
	_ajustes_sujo = false
	for tid in data.get("habilidades", {}):
		if grau(tid) <= 0 or not habilidade(tid).get("tipo", "") in TIPOS_TALENTO or not _etapa_aberta(info_habilidade(tid)):
			continue
		var graus: Array = habilidade(tid).get("graus", [])
		if graus.is_empty():
			continue
		for a in graus[clampi(grau(tid), 1, graus.size()) - 1].get("ajustes", []):
			var h := String(a.get("hab", ""))
			var c := String(a.get("chave", ""))
			if h == "" or c == "":
				continue
			if not _ajustes.has(h):
				_ajustes[h] = {}
			var atual: Dictionary = _ajustes[h].get(c, {"mult": 0.0, "soma": 0.0})
			atual.mult = float(atual.mult) + float(a.get("mult", 0.0))
			atual.soma = float(atual.soma) + float(a.get("soma", 0.0))
			_ajustes[h][c] = atual
	return _ajustes

func _etapa_aberta(info: Dictionary) -> bool:
	match info.etapa:
		"comum":
			return true
		"base":
			return info.classe == data.classe
		"linha":
			return info.classe == data.classe and info.linha == data.linha
		"final":
			return info.classe == data.classe and info.final == data.final
		"vertente":
			return info.classe == data.classe and info.linha == data.get("vertente", "")
	return false

func requisitos_ok(id: String) -> bool:
	for r in habilidade(id).get("requisitos", []):
		if grau(r.id) < int(r.get("grau", 1)):
			return false
	var info := info_habilidade(id)
	if info.get("etapa", "") == "vertente" and pontos_gastos_na_vertente(info.linha) < int(habilidade(id).get("requer_pontos", 0)):
		return false
	return true

## Estado na arvore:
##   "maxima"     aprendida no grau maximo
##   "aprendida"  aprendida, pode subir de grau
##   "disponivel" pode aprender agora (com 1 ponto)
##   "nivel"      falta nivel
##   "requisito"  falta outra habilidade
##   "etapa"      linha, especializacao ou vertente ainda nao escolhida (ou de outra classe)
##   "em_breve"   desenhada, mas sem codigo no prototipo
func estado(id: String) -> String:
	var info := info_habilidade(id)
	if info.is_empty():
		return "inexistente"
	var d: Dictionary = info.def
	var g := grau(id)
	if g >= int(d.get("grau_max", 1)):
		return "maxima"
	if g > 0:
		return "aprendida"
	if not _etapa_aberta(info):
		return "etapa"
	if int(data.nivel) < int(d.get("nivel", 1)):
		return "nivel"
	if not requisitos_ok(id):
		return "requisito"
	if not d.get("implementada", false):
		return "em_breve"
	return "disponivel"

## Talentos e supremas gastam ponto de talento; o resto, ponto de habilidade.
func usa_ponto_de_talento(id: String) -> bool:
	return info_habilidade(id).get("etapa", "") == "vertente"

func pontos_livres_para(id: String) -> int:
	return int(data.get("pontos_talento", 0)) if usa_ponto_de_talento(id) else int(data.pontos_habilidade)

func pode_aprender(id: String) -> bool:
	if pontos_livres_para(id) < 1:
		return false
	var e := estado(id)
	if e == "disponivel":
		return true
	return e == "aprendida" and habilidade(id).get("implementada", false)

## Gasta 1 ponto: aprende (grau 1) ou aprimora (grau +1).
func aprender(id: String) -> bool:
	if not pode_aprender(id):
		return false
	data.habilidades[id] = grau(id) + 1
	if usa_ponto_de_talento(id):
		data.pontos_talento = int(data.pontos_talento) - 1
	else:
		data.pontos_habilidade = int(data.pontos_habilidade) - 1
	if grau(id) == 1 and slot_de(id) == "":
		_equipar_automatico(id)
	mudou.emit()
	return true

## Devolve os pontos de habilidade (na demo e de graca). As iniciais ficam.
func redistribuir_habilidades() -> void:
	var devolver := 0
	for id in data.habilidades.keys():
		if usa_ponto_de_talento(id):
			continue  # talentos tem o proprio redistribuir
		var inicial: bool = habilidade(id).get("inicial", false)
		var g := grau(id)
		devolver += g - (1 if inicial else 0)
		if inicial:
			data.habilidades[id] = 1
		else:
			data.habilidades.erase(id)
	data.pontos_habilidade = int(data.pontos_habilidade) + devolver
	for slot in data.barra:
		if data.barra[slot] != "" and grau(data.barra[slot]) <= 0:
			data.barra[slot] = ""
	if data.barra.get("esquiva", "") == "":
		data.barra["esquiva"] = "esquiva"
	mudou.emit()

## Ids da arvore da classe atual, na ordem: comuns, base, linhas (e finais).
func arvore_ids() -> Array:
	var out: Array = []
	for h in comuns:
		out.append(h.id)
	var cl := classe_atual()
	for h in cl.get("habilidades", []):
		out.append(h.id)
	for ln in cl.get("linhas", []):
		for h in ln.get("habilidades", []):
			out.append(h.id)
		for fi in ln.get("finais", []):
			for h in fi.get("habilidades", []):
				out.append(h.id)
	for vt in cl.get("vertentes", []):
		for h in vt.get("talentos", []) + vt.get("supremas", []):
			out.append(h.id)
	return out

# --- linha e especializacao -------------------------------------------------------
## No jogo completo a linha vem da jornada de classe (docs/lore/jornadas-de-classe.md).
## No prototipo a arvore deixa escolher direto, para testar.
func linha_atual() -> Dictionary:
	for ln in classe_atual().get("linhas", []):
		if ln.id == data.linha:
			return ln
	return {}

func final_atual() -> Dictionary:
	for fi in linha_atual().get("finais", []):
		if fi.id == data.final:
			return fi
	return {}

func pode_escolher_linha(id: String) -> bool:
	if data.linha != "" or int(data.nivel) < nivel_da_etapa("linha"):
		return false
	for ln in classe_atual().get("linhas", []):
		if ln.id == id:
			return true
	return false

func escolher_linha(id: String) -> bool:
	if not pode_escolher_linha(id):
		return false
	data.linha = id
	mudou.emit()
	return true

func pode_escolher_final(id: String) -> bool:
	if data.linha == "" or data.final != "" or int(data.nivel) < nivel_da_etapa("final"):
		return false
	for fi in linha_atual().get("finais", []):
		if fi.id == id:
			return true
	return false

func escolher_final(id: String) -> bool:
	if not pode_escolher_final(id):
		return false
	data.final = id
	mudou.emit()
	return true

## Nome que aparece na ficha: a etapa mais alta ja alcancada.
func titulo_classe() -> String:
	if not final_atual().is_empty():
		return final_atual().nome
	if not linha_atual().is_empty():
		return linha_atual().nome
	return classe_atual().get("nome", "")

# --- vertentes e talentos ------------------------------------------------------------
func _regra_vertentes() -> Dictionary:
	return prog.get("vertentes", {})

func nivel_da_vertente() -> int:
	return int(_regra_vertentes().get("nivel", 5))

func pontos_talento_no_nivel(nivel: int) -> int:
	return int(_regra_vertentes().get("pontos_por_nivel", 1)) if nivel >= nivel_da_vertente() else 0

func pontos_talento_ganhos_ate(nivel: int) -> int:
	var t := 0
	for n in range(1, nivel + 1):
		t += pontos_talento_no_nivel(n)
	return t

func vertentes() -> Array:
	return classe_atual().get("vertentes", [])

func vertente(id: String) -> Dictionary:
	for v in vertentes():
		if v.id == id:
			return v
	return {}

func vertente_atual() -> Dictionary:
	return vertente(String(data.get("vertente", "")))

func pode_escolher_vertente(id: String) -> bool:
	return int(data.nivel) >= nivel_da_vertente() and not vertente(id).is_empty() and id != data.get("vertente", "")

## Escolhe (ou troca) a vertente. Trocar devolve todos os pontos de talento e tira a
## suprema da tecla Z (de graca nesta fase).
func escolher_vertente(id: String) -> bool:
	if not pode_escolher_vertente(id):
		return false
	if String(data.get("vertente", "")) != "":
		_devolver_talentos()
	data.vertente = id
	_ajustes_sujo = true
	mudou.emit()
	return true

## Ids dos talentos e supremas de uma vertente, na ordem do arquivo.
func ids_da_vertente(id: String) -> Array:
	var out: Array = []
	var v := vertente(id)
	for h in v.get("talentos", []) + v.get("supremas", []):
		out.append(h.id)
	return out

func pontos_gastos_na_vertente(id: String) -> int:
	var t := 0
	for h in ids_da_vertente(id):
		t += grau(h)
	return t

func _devolver_talentos() -> void:
	var devolver := 0
	for id in data.habilidades.keys():
		if usa_ponto_de_talento(id):
			devolver += grau(id)
			data.habilidades.erase(id)
	data.pontos_talento = int(data.get("pontos_talento", 0)) + devolver
	for slot in data.barra:
		if data.barra[slot] != "" and grau(data.barra[slot]) <= 0:
			data.barra[slot] = ""
	if data.barra.get("esquiva", "") == "":
		data.barra["esquiva"] = "esquiva"

## Devolve os pontos de talento (a vertente continua escolhida).
func redistribuir_talentos() -> void:
	_devolver_talentos()
	_ajustes_sujo = true
	mudou.emit()

## Maestria da vertente para o Status: {"nome", "efeito", "coef", "base"} (vazio sem vertente).
func maestria_atual() -> Dictionary:
	return vertente_atual().get("maestria", {})

func _talentos_ativos() -> Array:
	var out: Array = []
	for id in data.get("habilidades", {}):
		if grau(id) > 0 and habilidade(id).get("tipo", "") == "talento" and _etapa_aberta(info_habilidade(id)):
			out.append(id)
	return out

## Soma dos "status" dos talentos aprendidos (grau atual), no formato do bonus dos itens.
func bonus_talentos() -> Dictionary:
	var b := {}
	for id in _talentos_ativos():
		var st = param(id, "status", {})
		if typeof(st) == TYPE_DICTIONARY:
			for k in st:
				b[k] = float(b.get(k, 0.0)) + float(st[k])
	return b

## Efeitos especiais (procs) dos talentos aprendidos (grau atual), formato de regras.json "efeitos".
func efeitos_talentos() -> Array:
	var out: Array = []
	for id in _talentos_ativos():
		var efs = param(id, "efeitos", [])
		if typeof(efs) == TYPE_ARRAY:
			for e in efs:
				var c: Dictionary = e.duplicate(true)
				c["origem"] = habilidade(id).get("nome", id)
				out.append(c)
	return out

## Bonus de tudo o que soma ao status: itens (Inventario) e talentos.
func bonus_total() -> Dictionary:
	var b: Dictionary = Inventario.bonus().duplicate()
	var t := bonus_talentos()
	for k in t:
		b[k] = float(b.get(k, 0.0)) + float(t[k])
	return b

# --- barra de habilidades ----------------------------------------------------------
func barra_slots() -> Array:
	return prog.get("barra", [])

func slot_info(acao: String) -> Dictionary:
	for s in barra_slots():
		if s.acao == acao:
			return s
	return {}

func slot_aberto(acao: String) -> bool:
	var s := slot_info(acao)
	return not s.is_empty() and int(data.nivel) >= int(s.nivel)

func habilidade_no_slot(acao: String) -> String:
	if not slot_aberto(acao):
		return ""
	return data.barra.get(acao, "")

func slot_de(id: String) -> String:
	for acao in data.barra:
		if data.barra[acao] == id:
			return acao
	return ""

func pode_equipar(acao: String, id: String) -> bool:
	var s := slot_info(acao)
	if s.is_empty() or not slot_aberto(acao) or grau(id) <= 0:
		return false
	return habilidade(id).get("tipo", "") == s.get("aceita", "")

## Coloca a habilidade na tecla. Se ela estava em outra tecla, troca as duas de lugar.
func equipar(acao: String, id: String) -> bool:
	if not pode_equipar(acao, id):
		return false
	var antes := slot_de(id)
	var ocupante: String = data.barra.get(acao, "")
	if antes != "":
		data.barra[antes] = ocupante if ocupante != "" and pode_equipar(antes, ocupante) else ""
	data.barra[acao] = id
	if data.barra.get("esquiva", "") == "":
		data.barra["esquiva"] = "esquiva"
	mudou.emit()
	return true

func desequipar(acao: String) -> void:
	if acao == "esquiva":
		data.barra[acao] = "esquiva"  # o Espaco nunca fica vazio
	elif data.barra.has(acao):
		data.barra[acao] = ""
	mudou.emit()

## Quando uma tecla abre (ex.: T no nivel 10), poe nela uma ativa ja aprendida que esteja fora da barra.
## So mexe na tecla que abriu neste nivel: as que o jogador esvaziou ficam vazias.
func _preencher_slots_vazios() -> void:
	for s in barra_slots():
		if int(s.get("nivel", 1)) != int(data.nivel) or s.get("aceita", "") == "posicionamento" or data.barra.get(s.acao, "") != "":
			continue
		for id in arvore_ids():
			if grau(id) > 0 and habilidade(id).get("tipo", "") == s.get("aceita", "") and slot_de(id) == "":
				data.barra[s.acao] = id
				break

func _equipar_automatico(id: String) -> void:
	var tipo: String = habilidade(id).get("tipo", "")
	if tipo in ["posicionamento", "talento"]:
		return  # o jogador decide se troca a Esquiva; talento nao vai para a barra
	for s in barra_slots():
		if s.get("aceita", "") == tipo and slot_aberto(s.acao) and data.barra.get(s.acao, "") == "":
			data.barra[s.acao] = id
			return

# --- atributos derivados -----------------------------------------------------------
## Numeros que o combate usa. `sobre` troca os atributos (previa da distribuicao).
## Com os itens vestidos, os efeitos temporarios e os talentos (bonus_total()).
func derivados(sobre: Dictionary = {}) -> Dictionary:
	var at := data.atributos.duplicate() as Dictionary
	at.merge(sobre, true)
	return Status.derivar(at, int(data.nivel), classe_atual(), modificadores_passivos(), bonus_total(), maestria_atual())

## Previa com outro bonus de itens (a bolsa compara a peca nova com a vestida).
func derivados_com_itens(bonus_itens: Dictionary) -> Dictionary:
	var b := bonus_itens.duplicate()
	var t := bonus_talentos()
	for k in t:
		b[k] = float(b.get(k, 0.0)) + float(t[k])
	return Status.derivar(data.atributos, int(data.nivel), classe_atual(), modificadores_passivos(), b, maestria_atual())

func derivados_criacao(classe_id: String, atributos: Dictionary) -> Dictionary:
	var sem_passivas := {}
	for chave in MODIFICADORES:
		sem_passivas[chave] = 0.0
	return Status.derivar(atributos, 1, classe(classe_id), sem_passivas)

## A conta antiga (antes do Status). Fica so como referencia para comparar balanceamento.

func _derivar_antigo(at: Dictionary, nv: int, cl: Dictionary, mod: Dictionary) -> Dictionary:
	var arma: Dictionary = cl.get("arma_basica", {})
	var fo: int = at["for"]
	var ag: int = at["agi"]
	var vi: int = at["vit"]
	var it: int = at["int"]
	var de: int = at["des"]
	var so: int = at["sor"]
	var d := {}
	d.vida = int(round((float(cl.get("vida_base", 200)) + float(cl.get("vida_por_nivel", 10)) * (nv - 1)) * (1.0 + vi * 0.01)))
	d.defesa = minf(0.25, vi * 0.005)
	d.cura_recebida = 1.0 + vi * 0.01
	d.poder_distancia = de + (de / 10) * (de / 10) + fo / 5 + so / 5 + nv
	d.poder_corpo = fo + (fo / 10) * (fo / 10) + de / 5 + so / 5 + nv
	d.poder_lume = it + (it / 7) * (it / 7) + nv
	d.mult_distancia = 1.0 + d.poder_distancia / 100.0
	d.mult_corpo = 1.0 + d.poder_corpo / 100.0
	d.mult_lume = 1.0 + d.poder_lume / 100.0
	d.empurrao_corpo = 1.0 + fo * 0.01
	d.cadencia = 1.0 + ag * 0.012
	d.movimento = 1.0 + ag * 0.002
	d.esquiva_recarga = 1.0 - minf(0.2, ag * 0.004)
	d.recarga_lume = 1.0 - minf(0.15, it * 0.003)
	d.recurso_mult = 1.0 + it * 0.01
	d.manuseio = 1.0 + de * 0.008
	d.precisao = 1.0 - minf(0.75, de * 0.015)
	d.critico = float(arma.get("critico", 0.05)) + so * 0.003 + mod.critico
	d.dano_critico = float(arma.get("dano_critico", 1.5)) + so * 0.005
	# arma basica (so as classes com codigo tem)
	d.dano_min = int(arma.get("dano_min", 0))
	d.dano_max = int(arma.get("dano_max", 0))
	d.intervalo = float(arma.get("intervalo", 0.3)) / d.cadencia
	d.dispersao = float(arma.get("dispersao", 0.0)) * d.precisao
	d.cargas = int(arma.get("cargas", 0))
	d.tempo_recarga = float(arma.get("recarga", 1.0)) / d.manuseio * (1.0 - mod.recarga_arma)  # manuseio = velocidade
	var p_de := float(arma.get("perfeita_de", 0.45))
	var p_ate := float(arma.get("perfeita_ate", 0.68))
	var meio := (p_de + p_ate) / 2.0
	var meia: float = (p_ate - p_de) / 2.0 * (1.0 + so * 0.01 + mod.faixa)
	d.perfeita_de = clampf(meio - meia, 0.08, meio)
	d.perfeita_ate = clampf(meio + meia, meio, 0.95)
	d.reforco_mult = 1.7 * (1.0 + mod.reforco_bonus)
	d.reforco_atravessa = 2 + int(mod.reforco_atravessa)
	d.alivio_perfeita = mod.alivio
	return d

## Soma dos efeitos das passivas e talentos aprendidos (chaves em MODIFICADORES).
func modificadores_passivos() -> Dictionary:
	var m := {}
	for k in MODIFICADORES:
		m[k] = 0.0
	for id in data.habilidades:
		if grau(id) <= 0 or not habilidade(id).get("tipo", "") in ["passiva", "talento"] or not _etapa_aberta(info_habilidade(id)):
			continue
		for k in MODIFICADORES:
			var v = param(id, k, null)
			if v != null and typeof(v) in [TYPE_INT, TYPE_FLOAT]:
				m[k] += float(v)
	return m

# --- mundo ---------------------------------------------------------------------------
## Efeitos da criacao no mundo do jogador: reputacao da origem e estados salvos
## (protagonista_origem, protagonista_tratamento, protagonista_casa_de_fora).
func aplicar_no_mundo() -> void:
	var o := origem(data.origem)
	var passo := int(prog.get("reputacao_por_degrau", 250))
	for r in o.get("reputacao", []):
		var f: String = r.faccao
		if f == "casa_escolhida":
			if data.casa_de_fora == "":
				continue
			f = "casa_" + data.casa_de_fora
		WorldState.add_rep(f, int(r.degraus) * passo)
	WorldState.choose("protagonista_origem", data.origem)
	WorldState.choose("protagonista_tratamento", data.tratamento)
	if data.casa_de_fora != "":
		WorldState.choose("protagonista_casa_de_fora", data.casa_de_fora)
	Session.players[Session.local_player_id] = {"nome": data.nome, "classe": data.classe}

# --- persistencia ------------------------------------------------------------------
func save() -> void:
	if data.get("criado", false) and data.get("classe") == WorldState.classe_atual:
		WorldState.save()

## O primeiro formato de progressão guardava a ficha em um JSON próprio.
func ficha_legada(classe_id: String) -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY or parsed.get("classe") != classe_id or int(parsed.get("versao", 0)) != VERSION:
		return {}
	return parsed if parsed.get("criado", false) else {}

func restaurar(ficha: Dictionary) -> void:
	data = _normalizar(ficha)
	mudou.emit()

func load_save() -> bool:
	var mundo := WorldState.dados_da_classe(WorldState.classe_atual)
	var ficha: Dictionary = mundo.get("ficha", {})
	if ficha.is_empty():
		return false
	restaurar(ficha)
	return true

## Retrato da ficha para mandar a um parceiro de coop (nome, classe, nivel, aparencia vem do mundo).
func snapshot() -> Dictionary:
	return data.duplicate(true)

## Confere um save contra os dados de agora: numeros do JSON voltam a int, ids que
## mudaram de nome somem, as iniciais novas entram e o Espaco nunca fica vazio.
func _normalizar(d: Dictionary) -> Dictionary:
	var cid: String = d.get("classe", "atirador")
	var out := nova_ficha(cid)
	for k in out:
		if d.has(k) and not k in ["habilidades", "barra", "atributos", "atributos_criacao", "bolsa", "equipado", "barra_itens", "vertente", "proximo_uid"]:
			out[k] = d[k]
	# ficha de antes das vertentes: recebe os pontos de talento dos niveis que ja tem
	if not d.has("pontos_talento"):
		out.pontos_talento = pontos_talento_ganhos_ate(int(out.nivel))
	for k in ["versao", "nivel", "xp", "pontos_atributo", "pontos_habilidade", "pontos_talento"]:
		out[k] = maxi(0, int(out[k])) if k != "versao" else int(out[k])
	out.inicial_recebido = bool(out.inicial_recebido)
	_normalizar_itens(out, d)
	var vt := String(d.get("vertente", ""))
	if not classe(cid).get("vertentes", []).any(func(v): return v.id == vt):
		vt = ""
	out.vertente = vt
	for grupo in ["atributos", "atributos_criacao"]:
		var g: Dictionary = d.get(grupo, {})
		for a in ATRIBUTOS:
			if g.has(a):
				out[grupo][a] = int(g[a])
	# habilidades: so as que existem e sao desta classe (ou comuns); as iniciais ficam
	var hs: Dictionary = d.get("habilidades", {})
	for id in hs:
		var info := info_habilidade(id)
		if info.is_empty() or not info.classe in ["", cid]:
			continue
		if info.etapa == "vertente" and info.linha != out.vertente:
			out.pontos_talento = int(out.pontos_talento) + int(hs[id])  # vertente que sumiu: devolve
			continue
		out.habilidades[id] = clampi(int(hs[id]), int(out.habilidades.get(id, 0)), grau_max(id))
	# linha e especializacao que nao existem mais voltam a ficar em aberto
	var linhas: Array = classe(cid).get("linhas", [])
	var ln: Dictionary = {}
	for l in linhas:
		if l.id == out.linha:
			ln = l
	if ln.is_empty():
		out.linha = ""
	if ln.is_empty() or not ln.get("finais", []).any(func(f): return f.id == out.final):
		out.final = ""
	# barra: so habilidade aprendida, do tipo que a tecla aceita, e cada uma numa tecla so.
	# Tecla com id que deixou de valer (habilidade renomeada) ou que o save nao tinha (tecla
	# nova) recebe o padrao da ficha nova: o da propria tecla, se estiver livre, ou outro
	# padrao do mesmo tipo que ficou sem lugar. Tecla que o jogador esvaziou fica vazia.
	var barra: Dictionary = d.get("barra", {})
	var padrao: Dictionary = out.barra.duplicate()
	var cabe := func(id: String, s: Dictionary) -> bool:
		return int(out.habilidades.get(id, 0)) > 0 and habilidade(id).get("tipo", "") == s.get("aceita", "")
	var usados: Array = []
	var vagas: Array = []
	for s in barra_slots():
		var id: String = String(barra.get(s.acao, ""))
		if id != "" and (id in usados or not cabe.call(id, s)):
			id = ""
		if id == "" and (not barra.has(s.acao) or String(barra[s.acao]) != ""):
			vagas.append(s)
		out.barra[s.acao] = id
		if id != "":
			usados.append(id)
	for s in vagas.duplicate():
		var id: String = String(padrao.get(s.acao, ""))
		if id != "" and not id in usados and cabe.call(id, s):
			out.barra[s.acao] = id
			usados.append(id)
			vagas.erase(s)
	for acao in padrao:
		var id: String = String(padrao[acao])
		if id == "" or id in usados:
			continue
		for s in vagas:
			if cabe.call(id, s):
				out.barra[s.acao] = id
				usados.append(id)
				vagas.erase(s)
				break
	if out.barra.get("esquiva", "") == "":
		out.barra["esquiva"] = "esquiva"
	return out

## Bolsa, equipamento e atalhos de um save: so pecas do catalogo, uids unicos, cada slot com
## uma peca que cabe nele e atalhos com consumiveis que existem.
func _normalizar_itens(out: Dictionary, d: Dictionary) -> void:
	var bolsa: Array = []
	var uids := {}
	var maior := 0
	var max_refino := int(Catalogo.regras().get("refino", {}).get("maximo", 15))
	var bruta = d.get("bolsa", [])
	for p in (bruta if typeof(bruta) == TYPE_ARRAY else []):
		if typeof(p) != TYPE_DICTIONARY:
			continue
		var id := String(p.get("id", ""))
		var uid := int(p.get("uid", 0))
		if Catalogo.item(id).get("categoria", "") != "equipamento" or uid <= 0 or uids.has(uid):
			continue
		uids[uid] = id
		maior = maxi(maior, uid)
		var encaixes: Array = []
		for c in p.get("encaixes", []):
			if Catalogo.item(String(c)).get("categoria", "") == "cordel":
				encaixes.append(String(c))
		var opcoes: Array = []
		for o in p.get("opcoes", []):
			if typeof(o) == TYPE_DICTIONARY and Catalogo.chave_valida(String(o.get("chave", ""))):
				opcoes.append({"chave": String(o.chave), "valor": float(o.get("valor", 0.0)), "teto": float(o.get("teto", 0.0))})
		bolsa.append({"uid": uid, "id": id, "refino": clampi(int(p.get("refino", 0)), 0, max_refino),
			"persistencia": maxi(0, int(p.get("persistencia", 0))), "encaixes": encaixes, "opcoes": opcoes})
	out.bolsa = bolsa
	out.proximo_uid = maxi(maior + 1, int(d.get("proximo_uid", 1)))
	var equipado := {}
	var eq = d.get("equipado", {})
	if typeof(eq) == TYPE_DICTIONARY:
		for slot in eq:
			var uid := int(eq[slot])
			if not uids.has(uid) or equipado.values().has(uid):
				continue
			if String(slot) in Catalogo.slots_do_item(Catalogo.item(String(uids[uid]))):
				equipado[String(slot)] = uid
	out.equipado = equipado
	var atalhos = d.get("barra_itens", {})
	for acao in out.barra_itens:
		var id := String(atalhos.get(acao, "")) if typeof(atalhos) == TYPE_DICTIONARY else ""
		out.barra_itens[acao] = id if Catalogo.item(id).get("categoria", "") == "consumivel" else ""
