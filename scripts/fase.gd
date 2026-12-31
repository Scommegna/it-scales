class_name Fase
extends RefCounted
## O que toda fase tem. Cada arquivo em scripts/fases/ estende esta classe e
## preenche os valores no _init().

enum Meta { ERROS, VITRINE, P95, CUSTO }

## QUEDA: desliga o servidor que mais trabalhou até ali.
## INSTABILIDADE: o pagamento falha e volta várias vezes.
## LENTIDAO: o pagamento responde, mas muito devagar.
enum Falha { QUEDA, INSTABILIDADE, LENTIDAO }

const MINIMO_DE_FALHAS := 45 ## abaixo disso, a simulação nunca termina antes da hora

var titulo := ""
var historia := ""
var apresenta := "" ## componente novo, explicado à direita quando a fase abre

## Frase fixa acima do quadro, para fases em que a orientação comum entregaria o defeito.
var orientacao := ""

var max_erros := 1.0 ## % dos pedidos
var min_vitrine := 0.0 ## % das leituras com resposta. Zero quer dizer que a fase não tem essa meta
var max_p95 := 300 ## ms
var max_custo := 0 ## R$ por mês

## Desafio extra, opcional: um custo menor e o texto que o propõe.
var custo_extra := 0
var desafio := ""

var duracao := 2400 ## ms simulados
var porcento_escritas := 0
var produtos := 24
var semente := 7
var trafego := [] ## [instante em ms, pedidos por segundo]
var trafego_robos := [] ## como "trafego". Os robôs não contam nas metas
var usa_banco := true ## falso quando o servidor responde sozinho
var usa_pagamento := false ## verdadeiro quando toda compra precisa ser cobrada
var falhas: Array[Dictionary] = [] ## { "tipo": Falha, "de": ms, "ate": ms }

var paleta: Array[String] = []
## Peças que já estão no quadro. "pos" é uma fração dele. Com "livre", dá para
## apagar. "ajuste" é a opção escolhida, nas peças que têm.
var inicio: Array[Dictionary] = []
var fios := [] ## [de, para], na ordem de "inicio"

var dicas: Array[String] = []
var vitoria := "" ## título do resultado
var aprendizados: Array[String] = []


func taxa(ms: float) -> float:
	return _taxa_de(trafego, ms)


func robos(ms: float) -> float:
	return _taxa_de(trafego_robos, ms)


## Posição em "falhas" da que está acontecendo, ou -1.
func falha_ativa(tipo: Falha, ms: int) -> int:
	for i in falhas.size():
		if falhas[i].tipo == tipo and ms >= falhas[i].de and ms < falhas[i].ate:
			return i
	return -1


## Com o dobro dos erros permitidos na fase inteira, o resultado já está decidido.
func limite_falhas() -> int:
	var previstos := 0.0
	for i in range(1, trafego.size()):
		previstos += (trafego[i][0] - trafego[i - 1][0]) / 1000.0 * (trafego[i][1] + trafego[i - 1][1]) / 2.0
	return maxi(MINIMO_DE_FALHAS, ceili(previstos * max_erros / 100.0 * 2))


func pico() -> int:
	return trafego.map(func(t: Array) -> int: return t[1]).max()


## A maior taxa do gráfico, contando os robôs.
func maior_taxa() -> int:
	return trafego_robos.reduce(func(maior: int, t: Array) -> int: return maxi(maior, t[1]), pico())


## Começo e fim de cada período em que algo falha, sem dizer o que é. Falhas que se
## encostam viram um período só.
func periodos_de_falha() -> Array[Vector2i]:
	var ordenadas := falhas.duplicate()
	ordenadas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.de < b.de)
	var periodos: Array[Vector2i] = []
	for falha: Dictionary in ordenadas:
		if not periodos.is_empty() and falha.de <= periodos[-1].y:
			periodos[-1].y = maxi(periodos[-1].y, falha.ate)
		else:
			periodos.append(Vector2i(falha.de, falha.ate))
	return periodos


func erros_ok(sim: Simulacao) -> bool:
	return sim.porcento_erros() <= max_erros


func tem_vitrine() -> bool:
	return min_vitrine > 0.0


func vitrine_ok(sim: Simulacao) -> bool:
	return sim.porcento_vitrine() >= min_vitrine


func p95_ok(sim: Simulacao) -> bool:
	return sim.p95() <= max_p95


func custo_ok(custo: int) -> bool:
	return custo <= max_custo


## As metas que uma simulação terminada não cumpriu. Vazio quer dizer vitória.
func metas_perdidas(sim: Simulacao, custo: int) -> Array[Meta]:
	var perdidas: Array[Meta] = []
	if not erros_ok(sim):
		perdidas.append(Meta.ERROS)
	if not vitrine_ok(sim):
		perdidas.append(Meta.VITRINE)
	if sim.concluidos == 0 or not p95_ok(sim):
		perdidas.append(Meta.P95)
	if not custo_ok(custo):
		perdidas.append(Meta.CUSTO)
	return perdidas


func tem_desafio() -> bool:
	return custo_extra > 0


func venceu_desafio(custo: int) -> bool:
	return tem_desafio() and custo <= custo_extra


static func _taxa_de(curva: Array, ms: float) -> float:
	for i in range(1, curva.size()):
		if ms <= curva[i][0]:
			var a: Array = curva[i - 1]
			var b: Array = curva[i]
			return lerpf(a[1], b[1], inverse_lerp(a[0], b[0], ms))
	return 0.0
