extends Fase


func _init() -> void:
	titulo = "Efeito dominó"
	historia = "O cartão tropeçou, os repetidores insistiram, os servidores travaram esperando e a loja inteira caiu. Tudo por causa de uma peça que nem é da Dona Lúcia. Não deixe a primeira pedra derrubar as outras."
	orientacao = "Rode a simulação e veja qual peça trava primeiro, e qual trava depois dela."
	max_erros = 10.0
	min_vitrine = 99.0
	max_p95 = 330
	max_custo = 220
	porcento_escritas = 25
	semente = 11
	trafego = [[0, 40], [500, 100], [2400, 100]]
	usa_pagamento = true
	falhas = [
		{"tipo": Falha.INSTABILIDADE, "de": 550, "ate": 1400},
		{"tipo": Falha.LENTIDAO, "de": 1750, "ate": 2350},
	]
	paleta = [Catalogo.SERVIDOR, Catalogo.REPETIDOR, Catalogo.DISJUNTOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.08, 0.50)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.25, 0.50)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.43, 0.20)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.43, 0.50)},
		{"tipo": Catalogo.REPETIDOR, "pos": Vector2(0.66, 0.20), "livre": true},
		{"tipo": Catalogo.PAGAMENTO, "pos": Vector2(0.92, 0.35)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.92, 0.80)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4], [4, 5], [2, 6], [3, 6]]
	dicas = [
		"As duas faixas vermelhas são falhas diferentes. Na primeira, o pagamento cai e volta. E na segunda, o que ele faz?",
		"Insistir resolve uma das falhas e não adianta nada na outra. Que peça sabe perceber a diferença, e em que ponto do caminho ela consegue ver cada tentativa?",
		"Enquanto uma compra espera ou insiste, a vaga do servidor continua presa. Sobram vagas para quem só quer olhar?",
	]
	vitoria = "O dominó parou na primeira pedra"
	aprendizados = [
		"Falha em cascata: a peça que falhou não derrubou a loja. Quem derrubou foi a reação das outras, que esperaram demais.",
		"Repetidor e disjuntor se completam: um cuida da falha curta, e o outro percebe quando ela virou longa.",
		"A ordem importa: com o disjuntor mais perto do pagamento, ele mede cada tentativa. Antes do repetidor, ele desistiria no meio das pausas.",
	]
