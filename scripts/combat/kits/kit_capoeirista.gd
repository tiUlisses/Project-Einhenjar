extends Kit
## Corpo a corpo da Roda da Estiva. O equipamento pertence ao próprio ator e é
## consultado a cada sequência para que vestir ou guardar a navalha funcione no cais.

const BASICO := "jogo_de_dentro"
const GINGA := "ginga_da_roda"

var _proximo_golpe := 0.0
var _sequencia := 0
var _janela_combo := 0.0
var _ginga_cd := 0.0
var _resposta := 0.0
var _base_esquerda := false
var _golpe_com_navalha := false

func configurar() -> void:
	_proximo_golpe = 0.0
	_sequencia = 0
	_janela_combo = 0.0
	_ginga_cd = 0.0
	_resposta = 0.0
	_base_esquerda = false
	_golpe_com_navalha = false

func ao_cair() -> void:
	configurar()

func arma_em_punho() -> bool:
	return _resposta > 0.0 or p.tem_estado("protegido")

func mostrar_arma_na_pose(atacando: bool) -> bool:
	return p.tem_navalha() and (not atacando or _golpe_com_navalha)

func alcance_basico() -> float:
	return float(param(BASICO, "alcance", 81.0))

func tick(delta: float, inp: PlayerInput) -> void:
	_proximo_golpe = maxf(0.0, _proximo_golpe - delta)
	_janela_combo = maxf(0.0, _janela_combo - delta)
	_ginga_cd = maxf(0.0, _ginga_cd - delta)
	_resposta = maxf(0.0, _resposta - delta)
	if _janela_combo <= 0.0:
		_sequencia = 0
	if inp.just("recarregar") and p.pode_agir():
		_trocar_base()

func _trocar_base() -> void:
	if _ginga_cd > 0.0 or grau(GINGA) == 0:
		return
	_base_esquerda = not _base_esquerda
	_ginga_cd = float(param(GINGA, "recarga", 1.8))
	_resposta = float(param(GINGA, "janela", 1.1))
	var extra := float(param("ouvido_da_roda", "ganho", 0)) if grau("ouvido_da_roda") > 0 else 0.0
	ganhar(float(param(GINGA, "ganho", 12)) + extra)
	efeito("rolamento", pos() + Vector2(0, -9), Vector2.LEFT if _base_esquerda else Vector2.RIGHT, 55.0)
	praticou()

func teste_mecanica() -> void:
	_trocar_base()

func basico(dir: Vector2, _inp: PlayerInput) -> void:
	if _proximo_golpe > 0.0 or grau(BASICO) == 0:
		return
	_proximo_golpe = float(param(BASICO, "intervalo", 0.33)) / float(p.st.cadencia)
	_janela_combo = float(param(BASICO, "janela", 0.95))
	_sequencia = (_sequencia % 3) + 1
	var finalizado := _sequencia == 3
	var navalha := finalizado and p.tem_navalha()
	var d := dano(BASICO, "dano_final" if finalizado else "dano")
	if _resposta > 0.0:
		d = roundi(d * (1.0 + float(param(GINGA, "bonus", 0.3))))
		_resposta = 0.0
	_golpe_com_navalha = navalha
	golpe(dir, minf(_proximo_golpe, 0.30))
	var alvos := Combat.alvos_cone(arvore(), pos(), dir, alcance_basico(), float(param(BASICO, "abertura", 1.05)), TEAM_ALVO)
	var acertos := ferir(alvos, d, pos(), 55.0 if finalizado and not navalha else 0.0)
	if acertos > 0:
		ganhar(float(param(BASICO, "ganho", 9)))
		if navalha:
			_estado(alvos, "sangrando", float(param(BASICO, "duracao_sangramento", 2.0)), dano(BASICO, "sangramento"))
	efeito("corte" if navalha else "onda", mao(dir) + dir * 12, dir, 74.0 if finalizado else 53.0)

func usar(id: String, _acao: String, dir_mov: Vector2, dir: Vector2, _alvo: Vector2, _inp: PlayerInput) -> bool:
	match id:
		"role_da_estiva", "au_da_barra":
			if not p.pode_andar() or not pagar(id, float(param(id, "custo", 0))):
				return false
			p._dash(dir_mov, float(param(id, "velocidade")), float(param(id, "duracao")))
			efeito("rolamento", pos(), dir_mov, 88.0)
		"meia_lua_da_estiva", "bencao_do_cais", "repique_da_estiva", "rasteira_do_cais", "giro_do_terreiro":
			if not pagar(id, float(param(id, "custo", 0))):
				return false
			_golpe_de_corpo(dir, 0.38)
			var raio := float(param(id, "alcance"))
			var circular := id in ["repique_da_estiva", "giro_do_terreiro"]
			var alvos := Combat.alvos_circulo(arvore(), pos(), raio, TEAM_ALVO) if circular else Combat.alvos_cone(arvore(), pos(), dir, raio, float(param(id, "abertura", 1.1)), TEAM_ALVO)
			ferir(alvos, dano(id), pos(), float(param(id, "empurrao", 0.0)))
			var derruba := float(param(id, "derruba", 0.0))
			if derruba > 0:
				_estado(alvos, "derrubado", derruba)
			if id == "giro_do_terreiro":
				_proteger(id)
			efeito(String(Personagem.habilidade(id).efeito), pos() if circular else mao(dir), dir, raio * (2.0 if circular else 1.25))
		"chamada_de_benvinda", "roda_de_amparo":
			if not pagar(id, float(param(id, "custo", 0))):
				return false
			_golpe_de_corpo(dir, 0.3)
			_proteger(id)
			efeito("circulo", pos(), dir, float(param(id, "raio")) * 2)
		"eco_da_chamada":
			if not pronta(id):
				return false
			_estado(aliados(pos(), float(param(id, "raio"))), "apressado", float(param(id, "duracao")), float(param(id, "pressa")))
			ganhar(float(param(id, "ganho")))
			_golpe_de_corpo(dir, 0.3)
			efeito("prece", pos(), dir, 120.0)
		"cruz_da_mare":
			if not p.pode_andar() or not pagar(id, float(param(id, "custo"))):
				return false
			var alcance := float(param(id, "alcance"))
			var alvos := Combat.alvos_linha(arvore(), pos(), dir, alcance, float(param(id, "meia_largura")), TEAM_ALVO)
			ferir(alvos, dano(id), pos())
			_estado(alvos, "lento", float(param(id, "duracao")), float(param(id, "lento")))
			_golpe_de_corpo(dir, 0.35)
			efeito("estocada", mao(dir), dir, alcance)
			p._dash(dir, float(param(id, "velocidade")), float(param(id, "passo_t")), false)
		"negativa_da_mare":
			if not pronta(id):
				return false
			p.aplicar_estado("protegido", float(param(id, "duracao")), float(param(id, "protecao")), p)
			ganhar(float(param(id, "ganho")))
			efeito("guarda", pos() + Vector2(0, -15), dir, 72)
		"volta_do_mundo":
			if not pronta(id):
				return false
			_golpe_de_corpo(dir, 0.5)
			var raio := float(param(id, "alcance"))
			var alvos := Combat.alvos_cone(arvore(), pos(), dir, raio, 1.6, TEAM_ALVO)
			ferir(alvos, dano(id), pos(), 110.0)
			_estado(alvos, "vulneravel", float(param(id, "duracao")), float(param(id, "vulnerabilidade")))
			_resposta = float(param(id, "duracao"))
			_ginga_cd = 0.0
			efeito("corte", pos() + dir * 36.0 + Vector2(0, -18), dir, raio * 1.5)
		_:
			return false
	return true

func _golpe_de_corpo(dir: Vector2, segundos: float) -> void:
	_golpe_com_navalha = false
	golpe(dir, segundos)

func _estado(alvos: Array, estado: String, duracao: float, valor := 0.0) -> void:
	for a in alvos:
		if is_instance_valid(a) and a.alive:
			a.aplicar_estado(estado, duracao, valor, p)

func _proteger(id: String) -> void:
	var duracao := float(param(id, "duracao"))
	for aliado in aliados(pos(), float(param(id, "raio"))):
		aliado.aplicar_estado("protegido", duracao, float(param(id, "protecao")), p)
		if id == "roda_de_amparo":
			curar(aliado, dano(id, "cura"))

func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	var fracao := 1.0 - _ginga_cd / maxf(0.01, float(param(GINGA, "recarga", 1.8)))
	c.draw_rect(r, Color("#262d38"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * fracao, r.size.y)), cor())
	return true

func legenda_mecanica() -> String:
	if _resposta > 0.0:
		return "Ginga · próximo básico reforçado"
	if _ginga_cd > 0.0:
		return "Ginga · %.1f s" % _ginga_cd
	return "R · trocar a base"

func texto_ficha() -> String:
	return "Jogo de Dentro · %s\nR troca a base, recupera Cadência e reforça o próximo golpe." % ("navalha equipada" if p.tem_navalha() else "mãos livres")
