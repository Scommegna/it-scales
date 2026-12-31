extends Fase


func _init() -> void:
	titulo = "Melhor desistir"
	historia = "Hoje o cartão não falha, só demora uma eternidade. E o estranho é que até quem quer apenas olhar a vitrine está ficando de fora."
	apresenta = Catalogo.DISJUNTOR
	max_erros = 12.0
	min_vitrine = 97.0
	max_p95 = 400
	max_custo = 170
	porcento_escritas = 20
	trafego = [[0, 40], [600, 120], [2400, 120]]
	usa_pagamento = true
	falhas = [{"tipo": Falha.LENTIDAO, "de": 800, "ate": 1800}]
	paleta = [Catalogo.DISJUNTOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.09, 0.50)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.28, 0.50)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.28)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.74)},
		{"tipo": Catalogo.PAGAMENTO, "pos": Vector2(0.91, 0.28)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.91, 0.74)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4], [2, 5], [3, 5]]
	dicas = [
		"Olhe os quadradinhos dos servidores durante a faixa vermelha. Eles estão trabalhando ou esperando?",
		"A resposta está demorando demais, e ninguém sabe se a cobrança foi feita. O que mais se perde enquanto o servidor insiste em esperar?",
	]
	vitoria = "A vitrine continuou aberta"
	aprendizados = [
		"Falhar rápido: um “agora não dá” na hora libera o servidor para atender quem só quer olhar.",
		"Conter o estrago: o cartão parou, e só as compras sentiram. Sem o disjuntor, a lentidão de uma peça virava a queda da loja inteira.",
		"O disjuntor testa o caminho de tempos em tempos e volta sozinho quando o pagamento melhora.",
	]
