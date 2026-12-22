extends Control
## Tela da fase: painéis, paleta, controles da simulação e resultado.

const MS_POR_SEGUNDO := 80.0 ## milissegundos simulados por segundo real, em 1×
const VELOCIDADES := [0.5, 1.0, 3.0]
const FUNDO := Color("f3efe4")
const SUAVE := Color("5b6675")
const BOM := Color("23745c")

var _quadro: Quadro
var _grafico: GraficoTrafego
var _sim: Simulacao
var _rodando := false
var _velocidade := 1.0
var _sobra := 0.0
var _dica := 0
var _tentativas := 0

var _guia: Label
var _metas := {}
var _ficha: VBoxContainer
var _aviso: Label
var _rodar: Button
var _paleta: Array[Button] = []
var _editar: Array[Button] = []
var _resultado: Control
var _texto_dica: Label
var _botao_dica: Button
var _negrito: Font = preload("res://fontes/Inter-Bold.otf")


func _ready() -> void:
	theme = _criar_tema()
	_montar_tela()
	await get_tree().process_frame
	await get_tree().process_frame
	_quadro.recomecar()


func _process(delta: float) -> void:
	if not _rodando:
		return
	_sobra += delta * MS_POR_SEGUNDO * _velocidade
	while _sobra >= 1.0 and not _sim.terminou:
		_sobra -= 1.0
		_sim.passo()
	for id in _sim.falhas_novas:
		_quadro.alertar(id)
	_sim.falhas_novas.clear()
	_grafico.agora = _sim.agora
	_grafico.queue_redraw()
	_atualizar_metas()
	if _sim.terminou:
		_terminar()


# --- simulação ---------------------------------------------------------------

func _alternar() -> void:
	if _rodando:
		_parar()
		_guia.text = _proximo_passo()
		return
	_sim = Simulacao.new(_quadro.desenho())
	_quadro.simulacao = _sim
	_rodando = true
	_sobra = 0.0
	_tentativas += 1
	_travar(true)
	_guia.text = "Observe onde os pedidos se acumulam."


func _parar() -> void:
	_rodando = false
	_travar(false)


func _travar(sim: bool) -> void:
	_quadro.travado = sim
	_rodar.text = "Parar" if sim else "Rodar simulação"
	for b in _paleta + _editar:
		b.disabled = sim
	_mostrar_ficha(_quadro.selecionado)


func _terminar() -> void:
	_parar()
	var falta := _metas_perdidas()
	if falta.is_empty():
		_guia.text = "Fase concluída. Dá para continuar mexendo e baixar o custo."
		_mostrar_vitoria()
	else:
		_guia.text = "Mude o desenho e rode de novo."
		_mostrar_derrota(falta)


func _metas_perdidas() -> Array[String]:
	var falta: Array[String] = []
	if _sim.porcento_erros() > Fase01.MAX_ERROS:
		falta.append("erros")
	if _sim.concluidos == 0 or _sim.p95() > Fase01.MAX_P95:
		falta.append("p95")
	if _quadro.custo() > Fase01.MAX_CUSTO:
		falta.append("custo")
	return falta


## Explica o que deu errado sem entregar a solução.
func _diagnostico(falta: Array[String]) -> String:
	if not _sim.sem_caminho.is_empty():
		var tipo: String = _sim.sem_caminho.keys()[0]
		return "Alguns pedidos chegaram em “%s” e não tinham para onde ir. Falta ligar um fio na saída desse componente." % Catalogo.TIPOS[tipo].nome
	var no := _sim.gargalo()
	if "erros" in falta and no != null:
		var cap := Catalogo.capacidade(no.tipo)
		match no.tipo:
			Catalogo.SERVIDOR:
				return "A fila do servidor encheu e os pedidos novos foram recusados. Cada servidor atende até %d pedidos por segundo. Quantos chegavam em cada um no pico?" % cap
			Catalogo.BANCO:
				return "Os servidores deram conta, mas todos perguntam ao mesmo banco, que atende até %d pedidos por segundo. O ponto mais lento mudou de lugar. Como fazer menos perguntas ao banco?" % cap
		return "A fila de “%s” encheu e os pedidos novos foram recusados." % Catalogo.TIPOS[no.tipo].nome
	if "p95" in falta:
		return "Os pedidos foram atendidos, mas demoraram demais esperando na fila. Procure o componente que passa mais tempo cheio."
	return "O sistema aguentou, mas passou do orçamento. Existe algum componente que quase não trabalha?"


# --- tela --------------------------------------------------------------------

func _montar_tela() -> void:
	var fundo := ColorRect.new()
	fundo.color = FUNDO
	fundo.set_anchors_preset(PRESET_FULL_RECT)
	add_child(fundo)

	var margem := MarginContainer.new()
	margem.set_anchors_preset(PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 20)
	add_child(margem)
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 20)
	margem.add_child(colunas)

	# Esquerda: missão e metas
	var esquerda := _coluna(300, colunas)
	_rotulo("Fase 1", 16, esquerda, SUAVE)
	_rotulo(Fase01.TITULO, 30, esquerda, Quadro.TINTA, true)
	_rotulo(Fase01.HISTORIA, 17, esquerda)
	_espaco(esquerda, 6)
	_rotulo("Movimento previsto", 18, esquerda, Quadro.TINTA, true)
	_grafico = GraficoTrafego.new()
	_grafico.custom_minimum_size = Vector2(0, 110)
	esquerda.add_child(_grafico)
	_espaco(esquerda, 6)
	_rotulo("Metas", 18, esquerda, Quadro.TINTA, true)
	_criar_meta("erros", "Erros", "até 1% dos pedidos", esquerda)
	_criar_meta("p95", "Tempo de resposta", "até %d ms para 95% dos pedidos".replace("95%", "95%%") % Fase01.MAX_P95, esquerda)
	_criar_meta("custo", "Custo por mês", "até R$ %d" % Fase01.MAX_CUSTO, esquerda)
	var folga := Control.new()
	folga.size_flags_vertical = SIZE_EXPAND_FILL
	esquerda.add_child(folga)
	_texto_dica = _rotulo("", 16, esquerda)
	_botao_dica = _botao("Pedir uma dica", _pedir_dica, esquerda)

	# Centro: guia, quadro, paleta
	var centro := _coluna(0, colunas)
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	_guia = _rotulo("", 20, centro, Quadro.TINTA, true)
	var moldura := Control.new()
	moldura.size_flags_vertical = SIZE_EXPAND_FILL
	centro.add_child(moldura)
	_quadro = Quadro.new()
	_quadro.set_anchors_preset(PRESET_FULL_RECT)
	moldura.add_child(_quadro)
	_quadro.selecionou.connect(_mostrar_ficha)
	_quadro.mudou.connect(_ao_mudar)
	_quadro.avisou.connect(_avisar)
	_aviso = _rotulo("", 17, moldura, Color.WHITE)
	_aviso.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.add_theme_stylebox_override("normal", _caixa(Quadro.TINTA, 0, 12))
	_aviso.mouse_filter = MOUSE_FILTER_IGNORE
	_aviso.hide()

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 10)
	centro.add_child(barra)
	for tipo: String in Fase01.PALETA:
		_botao_paleta(tipo, barra)
	var meio := Control.new()
	meio.size_flags_horizontal = SIZE_EXPAND_FILL
	barra.add_child(meio)
	var grupo := ButtonGroup.new()
	for v: float in VELOCIDADES:
		var b := _botao(("%s×" % v).replace(".0", "").replace(".", ","), func() -> void: _velocidade = v, barra)
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = v == 1.0
		b.tooltip_text = "Velocidade da simulação"
	_rodar = _botao("Rodar simulação", _alternar, barra)
	_rodar.custom_minimum_size = Vector2(190, 52)
	_pintar_botao(_rodar, Quadro.DESTAQUE.darkened(0.18))

	# Direita: ficha do componente
	var direita := _coluna(280, colunas)
	_ficha = VBoxContainer.new()
	_ficha.add_theme_constant_override("separation", 12)
	_ficha.size_flags_vertical = SIZE_EXPAND_FILL
	direita.add_child(_ficha)
	_editar.append(_botao("Recomeçar a fase", _recomecar, direita))

	_resultado = Control.new()
	_resultado.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.hide()
	add_child(_resultado)


func _mostrar_ficha(id: int) -> void:
	for f in _ficha.get_children():
		_ficha.remove_child(f)
		f.queue_free()
	if id == -1 or not _quadro.pecas.has(id):
		_rotulo("Como jogar", 22, _ficha, Quadro.TINTA, true)
		_rotulo("Para ligar, arraste da bolinha à direita de um componente até outro componente.", 16, _ficha)
		_rotulo("Para adicionar, clique em um componente embaixo do quadro ou arraste até o lugar certo.", 16, _ficha)
		_rotulo("Para apagar uma peça ou um fio, clique com o botão direito.", 16, _ficha)
		_rotulo("Clique em um componente para saber o que ele faz.", 16, _ficha)
		_espaco(_ficha, 6)
		_rotulo("Pedidos", 18, _ficha, Quadro.TINTA, true)
		_rotulo("● Leitura: só quer ver algo", 16, _ficha, Quadro.LEITURA.darkened(0.2))
		_rotulo("■ Escrita: muda algo, como uma compra", 16, _ficha, Quadro.ESCRITA.darkened(0.25))
		_rotulo("Cheio está indo, vazado está voltando com a resposta.", 16, _ficha)
		return
	var tipo: String = _quadro.pecas[id].tipo
	var d: Dictionary = Catalogo.TIPOS[tipo]
	_rotulo(d.nome, 24, _ficha, d.cor.darkened(0.25), true)
	_rotulo(d.simples, 17, _ficha)
	if d.custo > 0:
		_rotulo("Custa R$ %d por mês" % d.custo, 17, _ficha, Quadro.TINTA, true)
	_espaco(_ficha, 4)
	_rotulo("Para quem quer detalhes", 16, _ficha, Quadro.TINTA, true)
	if tipo in [Catalogo.SERVIDOR, Catalogo.BANCO]:
		_rotulo("Atende %d pedidos ao mesmo tempo, %d ms cada um. Isso dá até %d por segundo. Até %d esperam na fila, e o resto vira erro." % [
				d.vagas, d.tempo, Catalogo.capacidade(tipo), d.fila], 15, _ficha, SUAVE)
	_rotulo(d.tecnico, 15, _ficha, SUAVE)
	if not _quadro.pecas[id].fixa and not _quadro.travado:
		_botao("Remover", _quadro.remover_selecao, _ficha)


func _ao_mudar() -> void:
	_sim = null
	_quadro.simulacao = null
	_grafico.agora = 0
	_grafico.queue_redraw()
	_guia.text = _proximo_passo()
	_atualizar_metas()


## Frase de orientação acima do quadro. Só conduz os primeiros passos.
func _proximo_passo() -> String:
	var soltos := {}
	for p: Dictionary in _quadro.pecas.values():
		if p.saidas.is_empty():
			soltos[p.tipo] = true
	if soltos.has(Catalogo.CLIENTES):
		return "Arraste da bolinha laranja dos Clientes até o Servidor."
	if soltos.has(Catalogo.BALANCEADOR):
		return "Ligue o Balanceador a cada um dos servidores."
	if soltos.has(Catalogo.SERVIDOR):
		return "Há um servidor sem saída. Ele precisa chegar aos dados."
	if _tentativas == 0:
		return "O caminho está completo. Rode a simulação e veja se aguenta."
	return "Monte sua solução e rode a simulação."


func _atualizar_metas() -> void:
	_por_meta("custo", "R$ %d" % _quadro.custo(), _quadro.custo() <= Fase01.MAX_CUSTO)
	if _sim == null:
		_por_meta("erros", "–", true)
		_por_meta("p95", "–", true)
		return
	_por_meta("erros", ("%.1f%%" % _sim.porcento_erros()).replace(".", ","), _sim.porcento_erros() <= Fase01.MAX_ERROS)
	_por_meta("p95", "–" if _sim.concluidos == 0 else "%d ms" % _sim.p95(), _sim.p95() <= Fase01.MAX_P95)


func _criar_meta(chave: String, nome: String, limite: String, pai: Node) -> void:
	var linha := HBoxContainer.new()
	pai.add_child(linha)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 0)
	textos.size_flags_horizontal = SIZE_EXPAND_FILL
	linha.add_child(textos)
	_rotulo(nome, 17, textos)
	_rotulo(limite, 14, textos, SUAVE)
	var valor := _rotulo("–", 20, linha, Quadro.TINTA, true)
	valor.autowrap_mode = TextServer.AUTOWRAP_OFF
	valor.size_flags_horizontal = SIZE_SHRINK_END
	_metas[chave] = valor


func _por_meta(chave: String, texto: String, ok: bool) -> void:
	_metas[chave].text = texto
	_metas[chave].add_theme_color_override("font_color", Quadro.TINTA if ok else Quadro.ERRO)


func _pedir_dica() -> void:
	_texto_dica.text = Fase01.DICAS[_dica]
	_dica += 1
	if _dica >= Fase01.DICAS.size():
		_dica = 0
		_botao_dica.text = "Rever as dicas"
	else:
		_botao_dica.text = "Mais uma dica"


func _avisar(texto: String) -> void:
	_aviso.text = texto
	_aviso.show()
	await get_tree().create_timer(4.5).timeout
	if _aviso.text == texto:
		_aviso.hide()


func _recomecar() -> void:
	_dica = 0
	_tentativas = 0
	_texto_dica.text = ""
	_botao_dica.text = "Pedir uma dica"
	_quadro.recomecar()


# --- resultado ---------------------------------------------------------------

func _mostrar_vitoria() -> void:
	var c := _abrir_resultado("O sistema aguentou a promoção", BOM)
	_rotulo(_resumo(), 18, c)
	_rotulo("O que você usou", 20, c, Quadro.TINTA, true)
	_rotulo("Escala horizontal: em vez de uma máquina mais forte, várias iguais dividindo o trabalho.", 17, c)
	_rotulo("Balanceamento de carga: alguém reparte os pedidos para nenhuma máquina ficar sobrecarregada.", 17, c)
	_rotulo("Cache: guardar respostas repetidas alivia o ponto mais lento, que era o banco.", 17, c)
	if _quadro.custo() <= Fase01.CUSTO_ESPECIALISTA:
		_rotulo("Desafio extra vencido: você gastou só R$ %d." % _quadro.custo(), 18, c, BOM, true)
	else:
		_rotulo("Desafio extra: dá para passar gastando R$ %d. O que acontece se o cache ficar em outro lugar?" % Fase01.CUSTO_ESPECIALISTA, 18, c, Quadro.TINTA, true)
	_botao("Voltar ao quadro", _resultado.hide, c)


func _mostrar_derrota(falta: Array[String]) -> void:
	var titulo := "O sistema caiu" if _sim.interrompida else "Ainda não foi desta vez"
	var c := _abrir_resultado(titulo, Quadro.ERRO)
	_rotulo(_resumo(), 18, c)
	_rotulo("O que aconteceu", 20, c, Quadro.TINTA, true)
	_rotulo(_diagnostico(falta), 18, c)
	_botao("Voltar e ajustar", _resultado.hide, c)


func _resumo() -> String:
	var tempo := "nenhuma resposta chegou" if _sim.concluidos == 0 else "95%% das respostas em até %d ms" % _sim.p95()
	return "%d de %d pedidos falharam, %s, custo de R$ %d por mês." % [_sim.erros, _sim.criados, tempo, _quadro.custo()]


func _abrir_resultado(titulo: String, cor: Color) -> VBoxContainer:
	for f in _resultado.get_children():
		f.queue_free()
	var veu := ColorRect.new()
	veu.color = Color(Quadro.TINTA, 0.55)
	veu.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.add_child(veu)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.add_child(meio)
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(620, 0)
	painel.add_theme_stylebox_override("panel", _caixa(Quadro.PAPEL, 12, 32))
	meio.add_child(painel)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 14)
	painel.add_child(c)
	_rotulo(titulo, 30, c, cor, true)
	_resultado.show()
	return c


# --- peças de interface ------------------------------------------------------

func _coluna(largura: int, pai: Node) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(largura, 0)
	c.add_theme_constant_override("separation", 12)
	pai.add_child(c)
	return c


func _espaco(pai: Node, altura: int) -> void:
	var e := Control.new()
	e.custom_minimum_size = Vector2(0, altura)
	pai.add_child(e)


func _rotulo(texto: String, tamanho: int, pai: Node, cor := Quadro.TINTA, negrito := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	if negrito:
		l.add_theme_font_override("font", _negrito)
	pai.add_child(l)
	return l


func _botao(texto: String, acao: Callable, pai: Node) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(acao)
	pai.add_child(b)
	return b


func _pintar_botao(b: Button, cor: Color) -> void:
	b.add_theme_stylebox_override("normal", _caixa(cor, 8, 12))
	b.add_theme_stylebox_override("hover", _caixa(cor.lightened(0.12), 8, 12))
	b.add_theme_stylebox_override("pressed", _caixa(cor.darkened(0.15), 8, 12))
	for nome in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(nome, Color.WHITE)


## Clique adiciona num lugar livre; arrastar até o quadro escolhe o lugar.
func _botao_paleta(tipo: String, pai: Node) -> void:
	var d: Dictionary = Catalogo.TIPOS[tipo]
	var b := _botao("%s\nR$ %d" % [d.nome, d.custo], func() -> void: pass, pai)
	b.custom_minimum_size = Vector2(128, 52)
	_pintar_botao(b, d.cor.darkened(0.2))
	b.button_down.connect(func() -> void: _quadro.fantasma = tipo)
	b.button_up.connect(func() -> void: _quadro.fantasma = "")
	b.gui_input.connect(func(evento: InputEvent) -> void:
		if _quadro.fantasma != tipo or not evento is InputEventMouseButton:
			return
		if evento.pressed or evento.button_index != MOUSE_BUTTON_LEFT:
			return
		var onde: Vector2 = b.get_global_transform() * evento.position
		if _quadro.get_global_rect().has_point(onde):
			_quadro.adicionar(tipo, onde - _quadro.global_position)
		elif b.get_global_rect().has_point(onde):
			_quadro.adicionar(tipo))
	_paleta.append(b)


func _caixa(cor: Color, raio: int, margem: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(margem)
	if margem == 12:
		s.content_margin_top = 6
		s.content_margin_bottom = 6
	return s


func _criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font = preload("res://fontes/Inter-Regular.otf")
	t.default_font_size = 16
	t.set_stylebox("normal", "Button", _caixa(Color("e2dac6"), 8, 12))
	t.set_stylebox("hover", "Button", _caixa(Color("d6ccb3"), 8, 12))
	t.set_stylebox("pressed", "Button", _caixa(Color("bfb498"), 8, 12))
	t.set_stylebox("disabled", "Button", _caixa(Color("ebe5d6"), 8, 12))
	for nome in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(nome, "Button", Quadro.TINTA)
	t.set_color("font_disabled_color", "Button", Color("a39c8a"))
	return t
