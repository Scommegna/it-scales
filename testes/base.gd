class_name Teste
extends RefCounted
## Base dos testes. Cada função que começa com "teste_" roda sozinha.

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
