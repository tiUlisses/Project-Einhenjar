extends Node
## Regressão de migração e isolamento de campanha. Use um perfil de QA vazio.

const OUTRAS_CLASSES := ["espadachim", "arqueiro", "acolito", "mago"]

var feitos := 0
var falhas: Array[String] = []

func comparar(ok: bool, titulo: String) -> void:
	feitos += 1
	if not ok:
		falhas.append(titulo)

func _ready() -> void:
	call_deferred("_testar")

func _testar() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Einhenhar-QA-"):
		push_error("Use uma cópia com config/custom_user_dir_name com prefixo Einhenhar-QA-.")
		get_tree().quit(2)
		return
	var pasta := DirAccess.open("user://")
	for nome in pasta.get_files():
		if nome.ends_with(".json"):
			push_error("O perfil de QA já contém dados. Escolha um diretório vazio.")
			get_tree().quit(2)
			return
	comparar(Personagem.erros_de_dados().is_empty(), "catálogo de classes")
	var reservado := Personagem.nova_ficha("atirador")
	reservado.merge({"criado": true, "nome": "Benedito", "origem": "jangadeiro", "nivel": 5, "xp": 73}, true)
	var legado := FileAccess.open(Personagem.SAVE_PATH, FileAccess.WRITE)
	legado.store_string(JSON.stringify(reservado))
	legado.close()
	var original := FileAccess.get_sha256(Personagem.SAVE_PATH)
	comparar(WorldState.abrir_personagem("atirador", {"nome": "Benedito", "cabelo": 1}, false) == OK, "migrar ficha antiga")
	comparar(Personagem.data.nivel == 5 and Personagem.data.xp == 73, "migração preserva nível e XP")
	var reputacao_inicial: Dictionary = WorldState.data.reputacao.duplicate()
	Personagem.ganhar_xp(5)
	WorldState.set_flag("teste_checkpoint")
	comparar(WorldState.save() == OK, "gravar ficha e mundo")
	var atirador := FileAccess.get_sha256(WorldState.SAVE_PATH)
	for classe in Personagem.ORDEM_CLASSES:
		comparar(WorldState.abrir_personagem(classe, {"nome": "Ana"}, true) == OK, "entrar no ensaio " + classe)
		comparar(Personagem.data.classe == classe and Personagem.data.nivel == 1, "nível de ensaio " + classe)
		var player := Player.new()
		player.classe_id = classe
		for i in 3:
			var id := player.habilidade_no_slot("hab_%d" % (i + 1))
			comparar(id != "" and Personagem.habilidade(id).get("implementada", false), "técnica de ensaio " + classe + "/" + id)
		player.free()
		WorldState.set_flag("apenas_ensaio")
		Personagem.ganhar_xp(250)
		Personagem.save()
		WorldState.save()
	comparar(FileAccess.get_sha256(WorldState.SAVE_PATH) == atirador, "ensaios preservam a campanha")
	comparar(WorldState.abrir_personagem("atirador", {"nome": "Benedito"}, false) == OK, "retomar atirador")
	comparar(Personagem.data.nivel == 5 and Personagem.data.xp == 78, "restaurar XP original e novo")
	comparar(WorldState.flag("teste_checkpoint") and not WorldState.flag("apenas_ensaio") and WorldState.data.reputacao == reputacao_inicial, "restaurar flags sem duplicar reputação")
	comparar(FileAccess.get_sha256(Personagem.SAVE_PATH) == original, "arquivo de migração preservado")
	for classe in OUTRAS_CLASSES:
		comparar(WorldState.abrir_personagem(classe, {"nome": "Ana", "origem": "jangadeiro", "roupa": 1}, false) == OK, "campanha " + classe)
		var previa := Personagem.derivados_criacao(classe, Personagem.classe(classe).sugestao)
		comparar(previa.vida == Personagem.derivados().vida, "prévia de vida " + classe)
		for i in 3:
			var id := Personagem.habilidade_no_slot("hab_%d" % (i + 1))
			comparar(id != "" and Personagem.grau(id) == 1, "técnica de campanha " + classe + "/" + id)
		Personagem.ganhar_xp(230)
		WorldState.save()
	for classe in OUTRAS_CLASSES:
		var ficha: Dictionary = WorldState.dados_da_classe(classe).ficha
		comparar(ficha.nivel == 2 and ficha.xp == 130, "campanha independente " + classe)
	for erro in falhas:
		push_error(erro)
	print("Progressão integrada: ", feitos, " verificações, ", falhas.size(), " erros.")
	get_tree().quit(0 if falhas.is_empty() else 1)
