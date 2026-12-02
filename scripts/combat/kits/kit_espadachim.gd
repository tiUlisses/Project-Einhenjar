extends Kit
## Espadachim. Recurso: Folego (0 a 100). Na luta nao volta sozinho (como na versao do
## Codex): cada golpe do Talho que acerta da Folego, a Esquiva tira 8 e as habilidades
## fortes gastam. Fora da luta (3 s sem causar nem levar dano) o Espadachim recobra o
## folego aos poucos; sem isso, quem gastasse tudo longe de inimigos (o patio da escola
## depois dos bonecos) ficaria sem a Estocada. Botao esquerdo: Talho, combo de 3 golpes
## (o ultimo uma estocada).
##
## R (Folego de Cadete): segurar ergue o broquel. O dano que vem de frente cai pela
## metade e o passo fica curto. Uma faixa acima da barra mostra o broquel assentando:
## o golpe que chega com o marcador na faixa dourada e aparado (sem dano, +Folego, o
## atacante de perto cambaleia; tiro so e aparado) e soltar o R dentro da faixa deixa a
## resposta pronta (o proximo Talho bate mais forte; uma resposta a cada 2,5 s, para o
## toque no R entre um talho e outro nao virar dano de graca). As duas contam como
## mecanica bem feita (treino do prologo).
##
## Linhas: Cavaleiro (Carga do Sertao, Arranque de Sela no Espaco, Estandarte Jurado,
## Argolinha, Talho de Montante) com Mestre das Armas (Arsenal Vivo e a Troca de Guarda:
## cada habilidade puxa a arma dela e o Talho segue a arma em punho) e General (Toque de
## Corneta, Estandarte Fincado); Errante (Andanca no Espaco, Sem Bandeira, Corte de
## Vereda, Folego de Estrada, Aparo de Sabre) com Duelista (Ponto Final, Desafio de
## Honra) e Sobrevivente (Teimosia, Osso Duro). As passivas da classe sao lidas aqui
## (Personagem.MODIFICADORES e so do Atirador).
##
## Vertentes (data/classe_espadachim.json, "vertentes"; proposta em
## docs/design/vertentes/espadachim.md): Guarda do Forte e Ponta e Fio. Status, ajustes e
## procs dos talentos ja chegam pelo Personagem e pelo Status; aqui ficam so os talentos
## que mexem no jeito do golpe (Cobre a Retirada, Formar Quadrado, Passo de Banda, Acerto
## de Contas) e as supremas da tecla Z (Pedra e Cal, Fio da Navalha).
##
## Numeros: data/classe_espadachim.json. Arte provisoria e pedidos ao Codex:
## docs/arte/pedidos/skills-espadachim.md.

const ESTANDARTE := preload("res://scripts/combat/kits/espadachim_estandarte.gd")
const NOMES_ARMAS := {"espada": "Espada", "lanca": "Lança", "montante": "Montante", "sabre": "Sabre"}
const COR_LUME := Color(0.55, 0.9, 1.0)
const COR_METAL := Color("#ebc888")
const COR_PRATA := Color("#dfe8ea")
## Golpe que vem de mais longe que isso e tiro (o Broquel Firme so segura tiro no grau 3).
const ALCANCE_CORPO := 120.0
## Sem causar nem levar dano por esse tempo, a luta acabou (Pe Plantado, Osso Duro).
const FIM_DA_LUTA := 3.0

# Talho e Troca de Guarda
var _basico_cd := 0.0
var _combo_i := 0
var _combo_t := 0.0
var _arma := "espada"
var _troca_bonus := false
# guarda do broquel (R)
var _guarda := false
var _guarda_t := 0.0
var _guarda_fx: Node2D
var _resposta_t := 0.0
var _resposta_cd := 0.0  # a proxima resposta so arma depois disso
# tempos do kit
var _ocupado := 0.0      # sequencia em andamento (Andanca, Arsenal, preparo do montante)
var _lento_t := 0.0      # quase parado (montando o cavalo, preparando o montante)
var _em_luta := 0.0
var _plantado_t := 0.0
var _luta_t := 0.0
var _sem_dano_t := 0.0
var _aliados_t := 0.0
var _tempera_t := 0.0
var _tempera_fx: Node2D
var _aparo_t := 0.0
var _aparo_fx: Node2D
var _teimosia_t := 0.0
var _teimosia_fx: Node2D
var _corneta_t := 0.0
var _desafiado: WeakRef
var _estandarte: WeakRef
# empurrao recebido: guarda, aparo, Ordem Unida e Teimosia cortam o que o golpe somou
var _kb_ref := Vector2.ZERO
var _kb_fator := 1.0
var _kb_pendente := false
# Carga do Sertao e Arranque de Sela (atravessam inimigos e atropelam no caminho)
var _carga := false
var _carga_dir := Vector2.RIGHT
var _carga_dano := 0
var _carga_atingidos := {}
var _poeira_t := 0.0
var _arranque_t := 0.0
var _arranque_dir := Vector2.RIGHT
var _arranque_atingidos := {}
var _mascara := -1
# vertentes: Passo de Banda, Cobre a Retirada e as supremas (o serial cancela o que ficou
# no ar quando o kit e remontado: queda, troca de ficha, teste)
var _banda_t := 0.0
var _retirada_t := 0.0
var _sup_serial := 0
var _muralha_t := 0.0
var _muralha_tick := 0.0
var _muralha_centro := Vector2.ZERO
var _muralha_fx: Node2D
# ficha: bonus de Casa sobre os derivados (sem somar duas vezes no mesmo dicionario)
var _st_ref: Dictionary = {}
var _st_base: Dictionary = {}

## Caiu: o broquel e as posturas nao ficam erguidos no chao.
func ao_cair() -> void:
	configurar()

## Montou o kit ou entrou no mundo de novo: tudo que estava em andamento some.
func configurar() -> void:
	_guarda = false
	_resposta_t = 0.0
	_resposta_cd = 0.0
	_tempera_t = 0.0
	_aparo_t = 0.0
	_teimosia_t = 0.0
	_corneta_t = 0.0
	_ocupado = 0.0
	_arranque_t = 0.0
	_carga = false
	_banda_t = 0.0
	_retirada_t = 0.0
	_muralha_t = 0.0
	_sup_serial += 1
	for e in [_guarda_fx, _tempera_fx, _aparo_fx, _teimosia_fx, _muralha_fx]:
		_dissipar(e)
	_guarda_fx = null
	_tempera_fx = null
	_aparo_fx = null
	_teimosia_fx = null
	_muralha_fx = null
	_atravessar(false)
	_arma = "espada"
	_combo_i = 0
	atualizar()

## A ficha mudou (nivel, atributos, habilidades): bonus do Estandarte Jurado nos derivados.
func atualizar() -> void:
	if p == null or p.st.is_empty():
		return
	if not is_same(p.st, _st_ref):
		_st_ref = p.st
		_st_base = {"defesa": float(p.st.get("defesa", 0.0)), "critico": float(p.st.get("critico", 0.05))}
	p.st["defesa"] = minf(0.45, float(_st_base.defesa) + _casa("caminha"))
	p.st["critico"] = float(_st_base.critico) + _casa("barroso")
	if grau("troca_de_guarda") <= 0:
		_arma = "espada"
	recurso = minf(recurso, recurso_max())

func recurso_nome() -> String:
	return "Fôlego"

func recurso_max() -> float:
	return _f("folego_de_cadete", "folego_max", 100.0)

func recurso_inicial() -> float:
	return recurso_max()

func alcance_basico() -> float:
	return 80.0

func arma_em_punho() -> bool:
	return _guarda or _aparo_t > 0.0 or _tempera_t > 0.0 or _carga or _resposta_t > 0.0 or _muralha_t > 0.0

func mult_velocidade() -> float:
	var m := 1.0
	if _guarda:
		m *= _f("folego_de_cadete", "andar", 0.55)
	if _lento_t > 0.0:
		m *= 0.2
	return m

# --- ajudas -------------------------------------------------------------------------
func _f(id: String, chave: String, padrao := 0.0) -> float:
	return float(param(id, chave, padrao))

func _i(id: String, chave: String, padrao := 0) -> int:
	return int(param(id, chave, padrao))

func _sim(id: String, chave: String) -> bool:
	return grau(id) > 0 and param(id, chave, false) == true

## Grau de um talento da vertente escolhida (0 se a ficha esta noutra vertente ou classe).
func _talento(id: String) -> int:
	var info := Personagem.info_habilidade(id)
	if info.is_empty() or info.get("classe", "") != classe or info.get("linha", "") != String(Personagem.data.get("vertente", "")):
		return 0
	return grau(id)

func _frente() -> Vector2:
	return Vector2.RIGHT.rotated(p.facing * PI / 4.0)

func _acima() -> Vector2:
	return pos() + Vector2(0, -p.altura() - 6)

## Espera e diz se o golpe ainda sai (atordoado ou derrubado interrompe; Ordem Unida 3 segura).
func _depois(segundos: float) -> bool:
	await arvore().create_timer(segundos, false).timeout
	return _segue()

func _segue() -> bool:
	if not is_instance_valid(p) or not p.alive:
		return false
	return p.pode_agir() or _inabalavel()

func _inabalavel() -> bool:
	return _sim("ordem_unida", "inabalavel") and recurso > _f("ordem_unida", "folego_min", 50.0)

func _dissipar(e) -> void:  # sem tipo: pode chegar uma instancia ja liberada
	if e != null and is_instance_valid(e):
		if e.has_method("dissipar"):
			e.call("dissipar")
		else:
			e.queue_free()

## Efeito que acompanha o jogador (broquel, lamina acesa): o Fx.manter e filho dele.
func _seguir(e: Node2D, deslocamento: Vector2, dir: Vector2, gira := false) -> void:
	if e == null or not is_instance_valid(e):
		return
	e.position = deslocamento
	if gira:
		e.rotation = dir.angle()
	else:
		e.set("flip_h", dir.x < 0.0)

## Quatro rajadas em cruz (o pulso do Codex): toque de corneta, estandarte, aparo.
func _rajada(centro: Vector2, raio: float) -> void:
	for i in 4:
		var d := Vector2.from_angle(i * PI / 2.0)
		efeito("repulsao", centro + d * Vector2(0.5, 0.3) * raio + Vector2(0, -14), d, raio)

func _mais_perto(lista: Array, de: Vector2) -> Array:
	var l := lista.duplicate()
	l.sort_custom(func(a, b): return a.global_position.distance_squared_to(de) < b.global_position.distance_squared_to(de))
	return l

## O desafiado do Desafio de Honra enquanto o duelo dura (a marca dele, posta por este
## jogador, ainda vale); depois disso, null.
func _desafiado_ativo() -> Node:
	var a = _desafiado.get_ref() if _desafiado != null else null
	if a == null or not is_instance_valid(a) or not a.alive:
		return null
	if not a.tem_estado("marcado") or a.fonte_estado("marcado") != p:
		return null
	return a

## O golpe recebido veio de um tiro (projetil de `fonte` encostado no jogador agora)?
func _veio_de_tiro(fonte: Node) -> bool:
	if fonte == null:
		return false
	for n in mundo().get_children():
		if n is Projectile and n.shooter == fonte and n.global_position.distance_to(pos()) <= 60.0:
			return true
	return false

func _zerar_recarga(id: String) -> void:
	var c: Array = p._cd(id)
	c[0] = 0.0
	c[2] = c[3]

# --- Folego e dano --------------------------------------------------------------------
func _ganhar_folego(v: float) -> void:
	if v > 0.0:
		ganhar(v * (1.0 + _casa("studart")))

## Esquiva e Andanca sem acerto (Folego de Estrada baixa o custo).
func _custo_passo(padrao: float) -> float:
	if grau("folego_de_estrada") > 0:
		return _f("folego_de_estrada", "gasto", 5.0)
	return padrao

func _custo(id: String) -> float:
	if id == "talho_de_montante" and _sim(id, "cheio_gratis") and recurso >= recurso_max() - 0.5:
		return 0.0
	return _f(id, "custo", 0.0)

## Pronta e com Folego; baixa o broquel e aplica a recarga mais curta da Casa Frota.
func _pagar(id: String) -> bool:
	if not pagar(id, _custo(id)):
		return false
	if _guarda:
		_baixar_guarda(false)
	# so na recarga que acabou de comecar (com cargas, a que ja corria nao encurta de novo)
	var f := 1.0 - _casa("frota")
	var c: Array = p._cd(id)
	if f < 1.0 and float(c[0]) > 0.0 and is_equal_approx(float(c[0]), float(c[1])):
		c[0] = float(c[0]) * f
		c[1] = float(c[1]) * f
	return true

## Bonus de dano das passivas e bencaos. `habilidade` = ativa (Alencar); senao Talho (Feitosa).
func _mult_extra(habilidade: bool) -> float:
	var m := 1.0 + _bonus_plantado() + _bonus_osso()
	if grau("sem_bandeira") > 0 and _sozinho():
		m += _f("sem_bandeira", "dano", 0.08)
	m += _casa("alencar") if habilidade else _casa("feitosa")
	if _corneta_t > 0.0:
		m += _f("toque_de_corneta", "ataque", 0.15)
	if _perto_do_estandarte():
		m += _f("estandarte_fincado", "bonus", 0.1)
	return m

func _dano_hab(id: String, chave := "dano") -> int:
	return int(round(_f(id, chave, 0.0) * mult(id) * _mult_extra(true)))

func _mult_empurrao() -> float:
	var m := float(p.st.get("empurrao_corpo", 1.0))
	if grau("pe_plantado") > 0 and _bonus_plantado() >= _f("pe_plantado", "maximo", 0.08) - 0.0001:
		m *= 1.0 + _f("pe_plantado", "empurrao", 0.0)
	return m

## Dano numa lista (empurrao a partir de `de`). Conta a luta e cura na Teimosia.
func _ferir(alvos: Array, d: int, de: Vector2, forca := 0.0, rolar_critico := true, forcar_critico := false) -> int:
	var n := 0
	var total := 0
	var empurra := forca * _mult_empurrao()
	# Acerto de Contas (Ponta e Fio): quem esta quase caido leva mais
	var contas := _talento("acerto_de_contas") > 0
	var contas_limite := _f("acerto_de_contas", "limite", 0.3)
	var contas_bonus := _f("acerto_de_contas", "bonus", 0.15)
	for a in alvos:
		if not is_instance_valid(a) or not a.alive:
			continue
		var da := d
		if contas and float(a.hp) <= float(a.max_hp) * contas_limite:
			da = int(round(d * (1.0 + contas_bonus)))
		var c: Array = [da, false]
		if forcar_critico:
			c = [int(da * float(p.st.dano_critico)), true]
		elif rolar_critico:
			c = critico(da)
		var push: Vector2 = Combat.empurrao(de, a, empurra) if empurra != 0.0 else Vector2.ZERO
		a.take_damage(int(c[0]), p, bool(c[1]), push)
		total += int(c[0])
		n += 1
	if n > 0:
		_em_luta = FIM_DA_LUTA
		if _teimosia_t > 0.0:
			curar(p, int(round(total * _f("teimosia", "roubo", 0.2))))
	return n

func _bonus_plantado() -> float:
	if grau("pe_plantado") <= 0:
		return 0.0
	return minf(_f("pe_plantado", "maximo", 0.08), floorf(_plantado_t) * _f("pe_plantado", "por_segundo", 0.02))

func _bonus_osso() -> float:
	if grau("osso_duro") <= 0:
		return 0.0
	var b := minf(_f("osso_duro", "maximo", 0.1), floorf(_luta_t / 5.0) * _f("osso_duro", "por_5s", 0.01))
	if p.hp < p.max_hp * 0.5:
		b += _f("osso_duro", "metade", 0.05)
	return b

func _sozinho() -> bool:
	var r := _f("sem_bandeira", "raio", 220.0)
	for a in Combat.actors_of(arvore(), p.team):
		if a != p and a.global_position.distance_to(pos()) <= r:
			return false
	return true

func _cercado() -> bool:
	return Combat.alvos_circulo(arvore(), pos(), 130.0, TEAM_ALVO).size() >= 3

func _perto_do_estandarte() -> bool:
	var e = _estandarte.get_ref() if _estandarte != null else null
	if e == null or not is_instance_valid(e) or not e.ativo():
		return false
	return Combat.iso_dist(pos(), e.global_position) <= float(e.raio) + p.hit_radius

## Casa do Estandarte Jurado: a escolha da jornada (cavaleiro_casa), a Casa da familia
## (origem De fora) ou a Studart, dona do picadeiro onde o Cavaleiro aprende.
func _casa_jurada() -> String:
	var c := WorldState.choice("cavaleiro_casa")
	if c == "":
		c = String(Personagem.data.get("casa_de_fora", ""))
	return c if c != "" else "studart"

func _casa(id: String) -> float:
	if grau("estandarte_jurado") <= 0 or _casa_jurada() != id:
		return 0.0
	return _f("estandarte_jurado", id, 0.0)

# --- quadro a quadro --------------------------------------------------------------------
func tick(delta: float, inp: PlayerInput) -> void:
	_basico_cd = maxf(0.0, _basico_cd - delta)
	_combo_t = maxf(0.0, _combo_t - delta)
	_ocupado = maxf(0.0, _ocupado - delta)
	_lento_t = maxf(0.0, _lento_t - delta)
	_resposta_t = maxf(0.0, _resposta_t - delta)
	_resposta_cd = maxf(0.0, _resposta_cd - delta)
	_banda_t = maxf(0.0, _banda_t - delta)
	_corrigir_empurrao()
	_ordem_unida()
	if _em_luta > 0.0:
		_em_luta -= delta
		_plantado_t += delta
		_luta_t += delta
	else:
		_plantado_t = 0.0
		_luta_t = 0.0
		# fora da luta o Espadachim recobra o folego aos poucos
		if recurso < recurso_max():
			ganhar(_f("folego_de_cadete", "descanso", 20.0) * delta)
	_sem_dano_t += delta
	_tick_bencaos(delta)
	_tick_casa(delta)
	_tick_carga(delta)
	_tick_arranque(delta)
	_tick_muralha(delta, inp)
	_tick_guarda(delta, inp)

func _tick_bencaos(delta: float) -> void:
	if _tempera_t > 0.0:
		_tempera_t -= delta
		var f := _frente()
		_seguir(_tempera_fx, f * 20.0 + Vector2(0, -27), f, true)
		if _tempera_t <= 0.0:
			_dissipar(_tempera_fx)
			_tempera_fx = null
	if _aparo_t > 0.0:
		_aparo_t -= delta
		var f := _frente()
		_seguir(_aparo_fx, f * 15.0 + Vector2(0, -28), f)
		if _aparo_t <= 0.0:
			_dissipar(_aparo_fx)
			_aparo_fx = null
	if _teimosia_t > 0.0:
		_teimosia_t -= delta
		if _teimosia_t <= 0.0:
			_dissipar(_teimosia_fx)
			_teimosia_fx = null
			if _sim("teimosia", "folego_final"):
				recurso = recurso_max()
				Fx.texto(mundo(), _acima(), "Fôlego!", cor())
	_corneta_t = maxf(0.0, _corneta_t - delta)

## Queiroz (escudo que volta) e, no grau 3, os aliados perto do estandarte da sela.
func _tick_casa(delta: float) -> void:
	if grau("estandarte_jurado") <= 0:
		return
	var escudo := _casa("queiroz")
	if escudo > 0.0 and _sem_dano_t >= 5.0 and not p.tem_estado("escudo"):
		p.aplicar_estado("escudo", 3600.0, round(p.max_hp * escudo), p)
	var aliados_v := _f("estandarte_jurado", "aliados", 0.0)
	if aliados_v <= 0.0:
		return
	_aliados_t -= delta
	if _aliados_t > 0.0:
		return
	_aliados_t = 1.0
	for a in Combat.actors_of(arvore(), p.team):
		if a != p and a.global_position.distance_to(pos()) <= 200.0:
			a.aplicar_estado("protegido", 1.2, aliados_v, p)

# --- empurrao e controle recebidos ---------------------------------------------------
func _marcar_empurrao(fator: float) -> void:
	if not _kb_pendente:
		_kb_pendente = true
		_kb_ref = p.knockback
		_kb_fator = fator
	else:
		_kb_fator = minf(_kb_fator, fator)

## O Actor soma o empurrao logo depois de ao_receber_dano; aqui, antes do jogador andar,
## corta a parte que o golpe somou.
func _corrigir_empurrao() -> void:
	if not _kb_pendente:
		return
	_kb_pendente = false
	if _kb_fator < 1.0:
		p.knockback = _kb_ref + (p.knockback - _kb_ref) * _kb_fator

## Ordem Unida: atordoamento e queda novos (ou renovados) duram menos.
func _ordem_unida() -> void:
	if grau("ordem_unida") <= 0:
		return
	var r := _f("ordem_unida", "reducao", 0.2)
	for id in ["atordoado", "derrubado"]:
		if not p.estados.has(id):
			continue
		var e: Dictionary = p.estados[id]
		var visto := float(e.get("_ordem", -1.0))
		if float(e.t) > visto + 0.001:
			var base := maxf(visto, 0.0)
			e.t = base + (float(e.t) - base) * (1.0 - r)
		e["_ordem"] = float(e.t)

func ao_receber_dano(quantidade: int, fonte: Node, continuo := false) -> int:
	_em_luta = FIM_DA_LUTA
	_sem_dano_t = 0.0
	var q := float(quantidade)
	var kb := 1.0
	var origem := Vector2.INF
	# tique de dano continuo nao vem "de frente": nem broquel nem aparo seguram
	if not continuo and fonte != null and is_instance_valid(fonte) and fonte is Node2D:
		origem = (fonte as Node2D).global_position
	# Aparo de Sabre: apara de qualquer lado
	if _aparo_t > 0.0 and not continuo:
		_marcar_empurrao(0.0)
		_aparo_sabre(fonte)
		return 0
	var frente := origem != Vector2.INF and _de_frente(origem)
	if _guarda and frente:
		if _na_faixa():
			_marcar_empurrao(0.0)
			_aparo_broquel(fonte)
			return 0
		q *= 1.0 - _f("folego_de_cadete", "guarda", 0.5)
		kb *= _f("folego_de_cadete", "guarda_empurrao", 0.25)
	if grau("broquel_firme") > 0 and frente and (origem.distance_to(pos()) <= ALCANCE_CORPO or _sim("broquel_firme", "tiros")):
		q *= 1.0 - _f("broquel_firme", "bloqueio", 0.1)
		_ganhar_folego(_f("broquel_firme", "folego", 3.0))
	if grau("sem_bandeira") > 0 and _f("sem_bandeira", "cercado", 0.0) > 0.0 and _cercado():
		q *= 1.0 - _f("sem_bandeira", "cercado", 0.0)
	if grau("osso_duro") > 0 and p.hp < p.max_hp * 0.5:
		q *= 1.0 - _f("osso_duro", "reducao", 0.0)
	if grau("ordem_unida") > 0:
		kb *= 1.0 - _f("ordem_unida", "reducao", 0.2)
	if _teimosia_t > 0.0:
		kb = 0.0
	if kb < 1.0:
		_marcar_empurrao(kb)
	var final := int(round(q))
	if _teimosia_t > 0.0:
		final = _limite_teimosia(final)
	return final

func _de_frente(origem: Vector2) -> bool:
	var to := origem - pos()
	if to.length() < 1.0:
		return true
	return absf(_frente().angle_to(to)) <= _f("folego_de_cadete", "frente", 1.75)

## Teimosia: o dano que ainda passa pela defesa nunca deixa menos de 1 de vida.
func _limite_teimosia(final: int) -> int:
	if p.hp <= 1:
		return 0
	var defesa := float(p.st.get("defesa", 0.0))
	var vulneravel := 1.0 + (p.valor_estado("vulneravel") if p.tem_estado("vulneravel") else 0.0)
	var permitido := int(floor((p.hp - 1) / maxf(0.05, (1.0 - defesa) * vulneravel)))
	return mini(final, maxi(0, permitido))

func ao_esquivar() -> void:
	recurso = maxf(0.0, recurso - _custo_passo(_f("folego_de_cadete", "esquiva", 8.0)))
	_espaco_usado()

## Esquiva ou variante do Espaco: o Pe Plantado zera e o broquel desce. Com o Passo de
## Banda (Ponta e Fio), o proximo Talho na janela e critico garantido.
func _espaco_usado() -> void:
	_plantado_t = 0.0
	if _talento("passo_de_banda") > 0:
		_banda_t = _f("passo_de_banda", "janela", 1.0)
	if _guarda:
		_baixar_guarda(false)

# --- R: guarda do broquel ---------------------------------------------------------------
func _faixa_de() -> float:
	return _f("folego_de_cadete", "faixa_de", 0.12)

func _faixa_ate() -> float:
	return _f("folego_de_cadete", "faixa_ate", 0.4)

func _na_faixa() -> bool:
	return _guarda and _guarda_t >= _faixa_de() and _guarda_t <= _faixa_ate()

func _tick_guarda(delta: float, inp: PlayerInput) -> void:
	if not _guarda:
		if inp.just("recarregar") and p.pode_agir() and not p.dashing() and _ocupado <= 0.0 and not _carga:
			_erguer_guarda()
		return
	if not p.pode_agir():
		_baixar_guarda(false)
		return
	if inp.soltou("recarregar"):
		_baixar_guarda(true)
		return
	if not inp.segurando("recarregar"):
		_baixar_guarda(false)
		return
	_guarda_t += delta
	var mira := inp.aim - pos()
	if mira.length() > 4.0:
		p.face(mira)
	p._aim_hold = maxf(p._aim_hold, 0.12)
	_posicionar_guarda()
	_cobrir_retirada(delta)

## Cobre a Retirada (Guarda do Forte): com o broquel erguido, os aliados perto ficam
## protegidos (renovado a cada 0,25 s); no grau 2 o Espadachim fica firme.
func _cobrir_retirada(delta: float) -> void:
	var id := "cobre_a_retirada"
	if _talento(id) <= 0:
		return
	_retirada_t -= delta
	if _retirada_t > 0.0:
		return
	_retirada_t = 0.25
	var protege := _f(id, "protege", 0.1)
	for a in aliados(pos(), _f(id, "raio", 160.0)):
		if a != p:
			a.aplicar_estado("protegido", 0.4, protege, p)
	if param(id, "firme", false) == true:
		p.aplicar_estado("firme", 0.4, 0.0, p)

func _erguer_guarda() -> void:
	_guarda = true
	_guarda_t = 0.0
	_retirada_t = 0.0
	_combo_i = 0
	var f := _frente()
	if _guarda_fx == null or not is_instance_valid(_guarda_fx):
		_guarda_fx = Fx.manter(p, "guarda", pos() + f * 15.0 + Vector2(0, -28), f, 91.0, 600.0, cor())
	_posicionar_guarda()

func _posicionar_guarda() -> void:
	var f := _frente()
	_seguir(_guarda_fx, f * 15.0 + Vector2(0, -28), f)
	if _guarda_fx and is_instance_valid(_guarda_fx):
		_guarda_fx.modulate = Color(1.35, 1.25, 0.9, 1.0) if _na_faixa() else Color(1, 1, 1, 0.8)

## Baixa o broquel. Soltar o R (soltou) com o marcador na faixa deixa a resposta pronta.
func _baixar_guarda(soltou: bool) -> void:
	if not _guarda:
		return
	var na_faixa := _na_faixa()
	_guarda = false
	_dissipar(_guarda_fx)
	_guarda_fx = null
	if soltou and na_faixa and _resposta_cd <= 0.0:
		_resposta_t = _f("folego_de_cadete", "resposta_janela", 1.2)
		_resposta_cd = _f("folego_de_cadete", "resposta_recarga", 2.5)
		var f := _frente()
		preparo("estocada", mao(f), f, 58, 0.12)
		Fx.texto(mundo(), _acima(), "Resposta!", COR_METAL)
		praticou("mecanica")

## Golpe aparado no broquel: sem dano, Folego de volta e o atacante cambaleia. Tiro
## aparado (bala, flecha) so nao fere: quem atirou longe nao fica tonto.
func _aparo_broquel(fonte: Node) -> void:
	_ganhar_folego(_f("folego_de_cadete", "aparo_folego", 15.0))
	var f := _frente()
	var ator: Actor = fonte as Actor if fonte != null and is_instance_valid(fonte) else null
	if ator != null and ator.alive and ator.team != p.team:
		if not _veio_de_tiro(ator):
			ator.aplicar_estado("atordoado", _f("folego_de_cadete", "aparo_atordoa", 0.7), 0.0, p)
			if ator.has_method("interromper"):
				ator.call("interromper")
			if ator.global_position.distance_to(pos()) <= ALCANCE_CORPO:
				ator.knockback += Combat.empurrao(pos(), ator, 180.0)
		_desafiado_aparado(ator)
	efeito("guarda", pos() + f * 18.0 + Vector2(0, -28), f, 104)
	Fx.texto(mundo(), _acima(), "Aparo!", COR_METAL)
	Events.screen_shake.emit(3.0)
	praticou("mecanica")

## Desafio de Honra: aparar um golpe do desafiado zera a recarga do Aparo de Sabre.
func _desafiado_aparado(fonte: Node) -> void:
	if fonte != null and _desafiado_ativo() == fonte and grau("aparo_de_sabre") > 0:
		_zerar_recarga("aparo_de_sabre")

func teste_mecanica() -> void:
	_resposta_cd = 0.0
	_erguer_guarda()
	_guarda_t = (_faixa_de() + _faixa_ate()) * 0.5
	var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, 400.0, 1)
	if perto.is_empty():
		_baixar_guarda(true)  # sem atacante: solta na faixa (resposta)
		return
	p.face(perto[0].global_position - pos())
	p.take_damage(20, perto[0])  # golpe simulado chegando na faixa dourada: aparo

# --- Talho (basico) e Troca de Guarda ---------------------------------------------------
## Golpes do Talho da arma em punho. Espada: talho, talho e estocada. As outras armas
## (Mestre das Armas) vem da Troca de Guarda.
func _sequencia() -> Array:
	var id := "talho_de_espada"
	if _arma == "espada" or grau("troca_de_guarda") <= 0:
		var talho := {"forma": "cone", "dano": _f(id, "dano", 28), "alcance": _f(id, "alcance", 83), "abertura": _f(id, "meio_angulo", 0.9),
			"empurrao": _f(id, "empurrao", 100), "intervalo": _f(id, "intervalo", 0.37), "folego": _f(id, "folego", 14),
			"efeito": "corte", "dist": 41.0, "tam": 82.0}
		var alc := _f(id, "alcance_final", 112)
		var estocada := {"forma": "linha", "dano": _f(id, "dano_final", 36), "alcance": alc, "abertura": _f(id, "meia_largura", 16),
			"empurrao": _f(id, "empurrao_final", 140), "intervalo": _f(id, "intervalo", 0.37) * 1.3, "folego": _f(id, "folego", 14),
			"efeito": "estocada", "dist": alc * 0.5, "tam": alc * 1.05}
		return [talho, talho, estocada]
	var a: Dictionary = param("troca_de_guarda", _arma, {})
	var g := a.duplicate()
	var alcance := float(a.get("alcance", 90.0))
	if String(a.get("forma", "cone")) == "linha":
		g["efeito"] = "estocada"
		g["dist"] = alcance * 0.5
		g["tam"] = alcance * 1.05
	else:
		g["efeito"] = "corte"
		g["dist"] = alcance * 0.5
		g["tam"] = alcance * (1.3 if _arma == "montante" else 0.95)
	var seq := []
	for i in maxi(1, int(a.get("golpes", 1))):
		seq.append(g)
	return seq

func _alvos_golpe(g: Dictionary, dir: Vector2) -> Array:
	if String(g.forma) == "linha":
		return Combat.alvos_linha(arvore(), pos(), dir, float(g.alcance), float(g.abertura), TEAM_ALVO)
	return Combat.alvos_cone(arvore(), pos(), dir, float(g.alcance), float(g.abertura), TEAM_ALVO)

func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _guarda:
		_baixar_guarda(false)
	if _basico_cd > 0.0 or _ocupado > 0.0 or _carga or p.dashing():
		return
	var seq := _sequencia()
	if _combo_t <= 0.0 or _combo_i >= seq.size():
		_combo_i = 0
	var g: Dictionary = seq[_combo_i]
	var ultimo := _combo_i == seq.size() - 1
	_combo_i = (_combo_i + 1) % seq.size()
	var intervalo := float(g.intervalo) / float(p.st.get("cadencia", 1.0))
	_basico_cd = intervalo
	_combo_t = intervalo + 0.6
	golpe(dir, minf(intervalo, 0.3), 0.32)
	var m := mult("talho_de_espada") * _mult_extra(false)
	if _troca_bonus:
		_troca_bonus = false
		m *= 1.0 + _f("troca_de_guarda", "bonus", 0.25)
	var resposta := _resposta_t > 0.0
	if resposta:
		_resposta_t = 0.0
		m *= 1.0 + _f("folego_de_cadete", "resposta", 0.5)
	# Passo de Banda: o primeiro Talho depois do Espaco e critico certo
	var banda := _banda_t > 0.0
	_banda_t = 0.0
	var alvos := _alvos_golpe(g, dir)
	var n := _ferir(alvos, int(round(float(g.dano) * m)), pos(), float(g.empurrao), true, banda)
	if n > 0:
		var ganho := float(g.folego)
		if grau("sem_bandeira") > 0 and _sozinho():
			ganho += _f("sem_bandeira", "folego", 0.0)
		if resposta:
			ganho += _f("folego_de_cadete", "resposta_folego", 10.0)
		if banda:
			ganho += _f("passo_de_banda", "folego", 0.0)
		_ganhar_folego(ganho)
		if _tempera_t > 0.0:
			_lume_no_fio(alvos, dir)
	efeito(String(g.efeito), pos() + dir * float(g.dist) + Vector2(0, -23), dir, float(g.tam))
	if resposta:
		efeito("repulsao", pos() + dir * 36.0 + Vector2(0, -24), dir, 64)
	if ultimo and _tempera_t > 0.0 and _f("tempera_de_campo", "corte", 0.0) > 0.0:
		_corte_de_lume(dir)

## Tempera de Campo: cada alvo do Talho leva o dano de Lume a mais (sem critico).
func _lume_no_fio(alvos: Array, dir: Vector2) -> void:
	_ferir(alvos, _dano_hab("tempera_de_campo"), pos(), 0.0, false)
	efeito("feixe", pos() + dir * 42.0 + Vector2(0, -24), dir, 72)

## Tempera grau 3: o ultimo golpe do combo solta um corte de Lume em linha curta.
func _corte_de_lume(dir: Vector2) -> void:
	var id := "tempera_de_campo"
	var alcance := _f(id, "alcance", 180.0)
	var d := int(round(_f(id, "dano", 16) * _f(id, "corte", 2.0) * mult(id) * _mult_extra(true)))
	_ferir(Combat.alvos_linha(arvore(), pos(), dir, alcance, 18.0, TEAM_ALVO), d, pos(), 120.0, false)
	efeito("feixe", pos() + dir * alcance * 0.52 + Vector2(0, -24), dir, alcance * 1.05)

## Mestre das Armas: a habilidade puxa a arma dela; o primeiro Talho depois da troca bate mais.
func _trocar_arma(nova: String, avisar := true) -> void:
	if grau("troca_de_guarda") <= 0 or nova == _arma:
		return
	_arma = nova
	_troca_bonus = true
	_combo_i = 0
	if avisar:
		Fx.texto(mundo(), _acima() + Vector2(0, -14), NOMES_ARMAS.get(nova, nova), COR_METAL, 12)

# --- habilidades ----------------------------------------------------------------------
func usar(id: String, _acao: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, _inp: PlayerInput) -> bool:
	if _ocupado > 0.0 or _carga:
		return false
	match id:
		"estocada_de_cadete":
			return _estocada_de_cadete(aim_dir)
		"meia_volta":
			return _meia_volta(aim_dir)
		"broquelada":
			return _broquelada(aim_dir)
		"tempera_de_campo":
			return _tempera_de_campo(aim_dir)
		"carga_do_sertao":
			return _carga_do_sertao(aim_dir)
		"arranque_de_sela":
			return _arranque_de_sela(dir_mov)
		"argolinha":
			return _argolinha(aim_dir)
		"talho_de_montante":
			return _talho_de_montante(aim_dir)
		"arsenal_vivo":
			return _arsenal_vivo(aim_dir)
		"toque_de_corneta":
			return _toque_de_corneta(aim_dir)
		"estandarte_fincado":
			return _estandarte_fincado(aim_dir)
		"andanca":
			return _andanca(aim_dir)
		"corte_de_vereda":
			return _corte_de_vereda(aim_dir)
		"aparo_de_sabre":
			return _aparo_de_sabre(aim_dir)
		"ponto_final":
			return _ponto_final(aim_dir)
		"desafio_de_honra":
			return _desafio_de_honra(aim_dir, alvo)
		"teimosia":
			return _teimosia(aim_dir)
		"pedra_e_cal":
			return _pedra_e_cal(aim_dir)
		"fio_da_navalha":
			return _fio_da_navalha(aim_dir, alvo)
	return false

## Pose de tecnica do Codex: vira, segura a mira e mostra o preparo na mao.
func _tecnica(dir: Vector2, id_preparo: String) -> void:
	golpe(dir, 0.38, 0.42)
	preparo(id_preparo, mao(dir), dir, 58, 0.09)

## Estocada de Cadete: passo largo e estocada em linha (numeros da Estocada do Codex).
func _estocada_de_cadete(dir: Vector2) -> bool:
	var id := "estocada_de_cadete"
	if not _pagar(id):
		return false
	_trocar_arma("espada")
	_tecnica(dir, "estocada")
	var passo := _f(id, "passo", 40.0)
	if passo > 0.0 and p.pode_andar():
		p._dash(dir, passo / 0.09, 0.09, false)
	_estocada_contato(dir)
	return true

func _estocada_contato(dir: Vector2) -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "estocada_de_cadete"
	var alcance := _f(id, "alcance", 142.0)
	var alvos := Combat.alvos_linha(arvore(), pos(), dir, alcance, _f(id, "meia_largura", 16.0), TEAM_ALVO)
	var n := _ferir(alvos, _dano_hab(id), pos(), _f(id, "empurrao", 95.0))
	efeito("estocada", pos() + dir * alcance * 0.535 + Vector2(0, -23), dir, alcance * 1.063)
	if n > 0 and _f(id, "devolve", 0.0) > 0.0:
		ganhar(_f(id, "devolve", 0.0))

## Meia-Volta: giro com a espada estendida (Corte Circular do Codex).
func _meia_volta(dir: Vector2) -> bool:
	if not _pagar("meia_volta"):
		return false
	_trocar_arma("espada")
	_tecnica(dir, "corte")
	_meia_volta_contato()
	return true

func _meia_volta_contato() -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "meia_volta"
	var raio := _f(id, "raio", 112.0)
	var alvos := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO)
	_ferir(alvos, _dano_hab(id), pos(), _f(id, "empurrao", 150.0))
	efeito("corte", pos() + Vector2(0, -12), Vector2.RIGHT, raio * 2.0)
	Events.screen_shake.emit(3.0)
	# Formar Quadrado (Guarda do Forte): o giro prende a atencao e fecha a guarda
	var q := "formar_quadrado"
	if _talento(q) > 0:
		for a in alvos:
			if is_instance_valid(a) and a.alive:
				a.aplicar_estado("provocado", _f(q, "provoca", 2.0), 0.0, p)
		p.aplicar_estado("protegido", _f(q, "duracao", 3.0), _f(q, "protegido", 0.1), p)

## Broquelada: pancada de broquel que atordoa e provoca (chefes e elites nao atordoam).
func _broquelada(dir: Vector2) -> bool:
	if not _pagar("broquelada"):
		return false
	_trocar_arma("espada")
	golpe(dir, 0.3, 0.42)
	preparo("guarda", mao(dir), dir, 58, 0.09)
	_broquelada_contato(dir)
	return true

func _broquelada_contato(dir: Vector2) -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "broquelada"
	var alvos := _mais_perto(Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 75.0), 0.85, TEAM_ALVO), pos())
	alvos = alvos.slice(0, _i(id, "alvos", 1))
	_ferir(alvos, _dano_hab(id), pos(), _f(id, "empurrao", 160.0))
	for a in alvos:
		if not is_instance_valid(a) or not a.alive:
			continue
		if not a.resiste_controle:
			a.aplicar_estado("atordoado", _f(id, "atordoa", 0.8), 0.0, p)
		a.aplicar_estado("provocado", _f(id, "provoca", 3.0), 0.0, p)
		if a.has_method("interromper"):
			a.call("interromper")
	efeito("repulsao", pos() + dir * 40.0 + Vector2(0, -22), dir, 80)
	Events.screen_shake.emit(3.0)

## Tempera de Campo: Lume no fio por alguns segundos (o Talho causa dano de Lume a mais).
func _tempera_de_campo(dir: Vector2) -> bool:
	var id := "tempera_de_campo"
	if not _pagar(id):
		return false
	_tempera_t = _f(id, "duracao", 5.0)
	golpe(dir, 0.3, 0.3)
	preparo("feixe", mao(dir), dir, 58, 0.12)
	efeito("feixe", mao(dir) + dir * 22.0, dir, 84)
	_dissipar(_tempera_fx)
	_tempera_fx = Fx.manter(p, "feixe", mao(dir), dir, 46.0, 600.0, COR_LUME)
	Fx.texto(mundo(), _acima(), "Têmpera", COR_LUME)
	return true

# --- Cavaleiro ------------------------------------------------------------------------
## Carga do Sertao: aviso em linha, galope que atravessa e derruba (cavalo ainda sem arte:
## o galope usa o eco do passo e a poeira do rolamento).
func _carga_do_sertao(dir: Vector2) -> bool:
	var id := "carga_do_sertao"
	if not p.pode_andar() or not _pagar(id):
		return false
	_trocar_arma("lanca")
	var dur := _f(id, "duracao", 0.4)
	var dist := _f(id, "velocidade", 640.0) * dur
	golpe(dir, 0.25, 0.7)
	_lento_t = 0.25
	_ocupado = 0.25
	preparo("rolamento", pos() + Vector2(0, -11), dir, 64, 0.25)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = dist
	t.half_width = _f(id, "largura", 36.0)
	t.duration = 0.25
	t.color = cor()
	t.on_fire = func(): _galope(dir, 1.0)
	p.add_child(t)
	return true

func _galope(dir: Vector2, fator: float) -> void:
	if not _segue():
		return
	var id := "carga_do_sertao"
	var dur := _f(id, "duracao", 0.4)
	_carga = true
	_carga_dir = dir
	_carga_atingidos = {}
	_carga_dano = int(round(_dano_hab(id) * fator))
	_poeira_t = 0.0
	_atravessar(true)
	p._dash(dir, _f(id, "velocidade", 640.0), dur, false)
	p.aplicar_estado("firme", dur + 0.05, 0.0, p)
	p.animar_ataque(dur)
	efeito("rolamento", pos() - dir * 22.0 + Vector2(0, -12), dir, 110)
	await arvore().create_timer(dur, false).timeout
	_carga = false
	if not is_instance_valid(p):
		return
	_atravessar(false)
	if fator >= 1.0 and _f(id, "volta", 0.0) > 0.0 and p.alive:
		_ocupado = 0.2
		await arvore().create_timer(0.12, false).timeout
		if is_instance_valid(p):
			_galope(-dir, _f(id, "volta", 0.6))

func _tick_carga(delta: float) -> void:
	if not _carga:
		return
	var id := "carga_do_sertao"
	_poeira_t -= delta
	if _poeira_t <= 0.0:
		_poeira_t = 0.08
		efeito("rolamento", pos() - _carga_dir * 18.0 + Vector2(0, -10), _carga_dir, 80)
	var largura := _f(id, "largura", 36.0)
	for a in Combat.actors_of(arvore(), TEAM_ALVO):
		if _carga_atingidos.has(a) or a.global_position.distance_to(pos()) > largura + a.hit_radius:
			continue
		_carga_atingidos[a] = true
		var lado := _carga_dir.orthogonal() * signf(_carga_dir.orthogonal().dot(a.global_position - pos()) + 0.01)
		_ferir([a], _carga_dano, a.global_position - lado * 20.0 - _carga_dir * 10.0, _f(id, "empurrao", 220.0))
		if a.alive:
			a.aplicar_estado("derrubado", _f(id, "derruba", 0.5), 0.0, p)
		efeito("repulsao", a.global_position + Vector2(0, -22), lado, 70)
		Events.screen_shake.emit(3.0)

## Arranque de Sela (Espaco): arranque curto sem invulnerabilidade, firme, que empurra.
func _arranque_de_sela(dir: Vector2) -> bool:
	var id := "arranque_de_sela"
	if not p.pode_andar() or not _pagar(id):
		return false
	_espaco_usado()
	var dur := _f(id, "duracao", 0.2)
	preparo("rolamento", pos() + Vector2(0, -11), dir, 64, 0.12)
	_atravessar(true)
	p._dash(dir, _f(id, "velocidade", 600.0), dur, false)
	p.aplicar_estado("firme", dur + 0.05, 0.0, p)
	efeito("rolamento", pos() - dir.normalized() * 22.0 + Vector2(0, -12), dir, 95)
	_arranque_t = dur
	_arranque_dir = dir
	_arranque_atingidos = {}
	return true

func _tick_arranque(delta: float) -> void:
	if _arranque_t <= 0.0:
		return
	_arranque_t -= delta
	var id := "arranque_de_sela"
	for a in Combat.actors_of(arvore(), TEAM_ALVO):
		if _arranque_atingidos.has(a) or a.global_position.distance_to(pos()) > 34.0 + a.hit_radius:
			continue
		_arranque_atingidos[a] = true
		a.knockback += Combat.empurrao(pos() - _arranque_dir * 24.0, a, _f(id, "empurrao", 380.0) * _mult_empurrao())
		if _sim(id, "interrompe") and a.has_method("interromper"):
			a.call("interromper")
		efeito("repulsao", a.global_position + Vector2(0, -20), (a.global_position - pos()).normalized(), 60)
	if _arranque_t <= 0.0:
		_atravessar(false)

## Atravessa inimigos (galope, arranque, Andanca) e volta a colidir depois.
func _atravessar(sim: bool) -> void:
	if not is_instance_valid(p):
		return
	if sim:
		if _mascara < 0:
			_mascara = p.collision_mask
		p.collision_mask = _mascara & ~Combat.LAYER_INIMIGO
	elif _mascara >= 0:
		p.collision_mask = _mascara
		_mascara = -1

## Argolinha: estocada longa de lanca; o primeiro alvo leva critico.
func _argolinha(dir: Vector2) -> bool:
	if not _pagar("argolinha"):
		return false
	_trocar_arma("lanca")
	golpe(dir, 0.38, 0.5)
	preparo("estocada", mao(dir), dir, 58, 0.09)
	_argolinha_contato(dir)
	return true

func _argolinha_contato(dir: Vector2) -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "argolinha"
	var alcance := _f(id, "alcance", 230.0)
	var alvos := _mais_perto(Combat.alvos_linha(arvore(), pos(), dir, alcance, _f(id, "meia_largura", 14.0), TEAM_ALVO), pos())
	var d := _dano_hab(id)
	if not alvos.is_empty():
		var primeiro = alvos[0]
		_ferir([primeiro], d, pos(), _f(id, "empurrao", 120.0), true, true)
		_ferir(alvos.slice(1), d, pos(), _f(id, "empurrao", 120.0))
		if _f(id, "devolve", 0.0) > 0.0 and is_instance_valid(primeiro) and not primeiro.alive:
			var c: Array = p._cd(id)
			c[0] = float(c[0]) * (1.0 - _f(id, "devolve", 0.5))
	efeito("estocada", pos() + dir * alcance * 0.52 + Vector2(0, -23), dir, alcance * 1.05)

## Talho de Montante: preparo lento com aviso em cone e golpe largo que derruba.
func _talho_de_montante(dir: Vector2) -> bool:
	var id := "talho_de_montante"
	if not _pagar(id):
		return false
	_trocar_arma("montante")
	var prep := _f(id, "preparo", 0.35)
	golpe(dir, prep + 0.25, prep + 0.4)
	_ocupado = prep + 0.15
	_lento_t = prep + 0.1
	preparo("corte", mao(dir), dir, 70, prep)
	var t := Telegraph.new()
	t.shape = "cone"
	t.dir = dir
	t.radius = _f(id, "alcance", 120.0)
	t.half_angle = _f(id, "meio_angulo", 1.1)
	t.duration = prep
	t.color = cor()
	t.on_fire = func(): _montante_contato(dir)
	p.add_child(t)
	return true

func _montante_contato(dir: Vector2) -> void:
	if not _segue():
		return
	var id := "talho_de_montante"
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 120.0), _f(id, "meio_angulo", 1.1), TEAM_ALVO)
	_ferir(alvos, _dano_hab(id), pos(), _f(id, "empurrao", 240.0))
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("derrubado", _f(id, "derruba", 0.6), 0.0, p)
	efeito("corte", pos() + dir * 55.0 + Vector2(0, -20), dir, 190)
	efeito("repulsao", pos() + dir * 85.0 + Vector2(0, -12), dir, 110)
	Events.screen_shake.emit(6.0)

## Arsenal Vivo (Mestre das Armas): espada, lanca, montante e sabre sem pausa.
func _arsenal_vivo(dir: Vector2) -> bool:
	if not _pagar("arsenal_vivo"):
		return false
	_ocupado = 0.75
	golpe(dir, 0.2, 0.8)
	preparo("corte", mao(dir), dir, 58, 0.09)
	_arsenal_sequencia(dir)
	return true

func _arsenal_sequencia(dir: Vector2) -> void:
	var id := "arsenal_vivo"
	var armas := ["espada", "lanca", "montante", "sabre"]
	for i in 4:
		var ok: bool = await _depois(0.09 if i == 0 else 0.18)
		if not ok:
			break
		var d := _dano_hab(id)
		p.face(dir)
		p.animar_ataque(0.16)
		match i:
			0:
				_ferir(Combat.alvos_cone(arvore(), pos(), dir, 95.0, 0.95, TEAM_ALVO), d, pos(), 100.0)
				efeito("corte", pos() + dir * 45.0 + Vector2(0, -23), dir, 110)
			1:
				_ferir(Combat.alvos_linha(arvore(), pos(), dir, 160.0, 16.0, TEAM_ALVO), d, pos(), 120.0)
				efeito("estocada", pos() + dir * 84.0 + Vector2(0, -23), dir, 168)
			2:
				var alvos := Combat.alvos_circulo(arvore(), pos(), 110.0, TEAM_ALVO)
				_ferir(alvos, d, pos(), 220.0)
				if _f(id, "derruba", 0.0) > 0.0:
					for a in alvos:
						if is_instance_valid(a) and a.alive:
							a.aplicar_estado("derrubado", _f(id, "derruba", 0.6), 0.0, p)
				efeito("corte", pos() + Vector2(0, -12), Vector2.RIGHT, 220)
				Events.screen_shake.emit(5.0)
			3:
				_ferir(Combat.alvos_cone(arvore(), pos(), dir, 90.0, 1.1, TEAM_ALVO), d, pos(), 90.0)
				efeito("corte", pos() + dir * 40.0 + Vector2(0, -23), dir, 96)
		_trocar_arma(armas[i], i == 3)
	_ocupado = 0.0

## Toque de Corneta (General): ataque para o General, resistencia para o grupo.
func _toque_de_corneta(dir: Vector2) -> bool:
	var id := "toque_de_corneta"
	if not _pagar(id):
		return false
	golpe(dir, 0.45, 0.45)
	preparo("repulsao", mao(dir), dir, 58, 0.12)
	var dur := _f(id, "duracao", 6.0)
	for a in aliados(pos(), _f(id, "raio", 260.0)):
		a.aplicar_estado("protegido", dur, _f(id, "resistencia", 0.1), p)
		if _sim(id, "limpa"):
			a.remover_estado("lento")
			a.remover_estado("atordoado")
	_corneta_t = dur
	_rajada(pos(), 150.0)
	Fx.texto(mundo(), _acima(), "Toque de Corneta", COR_METAL)
	Events.screen_shake.emit(3.0)
	return true

## Estandarte Fincado (General): empurra em volta e fortalece quem fica perto dele.
func _estandarte_fincado(dir: Vector2) -> bool:
	var id := "estandarte_fincado"
	if not _pagar(id):
		return false
	golpe(dir, 0.35, 0.4)
	var onde := pos() + dir * 28.0
	var velho = _estandarte.get_ref() if _estandarte != null else null
	if velho != null and is_instance_valid(velho):
		velho.recolher()
	var e := ESTANDARTE.new()
	e.duracao = _f(id, "duracao", 8.0)
	e.raio = _f(id, "raio", 150.0)
	e.cor = cor()
	e.aura = _aura_estandarte
	mundo().add_child(e)
	e.global_position = onde
	_estandarte = weakref(e)
	var raio := _f(id, "raio_fincada", 110.0)
	_ferir(Combat.alvos_circulo(arvore(), onde, raio, TEAM_ALVO), _dano_hab(id), onde, _f(id, "empurrao", 320.0))
	efeito("circulo", onde + Vector2(0, -8), Vector2.RIGHT, raio * 2.0)
	_rajada(onde, raio)
	Events.screen_shake.emit(4.0)
	return true

func _aura_estandarte(centro: Vector2, raio: float) -> void:
	if not is_instance_valid(p):
		return
	var id := "estandarte_fincado"
	var defesa := _f(id, "defesa", 0.0)
	if defesa > 0.0:
		for a in aliados(centro, raio):
			a.aplicar_estado("protegido", 0.4, defesa, p)
	var lento := _f(id, "lento", 0.0)
	if lento > 0.0:
		for a in Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO):
			a.aplicar_estado("lento", 0.4, lento, p)

# --- Errante --------------------------------------------------------------------------
## Andanca (Espaco): passos invulneraveis na direcao do mouse, cortando no caminho.
func _andanca(dir: Vector2) -> bool:
	if not p.pode_andar() or not _pagar("andanca"):
		return false
	_espaco_usado()
	_andanca_passos(dir)
	return true

func _andanca_passos(dir: Vector2) -> void:
	var id := "andanca"
	var passos := _i(id, "passos", 2)
	var passo := _f(id, "passo", 56.0)
	var d := _dano_hab(id)
	var acertou := false
	_ocupado = passos * 0.13 + 0.05
	_atravessar(true)
	for i in passos:
		if not _segue() or not p.pode_andar():
			break
		var de := pos()
		p._dash(dir, passo / 0.09, 0.09, true)
		p.animar_ataque(0.12)
		await arvore().create_timer(0.09, false).timeout
		if not is_instance_valid(p) or not p.alive:
			break
		var alvos := Combat.alvos_linha(arvore(), de - dir * 10.0, dir, passo + 30.0, _f(id, "largura", 40.0), TEAM_ALVO)
		if _ferir(alvos, d, de, 110.0) > 0:
			acertou = true
			ganhar(_f("folego_de_estrada", "folego_passo", 0.0) if grau("folego_de_estrada") > 0 else 0.0)
		efeito("corte", pos() + dir * 18.0 + Vector2(0, -23), dir, 96)
		await arvore().create_timer(0.04, false).timeout
	_atravessar(false)
	_ocupado = 0.0
	if not acertou:
		recurso = maxf(0.0, recurso - _custo_passo(_f(id, "folego", 8.0)))

## Corte de Vereda: talho largo de sabre; Folego por alvo e sangramento no grau 3.
func _corte_de_vereda(dir: Vector2) -> bool:
	if not _pagar("corte_de_vereda"):
		return false
	_tecnica(dir, "corte")
	_vereda_contato(dir)
	return true

func _vereda_contato(dir: Vector2) -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "corte_de_vereda"
	var alcance := _f(id, "alcance", 118.0)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alcance, _f(id, "meio_angulo", 1.3), TEAM_ALVO)
	var n := _ferir(alvos, _dano_hab(id), pos(), _f(id, "empurrao", 140.0))
	ganhar(n * _f(id, "folego_por_alvo", 5.0))
	var sangra := _f(id, "sangra", 0.0) * mult(id)
	if sangra > 0.0:
		for a in alvos:
			if is_instance_valid(a) and a.alive:
				a.aplicar_estado("sangrando", _f(id, "sangra_t", 3.0), sangra, p)
	efeito("corte", pos() + dir * 52.0 + Vector2(0, -23), dir, alcance * 1.5)

## Aparo de Sabre: janela curta; o golpe que chega e aparado e vira contra-corte.
func _aparo_de_sabre(dir: Vector2) -> bool:
	var id := "aparo_de_sabre"
	if not _pagar(id):
		return false
	var janela := _f(id, "janela", 0.4)
	_aparo_t = janela
	golpe(dir, 0.15, janela + 0.1)
	_dissipar(_aparo_fx)
	_aparo_fx = Fx.manter(p, "guarda", pos() + dir * 15.0 + Vector2(0, -28), dir, 80.0, janela + 0.2, cor())
	return true

func _aparo_sabre(fonte: Node) -> void:
	var id := "aparo_de_sabre"
	_aparo_t = 0.0
	_dissipar(_aparo_fx)
	_aparo_fx = null
	var dir := _frente()
	if fonte != null and is_instance_valid(fonte) and fonte is Node2D:
		var to := (fonte as Node2D).global_position - pos()
		if to.length() > 1.0:
			dir = to.normalized()
	p.face(dir)
	p.animar_ataque(0.2)
	var desafiado := _desafiado_ativo()
	var d := _dano_hab(id)
	for a in Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 95.0), 0.9, TEAM_ALVO):
		var certo: bool = _sim("desafio_de_honra", "contra_critico") and a == desafiado
		_ferir([a], d, pos(), 120.0, true, certo)
	ganhar(_f(id, "folego", 0.0))
	efeito("guarda", pos() + dir * 16.0 + Vector2(0, -28), dir, 96)
	efeito("corte", pos() + dir * 42.0 + Vector2(0, -23), dir, 112)
	Fx.texto(mundo(), _acima(), "Aparo!", COR_METAL)
	if fonte != null and desafiado != null and fonte == desafiado:
		_zerar_recarga(id)

## Ponto Final (Duelista): punhal no alvo mais perto; executa com pouca vida.
func _ponto_final(dir: Vector2) -> bool:
	if not _pagar("ponto_final"):
		return false
	_tecnica(dir, "estocada")
	_ponto_final_contato(dir)
	return true

func _ponto_final_contato(dir: Vector2) -> void:
	var ok: bool = await _depois(0.09)
	if not ok:
		return
	var id := "ponto_final"
	var alvos := _mais_perto(Combat.alvos_cone(arvore(), pos(), dir, _f(id, "alcance", 95.0), 0.8, TEAM_ALVO), pos())
	if alvos.is_empty():
		efeito("estocada", pos() + dir * 50.0 + Vector2(0, -23), dir, 90)
		return
	var a = alvos[0]
	var d := _dano_hab(id)
	var executa := float(a.hp) <= float(a.max_hp) * _f(id, "limite", 0.15)
	if executa:
		if a.resiste_controle:
			d = int(round(d * _f(id, "chefe", 3.0)))
		else:
			d = maxi(d, int(a.hp))
		Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 10), "Ponto Final", COR_METAL, 15)
	_ferir([a], d, pos(), 120.0, not executa)
	efeito("estocada", a.global_position + Vector2(0, -24) - dir * 20.0, dir, 96)
	if executa:
		efeito("repulsao", a.global_position + Vector2(0, -24), dir, 90)
		Events.screen_shake.emit(5.0)
	if _sim(id, "zera") and is_instance_valid(a) and not a.alive:
		_zerar_recarga(id)

## Desafio de Honra (Duelista): marca o inimigo mais perto do mouse para o duelo.
func _desafio_de_honra(dir: Vector2, alvo: Vector2) -> bool:
	var id := "desafio_de_honra"
	var alcance := _f(id, "alcance", 320.0)
	var escolhido: Actor = null
	var melhor := INF
	for a in Combat.actors_of(arvore(), TEAM_ALVO):
		if a.global_position.distance_to(pos()) > alcance:
			continue
		var dist: float = a.global_position.distance_to(alvo)
		if dist < melhor:
			melhor = dist
			escolhido = a
	if escolhido == null:
		if p.estado_recarga(id).pronta:
			Events.toast.emit("Nenhum adversário ao alcance do desafio.")
		return false
	if not _pagar(id):
		return false
	var dur := _f(id, "duracao", 10.0)
	escolhido.aplicar_estado("marcado", dur, _f(id, "marca", 0.1), p)
	_desafiado = weakref(escolhido)
	var para := (escolhido.global_position - pos()).normalized()
	if para == Vector2.ZERO:
		para = dir
	golpe(para, 0.3, 0.5)
	preparo("estocada", mao(para), para, 58, 0.12)
	Fx.manter(escolhido, "circulo", escolhido.global_position + Vector2(0, -4), Vector2.RIGHT, 64.0, dur, cor())
	Fx.texto(mundo(), escolhido.global_position + Vector2(0, -escolhido.altura() - 10), "Desafiado", COR_METAL)
	return true

## Teimosia (Sobrevivente): nao morre, nada empurra e o dano causado vira cura.
func _teimosia(dir: Vector2) -> bool:
	var id := "teimosia"
	if not _pagar(id):
		return false
	var dur := _f(id, "duracao", 4.0)
	_teimosia_t = dur
	p.aplicar_estado("firme", dur, 0.0, p)
	golpe(dir, 0.3, 0.3)
	efeito("ignicao", pos() + Vector2(0, -20), Vector2.UP, 110)
	_dissipar(_teimosia_fx)
	_teimosia_fx = Fx.manter(p, "ignicao", pos() + Vector2(0, -6), Vector2.UP, 70.0, dur, cor())
	Fx.texto(mundo(), _acima(), "Teimosia", cor())
	return true

# --- supremas (tecla Z, nivel 20; uma por vertente) --------------------------------------
## As supremas nao gastam Folego e, depois do preparo, nao sao interrompidas: so a queda do
## jogador (ou o kit remontado) cancela o que falta, pelo _sup_serial.

## Aviso em circulo preso ao corpo: segue o Espadachim durante o preparo.
func _aviso_no_corpo(raio: float, duracao: float, ao_disparar: Callable, c: Color) -> void:
	var t := Telegraph.new()
	t.shape = "circle"
	t.radius = raio
	t.duration = duracao
	t.color = c
	t.on_fire = ao_disparar
	p.add_child(t)

func _suprema_viva(serial: int) -> bool:
	return serial == _sup_serial and is_instance_valid(p) and p.alive

## Pedra e Cal (Guarda do Forte): crava o broquel como a muralha do forte. Pancada em volta
## (dano, atordoa, provoca), area de alguns segundos (Espadachim e aliados protegidos,
## inimigos lentos) e, no fim, a muralha cai para a frente e derruba.
func _pedra_e_cal(dir: Vector2) -> bool:
	var id := "pedra_e_cal"
	if not _pagar(id):
		return false
	var prep := _f(id, "preparo", 0.4)
	_ocupado = prep + 0.1
	_lento_t = prep
	golpe(dir, prep + 0.2, prep + 0.3)
	preparo("guarda", mao(dir), dir, 72, prep)
	Fx.texto(mundo(), _acima(), "Pedra e Cal", COR_METAL, 15)
	var serial := _sup_serial
	_aviso_no_corpo(_f(id, "raio", 150.0), prep, func(): _pedra_e_cal_crava(serial, dir), COR_METAL)
	return true

func _pedra_e_cal_crava(serial: int, dir: Vector2) -> void:
	if not _suprema_viva(serial):
		return
	var id := "pedra_e_cal"
	var centro := pos()
	var raio := _f(id, "raio", 150.0)
	var alvos := Combat.alvos_circulo(arvore(), centro, raio, TEAM_ALVO)
	_ferir(alvos, _dano_hab(id), centro, _f(id, "empurrao", 240.0))
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("atordoado", _f(id, "atordoa", 1.0), 0.0, p)
			a.aplicar_estado("provocado", _f(id, "provoca", 4.0), 0.0, p)
	var dur := _f(id, "duracao", 6.0)
	p.aplicar_estado("firme", dur, 0.0, p)
	_muralha_t = dur
	_muralha_tick = 0.0
	_muralha_centro = centro
	_dissipar(_muralha_fx)
	_muralha_fx = Fx.manter(mundo(), "circulo", centro + Vector2(0, -4), Vector2.RIGHT, raio * 2.0, dur, COR_METAL)
	efeito("circulo", centro + Vector2(0, -8), Vector2.RIGHT, raio * 2.0)
	efeito("guarda", centro + dir * 18.0 + Vector2(0, -26), dir, 110)
	_rajada(centro, raio)
	Events.screen_shake.emit(8.0)

## A area da muralha: renova a protecao de quem esta dentro e a lentidao dos inimigos a
## cada 0,25 s; quando acaba, a muralha cai na direcao do mouse.
func _tick_muralha(delta: float, inp: PlayerInput) -> void:
	if _muralha_t <= 0.0:
		return
	var id := "pedra_e_cal"
	_muralha_t -= delta
	_muralha_tick -= delta
	if _muralha_tick <= 0.0:
		_muralha_tick = 0.25
		var raio := _f(id, "raio", 150.0)
		for a in aliados(_muralha_centro, raio):
			a.aplicar_estado("protegido", 0.4, _f(id, "protegido", 0.3), p)
		for a in Combat.alvos_circulo(arvore(), _muralha_centro, raio, TEAM_ALVO):
			a.aplicar_estado("lento", 0.4, _f(id, "lento", 0.3), p)
	if _muralha_t <= 0.0:
		var dir := _frente()
		if inp != null and (inp.aim - pos()).length() > 8.0:
			dir = (inp.aim - pos()).normalized()
		_muralha_cai(dir)

func _muralha_cai(dir: Vector2) -> void:
	_dissipar(_muralha_fx)
	_muralha_fx = null
	if not is_instance_valid(p) or not p.alive:
		return
	var id := "pedra_e_cal"
	var alcance := _f(id, "alcance_final", 190.0)
	golpe(dir, 0.3, 0.4)
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alcance, _f(id, "meio_angulo", 1.2), TEAM_ALVO)
	_ferir(alvos, _dano_hab(id, "dano_final"), pos(), _f(id, "empurrao", 240.0) * 1.25)
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("derrubado", _f(id, "derruba", 1.0), 0.0, p)
	efeito("onda", pos() + dir * alcance * 0.45 + Vector2(0, -10), dir, alcance * 1.1)
	efeito("repulsao", pos() + dir * alcance * 0.6 + Vector2(0, -14), dir, 120)
	Events.screen_shake.emit(9.0)

## Fio da Navalha (Ponta e Fio): seis talhos de fio, de adversario em adversario, a passos
## curtos e invulneraveis, e a ponta no escolhido (o mais perto do mouse): critico certo e
## sangramento. Sem inimigo na area, os talhos e a estocada saem a frente.
func _fio_da_navalha(dir: Vector2, mira: Vector2) -> bool:
	var id := "fio_da_navalha"
	if not p.pode_andar() or not _pagar(id):
		return false
	var prep := _f(id, "preparo", 0.25)
	_ocupado = prep + _i(id, "golpes", 6) * 0.11 + 0.4
	_lento_t = prep
	golpe(dir, prep + 0.1, prep + 0.2)
	preparo("estocada", mao(dir), dir, 64, prep)
	Fx.texto(mundo(), _acima(), "Fio da Navalha", COR_PRATA, 15)
	var serial := _sup_serial
	_aviso_no_corpo(_f(id, "raio", 220.0), prep, func(): _quebra_sequencia(serial, dir, mira), COR_PRATA)
	return true

## Passo curto e invulneravel ate perto do alvo (ou `sem` px a frente, sem alvo). Devolve a
## direcao do golpe.
func _passo_ate(alvo: Actor, dir: Vector2, sem: float) -> Vector2:
	var para := dir
	var dist := sem
	if alvo != null and is_instance_valid(alvo) and alvo.alive:
		var to: Vector2 = alvo.global_position - pos()
		if to.length() > 1.0:
			para = to.normalized()
		dist = clampf(to.length() - 26.0, 0.0, 130.0)
	p.face(para)
	if dist > 4.0 and p.pode_andar():
		p._dash(para, dist / 0.07, 0.07, true)
	return para

## Relogio da sequencia em tempo de jogo, somado quadro a quadro: espera ate `ate` segundos
## desde o comeco. Num quadro lento, os passos atrasados saem juntos no mesmo quadro, e a
## suprema dura o mesmo tempo de jogo em qualquer maquina. Com o jogo pausado (ficha, Esc)
## o process_frame continua chegando, mas o relogio nao anda.
func _esperar_ate(relogio: Array, ate: float, serial: int) -> bool:
	while float(relogio[0]) < ate:
		await arvore().process_frame
		if not _suprema_viva(serial):
			return false
		if arvore().paused:
			continue
		relogio[0] = float(relogio[0]) + p.get_process_delta_time()
	return _suprema_viva(serial)

func _quebra_sequencia(serial: int, dir: Vector2, mira: Vector2) -> void:
	if not _suprema_viva(serial):
		return
	var id := "fio_da_navalha"
	var raio := _f(id, "raio", 220.0)
	var lista := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO)
	lista.sort_custom(func(a, b): return a.global_position.distance_squared_to(mira) < b.global_position.distance_squared_to(mira))
	var escolhido: Actor = lista[0] if not lista.is_empty() else null
	var d := _dano_hab(id)
	var golpes := _i(id, "golpes", 6)
	var relogio := [0.0]
	_atravessar(true)
	for i in golpes:
		# passo ate o proximo adversario (alterna entre os que ainda estao de pe)
		if not await _esperar_ate(relogio, i * 0.11, serial):
			return
		var vivos := lista.filter(func(a): return is_instance_valid(a) and a.alive)
		var alvo: Actor = vivos[i % vivos.size()] if not vivos.is_empty() else null
		var para := _passo_ate(alvo, dir, 40.0)
		p.animar_ataque(0.1)
		# o talho, quando o passo chega
		if not await _esperar_ate(relogio, i * 0.11 + 0.07, serial):
			return
		if alvo != null and is_instance_valid(alvo) and alvo.alive:
			_ferir([alvo], d, pos(), 90.0)
			efeito("corte", alvo.global_position + Vector2(0, -24), para, 92)
		else:
			_ferir(Combat.alvos_cone(arvore(), pos(), para, 95.0, 0.9, TEAM_ALVO), d, pos(), 90.0)
			efeito("corte", pos() + para * 42.0 + Vector2(0, -23), para, 92)
		Events.screen_shake.emit(2.0)
	# a ponta: no escolhido ou, se ele caiu, no mais perto que ainda esta de pe
	if not await _esperar_ate(relogio, golpes * 0.11, serial):
		return
	var final: Actor = escolhido if escolhido != null and is_instance_valid(escolhido) and escolhido.alive else null
	if final == null:
		var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, raio, 1)
		final = perto[0] if not perto.is_empty() else null
	var para := _passo_ate(final, dir, 50.0)
	p.animar_ataque(0.2)
	preparo("estocada", mao(para), para, 64, 0.08)
	if not await _esperar_ate(relogio, golpes * 0.11 + 0.08, serial):
		return
	var atingidos: Array = []
	if final != null and is_instance_valid(final) and final.alive:
		atingidos = [final]
	else:
		atingidos = Combat.alvos_linha(arvore(), pos(), para, _f(id, "alcance_final", 160.0), 18.0, TEAM_ALVO)
	_ferir(atingidos, _dano_hab(id, "dano_final"), pos(), 200.0, true, true)
	var sangra := _f(id, "sangra", 15.0) * mult(id)
	for a in atingidos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado("sangrando", _f(id, "sangra_t", 4.0), sangra, p)
	var onde := pos() + para * 80.0
	if final != null and is_instance_valid(final):
		onde = final.global_position
	efeito("estocada", onde + Vector2(0, -24) - para * 30.0, para, 150)
	efeito("repulsao", onde + Vector2(0, -24), para, 104)
	Fx.texto(mundo(), onde + Vector2(0, -60), "Ponta!", COR_PRATA, 15)
	Events.screen_shake.emit(8.0)
	_atravessar(false)
	_ocupado = 0.0

# --- testes ---------------------------------------------------------------------------
## Habilidades que mostram o efeito em outro gesto: bencaos do Talho (Tempera, Teimosia)
## e o Aparo de Sabre (precisa de um golpe chegando).
func teste_habilidade(id: String, alvo: Vector2) -> bool:
	var perto := Combat.nearest(arvore(), pos(), TEAM_ALVO, 400.0, 1)
	var dir := (alvo - pos()).normalized()
	if not perto.is_empty():
		dir = (perto[0].global_position - pos()).normalized()
	match id:
		"tempera_de_campo", "teimosia":
			if not p.usar_habilidade(id, dir, dir, alvo):
				return false
			_teste_talhos(dir)
			return true
		"aparo_de_sabre":
			if not p.usar_habilidade(id, dir, dir, alvo):
				return false
			if not perto.is_empty():
				p.take_damage(20, perto[0])
			return true
	return false

func _teste_talhos(dir: Vector2) -> void:
	for i in 4:
		await arvore().create_timer(0.4, false).timeout
		if not is_instance_valid(p) or not p.alive:
			return
		basico(dir, PlayerInput.new())

# --- HUD e ficha ---------------------------------------------------------------------
## Folego no painel de estado: azul de Lume com a Tempera; no Mestre das Armas, a arma.
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 7))
	c.draw_rect(barra.grow(1.0), Color("#927c58"))
	c.draw_rect(barra, Color("#0e2227"))
	var cor_barra := COR_LUME if _tempera_t > 0.0 else cor()
	c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(recurso / maxf(1.0, recurso_max()), 0, 1), barra.size.y)), cor_barra)
	for i in [1, 2, 3]:
		c.draw_rect(Rect2(barra.position + Vector2(barra.size.x * i / 4.0, 0), Vector2(1, barra.size.y)), Color(0, 0, 0, 0.35))
	var rotulo := "%s %d" % [recurso_nome(), floori(recurso)]
	if grau("troca_de_guarda") > 0:
		rotulo = "%d · %s" % [floori(recurso), NOMES_ARMAS.get(_arma, "")]
	var cor_rotulo := COR_METAL if _resposta_t > 0.0 else Color("#a8c6b9")
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(barra.size.x + 8, 10), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, cor_rotulo)

## Faixa do broquel (zona dourada do aparo e da resposta), a resposta pronta ou o aparo.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	if _guarda:
		var total := _f("folego_de_cadete", "faixa_total", 0.9)
		var marcador := clampf(_guarda_t / total, 0.0, 1.0)
		var passou := _guarda_t > _faixa_ate()
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * marcador, r.size.y)), Color(cor(), 0.35))
		var zona := Rect2(r.position + Vector2(r.size.x * _faixa_de() / total, 0), Vector2(r.size.x * (_faixa_ate() - _faixa_de()) / total, r.size.y))
		c.draw_rect(zona, Color(COR_METAL, 0.45) if passou else COR_METAL)
		c.draw_rect(Rect2(r.position.x + r.size.x * marcador - 2, r.position.y - 3, 4, r.size.y + 6), Color.WHITE)
		return true
	if _resposta_t > 0.0:
		var f := _resposta_t / maxf(0.01, _f("folego_de_cadete", "resposta_janela", 1.2))
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), COR_METAL)
		return true
	if _aparo_t > 0.0:
		var f := _aparo_t / maxf(0.01, _f("aparo_de_sabre", "janela", 0.4))
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), Color("#dfe8ea"))
		return true
	if _muralha_t > 0.0:
		var f := _muralha_t / maxf(0.01, _f("pedra_e_cal", "duracao", 6.0))
		c.draw_rect(r.grow(1.0), Color("#927c58"))
		c.draw_rect(r, Color("#0e2227"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), COR_METAL)
		return true
	return false

func legenda_mecanica() -> String:
	if _guarda:
		if _resposta_cd > 0.0:
			return "R   Broquel: apare na faixa dourada (resposta em %.1f s)" % _resposta_cd
		return "R   Broquel: solte na faixa dourada"
	if _resposta_t > 0.0:
		return "Resposta pronta: ataque"
	if _aparo_t > 0.0:
		return "Aparo de Sabre"
	if _muralha_t > 0.0:
		return "Pedra e Cal: a muralha cai para o lado do mouse em %.1f s" % _muralha_t
	return ""

func texto_ficha() -> String:
	return "Fôlego %d de %d. Broquel (R): -%d%% do dano de frente; aparo e resposta na faixa de %.2f a %.2f s (uma resposta a cada %.1f s)." % [
		floori(recurso), int(recurso_max()), int(_f("folego_de_cadete", "guarda", 0.5) * 100.0), _faixa_de(), _faixa_ate(),
		_f("folego_de_cadete", "resposta_recarga", 2.5)]
