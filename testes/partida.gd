class_name TestePartida
extends TesteTela
## Base dos testes end-to-end: abre o jogo pela cena inicial e joga só com mouse e teclado.
## Aqui nada chama as funções do jogo: tudo passa pelos mesmos cliques de quem joga.

var capitulo := 1 ## onde estão as fases que o teste joga
var principal: Control
var menu: Menu
var mapa: Mapa


## Abre o jogo pela cena inicial. Cada teste começa no menu.
func preparar() -> void:
	arvore.root.size = TELA
	principal = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	arvore.root.add_child(principal)
	await quadros(5)
	menu = principal.telas["menu"]


func limpar() -> void:
	principal.queue_free()
	await quadros()


## Fecha o jogo e abre de novo, no menu.
func reabrir() -> void:
	await limpar()
	await preparar()


func ir_aos_capitulos() -> void:
	await clicar(meio(menu._jogar))
	await quadros(3)
	mapa = principal.telas["capitulos"]


func no_capitulo(indice: int) -> Vector2:
	return mapa._quadro.get_global_transform() * mapa._quadro.onde(indice)


## numero: a posição da fase no capítulo do teste, contando do 1
func ir_a_fase(numero := 10) -> void:
	await ir_aos_capitulos()
	await clicar(no_capitulo(capitulo - 1))
	await clicar(meio(mapa._fases[numero - 1]))
	await quadros(5)
	pegar_fase(numero)


func pegar_fase(numero: int) -> void:
	jogo = principal.telas[fase(numero)]
	quadro = jogo._quadro


func fase(numero: int) -> String:
	return Capitulos.LISTA[capitulo - 1].fases[numero - 1]


func conferir_tela(nome: String) -> void:
	for outra: String in principal.telas:
		igual(principal.telas[outra].visible, outra == nome, "tela “%s” visível" % outra)


func da_paleta(indice: int, onde: Vector2) -> int:
	var antes := quadro.pecas.keys()
	await arrastar(meio(jogo._paleta[indice]), na_tela(onde * quadro.size))
	for id: int in quadro.pecas:
		if id not in antes:
			return id
	conferir(false, "a peça da paleta deveria aparecer no quadro")
	return 0


func levar(id: int, onde: Vector2) -> void:
	await arrastar(na_tela(quadro.pecas[id].pos), na_tela(onde * quadro.size))


func apagar_fio(de: int, para: int) -> void:
	var curva := quadro._curva(quadro.porta_saida(de), quadro.porta_entrada(para))
	await clicar(na_tela(curva[12]))
	await tecla(KEY_DELETE)
	conferir(para not in quadro.pecas[de].saidas, "o fio deveria sumir")


func fechar_resultado() -> void:
	await clicar(meio(jogo._resultado.find_children("*", "Button", true, false)[-1]))
	conferir(not jogo._resultado.visible, "o resultado deveria fechar")


func vencer(titulo: String) -> void:
	await simular()
	conferir(titulo in texto_resultado(), "deveria vencer com “%s”, veio:\n%s" % [titulo, texto_resultado()])


## Clica em "Próxima fase" no resultado e confere qual abriu.
func seguir(numero: int) -> void:
	for b: Button in jogo._resultado.find_children("*", "Button", true, false):
		if b.text.begins_with("Próxima fase"):
			await clicar(meio(b))
			await quadros(5)
			conferir_tela(fase(numero))
			pegar_fase(numero)
			return
	conferir(false, "deveria oferecer a próxima fase")


## Escolhe uma opção na explicação da peça, à direita.
func escolher_ajuste(id: int, opcao: String) -> void:
	await clicar(na_tela(quadro.pecas[id].pos))
	await quadros()
	for b: Button in jogo._ficha.find_children("*", "Button", true, false):
		if b.text == opcao:
			await clicar(meio(b))
			return
	conferir(false, "a explicação deveria oferecer “%s”" % opcao)


## Roda, confere a explicação da derrota e volta ao quadro.
func perder(explicacao: String, quando: String) -> void:
	await simular()
	conferir(explicacao in texto_resultado(), "%s: deveria explicar “%s”, veio:\n%s" % [quando, explicacao, texto_resultado()])
	await fechar_resultado()
