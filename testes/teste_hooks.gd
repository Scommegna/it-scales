extends Teste
## Os hooks do Git em .githooks: nada de commit direto na main e mensagem no padrão.
## Cada teste usa um repositório temporário, nunca o do projeto.

var pasta: DirAccess


func preparar() -> void:
	pasta = DirAccess.create_temp("hooks")
	_git(["init", "--quiet", "--initial-branch=main"])
	_git(["config", "user.name", "Teste"])
	_git(["config", "user.email", "teste@example.com"])
	_git(["config", "commit.gpgsign", "false"])
	_git(["config", "core.hooksPath", "/dev/null"])
	_commit_com_arquivo("começo")
	_git(["config", "core.hooksPath", ProjectSettings.globalize_path("res://.githooks")])


func limpar() -> void:
	OS.execute("rm", ["-rf", pasta.get_current_dir()])


func teste_main_barra_commit_direto() -> void:
	conferir(not _commit("feat: direto na main"), "commit na main deveria ser barrado")
	conferir(not _commit("feat: sem verificar", ["--no-verify"]), "--no-verify não deveria liberar a main")
	conferir(not _git(["commit", "--quiet", "--amend", "-m", "feat: emenda"]), "amend na main deveria ser barrado")
	igual(_total_de_commits(), 1, "commits na main")


func teste_main_barra_cherry_pick_e_revert() -> void:
	_na_branch("feat/nova", "feat: nova")
	_git(["switch", "--quiet", "main"])
	conferir(not _git(["cherry-pick", "--allow-empty", "feat/nova"]), "cherry-pick na main deveria ser barrado")
	_git(["reset", "--hard"])
	conferir(not _git(["revert", "--no-edit", "HEAD"]), "revert na main deveria ser barrado")
	igual(_total_de_commits(), 1, "commits na main")
	_git(["reset", "--hard"])
	_git(["switch", "--quiet", "feat/nova"])
	conferir(_git(["revert", "--no-edit", "main"]), "revert em outra branch deveria passar")


func teste_main_aceita_merge_e_pull() -> void:
	_na_branch("feat/nova", "feat: nova")
	_git(["switch", "--quiet", "main"])
	conferir(_git(["merge", "--no-ff", "--no-edit", "feat/nova"]), "merge com commit deveria passar")
	_na_branch("feat/outra", "feat: outra")
	_git(["switch", "--quiet", "main"])
	conferir(_git(["pull", "--quiet", ".", "feat/outra"]), "pull deveria passar")
	igual(_total_de_commits(), 4, "commits na main")


func teste_main_aceita_merge_com_conflito_resolvido() -> void:
	_git(["switch", "--quiet", "-c", "feat/a"])
	_commit_com_arquivo("a")
	_git(["switch", "--quiet", "-c", "feat/b", "main"])
	_commit_com_arquivo("b")
	_git(["switch", "--quiet", "main"])
	_git(["merge", "--quiet", "feat/a"])
	conferir(not _git(["merge", "feat/b"]), "o merge deveria parar no conflito")
	_escrever("resolvido")
	_git(["add", "."])
	conferir(_git(["commit", "--no-edit"]), "concluir o merge deveria passar")


func teste_branch_aceita_mensagem_no_padrao() -> void:
	_git(["switch", "--quiet", "-c", "feat/nova"])
	for mensagem: String in [
		"feat: capítulo novo",
		"fix(quadro): fio solto",
		"refactor!: muda o save",
		"docs: guia\n\nCorpo livre.",
		"Revert \"feat: capítulo novo\"",
		"fixup! feat: capítulo novo",
	]:
		conferir(_commit(mensagem), "deveria aceitar: " + mensagem)


func teste_branch_barra_mensagem_fora_do_padrao() -> void:
	_git(["switch", "--quiet", "-c", "feat/nova"])
	for mensagem: String in [
		"capítulo novo",
		"Feat: maiúscula",
		"feat:sem espaço",
		"feat: ",
		"feat(): escopo vazio",
		"novidade: tipo que não existe",
		"#12 capítulo novo",
		"capítulo novo\n\nfeat: só no corpo",
	]:
		conferir(not _commit(mensagem), "deveria barrar: " + mensagem)
	igual(_total_de_commits(), 1, "commits na branch")


func _na_branch(nome: String, mensagem: String) -> void:
	_git(["switch", "--quiet", "-c", nome])
	conferir(_commit(mensagem), "commit em %s deveria passar" % nome)


## A mensagem vai em um arquivo porque OS.execute() estraga argumentos com aspas.
func _commit(mensagem: String, opcoes: Array[String] = []) -> bool:
	_escrever(mensagem, ".git/mensagem")
	return _git(["commit", "--quiet", "--allow-empty", "-F", ".git/mensagem"] + opcoes)


func _commit_com_arquivo(conteudo: String) -> void:
	_escrever(conteudo)
	_git(["add", "."])
	conferir(_commit("feat: " + conteudo), "commit com arquivo deveria passar")


func _escrever(conteudo: String, nome := "arquivo.txt") -> void:
	var arquivo := FileAccess.open(pasta.get_current_dir().path_join(nome), FileAccess.WRITE)
	arquivo.store_string(conteudo)


func _total_de_commits() -> int:
	var saida: Array = []
	OS.execute("git", ["-C", pasta.get_current_dir(), "rev-list", "--count", "HEAD"], saida)
	return int(saida[0])


## Devolve se o comando deu certo.
func _git(argumentos: Array) -> bool:
	var saida: Array = []
	return OS.execute("git", ["-C", pasta.get_current_dir()] + argumentos, saida, true) == 0
