class_name Simulacao
extends RefCounted
## Simulação de tráfego, separada da tela. Avança 1 ms por passo e, com o mesmo
## desenho, dá sempre o mesmo resultado.

enum Estado { INDO, VOLTANDO, FILA, ATENDENDO, PAUSA, FIM }
## Por que um pedido de cliente se perdeu.
enum Motivo { SEM_FIO, FILA, QUEDA, PAGAMENTO, PRAZO, DISJUNTOR }

const FIO := 12 ## ms para atravessar um fio


## Um disjuntor que aguarda a resposta de um pedido.
class Espera:
	var disjuntor := -1
	var prazo := 0 ## instante em que ele desiste
	var teste := false ## é o pedido que ele deixou passar para ver se o caminho já voltou


class Pedido:
	var escrita := false
	var robo := false ## não é cliente, então não conta nas metas
	var produto := 0
	var nasceu := 0
	var estado := Estado.INDO
	var de := -1
	var para := -1
	var t := 0
	var caminho: Array[int] = []
	var sem_resposta := false ## o cache devolveu sem ter a informação
	var encher := -1 ## cache que o servidor preenche ao receber a resposta
	var pago := false
	var segura := -1 ## servidor que guarda uma vaga enquanto espera o pagamento
	var falhou := false ## está voltando com um erro, e não com a resposta
	var motivo := Motivo.SEM_FIO
	var tentativas := {} ## repetidor -> vezes que ele já mandou este pedido
	var esperas: Array[Espera] = [] ## na ordem em que passou pelos disjuntores
	var abandonado := false ## ninguém mais espera por ele, mas quem atende não sabe


class No:
	var id := 0
	var tipo := ""
	var saidas: Array[int] = []
	var vagas := 0
	var tempo := 0
	var limite_fila := 0
	var ajuste := 0
	var atendendo := 0 ## vagas ocupadas, contando as que esperam o pagamento
	var esperando := 0 ## vagas paradas, à espera do pagamento
	var atendidos := 0
	var fila: Array[Pedido] = []
	var guardado := {}
	var proximo := 0
	var recusados := 0
	var recusados_na_espera := 0 ## recusados enquanto metade das vagas ou mais esperava o pagamento
	var acertos := 0
	var consultas := 0
	var caido := false
	var fora := {} ## servidores que o vigia mandou o balanceador pular
	var aberto := false ## disjuntor que parou de deixar passar
	var testando := false
	var falhas_seguidas := 0
	var reabre_em := 0 ## instante em que o disjuntor aberto aceita um teste
	var barrados := 0
	var proximo_robo := 0 ## instante em que o limitador aceita outro pedido do robô


var nos := {}
var pedidos: Array[Pedido] = []
var agora := 0
var criados := 0
var concluidos := 0
var erros := 0
var leituras := 0
var leituras_perdidas := {} ## Motivo -> leituras perdidas
var robos_criados := 0
var perdas := {} ## Motivo -> pedidos de clientes perdidos
var sem_caminho := {} ## tipo do componente -> pedidos perdidos por falta de fio
var latencias: Array[int] = []
var travou_no_pagamento := false ## um servidor esperou demais por uma cobrança, sem ninguém desistir antes
var falhas_novas: Array[int] = [] ## ids de componentes, para a tela animar
var terminou := false
var interrompida := false

var _fase: Fase
var _origem := -1
var _acumulado := 0.0
var _robos_acumulados := 0.0
var _vitimas := {} ## posição em fase.falhas -> servidor que caiu
var _sorteio := RandomNumberGenerator.new()
var _pesos := PackedFloat32Array()


## desenho: { id: { "tipo": String, "saidas": Array[int], "ajuste": int, só nas peças que têm } }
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
		no.ajuste = desenho[id].get("ajuste", 0)
		nos[id] = no
		if no.tipo == Catalogo.CLIENTES:
			_origem = id


func passo() -> void:
	if terminou:
		return
	agora += 1
	_provocar_falhas()
	_vigiar()
	if agora <= _fase.duracao:
		_receber_visitas()
	for p: Pedido in pedidos.duplicate():
		_avancar(p)
	pedidos = pedidos.filter(func(p: Pedido) -> bool: return p.estado != Estado.FIM)
	interrompida = erros >= _fase.limite_falhas()
	terminou = interrompida or (agora >= _fase.duracao and pedidos.is_empty())


func porcento_erros() -> float:
	return 100.0 * erros / maxi(1, criados)


## Parte das leituras que não se perdeu.
func porcento_vitrine() -> float:
	var respondidas: int = leituras_perdidas.values().reduce(func(resta: int, n: int) -> int: return resta - n, leituras)
	return 100.0 * respondidas / maxi(1, leituras)


## 95% das respostas chegaram em até este tempo.
func p95() -> int:
	if latencias.is_empty():
		return 0
	var l := latencias.duplicate()
	l.sort()
	return l[ceili(l.size() * 0.95) - 1]


## Do tipo de componente que mais recusou pedidos, o que mais recusou, ou null.
## Soma por tipo porque vários servidores dividem as recusas entre si.
func gargalo() -> No:
	var do_tipo := {}
	for no: No in nos.values():
		do_tipo[no.tipo] = do_tipo.get(no.tipo, 0) + no.recusados
	var pior: No = null
	for no: No in nos.values():
		var peso := Vector2i(do_tipo[no.tipo], no.recusados) # compara o tipo e, no empate, a peça
		if no.recusados > 0 and (pior == null or peso > Vector2i(do_tipo[pior.tipo], pior.recusados)):
			pior = no
	return pior


## Motivo mais comum. contagem: "perdas" ou "leituras_perdidas", sem estar vazia
static func motivo_principal(contagem: Dictionary) -> Motivo:
	var pior: Motivo = contagem.keys()[0]
	for motivo: Motivo in contagem:
		if contagem[motivo] > contagem[pior]:
			pior = motivo
	return pior


## A maior parte dos robôs entrou no sistema, em vez de ser barrada na porta?
func robos_a_solta() -> bool:
	var barrados: int = nos.values().reduce(func(total: int, no: No) -> int: return total + no.barrados, 0)
	return robos_criados > 0 and barrados * 2 < robos_criados


## Pedidos de clientes que ainda estão no caminho.
func em_andamento() -> int:
	return pedidos.filter(func(p: Pedido) -> bool: return not p.robo and not p.abandonado).size()


func pagamento_lento() -> bool:
	return _fase.falha_ativa(Fase.Falha.LENTIDAO, agora) != -1


## Na instabilidade, o pagamento cai e volta várias vezes.
func pagamento_fora() -> bool:
	var i := _fase.falha_ativa(Fase.Falha.INSTABILIDADE, agora)
	return i != -1 and (agora - int(_fase.falhas[i].de)) % Catalogo.CICLO_INSTAVEL < Catalogo.TEMPO_FORA


## Há um teste do vigia andando entre o balanceador e os servidores?
func vigia_testando(balanceador: int) -> bool:
	return agora % Catalogo.INTERVALO_VIGIA < 2 * FIO and _vigias().any(
			func(v: No) -> bool: return balanceador in v.saidas)


# --- falhas e vigia ----------------------------------------------------------

func _provocar_falhas() -> void:
	for i in _fase.falhas.size():
		var falha: Dictionary = _fase.falhas[i]
		if falha.tipo != Fase.Falha.QUEDA:
			continue
		if agora == falha.de:
			_derrubar_servidor(i)
		elif agora == falha.ate and _vitimas.has(i):
			nos[_vitimas[i]].caido = false


## Cai o servidor que mais trabalhou, para a falha sempre atingir o sistema.
func _derrubar_servidor(falha: int) -> void:
	var vitima: No = null
	for no: No in nos.values():
		if no.tipo == Catalogo.SERVIDOR and not no.caido and (vitima == null or no.atendidos > vitima.atendidos):
			vitima = no
	if vitima == null:
		return
	_vitimas[falha] = vitima.id
	vitima.caido = true
	vitima.atendendo = 0
	vitima.esperando = 0
	vitima.fila.clear()
	for p: Pedido in pedidos.duplicate():
		_perder_na_queda(p, vitima)


## Some com o que estava no servidor e com o que ele esperava de outra peça.
func _perder_na_queda(p: Pedido, vitima: No) -> void:
	var dentro := p.para == vitima.id and p.estado in [Estado.FILA, Estado.ATENDENDO]
	if not dentro and vitima.id not in p.caminho and not (p.estado == Estado.VOLTANDO and p.para == vitima.id):
		return
	if not dentro:
		_abandonar(p)
	_perder(p, vitima, Motivo.QUEDA)


## O resultado do teste chega ao balanceador depois de ir e voltar pelo fio.
func _vigiar() -> void:
	if agora % Catalogo.INTERVALO_VIGIA != 2 * FIO:
		return
	for vigia in _vigias():
		for id in vigia.saidas:
			var balanceador: No = nos[id]
			balanceador.fora.clear()
			for servidor in balanceador.saidas:
				if nos[servidor].caido:
					balanceador.fora[servidor] = true


func _vigias() -> Array:
	return nos.values().filter(func(no: No) -> bool: return no.tipo == Catalogo.VIGIA)


# --- caminho dos pedidos -----------------------------------------------------

## Cria os pedidos deste milissegundo. A fração que sobra fica para o próximo.
func _receber_visitas() -> void:
	_acumulado += _fase.taxa(agora) / 1000.0
	while _acumulado >= 1.0:
		_acumulado -= 1.0
		_criar_pedido()
	_robos_acumulados += _fase.robos(agora) / 1000.0
	while _robos_acumulados >= 1.0:
		_robos_acumulados -= 1.0
		_criar_robo()


func _criar_pedido() -> void:
	var p := Pedido.new()
	p.escrita = _sorteio.randi_range(1, 100) <= _fase.porcento_escritas
	p.produto = _sorteio.rand_weighted(_pesos)
	criados += 1
	if not p.escrita:
		leituras += 1
	_soltar_no_sistema(p)


## O robô nunca pede a mesma página duas vezes, e por isso nenhum cache ajuda.
func _criar_robo() -> void:
	var p := Pedido.new()
	p.robo = true
	robos_criados += 1
	p.produto = _fase.produtos + robos_criados
	_soltar_no_sistema(p)


func _soltar_no_sistema(p: Pedido) -> void:
	p.nasceu = agora
	pedidos.append(p)
	var origem: No = nos[_origem]
	if origem.saidas.is_empty():
		_perder_caminho(p, origem)
	else:
		_enviar(p, _origem, origem.saidas[0])


func _avancar(p: Pedido) -> void:
	if p.estado == Estado.FIM:
		return
	for espera in p.esperas:
		if agora >= espera.prazo:
			_estourar_prazo(p, espera)
			return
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
			if p.t >= _tempo_de(nos[p.para]):
				_terminar_atendimento(p)
		Estado.PAUSA:
			if p.t >= Catalogo.PAUSAS[p.tentativas[p.para] - 1]:
				_tentar(p, nos[p.para])


func _tempo_de(no: No) -> int:
	return Catalogo.TEMPO_LENTO if no.tipo == Catalogo.PAGAMENTO and pagamento_lento() else no.tempo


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
	if no.caido:
		_perder(p, no, Motivo.QUEDA)
	elif no.tipo == Catalogo.PAGAMENTO and pagamento_fora():
		_falhar(p, no, Motivo.PAGAMENTO)
	elif no.atendendo < no.vagas:
		_atender(p, no)
	elif no.fila.size() < no.limite_fila:
		p.estado = Estado.FILA
		no.fila.append(p)
	else:
		no.recusados += 1
		if no.esperando * 2 >= no.vagas:
			no.recusados_na_espera += 1
		_falhar(p, no, Motivo.FILA)


func _atender(p: Pedido, no: No) -> void:
	no.atendendo += 1
	p.estado = Estado.ATENDENDO
	p.t = 0


func _terminar_atendimento(p: Pedido) -> void:
	var no: No = nos[p.para]
	no.atendidos += 1
	if p.abandonado:
		_liberar_vaga(no)
		p.estado = Estado.FIM
		return
	if _vai_cobrar(p, no):
		no.esperando += 1
		p.segura = no.id
		_enviar(p, no.id, _saida_do_papel(no, Catalogo.PAGAMENTO))
		return
	_liberar_vaga(no)
	match no.tipo:
		Catalogo.BALANCEADOR:
			_sair_do_balanceador(p, no)
		Catalogo.SERVIDOR:
			_sair_do_servidor(p, no)
		Catalogo.CACHE:
			_sair_do_cache(p, no)
		Catalogo.LIMITADOR:
			_sair_do_limitador(p, no)
		Catalogo.REPETIDOR:
			p.tentativas[no.id] = 0
			_tentar(p, no)
		Catalogo.DISJUNTOR:
			_sair_do_disjuntor(p, no)
		Catalogo.BANCO, Catalogo.PAGAMENTO:
			if no.tipo == Catalogo.PAGAMENTO and p.t > Catalogo.PRAZO_DISJUNTOR:
				travou_no_pagamento = true
			_responder(p, no.id)


func _liberar_vaga(no: No) -> void:
	no.atendendo -= 1
	if not no.fila.is_empty():
		_atender(no.fila.pop_front(), no)


func _sair_do_balanceador(p: Pedido, no: No) -> void:
	if no.saidas.is_empty():
		_perder_caminho(p, no)
		return
	# Com todos fora, tentar algum ainda é melhor que recusar.
	if no.fora.size() < no.saidas.size():
		while no.fora.has(no.saidas[no.proximo % no.saidas.size()]):
			no.proximo += 1
	_enviar(p, no.id, no.saidas[no.proximo % no.saidas.size()])
	no.proximo += 1


## O servidor cobra a compra antes de anotar no banco, e guarda a vaga enquanto espera.
func _vai_cobrar(p: Pedido, no: No) -> bool:
	return no.tipo == Catalogo.SERVIDOR and _falta_pagar(p) and _saida_do_papel(no, Catalogo.PAGAMENTO) != -1


func _falta_pagar(p: Pedido) -> bool:
	return _fase.usa_pagamento and p.escrita and not p.pago


## Leituras passam primeiro pelo cache, quando há um. Escritas só passam se não houver banco.
func _sair_do_servidor(p: Pedido, no: No) -> void:
	if _falta_pagar(p):
		_perder_caminho(p, no)
		return
	var cache := _saida_do_papel(no, Catalogo.CACHE)
	var banco := _saida_do_papel(no, Catalogo.BANCO)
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


## O robô vem sempre do mesmo endereço, e por isso é o único que passa do limite.
func _sair_do_limitador(p: Pedido, no: No) -> void:
	if no.saidas.is_empty():
		_perder_caminho(p, no)
		return
	if p.robo:
		if agora < no.proximo_robo:
			no.barrados += 1
			p.estado = Estado.FIM
			return
		no.proximo_robo = agora + roundi(1000.0 / Catalogo.LIMITE_POR_ENDERECO)
	_enviar(p, no.id, no.saidas[0])


func _tentar(p: Pedido, no: No) -> void:
	if no.saidas.is_empty():
		_perder_caminho(p, no)
		return
	p.tentativas[no.id] += 1
	p.falhou = false
	_enviar(p, no.id, no.saidas[0])


## Aberto, o disjuntor recusa na hora. Depois do descanso, deixa passar um só para testar.
func _sair_do_disjuntor(p: Pedido, no: No) -> void:
	if no.saidas.is_empty():
		_perder_caminho(p, no)
		return
	var espera := Espera.new()
	if no.aberto:
		if no.testando or agora < no.reabre_em:
			_falhar(p, no, Motivo.DISJUNTOR)
			return
		no.testando = true
		espera.teste = true
	espera.disjuntor = no.id
	espera.prazo = agora + Catalogo.PRAZO_DISJUNTOR
	p.esperas.append(espera)
	_enviar(p, no.id, no.saidas[0])


func _anotar_no_disjuntor(p: Pedido, no: No) -> void:
	var espera: Espera = p.esperas.pop_back()
	no.falhas_seguidas = no.falhas_seguidas + 1 if p.falhou else 0
	if espera.teste or not no.aberto:
		no.aberto = no.falhas_seguidas >= Catalogo.FALHAS_PARA_ABRIR or (espera.teste and p.falhou)
		if no.aberto:
			no.reabre_em = agora + Catalogo.DESCANSO_DISJUNTOR
	if espera.teste:
		no.testando = false


## O disjuntor para de esperar. A cobrança pode até terminar depois, mas ninguém fica sabendo.
func _estourar_prazo(p: Pedido, espera: Espera) -> void:
	var no: No = nos[espera.disjuntor]
	_abandonar(p)
	while p.esperas.back() != espera:
		_desistir_da_espera(p.esperas.pop_back())
	if no.id in p.caminho: # se a resposta já vinha pelo fio até ele, o caminho já está certo
		p.caminho = p.caminho.slice(0, p.caminho.find(no.id))
	p.para = no.id
	p.falhou = true
	p.motivo = Motivo.PRAZO
	falhas_novas.append(no.id)
	_receber_resposta(p)


## O pedido não vai mais voltar a este disjuntor. Se era o teste dele, outro pode ser feito.
func _desistir_da_espera(espera: Espera) -> void:
	if espera.teste:
		nos[espera.disjuntor].testando = false


## Quem atendia "p" segue ocupado com uma cópia dele, que não volta para ninguém.
func _abandonar(p: Pedido) -> void:
	if p.estado not in [Estado.INDO, Estado.FILA, Estado.ATENDENDO]:
		return
	var copia := Pedido.new()
	copia.abandonado = true
	copia.escrita = p.escrita
	copia.robo = p.robo
	copia.estado = p.estado
	copia.de = p.de
	copia.para = p.para
	copia.t = p.t
	if p.estado == Estado.FILA:
		var fila: Array[Pedido] = nos[p.para].fila
		fila[fila.find(p)] = copia
	pedidos.append(copia)


func _receber_resposta(p: Pedido) -> void:
	var no: No = nos[p.para]
	match no.tipo:
		Catalogo.CLIENTES:
			p.estado = Estado.FIM
			if not p.robo:
				concluidos += 1
				latencias.append(agora - p.nasceu)
			return
		Catalogo.REPETIDOR:
			if _vale_repetir(p, no):
				p.estado = Estado.PAUSA
				p.t = 0
				if no.ajuste == Catalogo.SEM_PAUSA:
					_tentar(p, no)
				return
		Catalogo.DISJUNTOR:
			_anotar_no_disjuntor(p, no)
		Catalogo.CACHE:
			if not p.escrita:
				no.guardado[p.produto] = true
		Catalogo.SERVIDOR:
			if p.segura == no.id:
				_receber_pagamento(p, no)
				return
			if p.sem_resposta:
				p.sem_resposta = false
				var banco := _saida_do_papel(no, Catalogo.BANCO)
				if banco == -1:
					_perder_caminho(p, no)
				else:
					_enviar(p, no.id, banco)
				return
			if p.encher != -1:
				nos[p.encher].guardado[p.produto] = true
				p.encher = -1
	_responder(p, no.id)


## Só vale insistir em falha curta. Se o disjuntor desistiu ou está aberto, a falha é longa.
func _vale_repetir(p: Pedido, no: No) -> bool:
	return p.falhou and p.motivo not in [Motivo.DISJUNTOR, Motivo.PRAZO] and p.tentativas[no.id] <= Catalogo.PAUSAS.size()


func _receber_pagamento(p: Pedido, no: No) -> void:
	p.segura = -1
	no.esperando -= 1
	_liberar_vaga(no)
	if p.falhou:
		_perder(p, null, p.motivo)
		return
	p.pago = true
	_sair_do_servidor(p, no)


func _saida_do_papel(no: No, papel: String) -> int:
	for id in no.saidas:
		if Catalogo.papel(nos[id].tipo) == papel:
			return id
	return -1


func _perder_caminho(p: Pedido, no: No) -> void:
	sem_caminho[no.tipo] = sem_caminho.get(no.tipo, 0) + 1
	_falhar(p, no, Motivo.SEM_FIO)


## Se há um servidor esperando a cobrança, o erro volta pelo fio até ele.
func _falhar(p: Pedido, no: No, motivo: Motivo) -> void:
	if p.segura == -1 or p.abandonado:
		_perder(p, no, motivo)
		return
	falhas_novas.append(no.id)
	p.falhou = true
	p.motivo = motivo
	_responder(p, no.id)


## no: onde a falha aparece no quadro, ou null se ela já apareceu
func _perder(p: Pedido, no: No, motivo: Motivo) -> void:
	p.estado = Estado.FIM
	p.esperas.map(_desistir_da_espera)
	if p.abandonado:
		return
	if no != null:
		falhas_novas.append(no.id)
	if not p.robo:
		erros += 1
		if not p.escrita:
			leituras_perdidas[motivo] = leituras_perdidas.get(motivo, 0) + 1
		perdas[motivo] = perdas.get(motivo, 0) + 1
