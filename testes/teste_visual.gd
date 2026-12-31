extends TesteTela
## Protege a identidade visual descrita em GUIA-VISUAL.md.

const CONTRASTE_MINIMO := 4.5 ## recomendação WCAG AA para texto comum
## Peças do visual aprovado em que o texto branco fica abaixo do mínimo. Não inclua peças novas.
const PECAS_CLARAS := [Catalogo.SERVIDOR, Catalogo.CACHE, Catalogo.BANCO]
const DONOS_DAS_CORES := ["estilo.gd", "catalogo.gd"]


func abrir_guia() -> GuiaVisual:
	var guia: GuiaVisual = load("res://guia/guia_visual.tscn").instantiate()
	arvore.root.add_child(guia)
	await quadros(5)
	return guia


func contraste(a: Color, b: Color) -> float:
	var claridades := [a.srgb_to_linear().get_luminance(), b.srgb_to_linear().get_luminance()]
	return (claridades.max() + 0.05) / (claridades.min() + 0.05)


## Procura valores escritos direto nas telas, em vez de usar os nomes de Estilo.
func procurar_no_codigo(padrao: String, motivo: String) -> void:
	var busca := RegEx.create_from_string(padrao)
	for pasta: String in ["res://scripts/", "res://scripts/fases/", "res://guia/"]:
		for nome in DirAccess.get_files_at(pasta):
			if not nome.ends_with(".gd") or nome in DONOS_DAS_CORES:
				continue
			var linhas := FileAccess.get_file_as_string(pasta + nome).split("\n")
			for i in linhas.size():
				conferir(busca.search(linhas[i]) == null, "%s:%d %s: %s" % [nome, i + 1, motivo, linhas[i].strip_edges()])


func conferir_textos(tela: Node, nome: String) -> void:
	var tamanhos := GuiaVisual.tamanhos().values()
	for classe: String in ["Label", "Button"]:
		for c: Control in tela.find_children("*", classe, true, false):
			conferir(c.get_theme_font_size("font_size") in tamanhos, "%s: tamanho fora da escala em “%s”" % [nome, c.get("text")])
			conferir(c.get_theme_font("font") in [Estilo.NORMAL, Estilo.NEGRITO], "%s: outra fonte em “%s”" % [nome, c.get("text")])


func teste_cores_so_nascem_no_estilo_e_no_catalogo() -> void:
	procurar_no_codigo("Color\\(\\s*[\"\\d]|Color\\.[A-Zh]|Color8|\\.darkened|\\.lightened", "cor fora de Estilo")


func teste_tamanhos_de_texto_tem_nome() -> void:
	procurar_no_codigo("(rotulo|titulo|escrever|draw_string)\\(.*, \\d{2}, |font_size(\", | = )\\d", "tamanho fora de Estilo.Tamanho")
	procurar_no_codigo("res://fontes/", "fonte fora de Estilo")


func teste_textos_das_telas_seguem_a_escala() -> void:
	for tela: Tela in [Menu.new(), Mapa.new()]:
		arvore.root.add_child(tela)
		await quadros()
		conferir_textos(tela, tela.get_script().get_global_name())
		tela.queue_free()
	conferir_textos(jogo, "fase")
	for id: int in quadro.pecas:
		quadro.selecionar(id)
		conferir_textos(jogo, "ficha de " + quadro.pecas[id].tipo)
	jogo._sim = Simulacao.new(quadro.desenho(), jogo._fase)
	jogo._mostrar_vitoria()
	conferir_textos(jogo, "vitória")
	jogo._mostrar_derrota([Fase.Meta.ERROS] as Array[Fase.Meta])
	conferir_textos(jogo, "derrota")


func teste_textos_coloridos_sao_legiveis() -> void:
	var textos_no_fundo := {"TINTA": Estilo.TINTA, "SUAVE": Estilo.SUAVE, "BOM": Estilo.BOM, "ERRO": Estilo.ERRO,
			"ROBO": Estilo.ROBO, "texto_leitura": Estilo.texto_leitura, "texto_escrita": Estilo.texto_escrita}
	for nome: String in textos_no_fundo:
		for fundo: Color in [Estilo.FUNDO, Estilo.PAPEL]:
			conferir(contraste(textos_no_fundo[nome], fundo) >= CONTRASTE_MINIMO, "%s é difícil de ler" % nome)
	conferir(contraste(Estilo.SOBRE_COR, Estilo.acao) >= CONTRASTE_MINIMO, "botão principal é difícil de ler")
	conferir(contraste(Estilo.TINTA, Estilo.BOTAO) >= CONTRASTE_MINIMO, "botão comum é difícil de ler")


func teste_componentes_novos_tem_cor_propria_e_legivel() -> void:
	var usadas := []
	for tipo: String in Catalogo.TIPOS:
		var cor: Color = Catalogo.TIPOS[tipo].cor
		conferir(cor not in usadas, "%s repete a cor de outro componente" % tipo)
		usadas.append(cor)
		if tipo not in PECAS_CLARAS:
			conferir(contraste(Estilo.SOBRE_COR, cor) >= CONTRASTE_MINIMO, "o nome branco de %s é difícil de ler" % tipo)
			conferir(contraste(Estilo.cor_de_titulo(cor), Estilo.FUNDO) >= CONTRASTE_MINIMO, "o título de %s é difícil de ler" % tipo)


## Um componente sem ícone ou uma figura desconhecida dá erro ao desenhar, e o teste falha.
func teste_a_pagina_do_guia_mostra_tudo() -> void:
	var guia := await abrir_guia()
	igual(guia._quadro.pecas.size(), Catalogo.TIPOS.size(), "uma peça de cada tipo")
	var visiveis := textos(guia)
	var cores := GuiaVisual.cores()
	conferir("FUNDO" in cores and "acao" in cores, "deveria achar as cores fixas e as calculadas")
	for nome: String in cores.keys() + GuiaVisual.tamanhos().keys():
		conferir(nome in visiveis, "a página deveria mostrar %s" % nome)
	conferir_textos(guia, "guia")
	guia.queue_free()
	await quadros()


func teste_o_guia_explica_cada_cor_e_tamanho() -> void:
	var guia := FileAccess.get_file_as_string("res://GUIA-VISUAL.md")
	for nome: String in GuiaVisual.cores().keys() + GuiaVisual.tamanhos().keys():
		conferir("`%s`" % nome in guia, "GUIA-VISUAL.md não diz quando usar %s" % nome)
