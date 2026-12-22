extends Fase


func _init() -> void:
	titulo = "Fila na porta"
	historia = "A loja ficou conhecida no bairro, e um servidor já não dá conta. Dona Lúcia comprou o segundo, mas a fila continua igual."
	apresenta = Catalogo.BALANCEADOR
	max_custo = 160
	porcento_escritas = 40
	trafego = [[0, 60], [500, 60], [900, 140], [2200, 140], [2400, 100]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.58, 0.25)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.58, 0.68)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 3], [2, 3]]
	dicas = [
		"Rode a simulação e compare os dois servidores. Quantos pedidos cada um recebe?",
		"Dos clientes só sai um fio, porque eles conhecem um endereço só. Quem poderia receber todo mundo nesse endereço e repartir o trabalho?",
	]
	vitoria = "A fila andou"
	aprendizados = [
		"Escala horizontal: em vez de uma máquina mais forte, várias iguais dividindo o trabalho.",
		"Balanceamento de carga: a segunda máquina só ajuda quando alguém manda pedidos para ela.",
	]
