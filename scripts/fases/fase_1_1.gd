extends Fase


func _init() -> void:
	titulo = "Loja no ar"
	historia = "Dona Lúcia quer colocar a loja na internet. Por enquanto é uma página só, com o endereço e o horário. Falta um computador para mostrar essa página a quem pedir."
	apresenta = Catalogo.SERVIDOR
	max_p95 = 150
	max_custo = 40
	trafego = [[0, 20], [600, 40], [2400, 40]]
	usa_banco = false
	paleta = [Catalogo.SERVIDOR]
	inicio = [{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.15, 0.45)}]
	dicas = [
		"Os clientes já estão no quadro, mas ninguém responde aos pedidos deles. Que peça embaixo do quadro faz esse trabalho?",
		"Uma peça só recebe pedidos quando há um fio até ela. O fio nasce na bolinha à direita dos Clientes.",
	]
	vitoria = "A loja está no ar"
	aprendizados = [
		"Cliente e servidor: um pede, o outro responde. A resposta volta pelo mesmo fio.",
		"Capacidade: os quadradinhos brancos do servidor são os pedidos atendidos naquele instante. Ele tem só 4, e com 40 pedidos por segundo ainda sobrou lugar.",
	]
