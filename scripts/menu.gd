class_name Menu
extends Tela
## Menu inicial: nome do jogo, jogar, sair e idioma, ao lado de um sistema em movimento.

signal jogar
signal sair

var _jogar: Button
var _sair: Button
var _idiomas: Array[Button] = []


func _ready() -> void:
	var margem := _criar_base()
	var arte := ArteMenu.new()
	margem.add_child(arte)

	var recuo := MarginContainer.new()
	recuo.add_theme_constant_override("margin_left", 100)
	recuo.size_flags_horizontal = SIZE_SHRINK_BEGIN
	margem.add_child(recuo)
	var c := _coluna(480, recuo)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	_titulo("It Scales!", Estilo.Tamanho.MARCA, c)
	_rotulo("Monte sistemas, ligue as peças e veja se eles aguentam o movimento.", Estilo.Tamanho.PAINEL, c)
	_espaco(c, 20)
	_jogar = _botao_destaque("Jogar", jogar.emit, c)
	_sair = _botao("Sair", sair.emit, c)
	for b: Button in [_jogar, _sair]:
		b.custom_minimum_size = Vector2(260, 56)
		b.size_flags_horizontal = SIZE_SHRINK_BEGIN
		b.add_theme_font_size_override("font_size", Estilo.Tamanho.ORIENTACAO)
	_espaco(c, 20)
	_rotulo("Um jogo sobre System Design, gratuito e de código aberto.", Estilo.Tamanho.TEXTO, c, Estilo.SUAVE)
	_espaco(c, 12)
	_montar_idiomas(_linha(c, 8))


func _montar_idiomas(linha: Node) -> void:
	var nomes := Idiomas.LISTA.map(func(i: Dictionary) -> String: return i.nome)
	var ao_escolher := func(i: int) -> void: Idiomas.escolher(Idiomas.LISTA[i].codigo)
	_idiomas = _opcoes(nomes, Idiomas.atual(), ao_escolher, linha)
	for b in _idiomas:
		# A borda mostra o idioma em uso sem depender só da cor.
		var apertado := b.get_theme_stylebox("pressed").duplicate() as StyleBoxFlat
		apertado.set_border_width_all(2)
		apertado.border_color = Estilo.TINTA
		b.add_theme_stylebox_override("pressed", apertado)


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.is_pressed() and not evento.is_echo() and evento.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		jogar.emit()
