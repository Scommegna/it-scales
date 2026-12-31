extends SceneTree
## Roda todos os arquivos testes/teste_*.gd e sai com código 1 se algo falhar.
## Um erro do Godot durante um teste também conta como falha.


class Vigia extends Logger:
	var erros: Array[String] = []

	func _log_error(_funcao: String, arquivo: String, linha: int, codigo: String, motivo: String,
			_no_editor: bool, tipo: int, _pilhas: Array[ScriptBacktrace]) -> void:
		if tipo != ERROR_TYPE_WARNING:
			erros.append("%s (%s:%d)" % [motivo if motivo != "" else codigo, arquivo, linha])


func _initialize() -> void:
	var vigia := Vigia.new()
	OS.add_logger(vigia)
	Idiomas.preferencias = "user://preferencias_teste_%d.cfg" % OS.get_process_id() # não mexe na escolha de quem joga
	Progresso.salvo = "user://progresso_teste_%d.cfg" % OS.get_process_id() # nem no progresso
	var filtro := OS.get_cmdline_user_args()
	var total := 0
	var ruins := 0
	for arquivo in DirAccess.get_files_at("res://testes"):
		if not arquivo.begins_with("teste_") or not arquivo.ends_with(".gd"):
			continue
		if not filtro.is_empty() and arquivo.get_basename() not in filtro:
			continue
		print(arquivo)
		var roteiro: GDScript = load("res://testes/" + arquivo)
		if roteiro == null or not roteiro.can_instantiate():
			print("  FALHA não foi possível carregar o arquivo")
			ruins += 1
			continue
		for metodo in roteiro.get_script_method_list():
			if not metodo.name.begins_with("teste_"):
				continue
			var t: Teste = roteiro.new()
			t.arvore = self
			vigia.erros.clear()
			Idiomas.escolher("pt")
			DirAccess.remove_absolute(Progresso.salvo)
			await t.preparar()
			await t.call(metodo.name)
			await t.limpar()
			for erro in vigia.erros:
				t.falhas.append("erro do Godot: " + erro)
			total += 1
			print("  %s %s" % ["ok   " if t.falhas.is_empty() else "FALHA", metodo.name.trim_prefix("teste_").replace("_", " ")])
			for f in t.falhas:
				print("        ", f)
			if not t.falhas.is_empty():
				ruins += 1
	DirAccess.remove_absolute(Idiomas.preferencias)
	DirAccess.remove_absolute(Progresso.salvo)
	print("%d testes, %d com falha." % [total, ruins])
	quit(1 if ruins > 0 or total == 0 else 0)
