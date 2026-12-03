class_name Kit
extends RefCounted
## O combate de uma classe: ataque basico (botao esquerdo), recurso, mecanica (R) e as
## habilidades da arvore (data/classe_<id>.json). O Player cuida do que e comum a todos
## (andar, Esquiva, Garrafada, vida, recargas por id, morte) e chama o kit da classe.
##
## Cada classe e um arquivo scripts/combat/kits/kit_<classe>.gd que estende Kit. Os
## numeros vem dos graus da habilidade (Personagem.param); o dano escala pelo campo
## "escala" da habilidade (distancia, corpo, lume, fe). Efeitos: Fx.preparar/tecnica/
## manter com os ids de data/efeitos.json; habilidade sem arte usa o efeito provisorio
## do campo "efeito" da habilidade (ver docs/arte/pedidos/).
##
## Ganchos (sobrescreva no kit da classe):
##   configurar()                 ao montar o kit (e ao trocar de classe)
##   tick(delta, inp)             todo quadro de fisica: recurso, R, cargas seguradas
##   basico(dir, inp)             enquanto o botao esquerdo esta apertado
##   usar(id, acao, dir_mov, aim_dir, alvo, inp) -> bool   tecla da barra apertada
##   ao_receber_dano(qtd, fonte) -> int   antes da defesa (bloqueio, escudo proprio)
##   ao_esquivar()                a Esquiva comum saiu (Folego cai, por exemplo)
##   ao_matar(alvo)               um inimigo morreu pela mao do jogador
##   arma_em_punho() -> bool      folha "equipado" e pose de guarda (recarregando, broquel
##                                erguido, retesando o arco)
##   alcance_basico() -> float    ate onde o basico alcanca (os testes automaticos chegam
##                                perto o bastante: corpo a corpo ~80, distancia ~400)
##   mult_velocidade() -> float   rezando anda a 50%, mirando anda devagar...
##   desenhar_hud(c, r)           o recurso no painel de estado da HUD (padrao: barra + nome)
##   desenhar_mecanica(c, r) -> bool  faixa da mecanica acima da barra de atalhos (recarga,
##                                Diapasao...); devolve true se desenhou
##   legenda_mecanica() -> String o texto sobre essa faixa
##   texto_ficha() -> String      numeros de combate na ficha (P)
##   teste_mecanica()             o teste automatico pede "faca a mecanica bem feita"
##   teste_habilidade(id, alvo) -> bool  o teste dos kits (tools/testes/kits.gd) usa uma
##                                habilidade que pede mais que um toque; true = cuidou

const TEAM_ALVO := Combat.TEAM_INIMIGO

var p: Player
var classe := ""
var recurso := 0.0
var _dados: Dictionary = {}

static func para(classe_id: String) -> Kit:
	var caminho := "res://scripts/combat/kits/kit_%s.gd" % classe_id
	var k: Kit = load(caminho).new() if ResourceLoader.exists(caminho) else Kit.new()
	k.classe = classe_id
	return k

func montar(player: Player) -> void:
	p = player
	_dados = Personagem.classe(classe)
	recurso = recurso_inicial()
	configurar()

# --- ganchos --------------------------------------------------------------------------
func configurar() -> void:
	pass

func tick(_delta: float, _inp: PlayerInput) -> void:
	pass

func basico(_dir: Vector2, _inp: PlayerInput) -> void:
	pass

func usar(_id: String, _acao: String, _dir_mov: Vector2, _aim_dir: Vector2, _alvo: Vector2, _inp: PlayerInput) -> bool:
	return false

## continuo: tique de sangrando, queimando, envenenado ou chao em brasa. Guarda, aparo e
## devolucao valem para golpe, nao para tique.
func ao_receber_dano(quantidade: int, _fonte: Node, _continuo := false) -> int:
	return quantidade

func ao_esquivar() -> void:
	pass

## O Player chama quando o golpe dele derruba um inimigo (Events.actor_died com ele de killer).
func ao_matar(_alvo: Node) -> void:
	pass

## O jogador caiu: encerre o que o kit sustenta (guarda, canalizacao, postura). O tick
## para enquanto ele esta caido, entao o que ficar de pe fica parado na tela.
func ao_cair() -> void:
	pass

## Levantou no ponto seguro, com o recurso ja de volta ao inicial.
func ao_reviver() -> void:
	pass

func arma_em_punho() -> bool:
	return false

## O kit pode escolher a folha de mãos livres numa ação específica, mesmo com
## uma arma equipada (os chutes e o jogo de corpo da Roda da Estiva).
func mostrar_arma_na_pose(_atacando: bool) -> bool:
	return true

func mult_velocidade() -> float:
	return 1.0

## Zero conserva a orientação normal do Player ao caminhar. Na roda a mira
## permanece independente da direção física do deslocamento.
func direcao_da_guarda() -> Vector2:
	return Vector2.ZERO

func passo_da_guarda(_movimento: Vector2) -> String:
	return ""

func alcance_basico() -> float:
	return 400.0

func teste_mecanica() -> void:
	praticou("mecanica")

func teste_habilidade(_id: String, _alvo: Vector2) -> bool:
	return false

func texto_ficha() -> String:
	return ""

## A mecanica da classe foi bem usada (o treino do prologo conta isso).
func praticou(tipo := "mecanica") -> void:
	p.mecanica_praticada.emit(tipo)

# --- recurso --------------------------------------------------------------------------
func recurso_nome() -> String:
	return _dados.get("recurso", {}).get("nome", "Recurso")

func recurso_inicial() -> float:
	return recurso_max()

func recurso_max() -> float:
	return 100.0 * float(p.st.get("recurso_mult", 1.0)) if p and not p.st.is_empty() else 100.0

func cor() -> Color:
	return Color(_dados.get("cor", "#e8d6a8"))

func ganhar(v: float) -> void:
	recurso = clampf(recurso + v, 0.0, recurso_max())

## Gasta `custo` do recurso; sem ele, avisa e devolve false.
func gastar(custo: float, avisar := true) -> bool:
	if custo <= 0.0:
		return true
	if recurso + 0.001 < custo:
		if avisar:
			Events.toast.emit("%s insuficiente" % recurso_nome())
		return false
	recurso -= custo
	return true

## Recurso no painel de estado da HUD: barra na cor da classe e "Nome N" ao lado.
## `r` e a faixa livre do painel (177 x 14 px).
func desenhar_hud(c: CanvasItem, r: Rect2) -> void:
	var barra := Rect2(r.position, Vector2(r.size.x * 0.53, 7))
	c.draw_rect(barra.grow(1.0), Color("#927c58"))
	c.draw_rect(barra, Color("#0e2227"))
	c.draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(recurso / maxf(1.0, recurso_max()), 0, 1), barra.size.y)), cor())
	c.draw_string(ThemeDB.fallback_font, r.position + Vector2(barra.size.x + 8, 10), "%s %d" % [recurso_nome(), floori(recurso)], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#a8c6b9"))

## Faixa da mecanica acima dos atalhos (recarga ativa, Diapasao...). Sem faixa: false.
func desenhar_mecanica(_c: CanvasItem, _r: Rect2) -> bool:
	return false

func legenda_mecanica() -> String:
	return ""

# --- ajudas para os kits ----------------------------------------------------------------
func param(id: String, chave: String, padrao = null) -> Variant:
	return Personagem.param(id, chave, padrao)

func grau(id: String) -> int:
	return Personagem.grau(id)

## Multiplicador do poder do atributo pela "escala" da habilidade.
func mult(id: String) -> float:
	match Personagem.habilidade(id).get("escala", ""):
		"distancia":
			return float(p.st.mult_distancia)
		"corpo":
			return float(p.st.mult_corpo)
		"lume", "fe":
			return float(p.st.mult_lume)
	return 1.0

## Dano do grau atual (chave `chave`) ja multiplicado pela escala.
func dano(id: String, chave := "dano", padrao := 0) -> int:
	return int(round(float(param(id, chave, padrao)) * mult(id)))

## Rola o critico da ficha. Devolve [dano, critico].
func critico(d: int) -> Array:
	if randf() < float(p.st.critico):
		return [int(d * float(p.st.dano_critico)), true]
	return [d, false]

## Gasta a recarga (e as cargas) da habilidade. Devolve false se nao esta pronta.
func pronta(id: String) -> bool:
	return p._ready_cd(id)

## Devolve a carga sem gastar (o recurso faltou depois de gastar a recarga).
func devolver(id: String) -> void:
	var c: Array = p._cd(id)
	c[2] = mini(c[3], c[2] + 1)
	if c[2] >= c[3]:
		c[0] = 0.0

## Pronta e com recurso: so gasta os dois se os dois estao disponiveis.
func pagar(id: String, custo: float) -> bool:
	if not p.estado_recarga(id).pronta:
		return false
	if recurso + 0.001 < custo:
		Events.toast.emit("%s insuficiente" % recurso_nome())
		return false
	if not pronta(id):
		return false
	recurso -= custo
	return true

func pos() -> Vector2:
	return p.global_position

## Ponto da mao (onde nasce o projetil e o preparo do golpe).
func mao(dir: Vector2) -> Vector2:
	return p.global_position + dir * 17.0 + Vector2(0, -26)

## Ponto no chao ate `alcance` na direcao do mouse.
func no_alcance(alvo: Vector2, alcance: float) -> Vector2:
	var to := alvo - p.global_position
	return p.global_position + to.limit_length(alcance)

func mundo() -> Node:
	return p.get_parent()

func arvore() -> SceneTree:
	return p.get_tree()

## Vira para `dir`, toca a pose de golpe e segura a mira.
func golpe(dir: Vector2, duracao := 0.3, mira := 0.4) -> void:
	p.face(dir)
	p.animar_ataque(duracao)
	p._aim_hold = maxf(p._aim_hold, mira)

func projetil(dir: Vector2, d: int, estilo := "tiro", vel := 700.0, vida := 0.7, atravessa := 0, crit := false, c := Color(-1, 0, 0)) -> Projectile:
	var pr := Projectile.new()
	pr.team = p.team
	pr.damage = d
	pr.crit = crit
	pr.pierce = atravessa
	pr.shooter = p
	pr.style = estilo
	pr.velocity = dir.normalized() * vel
	pr.lifetime = vida
	pr.color = cor() if c.r < 0.0 else c
	pr.position = p.global_position + dir.normalized() * 18.0
	pr.height = 26.0
	mundo().add_child(pr)
	return pr

## Aviso no chao que dispara `ao_disparar` no fim (circulo, cone ou linha).
func aviso(forma: String, onde: Vector2, duracao: float, ao_disparar: Callable, raio := 60.0, dir := Vector2.RIGHT, comprimento := 200.0, meia_largura := 12.0, meio_angulo := 0.6, c := Color(-1, 0, 0)) -> Telegraph:
	var t := Telegraph.new()
	t.shape = forma
	t.radius = raio
	t.dir = dir
	t.length = comprimento
	t.half_width = meia_largura
	t.half_angle = meio_angulo
	t.duration = duracao
	t.color = cor() if c.r < 0.0 else c
	t.position = onde
	t.on_fire = ao_disparar
	mundo().add_child(t)
	return t

## Dano em todos de uma lista, com empurrao a partir de `de` (forca em px/s).
func ferir(alvos: Array, d: int, de: Vector2, forca := 0.0, rolar_critico := true) -> int:
	var n := 0
	for a in alvos:
		if not is_instance_valid(a) or not a.alive:
			continue
		var c := critico(d) if rolar_critico else [d, false]
		a.take_damage(c[0], p, c[1], Combat.empurrao(de, a, forca) if forca != 0.0 else Vector2.ZERO)
		n += 1
	return n

## Efeito de tecnica do Codex (ou o provisorio) na cor da classe.
func efeito(id_efeito: String, onde: Vector2, dir: Vector2, largura: float) -> Node2D:
	return Fx.tecnica(mundo(), id_efeito, onde, dir, largura, cor())

func preparo(id_efeito: String, onde: Vector2, dir: Vector2, largura: float, duracao: float) -> Node2D:
	return Fx.preparar(mundo(), id_efeito, onde, dir, largura, duracao, cor())

## Aliados (o proprio jogador incluso) dentro do raio, para curas e bencaos.
func aliados(centro: Vector2, raio: float) -> Array:
	return Combat.alvos_circulo(arvore(), centro, raio, p.team)

func curar(a: Node, quantidade: int) -> void:
	if a and is_instance_valid(a) and a.alive and quantidade > 0:
		# cura causada (versatilidade, itens, maestria de cura) x cura recebida de quem leva
		var q := int(round(quantidade * float(p.st.get("cura_causada", 1.0)) * (float(p.st.cura_recebida) if a == p else 1.0)))
		a.heal(q)
		Fx.texto(mundo(), a.global_position + Vector2(0, -a.altura() - 6), "+%d" % q, Color(0.55, 1.0, 0.6))
