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
	if Catalogo.VIGIA in sem_saida:
		return "Puxe um fio do Vigia até quem reparte os pedidos."
	for tipo: String in [Catalogo.LIMITADOR, Catalogo.REPETIDOR, Catalogo.DISJUNTOR]:
		if tipo in sem_saida:
			return Idiomas.traduzir("Falta ligar um fio na saída de “%s”.") % Catalogo.nome(tipo)
	if fase.usa_pagamento and not _todos_cobram(desenho):
		return "Toda compra precisa ser cobrada, e há um servidor que não chega ao Pagamento."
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
	if Fase.Meta.ERROS in metas_perdidas and not sim.perdas.is_empty():
		return _pedidos_perdidos(sim, Simulacao.motivo_principal(sim.perdas))
	if Fase.Meta.VITRINE in metas_perdidas:
		return _pedidos_perdidos(sim, Simulacao.motivo_principal(sim.leituras_perdidas))
	if Fase.Meta.P95 in metas_perdidas and sim.travou_no_pagamento:
		return "Os pedidos foram atendidos, mas algumas compras passaram muito tempo esperando a resposta do pagamento. Até quando vale a pena esperar?"
	if Fase.Meta.P95 in metas_perdidas:
		return "Os pedidos foram atendidos, mas demoraram demais esperando na fila. Procure o componente com a maior fila."
	return "O sistema aguentou, mas passou do orçamento. Existe algum componente que quase não trabalha?"


static func _pedidos_perdidos(sim: Simulacao, motivo: Simulacao.Motivo) -> String:
	match motivo:
		Simulacao.Motivo.QUEDA:
			return "Um servidor desligou, e os pedidos mandados para ele se perderam. Havia outro para atender? E alguém avisou da queda?"
		Simulacao.Motivo.PAGAMENTO:
			return "O pagamento falhou por alguns instantes, e as compras que chegaram nessa hora se perderam. Quanto dura cada falha, e quanto a loja espera antes de desistir?"
		Simulacao.Motivo.PRAZO:
			return Idiomas.traduzir("O disjuntor esperou %d ms por uma resposta e desistiu das compras. O que acontecia depois dele nesse tempo?") % Catalogo.PRAZO_DISJUNTOR
		Simulacao.Motivo.DISJUNTOR:
			return "O disjuntor passou muito tempo aberto, recusando compras. De onde vieram tantas falhas seguidas?"
	return _fila_cheia(sim, sim.gargalo())


static func _fila_cheia(sim: Simulacao, gargalo: Simulacao.No) -> String:
	if gargalo.recusados_na_espera * 2 > gargalo.recusados:
		return "As vagas dos servidores ficaram presas esperando o pagamento, e a fila encheu até para quem só queria olhar. Vale a pena esperar tanto?"
	if sim.robos_a_solta():
		return Idiomas.traduzir("A fila de “%s” encheu, e boa parte dela era de robôs. Eles precisavam ter chegado até ali?") % Catalogo.nome(gargalo.tipo)
	var tipo := gargalo.tipo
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


## Todo servidor tem um caminho até o pagamento?
static func _todos_cobram(desenho: Dictionary) -> bool:
	return desenho.values().all(func(p: Dictionary) -> bool:
		return p.tipo != Catalogo.SERVIDOR or p.saidas.any(
				func(s: int) -> bool: return Catalogo.papel(desenho[s].tipo) == Catalogo.PAGAMENTO))


## Tipo da primeira peça em que nenhum fio chega, ou "".
static func _tipo_sem_pedidos(desenho: Dictionary) -> String:
	var recebem := []
	for p: Dictionary in desenho.values():
		recebem.append_array(p.saidas)
	for id: int in desenho:
		if Catalogo.recebe_fio(desenho[id].tipo) and id not in recebem:
			return desenho[id].tipo
	return ""
