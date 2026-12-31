extends Fase


func _init() -> void:
	titulo = "Cadernos demais"
	historia = "O cache deu tão certo que Dona Lúcia comprou um para cada servidor. A conta disparou para R$ 290, e o banco continua ouvindo as mesmas perguntas."
	orientacao = "Rode a simulação e compare o que cada cache já anotou."
	max_p95 = 215
	max_custo = 230
	porcento_escritas = 5
	produtos = 300 # com poucos produtos, até cadernos separados respondem quase tudo
	trafego = [[0, 60], [500, 60], [700, 290], [2100, 290], [2400, 120]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.08, 0.45)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.26, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.47, 0.15), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.47, 0.45), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.47, 0.76), "livre": true},
		{"tipo": Catalogo.CACHE, "pos": Vector2(0.70, 0.15), "livre": true},
		{"tipo": Catalogo.CACHE, "pos": Vector2(0.70, 0.45), "livre": true},
		{"tipo": Catalogo.CACHE, "pos": Vector2(0.70, 0.76), "livre": true},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.91, 0.45)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [1, 4], [2, 5], [3, 6], [4, 7], [5, 8], [6, 8], [7, 8]]
	dicas = [
		"Quando um cache anota uma resposta, os outros dois ficam sabendo?",
		"Um cache atende milhares de pedidos por segundo. Veja quantos chegam a cada um deles e quanto cada peça custa.",
	]
	vitoria = "Um caderno para todos"
	aprendizados = [
		"Cache compartilhado: o que um servidor busca já serve para os outros, e o banco responde uma vez só.",
		"Caches separados aprendem tudo de novo, cada um por conta própria. Além de pagar mais, a loja pergunta mais ao banco.",
	]
