extends SceneTree
## Usado por teste_sair_fecha_o_jogo, em outro processo: abre o jogo e clica em Sair.
## Se o jogo continuar aberto, termina com código 3.


func _initialize() -> void:
	root.size = Vector2i(1600, 900)
	var principal: Control = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(principal)
	for i in 5:
		await process_frame
	var pos: Vector2 = principal.telas["menu"]._sair.get_global_rect().get_center()
	for apertar: bool in [true, false]:
		root.push_input(Eventos.clique(pos, apertar), true)
		await process_frame
	for i in 10:
		await process_frame
	quit(3)
