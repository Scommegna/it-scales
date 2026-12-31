extends TesteTela
## Traduções completas, escolha do idioma e textos que cabem nos três idiomas.

const TRADUZIDOS := ["en", "es"]
const SEM_TRADUCAO := ["It Scales!", "%d ms", "Button"] ## o nome do jogo, uma unidade e um tipo do Godot


func traducao(codigo: String) -> Translation:
	return load("res://traducoes/%s.po" % codigo)


func achar(padrao: String, texto: String) -> Array:
	return RegEx.create_from_string(padrao).search_all(texto).map(func(m: RegExMatch) -> String: return m.get_string(m.get_group_count()))


## Os textos entre aspas do código que a pessoa lê: começam com maiúscula, têm espaço ou
## acento, ou passam por tr().
func textos_do_codigo() -> Array[String]:
	var achados: Array[String] = []
	for pasta: String in ["res://scripts/", "res://scripts/fases/"]:
		for nome in DirAccess.get_files_at(pasta):
			if nome.ends_with(".gd"):
				var codigo := FileAccess.get_file_as_string(pasta + nome)
				codigo = RegEx.create_from_string("(?m)(^|\\s)##?\\s.*$").sub(codigo, "", true)
				codigo = RegEx.create_from_string("push_error\\(.*").sub(codigo, "", true) # só quem desenvolve lê
				for texto: String in achar("\"((?:[^\"\\\\\\n]|\\\\.)*)\"", codigo):
					if e_texto(texto, codigo) and texto not in achados:
						achados.append(texto)
	return achados


func e_texto(texto: String, codigo: String) -> bool:
	if texto in SEM_TRADUCAO or texto in Idiomas.LISTA.map(func(i: Dictionary) -> String: return i.nome):
		return false
	var letras := RegEx.create_from_string("%[\\d.]*[a-z%]|\\\\n").sub(texto, "", true)
	if achar("\\p{L}", letras).is_empty():
		return false
	return not achar("^\\p{Lu}| |[^\\x00-\\x7F]", texto).is_empty() \
			or "tr(\"%s\")" % texto in codigo or "traduzir(\"%s\")" % texto in codigo


func teste_todo_texto_do_jogo_tem_traducao() -> void:
	var textos_do_jogo := textos_do_codigo()
	conferir(textos_do_jogo.size() > 200 and "vazio" in textos_do_jogo, "a busca deveria achar os textos do código")
	for codigo: String in TRADUZIDOS:
		var t := traducao(codigo)
		for texto in textos_do_jogo:
			conferir(t.get_message(texto) != "", "%s: falta traduzir “%s”" % [codigo, texto])


func teste_nao_sobra_traducao_sem_uso() -> void:
	var textos_do_jogo := textos_do_codigo()
	for codigo: String in TRADUZIDOS:
		for texto in traducao(codigo).get_message_list():
			conferir(texto in textos_do_jogo, "%s: “%s” não está mais no código" % [codigo, texto])


func teste_traducoes_mantem_os_lugares_dos_valores() -> void:
	const LUGAR := "%[\\d.]*[sdf%]"
	for codigo: String in TRADUZIDOS:
		var t := traducao(codigo)
		for texto in t.get_message_list():
			igual(achar(LUGAR, t.get_message(texto)), achar(LUGAR, texto), "%s: valores de “%s”" % [codigo, texto])


func teste_idioma_do_sistema() -> void:
	for caso: Array in [["pt_BR", "pt"], ["pt_PT", "pt"], ["en_US", "en"], ["es", "es"], ["es_419", "es"], ["fr_FR", "en"]]:
		igual(Idiomas.mais_proximo(caso[0]), caso[1], "sistema em %s" % caso[0])


func teste_primeira_abertura_segue_o_sistema() -> void:
	DirAccess.remove_absolute(Idiomas.preferencias)
	TranslationServer.set_locale("es")
	Idiomas.iniciar()
	igual(Idiomas.LISTA[Idiomas.atual()].codigo, Idiomas.mais_proximo(OS.get_locale()), "idioma")


func teste_a_escolha_e_lembrada() -> void:
	Idiomas.escolher("es")
	TranslationServer.set_locale("pt")
	Idiomas.iniciar()
	igual(TranslationServer.get_locale(), "es", "idioma ao abrir de novo")


func teste_numeros_usam_o_separador_do_idioma() -> void:
	for caso: Array in [["pt", "0,5×"], ["en", "0.5×"], ["es", "0,5×"]]:
		Idiomas.escolher(caso[0])
		await quadros()
		var velocidades: Array = jogo._rodar.get_parent().find_children("*", "Button", false, false)
		conferir(velocidades.any(func(b: Button) -> bool: return b.text == caso[1]), "%s: deveria ter o botão %s" % caso)


func teste_mudar_o_idioma_atualiza_a_fase_aberta() -> void:
	montar([], [[0, 1], [1, 2]])
	await clicar(meio(jogo._botao_dica))
	quadro.selecionar(2)
	Idiomas.escolher("en")
	await quadros()
	var visiveis := textos(jogo)
	for esperado: String in ["Level 1.10 · Handle the traffic", "Sale day", "up to $250", "$100", "The path is complete",
			"Run the simulation and look at", "Costs $60 per month", "Database", "Load balancer\n$20", "Run simulation"]:
		conferir(esperado in visiveis, "deveria mostrar “%s”" % esperado)
	igual(quadro.pecas[0].saidas, [1], "fio puxado antes de mudar o idioma")


func teste_mudar_o_idioma_mantem_a_orientacao_do_resultado() -> void:
	montar([], [[0, 1], [1, 2]])
	await simular()
	jogo._resultado.hide()
	Idiomas.escolher("en")
	await quadros()
	conferir("Change the design and run it again." in textos(jogo), "frase depois da derrota")


func teste_diagnosticos_sao_traduzidos() -> void:
	Idiomas.escolher("en")
	await quadros()
	montar([], [[0, 1], [1, 2]])
	await simular()
	conferir("The server's queue filled up" in texto_resultado(), "explicação da derrota")
	conferir("requests failed" in texto_resultado(), "resumo")
	await tecla(KEY_ESCAPE)
	await puxar_fio(0, 2)
	conferir("anyone could tamper with the database" in textos(jogo._aviso.get_parent()), "aviso de ligação proibida")


## O texto desenhado no quadro é cortado quando passa da largura da peça.
func teste_textos_desenhados_cabem_na_peca() -> void:
	for idioma: Dictionary in Idiomas.LISTA:
		Idiomas.escolher(idioma.codigo)
		for tipo: String in Catalogo.TIPOS:
			var nome := Catalogo.nome(tipo)
			cabe(Estilo.NEGRITO, nome, Quadro.tamanho_nome(nome), Quadro.TAM.x - 2 * Quadro.RAIO_PORTA)
			conferir(Quadro.tamanho_nome(nome) >= 13, "“%s” ficaria pequeno demais" % nome)
			conferir(idioma.codigo != "pt" or Quadro.tamanho_nome(nome) == Quadro.TAMANHO_NOME, "“%s” não deveria encolher" % nome)
		for situacao: String in ["vazio", "sem pausa", "com pausa", "fora do ar", "muito lento", "funcionando", "testando", "aberto", "fechado"]:
			cabe(Estilo.NORMAL, Idiomas.traduzir(situacao), 14, Quadro.TAM.x)
		cabe(Estilo.NORMAL, Idiomas.traduzir("%d barrados") % 999, 14, Quadro.TAM.x)
		cabe(Estilo.NORMAL, Idiomas.traduzir("%d%% já anotado") % 100, 14, Quadro.TAM.x)
		cabe(Estilo.NORMAL, Idiomas.traduzir("fila: %d de %d") % [18, 18], 14, Quadro.TAM.x)
		for c: Dictionary in Capitulos.LISTA:
			cabe(Estilo.NEGRITO, Idiomas.traduzir(c.nome), 18, QuadroCapitulos.LARGURA_NOME)
			cabe(Estilo.NORMAL, Idiomas.traduzir(c.conceito), 15, QuadroCapitulos.LARGURA_NOME)


## Em cima ficam os robôs e o pico. Embaixo, a taxa do começo e o aviso de falha.
func teste_textos_do_grafico_nao_se_encostam() -> void:
	const FOLGA := 10.0
	var largura := func(texto: String) -> float:
		return Estilo.NORMAL.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Estilo.Tamanho.GRAFICO).x
	for idioma: Dictionary in Idiomas.LISTA:
		Idiomas.escolher(idioma.codigo)
		for par: Array in [["tracejado: robôs", "pico: %d por segundo"], ["%d por segundo", "faixa: algo falha"]]:
			var juntos := par.map(func(t: String) -> float: return largura.call(Idiomas.traduzir(t).replace("%d", "999")))
			conferir(juntos[0] + juntos[1] + FOLGA <= jogo._grafico.size.x, "%s: “%s” encosta em “%s”" % ([idioma.codigo] + par))


func cabe(fonte: Font, texto: String, tamanho: int, largura: float) -> void:
	conferir(fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x <= largura, "“%s” não cabe" % texto)


func teste_resultado_cabe_na_tela_em_todo_idioma() -> void:
	for idioma: Dictionary in Idiomas.LISTA:
		Idiomas.escolher(idioma.codigo)
		for arquivo_fase: String in Capitulos.LISTA[0].fases + Capitulos.LISTA[1].fases:
			await limpar()
			arquivo = arquivo_fase
			await preparar()
			jogo._sim = Simulacao.new(quadro.desenho(), jogo._fase)
			jogo._mostrar_vitoria()
			await quadros()
			for b: Button in jogo._resultado.find_children("*", "Button", true, false):
				conferir(Rect2(Vector2.ZERO, TELA).encloses(b.get_global_rect()),
						"%s, %s: “%s” fora da tela" % [idioma.codigo, arquivo_fase, b.text])
