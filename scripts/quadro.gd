class_name Quadro
extends Control
## O quadro onde a pessoa monta o sistema: desenha componentes, fios e pedidos,
## e cuida de arrastar, ligar e apagar.

signal selecionou(id: int)
signal mudou
signal avisou(texto: String)

const TAM := Vector2(120, 104)
const RAIO_PORTA := 9.0
const TINTA := Color("1d2b3a")
const PAPEL := Color("fbf9f3")
const LINHA := Color("e6dfcd")
const LEITURA := Color("2f7fb8")
const ESCRITA := Color("e0662f")
const ERRO := Color("c62f3b")
const DESTAQUE := Color("e0662f")

var pecas := {} ## id -> { tipo, pos (centro), saidas: Array[int], fixa: bool }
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
var _negrito: Font = preload("res://fontes/Inter-Bold.otf")
var _normal: Font = preload("res://fontes/Inter-Regular.otf")


func _ready() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_ALL


func _process(delta: float) -> void:
	for id in _falhas.keys():
		_falhas[id] -= delta * 2.0
		if _falhas[id] <= 0.0:
			_falhas.erase(id)
	queue_redraw()


func recomecar() -> void:
	pecas.clear()
	_proximo_id = 0
	simulacao = null
	for item: Dictionary in Fase01.INICIO:
		_criar(item.tipo, item.pos * size, true)
	selecionar(-1)
	mudou.emit()


func custo() -> int:
	var total := 0
	for p: Dictionary in pecas.values():
		total += Catalogo.TIPOS[p.tipo].custo
	return total


func desenho() -> Dictionary:
	var d := {}
	for id: int in pecas:
		d[id] = {"tipo": pecas[id].tipo, "saidas": pecas[id].saidas.duplicate()}
	return d


func quantos(tipo: String) -> int:
	return pecas.values().filter(func(p: Dictionary) -> bool: return p.tipo == tipo).size()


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
			var id := _peca_em(evento.position)
			var fio := _fio_em(evento.position)
			if id != -1:
				selecionar(id)
				remover_selecao()
			elif not fio.is_empty():
				fio_selecionado = fio
				remover_selecao()
	elif evento is InputEventMouseMotion and _arrastando != -1:
		pecas[_arrastando].pos = _limitar(evento.position + _pegada)
	elif evento is InputEventKey and evento.pressed and evento.keycode in [KEY_DELETE, KEY_BACKSPACE]:
		remover_selecao()
		accept_event()


func _apertar(pos: Vector2) -> void:
	if not travado:
		for id: int in pecas:
			if pecas[id].tipo != Catalogo.BANCO and pos.distance_to(porta_saida(id)) < RAIO_PORTA * 2:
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
	_ligando = -1
	_arrastando = -1


func _peca_em(pos: Vector2) -> int:
	var ids := pecas.keys()
	ids.reverse()
	for id: int in ids:
		if Rect2(pecas[id].pos - TAM / 2, TAM).grow(RAIO_PORTA).has_point(pos):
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
			if pecas.values().all(func(p: Dictionary) -> bool:
					return not Rect2(p.pos - TAM / 2, TAM).grow(24).intersects(Rect2(pos - TAM / 2, TAM))):
				return pos
	return size * Vector2(0.5, 0.5) + Vector2(randf_range(-80, 80), randf_range(-80, 80))


# --- desenho -----------------------------------------------------------------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPEL)
	for x in range(0, int(size.x), 32):
		draw_line(Vector2(x, 0), Vector2(x, size.y), LINHA, 1)
	for y in range(0, int(size.y), 32):
		draw_line(Vector2(0, y), Vector2(size.x, y), LINHA, 1)
	for de: int in pecas:
		for para: int in pecas[de].saidas:
			var marcado := fio_selecionado == [de, para]
			draw_polyline(_curva(porta_saida(de), porta_entrada(para)),
					DESTAQUE if marcado else TINTA.lightened(0.45), 5.0 if marcado else 3.0, true)
	if simulacao:
		_desenhar_pedidos()
	for id: int in pecas:
		_desenhar_peca(id)
	var mouse := get_local_mouse_position()
	if _ligando != -1:
		draw_polyline(_curva(porta_saida(_ligando), mouse), DESTAQUE, 4.0, true)
	if fantasma != "" and Rect2(Vector2.ZERO, size).has_point(mouse):
		var cor: Color = Catalogo.TIPOS[fantasma].cor
		draw_rect(Rect2(_limitar(mouse) - TAM / 2, TAM), Color(cor, 0.35))
		draw_rect(Rect2(_limitar(mouse) - TAM / 2, TAM), cor, false, 3)


func _curva(a: Vector2, b: Vector2) -> PackedVector2Array:
	var puxao := maxf(40.0, absf(b.x - a.x) * 0.45)
	var pontos := PackedVector2Array()
	for i in 25:
		pontos.append(a.bezier_interpolate(a + Vector2(puxao, 0), b - Vector2(puxao, 0), b, i / 24.0))
	return pontos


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
		var puxao := maxf(40.0, absf(b.x - a.x) * 0.45)
		var pos := a.bezier_interpolate(a + Vector2(puxao, 0), b - Vector2(puxao, 0), b, k)
		pos.y += -7.0 if indo else 7.0
		var cor := ESCRITA if p.escrita else LEITURA
		if p.escrita: # escritas são quadradas, para não depender só da cor
			draw_rect(Rect2(pos - Vector2(6, 6), Vector2(12, 12)), cor if indo else PAPEL)
			draw_rect(Rect2(pos - Vector2(6, 6), Vector2(12, 12)), cor, false, 2.5)
		else:
			draw_circle(pos, 6.5, cor if indo else PAPEL)
			draw_arc(pos, 6.5, 0, TAU, 20, cor, 2.5, true)


func _desenhar_peca(id: int) -> void:
	var peca: Dictionary = pecas[id]
	var dados: Dictionary = Catalogo.TIPOS[peca.tipo]
	var r := Rect2(peca.pos - TAM / 2, TAM)
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = dados.cor
	caixa.set_corner_radius_all(10)
	caixa.set_border_width_all(4 if id == selecionado else 0)
	caixa.border_color = TINTA
	if _falhas.has(id):
		draw_rect(r.grow(5 + 5 * _falhas[id]), Color(ERRO, 0.75 * _falhas[id]))
	draw_style_box(caixa, r)
	_icone(peca.tipo, r.position + Vector2(TAM.x / 2, 30))
	draw_string(_negrito, Vector2(r.position.x, r.position.y + 70), dados.nome,
			HORIZONTAL_ALIGNMENT_CENTER, TAM.x, 16, Color.WHITE)
	if peca.tipo in [Catalogo.SERVIDOR, Catalogo.BANCO]:
		_desenhar_vagas(id, dados, r)
	elif peca.tipo == Catalogo.CACHE and simulacao:
		var no: Simulacao.No = simulacao.nos[id]
		var texto := "vazio" if no.consultas == 0 else "%d%% já anotado" % (100 * no.acertos / no.consultas)
		draw_string(_normal, Vector2(r.position.x, r.end.y - 14), texto,
				HORIZONTAL_ALIGNMENT_CENTER, TAM.x, 14, Color.WHITE)
	if peca.tipo != Catalogo.CLIENTES:
		draw_circle(porta_entrada(id), RAIO_PORTA, PAPEL)
		draw_arc(porta_entrada(id), RAIO_PORTA, 0, TAU, 24, TINTA, 3, true)
	if peca.tipo != Catalogo.BANCO:
		var solto: bool = peca.saidas.is_empty() and peca.tipo != Catalogo.CACHE
		var perto := get_local_mouse_position().distance_to(porta_saida(id)) < RAIO_PORTA * 2
		draw_circle(porta_saida(id), RAIO_PORTA + (3 if perto and not travado else 0), DESTAQUE if solto else TINTA)


## Quadradinhos cheios são pedidos em atendimento. Embaixo, a fila de espera.
func _desenhar_vagas(id: int, dados: Dictionary, r: Rect2) -> void:
	var no: Simulacao.No = simulacao.nos[id] if simulacao else null
	var largura: float = dados.vagas * 15.0 - 4.0
	for i: int in dados.vagas:
		var v := Rect2(r.position.x + (TAM.x - largura) / 2 + i * 15, r.end.y - 24, 11, 11)
		draw_rect(v, Color.WHITE if no and i < no.atendendo else Color(0, 0, 0, 0.28))
	if no and not no.fila.is_empty():
		var cheia: bool = no.fila.size() >= dados.fila * 0.8
		var medida := Rect2(r.position.x, r.end.y + 6, TAM.x, 9)
		draw_rect(medida, LINHA.darkened(0.12))
		medida.size.x *= float(no.fila.size()) / dados.fila
		draw_rect(medida, ERRO if cheia else TINTA)
		draw_string(_normal, Vector2(r.position.x, r.end.y + 32), "fila: %d de %d" % [no.fila.size(), dados.fila],
				HORIZONTAL_ALIGNMENT_CENTER, TAM.x, 14, ERRO if cheia else TINTA)


func _icone(tipo: String, c: Vector2) -> void:
	var b := Color.WHITE
	match tipo:
		Catalogo.CLIENTES:
			for dx: float in [-18, 18, 0]:
				var grande := dx == 0
				draw_circle(c + Vector2(dx, -8 if grande else -4), 7 if grande else 5, b)
				draw_arc(c + Vector2(dx, 14), 10 if grande else 7, PI, TAU, 16, b, 5, true)
		Catalogo.BALANCEADOR:
			for dy: float in [-14, 0, 14]:
				draw_line(c + Vector2(-12, 0), c + Vector2(16, dy), b, 3, true)
				draw_circle(c + Vector2(18, dy), 4.5, b)
			draw_circle(c + Vector2(-16, 0), 7, b)
		Catalogo.SERVIDOR:
			for dy: float in [-16, -4, 8]:
				draw_rect(Rect2(c + Vector2(-20, dy), Vector2(40, 9)), b)
				draw_circle(c + Vector2(13, dy + 4.5), 2.2, Catalogo.TIPOS[tipo].cor)
		Catalogo.CACHE:
			draw_colored_polygon(PackedVector2Array([c + Vector2(5, -18), c + Vector2(-13, 4), c + Vector2(-1, 4),
					c + Vector2(-5, 18), c + Vector2(13, -5), c + Vector2(1, -5)]), b)
		Catalogo.BANCO:
			for dy: float in [10, 0, -10]:
				draw_set_transform(c + Vector2(0, dy), 0, Vector2(1, 0.38))
				draw_circle(Vector2.ZERO, 20, b)
				draw_arc(Vector2.ZERO, 20, 0, PI, 24, Catalogo.TIPOS[tipo].cor, 4, true)
				draw_set_transform(Vector2.ZERO)
