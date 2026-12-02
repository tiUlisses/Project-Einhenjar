extends RefCounted
## Kits das cinco escolas de Fortaleza no recorte jogável da greve.
## A ordem dos nomes, ações, custos e tempos coincide com as teclas Q, E e F.

const CLASSES := {
	"espadachim": {
		"nome": "Espadachim", "recurso": "Fôlego", "ataque": "Corte de espada",
		"descricao": "Segura a linha com espada e escudo. Acertar cortes recupera Fôlego.",
		"preparo": "", "habilidades": ["Estocada", "Guarda de Escudo", "Corte Circular"],
		"acoes": ["estocada", "guarda", "corte"], "custos": [15, 20, 35], "tempos": [3.0, 6.0, 7.0],
		"vida": 260, "velocidade": 167.0, "cadencia": 0.37, "cor": Color("#e4b27b"), "icone": 0,
	},
	"mago": {
		"nome": "Mago", "recurso": "Mana", "ataque": "Centelha de Lume",
		"descricao": "Canaliza Lume pelo grimório. A Mana alimenta feixes e explosões à distância.",
		"preparo": "", "habilidades": ["Feixe de Lume", "Onda Arcana", "Ignição"],
		"acoes": ["feixe", "onda", "ignicao"], "custos": [14, 20, 30], "tempos": [3.6, 6.0, 7.5],
		"vida": 175, "velocidade": 169.0, "cadencia": 0.43, "cor": Color("#79dce5"), "icone": 3,
	},
	"arqueiro": {
		"nome": "Arqueiro", "recurso": "Foco", "ataque": "Disparo de arco",
		"descricao": "Usa flechas precisas e recupera Foco quando firma os pés.",
		"preparo": "", "habilidades": ["Flecha Perfurante", "Tiro Triplo", "Chuva de Flechas"],
		"acoes": ["perfurante", "triplo", "chuva"], "custos": [18, 22, 34], "tempos": [3.6, 5.0, 8.0],
		"vida": 195, "velocidade": 185.0, "cadencia": 0.33, "cor": Color("#bed69a"), "icone": 6,
	},
	"acolito": {
		"nome": "Acólito", "recurso": "Graça", "ataque": "Luz votiva",
		"descricao": "Ampara os aliados com a Graça do terço e repele oponentes com luz.",
		"preparo": "", "habilidades": ["Prece de Cura", "Repulsão", "Círculo de Graça"],
		"acoes": ["prece", "repulsao", "circulo"], "custos": [22, 16, 32], "tempos": [5.0, 4.5, 8.0],
		"vida": 215, "velocidade": 172.0, "cadencia": 0.36, "cor": Color("#ffe3a1"), "icone": 9,
	},
	"atirador": {
		"nome": "Atirador", "recurso": "Pólvora", "ataque": "Tiro de garrucha",
		"descricao": "Combina tiros rápidos, rolamentos e recarga ativa de pólvora.",
		"preparo": "Recarga ativa", "habilidades": ["Tiro de Rolamento", "Leque de Chumbo", "Cartucho de Lume"],
		"acoes": ["rolamento", "leque", "cartucho"], "custos": [0, 0, 0], "tempos": [6.0, 5.0, 10.0],
		"vida": 220, "velocidade": 175.0, "cadencia": 0.24, "cor": Color("#ebc888"), "icone": 12,
	},
}
