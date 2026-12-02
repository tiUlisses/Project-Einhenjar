extends RefCounted
## Nome e frase de apresentacao das cinco escolas na tela de criacao (texto do Codex).
## O combate de cada classe (basico, recurso, mecanica, habilidades e numeros) fica em
## data/classe_<id>.json e scripts/combat/kits/kit_<id>.gd.

const CLASSES := {
	"espadachim": {"nome": "Espadachim", "descricao": "Segura a linha com espada e escudo. Acertar cortes recupera Fôlego."},
	"mago": {"nome": "Mago", "descricao": "Canaliza Lume pelo grimório. A Mana alimenta feixes e explosões à distância."},
	"arqueiro": {"nome": "Arqueiro", "descricao": "Usa flechas precisas e recupera Foco quando firma os pés."},
	"acolito": {"nome": "Acólito", "descricao": "Ampara os aliados com a Graça do terço e repele oponentes com luz."},
	"atirador": {"nome": "Atirador", "descricao": "Combina tiros rápidos, rolamentos e recarga ativa de pólvora."},
}
