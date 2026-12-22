extends Fase


func _init() -> void:
	titulo = "Loja remendada"
	historia = "Um sobrinho da Dona Lúcia mexeu nos fios durante a madrugada. Agora parte dos clientes recebe erro, mesmo com três servidores alugados. Descubra o que ele fez."
	orientacao = "Esta loja tem defeito. Rode a simulação e siga os pedidos."
	max_custo = 200
	custo_extra = 160
	desafio = "dá para passar gastando R$ 160. Todos os servidores estão trabalhando?"
	porcento_escritas = 40
	trafego = [[0, 60], [500, 60], [900, 140], [2100, 140], [2400, 80]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.32, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.17), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.45), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.76), "livre": true},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2], [1, 3], [2, 5], [4, 5]]
	dicas = [
		"Rode em 0,5× e acompanhe um pedido de cada vez. Quais voltam com resposta e quais somem no caminho?",
		"Compare os três servidores: para funcionar, cada um precisa receber pedidos e também chegar aos dados.",
	]
	vitoria = "A loja foi consertada"
	aprendizados = [
		"O balanceador não sabe se um servidor funciona: ele continua mandando a parte de cada um, mesmo que ela se perca.",
		"Investigar antes de comprar: o problema era o caminho dos pedidos, e não a falta de máquinas.",
	]
