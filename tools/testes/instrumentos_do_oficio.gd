extends RefCounted
## Trocas nas mãos preservam o instrumento desenhado na guarda do ofício.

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
	if Inventario.no_slot("arma").get("id") != principal or Inventario.no_slot("mao_secundaria").get("id") != auxiliar:
		erros.append("O equipamento do ofício deve continuar vestido em cada slot.")
	_conferir_guarda(p, erros)
	Inventario.desequipar("mao_secundaria")
	_conferir_guarda(p, erros)
	Inventario.desequipar("arma")
	_conferir_guarda(p, erros)
	p._guarda_restante = 0.0
	p._update_anim(0.0)
	if p.atlas != p.prefixo_atlas + "_livre":
		erros.append("Em repouso, %s deve voltar ao figurino de mãos livres." % p.classe_id)

static func _conferir_guarda(p: Player, erros: PackedStringArray) -> void:
	p._update_anim(0.0)
	if p.anime.pose != "guarda" or p.atlas != p.prefixo_atlas + "_equipado":
		erros.append("A guarda de %s deve usar o instrumento do figurino de classe." % p.classe_id)
	if p.equipamento_visual.partes().any(func(parte): return parte.slot in ["arma", "mao_secundaria"]):
		erros.append("Os itens da bolsa sobrepuseram uma arma ao desenho da classe.")
