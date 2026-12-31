class_name Icones
extends RefCounted
## O ícone branco de cada componente.

const COR := Estilo.SOBRE_COR


static func desenhar(tela: CanvasItem, tipo: String, centro: Vector2) -> void:
	match tipo:
		Catalogo.CLIENTES:
			_pessoas(tela, centro)
		Catalogo.BALANCEADOR:
			_ramos(tela, centro)
		Catalogo.SERVIDOR:
			_gavetas(tela, centro, Catalogo.TIPOS[tipo].cor)
		Catalogo.CACHE:
			_raio(tela, centro)
		Catalogo.BANCO:
			_discos(tela, centro, Catalogo.TIPOS[tipo].cor)
		Catalogo.VIGIA:
			_olho(tela, centro, Catalogo.TIPOS[tipo].cor)
		Catalogo.PAGAMENTO:
			_cartao(tela, centro, Catalogo.TIPOS[tipo].cor)
		Catalogo.REPETIDOR:
			_volta(tela, centro)
		Catalogo.DISJUNTOR:
			_chave(tela, centro)
		Catalogo.LIMITADOR:
			_funil(tela, centro)
		_:
			push_error("componente sem ícone: " + tipo)


static func _pessoas(tela: CanvasItem, c: Vector2) -> void:
	for dx: float in [-18, 18, 0]:
		var da_frente := dx == 0
		tela.draw_circle(c + Vector2(dx, -8 if da_frente else -4), 7 if da_frente else 5, COR)
		tela.draw_arc(c + Vector2(dx, 14), 10 if da_frente else 7, PI, TAU, 16, COR, 5, true)


static func _ramos(tela: CanvasItem, c: Vector2) -> void:
	for dy: float in [-14, 0, 14]:
		tela.draw_line(c + Vector2(-12, 0), c + Vector2(16, dy), COR, 3, true)
		tela.draw_circle(c + Vector2(18, dy), 4.5, COR)
	tela.draw_circle(c + Vector2(-16, 0), 7, COR)


static func _gavetas(tela: CanvasItem, c: Vector2, cor_do_furo: Color) -> void:
	for dy: float in [-16, -4, 8]:
		tela.draw_rect(Rect2(c + Vector2(-20, dy), Vector2(40, 9)), COR)
		tela.draw_circle(c + Vector2(13, dy + 4.5), 2.2, cor_do_furo)


static func _raio(tela: CanvasItem, c: Vector2) -> void:
	tela.draw_colored_polygon(PackedVector2Array([c + Vector2(5, -18), c + Vector2(-13, 4), c + Vector2(-1, 4),
			c + Vector2(-5, 18), c + Vector2(13, -5), c + Vector2(1, -5)]), COR)


static func _discos(tela: CanvasItem, c: Vector2, cor_da_borda: Color) -> void:
	for dy: float in [10, 0, -10]:
		tela.draw_set_transform(c + Vector2(0, dy), 0, Vector2(1, 0.38))
		tela.draw_circle(Vector2.ZERO, 20, COR)
		tela.draw_arc(Vector2.ZERO, 20, 0, PI, 24, cor_da_borda, 4, true)
	tela.draw_set_transform(Vector2.ZERO)


static func _olho(tela: CanvasItem, c: Vector2, cor_da_pupila: Color) -> void:
	var palpebras := PackedVector2Array()
	for i in 13:
		palpebras.append(c + Vector2(-21 + 3.5 * i, -14 * sin(PI * i / 12)))
	for i in range(1, 12):
		palpebras.append(c + Vector2(21 - 3.5 * i, 14 * sin(PI * i / 12)))
	tela.draw_colored_polygon(palpebras, COR)
	tela.draw_circle(c, 8, cor_da_pupila)
	tela.draw_circle(c, 3.5, COR)


static func _cartao(tela: CanvasItem, c: Vector2, cor_da_tarja: Color) -> void:
	tela.draw_rect(Rect2(c - Vector2(21, 14), Vector2(42, 28)), COR)
	tela.draw_rect(Rect2(c - Vector2(21, 8), Vector2(42, 7)), cor_da_tarja)
	tela.draw_rect(Rect2(c + Vector2(-16, 5), Vector2(12, 4)), cor_da_tarja)


static func _volta(tela: CanvasItem, c: Vector2) -> void:
	tela.draw_arc(c, 13, -PI * 0.25, PI * 1.35, 28, COR, 5, true)
	tela.draw_colored_polygon(PackedVector2Array([c + Vector2(1, -19), c + Vector2(17, -17), c + Vector2(11, -3)]), COR)


## Chave elétrica aberta.
static func _chave(tela: CanvasItem, c: Vector2) -> void:
	tela.draw_line(c + Vector2(-22, 8), c + Vector2(-11, 8), COR, 4, true)
	tela.draw_line(c + Vector2(11, 8), c + Vector2(22, 8), COR, 4, true)
	tela.draw_line(c + Vector2(-11, 8), c + Vector2(9, -12), COR, 4, true)
	for dx: float in [-11, 11]:
		tela.draw_circle(c + Vector2(dx, 8), 5, COR)


static func _funil(tela: CanvasItem, c: Vector2) -> void:
	tela.draw_colored_polygon(PackedVector2Array([c + Vector2(-20, -16), c + Vector2(20, -16), c + Vector2(5, 2),
			c + Vector2(5, 17), c + Vector2(-5, 12), c + Vector2(-5, 2)]), COR)
