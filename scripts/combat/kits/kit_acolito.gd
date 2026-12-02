extends Kit
## Acolito. Recurso: Graca (nunca usa Lume). Vem da reza (R) e dos golpes de bordao;
## fora de luta volta sozinha ate a metade. Toda a classe escala com INT (poder de fe).
## Botao esquerdo: Bordoada. O primeiro golpe varre em arco curto; o segundo estoca com a
## ponta do bordao e solta a luz votiva (projetil "graca" do Codex). Cada golpe que acerta
## da Graca.
## R: Terco de Caminho. Segure para rezar andando devagar: cada conta enche a Graca e a
## dezena inteira (10 contas) abencoa (cura e Graca a mais). Bater, esquivar, usar
## habilidade ou soltar o R interrompe a reza, e a dezena recomeca do Pai-Nosso.
## Habilidades e numeros: data/classe_acolito.json. Linhas:
##   Sacerdote: Bencao, Ao Pe do Leito (Espaco), Vigilia de Cabeceira (segurar a tecla),
##     Pao Repartido (parte da cura salta) e Sacristia Aberta (abrigo; iscas invisiveis).
##     Capelao: Exercito de Velas e Agua da Se (curam e ferem mortos e assombracoes).
##     Profano: Sangue Proprio (socos de corrente; as habilidades custam vida) e Chaga do
##     Sem-Nome (sangramento que pula de inimigo em inimigo).
##   Monge: o Terco de Pau-Ferro troca o basico por socos que passam contas do terco;
##     Palma Firme, Atalho da Serra (Espaco), Jejum de Novico e Mao de Pilao usam contas.
##     Monge de Ferro: Postura de Portao e Voto de Pedra. Asceta: Juizo Final e Terco Cheio.
## Vertentes (data/classe_acolito.json "vertentes", proposta em docs/design/vertentes/acolito.md):
##   Penitencia (dano fisico): Bordao de Juca (bordao e maos batem com o maior entre o poder
##     corpo a corpo e o de fe), Pe do Bordao (o 3o basico racha o chao) e a suprema Oficio
##     de Trevas (6 golpes em volta e o estalo no escuro).
##   Esconjuro (dano de fe): Toque de Finados (a Badalada deixa vulneravel), Reza Brava (fe
##     mais forte com a Graca alta) e a suprema Quebra da Barra (luz da madrugada em area).
##   Misericordia (cura e protecao): Sobra do Caldo (cura que sobra vira escudo) e a suprema
##     Corrente de Oracao (aura que cura, protege e socorre quem cai).
##   Os outros talentos sao so dados (status, ajustes e efeitos lidos pelo Personagem).
## Arte provisoria e pedidos ao Codex: docs/arte/pedidos/skills-acolito.md.

const Zona := preload("res://scripts/combat/kits/acolito_zona.gd")
const SupremaFx := preload("res://scripts/combat/kits/acolito_suprema.gd")

const METAL := Color("#927c58")
const FUNDO := Color("#0e2227")
const TEXTO := Color("#a8c6b9")
const OURO := Color("#ebc888")
const SANGUE := Color("#b0303f")
const AGUA := Color(0.74, 0.9, 1.0)
const INCENSO := Color(0.88, 0.85, 0.76)
const MADRUGADA := Color("#f6c9a0")
## Golpes de bordao e de mao: com o Bordao de Juca (Penitencia), batem com o maior entre o
## poder corpo a corpo e o de fe. O Oficio de Trevas bate assim sempre.
const GOLPES_DE_CORPO := ["bordoada_de_acolito", "badalada_da_matriz", "terco_de_pau_ferro", "sangue_proprio", "palma_firme", "mao_de_pilao", "juizo_final"]
const ESTADOS_RUINS := ["lento", "atordoado", "derrubado", "preso", "provocado", "sangrando", "queimando", "envenenado", "vulneravel", "cego", "marcado"]
## Mortos, assombracoes e crias dos Antigos que ja existem no prologo (o Cobrador e um
## Faminto, nao um morto: nao entra). Inimigos novos entram pelo grupo "assombracoes".
const SOBRENATURAIS := ["fuliginoso", "devedor"]

var _tempo := 0.0
var _cd_basico := 0.0
var _combo := 0
var _combo_t := 0.0
var _sem_luta := 99.0
var _teste_dur := 0.0

# Terco de Caminho (R)
var rezando := false
var _contas_reza := 0
var _conta_t := 0.0
var _reza_forcada := 0.0
var _reza_fx: Node2D

# Monge: contas do terco
var contas := 0
var _sem_soco := 0.0
var _queda_t := 0.0
var _fantasma_t := 0.0
# Monge de Ferro
var postura := false
var _parado_t := 0.0
var _voto_t := 0.0
var _voto_acumulado := 0.0
var _voto_tique := 0.0
var _voto_fx: Node2D

# Sacerdote
var _vigilia := {}
var _sacristia := {}
var _bonus_golpe := 0.0
# Capelao: barreira do Exercito de Velas (grau 3)
var _barreira := {}
# Escapulario Bento (grau 3): instance_id -> {alvo, t}
var _escapularios := {}
# Profano: instance_id -> {alvo, t}
var _chagas := {}
var _vela = null

# Joelho Calejado: vida maxima a mais (ver _aplicar_vida_extra)
var _hp_visto := -1
var _max_visto := -1

# Vertentes: Pe do Bordao conta os basicos que acertam; as supremas guardam o estado aqui
var _pancadas := 0
var _trevas := {}
var _claro := {}
var _corrente := {}

func configurar() -> void:
	_parar_reza()
	contas = 0
	_combo = 0
	postura = false
	_parado_t = 0.0
	_voto_t = 0.0
	_voto_acumulado = 0.0
	_dissipar(_voto_fx)
	_voto_fx = null
	if not _vigilia.is_empty():
		_dissipar(_vigilia.get("fx"))
	_vigilia = {}
	_fim_sacristia(false)
	_barreira = {}
	_escapularios = {}
	_chagas = {}
	_bonus_golpe = 0.0
	if _fantasma_t > 0.0 and p:
		p.collision_mask |= Combat.LAYER_INIMIGO
	_fantasma_t = 0.0
	_fim_trevas(false)
	_fim_claro()
	_fim_corrente()
	_pancadas = 0
	if not Events.actor_died.is_connected(_on_morte):
		Events.actor_died.connect(_on_morte)
	_aplicar_vida_extra()
	recurso = minf(recurso, recurso_max())

func atualizar() -> void:
	_aplicar_vida_extra()
	recurso = minf(recurso, recurso_max())
	contas = mini(contas, _contas_max())

# --- numeros ----------------------------------------------------------------------------
## Parametro de uma passiva so quando aprendida (Personagem.param devolve o grau 1 sempre).
func _p(id: String, chave: String, padrao: Variant) -> Variant:
	return param(id, chave, padrao) if grau(id) > 0 else padrao

func _f(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao))

func _linha() -> String:
	return String(Personagem.data.get("linha", ""))

func _final() -> String:
	return String(Personagem.data.get("final", ""))

func _monge() -> bool:
	return grau("terco_de_pau_ferro") > 0 and _linha() == "monge"

func _profano() -> bool:
	return grau("sangue_proprio") > 0 and _final() == "profano"

func _ferro() -> bool:
	return grau("postura_de_portao") > 0 and _final() == "monge_de_ferro"

func _contas_max() -> int:
	return int(_p("terco_cheio", "contas_max", param("terco_de_pau_ferro", "contas_max", 10)))

## Talento aprendido e da vertente escolhida agora.
func _talento(id: String) -> bool:
	return grau(id) > 0 and String(Personagem.info_habilidade(id).get("linha", "")) == String(Personagem.data.get("vertente", ""))

## Parametro de um talento so quando ele vale (aprendido, na vertente atual).
func _tal(id: String, chave: String, padrao: Variant) -> Variant:
	return param(id, chave, padrao) if _talento(id) else padrao

## Escala do dano e da cura. Bordao de Juca: golpes de bordao e de mao usam o maior entre o
## poder corpo a corpo (FOR, Ataque, dano fisico) e o de fe; o Oficio de Trevas, sempre.
## Reza Brava: com a Graca alta, o que escala com a fe fica mais forte.
func mult(id: String) -> float:
	var m := super.mult(id)
	if id == "oficio_de_trevas" or (id in GOLPES_DE_CORPO and _talento("bordao_de_juca")):
		m = maxf(float(p.st.mult_corpo), float(p.st.mult_lume))
	if _talento("reza_brava") and String(Personagem.habilidade(id).get("escala", "")) == "fe":
		if recurso >= recurso_max() * _f("reza_brava", "limiar", 0.7) - 0.001:
			m *= 1.0 + _f("reza_brava", "forca", 0.0)
	return m

func _efeito_de(id: String, padrao := "circulo") -> String:
	return String(Personagem.habilidade(id).get("efeito", padrao))

func _primeiro(alvos: Array) -> Node:
	for a in alvos:
		if _valido(a):
			return a
	return null

func _valido(a) -> bool:
	return a != null and is_instance_valid(a) and a.alive

func _vivo() -> bool:
	return p != null and is_instance_valid(p) and p.alive

## Duracao de zona: o teste dos kits encurta para nao sujar a medida da habilidade seguinte.
func _dur(s: float) -> float:
	return minf(s, _teste_dur) if _teste_dur > 0.0 else s

func _dir_valida(d: Vector2) -> Vector2:
	return d.normalized() if d.length_squared() > 0.0001 else Vector2.RIGHT.rotated(p.facing * PI / 4.0)

func recurso_nome() -> String:
	return "Graça"

## Mortos, assombracoes e crias dos Antigos: a luz da vela, o incenso e a agua benta
## pesam mais neles (pedido de infra: marcar os inimigos pelo grupo "assombracoes").
func _sobrenatural(a) -> bool:
	if not _valido(a):
		return false
	if a.is_in_group("assombracoes") or a.is_in_group("mortos"):
		return true
	var k = a.get("kind")
	return k != null and String(k) in SOBRENATURAIS

## Aliados (o jogador incluso) no circulo, sem as iscas invisiveis da Sacristia.
func _aliados_de(centro: Vector2, raio: float) -> Array:
	return aliados(centro, raio).filter(func(a): return not a.has_meta("isca_acolito"))

## O aliado mais perto do mouse, a ate `busca` px dele (pode ser o proprio Acolito).
func _aliado_perto(alvo: Vector2, busca: float, sem_mim := false) -> Node:
	var melhor: Node = null
	var dist := INF
	for a in _aliados_de(alvo, busca):
		if sem_mim and a == p:
			continue
		var d: float = a.global_position.distance_to(alvo)
		if d < dist:
			dist = d
			melhor = a
	return melhor

# --- dano, cura e custo -----------------------------------------------------------------
## Dano do kit. A Sacristia Aberta (grau 3) reforca o primeiro golpe depois do abrigo, em
## todos que ele acerta (`golpe_de_mao` false: tique de zona, que nem gasta nem recebe esse
## reforco). `fator(alvo) -> float` muda o dano por alvo (mortos e assombracoes).
func _bater(alvos: Array, d: int, de: Vector2, forca := 0.0, rolar := true, golpe_de_mao := true, fator := Callable()) -> int:
	var reforco := 1.0 + (_bonus_golpe if golpe_de_mao else 0.0)
	var n := 0
	for a in alvos:
		if not _valido(a):
			continue
		var dd := int(round(d * reforco * (float(fator.call(a)) if fator.is_valid() else 1.0)))
		var c := critico(dd) if rolar else [dd, false]
		a.take_damage(c[0], p, c[1], Combat.empurrao(de, a, forca) if forca != 0.0 else Vector2.ZERO)
		n += 1
	if n > 0:
		_sem_luta = 0.0
		if _bonus_golpe > 0.0 and golpe_de_mao:
			_bonus_golpe = 0.0
			Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Saiu do abrigo!", cor())
	return n

func _mult_cura() -> float:
	return 1.0 + float(_p("ronda_de_enfermaria", "bonus", 0.0))

## Cura do Acolito (`q` ja com o poder de fe). Ronda de Enfermaria deixa mais forte (mais
## ainda em quem esta abaixo de 30% da vida); Pao Repartido manda parte ao mais ferido.
func _curar(a: Node, q: float, repartir := true) -> void:
	if not _valido(a):
		return
	var m := _mult_cura()
	var ferido := float(_p("ronda_de_enfermaria", "ferido", 0.0))
	if ferido > 0.0 and a.hp < a.max_hp * _f("ronda_de_enfermaria", "limiar", 0.3):
		m *= 1.0 + ferido
	var total := int(round(q * m))
	if total <= 0:
		return
	var falta: int = maxi(0, a.max_hp - a.hp)
	curar(a, total)
	if _talento("sobra_do_caldo"):
		_sobra_do_caldo(a, total, falta)
	if repartir and grau("pao_repartido") > 0 and _linha() == "sacerdote":
		_repartir(a, total)

## Sobra do Caldo (Misericordia): a cura que passa da vida maxima vira escudo, ate o teto
## (fracao da vida maxima de quem foi curado, contando o escudo que ele ja tem).
func _sobra_do_caldo(a: Node, total: int, falta: int) -> void:
	if not _valido(a):
		return
	# a mesma conta do Kit.curar: cura causada x cura recebida (so no proprio Acolito)
	var q := int(round(total * float(p.st.get("cura_causada", 1.0)) * (float(p.st.cura_recebida) if a == p else 1.0)))
	var sobra := q - falta
	if sobra <= 0:
		return
	var id := "sobra_do_caldo"
	var tem: float = a.valor_estado("escudo") if a.tem_estado("escudo") else 0.0
	var soma := minf(float(sobra), a.max_hp * _f(id, "teto", 0.1) - tem)
	if soma >= 1.0:
		a.aplicar_estado("escudo", _f(id, "escudo_dur", 5.0), round(soma), p)

## Pao Repartido: parte da cura salta para o aliado mais ferido perto de quem foi curado;
## sem ninguem, vira escudo no Sacerdote. No grau 3 o Sacerdote tambem recebe a parte.
func _repartir(a: Node, total: int) -> void:
	var id := "pao_repartido"
	var parte := int(round(total * _f(id, "parte", 0.15)))
	if parte <= 0:
		return
	var outro: Node = null
	var pior := 1.0
	for b in _aliados_de(a.global_position, _f(id, "raio", 220.0)):
		if b == a or b.hp >= b.max_hp:
			continue
		var fr := float(b.hp) / float(maxi(1, b.max_hp))
		if fr < pior:
			pior = fr
			outro = b
	if outro != null:
		curar(outro, parte)
	else:
		# sem ninguem ferido, vira escudo; o escudo do Sacerdote nao passa do teto por aqui
		# (sem o teto, cura em quem ja esta cheio empilhava escudo sem fim)
		var tem := p.valor_estado("escudo") if p.tem_estado("escudo") else 0.0
		var soma := minf(float(parte), p.max_hp * _f(id, "teto", 0.1) - tem)
		if soma >= 1.0:
			p.aplicar_estado("escudo", _f(id, "escudo_dur", 4.0), round(soma), p)
	if _f(id, "a_si", 0.0) > 0.0 and a != p and outro != p:
		curar(p, parte)

func _escudo(a: Node, valor: float, dur: float) -> void:
	if _valido(a) and valor > 0.0:
		a.aplicar_estado("escudo", dur, round(valor * _mult_cura()), p)

## Paga recarga e Graca. No Profano (Sangue Proprio), paga com a propria vida.
func _pagar(id: String, custo: float) -> bool:
	if _profano():
		if not p.estado_recarga(id).pronta:
			return false
		if not _sangue_basta():
			return false
		if not pronta(id):
			return false
		_sangrar(custo * _f("sangue_proprio", "custo_vida", 0.005))
		return true
	return pagar(id, custo)

func _sangue_basta() -> bool:
	if p.hp < p.max_hp * _f("sangue_proprio", "piso", 0.15):
		Events.toast.emit("Sangue fraco demais para pagar")
		return false
	return true

## Tira uma fracao da vida atual (nunca mata). O numero sobe pela HUD do dano.
func _sangrar(fracao: float) -> void:
	var q := mini(maxi(1, int(round(p.hp * fracao))), p.hp - 1)
	if q <= 0:
		return
	p.hp -= q
	Events.actor_damaged.emit(p, q, false)

func _limpar(a: Node, n: int) -> void:
	if not _valido(a):
		return
	var tirados := 0
	for e in ESTADOS_RUINS:
		if tirados >= n:
			return
		if a.tem_estado(e):
			a.remover_estado(e)
			tirados += 1

func _dissipar(e) -> void:
	if e != null and is_instance_valid(e):
		if e.has_method("dissipar"):
			e.dissipar()
		else:
			e.queue_free()

# --- ganchos ------------------------------------------------------------------------------
func arma_em_punho() -> bool:
	return not _vigilia.is_empty() or _voto_t > 0.0 or postura or not _trevas.is_empty()

func mult_velocidade() -> float:
	if _voto_t > 0.0:
		return 0.0
	if not _trevas.is_empty():
		return _f("oficio_de_trevas", "velocidade", 0.6)
	if not _vigilia.is_empty():
		return _f("vigilia_de_cabeceira", "velocidade", 0.4)
	if rezando:
		return float(_p("pe_de_romeiro", "velocidade", _f("terco_de_caminho", "velocidade", 0.5)))
	return 1.0

func alcance_basico() -> float:
	if _profano():
		return _f("sangue_proprio", "alcance", 80.0)
	if _monge():
		return _f("terco_de_pau_ferro", "alcance", 80.0)
	return _f("bordoada_de_acolito", "alcance", 80.0)

func ao_esquivar() -> void:
	if rezando and float(_p("pe_de_romeiro", "espaco", 0.0)) <= 0.0:
		_parar_reza()
	if _voto_t > 0.0:
		_fim_voto()
	_parado_t = 0.0

func ao_receber_dano(quantidade: int, fonte: Node, continuo := false) -> int:
	if quantidade <= 0:
		return quantidade
	_sem_luta = 0.0
	var m := 1.0
	if rezando:
		m *= 1.0 - float(_p("joelho_calejado", "reza_reducao", 0.0))
	if _monge() and contas >= int(_p("jejum_de_novico", "limiar", 5)):
		m *= 1.0 - float(_p("jejum_de_novico", "reducao", 0.0))
	if postura:
		m *= 1.0 - _f("postura_de_portao", "reducao", 0.2)
		if not continuo:
			_devolver(quantidade, fonte)
	if _voto_t > 0.0:
		_voto_acumulado += quantidade
		m *= 1.0 - _f("voto_de_pedra", "reducao", 0.8)
	return maxi(0, int(round(quantidade * m)))

## Postura de Portao: quem bate de perto leva de volta parte do golpe.
func _devolver(quantidade: int, fonte: Node) -> void:
	if not _valido(fonte) or fonte == p or not ("team" in fonte) or fonte.team == p.team:
		return
	if fonte.global_position.distance_to(pos()) > _f("postura_de_portao", "alcance_devolve", 100.0):
		return
	var d := int(round(quantidade * _f("postura_de_portao", "devolve", 0.25)))
	if d > 0:
		fonte.take_damage(d, p, false, Combat.empurrao(pos(), fonte, 80.0))

## Kit.ao_matar ainda nao e chamado pelo Player: o kit ouve a morte direto.
func _on_morte(ator: Node, _killer: Node) -> void:
	if p == null or not is_instance_valid(p) or p.kit != self:
		if Events.actor_died.is_connected(_on_morte):
			Events.actor_died.disconnect(_on_morte)
		return
	if ator == null:
		return
	if ator == p:
		_ao_cair()
		return
	var iid := ator.get_instance_id()
	if _chagas.has(iid):
		_chagas.erase(iid)
		if _profano() and _f("chaga_do_sem_nome", "contagio", 0.0) > 0.0:
			var onde: Vector2 = ator.global_position
			for a in Combat.alvos_circulo(arvore(), onde, _f("chaga_do_sem_nome", "raio_contagio", 140.0), TEAM_ALVO):
				_ferir_chaga("chaga_do_sem_nome", a)
				_elo(onde + Vector2(0, -24), a.global_position + Vector2(0, -28))

## O Acolito caiu. O kit para de ser chamado ate ele levantar, entao nada do que ele
## sustentava (reza, vigilia, voto, postura) pode seguir depois (o voto prendia o jogador
## parado no ponto de volta pelo tempo que faltava).
func _ao_cair() -> void:
	_parar_reza()
	_fim_vigilia()
	_voto_acumulado = 0.0
	if _voto_t > 0.0:
		_fim_voto()
	postura = false
	_parado_t = 0.0
	_fim_trevas(false)
	_fim_corrente()

# --- tick ---------------------------------------------------------------------------------
func tick(delta: float, inp: PlayerInput) -> void:
	_tempo += delta
	_cd_basico = maxf(0.0, _cd_basico - delta)
	_combo_t -= delta
	if _combo_t <= 0.0:
		_combo = 0
	_sem_luta += delta
	if _fantasma_t > 0.0:
		_fantasma_t -= delta
		if _fantasma_t <= 0.0:
			p.collision_mask |= Combat.LAYER_INIMIGO
	_tick_reza(delta, inp)
	if not rezando and not _profano():
		var teto := _f("terco_de_caminho", "teto_fora", 0.5) * recurso_max()
		if _sem_luta >= _f("terco_de_caminho", "fora_de_luta", 4.0) and recurso < teto:
			ganhar(minf(_f("terco_de_caminho", "regen_fora", 11.0) * delta, teto - recurso))
	_tick_contas(delta)
	_tick_postura(delta)
	_tick_voto(delta)
	_tick_vigilia(delta, inp)
	_tick_escapularios(delta)
	_tick_sacristia(delta)
	_tick_barreira()
	_tick_chagas(delta)
	_tick_trevas(delta)
	_tick_claro()
	_tick_corrente(delta)
	_hp_visto = p.hp
	_max_visto = p.max_hp

# --- Terco de Caminho (R) -------------------------------------------------------------------
func _tick_reza(delta: float, inp: PlayerInput) -> void:
	if not rezando:
		if inp.just("recarregar") and _vigilia.is_empty() and p.pode_agir():
			_iniciar_reza()
		return
	_reza_forcada = maxf(0.0, _reza_forcada - delta)
	if not inp.segurando("recarregar") and _reza_forcada <= 0.0:
		_parar_reza()
		return
	if _reza_fx != null and is_instance_valid(_reza_fx):
		_reza_fx.global_position = pos() + Vector2(0, -20)
	if _f("joelho_calejado", "firme", 0.0) > 0.0 and grau("joelho_calejado") > 0:
		p.knockback = Vector2.ZERO
	_conta_t += delta
	var passo := _f("terco_de_caminho", "conta", 0.4)
	if _conta_t >= passo:
		_conta_t -= passo
		_passar_conta()

func _iniciar_reza() -> void:
	rezando = true
	_contas_reza = 0
	_conta_t = 0.0
	_reza_fx = Fx.manter(mundo(), "circulo", pos() + Vector2(0, -20), Vector2.RIGHT, 70.0, 99.0, cor())

func _parar_reza() -> void:
	rezando = false
	_contas_reza = 0
	_conta_t = 0.0
	_reza_forcada = 0.0
	_dissipar(_reza_fx)
	_reza_fx = null

## Uma conta do terco: Graca (no Profano, estanca o sangue e cura um pouco).
func _passar_conta() -> void:
	_contas_reza += 1
	if _profano():
		p.remover_estado("sangrando")
		curar(p, int(round(p.max_hp * _f("sangue_proprio", "reza_cura", 0.01))))
	else:
		ganhar(_f("terco_de_caminho", "graca_conta", 5.0))
	if _contas_reza >= int(_f("terco_de_caminho", "contas", 10.0)):
		_dezena()

## A dezena inteira: bencao pequena (cura e Graca a mais). Conta como mecanica bem feita.
func _dezena() -> void:
	_contas_reza = 0
	if not _profano():
		ganhar(_f("terco_de_caminho", "dezena_graca", 10.0))
	_curar(p, p.max_hp * _f("terco_de_caminho", "dezena_cura", 0.04))
	efeito("prece", pos() + Vector2(0, -36), Vector2.UP, 88.0)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 12), "Dezena!", cor())
	praticou("mecanica")

func teste_mecanica() -> void:
	_parar_reza()
	_iniciar_reza()
	_reza_forcada = 0.5
	_contas_reza = int(_f("terco_de_caminho", "contas", 10.0)) - 1
	_passar_conta()

# --- ataque basico --------------------------------------------------------------------------
func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _cd_basico > 0.0 or not _vigilia.is_empty() or not _trevas.is_empty():
		return
	if rezando:
		_parar_reza()
	dir = _dir_valida(dir)
	if _profano():
		_soco_de_corrente(dir)
	elif _monge():
		_soco(dir)
	else:
		_bordoada(dir)

## Bordoada: o primeiro golpe varre um arco curto; o segundo estoca e solta a luz votiva.
func _bordoada(dir: Vector2) -> void:
	var id := "bordoada_de_acolito"
	_cd_basico = float(p.st.intervalo)
	_combo_t = 0.9
	var d := int(round(randi_range(int(p.st.dano_min), int(p.st.dano_max)) * mult(id)))
	golpe(dir, 0.22, 0.4)
	if _combo % 2 == 0:
		efeito("corte", pos() + dir * 34.0 + Vector2(0, -22), dir, 84.0)
		var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 80.0), _f(id, "meio_angulo", 1.0), TEAM_ALVO)
		if _bater(alvos, d, pos(), 30.0) > 0:
			_acertou_bordao()
			_pe_do_bordao(_primeiro(alvos), d)
	else:
		# a estocada fere quem esta na linha da ponta; a luz votiva sai da ponta e segue
		var alcance := _f(id, "alcance", 80.0)
		efeito("estocada", mao(dir) + dir * 24.0, dir, 76.0)
		var na_ponta := Combat.alvos_linha(arvore(), pos(), dir, alcance, 14.0, TEAM_ALVO)
		var ja := [_bater(na_ponta, d, pos(), _f(id, "empurrao", 90.0)) > 0]
		if ja[0]:
			_acertou_bordao()
			_pe_do_bordao(_primeiro(na_ponta), d)
		var d_golpe := d
		d = int(round(d * (1.0 + _bonus_golpe)))
		_bonus_golpe = 0.0
		var c := critico(d)
		var pr := projetil(dir, c[0], "graca", _f(id, "velocidade", 565.0), _f(id, "vida", 0.42), int(_f(id, "atravessa", 1.0)), c[1])
		pr.position = pos() + dir * alcance
		pr.knock = _f(id, "empurrao", 90.0)
		# quem ja levou a ponta do bordao nao leva a luz tambem (nascia em cima de quem
		# estava a uns 80 px e acertava duas vezes)
		for a in na_ponta:
			pr._hit[a] = true
		pr.ao_acertar = func(a, _d):
			if not ja[0]:
				ja[0] = true
				_acertou_bordao()
				_pe_do_bordao(a, d_golpe)
	_combo += 1

func _acertou_bordao() -> void:
	_sem_luta = 0.0
	if not _profano():
		ganhar(_f("bordoada_de_acolito", "graca", 3.0))

## Terco de Pau-Ferro (Monge): combo de 3 socos; cada soco que acerta passa uma conta.
func _soco(dir: Vector2) -> void:
	var id := "terco_de_pau_ferro"
	var rapido := 1.0
	if contas >= _contas_max():
		rapido += float(_p("terco_cheio", "rapido", 0.0))
	_cd_basico = _f(id, "intervalo", 0.3) / float(p.st.cadencia) / rapido
	_combo_t = 0.8
	var n := _combo % 3
	golpe(dir, 0.18, 0.35)
	var d := int(round(randi_range(int(param(id, "dano_min", 13)), int(param(id, "dano_max", 16))) * mult(id)))
	var forca := _f(id, "empurrao_final", 80.0) if n == 2 else 0.0
	efeito("estocada", pos() + dir * 32.0 + Vector2(0, -24), dir, 84.0 if n == 2 else 62.0)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 80.0), _f(id, "meio_angulo", 0.9), TEAM_ALVO)
	if _bater(alvos, d, pos(), forca) > 0:
		_sem_soco = 0.0
		_pe_do_bordao(_primeiro(alvos), d)
		var ganho := 1
		if n == 2 and float(_p("terco_cheio", "dobra", 0.0)) > 0.0:
			ganho = 2
		_ganhar_contas(ganho)
		ganhar(_f(id, "graca", 2.0))
		var cura_soco := float(_p("jejum_de_novico", "cura_soco", 0.0))
		if cura_soco > 0.0 and contas >= int(_p("jejum_de_novico", "limiar", 5)):
			curar(p, int(round(p.max_hp * cura_soco)))
		if _ferro():
			for a in alvos:
				if _valido(a):
					a.aplicar_estado("provocado", _f("postura_de_portao", "provoca", 3.0), 0.0, p)
	_combo += 1

func _ganhar_contas(n: int) -> void:
	var antes := contas
	contas = mini(_contas_max(), contas + n)
	_sem_soco = 0.0
	_queda_t = 0.0
	if contas >= _contas_max() and antes < contas:
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Terço cheio!", OURO)

func _tick_contas(delta: float) -> void:
	if contas <= 0:
		return
	_sem_soco += delta
	if _sem_soco < _f("terco_de_pau_ferro", "fora", 4.0):
		return
	_queda_t += delta
	var passo := 1.0 / maxf(0.1, _f("terco_de_pau_ferro", "queda", 1.0))
	while _queda_t >= passo and contas > 0:
		_queda_t -= passo
		contas -= 1

## Sangue Proprio (Profano): socos de corrente que fazem sangrar.
func _soco_de_corrente(dir: Vector2) -> void:
	var id := "sangue_proprio"
	_cd_basico = _f(id, "intervalo", 0.42) / float(p.st.cadencia)
	_combo_t = 0.8
	golpe(dir, 0.22, 0.4)
	var d := int(round(randi_range(int(param(id, "dano_min", 16)), int(param(id, "dano_max", 20))) * mult(id)))
	var e := efeito("estocada", pos() + dir * 34.0 + Vector2(0, -24), dir, 78.0)
	if e:
		e.modulate = Color(1.0, 0.55, 0.55)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 80.0), _f(id, "meio_angulo", 0.9), TEAM_ALVO)
	if _bater(alvos, d, pos(), 0.0) <= 0:
		return
	_pe_do_bordao(_primeiro(alvos), d)
	var com_chaga := false
	var sangra := _f(id, "sangra", 3.0) * mult(id)
	for a in alvos:
		if not _valido(a):
			continue
		a.aplicar_estado("sangrando", _f(id, "sangra_dur", 3.0), sangra, p)
		if _chagas.has(a.get_instance_id()):
			com_chaga = true
	if com_chaga:
		curar(p, int(round(p.max_hp * _f(id, "cura_chaga", 0.01))))

# --- habilidades ------------------------------------------------------------------------------
func usar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, _inp: PlayerInput) -> bool:
	var tipo: String = Personagem.habilidade(id).get("tipo", "")
	if not _vigilia.is_empty() and tipo != "posicionamento":
		return false  # velando: so o Espaco funciona
	if not _trevas.is_empty() and tipo != "posicionamento":
		return false  # no Oficio de Trevas o bordao esta ocupado
	var ok := _despachar(id, acao, _dir_valida(dir_mov), _dir_valida(aim_dir), alvo)
	if ok:
		var espaco_livre := tipo == "posicionamento" and float(_p("pe_de_romeiro", "espaco", 0.0)) > 0.0
		if rezando and not espaco_livre:
			_parar_reza()
		if tipo == "posicionamento":
			_parado_t = 0.0
			if _voto_t > 0.0:
				_fim_voto()
	return ok

func _despachar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2) -> bool:
	match id:
		"vela_de_novena":
			return _vela_de_novena(id, aim_dir, alvo)
		"badalada_da_matriz":
			return _badalada(id, aim_dir)
		"escapulario_bento":
			return _escapulario(id, alvo)
		"turibulo_aceso":
			return _turibulo(id, aim_dir, alvo)
		"bencao_do_sacerdote":
			return _bencao(id, aim_dir)
		"ao_pe_do_leito":
			return _ao_pe_do_leito(id, dir_mov, alvo)
		"vigilia_de_cabeceira":
			return _vigilia_inicia(id, acao, aim_dir, alvo)
		"sacristia_aberta":
			return _sacristia_abre(id)
		"exercito_de_velas":
			return _exercito(id)
		"agua_da_se":
			return _agua_da_se(id, aim_dir)
		"chaga_do_sem_nome":
			return _chaga(id, aim_dir)
		"palma_firme":
			return _palma(id, aim_dir)
		"atalho_da_serra":
			return _atalho(id, dir_mov)
		"mao_de_pilao":
			return _mao_de_pilao(id, aim_dir)
		"voto_de_pedra":
			return _voto(id, aim_dir)
		"juizo_final":
			return _juizo(id, aim_dir)
		# supremas das vertentes (tecla Z; acao "suprema" ou "")
		"oficio_de_trevas":
			return _oficio_de_trevas(id, aim_dir)
		"quebra_da_barra":
			return _quebra_da_barra(id, aim_dir)
		"corrente_de_oracao":
			return _corrente_de_oracao(id, aim_dir)
	return false

func teste_habilidade(id: String, alvo: Vector2) -> bool:
	var dir := _dir_valida(alvo - pos())
	var ok := false
	_teste_dur = 1.2
	match id:
		"vela_de_novena":
			# fincada perto dos pes, para a luz curar o proprio Acolito
			ok = usar(id, "", dir, dir, pos() + dir * 40.0, PlayerInput.new())
		"vigilia_de_cabeceira":
			ok = usar(id, "", dir, dir, alvo, PlayerInput.new())
			if ok:
				_vigilia.forcado = 1.5
		"palma_firme":
			contas = mini(_contas_max(), 5)
			ok = usar(id, "", dir, dir, alvo, PlayerInput.new())
		"mao_de_pilao", "juizo_final":
			contas = _contas_max()
			recurso = recurso_max()
			ok = usar(id, "", dir, dir, alvo, PlayerInput.new())
		"turibulo_aceso", "exercito_de_velas", "sacristia_aberta", "voto_de_pedra", "chaga_do_sem_nome":
			ok = usar(id, "", dir, dir, alvo, PlayerInput.new())
		"oficio_de_trevas", "quebra_da_barra", "corrente_de_oracao":
			# as supremas encurtam para caber na medida do teste (ver _dur)
			ok = usar(id, "suprema", dir, dir, alvo, PlayerInput.new())
		_:
			_teste_dur = 0.0
			return false
	_teste_dur = 0.0
	return ok

# --- base ----------------------------------------------------------------------------------
## Vela de Novena: finca a vela no ponto do mouse; a luz cura aliados e queima mortos.
func _vela_de_novena(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 25.0)):
		return false
	var onde := no_alcance(alvo, _f(id, "alcance", 260.0))
	golpe(_dir_valida(onde - pos()), 0.25, 0.3)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_vela_acende(id, onde, _dur(_f(id, "duracao", 5.0)))
	return true

func _vela_acende(id: String, onde: Vector2, dur: float) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	if _vela != null and is_instance_valid(_vela):
		_vela.encerrar()
	var raio := _f(id, "raio", 90.0)
	var m := mult(id)
	var cura := _f(id, "cura", 10.0) * 0.5 * m
	var queima := int(round(_f(id, "queima", 12.0) * 0.5 * m))
	var devolve := _f(id, "devolve", 0.0)
	var z = Zona.new()
	z.estilo = "vela"
	z.raio = raio
	z.duracao = dur
	z.cor = cor()
	z.intervalo = 0.5
	z.ao_tique = func():
		if not _vivo():
			return
		for a in _aliados_de(onde, raio):
			_curar(a, cura)
		for a in Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO):
			if _sobrenatural(a):
				_bater([a], queima, onde, 0.0, false, false)
	if devolve > 0.0:
		z.ao_fim = func():
			if _vivo():
				ganhar(devolve)
	z.position = onde
	mundo().add_child(z)
	_vela = z
	efeito("circulo", onde + Vector2(0, -raio * 0.33), Vector2.RIGHT, raio * 2.0)

## Badalada da Matriz: o bordao bate no chao como o badalo; fere, empurra e deixa lento.
func _badalada(id: String, dir: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 18.0)):
		return false
	golpe(dir, 0.3, 0.3)
	preparo("repulsao", mao(dir), Vector2.UP, 58.0, 0.09)
	_badalada_bate(id)
	return true

func _badalada_bate(id: String) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var raio := _f(id, "raio", 118.0)
	var centro := pos()
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	_bater(alvos, dano(id), centro, _f(id, "empurrao", 370.0))
	var atordoa := _f(id, "atordoa", 0.0)
	for a in alvos:
		if not _valido(a):
			continue
		if atordoa > 0.0 and not a.resiste_controle:
			a.aplicar_estado("atordoado", atordoa, 0.0, p)
		a.aplicar_estado("lento", atordoa + _f(id, "lento_dur", 1.5), _f(id, "lento", 0.4), p)
	# Toque de Finados (Esconjuro): quem ouve o sino fica vulneravel; mortos e assombracoes, o dobro
	var vul := float(_tal("toque_de_finados", "vulneravel", 0.0))
	if vul > 0.0:
		var vdur := float(_tal("toque_de_finados", "vulneravel_dur", 4.0))
		for a in alvos:
			if _valido(a):
				a.aplicar_estado("vulneravel", vdur, vul * (2.0 if _sobrenatural(a) else 1.0), p)
	_quatro_raios(centro, raio)
	Events.screen_shake.emit(5.0)

## Os quatro raios de "repulsao" do Codex nos pontos cardeais do circulo.
func _quatro_raios(centro: Vector2, raio: float, tinta := Color.WHITE) -> void:
	for i in 4:
		var direcao := Vector2.from_angle(i * PI / 2.0)
		var e := efeito("repulsao", centro + direcao * Vector2(0.5, 0.3) * raio + Vector2(0, -12), direcao, raio)
		if e and tinta != Color.WHITE:
			e.modulate = tinta

## Escapulario Bento: escudo no aliado mais perto do mouse (sem aliado, no Acolito).
func _escapulario(id: String, alvo: Vector2) -> bool:
	var quem := _aliado_perto(alvo, _f(id, "busca", 140.0))
	if quem == null:
		quem = p
	if not _pagar(id, _f(id, "custo", 22.0)):
		return false
	var dir := _dir_valida(quem.global_position - pos())
	golpe(dir, 0.25, 0.3)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_escapulario_poe(id, quem)
	return true

func _escapulario_poe(id: String, quem: Node) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not _valido(quem):
		return
	var dur := _f(id, "duracao", 6.0)
	_escudo(quem, _f(id, "escudo", 40.0) * mult(id), dur)
	efeito("guarda", quem.global_position + Vector2(0, -30), Vector2.RIGHT, 80.0)
	if _f(id, "estouro", 0.0) > 0.0:
		_escapularios[quem.get_instance_id()] = {"alvo": quem, "t": dur}

## Escapulario (grau 3): quando o escudo se gasta, empurra os inimigos em volta.
func _tick_escapularios(delta: float) -> void:
	if _escapularios.is_empty():
		return
	var id := "escapulario_bento"
	for k in _escapularios.keys():
		var e: Dictionary = _escapularios[k]
		e.t -= delta
		var a = e.alvo
		if not _valido(a) or e.t <= 0.0:
			_escapularios.erase(k)
		elif not a.tem_estado("escudo"):
			_escapularios.erase(k)
			# so estoura gasto: o escudo que venceu pelo tempo (no mesmo instante em que
			# esta conta zera) sai sem empurrar
			if e.t <= 0.15:
				continue
			var centro: Vector2 = a.global_position
			var raio := _f(id, "raio_estouro", 100.0)
			for b in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
				b.knockback += Combat.empurrao(centro, b, _f(id, "empurrao", 380.0))
			_quatro_raios(centro, raio)

## Turibulo Aceso: a nuvem de incenso cai a frente; fere, cega e cura quem e aliado.
func _turibulo(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 25.0)):
		return false
	var onde := no_alcance(alvo, _f(id, "alcance", 220.0))
	var raio := _f(id, "raio", 110.0)
	var atraso := _f(id, "aviso", 0.32)
	var nuvem := _dur(_f(id, "nuvem", 0.0))
	golpe(dir, 0.3, 0.35)
	preparo("rolamento", mao(dir), dir, 58.0, 0.09)
	var t := aviso("circle", onde, atraso, func(): _turibulo_cai(id, onde, raio, nuvem), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, INCENSO)
	Fx.preparar(t, "circulo", onde, Vector2.RIGHT, 58.0, atraso, cor())
	return true

func _turibulo_cai(id: String, onde: Vector2, raio: float, nuvem: float) -> void:
	if not _vivo():
		return
	var d := dano(id)
	var mult_morto := _f(id, "mult_morto", 1.5)
	var alvos := Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO)
	_bater(alvos, d, onde, 60.0, true, true, func(a): return mult_morto if _sobrenatural(a) else 1.0)
	for a in alvos:
		if _valido(a):
			a.aplicar_estado("cego", _f(id, "cego", 3.0), 0.0, p)
	var cura := _f(id, "cura", 28.0) * mult(id)
	for a in _aliados_de(onde, raio):
		_curar(a, cura)
	efeito("circulo", onde + Vector2(0, -raio * 0.33), Vector2.RIGHT, raio * 2.0)
	var fumo := efeito("rolamento", onde + Vector2(0, -20), Vector2.RIGHT, raio * 1.3)
	if fumo:
		fumo.modulate = INCENSO
	if nuvem > 0.0:
		var dps := int(round(_f(id, "nuvem_dano", 15.0) * 0.5 * mult(id)))
		var z = Zona.new()
		z.estilo = "incenso"
		z.raio = raio
		z.duracao = nuvem
		z.intervalo = 0.5
		z.ao_tique = func():
			if _vivo():
				_bater(Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO), dps, onde, 0.0, false, false)
		z.position = onde
		mundo().add_child(z)

# --- Sacerdote ---------------------------------------------------------------------------------
## Bencao: cura na hora quem esta em volta, da vida extra (escudo) e protege por um tempo.
func _bencao(id: String, dir: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 35.0)):
		return false
	golpe(dir, 0.3, 0.3)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_bencao_desce(id)
	return true

func _bencao_desce(id: String) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var dur := _f(id, "duracao", 12.0)
	var cura := _f(id, "cura", 45.0) * mult(id)
	for a in _aliados_de(pos(), _f(id, "raio", 140.0)):
		_curar(a, cura)
		_escudo(a, a.max_hp * _f(id, "escudo", 0.1), dur)
		a.aplicar_estado("protegido", dur, _f(id, "protegido", 0.1), p)
		if a != p:
			efeito("prece", a.global_position + Vector2(0, -36), Vector2.UP, 60.0)
	efeito("prece", pos() + Vector2(0, -36), Vector2.UP, 88.0)

## Ao Pe do Leito (Espaco): corre ate o aliado perto do mouse e cura os dois ao chegar.
func _ao_pe_do_leito(id: String, dir: Vector2, alvo: Vector2) -> bool:
	var alcance := _f(id, "alcance", 260.0)
	var vel := _f(id, "velocidade", 640.0)
	var quem: Node = null
	for a in _aliados_de(alvo, _f(id, "busca", 120.0)):
		if a != p and a.global_position.distance_to(pos()) <= alcance:
			if quem == null or a.global_position.distance_to(alvo) < quem.global_position.distance_to(alvo):
				quem = a
	if not pronta(id):
		return false
	var dist := _f(id, "passo", 190.0)
	if quem != null:
		var to: Vector2 = quem.global_position - pos()
		dir = _dir_valida(to)
		dist = maxf(0.0, to.length() - 26.0)
	var t := clampf(dist / vel, 0.08, alcance / vel)
	efeito("rolamento", pos() + Vector2(0, -12), dir, 80.0)
	p._dash(dir, vel, t)
	_ao_pe_chega(id, quem, t)
	return true

func _ao_pe_chega(id: String, quem: Node, t: float) -> void:
	await arvore().create_timer(t, false).timeout
	if not _vivo():
		return
	var cura := _f(id, "cura", 20.0) * mult(id)
	var limpa := int(_f(id, "limpa", 0.0))
	if _valido(quem):
		_curar(quem, cura)
		_curar(p, cura)
		if limpa > 0:
			_limpar(quem, limpa)
			_limpar(p, limpa)
		efeito("prece", quem.global_position + Vector2(0, -36), Vector2.UP, 64.0)
	else:
		_curar(p, cura * _f(id, "sozinho", 0.5))
		if limpa > 0:
			_limpar(p, limpa)
		efeito("prece", pos() + Vector2(0, -36), Vector2.UP, 56.0)

## Vigilia de Cabeceira: segure a tecla para velar (curar) o aliado perto do mouse.
## A recarga corre depois de soltar.
func _vigilia_inicia(id: String, acao: String, dir: Vector2, alvo: Vector2) -> bool:
	if not p.estado_recarga(id).pronta:
		return false
	var custo := _f(id, "custo_seg", 10.0) * 0.25
	if _profano():
		if not _sangue_basta():
			return false
	elif recurso + 0.001 < custo:
		Events.toast.emit("Graça insuficiente")
		return false
	var quem := _aliado_perto(alvo, _f(id, "busca", 140.0), true)
	if quem == null or quem.global_position.distance_to(pos()) > _f(id, "alcance", 300.0):
		quem = p
	golpe(dir, 0.3, 0.3)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_vigilia = {"id": id, "acao": acao, "alvo": quem, "t": 0.0, "tique": 0.0, "forcado": 0.0,
		"fx": Fx.manter(mundo(), "prece", quem.global_position + Vector2(0, -36), Vector2.UP, 70.0, 99.0, cor())}
	return true

func _tick_vigilia(delta: float, inp: PlayerInput) -> void:
	if _vigilia.is_empty():
		return
	var v := _vigilia
	var id: String = v.id
	v.t += delta
	var segura: bool = v.t < float(v.forcado) if float(v.forcado) > 0.0 else inp.segurando(String(v.acao))
	var quem = v.alvo
	if not segura or not _valido(quem) or not p.pode_agir() or v.t >= _f(id, "maximo", 8.0):
		_fim_vigilia()
		return
	if quem.global_position.distance_to(pos()) > _f(id, "alcance", 300.0) * 1.3:
		_fim_vigilia()
		return
	if quem != p:
		p.face(quem.global_position - pos())
	var fx = v.get("fx")
	if fx != null and is_instance_valid(fx):
		fx.global_position = quem.global_position + Vector2(0, -36)
	v.tique += delta
	while float(v.tique) >= 0.25:
		v.tique -= 0.25
		var custo := _f(id, "custo_seg", 10.0) * 0.25
		if _profano():
			if p.hp < p.max_hp * _f("sangue_proprio", "piso", 0.15):
				_fim_vigilia()
				return
			_sangrar(custo * _f("sangue_proprio", "custo_vida", 0.005))
		else:
			if recurso + 0.001 < custo:
				Events.toast.emit("Graça insuficiente")
				_fim_vigilia()
				return
			recurso -= custo
		_curar(quem, _f(id, "cura", 25.0) * 0.25 * mult(id))
		var protege := _f(id, "protege", 0.0)
		if protege > 0.0 and v.t >= _f(id, "protege_apos", 2.0):
			quem.aplicar_estado("protegido", 0.4, protege, p)

func _fim_vigilia() -> void:
	if _vigilia.is_empty():
		return
	var id: String = _vigilia.id
	_dissipar(_vigilia.get("fx"))
	_vigilia = {}
	pronta(id)  # a recarga corre a partir de agora

## Sacristia Aberta: circulo de abrigo em volta do Sacerdote. Os inimigos que olhavam
## para quem esta dentro passam a mirar numa isca invisivel (Invocacao) do lado de fora.
func _sacristia_abre(id: String) -> bool:
	if not _pagar(id, _f(id, "custo", 30.0)):
		return false
	golpe(Vector2.RIGHT.rotated(p.facing * PI / 4.0), 0.3, 0.2)
	preparo("circulo", pos() + Vector2(0, -20), Vector2.RIGHT, 58.0, 0.09)
	_sacristia_risca(id, _dur(_f(id, "duracao", 3.0)))
	return true

func _sacristia_risca(id: String, dur: float) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	_fim_sacristia(false)
	var raio := _f(id, "raio", 120.0)
	var z = Zona.new()
	z.estilo = "sacristia"
	z.raio = raio
	z.duracao = dur
	z.cor = cor()
	z.position = pos()
	mundo().add_child(z)
	_sacristia = {"centro": pos(), "raio": raio, "t": dur, "zona": z, "iscas": {}, "tique": 0.0, "bonus": _f(id, "bonus", 0.0)}
	efeito("circulo", pos() + Vector2(0, -raio * 0.33), Vector2.RIGHT, raio * 2.0)

func _tick_sacristia(delta: float) -> void:
	if _sacristia.is_empty():
		return
	var s := _sacristia
	s.t -= delta
	if float(s.t) <= 0.0:
		_fim_sacristia(true)
		return
	s.tique -= delta
	if float(s.tique) > 0.0:
		return
	s.tique = 0.2
	var centro: Vector2 = s.centro
	var dentro := _aliados_de(centro, float(s.raio))
	var jogadores := Combat.actors_of(arvore(), p.team).filter(func(a): return not a.has_meta("isca_acolito"))
	for e in Combat.actors_of(arvore(), TEAM_ALVO):
		if e.global_position.distance_to(centro) > 600.0:
			continue
		var mira: Node = null
		var dist := INF
		for j in jogadores:
			var d: float = j.global_position.distance_to(e.global_position)
			if d < dist:
				dist = d
				mira = j
		if mira == null or not (mira in dentro):
			continue
		var iscas: Dictionary = s.iscas
		var isca = iscas.get(e.get_instance_id())
		if isca == null or not is_instance_valid(isca):
			isca = _criar_isca(float(s.t) + 0.5)
			iscas[e.get_instance_id()] = isca
		var fora: Vector2 = (e.global_position - centro).normalized()
		if fora == Vector2.ZERO:
			fora = Vector2.RIGHT
		isca.global_position = e.global_position + fora * 40.0
		e.aplicar_estado("provocado", 0.35, 0.0, isca)
		if "target" in e:
			e.target = isca

func _criar_isca(dur: float) -> Node:
	var isca := Invocacao.criar(p, p.prefixo_atlas + "_livre", dur, 9999)
	isca.parado = true
	isca.dano = 0
	isca.display_name = "Sombra do abrigo"
	isca.show_hp_bar = false
	isca.set_meta("isca_acolito", true)
	isca.modulate.a = 0.0
	mundo().add_child(isca)
	isca.invulnerable = true
	isca.collision_layer = 0
	isca.collision_mask = 0
	return isca

func _fim_sacristia(com_bonus: bool) -> void:
	if _sacristia.is_empty():
		return
	var s := _sacristia
	_sacristia = {}
	for isca in s.iscas.values():
		if isca != null and is_instance_valid(isca):
			isca.queue_free()
	var z = s.get("zona")
	if z != null and is_instance_valid(z):
		z.encerrar()
	if com_bonus and float(s.bonus) > 0.0 and _vivo():
		_bonus_golpe = float(s.bonus)
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "+%d%% no próximo golpe" % int(float(s.bonus) * 100.0), cor())

# --- Capelao -----------------------------------------------------------------------------------
## Exercito de Velas: anel de velas em volta do Capelao; cura dentro e queima mortos.
func _exercito(id: String) -> bool:
	if not _pagar(id, _f(id, "custo", 50.0)):
		return false
	var dir := Vector2.RIGHT.rotated(p.facing * PI / 4.0)
	golpe(dir, 0.35, 0.2)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_exercito_acende(id, _dur(_f(id, "duracao", 6.0)))
	return true

func _exercito_acende(id: String, dur: float) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var centro := pos()
	var raio := _f(id, "raio", 140.0)
	var m := mult(id)
	var cura := _f(id, "cura", 30.0) * 0.5 * m
	var queima := int(round(_f(id, "queima", 45.0) * 0.5 * m))
	var z = Zona.new()
	z.estilo = "velas"
	z.raio = raio
	z.duracao = dur
	z.cor = cor()
	z.velas = int(_f(id, "velas", 12.0))
	z.intervalo = 0.5
	z.ao_tique = func():
		if not _vivo():
			return
		for a in _aliados_de(centro, raio):
			_curar(a, cura)
		for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
			if _sobrenatural(a):
				_bater([a], queima, centro, 0.0, false, false)
	z.position = centro
	mundo().add_child(z)
	Fx.manter(mundo(), "circulo", centro + Vector2(0, -raio * 0.33), Vector2.RIGHT, raio * 2.0, dur, cor())
	if _f(id, "barra", 0.0) > 0.0:
		_barreira = {"centro": centro, "raio": raio, "zona": z}

## Exercito de Velas (grau 3): mortos e assombracoes nao entram no circulo.
func _tick_barreira() -> void:
	if _barreira.is_empty():
		return
	var z = _barreira.zona
	if z == null or not is_instance_valid(z) or not z.ativa():
		_barreira = {}
		return
	var centro: Vector2 = _barreira.centro
	var raio: float = _barreira.raio
	for a in Combat.alvos_circulo(arvore(), centro, raio + 10.0, TEAM_ALVO):
		if _sobrenatural(a):
			a.knockback = Combat.empurrao(centro, a, 260.0)

## Agua da Se: leque de agua benta a frente; cura os aliados molhados e fere mortos.
func _agua_da_se(id: String, dir: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 20.0)):
		return false
	golpe(dir, 0.25, 0.35)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_agua_molha(id, dir)
	return true

func _agua_molha(id: String, dir: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var alcance := _f(id, "alcance", 160.0)
	var meio := _f(id, "meio_angulo", 0.7)
	var m := mult(id)
	var lento := _f(id, "lento", 0.0)
	# um golpe so (o reforco da Sacristia vale para todos): mortos e assombracoes levam
	# dano_morto, os vivos levam dano
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alcance, meio, TEAM_ALVO)
	var vivo := _f(id, "dano", 30.0)
	var morto := _f(id, "dano_morto", 80.0) / maxf(1.0, vivo)
	_bater(alvos, int(round(vivo * m)), pos(), 100.0, true, true, func(a): return morto if _sobrenatural(a) else 1.0)
	if lento > 0.0:
		for a in alvos:
			if _sobrenatural(a):
				a.aplicar_estado("lento", _f(id, "lento_dur", 2.0), lento, p)
	var cura := _f(id, "cura", 50.0) * m
	for a in Combat.alvos_cone(arvore(), pos(), dir, alcance, meio, p.team):
		if a != p and not a.has_meta("isca_acolito"):
			_curar(a, cura)
	_curar(p, cura * _f(id, "benze", 0.5))
	var e := efeito("repulsao", pos() + dir * 62.0 + Vector2(0, -24), dir, alcance * 0.9)
	if e:
		e.modulate = AGUA

# --- Profano -----------------------------------------------------------------------------------
## Chaga do Sem-Nome: paga com a propria vida; a ferida acerta o inimigo mais perto e
## pula para os que estao juntos dele.
func _chaga(id: String, dir: Vector2) -> bool:
	var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, _f(id, "alcance", 320.0), 1)
	if perto.is_empty():
		Events.toast.emit("Ninguém perto para a Chaga")
		return false
	if not p.estado_recarga(id).pronta or not _sangue_basta():
		return false
	if not pronta(id):
		return false
	_sangrar(_f(id, "custo_vida", 0.1))
	var alvo_dir := _dir_valida(perto[0].global_position - pos())
	golpe(alvo_dir, 0.3, 0.3)
	var pr := preparo("repulsao", mao(alvo_dir), alvo_dir, 58.0, 0.09)
	if pr:
		pr.modulate = Color(1.0, 0.5, 0.5)
	_chaga_abre(id, perto[0], alvo_dir)
	return true

func _chaga_abre(id: String, primeiro: Node, dir: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not _valido(primeiro):
		return
	var ferida: Array = [primeiro]
	var atual: Node = primeiro
	var saltos := int(_f(id, "saltos", 3.0))
	while ferida.size() < saltos + 1:
		var prox: Node = null
		var dist := _f(id, "raio_salto", 150.0)
		for a in Combat.actors_of(arvore(), TEAM_ALVO):
			if a in ferida:
				continue
			var d: float = a.global_position.distance_to(atual.global_position)
			if d <= dist:
				dist = d
				prox = a
		if prox == null:
			break
		ferida.append(prox)
		atual = prox
	var de := mao(dir)
	for a in ferida:
		_ferir_chaga(id, a)
		var ate: Vector2 = a.global_position + Vector2(0, -28)
		_elo(de, ate)
		de = ate

func _ferir_chaga(id: String, a: Node) -> void:
	if not _valido(a):
		return
	var dur := _f(id, "duracao", 6.0)
	a.aplicar_estado("sangrando", dur, p.max_hp * _f(id, "sangra", 0.02), p)
	_chagas[a.get_instance_id()] = {"alvo": a, "t": dur}
	_sem_luta = 0.0
	var e := efeito("repulsao", a.global_position + Vector2(0, -28), Vector2.UP, 56.0)
	if e:
		e.modulate = Color(1.0, 0.42, 0.45)

func _tick_chagas(delta: float) -> void:
	for k in _chagas.keys():
		var c: Dictionary = _chagas[k]
		c.t -= delta
		if float(c.t) <= 0.0 or not _valido(c.alvo):
			_chagas.erase(k)

## Fio da Chaga de um inimigo ao outro (desenho provisorio).
func _elo(de: Vector2, ate: Vector2) -> void:
	var l := _Elo.new()
	l.de = de
	l.ate = ate
	mundo().add_child(l)

# --- Monge -------------------------------------------------------------------------------------
## Palma Firme: empurra com a palma aberta, joga longe e atordoa; gasta ate 5 contas.
func _palma(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	var n := mini(contas, int(_f(id, "max_contas", 5.0)))
	contas -= n
	golpe(dir, 0.3, 0.35)
	preparo("repulsao", mao(dir), dir, 58.0, 0.09)
	_palma_bate(id, dir, n)
	return true

func _palma_bate(id: String, dir: Vector2, n: int) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var d := int(round((_f(id, "dano", 40.0) + _f(id, "por_conta", 8.0) * n) * mult(id)))
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 90.0), _f(id, "meio_angulo", 0.7), TEAM_ALVO)
	_bater(alvos, d, pos(), _f(id, "empurrao", 420.0))
	var at := lerpf(_f(id, "atordoa_min", 0.5), _f(id, "atordoa_max", 1.0), n / maxf(1.0, _f(id, "max_contas", 5.0)))
	for a in alvos:
		if _valido(a) and not a.resiste_controle:
			a.aplicar_estado("atordoado", at, 0.0, p)
	efeito("repulsao", pos() + dir * 46.0 + Vector2(0, -24), dir, 110.0)
	Events.screen_shake.emit(4.0)
	if _f(id, "dobra", 0.0) > 0.0 and not alvos.is_empty():
		_palma_parede(alvos, at)

## Palma Firme (grau 3): quem bate em outro inimigo ou na parede fica atordoado o dobro.
func _palma_parede(alvos: Array, at: float) -> void:
	await arvore().create_timer(0.15, false).timeout
	if not _vivo():
		return
	var todos := Combat.actors_of(arvore(), TEAM_ALVO)
	for a in alvos:
		if not _valido(a) or a.resiste_controle:
			continue
		var bateu: bool = a.get_slide_collision_count() > 0
		for b in todos:
			if b != a and b.global_position.distance_to(a.global_position) < 30.0:
				bateu = true
		if bateu:
			a.aplicar_estado("atordoado", at * 2.0, 0.0, p)
			Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 8), "Bateu!", OURO, 12)

## Atalho da Serra (Espaco): passo longo e baixo que atravessa os inimigos e passa contas.
func _atalho(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	var vel := _f(id, "velocidade", 640.0)
	var t := _f(id, "duracao", 0.26)
	var de := pos()
	efeito("rolamento", de + Vector2(0, -12), dir, 80.0)
	p.collision_mask &= ~Combat.LAYER_INIMIGO
	_fantasma_t = maxf(_fantasma_t, t + 0.05)
	p._dash(dir, vel, t)
	_atalho_chega(id, de, dir, vel * t, t)
	return true

func _atalho_chega(id: String, de: Vector2, dir: Vector2, dist: float, t: float) -> void:
	await arvore().create_timer(t, false).timeout
	if not _vivo():
		return
	var n := Combat.alvos_linha(arvore(), de, dir, dist, 26.0, TEAM_ALVO).size()
	var ganho := mini(n, int(_f(id, "contas", 2.0)))
	if ganho > 0 and _monge():
		_ganhar_contas(ganho)
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "+%d conta%s" % [ganho, "s" if ganho > 1 else ""], OURO, 12)
	efeito("rolamento", pos() + Vector2(0, -12), dir, 70.0)

## Mao de Pilao: gasta 3 contas e desce as duas maos na area a frente; derruba.
func _mao_de_pilao(id: String, dir: Vector2) -> bool:
	var precisa := int(_f(id, "contas", 3.0))
	if contas < precisa:
		Events.toast.emit("Faltam contas do terço (%d)" % precisa)
		return false
	if not pronta(id):
		return false
	contas -= precisa
	var onde := pos() + dir * _f(id, "alcance", 70.0)
	var raio := _f(id, "raio", 70.0)
	var atraso := _f(id, "aviso", 0.2)
	golpe(dir, 0.35, 0.4)
	preparo("repulsao", pos() + Vector2(0, -58), Vector2.UP, 58.0, 0.09)
	var t := aviso("circle", onde, atraso, func(): _pilao_desce(id, onde, raio), raio)
	Fx.preparar(t, "corte", onde, Vector2.RIGHT, 58.0, atraso, cor())
	return true

func _pilao_desce(id: String, onde: Vector2, raio: float) -> void:
	if not _vivo():
		return
	var alvos := Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO)
	_bater(alvos, dano(id), onde, 120.0)
	var derruba := _f(id, "derruba", 0.6)
	for a in alvos:
		if _valido(a) and not a.resiste_controle:
			a.aplicar_estado("derrubado", derruba, 0.0, p)
	efeito("corte", onde + Vector2(0, -10), Vector2.RIGHT, raio * 2.2)
	Events.screen_shake.emit(7.0)

## Voto de Pedra (Monge de Ferro): imovel e quase imune; os inimigos perto so miram nele.
func _voto(id: String, dir: Vector2) -> bool:
	if not _pagar(id, _f(id, "custo", 30.0)):
		return false
	_voto_t = _dur(_f(id, "duracao", 4.0))
	_voto_acumulado = 0.0
	_voto_tique = 0.0
	p.velocity = Vector2.ZERO
	golpe(dir, 0.3, 0.2)
	preparo("guarda", mao(dir), dir, 58.0, 0.09)
	_dissipar(_voto_fx)
	_voto_fx = Fx.manter(mundo(), "guarda", pos() + dir * 15.0 + Vector2(0, -28), dir, 96.0, _voto_t, cor())
	p.aplicar_estado("firme", _voto_t, 0.0, p)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Voto de Pedra", OURO)
	return true

func _tick_voto(delta: float) -> void:
	if _voto_t <= 0.0:
		return
	_voto_t -= delta
	p.knockback = Vector2.ZERO  # "nao e empurrado" (o estado firme so corta 75%)
	_voto_tique -= delta
	if _voto_tique <= 0.0:
		_voto_tique = 0.25
		for a in Combat.alvos_circulo(arvore(), pos(), _f("voto_de_pedra", "raio", 220.0), TEAM_ALVO):
			a.aplicar_estado("provocado", 0.5, 0.0, p)
	if _voto_t <= 0.0:
		_fim_voto()

func _fim_voto() -> void:
	var id := "voto_de_pedra"
	_voto_t = 0.0
	_dissipar(_voto_fx)
	_voto_fx = null
	if _vivo():
		p.remover_estado("firme")
	var devolve := _f(id, "devolve", 0.0)
	if devolve > 0.0 and _voto_acumulado > 0.0 and _vivo():
		var raio := _f(id, "raio_devolve", 150.0)
		_bater(Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO), int(round(_voto_acumulado * devolve)), pos(), 260.0, false)
		_quatro_raios(pos(), raio)
		Events.screen_shake.emit(6.0)
	_voto_acumulado = 0.0

## Postura de Portao: parado por meio segundo, o Monge de Ferro firma os pes.
func _tick_postura(delta: float) -> void:
	if not _ferro():
		postura = false
		return
	var parado: bool = p.velocity.length() < 4.0 and not p.dashing()
	if parado:
		_parado_t += delta
	else:
		_parado_t = 0.0
		postura = false
	if not postura and _parado_t >= _f("postura_de_portao", "parado", 0.5):
		postura = true
		var f := Vector2.RIGHT.rotated(p.facing * PI / 4.0)
		efeito("guarda", pos() + f * 15.0 + Vector2(0, -28), f, 70.0)

## Juizo Final (Asceta): gasta todas as contas e toda a Graca num unico soco.
func _juizo(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	var n := contas
	var g := recurso
	var cheio := n >= _contas_max() and g >= recurso_max() - 0.5
	contas = 0
	recurso = 0.0
	golpe(dir, 0.35, 0.45)
	preparo("estocada", mao(dir), dir, 58.0, 0.09)
	_juizo_bate(id, dir, n, g, cheio)
	return true

func _juizo_bate(id: String, dir: Vector2, n: int, g: float, cheio: bool) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var d := int(round((_f(id, "dano", 50.0) + _f(id, "por_conta", 8.0) * n + _f(id, "por_graca", 0.4) * g) * mult(id)))
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 90.0), _f(id, "meio_angulo", 0.8), TEAM_ALVO)
	alvos.sort_custom(func(a, b): return a.global_position.distance_squared_to(pos()) < b.global_position.distance_squared_to(pos()))
	if not alvos.is_empty():
		_bater([alvos[0]], d, pos(), 320.0)
	efeito("estocada", pos() + dir * 50.0 + Vector2(0, -26), dir, 120.0)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 12), "Juízo Final", OURO, 16)
	Events.screen_shake.emit(9.0)
	if cheio and _f(id, "onda", 0.0) > 0.0:
		var raio := _f(id, "raio_onda", 150.0)
		var resto := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO).filter(func(a): return alvos.is_empty() or a != alvos[0])
		_bater(resto, int(round(d * 0.5)), pos(), 260.0)
		_quatro_raios(pos(), raio)

# --- vertentes: talentos com codigo ---------------------------------------------------------
## Pe do Bordao (Penitencia): a cada N basicos que acertam, o ultimo racha o chao em volta
## do alvo (fracao do dano do golpe; no grau 2, lentidao). Vale no bordao e nos socos.
func _pe_do_bordao(alvo: Node, d: int) -> void:
	var id := "pe_do_bordao"
	if not _talento(id) or not _valido(alvo):
		return
	_pancadas += 1
	if _pancadas < int(_f(id, "a_cada", 3.0)):
		return
	_pancadas = 0
	var onde: Vector2 = alvo.global_position
	var raio := _f(id, "raio", 70.0)
	var alvos := Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO)
	_bater(alvos, maxi(1, int(round(d * _f(id, "fracao", 0.6)))), onde, 120.0, true, false)
	var lento := _f(id, "lento", 0.0)
	if lento > 0.0:
		for a in alvos:
			if _valido(a):
				a.aplicar_estado("lento", _f(id, "lento_dur", 1.0), lento, p)
	# provisorio: o corte achatado no chao faz a rachadura (pedido: "pe_do_bordao")
	var e := efeito("corte", onde + Vector2(0, -6), Vector2.RIGHT, raio * 2.0)
	if e:
		e.modulate = Color(0.95, 0.8, 0.6)
	Events.screen_shake.emit(2.5)

# --- supremas (tecla Z, nivel 20) -------------------------------------------------------------
## Oficio de Trevas (Penitencia): o bordao gira em volta do Acolito; cada golpe fere todos no
## raio e apaga uma vela do tenebrario. No escuro, o ultimo golpe estala o chao, empurra e
## derruba. Anda devagar e nao e empurrado enquanto dura. Bate com o maior poder (corpo ou fe).
func _oficio_de_trevas(id: String, dir: Vector2) -> bool:
	if not _trevas.is_empty() or not pronta(id):
		return false
	var golpes := maxi(1, int(_f(id, "golpes", 6.0)))
	var total := _dur(_f(id, "intervalo", 0.3) * golpes)
	var pausa := minf(_f(id, "pausa", 0.25), total * 0.25)
	golpe(dir, 0.3, 0.3)
	preparo("repulsao", mao(dir), Vector2.UP, 58.0, 0.09)
	p.aplicar_estado("firme", total + pausa + 0.3, 0.0, p)
	var fx = SupremaFx.new()
	fx.estilo = "trevas"
	fx.raio = _f(id, "raio", 120.0)
	fx.duracao = total + pausa + 0.5
	fx.cor = cor()
	fx.velas = golpes + 1
	fx.seguir = p
	mundo().add_child(fx)
	_trevas = {"id": id, "dir": dir, "golpes": golpes, "feitos": 0, "passo": total / golpes, "prox": 0.09, "pausa": pausa, "final": -1.0, "fx": fx}
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 12), "Ofício de Trevas", OURO, 16)
	return true

func _tick_trevas(delta: float) -> void:
	if _trevas.is_empty():
		return
	var tr := _trevas
	p.knockback = Vector2.ZERO  # "nao e empurrado"
	if int(tr.feitos) < int(tr.golpes):
		tr.prox = float(tr.prox) - delta
		if float(tr.prox) <= 0.0:
			tr.prox = float(tr.prox) + float(tr.passo)
			_trevas_golpe(tr)
			if int(tr.feitos) >= int(tr.golpes):
				tr.final = float(tr.pausa)
		return
	tr.final = float(tr.final) - delta
	if float(tr.final) <= 0.0:
		_trevas_estala(tr)
		_fim_trevas(true)

func _trevas_golpe(tr: Dictionary) -> void:
	var id: String = tr.id
	tr.feitos = int(tr.feitos) + 1
	# o bordao da a volta: cada golpe sai numa direcao, girando a partir da mira
	var mira: Vector2 = tr.dir
	var d := Vector2.from_angle(mira.angle() + TAU * (int(tr.feitos) - 1) / float(tr.golpes))
	p.face(d)
	p.animar_ataque(0.18)
	var raio := _f(id, "raio", 120.0)
	efeito("corte", pos() + d * 34.0 + Vector2(0, -22), d, 100.0)
	if _bater(Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO), dano(id), pos(), 40.0) > 0:
		_sem_luta = 0.0
	var fx = tr.get("fx")
	if fx != null and is_instance_valid(fx):
		fx.apagadas = int(tr.feitos)
	Events.screen_shake.emit(2.5)

func _trevas_estala(tr: Dictionary) -> void:
	if not _vivo():
		return
	var id: String = tr.id
	var raio := _f(id, "raio_final", 170.0)
	var alvos := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO)
	_bater(alvos, dano(id, "dano_final"), pos(), _f(id, "empurrao", 420.0))
	for a in alvos:
		if _valido(a) and not a.resiste_controle:
			a.aplicar_estado("derrubado", _f(id, "derruba", 1.0), 0.0, p)
	_quatro_raios(pos(), raio)
	var e := efeito(_efeito_de(id, "repulsao"), pos() + Vector2(0, -16), Vector2.UP, raio * 1.4)
	if e:
		e.modulate = Color(0.75, 0.6, 0.45)
	var fx = tr.get("fx")
	if fx != null and is_instance_valid(fx):
		fx.escuro = true
	Events.screen_shake.emit(12.0)

## Encerra o Oficio. `natural`: acabou pelo estalo (o desenho apaga sozinho, no tempo dele).
func _fim_trevas(natural: bool) -> void:
	if _trevas.is_empty():
		return
	var fx = _trevas.get("fx")
	_trevas = {}
	if not natural:
		_dissipar(fx)
	if _vivo():
		p.remover_estado("firme")

## Quebra da Barra (Esconjuro): aviso grande em volta do Acolito; a luz da madrugada abre do
## ponto onde ele estava, fere (mais em mortos e assombracoes), cega, deixa vulneravel e limpa
## os aliados. A claridade fica no chao, fere quem esta nela e empurra os mortos para fora.
func _quebra_da_barra(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	var centro := pos()
	var raio := _f(id, "raio", 230.0)
	var atraso := _f(id, "aviso", 0.6)
	golpe(dir, 0.4, 0.3)
	preparo("prece", pos() + Vector2(0, -58), Vector2.UP, 72.0, atraso)
	var t := aviso("circle", centro, atraso, func(): _barra_quebra(id, centro, raio), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, MADRUGADA)
	Fx.preparar(t, "circulo", centro, Vector2.RIGHT, 96.0, atraso, MADRUGADA)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 12), "Quebra da Barra", OURO, 16)
	return true

func _barra_quebra(id: String, centro: Vector2, raio: float) -> void:
	if not _vivo():
		return
	var mm := _f(id, "mult_morto", 1.6)
	var m := mult(id)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	_bater(alvos, int(round(_f(id, "dano", 180.0) * m)), centro, 160.0, true, true, func(a): return mm if _sobrenatural(a) else 1.0)
	for a in alvos:
		if _valido(a):
			a.aplicar_estado("cego", _f(id, "cego", 4.0), 0.0, p)
			a.aplicar_estado("vulneravel", _f(id, "vulneravel_dur", 6.0), _f(id, "vulneravel", 0.2), p)
	var limpa := int(_f(id, "limpa", 2.0))
	for a in _aliados_de(centro, raio):
		_limpar(a, limpa)
	var e := efeito(_efeito_de(id), centro + Vector2(0, -raio * 0.33), Vector2.RIGHT, raio * 2.0)
	if e:
		e.modulate = MADRUGADA
	Fx.burst(mundo(), centro + Vector2(0, -30), Color(1.0, 0.95, 0.85), raio * 0.6)
	_quatro_raios(centro, raio, MADRUGADA)
	Events.screen_shake.emit(9.0)
	# a claridade que fica: tique de 0,5 s com metade do dano por segundo
	_fim_claro()
	var dps := _f(id, "claro_dano", 24.0) * 0.5 * m
	var fx = SupremaFx.new()
	fx.estilo = "barra"
	fx.raio = raio
	fx.duracao = _dur(_f(id, "claro", 5.0))
	fx.cor = cor()
	fx.intervalo = 0.5
	fx.ao_tique = func():
		if _vivo():
			var dentro := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
			_bater(dentro, maxi(1, int(round(dps))), centro, 0.0, false, false, func(a): return mm if _sobrenatural(a) else 1.0)
	fx.position = centro
	mundo().add_child(fx)
	_claro = {"centro": centro, "raio": raio, "fx": fx}

## A claridade da Quebra da Barra: mortos e assombracoes nao ficam dentro.
func _tick_claro() -> void:
	if _claro.is_empty():
		return
	var fx = _claro.fx
	if fx == null or not is_instance_valid(fx) or not fx.ativa():
		_claro = {}
		return
	var centro: Vector2 = _claro.centro
	for a in Combat.alvos_circulo(arvore(), centro, float(_claro.raio) + 10.0, TEAM_ALVO):
		if _sobrenatural(a):
			a.knockback = Combat.empurrao(centro, a, 260.0)

func _fim_claro() -> void:
	if _claro.is_empty():
		return
	_dissipar(_claro.get("fx"))
	_claro = {}

## Corrente de Oracao (Misericordia): cura na hora quem esta em volta; por um tempo, a
## corrente anda com o Acolito, cura, protege e socorre uma vez quem cai abaixo do limiar.
func _corrente_de_oracao(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	golpe(dir, 0.35, 0.2)
	preparo("prece", mao(dir), dir, 58.0, 0.09)
	_corrente_comeca(id)
	return true

func _corrente_comeca(id: String) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	_fim_corrente()
	var raio := _f(id, "raio", 220.0)
	var m := mult(id)
	for a in _aliados_de(pos(), raio):
		_curar(a, _f(id, "cura", 110.0) * m)
		efeito(_efeito_de(id, "prece"), a.global_position + Vector2(0, -36), Vector2.UP, 96.0 if a == p else 64.0)
	var dur := _dur(_f(id, "duracao", 8.0))
	var fx = SupremaFx.new()
	fx.estilo = "corrente"
	fx.raio = raio
	fx.duracao = dur + 0.2
	fx.cor = cor()
	fx.seguir = p
	mundo().add_child(fx)
	_corrente = {"id": id, "t": dur, "tique": 0.5, "socorridos": {}, "fx": fx, "mult": m}
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 12), "Corrente de Oração", OURO, 16)
	Events.screen_shake.emit(3.0)

func _tick_corrente(delta: float) -> void:
	if _corrente.is_empty():
		return
	var c := _corrente
	c.t = float(c.t) - delta
	if float(c.t) <= 0.0:
		_fim_corrente()
		return
	var id: String = c.id
	var dentro := _aliados_de(pos(), _f(id, "raio", 220.0))
	var fx = c.get("fx")
	if fx != null and is_instance_valid(fx):
		fx.ligados = dentro
	# socorro: uma vez por pessoa, quem cai abaixo do limiar recebe uma parte da vida maxima
	var socorridos: Dictionary = c.socorridos
	for a in dentro:
		var iid: int = a.get_instance_id()
		if not socorridos.has(iid) and a.hp < a.max_hp * _f(id, "socorro", 0.3):
			socorridos[iid] = true
			curar(a, int(round(a.max_hp * _f(id, "socorro_cura", 0.25))))
			Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 20), "A corrente segura!", OURO, 13)
	c.tique = float(c.tique) - delta
	if float(c.tique) > 0.0:
		return
	c.tique = float(c.tique) + 0.5
	var cura := _f(id, "cura_seg", 30.0) * 0.5 * float(c.mult)
	var protege := _f(id, "protegido", 0.25)
	for a in dentro:
		_curar(a, cura)
		a.aplicar_estado("protegido", 0.6, protege, p)

func _fim_corrente() -> void:
	if _corrente.is_empty():
		return
	_dissipar(_corrente.get("fx"))
	_corrente = {}

# --- vida extra (Joelho Calejado) ----------------------------------------------------------
## Joelho Calejado soma vida maxima. O Player poe a vida da ficha (st.vida) a cada mudanca
## da ficha e converte a vida pela razao; o kit sobe o maximo de volta e desfaz a conversao,
## para que mudar a ficha nunca cure nem fira. (Pedido de infra: um modificador "vida" nas
## passivas de Personagem, para isso sair do kit.)
func _aplicar_vida_extra() -> void:
	if p == null or p.st.is_empty():
		return
	var base := int(p.st.vida)
	var alvo := int(round(base * (1.0 + float(_p("joelho_calejado", "vida", 0.0)))))
	var antes := p.max_hp
	var hp_antes := p.hp
	if _max_visto > 0 and _max_visto != p.max_hp and _hp_visto > 0:
		antes = _max_visto
		var convertida := clampi(int(floor(float(_hp_visto) * p.max_hp / float(antes))), 1, p.max_hp)
		hp_antes = _hp_visto if convertida == p.hp else int(ceil(float(p.hp) * antes / float(p.max_hp)))
	if alvo != p.max_hp or hp_antes != p.hp:
		p.max_hp = alvo
		if p.alive:
			var novo := hp_antes if alvo == antes else int(floor(float(hp_antes) * alvo / float(maxi(1, antes))))
			p.hp = clampi(novo, 1, alvo)
	_max_visto = p.max_hp
	_hp_visto = p.hp

# --- HUD e ficha ---------------------------------------------------------------------------
## Graca na cor da classe; no Monge, as contas do terco embaixo; no Profano, o sangue.
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var fonte := ThemeDB.fallback_font
	if _profano():
		var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 7))
		c.draw_rect(barra.grow(1.0), METAL)
		c.draw_rect(barra, FUNDO)
		c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(float(p.hp) / maxf(1.0, p.max_hp), 0, 1), barra.size.y)), SANGUE)
		var piso := barra.position.x + barra.size.x * _f("sangue_proprio", "piso", 0.15)
		c.draw_line(Vector2(piso, barra.position.y - 2), Vector2(piso, barra.end.y + 2), Color.WHITE, 1.5)
		c.draw_string(fonte, r.position + Vector2(barra.size.x + 8, 10), "Sangue próprio", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.6, 0.6))
		return
	var monge := _monge()
	var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 6 if monge else 7))
	c.draw_rect(barra.grow(2.0 if postura else 1.0), OURO if postura else METAL)
	c.draw_rect(barra, FUNDO)
	c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(recurso / maxf(1.0, recurso_max()), 0, 1), barra.size.y)), cor())
	var rotulo := "Graça %d" % floori(recurso)
	var cor_rotulo := TEXTO
	if _voto_t > 0.0:
		rotulo = "Voto %.1f s" % _voto_t
		cor_rotulo = OURO
	elif postura:
		rotulo = "Postura · %d" % floori(recurso)
		cor_rotulo = OURO
	elif rezando:
		cor_rotulo = cor()
	c.draw_string(fonte, r.position + Vector2(barra.size.x + 8, 10), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, cor_rotulo)
	if monge:
		var mx := _contas_max()
		var passo := (barra.size.x + 2.0) / mx
		var raio := minf(2.6, passo * 0.42)
		for i in mx:
			var centro := Vector2(r.position.x + passo * (i + 0.5), r.position.y + 11.0)
			c.draw_circle(centro, raio + 0.8, Color("#3d4a45"))
			if i < contas:
				c.draw_circle(centro, raio, OURO)

## Faixa acima dos atalhos: as contas da dezena enquanto reza, a Vigilia segurada, o Voto
## de Pedra e, com pouca Graca, o lembrete do terco.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	if rezando:
		var n := int(_f("terco_de_caminho", "contas", 10.0))
		var k := clampf((_contas_reza + _conta_t / _f("terco_de_caminho", "conta", 0.4)) / float(n), 0.0, 1.0)
		_fundo_faixa(c, r)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), Color(cor(), 0.55))
		var passo := r.size.x / n
		for i in n:
			var centro := Vector2(r.position.x + passo * (i + 0.5), r.position.y + r.size.y * 0.5)
			c.draw_circle(centro, 4.6, METAL)
			c.draw_circle(centro, 3.4, cor() if i < _contas_reza else FUNDO)
		# a cruz do terco no fim da faixa
		var x := r.end.x + 9.0
		var y := r.position.y + r.size.y * 0.5
		c.draw_line(Vector2(x, y - 6), Vector2(x, y + 7), cor(), 2.0)
		c.draw_line(Vector2(x - 4, y - 2), Vector2(x + 4, y - 2), cor(), 2.0)
		return true
	if not _vigilia.is_empty():
		var id: String = _vigilia.id
		var total := _f(id, "maximo", 8.0)
		_fundo_faixa(c, r)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(float(_vigilia.t) / total, 0, 1), r.size.y)), cor())
		if _f(id, "protege", 0.0) > 0.0:
			var xm := r.position.x + r.size.x * _f(id, "protege_apos", 2.0) / total
			c.draw_rect(Rect2(xm - 1, r.position.y - 3, 2, r.size.y + 6), OURO)
		return true
	if _voto_t > 0.0:
		_fundo_faixa(c, r)
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(_voto_t / maxf(0.01, _f("voto_de_pedra", "duracao", 4.0)), 0, 1), r.size.y)), OURO)
		return true
	if not _trevas.is_empty():
		# as velas do tenebrario apagando, uma por golpe
		var n := int(_trevas.golpes)
		_fundo_faixa(c, r)
		var passo := r.size.x / n
		for i in n:
			var centro := Vector2(r.position.x + passo * (i + 0.5), r.position.y + r.size.y * 0.5)
			c.draw_circle(centro, 4.6, METAL)
			c.draw_circle(centro, 3.4, FUNDO if i < int(_trevas.feitos) else cor())
		return true
	if not _corrente.is_empty():
		_fundo_faixa(c, r)
		var total := maxf(0.01, _f(String(_corrente.id), "duracao", 8.0))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(float(_corrente.t) / total, 0, 1), r.size.y)), cor())
		return true
	if not _profano() and recurso < recurso_max() * 0.2:
		_fundo_faixa(c, r)
		var n := int(_f("terco_de_caminho", "contas", 10.0))
		var passo := r.size.x / n
		for i in n:
			c.draw_circle(Vector2(r.position.x + passo * (i + 0.5), r.position.y + r.size.y * 0.5), 3.4, Color(METAL, 0.8))
		return true
	return false

func _fundo_faixa(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(r.grow(1.0), METAL)
	c.draw_rect(r, FUNDO)

func legenda_mecanica() -> String:
	if rezando:
		return "R   Terço de Caminho   conta %d de %d" % [_contas_reza, int(_f("terco_de_caminho", "contas", 10.0))]
	if not _vigilia.is_empty():
		return "Vigília de Cabeceira   solte a tecla para parar"
	if _voto_t > 0.0:
		return "Voto de Pedra   Espaço quebra o voto"
	if not _trevas.is_empty():
		return "Ofício de Trevas   vela %d de %d" % [mini(int(_trevas.feitos) + 1, int(_trevas.golpes)), int(_trevas.golpes)]
	if not _corrente.is_empty():
		return "Corrente de Oração   %.1f s" % maxf(0.0, float(_corrente.t))
	if not _profano() and recurso < recurso_max() * 0.2:
		return "R   Terço de Caminho: segure para rezar"
	return ""

func texto_ficha() -> String:
	var linhas := PackedStringArray()
	if _profano():
		linhas.append("Socos de corrente: %d a %d de dano (×%.2f do poder de fé) e sangramento" % [int(param("sangue_proprio", "dano_min", 16)), int(param("sangue_proprio", "dano_max", 20)), float(p.st.mult_lume)])
		linhas.append("Habilidades custam vida: 0,5% da vida atual por ponto de Graça")
	elif _monge():
		linhas.append("Socos do terço: %d a %d de dano (×%.2f do poder de fé), contas até %d" % [int(param("terco_de_pau_ferro", "dano_min", 13)), int(param("terco_de_pau_ferro", "dano_max", 16)), float(p.st.mult_lume), _contas_max()])
	else:
		linhas.append("Bordoada: %d a %d de dano (×%.2f do poder de %s), +%d de Graça por golpe" % [int(p.st.dano_min), int(p.st.dano_max), mult("bordoada_de_acolito"), "fé ou corpo" if _talento("bordao_de_juca") else "fé", int(_f("bordoada_de_acolito", "graca", 3.0))])
	linhas.append("Graça: %d; rezando, +%d por conta (%.1f s) e +%d na dezena" % [int(recurso_max()), int(_f("terco_de_caminho", "graca_conta", 5.0)), _f("terco_de_caminho", "conta", 0.4), int(_f("terco_de_caminho", "dezena_graca", 10.0))])
	if grau("joelho_calejado") > 0:
		linhas.append("Joelho Calejado: +%d%% de vida máxima" % int(float(_p("joelho_calejado", "vida", 0.0)) * 100.0))
	if grau("ronda_de_enfermaria") > 0:
		linhas.append("Curas e escudos: +%d%%" % int(float(_p("ronda_de_enfermaria", "bonus", 0.0)) * 100.0))
	# vertentes
	if _talento("bordao_de_juca"):
		linhas.append("Bordão de Jucá: bordão e mãos batem com ×%.2f (corpo a corpo ×%.2f, fé ×%.2f; vale o maior)" % [maxf(float(p.st.mult_corpo), float(p.st.mult_lume)), float(p.st.mult_corpo), float(p.st.mult_lume)])
	if _talento("pe_do_bordao"):
		linhas.append("Pé do Bordão: a cada %d básicos que acertam, %d%% do golpe em %d px" % [int(_f("pe_do_bordao", "a_cada", 3.0)), int(round(_f("pe_do_bordao", "fracao", 0.6) * 100.0)), int(_f("pe_do_bordao", "raio", 70.0))])
	if _talento("reza_brava"):
		linhas.append("Reza Brava: fé +%d%% com a Graça acima de %d%%" % [int(round(_f("reza_brava", "forca", 0.0) * 100.0)), int(round(_f("reza_brava", "limiar", 0.7) * 100.0))])
	if _talento("sobra_do_caldo"):
		linhas.append("Sobra do Caldo: cura que sobra vira escudo, até %d%% da vida" % int(round(_f("sobra_do_caldo", "teto", 0.1) * 100.0)))
	return "\n".join(linhas)

## Fio vermelho-escuro da Chaga entre dois pontos, que some em 0,3 s.
class _Elo extends Node2D:
	var de := Vector2.ZERO
	var ate := Vector2.ZERO
	var _t := 0.0

	func _ready() -> void:
		z_index = 3
		var mat := CanvasItemMaterial.new()
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = mat

	func _process(delta: float) -> void:
		_t += delta
		if _t >= 0.3:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var a := 1.0 - _t / 0.3
		var pts := PackedVector2Array()
		var n := 7
		for i in n + 1:
			var k := i / float(n)
			var pt := de.lerp(ate, k)
			if i > 0 and i < n:
				pt += (ate - de).orthogonal().normalized() * sin(k * PI * 3.0 + _t * 20.0) * 4.0
			pts.append(pt)
		draw_polyline(pts, Color(0.45, 0.05, 0.12, 0.8 * a), 4.0)
		draw_polyline(pts, Color(0.95, 0.35, 0.4, a), 1.6)
