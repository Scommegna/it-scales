extends SceneTree
## Ferramenta de quem testa: abre o jogo inteiro e usa mouse e teclado ao acaso, com pressa.
## Falha se o Godot acusar um erro ou se o quadro ficar em um estado impossível.
## Uso: godot --headless --path . --script res://testes/macaco.gd -- [ações] [semente]

const TAMANHOS := [Vector2i(1600, 900), Vector2i(1280, 720), Vector2i(900, 1000), Vector2i(1900, 700)]
const TECLAS := [KEY_ESCAPE, KEY_ENTER, KEY_DELETE, KEY_BACKSPACE, KEY_RIGHT, KEY_LEFT, KEY_SPACE, KEY_TAB]

const PACIENCIA := 12 ## ações em que a tela pode estar se arrumando

var _sorteio := RandomNumberGenerator.new()
var _principal: Control
var _erros := ErrosDoGodot.new()
var _apertado := false
var _historico: Array[String] = []
var _fora_da_tela := 0 ## quadros seguidos com o botão de rodar fora da tela


func _initialize() -> void:
	OS.add_logger(_erros)
	SaveDeTeste.usar()
	var opcoes := OS.get_cmdline_user_args()
	var acoes := int(opcoes[0]) if opcoes.size() > 0 else 3000
	_sorteio.seed = int(opcoes[1]) if opcoes.size() > 1 else 1
	root.size = TAMANHOS[0]
	await _abrir()
	var problema := ""
	for i in acoes:
		await _agir()
		problema = _problema()
		if problema != "":
			print("PROBLEMA na ação %d: %s\nÚltimas ações: %s" % [i + 1, problema, ", ".join(_historico)])
			break
	SaveDeTeste.apagar()
	print("%d ações, semente %d, %s" % [acoes, _sorteio.seed, "sem problema" if problema == "" else "com problema"])
	quit(0 if problema == "" else 1)


## O botão Sair não pode encerrar o teste, então ele fica desligado.
func _abrir() -> void:
	_principal = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(_principal)
	await process_frame
	_principal.telas["menu"]._sair.disabled = true


func _agir() -> void:
	var dado := _sorteio.randf()
	if dado < 0.55:
		await _usar_mouse()
	elif dado < 0.62:
		_apertar_tecla(TECLAS[_sorteio.randi() % TECLAS.size()])
	elif dado < 0.64:
		for i in 3: # mudar a janela com a tela ainda se arrumando só acontece aqui
			await process_frame
		root.size = TAMANHOS[_sorteio.randi() % TAMANHOS.size()]
		await process_frame
		_anotar("janela %s" % root.size)
	elif dado < 0.645:
		_anotar("reabrir o jogo")
		_principal.free()
		_apertado = false
		await _abrir()
	else:
		await _clicar_em_botao()
	if _sorteio.randf() < 0.6: # às vezes, duas ações no mesmo quadro de animação
		await process_frame


## Aperta, solta ou move, quase sempre em cima de algo que reage.
func _usar_mouse() -> void:
	var pos := _alvo()
	_mover(pos)
	if _sorteio.randf() < 0.2:
		return
	var qual := MOUSE_BUTTON_RIGHT if _sorteio.randf() < 0.1 else MOUSE_BUTTON_LEFT
	if qual == MOUSE_BUTTON_LEFT:
		_apertado = not _apertado
	_clique(pos, _apertado or qual == MOUSE_BUTTON_RIGHT, qual)


func _clicar_em_botao() -> void:
	var visiveis := root.find_children("*", "Button", true, false).filter(
			func(b: Button) -> bool: return b.is_visible_in_tree() and not b.disabled)
	if visiveis.is_empty():
		return
	var b: Button = visiveis[_sorteio.randi() % visiveis.size()]
	_anotar("botão “%s”" % b.text.replace("\n", " "))
	var pos := b.get_global_rect().get_center()
	if _apertado: # o mouse é um só: antes de apertar o botão, solta o que segurava
		_apertado = false
		_clique(pos, false, MOUSE_BUTTON_LEFT)
	_mover(pos)
	_clique(pos, true, MOUSE_BUTTON_LEFT)
	if _sorteio.randf() < 0.5:
		await process_frame
	_clique(pos, false, MOUSE_BUTTON_LEFT)


func _alvo() -> Vector2:
	var quadro := _quadro_visivel()
	if quadro == null or quadro.pecas.is_empty() or _sorteio.randf() < 0.2:
		return Vector2(_sorteio.randf(), _sorteio.randf()) * root.get_visible_rect().size
	var id: int = quadro.pecas.keys()[_sorteio.randi() % quadro.pecas.size()]
	var pos: Vector2 = quadro.pecas[id].pos if _sorteio.randf() < 0.5 else quadro.porta_saida(id)
	return quadro.get_global_transform() * pos


func _quadro_visivel() -> Quadro:
	for nome: String in _principal.telas:
		if _principal.telas[nome].visible and _principal.telas[nome].get("_fase") != null:
			return _principal.telas[nome]._quadro
	return null


func _mover(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if _apertado else 0
	root.push_input(e, true)


func _clique(pos: Vector2, apertar: bool, qual: MouseButton) -> void:
	_anotar("%s %s em %s" % ["aperta" if apertar else "solta", "direito" if qual == MOUSE_BUTTON_RIGHT else "esquerdo", pos.round()])
	root.push_input(Eventos.clique(pos, apertar, qual), true)


func _apertar_tecla(codigo: Key) -> void:
	_anotar("tecla %s" % OS.get_keycode_string(codigo))
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.pressed = apertada
		root.push_input(e, true)


func _anotar(acao: String) -> void:
	_historico.append(acao)
	if _historico.size() > 12:
		_historico.pop_front()


func _problema() -> String:
	if not _erros.lista.is_empty():
		return _erros.lista[0]
	var visiveis: Array = _principal.telas.values().filter(func(t: Control) -> bool: return t.visible)
	if visiveis.size() != 1:
		return "%d telas visíveis" % visiveis.size()
	var quadro := _quadro_visivel()
	if quadro == null:
		return ""
	var botao: Button = visiveis[0]._rodar
	_fora_da_tela = 0 if root.get_visible_rect().encloses(botao.get_global_rect()) else _fora_da_tela + 1
	if _fora_da_tela > PACIENCIA:
		return "o botão “%s” saiu da tela" % botao.text
	for id: int in quadro.pecas:
		if not quadro.pecas[id].pos.is_finite():
			return "peça %d sem lugar" % id
		if not Rect2(Vector2.ZERO, quadro.size).has_point(quadro.pecas[id].pos):
			return "peça %d fora do quadro, em %s de %s" % [id, quadro.pecas[id].pos, quadro.size]
		for saida: int in quadro.pecas[id].saidas:
			if not quadro.pecas.has(saida):
				return "fio de %d para uma peça que não existe" % id
	return ""
