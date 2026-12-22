extends Fase


func _init() -> void:
	titulo = "Produto da moda"
	historia = "Uma sandália da loja apareceu na novela. Todo mundo quer ver a mesma página ao mesmo tempo, e a loja voltou a travar."
	apresenta = Catalogo.CACHE
	max_custo = 190
	porcento_escritas = 5
	trafego = [[0, 60], [500, 60], [900, 180], [2600, 180], [2800, 100]]
	duracao = 2800
	paleta = [Catalogo.SERVIDOR, Catalogo.CACHE]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.28, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.22)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.70)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4]]
	dicas = [
		"Rode a simulação e procure a fila que cresce. Ela está no mesmo lugar das fases anteriores?",
		"O banco atende 150 pedidos por segundo, e quase todos perguntam a mesma coisa. Será que ele precisa responder toda vez?",
	]
	vitoria = "O banco respirou"
	aprendizados = [
		"O gargalo muda de lugar: mais servidores não ajudam quando quem trava é o banco.",
		"Cache: guardar respostas repetidas evita perguntar de novo. Ele começa vazio e fica mais útil a cada pedido.",
	]
