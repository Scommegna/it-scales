extends Fase


func _init() -> void:
	titulo = "Robôs na porta"
	historia = "Um concorrente soltou um robô para copiar todos os preços da loja, sem parar. Ele não compra nada, mas ocupa o lugar de quem compra."
	apresenta = Catalogo.LIMITADOR
	max_erros = 2.0
	max_p95 = 250
	max_custo = 180
	porcento_escritas = 30
	trafego = [[0, 50], [600, 80], [2400, 80]]
	trafego_robos = [[0, 0], [700, 0], [900, 220], [2100, 220], [2200, 0]]
	paleta = [Catalogo.LIMITADOR, Catalogo.SERVIDOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.50)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.42, 0.50)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.66, 0.28)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.66, 0.72)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.50)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4]]
	dicas = [
		"Repare nos triângulos: são os pedidos do robô. Quantas vagas dos servidores eles ocupam?",
		"Mais servidores também atenderiam mais robôs. Em que ponto do caminho dá para separar quem pede demais?",
	]
	vitoria = "O robô ficou do lado de fora"
	aprendizados = [
		"Limite de pedidos: recusar alguns de propósito protege todos os outros.",
		"Quanto antes, melhor: barrado na porta, o robô não gasta balanceador, servidor nem banco.",
	]
