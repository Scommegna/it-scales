class_name Mapa
extends Tela
## Navegação entre os capítulos: o diagrama e, à direita, o capítulo escolhido.

signal abriu_fase(arquivo: String)
signal voltou

const MARCA_VENCIDA := "  ✓"

var _quadro: QuadroCapitulos
var _ficha: VBoxContainer
var _voltar: Button
var _fases: Array[Button] = []


func _ready() -> void:
	var colunas := _linha(_criar_base(), Estilo.MARGEM)

	var centro := _coluna(0, colunas)
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	_titulo("Escolha um capítulo", Estilo.Tamanho.ORIENTACAO, centro)
	_quadro = QuadroCapitulos.new()
	_quadro.size_flags_vertical = SIZE_EXPAND_FILL
	centro.add_child(_quadro)

	var direita := _coluna(320, colunas)
	_ficha = _coluna(0, direita)
	_ficha.size_flags_vertical = SIZE_EXPAND_FILL
	_voltar = _botao("Voltar ao menu", voltou.emit, direita)

	_quadro.selecionou.connect(_mostrar_ficha)
	_quadro.abriu.connect(_abrir)
	_quadro.selecionar(0)
	visibility_changed.connect(_ao_aparecer)


## A pessoa pode voltar de uma fase que acabou de vencer.
func _ao_aparecer() -> void:
	if is_visible_in_tree():
		_mostrar_ficha(_quadro.selecionado)


func _retraduzir() -> void:
	super()
	_mostrar_ficha(_quadro.selecionado)


func _mostrar_ficha(indice: int) -> void:
	_fases.clear()
	_esvaziar(_ficha)
	var c: Dictionary = Capitulos.LISTA[indice]
	_rotulo(tr("Capítulo %d") % (indice + 1), Estilo.Tamanho.TEXTO, _ficha, Estilo.SUAVE)
	_titulo(c.nome, Estilo.Tamanho.CAPITULO, _ficha)
	_rotulo(c.simples, Estilo.Tamanho.CORPO, _ficha)
	_espaco(_ficha, 4)
	_titulo("Para quem quer detalhes", Estilo.Tamanho.TEXTO, _ficha)
	_rotulo(tr("Conceito: %s.") % tr(c.conceito).to_lower(), Estilo.Tamanho.DETALHE, _ficha, Estilo.SUAVE)
	_espaco(_ficha, 4)
	if not Capitulos.disponivel(indice):
		_titulo("Em construção", Estilo.Tamanho.SECAO, _ficha)
		_rotulo("Este capítulo ainda não tem fases para jogar.", Estilo.Tamanho.TEXTO, _ficha)
		return
	_titulo("Fases", Estilo.Tamanho.SECAO, _ficha)
	var lista := _coluna(0, _ficha, 7)
	for arquivo: String in c.fases:
		var nome := "%s  %s" % [Capitulos.numero(arquivo), tr(Capitulos.abrir(arquivo).titulo)]
		if Progresso.venceu(arquivo):
			nome += MARCA_VENCIDA
		var b := _botao_destaque(nome, abriu_fase.emit.bind(arquivo), lista)
		b.custom_minimum_size.y = 40
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_fases.append(b)


func _abrir(indice: int) -> void:
	if Capitulos.disponivel(indice):
		abriu_fase.emit(Capitulos.LISTA[indice].fases[0])


## Setas passam de um capítulo ao outro, Enter abre e Esc volta.
func _unhandled_key_input(evento: InputEvent) -> void:
	# Segurar Enter ou Esc não pode atravessar várias telas de uma vez.
	var repetida: bool = evento.is_echo() and evento.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]
	if not evento.is_pressed() or repetida:
		return
	match evento.keycode:
		KEY_RIGHT, KEY_DOWN:
			_quadro.selecionar(_quadro.selecionado + 1)
		KEY_LEFT, KEY_UP:
			_quadro.selecionar(_quadro.selecionado - 1)
		KEY_ENTER, KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_abrir(_quadro.selecionado)
		KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			voltou.emit()
