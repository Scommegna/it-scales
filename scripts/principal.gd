extends Control
## Cena inicial: abre o menu e troca de tela.
## Cada tela é criada uma vez e só escondida, para a pessoa não perder o que montou.

const MENU := "menu"
const CAPITULOS := "capitulos"
const CENA_FASE := preload("res://cenas/jogo.tscn")

var telas := {} ## nome, ou arquivo da fase -> tela já aberta


func _ready() -> void:
	Idiomas.iniciar()
	mostrar(MENU)


func mostrar(nome: String) -> void:
	if not telas.has(nome):
		telas[nome] = _criar(nome)
		telas[nome].set_anchors_preset(PRESET_FULL_RECT)
		add_child(telas[nome])
	for outra: String in telas:
		telas[outra].visible = outra == nome
		telas[outra].process_mode = PROCESS_MODE_INHERIT if outra == nome else PROCESS_MODE_DISABLED


func _criar(nome: String) -> Control:
	if nome == MENU:
		var menu := Menu.new()
		menu.jogar.connect(mostrar.bind(CAPITULOS))
		menu.sair.connect(func() -> void: get_tree().quit())
		return menu
	if nome == CAPITULOS:
		var mapa := Mapa.new()
		mapa.abriu_fase.connect(mostrar)
		mapa.voltou.connect(mostrar.bind(MENU))
		return mapa
	var fase: Control = CENA_FASE.instantiate()
	fase.arquivo = nome
	fase.voltou.connect(mostrar.bind(CAPITULOS))
	fase.avancou.connect(mostrar)
	return fase
