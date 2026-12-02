extends SceneTree
## Empacota os recursos já importados pelo Godot e os PNGs originais dos personagens.

const PASTAS := ["autoload", "scripts", "scenes", "data", "assets/sprites",
	"assets/interface", "assets/shaders", "assets/tiles", "assets/porto_3d", "assets/visuais"]
const ESTUDO := ["res://scenes/cais_25d.tscn", "res://scripts/estudo_cais.gd"]
var pacote := PCKPacker.new()
var incluidos: Dictionary = {}

func _initialize() -> void:
	var argumentos := OS.get_cmdline_user_args()
	var destino := ProjectSettings.globalize_path("res://build/Einhenhar-Saga-anime-compacto.pck")
	if not argumentos.is_empty():
		destino = ProjectSettings.globalize_path(argumentos[0])
	if DirAccess.make_dir_recursive_absolute(destino.get_base_dir()) != OK:
		push_error("Não foi possível criar a pasta de destino.")
		quit(1)
		return
	var temporario := destino + ".tmp"
	var erro := pacote.pck_start(temporario)
	for pasta: String in PASTAS:
		if erro == OK:
			erro = _pasta("res://" + pasta)
	for arquivo: String in ["res://project.godot", "res://.godot/global_script_class_cache.cfg", "res://.godot/uid_cache.bin"]:
		if erro == OK:
			erro = _arquivo(arquivo)
	if erro == OK:
		erro = pacote.flush()
	if erro == OK:
		erro = DirAccess.rename_absolute(temporario, destino)
	if erro != OK:
		push_error("Falha ao empacotar a demo: " + error_string(erro))
		quit(1)
		return
	print("Demo empacotada em ", destino, " com ", incluidos.size(), " arquivos.")
	quit()

func _pasta(pasta: String) -> Error:
	for nome in DirAccess.get_directories_at(pasta):
		var erro := _pasta(pasta.path_join(nome))
		if erro != OK:
			return erro
	for nome in DirAccess.get_files_at(pasta):
		var caminho := pasta.path_join(nome)
		if caminho in ESTUDO or nome.begins_with(".") or nome.ends_with(".uid"):
			continue
		var erro := _arquivo(caminho)
		if erro != OK:
			return erro
		if nome.ends_with(".import"):
			var configuracao := ConfigFile.new()
			erro = configuracao.load(caminho)
			if erro != OK:
				return erro
			for convertido: String in configuracao.get_value("deps", "dest_files", PackedStringArray()):
				erro = _arquivo(convertido)
				if erro != OK:
					return erro
	return OK

func _arquivo(caminho: String) -> Error:
	if incluidos.has(caminho):
		return OK
	if not FileAccess.file_exists(caminho):
		push_error("Recurso ausente. Importe o projeto no Godot antes de gerar o pacote: " + caminho)
		return ERR_FILE_NOT_FOUND
	var erro := pacote.add_file(caminho, ProjectSettings.globalize_path(caminho))
	if erro == OK:
		incluidos[caminho] = true
	return erro
