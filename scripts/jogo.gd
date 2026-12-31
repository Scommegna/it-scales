extends Tela
## Tela da fase: painéis, paleta, controles da simulação e resultado.

signal voltou
signal avancou(arquivo: String) ## a pessoa quer jogar a fase seguinte

const MS_POR_SEGUNDO := 80.0 ## milissegundos simulados por segundo real, em 1×
const VELOCIDADES: Array[float] = [0.5, 1.0, 3.0]
const DURACAO_AVISO := 4.5 ## segundos
const TEXTO_RODAR := "Rodar simulação"
const TEXTO_DICA := "Pedir uma dica"
const SEM_VALOR := "–"

var arquivo: String = Capitulos.LISTA[0].fases[0] ## fase a abrir

var _fase: Fase
var _quadro: Quadro
var _grafico: GraficoTrafego
var _sim: Simulacao
var _rodando := false
var _velocidade := 1.0
var _sobra := 0.0
var _dica := 0
var _tentativas := 0

var _guia: Label
var _metas := {} ## Fase.Meta -> Label com o valor atual
var _ficha: VBoxContainer
var _aviso: Label
var _relogio_aviso: Timer
var _rodar: Button
var _voltar: Button
var _paleta: Array[Button] = []
var _editar: Array[Button] = []
var _resultado: Control
var _texto_dica: Label
var _botao_dica: Button


func _ready() -> void:
	_fase = Capitulos.abrir(arquivo)
	_montar_tela()
	_rodar.disabled = true # as peças só entram depois que o quadro sabe o seu tamanho
	await get_tree().process_frame
	await get_tree().process_frame
	while _quadro.size == Vector2.ZERO: # a pessoa já saiu da fase, e tela escondida não se arruma
		await get_tree().process_frame
	_rodar.disabled = false
	_quadro.restaurar(Progresso.montagem_da(arquivo))
	# Só daqui em diante, para guardar o que a pessoa fez e não a abertura da fase.
	_quadro.mudou.connect(_guardar)
	_quadro.moveu.connect(_guardar)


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


## Esc fecha o resultado; sem resultado aberto, volta aos capítulos.
func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento.is_pressed() or evento.is_echo() or evento.keycode != KEY_ESCAPE:
		return
	get_viewport().set_input_as_handled()
	if _resultado.visible:
		_resultado.hide()
	else:
		voltou.emit()


# --- simulação ---------------------------------------------------------------

func _alternar() -> void:
	if _rodando:
		_parar()
		_orientar()
		return
	_sim = Simulacao.new(_quadro.desenho(), _fase)
	_quadro.simulacao = _sim
	_rodando = true
	_sobra = 0.0
	_tentativas += 1
	_travar(true)
	_orientar()


func _parar() -> void:
	_rodando = false
	_travar(false)


func _travar(sim: bool) -> void:
	_quadro.travado = sim
	_rodar.text = "Parar" if sim else TEXTO_RODAR
	for b in _paleta + _editar:
		b.disabled = sim
	_mostrar_ficha(_quadro.selecionado)


func _terminar() -> void:
	_parar()
	var perdidas := _fase.metas_perdidas(_sim, _quadro.custo())
	_orientar()
	if perdidas.is_empty():
		Progresso.vencer(arquivo)
		_mostrar_vitoria()
	else:
		_mostrar_derrota(perdidas)


func _ao_mudar() -> void:
	_sim = null
	_quadro.simulacao = null
	_grafico.agora = 0
	_grafico.queue_redraw()
	_orientar()
	_atualizar_metas()


func _recomecar() -> void:
	_dica = 0
	_tentativas = 0
	_texto_dica.text = ""
	_botao_dica.text = TEXTO_DICA
	_quadro.recomecar()
	Progresso.esquecer_montagem(arquivo)


func _guardar() -> void:
	Progresso.guardar_montagem(arquivo, _quadro.montagem())


## O idioma só muda no menu, então a fase está escondida e sem resultado aberto.
func _retraduzir() -> void:
	super()
	_aviso.hide()
	_grafico.queue_redraw()
	_mostrar_ficha(_quadro.selecionado)
	_orientar()
	_atualizar_metas()


# --- montagem da tela --------------------------------------------------------

func _montar_tela() -> void:
	var colunas := _linha(_criar_base(), Estilo.MARGEM)
	_montar_missao(_coluna(300, colunas))
	var centro := _coluna(0, colunas)
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	_guia = _titulo("", Estilo.Tamanho.ORIENTACAO, centro)
	_montar_quadro(centro)
	_montar_barra(_linha(centro, 10))
	_montar_lateral(_coluna(280, colunas))

	_resultado = Control.new()
	_resultado.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.hide()
	add_child(_resultado)


## Esquerda: história, movimento previsto, metas e dicas.
func _montar_missao(pai: Node) -> void:
	_compor(_rotulo("", Estilo.Tamanho.TEXTO, pai, Estilo.SUAVE), func() -> String:
		return tr("Fase %s · %s") % [Capitulos.numero(arquivo), tr(Capitulos.capitulo_da(arquivo).nome)])
	_titulo(_fase.titulo, Estilo.Tamanho.TITULO, pai)
	_rotulo(_fase.historia, Estilo.Tamanho.CORPO, pai)
	_espaco(pai, 6)
	_titulo("Movimento previsto", Estilo.Tamanho.SECAO, pai)
	_grafico = GraficoTrafego.new()
	_grafico.fase = _fase
	_grafico.custom_minimum_size = Vector2(0, 110)
	pai.add_child(_grafico)
	_espaco(pai, 6)
	_titulo("Metas", Estilo.Tamanho.SECAO, pai)
	_criar_meta(Fase.Meta.ERROS, "Erros", "até %d%% dos pedidos", _fase.max_erros, pai)
	if _fase.tem_vitrine():
		_criar_meta(Fase.Meta.VITRINE, "Vitrine no ar", "pelo menos %d%% das leituras", _fase.min_vitrine, pai)
	_criar_meta(Fase.Meta.P95, "Tempo de resposta", "até %d ms para 95%% dos pedidos", _fase.max_p95, pai)
	_criar_meta(Fase.Meta.CUSTO, "Custo por mês", "até R$ %d", _fase.max_custo, pai)
	_folga(pai)
	_texto_dica = _rotulo("", Estilo.Tamanho.TEXTO, pai)
	_botao_dica = _botao(TEXTO_DICA, _pedir_dica, pai)


func _montar_quadro(pai: Node) -> void:
	var moldura := Control.new()
	moldura.size_flags_vertical = SIZE_EXPAND_FILL
	pai.add_child(moldura)
	_quadro = Quadro.new()
	_quadro.fase = _fase
	_quadro.set_anchors_preset(PRESET_FULL_RECT)
	moldura.add_child(_quadro)
	_quadro.selecionou.connect(_mostrar_ficha)
	_quadro.mudou.connect(_ao_mudar)
	_quadro.avisou.connect(_avisar)
	_montar_aviso(moldura)


func _montar_aviso(pai: Node) -> void:
	_aviso = _rotulo("", Estilo.Tamanho.CORPO, pai, Estilo.SOBRE_COR)
	_aviso.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.add_theme_stylebox_override("normal", _caixa(Estilo.TINTA, 0, Vector2(12, 6)))
	_aviso.mouse_filter = MOUSE_FILTER_IGNORE
	_aviso.hide()
	_relogio_aviso = Timer.new()
	_relogio_aviso.one_shot = true
	_relogio_aviso.wait_time = DURACAO_AVISO
	_relogio_aviso.process_mode = PROCESS_MODE_ALWAYS # o aviso também vence com a fase escondida
	_relogio_aviso.timeout.connect(_aviso.hide)
	pai.add_child(_relogio_aviso)


## Embaixo do quadro: componentes, velocidade e o botão de rodar.
func _montar_barra(barra: Node) -> void:
	# Com muitas peças, os botões descem para uma segunda linha.
	var pecas := HFlowContainer.new()
	pecas.size_flags_horizontal = SIZE_EXPAND_FILL
	pecas.add_theme_constant_override("h_separation", 10)
	pecas.add_theme_constant_override("v_separation", 10)
	barra.add_child(pecas)
	for tipo in _fase.paleta:
		_criar_botao_paleta(tipo, pecas)
	var textos := VELOCIDADES.map(func(v: float) -> String: return String.num(v).trim_suffix(".0") + "×")
	var velocidades := _opcoes(textos, VELOCIDADES.find(_velocidade), func(i: int) -> void: _velocidade = VELOCIDADES[i], barra)
	for i in velocidades.size():
		velocidades[i].tooltip_text = "Velocidade da simulação"
		velocidades[i].size_flags_vertical = SIZE_SHRINK_END
		_compor(velocidades[i], func() -> String: return Idiomas.decimal(textos[i]))
	_rodar = _botao_destaque(TEXTO_RODAR, _alternar, barra)
	_rodar.custom_minimum_size = Vector2(190, 52)
	_rodar.size_flags_vertical = SIZE_SHRINK_END


## Direita: explicação do componente e saída da fase.
func _montar_lateral(pai: Node) -> void:
	_ficha = _coluna(0, pai)
	_ficha.size_flags_vertical = SIZE_EXPAND_FILL
	_editar.append(_botao("Recomeçar a fase", _recomecar, pai))
	_voltar = _botao("Voltar aos capítulos", voltou.emit, pai)


## limite: frase com o lugar do valor, como "até %d ms"
func _criar_meta(meta: Fase.Meta, nome: String, limite: String, valor_limite: float, pai: Node) -> void:
	var linha := HBoxContainer.new()
	pai.add_child(linha)
	var textos := _coluna(0, linha, 0)
	textos.size_flags_horizontal = SIZE_EXPAND_FILL
	_rotulo(nome, Estilo.Tamanho.CORPO, textos)
	_compor(_rotulo("", Estilo.Tamanho.LEGENDA, textos, Estilo.SUAVE), func() -> String: return tr(limite) % valor_limite)
	var valor := _titulo(SEM_VALOR, Estilo.Tamanho.ORIENTACAO, linha)
	valor.autowrap_mode = TextServer.AUTOWRAP_OFF
	valor.size_flags_horizontal = SIZE_SHRINK_END
	_metas[meta] = valor


## Clique adiciona num lugar livre; arrastar até o quadro escolhe o lugar.
func _criar_botao_paleta(tipo: String, pai: Node) -> void:
	var dados: Dictionary = Catalogo.TIPOS[tipo]
	var b := _botao("", func() -> void: pass, pai)
	_compor(b, func() -> String: return "%s\n%s" % [Catalogo.nome(tipo), _dinheiro(dados.custo)])
	b.custom_minimum_size = Vector2(128, 52)
	_pintar_botao(b, Estilo.cor_de_botao(dados.cor))
	b.button_down.connect(func() -> void: _quadro.fantasma = tipo)
	b.button_up.connect(func() -> void: _quadro.fantasma = "")
	b.gui_input.connect(_soltar_da_paleta.bind(b, tipo))
	_paleta.append(b)


func _soltar_da_paleta(evento: InputEvent, b: Button, tipo: String) -> void:
	if _quadro.fantasma != tipo or not evento is InputEventMouseButton:
		return
	if evento.pressed or evento.button_index != MOUSE_BUTTON_LEFT:
		return
	var onde: Vector2 = b.get_global_transform() * evento.position
	if _quadro.get_global_rect().has_point(onde):
		_quadro.adicionar(tipo, onde - _quadro.global_position)
	elif b.get_global_rect().has_point(onde):
		_quadro.adicionar(tipo)


# --- ficha à direita ---------------------------------------------------------

func _mostrar_ficha(id: int) -> void:
	_esvaziar(_ficha)
	if _quadro.pecas.has(id):
		_explicar_peca(id)
	else:
		_explicar_jogo()


func _explicar_jogo() -> void:
	if _fase.apresenta != "":
		_apresentar(_fase.apresenta)
	_titulo("Como jogar", Estilo.Tamanho.PAINEL, _ficha)
	_rotulo("Para ligar, arraste da bolinha à direita de um componente até outro componente.", Estilo.Tamanho.TEXTO, _ficha)
	_rotulo("Para adicionar, clique em um componente embaixo do quadro ou arraste até o lugar certo.", Estilo.Tamanho.TEXTO, _ficha)
	_rotulo("Para apagar uma peça ou um fio, clique com o botão direito.", Estilo.Tamanho.TEXTO, _ficha)
	_rotulo("Clique em um componente para saber o que ele faz.", Estilo.Tamanho.TEXTO, _ficha)
	_espaco(_ficha, 6)
	_titulo("Pedidos", Estilo.Tamanho.SECAO, _ficha)
	_rotulo("● Leitura: só quer ver algo", Estilo.Tamanho.TEXTO, _ficha, Estilo.texto_leitura)
	if _fase.porcento_escritas > 0:
		_rotulo("■ Escrita: muda algo, como uma compra", Estilo.Tamanho.TEXTO, _ficha, Estilo.texto_escrita)
	if not _fase.trafego_robos.is_empty():
		_rotulo("▲ Robô: ocupa lugar e não conta nas metas", Estilo.Tamanho.TEXTO, _ficha, Estilo.ROBO)
	_rotulo("Cheio está indo, vazado está voltando com a resposta.", Estilo.Tamanho.TEXTO, _ficha)
	if _fase.usa_pagamento:
		_rotulo("Com um X vermelho, voltou sem dar certo.", Estilo.Tamanho.TEXTO, _ficha)


## Cartão do componente novo. A explicação completa aparece ao clicar na peça.
func _apresentar(tipo: String) -> void:
	var dados: Dictionary = Catalogo.TIPOS[tipo]
	_titulo(tr("Peça nova: %s") % Catalogo.nome(tipo), Estilo.Tamanho.PAINEL, _ficha, Estilo.cor_de_titulo(dados.cor))
	_rotulo(dados.simples, Estilo.Tamanho.TEXTO, _ficha)
	_espaco(_ficha, 4)


func _explicar_peca(id: int) -> void:
	var peca: Dictionary = _quadro.pecas[id]
	var dados: Dictionary = Catalogo.TIPOS[peca.tipo]
	_titulo(dados.nome, Estilo.Tamanho.COMPONENTE, _ficha, Estilo.cor_de_titulo(dados.cor))
	_rotulo(dados.simples, Estilo.Tamanho.CORPO, _ficha)
	if dados.custo > 0:
		_titulo(tr("Custa R$ %d por mês") % dados.custo, Estilo.Tamanho.CORPO, _ficha)
	if peca.has("ajuste"):
		_mostrar_ajuste(id)
	_espaco(_ficha, 4)
	_titulo("Para quem quer detalhes", Estilo.Tamanho.TEXTO, _ficha)
	if Catalogo.mostra_vagas(peca.tipo):
		_rotulo(tr("Atende %d pedidos ao mesmo tempo, %d ms cada um. Isso dá até %d por segundo. Até %d esperam na fila, e o resto vira erro.") % [
				dados.vagas, dados.tempo, Catalogo.capacidade(peca.tipo), dados.fila], Estilo.Tamanho.DETALHE, _ficha, Estilo.SUAVE)
	_rotulo(Catalogo.tecnico(peca.tipo), Estilo.Tamanho.DETALHE, _ficha, Estilo.SUAVE)
	if peca.tipo == Catalogo.CLIENTES:
		_rotulo(tr("Nesta fase, %d%% dos pedidos são leituras e %d%% são escritas.") % [
				100 - _fase.porcento_escritas, _fase.porcento_escritas], Estilo.Tamanho.DETALHE, _ficha, Estilo.SUAVE)
	if not peca.fixa and not _quadro.travado:
		_botao("Remover", _quadro.remover_selecao, _ficha)


## A opção que a pessoa pode mudar nesta peça.
func _mostrar_ajuste(id: int) -> void:
	var ajuste: Dictionary = Catalogo.TIPOS[_quadro.pecas[id].tipo].ajuste
	_titulo(ajuste.nome, Estilo.Tamanho.CORPO, _ficha)
	var escolher := func(opcao: int) -> void: _quadro.ajustar(id, opcao)
	for b in _opcoes(ajuste.opcoes, _quadro.pecas[id].ajuste, escolher, _linha(_ficha, 10)):
		b.disabled = _quadro.travado


# --- orientação, metas, dicas e avisos ---------------------------------------

func _orientar() -> void:
	_guia.text = _orientacao()


func _orientacao() -> String:
	if _rodando:
		return "Observe onde os pedidos se acumulam."
	if _sim == null or not _sim.terminou:
		return Orientacao.proximo_passo(_fase, _quadro.desenho(), _tentativas)
	var custo := _quadro.custo()
	if not _fase.metas_perdidas(_sim, custo).is_empty():
		return "Mude o desenho e rode de novo."
	if _fase.tem_desafio() and not _fase.venceu_desafio(custo):
		return "Fase concluída. Dá para continuar mexendo e baixar o custo."
	return "Fase concluída."


func _dinheiro(valor: int) -> String:
	return tr("R$ %d") % valor


func _atualizar_metas() -> void:
	var custo := _quadro.custo()
	_mostrar_meta(Fase.Meta.CUSTO, _dinheiro(custo), _fase.custo_ok(custo))
	if _sim == null:
		for meta: Fase.Meta in _metas:
			if meta != Fase.Meta.CUSTO:
				_mostrar_meta(meta, SEM_VALOR, true)
		return
	if _fase.tem_vitrine():
		_mostrar_meta(Fase.Meta.VITRINE, Idiomas.decimal("%.1f%%" % _sim.porcento_vitrine()), _fase.vitrine_ok(_sim))
	_mostrar_meta(Fase.Meta.ERROS, Idiomas.decimal("%.1f%%" % _sim.porcento_erros()), _fase.erros_ok(_sim))
	_mostrar_meta(Fase.Meta.P95, SEM_VALOR if _sim.concluidos == 0 else "%d ms" % _sim.p95(), _fase.p95_ok(_sim))


func _mostrar_meta(meta: Fase.Meta, texto: String, ok: bool) -> void:
	_metas[meta].text = texto
	_metas[meta].add_theme_color_override("font_color", Estilo.TINTA if ok else Estilo.ERRO)


func _pedir_dica() -> void:
	_texto_dica.text = _fase.dicas[_dica]
	_dica = (_dica + 1) % _fase.dicas.size()
	_botao_dica.text = "Rever as dicas" if _dica == 0 else "Mais uma dica"


func _avisar(texto: String) -> void:
	_aviso.text = texto
	_aviso.show()
	_relogio_aviso.start()


# --- resultado ---------------------------------------------------------------

func _mostrar_vitoria() -> void:
	var c := _abrir_resultado(_fase.vitoria, Estilo.BOM)
	_titulo("O que você usou", Estilo.Tamanho.ORIENTACAO, c)
	for texto in _fase.aprendizados:
		_rotulo(texto, Estilo.Tamanho.CORPO, c)
	if _fase.venceu_desafio(_quadro.custo()):
		_titulo(tr("Desafio extra vencido: você gastou só R$ %d.") % _quadro.custo(), Estilo.Tamanho.SECAO, c, Estilo.BOM)
	elif _fase.tem_desafio():
		_titulo(tr("Desafio extra: %s") % tr(_fase.desafio), Estilo.Tamanho.SECAO, c)
	var seguinte := Capitulos.proxima(arquivo)
	if seguinte != "":
		_botao_destaque(tr("Próxima fase: %s") % tr(Capitulos.abrir(seguinte).titulo), _avancar.bind(seguinte), c)
	_botao("Voltar ao quadro", _resultado.hide, c)


func _mostrar_derrota(perdidas: Array[Fase.Meta]) -> void:
	var c := _abrir_resultado("O sistema caiu" if _sim.interrompida else "Ainda não foi desta vez", Estilo.ERRO)
	_titulo("O que aconteceu", Estilo.Tamanho.ORIENTACAO, c)
	_rotulo(Orientacao.diagnostico(_sim, perdidas), Estilo.Tamanho.SECAO, c)
	_botao("Voltar e ajustar", _resultado.hide, c)


func _avancar(seguinte: String) -> void:
	_resultado.hide()
	avancou.emit(seguinte)


## Painel sobre a tela, com título e resumo. Devolve onde entra o resto do conteúdo.
func _abrir_resultado(titulo: String, cor: Color) -> VBoxContainer:
	_esvaziar(_resultado)
	var veu := ColorRect.new()
	veu.color = Estilo.veu
	veu.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.add_child(veu)
	var meio := CenterContainer.new()
	meio.set_anchors_preset(PRESET_FULL_RECT)
	_resultado.add_child(meio)
	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(620, 0)
	painel.add_theme_stylebox_override("panel", _caixa(Estilo.PAPEL, Estilo.RAIO_PAINEL, Vector2(32, 32)))
	meio.add_child(painel)
	var c := _coluna(0, painel, 14)
	_titulo(titulo, Estilo.Tamanho.TITULO, c, cor)
	_rotulo(_resumo(), Estilo.Tamanho.SECAO, c)
	_resultado.show()
	return c


func _resumo() -> String:
	var tempo := tr("nenhuma resposta chegou") if _sim.concluidos == 0 else tr("95%% das respostas em até %d ms") % _sim.p95()
	return tr("%d de %d pedidos falharam, %s, custo de R$ %d por mês.") % [_sim.erros, _sim.criados, tempo, _quadro.custo()]
