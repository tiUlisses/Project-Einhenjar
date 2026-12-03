extends Node
## Camadas dos equipamentos no boneco, como os chapeus e as armas do Ragnarok.
##
## Chapéus, rosto, pescoço, trajes, capas, sapatos e objetos das mãos desenham por cima (ou por
## baixo) da folha do corpo (AnimeSprite), no mesmo quadro, nas 8 direcoes e em todas as
## poses. Acessórios de bolso usam apenas o ícone na ficha.
##
## O campo "visual" do item no catalogo diz a folha e o modo:
##   {"folha": "chapeu_de_couro", "modo": "ancorada", "ancora": "cabeca", "tinta": "#a07040"}
##   - "ancorada": assets/visuais/equipamentos/<folha>.png com 8 celulas 64x64 (uma por
##     direcao, L, SE, S, SO, O, NO, N, NE); o pixel (32, 48) da celula cai na ancora do
##     quadro do corpo (assets/visuais/ancoras/<folha do corpo>.json, tools/sprites/ancoras.py).
##     Uma 2a linha opcional e a variante da pose "acao".
##   - "folha_inteira": a mesma grade 128x128 da folha do corpo, desenhada sobre o quadro do
##     corpo; procura <folha>_<classe>.png e depois <folha>.png.
##   "visual" tambem pode ser uma lista de partes (aba atras da cabeca e copa na frente, espada
##   na mao e bainha nas costas), cada uma com os campos acima e, se quiser, "z" e "quando".
##   Ordem de desenho, ancora padrao e "quando" de cada camada: data/visual_equipamentos.json.
##   Guia da arte: docs/arte/equipamentos-camadas.md.
##
## Sem PNG, a camada nao existe e nada muda (custo zero). Com pelo menos uma camada, o corpo e
## as camadas sao desenhados num SubViewport (como o provador do guarda-roupa) e o ator mostra
## a textura composta: o porto em 3D copia essa textura como copiava a folha do corpo.
##
## Jogador local: seguir_inventario() le Inventario.equipados() e reage a Inventario.mudou.
## Outros atores (coop, NPCs, testes): vestir({"chapeu": "<id do item>", ...}).

const MODELAGEM := preload("res://scripts/actors/modelagem_chapeu.gd")
const DADOS := "res://data/visual_equipamentos.json"
const PASTA_ITENS := "res://assets/visuais/equipamentos"
const PASTA_ANCORAS := "res://assets/visuais/ancoras"
const CELULA := 128
const PE := Vector2(64, 107)
const CELULA_ANCORADA := 64
const PIVO_ANCORADA := Vector2(32, 48)
## Espaco em volta da celula do corpo no provador: chapeus altos e mangas de capa cabem.
const MARGEM := Vector2(32, 64)
const TAMANHO := Vector2i(192, 208)
const COSMETICOS := {
	"topo": {"chapeu_couro": "chapeu_de_couro_de_vaqueiro", "chapeu_palha": "chapeu_de_palha_de_carnauba",
		"cartola": "cartola_de_penhor", "turbante": "turbante", "chapeu_mago": "chapeu_mago",
		"elmo": "elmo", "flor": "flor"},
	"meio": {"oculos": "oculos_de_fundicao"},
	"baixo": {"lenco": "lenco_contra_fuligem", "bigode": "bigode"},
	"costas": {"capa_ladino": "capa_de_oleado", "capa_cavaleiro": "capote_de_ronda",
		"capa_mago": "capote_de_faroleiro", "capa_barbaro": "capa_pes_de_bode"},
}
const ENCAIXES := {"topo": "chapeu", "meio": "rosto", "baixo": "pescoco", "costas": "capa"}
const ANCORAS := ["cabeca", "rosto", "pescoco", "mao_direita", "mao_esquerda", "costas", "cintura"]

static var _dados: Dictionary = {}
static var _texturas: Dictionary = {}   # caminho -> Texture2D (null = nao existe)
static var _ancoras: Dictionary = {}    # folha do corpo -> JSON de ancoras ({} = sem arquivo)
static var _desmultiplicar: ShaderMaterial

# Na área dos cachos que cabe dentro da copa, a linha de corte acompanha a
# testa e sobe nas têmporas. A franja, as orelhas, as tranças e os olhos ficam
# abaixo dessa linha. A transformação local também serve para o corpo deitado.
const PRENDER_CABELO := """shader_type canvas_item;
uniform vec2 centro;
uniform vec2 eixo;
uniform vec2 raio;
void fragment() {
	vec2 p = mod(UV / TEXTURE_PIXEL_SIZE, vec2(128.0)) - centro;
	vec2 q = vec2(dot(p, eixo), dot(p, vec2(-eixo.y, eixo.x)));
	float curva = smoothstep(0.38, 1.0, abs(q.x) / raio.x);
	float testa = mix(-4.0, -7.4, curva);
	if (abs(q.x) <= raio.x && q.y < testa && q.y > -raio.y) {
		COLOR.a = 0.0;
	}
}
"""
static var _shader_cabelo: Shader
var _cabelo_presente: ShaderMaterial

const DESMULTIPLICAR := """shader_type canvas_item;
render_mode blend_disabled, unshaded;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	COLOR = c.a > 0.0 ? vec4(c.rgb / c.a, c.a) : vec4(0.0);
}
"""

## Sinal para quem desenha o boneco fora do ator (HUD, ficha): as camadas mudaram.
signal mudou

var corpo: AnimeSprite
## Classe de quem veste: armas e capas podem ter <folha>_<classe>.png.
var classe := ""
var _figurino_instrumentos := ""
const INSTRUMENTO_INICIAL := {"mago": "cajado_de_aprendiz", "acolito": "bordao_de_romeiro"}
## slot -> id do item vestido (so os que tem camada entram em _partes).
var itens: Dictionary = {}
var _cosmeticos: Dictionary = {}
var _tinta_corpo := ""

## Partes montadas: {"slot", "sprite": Sprite2D, "modo", "ancora", "quando", "z": Array}
var _partes: Array = []
var _visor: SubViewport      # junta corpo e camadas (cor pre-multiplicada)
var _saida: SubViewport      # a mesma imagem com alfa comum (a que vai para a tela)
var _copia_corpo: Sprite2D
var _tela: Sprite2D
var _arma_com_camada := false
var _seguindo := false
var _ativo := false

# --- dados e arquivos (compartilhados) ---------------------------------------------------------
static func dados() -> Dictionary:
	if _dados.is_empty():
		var p = null
		if FileAccess.file_exists(DADOS):
			p = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
		_dados = p if typeof(p) == TYPE_DICTIONARY else {"camadas": {}}
	return _dados

## Esquece texturas, ancoras e dados lidos (arte nova durante o teste ou no editor).
static func limpar_cache() -> void:
	_dados = {}
	_texturas = {}
	_ancoras = {}

## Textura importada ou, sem importacao (arte nova, testes em user://), direto do PNG.
## Devolve null sem erro quando o arquivo nao existe.
static func textura(caminho: String) -> Texture2D:
	if _texturas.has(caminho):
		return _texturas[caminho]
	var t: Texture2D = null
	if ResourceLoader.exists(caminho):
		t = ResourceLoader.load(caminho, "Texture2D") as Texture2D
	if t == null and FileAccess.file_exists(caminho):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(caminho)) == OK:
			t = ImageTexture.create_from_image(img)
	_texturas[caminho] = t
	return t

## PNG da camada: "<folha>_<classe>.png" e depois "<folha>.png", na pasta dos equipamentos
## (ou no caminho dado, se "folha" tiver "/": testes e arte fora da pasta).
static func textura_do_item(folha: String, de_classe := "") -> Texture2D:
	if folha == "":
		return null
	var base := folha.trim_suffix(".png") if folha.contains("/") else PASTA_ITENS.path_join(folha)
	if de_classe != "":
		var t := textura(base + "_" + de_classe + ".png")
		if t != null:
			return t
	return textura(base + ".png")

## JSON de ancoras da folha do corpo; a folha "_maos" usa o da "_equipado" se nao tiver o seu.
static func ancoras_da_folha(folha: String) -> Dictionary:
	if _ancoras.has(folha):
		return _ancoras[folha]
	var nome := folha.get_file().trim_suffix(".png")
	var candidatos := [nome]
	if nome.ends_with("_maos"):
		candidatos.append(nome.trim_suffix("_maos") + "_equipado")
	var d := {}
	for c in candidatos:
		var caminho: String = PASTA_ANCORAS.path_join(c + ".json")
		if FileAccess.file_exists(caminho):
			var p = JSON.parse_string(FileAccess.get_file_as_string(caminho))
			if typeof(p) == TYPE_DICTIONARY:
				d = p
				break
	_ancoras[folha] = d
	return d

## Ancora `nome` (pixels da celula 128x128) no quadro (linha = direcao, coluna) da folha.
## Sem JSON: o padrao da direcao em data/visual_equipamentos.json, mais o da pose.
static func ancora(folha: String, nome: String, linha: int, coluna: int, pose := "repouso") -> Vector2:
	var d := ancoras_da_folha(folha)
	if not d.is_empty():
		var filas: Array = d.get("ancoras", {}).get(nome, [])
		if linha < filas.size():
			var fila: Array = filas[linha]
			if coluna * 2 + 1 < fila.size():
				return Vector2(float(fila[coluna * 2]), float(fila[coluna * 2 + 1]))
	var padrao: Array = dados().get("ancoras_padrao", {}).get(nome, [])
	var p := PE + Vector2(0, -60)
	if not padrao.is_empty():
		var par: Array = padrao[clampi(linha, 0, padrao.size() - 1)]
		p = Vector2(float(par[0]), float(par[1]))
	var desl: Array = dados().get("deslocamento_pose", {}).get(pose, [0, 0])
	if desl.size() >= 2:
		p += Vector2(float(desl[0]), float(desl[1]))
	return p

## Configuracao da camada do slot para o item: a do slot, a do tipo e a do proprio item.
## Vazio para acessórios guardados no bolso.
static func config(slot: String, it: Dictionary, parte: Dictionary = {}) -> Dictionary:
	var camada := String(Catalogo.slot(slot).get("camada", ""))
	if camada == "":
		return {}
	var out: Dictionary = dados().get("camadas", {}).get(camada, {}).duplicate()
	if out.is_empty():
		return {}
	var por_tipo: Dictionary = dados().get("por_tipo", {}).get(String(it.get("tipo", "")), {})
	for fonte in [por_tipo, parte]:
		for k in fonte:
			if not String(k).begins_with("_"):
				out[k] = fonte[k]
	out.erase("_nota")
	return out

# --- montagem ------------------------------------------------------------------------------------
## Liga ao corpo que as camadas acompanham (o AnimeSprite do ator, que e o pai deste no).
func montar(novo_corpo: AnimeSprite, nova_classe := "") -> void:
	corpo = novo_corpo
	classe = nova_classe

func definir_classe(nova: String, figurino := "") -> void:
	var troca_figurino := INSTRUMENTO_INICIAL.has(nova) and figurino != _figurino_instrumentos
	if nova == classe and not troca_figurino:
		return
	classe = nova
	_figurino_instrumentos = figurino
	_reconstruir()

## O cajado e o bordão iniciais já estão na pintura integral. Ao trocar uma das
## mãos, os dois slots passam a usar as transparências do figurino do próprio ator.
func separa_instrumentos() -> bool:
	if not INSTRUMENTO_INICIAL.has(classe):
		return false
	return itens.get("arma", "") != INSTRUMENTO_INICIAL[classe] or itens.has("mao_secundaria")

## Veste: slot -> id do item do catalogo (coop, NPCs, testes). Dicionario vazio tira tudo.
func vestir(novos: Dictionary) -> void:
	var limpo := {}
	for s in novos:
		if String(novos[s]) != "":
			limpo[String(s)] = String(novos[s])
	if limpo == itens:
		return
	itens = limpo
	_reconstruir()

## A criação, o jogo e a mochila compartilham o mesmo compositor. O item vestido
## ocupa seu encaixe antes do adorno cosmético. As tintas ficam no look persistido.
func vestir_cosmeticos(look: Dictionary) -> void:
	var novos := {}
	var tintas: Dictionary = look.get("tinta", {})
	for encaixe in ENCAIXES:
		var folha := String(COSMETICOS[encaixe].get(String(look.get(encaixe, "")), ""))
		if folha.is_empty():
			continue
		var slot := String(ENCAIXES[encaixe])
		var parte := {"folha": folha, "gira_na_queda": true}
		if slot == "chapeu":
			parte["ancora"] = "chapelaria"
		if folha == "bigode":
			parte["ancora"] = "rosto"
		if tintas.has(encaixe):
			parte["tinta"] = str(tintas[encaixe])
		novos[slot] = parte
	var tinta := str(tintas.get("corpo", ""))
	if novos == _cosmeticos and tinta == _tinta_corpo:
		return
	_cosmeticos = novos
	_tinta_corpo = tinta
	_reconstruir()

## Jogador local: segue o equipamento vestido no Inventario, na hora em que muda.
func seguir_inventario() -> void:
	if not _seguindo:
		_seguindo = true
		Inventario.mudou.connect(_ler_inventario)
		Personagem.mudou.connect(_ler_inventario)
	_ler_inventario()

func _ler_inventario() -> void:
	var d := {}
	var eq: Dictionary = Inventario.equipados()
	for s in eq:
		var p: Dictionary = Inventario.no_slot(String(s))
		if not p.is_empty():
			d[String(s)] = String(p.get("id", ""))
	vestir(d)

## Refaz as partes (itens ou classe mudaram). Arte nova: limpar_cache() antes.
func recarregar() -> void:
	_reconstruir()

func _reconstruir() -> void:
	for p in _partes:
		if is_instance_valid(p.sprite):
			p.sprite.hide()
			p.sprite.queue_free()
	_partes.clear()
	_arma_com_camada = false
	var ordem_slots: Array = []
	for s in Catalogo.slots():
		ordem_slots.append(String(s.id))
	for slot in ordem_slots:
		var id := String(itens.get(slot, ""))
		var it := Catalogo.item(id) if not id.is_empty() else {}
		var vis = it.get("visual", _cosmeticos.get(slot))
		if id.is_empty() and _cosmeticos.has(slot):
			id = String(_cosmeticos[slot].folha)
		if vis == null:
			continue
		var lista: Array = vis if typeof(vis) == TYPE_ARRAY else [vis]
		for parte in lista:
			if typeof(parte) != TYPE_DICTIONARY:
				continue
			var cfg := config(String(slot), it, parte)
			if cfg.is_empty():
				continue
			var oficio := INSTRUMENTO_INICIAL.has(classe) and String(it.get("tipo", "")) in ["cajado", "diapasao", "bordao", "grimorio", "terco"]
			var tex: Texture2D
			if oficio:
				if not separa_instrumentos() or _figurino_instrumentos.is_empty():
					continue
				var caminho := PASTA_ITENS.path_join("instrumentos/%s_%s.png" % [_figurino_instrumentos, id])
				if ResourceLoader.exists(caminho):
					tex = load(caminho) as Texture2D
				cfg["modo"] = "folha_inteira"
				cfg["quando"] = "instrumento"
				cfg["z"] = [3, 3, 3, 3, 3, 3, 3, 3]
			else:
				tex = textura_do_item(String(cfg.get("folha", "")), classe)
			if tex == null:
				continue
			var modo := String(cfg.get("modo", "ancorada"))
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var lado := CELULA if modo == "folha_inteira" else CELULA_ANCORADA
			s.hframes = maxi(1, tex.get_width() / lado)
			s.vframes = maxi(1, tex.get_height() / lado)
			var pivo: Array = cfg.get("pivo", [])
			s.offset = -PE if modo == "folha_inteira" else -PIVO_ANCORADA
			if modo == "ancorada" and pivo.size() == 2:
				s.offset = -Vector2(pivo[0], pivo[1])
			var tinta := String(cfg.get("tinta", _tinta_corpo if slot == "traje" else ""))
			if tinta != "" and Color.html_is_valid(tinta):
				s.modulate = Color.html(tinta)
			var folha: String = cfg.get("folha", "")
			var molde := folha if slot == "chapeu" and MODELAGEM.tem_molde(folha) else ""
			var z: Array = cfg.get("z", [])
			var quando := String(cfg.get("quando", "sempre"))
			_partes.append({"slot": String(slot), "sprite": s, "modo": modo, "quando": quando,
				"ancora": String(cfg.get("ancora", "cabeca")), "z": z, "item": id, "molde": molde,
				"gira_na_queda": cfg.get("gira_na_queda", false)})
			if slot == "arma" and quando != "livre":
				_arma_com_camada = true
	_ligar(not _partes.is_empty())
	for p in _partes:
		_visor.add_child(p.sprite)
	if _ativo:
		atualizar()
	mudou.emit()

static func _novo_visor(nome: String) -> SubViewport:
	var v := SubViewport.new()
	v.name = nome
	v.size = TAMANHO
	v.transparent_bg = true
	v.disable_3d = true
	v.gui_disable_input = true
	v.world_2d = World2D.new()
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	return v

static func _material_desmultiplicar() -> ShaderMaterial:
	if _desmultiplicar == null:
		var sh := Shader.new()
		sh.code = DESMULTIPLICAR
		_desmultiplicar = ShaderMaterial.new()
		_desmultiplicar.shader = sh
	return _desmultiplicar

func _ligar(ligar: bool) -> void:
	if ligar and _visor == null:
		# Dois provadores: o primeiro junta corpo e camadas (a mistura num fundo transparente
		# deixa a cor pre-multiplicada pelo alfa); o segundo divide pelo alfa e devolve uma
		# textura igual a um PNG comum, para a borda suave do desenho nao escurecer no 2D
		# nem no porto em 3D. O primeiro e filho do segundo: e desenhado antes dele.
		_saida = _novo_visor("FiguraEquipamento")
		add_child(_saida)
		_visor = _novo_visor("ProvadorEquipamento")
		_saida.add_child(_visor)
		var reta := Sprite2D.new()
		reta.centered = false
		reta.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		reta.material = _material_desmultiplicar()
		reta.texture = _visor.get_texture()
		_saida.add_child(reta)
		_copia_corpo = Sprite2D.new()
		_copia_corpo.centered = false
		_copia_corpo.offset = -PE
		_copia_corpo.position = MARGEM + PE
		_copia_corpo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_visor.add_child(_copia_corpo)
		_tela = Sprite2D.new()
		_tela.name = "FiguraEquipada"
		_tela.centered = false
		_tela.offset = -(MARGEM + PE)
		_tela.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tela.texture = _saida.get_texture()
		var ator := get_parent()
		ator.add_child(_tela)
		if corpo and corpo.get_parent() == ator:
			ator.move_child(_tela, corpo.get_index() + 1)
	if _visor == null:
		return
	var antes := _ativo
	_ativo = ligar
	_visor.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ligar else SubViewport.UPDATE_DISABLED
	_saida.render_target_update_mode = _visor.render_target_update_mode
	if not ligar:
		_tela.visible = false
		if antes and corpo:
			corpo.visible = not _no_porto_3d()

func _notification(what: int) -> void:
	# a figura composta e filha do ator: some junto com este no
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_tela) and not _tela.is_queued_for_deletion():
		_tela.queue_free()

func _no_porto_3d() -> bool:
	var ator := get_parent()
	return ator != null and bool(ator.get("no_porto_3d"))

# --- consultas -----------------------------------------------------------------------------------
## Ha pelo menos uma camada com arte: o ator mostra a figura composta.
func ativo() -> bool:
	return _ativo

## A figura composta (corpo + camadas) que esta na tela; o porto em 3D copia dela.
func tela() -> Sprite2D:
	return _tela

## A arma vestida tem camada com arte (o Player troca "_equipado" por "_maos" se houver).
func arma_com_camada() -> bool:
	return _arma_com_camada

## Partes montadas (testes e ferramentas): [{"slot", "sprite", "modo", "ancora", "quando", "z"}]
func partes() -> Array:
	return _partes

## O provador final (textura da figura composta, alfa comum): testes leem a imagem dele.
func visor() -> SubViewport:
	return _saida

## Posicao do pe do corpo dentro do provador (testes comparam pixels a partir daqui).
func pe_no_provador() -> Vector2:
	return MARGEM + PE

## z da parte na direcao (linha da folha do corpo).
static func z_da(parte: Dictionary, linha: int) -> int:
	var z: Array = parte.get("z", [])
	if z.is_empty():
		return 1
	return int(z[clampi(linha, 0, z.size() - 1)])

# --- quadro a quadro -------------------------------------------------------------------------------
## Acompanha o corpo: chame depois de o ator escolher o quadro e a cor do corpo (Actor faz isso
## no fim de _update_anim).
func atualizar() -> void:
	if not _ativo or corpo == null or corpo.texture == null:
		return
	corpo.visible = false
	_tela.visible = not _no_porto_3d()
	_tela.position = corpo.position
	_tela.scale = corpo.scale
	_tela.modulate = corpo.modulate
	if _copia_corpo.texture != corpo.texture:
		_copia_corpo.texture = corpo.texture
	_copia_corpo.hframes = corpo.hframes
	_copia_corpo.vframes = corpo.vframes
	_copia_corpo.frame = corpo.frame
	var colunas := maxi(1, corpo.hframes)
	var linha := corpo.frame / colunas
	var coluna := corpo.frame % colunas
	var folha := corpo.folha
	var prende_cabelo := false
	var tipo := "maos" if folha.ends_with("_maos") else ("livre" if folha.ends_with("_livre") else "")
	for p in _partes:
		var s: Sprite2D = p.sprite
		var quando: String = p.quando
		var ver := quando == "sempre" or quando == tipo
		if quando == "instrumento":
			var ator := get_parent()
			ver = tipo == "livre" and ator.has_method("_com_arma") and bool(ator.call("_com_arma"))
		if p.modo == "folha_inteira":
			ver = ver and coluna < s.hframes and linha < s.vframes
			if ver:
				s.frame = linha * s.hframes + coluna
				s.position = MARGEM + PE
		else:
			var r := 1 if corpo.pose == "acao" and s.vframes > 1 else 0
			ver = ver and linha < s.hframes
			if ver:
				s.frame = r * s.hframes + linha
				s.position = MARGEM + ancora(folha, p.ancora, linha, coluna, corpo.pose)
				s.rotation = 0.0
				if p.gira_na_queda and corpo.pose == "queda" and coluna >= 23 and coluna <= 25:
					var giro: Array = dados().get("chapeus_na_queda", {}).get(folha, [])
					if linha < giro.size():
						var ponto: Array = giro[linha][coluna - 23]
						s.rotation_degrees = float(ponto[2])
						# A pintura inclinada usa a guarda como matriz. A gola, o rosto
						# e as solas giram em torno do mesmo crânio, sem deslizamento.
						var matriz := _quadro_base_queda(folha, coluna)
						var base := ancora(folha, p.ancora, linha, matriz, "guarda")
						var topo := ancora(folha, "cabeca", linha, matriz, "guarda")
						s.position = MARGEM + Vector2(ponto[0], ponto[1]) + (base - topo).rotated(s.rotation).round()
				s.scale = Vector2.ONE
				if p.molde != "":
					_ajustar_chapeu(p, folha, linha, coluna)
					prende_cabelo = p.molde not in ["flor", "lenco_de_jangadeiro"]
				if p.slot == "calcado" and corpo.pose == "acao" and folha.begins_with("capoeirista_") and tipo == "livre" and coluna in [16, 17]:
					var outro := "sola_esq" if p.ancora == "sola_dir" else "sola_dir"
					var apoio := ancora(folha, outro, linha, coluna, corpo.pose)
					if s.position.y - MARGEM.y < apoio.y - 10.0:
						s.rotation_degrees = [-72, -60, -12, 60, 72, 62, -24, -62][linha]
				if p.ancora == "gola":
					var ponto_gola := ancora(folha, "gola", linha, coluna, corpo.pose)
					var quadril := ancora(folha, "quadril", linha, coluna, corpo.pose)
					if corpo.pose != "queda":
						s.rotation = clampf(Vector2.DOWN.angle_to(quadril - ponto_gola), -0.50, 0.50)
					if corpo.pose == "sentar" and coluna > 26:
						var pe1 := ancora(folha, "sola_esq", linha, coluna, corpo.pose)
						var pe2 := ancora(folha, "sola_dir", linha, coluna, corpo.pose)
						var altura := 42.0 if p.slot == "capa" else 33.0
						s.scale.y = clampf((maxf(pe1.y, pe2.y) - ponto_gola.y - 3.0) / altura, 0.4, 0.9)
		s.visible = ver
		s.z_index = z_da(p, linha)
	_copia_corpo.material = _cabelo_presente if prende_cabelo else null

# A capoeira cai a partir do dano, os demais desenhos a partir da guarda.
static func _quadro_base_queda(folha: String, coluna: int) -> int:
	return mini(21, coluna - 3) if folha.begins_with("capoeirista_") else 10

func _ajustar_chapeu(parte: Dictionary, folha: String, linha: int, coluna: int) -> void:
	var s := parte.sprite as Sprite2D
	var forma := MODELAGEM.medidas(folha, parte.molde, linha)
	s.scale = forma.escala
	s.offset = -Vector2(forma.pivo)
	var caindo := corpo.pose == "queda" and coluna >= 23 and coluna <= 25
	var giro: Array = dados().get("chapeus_na_queda", {}).get(folha, []) if caindo else []
	var base := _quadro_base_queda(folha, coluna) if linha < giro.size() else coluna
	var rosto := ancora(folha, "rosto", linha, base, corpo.pose)
	var topo := ancora(folha, "cabeca", linha, base, corpo.pose)
	var apoio := MODELAGEM.apoio(parte.molde, forma, linha, rosto, topo)
	if linha < giro.size():
		var ponto: Array = giro[linha][coluna - 23]
		s.rotation_degrees = float(ponto[2])
		apoio = Vector2(ponto[0], ponto[1]) + (apoio - topo).rotated(s.rotation).round()
	s.position = MARGEM + apoio
	if parte.molde in ["flor", "lenco_de_jangadeiro"]:
		return
	if _cabelo_presente == null:
		if _shader_cabelo == null:
			_shader_cabelo = Shader.new()
			_shader_cabelo.code = PRENDER_CABELO
		_cabelo_presente = ShaderMaterial.new()
		_cabelo_presente.shader = _shader_cabelo
	var centro := apoio
	if parte.molde == "capacete_de_escafandro":
		centro += Vector2(0, -float(forma.altura) * 0.27).rotated(s.rotation)
	_cabelo_presente.set_shader_parameter("centro", centro)
	_cabelo_presente.set_shader_parameter("eixo", Vector2.RIGHT.rotated(s.rotation))
	_cabelo_presente.set_shader_parameter("raio", Vector2(forma.largura * 0.80, forma.altura * 0.67))

## Copia parada do quadro atual (ecos da esquiva): corpo e camadas, pe na origem.
func copia() -> Node2D:
	var raiz := Node2D.new()
	raiz.scale = corpo.scale if corpo else Vector2.ONE
	var pilha: Array = [[0, -1, _copia_corpo]]
	var i := 0
	for p in _partes:
		var s: Sprite2D = p.sprite
		if s.visible:
			pilha.append([s.z_index, i, s])
		i += 1
	pilha.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	for e in pilha:
		var fonte: Sprite2D = e[2]
		var c := Sprite2D.new()
		c.texture = fonte.texture
		if fonte.material != null:
			c.material = fonte.material.duplicate()
		c.hframes = fonte.hframes
		c.vframes = fonte.vframes
		c.frame = fonte.frame
		c.centered = false
		c.offset = fonte.offset
		c.position = fonte.position - (MARGEM + PE)
		c.rotation = fonte.rotation
		c.scale = fonte.scale
		c.modulate = fonte.modulate
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		raiz.add_child(c)
	return raiz
