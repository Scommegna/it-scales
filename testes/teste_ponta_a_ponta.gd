extends TesteTela
## Partidas inteiras, da abertura do jogo ao resultado, só com mouse e teclado.
## Aqui nada chama as funções do jogo: tudo passa pelos mesmos cliques de quem joga.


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


func teste_o_jogo_abre_nesta_fase() -> void:
	igual(ProjectSettings.get_setting("application/run/main_scene"), "res://cenas/jogo.tscn", "cena inicial")


func teste_o_jogo_abre_e_fecha_sem_erros() -> void:
	var opcoes := ["--path", ProjectSettings.globalize_path("res://"), "--quit-after", "30"]
	if DisplayServer.get_name() == "headless":
		opcoes.push_front("--headless")
	var saida: Array = []
	var codigo := OS.execute(OS.get_executable_path(), opcoes, saida, true)
	igual(codigo, 0, "código de saída")
	conferir("ERROR:" not in "".join(saida), "o jogo abriu com erros:\n%s" % "".join(saida))


func teste_perder_corrigir_e_vencer() -> void:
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
