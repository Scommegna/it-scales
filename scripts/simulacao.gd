class_name Simulacao
extends RefCounted
## Simulação de tráfego, separada da tela. Avança 1 ms por passo e, com o mesmo
## desenho, dá sempre o mesmo resultado.

enum Estado { INDO, VOLTANDO, FILA, ATENDENDO, FIM }

const FIO := 12 ## ms para atravessar um fio
const LIMITE_FALHAS := 45 ## com tantos erros, a simulação termina antes


class Pedido:
	var escrita := false
	var produto := 0
	var nasceu := 0
	var estado := Estado.INDO
	var de := -1
	var para := -1
	var t := 0
	var caminho: Array[int] = []
	var sem_resposta := false ## o cache devolveu sem ter a informação
	var encher := -1 ## cache que o servidor preenche ao receber a resposta


class No:
	var id := 0
	var tipo := ""
	var saidas: Array[int] = []
	var vagas := 0
	var tempo := 0
	var limite_fila := 0
	var atendendo := 0
	var fila: Array[Pedido] = []
	var guardado := {}
	var proximo := 0
	var recusados := 0
	var acertos := 0
	var consultas := 0


var nos := {}
var pedidos: Array[Pedido] = []
var agora := 0
var criados := 0
var concluidos := 0
var erros := 0
var sem_caminho := {} ## tipo do componente -> pedidos perdidos por falta de fio
var latencias: Array[int] = []
var falhas_novas: Array[int] = [] ## ids de componentes, para a tela animar
var terminou := false
var interrompida := false

var _fase: Fase
var _origem := -1
var _acumulado := 0.0
var _sorteio := RandomNumberGenerator.new()
var _pesos := PackedFloat32Array()


## desenho: { id: { "tipo": String, "saidas": Array[int] } }
func _init(desenho: Dictionary, fase: Fase) -> void:
	_fase = fase
	_sorteio.seed = _fase.semente
	for i in _fase.produtos:
		_pesos.append(1.0 / (i + 1)) # poucos produtos concentram as visitas
	for id: int in desenho:
		var no := No.new()
		no.id = id
		no.tipo = desenho[id].tipo
		no.saidas.assign(desenho[id].saidas)
		var dados: Dictionary = Catalogo.TIPOS[no.tipo]
		no.vagas = dados.vagas
		no.tempo = dados.tempo
		no.limite_fila = dados.fila
		nos[id] = no
		if no.tipo == Catalogo.CLIENTES:
			_origem = id


func passo() -> void:
	if terminou:
		return
	agora += 1
	if agora <= _fase.duracao:
		_receber_visitas()
	for p: Pedido in pedidos.duplicate():
		_avancar(p)
	pedidos = pedidos.filter(func(p: Pedido) -> bool: return p.estado != Estado.FIM)
	interrompida = erros >= LIMITE_FALHAS
	terminou = interrompida or (agora >= _fase.duracao and pedidos.is_empty())


func porcento_erros() -> float:
	return 100.0 * erros / maxi(1, criados)


## 95% das respostas chegaram em até este tempo.
func p95() -> int:
	if latencias.is_empty():
		return 0
	var l := latencias.duplicate()
	l.sort()
	return l[ceili(l.size() * 0.95) - 1]


## Componente que mais recusou pedidos, ou null.
func gargalo() -> No:
	var pior: No = null
	for no: No in nos.values():
		if no.recusados > 0 and (pior == null or no.recusados > pior.recusados):
			pior = no
	return pior


## Cria os pedidos deste milissegundo. A fração que sobra fica para o próximo.
func _receber_visitas() -> void:
	_acumulado += _fase.taxa(agora) / 1000.0
	while _acumulado >= 1.0:
		_acumulado -= 1.0
		_criar_pedido()


func _criar_pedido() -> void:
	var p := Pedido.new()
	p.escrita = _sorteio.randi_range(1, 100) <= _fase.porcento_escritas
	p.produto = _sorteio.rand_weighted(_pesos)
	p.nasceu = agora
	criados += 1
	pedidos.append(p)
	var origem: No = nos[_origem]
	if origem.saidas.is_empty():
		_perder_caminho(p, origem)
	else:
		_enviar(p, _origem, origem.saidas[0])


func _avancar(p: Pedido) -> void:
	if p.estado == Estado.FILA:
		return
	p.t += 1
	match p.estado:
		Estado.INDO:
			if p.t >= FIO:
				_chegar(p)
		Estado.VOLTANDO:
			if p.t >= FIO:
				_receber_resposta(p)
		Estado.ATENDENDO:
			if p.t >= nos[p.para].tempo:
				_terminar_atendimento(p)


func _enviar(p: Pedido, de: int, para: int) -> void:
	p.caminho.append(de)
	_entrar_no_fio(p, Estado.INDO, de, para)


func _responder(p: Pedido, de: int) -> void:
	_entrar_no_fio(p, Estado.VOLTANDO, de, p.caminho.pop_back())


func _entrar_no_fio(p: Pedido, estado: Estado, de: int, para: int) -> void:
	p.estado = estado
	p.de = de
	p.para = para
	p.t = 0


func _chegar(p: Pedido) -> void:
	var no: No = nos[p.para]
	if no.atendendo < no.vagas:
		_atender(p, no)
	elif no.fila.size() < no.limite_fila:
		p.estado = Estado.FILA
		no.fila.append(p)
	else:
		no.recusados += 1
		_falhar(p, no)


func _atender(p: Pedido, no: No) -> void:
	no.atendendo += 1
	p.estado = Estado.ATENDENDO
	p.t = 0


func _terminar_atendimento(p: Pedido) -> void:
	var no: No = nos[p.para]
	no.atendendo -= 1
	if not no.fila.is_empty():
		_atender(no.fila.pop_front(), no)
	match no.tipo:
		Catalogo.BALANCEADOR:
			_sair_do_balanceador(p, no)
		Catalogo.SERVIDOR:
			_sair_do_servidor(p, no)
		Catalogo.CACHE:
			_sair_do_cache(p, no)
		Catalogo.BANCO:
			_responder(p, no.id)


func _sair_do_balanceador(p: Pedido, no: No) -> void:
	if no.saidas.is_empty():
		_perder_caminho(p, no)
		return
	_enviar(p, no.id, no.saidas[no.proximo % no.saidas.size()])
	no.proximo += 1


## Leituras passam primeiro pelo cache, quando há um. Escritas só passam se não houver banco.
func _sair_do_servidor(p: Pedido, no: No) -> void:
	var cache := _saida_do_tipo(no, Catalogo.CACHE)
	var banco := _saida_do_tipo(no, Catalogo.BANCO)
	var destino := cache if cache != -1 and (not p.escrita or banco == -1) else banco
	if destino != -1:
		_enviar(p, no.id, destino)
	elif _fase.usa_banco:
		_perder_caminho(p, no)
	else:
		_responder(p, no.id)


func _sair_do_cache(p: Pedido, no: No) -> void:
	if not p.escrita:
		no.consultas += 1
		if no.guardado.has(p.produto):
			no.acertos += 1
			_responder(p, no.id)
			return
	if not no.saidas.is_empty():
		_enviar(p, no.id, no.saidas[0])
	elif nos[p.caminho.back()].tipo == Catalogo.SERVIDOR and not p.escrita:
		# Cache ao lado: o servidor busca no banco e depois anota aqui.
		p.sem_resposta = true
		p.encher = no.id
		_responder(p, no.id)
	else:
		_perder_caminho(p, no)


func _receber_resposta(p: Pedido) -> void:
	var no: No = nos[p.para]
	match no.tipo:
		Catalogo.CLIENTES:
			concluidos += 1
			latencias.append(agora - p.nasceu)
			p.estado = Estado.FIM
			return
		Catalogo.CACHE:
			if not p.escrita:
				no.guardado[p.produto] = true
		Catalogo.SERVIDOR:
			if p.sem_resposta:
				p.sem_resposta = false
				var banco := _saida_do_tipo(no, Catalogo.BANCO)
				if banco == -1:
					_perder_caminho(p, no)
				else:
					_enviar(p, no.id, banco)
				return
			if p.encher != -1:
				nos[p.encher].guardado[p.produto] = true
				p.encher = -1
	_responder(p, no.id)


func _saida_do_tipo(no: No, tipo: String) -> int:
	for id in no.saidas:
		if nos[id].tipo == tipo:
			return id
	return -1


func _perder_caminho(p: Pedido, no: No) -> void:
	sem_caminho[no.tipo] = sem_caminho.get(no.tipo, 0) + 1
	_falhar(p, no)


func _falhar(p: Pedido, no: No) -> void:
	erros += 1
	falhas_novas.append(no.id)
	p.estado = Estado.FIM
