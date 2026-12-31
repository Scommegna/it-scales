extends TesteGit
## O que sai a cada merge na main: o número da versão e o que vai dentro do jogo exportado.


func teste_primeira_versao() -> void:
	igual(_proxima_versao(), "0.1.0", "versão sem nenhuma tag")


func teste_numero_segue_o_tipo_dos_commits() -> void:
	for caso: Array in [
		["v0.2.3", ["fix: fio solto"], "0.2.4"],
		["v0.2.3", ["docs: guia", "ci: esteira"], "0.2.4"],
		["v0.2.3", ["feat: capítulo novo", "fix: fio solto"], "0.3.0"],
		["v0.2.3", ["feat(quadro): zoom"], "0.3.0"],
		["v0.2.3", ["refactor!: muda o save"], "0.3.0"],
		["v1.2.3", ["feat: capítulo novo"], "1.3.0"],
		["v1.2.3", ["fix(save)!: muda o save", "feat: capítulo novo"], "2.0.0"],
		["v0.9.0", ["fix: fala da feat: antiga"], "0.9.1"],
	]:
		_git(["tag", caso[0]])
		for mensagem: String in caso[1]:
			_commit(mensagem)
		igual(_proxima_versao(), caso[2], "%s com %s" % [caso[0], caso[1]])
		_git(["tag", "-d", caso[0]])


func teste_vale_a_maior_tag_e_os_commits_do_merge() -> void:
	_git(["tag", "v0.9.0"])
	_commit("fix: fio solto")
	_git(["tag", "v0.10.0"])
	_na_branch("feat/nova", "feat: nova")
	_git(["switch", "--quiet", "main"])
	_git(["merge", "--quiet", "--no-ff", "--no-edit", "feat/nova"])
	igual(_proxima_versao(), "0.11.0", "versão depois do merge")


func teste_commit_ja_publicado_nao_ganha_outra_versao() -> void:
	_commit("feat: capítulo novo")
	_git(["tag", "v0.1.0"])
	igual(_proxima_versao(), "", "versão do mesmo commit")
	_git(["switch", "--quiet", "--detach", "HEAD~1"])
	igual(_proxima_versao(), "", "versão de um commit anterior ao publicado")


func teste_jogo_exportado_leva_so_o_que_a_pessoa_usa() -> void:
	for sistema: String in ["Linux", "Windows", "macOS"]:
		var arquivos := _exportar(sistema)
		for essencial: String in ["project.binary", "scripts/simulacao.gdc", "traducoes/en.po", "traducoes/es.po"]:
			conferir(essencial in arquivos, "%s deveria levar %s" % [sistema, essencial])
		for caminho in _fases_do_jogo():
			conferir(caminho in arquivos, "%s deveria levar %s" % [sistema, caminho])
		for arquivo in arquivos:
			for pasta_de_fora: String in ["testes/", "guia/", "publicacao/", "imagens/", ".claude/", ".github/"]:
				conferir(not arquivo.begins_with(pasta_de_fora), "%s não deveria levar %s" % [sistema, arquivo])


func _proxima_versao() -> String:
	var programa := ProjectSettings.globalize_path("res://publicacao/versao.sh")
	var saida: Array = []
	var codigo := OS.execute("env", ["-C", pasta.get_current_dir(), programa], saida, true)
	igual(codigo, 0, "código de saída de versao.sh")
	return saida[0].strip_edges()


## Exporta só o conteúdo, que dispensa os modelos de exportação, e devolve os arquivos dele.
func _exportar(sistema: String) -> PackedStringArray:
	var destino := pasta.get_current_dir().path_join(sistema + ".zip")
	var projeto := ProjectSettings.globalize_path("res://")
	OS.execute(OS.get_executable_path(), ["--headless", "--path", projeto, "--export-pack", sistema, destino])
	var pacote := ZIPReader.new()
	igual(pacote.open(destino), OK, "abrir o pacote de " + sistema)
	return pacote.get_files()


func _fases_do_jogo() -> Array[String]:
	var caminhos: Array[String] = []
	for arquivo in DirAccess.get_files_at("res://scripts/fases"):
		if arquivo.ends_with(".gd"):
			caminhos.append("scripts/fases/" + arquivo + "c")
	return caminhos
