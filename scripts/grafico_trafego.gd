class_name GraficoTrafego
extends Control
## Mostra quantos pedidos por segundo chegam ao longo da fase, e quando algo vai falhar.

const PASSOS := 60 ## pontos de cada curva
const ALTURA_FAIXA := 14.0
const LINHA_DE_CIMA := 13.0 ## onde se apoiam os textos do alto

var fase: Fase
var agora := 0


func _draw() -> void:
	var base := size.y - 20
	var pontos := _curva(fase.taxa, base)
	var area := pontos.duplicate()
	area.append(Vector2(size.x, base))
	area.append(Vector2(0, base))
	draw_colored_polygon(area, Color(Estilo.LEITURA, 0.18))
	draw_polyline(pontos, Estilo.LEITURA, 2.5, true)
	if not fase.trafego_robos.is_empty():
		Figuras.tracejado(self, _curva(fase.robos, base), Estilo.ROBO, 2.5, 6.0)
	for periodo in fase.periodos_de_falha():
		_desenhar_falha(periodo, base)
	draw_line(Vector2(0, base), Vector2(size.x, base), Estilo.TINTA, 1.5)
	_escrever(tr("%d por segundo") % fase.taxa(0), base + 16, HORIZONTAL_ALIGNMENT_LEFT, Estilo.TINTA)
	_escrever(tr("pico: %d por segundo") % fase.pico(), LINHA_DE_CIMA, HORIZONTAL_ALIGNMENT_RIGHT, Estilo.TINTA)
	if not fase.trafego_robos.is_empty():
		_escrever(tr("tracejado: robôs"), LINHA_DE_CIMA, HORIZONTAL_ALIGNMENT_LEFT, Estilo.ROBO)
	if not fase.falhas.is_empty():
		_escrever(tr("faixa: algo falha"), base + 16, HORIZONTAL_ALIGNMENT_RIGHT, Estilo.ERRO)
	if agora > 0:
		var x := _x(minf(agora, fase.duracao))
		draw_line(Vector2(x, 16), Vector2(x, base), Estilo.DESTAQUE, 3)


func _x(ms: float) -> float:
	return size.x * ms / fase.duracao


## taxa: função que diz quantos pedidos por segundo chegam em um instante
func _curva(taxa: Callable, base: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in PASSOS + 1:
		var ms := fase.duracao * i / float(PASSOS)
		pontos.append(Vector2(_x(ms), base - taxa.call(ms) / fase.maior_taxa() * (base - 20)))
	return pontos


func _desenhar_falha(periodo: Vector2i, base: float) -> void:
	var inicio := _x(periodo.x)
	draw_rect(Rect2(inicio, base - ALTURA_FAIXA, _x(periodo.y) - inicio, ALTURA_FAIXA), Color(Estilo.ERRO, 0.75))


func _escrever(texto: String, y: float, lado: HorizontalAlignment, cor: Color) -> void:
	draw_string(Estilo.NORMAL, Vector2(0, y), texto, lado, size.x, Estilo.Tamanho.GRAFICO, cor)
