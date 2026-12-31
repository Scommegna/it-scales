class_name QuadroCapitulos
extends Control
## O diagrama dos capítulos: uma figura geométrica para cada um, ligadas na ordem.
## Um pedido percorre os fios até o capítulo escolhido.

signal selecionou(indice: int)
signal abriu(indice: int)

const RAIO := 58.0
const LARGURA_NOME := 300.0
const RITMO := 2.5 ## capítulos por segundo

## Posição em fração do quadro. O caminho vai e volta, como uma cobra.
const LUGARES := [
	Vector2(0.17, 0.15), Vector2(0.5, 0.15), Vector2(0.83, 0.15),
	Vector2(0.83, 0.47), Vector2(0.5, 0.47), Vector2(0.17, 0.47),
	Vector2(0.17, 0.79), Vector2(0.5, 0.79), Vector2(0.83, 0.79),
]

var selecionado := 0

var _pedido := 0.0 ## onde o pedido está, contado em capítulos


func _process(delta: float) -> void:
	# Quanto mais longe, mais rápido, para nunca fazer a pessoa esperar.
	var distancia := absf(selecionado - _pedido)
	_pedido = move_toward(_pedido, selecionado, delta * RITMO * maxf(1.0, distancia))
	queue_redraw()


func selecionar(indice: int) -> void:
	selecionado = clampi(indice, 0, Capitulos.LISTA.size() - 1)
	selecionou.emit(selecionado)


func onde(indice: int) -> Vector2:
	return LUGARES[indice] * size


## A figura e o nome embaixo dela contam como o mesmo alvo.
func area(indice: int) -> Rect2:
	return Rect2(onde(indice) - Vector2(120, RAIO + 16), Vector2(240, RAIO * 2 + 76))


func capitulo_em(pos: Vector2) -> int:
	for i in LUGARES.size():
		if area(i).has_point(pos):
			return i
	return -1


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		mouse_default_cursor_shape = CURSOR_ARROW if capitulo_em(evento.position) == -1 else CURSOR_POINTING_HAND
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		var alvo := capitulo_em(evento.position)
		if alvo != -1:
			selecionar(alvo)
			if evento.double_click:
				abriu.emit(alvo)


func _draw() -> void:
	Figuras.quadriculado(self)
	for i in range(1, LUGARES.size()):
		_desenhar_fio(i - 1, i)
	if not is_equal_approx(_pedido, selecionado):
		var de := int(_pedido)
		draw_circle(onde(de).lerp(onde(mini(de + 1, LUGARES.size() - 1)), _pedido - de), 9, Estilo.LEITURA)
	for i in LUGARES.size():
		_desenhar_capitulo(i)


func _desenhar_fio(de: int, para: int) -> void:
	var direcao := onde(de).direction_to(onde(para))
	var descendo := absf(direcao.y) > 0.5
	# Descendo, o fio começa depois do nome do capítulo.
	var a := onde(de) + direcao * (RAIO + (66 if descendo else 26))
	var b := onde(para) - direcao * (RAIO + 26)
	var cor := Estilo.fio
	if Capitulos.disponivel(para):
		draw_line(a, b, cor, Estilo.LARGURA_FIO, true)
	else:
		Figuras.tracejado(self, PackedVector2Array([a, b]), cor, Estilo.LARGURA_FIO)
	var lado := direcao.orthogonal() * 8
	draw_colored_polygon(PackedVector2Array([b + direcao * 12, b + lado, b - lado]), cor)


func _desenhar_capitulo(i: int) -> void:
	var c: Dictionary = Capitulos.LISTA[i]
	var pronto := Capitulos.disponivel(i)
	var centro := onde(i)
	var cor := Estilo.acao if pronto else Estilo.SUAVE
	Figuras.desenhar(self, c.figura, centro, RAIO, cor, pronto, 5.0 if i == selecionado else 0.0)
	Figuras.escrever(self, Estilo.NEGRITO, str(i + 1), centro + Vector2(0, 12), LARGURA_NOME, Estilo.Tamanho.NUMERO, Estilo.SOBRE_COR if pronto else Estilo.SUAVE)
	Figuras.escrever(self, Estilo.NEGRITO, tr(c.nome), centro + Vector2(0, RAIO + 34), LARGURA_NOME, Estilo.Tamanho.SECAO, Estilo.TINTA)
	Figuras.escrever(self, Estilo.NORMAL, tr(c.conceito if pronto else "Em construção"), centro + Vector2(0, RAIO + 56), LARGURA_NOME, Estilo.Tamanho.DETALHE, Estilo.SUAVE)
