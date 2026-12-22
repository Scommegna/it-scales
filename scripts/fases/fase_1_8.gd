extends Fase


func _init() -> void:
	titulo = "Cache na frente ou atrás?"
	historia = "A novela acabou, mas a fama ficou. O movimento é ainda maior, quase todo de gente olhando a vitrine, e só há dinheiro para um servidor."
	max_custo = 160
	custo_extra = 130
	desafio = "dá para passar gastando R$ 130. Todas as peças do seu desenho fazem falta?"
	porcento_escritas = 10
	trafego = [[0, 60], [500, 60], [1100, 240], [2100, 240], [2400, 120]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.50, 0.45)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	dicas = [
		"Conte quantos pedidos chegam ao servidor no pico e compare com os 100 por segundo que ele atende.",
		"Um cache só poupa quem vem depois dele no caminho. No seu desenho, quem ele está poupando?",
	]
	vitoria = "Um servidor deu conta de tudo"
	aprendizados = [
		"O lugar do cache muda quem ele alivia: atrás do servidor, poupa só o banco. Na frente, poupa os dois.",
		"O cache da frente responde sem incomodar o servidor. As compras, que são escritas, continuam indo até o banco.",
	]
