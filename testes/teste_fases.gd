extends TesteTela
## O que vale para toda fase e o equilíbrio das fases 1.1 a 1.9.
## O equilíbrio do capítulo 2 está em teste_fases_capitulo_2.gd.


## As fases do capítulo 1, na ordem: a posição 0 é a fase 1.1.
func fases() -> Array:
	return Capitulos.LISTA[0].fases.map(Capitulos.abrir)


## O caminho de cada fase do jogo, na ordem em que são jogadas.
func todos_os_arquivos() -> Array:
	return Capitulos.LISTA.reduce(func(todos: Array, c: Dictionary) -> Array: return todos + c.fases, [])


func todas_as_fases() -> Array:
	return todos_os_arquivos().map(Capitulos.abrir)


func passa(numero: int, tipos: Array, saidas: Array) -> bool:
	return cumpre_metas(fases()[numero - 1], tipos, saidas)


func teste_toda_fase_esta_completa() -> void:
	for f: Fase in todas_as_fases():
		conferir(f.titulo != "" and f.historia != "" and f.vitoria != "", "textos de “%s”" % f.titulo)
		conferir(f.dicas.size() >= 2 and f.aprendizados.size() >= 2, "dicas e aprendizados de “%s”" % f.titulo)
		igual(f.trafego[-1][0], f.duracao, "o tráfego cobre “%s” inteira" % f.titulo)
		igual(f.custo_extra > 0, f.desafio != "", "desafio extra de “%s”" % f.titulo)


func teste_nenhuma_peca_aparece_antes_de_ser_apresentada() -> void:
	var conhecidas := [C]
	for f: Fase in todas_as_fases():
		if f.apresenta != "":
			conferir(f.apresenta not in conhecidas, "“%s” apresenta peça já vista" % f.titulo)
			conferir(f.apresenta in f.paleta, "“%s” deveria oferecer a peça nova" % f.titulo)
			conhecidas.append(f.apresenta)
		for tipo: String in f.paleta + f.inicio.map(func(p: Dictionary) -> String: return p.tipo):
			conferir(tipo in conhecidas, "“%s” usa %s cedo demais" % [f.titulo, tipo])


func teste_nenhuma_fase_ja_comeca_vencida() -> void:
	for f: Fase in todas_as_fases():
		var saidas := f.inicio.map(func(_p: Dictionary) -> Array: return [])
		for fio: Array in f.fios:
			saidas[fio[0]].append(fio[1])
		conferir(not cumpre_metas(f, f.inicio.map(func(p: Dictionary) -> String: return p.tipo), saidas),
				"“%s” não pode passar sem mudar nada" % f.titulo)


func teste_loja_no_ar() -> void:
	conferir(passa(1, [C, S], [[1], []]), "um servidor responde sem banco")


func teste_caderno_oficial() -> void:
	conferir(passa(2, [C, S, B], [[1], [2], []]), "servidor e banco")


func teste_fila_na_porta() -> void:
	conferir(passa(3, [C, L, S, S, B], [[1], [2, 3], [4], [4], []]), "balanceador e 2 servidores")
	conferir(not passa(3, [C, L, S, B], [[1], [2], [3], []]), "balanceador com 1 servidor")


func teste_conta_alta() -> void:
	conferir(passa(4, [C, L, S, S, B], [[1], [2, 3], [4], [4], []]), "2 servidores")
	conferir(not passa(4, [C, L, S, B], [[1], [2], [3], []]), "1 servidor")
	conferir(not passa(4, [C, S, B], [[1], [2], []]), "1 servidor sem balanceador")
	conferir(not passa(4, [C, L, S, S, S, B], [[1], [2, 3, 4], [5], [5], [5], []]), "3 servidores")


func teste_produto_da_moda() -> void:
	conferir(passa(6, [C, L, S, S, K, B], [[1], [2, 3], [4], [4], [5], []]), "cache no caminho do banco")
	conferir(passa(6, [C, L, S, S, K, B], [[1], [2, 3], [4, 5], [4, 5], [], []]), "cache ao lado")
	conferir(not passa(6, [C, L, S, S, S, B], [[1], [2, 3, 4], [5], [5], [5], []]), "mais servidores")


func teste_cache_na_frente_ou_atras() -> void:
	conferir(passa(8, [C, K, S, B], [[1], [2], [3], []]), "cache na frente")
	conferir(passa(8, [C, K, S, K, B], [[1], [2], [3], [4], []]), "dois caches")
	conferir(not passa(8, [C, S, K, B], [[1], [2], [3], []]), "cache atrás")
	conferir(not passa(8, [C, S, K, B], [[1], [2, 3], [], []]), "cache ao lado")
	conferir(not passa(8, [C, L, S, S, B], [[1], [2, 3], [4], [4], []]), "2 servidores sem cache")


func teste_dicas_da_fase_final_nao_entregam_a_solucao() -> void:
	var final: Fase = fases()[-1]
	igual(final.dicas.size(), 3, "dicas da fase final")
	for dica in final.dicas:
		conferir("caminho que funciona" not in dica, "a dica não pode listar a solução")


func teste_loja_remendada() -> void:
	conferir(not passa(5, [C, L, S, S, S, B], [[1], [2, 3], [5], [], [5], []]), "com o defeito")
	conferir(passa(5, [C, L, S, S, S, B], [[1], [2, 3], [5], [5], [5], []]), "só o fio do banco consertado")
	conferir(passa(5, [C, L, S, S, B], [[1], [2, 3], [4], [4], []]), "sem o servidor parado")
	conferir(not passa(5, [C, L, S, B], [[1], [2], [3], []]), "1 servidor")


func teste_cadernos_demais() -> void:
	conferir(passa(7, [C, L, S, S, S, K, B], [[1], [2, 3, 4], [5], [5], [5], [6], []]), "um cache no caminho")
	conferir(passa(7, [C, L, S, S, S, K, B], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], []]), "um cache ao lado")
	conferir(not passa(7, [C, L, S, S, S, B], [[1], [2, 3, 4], [5], [5], [5], []]), "nenhum cache")
	conferir(not passa(7, [C, L, S, S, K, K, B], [[1], [2, 3], [4], [5], [6], [6], []]), "2 servidores com 2 caches")
	conferir(not passa(7, [C, L, K, K, S, S, B], [[1], [2, 3], [4], [5], [6], [6], []]), "2 caches na frente de 2 servidores")
	conferir(not passa(7, [C, L, K, K, S, B], [[1], [2, 3], [4], [4], [5], []]), "2 caches na frente de 1 servidor")
	conferir(not passa(7, [C, L, K, K, K, S, B], [[1], [2, 3, 4], [5], [5], [5], [6], []]), "3 caches na frente de 1 servidor")


## A frase da derrota manda procurar a maior fila, e ela precisa estar no banco.
func teste_cadernos_demais_comeca_com_a_fila_no_banco() -> void:
	var fase: Fase = fases()[6]
	var tipos := fase.inicio.map(func(p: Dictionary) -> String: return p.tipo)
	var saidas := tipos.map(func(_t: String) -> Array: return [])
	for fio: Array in fase.fios:
		saidas[fio[0]].append(fio[1])
	var sim := criar_simulacao(fase, tipos, saidas)
	var maior_fila := {}
	while not sim.terminou:
		sim.passo()
		for no: Simulacao.No in sim.nos.values():
			maior_fila[no.tipo] = maxi(maior_fila.get(no.tipo, 0), no.fila.size())
	conferir("maior fila" in Orientacao.diagnostico(sim, fase.metas_perdidas(sim, 0)), "a derrota deveria falar da fila")
	igual(maior_fila.values().max(), maior_fila[B], "a maior fila fica no banco")
	conferir(maior_fila[S] < maior_fila[B], "a fila dos servidores é menor")


## Insistir não muda nada quando o pagamento só está lento, como diz a dica da 2.8.
func teste_repetidor_nao_adianta_na_lentidao() -> void:
	var erros := []
	for com_repetidor: bool in [false, true]:
		var fase := Capitulos.abrir(Capitulos.LISTA[1].fases[7])
		fase.max_erros = 100.0
		fase.falhas = fase.falhas.filter(func(f: Dictionary) -> bool: return f.tipo == Fase.Falha.LENTIDAO)
		var alvo := 7 if com_repetidor else 6
		var tipos := [C, L, S, S, S, B, P] + ([R] if com_repetidor else [])
		var saidas := [[1], [2, 3, 4], [5, alvo], [5, alvo], [5, alvo], [], []] + ([[6]] if com_repetidor else [])
		erros.append(simular_desenho(fase, tipos, saidas, COM_PAUSA).porcento_erros())
	conferir(erros[0] > 0.0, "a lentidão deveria derrubar pedidos")
	igual(erros[1], erros[0], "erros com o repetidor")


func teste_so_compras() -> void:
	conferir(passa(9, [C, L, S, S, B], [[1], [2, 3], [4], [4], []]), "2 servidores sem cache")
	conferir(not passa(9, [C, K, S, B], [[1], [2], [3], []]), "cache na frente")
	conferir(not passa(9, [C, K, L, S, S, B], [[1], [2], [3, 4], [5], [5], []]), "2 servidores com cache custam demais")


func teste_orientacao_propria_nao_entrega_o_defeito() -> void:
	await abrir(5)
	igual(jogo._guia.text, jogo._fase.orientacao, "frase ao abrir")
	await simular()
	quadro.ligar(1, 4)
	igual(jogo._guia.text, jogo._fase.orientacao, "frase depois de mexer")


## Troca a fase aberta pelo preparo dos testes de tela.
func abrir(numero: int) -> void:
	await abrir_arquivo(Capitulos.LISTA[0].fases[numero - 1])


func abrir_arquivo(caminho: String) -> void:
	await limpar()
	arquivo = caminho
	await preparar()


func teste_paineis_cabem_na_tela_em_portugues() -> void:
	await conferir_paineis("pt")


func teste_paineis_cabem_na_tela_em_ingles() -> void:
	await conferir_paineis("en")


func teste_paineis_cabem_na_tela_em_espanhol() -> void:
	await conferir_paineis("es")


func conferir_paineis(idioma: String) -> void:
	Idiomas.escolher(idioma)
	var area := Rect2(Vector2.ZERO, TELA)
	for caminho: String in todos_os_arquivos():
		await abrir_arquivo(caminho)
		var onde := "%s, fase %s" % [idioma, Capitulos.numero(caminho)]
		for i in jogo._fase.dicas.size():
			await clicar(meio(jogo._botao_dica))
			await quadros()
			for b: Button in [jogo._botao_dica, jogo._rodar, jogo._voltar] + jogo._paleta:
				conferir(area.encloses(b.get_global_rect()), "%s, dica %d: “%s” fora da tela" % [onde, i + 1, b.text])
		for id: int in quadro.pecas.keys():
			conferir(Rect2(Vector2.ZERO, quadro.size).encloses(Quadro.area(quadro.pecas[id].pos)),
					"%s: peça %d fora do quadro" % [onde, id])
		await conferir_fichas(area, onde)


## Abre a explicação de uma peça de cada tipo que a fase mostra ou oferece.
func conferir_fichas(area: Rect2, onde: String) -> void:
	for tipo: String in jogo._fase.paleta:
		quadro.adicionar(tipo)
	for id: int in quadro.pecas.keys():
		quadro.selecionar(id)
		await quadros()
		conferir(area.encloses(jogo._voltar.get_global_rect()), "%s: explicação longa demais em %s" % [onde, quadro.pecas[id].tipo])


func teste_pecas_iniciais_nao_se_sobrepoem() -> void:
	for caminho: String in todos_os_arquivos():
		await abrir_arquivo(caminho)
		for a: int in quadro.pecas:
			for b: int in quadro.pecas:
				if a < b:
					conferir(not Quadro.area(quadro.pecas[a].pos).intersects(Quadro.area(quadro.pecas[b].pos)),
							"fase %s: peças %d e %d" % [Capitulos.numero(caminho), a, b])


func teste_orientacao_avisa_da_peca_sem_pedidos() -> void:
	await abrir(3)
	conferir("Rode a simulação" in jogo._guia.text, "primeiro a pessoa vê o problema")
	await simular()
	quadro.adicionar(L)
	quadro.ligar(4, 1)
	conferir("Nenhum pedido está chegando" in jogo._guia.text, "deveria avisar, veio “%s”" % jogo._guia.text)


func teste_leituras_e_escritas_seguem_a_fase() -> void:
	await abrir(1)
	conferir("Escrita" not in textos(jogo._ficha), "a fase 1.1 só tem leituras")
	await abrir(8)
	await clicar(na_tela(quadro.pecas[0].pos))
	conferir("90% dos pedidos são leituras e 10%" in textos(jogo._ficha), "proporção da fase 1.8")
