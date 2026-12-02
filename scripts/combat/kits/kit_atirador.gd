extends Kit
## Atirador. Recurso: Polvora (cargas na garrucha) com recarga ativa no R.
## Botao esquerdo atira; R recarrega, e R de novo na faixa dourada faz a recarga
## perfeita (as cargas saem reforcadas). Habilidades: data/classe_atirador.json.
##
## Linhas e especializacoes (numeros no JSON; arte provisoria e pedidos ao Codex em
## docs/arte/pedidos/skills-atirador.md):
##   Pistoleiro: Tiro de Rolamento (Espaco), Par de Garruchas (+cargas e cadencia, tiros
##     alternando as maos), Rajada de Beco, Sangue Frio (Disparo critico depois de esquivar
##     ou rolar) e Marca da Brigada.
##     As do Gatilho: Duelo ao Sol e Troca de Armas (segurar R troca pistolas, escopeta e
##       rifle; cada arma muda o Disparo e o Leque de Chumbo; a do coldre recarrega sozinha).
##     Volante: Cerco (area de lentidao, dano recebido e tiros de supressao) e Rede de Volante.
##   Bacamarteiro: Estouro de Bacamarte (o coice empurra o atirador), Coice (Espaco),
##     Boca-de-Sino (cones maiores) e Polvora de Festa.
##     Artilheiro: Salva de Sao Joao e Canhao de Lume (parado, o canhao arma e o clique
##       vira bala de canhao; andar recolhe).
##     Maquinista: Automato de Guerra (veste a armadura a vapor: o clique vira murro, R sai)
##       e Carcara de Lata (marca e bica do alto).
## Vertentes (proposta, docs/design/vertentes/atirador.md): o Personagem soma status,
## ajustes, modificadores e efeitos dos talentos; aqui ficam so os que mexem no kit:
##   Gatilho Ligeiro: Na Hora Certa (recarga perfeita deixa tiros criticos) e a suprema
##     Rua Varrida (as duas garruchas varrem a rua e fecham com o Tiro de Misericordia).
##   Chumbo Grosso: Rastro de Polvora (o Cartucho de Lume deixa o chao em chamas), Bafo de
##     Polvora (a recarga perfeita estoura em volta) e a suprema Fogo na Pedreira (fileira
##     de cargas de pedreira que estouram em sequencia, a ultima maior).
## As passivas que o Personagem nao soma sozinho (fora de MODIFICADORES) sao lidas aqui.

signal municao_mudou

const ZONA := preload("res://scripts/combat/kits/atirador_zona.gd")
const ARMADURA := preload("res://scripts/combat/kits/atirador_armadura.gd")
const CARCARA := preload("res://scripts/combat/kits/atirador_carcara.gd")
const METAL := Color("#ebc888")
const COR_LUME := Color(0.4, 0.9, 1.0)
const COR_FRIO := Color(0.72, 0.9, 1.0)
const COR_GIZ := Color(0.96, 0.96, 0.9)
const ARMAS := ["pistolas", "escopeta", "rifle"]
const NOMES_ARMAS := {"pistolas": "Pistolas", "escopeta": "Escopeta", "rifle": "Rifle"}

var max_ammo := 6
var fire_delay := 0.24
var reload_time := 1.3
var perfect_from := 0.45
var perfect_to := 0.68

var ammo := 6
var reloading := false
var reload_t := 0.0
var reload_tried := false
var empowered := 0  # tiros reforcados restantes
var _fire_cd := 0.0
# Par de Garruchas e Sangue Frio
var _mao := 1.0
var _frio := 0
# Rajada de Beco em andamento
var _rajada := false
# As do Gatilho: arma em punho, tambores das que estao no coldre e o R segurado
var _arma := "pistolas"
var _tambor := {}
var _coldre := {}
var _troca_t := -1.0
# Duelo ao Sol
var _duelo_t := 0.0
var _duelo_passou := 0.0
var _duelo_marcados: Array = []
var _duelo_fx: Node2D
# Marca da Brigada
var _marca: WeakRef
var _marca_t := 0.0
var _marca_pos := Vector2.ZERO
# Artilheiro: Canhao de Lume
var _canhao := false
var _parado_t := 0.0
var _recolher_t := 0.0
# Maquinista: Automato de Guerra e Carcara de Lata
var _armadura_t := 0.0
var _armadura: WeakRef
var _murro_cd := 0.0
var _carcara: WeakRef
# zonas no chao (cerco, polvora acesa, brasa): [WeakRef, habilidade que criou]
var _zonas: Array = []
# Suprema Rua Varrida: segundos que faltam, duracao total e a vez (configurar() corta a que corria)
var _varrida_t := 0.0
var _varrida_total := 1.0
var _varrida_vez := 0

## Montou o kit ou entrou no mundo de novo: tudo que estava em andamento some.
func configurar() -> void:
	_sair_da_armadura(false)
	_dispensar_carcara()
	_apagar_zonas(true)
	_duelo_t = 0.0
	_duelo_marcados.clear()
	_dissipar(_duelo_fx)
	_duelo_fx = null
	_marca = null
	_marca_t = 0.0
	_canhao = false
	_parado_t = 0.0
	_recolher_t = 0.0
	_rajada = false
	_frio = 0
	_varrida_t = 0.0
	_varrida_vez += 1
	_arma = "pistolas"
	_tambor.clear()
	_coldre.clear()
	_troca_t = -1.0
	reloading = false
	atualizar()
	ammo = max_ammo

## Caiu: o duelo, a armadura, o carcara e as zonas acabam (o jogador volta inteiro).
func ao_cair() -> void:
	configurar()

## A ficha mudou: numeros da arma, Par de Garruchas, arma do As do Gatilho e o que a
## especializacao nova nao tem mais.
func atualizar() -> void:
	if p == null or p.st.is_empty():
		return
	if grau("troca_de_armas") <= 0 and _arma != "pistolas":
		_arma = "pistolas"
		_tambor.clear()
		_coldre.clear()
	if grau("automato_de_guerra") <= 0 and _armadura_t > 0.0:
		_sair_da_armadura(false)
	if grau("carcara_de_lata") <= 0:
		_dispensar_carcara()
	if grau("canhao_de_lume") <= 0:
		_canhao = false
		_recolher_t = 0.0
	if grau("duelo_ao_sol") <= 0 and _duelo_t > 0.0:
		_duelo_t = 0.0
		_duelo_marcados.clear()
	_apagar_zonas(false)
	fire_delay = p.st.intervalo / (1.0 + _g("par_de_garruchas", "cadencia", 0.0))
	reload_time = p.st.tempo_recarga
	perfect_from = p.st.perfeita_de
	perfect_to = p.st.perfeita_ate
	max_ammo = _max_da(_arma)
	if _arma != "pistolas":
		var w := _dados_arma(_arma)
		fire_delay = float(w.get("intervalo", 0.6)) / float(p.st.cadencia)
		reload_time *= float(w.get("recarga", 1.0))
	ammo = mini(ammo, max_ammo)

## Tira do chao as zonas que este kit criou: todas, ou so as de habilidades que a ficha
## nova nao tem mais (trocou de linha ou de especializacao).
func _apagar_zonas(todas: bool) -> void:
	var ficam: Array = []
	for par in _zonas:
		var z = par[0].get_ref()
		if z == null:
			continue
		if todas or grau(par[1]) <= 0:
			z.queue_free()
		else:
			ficam.append(par)
	_zonas = ficam

## Guarda a zona antes de por no mundo. Se a ficha trocou enquanto a habilidade ainda
## corria (o fim da Salva), a zona nem entra: devolve false.
func _guardar_zona(z: Node, id: String) -> bool:
	if grau(id) <= 0:
		z.free()
		return false
	_zonas.append([weakref(z), id])
	return true

func recurso_nome() -> String:
	return "Pólvora"

func recurso_max() -> float:
	return float(max_ammo)

func recurso_inicial() -> float:
	return float(max_ammo)

## A Polvora sao as cargas do tambor (ammo), e o tick copia ammo para recurso. Ganhar recurso
## (Garapa, critico da Garrucha de Coronha de Juca) poe cargas: arredonda para o inteiro mais
## perto, com pelo menos 1 quando ha ganho (25% de 6 cargas = 1,5 -> 2).
func ganhar(v: float) -> void:
	if v <= 0.0:
		return
	ammo = mini(max_ammo, ammo + maxi(1, int(round(v))))
	recurso = ammo
	municao_mudou.emit()

func arma_em_punho() -> bool:
	return reloading or _rajada or _canhao or _recolher_t > 0.0 or _duelo_t > 0.0 or _varrida_t > 0.0

func mult_velocidade() -> float:
	if _canhao or _recolher_t > 0.0:
		return 0.0
	if _armadura_t > 0.0:
		return _f("automato_de_guerra", "andar", 0.85)
	if _varrida_t > 0.0:
		return _f("rua_varrida", "andar", 0.6)
	return 1.0

func alcance_basico() -> float:
	if _armadura_t > 0.0:
		return 85.0
	if _arma == "escopeta":
		return 200.0
	return 400.0

# --- ajudas -------------------------------------------------------------------------
func _f(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao))

func _i(id: String, chave: String, padrao := 0) -> int:
	return int(param(id, chave, padrao))

## Numero de uma passiva so se ela foi aprendida (param devolve o grau 1 de quem nao tem).
func _g(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao)) if grau(id) > 0 else padrao

func _sim(id: String, chave: String) -> bool:
	return grau(id) > 0 and param(id, chave, false) == true

func _segue() -> bool:
	return is_instance_valid(p) and p.alive and p.is_inside_tree()

func _depois(segundos: float) -> bool:
	await arvore().create_timer(segundos, false).timeout
	return _segue()

func _acima() -> Vector2:
	return pos() + Vector2(0, -p.altura() - 6)

func _dissipar(e) -> void:  # sem tipo: pode chegar uma instancia ja liberada
	if e != null and is_instance_valid(e):
		if e.has_method("dissipar"):
			e.call("dissipar")
		else:
			e.queue_free()

func _ponto_na_elipse(centro: Vector2, raio: float) -> Vector2:
	var ang := randf() * TAU
	var r := sqrt(randf()) * raio
	return centro + Vector2(cos(ang) * r, sin(ang) * r * 0.5)

## Boca-de-Sino: os cones do bacamarte (Leque, Estouro e Coice) abrem mais.
func _cone() -> float:
	return 1.0 + _g("boca_de_sino", "cone", 0.0)

func _chumbos_extra() -> int:
	return int(_g("boca_de_sino", "chumbos_extra", 0.0))

## Inimigo mais perto do mouse (ate 90 px dele) ou o primeiro na linha da mira.
func _alvo_na_mira(alvo: Vector2, dir: Vector2, alcance: float) -> Node:
	var perto := Combat.alvos_circulo(arvore(), alvo, 90.0, TEAM_ALVO)
	perto = perto.filter(func(a): return a.global_position.distance_to(pos()) <= alcance + 60.0)
	if perto.is_empty():
		perto = Combat.alvos_linha(arvore(), pos(), dir, alcance, 40.0, TEAM_ALVO)
		perto.sort_custom(func(a, b): return a.global_position.distance_squared_to(pos()) < b.global_position.distance_squared_to(pos()))
		return perto[0] if perto.size() > 0 else null
	perto.sort_custom(func(a, b): return a.global_position.distance_squared_to(alvo) < b.global_position.distance_squared_to(alvo))
	return perto[0]

# --- quadro a quadro --------------------------------------------------------------------
func tick(delta: float, inp: PlayerInput) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_murro_cd = maxf(0.0, _murro_cd - delta)
	_varrida_t = maxf(0.0, _varrida_t - delta)
	_tick_coldre(delta)
	_tick_marca(delta)
	_tick_duelo(delta, inp)
	_tick_canhao(delta, inp)
	recurso = ammo
	if _armadura_t > 0.0:
		_tick_armadura(delta, inp)
		return
	_tick_troca(delta, inp)
	if _rajada:
		return  # a Rajada de Beco esvazia o tambor; a recarga vem depois dela
	if not reloading:
		if inp.just("recarregar"):
			if grau("troca_de_armas") > 0:
				_troca_t = 0.0  # segurando, troca de arma (As do Gatilho)
			elif ammo >= max_ammo:
				Events.toast.emit("Tambor cheio: atire antes de recarregar.")
			start_reload()
		return
	reload_t += delta / reload_time
	if inp.just("recarregar") and reload_t > 0.05 and not reload_tried:
		reload_tried = true
		if reload_t >= perfect_from and reload_t <= perfect_to:
			finish_reload(true)
			return
		else:
			reload_t -= 0.35  # engasgou
			Events.toast.emit("Engasgou!")
	if reload_t >= 1.0:
		finish_reload(false)

func teste_mecanica() -> void:
	if ammo >= max_ammo:
		ammo = max_ammo - 1
	start_reload()
	finish_reload(true)

# --- tiro e recarga -----------------------------------------------------------------
func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _armadura_t > 0.0:
		_murro(dir)
		return
	if _varrida_t > 0.0:
		return  # as garruchas estao varrendo a rua (suprema)
	if _duelo_t > 0.0:
		if _duelo_passou >= 0.25:
			_duelo_disparar(false)
		return
	if _rajada or reloading or _fire_cd > 0.0:
		return
	if ammo <= 0:
		start_reload()
		return
	if _canhao:
		_bala_de_canhao(dir)
	elif _arma == "escopeta":
		_tiro_de_escopeta(dir)
	elif _arma == "rifle":
		_tiro_de_rifle(dir)
	else:
		_fire_cd = fire_delay
		ammo -= 1
		golpe(dir, 0.2, 0.5)
		_tiro_de_garrucha(dir, 1.0)
	municao_mudou.emit()
	if ammo <= 0:
		start_reload()

## Um Disparo da garrucha (o basico e cada tiro da Rajada de Beco), com Sangue Frio e
## tiro reforcado. `fracao` = parte do dano do Disparo.
func _tiro_de_garrucha(dir: Vector2, fracao: float) -> void:
	var d := int(round(randi_range(p.st.dano_min, p.st.dano_max) * p.st.mult_distancia * fracao))
	var crit: bool = randf() < p.st.critico
	var mult_crit: float = p.st.dano_critico
	if _frio > 0:
		_frio -= 1
		crit = true
		mult_crit += _g("sangue_frio", "bonus_critico", 0.0)
		efeito("estocada", mao(dir) + dir * 14.0, dir, 40)
	var pierce := 0
	if empowered > 0:
		empowered -= 1
		d = int(d * p.st.reforco_mult)
		pierce = p.st.reforco_atravessa
	if crit:
		d = int(d * mult_crit)
	var pr := _bala(dir.rotated(randf_range(-p.st.dispersao, p.st.dispersao)), d, crit, pierce, empowered > 0 or pierce > 0)
	_alternar_mao(pr, dir)

## Par de Garruchas: um tiro sai de cada mao.
func _alternar_mao(pr: Projectile, dir: Vector2) -> void:
	if grau("par_de_garruchas") <= 0 or pr == null:
		return
	pr.position += dir.orthogonal() * 6.0 * _mao
	_mao = -_mao

func _bala(dir: Vector2, d: int, crit: bool, pierce: int, gold: bool, spd := 900.0, life := 0.55, estilo := "tiro") -> Projectile:
	return projetil(dir, d, estilo, spd, life, pierce, crit, Color(1.0, 0.75, 0.2) if gold else Color(1.0, 0.92, 0.65))

func start_reload() -> void:
	if reloading or ammo == max_ammo:
		return
	reloading = true
	reload_t = 0.0
	reload_tried = false
	municao_mudou.emit()

func finish_reload(perfect: bool) -> void:
	reloading = false
	ammo = max_ammo
	if perfect:
		empowered = max_ammo
		if p.st.alivio_perfeita > 0.0:
			p._aliviar_recargas(p.st.alivio_perfeita)
		Events.toast.emit("Recarga perfeita! Tiros reforçados.")
		Fx.texto(mundo(), _acima(), "Perfeita!", METAL, 12)
		praticou("mecanica")
		_perfeita_dos_talentos()
	municao_mudou.emit()

func reload_progress() -> float:
	return clampf(reload_t, 0.0, 1.0)

# --- As do Gatilho: Troca de Armas ------------------------------------------------------
func _dados_arma(arma: String) -> Dictionary:
	var w = param("troca_de_armas", arma, {})
	return w if w is Dictionary else {}

func _max_da(arma: String) -> int:
	if arma == "pistolas":
		return maxi(1, int(p.st.cargas) + int(_g("par_de_garruchas", "cargas_extra", 0.0)))
	return maxi(1, int(_dados_arma(arma).get("cargas", 2)))

## Segurar o R troca de arma; a recarga que o toque comecou e cancelada.
func _tick_troca(delta: float, inp: PlayerInput) -> void:
	if _troca_t < 0.0:
		return
	if grau("troca_de_armas") <= 0 or not inp.segurando("recarregar"):
		_troca_t = -1.0
		return
	_troca_t += delta
	if _troca_t >= _f("troca_de_armas", "segurar", 0.22):
		_troca_t = -1.0
		_trocar_arma(ARMAS[(ARMAS.find(_arma) + 1) % ARMAS.size()])

## A arma que sai vai para o coldre com o que sobrou e recarrega la no tempo da recarga.
func _trocar_arma(nova: String, avisar := true) -> void:
	if nova == _arma or grau("troca_de_armas") <= 0:
		return
	_tambor[_arma] = ammo
	if ammo < max_ammo:
		_coldre[_arma] = reload_time
	reloading = false
	reload_t = 0.0
	_arma = nova
	atualizar()
	ammo = clampi(int(_tambor.get(nova, max_ammo)), 0, max_ammo)
	_coldre.erase(nova)
	_fire_cd = minf(_fire_cd, 0.12)
	p.animar_ataque(0.15)
	if avisar:
		Fx.texto(mundo(), _acima() + Vector2(0, -12), NOMES_ARMAS.get(nova, nova), METAL, 12)
	municao_mudou.emit()

func _tick_coldre(delta: float) -> void:
	for arma in _coldre.keys():
		_coldre[arma] -= delta
		if _coldre[arma] <= 0.0:
			_coldre.erase(arma)
			_tambor[arma] = _max_da(arma)

func _tiro_de_escopeta(dir: Vector2) -> void:
	var w := _dados_arma("escopeta")
	_fire_cd = float(w.get("intervalo", 0.62)) / float(p.st.cadencia)
	ammo -= 1
	golpe(dir, 0.25, 0.5)
	var reforco := empowered > 0
	if reforco:
		empowered -= 1
	var frio := _frio > 0
	if frio:
		_frio -= 1
	var n := int(w.get("chumbos", 5))
	var ab := float(w.get("abertura", 0.32))
	for i in n:
		var a := -ab + 2.0 * ab * i / float(maxi(1, n - 1))
		var d := int(round(randi_range(p.st.dano_min, p.st.dano_max) * p.st.mult_distancia * float(w.get("fracao", 0.55))))
		if reforco:
			d = int(d * p.st.reforco_mult)
		var c := critico(d)
		if frio:
			c = [int(d * (float(p.st.dano_critico) + _g("sangue_frio", "bonus_critico", 0.0))), true]
		var pr := _bala(dir.rotated(a + randf_range(-0.04, 0.04)), c[0], c[1], p.st.reforco_atravessa if reforco else 0, reforco, 820.0, float(w.get("vida", 0.3)))
		pr.knock = float(w.get("empurrao", 220.0))
	efeito("leque", pos() + dir * 48.0 + Vector2(0, -26), dir, 84)
	Events.screen_shake.emit(2.5)

func _tiro_de_rifle(dir: Vector2) -> void:
	var w := _dados_arma("rifle")
	_fire_cd = float(w.get("intervalo", 0.7)) / float(p.st.cadencia)
	ammo -= 1
	golpe(dir, 0.25, 0.6)
	var d := int(round(randi_range(p.st.dano_min, p.st.dano_max) * p.st.mult_distancia * float(w.get("fracao", 2.3))))
	var crit: bool = randf() < p.st.critico
	var mult_crit: float = p.st.dano_critico
	if _frio > 0:
		_frio -= 1
		crit = true
		mult_crit += _g("sangue_frio", "bonus_critico", 0.0)
	var atravessa := int(w.get("atravessa", 2))
	if empowered > 0:
		empowered -= 1
		d = int(d * p.st.reforco_mult)
		atravessa += int(p.st.reforco_atravessa)
	if crit:
		d = int(d * mult_crit)
	_bala(dir, d, crit, atravessa, true, float(w.get("velocidade", 1400.0)), float(w.get("vida", 0.5)), "pederneira")
	efeito("capanga_rifle", mao(dir) + dir * 36.0, dir, 84)
	Events.screen_shake.emit(2.0)

# --- habilidades ----------------------------------------------------------------------
func usar(id: String, _acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, _inp: PlayerInput) -> bool:
	match id:
		"tiro_de_rolamento":
			return _rolling_shot(dir_mov)
		"leque_de_chumbo":
			return _buckshot(aim_dir)
		"cartucho_de_lume":
			return _lume_cartridge(alvo)
		"tiro_de_pederneira":
			return _tiro_de_pederneira(aim_dir)
		"coronhada":
			return _coronhada(aim_dir)
		"rajada_de_beco":
			return _rajada_de_beco(aim_dir)
		"marca_da_brigada":
			return _marca_da_brigada(aim_dir, alvo)
		"duelo_ao_sol":
			return _duelo_ao_sol(aim_dir)
		"cerco":
			return _cerco(alvo)
		"rede_de_volante":
			return _rede_de_volante(aim_dir)
		"estouro_de_bacamarte":
			return _estouro_de_bacamarte(aim_dir)
		"coice":
			return _coice(dir_mov)
		"polvora_de_festa":
			return _polvora_de_festa(alvo)
		"salva_de_sao_joao":
			return _salva_de_sao_joao(alvo)
		"automato_de_guerra":
			return _automato_de_guerra(aim_dir)
		"carcara_de_lata":
			return _carcara_de_lata(aim_dir, alvo)
		# supremas das vertentes (tecla Z; acao "suprema" ou "")
		"rua_varrida":
			return _rua_varrida(aim_dir)
		"fogo_na_pedreira":
			return _fogo_na_pedreira(aim_dir, alvo)
	return false

## Sangue Frio: a Esquiva e o Tiro de Rolamento deixam os proximos Disparos criticos.
func ao_esquivar() -> void:
	_desarmar_canhao()
	_preparar_frio()

func _preparar_frio() -> void:
	if grau("sangue_frio") <= 0:
		return
	_frio = maxi(_frio, _i("sangue_frio", "tiros", 1))
	Fx.texto(mundo(), _acima(), "Sangue frio", COR_FRIO, 12)

## Pistoleiro - Tiro de Rolamento (variante do Espaco): rola e dispara nos alvos mais proximos.
func _rolling_shot(dir: Vector2) -> bool:
	# como a Esquiva comum: preso (rede, raiz) nao rola
	if not p.pode_andar() or not pronta("tiro_de_rolamento"):
		return false
	_desarmar_canhao()
	# o preparo vai junto com o jogador no rolamento
	Fx.preparar(p, "rolamento", pos() + Vector2(0, -11), dir, 64, 0.12, cor())
	p._dash(dir, _f("tiro_de_rolamento", "velocidade", 420.0), _f("tiro_de_rolamento", "duracao", 0.2))
	_rolling_fire(dir.normalized())
	_preparar_frio()
	return true

func _rolling_fire(dir: Vector2) -> void:
	var ok: bool = await _depois(0.12)
	if not ok:
		return
	efeito("rolamento", pos() - dir * 22.0 + Vector2(0, -12), dir, 95)
	var d := int(round(_f("tiro_de_rolamento", "dano", 26) * p.st.mult_distancia))
	var alvos := Combat.nearest(arvore(), pos(), TEAM_ALVO, _f("tiro_de_rolamento", "alcance", 340.0), _i("tiro_de_rolamento", "alvos", 3))
	for a in alvos:
		var c := critico(d)
		_bala((a.global_position - pos()).normalized(), c[0], c[1], 0, true)
	if alvos.is_empty():
		var c := critico(d)
		_bala(dir, c[0], c[1], 0, true)
	p.animar_ataque(0.2)

## Leque de Chumbo: cone de chumbos com empurrao (tempos do Codex: 0,07 s de preparo).
## Boca-de-Sino abre o cone; no As do Gatilho a arma em punho muda o leque.
func _buckshot(dir: Vector2) -> bool:
	if not pronta("leque_de_chumbo"):
		return false
	golpe(dir, 0.29, 0.4)
	preparo("leque", mao(dir), dir, 50, 0.07)
	_soltar_leque(dir)
	return true

func _soltar_leque(dir: Vector2) -> void:
	var ok: bool = await _depois(0.07)
	if not ok:
		return
	var cone := _cone()
	var w := _dados_arma(_arma) if _arma != "pistolas" else {}
	var n := _i("leque_de_chumbo", "chumbos", 7) + _chumbos_extra() + int(w.get("leque_chumbos", 0))
	var ab := 0.42 * cone * float(w.get("leque_abertura", 1.0))
	var vel := float(w.get("leque_velocidade", 760.0))
	var vida := float(w.get("leque_vida", 0.28))
	var atravessa := int(w.get("leque_atravessa", 1))
	efeito("leque", pos() + dir * 64.0 + Vector2(0, -26), dir, 118 * cone)
	var d := int(round(_f("leque_de_chumbo", "dano", 13) * p.st.mult_distancia))
	for i in n:
		var a := -ab + 2.0 * ab * i / float(maxi(1, n - 1))
		var c := critico(d)
		_bala(dir.rotated(a + randf_range(-0.04, 0.04)), c[0], c[1], atravessa, false, vel, vida)
	Combat.hit_cone(arvore(), pos(), dir, 70.0 * cone, minf(1.2, 0.6 * cone), TEAM_ALVO, 0, p,
		_f("leque_de_chumbo", "empurrao", 380.0) * float(w.get("leque_empurrao", 1.0)))
	Events.screen_shake.emit(4.0)

## Cartucho de Lume: arremessa uma carga que explode em area (escala com o poder de Lume).
func _lume_cartridge(target: Vector2) -> bool:
	if not pronta("cartucho_de_lume"):
		return false
	var onde := no_alcance(target, _f("cartucho_de_lume", "alcance", 330.0))
	golpe(onde - pos(), 0.25, 0.3)
	var raio := _f("cartucho_de_lume", "raio", 85.0)
	var d := int(round(_f("cartucho_de_lume", "dano", 52) * p.st.mult_lume))
	var segunda := _f("cartucho_de_lume", "segunda", 0.0)
	_explosao_lume(onde, raio, d, 0.55, true)
	if segunda > 0.0:
		_explosao_lume(onde, raio * 0.7, int(d * segunda), 0.95)
	return true

## `rastro`: a explosao principal do cartucho (o talento Rastro de Polvora acende o chao).
func _explosao_lume(onde: Vector2, raio: float, d: int, atraso: float, rastro := false) -> void:
	var explodir := func():
		Combat.hit_circle(arvore(), onde, raio, TEAM_ALVO, d, p, 260.0)
		Events.screen_shake.emit(7.0)
		efeito("cartucho", onde + Vector2(0, -33), Vector2.RIGHT, raio * 1.72)
		if rastro and grau("rastro_de_polvora") > 0 and _segue():
			_rastro_de_polvora(onde, raio)
	var t := aviso("circle", onde, atraso, explodir, raio, Vector2.RIGHT, 200.0, 12.0, 0.6, COR_LUME)
	Fx.preparar(t, "cartucho", onde, Vector2.RIGHT, raio * 0.68, atraso, cor())

## Tiro de Pederneira: mira curta com faixa no chao e bala que atravessa a linha toda.
func _tiro_de_pederneira(dir: Vector2) -> bool:
	if not pronta("tiro_de_pederneira"):
		return false
	p.face(dir)
	p._aim_hold = 0.6
	var d := int(round(_f("tiro_de_pederneira", "dano", 45) * p.st.mult_distancia))
	var crit: bool = param("tiro_de_pederneira", "critico", false) == true or randf() < p.st.critico
	if crit:
		d = int(d * p.st.dano_critico)
	var mira := _f("tiro_de_pederneira", "mira", 0.35)
	preparo("capanga_rifle", mao(dir), dir, 58, mira)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = _f("tiro_de_pederneira", "alcance", 520.0)
	t.half_width = 9.0
	t.duration = mira
	t.color = Color(1.0, 0.8, 0.35)
	t.on_fire = func():
		if not _segue():
			return
		p.animar_ataque(0.25)
		efeito("capanga_rifle", mao(dir) + dir * 40.0, dir, 96)
		_bala(dir, d, crit, 99, true, 1500.0, 0.4, "pederneira")
		Events.screen_shake.emit(5.0)
	p.add_child(t)
	return true

## Coronhada: golpe curto que empurra e interrompe quem esta preparando um golpe.
func _coronhada(dir: Vector2) -> bool:
	if not pronta("coronhada"):
		return false
	golpe(dir, 0.2, 0.3)
	var d := int(round(_f("coronhada", "dano", 20) * p.st.mult_corpo))
	var forca: float = _f("coronhada", "empurrao", 520.0) * p.st.empurrao_corpo
	for a in Combat.alvos_cone(arvore(), pos(), dir, 74.0, 0.95, TEAM_ALVO):
		a.take_damage(d, p, false, (a.global_position - pos()).normalized() * forca)
		if a.has_method("interromper"):
			a.interromper()
	var cargas := _i("coronhada", "devolve_cargas", 0)
	if cargas > 0 and not reloading:
		ammo = mini(max_ammo, ammo + cargas)
		municao_mudou.emit()
	efeito("estocada", pos() + dir * 40.0 + Vector2(0, -22), dir, 55)
	Events.screen_shake.emit(3.0)
	return true

# --- Pistoleiro -------------------------------------------------------------------------
## Rajada de Beco: esvazia as garruchas num leque rapido; anda enquanto atira.
func _rajada_de_beco(dir: Vector2) -> bool:
	var id := "rajada_de_beco"
	if _rajada or not p.estado_recarga(id).pronta:
		return false
	# as cargas das pistolas (no As do Gatilho elas podem estar no coldre)
	var municao := ammo if _arma == "pistolas" else int(_tambor.get("pistolas", _max_da("pistolas")))
	if municao <= 0:
		Events.toast.emit("Sem pólvora no tambor")
		return false
	if not pronta(id):
		return false
	if _arma != "pistolas":
		_trocar_arma("pistolas", false)
	reloading = false
	_rajada = true
	golpe(dir, 0.3, 0.6)
	preparo("leque", mao(dir), dir, 58, 0.09)
	_rajada_tiros(dir)
	return true

func _rajada_tiros(dir: Vector2) -> void:
	var id := "rajada_de_beco"
	var ok: bool = await _depois(0.09)
	if not ok:
		_rajada = false
		return
	var n := ammo
	var ab := _f(id, "abertura", 0.3)
	var passo := _f(id, "intervalo", 0.07)
	for i in n:
		if ammo <= 0 or not _segue():
			break
		var lado := -ab + 2.0 * ab * i / float(maxi(1, n - 1))
		var d := dir.rotated(lado)
		ammo -= 1
		golpe(d, 0.12, 0.3)
		_tiro_de_garrucha(d, _f(id, "fracao", 0.7))
		efeito("leque", mao(d) + d * 16.0, d, 40)
		municao_mudou.emit()
		await arvore().create_timer(passo, false).timeout
	_rajada = false
	if not _segue():
		return
	if _sim(id, "recarrega"):
		finish_reload(false)
	elif ammo <= 0:
		start_reload()

## Marca da Brigada: tiro de giz que marca o alvo; o marcado leva mais de todo o dano.
func _marca_da_brigada(dir: Vector2, alvo: Vector2) -> bool:
	var id := "marca_da_brigada"
	if not pronta(id):
		return false
	var a := _alvo_na_mira(alvo, dir, _f(id, "alcance", 450.0))
	var mira: Vector2 = (a.global_position - pos()).normalized() if a != null else dir
	golpe(mira, 0.3, 0.5)
	preparo("estocada", mao(mira), mira, 58, 0.09)
	_marca_tiro(mira)
	return true

func _marca_tiro(dir: Vector2) -> void:
	var id := "marca_da_brigada"
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var c := critico(dano(id))
	var pr := projetil(dir, c[0], "tiro", 1000.0, _f(id, "alcance", 450.0) / 1000.0, 0, c[1], COR_GIZ)
	pr.ao_acertar = func(alvo: Node, _d: int): _marcar(alvo, _f(id, "duracao", 6.0))

func _marcar(alvo: Node, segundos: float) -> void:
	if alvo == null or not is_instance_valid(alvo) or not alvo.alive:
		return
	alvo.aplicar_estado("marcado", segundos, _f("marca_da_brigada", "valor", 0.15), p)
	_marca = weakref(alvo)
	_marca_t = segundos
	_marca_pos = alvo.global_position
	efeito("circulo", alvo.global_position + Vector2(0, -6), Vector2.RIGHT, 56)
	Fx.manter(alvo, "circulo", alvo.global_position + Vector2(0, -4), Vector2.RIGHT, 46, segundos, COR_GIZ)

## Grau 3: se o marcado cai, a marca pula para o inimigo mais perto dele.
func _tick_marca(delta: float) -> void:
	if _marca_t <= 0.0:
		return
	_marca_t -= delta
	var a = _marca.get_ref() if _marca != null else null
	if a != null and is_instance_valid(a) and a.alive:
		_marca_pos = a.global_position
		return
	_marca = null
	if _marca_t > 0.2 and _sim("marca_da_brigada", "pula") and _segue():
		var l := Combat.nearest(arvore(), _marca_pos, TEAM_ALVO, _f("marca_da_brigada", "salto", 300.0), 1)
		if l.size() > 0:
			_marcar(l[0], _marca_t)
			return
	_marca_t = 0.0

# --- As do Gatilho: Duelo ao Sol --------------------------------------------------------
## O tempo desacelera: os inimigos em volta ficam lentos e o mouse marca os alvos. A tecla
## de novo (ou o clique) dispara; o tempo acabando, dispara nos marcados e completa com os
## mais proximos.
func _duelo_ao_sol(dir: Vector2) -> bool:
	var id := "duelo_ao_sol"
	if _duelo_t > 0.0:
		_duelo_disparar(false)
		return true
	if not pronta(id):
		return false
	var dur := _f(id, "duracao", 1.5)
	_duelo_t = dur
	_duelo_passou = 0.0
	_duelo_marcados.clear()
	golpe(dir, 0.3, dur)
	for a in Combat.alvos_circulo(arvore(), pos(), _f(id, "raio", 560.0), TEAM_ALVO):
		a.aplicar_estado("lento", dur, _f(id, "lento", 0.6), p)
	_duelo_fx = Fx.manter(p, "circulo", pos() + Vector2(0, -4), Vector2.RIGHT, 120, dur, METAL)
	Fx.texto(mundo(), _acima(), "Duelo ao Sol", METAL, 14)
	return true

func _tick_duelo(delta: float, inp: PlayerInput) -> void:
	if _duelo_t <= 0.0:
		return
	_duelo_t -= delta
	_duelo_passou += delta
	if not _segue():
		_duelo_t = 0.0
		return
	if inp.aim != Vector2.ZERO:
		for a in Combat.alvos_circulo(arvore(), inp.aim, 40.0, TEAM_ALVO):
			_duelo_marcar(a)
	if _duelo_t <= 0.0:
		_duelo_disparar(true)

func _duelo_marcar(a: Node) -> void:
	if a in _duelo_marcados or _duelo_marcados.size() >= _i("duelo_ao_sol", "alvos", 4):
		return
	_duelo_marcados.append(a)
	Fx.manter(a, "circulo", a.global_position + Vector2(0, -4), Vector2.RIGHT, 44, maxf(0.2, _duelo_t), METAL)
	Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 4), "%d" % _duelo_marcados.size(), METAL, 13)

func _duelo_disparar(completar: bool) -> void:
	var id := "duelo_ao_sol"
	_duelo_t = 0.0
	_dissipar(_duelo_fx)
	_duelo_fx = null
	if not _segue():
		_duelo_marcados.clear()
		return
	var n := _i(id, "alvos", 4)
	var lista: Array = _duelo_marcados.filter(func(a): return is_instance_valid(a) and a.alive)
	if lista.is_empty() or completar:
		for a in Combat.nearest(arvore(), pos(), TEAM_ALVO, _f(id, "raio", 560.0), n + lista.size()):
			if lista.size() < n and not (a in lista):
				lista.append(a)
	_duelo_marcados.clear()
	if lista.is_empty():
		return
	var d := dano(id)
	var certo := _sim(id, "critico")
	for a in lista:
		var para: Vector2 = a.global_position - pos()
		var c := [int(d * float(p.st.dano_critico)), true] if certo else critico(d)
		a.take_damage(c[0], p, c[1], para.normalized() * 160.0)
		_tracador(para)
		efeito("capanga_rifle", a.global_position + Vector2(0, -30), para.normalized(), 52)
	var primeiro: Vector2 = (lista[0].global_position - pos()).normalized()
	golpe(primeiro, 0.3, 0.5)
	efeito("capanga_rifle", mao(primeiro) + primeiro * 40.0, primeiro, 96)
	Events.screen_shake.emit(6.0)

## Risco de bala que nao acerta ninguem (o dano do Duelo ja foi dado).
func _tracador(para: Vector2) -> void:
	var dist := para.length()
	if dist < 10.0:
		return
	var pr := projetil(para / dist, 0, "pederneira", 1800.0, dist / 1800.0, 0, false, METAL)
	pr.collision_mask = 0

# --- Volante ---------------------------------------------------------------------------
## Cerco: fecha uma area no ponto do mouse; dentro, lentidao, dano recebido maior e tiros
## de supressao. Grau 3: quem sai do cerco fica preso.
func _cerco(alvo: Vector2) -> bool:
	var id := "cerco"
	if not pronta(id):
		return false
	var centro := no_alcance(alvo, _f(id, "alcance", 320.0))
	var dir := (centro - pos()).normalized() if centro.distance_to(pos()) > 4.0 else Vector2.RIGHT.rotated(p.facing * PI / 4.0)
	golpe(dir, 0.3, 0.4)
	preparo("leque", mao(dir), dir, 58, 0.09)
	var raio := _f(id, "raio", 130.0)
	aviso("circle", centro, 0.4, func(): _cerco_fecha(centro, raio), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, Color(0.95, 0.75, 0.45))
	return true

func _cerco_fecha(centro: Vector2, raio: float) -> void:
	var id := "cerco"
	if not _segue():
		return
	ferir(Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO), dano(id), centro, 0.0)
	efeito("circulo", centro + Vector2(0, -8), Vector2.RIGHT, raio * 2.0)
	Events.screen_shake.emit(4.0)
	var z := ZONA.new()
	z.estilo = "cerco"
	z.raio = raio
	z.duracao = _f(id, "duracao", 6.0)
	z.intervalo = 0.5
	z.cor = cor()
	var lento := _f(id, "lento", 0.3)
	var vulneravel := _f(id, "vulneravel", 0.1)
	var supressao := int(round(_f(id, "supressao", 8.0) * mult(id) * z.intervalo))
	z.ao_tique = func(lista: Array):
		if not _segue():
			return
		for a in lista:
			a.aplicar_estado("lento", 0.7, lento, p)
			a.aplicar_estado("vulneravel", 0.7, vulneravel, p)
		ferir(lista, supressao, centro, 0.0, false)
	var prende := _f(id, "prende", 0.0)
	if prende > 0.0:
		var dentro := {}
		z.ao_quadro = func(_delta: float):
			for a in Combat.actors_of(z.get_tree(), TEAM_ALVO):
				if Combat.iso_dist(a.global_position, centro) <= raio + a.hit_radius:
					dentro[a] = true
				elif dentro.get(a, false):
					dentro[a] = false  # so prende uma vez por cerco
					a.aplicar_estado("preso", prende, 0.0, p)
					Fx.tecnica(z.get_parent(), "guarda", a.global_position + Vector2(0, -28), Vector2.RIGHT, 50.0, cor())
	if not _guardar_zona(z, id):
		return
	mundo().add_child(z)
	z.global_position = centro

## Rede de Volante: a rede prende o primeiro inimigo atingido (grau 3: e quem esta perto).
func _rede_de_volante(dir: Vector2) -> bool:
	var id := "rede_de_volante"
	if not pronta(id):
		return false
	golpe(dir, 0.3, 0.4)
	preparo("guarda", mao(dir), dir, 58, 0.09)
	_rede_solta(dir)
	return true

func _rede_solta(dir: Vector2) -> void:
	var id := "rede_de_volante"
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var vel := _f(id, "velocidade", 620.0)
	var pr := projetil(dir, 0, "tiro", vel, _f(id, "alcance", 460.0) / vel, 0, false, Color(0.92, 0.86, 0.7))
	pr.escala = 1.8
	pr.knock = 0.0
	pr.ao_acertar = func(alvo: Node, _d: int): _rede_prende(alvo)

func _rede_prende(alvo: Node) -> void:
	var id := "rede_de_volante"
	if alvo == null or not is_instance_valid(alvo) or not alvo.alive:
		return
	var t := _f(id, "prende", 1.5)
	var presos: Array = [alvo]
	var raio := _f(id, "raio", 0.0)
	if raio > 0.0 and alvo.is_inside_tree():
		for a in Combat.alvos_circulo(alvo.get_tree(), alvo.global_position, raio, TEAM_ALVO):
			if not (a in presos):
				presos.append(a)
	for a in presos:
		a.aplicar_estado("preso", t, 0.0, p)
		if a.has_method("interromper"):
			a.interromper()
	Fx.tecnica(alvo.get_parent(), "guarda", alvo.global_position + Vector2(0, -30), Vector2.RIGHT, maxf(64.0, raio * 2.0), cor())

# --- Bacamarteiro ---------------------------------------------------------------------
## Estouro de Bacamarte: cone largo de chumbo que derruba e afasta; o coice empurra o
## atirador para tras. Grau 3: deixa polvora acesa no chao.
func _estouro_de_bacamarte(dir: Vector2) -> bool:
	if not pronta("estouro_de_bacamarte"):
		return false
	golpe(dir, 0.35, 0.5)
	preparo("leque", mao(dir), dir, 58, 0.09)
	_estouro_contato(dir)
	return true

func _estouro_contato(dir: Vector2) -> void:
	var id := "estouro_de_bacamarte"
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var cone := _cone()
	var alcance := _f(id, "alcance", 170.0) * cone
	var meio := minf(1.25, _f(id, "meio_angulo", 0.75) * cone)
	efeito("leque", pos() + dir * 72.0 + Vector2(0, -26), dir, 150.0 * cone)
	efeito("repulsao", pos() + dir * 30.0 + Vector2(0, -24), dir, 70)
	var n := _i(id, "chumbos", 11) + _chumbos_extra()
	var d := dano(id)
	for i in n:
		var a := -meio * 0.9 + 1.8 * meio * i / float(maxi(1, n - 1))
		var c := critico(d)
		_bala(dir.rotated(a + randf_range(-0.04, 0.04)), c[0], c[1], 1, false, 820.0, alcance / 820.0)
	# o coice do bacamarte empurra o proprio atirador
	var origem := pos()
	p.knockback -= dir * _f(id, "coice", 300.0)
	Events.screen_shake.emit(6.0)
	var polvora := _f(id, "polvora", 0.0)
	if polvora > 0.0:
		_polvora_acesa(origem + dir * alcance * 0.55, alcance * 0.42, polvora, _f(id, "queima", 12.0) * mult(id), "polvora", id)
	# derruba e empurra quando os chumbos chegam (antes, o empurrao tirava o alvo da frente)
	var chegou: bool = await _depois(0.15)
	if not chegou:
		return
	var derruba := _f(id, "derruba", 0.5)
	var forca := _f(id, "empurrao", 420.0)
	for a in Combat.alvos_cone(arvore(), origem, dir, alcance, meio, TEAM_ALVO):
		a.aplicar_estado("derrubado", derruba, 0.0, p)
		a.knockback += Combat.empurrao(origem, a, forca)

## Chao em chamas que queima quem pisa (polvora acesa do Estouro, brasa da Salva).
func _polvora_acesa(centro: Vector2, raio: float, segundos: float, dps: float, estilo := "polvora", id := "estouro_de_bacamarte") -> void:
	var z := ZONA.new()
	z.estilo = estilo
	z.raio = raio
	z.duracao = segundos
	z.intervalo = 0.5
	z.ao_tique = func(lista: Array):
		if not _segue():
			return
		for a in lista:
			a.aplicar_estado("queimando", 1.0, dps, p)
	if not _guardar_zona(z, id):
		return
	mundo().add_child(z)
	z.global_position = centro

## Coice (variante do Espaco): tiro em cone para tras e o coice lanca o atirador a frente.
func _coice(dir: Vector2) -> bool:
	var id := "coice"
	if not p.pode_andar() or not pronta(id):
		return false
	_desarmar_canhao()
	var origem := pos()
	var atras := -dir.normalized()
	var alcance := _f(id, "alcance", 110.0) * _cone()
	var alvos := Combat.alvos_cone(arvore(), origem, atras, alcance, minf(1.2, _f(id, "meio_angulo", 0.6) * _cone()), TEAM_ALVO)
	ferir(alvos, dano(id), origem, _f(id, "empurrao", 360.0))
	var derruba := _f(id, "derruba", 0.0)
	if derruba > 0.0:
		for a in alvos:
			a.aplicar_estado("derrubado", derruba, 0.0, p)
	efeito("leque", origem + atras * 56.0 + Vector2(0, -26), atras, 110.0 * _cone())
	efeito("rolamento", origem + Vector2(0, -12), dir, 80)
	p._dash(dir, _f(id, "velocidade", 600.0), _f(id, "duracao", 0.24))
	Events.screen_shake.emit(4.0)
	return true

## Polvora de Festa: fogos de Sao Joao no ponto do mouse; estouram em area, queimam,
## deixam lento (grau 2) e espantam (grau 3).
func _polvora_de_festa(alvo: Vector2) -> bool:
	var id := "polvora_de_festa"
	if not pronta(id):
		return false
	var onde := no_alcance(alvo, _f(id, "alcance", 320.0))
	var dir := (onde - pos()).normalized() if onde.distance_to(pos()) > 4.0 else Vector2.RIGHT.rotated(p.facing * PI / 4.0)
	golpe(dir, 0.3, 0.35)
	preparo("ignicao", mao(dir), dir, 58, 0.09)
	var raio := _f(id, "raio", 95.0)
	aviso("circle", onde, _f(id, "atraso", 0.45), func(): _festa_estoura(onde, raio), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, Color(1.0, 0.6, 0.3))
	return true

func _festa_estoura(onde: Vector2, raio: float) -> void:
	var id := "polvora_de_festa"
	if not _segue():
		return
	var alvos := Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO)
	ferir(alvos, dano(id), onde, 140.0)
	var queima := _f(id, "queima", 14.0) * mult(id)
	var lento := _f(id, "lento", 0.0)
	var fuga := _f(id, "fuga", 0.0)
	for a in alvos:
		a.aplicar_estado("queimando", _f(id, "queima_duracao", 3.0), queima, p)
		if lento > 0.0:
			a.aplicar_estado("lento", 2.0, lento, p)
		if fuga > 0.0:
			_espantar(a, onde, fuga)
	efeito("ignicao", onde + Vector2(0, -24), Vector2.UP, raio * 1.4)
	Events.screen_shake.emit(5.0)
	_estalos(onde, raio)

## Estalos dos fogos (so desenho): pequenos estouros espalhados pela area.
func _estalos(onde: Vector2, raio: float) -> void:
	for i in 5:
		var ok: bool = await _depois(0.08)
		if not ok:
			return
		efeito("repulsao", _ponto_na_elipse(onde, raio * 0.85) + Vector2(0, -16), Vector2.RIGHT.rotated(randf() * TAU), 38)

## Os inimigos fogem do estouro: perdem o golpe que preparavam e correm para longe.
func _espantar(a: Node, de: Vector2, segundos: float) -> void:
	if a.has_method("interromper"):
		a.interromper()
	var forca := 110.0 * (0.5 if a.resiste_controle else 1.0)
	var t := 0.0
	while t < segundos:
		if not is_instance_valid(a) or not a.alive or not a.is_inside_tree():
			return
		a.knockback += Combat.empurrao(de, a, forca)
		await a.get_tree().create_timer(0.1, false).timeout
		t += 0.1

# --- Artilheiro ---------------------------------------------------------------------------
## Salva de Sao Joao: barragem de explosoes numa area grande (metade cai nos inimigos).
## Grau 3: as explosoes queimam e o chao fica em brasa.
func _salva_de_sao_joao(alvo: Vector2) -> bool:
	var id := "salva_de_sao_joao"
	if not pronta(id):
		return false
	var centro := no_alcance(alvo, _f(id, "alcance", 380.0))
	var dir := (centro - pos()).normalized() if centro.distance_to(pos()) > 4.0 else Vector2.RIGHT.rotated(p.facing * PI / 4.0)
	golpe(dir, 0.35, 0.5)
	preparo("cartucho", mao(dir), dir, 58, 0.09)
	_salva_barragem(centro)
	return true

func _salva_barragem(centro: Vector2) -> void:
	var id := "salva_de_sao_joao"
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var area := _f(id, "area", 170.0)
	var raio := _f(id, "raio", 55.0)
	var d := dano(id)
	var brasa := _f(id, "brasa", 0.0)
	var queima := _f(id, "queima", 0.0) * mult(id)
	var alvos := Combat.alvos_circulo(arvore(), centro, area, TEAM_ALVO)
	for i in _i(id, "explosoes", 8):
		if not _segue() or grau(id) <= 0:
			return
		var ponto := _ponto_na_elipse(centro, area)
		if i % 2 == 0 and not alvos.is_empty():
			var a = alvos[(i / 2) % alvos.size()]
			if is_instance_valid(a) and a.alive:
				ponto = a.global_position + Vector2(randf_range(-14, 14), randf_range(-7, 7))
		_granada(ponto, raio, d, _f(id, "aviso", 0.4), queima)
		await arvore().create_timer(_f(id, "intervalo", 0.14), false).timeout
	if brasa > 0.0 and _segue():
		_polvora_acesa(centro, area, brasa, queima, "brasa", id)

func _granada(ponto: Vector2, raio: float, d: int, atraso: float, queima: float) -> void:
	var explodir := func():
		if not _segue() or grau("salva_de_sao_joao") <= 0:
			return
		var atingidos := Combat.alvos_circulo(arvore(), ponto, raio, TEAM_ALVO)
		ferir(atingidos, d, ponto, 160.0)
		if queima > 0.0:
			for a in atingidos:
				a.aplicar_estado("queimando", 2.0, queima, p)
		efeito("cartucho", ponto + Vector2(0, -22), Vector2.RIGHT, raio * 1.6)
		Events.screen_shake.emit(3.0)
	aviso("circle", ponto, atraso, explodir, raio, Vector2.RIGHT, 200.0, 12.0, 0.6, Color(1.0, 0.7, 0.35))

## Canhao de Lume: parado, o canhao arma sozinho; andar ou esquivar recolhe.
func _tick_canhao(delta: float, inp: PlayerInput) -> void:
	if grau("canhao_de_lume") <= 0 or _armadura_t > 0.0:
		_canhao = false
		_parado_t = 0.0
		return
	if _recolher_t > 0.0:
		_recolher_t -= delta
		return
	var quer_andar := inp.move != Vector2.ZERO or inp.move_target != null
	if _canhao:
		if quer_andar:
			_canhao = false
			_recolher_t = _f("canhao_de_lume", "recolher", 0.25)
			_parado_t = 0.0
		return
	if quer_andar or p.dashing() or not p.pode_agir():
		_parado_t = 0.0
		return
	_parado_t += delta
	if _parado_t >= _f("canhao_de_lume", "armar", 0.7):
		_canhao = true
		var dir := Vector2.RIGHT.rotated(p.facing * PI / 4.0)
		preparo("cartucho", mao(dir), dir, 58, 0.3)
		Fx.texto(mundo(), _acima(), "Canhão armado", COR_LUME, 12)

func _desarmar_canhao() -> void:
	_canhao = false
	_recolher_t = 0.0
	_parado_t = 0.0

func _bala_de_canhao(dir: Vector2) -> void:
	var id := "canhao_de_lume"
	_fire_cd = _f(id, "intervalo", 0.85) / float(p.st.cadencia)
	ammo -= 1
	golpe(dir, 0.3, 0.6)
	var d := dano(id)
	if empowered > 0:
		empowered -= 1
		d = int(d * p.st.reforco_mult)
	var raio := _f(id, "raio", 75.0)
	var vel := _f(id, "velocidade", 520.0)
	var pr := projetil(dir, 0, "lume", vel, _f(id, "alcance", 420.0) / vel, 0, false, COR_LUME)
	pr.escala = 2.0
	pr.knock = 0.0
	pr.ao_terminar = func(onde: Vector2): _canhao_explode(onde, raio, d)
	efeito("cartucho", mao(dir) + dir * 20.0, dir, 64)
	p.knockback -= dir * 90.0
	Events.screen_shake.emit(3.0)

func _canhao_explode(onde: Vector2, raio: float, d: int) -> void:
	if not _segue():
		return
	ferir(Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO), d, onde, 200.0)
	efeito("cartucho", onde + Vector2(0, -26), Vector2.RIGHT, raio * 1.72)
	Events.screen_shake.emit(4.0)

# --- Maquinista ---------------------------------------------------------------------------
## Automato de Guerra: veste a armadura a vapor (escudo, menos dano, firme). O clique vira
## murro a vapor; R ou a tecla de novo saem antes. Grau 3: explode ao sair.
func _automato_de_guerra(dir: Vector2) -> bool:
	var id := "automato_de_guerra"
	if _armadura_t > 0.0:
		_sair_da_armadura(true)
		return true
	if not pronta(id):
		return false
	_rajada = false
	reloading = false
	var dur := _f(id, "duracao", 8.0)
	_armadura_t = dur
	var a := ARMADURA.new()
	a.dono = p
	a.atlas = "automato_de_lume" if AnimeSprite.existe("automato_de_lume") else ""
	a.sprite_sheet = "automato_lume"
	a.duracao = dur + 1.0
	a.max_hp = 9999
	a.team = p.team
	a.display_name = "Autômato de Guerra"
	a.tinta = Color(1.0, 0.86, 0.62)
	a.sprite_scale = 0.92
	mundo().add_child(a)
	a.global_position = pos() + Vector2(0, 1)
	a.face(dir)
	_armadura = weakref(a)
	p.modulate.a = 0.0
	p.aplicar_estado("escudo", dur, float(dano(id, "escudo")), p)
	p.aplicar_estado("protegido", dur, _f(id, "protegido", 0.3), p)
	p.aplicar_estado("firme", dur, 0.0, p)
	efeito("automato_lume", pos() + dir * 30.0 + Vector2(0, -40), dir, 120)
	efeito("repulsao", pos() + Vector2(0, -34), dir, 96)
	Fx.texto(mundo(), _acima() + Vector2(0, -20), "Autômato de Guerra", METAL, 13)
	Events.screen_shake.emit(5.0)
	return true

func _tick_armadura(delta: float, inp: PlayerInput) -> void:
	_armadura_t -= delta
	# a armadura sumiu sem o kit mandar (troca de mapa, o jogador caiu e levantou):
	# desfaz o estado, senao o jogador fica invisivel e com o murro ate o tempo acabar
	var a = _armadura.get_ref() if _armadura != null else null
	if not _segue() or a == null or not is_instance_valid(a) or not a.alive:
		_sair_da_armadura(false)
		return
	if inp.just("recarregar") or _armadura_t <= 0.0:
		_sair_da_armadura(true)

## Sai da armadura (com efeitos e, no grau 3, a explosao) ou so a desfaz (`com_efeito` falso).
func _sair_da_armadura(com_efeito: bool) -> void:
	var id := "automato_de_guerra"
	var estava := _armadura_t > 0.0 or _armadura != null
	_armadura_t = 0.0
	var a = _armadura.get_ref() if _armadura != null else null
	if a != null and is_instance_valid(a) and a.alive:
		a._sumir()
	_armadura = null
	if not estava or not is_instance_valid(p):
		return
	p.modulate.a = 1.0
	for e in ["escudo", "protegido", "firme"]:
		if p.fonte_estado(e) == p:
			p.remover_estado(e)
	if not com_efeito or not _segue():
		return
	var dir := Vector2.RIGHT.rotated(p.facing * PI / 4.0)
	efeito("automato_lume", pos() + dir * 24.0 + Vector2(0, -36), dir, 100)
	if _f(id, "explosao", 0.0) > 0.0:
		var raio := _f(id, "raio", 130.0)
		ferir(Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO), dano(id, "explosao"), pos(), 320.0)
		efeito("cartucho", pos() + Vector2(0, -33), Vector2.RIGHT, raio * 1.72)
		Events.screen_shake.emit(8.0)

## Murro a vapor (o clique dentro da armadura).
func _murro(dir: Vector2) -> void:
	var id := "automato_de_guerra"
	if _murro_cd > 0.0:
		return
	_murro_cd = _f(id, "intervalo", 0.5) / float(p.st.cadencia)
	golpe(dir, 0.25, 0.4)
	var a = _armadura.get_ref() if _armadura != null else null
	if a != null and is_instance_valid(a):
		a.face(dir)
		a.animar_ataque(0.25)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 95.0), 0.85, TEAM_ALVO)
	ferir(alvos, dano(id, "murro"), pos(), _f(id, "empurrao", 300.0))
	efeito("automato_lume", pos() + dir * 46.0 + Vector2(0, -32), dir, 96)
	if not alvos.is_empty():
		Events.screen_shake.emit(3.0)

## Carcara de Lata: solta o carcara mecanico no alvo mais perto do mouse.
func _carcara_de_lata(dir: Vector2, alvo: Vector2) -> bool:
	var id := "carcara_de_lata"
	if not pronta(id):
		return false
	_dispensar_carcara()
	var c := CARCARA.new()
	c.dono = p
	c.sprite_sheet = "fauna/carcara"
	c.atlas = ""
	c.duracao = _f(id, "duracao", 10.0)
	c.max_hp = 90
	c.team = p.team
	c.display_name = "Carcará de Lata"
	c.estilo = ""
	c.alcance = 48.0
	c.efeito_golpe = "estocada"
	c.empurrao = 40.0
	c.tinta = Color(0.8, 0.86, 0.92)
	c.dano = dano(id)
	c.intervalo = _f(id, "intervalo", 1.0)
	c.marcas = _i(id, "marcas", 1)
	c.valor_marca = _f(id, "marca", 0.15)
	c.visao = 380.0
	c.distancia_dono = 50.0
	c.alvo_fixo = _alvo_na_mira(alvo, dir, 520.0)
	if _f(id, "explosao", 0.0) > 0.0:
		var d := dano(id, "explosao")
		var raio := _f(id, "raio", 90.0)
		c.ao_fim = func(onde: Vector2): _carcara_explode(onde, raio, d)
	mundo().add_child(c)
	c.global_position = pos() + dir * 18.0 + Vector2(0, -4)
	c.speed = 260.0
	_carcara = weakref(c)
	golpe(dir, 0.25, 0.3)
	efeito("repulsao", mao(dir), dir, 50)
	return true

func _carcara_explode(onde: Vector2, raio: float, d: int) -> void:
	if not _segue():
		return
	ferir(Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO), d, onde, 240.0)
	efeito("cartucho", onde + Vector2(0, -40), Vector2.RIGHT, raio * 1.72)
	Events.screen_shake.emit(5.0)

func _dispensar_carcara() -> void:
	var c = _carcara.get_ref() if _carcara != null else null
	_carcara = null
	if c != null and is_instance_valid(c) and c.alive:
		c.ao_fim = Callable()
		c._sumir()

# --- Vertentes: talentos com codigo proprio --------------------------------------------
## Recarga perfeita com os talentos das vertentes: Na Hora Certa (Gatilho Ligeiro) deixa os
## proximos tiros criticos, como o Sangue Frio; Bafo de Polvora (Chumbo Grosso) estoura em volta.
func _perfeita_dos_talentos() -> void:
	if not _segue():
		return
	if grau("na_hora_certa") > 0:
		_frio = maxi(_frio, _i("na_hora_certa", "tiros", 2))
		Fx.texto(mundo(), _acima() + Vector2(0, -12), "Na hora certa", COR_FRIO, 12)
	if grau("bafo_de_polvora") > 0:
		_bafo_de_polvora()

## Bafo de Polvora: a fumaca presa no cano estoura em volta do atirador (dano, empurrao, lento).
func _bafo_de_polvora() -> void:
	var id := "bafo_de_polvora"
	var raio := _f(id, "raio", 100.0)
	var alvos := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO)
	ferir(alvos, dano(id), pos(), _f(id, "empurrao", 320.0))
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("lento", _f(id, "lento_t", 2.0), _f(id, "lento", 0.3), p)
	efeito("repulsao", pos() + Vector2(0, -22), Vector2.RIGHT.rotated(p.facing * PI / 4.0), raio * 1.4)
	Events.screen_shake.emit(4.0)

## Rastro de Polvora: o chao em volta da explosao do Cartucho de Lume fica em chamas.
func _rastro_de_polvora(onde: Vector2, raio: float) -> void:
	var id := "rastro_de_polvora"
	_polvora_acesa(onde, raio * 0.75, _f(id, "duracao", 2.0), _f(id, "queima", 10.0) * mult("cartucho_de_lume"), "polvora", id)

# --- Supremas (nivel 20, tecla Z) --------------------------------------------------------
## Gatilho Ligeiro - Rua Varrida: um aviso marca o alcance e as duas garruchas giram. Um tiro
## a cada `intervalo`, revezando entre os `alvos` inimigos mais perto (sem ninguem, em leque
## para a frente), sem gastar Polvora; o atirador anda devagar e fica firme. No fim, o Tiro
## de Misericordia: mira em linha e bala sempre critica no inimigo com menos vida.
func _rua_varrida(dir: Vector2) -> bool:
	var id := "rua_varrida"
	if _varrida_t > 0.0 or not pronta(id):
		return false
	var prep := _f(id, "preparo", 0.3)
	var raio := _f(id, "raio", 420.0)
	_varrida_total = prep + _i(id, "tiros", 20) * _f(id, "intervalo", 0.11) + _f(id, "mira", 0.3) + 0.2
	_varrida_t = _varrida_total
	_varrida_vez += 1
	golpe(dir, 0.35, _varrida_total)
	p.aplicar_estado("firme", _varrida_total, 0.0, p)
	preparo("leque", mao(dir), dir, 64, prep)
	aviso("circle", pos(), prep, func(): pass, raio, Vector2.RIGHT, 200.0, 12.0, 0.6, METAL)
	Fx.texto(mundo(), _acima(), "Rua Varrida", METAL, 14)
	Events.screen_shake.emit(3.0)
	_varrida_rodar(dir, _varrida_vez)
	return true

func _varrida_rodar(dir: Vector2, vez: int) -> void:
	var id := "rua_varrida"
	var ok: bool = await _depois(_f(id, "preparo", 0.3))
	if not ok or vez != _varrida_vez:
		return
	var raio := _f(id, "raio", 420.0)
	var n := maxi(1, _i(id, "alvos", 3))
	var passo := _f(id, "intervalo", 0.11)
	var atravessa := _i(id, "atravessa", 1)
	var frente := dir
	for i in _i(id, "tiros", 20):
		if not _segue() or vez != _varrida_vez:
			return
		var mira := frente.rotated(randf_range(-0.45, 0.45))
		var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, raio, n)
		if not perto.is_empty():
			mira = (perto[i % perto.size()].global_position - pos()).normalized()
			frente = mira
		var c := critico(dano(id))
		golpe(mira, 0.1, 0.3)
		var pr := _bala(mira.rotated(randf_range(-0.03, 0.03)), c[0], c[1], atravessa, true, 1000.0, raio / 1000.0 + 0.05)
		pr.position += mira.orthogonal() * 6.0 * _mao  # uma garrucha em cada mao
		_mao = -_mao
		if i % 3 == 0:
			efeito("leque", mao(mira) + mira * 14.0, mira, 40)
			Events.screen_shake.emit(1.5)
		await arvore().create_timer(passo, false).timeout
	if _segue() and vez == _varrida_vez:
		_misericordia(frente, vez)

## O Tiro de Misericordia: mira em linha ate o inimigo com menos vida (fracao) no alcance.
func _misericordia(frente: Vector2, vez: int) -> void:
	var id := "rua_varrida"
	var raio := _f(id, "raio", 420.0)
	var alvo: Node = null
	var menor := INF
	for a in Combat.nearest(arvore(), pos(), TEAM_ALVO, raio, 99):
		var frac := float(a.hp) / maxf(1.0, float(a.max_hp))
		if frac < menor:
			menor = frac
			alvo = a
	var mira := frente
	var dist := raio
	if alvo != null:
		mira = (alvo.global_position - pos()).normalized()
		dist = pos().distance_to(alvo.global_position)
	var espera := _f(id, "mira", 0.3)
	golpe(mira, 0.3, espera + 0.3)
	preparo("capanga_rifle", mao(mira), mira, 58, espera)
	var ref: WeakRef = weakref(alvo) if alvo != null else null
	aviso("line", pos(), espera, func(): _misericordia_dispara(mira, ref, vez), 60.0, mira, dist + 24.0, 9.0, 0.6, Color(1.0, 0.8, 0.35))

func _misericordia_dispara(mira: Vector2, ref: WeakRef, vez: int) -> void:
	var id := "rua_varrida"
	if not _segue() or vez != _varrida_vez:
		return
	_varrida_t = 0.0
	var d := int(round(dano(id, "final") * float(p.st.dano_critico)))
	var a = ref.get_ref() if ref != null else null
	p.face(mira)
	p.animar_ataque(0.3)
	efeito("capanga_rifle", mao(mira) + mira * 40.0, mira, 110)
	if a != null and is_instance_valid(a) and a.alive:
		var para: Vector2 = a.global_position - pos()
		a.take_damage(d, p, true, para.normalized() * 260.0)
		_tracador(para)
		efeito("estocada", a.global_position + Vector2(0, -30), para.normalized(), 72)
	else:
		_bala(mira, d, true, 99, true, 1500.0, 0.4, "pederneira")
	Events.screen_shake.emit(9.0)
	p.aplicar_estado("apressado", _f(id, "apressado_t", 2.0), _f(id, "apressado", 0.25), p)
	Fx.texto(mundo(), _acima(), "Misericórdia", METAL, 13)

## Chumbo Grosso - Fogo na Pedreira: crava uma fileira de cargas de pedreira do pe do
## atirador ate o ponto do mouse (entre `minimo` e `alcance`) e grita "Fogo!". O pavio corre:
## cada carga avisa no chao e estoura em sequencia; a ultima, a carga-mestra, cai no ponto
## do mouse, e maior, derruba, joga longe e deixa o chao em brasa.
func _fogo_na_pedreira(aim_dir: Vector2, alvo: Vector2) -> bool:
	var id := "fogo_na_pedreira"
	if not pronta(id):
		return false
	var n := maxi(2, _i(id, "explosivos", 5))   # "cargas" e a chave dos usos guardados (Player._cd)
	var origem := pos()
	var dir := (alvo - origem).normalized() if alvo.distance_to(origem) > 4.0 else aim_dir
	var de := _f(id, "inicio", 60.0)
	var ate := clampf(alvo.distance_to(origem), _f(id, "minimo", 160.0), _f(id, "alcance", 380.0))
	var pavio := _f(id, "pavio", 0.9)
	var passo := _f(id, "intervalo", 0.14)
	golpe(dir, 0.4, 0.6)
	preparo("cartucho", mao(dir), dir, 64, 0.2)
	efeito("repulsao", origem + dir * 20.0 + Vector2(0, -12), dir, 60)
	Fx.texto(mundo(), _acima(), "Fogo!", Color(1.0, 0.7, 0.35), 16)
	Events.screen_shake.emit(3.0)
	for i in n:
		var ponto := origem + dir * lerpf(de, ate, float(i) / float(n - 1))
		var mestra := i == n - 1
		var raio := _f(id, "raio_mestra", 150.0) if mestra else _f(id, "raio", 80.0)
		var espera := pavio + passo * i
		var t := aviso("circle", ponto, espera, func(): _carga_estoura(ponto, raio, mestra), raio, Vector2.RIGHT, 200.0, 12.0, 0.6, Color(1.0, 0.62, 0.3))
		Fx.preparar(t, "cartucho", ponto, Vector2.RIGHT, raio * 0.55, espera, cor())
	return true

func _carga_estoura(ponto: Vector2, raio: float, mestra: bool) -> void:
	var id := "fogo_na_pedreira"
	if not _segue() or grau(id) <= 0:
		return
	var alvos := Combat.alvos_circulo(arvore(), ponto, raio, TEAM_ALVO)
	if not mestra:
		ferir(alvos, dano(id), ponto, _f(id, "empurrao_carga", 80.0))
		efeito("cartucho", ponto + Vector2(0, -28), Vector2.RIGHT, raio * 1.8)
		Events.screen_shake.emit(5.0)
		return
	ferir(alvos, dano(id, "dano_mestra"), ponto, _f(id, "empurrao", 420.0))
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("derrubado", _f(id, "derruba", 1.2), 0.0, p)
	efeito("cartucho", ponto + Vector2(0, -44), Vector2.RIGHT, raio * 1.9)
	efeito("repulsao", ponto + Vector2(0, -20), Vector2.RIGHT, raio * 1.1)
	_estalos(ponto, raio)
	Events.screen_shake.emit(12.0)
	_polvora_acesa(ponto, raio, _f(id, "brasa", 4.0), _f(id, "queima", 16.0) * mult(id), "brasa", id)

# --- teste dos kits -------------------------------------------------------------------
## Habilidades que pedem mais que um toque: a armadura (murros e saida) e o Duelo (marcar).
func teste_habilidade(id: String, alvo: Vector2) -> bool:
	var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, 400.0, 1)
	var dir := (alvo - pos()).normalized()
	if not perto.is_empty():
		dir = (perto[0].global_position - pos()).normalized()
	match id:
		"automato_de_guerra":
			if not p.usar_habilidade(id, dir, dir, alvo):
				return false
			_teste_murros(dir)
			return true
		"duelo_ao_sol":
			if not p.usar_habilidade(id, dir, dir, alvo):
				return false
			for a in Combat.nearest(arvore(), alvo, TEAM_ALVO, 400.0, 6):
				_duelo_marcar(a)
			_teste_duelo()
			return true
		"rajada_de_beco":
			if ammo <= 0:
				finish_reload(false)
			return p.usar_habilidade(id, dir, dir, alvo)
	return false

## Dois murros (no ritmo do murro) e a saida, com poucas esperas encadeadas: com quadros
## lentos cada espera passa um pouco do tempo, e a saida tem de cair dentro da medida.
func _teste_murros(dir: Vector2) -> void:
	var ok: bool = await _depois(0.1)
	if not ok:
		return
	_murro(dir)
	ok = await _depois(_f("automato_de_guerra", "intervalo", 0.5) / float(p.st.cadencia) + 0.05)
	if not ok:
		return
	_murro(dir)
	ok = await _depois(0.2)
	if ok and _armadura_t > 0.0:
		_sair_da_armadura(true)

func _teste_duelo() -> void:
	var ok: bool = await _depois(0.6)
	if ok and _duelo_t > 0.0:
		_duelo_disparar(false)

# --- HUD e ficha ---------------------------------------------------------------------
## Cartuchos da garrucha no painel de estado (dourados com tiros reforcados). O rotulo diz
## o estado do momento: armadura, Sangue Frio, reforco, arma do As ou "Polvora".
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	for i in max_ammo:
		var x := r.position.x + i * 11.0
		var cor_c := METAL if i < ammo and not reloading else Color("#52615a")
		c.draw_rect(Rect2(x, r.position.y, 5, 11), cor_c)
		c.draw_rect(Rect2(x - 1, r.position.y + 12, 7, 2), cor_c)
	var rotulo := "Pólvora"
	var cor_r := Color("#a8c6b9")
	if _armadura_t > 0.0:
		rotulo = "Armadura"
		cor_r = METAL
	elif _frio > 0:
		rotulo = "Frio ×%d" % _frio
		cor_r = COR_FRIO
	elif empowered > 0:
		rotulo = "Reforçada"
		cor_r = METAL
	elif _canhao:
		rotulo = "Canhão"
		cor_r = COR_LUME
	elif grau("troca_de_armas") > 0:
		rotulo = NOMES_ARMAS.get(_arma, "")
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(maxf(72.0, max_ammo * 11.0 + 6.0), 12), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, cor_r)

## Faixa acima dos atalhos: a recarga (zona perfeita e marcador) ou, nas especializacoes,
## o tempo da armadura, do Duelo, a troca de arma segurando R e o canhao armando.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	if reloading:
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position + Vector2(r.size.x * perfect_from, 0), Vector2(r.size.x * (perfect_to - perfect_from), r.size.y)), METAL)
		c.draw_rect(Rect2(r.position.x + r.size.x * reload_progress() - 2, r.position.y - 3, 4, r.size.y + 6), Color.WHITE)
		return true
	if _armadura_t > 0.0:
		_faixa(c, r, _armadura_t / maxf(0.1, _f("automato_de_guerra", "duracao", 8.0)), METAL)
		return true
	if _duelo_t > 0.0:
		_faixa(c, r, _duelo_t / maxf(0.1, _f("duelo_ao_sol", "duracao", 1.5)), METAL)
		var n := _i("duelo_ao_sol", "alvos", 4)
		for i in n:
			var x := r.position.x + r.size.x * (i + 0.5) / n
			c.draw_circle(Vector2(x, r.position.y - 6), 3.0, METAL if i < _duelo_marcados.size() else Color("#52615a"))
		return true
	if _varrida_t > 0.0:
		_faixa(c, r, _varrida_t / maxf(0.1, _varrida_total), METAL)
		return true
	if _troca_t >= 0.0:
		_faixa(c, r, _troca_t / maxf(0.05, _f("troca_de_armas", "segurar", 0.22)), METAL)
		return true
	if grau("canhao_de_lume") > 0:
		if _canhao:
			_faixa(c, r, 1.0, COR_LUME)
			return true
		if _recolher_t > 0.0:
			_faixa(c, r, _recolher_t / maxf(0.05, _f("canhao_de_lume", "recolher", 0.25)), Color(COR_LUME, 0.5))
			return true
		if _parado_t > 0.1:
			_faixa(c, r, _parado_t / maxf(0.1, _f("canhao_de_lume", "armar", 0.7)), Color(COR_LUME, 0.6))
			return true
	return false

func _faixa(c: CanvasItem, r: Rect2, fracao: float, cor_faixa: Color) -> void:
	c.draw_rect(r.grow(1.0), Color("#927c58"))
	c.draw_rect(r, Color("#0e2227"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(fracao, 0.0, 1.0), r.size.y)), cor_faixa)

func legenda_mecanica() -> String:
	if reloading:
		return "R   Recarga perfeita"
	if _armadura_t > 0.0:
		return "R   Sair da armadura"
	if _duelo_t > 0.0:
		return "Duelo ao Sol: mouse marca (%d/%d), clique dispara" % [_duelo_marcados.size(), _i("duelo_ao_sol", "alvos", 4)]
	if _varrida_t > 0.0:
		return "Rua Varrida"
	if _troca_t >= 0.0:
		return "Segure R: %s" % NOMES_ARMAS.get(ARMAS[(ARMAS.find(_arma) + 1) % ARMAS.size()], "")
	if _canhao:
		return "Canhão de Lume armado (andar recolhe)"
	if _recolher_t > 0.0:
		return "Recolhendo o canhão"
	if grau("canhao_de_lume") > 0 and _parado_t > 0.1:
		return "Parado: armando o canhão"
	return ""

func texto_ficha() -> String:
	var t := "Pólvora: %d cargas, recarga de %.2f s; faixa dourada de %d%% a %d%% da recarga." % [
		max_ammo, reload_time, int(perfect_from * 100.0), int(perfect_to * 100.0)]
	if grau("troca_de_armas") > 0:
		t += " Arma em punho: %s (segure R para trocar)." % NOMES_ARMAS.get(_arma, "")
	return t
