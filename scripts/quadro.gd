class_name Quadro
extends Control
## O quadro onde a pessoa monta o sistema: desenha componentes, fios e pedidos,
## e cuida de arrastar, ligar e apagar.

signal selecionou(id: int)
signal mudou
signal moveu ## a pessoa soltou uma peça que estava arrastando
signal avisou(texto: String)

const TAM := Vector2(120, 104)
const RAIO_PORTA := 9.0
const TAMANHO_NOME := 16

var pecas := {} ## id -> { tipo, pos (centro), saidas: Array[int], fixa: bool }
var fase: Fase
var simulacao: Simulacao
var travado := false
var selecionado := -1
var fio_selecionado := [] ## [de, para]
var fantasma := "" ## tipo sendo arrastado da paleta

var _proximo_id := 0
var _arrastando := -1
var _pegada := Vector2.ZERO
var _ligando := -1
var _falhas := {} ## id -> intensidade do alerta, de 1 a 0


func _ready() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_ALL


func _process(delta: float) -> void:
	for id in _falhas.keys():
		_falhas[id] -= delta * 2.0
		if _falhas[id] <= 0.0:
			_falhas.erase(id)
	queue_redraw()


## Sair da tela no meio de um arraste cancela o arraste.
func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_largar()
		fantasma = ""


func recomecar() -> void:
	_limpar()
	for item: Dictionary in fase.inicio:
		_criar(item.tipo, item.pos * size, not item.get("livre", false))
	for fio: Array in fase.fios:
		pecas[fio[0]].saidas.append(fio[1])
	selecionar(-1)
	mudou.emit()


## As peças como estão no quadro, com "pos" em fração dele, para guardar e restaurar depois.
func montagem() -> Dictionary:
	var m := {}
	for id: int in pecas:
		m[id] = pecas[id].duplicate(true)
		m[id].pos /= size
	return m


## Volta ao que montagem() devolveu. Se não servir para esta fase, ela começa do zero.
func restaurar(guardada: Dictionary) -> void:
	if not _serve(guardada):
		recomecar()
		return
	_limpar()
	pecas = guardada.duplicate(true)
	for id: int in pecas:
		pecas[id].pos = _limitar(pecas[id].pos * size)
		_proximo_id = maxi(_proximo_id, id + 1)
	selecionar(-1)
	mudou.emit()


func custo() -> int:
	return Catalogo.custo(pecas.values().map(func(p: Dictionary) -> String: return p.tipo))


func desenho() -> Dictionary:
	var d := {}
	for id: int in pecas:
		d[id] = {"tipo": pecas[id].tipo, "saidas": pecas[id].saidas.duplicate()}
	return d


func alertar(id: int) -> void:
	_falhas[id] = 1.0


func adicionar(tipo: String, pos := Vector2.INF) -> void:
	if travado:
		return
	if pos == Vector2.INF:
		pos = _lugar_livre()
	var id := _criar(tipo, _limitar(pos), false)
	selecionar(id)
	mudou.emit()


func remover_selecao() -> void:
	if travado:
		return
	if not fio_selecionado.is_empty():
		pecas[fio_selecionado[0]].saidas.erase(fio_selecionado[1])
		fio_selecionado = []
		mudou.emit()
	elif selecionado != -1:
		if pecas[selecionado].fixa:
			avisou.emit("Este componente faz parte da fase e não pode sair.")
			return
		for p: Dictionary in pecas.values():
			p.saidas.erase(selecionado)
		pecas.erase(selecionado)
		_largar()
		selecionar(-1)
		mudou.emit()


func selecionar(id: int) -> void:
	selecionado = id
	fio_selecionado = []
	selecionou.emit(id)


func ligar(de: int, para: int) -> void:
	if travado or de == para or para in pecas[de].saidas:
		return
	var tipo_de: String = pecas[de].tipo
	var tipo_para: String = pecas[para].tipo
	var motivo := Catalogo.motivo_recusa(tipo_de, tipo_para)
	if motivo == "" and _alcanca(para, de):
		motivo = "Assim o pedido andaria em círculos e nunca chegaria ao fim."
	if motivo != "":
		avisou.emit(motivo)
		return
	var saidas: Array = pecas[de].saidas
	if not Catalogo.TIPOS[tipo_de].muitas_saidas:
		if not saidas.is_empty():
			avisou.emit("Daqui só sai um fio, então o novo substituiu o antigo.")
		saidas.clear()
	elif tipo_de == Catalogo.SERVIDOR:
		for outro in saidas.duplicate(): # um cache e um banco por servidor
			if pecas[outro].tipo == tipo_para:
				saidas.erase(outro)
	saidas.append(para)
	fio_selecionado = []
	mudou.emit()


## Espaço que uma peça ocupa.
static func area(centro: Vector2) -> Rect2:
	return Rect2(centro - TAM / 2, TAM)


## Um nome comprido encolhe para não encostar nas portas da peça.
static func tamanho_nome(nome: String) -> int:
	var largura := Estilo.NEGRITO.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_NOME).x
	return mini(TAMANHO_NOME, int(TAMANHO_NOME * (TAM.x - 2 * RAIO_PORTA) / largura))


func porta_entrada(id: int) -> Vector2:
	return pecas[id].pos - Vector2(TAM.x / 2, 0)


func porta_saida(id: int) -> Vector2:
	return pecas[id].pos + Vector2(TAM.x / 2, 0)


# --- entrada -----------------------------------------------------------------

func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		if evento.button_index == MOUSE_BUTTON_LEFT:
			if evento.pressed:
				grab_focus()
				_apertar(evento.position)
			else:
				_soltar(evento.position)
		elif evento.button_index == MOUSE_BUTTON_RIGHT and evento.pressed and not travado:
			_apagar_em(evento.position)
	elif evento is InputEventMouseMotion and _arrastando != -1:
		pecas[_arrastando].pos = _limitar(evento.position + _pegada)
	elif evento is InputEventKey and evento.pressed and evento.keycode in [KEY_DELETE, KEY_BACKSPACE]:
		remover_selecao()
		accept_event()


func _apertar(pos: Vector2) -> void:
	if not travado:
		for id: int in pecas:
			if _na_saida(id, pos):
				_ligando = id
				return
	var alvo := _peca_em(pos)
	if alvo != -1:
		selecionar(alvo)
		if not travado:
			_arrastando = alvo
			_pegada = pecas[alvo].pos - pos
		return
	selecionar(-1)
	if not travado:
		fio_selecionado = _fio_em(pos)


func _soltar(pos: Vector2) -> void:
	if _ligando != -1:
		var alvo := _peca_em(pos)
		if alvo != -1:
			ligar(_ligando, alvo)
	_largar()


func _largar() -> void:
	var arrastava := _arrastando != -1
	_ligando = -1
	_arrastando = -1
	if arrastava:
		moveu.emit()


func _apagar_em(pos: Vector2) -> void:
	var id := _peca_em(pos)
	var fio := _fio_em(pos)
	if id != -1:
		selecionar(id)
		remover_selecao()
	elif not fio.is_empty():
		fio_selecionado = fio
		remover_selecao()


func _na_saida(id: int, pos: Vector2) -> bool:
	return Catalogo.envia_fio(pecas[id].tipo) and pos.distance_to(porta_saida(id)) < RAIO_PORTA * 2


func _peca_em(pos: Vector2) -> int:
	var ids := pecas.keys()
	ids.reverse()
	for id: int in ids:
		if area(pecas[id].pos).grow(RAIO_PORTA).has_point(pos):
			return id
	return -1


func _fio_em(pos: Vector2) -> Array:
	for de: int in pecas:
		for para: int in pecas[de].saidas:
			var pontos := _curva(porta_saida(de), porta_entrada(para))
			for i in range(1, pontos.size()):
				if Geometry2D.get_closest_point_to_segment(pos, pontos[i - 1], pontos[i]).distance_to(pos) < 9:
					return [de, para]
	return []


func _limpar() -> void:
	pecas.clear()
	_proximo_id = 0
	simulacao = null


## Uma versão nova do jogo pode mudar as peças da fase. Aí a montagem antiga não vale mais.
func _serve(guardada: Dictionary) -> bool:
	var fixas := {}
	var permitidas := fase.paleta.duplicate()
	for i in fase.inicio.size():
		var item := fase.inicio[i]
		if item.get("livre", false):
			permitidas.append(item.tipo)
		else:
			fixas[i] = item.tipo
	for id: int in guardada:
		var peca: Dictionary = guardada[id]
		if peca.fixa and fixas.get(id) != peca.tipo or not peca.fixa and peca.tipo not in permitidas:
			return false
	return guardada.has_all(fixas.keys())


func _criar(tipo: String, pos: Vector2, fixa: bool) -> int:
	var id := _proximo_id
	_proximo_id += 1
	pecas[id] = {"tipo": tipo, "pos": pos, "saidas": [], "fixa": fixa}
	return id


func _alcanca(de: int, alvo: int) -> bool:
	if de == alvo:
		return true
	return pecas[de].saidas.any(func(s: int) -> bool: return _alcanca(s, alvo))


func _limitar(pos: Vector2) -> Vector2:
	var margem := TAM / 2 + Vector2(14, 26)
	return pos.clamp(margem, (size - margem).max(margem))


func _lugar_livre() -> Vector2:
	for y: float in [0.45, 0.2, 0.7, 0.88]:
		for x: float in [0.48, 0.29, 0.69]:
			var pos := _limitar(Vector2(x, y) * size)
			var livre := func(p: Dictionary) -> bool: return not area(p.pos).grow(24).intersects(area(pos))
			if pecas.values().all(livre):
				return pos
	return size * Vector2(0.5, 0.5) + Vector2(randf_range(-80, 80), randf_range(-80, 80))


# --- desenho -----------------------------------------------------------------

func _draw() -> void:
	Figuras.quadriculado(self)
	for de: int in pecas:
		for para: int in pecas[de].saidas:
			var marcado := fio_selecionado == [de, para]
			draw_polyline(_curva(porta_saida(de), porta_entrada(para)),
					Estilo.DESTAQUE if marcado else Estilo.fio, 5.0 if marcado else 3.0, true)
	if simulacao:
		_desenhar_pedidos()
	for id: int in pecas:
		_desenhar_peca(id)
	var mouse := get_local_mouse_position()
	if _ligando != -1:
		draw_polyline(_curva(porta_saida(_ligando), mouse), Estilo.DESTAQUE, 4.0, true)
	if fantasma != "" and Rect2(Vector2.ZERO, size).has_point(mouse):
		var cor: Color = Catalogo.TIPOS[fantasma].cor
		var lugar := area(_limitar(mouse))
		draw_rect(lugar, Color(cor, 0.35))
		draw_rect(lugar, cor, false, 3)


func _curva(a: Vector2, b: Vector2) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in 25:
		pontos.append(_ponto_da_curva(a, b, i / 24.0))
	return pontos


## k vai de 0, na saída, a 1, na entrada.
func _ponto_da_curva(a: Vector2, b: Vector2, k: float) -> Vector2:
	var puxao := Vector2(maxf(40.0, absf(b.x - a.x) * 0.45), 0)
	return a.bezier_interpolate(a + puxao, b - puxao, b, k)


func _desenhar_pedidos() -> void:
	for p in simulacao.pedidos:
		var indo := p.estado == Simulacao.Estado.INDO
		if not indo and p.estado != Simulacao.Estado.VOLTANDO:
			continue
		var a := porta_saida(p.de if indo else p.para)
		var b := porta_entrada(p.para if indo else p.de)
		var k := float(p.t) / Simulacao.FIO
		if not indo:
			k = 1.0 - k
		var pos := _ponto_da_curva(a, b, k) + Vector2(0, -7 if indo else 7)
		_desenhar_pedido(pos, p.escrita, indo)


## Escritas são quadradas, para não depender só da cor.
func _desenhar_pedido(pos: Vector2, escrita: bool, indo: bool) -> void:
	var cor := Estilo.ESCRITA if escrita else Estilo.LEITURA
	var miolo := cor if indo else Estilo.PAPEL
	if escrita:
		var quadrado := Rect2(pos - Vector2(6, 6), Vector2(12, 12))
		draw_rect(quadrado, miolo)
		draw_rect(quadrado, cor, false, 2.5)
	else:
		draw_circle(pos, 6.5, miolo)
		draw_arc(pos, 6.5, 0, TAU, 20, cor, 2.5, true)


func _desenhar_peca(id: int) -> void:
	var peca: Dictionary = pecas[id]
	var dados: Dictionary = Catalogo.TIPOS[peca.tipo]
	var r := area(peca.pos)
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = dados.cor
	caixa.set_corner_radius_all(10)
	caixa.set_border_width_all(4 if id == selecionado else 0)
	caixa.border_color = Estilo.TINTA
	if _falhas.has(id):
		draw_rect(r.grow(5 + 5 * _falhas[id]), Color(Estilo.ERRO, 0.75 * _falhas[id]))
	draw_style_box(caixa, r)
	Icones.desenhar(self, peca.tipo, Vector2(peca.pos.x, r.position.y + 30))
	var nome := Catalogo.nome(peca.tipo)
	_escrever(Estilo.NEGRITO, nome, Vector2(peca.pos.x, r.position.y + 70), tamanho_nome(nome), Color.WHITE)
	if Catalogo.mostra_vagas(peca.tipo):
		_desenhar_vagas(id, dados, r)
	elif peca.tipo == Catalogo.CACHE and simulacao:
		var no: Simulacao.No = simulacao.nos[id]
		var texto := tr("vazio") if no.consultas == 0 else tr("%d%% já anotado") % (100 * no.acertos / no.consultas)
		_escrever(Estilo.NORMAL, texto, Vector2(peca.pos.x, r.end.y - 14), 14, Color.WHITE)
	_desenhar_portas(id)


func _desenhar_portas(id: int) -> void:
	var tipo: String = pecas[id].tipo
	if Catalogo.recebe_fio(tipo):
		draw_circle(porta_entrada(id), RAIO_PORTA, Estilo.PAPEL)
		draw_arc(porta_entrada(id), RAIO_PORTA, 0, TAU, 24, Estilo.TINTA, 3, true)
	if Catalogo.envia_fio(tipo):
		var pode_sobrar := tipo == Catalogo.CACHE or (tipo == Catalogo.SERVIDOR and not fase.usa_banco)
		var solto: bool = pecas[id].saidas.is_empty() and not pode_sobrar
		var crescer := not travado and _na_saida(id, get_local_mouse_position())
		draw_circle(porta_saida(id), RAIO_PORTA + (3 if crescer else 0), Estilo.DESTAQUE if solto else Estilo.TINTA)


## Quadradinhos cheios são pedidos em atendimento. Embaixo, a fila de espera.
func _desenhar_vagas(id: int, dados: Dictionary, r: Rect2) -> void:
	var no: Simulacao.No = simulacao.nos[id] if simulacao else null
	var largura: float = dados.vagas * 15.0 - 4.0
	for i: int in dados.vagas:
		var v := Rect2(r.position.x + (TAM.x - largura) / 2 + i * 15, r.end.y - 24, 11, 11)
		draw_rect(v, Color.WHITE if no and i < no.atendendo else Color(0, 0, 0, 0.28))
	if no and not no.fila.is_empty():
		var cor := Estilo.ERRO if no.fila.size() >= dados.fila * 0.8 else Estilo.TINTA
		var medida := Rect2(r.position.x, r.end.y + 6, TAM.x, 9)
		draw_rect(medida, Estilo.LINHA.darkened(0.12))
		medida.size.x *= float(no.fila.size()) / dados.fila
		draw_rect(medida, cor)
		_escrever(Estilo.NORMAL, tr("fila: %d de %d") % [no.fila.size(), dados.fila], Vector2(r.get_center().x, r.end.y + 32), 14, cor)


## Texto centralizado na largura de uma peça.
func _escrever(fonte: Font, texto: String, base: Vector2, tamanho: int, cor: Color) -> void:
	Figuras.escrever(self, fonte, texto, base, TAM.x, tamanho, cor)
