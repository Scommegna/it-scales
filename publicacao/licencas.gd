extends SceneTree
## Junta em um arquivo as licenças do jogo, da fonte e do Godot, que precisam acompanhar
## o que é distribuído. Uso: godot --headless --path . --script res://publicacao/licencas.gd -- saida.txt

const DO_PROJETO := {
	"It Scales!": "res://LICENSE",
	"Inter": "res://fontes/LICENCA-Inter.txt",
}


func _initialize() -> void:
	var partes: Array[String] = []
	for nome: String in DO_PROJETO:
		partes.append(_secao(nome, FileAccess.get_file_as_string(DO_PROJETO[nome])))
	partes.append(_secao("Godot Engine", Engine.get_license_text()))
	partes.append(_secao("Godot Engine: third-party components", _componentes()))
	var licencas := Engine.get_license_info()
	for nome: String in licencas:
		partes.append(_secao(nome, licencas[nome]))
	var arquivo := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	arquivo.store_string("\n".join(partes))
	quit()


func _secao(titulo: String, texto: String) -> String:
	return "%s\n%s\n\n%s\n" % [titulo, "=".repeat(titulo.length()), texto.strip_edges()]


func _componentes() -> String:
	var linhas: Array[String] = []
	for componente: Dictionary in Engine.get_copyright_info():
		for parte: Dictionary in componente.parts:
			linhas.append("%s: © %s (%s)" % [componente.name, "; ".join(parte.copyright), parte.license])
	return "\n".join(linhas)
