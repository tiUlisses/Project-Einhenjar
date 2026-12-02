extends RefCounted
## A bolsa real escolhe as duas camadas. A retirada da secundária também precisa
## devolver o bordão inicial à sua pintura integral quando esse for o único item.

static func conferir(p: Player, erros: PackedStringArray) -> void:
	var teto_anterior := Personagem.liberar_teto
	Personagem.liberar_teto = true
	while int(Personagem.data.nivel) < 5:
		Personagem.ganhar_xp(Personagem.xp_para_proximo(), "ensaio dos instrumentos")
	Personagem.liberar_teto = teto_anterior
	var mago := p.classe_id == "mago"
	var principal := "diapasao_de_aprendiz" if mago else "bordao_de_romeiro"
	var auxiliar := "caderno_de_formulas" if mago else "terco_de_coquinho"
	for id in [principal, auxiliar]:
		var peca := Inventario.criar_peca(id)
		if peca.is_empty() or Inventario.equipar(int(peca.uid)) != "":
			erros.append("Não foi possível vestir %s em %s." % [id, p.classe_id])
			return
	p.velocity = Vector2.ZERO
	p.attack_anim = 0.0
	p.hurt_anim = 0.0
	p._guarda_restante = 1.8
	p._update_anim(0.0)
	var desejadas := [principal, auxiliar]
	var vistas := _visiveis(p)
	if p.anime.pose != "guarda" or not p.atlas.ends_with("_livre") or vistas.size() != 2 or not vistas.has(principal) or not vistas.has(auxiliar):
		erros.append("Guarda de %s: esperava %s sobre os punhos, recebeu %s." % [p.classe_id, desejadas, vistas])
	Inventario.desequipar("mao_secundaria")
	p._update_anim(0.0)
	vistas = _visiveis(p)
	if mago and (not p.atlas.ends_with("_livre") or vistas != [principal]):
		erros.append("O Mago deveria conservar apenas a vara-diapasão ao guardar o caderno.")
	elif not mago and (not p.atlas.ends_with("_equipado") or not vistas.is_empty()):
		erros.append("O Acólito deveria conservar apenas o bordão pintado ao guardar o terço.")
	Inventario.desequipar("arma")
	p._update_anim(0.0)
	if not p.atlas.ends_with("_livre") or not _visiveis(p).is_empty():
		erros.append("Um instrumento de %s continuou visível após esvaziar as duas mãos." % p.classe_id)
	print("instrumentos por slot: ", p.classe_id, " ", principal, " + ", auxiliar, ", retirada independente")

static func _visiveis(p: Player) -> Array:
	var visiveis := []
	for parte in p.equipamento_visual.partes():
		if parte.quando == "instrumento" and parte.sprite.visible:
			var caminho: String = parte.sprite.texture.resource_path
			if caminho.ends_with("/%s_%s.png" % [p.prefixo_atlas, parte.item]):
				visiveis.append(String(parte.item))
	return visiveis
