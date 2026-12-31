class_name Figuras
extends RefCounted
## Desenhos usados em mais de um quadro: o fundo quadriculado e as figuras geométricas.

enum Forma { LEITURA, ESCRITA, ROBO }


static func quadriculado(tela: Control) -> void:
	tela.draw_rect(Rect2(Vector2.ZERO, tela.size), Estilo.PAPEL)
	for x in range(0, int(tela.size.x), 32):
		tela.draw_line(Vector2(x, 0), Vector2(x, tela.size.y), Estilo.LINHA, 1)
	for y in range(0, int(tela.size.y), 32):
		tela.draw_line(Vector2(0, y), Vector2(tela.size.x, y), Estilo.LINHA, 1)


## Pontos do contorno, sem repetir o primeiro no fim.
static func contorno(figura: String, c: Vector2, r: float) -> PackedVector2Array:
	match figura:
		"hexagono":
			return _regular(c, r, 6, 0.0)
		"octogono":
			return _regular(c, r, 8, PI / 8)
		"losango":
			return _regular(c, r * 1.1, 4, 0.0)
		"triangulo":
			return _regular(c, r * 1.2, 3, -PI / 2)
		"quadrado", "copias", "partes":
			return _regular(c, r * 1.2, 4, PI / 4)
		"paralelogramo":
			return PackedVector2Array([c + Vector2(-r * 0.75, -r * 0.7), c + Vector2(r * 1.25, -r * 0.7),
					c + Vector2(r * 0.75, r * 0.7), c + Vector2(-r * 1.25, r * 0.7)])
		"estrela":
			var pontas := PackedVector2Array()
			for i in 10:
				pontas.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * r * (1.2 if i % 2 == 0 else 0.68))
			return pontas
		"circulo":
			return _regular(c, r, 48, 0.0)
	push_error("figura desconhecida: " + figura)
	return PackedVector2Array()


## Cheia quando dá para jogar; vazada e tracejada quando ainda não dá.
static func desenhar(tela: CanvasItem, figura: String, c: Vector2, r: float, cor: Color, cheia := true, borda := 0.0) -> void:
	var camadas := [contorno(figura, c, r)]
	if figura == "copias":
		camadas.push_front(contorno(figura, c + Vector2(14, -14), r))
	for pontos: PackedVector2Array in camadas:
		tela.draw_colored_polygon(pontos, cor if cheia else Estilo.PAPEL)
		var fechado := pontos.duplicate()
		fechado.append(pontos[0])
		if borda > 0.0:
			tela.draw_polyline(fechado, Estilo.TINTA, borda, true)
		elif cheia:
			tela.draw_polyline(fechado, Estilo.PAPEL, 2.0, true)
		if not cheia and borda == 0.0:
			tracejado(tela, fechado, cor, 2.5)
	if figura == "partes":
		# As divisões param antes do centro para não riscar o número.
		for i in 4:
			var lado := Vector2.from_angle(i * PI / 2)
			tela.draw_line(c + lado * r * 0.45, c + lado * r * 0.85, Estilo.PAPEL if cheia else cor, 2.5, true)


static func tracejado(tela: CanvasItem, pontos: PackedVector2Array, cor: Color, largura: float, traco := 9.0) -> void:
	var andado := 0.0
	for i in range(1, pontos.size()):
		var a := pontos[i - 1]
		var comprimento := a.distance_to(pontos[i])
		var direcao := a.direction_to(pontos[i])
		var feito := 0.0
		while comprimento - feito > 0.01:
			var passo := minf(traco - fmod(andado, traco), comprimento - feito)
			if passo < 0.01:
				passo = minf(0.01, comprimento - feito)
			elif int(andado / traco) % 2 == 0:
				tela.draw_line(a + direcao * feito, a + direcao * (feito + passo), cor, largura, true)
			feito += passo
			andado += passo


## Um pedido no fio. Cada tipo tem a sua forma, para não depender só da cor.
static func pedido(tela: CanvasItem, pos: Vector2, forma: Forma, indo: bool) -> void:
	match forma:
		Forma.ESCRITA:
			var quadrado := Rect2(pos - Vector2(6, 6), Vector2(12, 12))
			tela.draw_rect(quadrado, Estilo.ESCRITA if indo else Estilo.PAPEL)
			tela.draw_rect(quadrado, Estilo.ESCRITA, false, 2.5)
		Forma.ROBO:
			_marca(tela, contorno("triangulo", pos, 7.5), Estilo.ROBO, indo)
		_:
			tela.draw_circle(pos, 6.5, Estilo.LEITURA if indo else Estilo.PAPEL)
			tela.draw_arc(pos, 6.5, 0, TAU, 20, Estilo.LEITURA, 2.5, true)


## Sobre um pedido que volta sem ter dado certo.
static func xis(tela: CanvasItem, pos: Vector2) -> void:
	for ponta: Vector2 in [Vector2(7, 7), Vector2(7, -7)]:
		tela.draw_line(pos - ponta, pos + ponta, Estilo.ERRO, 3, true)


## A pergunta do vigia a um servidor.
static func teste(tela: CanvasItem, pos: Vector2, indo: bool) -> void:
	_marca(tela, contorno("losango", pos, 7), Estilo.TINTA, indo)


## Texto centralizado em volta de "base", o meio da linha em que as letras se apoiam.
static func escrever(tela: CanvasItem, fonte: Font, texto: String, base: Vector2, largura: float, tamanho: int, cor: Color) -> void:
	tela.draw_string(fonte, base - Vector2(largura / 2, 0), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


static func _marca(tela: CanvasItem, pontos: PackedVector2Array, cor: Color, cheia: bool) -> void:
	tela.draw_colored_polygon(pontos, cor if cheia else Estilo.PAPEL)
	pontos.append(pontos[0])
	tela.draw_polyline(pontos, cor, 2.5, true)


static func _regular(c: Vector2, r: float, lados: int, giro: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in lados:
		pontos.append(c + Vector2.from_angle(giro + TAU * i / lados) * r)
	return pontos
