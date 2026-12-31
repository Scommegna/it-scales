extends Fase


func _init() -> void:
	titulo = "Caiu, e agora?"
	historia = "A loja da Dona Lúcia roda em um computador só. Hoje, no meio do expediente, ele vai desligar sozinho. Ela aceita perder alguns pedidos, mas não quer ver a loja inteira sumir."
	max_erros = 30.0
	max_p95 = 250
	max_custo = 160
	porcento_escritas = 30
	trafego = [[0, 50], [600, 80], [2400, 80]]
	falhas = [{"tipo": Falha.QUEDA, "de": 1200, "ate": 2400}]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.52, 0.45)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2]]
	dicas = [
		"Rode a simulação e olhe para o servidor quando a faixa vermelha do gráfico começar. Quem atende os pedidos depois disso?",
		"Um computador vai cair de qualquer jeito. O que precisa existir antes, para a loja não depender só dele?",
	]
	vitoria = "Metade da loja continuou de pé"
	aprendizados = [
		"Redundância: com uma cópia do servidor, a queda de um deixou de ser a queda da loja.",
		"Defeito e pane são coisas diferentes: uma peça vai falhar mais cedo ou mais tarde, e o sistema em volta dela decide se o cliente percebe.",
		"Metade dos pedidos ainda se perdeu depois da queda, porque o balanceador continuou mandando gente para o servidor desligado.",
	]
