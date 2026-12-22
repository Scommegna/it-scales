class_name Teste
extends RefCounted
## Base dos testes. Cada função que começa com "teste_" roda sozinha.

## Nomes curtos para descrever desenhos: [C, S, B] é clientes, servidor e banco.
const C := Catalogo.CLIENTES
const L := Catalogo.BALANCEADOR
const S := Catalogo.SERVIDOR
const K := Catalogo.CACHE
const B := Catalogo.BANCO

const LIMITE_MS := 20000 ## tempo simulado em que qualquer desenho já terminou

var arvore: SceneTree
var falhas: Array[String] = []


## Roda antes e depois de cada teste.
func preparar() -> void:
	pass


func limpar() -> void:
	pass


func conferir(ok: bool, descricao: String) -> void:
	if not ok:
		falhas.append(descricao)


func igual(recebido: Variant, esperado: Variant, descricao: String) -> void:
	conferir(recebido == esperado, "%s: esperava %s, veio %s" % [descricao, esperado, recebido])


func quadros(n := 2) -> void:
	for i in n:
		await arvore.process_frame


## saidas: para cada peça de "tipos", as posições das peças que recebem um fio dela.
func simular_desenho(fase: Fase, tipos: Array, saidas: Array) -> Simulacao:
	var desenho := {}
	for i in tipos.size():
		desenho[i] = {"tipo": tipos[i], "saidas": saidas[i]}
	var sim := Simulacao.new(desenho, fase)
	while not sim.terminou and sim.agora < LIMITE_MS:
		sim.passo()
	conferir(sim.terminou, "a simulação deveria terminar")
	igual(sim.concluidos + sim.erros + sim.pedidos.size(), sim.criados, "nenhum pedido pode sumir")
	return sim


func cumpre_metas(fase: Fase, tipos: Array, saidas: Array) -> bool:
	return fase.metas_perdidas(simular_desenho(fase, tipos, saidas), Catalogo.custo(tipos)).is_empty()
