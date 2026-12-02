extends Kit
## Atirador. Recurso: Polvora (cargas na garrucha) com recarga ativa no R.
## Botao esquerdo atira; R recarrega, e R de novo na faixa dourada faz a recarga
## perfeita (as cargas saem reforcadas). Habilidades: data/classe_atirador.json.

signal municao_mudou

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

func configurar() -> void:
	atualizar()
	ammo = max_ammo

func atualizar() -> void:
	fire_delay = p.st.intervalo
	reload_time = p.st.tempo_recarga
	perfect_from = p.st.perfeita_de
	perfect_to = p.st.perfeita_ate
	max_ammo = maxi(1, p.st.cargas)
	ammo = mini(ammo, max_ammo)

func recurso_nome() -> String:
	return "Pólvora"

func recurso_max() -> float:
	return float(max_ammo)

func recurso_inicial() -> float:
	return float(max_ammo)

func arma_em_punho() -> bool:
	return reloading

func tick(delta: float, inp: PlayerInput) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	recurso = ammo
	if not reloading:
		if inp.just("recarregar"):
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
	if reloading or _fire_cd > 0.0:
		return
	if ammo <= 0:
		start_reload()
		return
	_fire_cd = fire_delay
	ammo -= 1
	golpe(dir, 0.2, 0.5)
	var d := int(round(randi_range(p.st.dano_min, p.st.dano_max) * p.st.mult_distancia))
	var crit: bool = randf() < p.st.critico
	var pierce := 0
	if empowered > 0:
		empowered -= 1
		d = int(d * p.st.reforco_mult)
		pierce = p.st.reforco_atravessa
	if crit:
		d = int(d * p.st.dano_critico)
	_bala(dir.rotated(randf_range(-p.st.dispersao, p.st.dispersao)), d, crit, pierce, empowered > 0 or pierce > 0)
	municao_mudou.emit()
	if ammo <= 0:
		start_reload()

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
		praticou("mecanica")
	municao_mudou.emit()

func reload_progress() -> float:
	return clampf(reload_t, 0.0, 1.0)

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
	return false

## Pistoleiro - Tiro de Rolamento (variante do Espaco): rola e dispara nos alvos mais proximos.
func _rolling_shot(dir: Vector2) -> bool:
	if not pronta("tiro_de_rolamento"):
		return false
	preparo("rolamento", pos() + Vector2(0, -11), dir, 64, 0.12)
	p._dash(dir, 420.0, 0.2)
	efeito("rolamento", pos() - dir.normalized() * 22.0 + Vector2(0, -12), dir, 95)
	_rolling_fire(dir)
	return true

func _rolling_fire(dir: Vector2) -> void:
	await arvore().create_timer(0.12, false).timeout
	if not is_instance_valid(p) or not p.alive:
		return
	var d := int(round(float(param("tiro_de_rolamento", "dano", 26)) * p.st.mult_distancia))
	var alvos := Combat.nearest(arvore(), pos(), TEAM_ALVO, 340.0, int(param("tiro_de_rolamento", "alvos", 3)))
	for a in alvos:
		var c := critico(d)
		_bala((a.global_position - pos()).normalized(), c[0], c[1], 0, true)
	if alvos.is_empty():
		var c := critico(d)
		_bala(dir.normalized(), c[0], c[1], 0, true)
	p.animar_ataque(0.2)

## Leque de Chumbo: cone de chumbos com empurrao.
func _buckshot(dir: Vector2) -> bool:
	if not pronta("leque_de_chumbo"):
		return false
	golpe(dir, 0.25, 0.4)
	preparo("leque", mao(dir), dir, 50, 0.07)
	efeito("leque", pos() + dir * 64.0 + Vector2(0, -26), dir, 118)
	var n := int(param("leque_de_chumbo", "chumbos", 7))
	var d := int(round(float(param("leque_de_chumbo", "dano", 13)) * p.st.mult_distancia))
	for i in n:
		var a := -0.42 + 0.84 * i / float(maxi(1, n - 1))
		var c := critico(d)
		_bala(dir.rotated(a + randf_range(-0.04, 0.04)), c[0], c[1], 1, false, 760.0, 0.28)
	Combat.hit_cone(arvore(), pos(), dir, 70.0, 0.6, TEAM_ALVO, 0, p, float(param("leque_de_chumbo", "empurrao", 380.0)))
	Events.screen_shake.emit(4.0)
	return true

## Cartucho de Lume: arremessa uma carga que explode em area (escala com o poder de Lume).
func _lume_cartridge(target: Vector2) -> bool:
	if not pronta("cartucho_de_lume"):
		return false
	var onde := no_alcance(target, 330.0)
	golpe(onde - pos(), 0.25, 0.3)
	var raio := float(param("cartucho_de_lume", "raio", 85.0))
	var d := int(round(float(param("cartucho_de_lume", "dano", 52)) * p.st.mult_lume))
	var segunda := float(param("cartucho_de_lume", "segunda", 0.0))
	_explosao_lume(onde, raio, d, 0.55)
	if segunda > 0.0:
		_explosao_lume(onde, raio * 0.7, int(d * segunda), 0.95)
	return true

func _explosao_lume(onde: Vector2, raio: float, d: int, atraso: float) -> void:
	var explodir := func():
		Combat.hit_circle(arvore(), onde, raio, TEAM_ALVO, d, p, 260.0)
		Events.screen_shake.emit(7.0)
		efeito("cartucho", onde + Vector2(0, -33), Vector2.RIGHT, raio * 1.72)
	var t := aviso("circle", onde, atraso, explodir, raio, Vector2.RIGHT, 200.0, 12.0, 0.6, Color(0.4, 0.9, 1.0))
	Fx.preparar(t, "cartucho", onde, Vector2.RIGHT, 58, atraso, cor())

## Tiro de Pederneira: mira curta com faixa no chao e bala que atravessa a linha toda.
func _tiro_de_pederneira(dir: Vector2) -> bool:
	if not pronta("tiro_de_pederneira"):
		return false
	p.face(dir)
	p._aim_hold = 0.6
	var d := int(round(float(param("tiro_de_pederneira", "dano", 45)) * p.st.mult_distancia))
	var crit: bool = param("tiro_de_pederneira", "critico", false) == true or randf() < p.st.critico
	if crit:
		d = int(d * p.st.dano_critico)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = 520.0
	t.half_width = 9.0
	t.duration = float(param("tiro_de_pederneira", "mira", 0.35))
	t.color = Color(1.0, 0.8, 0.35)
	t.on_fire = func():
		if not p.alive:
			return
		p.animar_ataque(0.25)
		preparo("leque", mao(dir), dir, 44, 0.08)
		_bala(dir, d, crit, 99, true, 1500.0, 0.4, "pederneira")
		Events.screen_shake.emit(5.0)
	p.add_child(t)
	return true

## Coronhada: golpe curto que empurra e interrompe quem esta preparando um golpe.
func _coronhada(dir: Vector2) -> bool:
	if not pronta("coronhada"):
		return false
	golpe(dir, 0.2, 0.3)
	var d := int(round(float(param("coronhada", "dano", 20)) * p.st.mult_corpo))
	var forca: float = float(param("coronhada", "empurrao", 520.0)) * p.st.empurrao_corpo
	for a in Combat.alvos_cone(arvore(), pos(), dir, 74.0, 0.95, TEAM_ALVO):
		a.take_damage(d, p, false, (a.global_position - pos()).normalized() * forca)
		if a.has_method("interromper"):
			a.interromper()
	var cargas := int(param("coronhada", "devolve_cargas", 0))
	if cargas > 0 and not reloading:
		ammo = mini(max_ammo, ammo + cargas)
		municao_mudou.emit()
	efeito("repulsao", pos() + dir * 40.0 + Vector2(0, -20), dir, 70)
	Events.screen_shake.emit(3.0)
	return true

# --- HUD e ficha ---------------------------------------------------------------------
## Cartuchos da garrucha no painel de estado (dourados com tiros reforcados).
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var metal := Color("#ebc888")
	for i in max_ammo:
		var x := r.position.x + i * 11.0
		var cor_c := metal if i < ammo and not reloading else Color("#52615a")
		c.draw_rect(Rect2(x, r.position.y, 5, 11), cor_c)
		c.draw_rect(Rect2(x - 1, r.position.y + 12, 7, 2), cor_c)
	var rotulo := "Reforçada" if empowered > 0 else "Pólvora"
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(maxf(72.0, max_ammo * 11.0 + 6.0), 12), rotulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, metal if empowered > 0 else Color("#a8c6b9"))

## Recarregando: a faixa com a zona perfeita e o marcador.
func desenhar_mecanica(c: CanvasItem, r: Rect2) -> bool:
	if not reloading:
		return false
	var metal := Color("#ebc888")
	c.draw_rect(r.grow(1.0), Color("#927c58"))
	c.draw_rect(r, Color("#0e2227"))
	c.draw_rect(Rect2(r.position + Vector2(r.size.x * perfect_from, 0), Vector2(r.size.x * (perfect_to - perfect_from), r.size.y)), metal)
	c.draw_rect(Rect2(r.position.x + r.size.x * reload_progress() - 2, r.position.y - 3, 4, r.size.y + 6), Color.WHITE)
	return true

func legenda_mecanica() -> String:
	return "R   Recarga perfeita"

func texto_ficha() -> String:
	return ""
