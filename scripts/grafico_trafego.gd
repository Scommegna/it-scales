class_name GraficoTrafego
extends Control
## Mostra quantos pedidos por segundo chegam ao longo da fase.

var agora := 0
var _fonte: Font = preload("res://fontes/Inter-Regular.otf")


func _draw() -> void:
	var base := size.y - 20
	var pontos := PackedVector2Array()
	for i in 61:
		var ms := Fase01.DURACAO * i / 60.0
		pontos.append(Vector2(size.x * i / 60.0, base - Fase01.taxa(ms) / 240.0 * (base - 20)))
	var area := pontos.duplicate()
	area.append(Vector2(size.x, base))
	area.append(Vector2(0, base))
	draw_colored_polygon(area, Color(Quadro.LEITURA, 0.18))
	draw_polyline(pontos, Quadro.LEITURA, 2.5, true)
	draw_line(Vector2(0, base), Vector2(size.x, base), Quadro.TINTA, 1.5)
	draw_string(_fonte, Vector2(0, base + 16), "60 por segundo", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Quadro.TINTA)
	draw_string(_fonte, Vector2(0, 13), "pico: 240 por segundo", HORIZONTAL_ALIGNMENT_RIGHT, size.x, 13, Quadro.TINTA)
	if agora > 0:
		var x := size.x * minf(1.0, float(agora) / Fase01.DURACAO)
		draw_line(Vector2(x, 16), Vector2(x, base), Quadro.DESTAQUE, 3)
