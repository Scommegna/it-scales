extends Fase


func _init() -> void:
	titulo = "Conta alta"
	historia = "Com medo de outra fila, Dona Lúcia alugou quatro servidores. Nada trava, mas a conta chegou a R$ 240 por mês. Corte gastos sem deixar ninguém esperando."
	max_p95 = 200
	max_custo = 160
	porcento_escritas = 40
	trafego = [[0, 50], [600, 50], [1000, 140], [1700, 140], [2000, 50], [2400, 50]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.32, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.13), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.36), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.59), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.82), "livre": true},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [1, 4], [1, 5], [2, 6], [3, 6], [4, 6], [5, 6]]
	dicas = [
		"Rode a simulação e olhe os quadradinhos dos servidores na hora mais cheia. Eles chegam a ficar todos ocupados?",
		"Um servidor atende até 100 pedidos por segundo. Veja no gráfico quantos chegam no momento mais cheio, e não só no resto do dia.",
	]
	vitoria = "A conta baixou e ninguém esperou"
	aprendizados = [
		"Capacidade parada custa dinheiro: servidor sem trabalho aparece na conta do mesmo jeito.",
		"Planejar pelo pico: na maior parte do tempo um servidor bastaria, mas é o momento mais cheio que decide quantos são necessários.",
	]
