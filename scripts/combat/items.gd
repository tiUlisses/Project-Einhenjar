class_name Items
extends RefCounted
## Catalogo de itens da demo.

const DB := {
	"reis": {"nome": "Réis", "icone": "reis", "desc": "Moedas de cobre e prata que passam de mão em mão na feira. Pagam o refino, a reedição e a retirada de cordéis."},
	"lume": {"nome": "Lasca de Lume", "icone": "lume", "desc": "Ainda pulsa uma luz azul na fratura da pedra. O ferreiro consome lascas de Lume para refinar armas e peças de proteção."},
	"polvora_fina": {"nome": "Pólvora fina", "icone": "polvora_fina", "desc": "Pó escuro embrulhado em papel encerado, recolhido dos homens armados do cais. Guarde na bolsa como material de oficina."},
	"livro_caixa": {"nome": "Livro-caixa da Casa Studart", "icone": "livro_caixa", "desc": "As colunas cruzam nomes, navios e pagamentos da Casa Studart. Em suas mãos, o livro vira prova de quem financia o tráfico no porto."},
	"pagina_cobrador": {"nome": "Página arrancada do Cobrador", "icone": "pagina_cobrador", "desc": "Folha solta do livro do Cobrador. Os nomes de quem deve continuam a se mexer mesmo depois que a pena para."},
}

static func name_of(id: String) -> String:
	if DB.has(id):
		return DB[id].nome
	return Contexto.item(id).get("nome", id)  # itens de historia do prologo (data/itens.json)
