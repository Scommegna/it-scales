extends Fase
## Fase final do capítulo 2.


func _init() -> void:
	titulo = "Sábado de azar"
	historia = "Sábado de liquidação, e tudo quebra junto: o cartão tropeça, o robô volta, um servidor queima na pior hora e depois o cartão fica lento. A loja não pode fechar."
	max_erros = 13.0
	min_vitrine = 98.0
	max_p95 = 400
	max_custo = 290
	custo_extra = 280
	desafio = "dá para passar gastando R$ 280. Todo mundo que chega precisa mesmo de um servidor?"
	porcento_escritas = 25
	semente = 37
	trafego = [[0, 50], [300, 50], [600, 110], [2100, 110], [2400, 80]]
	trafego_robos = [[0, 0], [500, 0], [700, 300], [1500, 300], [1600, 0]]
	usa_pagamento = true
	falhas = [
		{"tipo": Falha.INSTABILIDADE, "de": 500, "ate": 1100},
		{"tipo": Falha.QUEDA, "de": 1200, "ate": 2400},
		{"tipo": Falha.LENTIDAO, "de": 1350, "ate": 2050},
	]
	paleta = [
		Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE, Catalogo.LIMITADOR,
		Catalogo.VIGIA, Catalogo.REPETIDOR, Catalogo.DISJUNTOR,
	]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.08, 0.50)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.52, 0.50)},
		{"tipo": Catalogo.PAGAMENTO, "pos": Vector2(0.92, 0.25)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.92, 0.75)},
	]
	dicas = [
		"Resolva um problema por vez: rode, veja o que quebrou primeiro, cuide disso e rode de novo.",
		"Cada problema deste sábado já apareceu sozinho em uma fase anterior. Qual peça cuidou de cada um?",
		"Conte as vagas que sobram depois que um servidor queima. Uma compra ocupa a vaga por mais tempo que uma visita.",
	]
	vitoria = "A loja não fechou nem no pior sábado"
	aprendizados = [
		"Defesa em camadas: cada peça cobre um tipo de falha, e nenhuma delas sozinha segurava este sábado.",
		"Cair com elegância: nas piores horas a loja vendeu menos, mas a vitrine continuou de pé.",
		"Ensaiar o desastre: grandes empresas desligam máquinas de propósito para testar o sistema antes da hora. Foi o que você acabou de fazer.",
	]
