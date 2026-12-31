extends TestePartida
## Uma partida completa de cada fase do capítulo 2, com as tentativas erradas mais prováveis.


func preparar() -> void:
	capitulo = 2
	await super()


func teste_fase_2_1_caiu_e_agora() -> void:
	await ir_a_fase(1)
	await perder("Um servidor desligou", "com um servidor só")
	await levar(1, Vector2(0.55, 0.22))
	var bal := await da_paleta(0, Vector2(0.32, 0.45))
	var s2 := await da_paleta(1, Vector2(0.55, 0.75))
	await puxar_fio(0, bal)
	for s: int in [1, s2]:
		await puxar_fio(bal, s)
	await puxar_fio(s2, 2)
	await vencer("Metade da loja continuou de pé")
	await seguir(2)


func teste_fase_2_2_quem_esta_vivo() -> void:
	await ir_a_fase(2)
	conferir("Peça nova: Vigia" in textos(jogo._ficha), "deveria apresentar o vigia")
	await perder("alguém avisou da queda?", "sem vigia")
	var vigia := await da_paleta(0, Vector2(0.15, 0.85))
	conferir("Puxe um fio do Vigia" in jogo._guia.text, "deveria orientar a ligação do vigia")
	await puxar_fio(vigia, 1)
	await vencer("O balanceador desviou da queda")
	await seguir(3)


func teste_fase_2_3_folga_na_medida() -> void:
	await ir_a_fase(3)
	var vigia := await da_paleta(3, Vector2(0.15, 0.85))
	await puxar_fio(vigia, 1)
	await perder("A fila do servidor encheu", "sem folga")
	var s3 := await da_paleta(1, Vector2(0.62, 0.45))
	await levar(2, Vector2(0.62, 0.15))
	await levar(3, Vector2(0.62, 0.78))
	await puxar_fio(1, s3)
	await puxar_fio(s3, 4)
	await vencer("A loja aguentou sem um servidor")
	conferir("Desafio extra: dá para" in texto_resultado(), "deveria propor o desafio extra")
	await seguir(4)


func teste_fase_2_4_credito_ou_debito() -> void:
	await ir_a_fase(4)
	conferir("Peça nova: Pagamento" in textos(jogo._ficha), "deveria apresentar o pagamento")
	conferir("precisa ser cobrada" in jogo._guia.text, "deveria orientar sobre a cobrança")
	await perder("não tinham para onde ir", "sem pagamento")
	var pagamento := await da_paleta(0, Vector2(0.88, 0.3))
	await puxar_fio(2, pagamento)
	await perder("não tinham para onde ir", "só um servidor cobra")
	await puxar_fio(3, pagamento)
	await vencer("Cartão aprovado")
	await seguir(5)


func teste_fase_2_5_tenta_de_novo() -> void:
	await ir_a_fase(5)
	conferir("Peça nova: Repetidor" in textos(jogo._ficha), "deveria apresentar o repetidor")
	await perder("O pagamento falhou por alguns instantes", "sem repetidor")
	var repetidor := await da_paleta(0, Vector2(0.7, 0.2))
	for s: int in [2, 3]:
		await puxar_fio(s, repetidor)
	await puxar_fio(repetidor, 4)
	await perder("quanto a loja espera antes de desistir", "sem pausa")
	await escolher_ajuste(repetidor, "Crescente")
	await vencer("Nenhuma venda perdida por um tropeço")
	await seguir(6)


func teste_fase_2_6_melhor_desistir() -> void:
	await ir_a_fase(6)
	conferir("Peça nova: Disjuntor" in textos(jogo._ficha), "deveria apresentar o disjuntor")
	await perder("presas esperando o pagamento", "sem disjuntor")
	var disjuntor := await da_paleta(0, Vector2(0.7, 0.2))
	for s: int in [2, 3]:
		await puxar_fio(s, disjuntor)
	await puxar_fio(disjuntor, 4)
	await vencer("A vitrine continuou aberta")
	await seguir(7)


func teste_fase_2_7_robos_na_porta() -> void:
	await ir_a_fase(7)
	conferir("Peça nova: Limitador" in textos(jogo._ficha), "deveria apresentar o limitador")
	conferir("▲ Robô" in textos(jogo._ficha), "deveria explicar os triângulos")
	await perder("boa parte dela era de robôs", "sem limitador")
	var limitador := await da_paleta(0, Vector2(0.26, 0.2))
	await puxar_fio(0, limitador)
	await puxar_fio(limitador, 1)
	await vencer("O robô ficou do lado de fora")
	await seguir(8)


func teste_fase_2_8_efeito_domino() -> void:
	await ir_a_fase(8)
	await perder("presas esperando o pagamento", "como a fase começa")
	await escolher_ajuste(4, "Crescente")
	var s3 := await da_paleta(0, Vector2(0.43, 0.82))
	await puxar_fio(1, s3)
	await puxar_fio(s3, 4)
	await puxar_fio(s3, 6)
	await perder("presas esperando o pagamento", "com pausa e mais um servidor")
	var disjuntor := await da_paleta(2, Vector2(0.75, 0.56))
	await puxar_fio(4, disjuntor)
	await puxar_fio(disjuntor, 5)
	await vencer("O dominó parou na primeira pedra")
	await seguir(9)


func teste_fase_2_9_sabado_de_azar() -> void:
	await ir_a_fase(9)
	await levar(1, Vector2(0.52, 0.5))
	var cache := await da_paleta(2, Vector2(0.21, 0.12))
	var limitador := await da_paleta(3, Vector2(0.08, 0.2))
	var bal := await da_paleta(0, Vector2(0.35, 0.5))
	var s2 := await da_paleta(1, Vector2(0.52, 0.14))
	var s3 := await da_paleta(1, Vector2(0.52, 0.86))
	await puxar_fio(0, limitador)
	await puxar_fio(limitador, cache)
	await puxar_fio(cache, bal)
	for s: int in [1, s2, s3]:
		await puxar_fio(bal, s)
		await puxar_fio(s, 2)
		await puxar_fio(s, 3)
	await simular()
	conferir("Ainda não foi" in texto_resultado() or "O sistema caiu" in texto_resultado(), "faltam três defesas")
	await fechar_resultado()

	var vigia := await da_paleta(4, Vector2(0.2, 0.85))
	await puxar_fio(vigia, bal)
	var repetidor := await da_paleta(5, Vector2(0.7, 0.12))
	var disjuntor := await da_paleta(6, Vector2(0.73, 0.4))
	await escolher_ajuste(repetidor, "Crescente")
	for s: int in [1, s2, s3]:
		await puxar_fio(s, repetidor)
	await puxar_fio(repetidor, disjuntor)
	await puxar_fio(disjuntor, 2)
	await vencer("A loja não fechou nem no pior sábado")
	conferir("Desafio extra vencido" in texto_resultado(), "R$ 280 vence o desafio extra")
	conferir("Próxima fase" not in texto_resultado(), "é a última fase do capítulo")
	await fechar_resultado()
	await clicar(meio(jogo._voltar))
	conferir("✓" in mapa._fases[8].text, "a fase final fica marcada como vencida")
