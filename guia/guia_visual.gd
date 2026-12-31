class_name GuiaVisual
extends Tela
## Página para quem desenvolve: mostra o visual do jogo com as cores, os tamanhos e as peças
## de verdade. Ela lê os valores do código, então o que for criado lá aparece aqui sozinho.
## Quem joga nunca chega nesta página, por isso os textos dela só existem em português.

const LARGURA_COLUNA := 764
const LADO_AMOSTRA := 44
const RAIO_FIGURA := 34.0
const PECAS_POR_LINHA := 5

var _quadro: Quadro


func _ready() -> void:
	var rolagem := ScrollContainer.new()
	_criar_base().add_child(rolagem)
	var colunas := _linha(rolagem, Estilo.MARGEM)
	var esquerda := _coluna(LARGURA_COLUNA, colunas)
	_montar_cores(esquerda)
	_montar_componentes(esquerda)
	_montar_pedidos(esquerda)
	_montar_botoes(esquerda)
	var direita := _coluna(LARGURA_COLUNA, colunas)
	_montar_textos(direita)
	_montar_figuras(direita)
	await get_tree().process_frame
	await get_tree().process_frame
	_quadro.recomecar()


## Nome -> cor, com as cores fixas e as calculadas a partir delas.
static func cores() -> Dictionary:
	var roteiro: GDScript = Estilo
	var achadas := {}
	var fixas := roteiro.get_script_constant_map()
	for nome: String in fixas:
		if fixas[nome] is Color:
			achadas[nome] = fixas[nome]
	for propriedade in roteiro.get_property_list():
		var valor: Variant = roteiro.get(propriedade.name)
		if valor is Color:
			achadas[propriedade.name] = valor
	return achadas


## Nome -> tamanho de texto, do maior para o menor.
static func tamanhos() -> Dictionary:
	var roteiro: GDScript = Estilo.Tamanho
	return roteiro.get_script_constant_map()


func _montar_cores(pai: Node) -> void:
	_titulo("Cores", Estilo.Tamanho.PAINEL, pai)
	var grade := GridContainer.new()
	grade.columns = 3
	pai.add_child(grade)
	var todas := cores()
	for nome: String in todas:
		var linha := _linha(grade, 10)
		linha.custom_minimum_size.x = LARGURA_COLUNA / 3.0 - 4
		var amostra := Panel.new()
		var caixa := _caixa(todas[nome], Estilo.RAIO_BOTAO, Vector2.ZERO)
		caixa.border_color = Estilo.trilho
		caixa.set_border_width_all(1)
		amostra.add_theme_stylebox_override("panel", caixa)
		amostra.custom_minimum_size = Vector2(LADO_AMOSTRA, LADO_AMOSTRA)
		linha.add_child(amostra)
		var textos := _coluna(180, linha, 0)
		_titulo(nome, Estilo.Tamanho.DETALHE, textos)
		_rotulo("#" + todas[nome].to_html(todas[nome].a < 1.0), Estilo.Tamanho.LEGENDA, textos, Estilo.SUAVE)


## Um quadro de verdade, com uma peça de cada tipo.
func _montar_componentes(pai: Node) -> void:
	_titulo("Componentes", Estilo.Tamanho.PAINEL, pai)
	var fase := Fase.new()
	var tipos := Catalogo.TIPOS.keys()
	var linhas := ceili(tipos.size() / float(PECAS_POR_LINHA))
	for i in tipos.size():
		var lugar := Vector2(i % PECAS_POR_LINHA + 0.5, floorf(i / float(PECAS_POR_LINHA)) + 0.5)
		fase.inicio.append({"tipo": tipos[i], "pos": lugar / Vector2(PECAS_POR_LINHA, linhas)})
	_quadro = Quadro.new()
	_quadro.fase = fase
	_quadro.travado = true
	_quadro.custom_minimum_size.y = 160 * linhas
	pai.add_child(_quadro)


func _montar_pedidos(pai: Node) -> void:
	_titulo("Pedidos", Estilo.Tamanho.PAINEL, pai)
	var linha := _linha(pai, Estilo.MARGEM)
	for caso: Array in [["Leitura indo", Figuras.Forma.LEITURA, true], ["Leitura voltando", Figuras.Forma.LEITURA, false],
			["Escrita indo", Figuras.Forma.ESCRITA, true], ["Escrita voltando", Figuras.Forma.ESCRITA, false],
			["Robô", Figuras.Forma.ROBO, true]]:
		var desenho := _desenho(Vector2(18, 24), linha)
		desenho.draw.connect(func() -> void: Figuras.pedido(desenho, desenho.size / 2, caso[1], caso[2]))
		_rotulo(caso[0], Estilo.Tamanho.TEXTO, linha).autowrap_mode = TextServer.AUTOWRAP_OFF
	var outros := _linha(pai, Estilo.MARGEM)
	var xis := _desenho(Vector2(18, 24), outros)
	xis.draw.connect(func() -> void:
		Figuras.pedido(xis, xis.size / 2, Figuras.Forma.ESCRITA, false)
		Figuras.xis(xis, xis.size / 2))
	_rotulo("Voltou sem dar certo", Estilo.Tamanho.TEXTO, outros).autowrap_mode = TextServer.AUTOWRAP_OFF
	var teste := _desenho(Vector2(18, 24), outros)
	teste.draw.connect(func() -> void: Figuras.teste(teste, teste.size / 2, true))
	_rotulo("Teste do vigia", Estilo.Tamanho.TEXTO, outros).autowrap_mode = TextServer.AUTOWRAP_OFF


func _montar_textos(pai: Node) -> void:
	_titulo("Textos", Estilo.Tamanho.PAINEL, pai)
	var lista := _coluna(0, pai, 2)
	var todos := tamanhos()
	for nome: String in todos:
		_rotulo("%s · %d" % [nome, todos[nome]], todos[nome], lista)


func _montar_botoes(pai: Node) -> void:
	_titulo("Botões", Estilo.Tamanho.PAINEL, pai)
	var linha := _linha(pai, 10)
	_botao("Comum", _nada, linha)
	_opcoes(["Opção", "Escolhida"], 1, func(_i: int) -> void: pass, linha)
	_botao("Desligado", _nada, linha).disabled = true
	_botao_destaque("Ação principal", _nada, linha)
	var pecas := HFlowContainer.new()
	pai.add_child(pecas)
	for tipo: String in Catalogo.TIPOS:
		_pintar_botao(_botao(Catalogo.nome(tipo), _nada, pecas), Estilo.cor_de_botao(Catalogo.TIPOS[tipo].cor))


func _montar_figuras(pai: Node) -> void:
	_titulo("Figuras dos capítulos", Estilo.Tamanho.PAINEL, pai)
	var desenho := _desenho(Vector2(LARGURA_COLUNA, 210), pai)
	desenho.draw.connect(func() -> void:
		Figuras.quadriculado(desenho)
		var passo := desenho.size.x / Capitulos.LISTA.size()
		for i in Capitulos.LISTA.size():
			var figura: String = Capitulos.LISTA[i].figura
			Figuras.desenhar(desenho, figura, Vector2(passo * (i + 0.5), 56), RAIO_FIGURA, Estilo.acao)
			Figuras.desenhar(desenho, figura, Vector2(passo * (i + 0.5), 154), RAIO_FIGURA, Estilo.SUAVE, false))


func _desenho(tamanho: Vector2, pai: Node) -> Control:
	var desenho := Control.new()
	desenho.custom_minimum_size = tamanho
	pai.add_child(desenho)
	return desenho


func _nada() -> void:
	pass
