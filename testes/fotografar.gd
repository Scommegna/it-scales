extends SceneTree
## Ferramenta de quem testa: abre uma fase como ela começa, roda a simulação até um instante e
## guarda a imagem da tela. Precisa de tela: uma janela aparece por um momento.
## Uso: godot --path . --script res://testes/fotografar.gd -- 2.8 /tmp/fase.png [ms] [idioma]

const TELA := Vector2i(1600, 900)


func _initialize() -> void:
	var opcoes := OS.get_cmdline_user_args()
	if opcoes.size() < 2 or DisplayServer.get_name() == "headless":
		print("Diga a fase e onde guardar a imagem, e rode sem --headless.")
		quit(2)
		return
	SaveDeTeste.usar()
	Idiomas.escolher(opcoes[3] if opcoes.size() > 3 else "pt")
	root.size = TELA
	var jogo: Control = load("res://cenas/jogo.tscn").instantiate()
	jogo.arquivo = "res://scripts/fases/fase_%s.gd" % opcoes[0].replace(".", "_")
	root.add_child(jogo)
	for i in 5:
		await process_frame
	if opcoes.size() > 2 and int(opcoes[2]) > 0:
		jogo._alternar()
		while not jogo._sim.terminou and jogo._sim.agora < int(opcoes[2]):
			jogo._sim.passo()
		await process_frame
	await RenderingServer.frame_post_draw
	var erro := root.get_texture().get_image().save_png(opcoes[1])
	SaveDeTeste.apagar()
	print("Imagem em %s" % opcoes[1] if erro == OK else "Não deu para guardar a imagem.")
	quit(0 if erro == OK else 1)
