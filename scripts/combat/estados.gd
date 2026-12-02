class_name Estados
extends RefCounted
## Estados de combate que as habilidades aplicam (Actor.aplicar_estado).
##
## Cada estado tem duracao em segundos e um `valor` cujo sentido depende do estado.
## O Actor guarda, o Actor faz a conta no dano e no movimento, e cada IA de inimigo
## respeita pode_agir()/pode_andar()/mult_velocidade() e o alvo provocado.
## Renovar: o mesmo valor estica a duracao; um valor maior vale na hora pela propria
## duracao e o anterior espera na fila; um menor espera na fila e vale quando o maior
## acabar (nao estica o bonus forte). O escudo soma.
## A marca de cada estado acima da cabeca e desenho provisorio (pedido de arte em
## docs/arte/pedidos/estados.md).

const DADOS := {
	"lento": {"nome": "Lento", "valor": "fracao a menos de velocidade (0,3 = 30%)", "cor": Color(0.55, 0.75, 1.0)},
	"apressado": {"nome": "Apressado", "valor": "fracao a mais de velocidade", "cor": Color(0.9, 0.95, 0.6)},
	"atordoado": {"nome": "Atordoado", "valor": "-", "cor": Color(1.0, 0.92, 0.45)},
	"derrubado": {"nome": "Derrubado", "valor": "-", "cor": Color(0.95, 0.7, 0.4)},
	"preso": {"nome": "Preso", "valor": "-", "cor": Color(0.7, 0.55, 0.35)},
	"provocado": {"nome": "Provocado", "valor": "- (a fonte vira o alvo)", "cor": Color(1.0, 0.4, 0.35)},
	"sangrando": {"nome": "Sangrando", "valor": "dano por segundo", "cor": Color(0.85, 0.15, 0.2)},
	"queimando": {"nome": "Queimando", "valor": "dano por segundo", "cor": Color(1.0, 0.55, 0.2)},
	"envenenado": {"nome": "Envenenado", "valor": "dano por segundo", "cor": Color(0.5, 0.85, 0.3)},
	"vulneravel": {"nome": "Vulnerável", "valor": "fracao a mais de dano recebido", "cor": Color(0.9, 0.4, 0.9)},
	"protegido": {"nome": "Protegido", "valor": "fracao a menos de dano recebido", "cor": Color(0.95, 0.85, 0.5)},
	"escudo": {"nome": "Escudo", "valor": "vida extra que absorve dano", "cor": Color(0.7, 0.9, 1.0)},
	"firme": {"nome": "Firme", "valor": "- (empurrao recebido x0,25)", "cor": Color(0.8, 0.7, 0.55)},
	"marcado": {"nome": "Marcado", "valor": "fracao a mais de dano de quem marcou", "cor": Color(1.0, 0.85, 0.3)},
	"cego": {"nome": "Cego", "valor": "- (erra o proximo golpe)", "cor": Color(0.6, 0.6, 0.65)},
}
## Controle: dura metade em chefes e elites (Actor.resiste_controle).
const CONTROLE := ["atordoado", "derrubado", "preso", "lento", "provocado"]
## Tiram vida a cada meio segundo (valor = dano por segundo).
const DANO_CONTINUO := ["sangrando", "queimando", "envenenado"]

## Arte das marcas (pedido em docs/arte/pedidos/estados.md): uma linha de icones de
## ICONE x ICONE px na ordem de ORDEM_ICONES. Enquanto o PNG nao existe, cada estado e um
## ponto colorido (acima da cabeca) ou um circulo com a inicial (na HUD).
const ICONES := "res://assets/interface/estados_anime.png"
const ICONE := 48
const ORDEM_ICONES := ["lento", "apressado", "atordoado", "derrubado", "preso", "provocado", "sangrando",
	"queimando", "envenenado", "vulneravel", "protegido", "escudo", "firme", "marcado", "cego"]
static var _tex: Texture2D
static var _procurou := false

static func nome(id: String) -> String:
	return DADOS.get(id, {}).get("nome", id)

static func _icones() -> Texture2D:
	if not _procurou:
		_procurou = true
		if ResourceLoader.exists(ICONES) or FileAccess.file_exists(ICONES):
			_tex = Actor.carregar_textura(ICONES)
	return _tex

## O icone do estado em `area` (arte do Codex quando existe). Devolve false sem arte.
static func desenhar_icone(c: CanvasItem, id: String, area: Rect2) -> bool:
	var tex := _icones()
	var i := ORDEM_ICONES.find(id)
	if tex == null or i < 0 or (i + 1) * ICONE > tex.get_width():
		return false
	c.draw_texture_rect_region(tex, area, Rect2(i * ICONE, 0, ICONE, ICONE))
	return true

## Marcas acima da cabeca: o icone de cada estado (ou um ponto colorido, provisorio) e
## estrelinhas girando no atordoado.
static func desenhar(a: CanvasItem, topo: Vector2) -> void:
	var ids: Array = a.estados.keys().filter(func(k): return DADOS.has(k))
	var t := Time.get_ticks_msec() / 1000.0
	if "atordoado" in ids or "derrubado" in ids:
		for i in 3:
			var ang := t * 5.0 + i * TAU / 3.0
			var p := topo + Vector2(cos(ang) * 12.0, sin(ang) * 4.0 - 4.0)
			a.draw_circle(p, 2.4, Color(1.0, 0.92, 0.45))
	var n := ids.size()
	var com_arte := _icones() != null
	var passo := 15.0 if com_arte else 9.0
	for i in n:
		var p := topo + Vector2((i - (n - 1) / 2.0) * passo, -12.0)
		if com_arte and desenhar_icone(a, ids[i], Rect2(p - Vector2(7, 7), Vector2(14, 14))):
			continue
		a.draw_circle(p, 3.6, Color(0, 0, 0, 0.6))
		a.draw_circle(p, 2.6, DADOS[ids[i]].cor)

## Ajuda para as IAs: o alvo que a provocacao manda atacar (ou null).
static func alvo_provocado(a) -> Node:
	if a.tem_estado("provocado"):
		var f = a.fonte_estado("provocado")
		if f and f.alive:
			return f
	return null
