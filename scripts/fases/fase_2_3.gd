extends Fase


func _init() -> void:
	titulo = "Folga na medida"
	historia = "É véspera de feriado e a loja vai encher. Dona Lúcia fez as contas: dois servidores bastam para o movimento. Só que um deles vai cair bem na hora mais cheia."
	max_erros = 5.0
	max_p95 = 250
	max_custo = 210
	custo_extra = 200
	desafio = "dá para passar gastando R$ 200. Quem mais pode ajudar o servidor que sobra?"
	porcento_escritas = 30
	trafego = [[0, 50], [500, 50], [900, 140], [2000, 140], [2400, 80]]
	falhas = [{"tipo": Falha.QUEDA, "de": 1100, "ate": 2400}]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE, Catalogo.VIGIA]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.34, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.62, 0.22), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.62, 0.68), "livre": true},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4]]
	dicas = [
		"Conte quantos pedidos chegam no pico e quantos os servidores atendem depois que um deles cai.",
		"São dois problemas: alguém precisa notar a queda, e quem continua de pé precisa dar conta de tudo.",
	]
	vitoria = "A loja aguentou sem um servidor"
	aprendizados = [
		"Folga (N + 1): se dois servidores bastam, três deixam um cair, e os outros dois dão conta do movimento.",
		"A folga parece desperdício em um dia normal. O preço dela é o preço de não parar no pior dia.",
	]
