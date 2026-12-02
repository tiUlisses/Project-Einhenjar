class_name Combat
extends RefCounted
## Utilitarios de combate: camadas de colisao, direcoes e acertos em area.

const LAYER_MUNDO := 1
const LAYER_JOGADOR := 2
const LAYER_INIMIGO := 4

const TEAM_JOGADOR := "jogador"
const TEAM_INIMIGO := "inimigo"

## Indice de direcao (linha da folha de sprite) a partir de um vetor de tela.
## 0=L, 1=SE, 2=S, 3=SO, 4=O, 5=NO, 6=N, 7=NE
static func dir_index(v: Vector2) -> int:
	if v.length_squared() < 0.0001:
		return 2
	return posmod(int(round(v.angle() / (PI / 4.0))), 8)

## Distancia "no chao": o circulo isometrico e uma elipse 2:1 na tela.
static func iso_dist(a: Vector2, b: Vector2) -> float:
	var d := a - b
	return Vector2(d.x, d.y * 2.0).length()

static func opposing(team: String) -> String:
	return TEAM_INIMIGO if team == TEAM_JOGADOR else TEAM_JOGADOR

static func actors_of(tree: SceneTree, team: String) -> Array:
	var out: Array = []
	for a in tree.get_nodes_in_group("atores"):
		if is_instance_valid(a) and a.team == team and a.alive:
			out.append(a)
	return out

## Dano em circulo. Retorna quantos foram atingidos.
static func hit_circle(tree: SceneTree, center: Vector2, radius: float, team_alvo: String,
		dmg: int, source: Node = null, knock: float = 0.0) -> int:
	var n := 0
	for a in actors_of(tree, team_alvo):
		if iso_dist(a.global_position, center) <= radius + a.hit_radius:
			var dir: Vector2 = (a.global_position - center).normalized()
			a.take_damage(dmg, source, false, dir * knock)
			n += 1
	return n

## Dano em cone (origem, direcao, alcance, abertura em radianos).
static func hit_cone(tree: SceneTree, origin: Vector2, dir: Vector2, reach: float, half_angle: float,
		team_alvo: String, dmg: int, source: Node = null, knock: float = 0.0) -> int:
	var n := 0
	for a in actors_of(tree, team_alvo):
		var to: Vector2 = a.global_position - origin
		if to.length() <= reach + a.hit_radius and absf(dir.angle_to(to)) <= half_angle:
			a.take_damage(dmg, source, false, to.normalized() * knock)
			n += 1
	return n

## Dano em retangulo orientado (faixa de origem ate origem+dir*comprimento).
static func hit_line(tree: SceneTree, origin: Vector2, dir: Vector2, length: float, half_width: float,
		team_alvo: String, dmg: int, source: Node = null, knock: float = 0.0) -> int:
	var n := 0
	for a in actors_of(tree, team_alvo):
		var to: Vector2 = a.global_position - origin
		var along := to.dot(dir)
		var side := absf(to.dot(dir.orthogonal()))
		if along >= -a.hit_radius and along <= length + a.hit_radius and side <= half_width + a.hit_radius:
			a.take_damage(dmg, source, false, dir.orthogonal() * signf(to.dot(dir.orthogonal())) * knock)
			n += 1
	return n

static func nearest(tree: SceneTree, from: Vector2, team: String, max_dist: float = INF, count: int = 1) -> Array:
	var list := actors_of(tree, team)
	list = list.filter(func(a): return a.global_position.distance_to(from) <= max_dist)
	list.sort_custom(func(a, b): return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return list.slice(0, count)

# --- alvos sem dano (as habilidades decidem o que fazer com cada um) -------------------
## Atores do time `team_alvo` dentro do circulo isometrico.
static func alvos_circulo(tree: SceneTree, center: Vector2, radius: float, team_alvo: String) -> Array:
	return actors_of(tree, team_alvo).filter(func(a): return iso_dist(a.global_position, center) <= radius + a.hit_radius)

static func alvos_cone(tree: SceneTree, origin: Vector2, dir: Vector2, reach: float, half_angle: float, team_alvo: String) -> Array:
	return actors_of(tree, team_alvo).filter(func(a):
		var to: Vector2 = a.global_position - origin
		return to.length() <= reach + a.hit_radius and absf(dir.angle_to(to)) <= half_angle)

static func alvos_linha(tree: SceneTree, origin: Vector2, dir: Vector2, length: float, half_width: float, team_alvo: String) -> Array:
	return actors_of(tree, team_alvo).filter(func(a):
		var to: Vector2 = a.global_position - origin
		var along := to.dot(dir)
		return along >= -a.hit_radius and along <= length + a.hit_radius and absf(to.dot(dir.orthogonal())) <= half_width + a.hit_radius)

## Dano num alvo com empurrao na direcao `push` (ja multiplicado pela forca).
static func ferir(alvo: Node, dano: int, fonte: Node = null, crit := false, push := Vector2.ZERO) -> void:
	if alvo and is_instance_valid(alvo) and alvo.alive:
		alvo.take_damage(dano, fonte, crit, push)

## Empurrao para longe de um ponto (ou puxao, com forca negativa).
static func empurrao(de: Vector2, alvo: Node, forca: float) -> Vector2:
	var d: Vector2 = alvo.global_position - de
	return (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * forca
