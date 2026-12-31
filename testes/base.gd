class_name Teste
extends RefCounted
## Base dos testes. Cada função que começa com "teste_" roda sozinha.

## Nomes curtos para descrever desenhos: [C, S, B] é clientes, servidor e banco.
const C := Catalogo.CLIENTES
const L := Catalogo.BALANCEADOR
const S := Catalogo.SERVIDOR
const K := Catalogo.CACHE
const B := Catalogo.BANCO
const V := Catalogo.VIGIA
const P := Catalogo.PAGAMENTO
const R := Catalogo.REPETIDOR
const D := Catalogo.DISJUNTOR
const T := Catalogo.LIMITADOR
const COM_PAUSA := 1 ## ajuste do repetidor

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
## ajuste: a opção escolhida nas peças que têm ajuste
func criar_simulacao(fase: Fase, tipos: Array, saidas: Array, ajuste := 0) -> Simulacao:
	var desenho := {}
	for i in tipos.size():
		desenho[i] = {"tipo": tipos[i], "saidas": saidas[i], "ajuste": ajuste}
	return Simulacao.new(desenho, fase)


func simular_desenho(fase: Fase, tipos: Array, saidas: Array, ajuste := 0) -> Simulacao:
	var sim := criar_simulacao(fase, tipos, saidas, ajuste)
	igual(Explorador.defeitos_de(sim), [] as Array[String], "defeitos da simulação")
	return sim


func cumpre_metas(fase: Fase, tipos: Array, saidas: Array, ajuste := 0) -> bool:
	return fase.metas_perdidas(simular_desenho(fase, tipos, saidas, ajuste), Catalogo.custo(tipos)).is_empty()
