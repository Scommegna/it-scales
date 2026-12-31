extends Fase


func _init() -> void:
	titulo = "Quem está vivo?"
	historia = "Agora a loja tem dois servidores, mas o balanceador não percebe quando um deles desliga e continua mandando clientes para lá. Alguém precisa ficar de olho."
	apresenta = Catalogo.VIGIA
	max_erros = 5.0
	max_p95 = 250
	max_custo = 170
	porcento_escritas = 30
	trafego = [[0, 50], [600, 80], [2400, 80]]
	falhas = [{"tipo": Falha.QUEDA, "de": 900, "ate": 1700}]
	paleta = [Catalogo.VIGIA]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.50)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.36, 0.50)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.64, 0.28)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.64, 0.72)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.50)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 4], [3, 4]]
	dicas = [
		"Rode a simulação e siga os pedidos durante a faixa vermelha. Quem ainda manda gente para o servidor desligado?",
		"O vigia não atende pedidos: ele dá um aviso. Quem precisa receber esse aviso para mudar o caminho dos clientes?",
	]
	vitoria = "O balanceador desviou da queda"
	aprendizados = [
		"Verificação de saúde: o vigia pergunta a cada servidor se está tudo bem, e quem não responde sai do rodízio até voltar.",
		"Entre a queda e o próximo teste, alguns pedidos ainda se perdem. Nenhum aviso é instantâneo.",
	]
