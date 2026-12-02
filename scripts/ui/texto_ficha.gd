class_name TextoFicha
extends RefCounted
## Textos em BBCode da ficha: classe, origem, atributos derivados e habilidades.
## Usado pela criacao de personagem e pela ficha (P/K). So formata; as regras
## ficam no autoload Personagem.

const OURO := "#eec261"
const CLARO := "#e0dbcc"
const CINZA := "#9a9aa0"
const VERDE := "#8cd98c"
const VERMELHO := "#ff8a80"
const AZUL := "#8cb3f2"

const NOME_TIPO := {
	"basico": "ataque básico",
	"mecanica": "mecânica da classe",
	"ativa": "ativa",
	"passiva": "passiva",
	"posicionamento": "posicionamento (Espaço)",
	"talento": "talento (ponto de talento)",
	"suprema": "suprema (tecla Z)",
}
const NOME_ESCALA := {
	"distancia": "poder à distância (DES)",
	"corpo": "poder corpo a corpo (FOR)",
	"lume": "poder de Lume e fé (INT)",
	"fe": "poder de Lume e fé (INT)",
}
## "Uma habilidade de ..." nos efeitos que pedem uma escala em vez de uma habilidade.
const ESCALA_CURTA := {"distancia": "à distância", "corpo": "corpo a corpo", "lume": "de Lume", "fe": "de fé"}
## O que a maestria da vertente reforça (Status.EFEITOS_MAESTRIA).
const NOME_MAESTRIA := {
	"dano": "dano", "dano_fisico": "dano físico", "dano_lume": "dano de Lume e fé", "cura": "cura causada",
	"mitigacao": "dano recebido a menos", "dano_critico": "dano crítico", "recurso": "recurso máximo",
	"controle": "duração dos controles",
}

static func _c(cor: String, texto: String) -> String:
	return "[color=%s]%s[/color]" % [cor, texto]

static func _pct(v: float, casas := 0) -> String:
	if casas == 0:
		return "%d%%" % int(round(v * 100.0))
	return ("%." + str(casas) + "f%%") % (v * 100.0)

# --- numeros no jeito brasileiro --------------------------------------------------------
## 1234 -> "1.234"; 12.5 com 1 casa -> "12,5" (zeros a direita somem: 12,0 -> "12").
static func num(v: float, casas := 0) -> String:
	var a := absf(v)
	var s := ""
	if casas <= 0:
		s = _milhar(int(round(a)))
	else:
		var partes := (("%." + str(casas) + "f") % a).split(".")
		s = _milhar(int(partes[0])) + "," + partes[1]
		while s.ends_with("0"):
			s = s.left(-1)
		if s.ends_with(","):
			s = s.left(-1)
	return ("−" + s) if v < 0.0 and s != "0" else s

static func _milhar(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(-3)
	return s + out

## 0,125 -> "12,5%".
static func pct(v: float, casas := 1) -> String:
	return num(v * 100.0, casas) + "%"

## Com sinal: "+12,5%", "−3%".
static func pct_sinal(v: float, casas := 1) -> String:
	return ("+" if v >= 0.0 else "") + pct(v, casas)

static func num_sinal(v: float, casas := 0) -> String:
	return ("+" if v >= 0.0 else "") + num(v, casas)

## Corte no dano recebido: "−12,5%"; zero fica "0%".
static func pct_corte(v: float, casas := 1) -> String:
	var s := pct(absf(v), casas)
	if s == pct(0.0, casas):
		return s
	return ("−" if v >= 0.0 else "+") + s

## Nome do estado para a tela ("medo" -> "Medo" quando o estado ainda nao tem cadastro).
static func nome_estado_combate(id: String) -> String:
	var n := Estados.nome(id)
	return n.capitalize() if n == id else n

# --- efeitos especiais e consumiveis ----------------------------------------------------
## Um efeito especial (procs de itens, cordeis, conjuntos e talentos) em uma frase, com os
## numeros. Os tipos e campos estao em data/catalogo/regras.json "efeitos"; tipo novo sem
## frase aqui usa o "resumo" de la.
static func texto_efeito(e: Dictionary) -> String:
	var tipo := String(e.get("tipo", ""))
	var st := _status_curto(e.get("status", {}))
	var seg := num(float(e.get("segundos", 6.0)), 1) + " s"
	var t := ""
	match tipo:
		"ao_acertar_estado":
			t = "Ao acertar: %s de chance de deixar o alvo %s por %s." % [pct(float(e.get("chance", 1.0))), nome_estado_combate(String(e.get("estado", "sangrando"))).to_lower(), num(float(e.get("segundos", 3.0)), 1) + " s"]
		"ao_acertar_dano_extra":
			t = "Ao acertar: %s de chance de causar mais %s do golpe." % [pct(float(e.get("chance", 1.0))), pct(float(e.get("dano_pct", 0.2)))]
		"ao_critar_recurso":
			t = "Crítico devolve %s de %s." % [num(float(e.get("recurso", 5.0))), String(Personagem.classe_atual().get("recurso", {}).get("nome", "recurso"))]
		"ao_critar_cura":
			t = "Crítico cura %s da vida máxima." % pct(float(e.get("vida_pct", 0.02)))
		"ao_matar_cura":
			t = "Derrubar um inimigo cura %s da vida máxima." % pct(float(e.get("vida_pct", 0.03)))
		"ao_matar_recarga":
			t = "Derrubar um inimigo adianta as recargas em %s s." % num(float(e.get("segundos", 1.0)), 1)
		"ao_matar_buff":
			t = "Derrubar um inimigo dá %s por %s." % [st, seg]
		"ao_receber_escudo":
			t = "Ao levar um golpe: %s de chance de um escudo de %s da vida por %s." % [pct(float(e.get("chance", 1.0))), pct(float(e.get("escudo_pct", 0.08))), num(float(e.get("segundos", 4.0)), 1) + " s"]
		"ao_receber_refletir":
			t = "Devolve %s do dano corpo a corpo recebido a quem bateu." % pct(float(e.get("pct", 0.1)))
		"ao_esquivar_buff":
			t = "A Esquiva dá %s por %s." % [st, seg]
		"vida_baixa_buff":
			t = "Abaixo de %s da vida: %s por %s." % [pct(float(e.get("limiar", 0.35))), st, seg]
		"inicio_luta_buff":
			t = "Ao entrar em luta: %s por %s." % [st, seg]
		"acumulo_ao_acertar":
			t = "Cada golpe que acerta soma %s (até %d vezes, some %s depois do último golpe)." % [st, int(e.get("max", 5)), num(float(e.get("segundos", 4.0)), 1) + " s"]
		"ao_usar_habilidade_buff":
			t = "Usar %s dá %s por %s." % [_qual_habilidade(String(e.get("habilidade", e.get("escala", "")))), st, seg]
		"combo":
			t = "Combo: usar %s prepara %s por %s; ela sai com %s." % [_qual_habilidade(String(e.get("primeira", ""))), _qual_habilidade(String(e.get("segunda", ""))), num(float(e.get("janela", 4.0)), 1) + " s", st]
		"ao_usar_suprema_buff":
			t = "Usar a suprema dá %s por %s." % [st, seg]
		"fora_de_luta_buff":
			t = "Fora de luta: %s." % st
		_:
			t = String(Catalogo.regras().get("efeitos", {}).get(tipo, {}).get("resumo", tipo)).replace("'", "")
	if float(e.get("recarga", 0.0)) > 0.0:
		t += " No máximo 1 vez a cada %s s." % num(float(e.recarga), 1)
	return t

static func _status_curto(st: Dictionary) -> String:
	var partes: Array = []
	for k in st:
		partes.append(Catalogo.texto_status(String(k), float(st[k])))
	return ", ".join(partes) if not partes.is_empty() else "um bônus"

## "Tiro de Pederneira", "uma habilidade à distância" ou "uma habilidade".
static func _qual_habilidade(filtro: String) -> String:
	if filtro == "":
		return "uma habilidade"
	var h := Personagem.habilidade(filtro)
	if not h.is_empty():
		return String(h.get("nome", filtro))
	if ESCALA_CURTA.has(filtro):
		return "uma habilidade " + ESCALA_CURTA[filtro]
	if NOME_TIPO.has(filtro):
		return "uma " + String(NOME_TIPO[filtro]).split(" (")[0]
	return filtro

## O que um consumivel faz (campo "uso"), uma frase por efeito.
static func texto_uso(uso: Dictionary, id := "") -> Array:
	var out: Array = []
	if float(uso.get("cura_pct", 0.0)) > 0.0:
		out.append("Cura %s da vida máxima." % pct(float(uso.cura_pct)))
	if float(uso.get("cura", 0.0)) > 0.0:
		out.append("Cura %s de vida." % num(float(uso.cura)))
	if uso.has("recurso"):
		out.append("Devolve %s de %s." % [num(float(uso.recurso)), String(Personagem.classe_atual().get("recurso", {}).get("nome", "recurso"))])
	if uso.has("status"):
		out.append("Por %s s: %s." % [num(float(uso.get("segundos", 60.0)), 1), _status_curto(uso.status)])
	if uso.has("estado"):
		out.append("Deixa você %s por %s s." % [nome_estado_combate(String(uso.estado)).to_lower(), num(float(uso.get("segundos", 5.0)), 1)])
	var tira: Array = []
	for e in uso.get("remove_estados", []):
		tira.append(nome_estado_combate(String(e)).to_lower())
	if not tira.is_empty():
		out.append("Tira: %s." % ", ".join(tira))
	if uso.get("fora_de_luta", false):
		out.append("Só fora de luta.")
	var rc := float(uso.get("recarga", 1.0))
	var grupo := String(uso.get("grupo_recarga", id))
	out.append("Recarga de %s s%s." % [num(rc, 1), " (dividida com os outros do mesmo tipo)" if grupo != id and id != "" else ""])
	return out

## Os efeitos de um grau de talento ou suprema sem "texto" pronto: status, ajustes e efeitos.
static func texto_grau(g: Dictionary) -> String:
	if String(g.get("texto", "")) != "":
		return String(g.texto)
	var partes: Array = []
	for k in g.get("status", {}):
		partes.append(Catalogo.texto_status(String(k), float(g.status[k])))
	for a in g.get("ajustes", []):
		var nome := String(Personagem.habilidade(String(a.get("hab", ""))).get("nome", a.get("hab", "")))
		if a.has("mult"):
			partes.append("%s: %s de %s" % [nome, pct_sinal(float(a.mult), 0), String(a.get("chave", "")).replace("_", " ")])
		if a.has("soma"):
			partes.append("%s: %s %s" % [nome, num_sinal(float(a.soma), 1), String(a.get("chave", "")).replace("_", " ")])
	for e in g.get("efeitos", []):
		partes.append(texto_efeito(e))
	if g.has("dano"):
		partes.append("dano %s" % num(float(g.dano)))
	if g.has("cura"):
		partes.append("cura %s" % num(float(g.cura)))
	if g.has("raio"):
		partes.append("raio %s" % num(float(g.raio)))
	if g.has("recarga"):
		partes.append("recarga %s s" % num(float(g.recarga), 1))
	return "; ".join(partes) if not partes.is_empty() else "—"

static func _siglas(ids: Array) -> String:
	var out: Array = []
	for a in ids:
		out.append(Personagem.atributo_info(a).get("sigla", String(a).to_upper()))
	return ", ".join(out)

# --- classe ---------------------------------------------------------------------------
## O livro, a árvore e a barra usam a mesma região da pintura de cada técnica.
static func icone_bbcode(h: Dictionary, lado := 18) -> String:
	var icone := Hud.textura_icone(String(h.get("id", "")))
	if icone is AtlasTexture:
		var regiao := (icone as AtlasTexture).region
		return "[img=%dx%d region=%d,%d,%d,%d]%s[/img] " % [lado, lado, regiao.position.x, regiao.position.y, regiao.size.x, regiao.size.y, (icone as AtlasTexture).atlas.resource_path]
	return ""

static func classe_bbcode(cl: Dictionary) -> String:
	if cl.is_empty():
		return ""
	var t := "[font_size=22]%s[/font_size]" % _c(OURO, cl.get("nome", ""))
	if not cl.get("jogavel", false):
		t += "  " + _c(CINZA, "(em breve: só a árvore para revisão)")
	t += "\n" + _c(CINZA, cl.get("papel", "")) + "\n\n"
	t += cl.get("fantasia", "") + "\n\n"
	t += "%s %s · %s\n" % [_c(OURO, "Escola:"), cl.get("escola", ""), cl.get("mestre", "")]
	t += "%s %s\n" % [_c(OURO, "Arma:"), cl.get("arma", "")]
	var rec: Dictionary = cl.get("recurso", {})
	if not rec.is_empty():
		t += "%s %s. %s\n" % [_c(OURO, "Recurso:"), rec.get("nome", ""), rec.get("descricao", "")]
	t += "%s %s\n" % [_c(OURO, "Atributos principais:"), _siglas(cl.get("atributos_chave", []))]
	t += "%s %d (+%d por nível, antes da VIT)\n\n" % [_c(OURO, "Vida base:"), int(cl.get("vida_base", 0)), int(cl.get("vida_por_nivel", 0))]
	t += _c(OURO, "Habilidades da base (níveis 1 a 9)") + "\n"
	for h in cl.get("habilidades", []):
		t += "  %sNv %d · %s %s\n" % [icone_bbcode(h), int(h.get("nivel", 1)), h.get("nome", h.id), _c(CINZA, "(" + NOME_TIPO.get(h.get("tipo", ""), h.get("tipo", "")) + ")")]
	t += "\n" + _c(OURO, "Linhas (nível %d) e especializações (nível %d)" % [Personagem.nivel_da_etapa("linha"), Personagem.nivel_da_etapa("final")]) + "\n"
	for ln in cl.get("linhas", []):
		var finais: Array = []
		for fi in ln.get("finais", []):
			finais.append(fi.get("nome", fi.id))
		t += "  %s · %s\n    %s\n" % [_c(CLARO, "[b]%s[/b]" % ln.get("nome", ln.id)), ln.get("papel", ""), _c(CINZA, "com %s, %s → %s" % [ln.get("mestre", "?"), ln.get("regiao", "?"), " ou ".join(finais)])]
	return t

# --- origem ---------------------------------------------------------------------------
static func origem_bbcode(o: Dictionary, casa_id := "") -> String:
	if o.is_empty():
		return ""
	var t := "[font_size=20]%s[/font_size]\n" % _c(OURO, o.get("nome", ""))
	if o.get("sensivel", false):
		t += _c(VERMELHO, o.get("aviso", "Origem em revisão.")) + "\n"
	t += "\n" + o.get("de_onde", "") + "\n\n"
	t += "%s %s\n" % [_c(OURO, "Ofício da família:"), o.get("oficio_familia", "")]
	t += _c(OURO, "Reputação inicial:") + "\n"
	for r in o.get("reputacao", []):
		var f: String = r.faccao
		var nome: String
		if f == "casa_escolhida":
			var c := Personagem.casa(casa_id)
			nome = ("Casa " + c.nome) if not c.is_empty() else "a Casa do pai ou da mãe"
		else:
			nome = Personagem.nome_faccao(f)
		var d := int(r.degraus)
		var txt: String = ("+%d degrau" % d) if d > 0 else ("%d degrau" % d)
		if absi(d) > 1:
			txt += "s"
		t += "  %s com %s\n" % [_c(VERDE if d > 0 else VERMELHO, txt), nome]
	var cos: Dictionary = o.get("cosmetico", {})
	if not cos.is_empty():
		var arte := ""
		match cos.get("arte", ""):
			"provisoria":
				arte = " (arte provisória)"
			"pendente":
				arte = " (arte pendente)"
		t += "%s %s%s\n" % [_c(OURO, "Cosmético da origem:"), cos.get("nome", ""), _c(CINZA, arte)]
	if o.get("assunto_pendente", "") != "":
		t += "%s uma quest pessoal espera na terra natal.\n" % _c(OURO, "Assunto pendente:")
	return t

# --- atributos derivados -------------------------------------------------------------
static func derivados_bbcode(d: Dictionary, cl: Dictionary) -> String:
	var t := _c(OURO, "[b]Com estes atributos[/b]") + "\n"
	t += "Vida máxima: [b]%d[/b]\n" % int(d.vida)
	t += "Defesa: −%s de dano recebido\n" % _pct(d.defesa, 1)
	t += "Cura recebida: +%s\n\n" % _pct(d.cura_recebida - 1.0)
	t += "Poder à distância: [b]%d[/b] (dano ×%.2f)\n" % [int(d.poder_distancia), d.mult_distancia]
	t += "Poder corpo a corpo: [b]%d[/b] (dano ×%.2f)\n" % [int(d.poder_corpo), d.mult_corpo]
	t += "Poder de Lume e fé: [b]%d[/b] (dano ×%.2f)\n\n" % [int(d.poder_lume), d.mult_lume]
	t += "Crítico: %s · dano crítico ×%.2f\n" % [_pct(d.critico, 1), d.dano_critico]
	t += "Movimento: +%s · recarga da Esquiva −%s\n" % [_pct(d.movimento - 1.0, 1), _pct(1.0 - d.esquiva_recarga, 1)]
	t += "Recarga das habilidades de Lume: −%s\n" % _pct(1.0 - d.recarga_lume, 1)
	var arma: Dictionary = cl.get("arma_basica", {})
	if not arma.is_empty():
		t += "\n" + _c(OURO, "Arma básica") + "\n"
		t += "Dano por tiro: %d a %d (×%.2f)\n" % [int(d.dano_min), int(d.dano_max), d.mult_distancia]
		t += "Tiros por segundo: %.1f\n" % (1.0 / maxf(0.01, d.intervalo))
		t += "Recarga: %.2f s · janela perfeita %d%% a %d%%\n" % [d.tempo_recarga, int(round(d.perfeita_de * 100.0)), int(round(d.perfeita_ate * 100.0))]
		t += "Dispersão: %.1f°\n" % rad_to_deg(d.dispersao)
	else:
		var recurso: Dictionary = cl.get("recurso", {})
		if not recurso.is_empty():
			t += "\n" + _c(OURO, str(recurso.get("nome", "Recurso"))) + "\n"
			t += "Reserva máxima: %d\n" % roundi(100.0 * float(d.get("recurso_mult", 1.0)))
			if recurso.get("descricao", "") != "":
				t += _c(CINZA, str(recurso.descricao)) + "\n"
	return t

# --- painel de status (aba Status da ficha) ------------------------------------------
## Os numeros de Personagem.derivados() em grupos para a aba Status. Cada grupo:
## {"titulo", "coluna" (0 a 3), "extra" ("itens" = 3a coluna e o que vem dos itens; "nota"),
##  "linhas": [[nome, valor, terceira coluna, dica de uma frase]]}.
## `d` = derivados com tudo; `sem` = sem itens nem efeitos (so atributos e talentos);
## `bonus` = Personagem.bonus_total() (pontos das classificacoes e porcentagens dos itens).
static func grupos_status(d: Dictionary, sem: Dictionary, bonus: Dictionary) -> Array:
	var nv := int(d.get("nivel", 1))
	var g: Array = []
	var f := func(k: String) -> float: return float(d.get(k, 0.0))
	var dif_int := func(k: String) -> String:
		var v := float(d.get(k, 0.0)) - float(sem.get(k, 0.0))
		return num_sinal(v) if absf(v) >= 0.5 else ""
	var dif_pct := func(k: String) -> String:
		var v := float(d.get(k, 0.0)) - float(sem.get(k, 0.0))
		return pct_sinal(v) if absf(v) >= 0.0005 else ""
	# cortes no dano recebido: o que os itens somam aparece com o mesmo sinal do valor (−)
	var dif_corte := func(k: String) -> String:
		var v := float(d.get(k, 0.0)) - float(sem.get(k, 0.0))
		return pct_corte(v) if absf(v) >= 0.0005 else ""
	# atributos
	var at: Array = []
	for a in Personagem.ATRIBUTOS:
		var info := Personagem.atributo_info(a)
		var tot := int(d.get("atributos_total", {}).get(a, 0))
		var extra := tot - int(sem.get("atributos_total", {}).get(a, 0))
		at.append(["%s (%s)" % [info.get("nome", a), info.get("sigla", a)], num(tot), num_sinal(extra) if extra != 0 else "",
			"%s Os itens somam ao que você distribuiu (teto %d)." % [info.get("resumo", ""), Personagem.teto_atributo()]])
	g.append({"titulo": "Atributos", "coluna": 0, "linhas": at})
	# ataque e poder
	var atq: Array = []
	atq.append(["Poder corpo a corpo", "%s  ×%s" % [num(f.call("poder_corpo")), num(f.call("mult_corpo"), 2)], dif_int.call("poder_corpo"),
		"FOR, um pouco de DES e SOR, o nível e o Ataque das armas. Multiplica o dano das habilidades corpo a corpo (×%s com os bônus de dano)." % num(f.call("mult_corpo"), 2)])
	atq.append(["Poder à distância", "%s  ×%s" % [num(f.call("poder_distancia")), num(f.call("mult_distancia"), 2)], dif_int.call("poder_distancia"),
		"DES, um pouco de FOR e SOR, o nível e o Ataque das armas. Multiplica o dano de arco e armas de fogo."])
	atq.append(["Poder de Lume e fé", "%s  ×%s" % [num(f.call("poder_lume")), num(f.call("mult_lume"), 2)], dif_int.call("poder_lume"),
		"INT, o nível e o Ataque de Lume. Multiplica o dano de magias, rezas e cartuchos de Lume."])
	atq.append(["Ataque", num(f.call("ataque")), dif_int.call("ataque"), "Ataque das armas e itens: soma ao poder corpo a corpo e à distância."])
	atq.append(["Ataque de Lume", num(f.call("ataque_lume")), dif_int.call("ataque_lume"), "Ataque de Lume das armas e itens: soma ao poder de Lume e fé."])
	atq.append(["Dano", pct_sinal(float(bonus.get("dano_pct", 0.0))), "", "Mais dano em tudo, dos itens, conjuntos e efeitos (a Versatilidade soma à parte)."])
	atq.append(["Dano físico", pct_sinal(float(bonus.get("dano_fisico_pct", 0.0))), "", "Mais dano corpo a corpo e à distância, dos itens e talentos."])
	atq.append(["Dano de Lume e fé", pct_sinal(float(bonus.get("dano_lume_pct", 0.0))), "", "Mais dano de Lume e de fé, dos itens e talentos."])
	atq.append(["Crítico", pct(f.call("critico")), dif_pct.call("critico"), "Chance de o golpe sair crítico: a arma da classe, a SOR (0,3% por ponto), passivas e itens. Teto de 100%."])
	atq.append(["Dano crítico", "×" + num(f.call("dano_critico"), 2), dif_pct.call("dano_critico"), "Quanto o crítico multiplica o golpe: a arma da classe, a SOR (0,5% por ponto) e os itens."])
	atq.append(["Cadência do básico", pct_sinal(f.call("cadencia") - 1.0), dif_pct.call("cadencia"), "Ataques básicos por segundo a mais: AGI (com retorno decrescente), Celeridade e itens."])
	atq.append(["Recargas", pct_sinal(f.call("recarga_mult") - 1.0), dif_pct.call("recarga_mult"), "Quanto as recargas das habilidades encurtam: Celeridade e itens (os itens cortam no máximo 50%)."])
	atq.append(["Duração dos controles", pct_sinal(f.call("controle")), dif_pct.call("controle"), "Atordoar, derrubar, prender e lentidão que você aplica duram mais (itens e maestria de controle)."])
	var contra: Dictionary = d.get("dano_contra", {})
	var familias := Catalogo.familias()
	for fam in contra:
		var nome_fam := String(familias.get(fam, fam)).split(" (")[0]
		atq.append(["Contra " + nome_fam.to_lower(), pct_sinal(float(contra[fam])), "", "Mais dano contra %s (cordéis e opções dos itens)." % String(familias.get(fam, fam)).to_lower()])
	g.append({"titulo": "Ataque e poder", "coluna": 0, "linhas": atq})
	# defesa
	var de: Array = []
	var arm: float = f.call("armadura")
	var res: float = f.call("resistencia")
	de.append(["Vida máxima", num(f.call("vida")), dif_int.call("vida"), "Vida da classe e do nível, mais a vida dos itens, vezes (1 + VIT/100) e a vida % dos itens."])
	de.append(["Defesa (VIT)", pct_corte(f.call("defesa")), dif_corte.call("defesa"), "Corta todo dano recebido. Vem da VIT: 0,5% por ponto no começo, com teto de 35%."])
	de.append(["Armadura", "%s · %s" % [num(arm), pct_corte(Status.reducao(arm, nv))], dif_int.call("armadura"),
		"Segura golpes físicos: %s pontos seguram %s contra um inimigo do seu nível (%d). Vale menos contra inimigos de nível mais alto; teto de 75%%." % [num(arm), pct(Status.reducao(arm, nv)), nv]])
	de.append(["Resistência", "%s · %s" % [num(res), pct_corte(Status.reducao(res, nv))], dif_int.call("resistencia"),
		"Segura golpes de Lume: %s pontos seguram %s contra um inimigo do seu nível. Mesma conta da armadura." % [num(res), pct(Status.reducao(res, nv))]])
	de.append(["Resguardo (INT)", pct_corte(f.call("resguardo")), dif_corte.call("resguardo"), "Corta mais o dano de Lume. Vem da INT, com teto de 25%."])
	de.append(["Versatilidade", pct_corte(f.call("versatilidade") * Status.valor("versatilidade.defesa", 0.5)), "", "Metade da Versatilidade vira dano recebido a menos."])
	de.append(["Mitigação", pct_corte(f.call("mitigacao")), dif_corte.call("mitigacao"), "Corta todo dano recebido (itens e maestria de mitigação)."])
	var teto_total := pct(1.0 - Status.valor("defesa.teto_total", 0.85), 0)
	de.append(["Golpe físico", "leva " + pct(Status.dano_recebido(10000, d, "fisico", nv) / 10000.0), "", "Quanto de um golpe físico de um inimigo do seu nível chega em você, somando tudo acima. Nunca menos de %s." % teto_total])
	de.append(["Golpe de Lume", "leva " + pct(Status.dano_recebido(10000, d, "lume", nv) / 10000.0), "", "Quanto de um golpe de Lume de um inimigo do seu nível chega em você (resistência e resguardo)."])
	de.append(["Dano contínuo", "leva " + pct(Status.dano_recebido(10000, d, "continuo", nv) / 10000.0), "", "Sangramento, fogo e veneno só passam pela defesa, pela versatilidade e pela mitigação."])
	de.append(["Cura recebida", pct_sinal(f.call("cura_recebida") - 1.0), dif_pct.call("cura_recebida"), "Mais vida em toda cura que você recebe: VIT (teto de 50%) e itens."])
	g.append({"titulo": "Defesa", "coluna": 1, "linhas": de})
	# regeneracao
	var intervalo := num(Status.valor("regeneracao.intervalo", 5.0), 1)
	var rg: Array = []
	rg.append(["Em luta", "%s a cada %s s" % [num(Status.regeneracao(d, false, false), 1), intervalo], "",
		"Vida que volta sozinha a cada %s s: %s da vida máxima, %s por ponto de VIT e a regeneração dos itens." % [intervalo, pct(Status.valor("regeneracao.por_vida", 0.005)), num(Status.valor("regeneracao.por_vit", 0.2), 1)]])
	rg.append(["Fora de luta", "%s a cada %s s" % [num(Status.regeneracao(d, true, false), 1), intervalo], "",
		"%s s sem bater nem apanhar: a regeneração vale %s vezes." % [num(Status.valor("regeneracao.segundos_para_sair_da_luta", 5.0), 1), num(Status.valor("regeneracao.fora_de_luta", 5.0), 1)]])
	rg.append(["Sentado (X)", "%s a cada %s s" % [num(Status.regeneracao(d, true, true), 1), intervalo], "",
		"Sentado (X) fora de luta, vale mais %s vezes." % num(Status.valor("regeneracao.sentado", 2.0), 1)])
	rg.append(["Vampirismo", pct(f.call("vampirismo")), dif_pct.call("vampirismo"), "Cura essa parte do dano que você causa."])
	g.append({"titulo": "Regeneração", "coluna": 1, "linhas": rg})
	# classificacoes dos itens
	var cl: Array = []
	for c in Status.CLASSIFICACOES:
		var info := Catalogo.chave(c)
		var pts := float(bonus.get(c, 0.0))
		var porc := Status.pct(c, pts, nv)
		var custo := Status.pontos_por_pct(c, nv)
		cl.append([String(info.get("nome", c)), "%s pts · %s" % [num(pts), pct(porc)], "%s = 1%%" % num(custo, 1),
			"%s Vem só dos itens. No nível %d, %s pontos dão 1%%; acima de 30%% cada ponto rende menos (retorno decrescente)." % [info.get("resumo", ""), nv, num(custo, 1)]])
	g.append({"titulo": "Classificações dos itens", "coluna": 2, "extra": "nota", "linhas": cl})
	# maestria da vertente
	var m := Personagem.maestria_atual()
	var ma: Array = []
	if m.is_empty():
		ma.append(["Sem vertente", "—", "", "A maestria vem da vertente (aba Vertente, a partir do nível %d) e cresce com a classificação Maestria dos itens." % Personagem.nivel_da_vertente()])
	else:
		var efeito := String(NOME_MAESTRIA.get(String(m.get("efeito", "")), m.get("efeito", "")))
		ma.append([String(m.get("nome", "Maestria")), pct_sinal(f.call("maestria_valor")), efeito,
			"%s Reforça %s e cresce com a classificação Maestria dos itens." % [m.get("desc", ""), efeito]])
	g.append({"titulo": "Maestria da vertente", "coluna": 2, "extra": "nota", "linhas": ma})
	# resistencias a estados
	var rs: Array = []
	var cats: Dictionary = Status.dados().get("resistencias", {}).get("categorias", {})
	var nomes_cat := {"controle": "Controle", "movimento": "Lentidão e prisão", "sentidos": "Sentidos", "continuo": "Dano contínuo"}
	var r_d: Dictionary = d.get("resistencias", {})
	var r_s: Dictionary = sem.get("resistencias", {})
	var teto_res := pct(float(Status.dados().get("resistencias", {}).get("teto", 0.8)), 0)
	for c in cats:
		var estados: Array = cats[c].get("estados", [])
		if estados.is_empty():
			continue
		var nomes: Array = []
		for e in estados:
			nomes.append(nome_estado_combate(String(e)).to_lower())
		var base_cat := float(r_d.get(estados[0], 0.0))
		for e in estados:
			base_cat = minf(base_cat, float(r_d.get(e, 0.0)))
		var extra_cat := base_cat - float(r_s.get(estados[0], 0.0))
		var atrib := String(Personagem.atributo_info(String(cats[c].get("atributo", ""))).get("sigla", ""))
		var dica := "Corta a duração de %s%s. Vem da %s, da SOR%s e dos itens. Teto de %s." % [", ".join(nomes), " e o dano por segundo" if c == "continuo" else "", atrib, ", da Tenacidade" if cats[c].get("tenacidade", false) else "", teto_res]
		rs.append([String(nomes_cat.get(c, String(c).capitalize())), pct(base_cat), pct_sinal(extra_cat) if absf(extra_cat) >= 0.0005 else "", dica])
		for e in estados:
			var v := float(r_d.get(e, 0.0))
			if v > base_cat + 0.0005:
				rs.append(["  " + nome_estado_combate(String(e)), pct(v), "", "Resistência a %s: a da categoria mais a dos itens só para este estado." % nome_estado_combate(String(e)).to_lower()])
	g.append({"titulo": "Resistência a estados", "coluna": 3, "linhas": rs})
	# ritmo e recursos
	var rr: Array = []
	rr.append(["Movimento", pct_sinal(f.call("movimento") - 1.0), dif_pct.call("movimento"), "Velocidade de movimento: AGI (0,2% por ponto, até 20%) e o Passo dos itens."])
	rr.append(["Recarga da Esquiva", pct_sinal(f.call("esquiva_recarga") - 1.0), "", "A AGI encurta a recarga da Esquiva (até 30%)."])
	rr.append(["Recarga de Lume", pct_sinal(f.call("recarga_lume") - 1.0), "", "A INT encurta as recargas das habilidades de Lume (até 20%)."])
	rr.append(["Manuseio", pct_sinal(f.call("manuseio") - 1.0), dif_pct.call("manuseio"), "Recarga da arma e conjuração mais rápidas: DES (até 70%) e Celeridade."])
	rr.append(["Dispersão", pct_sinal(f.call("precisao") - 1.0), "", "Tiros mais certeiros: a DES tira dispersão (até 80%)."])
	rr.append(["Recurso máximo", pct_sinal(f.call("recurso_mult") - 1.0), dif_pct.call("recurso_mult"), "Mana, Graça, Foco ou Fôlego a mais: INT (1% por ponto), itens e maestria de recurso."])
	rr.append(["Cura causada", pct_sinal(f.call("cura_causada") - 1.0), dif_pct.call("cura_causada"), "Mais cura nas suas curas: Versatilidade, cura % dos itens e maestria de cura."])
	g.append({"titulo": "Ritmo e recursos", "coluna": 3, "linhas": rr})
	return g

# --- habilidades ---------------------------------------------------------------------
static func nome_estado(estado: String, id := "") -> String:
	if estado == "etapa" and id != "":
		return _nome_etapa_fechada(id)
	match estado:
		"maxima": return "grau máximo"
		"aprendida": return "aprendida"
		"disponivel": return "pode aprender"
		"nivel": return "falta nível"
		"requisito": return "falta pré-requisito"
		"etapa": return "linha não escolhida"
		"em_breve": return "em breve (sem código)"
	return estado

## Por que a etapa da habilidade esta fechada: outra classe, linha, especializacao ou vertente.
static func _nome_etapa_fechada(id: String) -> String:
	var info := Personagem.info_habilidade(id)
	var d := Personagem.data
	if info.get("classe", "") != d.get("classe", ""):
		return "de outra classe"
	if info.get("etapa", "") == "vertente":
		return "vertente não escolhida" if String(d.get("vertente", "")) == "" else "de outra vertente"
	if d.get("linha", "") == "":
		return "linha não escolhida"
	if info.get("linha", "") != d.linha:
		return "de outra linha"
	if d.get("final", "") == "":
		return "especialização não escolhida"
	return "de outra especialização"

static func habilidade_bbcode(id: String) -> String:
	var h := Personagem.habilidade(id)
	if h.is_empty():
		return ""
	var g := Personagem.grau(id)
	var gmax := Personagem.grau_max(id)
	var est := Personagem.estado(id)
	var info := Personagem.info_habilidade(id)
	var t := "[font_size=20]%s[/font_size]\n" % _c(OURO, h.get("nome", id))
	var onde := "comum a todas as classes"
	match info.get("etapa", ""):
		"base":
			onde = "base da classe"
		"linha":
			onde = "linha " + _nome_linha(info)
		"final":
			onde = "especialização " + _nome_final(info)
		"vertente":
			onde = "vertente " + String(Personagem.vertente(String(info.get("linha", ""))).get("nome", info.get("linha", "")))
	t += _c(CINZA, "%s · nível %d · %s" % [NOME_TIPO.get(h.get("tipo", ""), h.get("tipo", "")), int(h.get("nivel", 1)), onde]) + "\n"
	var cor_est := CLARO
	match est:
		"maxima", "aprendida": cor_est = VERDE
		"disponivel": cor_est = OURO
		"em_breve", "etapa": cor_est = CINZA
		"nivel", "requisito": cor_est = VERMELHO
	t += _c(cor_est, "Grau %d de %d · %s" % [g, gmax, nome_estado(est, id)]) + "\n"
	if h.get("marcante", false):
		t += _c(AZUL, "Habilidade marcante da %s." % ("especialização" if info.get("etapa", "") == "final" else "linha")) + "\n"
	# talentos e supremas das vertentes: "desc" e a mecanica; quando vem junto, "descricao" e o sabor
	# ("efeito" e o id do efeito visual provisorio, nao vai para o texto)
	if h.has("desc"):
		if String(h.get("descricao", "")) != "":
			t += "\n" + _c(CINZA, String(h.descricao))
		t += "\n" + String(h.desc) + "\n"
	else:
		t += "\n" + String(h.get("descricao", "")) + "\n"
	if NOME_ESCALA.has(h.get("escala", "")):
		t += _c(CINZA, "Escala com " + NOME_ESCALA.get(h.escala, h.escala)) + "\n"
	var req: Array = h.get("requisitos", [])
	if not req.is_empty():
		var partes: Array = []
		for r in req:
			var ok := Personagem.grau(r.id) >= int(r.get("grau", 1))
			partes.append(_c(VERDE if ok else VERMELHO, "%s grau %d" % [Personagem.habilidade(r.id).get("nome", r.id), int(r.get("grau", 1))]))
		t += "Requer: " + ", ".join(partes) + "\n"
	if info.get("etapa", "") == "vertente" and int(h.get("requer_pontos", 0)) > 0:
		var gastos := Personagem.pontos_gastos_na_vertente(String(info.get("linha", "")))
		var pede := int(h.requer_pontos)
		t += _c(VERDE if gastos >= pede else VERMELHO, "Pede %d pontos gastos na vertente (você tem %d)." % [pede, gastos]) + "\n"
	var graus: Array = h.get("graus", [])
	if not graus.is_empty():
		t += "\n"
		for i in graus.size():
			var linha := "Grau %d: %s" % [i + 1, texto_grau(graus[i])]
			t += (_c(VERDE, linha) if i + 1 <= g else (_c(CLARO, linha) if i == g else _c(CINZA, linha))) + "\n"
	if not h.get("implementada", false):
		t += "\n" + _c(CINZA, "Desenhada, mas ainda sem código no protótipo.")
	return t

static func _nome_linha(info: Dictionary) -> String:
	for ln in Personagem.classe(info.get("classe", "")).get("linhas", []):
		if ln.id == info.get("linha", ""):
			return ln.get("nome", ln.id)
	return info.get("linha", "")

static func _nome_final(info: Dictionary) -> String:
	for ln in Personagem.classe(info.get("classe", "")).get("linhas", []):
		for fi in ln.get("finais", []):
			if fi.id == info.get("final", ""):
				return fi.get("nome", fi.id)
	return info.get("final", "")
