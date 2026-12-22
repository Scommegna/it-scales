class_name Orientacao
extends RefCounted
## O que o jogo diz para orientar a pessoa, antes e depois de rodar a simulação.
## As frases explicam o que aconteceu sem entregar a solução. As que não têm número nem
## nome no meio saem em português, e o rótulo que as mostra traduz.


## Frase acima do quadro. Só conduz os primeiros passos.
## desenho: o mesmo que a simulação recebe
static func proximo_passo(fase: Fase, desenho: Dictionary, tentativas: int) -> String:
	if fase.orientacao != "":
		return fase.orientacao
	var tipos := desenho.values().map(func(p: Dictionary) -> String: return p.tipo)
	var sem_saida := _tipos_sem_saida(desenho)
	if Catalogo.SERVIDOR not in tipos:
		return "Coloque um Servidor no quadro: clique nele aqui embaixo."
	if Catalogo.CLIENTES in sem_saida:
		return "Arraste da bolinha laranja dos Clientes até o Servidor."
	if Catalogo.BALANCEADOR in sem_saida:
		return "Ligue o Balanceador a cada um dos servidores."
	if Catalogo.SERVIDOR in sem_saida and fase.usa_banco:
		if Catalogo.BANCO not in tipos:
			return "O servidor não tem onde guardar as compras. Rode e veja, ou coloque um Banco."
		return "Há um servidor sem saída. Ele precisa chegar aos dados."
	if tentativas == 0:
		return "O caminho está completo. Rode a simulação e veja se aguenta."
	var esquecido := _tipo_sem_pedidos(desenho)
	if esquecido != "":
		return Idiomas.traduzir("Nenhum pedido está chegando em “%s”.") % Catalogo.nome(esquecido)
	return "Monte sua solução e rode a simulação."


## Explica por que a simulação não cumpriu as metas.
static func diagnostico(sim: Simulacao, metas_perdidas: Array[Fase.Meta]) -> String:
	if not sim.sem_caminho.is_empty():
		var tipo: String = sim.sem_caminho.keys()[0]
		return Idiomas.traduzir("Alguns pedidos chegaram em “%s” e não tinham para onde ir. Falta ligar um fio na saída desse componente.") % Catalogo.nome(tipo)
	var gargalo := sim.gargalo()
	if Fase.Meta.ERROS in metas_perdidas and gargalo != null:
		return _fila_cheia(gargalo.tipo)
	if Fase.Meta.P95 in metas_perdidas:
		return "Os pedidos foram atendidos, mas demoraram demais esperando na fila. Procure o componente que passa mais tempo cheio."
	return "O sistema aguentou, mas passou do orçamento. Existe algum componente que quase não trabalha?"


static func _fila_cheia(tipo: String) -> String:
	match tipo:
		Catalogo.SERVIDOR:
			return Idiomas.traduzir("A fila do servidor encheu e os pedidos novos foram recusados. Cada servidor atende até %d pedidos por segundo. Quantos chegavam em cada um no pico?") % Catalogo.capacidade(tipo)
		Catalogo.BANCO:
			return Idiomas.traduzir("Os servidores deram conta, mas todos perguntam ao mesmo banco, que atende até %d pedidos por segundo. O ponto mais lento mudou de lugar. Como fazer menos perguntas ao banco?") % Catalogo.capacidade(tipo)
	return Idiomas.traduzir("A fila de “%s” encheu e os pedidos novos foram recusados.") % Catalogo.nome(tipo)


static func _tipos_sem_saida(desenho: Dictionary) -> Array:
	return desenho.values() \
			.filter(func(p: Dictionary) -> bool: return p.saidas.is_empty()) \
			.map(func(p: Dictionary) -> String: return p.tipo)


## Tipo da primeira peça em que nenhum fio chega, ou "".
static func _tipo_sem_pedidos(desenho: Dictionary) -> String:
	var recebem := []
	for p: Dictionary in desenho.values():
		recebem.append_array(p.saidas)
	for id: int in desenho:
		if desenho[id].tipo != Catalogo.CLIENTES and id not in recebem:
			return desenho[id].tipo
	return ""
