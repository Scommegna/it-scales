class_name SaveDeTeste
extends RefCounted
## Separa os testes do save e do idioma de quem joga. Todo script que abre o jogo
## para testar chama usar() antes e apagar() no fim.


static func usar() -> void:
	Idiomas.preferencias = "user://preferencias_teste_%d.cfg" % OS.get_process_id()
	Progresso.salvo = "user://progresso_teste_%d.cfg" % OS.get_process_id()
	apagar()


static func apagar() -> void:
	DirAccess.remove_absolute(Idiomas.preferencias)
	DirAccess.remove_absolute(Progresso.salvo)
