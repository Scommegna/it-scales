class_name Capitulos
extends RefCounted
## Os capítulos, na ordem. Um capítulo sem fases aparece como "em construção".

## figura: contorno em scripts/figuras.gd
## fases: arquivo de cada fase que já dá para jogar, na ordem
const LISTA := [
	{
		"nome": "Aguentar o movimento", "conceito": "Escalabilidade", "figura": "circulo",
		"simples": "A loja da Dona Lúcia ficou conhecida, e o movimento não para de crescer. Descubra o que trava primeiro quando chega gente demais.",
		"fases": [
			"res://scripts/fases/fase_1_1.gd",
			"res://scripts/fases/fase_1_2.gd",
			"res://scripts/fases/fase_1_3.gd",
			"res://scripts/fases/fase_1_4.gd",
			"res://scripts/fases/fase_1_5.gd",
			"res://scripts/fases/fase_1_6.gd",
			"res://scripts/fases/fase_1_7.gd",
			"res://scripts/fases/fase_1_8.gd",
			"res://scripts/fases/fase_1_9.gd",
			"res://scripts/fases/fase_1_10.gd",
		],
	},
	{
		"nome": "Continuar no ar", "conceito": "Tolerância a falhas", "figura": "hexagono",
		"simples": "Computadores quebram, e quase sempre na pior hora. A loja precisa seguir aberta mesmo assim.",
		"fases": [
			"res://scripts/fases/fase_2_1.gd",
			"res://scripts/fases/fase_2_2.gd",
			"res://scripts/fases/fase_2_3.gd",
			"res://scripts/fases/fase_2_4.gd",
			"res://scripts/fases/fase_2_5.gd",
			"res://scripts/fases/fase_2_6.gd",
			"res://scripts/fases/fase_2_7.gd",
			"res://scripts/fases/fase_2_8.gd",
			"res://scripts/fases/fase_2_9.gd",
		],
	},
	{
		"nome": "Deixar para depois", "conceito": "Processamento assíncrono", "figura": "paralelogramo",
		"simples": "Nem todo trabalho precisa terminar enquanto o cliente espera. O que dá para fazer mais tarde?",
		"fases": [],
	},
	{
		"nome": "Responder rápido", "conceito": "Latência", "figura": "triangulo",
		"simples": "A loja aguenta o movimento, mas cada página demora. Para onde vai esse tempo?",
		"fases": [],
	},
	{
		"nome": "Copiar os dados", "conceito": "Replicação", "figura": "copias",
		"simples": "Com um arquivo só, tudo para quando ele some. Com vários, alguém precisa manter todos iguais.",
		"fases": [],
	},
	{
		"nome": "Dividir os dados", "conceito": "Particionamento", "figura": "partes",
		"simples": "Os dados já não cabem em um lugar só. Como repartir sem perder nada de vista?",
		"fases": [],
	},
	{
		"nome": "Concordar", "conceito": "Consistência", "figura": "losango",
		"simples": "Duas pessoas compram a última unidade no mesmo instante. Quem fica com ela?",
		"fases": [],
	},
	{
		"nome": "Avisar todo mundo", "conceito": "Eventos", "figura": "octogono",
		"simples": "Uma venda interessa ao estoque, à entrega e ao relatório. Como contar a todos sem atrasar a compra?",
		"fases": [],
	},
	{
		"nome": "Escolher o que importa", "conceito": "Trade-offs", "figura": "estrela",
		"simples": "Rápido, seguro e barato, tudo ao mesmo tempo, não dá. Agora as escolhas são suas.",
		"fases": [],
	},
]


static func disponivel(indice: int) -> bool:
	return not LISTA[indice].fases.is_empty()


static func abrir(arquivo: String) -> Fase:
	return load(arquivo).new()


## Posição da fase na lista: x é o capítulo e y é a fase, contando do zero.
static func lugar(arquivo: String) -> Vector2i:
	for i in LISTA.size():
		var j: int = LISTA[i].fases.find(arquivo)
		if j != -1:
			return Vector2i(i, j)
	return Vector2i(-1, -1)


static func capitulo_da(arquivo: String) -> Dictionary:
	return LISTA[lugar(arquivo).x]


## "1.3" é a terceira fase do capítulo 1.
static func numero(arquivo: String) -> String:
	var l := lugar(arquivo)
	return "%d.%d" % [l.x + 1, l.y + 1]


## Fase seguinte do mesmo capítulo, ou "" depois da última.
static func proxima(arquivo: String) -> String:
	var l := lugar(arquivo)
	var fases: Array = LISTA[l.x].fases
	return fases[l.y + 1] if l.y + 1 < fases.size() else ""
