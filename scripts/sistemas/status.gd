class_name Status
extends RefCounted
## A estrutura matematica do status: atributos (estilo Ragnarok, ate 99), classificacoes
## dos itens (critico, celeridade, maestria, versatilidade... estilo WoW, com conversao
## por nivel e retorno decrescente), vida, defesa, regeneracao e resistencias.
##
## So contas: os numeros ficam em data/status.json e o design em
## docs/design/status-e-equipamentos.md. O Personagem chama Status.derivar() com os
## atributos, o nivel, a classe, as passivas e o bonus dos itens (Inventario.bonus()).
## O combate usa Status.reducao(), Status.dano_recebido() e Status.escala_inimigo().

const ATRIBUTOS := ["for", "agi", "vit", "int", "des", "sor"]
## Classificacoes que viram porcentagem pelo nivel (data/status.json, classificacoes.custo).
const CLASSIFICACOES := ["critico", "celeridade", "maestria", "versatilidade", "vampirismo", "passo", "tenacidade"]
## Efeitos que a maestria de uma vertente pode ter (campo "efeito" da maestria).
const EFEITOS_MAESTRIA := ["dano", "dano_fisico", "dano_lume", "cura", "mitigacao", "dano_critico", "recurso", "controle"]

static var _d: Dictionary = {}

static func dados() -> Dictionary:
	if _d.is_empty():
		var caminho := "res://data/status.json"
		if FileAccess.file_exists(caminho):
			var p = JSON.parse_string(FileAccess.get_file_as_string(caminho))
			if typeof(p) == TYPE_DICTIONARY:
				_d = p
		if _d.is_empty():
			push_error("Status: data/status.json ausente ou invalido")
			_d = {"_vazio": true}
	return _d

## Relê o JSON (testes e ferramentas que mudam os numeros em tempo de execucao).
static func recarregar() -> void:
	_d = {}
	dados()

## Numero de data/status.json pelo caminho ("regeneracao.intervalo").
static func valor(caminho: String, padrao := 0.0) -> float:
	return _num(caminho, padrao)

static func _num(caminho: String, padrao := 0.0) -> float:
	var v = dados()
	for parte in caminho.split("."):
		if typeof(v) != TYPE_DICTIONARY or not v.has(parte):
			return padrao
		v = v[parte]
	return float(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else padrao

# --- curvas -----------------------------------------------------------------------------
## Curva de um atributo (data/status.json, curvas.<nome>). Retorno decrescente:
## max * x / (x + max / inclinacao); ou linear com teto.
static func curva(nome: String, x: float) -> float:
	var c: Dictionary = dados().get("curvas", {}).get(nome, {})
	if c.is_empty() or x <= 0.0:
		return 0.0
	var mx := float(c.get("max", 0.0))
	var incl := float(c.get("inclinacao", 0.0))
	if c.get("linear", false):
		return minf(mx, x * incl)
	if incl <= 0.0 or mx <= 0.0:
		return 0.0
	return mx * x / (x + mx / incl)

## 1 + (nivel - 1) x escala: quantos pontos de classificacao valem 1% neste nivel (x custo).
static func fator_nivel(nivel: int) -> float:
	return 1.0 + float(maxi(1, nivel) - 1) * _num("classificacoes.escala_por_nivel", 0.1)

## Porcentagem bruta (sem retorno decrescente) de `pontos` da classificacao `chave` no nivel.
static func pct_bruto(chave: String, pontos: float, nivel: int) -> float:
	var custo := float(dados().get("classificacoes", {}).get("custo", {}).get(chave, 1.0))
	if pontos <= 0.0 or custo <= 0.0:
		return 0.0
	return pontos / (custo * fator_nivel(nivel)) / 100.0

## Retorno decrescente por faixas (como o WoW): devolve a porcentagem efetiva.
static func retorno_decrescente(bruto: float) -> float:
	var faixas: Array = dados().get("classificacoes", {}).get("retorno_decrescente", {}).get("faixas", [])
	if faixas.is_empty():
		return bruto
	var out := 0.0
	var antes := 0.0
	for f in faixas:
		if bruto <= antes:
			break
		var lim := float(f[0])
		out += (minf(bruto, lim) - antes) * float(f[1])
		antes = lim
	return out

## Porcentagem efetiva de uma classificacao (pontos dos itens -> fracao, 0,1 = 10%).
static func pct(chave: String, pontos: float, nivel: int) -> float:
	return retorno_decrescente(pct_bruto(chave, pontos, nivel))

## Pontos que dao 1% agora (para a ficha mostrar "12 pontos = 1%").
static func pontos_por_pct(chave: String, nivel: int) -> float:
	var custo := float(dados().get("classificacoes", {}).get("custo", {}).get(chave, 1.0))
	return custo * fator_nivel(nivel)

# --- defesa ------------------------------------------------------------------------------
## Fracao de dano que `pontos` de armadura (ou resistencia) seguram contra um atacante do nivel.
static func reducao(pontos: float, nivel_atacante: int) -> float:
	if pontos <= 0.0:
		return 0.0
	var k := _num("defesa.base", 100.0) + _num("defesa.por_nivel", 30.0) * maxi(1, nivel_atacante)
	return minf(_num("defesa.teto_armadura", 0.75), pontos / (pontos + k))

## Dano que fica depois da defesa de quem recebe. `st` = derivados de quem recebe;
## `tipo` = "fisico" (armadura), "lume" (resistencia e resguardo) ou "continuo" (sangramento,
## fogo, veneno: so defesa, versatilidade e mitigacao); `nivel_atacante` = nivel de quem bate.
static func dano_recebido(quantidade: int, st: Dictionary, tipo: String, nivel_atacante: int) -> int:
	if quantidade <= 0:
		return quantidade
	var fica := 1.0 - float(st.get("defesa", 0.0))
	if tipo == "lume":
		fica *= 1.0 - reducao(float(st.get("resistencia", 0.0)), nivel_atacante)
		fica *= 1.0 - float(st.get("resguardo", 0.0))
	elif tipo == "fisico":
		fica *= 1.0 - reducao(float(st.get("armadura", 0.0)), nivel_atacante)
	fica *= 1.0 - float(st.get("versatilidade", 0.0)) * _num("versatilidade.defesa", 0.5)
	fica *= 1.0 - float(st.get("mitigacao", 0.0))
	fica = maxf(1.0 - _num("defesa.teto_total", 0.85), fica)
	return maxi(1, int(round(quantidade * fica)))

# --- escala dos inimigos -----------------------------------------------------------------
## Multiplicador de vida e dano de um inimigo que nasce em `nivel` sendo de `nivel_base`.
static func escala_inimigo(nivel: int, nivel_base: int) -> Dictionary:
	var vn := _num("inimigos.vida_por_nivel", 0.12)
	var dn := _num("inimigos.dano_por_nivel", 0.1)
	return {
		"vida": (1.0 + vn * (maxi(1, nivel) - 1)) / (1.0 + vn * (maxi(1, nivel_base) - 1)),
		"dano": (1.0 + dn * (maxi(1, nivel) - 1)) / (1.0 + dn * (maxi(1, nivel_base) - 1)),
	}

# --- regeneracao -------------------------------------------------------------------------
## Vida recuperada por tique (a cada regeneracao.intervalo s). `fora_de_luta` e `sentado` multiplicam.
static func regeneracao(st: Dictionary, fora_de_luta: bool, sentado: bool) -> float:
	var r := float(st.get("regeneracao", 0.0))
	if fora_de_luta:
		r *= _num("regeneracao.fora_de_luta", 5.0)
		if sentado:
			r *= _num("regeneracao.sentado", 2.0)
	return r

# --- resistencias ------------------------------------------------------------------------
## Categoria do estado (controle, movimento, sentidos, continuo) ou "".
static func categoria_do_estado(estado: String) -> String:
	var cats: Dictionary = dados().get("resistencias", {}).get("categorias", {})
	for c in cats:
		if estado in cats[c].get("estados", []):
			return c
	return ""

# --- derivados ---------------------------------------------------------------------------
## Os numeros que o combate e a ficha usam.
##   at       atributos alocados {"for": 9, ...} (o bonus dos itens vem em `bonus`)
##   nivel    nivel do personagem
##   cl       dados da classe (data/classe_<id>.json)
##   mod      modificadores das passivas (Personagem.MODIFICADORES)
##   bonus    soma dos itens, cordeis, conjuntos e efeitos (Inventario.bonus()); chaves em
##            data/catalogo/regras.json "chaves"
##   maestria {"efeito": "dano_fisico", "coef": 1.0, "base": 0.08, "nome": ...} da vertente (ou {})
static func derivar(at: Dictionary, nivel: int, cl: Dictionary, mod: Dictionary, bonus: Dictionary = {}, maestria: Dictionary = {}) -> Dictionary:
	var arma: Dictionary = cl.get("arma_basica", {})
	var tot := {}
	for a in ATRIBUTOS:
		tot[a] = int(at.get(a, 1)) + int(_f(bonus, a))
	var fo: int = tot["for"]
	var ag: int = tot["agi"]
	var vi: int = tot["vit"]
	var it: int = tot["int"]
	var de: int = tot["des"]
	var so: int = tot["sor"]
	var nv := maxi(1, nivel)
	var d := {}
	d.nivel = nv
	d.atributos_total = tot
	# classificacoes dos itens -> porcentagem (com retorno decrescente)
	for c in CLASSIFICACOES:
		d[c] = pct(c, _f(bonus, c), nv)
	var maest_efeito: String = maestria.get("efeito", "")
	# valor da maestria = (base da vertente + classificacao Maestria dos itens) x coef
	var maest := (float(maestria.get("base", 0.0)) + float(d.maestria)) * float(maestria.get("coef", 1.0)) if maest_efeito != "" else 0.0
	d.maestria_efeito = maest_efeito
	d.maestria_valor = maest
	var vers: float = d.versatilidade
	# vida
	var vida_base := float(cl.get("vida_base", 200)) + float(cl.get("vida_por_nivel", 10)) * (nv - 1) + _f(bonus, "vida")
	d.vida = int(round(vida_base * (1.0 + vi * _num("vida.vit_por_ponto", 0.01)) * (1.0 + _f(bonus, "vida_pct"))))
	# defesa: VIT (todo dano), armadura (fisico), resistencia e resguardo (Lume)
	d.defesa = curva("defesa_vit", vi)
	d.armadura = _f(bonus, "armadura")
	d.resistencia = _f(bonus, "resistencia")
	d.resguardo = curva("resguardo_int", it)
	d.mitigacao = _f(bonus, "mitigacao") + (maest if maest_efeito == "mitigacao" else 0.0)
	d.cura_recebida = 1.0 + curva("cura_recebida_vit", vi) + _f(bonus, "cura_recebida")
	# poder (atributo + ataque da arma) e multiplicadores de dano
	var dv_for := int(_num("poder.divisor_for", 10))
	var dv_des := int(_num("poder.divisor_des", 10))
	var dv_int := int(_num("poder.divisor_int", 7))
	var sec := int(_num("poder.secundario", 5))
	d.ataque = _f(bonus, "ataque")
	d.ataque_lume = _f(bonus, "ataque_lume")
	d.poder_distancia = de + (de / dv_des) * (de / dv_des) + fo / sec + so / sec + nv + int(d.ataque)
	d.poder_corpo = fo + (fo / dv_for) * (fo / dv_for) + de / sec + so / sec + nv + int(d.ataque)
	d.poder_lume = it + (it / dv_int) * (it / dv_int) + nv + int(d.ataque_lume)
	var geral := (1.0 + vers) * (1.0 + _f(bonus, "dano_pct")) * (1.0 + (maest if maest_efeito == "dano" else 0.0))
	var fisico := 1.0 + _f(bonus, "dano_fisico_pct") + (maest if maest_efeito == "dano_fisico" else 0.0)
	var lume := 1.0 + _f(bonus, "dano_lume_pct") + (maest if maest_efeito == "dano_lume" else 0.0)
	d.mult_distancia = (1.0 + d.poder_distancia / 100.0) * geral * fisico
	d.mult_corpo = (1.0 + d.poder_corpo / 100.0) * geral * fisico
	d.mult_lume = (1.0 + d.poder_lume / 100.0) * geral * lume
	d.cura_causada = (1.0 + vers) * (1.0 + _f(bonus, "cura_pct")) * (1.0 + (maest if maest_efeito == "cura" else 0.0))
	d.controle = _f(bonus, "controle_pct") + (maest if maest_efeito == "controle" else 0.0)
	d.empurrao_corpo = 1.0 + fo * 0.01
	# celeridade, cadencia e movimento
	var cel: float = d.celeridade + _f(bonus, "celeridade_pct")
	d.celeridade = cel
	d.cadencia = (1.0 + curva("cadencia_agi", ag)) * (1.0 + cel) * (1.0 + _f(bonus, "cadencia_pct"))
	d.movimento = (1.0 + curva("movimento_agi", ag)) * (1.0 + d.passo)
	d.esquiva_recarga = 1.0 - curva("esquiva_agi", ag)
	d.recarga_lume = 1.0 - curva("recarga_lume_int", it)
	d.recarga_mult = (1.0 - clampf(_f(bonus, "recarga_habilidades"), 0.0, 0.5)) / (1.0 + cel * _num("celeridade.fator_recargas", 0.5))
	d.recurso_mult = (1.0 + it * _num("recurso.int_por_ponto", 0.01)) * (1.0 + _f(bonus, "recurso_pct") + (maest if maest_efeito == "recurso" else 0.0))
	d.manuseio = (1.0 + curva("manuseio_des", de)) * (1.0 + cel)
	d.precisao = 1.0 - curva("precisao_des", de)
	# critico
	d.critico = minf(_num("critico.teto", 1.0), float(arma.get("critico", 0.05)) + so * _num("critico.sor_chance", 0.003) + _f(mod, "critico") + _f(bonus, "critico_pct") + float(d["critico"]))
	d.critico_itens = pct("critico", _f(bonus, "critico"), nv)
	d.dano_critico = float(arma.get("dano_critico", 1.5)) + so * _num("critico.sor_dano", 0.005) + _f(bonus, "dano_critico") + (maest if maest_efeito == "dano_critico" else 0.0)
	# vampirismo e regeneracao
	d.vampirismo = float(d.vampirismo) + _f(bonus, "vampirismo_pct")
	d.regeneracao = (float(d.vida) * _num("regeneracao.por_vida", 0.005) + vi * _num("regeneracao.por_vit", 0.2) + _f(bonus, "regeneracao")) * (1.0 + _f(bonus, "regeneracao_pct"))
	# resistencias a estados
	d.resistencias = _resistencias(tot, d.tenacidade, bonus)
	# arma basica (so as classes com codigo tem)
	d.dano_min = int(arma.get("dano_min", 0))
	d.dano_max = int(arma.get("dano_max", 0))
	d.intervalo = float(arma.get("intervalo", 0.3)) / d.cadencia
	d.dispersao = float(arma.get("dispersao", 0.0)) * d.precisao
	d.cargas = int(arma.get("cargas", 0))
	d.tempo_recarga = float(arma.get("recarga", 1.0)) / d.manuseio * (1.0 - _f(mod, "recarga_arma"))
	var p_de := float(arma.get("perfeita_de", 0.45))
	var p_ate := float(arma.get("perfeita_ate", 0.68))
	var meio := (p_de + p_ate) / 2.0
	var meia: float = (p_ate - p_de) / 2.0 * (1.0 + so * _num("faixa_perfeita_sor", 0.01) + _f(mod, "faixa"))
	d.perfeita_de = clampf(meio - meia, 0.08, meio)
	d.perfeita_ate = clampf(meio + meia, meio, 0.95)
	d.reforco_mult = 1.7 * (1.0 + _f(mod, "reforco_bonus"))
	d.reforco_atravessa = 2 + int(_f(mod, "reforco_atravessa"))
	d.alivio_perfeita = _f(mod, "alivio")
	# dano contra familias de inimigos (cordeis: "+10% de dano contra Fuliginosos")
	var contra := {}
	for k in bonus:
		if String(k).begins_with("dano_contra_"):
			contra[String(k).trim_prefix("dano_contra_")] = float(bonus[k])
	d.dano_contra = contra
	return d

static func _f(d: Dictionary, k: String) -> float:
	var v = d.get(k, 0.0)
	return float(v) if typeof(v) in [TYPE_INT, TYPE_FLOAT] else 0.0

static func _resistencias(tot: Dictionary, tenacidade: float, bonus: Dictionary) -> Dictionary:
	var r := {}
	var res: Dictionary = dados().get("resistencias", {})
	var teto := float(res.get("teto", 0.8))
	var geral := curva("resistencia_sor", int(tot.get("sor", 1))) + float(bonus.get("res_todos", 0.0))
	var cats: Dictionary = res.get("categorias", {})
	for c in cats:
		var cat: Dictionary = cats[c]
		var base := curva("resistencia_atributo", int(tot.get(cat.get("atributo", ""), 0))) + geral
		if cat.get("tenacidade", false):
			base += tenacidade
		base += float(bonus.get("res_" + c, 0.0))
		for e in cat.get("estados", []):
			r[e] = clampf(base + float(bonus.get("res_" + e, 0.0)), 0.0, teto)
	return r
