extends Fase


func _init() -> void:
	titulo = "Crédito ou débito?"
	historia = "Até hoje, quem comprava pela internet pagava na entrega. Agora a loja vai aceitar cartão, e quem faz a cobrança é outra empresa. Nenhuma compra vale sem o sim dela."
	apresenta = Catalogo.PAGAMENTO
	max_p95 = 400
	max_custo = 160
	porcento_escritas = 30
	trafego = [[0, 40], [600, 100], [2400, 100]]
	usa_pagamento = true
	paleta = [Catalogo.PAGAMENTO]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.55)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.34, 0.55)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.32)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.78)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.78)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4]]
	dicas = [
		"Rode a simulação e compare as bolinhas com os quadrados. Quais voltam com resposta e quais somem no servidor?",
		"O cliente pode cair em qualquer um dos dois servidores. Os dois sabem para quem pedir a cobrança?",
	]
	vitoria = "Cartão aprovado"
	aprendizados = [
		"Dependência externa: um pedaço da loja agora mora na casa de outra empresa, e você não manda nele.",
		"Esperar ocupa lugar: enquanto a cobrança não volta, a vaga do servidor fica presa, no quadradinho vazado. Se o pagamento demorar, quem trava é a loja.",
	]
