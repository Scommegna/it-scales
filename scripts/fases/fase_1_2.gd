extends Fase


func _init() -> void:
	titulo = "O caderno oficial"
	historia = "Agora a loja também vende. Cada compra precisa ficar anotada em um lugar seguro, e o servidor não guarda nada depois que responde."
	apresenta = Catalogo.BANCO
	max_p95 = 200
	max_custo = 100
	porcento_escritas = 40
	trafego = [[0, 30], [600, 60], [2400, 60]]
	paleta = [Catalogo.BANCO]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.12, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.45)},
	]
	fios = [[0, 1]]
	dicas = [
		"Rode a simulação do jeito que está. Os pedidos chegam ao servidor, mas o que acontece com eles depois?",
		"O servidor precisa perguntar os preços e anotar as compras em algum lugar. Qual peça guarda informação?",
	]
	vitoria = "As compras estão guardadas"
	aprendizados = [
		"Cada um no seu papel: o servidor calcula a resposta, e o banco guarda a informação.",
		"Leitura e escrita: ver um preço só consulta o banco, e comprar muda o que está anotado nele. Essa diferença vai importar bastante.",
	]
