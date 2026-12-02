class_name AnimeSprite
extends Sprite2D
## Folha "anime compacto" do Codex (docs/arte/anime-compacto, assets/visuais/).
##
## Celula 128x128, ponto de chao no pixel (64, 107). Linhas = direcoes na ordem de
## Combat.dir_index: 0 L, 1 SE, 2 S, 3 SO, 4 O, 5 NO, 6 N, 7 NE. Colunas por pose:
##   repouso 0-3 · andar 4-9 · guarda 10-13 · acao 14-18 · dano 19-21 · queda 22-25 · sentar 26-29
## Classes tem 30 colunas, inimigos 26 (sem sentar), moradores 10 (repouso e andar).
## Trocar arte e trocar o PNG: o numero de colunas sai da largura da folha.

const CELULA := 128
const PE := Vector2(64, 107)
const PASTA := "res://assets/visuais/%s.png"
## Escala no mundo (a figura tem ~93 px na celula; a 0,78 fica com ~73 px). E a do
## Codex, calibrada com o porto em 3D; os mapas 2D usam a mesma, para a figura nao
## mudar de tamanho entre um mapa e outro.
const ESCALA := 0.78
## Pose -> (coluna inicial, quadros, ms por quadro).
const POSES := {
	"repouso": Vector3i(0, 4, 200),
	"andar": Vector3i(4, 6, 120),
	"guarda": Vector3i(10, 4, 170),
	"acao": Vector3i(14, 5, 115),
	"dano": Vector3i(19, 3, 130),
	"queda": Vector3i(22, 4, 155),
	"sentar": Vector3i(26, 4, 195),
}
## Folha de deslocamento da Roda da Estiva. A linha marca a orientação do
## tronco. A coluna marca o passo relativo ao oponente, independentemente dela.
const PASSOS_GINGA := {
	"ginga_avancar": Vector3i(0, 6, 110),
	"ginga_recuar": Vector3i(6, 6, 110),
	"ginga_esquerda": Vector3i(12, 6, 110),
	"ginga_direita": Vector3i(18, 6, 110),
}
## Poses que param no ultimo quadro em vez de repetir.
const SEGURA := ["queda", "sentar"]

## Pastas a mais onde procurar folhas que nao estao em assets/visuais (testes: folha "_maos"
## gerada em user://). Vazio no jogo.
static var pastas_extras: Array[String] = []

var facing := 2
var pose := "repouso"
var colunas := 0
## Nome da folha em uso (as camadas de equipamento leem as ancoras por ele).
var folha := ""
var _t := 0.0
var _cache := {}

## Arte nova que o Godot ainda nao importou tambem vale (Actor.carregar_textura le o PNG).
static func existe(nome: String) -> bool:
	return caminho(nome) != ""

## Caminho do PNG da folha (assets/visuais, depois as pastas extras); "" se nao existe.
static func caminho(nome: String) -> String:
	if nome == "":
		return ""
	if ResourceLoader.exists(PASTA % nome) or FileAccess.file_exists(PASTA % nome):
		return PASTA % nome
	for pasta in pastas_extras:
		var c := pasta.path_join(nome + ".png")
		if FileAccess.file_exists(c):
			return c
	return ""

func _init() -> void:
	centered = false
	offset = -PE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Troca a folha mantendo pose, direcao e quadro. Devolve false se a folha nao existe.
func usar(nome: String) -> bool:
	var tex: Texture2D = _cache.get(nome)
	if tex == null:
		var c := caminho(nome)
		if c == "":
			return false
		tex = Actor.carregar_textura(c)
		if tex == null:
			return false
		_cache[nome] = tex
	folha = nome
	if texture == tex:
		return true
	texture = tex
	colunas = maxi(1, tex.get_width() / CELULA)
	hframes = colunas
	vframes = maxi(1, tex.get_height() / CELULA)
	_aplicar(0)
	return true

func tem_pose(p: String) -> bool:
	var poses := PASSOS_GINGA if folha.ends_with("_ginga_livre") or folha.ends_with("_ginga_equipado") else POSES
	if not poses.has(p):
		return false
	var d: Vector3i = poses[p]
	return colunas >= d.x + d.y

## Avanca a pose. `ritmo` acelera o laco (caminhada pela velocidade); `fracao` (0..1)
## escolhe o quadro direto (golpe que cabe na duracao do ataque).
func tocar(p: String, delta: float, ritmo := 1.0, fracao := -1.0) -> void:
	if not tem_pose(p):
		p = "ginga_avancar" if tem_pose("ginga_avancar") else "repouso"
	if p != pose:
		# A troca de direção na roda conserva o pé de apoio no mesmo tempo do ciclo.
		if not (PASSOS_GINGA.has(p) and PASSOS_GINGA.has(pose)):
			_t = 0.0
		pose = p
	_t += delta * ritmo
	var d: Vector3i = PASSOS_GINGA[pose] if PASSOS_GINGA.has(pose) else POSES[pose]
	var i: int
	if fracao >= 0.0:
		i = mini(d.y - 1, int(clampf(fracao, 0.0, 0.999) * d.y))
	elif pose in SEGURA:
		i = mini(d.y - 1, int(_t * 1000.0 / d.z))
	else:
		i = int(_t * 1000.0 / d.z) % d.y
	_aplicar(d.x + i)

func _aplicar(coluna: int) -> void:
	if texture == null:
		return
	var linha := clampi(facing, 0, vframes - 1)
	frame = linha * hframes + clampi(coluna, 0, hframes - 1)

## Recorte de uma celula (previas de interface).
static func regiao(coluna: int, direcao: int) -> Rect2:
	return Rect2(coluna * CELULA, direcao * CELULA, CELULA, CELULA)

## Retrato: <folha>_rosto.png; sem ele, a cabeca da folha livre (linha SE, coluna 0).
static func retrato(prefixo: String) -> Texture2D:
	var rosto := prefixo + "_rosto"
	if existe(rosto):
		return load(PASTA % rosto)
	var livre := prefixo + "_livre"
	if existe(livre):
		var a := AtlasTexture.new()
		a.atlas = load(PASTA % livre)
		a.region = Rect2(32, 136, 64, 64)
		return a
	return null
