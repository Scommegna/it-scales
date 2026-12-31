class_name ErrosDoGodot
extends Logger
## Guarda os erros que o Godot acusa enquanto o jogo roda. Avisos ficam de fora.

var lista: Array[String] = []


func _log_error(_funcao: String, arquivo: String, linha: int, codigo: String, motivo: String,
		_no_editor: bool, tipo: int, _pilhas: Array[ScriptBacktrace]) -> void:
	if tipo != ERROR_TYPE_WARNING:
		lista.append("%s (%s:%d)" % [motivo if motivo != "" else codigo, arquivo, linha])
