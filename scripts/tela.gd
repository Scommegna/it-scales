class_name Tela
extends Control
## Base das telas do jogo: tema e peças de interface que todas usam.

var _frases: Array[Callable] = [] ## reescrevem os textos montados com _compor()


## O Godot traduz sozinho o texto fixo de rótulos e botões. O resto é refeito aqui.
func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_retraduzir()


func _retraduzir() -> void:
	for frase in _frases:
		frase.call()


## Fundo creme e margem. Devolve onde o conteúdo da tela deve entrar.
func _criar_base() -> MarginContainer:
	theme = _criar_tema()
	var fundo := ColorRect.new()
	fundo.color = Estilo.FUNDO
	fundo.set_anchors_preset(PRESET_FULL_RECT)
	add_child(fundo)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(PRESET_FULL_RECT)
	for lado: String in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, Estilo.MARGEM)
	add_child(margem)
	return margem


func _coluna(largura: int, pai: Node, separacao := 12) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(largura, 0)
	c.add_theme_constant_override("separation", separacao)
	pai.add_child(c)
	return c


func _linha(pai: Node, separacao: int) -> HBoxContainer:
	var l := HBoxContainer.new()
	l.add_theme_constant_override("separation", separacao)
	pai.add_child(l)
	return l


func _espaco(pai: Node, altura: int) -> void:
	var e := Control.new()
	e.custom_minimum_size = Vector2(0, altura)
	pai.add_child(e)


## Ocupa o que sobra e empurra os próximos itens para a ponta.
func _folga(pai: Node) -> void:
	var f := Control.new()
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	f.size_flags_vertical = SIZE_EXPAND_FILL
	pai.add_child(f)


func _esvaziar(pai: Node) -> void:
	for filho in pai.get_children():
		pai.remove_child(filho)
		filho.queue_free()


func _rotulo(texto: String, tamanho: int, pai: Node, cor := Estilo.TINTA) -> Label:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


## Rótulo em negrito.
func _titulo(texto: String, tamanho: int, pai: Node, cor := Estilo.TINTA) -> Label:
	var l := _rotulo(texto, tamanho, pai, cor)
	l.add_theme_font_override("font", Estilo.NEGRITO)
	return l


## Para textos com número ou nome no meio, em rótulos e botões que duram tanto quanto a tela.
func _compor(alvo: Control, frase: Callable) -> void:
	var escrever := func() -> void: alvo.set("text", frase.call())
	escrever.call()
	_frases.append(escrever)


func _botao(texto: String, acao: Callable, pai: Node) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(acao)
	pai.add_child(b)
	return b


## Botão da ação principal da tela.
func _botao_destaque(texto: String, acao: Callable, pai: Node) -> Button:
	var b := _botao(texto, acao, pai)
	_pintar_botao(b, Estilo.acao)
	return b


## Botões em que só um fica apertado. A ação recebe a posição do escolhido.
func _opcoes(textos: Array, escolhida: int, acao: Callable, pai: Node) -> Array[Button]:
	var grupo := ButtonGroup.new()
	var botoes: Array[Button] = []
	for i in textos.size():
		var b := _botao(textos[i], acao.bind(i), pai)
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = i == escolhida
		botoes.append(b)
	return botoes


func _pintar_botao(b: Button, cor: Color) -> void:
	b.add_theme_stylebox_override("normal", _caixa_botao(cor))
	b.add_theme_stylebox_override("hover", _caixa_botao(Estilo.cor_sobre(cor)))
	b.add_theme_stylebox_override("pressed", _caixa_botao(Estilo.cor_apertada(cor)))
	for nome: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(nome, Estilo.SOBRE_COR)


func _caixa_botao(cor: Color) -> StyleBoxFlat:
	return _caixa(cor, Estilo.RAIO_BOTAO, Vector2(12, 6))


## margem: x para os lados, y para cima e para baixo
func _caixa(cor: Color, raio: int, margem: Vector2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.content_margin_left = margem.x
	s.content_margin_right = margem.x
	s.content_margin_top = margem.y
	s.content_margin_bottom = margem.y
	return s


func _criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font = Estilo.NORMAL
	t.default_font_size = Estilo.Tamanho.TEXTO
	t.set_stylebox("normal", "Button", _caixa_botao(Estilo.BOTAO))
	t.set_stylebox("hover", "Button", _caixa_botao(Estilo.BOTAO_SOBRE))
	t.set_stylebox("pressed", "Button", _caixa_botao(Estilo.BOTAO_APERTADO))
	t.set_stylebox("disabled", "Button", _caixa_botao(Estilo.BOTAO_DESLIGADO))
	for nome: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(nome, "Button", Estilo.TINTA)
	t.set_color("font_disabled_color", "Button", Estilo.TEXTO_DESLIGADO)
	return t
