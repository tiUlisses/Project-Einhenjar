extends Node
## Teste dos sistemas de status, inventário, equipamentos, cordéis, drops e vertentes.
## Não abre o porto: usa os autoloads e ensaios de classe (nada vai para o disco).
## Rodar como os outros testes de tools/testes (perfil de QA vazio, prefixo Einhenhar-QA-):
##   godot --path . --rendering-driver opengl3 res://tools/testes/inventario.tscn
## Termina com "Inventário e status: N verificações, M falhas".

var feitos := 0
var falhas: Array[String] = []

## Jogador de mentira para os consumíveis (Inventario.usar só precisa disto).
class Alvo extends Node:
	var alive := true
	var hp := 10
	var max_hp := 100
	var st := {"cura_recebida": 1.0}
	var kit = null
	var estados: Array = []
	func heal(n: int) -> void:
		hp = mini(max_hp, hp + n)
	func em_luta() -> bool:
		return false
	func remover_estado(e: String) -> void:
		estados.erase(e)
	func aplicar_estado(e: String, _s: float, _v: float, _fonte) -> void:
		estados.append(e)

## Inimigo de mentira: guarda quem causou o último dano.
class Vitima extends Node2D:
	var alive := true
	var team := "inimigo"
	var golpes := 0
	var fonte: Node = null
	var continuo := false
	func take_damage(_n: int, source: Node = null, _crit := false, _push := Vector2.ZERO, cont := false) -> void:
		golpes += 1
		fonte = source
		continuo = cont

## Jogador de mentira para o Pickup (grupo "jogadores").
class Coletor extends Node2D:
	var alive := true
	var player_id := 1

## Jogador de mentira para o reflexo (precisa de time e posição).
class Defensor extends Node2D:
	var alive := true
	var team := "jogador"
	var max_hp := 100
	func aplicar_estado(_e: String, _s: float, _v: float, _fonte) -> void:
		pass

func conferir(ok: bool, titulo: String) -> void:
	feitos += 1
	if not ok:
		falhas.append(titulo)

func _ready() -> void:
	call_deferred("_testar")

func _testar() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Einhenhar-QA-"):
		push_error("Use uma cópia com config/custom_user_dir_name com prefixo Einhenhar-QA-.")
		get_tree().quit(2)
		return
	Inventario.rng.seed = 1850
	_dados()
	_formulas()
	_teto_de_nivel()
	for classe in Personagem.ORDEM_CLASSES:
		_equipamentos_da_classe(classe)
	_conjuntos()
	_consumiveis()
	_cordeis()
	_procs_e_troca_de_campanha()
	_coleta_com_bolsa_cheia()
	_refino()
	_drops()
	for classe in Personagem.ORDEM_CLASSES:
		_vertentes(classe)
	_salvar_e_carregar()
	Personagem.liberar_teto = false
	for erro in falhas:
		push_error(erro)
	print("Inventário e status: ", feitos, " verificações, ", falhas.size(), " falhas")
	get_tree().quit(0 if falhas.is_empty() else 1)

func _ensaio(classe: String, nivel: int) -> void:
	Personagem.liberar_teto = nivel > Personagem.teto_da_fase()
	WorldState.abrir_personagem(classe, {"nome": "Teste"}, true)
	while int(Personagem.data.nivel) < nivel:
		Personagem.ganhar_xp(Personagem.xp_para_proximo())
	Inventario.limpar_buffs()

# --- dados ---------------------------------------------------------------------------------
func _dados() -> void:
	var erros := Catalogo.erros()
	for e in erros:
		push_error("catálogo: " + e)
	conferir(erros.is_empty(), "catálogo sem erros")
	conferir(Personagem.erros_de_dados().is_empty(), "classes e vertentes sem erros")
	conferir(Catalogo.por_categoria("equipamento").size() > 0, "há equipamentos cadastrados")
	for aviso in Catalogo.avisos():
		print("aviso de orçamento: ", aviso)
	for it in Catalogo.por_categoria("equipamento"):
		for k in it.get("status", {}):
			conferir(Catalogo.chave_valida(k), "%s: chave de status %s" % [it.id, k])
		conferir(not Catalogo.slots_do_item(it).is_empty(), "%s: lugar no corpo" % it.id)

# --- fórmulas ------------------------------------------------------------------------------
func _formulas() -> void:
	conferir(Personagem.nivel_maximo() == 99, "nível máximo 99")
	conferir(Personagem.teto_atributo() == 99, "atributo máximo 99")
	conferir(Personagem.teto_da_fase() == 20, "história da fase 1 até o 20")
	conferir(Personagem.pontos_atributo_ganhos_ate(99) == 1244, "1.244 pontos de atributo até o 99")
	conferir(Personagem.custo_ate(1, 99) == 628, "levar um atributo de 1 a 99 custa 628")
	# classificações: crescem, com retorno decrescente, e o mesmo ponto vale menos no nível alto
	for c in Status.CLASSIFICACOES:
		var a := Status.pct(c, 100, 20)
		var b := Status.pct(c, 200, 20)
		var c3 := Status.pct(c, 2000, 20)
		conferir(a > 0.0 and b > a and b <= 2.0 * a + 0.0001, "%s cresce com retorno decrescente" % c)
		conferir(c3 < Status.pct_bruto(c, 2000, 20), "%s: faixas de retorno decrescente" % c)
		conferir(Status.pct(c, 100, 60) < a, "%s vale menos no nível 60" % c)
	# armadura: cai com o nível de quem bate e nunca passa do teto
	conferir(Status.reducao(500, 10) > Status.reducao(500, 40), "armadura contra nível maior rende menos")
	conferir(Status.reducao(1.0e7, 1) <= Status.valor("defesa.teto_armadura", 0.75) + 0.0001, "teto da armadura")
	var forte := {"defesa": 0.9, "armadura": 1.0e7, "versatilidade": 0.5, "mitigacao": 0.9}
	var golpe := Status.dano_recebido(1000, forte, "fisico", 1)
	conferir(golpe >= int(1000 * (1.0 - Status.valor("defesa.teto_total", 0.85))) - 1, "teto total de redução de dano")
	conferir(Status.dano_recebido(1, forte, "fisico", 1) >= 1, "dano mínimo 1")
	var st := Status.derivar({"for": 10, "agi": 10, "vit": 40, "int": 10, "des": 10, "sor": 10}, 20, Personagem.classe("espadachim"), {})
	conferir(Status.regeneracao(st, true, false) > Status.regeneracao(st, false, false), "regenera mais fora de luta")
	conferir(Status.regeneracao(st, true, true) > Status.regeneracao(st, true, false), "regenera mais sentado")
	for e in ["atordoado", "lento", "cego", "queimando"]:
		var r := float(st.resistencias.get(e, -1.0))
		conferir(r > 0.0 and r <= Status.valor("resistencias.teto", 0.8), "resistência a %s no intervalo" % e)
		conferir(r > float(fraco_res(e)), "atributo sobe a resistência a %s" % e)
	var fraco := Status.derivar({"for": 1, "agi": 1, "vit": 1, "int": 1, "des": 1, "sor": 1}, 20, Personagem.classe("espadachim"), {})
	conferir(st.vida > fraco.vida and st.defesa > fraco.defesa, "VIT dá vida e defesa")
	var com_maestria := Status.derivar(fraco.atributos_total, 20, Personagem.classe("espadachim"), {}, {"maestria": 300}, {"efeito": "dano", "coef": 1.0, "base": 0.08})
	conferir(com_maestria.maestria_valor > 0.08 and com_maestria.mult_corpo > fraco.mult_corpo, "maestria soma a base da vertente e a dos itens")

func fraco_res(estado: String) -> float:
	var st := Status.derivar({"for": 1, "agi": 1, "vit": 1, "int": 1, "des": 1, "sor": 1}, 20, Personagem.classe("espadachim"), {})
	return float(st.resistencias.get(estado, 0.0))

# --- teto de nível --------------------------------------------------------------------------
func _teto_de_nivel() -> void:
	Personagem.liberar_teto = false
	WorldState.abrir_personagem("atirador", {"nome": "Teste"}, true)
	Personagem.ganhar_xp(50000000)
	conferir(int(Personagem.data.nivel) == 20, "a XP para no nível 20 nesta fase")
	conferir(int(Personagem.data.pontos_talento) == Personagem.pontos_talento_ganhos_ate(20), "16 pontos de talento até o 20")
	conferir(Personagem.slot_aberto("suprema"), "tecla da suprema abre no 20")
	Personagem.liberar_teto = true
	Personagem.ganhar_xp(2000000000)
	conferir(int(Personagem.data.nivel) == 99, "sem o teto da fase, chega ao 99 e para")
	Personagem.liberar_teto = false
	conferir(Inventario.quantidade("garrafada") >= 3, "começa com Garrafadas")

# --- equipamentos -----------------------------------------------------------------------------
func _equipamentos_da_classe(classe: String) -> void:
	_ensaio(classe, 99)
	var testados := 0
	for it in Catalogo.por_categoria("equipamento"):
		var cls := Catalogo.classes_do_item(it)
		if not cls.is_empty() and not classe in cls:
			continue
		var p := Inventario.criar_peca(String(it.id), false)
		var uid := int(p.uid)
		var erro := Inventario.equipar(uid)
		conferir(erro == "", "%s veste %s (%s)" % [classe, it.id, erro])
		var b := Inventario.bonus()
		for k in it.get("status", {}):
			if float(it.status[k]) != 0.0:
				conferir(is_equal_approx(float(b.get(k, 0.0)), float(it.status[k])), "%s: %s soma %s" % [classe, it.id, k])
		var d := Personagem.derivados()
		conferir(int(d.vida) > 0 and is_finite(float(d.mult_corpo)), "%s: status com %s" % [classe, it.id])
		var tapa := Catalogo.ocupa_extra(it)
		for s in tapa:
			conferir(not Inventario.equipados().has(s), "%s tira %s" % [it.id, s])
		Inventario.desequipar(Inventario.slot_da_peca(uid))
		conferir(Inventario.bonus().is_empty(), "%s: tirar zera o bônus" % it.id)
		Inventario.descartar_peca(uid)
		testados += 1
	conferir(testados > 0, "%s tem equipamento que veste" % classe)
	# arma de duas mãos com a mão secundária: só a aljava e o polvarinho convivem
	var duas := ""
	var sec := ""
	for it in Catalogo.por_categoria("equipamento"):
		var cls := Catalogo.classes_do_item(it)
		if not cls.is_empty() and not classe in cls:
			continue
		if it.slot == "arma" and int(Catalogo.tipo_arma(String(it.tipo)).get("maos", 1)) >= 2 and duas == "":
			duas = String(it.id)
		if it.slot == "mao_secundaria" and sec == "":
			sec = String(it.id)
	if duas != "" and sec != "":
		var pa := Inventario.criar_peca(duas, false)
		var ps := Inventario.criar_peca(sec, false)
		Inventario.equipar(int(pa.uid))
		Inventario.equipar(int(ps.uid))
		var juntas := Inventario.esta_equipada(int(pa.uid)) and Inventario.esta_equipada(int(ps.uid))
		var convive := bool(Catalogo.tipo_secundaria(String(Catalogo.item(sec).tipo)).get("com_duas_maos", false))
		conferir(juntas == convive, "%s: %s com %s (%s)" % [classe, duas, sec, "juntas" if convive else "uma tira a outra"])
		Inventario.descartar_peca(int(pa.uid))
		Inventario.descartar_peca(int(ps.uid))
	# restrição: arma de outra classe é recusada
	for it in Catalogo.por_categoria("equipamento"):
		var cls := Catalogo.classes_do_item(it)
		if not cls.is_empty() and not classe in cls:
			var p := Inventario.criar_peca(String(it.id), false)
			conferir(Inventario.pode_equipar(int(p.uid)) != "", "%s não veste %s" % [classe, it.id])
			Inventario.descartar_peca(int(p.uid))
			break

func _conjuntos() -> void:
	for cj_id in Catalogo.conjuntos():
		var cj := Catalogo.conjunto(cj_id)
		var pecas: Array = cj.get("pecas", [])
		var classe := _classe_que_veste(pecas)
		conferir(classe != "", "alguma classe veste o conjunto %s inteiro" % cj_id)
		if classe == "":
			continue
		_ensaio(classe, 99)
		var esperado := {}
		for bon in cj.get("bonus", []):
			for k in bon.get("status", {}):
				esperado[k] = float(esperado.get(k, 0.0)) + float(bon.status[k])
		var usados: Array = []
		for id in pecas:
			var p := Inventario.criar_peca(String(id), false)
			var it := Catalogo.item(String(id))
			# acessórios vão um em cada lugar
			var slot := ""
			for s in Catalogo.slots_do_item(it):
				if not s in usados:
					slot = s
					break
			usados.append(slot)
			conferir(Inventario.equipar(int(p.uid), slot) == "", "conjunto %s: veste %s" % [cj_id, id])
		var vest := Inventario.conjuntos_vestidos()
		var achou := false
		for v in vest:
			if v.id == cj_id:
				achou = true
				conferir(int(v.vestidas) == pecas.size(), "conjunto %s: todas as peças contam" % cj_id)
				for bon in v.bonus:
					conferir(bon.ativo, "conjunto %s: bônus de %d peças ativo" % [cj_id, int(bon.pecas)])
		conferir(achou, "conjunto %s aparece vestido" % cj_id)
		var b := Inventario.bonus()
		for k in esperado:
			var das_pecas := 0.0
			for id in pecas:
				das_pecas += float(Catalogo.item(String(id)).get("status", {}).get(k, 0.0))
			conferir(is_equal_approx(float(b.get(k, 0.0)), esperado[k] + das_pecas), "conjunto %s: bônus %s" % [cj_id, k])
		for bon in cj.get("bonus", []):
			for e in bon.get("efeitos", []):
				conferir(Catalogo.efeito_valido(String(e.get("tipo", ""))), "conjunto %s: efeito %s" % [cj_id, e.get("tipo", "")])

func _classe_que_veste(pecas: Array) -> String:
	for classe in Personagem.ORDEM_CLASSES:
		var ok := true
		for id in pecas:
			var cls := Catalogo.classes_do_item(Catalogo.item(String(id)))
			if not cls.is_empty() and not classe in cls:
				ok = false
				break
		if ok:
			return classe
	return ""

# --- consumíveis -------------------------------------------------------------------------------
func _consumiveis() -> void:
	_ensaio("acolito", 20)
	var alvo := Alvo.new()
	add_child(alvo)
	for it in Catalogo.por_categoria("consumivel"):
		var id := String(it.id)
		if int(it.get("nivel", 1)) > 20:
			continue
		Inventario.recargas.clear()
		Inventario.definir_quantidade(id, 2)
		alvo.hp = 10
		var antes := alvo.hp
		var usou := Inventario.usar(id, alvo, false)
		conferir(usou, "usa %s (%s)" % [id, Inventario.pode_usar(id, alvo)])
		if not usou:
			continue
		conferir(Inventario.quantidade(id) == 1, "%s gasta 1" % id)
		conferir(not Inventario.recarga(id).pronta or float(it.get("uso", {}).get("recarga", 1.0)) <= 0.0, "%s entra em recarga" % id)
		var uso: Dictionary = it.get("uso", {})
		if uso.has("cura_pct") or uso.has("cura"):
			conferir(alvo.hp > antes, "%s cura" % id)
		if uso.has("status"):
			conferir(Inventario.tem_buff("item_" + id), "%s dá efeito temporário" % id)
			for k in uso.status:
				conferir(Catalogo.chave_valida(k), "%s: chave %s" % [id, k])
		Inventario.limpar_buffs()
	# um efeito por grupo (a comida nova substitui a anterior)
	var por_grupo := {}
	for it in Catalogo.por_categoria("consumivel"):
		var g := String(it.get("uso", {}).get("grupo_buff", ""))
		if g != "" and int(it.get("nivel", 1)) <= 20:
			por_grupo[g] = por_grupo.get(g, []) + [String(it.id)]
	for g in por_grupo:
		if por_grupo[g].size() < 2:
			continue
		var a: String = por_grupo[g][0]
		var b: String = por_grupo[g][1]
		Inventario.recargas.clear()
		Inventario.definir_quantidade(a, 1)
		Inventario.definir_quantidade(b, 1)
		Inventario.usar(a, alvo, false)
		Inventario.recargas.clear()
		Inventario.usar(b, alvo, false)
		conferir(Inventario.tem_buff("item_" + b) and not Inventario.tem_buff("item_" + a), "grupo %s: um efeito por vez" % g)
		Inventario.limpar_buffs()
	# atalhos: só consumível entra na barra de itens
	conferir(Inventario.por_no_atalho("item_2", "garrafada"), "Garrafada vai no atalho 2")
	conferir(Inventario.item_no_atalho("item_1") == "", "o mesmo item não fica em dois atalhos")
	alvo.queue_free()

# --- cordéis -------------------------------------------------------------------------------------
func _cordeis() -> void:
	_ensaio("espadachim", 99)
	Inventario.definir_quantidade("reis", 1000000)
	var cordeis := Catalogo.por_categoria("cordel")
	conferir(cordeis.size() > 0, "há cordéis cadastrados")
	for c in cordeis:
		var cid := String(c.id)
		for k in c.get("status", {}):
			conferir(Catalogo.chave_valida(k), "%s: chave %s" % [cid, k])
		for e in c.get("efeitos", []):
			conferir(Catalogo.efeito_valido(String(e.get("tipo", ""))), "%s: efeito %s" % [cid, e.get("tipo", "")])
		var acima := Catalogo.cordel_acima(cid)
		if acima != "":
			conferir(Catalogo.existe(acima), "%s: o nível acima existe" % cid)
		var folheto := String(c.get("folheto", ""))
		if folheto != "":
			conferir(Catalogo.existe(folheto), "%s: o folheto existe" % cid)
	# engastar: um cordel em cada peça que aceita, sem passar dos encaixes
	var engastados := 0
	for c in cordeis:
		var cid := String(c.id)
		var onde: Array = c.get("encaixa_em", [])
		var peca_id := ""
		for it in Catalogo.por_categoria("equipamento"):
			var cls := Catalogo.classes_do_item(it)
			var cabe := mini(int(it.get("encaixes", 0)), int(Catalogo.raridade(String(it.get("raridade", "comum"))).get("encaixes_max", 0)))
			if (onde.is_empty() or String(it.slot) in onde) and cabe > 0 and (cls.is_empty() or "espadachim" in cls):
				peca_id = String(it.id)
				break
		if peca_id == "":
			continue
		var p := Inventario.criar_peca(peca_id, false)
		Inventario.definir_quantidade(cid, 1)
		var erro := Inventario.engastar(int(p.uid), cid)
		conferir(erro == "", "engasta %s em %s (%s)" % [cid, peca_id, erro])
		if erro == "":
			engastados += 1
			var st := Inventario.status_da_peca(Inventario.peca(int(p.uid)))
			for k in Catalogo.status_cordel(cid):
				conferir(st.has(k), "%s soma %s na peça" % [cid, k])
			var n := Inventario.encaixes_da_peca(int(p.uid))
			Inventario.definir_quantidade(cid, n + 1)
			for i in n:
				Inventario.engastar(int(p.uid), cid)
			conferir(Inventario.peca(int(p.uid)).encaixes.size() == n, "%s: não passa dos encaixes" % peca_id)
			var r := Inventario.retirar_cordel(int(p.uid), 0)
			conferir(r.ok and Inventario.peca(int(p.uid)).encaixes.size() == n - 1, "retira cordel de %s" % peca_id)
		Inventario.descartar_peca(int(p.uid))
	conferir(engastados > 0, "algum cordel se engasta")
	# reeditar 3 iguais e imprimir com folhetos
	for c in cordeis:
		var cid := String(c.id)
		if Catalogo.cordel_acima(cid) != "":
			Inventario.definir_quantidade(cid, 3)
			var antes := Inventario.quantidade(Catalogo.cordel_acima(cid))
			conferir(Inventario.reeditar(cid) == "" and Inventario.quantidade(Catalogo.cordel_acima(cid)) == antes + 1, "reedita %s" % cid)
			break
	for c in cordeis:
		if String(c.get("folheto", "")) != "":
			var imp: Dictionary = Catalogo.regras().get("cordeis", {}).get("imprimir", {})
			Inventario.definir_quantidade(String(c.folheto), int(imp.get("folhetos", 5)))
			for id in imp.get("itens", {}):
				Inventario.definir_quantidade(id, int(imp.itens[id]))
			var antes := Inventario.quantidade(String(c.id))
			conferir(Inventario.imprimir(String(c.id)) == "" and Inventario.quantidade(String(c.id)) == antes + 1, "imprime %s" % c.id)
			break

# --- procs e troca de campanha ---------------------------------------------------------------
func _procs_e_troca_de_campanha() -> void:
	_ensaio("espadachim", 20)
	var cid := "cordel_capanga_feira"
	var peca_id := ""
	for it in Catalogo.por_categoria("equipamento"):
		var onde: Array = Catalogo.item(cid).get("encaixa_em", [])
		var cls := Catalogo.classes_do_item(it)
		var cabe := mini(int(it.get("encaixes", 0)), int(Catalogo.raridade(String(it.get("raridade", "comum"))).get("encaixes_max", 0)))
		if (onde.is_empty() or String(it.slot) in onde) and cabe > 0 and (cls.is_empty() or "espadachim" in cls) and int(it.get("nivel", 1)) <= 20:
			peca_id = String(it.id)
			break
	conferir(peca_id != "", "há peça do espadachim para o %s" % cid)
	if peca_id == "":
		return
	var p := Inventario.criar_peca(peca_id, false)
	Inventario.definir_quantidade(cid, 1)
	conferir(Inventario.engastar(int(p.uid), cid) == "" and Inventario.equipar(int(p.uid)) == "", "veste %s com %s" % [peca_id, cid])
	# o dano extra do cordel e do jogador: a morte conta para ele (XP e ao_matar)
	var jogador := Alvo.new()
	var vitima := Vitima.new()
	add_child(jogador)
	add_child(vitima)
	for i in 2000:
		Inventario.efeitos.ao_acertar(jogador, vitima, 100, false, false)
		if vitima.golpes > 0:
			break
	conferir(vitima.golpes > 0, "%s dispara o dano extra" % cid)
	conferir(vitima.fonte == jogador and vitima.continuo, "o dano extra do cordel tem o jogador como fonte")
	# o reflexo do broquel tambem e do jogador
	var broquel := Inventario.criar_peca("broquel_de_bronze_de_canhao", false)
	conferir(Inventario.equipar(int(broquel.uid)) == "", "veste o Broquel de Bronze de Canhão")
	var defensor := Defensor.new()
	add_child(defensor)
	vitima.golpes = 0
	vitima.fonte = null
	Inventario.efeitos.ao_receber(defensor, 100, vitima, false)
	conferir(vitima.golpes == 1 and vitima.fonte == defensor and vitima.continuo, "o reflexo do broquel tem o jogador como fonte")
	defensor.queue_free()
	# comida, recarga e proc de uma campanha nao passam para a outra
	var comida := ""
	for it in Catalogo.por_categoria("consumivel"):
		if String(it.get("uso", {}).get("grupo_buff", "")) == "comida":
			comida = String(it.id)
			break
	Inventario.recargas.clear()
	Inventario.definir_quantidade(comida, 1)
	conferir(Inventario.usar(comida, jogador, false) and Inventario.tem_buff("item_" + comida), "come %s antes de trocar" % comida)
	WorldState.abrir_personagem("mago", {"nome": "Teste"}, true)
	conferir(Inventario.buffs.is_empty(), "trocar de personagem limpa os efeitos temporários")
	conferir(Inventario.recargas.is_empty(), "trocar de personagem zera as recargas dos consumíveis")
	conferir(Inventario.efeitos._recargas.is_empty() and Inventario.efeitos.combos_abertos().is_empty(), "trocar de personagem zera os procs e combos")
	jogador.queue_free()
	vitima.queue_free()

# --- coleta com a bolsa cheia ----------------------------------------------------------------------
func _coleta_com_bolsa_cheia() -> void:
	_ensaio("espadachim", 20)
	var peca_id := ""
	for it in Catalogo.por_categoria("equipamento"):
		var cls := Catalogo.classes_do_item(it)
		if cls.is_empty() or "espadachim" in cls:
			peca_id = String(it.id)
			break
	var ultima := {}
	while not Inventario.bolsa_cheia():
		ultima = Inventario.criar_peca(peca_id, false)
		if ultima.is_empty():
			break
	conferir(Inventario.bolsa_cheia(), "a bolsa enche")
	var antes := Inventario.quantidade(peca_id)
	var coletor := Coletor.new()
	coletor.player_id = Session.local_player_id
	coletor.add_to_group("jogadores")
	add_child(coletor)
	var chao := Pickup.new()
	chao.owner_id = Session.local_player_id
	chao.item_id = peca_id
	chao.amount = 1
	add_child(chao)
	chao._t = 1.0
	chao._process(0.016)
	conferir(not chao.is_queued_for_deletion() and Inventario.quantidade(peca_id) == antes, "com a bolsa cheia o equipamento fica no chão")
	chao._process(0.016)
	conferir(not chao.is_queued_for_deletion(), "parado em cima, não tenta de novo a cada quadro")
	# abre espaço, o dono se afasta e volta
	Inventario.descartar_peca(int(ultima.uid))
	coletor.global_position = chao.global_position + Vector2(200, 0)
	chao._process(0.016)
	coletor.global_position = chao.global_position
	chao._process(0.016)
	conferir(chao.is_queued_for_deletion() and Inventario.quantidade(peca_id) == antes, "com espaço, o dono pega o equipamento")
	coletor.queue_free()
	if is_instance_valid(chao):
		chao.queue_free()

# --- refino ---------------------------------------------------------------------------------------
func _refino() -> void:
	_ensaio("espadachim", 20)
	var arma_id := ""
	for it in Catalogo.por_categoria("equipamento"):
		if it.slot == "arma" and it.get("status", {}).has("ataque") and "espadachim" in Catalogo.classes_do_item(it):
			arma_id = String(it.id)
			break
	conferir(arma_id != "", "há arma do Espadachim com ataque")
	if arma_id == "":
		return
	var p := Inventario.criar_peca(arma_id, false)
	var uid := int(p.uid)
	Inventario.definir_quantidade("reis", 10000000)
	var r: Dictionary = Catalogo.regras().get("refino", {})
	for m in r.get("materiais", []):
		for id in m.get("itens", {}):
			Inventario.definir_quantidade(id, 100000)
	var ataque0 := float(Inventario.status_da_peca(Inventario.peca(uid)).get("ataque", 0.0))
	var tentativas := 0
	while Inventario.pode_refinar(uid) == "" and tentativas < 500:
		Inventario.refinar(uid)
		tentativas += 1
	var teto := int(r.get("teto_da_fase", 7))
	conferir(int(Inventario.peca(uid).refino) == teto, "refina até o +%d da fase (%d tentativas)" % [teto, tentativas])
	conferir(Inventario.pode_refinar(uid) != "", "não passa do +%d nesta fase" % teto)
	conferir(float(Inventario.status_da_peca(Inventario.peca(uid)).get("ataque", 0.0)) > ataque0, "refino sobe o ataque")
	Personagem.liberar_teto = true
	while int(Inventario.peca(uid).refino) < 12 and tentativas < 3000:
		Inventario.refinar(uid)
		tentativas += 1
	conferir(int(Inventario.peca(uid).refino) >= 12, "a Persistência leva além do +11")
	Personagem.liberar_teto = false

# --- drops ----------------------------------------------------------------------------------------
func _drops() -> void:
	_ensaio("arqueiro", 20)
	var tabelas := Catalogo.tabelas_loot()
	conferir(tabelas.size() > 0, "há tabelas de drop")
	for t in tabelas:
		var ids := {}
		for i in 60:
			for par in Inventario.rolar_tabela(String(t)):
				ids[String(par[0])] = true
				conferir(int(par[1]) >= 1, "%s: quantidade" % t)
		for id in ids:
			conferir(not Catalogo.info(id).is_empty(), "%s: %s existe" % [t, id])
			var it := Catalogo.item(id)
			if it.get("categoria", "") == "equipamento":
				var cls := Catalogo.classes_do_item(it)
				var tem_filtro_classe := false
				for e in Catalogo.tabela_loot(String(t)):
					if e.has("equipamento") and e.equipamento.get("classe", "") == "jogador":
						tem_filtro_classe = true
				if tem_filtro_classe and not e_grupo_fixo(String(t), id):
					conferir(cls.is_empty() or "arqueiro" in cls, "%s: %s serve ao Arqueiro" % [t, id])
	# coop: o drop do parceiro segue a classe dele (Loot.drop passa a classe), nao a da ficha local
	var viu_parceiro := false
	for t in tabelas:
		var filtra := false
		for e in Catalogo.tabela_loot(String(t)):
			if e.has("equipamento") and e.equipamento.get("classe", "") == "jogador":
				filtra = true
		if not filtra:
			continue
		for i in 300:
			for par in Inventario.rolar_tabela(String(t), "mago"):
				var it := Catalogo.item(String(par[0]))
				if it.get("categoria", "") == "equipamento" and not e_grupo_fixo(String(t), String(par[0])):
					viu_parceiro = true
					var cls := Catalogo.classes_do_item(it)
					conferir(cls.is_empty() or "mago" in cls, "%s: o drop do parceiro Mago serve ao Mago (%s)" % [t, par[0]])
	conferir(viu_parceiro, "sai equipamento para o parceiro de outra classe")

func e_grupo_fixo(tabela: String, id: String) -> bool:
	for e in Catalogo.tabela_loot(tabela):
		if String(e.get("id", "")) == id or id in e.get("grupo", []):
			return true
	return false

# --- vertentes --------------------------------------------------------------------------------------
func _vertentes(classe: String) -> void:
	_ensaio(classe, 20)
	var vs := Personagem.vertentes()
	conferir(vs.size() >= 2, "%s tem pelo menos 2 vertentes" % classe)
	var pontos := Personagem.pontos_talento_ganhos_ate(20)
	for v in vs:
		var vid := String(v.id)
		conferir(Personagem.escolher_vertente(vid), "%s escolhe %s" % [classe, vid])
		conferir(int(Personagem.data.pontos_talento) == pontos, "%s/%s: pontos devolvidos na troca" % [classe, vid])
		var supremas: Array = v.get("supremas", [])
		conferir(supremas.size() >= 1, "%s/%s tem suprema" % [classe, vid])
		conferir(String(v.get("maestria", {}).get("efeito", "")) in Status.EFEITOS_MAESTRIA, "%s/%s: efeito da maestria" % [classe, vid])
		var sup := String(supremas[0].id) if not supremas.is_empty() else ""
		var precisa := int(supremas[0].get("requer_pontos", 0)) if not supremas.is_empty() else 0
		conferir(precisa < pontos, "%s/%s: a suprema cabe nos %d pontos do 20" % [classe, vid, pontos])
		# talentos até liberar a suprema; depois a suprema; depois o resto
		_aprender_talentos(vid, precisa)
		if sup != "":
			conferir(Personagem.aprender(sup), "%s aprende a suprema %s (gastos %d)" % [classe, sup, Personagem.pontos_gastos_na_vertente(vid)])
			conferir(Personagem.habilidade_no_slot("suprema") == sup, "%s: %s vai para a tecla Z" % [classe, sup])
			conferir(Personagem.habilidade(sup).get("implementada", false), "%s: %s tem código" % [classe, sup])
		_aprender_talentos(vid, 999)
		if sup != "":
			# "cargas" e a chave dos usos guardados (Player._cd): a suprema tem um uso por recarga
			conferir(int(Personagem.param(sup, "cargas", 1)) == 1, "%s: %s tem um uso por recarga" % [classe, sup])
		conferir(int(Personagem.data.pontos_talento) >= 0, "%s/%s: pontos não ficam negativos" % [classe, vid])
		var b := Personagem.bonus_talentos()
		for k in b:
			conferir(Catalogo.chave_valida(k), "%s/%s: chave de talento %s" % [classe, vid, k])
		for e in Personagem.efeitos_talentos():
			conferir(Catalogo.efeito_valido(String(e.get("tipo", ""))), "%s/%s: efeito %s" % [classe, vid, e.get("tipo", "")])
		var d := Personagem.derivados()
		conferir(float(d.maestria_valor) > 0.0, "%s/%s: maestria ativa" % [classe, vid])
		for id in Personagem.ajustes_de_talento():
			conferir(not Personagem.habilidade(id).is_empty(), "%s/%s: ajuste em habilidade que existe (%s)" % [classe, vid, id])
		# a carta da ficha mostra a mecanica ("desc") e nao o id do efeito visual
		for h in v.get("talentos", []) + v.get("supremas", []):
			var txt := TextoFicha.habilidade_bbcode(String(h.id))
			conferir(String(h.get("desc", "")) == "" or String(h.desc) in txt, "%s: a ficha mostra a mecânica de %s" % [classe, h.id])
			conferir(String(h.get("efeito", "")) == "" or not ("]" + String(h.efeito) + "[/color]") in txt, "%s: a ficha não mostra o id do efeito de %s" % [classe, h.id])

func _aprender_talentos(vid: String, ate_gastar: int) -> void:
	var mudou := true
	while mudou and Personagem.pontos_gastos_na_vertente(vid) < ate_gastar:
		mudou = false
		for h in Personagem.vertente(vid).get("talentos", []):
			if Personagem.pontos_gastos_na_vertente(vid) >= ate_gastar:
				break
			if Personagem.pode_aprender(String(h.id)) and Personagem.aprender(String(h.id)):
				mudou = true

# --- salvar e carregar -----------------------------------------------------------------------------
func _salvar_e_carregar() -> void:
	_ensaio("atirador", 20)
	var equipados := 0
	for it in Catalogo.por_categoria("equipamento"):
		var cls := Catalogo.classes_do_item(it)
		if (cls.is_empty() or "atirador" in cls) and int(it.get("nivel", 1)) <= 20 and not Inventario.equipados().has(String(it.slot)):
			var p := Inventario.criar_peca(String(it.id))
			if Inventario.equipar(int(p.uid)) == "":
				equipados += 1
	Inventario.por_no_atalho("item_3", "garrafada")
	var antes_eq: Dictionary = Inventario.equipados().duplicate()
	var antes_bolsa := Inventario.pecas().size()
	var antes_bonus: Dictionary = Inventario.bonus().duplicate()
	var texto := JSON.stringify(Personagem.snapshot())
	Personagem.restaurar(JSON.parse_string(texto))
	conferir(equipados > 0, "atirador veste peças para salvar")
	conferir(Inventario.pecas().size() == antes_bolsa, "a bolsa volta do save")
	var iguais := Inventario.equipados().size() == antes_eq.size()
	for s in antes_eq:
		iguais = iguais and int(Inventario.equipados().get(s, -1)) == int(antes_eq[s])
	conferir(iguais, "o equipamento volta do save")
	conferir(Inventario.item_no_atalho("item_3") == "garrafada", "a barra de itens volta do save")
	var b := Inventario.bonus()
	var bonus_igual := b.size() == antes_bonus.size()
	for k in antes_bonus:
		bonus_igual = bonus_igual and is_equal_approx(float(b.get(k, 0.0)), float(antes_bonus[k]))
	conferir(bonus_igual, "o bônus volta igual do save")
	# save antigo, sem bolsa: normaliza
	var velho: Dictionary = JSON.parse_string(texto)
	velho.erase("bolsa")
	velho.erase("equipado")
	velho.erase("barra_itens")
	velho.erase("pontos_talento")
	Personagem.restaurar(velho)
	conferir(Inventario.pecas().is_empty() and Inventario.equipados().is_empty(), "save antigo abre sem bolsa")
	conferir(int(Personagem.data.pontos_talento) == Personagem.pontos_talento_ganhos_ate(20), "save antigo recebe os pontos de talento")
