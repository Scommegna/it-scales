class_name TesteTela
extends Teste
## Base dos testes que abrem o jogo e usam o mouse como uma pessoa usaria.

const TELA := Vector2i(1600, 900)
const FINAL := "res://scripts/fases/fase_1_10.gd"

var arquivo := FINAL ## fase que o teste abre
var jogo: Control
var quadro: Quadro


func preparar() -> void:
	arvore.root.size = TELA
	criar_fase()
	await quadros(5)
	quadro = jogo._quadro


## Só cria a tela. As peças entram alguns quadros de animação depois.
func criar_fase() -> void:
	jogo = load("res://cenas/jogo.tscn").instantiate()
	jogo.arquivo = arquivo
	arvore.root.add_child(jogo)


func limpar() -> void:
	jogo.queue_free()
	await quadros()


func mover(pos: Vector2, apertado := false) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if apertado else 0
	arvore.root.push_input(e, true)
	await quadros(1)


func botao(pos: Vector2, apertar: bool, qual := MOUSE_BUTTON_LEFT) -> void:
	arvore.root.push_input(Eventos.clique(pos, apertar, qual), true)
	await quadros(1)


func clicar(pos: Vector2, qual := MOUSE_BUTTON_LEFT) -> void:
	await mover(pos)
	await botao(pos, true, qual)
	await botao(pos, false, qual)


func arrastar(de: Vector2, para: Vector2) -> void:
	await mover(de)
	await botao(de, true)
	await mover((de + para) / 2, true)
	await mover(para, true)
	await botao(para, false)


func tecla(codigo: Key) -> void:
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.pressed = apertada
		arvore.root.push_input(e, true)
		await quadros(1)


## Uma tecla que a pessoa não solta: o sistema repete o evento.
func segurar_tecla(codigo: Key, repeticoes := 3) -> void:
	for i in 1 + repeticoes:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.pressed = true
		e.echo = i > 0
		arvore.root.push_input(e, true)
		await quadros(1)


func na_tela(pos: Vector2) -> Vector2:
	return quadro.get_global_transform() * pos


func meio(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


func puxar_fio(de: int, para: int) -> void:
	await arrastar(na_tela(quadro.porta_saida(de)), na_tela(quadro.pecas[para].pos))


func montar(tipos: Array, fios: Array) -> void:
	for t: String in tipos:
		quadro.adicionar(t)
	for f: Array in fios:
		quadro.ligar(f[0], f[1])


## Usa o botão de rodar e acelera até o fim.
func simular() -> void:
	await clicar(meio(jogo._rodar))
	jogo._velocidade = 200.0
	for i in 3000:
		if not jogo._rodando:
			break
		await quadros(1)
	conferir(not jogo._rodando, "a simulação deveria ter terminado")
	await quadros()


func texto_resultado() -> String:
	return textos(jogo._resultado)


## O que se lê em rótulos e botões, no idioma em uso.
func textos(onde: Node) -> String:
	var partes: Array[String] = []
	for classe: String in ["Label", "Button"]:
		for c: Control in onde.find_children("*", classe, true, false):
			partes.append(c.atr(c.get("text")))
	return "\n".join(partes)
