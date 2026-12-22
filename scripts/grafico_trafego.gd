class_name GraficoTrafego
extends Control
## Mostra quantos pedidos por segundo chegam ao longo da fase.

var fase: Fase
var agora := 0


func _draw() -> void:
	var base := size.y - 20
	var pontos := PackedVector2Array()
	for i in 61:
		var ms := fase.duracao * i / 60.0
		pontos.append(Vector2(size.x * i / 60.0, base - fase.taxa(ms) / fase.pico() * (base - 20)))
	var area := pontos.duplicate()
	area.append(Vector2(size.x, base))
	area.append(Vector2(0, base))
	draw_colored_polygon(area, Color(Estilo.LEITURA, 0.18))
	draw_polyline(pontos, Estilo.LEITURA, 2.5, true)
	draw_line(Vector2(0, base), Vector2(size.x, base), Estilo.TINTA, 1.5)
	draw_string(Estilo.NORMAL, Vector2(0, base + 16), tr("%d por segundo") % fase.taxa(0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Estilo.TINTA)
	draw_string(Estilo.NORMAL, Vector2(0, 13), tr("pico: %d por segundo") % fase.pico(), HORIZONTAL_ALIGNMENT_RIGHT, size.x, 13, Estilo.TINTA)
	if agora > 0:
		var x := size.x * minf(1.0, float(agora) / fase.duracao)
		draw_line(Vector2(x, 16), Vector2(x, base), Estilo.DESTAQUE, 3)
