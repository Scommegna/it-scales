extends Fase
## Fase final do capítulo 1.


func _init() -> void:
	titulo = "Dia de promoção"
	historia = "A loja da Dona Lúcia vai anunciar uma promoção, e o movimento vai quadruplicar em poucos instantes. Monte um sistema que não caia."
	max_custo = 250
	custo_extra = 190
	desafio = "dá para passar gastando R$ 190. O que acontece se o cache ficar em outro lugar?"
	porcento_escritas = 45
	trafego = [[0, 60], [500, 60], [1100, 240], [2100, 240], [2400, 120]]
	paleta = [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE]
	inicio = [
		{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
		{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.45)},
		{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
	]
	dicas = [
		"Rode a simulação e olhe os quadradinhos de cada componente. Quando todos ficam cheios, os pedidos se acumulam na fila. Onde a fila enche primeiro?",
		"Um servidor sozinho atende 100 pedidos por segundo, e o pico é de 240. Mais servidores ajudam, mas alguém precisa dividir os pedidos entre eles.",
		"Se os servidores já dão conta, olhe para o banco: ele atende 150 por segundo. Mais da metade dos pedidos só quer ver os mesmos produtos populares. Precisa mesmo perguntar ao banco toda vez?",
	]
	vitoria = "O sistema aguentou a promoção"
	aprendizados = [
		"Escala horizontal: em vez de uma máquina mais forte, várias iguais dividindo o trabalho.",
		"Balanceamento de carga: alguém reparte os pedidos para nenhuma máquina ficar sobrecarregada.",
		"Cache: guardar respostas repetidas alivia o ponto mais lento, que era o banco.",
	]
