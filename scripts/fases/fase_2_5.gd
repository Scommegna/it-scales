extends Fase


func _init() -> void:
	titulo = "Tenta de novo"
	historia = "A empresa do cartão está com a conexão ruim: falha por um instante, volta, e falha outra vez. Cada tropeço desses custa uma compra para a Dona Lúcia."
	apresenta = Catalogo.REPETIDOR
	max_erros = 2.0
	max_p95 = 450
	max_custo = 170
	porcento_escritas = 30
	trafego = [[0, 40], [600, 80], [2400, 80]]
	usa_pagamento = true
	falhas = [{"tipo": Falha.INSTABILIDADE, "de": 700, "ate": 2000}]
	paleta = [Catalogo.REPETIDOR]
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
		"Cada falha do pagamento dura cerca de 150 ms. O que acontece com uma compra que chega bem nessa hora?",
		"O repetidor tem um ajuste: clique nele para ver. Ligar de novo no mesmo segundo ou esperar um pouco dá o mesmo resultado?",
	]
	vitoria = "Nenhuma venda perdida por um tropeço"
	aprendizados = [
		"Nova tentativa: falhas curtas se resolvem sozinhas, e basta pedir outra vez.",
		"Pausa crescente: insistir sem parar gasta todas as tentativas durante a mesma falha e ainda enche de pedidos quem já está mal.",
	]
