class_name Items
extends RefCounted
## Catalogo de itens da demo.

const DB := {
	"reis": {"nome": "Réis", "icone": "reis", "desc": "Moedas do Império."},
	"lume": {"nome": "Lasca de Lume", "icone": "lume", "desc": "Pedra-viva que acende os lampiões de Fortaleza."},
	"polvora_fina": {"nome": "Pólvora fina", "icone": "polvora_fina", "desc": "Material para melhorar a garrucha."},
	"livro_caixa": {"nome": "Livro-caixa da Casa Studart", "icone": "livro_caixa", "desc": "Nomes, valores e navios. A prova de quem financia o tráfico."},
	"pagina_cobrador": {"nome": "Página arrancada do Cobrador", "icone": "pagina_cobrador", "desc": "Os nomes escritos nela ainda se mexem."},
}

static func name_of(id: String) -> String:
	return DB.get(id, {}).get("nome", id)
