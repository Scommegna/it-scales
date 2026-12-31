class_name ArteMenu
extends Control
## Desenho do menu: pedidos passando por um sistema de figuras geométricas.

const RAIO := 52.0
const VOLTA := 4.0 ## segundos do primeiro ao último ponto

## Posição em fração do quadro.
const PONTOS := [
	{"figura": "circulo", "tipo": Catalogo.CLIENTES, "pos": Vector2(0.48, 0.5)},
	{"figura": "losango", "tipo": Catalogo.BALANCEADOR, "pos": Vector2(0.61, 0.5)},
	{"figura": "quadrado", "tipo": Catalogo.SERVIDOR, "pos": Vector2(0.76, 0.22)},
	{"figura": "quadrado", "tipo": Catalogo.SERVIDOR, "pos": Vector2(0.76, 0.5)},
	{"figura": "quadrado", "tipo": Catalogo.SERVIDOR, "pos": Vector2(0.76, 0.78)},
	{"figura": "hexagono", "tipo": Catalogo.BANCO, "pos": Vector2(0.91, 0.5)},
]
const CAMINHOS := [[0, 1, 2, 5], [0, 1, 3, 5], [0, 1, 4, 5]]

var _tempo := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_tempo += delta
	queue_redraw()


func _draw() -> void:
	Figuras.quadriculado(self)
	for caminho: Array in CAMINHOS:
		for i in range(1, caminho.size()):
			draw_line(_onde(caminho[i - 1]), _onde(caminho[i]), Estilo.fio, Estilo.LARGURA_FIO, true)
	for i in 9:
		var caminho: Array = CAMINHOS[i % 3]
		var k := fposmod(_tempo / VOLTA + i / 9.0, 1.0) * (caminho.size() - 1)
		var pos := _onde(caminho[int(k)]).lerp(_onde(caminho[int(k) + 1]), fmod(k, 1.0))
		if i % 4 == 3:
			draw_rect(Rect2(pos - Vector2(8, 8), Vector2(16, 16)), Estilo.ESCRITA)
		else:
			draw_circle(pos, 8.5, Estilo.LEITURA)
	for i in PONTOS.size():
		Figuras.desenhar(self, PONTOS[i].figura, _onde(i), RAIO, Catalogo.TIPOS[PONTOS[i].tipo].cor)


func _onde(i: int) -> Vector2:
	return PONTOS[i].pos * size
