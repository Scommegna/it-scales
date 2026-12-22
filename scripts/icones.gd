class_name Icones
extends RefCounted
## O ícone branco de cada componente.

const COR := Color.WHITE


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
