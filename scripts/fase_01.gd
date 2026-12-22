class_name Fase01
extends RefCounted
## Dados da primeira fase. Uma fase nova pode começar como cópia deste arquivo.

const TITULO := "Dia de promoção"
const HISTORIA := "A loja da Dona Lúcia vai anunciar uma promoção, e o movimento vai quadruplicar em poucos instantes. Monte um sistema que não caia."

const MAX_ERROS := 1.0 ## % dos pedidos
const MAX_P95 := 300 ## ms
const MAX_CUSTO := 250 ## R$ por mês
const CUSTO_ESPECIALISTA := 190

const DURACAO := 2400 ## ms simulados
const PORCENTO_ESCRITAS := 45
const PRODUTOS := 24
const SEMENTE := 7

## [instante em ms, pedidos por segundo]
const TRAFEGO := [[0, 60], [500, 60], [1100, 240], [2100, 240], [2400, 120]]

const PALETA := [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.CACHE]

## Posição em fração do quadro.
const INICIO := [
	{"tipo": Catalogo.CLIENTES, "pos": Vector2(0.10, 0.45)},
	{"tipo": Catalogo.SERVIDOR, "pos": Vector2(0.48, 0.45)},
	{"tipo": Catalogo.BANCO, "pos": Vector2(0.90, 0.45)},
]

const DICAS := [
	"Rode a simulação e olhe os quadradinhos de cada componente. Quando todos ficam cheios, os pedidos se acumulam na fila. Onde a fila enche primeiro?",
	"Um servidor sozinho atende 100 pedidos por segundo, e o pico é de 240. Mais servidores ajudam, mas alguém precisa dividir os pedidos entre eles.",
	"Se os servidores já dão conta, olhe para o banco: ele atende 150 por segundo. Mais da metade dos pedidos só quer ver os mesmos produtos populares. Precisa mesmo perguntar ao banco toda vez?",
	"Um caminho que funciona: clientes, balanceador, três servidores, um cache para todos eles e, por fim, o banco.",
]


static func taxa(ms: float) -> float:
	for i in range(1, TRAFEGO.size()):
		if ms <= TRAFEGO[i][0]:
			var a: Array = TRAFEGO[i - 1]
			var b: Array = TRAFEGO[i]
			return lerpf(a[1], b[1], inverse_lerp(a[0], b[0], ms))
	return 0.0
