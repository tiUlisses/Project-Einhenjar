extends Kit
## Mago. Recurso: Mana (volta sozinha; todo feitico gasta, ate a Fagulha).
## Botao esquerdo lanca a Fagulha (projetil de Lume). R bate o Diapasao: o mago para e a
## Mana volta depressa enquanto o zumbido corre; R de novo quando o marcador passa na
## faixa azul afina o proximo feitico de dano (mais dano) e devolve Mana na hora; fora
## da faixa o Lume desafina (perde Mana e fica 1 s sem Mana voltar).
## Habilidades e numeros: data/classe_mago.json. Linhas:
##   Erudito: feiticos segurados (Raio de Lume, Cera de Lacre), Pagina Virada no Espaco.
##     Arquimago: Trovoada de Oran e o Ensaio Combinado (marcas de elemento que reagem).
##     Bruxo: Mau-Olhado (pragas que estouram) e Chao de Xique-Xique.
##   Lamina Arcana: o Fio Carregado troca o basico por um corte que enche carga arcana; os
##     feiticos curtos da linha gastam carga no lugar da Mana. Bote de Cascavel no Espaco.
##     Benzedor de Guerra: Reza Forte e Ramo Verde (golpe que cura). Relampejante: Luvas
##     de Cobre (carga eletrica ate 10 e descarga) e Rasga-Ceu.
## Vertentes (nivel 5, talentos e suprema no Z, docs/design/vertentes/mago.md):
##   Fornalha: Lume a distancia, area e queima. Suprema: Boca de Fornalha.
##   Esgrima de Lume: lamina e Lume de perto. Suprema: Redemoinho de Lume.
## Arte provisoria e pedidos ao Codex: docs/arte/pedidos/skills-mago.md.

const Lampiao := preload("res://scripts/combat/kits/mago_lampiao.gd")
const Zona := preload("res://scripts/combat/kits/mago_zona.gd")
const Arco := preload("res://scripts/combat/kits/mago_arco.gd")
const Suprema := preload("res://scripts/combat/kits/mago_suprema.gd")
const BRASA := Color(1.0, 0.6, 0.29)

const AZUL := Color("#5fb8ff")
const OURO := Color("#ebc888")
const ELETRICO := Color("#ffe27a")
const ESTADOS_RUINS := ["lento", "atordoado", "derrubado", "preso", "provocado", "sangrando", "queimando", "envenenado", "vulneravel", "cego"]

var _tempo := 0.0
var _cd_basico := 0.0
var _sem_regen := 0.0
var _serial := 0

# Diapasao (R)
var zumbindo := false
var afinado := false
var _zumbido_t := 0.0
var _zumbido_fx: Node2D

# feitico segurado (Brasa de Caldeira, Cera de Lacre)
var _carga := {}
# canal do Raio de Lume
var _canal := {}
# Trovoada de Oran e Boca de Fornalha: conjurando parado
var _conjuro := 0.0
var _conjuro_total := 1.0
var _conjuro_nome := ""

# Vertentes: Redemoinho de Lume {id, t, dur, tique, n, serial, m, dir, fx}, o relogio do
# Dentro da Medida e a recarga interna do Para-Raios
var _giro := {}
var _medida_t := 0.0
var _para_raios_t := 0.0

# Lamina Arcana
var cargas := 0
var _sem_golpe := 0.0
var _cheia_t := 0.0
var _guarda_t := 0.0
var _guarda_mult := 1.0
var _guarda_serial := 0
var _guarda_fx: Node2D
var _fantasma_t := 0.0

# Benzedor: Reza Forte grau 3 protege de efeitos ruins novos
var _protege_t := 0.0
var _protegidos: Array = []

# Bruxo: {alvo, pragas, t, serial, vistos}
var _mau := {}
# Letra Miuda: instance_id -> {alvo, t, serial}
var _letras := {}
# Ensaio Combinado: instance_id -> {alvo, el, t}
var _marcas := {}
var _lampiao = null

func configurar() -> void:
	_cancelar()
	_mau = {}
	_letras = {}
	_marcas = {}
	if _fantasma_t > 0.0 and p:
		p.collision_mask |= Combat.LAYER_INIMIGO
	_fantasma_t = 0.0
	if _lampiao != null and is_instance_valid(_lampiao):
		_lampiao.apagar(false)
	_lampiao = null
	recurso = minf(recurso, recurso_max())

func atualizar() -> void:
	recurso = minf(recurso, recurso_max())
	cargas = mini(cargas, _cargas_max())

## Mana cheia ao montar o kit e ao levantar depois de cair (Player.revive chama isto):
## aproveita para desfazer o que ficou segurado ou conjurando quando o mago caiu.
func recurso_inicial() -> float:
	if p:
		_cancelar()
	return recurso_max()

## Desfaz, sem soltar, o feitico segurado, o canal, o conjuro, o zumbido e a guarda, e
## apaga os efeitos mantidos deles (sem isto a brasa na mao ou a previa da cera ficavam
## no chao depois de cair ou de trocar de classe). Tambem perde o afinado e a carga.
func _cancelar() -> void:
	if not _carga.is_empty():
		_dissipar(_carga.get("fx"))
	_carga = {}
	if not _canal.is_empty():
		_dissipar(_canal.get("fx"))
	_canal = {}
	_conjuro = 0.0
	if not _giro.is_empty():
		_dissipar(_giro.get("fx"))
	_giro = {}
	if zumbindo:
		_fim_zumbido()
	afinado = false
	_sem_regen = 0.0
	cargas = 0
	_cheia_t = 0.0
	_guarda_t = 0.0
	_dissipar(_guarda_fx)
	_guarda_fx = null

# --- numeros --------------------------------------------------------------------------
## Parametro de uma passiva so quando aprendida (Personagem.param devolve o grau 1 sempre).
func _p(id: String, chave: String, padrao: Variant) -> Variant:
	return param(id, chave, padrao) if grau(id) > 0 else padrao

func _f(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao))

func recurso_nome() -> String:
	return "Mana"

func recurso_max() -> float:
	var base := 100.0 * float(p.st.get("recurso_mult", 1.0)) if p and not p.st.is_empty() else 100.0
	return base * (1.0 + float(_p("pulmao_de_fole", "mana", 0.0)))

func _regen() -> float:
	return _f("diapasao_de_lume", "regen", 9.0) * (1.0 + float(_p("pulmao_de_fole", "regen", 0.0)))

func _regen_zumbido() -> float:
	return _f("diapasao_de_lume", "regen_zumbido", 30.0) * (1.0 + float(_p("pulmao_de_fole", "regen", 0.0))) * (1.0 + float(_p("pulmao_de_fole", "zumbido", 0.0)))

func _zumbido_dur() -> float:
	return _f("diapasao_de_lume", "zumbido", 1.5)

## Faixa azul (de, ate) em fracao do zumbido. A Sorte e o Ouvido de Afinador alargam.
func _faixa() -> Vector2:
	var de := _f("diapasao_de_lume", "faixa_de", 0.55)
	var ate := _f("diapasao_de_lume", "faixa_ate", 0.72)
	var meio := (de + ate) * 0.5
	var meia := (ate - de) * 0.5 * (1.0 + Personagem.atributo("sor") * 0.01 + float(_p("ouvido_de_afinador", "faixa_azul", 0.0)))
	return Vector2(clampf(meio - meia, 0.1, meio), clampf(meio + meia, meio, 0.97))

func _mult_afinado() -> float:
	return float(_p("ouvido_de_afinador", "afinado", _f("diapasao_de_lume", "afinado", 1.5)))

## Gesto Curto: segurar e conjurar ficam mais rapidos.
func _rapidez() -> float:
	return 1.0 + float(_p("gesto_curto_arcano", "rapidez", 0.0))

## Paciencia de Copista: carga cheia chega antes (grau 3).
func _antecipa() -> float:
	return 1.0 - float(_p("paciencia_de_copista", "antecipa", 0.0))

func _lamina() -> bool:
	return grau("fio_carregado") > 0 and Personagem.data.get("linha", "") == "lamina_arcana"

func _eletrico() -> bool:
	return grau("luvas_de_cobre") > 0

func _cargas_max() -> int:
	if _eletrico():
		return int(param("luvas_de_cobre", "carga_max", 10))
	return int(_p("tempera_de_fundicao", "carga_max", param("fio_carregado", "carga_max", 5)))

func _critico(d: int, bonus := 0.0) -> Array:
	if randf() < float(p.st.critico) + bonus:
		return [int(d * float(p.st.dano_critico)), true]
	return [d, false]

func _ocupado() -> bool:
	return zumbindo or not _carga.is_empty() or not _canal.is_empty() or _conjuro > 0.0 or not _giro.is_empty()

func _valido(a) -> bool:
	return a != null and is_instance_valid(a) and a.alive

# --- ganchos --------------------------------------------------------------------------
func arma_em_punho() -> bool:
	return _ocupado() or _guarda_t > 0.0

func mult_velocidade() -> float:
	if not _giro.is_empty():
		return _f(String(_giro.id), "velocidade", 0.75)
	if zumbindo or _conjuro > 0.0:
		return 0.0
	if not _canal.is_empty():
		return 0.45
	if not _carga.is_empty():
		return 0.6
	return 1.0

func alcance_basico() -> float:
	return float(param("fio_carregado", "alcance", 80.0)) if _lamina() else 420.0

func ao_esquivar() -> void:
	if zumbindo:
		_fim_zumbido()

func ao_receber_dano(quantidade: int, fonte: Node, continuo := false) -> int:
	if _guarda_t > 0.0 and quantidade > 0 and not continuo and not _tique_continuo(quantidade):
		_aparar(fonte)
		return 0
	if quantidade > 0 and not continuo and _para_raios_t <= 0.0 and _talento("para_raios_arcano") and not _tique_continuo(quantidade):
		_para_raios(fonte)
	return quantidade

## A Guarda Acesa apara golpe, nao tique. O Player passa o "continuo"; esta conferencia
## fica de reserva, pelo relogio de tiques do Actor (acabou de virar) e pelo valor do estado.
func _tique_continuo(q: int) -> bool:
	if p._tique_dano > 0.05:
		return false
	for e in Estados.DANO_CONTINUO:
		if p.tem_estado(e) and int(round(p.valor_estado(e) * 0.5)) == q:
			return true
	return false

func tick(delta: float, inp: PlayerInput) -> void:
	_tempo += delta
	_cd_basico = maxf(0.0, _cd_basico - delta)
	_sem_regen = maxf(0.0, _sem_regen - delta)
	if _fantasma_t > 0.0:
		_fantasma_t -= delta
		if _fantasma_t <= 0.0:
			p.collision_mask |= Combat.LAYER_INIMIGO
	# Diapasao
	if zumbindo:
		_zumbido_t += delta
		# depois de desafinar, nem o zumbido devolve Mana ate o segundo passar (senao era
		# so bater de novo e o erro nao custava nada)
		if _sem_regen <= 0.0:
			ganhar(_regen_zumbido() * delta)
		if inp.just("recarregar") and _zumbido_t > 0.05:
			_bater()
		elif _zumbido_t >= _zumbido_dur():
			_fim_zumbido()
	else:
		if inp.just("recarregar") and not _ocupado():
			_iniciar_zumbido()
		elif _sem_regen <= 0.0 and _canal.is_empty():
			ganhar(_regen() * delta)
	if not _carga.is_empty():
		_tick_carga(delta, inp)
	if not _canal.is_empty():
		_tick_canal(delta, inp)
	_conjuro = maxf(0.0, _conjuro - delta)
	_tick_giro(delta)
	_tick_medida(delta)
	_para_raios_t = maxf(0.0, _para_raios_t - delta)
	_tick_lamina(delta)
	if _guarda_t > 0.0:
		_guarda_t -= delta
		if _guarda_t <= 0.0:
			_dissipar(_guarda_fx)
	if _protege_t > 0.0:
		_protege_t -= delta
		for a in _protegidos:
			if _valido(a):
				_limpar(a, 99)
	_tick_marcas()

# --- Diapasao (R) -----------------------------------------------------------------------
func _iniciar_zumbido() -> void:
	zumbindo = true
	_zumbido_t = 0.0
	p.velocity = Vector2.ZERO
	p.animar_ataque(0.2)
	_zumbido_fx = Fx.manter(mundo(), "circulo", pos() + Vector2(0, -6), Vector2.RIGHT, 70.0, _zumbido_dur(), AZUL)

## R de novo: na faixa azul afina; fora dela desafina.
func _bater() -> void:
	var k := _zumbido_t / _zumbido_dur()
	var f := _faixa()
	if k >= f.x and k <= f.y:
		afinado = true
		ganhar(_f("diapasao_de_lume", "mana_afinado", 30.0))
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Afinado!", AZUL)
		efeito("onda", pos() + Vector2(0, -30), Vector2.RIGHT, 90.0)
		praticou("mecanica")
	else:
		recurso = maxf(0.0, recurso - _f("diapasao_de_lume", "desafina", 5.0))
		_sem_regen = _f("diapasao_de_lume", "sem_regen", 1.0)
		Events.toast.emit("Desafinou!")
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Desafinou", Color(0.6, 0.65, 0.7))
	_fim_zumbido()

func _fim_zumbido() -> void:
	zumbindo = false
	_dissipar(_zumbido_fx)
	_zumbido_fx = null

func _dissipar(e) -> void:
	if e != null and is_instance_valid(e):
		if e.has_method("dissipar"):
			e.dissipar()
		else:
			e.queue_free()

func teste_mecanica() -> void:
	_fim_zumbido()
	_iniciar_zumbido()
	var f := _faixa()
	_zumbido_t = (f.x + f.y) * 0.5 * _zumbido_dur()
	_bater()

# --- pagar e afinar -------------------------------------------------------------------
## Paga Mana e recarga. O feitico afinado (Ouvido de Afinador grau 3) sai pela metade.
func _pagar_feitico(id: String, custo: float, de_dano := true) -> bool:
	if de_dano and afinado and _p("ouvido_de_afinador", "metade_mana", false) == true:
		custo *= 0.5
	if not pagar(id, custo):
		return false
	if zumbindo:
		_fim_zumbido()
	_serial += 1
	return true

## O proximo feitico de dano gasta o afinado e devolve o multiplicador de dano.
func _consumir_afinado() -> float:
	if not afinado:
		return 1.0
	afinado = false
	return _mult_afinado()

# --- ataque basico ----------------------------------------------------------------------
## Fagulha: projetil de Lume que gasta Mana (sem Mana, nao sai).
func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _ocupado() or _cd_basico > 0.0:
		return
	if _lamina():
		_corte(dir)
		return
	var custo := _f("fagulha_de_lume", "custo", 4.0)
	if recurso + 0.001 < custo:
		return
	recurso -= custo
	_cd_basico = float(p.st.intervalo)
	golpe(dir, 0.22, 0.5)
	var d := int(round(randi_range(int(p.st.dano_min), int(p.st.dano_max)) * mult("fagulha_de_lume")))
	var c := _critico(d)
	projetil(dir, c[0], "lume", _f("fagulha_de_lume", "velocidade", 585.0), _f("fagulha_de_lume", "vida", 0.82), 0, c[1])

## Fio Carregado (Lamina Arcana): corte em arco curto que enche a carga arcana.
func _corte(dir: Vector2) -> void:
	var tempera := float(_p("tempera_de_fundicao", "cadencia", 0.0))
	_cd_basico = _f("fio_carregado", "intervalo", 0.38) / float(p.st.cadencia) / (1.0 + tempera)
	golpe(dir, 0.2, 0.4)
	var benze := grau("ramo_verde_do_benzedor") > 0
	var alcance := _f("fio_carregado", "alcance", 80.0)
	efeito("repulsao" if benze else "corte", pos() + dir * 38.0 + Vector2(0, -22), dir, 92.0)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alcance, 1.0, TEAM_ALVO)
	if alvos.is_empty():
		return
	var d := int(round(randi_range(int(param("fio_carregado", "dano_min", 20)), int(param("fio_carregado", "dano_max", 26))) * mult("fio_carregado")))
	for a in alvos:
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Combat.empurrao(pos(), a, 30.0 * float(p.st.empurrao_corpo)))
	_sem_golpe = 0.0
	var cheia := cargas >= _cargas_max()
	if cheia and _eletrico():
		_descarga()
	elif cheia and grau("tempera_de_fundicao") > 0 and float(_p("tempera_de_fundicao", "faisca", 0.0)) > 0.0:
		var fa := int(round(float(_p("tempera_de_fundicao", "faisca", 0.0)) * float(p.st.mult_lume)))
		for a in alvos:
			if _valido(a):
				a.take_damage(fa, p, false)
				_arco(mao(dir), a.global_position + Vector2(0, -28), 0.15, 2.0)
	else:
		_ganhar_carga(1)
	if benze:
		_benzer()

func _ganhar_carga(n: int) -> void:
	var antes := cargas
	cargas = mini(_cargas_max(), cargas + n)
	_sem_golpe = 0.0
	if cargas >= _cargas_max() and antes < cargas and _eletrico():
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Carga cheia!", ELETRICO)

func _tick_lamina(delta: float) -> void:
	if cargas <= 0:
		_cheia_t = 0.0
		return
	_sem_golpe += delta
	if _sem_golpe >= _f("fio_carregado", "esvazia", 6.0):
		cargas = 0
		_cheia_t = 0.0
		return
	if _eletrico() and cargas >= _cargas_max():
		_cheia_t += delta
		if _cheia_t >= _f("luvas_de_cobre", "limite", 3.0):
			_queimar_mao()
	else:
		_cheia_t = 0.0

## Luvas de Cobre: carga eletrica cheia por tempo demais queima a mao.
func _queimar_mao() -> void:
	cargas = 0
	_cheia_t = 0.0
	var q := maxi(1, int(round(p.max_hp * _f("luvas_de_cobre", "queima", 0.05))))
	p.hp = maxi(1, p.hp - q)
	Events.actor_damaged.emit(p, q, false)
	Events.toast.emit("As luvas queimaram a mão!")
	efeito("repulsao", pos() + Vector2(0, -26), Vector2.RIGHT, 60.0)

## Luvas de Cobre: o golpe com a carga cheia descarrega em volta.
func _descarga() -> void:
	cargas = 0
	_cheia_t = 0.0
	var raio := _f("luvas_de_cobre", "raio", 90.0)
	var d := int(round(_f("luvas_de_cobre", "dano", 60.0) * mult("luvas_de_cobre")))
	for a in Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO):
		a.take_damage(d, p, false, Combat.empurrao(pos(), a, 260.0))
		_arco(pos() + Vector2(0, -30), a.global_position + Vector2(0, -28), 0.2, 2.5)
	efeito("repulsao", pos() + Vector2(0, -26), Vector2.RIGHT, raio * 2.0)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Descarga!", ELETRICO)
	Events.screen_shake.emit(6.0)

## Ramo Verde: cada golpe cura os aliados por perto (o proprio Benzedor no grau 3).
func _benzer() -> void:
	var id := "ramo_verde_do_benzedor"
	var a_si: bool = param(id, "a_si", false) == true
	for a in aliados(pos(), _f(id, "raio", 160.0)):
		if a == p and not a_si:
			continue
		curar(a, int(round(a.max_hp * _f(id, "cura", 0.02))))

# --- habilidades ----------------------------------------------------------------------
func usar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, _inp: PlayerInput) -> bool:
	var tipo: String = Personagem.habilidade(id).get("tipo", "")
	if (_conjuro > 0.0 or not _carga.is_empty() or not _canal.is_empty() or not _giro.is_empty()) and tipo != "posicionamento":
		return false  # segurando, conjurando ou girando: so o Espaco funciona
	var ok := _despachar(id, acao, dir_mov, aim_dir, alvo)
	if ok and zumbindo:
		_fim_zumbido()  # agir interrompe o Diapasao
	return ok

func _despachar(id: String, acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2) -> bool:
	match id:
		"brasa_de_caldeira":
			return _segurar(id, acao, aim_dir, alvo)
		"valvula_de_escape":
			return _valvula(id, aim_dir)
		"estalo_galvanico":
			return _estalo(id, aim_dir)
		"lampiao_de_esquina":
			return _plantar_lampiao(id, aim_dir, alvo)
		"raio_de_lume":
			return _raio_iniciar(id, acao, aim_dir)
		"pagina_virada":
			return _pagina(id, dir_mov)
		"cera_de_lacre":
			return _segurar(id, acao, aim_dir, alvo)
		"trovoada_de_oran":
			return _trovoada(id, aim_dir, alvo)
		"mau_olhado":
			return _mau_olhado(id, aim_dir, alvo)
		"chao_de_xique_xique":
			return _xique_xique(id, aim_dir, alvo)
		"lamina_de_lume":
			return _lamina_de_lume(id, aim_dir)
		"bote_de_cascavel":
			return _bote(id, dir_mov)
		"guarda_acesa":
			return _guarda(id, aim_dir)
		"reza_forte":
			return _reza(id)
		"rasga_ceu":
			return _rasga_ceu(id, aim_dir)
		# supremas das vertentes (tecla Z; a acao pode vir "suprema" ou vazia)
		"boca_de_fornalha":
			return _boca_de_fornalha(id, aim_dir, alvo)
		"redemoinho_de_lume":
			return _redemoinho(id, aim_dir)
	return false

func teste_habilidade(id: String, alvo: Vector2) -> bool:
	var dir := (alvo - pos()).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	match id:
		"brasa_de_caldeira", "cera_de_lacre":
			# segura ate a carga cheia e solta
			if not usar(id, "", dir, dir, alvo, PlayerInput.new()):
				return false
			_carga.t = _carga.cheia
			_soltar_carga()
			return true
		"raio_de_lume":
			if not usar(id, "", dir, dir, alvo, PlayerInput.new()):
				return false
			_canal.forcado = 1.4
			return true
		"lamina_de_lume", "rasga_ceu":
			cargas = _cargas_max()
			return usar(id, "", dir, dir, alvo, PlayerInput.new())
		"guarda_acesa":
			cargas = _cargas_max()
			if not usar(id, "", dir, dir, alvo, PlayerInput.new()):
				return false
			var perto := Combat.nearest(arvore(), alvo, TEAM_ALVO, 90.0, 1)
			if not perto.is_empty():
				p.take_damage(25, perto[0])  # um golpe chega e e aparado
			return true
		"mau_olhado":
			_mau = {}
			if not usar(id, "", dir, dir, alvo, PlayerInput.new()):
				return false
			_mau.pragas = int(param(id, "pragas", 3))
			_teste_estouro()
			return true
	return false

func _teste_estouro() -> void:
	await arvore().create_timer(0.3, false).timeout
	if is_instance_valid(p) and not _mau.is_empty():
		_mau_olhado("mau_olhado", Vector2.RIGHT, pos())

# --- feiticos segurados: Brasa de Caldeira e Cera de Lacre -----------------------------
func _tempo_cheia(id: String) -> float:
	if id == "brasa_de_caldeira":
		var t := _f(id, "carga", 1.0) / _rapidez()
		var cheia_gesto := float(_p("gesto_curto_arcano", "brasa_cheia", 0.0))
		if cheia_gesto > 0.0:
			t = minf(t, cheia_gesto)
		return t * _antecipa()
	return _f(id, "carga", 1.2) / _rapidez() * _antecipa()

func _segurar(id: String, acao: String, dir: Vector2, alvo: Vector2) -> bool:
	var custo := _f(id, "custo", 20.0)
	var de_dano := id == "brasa_de_caldeira"
	if not _pagar_feitico(id, custo, de_dano):
		return false
	# o custo que de fato saiu (o afinado do Ouvido de Afinador grau 3 cobra a metade)
	var pago := custo * (0.5 if de_dano and afinado and _p("ouvido_de_afinador", "metade_mana", false) == true else 1.0)
	var c := {"id": id, "acao": acao, "t": 0.0, "cheia": _tempo_cheia(id), "serial": _serial,
		"mult": _consumir_afinado() if de_dano else 1.0, "custo": pago, "dir": dir, "alvo": alvo, "forcado": false}
	golpe(dir, 0.2, 0.4)
	if de_dano:
		c.fx = Fx.manter(mundo(), "ignicao", mao(dir), dir, 30.0, 99.0, cor())
	else:
		var z := Zona.new()
		z.estilo = "cera"
		z.raio = _f(id, "raio_min", 60.0)
		z.duracao = 0.0
		z.cor = cor()
		mundo().add_child(z)
		z.global_position = no_alcance(alvo, _f(id, "alcance", 360.0))
		c.fx = z
	_carga = c
	return true

func _tick_carga(delta: float, inp: PlayerInput) -> void:
	var c := _carga
	c.t += delta
	if not c.forcado and inp.aim != Vector2.ZERO:
		var to: Vector2 = inp.aim - pos()
		if to.length() > 4.0:
			c.dir = to.normalized()
		c.alvo = inp.aim
	p.face(c.dir)
	p._aim_hold = maxf(p._aim_hold, 0.2)
	var k := clampf(c.t / c.cheia, 0.0, 1.0)
	var fx = c.get("fx")
	if fx != null and is_instance_valid(fx):
		if c.id == "brasa_de_caldeira":
			fx.global_position = mao(c.dir)
			fx.scale = Vector2.ONE * (30.0 + 46.0 * k) / 144.0
		else:
			fx.global_position = no_alcance(c.alvo, _f(c.id, "alcance", 360.0))
			fx.raio = lerpf(_f(c.id, "raio_min", 60.0), _f(c.id, "raio_max", 115.0), k)
			fx.carga = k
	var solta := false
	if c.forcado:
		solta = c.t >= c.cheia
	else:
		solta = not inp.segurando(c.acao) or c.t >= c.cheia + 4.0
	if solta:
		_soltar_carga()

func _soltar_carga() -> void:
	var c := _carga
	_carga = {}
	var k := clampf(float(c.t) / float(c.cheia), 0.0, 1.0)
	var cheia := k >= 0.999
	var fx = c.get("fx")
	if c.id == "brasa_de_caldeira":
		_dissipar(fx)
		_lancar_brasa(c, k, cheia)
	else:
		_lacrar(c, k, cheia, fx)
	var economia := float(_p("paciencia_de_copista", "economia", 0.0))
	if cheia and economia > 0.0:
		ganhar(float(c.custo) * economia)

## Brasa de Caldeira: a brasa voa ate o mouse e estoura no primeiro inimigo, em area.
func _lancar_brasa(c: Dictionary, k: float, cheia: bool) -> void:
	var id := "brasa_de_caldeira"
	var dir: Vector2 = c.dir
	var onde := no_alcance(c.alvo, _f(id, "alcance", 360.0))
	var dist := maxf(40.0, pos().distance_to(onde))
	var d := int(round(lerpf(_f(id, "dano_min", 35.0), _f(id, "dano_max", 69.0), k) * mult(id) * float(c.mult)))
	var cr := _critico(d, float(_p("paciencia_de_copista", "critico_cheia", 0.0)) if cheia else 0.0)
	var raio := _f(id, "raio", 94.0) * (_f(id, "raio_cheia", 1.0) if cheia else 1.0)
	golpe(dir, 0.25, 0.4)
	efeito("ignicao", mao(dir), dir, 40.0 + 24.0 * k)
	var vel := _f(id, "velocidade", 520.0)
	var pr := projetil(dir, cr[0], "lume", vel, dist / vel, 0, cr[1])
	pr.escala = 1.3 + 0.9 * k
	var serial: int = c.serial
	var atingidos: Array = []
	pr.ao_acertar = func(a, dano_feito):
		atingidos.append(a)
		_apos_feitico(a, int(dano_feito), "brasa", serial)
		if cheia:
			_marcar_letra(a, serial)
	pr.ao_terminar = func(ponto: Vector2):
		_estourar_brasa(ponto, cr[0], cr[1], raio, cheia, serial, atingidos)

func _estourar_brasa(onde: Vector2, d: int, crit: bool, raio: float, cheia: bool, serial: int, excluir: Array) -> void:
	if not is_instance_valid(p):
		return
	var id := "brasa_de_caldeira"
	efeito("ignicao", onde + Vector2(0, -raio * 0.42), Vector2.RIGHT, raio * 2.0)
	for a in Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO):
		if a in excluir:
			continue
		a.take_damage(d, p, crit, Combat.empurrao(onde, a, 160.0))
		_apos_feitico(a, d, "brasa", serial)
		if cheia:
			_marcar_letra(a, serial)
	Events.screen_shake.emit(5.0)
	# Cinza Quente (Fornalha): a carga cheia sempre deixa o chao em brasa, e mais quente
	var chao := maxf(float(param(id, "chao", 0.0)), float(_tp("cinza_quente_arcana", "chao", 0.0)))
	if cheia and chao > 0.0:
		var dps := _f(id, "queima", 14.0) * mult(id) * (1.0 + float(_tp("cinza_quente_arcana", "queima_mais", 0.0)))
		var z := Zona.new()
		z.estilo = "brasa"
		z.raio = raio
		z.duracao = chao
		z.intervalo = 0.5
		z.ao_tique = func():
			if is_instance_valid(p):
				for a in Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO):
					a.aplicar_estado("queimando", 1.0, dps, p)
		mundo().add_child(z)
		z.global_position = onde

## Cera de Lacre: quem esta no circulo fica preso (chefes so ficam lentos).
func _lacrar(c: Dictionary, k: float, cheia: bool, fx) -> void:
	var id := "cera_de_lacre"
	var centro := no_alcance(c.alvo, _f(id, "alcance", 360.0))
	var raio := lerpf(_f(id, "raio_min", 60.0), _f(id, "raio_max", 115.0), k)
	if fx != null and is_instance_valid(fx):
		centro = fx.global_position
		raio = fx.raio
		fx.carga = 1.0
		fx.encerrar()
	golpe(c.dir, 0.3, 0.3)
	efeito("circulo", centro + Vector2(0, -4), Vector2.RIGHT, raio * 2.1)
	var dur := lerpf(_f(id, "preso_min", 1.0), _f(id, "preso_max", 2.0), k)
	var vul := _f(id, "vulneravel", 0.0)
	for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
		if a.resiste_controle:
			a.aplicar_estado("lento", dur, 0.5, p)
		else:
			a.aplicar_estado("preso", dur, 0.0, p)
		if vul > 0.0:
			a.aplicar_estado("vulneravel", dur, vul, p)
		_apos_feitico(a, 0, "", c.serial)
		if cheia:
			_marcar_letra(a, c.serial)
	Events.screen_shake.emit(3.0)

# --- base ---------------------------------------------------------------------------------
## Valvula de Escape: jato de vapor em volta que empurra e deixa lento.
func _valvula(id: String, dir: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 20.0)):
		return false
	var m := _consumir_afinado()
	golpe(dir, 0.3, 0.3)
	preparo("onda", pos() + Vector2(0, -12), dir, 58.0, 0.09)
	_valvula_solta(id, dir, m, _serial)
	return true

func _valvula_solta(id: String, dir: Vector2, m: float, serial: int) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var raio := _f(id, "raio", 148.0)
	efeito("onda", pos() + Vector2(0, -12), dir, raio * 2.0)
	var d := int(round(_f(id, "dano", 31.0) * mult(id) * m))
	# Malho de Fundicao (Esgrima de Lume): o jato derruba quem nao e chefe
	var malho := float(_tp("malho_de_fundicao", "derruba", 0.0))
	for a in Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Combat.empurrao(pos(), a, _f(id, "empurrao", 350.0)))
		a.aplicar_estado("lento", _f(id, "duracao", 2.0), _f(id, "lento", 0.3), p)
		if malho > 0.0 and _valido(a) and not a.resiste_controle:
			a.aplicar_estado("derrubado", malho, 0.0, p)
		_apos_feitico(a, c[0], "vapor", serial)
	var prot := _f(id, "protegido", 0.0)
	if prot > 0.0:
		p.aplicar_estado("protegido", _f(id, "duracao", 2.0), prot, p)
	Events.screen_shake.emit(5.0)

## Estalo Galvanico: o arco sai da mao em linha e salta de inimigo em inimigo.
func _estalo(id: String, dir: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 14.0)):
		return false
	var m := _consumir_afinado()
	golpe(dir, 0.25, 0.4)
	preparo("feixe", mao(dir), dir, 58.0, 0.09)
	_estalo_solta(id, dir, m, _serial)
	return true

func _estalo_solta(id: String, dir: Vector2, m: float, serial: int) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var alcance := _f(id, "alcance", 390.0)
	var linha := Combat.alvos_linha(arvore(), pos(), dir, alcance, _f(id, "largura", 23.0), TEAM_ALVO)
	linha.sort_custom(func(a, b): return (a.global_position - pos()).dot(dir) < (b.global_position - pos()).dot(dir))
	var comp := alcance
	if not linha.is_empty():
		comp = clampf((linha[0].global_position - pos()).dot(dir), 40.0, alcance)
	efeito("feixe", pos() + dir * (comp * 0.5 + 6.0) + Vector2(0, -24), dir, comp * 1.07)
	if linha.is_empty():
		return
	var d := _f(id, "dano", 41.0) * mult(id) * m
	var queda := _f(id, "queda", 0.15)
	var atual: Actor = linha[0]
	var feitos: Array = [atual]
	_golpe_estalo(atual, int(round(d)), serial)
	for i in range(1, int(param(id, "alvos", 3))):
		await arvore().create_timer(0.06, false).timeout
		if not is_instance_valid(p) or not is_instance_valid(atual):
			return
		var prox: Actor = null
		var melhor := _f(id, "salto", 170.0)
		for a in Combat.actors_of(arvore(), TEAM_ALVO):
			if a in feitos:
				continue
			var dd: float = a.global_position.distance_to(atual.global_position)
			if dd <= melhor:
				melhor = dd
				prox = a
		if prox == null:
			break
		_arco(atual.global_position + Vector2(0, -30), prox.global_position + Vector2(0, -30))
		d *= 1.0 - queda
		feitos.append(prox)
		atual = prox
		_golpe_estalo(atual, int(round(d)), serial)
	var atordoa := _f(id, "atordoa", 0.0)
	if atordoa > 0.0 and _valido(atual) and not atual.resiste_controle:
		atual.aplicar_estado("atordoado", atordoa, 0.0, p)

func _golpe_estalo(a: Actor, d: int, serial: int) -> void:
	if not _valido(a):
		return
	var c := _critico(d)
	a.take_damage(c[0], p, c[1], Vector2.ZERO)
	efeito("feixe", a.global_position + Vector2(0, -30), Vector2.UP, 40.0)
	_apos_feitico(a, c[0], "estalo", serial)

## Lampiao de Esquina: finca um lampiao que solta fagulhas no inimigo mais perto.
func _plantar_lampiao(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 30.0)):
		return false
	var m := _consumir_afinado()
	var serial := _serial
	var onde := no_alcance(alvo, _f(id, "alcance_plantar", 240.0))
	if is_instance_valid(_lampiao):
		_lampiao.apagar(true)
	golpe(dir, 0.3, 0.3)
	preparo("circulo", mao(dir), dir, 58.0, 0.09)
	var l := Lampiao.new()
	l.dono = p
	l.cor = cor()
	l.dano = int(round(_f(id, "dano", 14.0) * mult(id) * m))
	l.intervalo = _f(id, "intervalo", 1.0)
	l.alcance = _f(id, "alcance", 300.0)
	l.duracao = _f(id, "duracao", 8.0)
	l.estouro = int(round(_f(id, "estouro", 0.0) * mult(id) * m))
	l.raio_estouro = _f(id, "raio", 90.0)
	l.ao_acertar = func(a, dano_feito): _apos_feitico(a, int(dano_feito), "brasa", serial)
	mundo().add_child(l)
	l.global_position = onde
	efeito("circulo", onde + Vector2(0, -4), Vector2.RIGHT, 72.0)
	_lampiao = l
	return true

# --- Erudito ------------------------------------------------------------------------------
## Raio de Lume: segure para o feixe seguir o mouse; fica mais forte ate a carga cheia.
func _raio_iniciar(id: String, acao: String, dir: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 6.0)):
		return false
	var c := {"id": id, "acao": acao, "t": 0.0, "tique": 0.0, "serial": _serial, "mult": _consumir_afinado(),
		"dir": dir, "forcado": 0.0, "cheio": false}
	c.fx = Fx.manter(mundo(), "feixe", mao(dir), dir, 120.0, 99.0, cor())
	golpe(dir, 0.25, 0.4)
	_canal = c
	_posicionar_raio(c, false)
	return true

func _rampa_raio() -> float:
	return _f("raio_de_lume", "rampa", 3.0) / _rapidez() * _antecipa()

func _tick_canal(delta: float, inp: PlayerInput) -> void:
	var c := _canal
	var id := "raio_de_lume"
	c.t += delta
	if c.forcado <= 0.0 and inp.aim != Vector2.ZERO:
		var to: Vector2 = inp.aim - pos()
		if to.length() > 4.0:
			c.dir = c.dir.slerp(to.normalized(), clampf(delta * 14.0, 0.0, 1.0)).normalized()
	var cheio: bool = c.t >= _rampa_raio()
	if cheio and not c.cheio:
		c.cheio = true
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Carga cheia", cor())
	var gasto := _f(id, "mana_s", 12.0) * delta * (1.0 - (float(_p("paciencia_de_copista", "economia", 0.0)) if cheio else 0.0))
	p.face(c.dir)
	p._aim_hold = maxf(p._aim_hold, 0.3)
	_posicionar_raio(c, cheio)
	var acabou := recurso + 0.001 < gasto
	if not acabou:
		recurso -= gasto
		c.tique += delta
		while c.tique >= 0.2:
			c.tique -= 0.2
			_tique_raio(c, cheio)
	var solta := acabou
	if c.forcado > 0.0:
		solta = solta or c.t >= c.forcado
	else:
		solta = solta or not inp.segurando(c.acao)
	if solta:
		_fim_canal()

func _largura_raio(cheio: bool) -> float:
	var l := _f("raio_de_lume", "largura", 18.0)
	return l * 2.0 if cheio and param("raio_de_lume", "dobra", false) == true else l

func _posicionar_raio(c: Dictionary, cheio: bool) -> void:
	var fx = c.get("fx")
	if fx == null or not is_instance_valid(fx):
		return
	var alcance := _f("raio_de_lume", "alcance", 420.0)
	fx.global_position = pos() + c.dir * (alcance * 0.5 + 10.0) + Vector2(0, -26)
	fx.rotation = c.dir.angle()
	var s := alcance * 1.07 / 144.0
	var achatar := float(EfeitoAnime.dados().get("achatar", {}).get("feixe", 1.0))
	fx.scale = Vector2(s, s * achatar * (1.9 if _largura_raio(cheio) > _f("raio_de_lume", "largura", 18.0) else 1.0))

func _tique_raio(c: Dictionary, cheio: bool) -> void:
	var id := "raio_de_lume"
	var k := clampf(float(c.t) / _rampa_raio(), 0.0, 1.0)
	var dps := lerpf(_f(id, "dps_min", 30.0), _f(id, "dps_max", 60.0), k)
	var d := int(round(dps * 0.2 * mult(id) * float(c.mult)))
	var bonus := float(_p("paciencia_de_copista", "critico_cheia", 0.0)) if cheio else 0.0
	for a in Combat.alvos_linha(arvore(), pos(), c.dir, _f(id, "alcance", 420.0), _largura_raio(cheio), TEAM_ALVO):
		var cr := _critico(d, bonus)
		a.take_damage(cr[0], p, cr[1], Vector2.ZERO)
		_apos_feitico(a, cr[0], "", c.serial)
		if cheio:
			_marcar_letra(a, c.serial)

func _fim_canal() -> void:
	var c := _canal
	_canal = {}
	_dissipar(c.get("fx"))

## Pagina Virada (Espaco): some num clarao e reaparece adiante, sem soltar o que segura.
func _pagina(id: String, dir: Vector2) -> bool:
	if not p.pode_andar() or not p.estado_recarga(id).pronta:
		return false
	var custo := _f(id, "custo", 10.0)
	if recurso + 0.001 < custo:
		# sem Mana: so o passo comum, para o Espaco nunca ficar morto
		if not pronta(id):
			return false
		p._dash(dir, 520.0, 0.22)
		Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Sem Mana", Color(0.6, 0.65, 0.7))
		return true
	if not pagar(id, custo):
		return false
	if zumbindo:
		_fim_zumbido()
	var de := pos()
	var dur := _f(id, "duracao", 0.15)
	efeito("repulsao", de + Vector2(0, -32), dir, 84.0)
	_atravessar(dur + 0.05)
	p._dash(dir, _f(id, "velocidade", 950.0), dur, true)
	var lento := _f(id, "lento", 0.0)
	if lento > 0.0:
		for a in Combat.alvos_circulo(arvore(), de, _f(id, "raio", 90.0), TEAM_ALVO):
			a.aplicar_estado("lento", 1.0, lento, p)
	_pagina_chega(dir, dur)
	return true

func _pagina_chega(dir: Vector2, dur: float) -> void:
	await arvore().create_timer(dur, false).timeout
	if is_instance_valid(p):
		efeito("repulsao", pos() + Vector2(0, -32), dir, 64.0)

## Atravessa inimigos durante um avanco (o corpo volta a colidir depois).
func _atravessar(segundos: float) -> void:
	p.collision_mask &= ~Combat.LAYER_INIMIGO
	_fantasma_t = maxf(_fantasma_t, segundos)

# --- Letra Miuda (Erudito) -------------------------------------------------------------------
func _marcar_letra(a, serial: int) -> void:
	if grau("letra_miuda") <= 0 or not _valido(a):
		return
	var dur := _f("letra_miuda", "duracao", 6.0)
	_letras[a.get_instance_id()] = {"alvo": a, "t": _tempo + dur, "serial": serial}
	a.aplicar_estado("marcado", dur, 0.0, p)

## O proximo feitico (outro lancamento) no alvo com letra cobra a conta.
func _cobrar_letra(a, d: int, serial: int) -> void:
	var chave: int = a.get_instance_id()
	if d <= 0 or not _letras.has(chave):
		return
	var l: Dictionary = _letras[chave]
	if int(l.serial) == serial:
		return
	_letras.erase(chave)
	if a.tem_estado("marcado") and a.fonte_estado("marcado") == p:
		a.remover_estado("marcado")
	var extra := int(round(d * float(_p("letra_miuda", "bonus", 0.10))))
	if extra > 0 and a.alive:
		a.take_damage(extra, p, false)
	Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 14), "Conta cobrada", OURO, 12)
	var mana := float(_p("letra_miuda", "mana", 0.0))
	if mana > 0.0:
		ganhar(mana)

# --- depois de cada feitico que acerta -----------------------------------------------------
## Talentos da Fornalha (Rescaldo, Borralho), Letra Miuda, pragas do Mau-Olhado e marcas
## do Ensaio Combinado.
func _apos_feitico(a, d: int, elemento: String, serial: int) -> void:
	if not _valido(a):
		return
	_talentos_no_acerto(a, d, elemento)
	if not _valido(a):
		return
	_cobrar_letra(a, d, serial)
	# Mau-Olhado: cada feitico (cada lancamento, fora a Fagulha) poe 1 praga
	if not _mau.is_empty() and _mau.alvo == a and serial != int(_mau.serial) and not _mau.vistos.has(serial):
		_mau.vistos[serial] = true
		_somar_praga(1)
	if elemento != "":
		_marcar_elemento(a, elemento)

func _tick_marcas() -> void:
	if not _mau.is_empty() and (_tempo > float(_mau.t) or not _valido(_mau.alvo)):
		var passado: bool = _mau.get("passado", false)
		_mau = {}
		if not passado:
			pronta("mau_olhado")  # a recarga corre quando a praga acaba sem estouro
	for k in _letras.keys():
		if _tempo > float(_letras[k].t) or not is_instance_valid(_letras[k].alvo):
			_letras.erase(k)
	for k in _marcas.keys():
		if _tempo > float(_marcas[k].t) or not is_instance_valid(_marcas[k].alvo):
			_marcas.erase(k)

# --- Arquimago ------------------------------------------------------------------------------
## Trovoada de Oran: conjura parado, e a tempestade cai sobre uma area enorme.
func _trovoada(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 60.0)):
		return false
	var m := _consumir_afinado()
	var serial := _serial
	var centro := no_alcance(alvo, _f(id, "alcance", 420.0))
	var raio := _f(id, "raio_area", 230.0)
	_conjuro_total = _f(id, "conjuro", 1.0) / _rapidez()
	_conjuro = _conjuro_total
	_conjuro_nome = String(Personagem.habilidade(id).get("nome", "Trovoada de Oran"))
	p.velocity = Vector2.ZERO
	golpe(dir, _conjuro_total, _conjuro_total)
	preparo("ignicao", mao(dir) + Vector2(0, -16), Vector2.UP, 58.0, _conjuro_total)
	aviso("circle", centro, _conjuro_total, func(): _tempestade(id, centro, raio, m, serial), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, AZUL)
	return true

func _tempestade(id: String, centro: Vector2, raio: float, m: float, serial: int) -> void:
	if not is_instance_valid(p) or not p.alive:
		return
	var tempo := _f(id, "tempo", 4.0)
	var lento := _f(id, "lento", 0.0)
	var z := Zona.new()
	z.estilo = "chuva"
	z.raio = raio
	z.duracao = tempo
	z.intervalo = 0.5
	z.ao_tique = func():
		if is_instance_valid(p):
			for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
				_marcar_elemento(a, "vapor")
				if lento > 0.0:
					a.aplicar_estado("lento", 0.7, lento, p)
	mundo().add_child(z)
	z.global_position = centro
	for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
		_marcar_elemento(a, "vapor")
	_raios(id, centro, raio, int(param(id, "raios", 8)), tempo, m, serial)

func _raios(id: String, centro: Vector2, raio: float, n: int, tempo: float, m: float, serial: int) -> void:
	var intervalo := tempo / maxf(1.0, float(n))
	var d := int(round(_f(id, "dano", 35.0) * mult(id) * m))
	var vezes := {}
	for i in n:
		if not is_instance_valid(p) or not p.alive:
			return
		var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
		var onde := centro
		if alvos.is_empty():
			var ang := randf() * TAU
			var r := sqrt(randf()) * raio * 0.9
			onde = centro + Vector2(cos(ang) * r, sin(ang) * r * 0.5)
		else:
			# o raio prefere quem levou menos raios
			alvos.sort_custom(func(a, b): return int(vezes.get(a.get_instance_id(), 0)) < int(vezes.get(b.get_instance_id(), 0)))
			var menos := int(vezes.get(alvos[0].get_instance_id(), 0))
			var opcoes := alvos.filter(func(a): return int(vezes.get(a.get_instance_id(), 0)) == menos)
			var esc: Actor = opcoes[randi() % opcoes.size()]
			vezes[esc.get_instance_id()] = menos + 1
			onde = esc.global_position
		_raio_cai(id, onde, d, serial)
		await arvore().create_timer(intervalo, false).timeout

func _raio_cai(id: String, onde: Vector2, d: int, serial: int) -> void:
	_arco(onde + Vector2(randf_range(-30, 30), -280), onde + Vector2(0, -6), 0.25, 3.5)
	efeito("ignicao", onde + Vector2(0, -30), Vector2.UP, 78.0)
	for a in Combat.alvos_circulo(arvore(), onde, _f(id, "raio_golpe", 34.0), TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Vector2.ZERO)
		_apos_feitico(a, c[0], "estalo", serial)
	Events.screen_shake.emit(4.0)

## Ensaio Combinado: marca de elemento por 4 s; outra marca diferente reage com ela.
func _marcar_elemento(a, el: String) -> void:
	if grau("ensaio_combinado") <= 0 or not _valido(a):
		return
	var id := "ensaio_combinado"
	var chave: int = a.get_instance_id()
	var m = _marcas.get(chave)
	if m != null and _tempo <= float(m.t) and m.el != el:
		_marcas.erase(chave)
		_reagir(a, String(m.el), el)
		return
	_marcas[chave] = {"alvo": a, "el": el, "t": _tempo + _f(id, "duracao", 4.0)}

func _reagir(a, el1: String, el2: String) -> void:
	var id := "ensaio_combinado"
	var par := [el1, el2]
	var topo: Vector2 = a.global_position + Vector2(0, -a.altura() - 14)
	if "brasa" in par and "vapor" in par:
		a.aplicar_estado("queimando", _f(id, "escalda_duracao", 4.0), _f(id, "escalda", 20.0) * mult(id), p)
		efeito("ignicao", a.global_position + Vector2(0, -24), Vector2.UP, 70.0)
		Fx.texto(mundo(), topo, "Escalda!", Color(1.0, 0.6, 0.3), 13)
	elif "vapor" in par and "estalo" in par:
		var t := _f(id, "prende", 1.0)
		if a.resiste_controle:
			a.aplicar_estado("lento", t, 0.5, p)
		else:
			a.aplicar_estado("preso", t, 0.0, p)
		efeito("circulo", a.global_position + Vector2(0, -4), Vector2.RIGHT, 64.0)
		Fx.texto(mundo(), topo, "Prende!", AZUL, 13)
	else:
		var raio := _f(id, "raio", 80.0)
		var d := int(round(_f(id, "estouro", 60.0) * mult(id)))
		var centro: Vector2 = a.global_position
		for b in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
			b.take_damage(d, p, false, Combat.empurrao(centro, b, 180.0))
		efeito("cartucho", centro + Vector2(0, -28), Vector2.RIGHT, raio * 1.72)
		Fx.texto(mundo(), topo, "Estoura!", ELETRICO, 13)

# --- Bruxo ------------------------------------------------------------------------------
## Mau-Olhado: praga num alvo (mais dano recebido); ativar de novo estoura as pragas.
func _mau_olhado(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _mau.is_empty() and _valido(_mau.alvo):
		# o Mau-Olhado passado (grau 3) estoura sem esperar a recarga: ela ja corre desde
		# o primeiro estouro
		if not _mau.get("passado", false) and not pronta(id):
			return false
		_estourar_pragas(id)
		return true
	if not p.estado_recarga(id).pronta:
		return false
	var a := _alvo_perto(alvo, _f(id, "alcance", 420.0))
	if a == null:
		Events.toast.emit("Sem alvo para o Mau-Olhado")
		return false
	if not gastar(_f(id, "custo", 20.0)):
		return false
	if zumbindo:
		_fim_zumbido()
	_serial += 1
	golpe(dir, 0.3, 0.4)
	preparo("circulo", mao(dir), dir, 58.0, 0.09)
	_amaldicoar(id, a, _serial)
	return true

## `passado`: veio do estouro de outro (grau 3); estoura de graca e nao passa de novo.
func _amaldicoar(id: String, a: Actor, serial: int, passado := false) -> void:
	var dur := _f(id, "duracao", 8.0)
	a.aplicar_estado("vulneravel", dur, _f(id, "vulneravel", 0.10), p)
	_mau = {"alvo": a, "pragas": 0, "t": _tempo + dur, "serial": serial, "vistos": {}, "passado": passado}
	efeito("circulo", a.global_position + Vector2(0, -4), Vector2.RIGHT, 72.0)
	_arco(mao(a.global_position - pos()), a.global_position + Vector2(0, -34), 0.25, 1.6)
	Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 14), "Mau-Olhado", Color(0.85, 0.5, 0.95), 13)

func _somar_praga(n: int) -> void:
	var mx := int(param("mau_olhado", "pragas", 3))
	var antes := int(_mau.pragas)
	_mau.pragas = mini(mx, antes + n)
	if int(_mau.pragas) > antes and _valido(_mau.alvo):
		var a: Actor = _mau.alvo
		Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 14), "Praga %d" % int(_mau.pragas), Color(0.85, 0.5, 0.95), 12)

func _estourar_pragas(id: String) -> void:
	var a: Actor = _mau.alvo
	var n := int(_mau.pragas)
	var passado: bool = _mau.get("passado", false)
	_mau = {}
	if a.tem_estado("vulneravel") and a.fonte_estado("vulneravel") == p:
		a.remover_estado("vulneravel")
	efeito("cartucho", a.global_position + Vector2(0, -30), Vector2.RIGHT, 90.0 + 16.0 * n)
	if n > 0:
		# so gasta o afinado se o estouro tem dano
		var d := int(round(_f(id, "dano_praga", 40.0) * n * mult(id) * _consumir_afinado()))
		a.take_damage(d, p, false, Vector2.ZERO)
		Events.screen_shake.emit(3.0 + n)
	Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 14), "Estouro ×%d" % n, Color(0.85, 0.5, 0.95), 13)
	if param(id, "passa", false) == true and not passado:
		var prox := Combat.nearest(arvore(), a.global_position, TEAM_ALVO, 300.0, 2).filter(func(b): return b != a)
		if not prox.is_empty():
			_serial += 1
			_arco(a.global_position + Vector2(0, -30), prox[0].global_position + Vector2(0, -30), 0.3, 1.6)
			_amaldicoar(id, prox[0], _serial, true)

## O inimigo mais perto do mouse (ate 140 px dele) ou, sem nenhum, o mais perto do mago.
func _alvo_perto(alvo: Vector2, alcance: float) -> Actor:
	var perto := Combat.nearest(arvore(), alvo, TEAM_ALVO, 140.0, 4).filter(func(a): return a.global_position.distance_to(pos()) <= alcance)
	if not perto.is_empty():
		return perto[0]
	var meu := Combat.nearest(arvore(), pos(), TEAM_ALVO, alcance, 1)
	return meu[0] if not meu.is_empty() else null

## Chao de Xique-Xique: espinho e areia que prendem quem entra e ferem quem fica.
func _xique_xique(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 30.0)):
		return false
	var m := _consumir_afinado()
	golpe(dir, 0.3, 0.3)
	preparo("cartucho", mao(dir), dir, 58.0, 0.09)
	_xique_brota(id, no_alcance(alvo, _f(id, "alcance", 360.0)), m)
	return true

func _xique_brota(id: String, centro: Vector2, m: float) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not is_instance_valid(p):
		return
	var raio := _f(id, "raio", 100.0)
	var preso := _f(id, "preso", 1.0)
	var dps := _f(id, "dps", 12.0) * mult(id) * m
	var praga := int(param(id, "praga", 0))
	efeito("cartucho", centro + Vector2(0, -20), Vector2.RIGHT, raio * 1.6)
	var presos := {}
	var z := Zona.new()
	z.estilo = "espinhos"
	z.raio = raio
	z.duracao = _f(id, "duracao", 5.0)
	z.intervalo = 0.25
	z.ao_tique = func():
		if not is_instance_valid(p):
			return
		for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
			var chave: int = a.get_instance_id()
			if not presos.has(chave):
				presos[chave] = true
				if a.resiste_controle:
					a.aplicar_estado("lento", preso, 0.5, p)
				else:
					a.aplicar_estado("preso", preso, 0.0, p)
				if praga > 0 and not _mau.is_empty() and _mau.alvo == a:
					_somar_praga(praga)
			a.aplicar_estado("sangrando", 0.6, dps, p)
	mundo().add_child(z)
	z.global_position = centro
	z.ao_tique.call()

# --- Lamina Arcana ----------------------------------------------------------------------
## Lamina de Lume: gasta toda a carga arcana num corte largo de Lume.
func _lamina_de_lume(id: String, dir: Vector2) -> bool:
	var n := cargas
	if n < 1:
		Events.toast.emit("Sem carga arcana")
		return false
	if not pronta(id):
		return false
	_serial += 1
	var m := _consumir_afinado()
	cargas = 0
	_cheia_t = 0.0
	golpe(dir, 0.3, 0.4)
	preparo("corte", mao(dir), dir, 58.0, 0.09)
	_lamina_corta(id, dir, n, m, _serial)
	return true

func _lamina_corta(id: String, dir: Vector2, n: int, m: float, serial: int) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var d := int(round((_f(id, "dano", 30.0) + _f(id, "por_carga", 10.0) * n) * mult(id) * m))
	var raio := _f(id, "raio", 105.0)
	efeito("corte", pos() + dir * 46.0 + Vector2(0, -24), dir, raio * 1.9)
	var feitos := Combat.alvos_cone(arvore(), pos(), dir, raio, 1.25, TEAM_ALVO)
	for a in feitos:
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Combat.empurrao(pos(), a, 220.0))
		_apos_feitico(a, c[0], "", serial)
	if n >= int(param(id, "onda_cargas", 99)):
		var comp := _f(id, "onda_alcance", 380.0)
		var dw := int(round(d * _f(id, "onda_dano", 0.5)))
		efeito("feixe", pos() + dir * (comp * 0.5) + Vector2(0, -24), dir, comp * 1.05)
		for a in Combat.alvos_linha(arvore(), pos(), dir, comp, 30.0, TEAM_ALVO):
			if a in feitos:
				continue
			var c := _critico(dw)
			a.take_damage(c[0], p, c[1], Vector2.ZERO)
			_apos_feitico(a, c[0], "", serial)
	Events.screen_shake.emit(5.0)

## Bote de Cascavel (Espaco): avanca em linha reta e corta quem esta no caminho.
func _bote(id: String, dir: Vector2) -> bool:
	if not p.pode_andar() or not pronta(id):
		return false
	if zumbindo:
		_fim_zumbido()
	var de := pos()
	var dur := _f(id, "duracao", 0.22)
	_atravessar(dur + 0.05)
	p._dash(dir, _f(id, "velocidade", 600.0), dur, true)
	golpe(dir, dur + 0.1, 0.4)
	_bote_corta(id, de, dir, dur)
	return true

func _bote_corta(id: String, de: Vector2, dir: Vector2, dur: float) -> void:
	await arvore().create_timer(dur, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var comp := maxf(30.0, de.distance_to(pos()))
	efeito("estocada", de + dir * (comp * 0.5 + 14.0) + Vector2(0, -24), dir, comp + 70.0)
	var d := int(round(_f(id, "dano", 20.0) * mult(id)))
	var acertou := false
	for a in Combat.alvos_linha(arvore(), de, dir, comp + 30.0, _f(id, "largura", 26.0), TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], dir * 140.0)
		acertou = true
	if acertou:
		_ganhar_carga(int(param(id, "carga", 1)))

## Guarda Acesa: gasta 2 cargas; o proximo golpe em 1 s e aparado e volta como descarga.
func _guarda(id: String, dir: Vector2) -> bool:
	var precisa := int(param(id, "cargas_gastas", 2))
	if cargas < precisa:
		Events.toast.emit("Carga arcana insuficiente")
		return false
	if not pronta(id):
		return false
	cargas -= precisa
	_serial += 1
	_guarda_serial = _serial
	_guarda_mult = _consumir_afinado()
	_guarda_t = _f(id, "janela", 1.0)
	golpe(dir, 0.25, _guarda_t)
	var onde := pos() + dir * 22.0 + Vector2(0, -30)
	preparo("guarda", onde, dir, 58.0, 0.09)
	_dissipar(_guarda_fx)
	_guarda_fx = Fx.manter(mundo(), "guarda", onde, dir, 84.0, _guarda_t, cor())
	return true

func _aparar(fonte: Node) -> void:
	var id := "guarda_acesa"
	_guarda_t = 0.0
	_dissipar(_guarda_fx)
	_guarda_fx = null
	efeito("repulsao", pos() + Vector2(0, -30), Vector2.RIGHT, 96.0)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "Aparou!", OURO)
	var quem := fonte as Actor
	if quem != null and quem.alive and quem.team != p.team:
		var d := int(round(dano(id) * _guarda_mult))
		_arco(pos() + Vector2(0, -30), quem.global_position + Vector2(0, -30), 0.25, 3.0)
		quem.take_damage(d, p, false, Combat.empurrao(pos(), quem, 200.0))
		_apos_feitico(quem, d, "", _guarda_serial)
	if param(id, "devolve", false) == true:
		_ganhar_carga(int(param(id, "cargas_gastas", 2)))
	Events.screen_shake.emit(4.0)

# --- Benzedor de Guerra -------------------------------------------------------------------
## Reza Forte: cura os aliados no circulo e tira deles os efeitos ruins.
func _reza(id: String) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 40.0), false):
		return false
	golpe(Vector2.DOWN, 0.4, 0.3)
	preparo("prece", pos() + Vector2(0, -46), Vector2.UP, 58.0, 0.09)
	_reza_abre(id)
	return true

func _reza_abre(id: String) -> void:
	await arvore().create_timer(0.09, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var raio := _f(id, "raio", 150.0)
	efeito("prece", pos() + Vector2(0, -42), Vector2.UP, 100.0)
	efeito("circulo", pos() + Vector2(0, -6), Vector2.RIGHT, raio * 2.0)
	var lista := aliados(pos(), raio)
	for a in lista:
		curar(a, int(round(a.max_hp * _f(id, "cura", 0.15))))
		_limpar(a, int(param(id, "limpa", 1)))
	var protege := _f(id, "protege", 0.0)
	if protege > 0.0:
		_protege_t = protege
		_protegidos = lista

func _limpar(a, n: int) -> void:
	var tirados := 0
	for e in ESTADOS_RUINS:
		if tirados >= n:
			return
		if a.tem_estado(e):
			a.remover_estado(e)
			tirados += 1

# --- Relampejante -----------------------------------------------------------------------
## Rasga-Ceu: vira raio e atravessa a tela em linha reta; gasta toda a carga eletrica.
func _rasga_ceu(id: String, dir: Vector2) -> bool:
	var n := cargas
	if n < 1:
		Events.toast.emit("Sem carga")
		return false
	if not p.pode_andar() or not pronta(id):
		return false
	_serial += 1
	var m := _consumir_afinado()
	cargas = 0
	_cheia_t = 0.0
	var d := int(round((_f(id, "dano", 50.0) + _f(id, "por_carga", 9.0) * n) * mult(id) * m))
	var vel := _f(id, "velocidade", 1400.0)
	var dur := _f(id, "distancia", 420.0) / vel
	preparo("feixe", mao(dir), dir, 58.0, 0.09)
	_rasga_corre(id, pos(), dir, vel, dur, d, _serial, _f(id, "volta", 0.0))
	return true

## `volta` > 0: o raio volta ao ponto de partida e acerta de novo com essa fracao do dano.
func _rasga_corre(id: String, de: Vector2, dir: Vector2, vel: float, dur: float, d: int, serial: int, volta: float) -> void:
	_atravessar(dur + 0.05)
	p._dash(dir, vel, dur, true)
	golpe(dir, dur, 0.4)
	await arvore().create_timer(dur, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	_rasga_acerta(id, de, pos(), d, serial)
	if volta <= 0.0:
		return
	await arvore().create_timer(0.08, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var ida := pos()
	_atravessar(dur + 0.05)
	p._dash(-dir, vel, dur, true)
	await arvore().create_timer(dur, false).timeout
	if is_instance_valid(p) and p.alive:
		_rasga_acerta(id, ida, pos(), int(round(d * volta)), serial)

func _rasga_acerta(id: String, de: Vector2, ate: Vector2, d: int, serial: int) -> void:
	var dir := (ate - de).normalized()
	var comp := de.distance_to(ate)
	if dir == Vector2.ZERO:
		return
	_arco(de + Vector2(0, -30), ate + Vector2(0, -30), 0.3, 4.0)
	efeito("feixe", de + dir * (comp * 0.5) + Vector2(0, -30), dir, comp * 1.07 + 40.0)
	for a in Combat.alvos_linha(arvore(), de - dir * 10.0, dir, comp + 20.0, _f(id, "largura", 30.0), TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], dir.orthogonal() * 120.0)
		_apos_feitico(a, c[0], "", serial)
	Events.screen_shake.emit(6.0)

# --- Vertentes: talentos que mexem no kit -------------------------------------------------
## As vertentes ficam em data/classe_mago.json "vertentes" (proposta em
## docs/design/vertentes/mago.md). Talento de numero (status, ajustes nas habilidades,
## efeitos especiais) o Personagem e o efeitos_itens.gd aplicam sozinhos. Aqui ficam os que
## mudam o comportamento do kit:
##   Fornalha: Borralho e Rescaldo (no acerto do feitico), Fogo de Monturo (ao derrotar),
##     Cinza Quente (no estouro da Brasa de Caldeira).
##   Esgrima de Lume: Dentro da Medida (inimigo perto), Para-Raios (golpe recebido),
##     Malho de Fundicao (na Valvula de Escape).

## O talento esta aprendido e e da vertente escolhida agora.
func _talento(id: String) -> bool:
	return grau(id) > 0 and String(Personagem.info_habilidade(id).get("linha", "")) == String(Personagem.data.get("vertente", ""))

## Parametro de um talento so quando ele vale (como _p, para as passivas).
func _tp(id: String, chave: String, padrao: Variant) -> Variant:
	return param(id, chave, padrao) if _talento(id) else padrao

## Rescaldo e Borralho: cada feitico que acerta (fora a Fagulha), por _apos_feitico.
func _talentos_no_acerto(a, d: int, elemento: String) -> void:
	# Rescaldo: o alvo ja queimava antes deste golpe
	if d > 0 and _talento("rescaldo_arcano") and a.tem_estado("queimando"):
		var extra := int(round(d * _f("rescaldo_arcano", "bonus", 0.15)))
		if extra > 0:
			a.take_damage(extra, p, false)
	# Borralho: feitico de brasa deixa o alvo queimando
	if elemento == "brasa" and _talento("borralho_arcano") and _valido(a):
		a.aplicar_estado("queimando", _f("borralho_arcano", "duracao", 3.0), _f("borralho_arcano", "queima", 6.0) * float(p.st.mult_lume), p)

## Fogo de Monturo: o inimigo derrotado estoura em brasa e acende os vizinhos. O estouro
## que derrota outro inimigo estoura de novo (o monturo pega de um em um).
func ao_matar(alvo: Node) -> void:
	if alvo != null and is_instance_valid(alvo) and _talento("fogo_de_monturo"):
		_monturo(alvo.global_position)

func _monturo(onde: Vector2) -> void:
	await arvore().create_timer(0.15, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var id := "fogo_de_monturo"
	var raio := _f(id, "raio", 80.0)
	var d := int(round(_f(id, "dano", 25.0) * float(p.st.mult_lume)))
	var dps := _f(id, "queima", 8.0) * float(p.st.mult_lume)
	efeito("ignicao", onde + Vector2(0, -raio * 0.4), Vector2.RIGHT, raio * 1.8)
	for a in Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO):
		a.take_damage(d, p, false, Combat.empurrao(onde, a, 120.0))
		if _valido(a):
			a.aplicar_estado("queimando", _f(id, "duracao", 3.0), dps, p)
	Events.screen_shake.emit(2.5)

## Dentro da Medida: com inimigo perto, +dano (um efeito curto renovado enquanto durar).
func _tick_medida(delta: float) -> void:
	_medida_t -= delta
	if _medida_t > 0.0:
		return
	_medida_t = 0.3
	var id := "dentro_da_medida"
	if not _talento(id) or not p.alive or not p.eh_local():
		return
	if Combat.alvos_circulo(arvore(), pos(), _f(id, "raio", 150.0), TEAM_ALVO).is_empty():
		return
	var nome := String(Personagem.habilidade(id).get("nome", id))
	Inventario.aplicar_buff("talento_" + id, nome, {"dano_pct": _f(id, "dano", 0.04)}, 0.6, false, 1, nome)

## Para-Raios: o golpe recebido devolve Mana (e carga arcana no grau 2, com a lamina).
func _para_raios(_fonte: Node) -> void:
	var id := "para_raios_arcano"
	_para_raios_t = _f(id, "intervalo", 1.0)
	ganhar(_f(id, "mana", 4.0))
	var carga := int(param(id, "carga", 0))
	if carga > 0 and _lamina():
		_ganhar_carga(carga)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), "+%d Mana" % int(_f(id, "mana", 4.0)), cor(), 11)

# --- Supremas (tecla Z, nivel 20) ------------------------------------------------------------
## Boca de Fornalha (Fornalha): conjura parado e abre no chao a boca de uma fornalha de
## Lume. Enquanto o aviso enche, ela puxa o ar (arrasta os inimigos para a grelha); no fim
## sobe a labareda: dano em area, empurrao, queimadura e o chao em brasa.
func _boca_de_fornalha(id: String, dir: Vector2, alvo: Vector2) -> bool:
	if not _pagar_feitico(id, _f(id, "custo", 40.0)):
		return false
	var m := _consumir_afinado()
	var serial := _serial
	var centro := no_alcance(alvo, _f(id, "alcance", 420.0))
	var raio := _f(id, "raio", 170.0)
	var espera := _f(id, "aviso", 1.2)
	_conjuro_total = minf(espera, _f(id, "conjuro", 0.6) / _rapidez())
	_conjuro = _conjuro_total
	_conjuro_nome = String(Personagem.habilidade(id).get("nome", "Boca de Fornalha"))
	p.velocity = Vector2.ZERO
	golpe(dir, _conjuro_total, _conjuro_total)
	preparo("ignicao", mao(dir) + Vector2(0, -16), Vector2.UP, 64.0, _conjuro_total)
	var boca := Suprema.new()
	boca.estilo = "fornalha"
	boca.raio = raio
	boca.duracao = espera
	boca.cor = cor()
	mundo().add_child(boca)
	boca.global_position = centro
	aviso("circle", centro, espera, func(): _fornalha_sobe(id, centro, raio, m, serial, boca), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, BRASA)
	_fornalha_puxa(id, centro, espera)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), _conjuro_nome, BRASA)
	Events.screen_shake.emit(2.0)
	return true

## A boca puxa o ar: a cada 0,1 s arrasta para o centro quem esta perto (chefes, metade).
func _fornalha_puxa(id: String, centro: Vector2, espera: float) -> void:
	var forca := _f(id, "puxa", 150.0)
	var alcance := _f(id, "puxa_raio", 280.0)
	var t := 0.0
	while t < espera - 0.05:
		await arvore().create_timer(0.1, false).timeout
		t += 0.1
		if not is_instance_valid(p) or not p.alive:
			return
		if not Session.is_world_authority():
			continue  # no coop, o anfitriao move os inimigos
		for a in Combat.alvos_circulo(arvore(), centro, alcance, TEAM_ALVO):
			if Combat.iso_dist(a.global_position, centro) > 20.0:
				a.knockback += Combat.empurrao(centro, a, -forca * (0.5 if a.resiste_controle else 1.0))

func _fornalha_sobe(id: String, centro: Vector2, raio: float, m: float, serial: int, boca) -> void:
	if boca != null and is_instance_valid(boca):
		boca.subir()
	if not is_instance_valid(p) or not p.alive:
		return
	efeito("ignicao", centro + Vector2(0, -raio * 0.55), Vector2.UP, raio * 2.4)
	efeito("onda", centro + Vector2(0, -6), Vector2.RIGHT, raio * 2.3)
	var d := int(round(dano(id) * m))
	var dps := _f(id, "queima", 22.0) * mult(id)
	for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Combat.empurrao(centro, a, _f(id, "empurrao", 320.0)))
		if _valido(a):
			a.aplicar_estado("queimando", _f(id, "queima_duracao", 4.0), dps, p)
		_apos_feitico(a, c[0], "brasa", serial)
	var chao := _f(id, "chao", 5.0)
	if chao > 0.0:
		var dps_chao := _f(id, "chao_queima", 14.0) * mult(id)
		var z := Zona.new()
		z.estilo = "brasa"
		z.raio = raio
		z.duracao = chao
		z.intervalo = 0.5
		z.ao_tique = func():
			if is_instance_valid(p):
				for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
					a.aplicar_estado("queimando", 1.0, dps_chao, p)
		mundo().add_child(z)
		z.global_position = centro
	Events.screen_shake.emit(14.0)

## Redemoinho de Lume (Esgrima de Lume): o mago gira com a lamina acesa por alguns
## segundos (anda devagar, recebe menos dano), corta tudo em volta a cada tique e puxa quem
## esta perto; no fim, estoura e derruba. Com a Lamina Arcana, a carga enche.
func _redemoinho(id: String, dir: Vector2) -> bool:
	if not p.pode_agir() or not _pagar_feitico(id, _f(id, "custo", 30.0)):
		return false
	var dur := _f(id, "duracao", 2.5)
	_giro = {"id": id, "t": 0.0, "dur": dur, "tique": 0.0, "n": 0, "serial": _serial, "m": _consumir_afinado(), "dir": dir}
	var fx := Suprema.new()
	fx.estilo = "redemoinho"
	fx.raio = _f(id, "raio", 115.0)
	fx.duracao = dur
	fx.cor = cor()
	fx.alvo = p
	mundo().add_child(fx)
	fx.global_position = pos()
	_giro.fx = fx
	p.aplicar_estado("protegido", dur, _f(id, "protegido", 0.3), p)
	golpe(dir, 0.3, 0.3)
	preparo("corte", mao(dir), dir, 64.0, 0.12)
	Fx.texto(mundo(), pos() + Vector2(0, -p.altura() - 10), String(Personagem.habilidade(id).get("nome", "Redemoinho de Lume")), cor())
	_giro_corta()
	return true

func _tick_giro(delta: float) -> void:
	if _giro.is_empty():
		return
	var g := _giro
	g.t += delta
	g.tique += delta
	var intervalo := maxf(0.05, _f(String(g.id), "intervalo", 0.25))
	while float(g.tique) >= intervalo and not _giro.is_empty():
		g.tique -= intervalo
		_giro_corta()
	if not _giro.is_empty() and float(g.t) >= float(g.dur):
		_giro_estoura()

func _giro_corta() -> void:
	var g := _giro
	var id := String(g.id)
	g.n += 1
	var raio := _f(id, "raio", 115.0)
	var d := int(round(dano(id) * float(g.m)))
	var inicio: Vector2 = g.dir
	var dir := Vector2.from_angle(inicio.angle() + float(g.n) * PI * 0.5)
	p.face(dir)
	p.animar_ataque(0.18)
	efeito("corte", pos() + dir * 30.0 + Vector2(0, -24), dir, raio * 1.3)
	for a in Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Vector2.ZERO)
		_apos_feitico(a, c[0], "", int(g.serial))
	if Session.is_world_authority():
		var forca := _f(id, "puxa", 90.0)
		for a in Combat.alvos_circulo(arvore(), pos(), _f(id, "puxa_raio", 200.0), TEAM_ALVO):
			if Combat.iso_dist(a.global_position, pos()) > raio * 0.5:
				a.knockback += Combat.empurrao(pos(), a, -forca * (0.5 if a.resiste_controle else 1.0))
	if int(g.n) % 2 == 0:
		Events.screen_shake.emit(2.0)

func _giro_estoura() -> void:
	var g := _giro
	_giro = {}
	_dissipar(g.get("fx"))
	if not is_instance_valid(p) or not p.alive:
		return
	var id := String(g.id)
	var raio := _f(id, "raio_estouro", 160.0)
	var d := int(round(_f(id, "estouro", 110.0) * mult(id) * float(g.m)))
	var derruba := _f(id, "derruba", 0.8)
	efeito("repulsao", pos() + Vector2(0, -26), Vector2.RIGHT, raio * 2.0)
	efeito("onda", pos() + Vector2(0, -8), Vector2.RIGHT, raio * 2.2)
	for a in Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO):
		var c := _critico(d)
		a.take_damage(c[0], p, c[1], Combat.empurrao(pos(), a, _f(id, "empurrao", 300.0)))
		if derruba > 0.0 and _valido(a) and not a.resiste_controle:
			a.aplicar_estado("derrubado", derruba, 0.0, p)
		_apos_feitico(a, c[0], "", int(g.serial))
	if _lamina():
		_ganhar_carga(_cargas_max())
	Events.screen_shake.emit(10.0)

# --- desenho provisorio -------------------------------------------------------------------
func _arco(de: Vector2, ate: Vector2, vida := 0.22, largura := 3.0) -> void:
	var a := Arco.new()
	a.de = de
	a.ate = ate
	a.vida = vida
	a.largura = largura
	a.cor = Color(0.7, 0.96, 1.0)
	mundo().add_child(a)

# --- HUD e ficha ------------------------------------------------------------------------
## Mana na cor da classe ("Afinado" em azul quando o proximo feitico esta afinado) e,
## na Lamina Arcana, as cargas arcanas (eletricas no Relampejante) embaixo da barra.
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var lamina := _lamina()
	var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 7 if not lamina else 6))
	c.draw_rect(barra.grow(1.0), Color("#927c58"))
	c.draw_rect(barra, Color("#0e2227"))
	c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(recurso / maxf(1.0, recurso_max()), 0, 1), barra.size.y)), cor())
	var rotulo := "Afinado %d" % floori(recurso) if afinado else "Mana %d" % floori(recurso)
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(barra.size.x + 8, 10), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, AZUL if afinado else Color("#a8c6b9"))
	if lamina:
		var mx := _cargas_max()
		var w := minf(8.0, (barra.size.x + 2.0) / mx - 2.0)
		var cor_c := ELETRICO if _eletrico() else OURO
		if _eletrico() and cargas >= mx and int(_tempo * 8.0) % 2 == 0:
			cor_c = Color.WHITE
		for i in mx:
			var x := r.position.x + i * (w + 2.0)
			c.draw_rect(Rect2(x, r.position.y + 9, w, 4), cor_c if i < cargas else Color("#3d4a45"))

## A faixa acima dos atalhos: o Diapasao (faixa azul e marcador), a carga dos feiticos
## segurados, o canal do Raio de Lume, a conjuracao da Trovoada e as Luvas cheias.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	if zumbindo:
		var f := _faixa()
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position + Vector2(r.size.x * f.x, 0), Vector2(r.size.x * (f.y - f.x), r.size.y)), AZUL)
		var k := clampf(_zumbido_t / _zumbido_dur(), 0.0, 1.0)
		c.draw_rect(Rect2(r.position.x + r.size.x * k - 2, r.position.y - 3, 4, r.size.y + 6), Color.WHITE)
		return true
	var fracao := -1.0
	var cheio := false
	if not _carga.is_empty():
		fracao = clampf(float(_carga.t) / float(_carga.cheia), 0.0, 1.0)
		cheio = fracao >= 1.0
	elif not _canal.is_empty():
		fracao = clampf(float(_canal.t) / _rampa_raio(), 0.0, 1.0)
		cheio = fracao >= 1.0
	elif not _giro.is_empty():
		fracao = clampf(1.0 - float(_giro.t) / maxf(0.01, float(_giro.dur)), 0.0, 1.0)
	elif _conjuro > 0.0:
		fracao = 1.0 - _conjuro / maxf(0.01, _conjuro_total)
	elif _eletrico() and cargas >= _cargas_max():
		fracao = 1.0 - _cheia_t / _f("luvas_de_cobre", "limite", 3.0)
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * fracao, r.size.y)), Color(1.0, 0.45, 0.3))
		return true
	if fracao < 0.0:
		return false
	c.draw_rect(r.grow(1.0), Color("#927c58"))
	c.draw_rect(r, Color("#0e2227"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * fracao, r.size.y)), OURO if cheio else cor())
	c.draw_rect(Rect2(r.position.x + r.size.x - 2, r.position.y - 3, 2, r.size.y + 6), OURO)
	return true

func legenda_mecanica() -> String:
	if zumbindo:
		return "R   Diapasão: R de novo na faixa azul"
	if not _carga.is_empty():
		return "Solte para lançar   Brasa de Caldeira" if _carga.id == "brasa_de_caldeira" else "Solte para lacrar   Cera de Lacre"
	if not _canal.is_empty():
		return "Raio de Lume" + ("   carga cheia" if _canal.cheio else "")
	if not _giro.is_empty():
		return String(Personagem.habilidade(String(_giro.id)).get("nome", "Redemoinho de Lume"))
	if _conjuro > 0.0:
		return "Conjurando   " + (_conjuro_nome if _conjuro_nome != "" else "Trovoada de Oran")
	if _eletrico() and cargas >= _cargas_max():
		return "Luvas cheias: descarregue antes de queimar a mão"
	return ""

func texto_ficha() -> String:
	var f := _faixa()
	var linhas := PackedStringArray([
		"Fagulha: %d a %d de dano (×%.2f do poder de Lume), %d de Mana" % [int(p.st.dano_min), int(p.st.dano_max), float(p.st.mult_lume), int(_f("fagulha_de_lume", "custo", 4.0))],
		"Mana: %d, volta %.1f por segundo (%.0f no Diapasão)" % [int(recurso_max()), _regen(), _regen_zumbido()],
		"Diapasão: faixa azul de %d%% a %d%%, feitiço afinado ×%.1f" % [int(f.x * 100), int(f.y * 100), _mult_afinado()],
	])
	if _lamina():
		var tempera := float(_p("tempera_de_fundicao", "cadencia", 0.0))
		linhas.append("Corte (no lugar da Fagulha): %d a %d de dano (×%.2f do poder corpo a corpo), a cada %.2f s" % [
			int(param("fio_carregado", "dano_min", 20)), int(param("fio_carregado", "dano_max", 26)), float(p.st.mult_corpo),
			_f("fio_carregado", "intervalo", 0.38) / float(p.st.cadencia) / (1.0 + tempera)])
		linhas.append("Carga %s: até %d" % ["elétrica" if _eletrico() else "arcana", _cargas_max()])
	return "\n".join(linhas)
