class_name Fase
extends RefCounted
## O que toda fase tem. Cada arquivo em scripts/fases/ estende esta classe e
## preenche os valores no _init().

enum Meta { ERROS, P95, CUSTO }

var titulo := ""
var historia := ""
var apresenta := "" ## componente novo, explicado à direita quando a fase abre

## Frase fixa acima do quadro, para fases em que a orientação comum entregaria o defeito.
var orientacao := ""

var max_erros := 1.0 ## % dos pedidos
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
var usa_banco := true ## falso quando o servidor responde sozinho

var paleta: Array[String] = []
## Peças que já estão no quadro. "pos" é uma fração dele. Com "livre", dá para apagar.
var inicio: Array[Dictionary] = []
var fios := [] ## [de, para], na ordem de "inicio"

var dicas: Array[String] = []
var vitoria := "" ## título do resultado
var aprendizados: Array[String] = []


func taxa(ms: float) -> float:
	for i in range(1, trafego.size()):
		if ms <= trafego[i][0]:
			var a: Array = trafego[i - 1]
			var b: Array = trafego[i]
			return lerpf(a[1], b[1], inverse_lerp(a[0], b[0], ms))
	return 0.0


func pico() -> int:
	return trafego.map(func(t: Array) -> int: return t[1]).max()


func erros_ok(sim: Simulacao) -> bool:
	return sim.porcento_erros() <= max_erros


func p95_ok(sim: Simulacao) -> bool:
	return sim.p95() <= max_p95


func custo_ok(custo: int) -> bool:
	return custo <= max_custo


## As metas que uma simulação terminada não cumpriu. Vazio quer dizer vitória.
func metas_perdidas(sim: Simulacao, custo: int) -> Array[Meta]:
	var perdidas: Array[Meta] = []
	if not erros_ok(sim):
		perdidas.append(Meta.ERROS)
	if sim.concluidos == 0 or not p95_ok(sim):
		perdidas.append(Meta.P95)
	if not custo_ok(custo):
		perdidas.append(Meta.CUSTO)
	return perdidas


func tem_desafio() -> bool:
	return custo_extra > 0


func venceu_desafio(custo: int) -> bool:
	return tem_desafio() and custo <= custo_extra
