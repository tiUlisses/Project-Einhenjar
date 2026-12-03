extends Node
## INVENTARIO: a bolsa, o equipamento vestido, a barra de itens (teclas 1 a 4), o uso de
## consumiveis, o refino, os cordeis e os efeitos temporarios (buffs).
##
## Onde cada coisa fica (para o save e o coop):
##   - Pilhas (consumiveis, materiais, cordeis, reis, itens de historia): WorldState.data.inventario,
##     id -> quantidade, como ja era na demo (Pickup e as missoes usam WorldState.add_item).
##   - Pecas (equipamentos): Personagem.data.bolsa, cada uma unica
##     {"uid", "id", "refino", "persistencia", "encaixes": [ids de cordel], "opcoes": [{"chave", "valor"}]}.
##     O que esta vestido: Personagem.data.equipado (slot -> uid). Vai com a ficha, entao no coop
##     o visitante leva o proprio equipamento (docs/rede.md).
##   - Atalhos: Personagem.data.barra_itens (item_1..item_4 -> id do consumivel).
##
## Regras e numeros: data/catalogo/regras.json (Catalogo). O bonus de status (bonus()) entra no
## Personagem.derivados() e vira numeros de combate em Status.derivar().
## Design: docs/design/status-e-equipamentos.md.

signal mudou                         ## bolsa, equipamento ou atalhos mudaram
signal bonus_mudou                   ## o bonus de status mudou (equipar, efeito temporario)
signal item_usado(id: String)
signal buff_aplicado(id: String)

const EFEITOS := preload("res://scripts/sistemas/efeitos_itens.gd")

var rng := RandomNumberGenerator.new()
## Efeitos temporarios: [{"id", "nome", "status": {}, "t", "max_t", "acumulos", "origem"}]
var buffs: Array = []
## Recargas dos consumiveis por grupo: grupo -> [restante, total]
var recargas := {}
var efeitos = null                   ## EfeitosItens: procs dos itens, conjuntos e cordeis

var _bonus: Dictionary = {}
var _efeitos_ativos: Array = []
var _sujo := true

func _ready() -> void:
	rng.randomize()
	efeitos = EFEITOS.new()
	Personagem.mudou.connect(_ao_mudar_ficha)

func _process(delta: float) -> void:
	for g in recargas:
		recargas[g][0] = maxf(0.0, float(recargas[g][0]) - delta)
	if buffs.is_empty():
		return
	var acabou := false
	for b in buffs:
		b.t = float(b.t) - delta
		if float(b.t) <= 0.0:
			acabou = true
	if acabou:
		buffs = buffs.filter(func(b): return float(b.t) > 0.0)
		_sujar()
		bonus_mudou.emit()

func _ao_mudar_ficha() -> void:
	_sujar()
	var d := Personagem.data
	if d.get("criado", false) and not d.get("inicial_recebido", false):
		d["inicial_recebido"] = true
		_dar_inicial()

func _sujar() -> void:
	_sujo = true

func _avisar() -> void:
	_sujar()
	mudou.emit()
	bonus_mudou.emit()
	Personagem.mudou.emit()   # salva a ficha e atualiza o jogador

func _dar_inicial() -> void:
	var ini: Dictionary = Catalogo.regras().get("inicial", {})
	var pilhas: Dictionary = ini.get("pilhas", {})
	for id in pilhas:
		if quantidade(id) < int(pilhas[id]):
			WorldState.data.inventario[id] = int(pilhas[id])
	for p in ini.get("pecas", []):
		if p.has("classe") and p.classe != Personagem.data.classe:
			continue
		var pc := criar_peca(String(p.get("id", "")), false)
		if not pc.is_empty() and p.get("equipar", false):
			equipar(int(pc.uid))
	for s in _atalhos_padrao():
		if String(Personagem.data.barra_itens.get(s.acao, "")) == "" and String(s.get("padrao", "")) != "":
			Personagem.data.barra_itens[s.acao] = s.padrao

# --- leitura -------------------------------------------------------------------------------
func quantidade(id: String) -> int:
	if Catalogo.empilha(id):
		return int(WorldState.data.get("inventario", {}).get(id, 0))
	var n := 0
	for p in pecas():
		if p.id == id:
			n += 1
	return n

func pecas() -> Array:
	return Personagem.data.get("bolsa", [])

func peca(uid: int) -> Dictionary:
	for p in pecas():
		if int(p.uid) == uid:
			return p
	return {}

## Item do catalogo da peca (nome, slot, status...).
func item_da_peca(uid: int) -> Dictionary:
	return Catalogo.item(String(peca(uid).get("id", "")))

func equipados() -> Dictionary:
	return Personagem.data.get("equipado", {})

## Peca vestida no slot (vazio se nada).
func no_slot(slot: String) -> Dictionary:
	var uid := int(equipados().get(slot, 0))
	return peca(uid) if uid > 0 else {}

func slot_da_peca(uid: int) -> String:
	for s in equipados():
		if int(equipados()[s]) == uid:
			return s
	return ""

func esta_equipada(uid: int) -> bool:
	return slot_da_peca(uid) != ""

## Pilhas da bolsa (id -> quantidade) de uma categoria (ou todas com "").
func pilhas(categoria := "") -> Dictionary:
	var out := {}
	var inv: Dictionary = WorldState.data.get("inventario", {})
	for id in inv:
		if int(inv[id]) <= 0:
			continue
		if categoria == "" or Catalogo.categoria(id) == categoria:
			out[id] = int(inv[id])
	return out

## Pecas que nao estao vestidas.
func pecas_na_bolsa() -> Array:
	return pecas().filter(func(p): return not esta_equipada(int(p.uid)))

func bolsa_cheia() -> bool:
	return pecas().size() >= int(Catalogo.regras().get("bolsa", {}).get("pecas_max", 120))

# --- ganhar e perder -----------------------------------------------------------------------
## Pilha: soma a quantidade. Equipamento: cria `qtd` pecas (com opcoes sorteadas).
func adicionar(id: String, qtd := 1) -> bool:
	if qtd <= 0:
		return false
	if Catalogo.empilha(id):
		WorldState.add_item(id, qtd)
		mudou.emit()
		return true
	var ok := false
	for i in qtd:
		if bolsa_cheia():
			Events.toast.emit("Bolsa cheia: %s ficou para trás." % Catalogo.nome(id))
			break
		ok = not criar_peca(id).is_empty() or ok
	if ok:
		_avisar()
	return ok

func remover(id: String, qtd := 1) -> bool:
	if Catalogo.empilha(id):
		var tem := quantidade(id)
		if tem < qtd:
			return false
		WorldState.data.inventario[id] = tem - qtd
		if tem - qtd <= 0:
			WorldState.data.inventario.erase(id)
		WorldState.changed.emit("inventario")
		mudou.emit()
		return true
	var n := 0
	for p in pecas_na_bolsa():
		if n >= qtd:
			break
		if p.id == id:
			descartar_peca(int(p.uid))
			n += 1
	return n >= qtd

## Define a quantidade de uma pilha (Garrafadas da demo).
func definir_quantidade(id: String, qtd: int) -> void:
	if qtd <= 0:
		WorldState.data.inventario.erase(id)
	else:
		WorldState.data.inventario[id] = qtd
	WorldState.changed.emit("inventario")
	mudou.emit()

## Cria uma peca na bolsa e devolve ela (sem emitir; adicionar() avisa).
func criar_peca(id: String, sortear := true) -> Dictionary:
	var it := Catalogo.item(id)
	if it.is_empty() or it.categoria != "equipamento":
		push_warning("Inventario: %s nao e equipamento do catalogo" % id)
		return {}
	var uid := int(Personagem.data.get("proximo_uid", 1))
	Personagem.data["proximo_uid"] = uid + 1
	var p := {"uid": uid, "id": id, "refino": 0, "persistencia": 0, "encaixes": [], "opcoes": []}
	if sortear:
		p.opcoes = sortear_opcoes(it)
	Personagem.data.bolsa.append(p)
	return p

func descartar_peca(uid: int) -> void:
	var s := slot_da_peca(uid)
	if s != "":
		Personagem.data.equipado.erase(s)
	Personagem.data.bolsa = pecas().filter(func(p): return int(p.uid) != uid)
	_avisar()

## Opcoes aleatorias da raridade (regras "opcoes"): quantas, quais e com que valor.
func sortear_opcoes(it: Dictionary) -> Array:
	var rar := Catalogo.raridade(String(it.get("raridade", "comum")))
	var n := int(rar.get("opcoes", 0))
	var frac := float(rar.get("teto_opcao", 0.0))
	if n <= 0 or frac <= 0.0:
		return []
	var regra: Dictionary = Catalogo.regras().get("opcoes", {})
	var slot := String(it.get("slot", ""))
	var pool: Array = []
	for o in regra.get("lista", []):
		var s: Array = o.get("slots", [])
		if s.is_empty() or slot in s:
			pool.append(o)
	var out: Array = []
	var usadas: Array = []
	var nivel := int(it.get("nivel", 1))
	for i in n:
		var candidatos := pool.filter(func(o): return not String(o.chave) in usadas)
		if candidatos.is_empty():
			break
		var total := 0.0
		for o in candidatos:
			total += float(o.get("peso", 1))
		var r := rng.randf() * total
		var escolha: Dictionary = candidatos[0]
		for o in candidatos:
			r -= float(o.get("peso", 1))
			if r <= 0.0:
				escolha = o
				break
		usadas.append(String(escolha.chave))
		var chave := String(escolha.chave)
		if chave == "dano_contra_*":
			var fams := Catalogo.familias().keys()
			chave = "dano_contra_" + String(fams[rng.randi() % fams.size()])
		var teto := float(escolha.get("base", 1)) + float(escolha.get("por_nivel", 0)) * nivel
		var alto := teto * frac
		var baixo := teto * float(regra.get("minimo", 0.25))
		var valor := rng.randf_range(minf(baixo, alto), alto)
		if Catalogo.chave(chave).get("formato", "int") != "pct":
			valor = maxf(1.0, round(valor))
		else:
			valor = snappedf(valor, 0.001)
		out.append({"chave": chave, "valor": valor, "teto": snappedf(teto, 0.001)})
	return out

# --- equipar -------------------------------------------------------------------------------
## "" se pode vestir a peca; senao, o motivo.
func pode_equipar(uid: int, slot := "") -> String:
	var p := peca(uid)
	if p.is_empty():
		return "Essa peça não está na bolsa."
	var it := Catalogo.item(String(p.id))
	if it.is_empty() or it.categoria != "equipamento":
		return "Isso não se veste."
	var nivel := int(it.get("nivel", 1))
	if int(Personagem.data.nivel) < nivel:
		return "Precisa do nível %d." % nivel
	var classes := Catalogo.classes_do_item(it)
	if not classes.is_empty() and not Personagem.data.classe in classes:
		var nomes: Array = []
		for c in classes:
			nomes.append(Personagem.classe(c).get("nome", c))
		return "Só para %s." % ", ".join(nomes)
	var cabe := Catalogo.slots_do_item(it)
	if cabe.is_empty():
		return "Peça sem lugar no corpo."
	if slot != "" and not slot in cabe:
		return "Não cabe em %s." % Catalogo.slot(slot).get("nome", slot)
	return ""

## Veste a peca (no slot dado ou no primeiro que serve). Tira o que estava no caminho.
func equipar(uid: int, slot := "") -> String:
	var erro := pode_equipar(uid, slot)
	if erro != "":
		return erro
	Personagem.data.equipado = equipado_vestindo(uid, slot)
	_avisar()
	return ""

## O equipamento depois de vestir a peca (sem mudar nada): o slot dado ou o primeiro livre que
## serve; sai o que estava nele, nos slots que a peca ocupa e quem tapava este slot (arma de
## duas maos, chapeu que tapa o rosto). A bolsa usa para comparar antes de vestir.
func equipado_vestindo(uid: int, slot := "") -> Dictionary:
	var it := item_da_peca(uid)
	var cabe := Catalogo.slots_do_item(it)
	var eq: Dictionary = equipados().duplicate()
	if cabe.is_empty():
		return eq
	if slot == "":
		slot = cabe[0]
		for s in cabe:
			if not eq.has(s):
				slot = s
				break
	var liberar: Array = [slot] + Catalogo.ocupa_extra(it)
	for s in eq.keys():
		if int(eq[s]) == uid or s in liberar or slot in Catalogo.ocupa_extra(item_da_peca(int(eq[s]))):
			eq.erase(s)
	eq[slot] = uid
	return eq

func desequipar(slot: String) -> void:
	if equipados().has(slot):
		Personagem.data.equipado.erase(slot)
		_avisar()

## Slots tapados por outra peca (o HUD da bolsa mostra como ocupados).
func slots_tapados() -> Dictionary:
	var out := {}
	for s in equipados():
		for extra in Catalogo.ocupa_extra(item_da_peca(int(equipados()[s]))):
			out[extra] = s
	return out

# --- bonus de status -------------------------------------------------------------------------
## Soma de tudo o que os itens dao agora: pecas vestidas (com refino e opcoes), cordeis
## engastados, conjuntos e efeitos temporarios. Chaves em regras.json "chaves".
func bonus() -> Dictionary:
	if _sujo:
		_recalcular()
	return _bonus

## Efeitos especiais ativos (procs) dos itens, cordeis e conjuntos.
func efeitos_ativos() -> Array:
	if _sujo:
		_recalcular()
	return _efeitos_ativos

## Bonus se a peca `uid` fosse vestida no slot (comparacao na bolsa). Sem efeitos temporarios.
func bonus_com(uid: int, slot := "") -> Dictionary:
	if Catalogo.slots_do_item(item_da_peca(uid)).is_empty():
		return bonus()
	return bonus_de(equipado_vestindo(uid, slot))

## Bonus dos itens com outro equipamento no corpo (slot -> uid), sem os efeitos temporarios.
## Mesma soma do bonus(): pecas, refino, opcoes, cordeis e conjuntos.
func bonus_de(equipado: Dictionary) -> Dictionary:
	var guardado: Dictionary = Personagem.data.equipado
	Personagem.data.equipado = equipado
	var b := _somar(false)
	Personagem.data.equipado = guardado
	return b.bonus

func _recalcular() -> void:
	var r := _somar(true)
	_bonus = r.bonus
	_efeitos_ativos = r.efeitos
	_sujo = false

func _somar(com_buffs: bool) -> Dictionary:
	var b := {}
	var efs: Array = []
	var por_conjunto := {}
	for slot in equipados():
		var p := peca(int(equipados()[slot]))
		var it := Catalogo.item(String(p.get("id", "")))
		if it.is_empty():
			continue
		_soma(b, status_da_peca(p))
		for e in it.get("efeitos", []):
			efs.append(_marcar(e, it.nome))
		for c in p.get("encaixes", []):
			for e in Catalogo.item(String(c)).get("efeitos", []):
				efs.append(_marcar(e, Catalogo.nome(String(c))))
		var cj := String(it.get("conjunto", ""))
		if cj != "":
			por_conjunto[cj] = int(por_conjunto.get(cj, 0)) + 1
	for cj in por_conjunto:
		for bon in Catalogo.conjunto(cj).get("bonus", []):
			if int(por_conjunto[cj]) >= int(bon.get("pecas", 99)):
				_soma(b, bon.get("status", {}))
				for e in bon.get("efeitos", []):
					efs.append(_marcar(e, Catalogo.conjunto(cj).get("nome", cj)))
	if com_buffs:
		for bf in buffs:
			var st: Dictionary = bf.get("status", {})
			for k in st:
				b[k] = float(b.get(k, 0.0)) + float(st[k]) * int(bf.get("acumulos", 1))
	return {"bonus": b, "efeitos": efs}

func _marcar(e: Dictionary, origem: String) -> Dictionary:
	var c := e.duplicate(true)
	c["origem"] = origem
	return c

func _soma(b: Dictionary, st: Dictionary) -> void:
	for k in st:
		b[k] = float(b.get(k, 0.0)) + float(st[k])

## Status de uma peca: os do item, o refino, as opcoes sorteadas e os cordeis engastados.
func status_da_peca(p: Dictionary) -> Dictionary:
	var it := Catalogo.item(String(p.get("id", "")))
	var out := {}
	var base: Dictionary = it.get("status", {})
	for k in base:
		out[k] = float(base[k])
	var ref := int(p.get("refino", 0))
	if ref > 0:
		var regra: Dictionary = Catalogo.regras().get("refino", {})
		for k in ["ataque", "ataque_lume"]:
			if out.has(k) and it.get("slot", "") == "arma":
				out[k] += maxf(float(regra.get("arma_ataque_minimo", 1)), round(float(base[k]) * float(regra.get("arma_ataque", 0.05)))) * ref
		for k in ["armadura", "resistencia"]:
			if out.has(k):
				out[k] += maxf(float(regra.get("armadura_minima", 1)), round(float(base[k]) * float(regra.get("armadura", 0.05)))) * ref
		var por: Dictionary = it.get("status_por_refino", {})
		for k in por:
			out[k] = float(out.get(k, 0.0)) + float(por[k]) * ref
	for o in p.get("opcoes", []):
		out[o.chave] = float(out.get(o.chave, 0.0)) + float(o.valor)
	for c in p.get("encaixes", []):
		var cs := Catalogo.status_cordel(String(c))
		for k in cs:
			out[k] = float(out.get(k, 0.0)) + float(cs[k])
	return out

## Conjuntos vestidos: [{"id", "nome", "vestidas", "total", "bonus": [{pecas, ativo, desc}]}]
func conjuntos_vestidos() -> Array:
	var conta := {}
	for slot in equipados():
		var cj := String(item_da_peca(int(equipados()[slot])).get("conjunto", ""))
		if cj != "":
			conta[cj] = int(conta.get(cj, 0)) + 1
	var out: Array = []
	for cj in conta:
		var c := Catalogo.conjunto(cj)
		var bonus_lista: Array = []
		for bon in c.get("bonus", []):
			bonus_lista.append({"pecas": int(bon.pecas), "ativo": int(conta[cj]) >= int(bon.pecas), "desc": bon.get("desc", "")})
		out.append({"id": cj, "nome": c.get("nome", cj), "vestidas": int(conta[cj]), "total": c.get("pecas", []).size(), "bonus": bonus_lista})
	return out

# --- efeitos temporarios ----------------------------------------------------------------------
## Aplica (ou renova) um efeito temporario. `acumula` soma acumulos ate `max_acumulos`.
func aplicar_buff(id: String, nome: String, status: Dictionary, segundos: float, acumula := false, max_acumulos := 1, origem := "") -> void:
	for b in buffs:
		if b.id == id:
			b.t = maxf(float(b.t), segundos) if not acumula else segundos
			b.max_t = maxf(float(b.max_t), segundos)
			if acumula:
				b.acumulos = mini(int(b.acumulos) + 1, max_acumulos)
			_sujar()
			bonus_mudou.emit()
			return
	buffs.append({"id": id, "nome": nome, "status": status.duplicate(), "t": segundos, "max_t": segundos, "acumulos": 1, "origem": origem})
	_sujar()
	bonus_mudou.emit()
	buff_aplicado.emit(id)

func tem_buff(id: String) -> bool:
	return buffs.any(func(b): return b.id == id)

func remover_buff(id: String) -> void:
	var antes := buffs.size()
	buffs = buffs.filter(func(b): return b.id != id)
	if buffs.size() != antes:
		_sujar()
		bonus_mudou.emit()

## Encurta um efeito (o combo some logo depois do golpe que o consumiu).
func encurtar_buff(id: String, segundos: float) -> void:
	for b in buffs:
		if b.id == id:
			b.t = minf(float(b.t), segundos)

func limpar_buffs() -> void:
	if buffs.is_empty():
		return
	buffs.clear()
	_sujar()
	bonus_mudou.emit()

## Zera o que e da sessao de jogo, nao da ficha: efeitos temporarios, recargas dos
## consumiveis e as recargas e janelas de combo dos procs. WorldState.abrir_personagem
## chama ao entrar numa campanha, para a comida ou o combo de uma classe nao passar para
## a outra no "Trocar de personagem".
func reiniciar_sessao() -> void:
	buffs.clear()
	recargas.clear()
	efeitos = EFEITOS.new()
	_sujar()
	bonus_mudou.emit()

# --- consumiveis -------------------------------------------------------------------------------
func atalhos() -> Array:
	return _atalhos_padrao()

func _atalhos_padrao() -> Array:
	return Catalogo.regras().get("barra_itens", {}).get("slots", [])

func item_no_atalho(acao: String) -> String:
	return String(Personagem.data.get("barra_itens", {}).get(acao, ""))

func por_no_atalho(acao: String, id: String) -> bool:
	if not Personagem.data.barra_itens.has(acao):
		return false
	if id != "" and Catalogo.categoria(id) != "consumivel":
		return false
	for a in Personagem.data.barra_itens:
		if a != acao and Personagem.data.barra_itens[a] == id and id != "":
			Personagem.data.barra_itens[a] = ""
	Personagem.data.barra_itens[acao] = id
	mudou.emit()
	Personagem.mudou.emit()
	return true

func _grupo_recarga(id: String) -> String:
	var uso: Dictionary = Catalogo.item(id).get("uso", {})
	return String(uso.get("grupo_recarga", id))

## {"restante", "total", "pronta"} da recarga do consumivel.
func recarga(id: String) -> Dictionary:
	var r: Array = recargas.get(_grupo_recarga(id), [0.0, 1.0])
	return {"restante": float(r[0]), "total": float(r[1]), "pronta": float(r[0]) <= 0.0}

## "" se da para usar agora; senao, o motivo.
func pode_usar(id: String, jogador = null) -> String:
	var it := Catalogo.item(id)
	if it.is_empty() or it.categoria != "consumivel":
		return "Isso não se usa."
	if quantidade(id) <= 0:
		return "Acabou %s." % it.nome
	if not recarga(id).pronta:
		return "Ainda não."
	var uso: Dictionary = it.get("uso", {})
	if int(Personagem.data.nivel) < int(it.get("nivel", 1)):
		return "Precisa do nível %d." % int(it.get("nivel", 1))
	if jogador == null:
		jogador = jogador_local()
	if jogador == null or not jogador.alive:
		return "Agora não."
	if uso.get("fora_de_luta", false) and jogador.has_method("em_luta") and jogador.em_luta():
		return "Só fora de luta."
	var so_cura := uso.keys().all(func(k): return k in ["cura_pct", "cura", "grupo_recarga", "recarga", "fora_de_luta"])
	if so_cura and jogador.hp >= jogador.max_hp:
		return "A vida já está cheia."
	return ""

## Usa o consumivel no jogador local. Devolve true se usou.
func usar(id: String, jogador = null, avisar := true) -> bool:
	if jogador == null:
		jogador = jogador_local()
	var erro := pode_usar(id, jogador)
	if erro != "":
		if avisar and erro != "A vida já está cheia." and erro != "Ainda não.":
			Events.toast.emit(erro)
		return false
	var it := Catalogo.item(id)
	var uso: Dictionary = it.get("uso", {})
	remover(id, 1)
	var g := _grupo_recarga(id)
	var rc := float(uso.get("recarga", 1.0))
	recargas[g] = [rc, rc]
	var st: Dictionary = jogador.st if "st" in jogador else {}
	var cura := int(round(jogador.max_hp * float(uso.get("cura_pct", 0.0)) + float(uso.get("cura", 0))))
	if cura > 0:
		jogador.heal(int(round(cura * float(st.get("cura_recebida", 1.0)))))
	if "kit" in jogador and jogador.kit:
		if uso.has("recurso"):
			jogador.kit.ganhar(float(uso.recurso))
		if uso.has("recurso_pct"):
			# parte do recurso maximo (a polvora do Atirador tem 6 cargas; a Mana, 100)
			jogador.kit.ganhar(jogador.kit.recurso_max() * float(uso.recurso_pct))
	for e in uso.get("remove_estados", []):
		if jogador.has_method("remover_estado"):
			jogador.remover_estado(String(e))
	if uso.has("status"):
		# "grupo_buff": um efeito por grupo (um prato por vez, como o "bem alimentado" do WoW)
		var grupo := String(uso.get("grupo_buff", ""))
		if grupo != "":
			for b in buffs.duplicate():
				if String(b.get("grupo", "")) == grupo:
					remover_buff(String(b.id))
		aplicar_buff("item_" + id, it.nome, uso.status, float(uso.get("segundos", 60.0)), false, 1, it.nome)
		for b in buffs:
			if b.id == "item_" + id:
				b["grupo"] = grupo
	if uso.has("estado") and jogador.has_method("aplicar_estado"):
		jogador.aplicar_estado(String(uso.estado), float(uso.get("segundos", 5.0)), float(uso.get("valor", 0.0)), jogador)
	item_usado.emit(id)
	if avisar:
		Events.toast.emit("%s (%d restantes)" % [it.nome, quantidade(id)])
	return true

func usar_atalho(acao: String, jogador = null) -> bool:
	var id := item_no_atalho(acao)
	if id == "":
		return false
	return usar(id, jogador)

func jogador_local() -> Node:
	if not is_inside_tree():
		return null
	for p in get_tree().get_nodes_in_group("jogadores"):
		if int(p.player_id) == Session.local_player_id:
			return p
	return null

# --- refino (Ferreiro) ---------------------------------------------------------------------------
func _regra_refino() -> Dictionary:
	return Catalogo.regras().get("refino", {})

func teto_refino() -> int:
	var r := _regra_refino()
	return int(r.get("maximo", 15)) if Personagem.liberar_teto else int(r.get("teto_da_fase", r.get("maximo", 15)))

func pode_refinar_item(it: Dictionary) -> bool:
	return it.get("categoria", "") == "equipamento" and not it.get("slot", "") in ["acessorio"] and not it.get("nao_refina", false)

## Custo do proximo +1: {"reis", "itens": {id: qtd}, "chance", "persistencia"}.
func custo_refino(uid: int) -> Dictionary:
	var p := peca(uid)
	var alvo := int(p.get("refino", 0)) + 1
	var r := _regra_refino()
	var mat: Dictionary = {}
	for m in r.get("materiais", []):
		if alvo <= int(m.ate):
			mat = m
			break
	var chances: Array = r.get("chance", [])
	var ch := float(chances[clampi(alvo - 1, 0, chances.size() - 1)]) if not chances.is_empty() else 1.0
	return {"reis": int(mat.get("custo_reis", 0)), "itens": mat.get("itens", {}), "chance": ch, "persistencia": int(p.get("persistencia", 0))}

func pode_refinar(uid: int) -> String:
	var p := peca(uid)
	if p.is_empty():
		return "Escolha uma peça."
	if not pode_refinar_item(item_da_peca(uid)):
		return "Essa peça não se refina."
	if int(p.refino) >= teto_refino():
		return "O Ferreiro daqui não passa de +%d." % teto_refino()
	var c := custo_refino(uid)
	if quantidade("reis") < int(c.reis):
		return "Faltam réis (%d)." % int(c.reis)
	for id in c.itens:
		if quantidade(id) < int(c.itens[id]):
			return "Falta %s (%d)." % [Catalogo.nome(id), int(c.itens[id])]
	return ""

## Tenta o +1. Devolve {"ok", "refino", "msg"}. A falha nunca quebra a peca.
func refinar(uid: int) -> Dictionary:
	var erro := pode_refinar(uid)
	if erro != "":
		return {"ok": false, "refino": int(peca(uid).get("refino", 0)), "msg": erro}
	var p := peca(uid)
	var c := custo_refino(uid)
	remover("reis", int(c.reis))
	for id in c.itens:
		remover(id, int(c.itens[id]))
	var r := _regra_refino()
	var garantido := int(p.persistencia) >= int(r.get("persistencia_max", 100))
	var msg := ""
	if garantido or rng.randf() < float(c.chance):
		p.refino = int(p.refino) + 1
		p.persistencia = 0
		msg = "Refino deu certo: +%d." % int(p.refino)
		var ok := {"ok": true, "refino": int(p.refino), "msg": msg}
		_avisar()
		return ok
	var tabela: Array = r.get("persistencia_por_falha", [])
	p.persistencia = mini(int(r.get("persistencia_max", 100)), int(p.persistencia) + int(tabela[clampi(int(p.refino), 0, tabela.size() - 1)] if not tabela.is_empty() else 10))
	msg = "O refino falhou."
	if int(p.refino) + 1 >= int(r.get("volta_a_partir_de", 11)):
		p.refino = int(p.refino) - 1
		msg = "O refino falhou e a peça voltou para +%d." % int(p.refino)
	_avisar()
	return {"ok": false, "refino": int(p.refino), "msg": msg}

# --- cordeis (Cordelista) ---------------------------------------------------------------------------
func _regra_cordel() -> Dictionary:
	return Catalogo.regras().get("cordeis", {})

## Encaixes que a peca tem (do cadastro, ate o maximo da raridade).
func encaixes_da_peca(uid: int) -> int:
	var it := item_da_peca(uid)
	return mini(int(it.get("encaixes", 0)), int(Catalogo.raridade(String(it.get("raridade", "comum"))).get("encaixes_max", 1)))

func pode_engastar(uid: int, cordel: String) -> String:
	var p := peca(uid)
	if p.is_empty():
		return "Escolha uma peça."
	var c := Catalogo.item(cordel)
	if c.get("categoria", "") != "cordel":
		return "Isso não é cordel."
	if quantidade(cordel) <= 0:
		return "Você não tem esse cordel."
	if p.encaixes.size() >= encaixes_da_peca(uid):
		return "A peça não tem encaixe livre."
	var slot := String(item_da_peca(uid).get("slot", ""))
	var onde: Array = c.get("encaixa_em", [])
	if not onde.is_empty() and not slot in onde:
		return "Esse cordel não se engasta em %s." % Catalogo.slot(Catalogo.slots_que_aceitam(slot)[0] if not Catalogo.slots_que_aceitam(slot).is_empty() else slot).get("nome", slot).to_lower()
	return ""

## Engasta (permanente). Devolve "" ou o erro.
func engastar(uid: int, cordel: String) -> String:
	var erro := pode_engastar(uid, cordel)
	if erro != "":
		return erro
	remover(cordel, 1)
	peca(uid).encaixes.append(cordel)
	_avisar()
	return ""

## Retira o cordel do encaixe `indice`: custa reis e devolve com a chance da regra.
## Devolve {"ok", "devolvido", "msg"}.
func retirar_cordel(uid: int, indice: int) -> Dictionary:
	var p := peca(uid)
	if p.is_empty() or indice < 0 or indice >= p.get("encaixes", []).size():
		return {"ok": false, "devolvido": false, "msg": "Nada para retirar."}
	var r := _regra_cordel()
	var custo := int(r.get("retirar_custo_reis", 200))
	if quantidade("reis") < custo:
		return {"ok": false, "devolvido": false, "msg": "Faltam réis (%d)." % custo}
	remover("reis", custo)
	var cordel := String(p.encaixes[indice])
	p.encaixes.remove_at(indice)
	var volta := rng.randf() < float(r.get("retirar_chance", 0.7))
	if volta:
		WorldState.add_item(cordel, 1)
	_avisar()
	return {"ok": true, "devolvido": volta, "msg": "O cordel voltou inteiro." if volta else "O cordel rasgou ao sair."}

## 3 cordeis iguais viram 1 do nivel acima. Devolve "" ou o erro.
func reeditar(cordel: String) -> String:
	var acima := Catalogo.cordel_acima(cordel)
	if acima == "":
		return "Esse cordel já está no nível mais alto."
	var r := _regra_cordel()
	var n := int(r.get("reeditar_quantidade", 3))
	if quantidade(cordel) < n:
		return "Precisa de %d iguais." % n
	var custos: Array = r.get("reeditar_custo_reis", [100])
	var nivel := int(Catalogo.item(cordel).get("nivel_cordel", 0))
	var custo := int(custos[clampi(nivel, 0, custos.size() - 1)])
	if quantidade("reis") < custo:
		return "Faltam réis (%d)." % custo
	remover("reis", custo)
	remover(cordel, n)
	adicionar(acima, 1)
	return ""

## O Cordelista imprime um cordel com os folhetos do monstro, tinta e papel.
func pode_imprimir(cordel: String) -> String:
	var c := Catalogo.item(cordel)
	var folheto := String(c.get("folheto", ""))
	if folheto == "":
		if int(c.get("nivel_cordel", 0)) > 0:
			return "Só o Folheto de Feira se imprime; o resto sai de reeditar."
		return "Esse cordel não se imprime: só cai pronto."
	var imp: Dictionary = _regra_cordel().get("imprimir", {})
	if quantidade(folheto) < int(imp.get("folhetos", 5)):
		return "Precisa de %d %s." % [int(imp.get("folhetos", 5)), Catalogo.nome(folheto)]
	var itens: Dictionary = imp.get("itens", {})
	for id in itens:
		if quantidade(id) < int(itens[id]):
			return "Falta %s." % Catalogo.nome(id)
	return ""

func imprimir(cordel: String) -> String:
	var erro := pode_imprimir(cordel)
	if erro != "":
		return erro
	var imp: Dictionary = _regra_cordel().get("imprimir", {})
	remover(String(Catalogo.item(cordel).folheto), int(imp.get("folhetos", 5)))
	var itens: Dictionary = imp.get("itens", {})
	for id in itens:
		remover(id, int(itens[id]))
	adicionar(cordel, 1)
	return ""

# --- drops ------------------------------------------------------------------------------------------
## Rola a tabela do catalogo (data/catalogo/loot.json). [[id, qtd], ...]
## Entrada: {"id", "chance", "min", "max"}, {"grupo": [ids], "chance"} ou
## {"equipamento": {"nivel_min", "nivel_max", "raridade": [...], "slot", "classe": "jogador"}, "chance"}
## (sorteia um equipamento do catalogo que passe no filtro; "classe": "jogador" = so da classe de quem pega).
## `classe` = classe de quem vai receber (no coop, a do parceiro); vazio = a ficha local.
func rolar_tabela(tabela: String, classe := "") -> Array:
	var cls := classe if classe != "" else String(Personagem.data.get("classe", ""))
	var out: Array = []
	for e in Catalogo.tabela_loot(tabela):
		if rng.randf() > float(e.get("chance", 1.0)):
			continue
		var id := String(e.get("id", ""))
		var grupo: Array = e.get("grupo", [])
		if e.has("equipamento"):
			grupo = Catalogo.equipamentos_do_filtro(e.equipamento, cls)
			if grupo.is_empty():
				continue
		if not grupo.is_empty():
			id = String(grupo[rng.randi() % grupo.size()])
		if id == "":
			continue
		out.append([id, rng.randi_range(int(e.get("min", 1)), int(e.get("max", e.get("min", 1))))])
	return out
