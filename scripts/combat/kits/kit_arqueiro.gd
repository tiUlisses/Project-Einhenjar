extends Kit
## Arqueiro. Recurso: Foco (enche com o Arqueiro parado; andando, so a Flechada que acerta
## da um pouco; os disparos fortes gastam).
## Botao esquerdo: a Flechada, flecha de alcance longo, sem recarga; cada acerto da um
## pouco de Foco. R: Caca de Espera. Parado, segure R para espreitar: o Foco enche
## depressa e, com a faixa cheia, a proxima Flechada ou Flecha Retesada sai certeira
## (critico garantido e atravessa). Andar, atirar ou usar uma tecnica desfaz a espreita.
## Habilidades e numeros: data/classe_arqueiro.json. Linhas:
##   Cacador: armadilhas no chao que combinam com tiros (Arapuca, Corda de Arrasto) e o
##     Pulo de Moita no Espaco (pula para tras, deixa estrepes e solta o Tiro Triplo).
##     Sentinela: Flecha do Ultimo Sol (segurada) e Vigia da Pedra (parado, bate mais).
##     Mateiro: cao e carcara de companhia, peixeira com inimigo colado e a Matilha.
##   Cantador: cancoes que tocam enquanto ele anda (Toada, Cantiga de Cais), a Rabecada e o
##     Passo Trocado no Espaco. Aboiador: montado (Sela de Campeio) e o Estouro da Boiada.
##     Repentista: Martelo Agalopado (versos que fortalecem e calam) e Peleja.
## Vertentes (data/classe_arqueiro.json "vertentes", proposta em docs/design/vertentes/arqueiro.md):
##   Tocaia: espera, armadilha e tiro certeiro. Talentos lidos aqui: Laco Firme, Mira de
##     Tocaia e Caca Cansada (_mult_flecha, _calcular_acerto). Suprema (Z): Mundeu.
##   Voz de Feira: cancao que apoia o grupo e atrapalha o inimigo. Talentos lidos aqui:
##     Assobio de Estrada, Deixa Trocada e Badalo de Madrinha. Suprema (Z): Pe de Parede.
##   Os outros talentos so somam status, ajustes e efeitos (Personagem, efeitos_itens.gd).
## Arte provisoria e pedidos ao Codex: docs/arte/pedidos/skills-arqueiro.md.

const Flecha := preload("res://scripts/combat/kits/arqueiro_flecha.gd")
const Armadilha := preload("res://scripts/combat/kits/arqueiro_armadilha.gd")
const Chocalho := preload("res://scripts/combat/kits/arqueiro_chocalho.gd")
const Bicho := preload("res://scripts/combat/kits/arqueiro_bicho.gd")
const Boiada := preload("res://scripts/combat/kits/arqueiro_boiada.gd")
const Cancao := preload("res://scripts/combat/kits/arqueiro_cancao.gd")
const Tronco := preload("res://scripts/combat/kits/arqueiro_suprema_mundeu.gd")
const Roda := preload("res://scripts/combat/kits/arqueiro_suprema_roda.gd")

const OURO := Color("#ebc888")
const VERDE := Color("#bed69a")
const LUME := Color("#79dce5")
const COURO := Color("#a8743f")

var _cd_basico := 0.0
var _parado_t := 0.0

# Caca de Espera (R)
var espreitando := false
var _espreita_t := 0.0
var _espreita_fx: Node2D
var _esperar_soltar_r := false
var certeira := false
var _certeira_t := 0.0

# corda segurada (Flecha Retesada, Flecha do Ultimo Sol):
# {id, acao, t, cheia, dir, forcado, andar, cheio, fx, linha}
var _corda := {}

# Sentinela
var _vigia := false

# Arapucas e estrepes no chao
var _armadilhas: Array = []
var _chocalho = null

# Mateiro: companheiros e marca do carcara
var _cao = null
var _carcara = null
var _volta_cao := 0.0
var _volta_carcara := 0.0
var _segura_cd := 0.0
var _marca_alvo = null

# Cantador: id -> {t, total, extra}
var _cancoes := {}
var _cancao_fx = null
var _aura_t := 0.0
var _socorridos := {}

# Repentista
var _martelo := {}
var _versos: Array = []
## instance_id -> {alvo, t, frac}: inimigos que batem mais fraco no Repentista
var _enfraquecidos := {}
var _peleja_alvo = null
var _peleja_t := 0.0

# Pe de Parede (suprema da Voz de Feira): {id, centro, t, n, zona}
var _roda := {}

func configurar() -> void:
	_roda_fechar()
	_parar_espreita()
	certeira = false
	_esperar_soltar_r = false
	_cancelar_corda()
	_cancoes = {}
	_martelo = {}
	_versos = []
	_enfraquecidos = {}
	_peleja_alvo = null
	_peleja_t = 0.0
	_cd_basico = 0.0
	_parado_t = 0.0
	_vigia = false
	_limpar_bichos()
	if not Events.actor_died.is_connected(_on_morte):
		Events.actor_died.connect(_on_morte)

func atualizar() -> void:
	recurso = minf(recurso, recurso_max())
	if grau("cao_e_carcara") <= 0:
		_limpar_bichos()

# --- numeros --------------------------------------------------------------------------
func _f(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao))

## Parametro de uma passiva so quando aprendida (Personagem.param devolve o grau 1 sempre).
func _pf(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao)) if grau(id) > 0 else padrao

func _valido(a) -> bool:
	return a != null and is_instance_valid(a) and a.alive

func _vivo() -> bool:
	return p != null and is_instance_valid(p)

func _montado() -> bool:
	return grau("sela_de_campeio") > 0

## Bonus de dano de tudo o que o Arqueiro causa (versos do Martelo Agalopado).
func _mult_geral() -> float:
	return 1.0 + _f("martelo_agalopado", "dano", 0.05) * _versos.size()

## Flechas mais longe em vigia (Vigia da Pedra).
func _alcance_mult() -> float:
	return 1.0 + (_pf("vigia_da_pedra", "alcance") if _vigia else 0.0)

func _cadencia_extra() -> float:
	var c := 1.0 + _pf("corda_de_caroa", "cadencia")
	if _cancoes.has("toada_de_feira"):
		c += _f("toada_de_feira", "cadencia", 0.08)
	return c

func _frac_longe(dist: float) -> float:
	var de := _f("pontaria_de_lajedo", "de", 150.0)
	var ate := _f("pontaria_de_lajedo", "ate", 450.0)
	return clampf((dist - de) / maxf(1.0, ate - de), 0.0, 1.0)

## Quieto ha tempo bastante para o Foco encher (Caca de Espera, "parado").
func _parado() -> bool:
	return _parado_t >= _f("caca_de_espera", "parado", 0.25)

func _preso_ou_lento(a) -> bool:
	return a.tem_estado("preso") or a.tem_estado("lento")

func _nos_estrepes(a) -> bool:
	for z in _armadilhas:
		if is_instance_valid(z) and z.contem(a.global_position):
			return true
	return false

## Multiplicador de uma flecha no alvo: distancia, vigia, estrepes, cancoes e versos.
func _mult_flecha(alvo, dist: float, tipo: String) -> float:
	var m := _mult_geral()
	m += _pf("pontaria_de_lajedo", "longe") * _frac_longe(dist)
	if _vigia:
		m += _pf("vigia_da_pedra", "dano")
	if tipo == "flechada" and _nos_estrepes(alvo):
		m += _pf("estrepes_de_aroeira", "bonus_flechada")
	if _tocando():
		m += _pf("arco_de_rabeca", "dano")
	# vertente Tocaia: bicho preso nao foge (Laco Firme); caca cansada cai (Caca Cansada)
	if _preso_ou_lento(alvo):
		m += _pf("laco_firme", "dano_preso")
	if alvo.hp < alvo.max_hp * _f("caca_cansada", "limiar", 0.35):
		m += _pf("caca_cansada", "dano")
	return m

## Uma cancao tocando: Toada, Cantiga de Cais ou a roda do Pe de Parede.
func _tocando() -> bool:
	return not _cancoes.is_empty() or not _roda.is_empty()

## Rola o critico de uma flecha (Caca Encurralada e Pontaria somam chance). [dano, critico]
func _rolar(alvo, d: int, dist: float, garantido: bool) -> Array:
	var chance := float(p.st.critico) + _pf("pontaria_de_lajedo", "critico_longe") * _frac_longe(dist)
	var encurralado := _preso_ou_lento(alvo)
	if encurralado:
		chance += _pf("caca_encurralada", "critico_preso")
	if garantido or randf() < chance:
		var mc := float(p.st.dano_critico)
		if encurralado:
			mc += _pf("caca_encurralada", "dano_critico_preso")
		return [int(round(d * mc)), true]
	return [d, false]

## Chamado pela flecha no acerto: o dano final e o critico.
func _calcular_acerto(alvo: Node, fl) -> Array:
	var dist: float = fl.origem.distance_to(alvo.global_position)
	var m := _mult_flecha(alvo, dist, fl.tipo)
	if fl.garantido:
		m += _pf("mira_de_tocaia", "certeira")  # flecha certeira: Caca de Espera e Mundeu
	var d := int(round(float(fl.dano_base) * m))
	return _rolar(alvo, d, dist, fl.garantido)

# --- ganchos --------------------------------------------------------------------------
func arma_em_punho() -> bool:
	return espreitando or certeira or not _corda.is_empty()

func mult_velocidade() -> float:
	var m := 1.0
	if not _corda.is_empty():
		m = float(_corda.andar)
	if _montado():
		m *= 1.0 + _f("sela_de_campeio", "velocidade", 0.25)
	return m

func ao_esquivar() -> void:
	_interromper_mira()

func ao_receber_dano(quantidade: int, fonte: Node, _continuo := false) -> int:
	if quantidade <= 0 or fonte == null:
		return quantidade
	var e = _enfraquecidos.get(fonte.get_instance_id())
	if e != null:
		return maxi(1, int(round(quantidade * (1.0 - float(e.frac)))))
	return quantidade

func _on_morte(ator: Node, _quem: Node) -> void:
	if not _vivo():
		return
	if ator == p:
		# caiu: a corda afrouxa sem atirar e a espreita, o Martelo e a roda param
		_cancelar_corda()
		_parar_espreita()
		_martelo = {}
		_roda_fechar()
		return
	if ator == _peleja_alvo and _peleja_t > 0.0:
		_peleja_alvo = null
		var menos := float(param("peleja_de_feira", "martelo", 0.0))
		if menos > 0.0 and p.cds.has("martelo_agalopado"):
			var c: Array = p.cds["martelo_agalopado"]
			c[0] = maxf(0.0, float(c[0]) - menos)
			Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 8), "Peleja ganha", OURO, 13)
	if ator == _cao:
		_volta_cao = _f("cao_e_carcara", "volta", 8.0)
	elif ator == _carcara:
		_volta_carcara = _f("cao_e_carcara", "volta", 8.0)

func tick(delta: float, inp: PlayerInput) -> void:
	_cd_basico = maxf(0.0, _cd_basico - delta)
	var quieto := inp.move == Vector2.ZERO and inp.move_target == null and not p.dashing()
	_parado_t = _parado_t + delta if quieto else 0.0
	_tick_vigia()
	_tick_foco(delta, quieto)
	_tick_espreita(delta, inp, quieto)
	if not _corda.is_empty():
		_tick_corda(delta, inp)
	_tick_cancoes(delta)
	_tick_martelo(delta)
	_tick_marcas(delta)
	_tick_bichos(delta)
	_tick_roda(delta)

func _tick_foco(delta: float, quieto: bool) -> void:
	var regen := 0.0
	if quieto:
		if _parado():
			regen = _f("caca_de_espera", "regen", 17.0)
			if _vigia:
				regen *= 1.0 + _pf("vigia_da_pedra", "foco")
	else:
		regen = _pf("corda_de_caroa", "andando")
		if _montado():
			regen += _f("sela_de_campeio", "foco_andando", 6.0)
	if espreitando:
		regen += _f("caca_de_espera", "regen_espreita", 45.0)
	if regen > 0.0:
		ganhar(regen * delta)

func _tick_vigia() -> void:
	var antes := _vigia
	_vigia = grau("vigia_da_pedra") > 0 and _parado_t >= _f("vigia_da_pedra", "parado", 1.0)
	if _vigia and not antes:
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 4), "Vigia", VERDE, 12)

# --- Caca de Espera (R) -----------------------------------------------------------------
func _tick_espreita(delta: float, inp: PlayerInput, quieto: bool) -> void:
	if certeira:
		_certeira_t -= delta
		if _certeira_t <= 0.0:
			certeira = false
	if _esperar_soltar_r and not inp.segurando("recarregar"):
		_esperar_soltar_r = false
	if espreitando:
		if not quieto or not inp.segurando("recarregar") or not _corda.is_empty():
			_parar_espreita()
			return
		_espreita_t += delta
		p._aim_hold = maxf(p._aim_hold, 0.2)
		if _espreita_t >= _f("caca_de_espera", "espreita", 1.0):
			_parar_espreita()
			_esperar_soltar_r = true
			_armar_certeira()
	elif inp.segurando("recarregar") and not _esperar_soltar_r and _corda.is_empty():
		if quieto:
			_iniciar_espreita()
		elif inp.just("recarregar"):
			Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 4), "Pare para espreitar", VERDE, 11)

func _iniciar_espreita() -> void:
	espreitando = true
	_espreita_t = 0.0
	_espreita_fx = Fx.manter(mundo(), "circulo", pos() + Vector2(0, -2), Vector2.RIGHT, 64.0, _f("caca_de_espera", "espreita", 1.0), cor())

func _parar_espreita() -> void:
	if not espreitando:
		return
	espreitando = false
	_espreita_t = 0.0
	if _espreita_fx != null and is_instance_valid(_espreita_fx) and _espreita_fx is EfeitoAnime:
		_espreita_fx.dissipar()
	_espreita_fx = null

func _armar_certeira() -> void:
	certeira = true
	_certeira_t = _f("caca_de_espera", "janela", 6.0)
	efeito("circulo", pos() + Vector2(0, -2), Vector2.RIGHT, 78.0)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 6), "Na mira!", OURO, 14)
	praticou("mecanica")

## Gasta a flecha certeira, se houver.
func _usar_certeira() -> bool:
	if not certeira:
		return false
	certeira = false
	return true

func teste_mecanica() -> void:
	_parar_espreita()
	_armar_certeira()

## Espaco, Esquiva ou variante: desfaz a espreita e solta a corda que estava esticada.
func _interromper_mira() -> void:
	_parar_espreita()
	if not _corda.is_empty():
		_soltar_corda()

# --- Flechada (botao esquerdo) ------------------------------------------------------
func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _cd_basico > 0.0 or not _corda.is_empty():
		return
	_parar_espreita()
	if _peixeira_pronta(dir):
		_peixeira(dir)
		return
	var id := "flechada_de_arco"
	_cd_basico = _f(id, "intervalo", 0.33) / (float(p.st.cadencia) * _cadencia_extra())
	golpe(dir, 0.2, 0.5)
	var d := int(round(randi_range(int(param(id, "dano_min", 20)), int(param(id, "dano_max", 24))) * mult(id)))
	var garantido := _usar_certeira()
	var atravessa := int(_f("caca_de_espera", "atravessa", 2.0)) if garantido else 0
	var fl = _flecha(dir, d, "flechada", _f(id, "velocidade", 840.0), _f(id, "vida", 0.62), atravessa, garantido)
	if garantido:
		fl.escala = 1.3
		efeito("perfurante", pos() + dir * 50.0 + Vector2(0, -26), dir, 84.0)

## Uma flecha do Arqueiro (o dano final sai no acerto, ver _calcular_acerto).
func _flecha(dir: Vector2, d: int, tipo: String, vel: float, vida: float, atravessa := 0, garantido := false, estilo := "flecha") -> Projectile:
	var fl = Flecha.new()
	fl.team = p.team
	fl.damage = d
	fl.dano_base = d
	fl.pierce = atravessa
	fl.shooter = p
	fl.style = estilo
	fl.tipo = tipo
	fl.garantido = garantido
	fl.velocity = dir.normalized() * vel
	fl.lifetime = vida * _alcance_mult()
	fl.color = OURO if garantido else cor()
	fl.position = p.global_position + dir.normalized() * 18.0
	fl.origem = p.global_position
	fl.height = 26.0
	fl.calcular = _calcular_acerto
	fl.ao_acertar = _acertou.bind(tipo)
	mundo().add_child(fl)
	return fl

## Toda flecha que acerta: Foco, cancoes, marca do Rastro Fresco e do carcara.
func _acertou(alvo: Node, _d: int, tipo: String) -> void:
	if not _vivo():
		return
	var foco := 0.0
	if tipo == "flechada":
		foco += _f("flechada_de_arco", "foco", 2.0)
		# Corda de Caroa: o Foco a mais por acerto so vale parado (andando e atirando sem
		# parar, o Foco nao pode encher mais que parado: a classe atira melhor parada)
		if _parado():
			foco += _pf("corda_de_caroa", "foco")
	if alvo.tem_estado("marcado") and alvo.fonte_estado("marcado") == p:
		foco += _pf("rastro_fresco", "foco")
	if alvo.tem_estado("preso"):
		foco += _pf("mao_de_armador", "foco")
	if foco > 0.0:
		ganhar(foco)
	_esticar_cancoes(_pf("arco_de_rabeca", "estica"))
	if tipo == "retesada" and grau("rastro_fresco") > 0 and alvo.alive:
		alvo.aplicar_estado("marcado", _f("rastro_fresco", "marca", 4.0), _f("rastro_fresco", "bonus", 0.08), p)
	# Deixa Trocada (Voz de Feira): a Flecha Retesada cala quem acerta (chefe nao)
	if tipo == "retesada" and grau("deixa_trocada") > 0 and alvo.alive and not alvo.resiste_controle:
		if alvo.has_method("interromper"):
			alvo.interromper()
		alvo.aplicar_estado("cego", _f("deixa_trocada", "cala", 1.0), 0.0, p)
	_carcara_marcar(alvo)

# --- habilidades ----------------------------------------------------------------------
func usar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, _inp: PlayerInput) -> bool:
	var tipo: String = Personagem.habilidade(id).get("tipo", "")
	if not _corda.is_empty() and tipo != "posicionamento":
		return false  # com a corda esticada, so o Espaco
	var ok := _despachar(id, acao, dir_mov, aim_dir, alvo)
	if ok:
		_parar_espreita()
	return ok

func _despachar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2) -> bool:
	match id:
		"flecha_retesada":
			return _retesar(id, acao, aim_dir)
		"ponta_de_lume":
			return _ponta_de_lume(id, aim_dir)
		"estrepes_de_aroeira":
			return _estrepes(id, aim_dir, alvo)
		"chocalho_de_isca":
			return _chocalho_jogar(id, aim_dir, alvo)
		"arapuca":
			return _arapuca(id, aim_dir, alvo)
		"pulo_de_moita":
			return _pulo_de_moita(id, aim_dir)
		"corda_de_arrasto":
			return _corda_de_arrasto(id, aim_dir)
		"flecha_do_ultimo_sol":
			return _mirar_ultimo_sol(id, acao, aim_dir)
		"matilha":
			return _matilha(id, alvo)
		"toada_de_feira":
			return _toada(id, aim_dir)
		"passo_trocado":
			return _passo_trocado(id, dir_mov)
		"cantiga_de_cais":
			return _cantiga(id, aim_dir)
		"rabecada":
			return _rabecada(id, aim_dir)
		"estouro_da_boiada":
			return _estouro(id, aim_dir)
		"martelo_agalopado":
			return _martelo_iniciar(id, aim_dir)
		"peleja_de_feira":
			return _peleja(id, alvo)
		"mundeu":
			return _mundeu(id, aim_dir, alvo)
		"pe_de_parede":
			return _pe_de_parede(id, aim_dir)
	return false

## O teste dos kits estica a corda ate o fim e solta.
func teste_habilidade(id: String, alvo: Vector2) -> bool:
	match id:
		"flecha_retesada", "flecha_do_ultimo_sol":
			var dir := (alvo - pos()).normalized()
			if dir == Vector2.ZERO:
				dir = Vector2.RIGHT
			if not usar(id, "", dir, dir, alvo, PlayerInput.new()):
				return false
			_corda.t = _corda.cheia
			_soltar_corda()
			return true
	return false

func _rumo(alvo: Vector2, padrao: Vector2) -> Vector2:
	var to := alvo - pos()
	return to.normalized() if to.length() > 4.0 else padrao

func _apagar(fx) -> void:
	if fx == null or not is_instance_valid(fx):
		return
	if fx is EfeitoAnime and fx.modo == "manter":
		fx.dissipar()
	else:
		fx.queue_free()

## Mao de Armador: Arapuca e Estrepes voltam mais rapido.
func _encurtar(id: String) -> void:
	var f := 1.0 - _pf("mao_de_armador", "encurta")
	if f >= 1.0:
		return
	var c: Array = p._cd(id)
	if float(c[0]) > 0.0 and absf(float(c[0]) - float(c[1])) < 0.001:
		c[0] = float(c[0]) * f
		c[1] = float(c[1]) * f

# --- corda segurada: Flecha Retesada e Flecha do Ultimo Sol ---------------------------
## Flecha Retesada: segura para esticar (anda a 55%), solta para disparar.
func _retesar(id: String, acao: String, dir: Vector2) -> bool:
	if not pagar(id, _f(id, "custo", 18.0)):
		return false
	var cheia := _f(id, "carga", 1.0)
	_corda = {"id": id, "acao": acao, "t": 0.0, "cheia": cheia, "dir": dir, "forcado": false,
		"andar": _f(id, "andar", 0.55), "cheio": false, "efeito": "perfurante"}
	golpe(dir, 0.2, 0.5)
	_corda.fx = Fx.preparar(mundo(), "perfurante", mao(dir), dir, 58.0, cheia, cor())
	return true

## Flecha do Ultimo Sol: pede Foco minimo; parado, a linha da mira aparece no chao.
func _mirar_ultimo_sol(id: String, acao: String, dir: Vector2) -> bool:
	if not p.estado_recarga(id).pronta:
		return false
	var minimo := _f(id, "foco_min", 30.0)
	if recurso + 0.001 < minimo:
		Events.toast.emit("Foco insuficiente (pede %d)" % int(minimo))
		return false
	if not pronta(id):
		return false
	var cheia := _f(id, "carga", 1.2)
	_corda = {"id": id, "acao": acao, "t": 0.0, "cheia": cheia, "dir": dir, "forcado": false,
		"andar": _f(id, "andar", 0.0), "cheio": false, "efeito": "feixe"}
	golpe(dir, 0.2, 0.5)
	_corda.fx = Fx.preparar(mundo(), "feixe", mao(dir), dir, 70.0, cheia, cor())
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = _f(id, "alcance", 900.0) * _alcance_mult()
	t.half_width = _f(id, "largura", 18.0)
	t.duration = 60.0
	t.color = OURO
	p.add_child(t)
	_corda.linha = t
	return true

func _tick_corda(delta: float, inp: PlayerInput) -> void:
	if not p.pode_agir():
		_cancelar_corda()  # atordoado ou derrubado: a flecha cai sem sair
		return
	var c := _corda
	c.t += delta
	if not c.forcado and inp.aim != Vector2.ZERO:
		var to: Vector2 = inp.aim - pos()
		if to.length() > 4.0:
			c.dir = to.normalized()
	p.face(c.dir)
	p._aim_hold = maxf(p._aim_hold, 0.2)
	var fx = c.get("fx")
	if fx != null and is_instance_valid(fx):
		fx.global_position = mao(c.dir)
		fx.rotation = c.dir.angle()
	var linha = c.get("linha")
	if linha != null and is_instance_valid(linha):
		linha.dir = c.dir
	if not c.cheio and c.t >= c.cheia:
		c.cheio = true
		_apagar(fx)
		c.fx = Fx.manter(mundo(), c.efeito, mao(c.dir), c.dir, 66.0, 99.0, cor())
		if linha != null and is_instance_valid(linha):
			linha.color = Color(1.0, 0.95, 0.6)
	var solta := false
	if c.forcado:
		solta = c.t >= c.cheia
	else:
		solta = not inp.segurando(c.acao) or c.t >= c.cheia + 3.0
	if solta:
		_soltar_corda()

## Desfaz a corda esticada sem atirar (atordoado, caiu, trocou de classe).
func _cancelar_corda() -> void:
	if _corda.is_empty():
		return
	var c := _corda
	_corda = {}
	_apagar(c.get("fx"))
	var linha = c.get("linha")
	if linha != null and is_instance_valid(linha):
		linha.cancel()

func _soltar_corda() -> void:
	var c := _corda
	_corda = {}
	_apagar(c.get("fx"))
	var linha = c.get("linha")
	if linha != null and is_instance_valid(linha):
		linha.cancel()
	var k := clampf(float(c.t) / maxf(0.01, float(c.cheia)), 0.0, 1.0)
	if c.id == "flecha_do_ultimo_sol":
		_ultimo_sol(c.dir, k)
	else:
		_disparar_retesada(c.dir, k)

func _disparar_retesada(dir: Vector2, k: float) -> void:
	var id := "flecha_retesada"
	var cheia := k >= 0.999
	var d := lerpf(_f(id, "dano_min", 17.0), _f(id, "dano_max", 43.0), k) * mult(id)
	var vel := lerpf(_f(id, "vel_min", 700.0), _f(id, "vel_max", 970.0), k)
	var vida := lerpf(_f(id, "vida_min", 0.52), _f(id, "vida_max", 0.64), k)
	var atravessa := int(param(id, "atravessa_cheia" if cheia else "atravessa", 2))
	var garantido := _usar_certeira()
	if garantido:
		atravessa += int(_f("caca_de_espera", "atravessa", 2.0))
	golpe(dir, 0.25, 0.4)
	efeito("perfurante", pos() + dir * 64.0 + Vector2(0, -26), dir, 104.0 * (0.7 + 0.3 * k))
	var fl = _flecha(dir, int(round(d)), "retesada", vel, vida, atravessa, garantido)
	fl.escala = 1.0 + 0.5 * k
	Events.screen_shake.emit(2.0 + 3.0 * k)
	if cheia and grau("assobio_de_estrada") > 0:
		_assobio()

## Assobio de Estrada (Voz de Feira): a corda cheia assobia e apressa quem esta perto.
func _assobio() -> void:
	var id := "assobio_de_estrada"
	var raio := _f(id, "raio", 200.0)
	for a in aliados(pos(), raio):
		a.aplicar_estado("apressado", _f(id, "duracao", 3.0), _f(id, "pressa", 0.1), p)
	efeito("onda", pos() + Vector2(0, -30), Vector2.RIGHT, raio * 0.6)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 4), "Assobio", VERDE, 11)

## Flecha do Ultimo Sol: linha que atravessa a tela (ate a parede), com todo o Foco.
func _ultimo_sol(dir: Vector2, k: float) -> void:
	var id := "flecha_do_ultimo_sol"
	var frac := clampf(recurso / maxf(1.0, recurso_max()), 0.0, 1.0)
	recurso = 0.0
	var base := _f(id, "dano_max", 100.0) * frac * (0.5 + 0.5 * k) * mult(id)
	var comp := _ate_a_parede(pos(), dir, _f(id, "alcance", 900.0) * _alcance_mult())
	var alvos := Combat.alvos_linha(arvore(), pos(), dir, comp, _f(id, "largura", 18.0), TEAM_ALVO)
	var de := pos()
	alvos.sort_custom(func(a, b): return (a.global_position - de).dot(dir) < (b.global_position - de).dot(dir))
	golpe(dir, 0.3, 0.6)
	var prega := float(param(id, "prega", 0.0))
	for i in alvos.size():
		var a = alvos[i]
		var dist := de.distance_to(a.global_position)
		var r := _rolar(a, int(round(base * _mult_flecha(a, dist, "ultimo_sol"))), dist, false)
		a.take_damage(r[0], p, r[1], dir * 220.0)
		_acertou(a, r[0], "ultimo_sol")
		if i == 0 and prega > 0.0 and a.alive and not a.resiste_controle:
			a.aplicar_estado("preso", prega, 0.0, p)
	efeito("feixe", de + dir * comp * 0.5 + Vector2(0, -26), dir, comp)
	efeito("perfurante", mao(dir) + dir * 30.0, dir, 120.0)
	Events.screen_shake.emit(9.0)

func _ate_a_parede(de: Vector2, dir: Vector2, comp: float) -> float:
	var q := PhysicsRayQueryParameters2D.create(de, de + dir * comp, Combat.LAYER_MUNDO)
	var hit := p.get_world_2d().direct_space_state.intersect_ray(q)
	return comp if hit.is_empty() else maxf(40.0, de.distance_to(hit.position))

# --- base -------------------------------------------------------------------------------
## Ponta de Lume: a flecha crava e estoura 0,5 s depois, em area (dano de Lume).
func _ponta_de_lume(id: String, dir: Vector2) -> bool:
	if not pagar(id, _f(id, "custo", 30.0)):
		return false
	golpe(dir, 0.25, 0.4)
	preparo("ignicao", mao(dir), dir, 58.0, 0.09)
	_ponta_soltar(id, dir)
	return true

func _ponta_soltar(id: String, dir: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not p.alive:
		return
	var fl = _flecha(dir, 1, "ponta", _f(id, "velocidade", 760.0), _f(id, "vida", 0.6), 0, false, "lume")
	fl.cravar = true
	fl.color = LUME
	fl.escala = 1.15
	fl.ao_cravar = func(alvo: Node) -> void: _ponta_cravou(id, alvo)
	fl.ao_terminar = func(onde: Vector2) -> void: _ponta_no_chao(id, onde)

func _ponta_cravou(id: String, alvo: Node) -> void:
	if not _vivo():
		return
	efeito("ignicao", alvo.global_position + Vector2(0, -30), Vector2.UP, 40.0)
	var t := Telegraph.new()
	t.shape = "circle"
	t.radius = _f(id, "raio", 70.0)
	t.duration = _f(id, "atraso", 0.5)
	t.color = LUME
	t.on_fire = func() -> void:
		if is_instance_valid(alvo):
			_ponta_estoura(id, alvo.global_position)
	alvo.add_child(t)

func _ponta_no_chao(id: String, onde: Vector2) -> void:
	if not _vivo():
		return
	efeito("ignicao", onde + Vector2(0, -12), Vector2.UP, 36.0)
	aviso("circle", onde, _f(id, "atraso", 0.5), func() -> void: _ponta_estoura(id, onde), _f(id, "raio", 70.0), Vector2.RIGHT, 200.0, 12.0, 0.6, LUME)

func _ponta_estoura(id: String, centro: Vector2) -> void:
	if not _vivo():
		return
	var raio := _f(id, "raio", 70.0)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	ferir(alvos, int(round(dano(id) * _mult_geral())), centro, 200.0, false)
	var queima := float(param(id, "queima", 0.0))
	if queima > 0.0:
		for a in alvos:
			if a.alive:
				a.aplicar_estado("queimando", _f(id, "queima_dur", 3.0), queima, p)
	efeito("cartucho", centro + Vector2(0, -raio * 0.4), Vector2.RIGHT, raio * 1.72)
	Events.screen_shake.emit(5.0)

## Estrepes de Aroeira: chovem no ponto do mouse (aviso), ferem e ficam no chao.
func _estrepes(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not pagar(id, _f(id, "custo", 25.0)):
		return false
	_encurtar(id)
	var onde := no_alcance(alvo, _f(id, "alcance", 330.0))
	var rumo := _rumo(onde, dir)
	golpe(rumo, 0.25, 0.3)
	preparo("chuva", mao(rumo), rumo, 58.0, 0.09)
	aviso("circle", onde, _f(id, "aviso", 0.36), func() -> void: _estrepes_cair(id, onde), _f(id, "raio", 80.0))
	return true

func _estrepes_cair(id: String, onde: Vector2) -> void:
	if not _vivo():
		return
	var raio := _f(id, "raio", 80.0)
	ferir(Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO), int(round(dano(id) * _mult_geral())), onde, 0.0, false)
	efeito("chuva", onde + Vector2(0, -raio * 0.5), Vector2.RIGHT, raio * 2.0)
	_criar_estrepes(onde, raio, _f(id, "duracao", 5.0), _f(id, "lento", 0.3), _f(id, "sangra", 6.0))

func _criar_estrepes(onde: Vector2, raio: float, dur: float, lento: float, sangra: float) -> void:
	var z = Armadilha.new()
	z.estilo = "estrepes"
	z.raio = raio
	z.duracao = dur
	z.cor = cor()
	z.aura = func(centro: Vector2, r: float) -> void:
		if not _vivo():
			return
		for a in Combat.alvos_circulo(arvore(), centro, r, TEAM_ALVO):
			if lento > 0.0:
				a.aplicar_estado("lento", 0.6, lento, p)
			if sangra > 0.0:
				a.aplicar_estado("sangrando", 1.0, sangra, p)
	mundo().add_child(z)
	z.global_position = onde
	_guardar_armadilha(z)

func _guardar_armadilha(z: Node) -> void:
	_armadilhas = _armadilhas.filter(func(x): return is_instance_valid(x) and x.ativa())
	_armadilhas.append(z)

## A armadilha ativa mais perto de `onde`, ate `raio` px (Corda de Arrasto).
func _armadilha_perto(onde: Vector2, raio: float):
	var melhor = null
	var dmin := raio
	for z in _armadilhas:
		if not is_instance_valid(z) or not z.ativa():
			continue
		var d := onde.distance_to(z.global_position)
		if d <= dmin:
			dmin = d
			melhor = z
	return melhor

## Chocalho de Isca: o chocalho cai no ponto do mouse e provoca quem esta perto.
func _chocalho_jogar(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not pronta(id):
		return false
	var onde := no_alcance(alvo, _f(id, "alcance", 300.0))
	var rumo := _rumo(onde, dir)
	golpe(rumo, 0.25, 0.3)
	preparo("circulo", mao(rumo), rumo, 58.0, 0.09)
	_chocalho_cair(id, onde)
	return true

func _chocalho_cair(id: String, onde: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	if _chocalho != null and is_instance_valid(_chocalho) and _chocalho.alive:
		_chocalho._sumir()
	var ch = Chocalho.new()
	ch.dono = p
	ch.duracao = _f(id, "duracao", 3.0)
	ch.max_hp = int(param(id, "golpes", 3))
	ch.raio = _f(id, "raio", 130.0)
	ch.team = Combat.TEAM_JOGADOR
	var foco := float(param(id, "foco", 0.0))
	# Badalo de Madrinha (Voz de Feira): quando o chocalho cala, quem estava em volta fica lento
	var lento := _pf("badalo_de_madrinha", "lento")
	var lento_dur := _f("badalo_de_madrinha", "lento_dur", 2.0)
	var raio_ch: float = ch.raio
	if foco > 0.0 or lento > 0.0:
		ch.ao_calar = func() -> void:
			if not _vivo():
				return
			if foco > 0.0:
				ganhar(foco)
				Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 4), "+%d Foco" % int(foco), VERDE, 12)
			if lento > 0.0:
				for a in Combat.alvos_circulo(arvore(), onde, raio_ch, TEAM_ALVO):
					a.aplicar_estado("lento", lento_dur, lento, p)
				efeito("circulo", onde + Vector2(0, -6), Vector2.RIGHT, raio_ch * 1.2)
	mundo().add_child(ch)
	ch.global_position = onde
	_chocalho = ch
	efeito("circulo", onde + Vector2(0, -6), Vector2.RIGHT, ch.raio * 1.6)

# --- Cacador ----------------------------------------------------------------------------
func _max_arapucas() -> int:
	return int(param("arapuca", "max", 2)) + int(_pf("mao_de_armador", "arapucas"))

## Arapuca: arma no ponto do mouse; o primeiro que pisa fica preso e exposto.
func _arapuca(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not pronta(id):
		return false
	_encurtar(id)
	var onde := no_alcance(alvo, _f(id, "alcance", 300.0))
	var rumo := _rumo(onde, dir)
	golpe(rumo, 0.25, 0.3)
	preparo("circulo", mao(rumo), rumo, 58.0, 0.09)
	_arapuca_armar(id, onde)
	return true

func _arapuca_armar(id: String, onde: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	var armadas := _armadilhas.filter(func(x): return is_instance_valid(x) and x.ativa() and x.estilo == "arapuca")
	while armadas.size() >= _max_arapucas():
		armadas[0].recolher()
		armadas.remove_at(0)
	var z = Armadilha.new()
	z.estilo = "arapuca"
	z.gatilho = _f(id, "gatilho", 24.0)
	z.raio = z.gatilho
	z.duracao = _f(id, "duracao", 30.0)
	z.cor = cor()
	z.ao_disparar = func(a: Node) -> void: _arapuca_fecha(id, a)
	mundo().add_child(z)
	z.global_position = onde
	_guardar_armadilha(z)
	efeito("circulo", onde + Vector2(0, -4), Vector2.RIGHT, 56.0)

func _arapuca_fecha(id: String, a: Node) -> void:
	if not _vivo() or not _valido(a):
		return
	a.take_damage(int(round(dano(id) * _mult_geral())), p, false, Vector2.ZERO)
	var prende := _f(id, "prende", 1.5)
	if a.resiste_controle:
		a.aplicar_estado("lento", prende, _f(id, "lento_chefe", 0.5), p)
	else:
		a.aplicar_estado("preso", prende, 0.0, p)
	a.aplicar_estado("vulneravel", _f(id, "exposto_dur", 5.0), _f(id, "exposto", 0.15), p)
	efeito("corte", a.global_position + Vector2(0, -22), Vector2.UP, 84.0)

## Pulo de Moita (Espaco): pula para tras da mira, deixa estrepes e solta o Tiro Triplo.
func _pulo_de_moita(id: String, aim_dir: Vector2) -> bool:
	if not p.pode_andar() or not pronta(id):
		return false
	_interromper_mira()
	var dir := -aim_dir
	var dur := _f(id, "duracao", 0.28)
	var inicio := pos()
	preparo("rolamento", pos() + Vector2(0, -11), dir, 64.0, 0.12)
	p._dash(dir, _f(id, "distancia", 170.0) / dur, dur, true)
	efeito("rolamento", inicio + Vector2(0, -12), dir, 95.0)
	_criar_estrepes(inicio, _f(id, "raio", 60.0), _f(id, "estrepes", 3.0), _f(id, "lento", 0.3), 0.0)
	_pulo_triplo(id, aim_dir, dur)
	return true

func _pulo_triplo(id: String, dir: Vector2, atraso: float) -> void:
	await arvore().create_timer(atraso, false).timeout
	if not _vivo() or not p.alive:
		return
	golpe(dir, 0.22, 0.5)
	efeito("triplo", pos() + dir * 58.0 + Vector2(0, -26), dir, 102.0)
	var d := dano(id)  # o bonus de cada alvo sai no acerto (_mult_flecha)
	var ab := _f(id, "abertura", 0.22)
	var n := int(param(id, "flechas", 3))
	for i in n:
		var ang := -ab + 2.0 * ab * float(i) / float(maxi(1, n - 1))
		_flecha(dir.rotated(ang), d, "triplo", _f(id, "velocidade", 830.0), _f(id, "vida", 0.58))

## Corda de Arrasto: flecha com corda que puxa o alvo para a armadilha mais perto dele.
func _corda_de_arrasto(id: String, dir: Vector2) -> bool:
	if not pagar(id, _f(id, "custo", 20.0)):
		return false
	golpe(dir, 0.25, 0.4)
	preparo("perfurante", mao(dir), dir, 58.0, 0.09)
	_corda_soltar(id, dir)
	return true

func _corda_soltar(id: String, dir: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not p.alive:
		return
	var alvos := int(param(id, "alvos", 1))
	var fl = _flecha(dir, int(round(dano(id))), "corda", _f(id, "velocidade", 900.0), _f(id, "vida", 0.55), alvos - 1)
	fl.color = COURO
	fl.ao_acertar = func(a: Node, d: int) -> void:
		_acertou(a, d, "corda")
		_arrastar(id, a)

func _arrastar(id: String, a: Node) -> void:
	if not _vivo() or not _valido(a):
		return
	var to: Vector2 = a.global_position - pos()
	var rumo := to.normalized() if to.length() > 1.0 else Vector2.RIGHT
	var de_mao := mao(rumo)
	var ate: Vector2 = a.global_position + Vector2(0, -24)
	efeito("feixe", (de_mao + ate) * 0.5, (ate - de_mao).normalized(), de_mao.distance_to(ate))
	if a.resiste_controle:
		Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 6), "Firme", COURO, 12)
		return
	var destino := pos()
	var folga := 46.0
	var z = _armadilha_perto(a.global_position, _f(id, "procura", 260.0))
	if z != null:
		destino = z.global_position
		folga = 0.0
	var para: Vector2 = destino - a.global_position
	var dist := minf(para.length() - folga, _f(id, "arrasto", 110.0))
	if dist > 4.0:
		a.knockback += para.normalized() * dist * 12.0

# --- Mateiro ----------------------------------------------------------------------------
func _novo_bicho(especie: String, dur: float, temporario: bool):
	var b = Bicho.new()
	var carcara := especie == "carcara"
	b.dono = p
	b.sprite_sheet = "fauna/carcara" if carcara else "fauna/cachorro"
	b.atlas = ""
	b.duracao = dur
	b.max_hp = 70 if carcara else 140
	b.team = Combat.TEAM_JOGADOR
	b.display_name = "Carcará" if carcara else "Cão de caça"
	b.estilo = ""
	b.alcance = 46.0
	b.efeito_golpe = "estocada" if carcara else "corte"
	b.empurrao = 60.0
	b.temporario = temporario
	b.voa = carcara
	b.altura_voo = 30.0 if carcara else 0.0
	b.distancia_dono = 50.0 if carcara else 64.0
	mundo().add_child(b)
	b.global_position = pos() + (Vector2(24, -12) if carcara else Vector2(-30, 14))
	return b

func _limpar_bichos() -> void:
	for b in [_cao, _carcara]:
		if b != null and is_instance_valid(b) and b.alive:
			b._sumir()
	_cao = null
	_carcara = null
	_marca_alvo = null

## Cao e Carcara: companheiros sempre por perto (voltam 8 s depois de cair).
func _tick_bichos(delta: float) -> void:
	if grau("cao_e_carcara") <= 0:
		if _cao != null or _carcara != null:
			_limpar_bichos()
		return
	_volta_cao = maxf(0.0, _volta_cao - delta)
	_volta_carcara = maxf(0.0, _volta_carcara - delta)
	if not _valido(_cao) and _volta_cao <= 0.0:
		_cao = _novo_bicho("cao", 1.0e9, false)
	if not _valido(_carcara) and _volta_carcara <= 0.0:
		_carcara = _novo_bicho("carcara", 1.0e9, false)
	if _valido(_carcara) and not _carcara.cacando():
		_carcara.pairar_em = _marca_alvo if _valido(_marca_alvo) and _marca_alvo.tem_estado("marcado") else null
	_segura_cd = maxf(0.0, _segura_cd - delta)
	if _segura_cd <= 0.0 and _valido(_cao) and not _cao.cacando():
		var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, _f("cao_e_carcara", "perto", 90.0), 1)
		if not perto.is_empty():
			_cao_segura(perto[0])

func _cao_segura(a: Node) -> void:
	_segura_cd = _f("cao_e_carcara", "segura_a_cada", 6.0)
	var de: Vector2 = _cao.global_position
	var lado: Vector2 = (de - a.global_position).normalized() if de.distance_to(a.global_position) > 1.0 else Vector2.LEFT
	_cao.global_position = a.global_position + lado * 22.0
	_cao.face(-lado)
	_cao.animar_ataque(0.3)
	a.aplicar_estado("preso", _f("cao_e_carcara", "segura", 1.0), 0.0, p)
	efeito("corte", a.global_position + Vector2(0, -18), -lado, 70.0)
	Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 4), "Pega!", COURO, 12)

## O carcara marca o ultimo alvo atingido (+10% de dano do Mateiro).
func _carcara_marcar(a: Node) -> void:
	if grau("cao_e_carcara") <= 0 or not _valido(a):
		return
	a.aplicar_estado("marcado", _f("cao_e_carcara", "marca_dur", 4.0), _f("cao_e_carcara", "marca", 0.1), p)
	_marca_alvo = a

## Matilha: cao e carcara atacam juntos o marcado (ou o inimigo mais perto do mouse).
func _matilha(id: String, alvo_mouse: Vector2) -> bool:
	var alvo = null
	if _valido(_marca_alvo) and _marca_alvo.tem_estado("marcado"):
		alvo = _marca_alvo
	else:
		var l := Combat.nearest(arvore(), alvo_mouse, TEAM_ALVO, _f(id, "procura", 300.0), 1)
		alvo = l[0] if l.size() > 0 else null
	if alvo == null:
		Events.toast.emit("Nenhuma caça perto do mouse")
		return false
	if not pronta(id):
		return false
	var dur := _f(id, "duracao", 4.0)
	var dps := _f(id, "dps", 30.0) * mult(id) * _mult_geral()
	var bichos: Array = []
	if grau("cao_e_carcara") > 0:
		if not _valido(_cao):
			_cao = _novo_bicho("cao", 1.0e9, false)
		if not _valido(_carcara):
			_carcara = _novo_bicho("carcara", 1.0e9, false)
		bichos = [_cao, _carcara]
	else:
		bichos = [_novo_bicho("cao", dur + 1.0, true), _novo_bicho("carcara", dur + 1.0, true)]
	var troca: bool = param(id, "troca", false) == true
	var segura := _f(id, "segura", 1.0)
	var ja_segurou := [false]
	for i in bichos.size():
		var b = bichos[i]
		b.caca_t = dur
		b.alvo_fixo = alvo
		b.trocar = troca
		b.intervalo = 0.5
		b._t_ataque = 0.15 * i
		b.dano = maxi(1, int(round(dps * (0.53 if i == 0 else 0.47) * 0.5)))
		if i == 0:
			b.ao_acertar = func(a: Node, _d: int) -> void:
				if not ja_segurou[0] and is_instance_valid(a) and a.alive:
					ja_segurou[0] = true
					a.aplicar_estado("preso", segura, 0.0, p)
		else:
			b.ao_acertar = func(a: Node, _d: int) -> void: _carcara_marcar(a)
	var rumo := _rumo(alvo.global_position, Vector2.RIGHT)
	golpe(rumo, 0.25, 0.4)
	preparo("onda", mao(rumo), rumo, 58.0, 0.09)
	_matilha_contato(alvo)
	return true

func _matilha_contato(alvo: Node) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not _valido(alvo):
		return
	efeito("circulo", alvo.global_position + Vector2(0, -4), Vector2.RIGHT, 70.0)
	Fx.texto(mundo(), alvo.global_position + Vector2(0, -alvo.altura() - 6), "Pega!", COURO, 14)

## Mateiro com inimigo colado: a Flechada vira golpe de peixeira (poder corpo a corpo).
func _peixeira_pronta(dir: Vector2) -> bool:
	if grau("cao_e_carcara") <= 0:
		return false
	var alc := _f("cao_e_carcara", "peixeira_alcance", 70.0)
	return not Combat.alvos_cone(arvore(), pos(), dir, alc, 0.9, TEAM_ALVO).is_empty()

func _peixeira(dir: Vector2) -> void:
	var id := "cao_e_carcara"
	_cd_basico = _f(id, "peixeira_intervalo", 0.4) / float(p.st.cadencia)
	golpe(dir, 0.2, 0.4)
	var d := int(round(randi_range(int(param(id, "peixeira_min", 26)), int(param(id, "peixeira_max", 32))) * mult(id) * _mult_geral()))
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "peixeira_alcance", 70.0) + 8.0, 0.9, TEAM_ALVO)
	ferir(alvos, d, pos(), 90.0)
	for a in alvos:
		_carcara_marcar(a)
	efeito("corte", pos() + dir * 34.0 + Vector2(0, -22), dir, 78.0)

# --- Cantador ---------------------------------------------------------------------------
func _tocar(id: String, dur: float) -> void:
	_cancoes[id] = {"t": dur, "total": dur, "extra": 0.0}
	if _cancao_fx == null or not is_instance_valid(_cancao_fx):
		_cancao_fx = Cancao.new()
		p.add_child(_cancao_fx)
	_aura_t = 0.0

func _tick_cancoes(delta: float) -> void:
	for id in _cancoes.keys():
		_cancoes[id].t -= delta
		if _cancoes[id].t <= 0.0:
			_cancoes.erase(id)
	if _cancao_fx != null and is_instance_valid(_cancao_fx):
		var toada = _cancoes.get("toada_de_feira")
		var cantiga = _cancoes.get("cantiga_de_cais")
		_cancao_fx.toada = float(toada.t) / maxf(1.0, float(toada.total)) if toada != null else 0.0
		_cancao_fx.cantiga = float(cantiga.t) / maxf(1.0, float(cantiga.total)) if cantiga != null else 0.0
		_cancao_fx.raio_toada = _f("toada_de_feira", "raio", 200.0)
		_cancao_fx.raio_cantiga = _f("cantiga_de_cais", "raio", 200.0)
	if _cancoes.is_empty():
		return
	_aura_t -= delta
	if _aura_t <= 0.0:
		_aura_t = 0.25
		_aplicar_cancoes()
	# Toada no grau 3: o Espaco recarrega mais rapido
	var espaco := float(param("toada_de_feira", "espaco", 0.0)) if _cancoes.has("toada_de_feira") else 0.0
	if espaco > 0.0:
		var sid := Personagem.habilidade_no_slot("esquiva")
		if p.cds.has(sid) and float(p.cds[sid][0]) > 0.0:
			p.cds[sid][0] = maxf(0.0, float(p.cds[sid][0]) - delta * espaco)

func _aplicar_cancoes() -> void:
	if _cancoes.has("toada_de_feira"):
		var id := "toada_de_feira"
		for a in aliados(pos(), _f(id, "raio", 200.0)):
			a.aplicar_estado("apressado", 0.5, _f(id, "velocidade", 0.1), p)
	if _cancoes.has("cantiga_de_cais"):
		var id := "cantiga_de_cais"
		var socorro := float(param(id, "socorro", 0.0))
		for a in aliados(pos(), _f(id, "raio", 200.0)):
			a.aplicar_estado("protegido", 0.5, _f(id, "protecao", 0.1), p)
			if socorro > 0.0 and a.hp < a.max_hp * socorro and not _socorridos.has(a.get_instance_id()):
				_socorridos[a.get_instance_id()] = true
				curar(a, int(round(a.max_hp * _f(id, "cura", 0.1))))
				efeito("guarda", a.global_position + Vector2(0, -34), Vector2.RIGHT, 62.0)

## Arco de Rabeca: cada flecha que acerta estica as cancoes (ate um teto por cancao).
func _esticar_cancoes(seg: float) -> void:
	if seg <= 0.0 or _cancoes.is_empty():
		return
	var teto := _pf("arco_de_rabeca", "max", 4.0)
	for id in _cancoes:
		var c: Dictionary = _cancoes[id]
		var mais := minf(seg, teto - float(c.extra))
		if mais > 0.0:
			c.t += mais
			c.extra += mais

## Toada: a cancao toca e acelera o Cantador e os aliados perto.
func _toada(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	golpe(dir, 0.3, 0.3)
	preparo("onda", mao(dir), dir, 58.0, 0.09)
	_tocar(id, _f(id, "duracao", 8.0))
	_cancao_contato(id, "onda")
	return true

## Cantiga de Cais: os aliados perto recebem menos dano enquanto ela toca.
func _cantiga(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	golpe(dir, 0.3, 0.3)
	preparo("guarda", mao(dir), dir, 58.0, 0.09)
	_tocar(id, _f(id, "duracao", 8.0))
	_socorridos = {}
	_cancao_contato(id, "guarda")
	return true

func _cancao_contato(id: String, fx: String) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo():
		return
	if fx == "onda":
		efeito("onda", pos() + Vector2(0, -30), Vector2.RIGHT, _f(id, "raio", 200.0) * 0.9)
	else:
		for a in aliados(pos(), _f(id, "raio", 200.0)):
			efeito("guarda", a.global_position + Vector2(0, -34), Vector2.RIGHT, 62.0)
	_aplicar_cancoes()

## Passo Trocado (Espaco): passo de danca invulneravel; impulso aos aliados perto.
func _passo_trocado(id: String, dir: Vector2) -> bool:
	if not p.pode_andar() or not pronta(id):
		return false
	_interromper_mira()
	var dur := _f(id, "duracao", 0.22)
	preparo("circulo", pos() + Vector2(0, -11), dir, 58.0, 0.09)
	p._dash(dir, _f(id, "distancia", 120.0) / dur, dur, true)
	for a in aliados(pos(), _f(id, "raio", 150.0)):
		a.aplicar_estado("apressado", _f(id, "impulso_dur", 1.5), _f(id, "impulso", 0.2), p)
	var estica := float(param(id, "estica", 0.0))
	if estica > 0.0:
		for cid in _cancoes:
			_cancoes[cid].t += estica
	_passo_fim(dur)
	return true

func _passo_fim(dur: float) -> void:
	await arvore().create_timer(dur, false).timeout
	if _vivo():
		efeito("circulo", pos() + Vector2(0, -4), Vector2.RIGHT, 70.0)

## Rabecada: nota rasgada em cone que atordoa e corta o golpe do inimigo.
func _rabecada(id: String, dir: Vector2) -> bool:
	if not pagar(id, _f(id, "custo", 25.0)):
		return false
	golpe(dir, 0.3, 0.4)
	preparo("repulsao", mao(dir), dir, 58.0, 0.09)
	_rabecada_som(id, dir)
	return true

func _rabecada_som(id: String, dir: Vector2) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not p.alive:
		return
	var alc := _f(id, "alcance", 130.0)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alc, _f(id, "meio_angulo", 0.7), TEAM_ALVO)
	ferir(alvos, int(round(dano(id) * _mult_geral())), pos(), _f(id, "empurrao", 0.0), false)
	for a in alvos:
		if not a.alive:
			continue
		if a.has_method("interromper"):
			a.interromper()
		if not a.resiste_controle:
			a.aplicar_estado("atordoado", _f(id, "atordoa", 0.6), 0.0, p)
	efeito("repulsao", pos() + dir * alc * 0.45 + Vector2(0, -24), dir, alc * 1.1)
	Events.screen_shake.emit(3.0)

# --- Aboiador ---------------------------------------------------------------------------
## Estouro da Boiada: aviso em faixa; a manada sai de tras e atropela tudo no caminho.
func _estouro(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	golpe(dir, 0.35, 0.5)
	preparo("onda", mao(dir), dir, 58.0, 0.09)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 8), "Ê boi!", OURO, 14)
	var recuo := _f(id, "recuo", 120.0)
	var inicio := pos() - dir * recuo
	var comp := _f(id, "comprimento", 640.0) + recuo
	var ml := _f(id, "meia_largura", 65.0)
	aviso("line", inicio, _f(id, "aviso", 0.6), func() -> void: _boiada(id, inicio, dir, comp, ml), 60.0, dir, comp, ml, 0.6, COURO)
	return true

func _boiada(id: String, inicio: Vector2, dir: Vector2, comp: float, ml: float) -> void:
	if not _vivo():
		return
	var b = Boiada.new()
	b.dir = dir
	b.comprimento = comp
	b.meia_largura = ml
	b.velocidade = _f(id, "velocidade", 900.0)
	b.volta = param(id, "volta", false) == true
	var d := int(round(dano(id) * _mult_geral()))
	var derruba := _f(id, "derruba", 0.5)
	var d_volta := int(round(d * _f(id, "volta_dano", 0.6)))
	b.ao_atropelar = func(a: Node, sentido: Vector2) -> void:
		if not _vivo() or not _valido(a):
			return
		a.take_damage(d if sentido.dot(dir) > 0.0 else d_volta, p, false, sentido * 260.0)
		if a.alive and not a.resiste_controle:
			a.aplicar_estado("derrubado", derruba, 0.0, p)
		efeito("rolamento", a.global_position + Vector2(0, -14), sentido, 80.0)
	mundo().add_child(b)
	b.global_position = inicio
	Events.screen_shake.emit(6.0)

# --- Repentista -------------------------------------------------------------------------
## Martelo Agalopado: um verso por segundo; cada um fortalece e cala os inimigos perto.
func _martelo_iniciar(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	# o primeiro verso sai 0,09 s depois do preparo; os outros, um por segundo
	_martelo = {"restantes": int(param(id, "versos", 3)), "t": 0.91, "n": 0}
	preparo("onda", mao(dir), dir, 58.0, 0.09)
	return true

func _tick_martelo(delta: float) -> void:
	for i in range(_versos.size() - 1, -1, -1):
		_versos[i] -= delta
		if _versos[i] <= 0.0:
			_versos.remove_at(i)
	if _martelo.is_empty():
		return
	_martelo.t += delta
	if _martelo.t >= 1.0:
		_martelo.t -= 1.0
		_verso()

func _verso() -> void:
	var id := "martelo_agalopado"
	_martelo.n += 1
	_martelo.restantes -= 1
	var n: int = _martelo.n
	var ultimo: bool = _martelo.restantes <= 0
	var raio := _f(id, "raio", 180.0)
	_versos.append(_f(id, "dano_dur", 8.0))
	var cala := _f(id, "cala", 1.0)
	var enfraquece := 0.0
	if ultimo and float(param(id, "cala_final", 0.0)) > 0.0:
		cala = _f(id, "cala_final", 3.0)
		enfraquece = _f(id, "enfraquece", 0.1)
	for a in Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO):
		if enfraquece > 0.0:
			_enfraquecer(a, enfraquece, _f(id, "enfraquece_dur", 6.0))
		if a.resiste_controle:
			continue
		if a.has_method("interromper"):
			a.interromper()
		a.aplicar_estado("cego", cala, 0.0, p)
	p.animar_ataque(0.25)
	efeito("onda", pos() + Vector2(0, -30), Vector2.RIGHT, raio * 0.9)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 8), "Verso %d" % n, OURO, 13)
	if ultimo:
		_martelo = {}

func _enfraquecer(a: Node, frac: float, dur: float) -> void:
	var k := a.get_instance_id()
	var e = _enfraquecidos.get(k)
	if e == null or float(e.frac) <= frac:
		_enfraquecidos[k] = {"alvo": a, "t": maxf(dur, float(e.t) if e != null else 0.0), "frac": frac}
	else:
		e.t = maxf(float(e.t), dur)

func _tick_marcas(delta: float) -> void:
	for k in _enfraquecidos.keys():
		var e: Dictionary = _enfraquecidos[k]
		e.t -= delta
		if e.t <= 0.0 or not _valido(e.alvo):
			_enfraquecidos.erase(k)
	if _peleja_t > 0.0:
		_peleja_t -= delta
		if _peleja_t <= 0.0:
			_peleja_alvo = null

## Peleja: desafia o inimigo mais perto do mouse; ele bate mais fraco e apanha mais.
func _peleja(id: String, alvo_mouse: Vector2) -> bool:
	var l := Combat.nearest(arvore(), alvo_mouse, TEAM_ALVO, _f(id, "procura", 120.0), 1)
	var alvo = null
	if l.size() > 0 and l[0].global_position.distance_to(pos()) <= _f(id, "alcance", 420.0):
		alvo = l[0]
	if alvo == null:
		Events.toast.emit("Nenhum inimigo perto do mouse para a peleja")
		return false
	if not pronta(id):
		return false
	var rumo := _rumo(alvo.global_position, Vector2.RIGHT)
	golpe(rumo, 0.3, 0.5)
	preparo("circulo", mao(rumo), rumo, 58.0, 0.09)
	_peleja_contato(id, alvo)
	return true

func _peleja_contato(id: String, alvo: Node) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not _vivo() or not _valido(alvo):
		return
	var dur := _f(id, "duracao", 6.0)
	alvo.aplicar_estado("vulneravel", dur, _f(id, "exposto", 0.1), p)
	_enfraquecer(alvo, _f(id, "fraqueza", 0.15), dur)
	_peleja_alvo = alvo
	_peleja_t = dur
	efeito("circulo", alvo.global_position + Vector2(0, -6), Vector2.RIGHT, 84.0)
	Fx.texto(mundo(), alvo.global_position + Vector2(0, -alvo.altura() - 8), "Peleja!", OURO, 14)

# --- Supremas (Z, nivel 20) -------------------------------------------------------------
## Mundeu (Tocaia): o tronco de aroeira despenca no ponto do mouse, prende e expoe quem esta
## embaixo; logo depois o Arqueiro solta uma flecha certeira em cada alvo que o tronco pegou.
func _mundeu(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not pronta(id):
		return false
	var onde := no_alcance(alvo, _f(id, "alcance", 380.0))
	var rumo := _rumo(onde, dir)
	var raio := _f(id, "raio", 150.0)
	var espera := _f(id, "aviso", 0.8)
	golpe(rumo, 0.35, 0.6)
	preparo("circulo", mao(rumo), rumo, 58.0, 0.09)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Mundéu!", OURO, 15)
	var t = Tronco.new()
	t.raio = raio
	t.queda = espera
	mundo().add_child(t)
	t.global_position = onde
	aviso("circle", onde, espera, func() -> void: _mundeu_cai(id, onde), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, COURO)
	return true

func _mundeu_cai(id: String, onde: Vector2) -> void:
	if not _vivo():
		return
	var raio := _f(id, "raio", 150.0)
	var alvos := Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO)
	ferir(alvos, int(round(dano(id) * _mult_geral())), onde, 0.0)
	var presos: Array = []
	var prende := _f(id, "prende", 2.5)
	for a in alvos:
		if not _valido(a):
			continue
		if a.has_method("interromper"):
			a.interromper()
		if a.resiste_controle:
			a.aplicar_estado("lento", prende, _f(id, "lento_chefe", 0.5), p)
		else:
			a.aplicar_estado("preso", prende, 0.0, p)
		a.aplicar_estado("vulneravel", _f(id, "exposto_dur", 6.0), _f(id, "exposto", 0.2), p)
		presos.append(a)
	efeito("chuva", onde + Vector2(0, -raio * 0.4), Vector2.RIGHT, raio * 2.0)
	efeito("corte", onde + Vector2(0, -20), Vector2.UP, raio * 0.9)
	Events.screen_shake.emit(14.0)
	var de := pos()
	presos.sort_custom(func(a, b): return a.global_position.distance_squared_to(de) < b.global_position.distance_squared_to(de))
	_mundeu_flechas(id, presos.slice(0, int(param(id, "flechas", 5))))

## Uma flecha certeira (critico garantido) em cada alvo pego pelo tronco, uma atras da outra.
func _mundeu_flechas(id: String, alvos: Array) -> void:
	if alvos.is_empty():
		return
	await arvore().create_timer(0.25, false).timeout
	for a in alvos:
		if not _vivo() or not p.alive:
			return
		if not _valido(a):
			continue
		var to: Vector2 = a.global_position - pos()
		var dir := to.normalized() if to.length() > 4.0 else Vector2.RIGHT
		var vel := _f(id, "velocidade", 1100.0)
		golpe(dir, 0.15, 0.4)
		efeito("perfurante", mao(dir) + dir * 20.0, dir, 84.0)
		var fl = _flecha(dir, dano(id, "dano_flecha"), "mundeu", vel, to.length() / vel + 0.2, 0, true)
		fl.escala = 1.3
		await arvore().create_timer(_f(id, "intervalo", 0.12), false).timeout

## Pe de Parede (Voz de Feira): a viola afina, o rojao estoura em volta e a roda de cantoria
## fica no chao. Um verso por intervalo fere, cala e atrasa os inimigos e protege, apressa e
## cura os aliados dentro; a deixa fecha a roda com dano e atordoamento.
func _pe_de_parede(id: String, dir: Vector2) -> bool:
	if not pronta(id):
		return false
	var centro := pos()
	var espera := _f(id, "aviso", 0.5)
	golpe(dir, 0.4, 0.5)
	preparo("onda", mao(dir), dir, 58.0, espera)
	Fx.texto(mundo(), centro + Vector2(0, -p.altura() - 10), "Pé de parede!", OURO, 15)
	aviso("circle", centro, espera, func() -> void: _roda_abrir(id, centro), _f(id, "raio", 240.0), Vector2.RIGHT, 200.0, 12.0, 0.6, OURO)
	return true

func _roda_abrir(id: String, centro: Vector2) -> void:
	if not _vivo() or not p.alive:
		return
	_roda_fechar()
	var raio := _f(id, "raio", 240.0)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	ferir(alvos, int(round(dano(id) * _mult_geral())), centro, _f(id, "empurrao", 300.0))
	for a in alvos:
		if _valido(a) and not a.resiste_controle:
			if a.has_method("interromper"):
				a.interromper()
			a.aplicar_estado("atordoado", _f(id, "atordoa", 1.0), 0.0, p)
	var z = Roda.new()
	z.raio = raio
	mundo().add_child(z)
	z.global_position = centro
	_roda = {"id": id, "centro": centro, "t": 0.0, "n": 0, "zona": z}
	p.animar_ataque(0.3)
	efeito("onda", centro + Vector2(0, -24), Vector2.RIGHT, raio * 1.7)
	efeito("circulo", centro + Vector2(0, -6), Vector2.RIGHT, raio * 1.2)
	Events.screen_shake.emit(10.0)

func _tick_roda(delta: float) -> void:
	if _roda.is_empty():
		return
	var id: String = _roda.id
	_roda.t += delta
	var intervalo := maxf(0.2, _f(id, "intervalo", 1.0))
	var versos := int(param(id, "versos", 6))
	if _roda.t < intervalo * (int(_roda.n) + 1):
		return
	_roda.n += 1
	if int(_roda.n) <= versos:
		_roda_verso(id, int(_roda.n))
	else:
		_roda_deixa(id)
		_roda_fechar()

func _roda_verso(id: String, n: int) -> void:
	var centro: Vector2 = _roda.centro
	var raio := _f(id, "raio", 240.0)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	ferir(alvos, int(round(dano(id, "dano_verso") * _mult_geral())), centro, 0.0, false)
	var lento := _f(id, "lento", 0.3)
	for a in alvos:
		if not _valido(a):
			continue
		a.aplicar_estado("lento", _f(id, "intervalo", 1.0) + 0.2, lento, p)
		if not a.resiste_controle:
			a.aplicar_estado("cego", _f(id, "cala", 1.0), 0.0, p)
	var cura := _f(id, "cura", 0.02)
	for a in aliados(centro, raio):
		a.aplicar_estado("protegido", _f(id, "intervalo", 1.0) + 0.2, _f(id, "protecao", 0.2), p)
		a.aplicar_estado("apressado", _f(id, "intervalo", 1.0) + 0.2, _f(id, "pressa", 0.15), p)
		if cura > 0.0:
			curar(a, int(round(a.max_hp * cura)))
	var z = _roda.get("zona")
	if z != null and is_instance_valid(z):
		z.pulsar()
	efeito("onda", centro + Vector2(0, -24), Vector2.RIGHT, raio * 1.1)
	Fx.texto(mundo(), centro + Vector2(0, -70), "Verso %d" % n, OURO, 13)

## A deixa: o ultimo verso da roda.
func _roda_deixa(id: String) -> void:
	var centro: Vector2 = _roda.centro
	var raio := _f(id, "raio", 240.0)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	ferir(alvos, int(round(dano(id, "dano_deixa") * _mult_geral())), centro, _f(id, "empurrao", 300.0))
	for a in alvos:
		if _valido(a) and not a.resiste_controle:
			if a.has_method("interromper"):
				a.interromper()
			a.aplicar_estado("atordoado", _f(id, "atordoa_deixa", 1.5), 0.0, p)
	efeito("onda", centro + Vector2(0, -24), Vector2.RIGHT, raio * 1.8)
	efeito("circulo", centro + Vector2(0, -6), Vector2.RIGHT, raio * 1.4)
	Fx.texto(mundo(), centro + Vector2(0, -78), "A deixa!", OURO, 16)
	Events.screen_shake.emit(8.0)

## Desfaz a roda (fim da cantoria, jogador caido, troca de classe).
func _roda_fechar() -> void:
	if _roda.is_empty():
		return
	var z = _roda.get("zona")
	_roda = {}
	if z != null and is_instance_valid(z):
		z.encerrar()

# --- HUD e ficha ------------------------------------------------------------------------
## Foco no painel de estado: a barra brilha na ponta enquanto enche (parado).
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 7))
	c.draw_rect(barra.grow(1.0), OURO if certeira else Color("#927c58"))
	c.draw_rect(barra, Color("#0e2227"))
	var k := clampf(recurso / maxf(1.0, recurso_max()), 0.0, 1.0)
	c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * k, barra.size.y)), cor())
	if _parado() and k < 1.0:
		c.draw_rect(Rect2(barra.position + Vector2(maxf(0.0, barra.size.x * k - 2.0), 0), Vector2(2, barra.size.y)), Color.WHITE)
	var rotulo := "Foco %d" % floori(recurso)
	var tinta := Color("#a8c6b9")
	if certeira:
		rotulo = "Na mira"
		tinta = OURO
	elif _vigia:
		rotulo = "Vigia %d" % floori(recurso)
		tinta = VERDE
	elif _montado():
		rotulo = "Montado %d" % floori(recurso)
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(barra.size.x + 8, 10), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tinta)

## Faixa acima dos atalhos: a corda esticando, a espreita enchendo ou a mira que resta.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	var k := 0.0
	var dourada := false
	var marcador := true
	if not _corda.is_empty():
		k = clampf(float(_corda.t) / maxf(0.01, float(_corda.cheia)), 0.0, 1.0)
		dourada = k >= 1.0
	elif espreitando:
		k = clampf(_espreita_t / _f("caca_de_espera", "espreita", 1.0), 0.0, 1.0)
	elif certeira:
		k = clampf(_certeira_t / _f("caca_de_espera", "janela", 6.0), 0.0, 1.0)
		dourada = true
		marcador = false
	else:
		return false
	c.draw_rect(r.grow(1.0), Color("#927c58"))
	c.draw_rect(r, Color("#0e2227"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), OURO if dourada else cor())
	if marcador:
		c.draw_rect(Rect2(r.position.x + r.size.x * k - 2, r.position.y - 3, 4, r.size.y + 6), Color.WHITE)
	return true

func legenda_mecanica() -> String:
	if not _corda.is_empty():
		var nome: String = Personagem.habilidade(_corda.id).get("nome", "")
		return "%s: %s" % [nome, "solte!" if float(_corda.t) >= float(_corda.cheia) else "segure e solte"]
	if certeira:
		return "R   Certeira pronta"
	return "R   Caça de Espera"

func texto_ficha() -> String:
	var id := "flechada_de_arco"
	var intervalo := _f(id, "intervalo", 0.33) / (float(p.st.cadencia) * _cadencia_extra())
	var linhas := PackedStringArray([
		"Flechada: %d a %d de dano (×%.2f do poder à distância), a cada %.2f s" % [int(param(id, "dano_min", 20)), int(param(id, "dano_max", 24)), float(p.st.mult_distancia), intervalo],
		"Foco: %d; parado, +%d por segundo; espreitando (R), +%d" % [int(recurso_max()), int(_f("caca_de_espera", "regen", 17.0)), int(_f("caca_de_espera", "regen", 17.0) + _f("caca_de_espera", "regen_espreita", 45.0))],
		"Crítico: %d%% (dano ×%.2f)" % [int(round(float(p.st.critico) * 100.0)), float(p.st.dano_critico)],
	])
	if grau("cao_e_carcara") > 0:
		linhas.append("Peixeira: %d a %d (×%.2f do poder corpo a corpo)" % [int(param("cao_e_carcara", "peixeira_min", 26)), int(param("cao_e_carcara", "peixeira_max", 32)), float(p.st.mult_corpo)])
	return "\n".join(linhas)
