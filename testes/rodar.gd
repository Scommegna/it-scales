extends SceneTree
## Roda todos os arquivos testes/teste_*.gd e sai com código 1 se algo falhar.
## Um erro do Godot durante um teste também conta como falha.


func _initialize() -> void:
	var vigia := ErrosDoGodot.new()
	OS.add_logger(vigia)
	SaveDeTeste.usar()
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
			vigia.lista.clear()
			Idiomas.escolher("pt")
			DirAccess.remove_absolute(Progresso.salvo)
			await t.preparar()
			await t.call(metodo.name)
			await t.limpar()
			for erro in vigia.lista:
				t.falhas.append("erro do Godot: " + erro)
			total += 1
			print("  %s %s" % ["ok   " if t.falhas.is_empty() else "FALHA", metodo.name.trim_prefix("teste_").replace("_", " ")])
			for f in t.falhas:
				print("        ", f)
			if not t.falhas.is_empty():
				ruins += 1
	SaveDeTeste.apagar()
	print("%d testes, %d com falha." % [total, ruins])
	quit(1 if ruins > 0 or total == 0 else 0)
