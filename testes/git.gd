class_name TesteGit
extends Teste
## Base dos testes que usam o Git. Cada teste usa um repositório temporário, nunca o do projeto.

var pasta: DirAccess


func preparar() -> void:
	pasta = DirAccess.create_temp("git")
	_git(["init", "--quiet", "--initial-branch=main"])
	_git(["config", "user.name", "Teste"])
	_git(["config", "user.email", "teste@example.com"])
	_git(["config", "commit.gpgsign", "false"])
	_git(["config", "core.hooksPath", "/dev/null"])
	_commit_com_arquivo("começo")


func limpar() -> void:
	OS.execute("rm", ["-rf", pasta.get_current_dir()])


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
