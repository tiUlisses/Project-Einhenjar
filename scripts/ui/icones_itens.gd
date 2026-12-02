extends RefCounted
## Icones dos itens: bolsa e boneco da ficha (I), atalhos 1 a 4 do HUD e item no chao (Pickup).
##
## Textura: assets/interface/itens/<id>.png, 64 x 64 com fundo transparente (pasta em
## data/catalogo/regras.json "icones"). O campo "icone" do item, quando e um texto, aponta
## para o id de outro icone (cordeis do mesmo monstro, pecas de um conjunto). Trocar a arte e
## trocar o PNG; nada muda no codigo.
## Itens antigos da demo (reis, lume, polvora_fina, livro-caixa...) usam o icone antigo
## (Items.DB -> assets/sprites/<icone>.png). A Garrafada usa o frasco da prancha de tecnicas.
## Sem PNG, desenhar() faz a moldura na cor da raridade com a sigla do slot (equipamento) ou
## as iniciais do nome (o resto), para a bolsa funcionar antes da arte chegar.
## Sem class_name: carregue com preload("res://scripts/ui/icones_itens.gd").

const PASTA_PADRAO := "res://assets/interface/itens"
const PASTA_ANTIGA := "res://assets/sprites"
## Icones que ja existem numa prancha: id -> [prancha, indice, colunas, lado da celula].
const PRANCHA := {"garrafada": ["res://assets/interface/tecnicas_anime.png", 15, 4, 128]}
## Sigla do slot na moldura provisoria dos equipamentos.
const SIGLA_SLOT := {
	"chapeu": "CHP", "rosto": "RST", "pescoco": "PSC", "arma": "ARM", "mao_secundaria": "MÃO",
	"traje": "TRJ", "capa": "CPA", "calcado": "CLÇ", "acessorio": "ACS",
}
const FUNDO := Color(0.07, 0.065, 0.08)
const PALAVRAS_MIUDAS := ["de", "da", "do", "das", "dos", "e", "a", "o", "em", "com"]

static var _cache := {}

## Textura do icone do item (null = sem arte: use desenhar(), que faz a moldura provisoria).
static func textura(id: String) -> Texture2D:
	if id == "":
		return null
	if _cache.has(id):
		return _cache[id]
	var t: Texture2D = null
	var info := Catalogo.info(id)
	var pasta := String(Catalogo.regras().get("icones", {}).get("pasta", PASTA_PADRAO))
	var outro = info.get("icone", "")
	if typeof(outro) == TYPE_STRING and String(outro) != "":
		t = _carregar(pasta.path_join(String(outro) + ".png"))
	if t == null:
		t = _carregar(pasta.path_join(id + ".png"))
	if t == null and Items.DB.has(id):
		t = _carregar(PASTA_ANTIGA.path_join(String(Items.DB[id].get("icone", id)) + ".png"))
	if t == null and PRANCHA.has(id):
		var p: Array = PRANCHA[id]
		var folha := _carregar(String(p[0]))
		if folha:
			var a := AtlasTexture.new()
			a.atlas = folha
			var i := int(p[1])
			var lado := float(p[3])
			a.region = Rect2((i % int(p[2])) * lado, floori(float(i) / int(p[2])) * lado, lado, lado)
			t = a
	_cache[id] = t
	return t

## Esquece as texturas lidas (ferramentas que trocam PNGs com o jogo aberto).
static func limpar_cache() -> void:
	_cache.clear()

## Le o PNG importado (ou cru, se ainda nao foi importado). Sem arquivo, null sem erro.
static func _carregar(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		var t := ResourceLoader.load(caminho, "Texture2D") as Texture2D
		if t:
			return t
	if FileAccess.file_exists(caminho):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(caminho)) == OK:
			return ImageTexture.create_from_image(img)
	return null

## Cor da moldura: a da raridade do item (itens sem raridade usam a comum).
static func cor(id: String) -> Color:
	return Catalogo.cor_raridade(String(Catalogo.info(id).get("raridade", "comum")))

## Texto da moldura provisoria: sigla do slot (equipamento) ou iniciais do nome.
static func sigla(id: String) -> String:
	var info := Catalogo.info(id)
	if info.get("categoria", "") == "equipamento":
		var s := String(info.get("slot", ""))
		if SIGLA_SLOT.has(s):
			return SIGLA_SLOT[s]
	var letras := ""
	for p in String(info.get("nome", id)).replace("-", " ").split(" ", false):
		if p.to_lower() in PALAVRAS_MIUDAS:
			continue
		letras += p.left(1).to_upper()
		if letras.length() >= 2:
			break
	return letras if letras != "" else id.left(2).to_upper()

## Desenha o icone em `area` de qualquer CanvasItem (Control da bolsa, HUD, Node2D do chao).
## `apagado` = item que acabou ou que nao serve agora. `moldura` = borda na cor da raridade.
static func desenhar(ci: CanvasItem, id: String, area: Rect2, apagado := false, moldura := true) -> void:
	var c := cor(id)
	var t := textura(id)
	var tom := Color(1, 1, 1, 0.38) if apagado else Color.WHITE
	if moldura:
		ci.draw_rect(area, FUNDO)
		ci.draw_rect(area.grow(-2.0), Color(c.r, c.g, c.b, 0.10))
	if t:
		var dentro := area.grow(-3.0 if moldura else 0.0)
		var ts := t.get_size()
		var esc := minf(dentro.size.x / ts.x, dentro.size.y / ts.y)
		var tam := ts * esc
		ci.draw_texture_rect(t, Rect2(dentro.get_center() - tam * 0.5, tam), false, tom)
	else:
		var f := ThemeDB.fallback_font
		var s := sigla(id)
		var tamanho := clampi(int(area.size.y * (0.3 if s.length() > 2 else 0.38)), 8, 22)
		var cor_texto := c.lightened(0.15)
		cor_texto.a = tom.a
		if not moldura:
			ci.draw_rect(area, FUNDO)
			ci.draw_rect(area.grow(-2.0), Color(c.r, c.g, c.b, 0.12))
		ci.draw_string(f, Vector2(area.position.x, area.get_center().y + tamanho * 0.36), s, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, tamanho, cor_texto)
	_desenhar_nivel_cordel(ci, id, area.grow(-3.0 if moldura else 0.0), tom)
	if moldura:
		var borda := c
		borda.a = 0.55 if apagado else 1.0
		var espessura := 2.0 if area.size.x >= 40.0 else 1.0
		ci.draw_rect(area.grow(-espessura * 0.5), borda, false, espessura)

## Cordel: a moldura do nivel por cima da capa (moldura_cordel_<nivel>.png, mesmo tamanho do
## icone). Sem o PNG, o numero do nivel (I a IV) no canto, para os 4 niveis se distinguirem.
static func _desenhar_nivel_cordel(ci: CanvasItem, id: String, area: Rect2, tom: Color) -> void:
	var info := Catalogo.info(id)
	if info.get("categoria", "") != "cordel":
		return
	var indice := int(info.get("nivel_cordel", 0))
	var nivel := Catalogo.nivel_cordel(indice)
	var pasta := String(Catalogo.regras().get("icones", {}).get("pasta", PASTA_PADRAO))
	var chave := "moldura_cordel_" + String(nivel.get("id", str(indice)))
	if not _cache.has(chave):
		_cache[chave] = _carregar(pasta.path_join(chave + ".png"))
	var t: Texture2D = _cache[chave]
	if t:
		ci.draw_texture_rect(t, area, false, tom)
	elif indice > 0:
		var f := ThemeDB.fallback_font
		var tamanho := clampi(int(area.size.y * 0.26), 8, 14)
		var cor_texto := Color(0.95, 0.82, 0.45, tom.a)
		ci.draw_string(f, Vector2(area.position.x, area.end.y - 2.0), ["I", "II", "III", "IV"][clampi(indice, 0, 3)], HORIZONTAL_ALIGNMENT_RIGHT, area.size.x - 2.0, tamanho, cor_texto)
