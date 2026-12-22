extends Fase


func _init() -> void:
	titulo = "Só compras"
	historia = "É a última hora da liquidação. Ninguém mais olha a vitrine: quem entra já sabe o que quer e fecha a compra. O desenho que salvou a loja da última vez agora derruba tudo."
	orientacao = "Este desenho já funcionou antes. Rode a simulação e veja o que mudou."
	max_custo = 160
	porcento_escritas = 90
	trafego = [[0, 50], [500, 50], [900, 140], [2100, 140], [2400, 80]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.CACHE, "pos": Vector2(0.32, 0.45), "livre": true},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.60, 0.45), "livre": true},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	fios = [[0, 1], [1, 2], [2, 3]]
	dicas = [
		"Repare na forma dos pedidos que saem dos clientes. O que o cache faz com os quadrados?",
		"Olhe a porcentagem escrita no cache e a fila do servidor. Cada peça está valendo o que custa?",
	]
	vitoria = "Todas as compras foram atendidas"
	aprendizados = [
		"Cache não ajuda em escritas: cada compra é nova e precisa chegar ao banco.",
		"O desenho certo depende do movimento: o que salva um dia de vitrine não serve para um dia de compras.",
	]
