extends SceneTree
## Ferramenta de quem testa: explora uma fase e mostra defeitos e soluções, da mais barata à mais cara.
## Uso: godot --headless --path . --script res://testes/explorar.gd -- 2.8 [tentativas] [semente] [orçamento]


func _initialize() -> void:
	var opcoes := OS.get_cmdline_user_args()
	if opcoes.is_empty():
		print("Diga a fase, como 2.8.")
		quit(2)
		return
	var arquivo := "res://scripts/fases/fase_%s.gd" % opcoes[0].replace(".", "_")
	if Capitulos.lugar(arquivo) == Vector2i(-1, -1):
		print("A fase %s não existe." % opcoes[0])
		quit(2)
		return
	var numeros := [1000, 1, 0] # tentativas, semente e orçamento
	for i in range(1, mini(opcoes.size(), 4)):
		numeros[i - 1] = int(opcoes[i])
	var e := Explorador.new()
	e.explorar(Capitulos.abrir(arquivo), numeros[0], numeros[1], numeros[2])
	print("Fase %s, %d desenhos, semente %d" % [opcoes[0], numeros[0], numeros[1]])
	for defeito: String in e.defeitos:
		print("DEFEITO %s\n  %s" % [defeito, e.defeitos[defeito]])
	var achadas := e.solucoes.values()
	achadas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.custo < b.custo)
	for s: Dictionary in achadas:
		print("VENCE com R$ %d: %s\n  %s" % [s.custo, Explorador.resumo(s.desenho), s.desenho])
	quit(1 if not e.defeitos.is_empty() else 0)
