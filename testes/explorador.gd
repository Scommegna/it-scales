class_name Explorador
extends RefCounted
## Monta desenhos ao acaso em uma fase, com as regras do quadro de verdade, e procura
## dois tipos de problema: simulação que se perde e solução que a fase não previa.

const LIMITE_MS := 20000 ## tempo simulado em que qualquer desenho já terminou
const MUDANCAS := 3 ## no máximo, entre um desenho e o próximo
const PACIENCIA := 10 ## desenhos sem melhorar antes de recomeçar com outro
const CHANCE_DE_FIO := 0.85 ## de cada fio possível, quando a peça aceita vários

var fase: Fase
var defeitos := {} ## o que deu errado -> primeiro desenho em que aconteceu
var solucoes := {} ## peças usadas, em texto -> { custo, desenho } da primeira que venceu

var _quadro := Quadro.new()
var _sorteio := RandomNumberGenerator.new()


## orcamento: custo máximo dos desenhos. Zero é o da fase.
func explorar(qual: Fase, tentativas: int, semente := 1, orcamento := 0) -> void:
	fase = qual
	_sorteio.seed = semente
	_quadro.fase = fase
	_quadro.size = Vector2(1000, 650)
	var limite := orcamento if orcamento > 0 else fase.max_custo
	var melhor := INF
	var guardada := {}
	var paradas := 0
	for i in tentativas:
		if paradas >= PACIENCIA or guardada.is_empty():
			_montar_ao_acaso(limite)
			melhor = INF
			paradas = 0
		else:
			_quadro.restaurar(guardada)
			for m in _sorteio.randi_range(1, MUDANCAS):
				_mudar()
		var falta := INF if _quadro.custo() > limite else _avaliar()
		paradas += 1
		if falta <= melhor:
			paradas = 0 if falta < melhor else paradas
			melhor = falta
			guardada = _quadro.montagem()
	_quadro.free()


## Peças de um desenho, em ordem, como "banco clientes 2×servidor".
static func resumo(desenho: Dictionary) -> String:
	var quantas := {}
	for peca: Dictionary in desenho.values():
		quantas[peca.tipo] = quantas.get(peca.tipo, 0) + 1
	var tipos := quantas.keys()
	tipos.sort()
	return " ".join(tipos.map(func(t: String) -> String: return t if quantas[t] == 1 else "%d×%s" % [quantas[t], t]))


## Roda até o fim e devolve o que saiu errado na própria simulação, que nunca deveria acontecer.
static func defeitos_de(sim: Simulacao) -> Array[String]:
	var achados: Array[String] = []
	while not sim.terminou and sim.agora < LIMITE_MS:
		sim.passo()
		for no: Simulacao.No in sim.nos.values():
			if no.atendendo < 0 or no.atendendo > no.vagas or no.esperando < 0 or no.esperando > no.atendendo:
				return ["vagas impossíveis em %s" % no.tipo]
	if not sim.terminou:
		return ["a simulação não termina"]
	if sim.concluidos + sim.erros + sim.em_andamento() != sim.criados:
		achados.append("pedidos somem ou se repetem")
	if sim.interrompida:
		return achados
	for no: Simulacao.No in sim.nos.values():
		if no.atendendo > 0 or not no.fila.is_empty():
			achados.append("%s termina com vaga ou fila presa" % no.tipo)
		if no.testando:
			achados.append("%s termina esperando um teste que não volta" % no.tipo)
	return achados


## Devolve o quanto falta para vencer. Zero é vitória.
func _avaliar() -> float:
	var desenho := _quadro.desenho()
	var sim := Simulacao.new(desenho, fase)
	for defeito in defeitos_de(sim):
		if not defeitos.has(defeito):
			defeitos[defeito] = desenho
	if not sim.terminou:
		return INF
	var custo := _quadro.custo()
	if fase.metas_perdidas(sim, custo).is_empty():
		var pecas := resumo(desenho)
		if not solucoes.has(pecas):
			solucoes[pecas] = {"custo": custo, "desenho": desenho}
		return 0.0
	return maxf(0.0, sim.porcento_erros() - fase.max_erros) + maxf(0.0, fase.min_vitrine - sim.porcento_vitrine()) \
			+ maxf(0.0, sim.p95() - fase.max_p95) / 10.0 + (100.0 if sim.interrompida else 0.0)


## Parte da fase inicial, compra o que couber no orçamento e liga tudo que puder ser ligado.
func _montar_ao_acaso(limite: int) -> void:
	_quadro.recomecar()
	for id: int in _quadro.pecas.keys():
		_quadro.pecas[id].saidas.clear()
		if not _quadro.pecas[id].fixa and _sorteio.randf() < 0.5:
			_quadro.selecionar(id)
			_quadro.remover_selecao()
	for i in _sorteio.randi_range(0, 2 * fase.paleta.size()):
		var tipo := fase.paleta[_sorteio.randi() % fase.paleta.size()]
		if _quadro.custo() + int(Catalogo.TIPOS[tipo].custo) <= limite:
			_quadro.adicionar(tipo, Vector2.ZERO)
	for de: int in _embaralhar(_quadro.pecas.keys()):
		var varias: bool = Catalogo.TIPOS[_quadro.pecas[de].tipo].muitas_saidas
		for para: int in _embaralhar(_quadro.pecas.keys()):
			if _quadro.pecas[de].saidas.is_empty() or varias and _sorteio.randf() < CHANCE_DE_FIO:
				_quadro.ligar(de, para)
		if _quadro.pecas[de].has("ajuste"):
			_quadro.ajustar(de, _sorteio.randi() % Catalogo.TIPOS[_quadro.pecas[de].tipo].ajuste.opcoes.size())


func _embaralhar(ids: Array) -> Array:
	for i in range(ids.size() - 1, 0, -1):
		var j := _sorteio.randi_range(0, i)
		var guardado: int = ids[i]
		ids[i] = ids[j]
		ids[j] = guardado
	return ids


func _mudar() -> void:
	var ids := _quadro.pecas.keys()
	var id: int = ids[_sorteio.randi() % ids.size()]
	var peca: Dictionary = _quadro.pecas[id]
	match _sorteio.randi() % 6:
		0:
			_quadro.adicionar(fase.paleta[_sorteio.randi() % fase.paleta.size()], Vector2.ZERO)
		1:
			if not peca.fixa:
				_quadro.selecionar(id)
				_quadro.remover_selecao()
		2:
			if not peca.saidas.is_empty():
				_quadro.fio_selecionado = [id, peca.saidas[_sorteio.randi() % peca.saidas.size()]]
				_quadro.remover_selecao()
		3:
			if peca.has("ajuste"):
				_quadro.ajustar(id, _sorteio.randi() % Catalogo.TIPOS[peca.tipo].ajuste.opcoes.size())
		_:
			_quadro.ligar(id, ids[_sorteio.randi() % ids.size()])
