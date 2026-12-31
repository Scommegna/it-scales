extends TesteTela
## Partidas inteiras, da abertura do jogo ao resultado, só com mouse e teclado.
## Aqui nada chama as funções do jogo: tudo passa pelos mesmos cliques de quem joga.

var principal: Control
var menu: Menu
var mapa: Mapa


## Abre o jogo pela cena inicial. Cada teste começa no menu.
func preparar() -> void:
	arvore.root.size = TELA
	principal = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	arvore.root.add_child(principal)
	await quadros(5)
	menu = principal.telas["menu"]


func limpar() -> void:
	principal.queue_free()
	await quadros()


## Fecha o jogo e abre de novo, no menu.
func reabrir() -> void:
	await limpar()
	await preparar()


func ir_aos_capitulos() -> void:
	await clicar(meio(menu._jogar))
	await quadros(3)
	mapa = principal.telas["capitulos"]


func no_capitulo(indice: int) -> Vector2:
	return mapa._quadro.get_global_transform() * mapa._quadro.onde(indice)


## numero: 1 a 10. Sem número, abre a fase final.
func ir_a_fase(numero := 10) -> void:
	await ir_aos_capitulos()
	await clicar(no_capitulo(0))
	await clicar(meio(mapa._fases[numero - 1]))
	await quadros(5)
	pegar_fase(numero)


func pegar_fase(numero: int) -> void:
	jogo = principal.telas[fase(numero)]
	quadro = jogo._quadro


func fase(numero: int) -> String:
	return Capitulos.LISTA[0].fases[numero - 1]


func conferir_tela(nome: String) -> void:
	for outra: String in principal.telas:
		igual(principal.telas[outra].visible, outra == nome, "tela “%s” visível" % outra)


func da_paleta(indice: int, onde: Vector2) -> int:
	var antes := quadro.pecas.keys()
	await arrastar(meio(jogo._paleta[indice]), na_tela(onde * quadro.size))
	for id: int in quadro.pecas:
		if id not in antes:
			return id
	conferir(false, "a peça da paleta deveria aparecer no quadro")
	return 0


func levar(id: int, onde: Vector2) -> void:
	await arrastar(na_tela(quadro.pecas[id].pos), na_tela(onde * quadro.size))


func apagar_fio(de: int, para: int) -> void:
	var curva := quadro._curva(quadro.porta_saida(de), quadro.porta_entrada(para))
	await clicar(na_tela(curva[12]))
	await tecla(KEY_DELETE)
	conferir(para not in quadro.pecas[de].saidas, "o fio deveria sumir")


func fechar_resultado() -> void:
	await clicar(meio(jogo._resultado.find_children("*", "Button", true, false)[-1]))
	conferir(not jogo._resultado.visible, "o resultado deveria fechar")


func teste_o_jogo_abre_no_menu_com_o_nome() -> void:
	igual(ProjectSettings.get_setting("application/config/name"), "It Scales!", "nome da janela")
	conferir_tela("menu")
	conferir("It Scales!" in textos(menu), "o menu deveria mostrar o nome do jogo")


func teste_ir_e_voltar_com_o_mouse() -> void:
	await ir_a_fase()
	conferir_tela(fase(10))
	conferir("Dia de promoção" in textos(jogo), "deveria abrir a fase")
	await clicar(meio(jogo._voltar))
	conferir_tela("capitulos")
	await clicar(meio(mapa._voltar))
	conferir_tela("menu")


func teste_ir_e_voltar_com_o_teclado() -> void:
	await tecla(KEY_ENTER)
	await quadros(3)
	conferir_tela("capitulos")
	mapa = principal.telas["capitulos"]
	await tecla(KEY_RIGHT)
	igual(mapa._quadro.selecionado, 1, "capítulo depois da seta")
	await tecla(KEY_ENTER)
	conferir_tela("capitulos")
	await tecla(KEY_LEFT)
	await tecla(KEY_ENTER)
	await quadros(5)
	conferir_tela(fase(1))
	await tecla(KEY_ESCAPE)
	conferir_tela("capitulos")
	await tecla(KEY_ESCAPE)
	conferir_tela("menu")


func escolher_idioma(nome: String) -> void:
	for b in menu._idiomas:
		if b.text == nome:
			await clicar(meio(b))
			await quadros()
			conferir(b.button_pressed, "“%s” deveria ficar marcado" % nome)
			return
	conferir(false, "o menu deveria oferecer “%s”" % nome)


## Nenhum texto do código, que é português, pode aparecer igual na tela traduzida.
func conferir_sem_portugues(tela: Node, idioma: String) -> void:
	var traducao: Translation = load("res://traducoes/%s.po" % idioma)
	for linha in textos(tela).split("\n"):
		var traduzido := traducao.get_message(linha)
		conferir(traduzido == "" or traduzido == linha, "%s: “%s” continua em português" % [idioma, linha])


## Escolhe o idioma no menu e joga a primeira fase até vencer.
func jogar_em(nome: String, idioma: String, esperados: Dictionary) -> void:
	await escolher_idioma(nome)
	conferir(esperados.menu in textos(menu), "menu em %s" % nome)
	conferir_sem_portugues(menu, idioma)
	await ir_a_fase(1)
	conferir(esperados.mapa in textos(mapa), "capítulos em %s" % nome)
	conferir_sem_portugues(mapa, idioma)
	conferir(esperados.fase in textos(jogo), "fase em %s" % nome)
	await clicar(meio(jogo._paleta[0]))
	await puxar_fio(0, 1)
	conferir_sem_portugues(jogo, idioma)
	await vencer(esperados.vitoria)
	conferir_sem_portugues(jogo, idioma)


func teste_jogar_em_ingles() -> void:
	await jogar_em("English", "en", {"menu": "Play", "mapa": "Choose a chapter", "fase": "New piece: Server", "vitoria": "The store is online"})


func teste_jogar_em_espanhol() -> void:
	await jogar_em("Español", "es", {"menu": "Jugar", "mapa": "Elige un capítulo", "fase": "Pieza nueva: Servidor", "vitoria": "La tienda está en línea"})


func teste_mudar_o_idioma_no_meio_nao_perde_o_desenho() -> void:
	await ir_a_fase()
	await puxar_fio(0, 1)
	await clicar(meio(jogo._voltar))
	await clicar(meio(mapa._voltar))
	await escolher_idioma("English")
	await clicar(meio(menu._jogar))
	conferir("Handle the traffic" in textos(mapa), "os capítulos já abertos mudam de idioma")
	await clicar(meio(mapa._fases[9]))
	conferir("Sale day" in textos(jogo), "a fase já aberta muda de idioma")
	conferir_sem_portugues(jogo, "en")
	igual(quadro.pecas[0].saidas, [1], "fio puxado antes de mudar o idioma")


func teste_o_idioma_escolhido_e_lembrado() -> void:
	await escolher_idioma("Español")
	TranslationServer.set_locale("pt")
	await reabrir()
	conferir("Jugar" in textos(menu), "o jogo deveria reabrir em espanhol")
	conferir(menu._idiomas[2].button_pressed, "“Español” deveria continuar marcado")


func teste_passar_por_todos_os_capitulos() -> void:
	await ir_aos_capitulos()
	for i in Capitulos.LISTA.size():
		await clicar(no_capitulo(i))
		conferir(Capitulos.LISTA[i].nome in textos(mapa._ficha), "ficha do capítulo %d" % (i + 1))
		igual("ainda não tem fases" in textos(mapa._ficha), i > 0, "aviso do capítulo %d" % (i + 1))
		igual(mapa._fases.size(), 10 if i == 0 else 0, "fases do capítulo %d" % (i + 1))


func teste_sair_da_fase_nao_perde_o_desenho() -> void:
	await ir_a_fase()
	await puxar_fio(0, 1)
	await clicar(meio(jogo._voltar))
	await clicar(meio(mapa._fases[9]))
	conferir_tela(fase(10))
	igual(quadro.pecas[0].saidas, [1], "fio puxado antes de sair")


func teste_continuar_depois_de_fechar_o_jogo() -> void:
	await ir_a_fase(1)
	await clicar(meio(jogo._paleta[0]))
	await puxar_fio(0, 1)
	await levar(1, Vector2(0.7, 0.3))
	await vencer("A loja está no ar")
	await seguir(2)
	var banco := await da_paleta(0, Vector2(0.85, 0.45))
	await clicar(meio(jogo._voltar))
	igual(fases_marcadas(), [1], "fases vencidas ao voltar aos capítulos")

	await reabrir()
	await ir_a_fase(1)
	igual(fases_marcadas(), [1], "fases vencidas ao reabrir o jogo")
	igual(quadro.pecas[0].saidas, [1], "fio puxado antes de fechar")
	conferir((quadro.pecas[1].pos / quadro.size).distance_to(Vector2(0.7, 0.3)) < 0.01, "a peça deveria estar onde foi deixada")
	await vencer("A loja está no ar")
	await seguir(2)
	conferir(quadro.pecas.has(banco), "a fase que ficou pela metade também volta")
	await puxar_fio(1, banco)
	await vencer("As compras estão guardadas")


func teste_recomecar_vale_depois_de_fechar_o_jogo() -> void:
	await ir_a_fase(1)
	await clicar(meio(jogo._paleta[0]))
	await puxar_fio(0, 1)
	await vencer("A loja está no ar")
	await fechar_resultado()
	await clicar(meio(jogo._editar[0]))
	await reabrir()
	await ir_a_fase(1)
	igual(quadro.pecas.size(), 1, "peças da fase recomeçada")
	igual(fases_marcadas(), [1], "recomeçar não desfaz a vitória")


## Números das fases com a marca de vencida na tela de capítulos.
func fases_marcadas() -> Array:
	return range(1, mapa._fases.size() + 1).filter(func(n: int) -> bool: return "✓" in mapa._fases[n - 1].text)


func teste_esc_fecha_o_resultado_antes_de_sair_da_fase() -> void:
	await ir_a_fase()
	await puxar_fio(0, 1)
	await simular()
	conferir(jogo._resultado.visible, "deveria mostrar o resultado")
	await tecla(KEY_ESCAPE)
	conferir(not jogo._resultado.visible, "Esc deveria fechar o resultado")
	conferir_tela(fase(10))


func teste_sair_fecha_o_jogo() -> void:
	var opcoes := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://testes/apoio_sair.gd"]
	igual(OS.execute(OS.get_executable_path(), opcoes), 0, "código de saída depois de clicar em Sair")


func teste_o_jogo_abre_e_fecha_sem_erros() -> void:
	var opcoes := ["--path", ProjectSettings.globalize_path("res://"), "--quit-after", "30"]
	if DisplayServer.get_name() == "headless":
		opcoes.push_front("--headless")
	var saida: Array = []
	var codigo := OS.execute(OS.get_executable_path(), opcoes, saida, true)
	igual(codigo, 0, "código de saída")
	conferir("ERROR:" not in "".join(saida), "o jogo abriu com erros:\n%s" % "".join(saida))


func teste_perder_corrigir_e_vencer() -> void:
	await ir_a_fase()
	# Primeira tentativa: um servidor só
	await puxar_fio(0, 1)
	await puxar_fio(1, 2)
	await simular()
	conferir("A fila do servidor encheu" in texto_resultado(), "1ª tentativa: o servidor é o gargalo")
	await fechar_resultado()

	# Segunda: balanceador e três servidores, sem cache
	var s2 := await da_paleta(1, Vector2(0.5, 0.15))
	var s3 := await da_paleta(1, Vector2(0.5, 0.8))
	await levar(1, Vector2(0.5, 0.47))
	var bal := await da_paleta(0, Vector2(0.29, 0.25))
	await puxar_fio(0, bal)
	for s: int in [1, s2, s3]:
		await puxar_fio(bal, s)
	for s: int in [s2, s3]:
		await puxar_fio(s, 2)
	await simular()
	conferir("mesmo banco" in texto_resultado(), "2ª tentativa: o banco é o gargalo")
	await fechar_resultado()

	# Terceira: cache entre os servidores e o banco
	for s: int in [1, s2, s3]:
		await apagar_fio(s, 2)
	var cache := await da_paleta(2, Vector2(0.71, 0.45))
	await puxar_fio(cache, 2)
	for s: int in [1, s2, s3]:
		await puxar_fio(s, cache)
	await simular()
	conferir("aguentou a promoção" in texto_resultado(), "3ª tentativa: vitória")
	await fechar_resultado()

	# E começar de novo
	await clicar(meio(jogo._editar[0]))
	igual(quadro.pecas.size(), 3, "peças depois de recomeçar")


func teste_vencer_o_desafio_extra() -> void:
	await ir_a_fase()
	var cache := await da_paleta(2, Vector2(0.28, 0.15))
	var bal := await da_paleta(0, Vector2(0.28, 0.75))
	var s2 := await da_paleta(1, Vector2(0.6, 0.8))
	await puxar_fio(0, cache)
	await puxar_fio(cache, bal)
	for s: int in [1, s2]:
		await puxar_fio(bal, s)
		await puxar_fio(s, 2)
	await simular()
	conferir("Desafio extra vencido" in texto_resultado(), "deveria vencer o desafio extra")


func vencer(titulo: String) -> void:
	await simular()
	conferir(titulo in texto_resultado(), "deveria vencer com “%s”, veio:\n%s" % [titulo, texto_resultado()])


## Clica em "Próxima fase" no resultado e confere qual abriu.
func seguir(numero: int) -> void:
	for b: Button in jogo._resultado.find_children("*", "Button", true, false):
		if b.text.begins_with("Próxima fase"):
			await clicar(meio(b))
			await quadros(5)
			conferir_tela(fase(numero))
			pegar_fase(numero)
			return
	conferir(false, "deveria oferecer a próxima fase")


func teste_fase_1_1_loja_no_ar() -> void:
	await ir_a_fase(1)
	conferir("Peça nova: Servidor" in textos(jogo._ficha), "deveria apresentar o servidor")
	conferir("Coloque um Servidor" in jogo._guia.text, "deveria orientar o primeiro passo")
	await clicar(meio(jogo._paleta[0]))
	await puxar_fio(0, 1)
	await vencer("A loja está no ar")
	await seguir(2)


func teste_fase_1_2_o_caderno_oficial() -> void:
	await ir_a_fase(2)
	conferir("Peça nova: Banco" in textos(jogo._ficha), "deveria apresentar o banco")
	await simular()
	conferir("não tinham para onde ir" in texto_resultado(), "sem banco, deveria explicar")
	await fechar_resultado()
	var banco := await da_paleta(0, Vector2(0.85, 0.45))
	await puxar_fio(1, banco)
	await vencer("As compras estão guardadas")
	await seguir(3)


func teste_fase_1_3_fila_na_porta() -> void:
	await ir_a_fase(3)
	conferir("Peça nova: Balanceador" in textos(jogo._ficha), "deveria apresentar o balanceador")
	await simular()
	conferir("A fila do servidor encheu" in texto_resultado(), "um servidor sozinho não aguenta")
	await fechar_resultado()
	var bal := await da_paleta(0, Vector2(0.32, 0.45))
	await puxar_fio(0, bal)
	for s: int in [1, 2]:
		await puxar_fio(bal, s)
	await vencer("A fila andou")
	await seguir(4)


func teste_fase_1_4_conta_alta() -> void:
	await ir_a_fase(4)
	await simular()
	conferir("passou do orçamento" in texto_resultado(), "quatro servidores custam demais")
	await fechar_resultado()
	for s: int in [2, 3, 4]:
		await clicar(na_tela(quadro.pecas[s].pos), MOUSE_BUTTON_RIGHT)
	await simular()
	conferir("A fila do servidor encheu" in texto_resultado(), "um servidor não aguenta o pico")
	await fechar_resultado()
	var s2 := await da_paleta(1, Vector2(0.6, 0.3))
	await puxar_fio(1, s2)
	await puxar_fio(s2, 6)
	await vencer("A conta baixou")
	await seguir(5)


func teste_fase_1_6_produto_da_moda() -> void:
	await ir_a_fase(6)
	conferir("Peça nova: Cache" in textos(jogo._ficha), "deveria apresentar o cache")
	await simular()
	conferir("mesmo banco" in texto_resultado(), "o banco é o gargalo")
	await fechar_resultado()
	for s: int in [2, 3]:
		await apagar_fio(s, 4)
	var cache := await da_paleta(1, Vector2(0.7, 0.45))
	for s: int in [2, 3]:
		await puxar_fio(s, cache)
	await puxar_fio(cache, 4)
	await vencer("O banco respirou")
	await seguir(7)


func teste_fase_1_8_cache_na_frente_ou_atras() -> void:
	await ir_a_fase(8)
	conferir("Peça nova" not in textos(jogo._ficha), "não há peça nova nesta fase")
	var cache := await da_paleta(2, Vector2(0.7, 0.2))
	await puxar_fio(0, 1)
	await puxar_fio(1, cache)
	await puxar_fio(cache, 2)
	await simular()
	conferir("A fila do servidor encheu" in texto_resultado(), "atrás, o cache não poupa o servidor")
	await fechar_resultado()
	await clicar(na_tela(quadro.pecas[cache].pos), MOUSE_BUTTON_RIGHT)
	cache = await da_paleta(2, Vector2(0.3, 0.2))
	await puxar_fio(0, cache)
	await puxar_fio(cache, 1)
	await puxar_fio(1, 2)
	await vencer("Um servidor deu conta de tudo")
	conferir("Desafio extra vencido" in texto_resultado(), "R$ 130 vence o desafio extra")
	await seguir(9)


func teste_fase_1_5_loja_remendada() -> void:
	await ir_a_fase(5)
	await simular()
	conferir("não tinham para onde ir" in texto_resultado(), "deveria explicar os pedidos perdidos")
	await fechar_resultado()
	await puxar_fio(3, 5)
	await vencer("A loja foi consertada")
	conferir("Desafio extra: dá para" in texto_resultado(), "o servidor parado ainda custa")
	await fechar_resultado()
	await clicar(na_tela(quadro.pecas[4].pos), MOUSE_BUTTON_RIGHT)
	await vencer("Desafio extra vencido")
	await seguir(6)


func teste_fase_1_7_cadernos_demais() -> void:
	await ir_a_fase(7)
	await simular()
	conferir("passou do orçamento" in texto_resultado(), "três caches custam demais")
	await fechar_resultado()
	for cache: int in [5, 7]:
		await clicar(na_tela(quadro.pecas[cache].pos), MOUSE_BUTTON_RIGHT)
	for s: int in [2, 4]:
		await puxar_fio(s, 6)
	await vencer("Um caderno para todos")
	await seguir(8)


func teste_fase_1_9_so_compras() -> void:
	await ir_a_fase(9)
	await simular()
	conferir("A fila do servidor encheu" in texto_resultado(), "o cache não poupa o servidor de compras")
	await fechar_resultado()
	await clicar(na_tela(quadro.pecas[1].pos), MOUSE_BUTTON_RIGHT)
	var bal := await da_paleta(0, Vector2(0.32, 0.45))
	var s2 := await da_paleta(1, Vector2(0.6, 0.8))
	await puxar_fio(0, bal)
	for s: int in [2, s2]:
		await puxar_fio(bal, s)
	await puxar_fio(s2, 3)
	await vencer("Todas as compras foram atendidas")
	await seguir(10)
	conferir("Dia de promoção" in textos(jogo), "a fase final vem em seguida")
