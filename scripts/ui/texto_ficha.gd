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
}
const NOME_ESCALA := {
	"distancia": "poder à distância (DES)",
	"corpo": "poder corpo a corpo (FOR)",
	"lume": "poder de Lume e fé (INT)",
	"fe": "poder de Lume e fé (INT)",
}

static func _c(cor: String, texto: String) -> String:
	return "[color=%s]%s[/color]" % [cor, texto]

static func _pct(v: float, casas := 0) -> String:
	if casas == 0:
		return "%d%%" % int(round(v * 100.0))
	return ("%." + str(casas) + "f%%") % (v * 100.0)

static func _siglas(ids: Array) -> String:
	var out: Array = []
	for a in ids:
		out.append(Personagem.atributo_info(a).get("sigla", String(a).to_upper()))
	return ", ".join(out)

# --- classe ---------------------------------------------------------------------------
## Icone da tecnica (campo "icone", grade de assets/interface/tecnicas_anime.png) para
## por no meio do texto. Sem icone (arte pedida ao Codex), nada.
static func icone_bbcode(h: Dictionary, lado := 18) -> String:
	if not h.has("icone"):
		return ""
	var i := int(h.icone)
	return "[img=%dx%d region=%d,%d,128,128]res://assets/interface/tecnicas_anime.png[/img] " % [lado, lado, (i % 4) * 128, (i / 4) * 128]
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

## Por que a etapa da habilidade esta fechada: outra classe, linha ou especializacao.
static func _nome_etapa_fechada(id: String) -> String:
	var info := Personagem.info_habilidade(id)
	var d := Personagem.data
	if info.get("classe", "") != d.get("classe", ""):
		return "de outra classe"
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
	t += "\n" + h.get("descricao", "") + "\n"
	if NOME_ESCALA.has(h.get("escala", "")):
		t += _c(CINZA, "Escala com " + NOME_ESCALA.get(h.escala, h.escala)) + "\n"
	var req: Array = h.get("requisitos", [])
	if not req.is_empty():
		var partes: Array = []
		for r in req:
			var ok := Personagem.grau(r.id) >= int(r.get("grau", 1))
			partes.append(_c(VERDE if ok else VERMELHO, "%s grau %d" % [Personagem.habilidade(r.id).get("nome", r.id), int(r.get("grau", 1))]))
		t += "Requer: " + ", ".join(partes) + "\n"
	var graus: Array = h.get("graus", [])
	if not graus.is_empty():
		t += "\n"
		for i in graus.size():
			var linha := "Grau %d: %s" % [i + 1, graus[i].get("texto", "")]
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
