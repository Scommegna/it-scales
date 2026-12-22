extends TesteTela
## O que vale para toda fase e o equilíbrio das fases 1.1 a 1.9.


## As fases do capítulo 1, na ordem: a posição 0 é a fase 1.1.
func fases() -> Array:
	return Capitulos.LISTA[0].fases.map(Capitulos.abrir)


func passa(numero: int, tipos: Array, saidas: Array) -> bool:
	return cumpre_metas(fases()[numero - 1], tipos, saidas)


func teste_toda_fase_esta_completa() -> void:
	for f: Fase in fases():
		conferir(f.titulo != "" and f.historia != "" and f.vitoria != "", "textos de “%s”" % f.titulo)
		conferir(f.dicas.size() >= 2 and f.aprendizados.size() >= 2, "dicas e aprendizados de “%s”" % f.titulo)
		igual(f.trafego[-1][0], f.duracao, "o tráfego cobre “%s” inteira" % f.titulo)
		igual(f.custo_extra > 0, f.desafio != "", "desafio extra de “%s”" % f.titulo)


func teste_nenhuma_peca_aparece_antes_de_ser_apresentada() -> void:
	var conhecidas := [C]
	for f: Fase in fases():
		if f.apresenta != "":
			conferir(f.apresenta not in conhecidas, "“%s” apresenta peça já vista" % f.titulo)
			conferir(f.apresenta in f.paleta, "“%s” deveria oferecer a peça nova" % f.titulo)
			conhecidas.append(f.apresenta)
		for tipo: String in f.paleta + f.inicio.map(func(p: Dictionary) -> String: return p.tipo):
			conferir(tipo in conhecidas, "“%s” usa %s cedo demais" % [f.titulo, tipo])


func teste_nenhuma_fase_ja_comeca_vencida() -> void:
	for i in fases().size():
		var f: Fase = fases()[i]
		var saidas := f.inicio.map(func(_p: Dictionary) -> Array: return [])
		for fio: Array in f.fios:
			saidas[fio[0]].append(fio[1])
		conferir(not passa(i + 1, f.inicio.map(func(p: Dictionary) -> String: return p.tipo), saidas),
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
	await limpar()
	arquivo = Capitulos.LISTA[0].fases[numero - 1]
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
	for n in range(1, fases().size() + 1):
		await abrir(n)
		for i in jogo._fase.dicas.size():
			await clicar(meio(jogo._botao_dica))
			await quadros()
			for b: Button in [jogo._botao_dica, jogo._rodar, jogo._voltar]:
				conferir(area.encloses(b.get_global_rect()), "%s, fase 1.%d, dica %d: “%s” fora da tela" % [idioma, n, i + 1, b.text])
		for id: int in quadro.pecas.keys():
			quadro.selecionar(id)
			await quadros()
			conferir(area.encloses(jogo._voltar.get_global_rect()), "%s, fase 1.%d: explicação longa demais" % [idioma, n])
			conferir(Rect2(Vector2.ZERO, quadro.size).encloses(Quadro.area(quadro.pecas[id].pos)),
					"fase 1.%d: peça %d fora do quadro" % [n, id])


func teste_pecas_iniciais_nao_se_sobrepoem() -> void:
	for n in range(1, fases().size() + 1):
		await abrir(n)
		for a: int in quadro.pecas:
			for b: int in quadro.pecas:
				if a < b:
					conferir(not Quadro.area(quadro.pecas[a].pos).intersects(Quadro.area(quadro.pecas[b].pos)),
							"fase 1.%d: peças %d e %d" % [n, a, b])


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
