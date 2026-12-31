extends TesteTela
## Montar, ligar, mover e apagar no quadro.
## Peças iniciais: 0 clientes, 1 servidor, 2 banco. A próxima recebe o id 3.


func teste_comeca_com_as_pecas_da_fase_sem_fios() -> void:
	igual(quadro.pecas.size(), 3, "peças")
	conferir(quadro.pecas.values().all(func(p: Dictionary) -> bool: return p.saidas.is_empty()), "não deveria haver fios")


func teste_arrastar_da_bolinha_cria_fio() -> void:
	await puxar_fio(0, 1)
	igual(quadro.pecas[0].saidas, [1], "saídas dos clientes")


func teste_soltar_no_vazio_nao_cria_fio() -> void:
	await arrastar(na_tela(quadro.porta_saida(0)), na_tela(Vector2(300, 60)))
	igual(quadro.pecas[0].saidas, [], "saídas dos clientes")


func teste_ligacao_proibida_explica_o_motivo() -> void:
	await puxar_fio(0, 2)
	igual(quadro.pecas[0].saidas, [], "saídas dos clientes")
	conferir(jogo._aviso.visible and jogo._aviso.text != "", "deveria mostrar um aviso")


func teste_clientes_tem_um_fio_so() -> void:
	montar([Catalogo.BALANCEADOR], [[0, 1], [0, 3]])
	igual(quadro.pecas[0].saidas, [3], "saídas dos clientes")


func teste_balanceador_aceita_varios_fios() -> void:
	montar([Catalogo.BALANCEADOR, Catalogo.SERVIDOR], [[3, 1], [3, 4]])
	igual(quadro.pecas[3].saidas, [1, 4], "saídas do balanceador")


func teste_servidor_aceita_um_cache_e_um_banco() -> void:
	montar([Catalogo.CACHE, Catalogo.CACHE], [[1, 2], [1, 3], [1, 4]])
	igual(quadro.pecas[1].saidas, [2, 4], "saídas do servidor")


func teste_nao_permite_circulo() -> void:
	montar([Catalogo.CACHE], [[1, 3], [3, 1]])
	igual(quadro.pecas[3].saidas, [], "saídas do cache")


func teste_clicar_na_paleta_adiciona_sem_sobrepor() -> void:
	await clicar(meio(jogo._paleta[0]))
	igual(quadro.pecas.size(), 4, "peças")
	if quadro.pecas.has(3):
		var nova := Quadro.area(quadro.pecas[3].pos)
		for id in 3:
			conferir(not nova.intersects(Quadro.area(quadro.pecas[id].pos)), "não deveria cobrir a peça %d" % id)


func teste_arrastar_da_paleta_escolhe_o_lugar() -> void:
	var alvo := Vector2(400, 150)
	await arrastar(meio(jogo._paleta[1]), na_tela(alvo))
	igual(quadro.pecas.size(), 4, "peças")
	if quadro.pecas.has(3):
		conferir(quadro.pecas[3].pos.distance_to(alvo) < 2, "deveria ficar onde foi solta")


func teste_soltar_a_paleta_fora_do_quadro_cancela() -> void:
	await arrastar(meio(jogo._paleta[1]), Vector2(100, 700))
	igual(quadro.pecas.size(), 3, "peças")


func teste_mover_peca_e_ficar_dentro_do_quadro() -> void:
	await arrastar(na_tela(quadro.pecas[1].pos), na_tela(Vector2(500, 200)))
	conferir(quadro.pecas[1].pos.distance_to(Vector2(500, 200)) < 2, "deveria acompanhar o mouse")
	await arrastar(na_tela(quadro.pecas[1].pos), Vector2(5, 5))
	conferir(Rect2(Vector2.ZERO, quadro.size).encloses(Quadro.area(quadro.pecas[1].pos)), "não pode sair do quadro")


func teste_botao_direito_apaga_peca_e_seus_fios() -> void:
	montar([Catalogo.BALANCEADOR], [[0, 3], [3, 1]])
	await clicar(na_tela(quadro.pecas[3].pos), MOUSE_BUTTON_RIGHT)
	conferir(not quadro.pecas.has(3), "o balanceador deveria sumir")
	igual(quadro.pecas[0].saidas, [], "saídas dos clientes")


func teste_peca_da_fase_nao_pode_ser_apagada() -> void:
	await clicar(na_tela(quadro.pecas[2].pos), MOUSE_BUTTON_RIGHT)
	conferir(quadro.pecas.has(2), "o banco deveria continuar")


func teste_apagar_fio_com_botao_direito_e_com_delete() -> void:
	montar([], [[0, 1], [1, 2]])
	var fio := (quadro.porta_saida(0) + quadro.porta_entrada(1)) / 2
	await clicar(na_tela(fio), MOUSE_BUTTON_RIGHT)
	igual(quadro.pecas[0].saidas, [], "saídas dos clientes")
	fio = (quadro.porta_saida(1) + quadro.porta_entrada(2)) / 2
	await clicar(na_tela(fio))
	await tecla(KEY_DELETE)
	igual(quadro.pecas[1].saidas, [], "saídas do servidor")


func teste_custo_soma_as_pecas() -> void:
	igual(quadro.custo(), 100, "custo inicial")
	montar([Catalogo.CACHE], [])
	igual(quadro.custo(), 130, "custo com cache")


func teste_apagar_a_peca_que_esta_sendo_arrastada() -> void:
	montar([Catalogo.BALANCEADOR], [])
	var pos := na_tela(quadro.pecas[3].pos)
	await mover(pos)
	await botao(pos, true)
	await tecla(KEY_DELETE)
	await mover(pos + Vector2(40, 0), true)
	await botao(pos + Vector2(40, 0), false)
	igual(quadro.pecas.size(), 3, "peças")


func teste_apagar_a_peca_de_onde_sai_o_fio() -> void:
	montar([Catalogo.BALANCEADOR], [])
	var porta := na_tela(quadro.porta_saida(3))
	await mover(porta)
	await botao(porta, true)
	await botao(na_tela(quadro.pecas[3].pos), true, MOUSE_BUTTON_RIGHT)
	await mover(porta + Vector2(60, 0), true)
	await botao(porta + Vector2(60, 0), false)
	igual(quadro.pecas.size(), 3, "peças")


func teste_sair_da_tela_cancela_o_arraste() -> void:
	var antes: Vector2 = quadro.pecas[1].pos
	await mover(na_tela(antes))
	await botao(na_tela(antes), true)
	jogo.hide()
	await botao(na_tela(antes), false)
	jogo.show()
	await quadros()
	await mover(na_tela(antes + Vector2(80, 80)))
	igual(quadro.pecas[1].pos, antes, "lugar da peça depois de voltar")


func teste_sair_da_tela_cancela_a_peca_da_paleta() -> void:
	await mover(meio(jogo._paleta[0]))
	await botao(meio(jogo._paleta[0]), true)
	jogo.hide()
	await botao(meio(jogo._paleta[0]), false)
	jogo.show()
	await quadros()
	igual(quadro.fantasma, "", "peça presa ao mouse")


## Peças do capítulo 2 em uma fase que tem todas: 0 clientes, 1 servidor, 2 pagamento, 3 banco.
func abrir_sabado_de_azar() -> void:
	await limpar()
	arquivo = "res://scripts/fases/fase_2_9.gd"
	await preparar()


func teste_servidor_tem_um_caminho_so_ate_o_pagamento() -> void:
	await abrir_sabado_de_azar()
	montar([D, R], [[1, 3], [1, 2], [1, 4]])
	igual(quadro.pecas[1].saidas, [3, 4], "o disjuntor toma o lugar do pagamento, e o banco fica")
	quadro.ligar(1, 5)
	igual(quadro.pecas[1].saidas, [3, 5], "o repetidor toma o lugar do disjuntor")


func teste_ligacoes_das_pecas_de_defesa() -> void:
	for caso: Array in [[V, L], [T, L], [T, S], [T, K], [C, T], [S, P], [S, R], [S, D], [R, D], [D, R], [R, P], [D, P]]:
		igual(Catalogo.motivo_recusa(caso[0], caso[1]), "", "%s até %s" % caso)
	for caso: Array in [[L, V], [V, S], [P, S], [C, P], [L, D], [L, T], [K, P], [C, V], [R, B]]:
		conferir(Catalogo.motivo_recusa(caso[0], caso[1]) != "", "%s até %s deveria ser recusado" % caso)


func teste_ajuste_muda_na_ficha_e_vai_para_a_simulacao() -> void:
	await abrir_sabado_de_azar()
	montar([R], [])
	await quadros()
	igual(quadro.desenho()[4].ajuste, Catalogo.SEM_PAUSA, "ajuste de uma peça nova")
	for b: Button in jogo._ficha.find_children("*", "Button", true, false):
		if b.text == "Crescente":
			await clicar(meio(b))
	igual(quadro.desenho()[4].ajuste, COM_PAUSA, "ajuste escolhido")
	conferir(not quadro.desenho()[1].has("ajuste"), "o servidor não tem ajuste")
	jogo._alternar()
	quadro.ajustar(4, Catalogo.SEM_PAUSA)
	igual(quadro.pecas[4].ajuste, COM_PAUSA, "rodando, o ajuste não muda")


func teste_nenhum_pedido_chega_ao_banco_sem_servidor() -> void:
	montar([Catalogo.CACHE, Catalogo.BALANCEADOR], [[0, 3], [3, 2]])
	igual(quadro.pecas[3].saidas, [], "o cache da frente não pode ir direto ao banco")
	igual(jogo._aviso.text, Catalogo.BANCO_EXPOSTO, "aviso")
	montar([], [[0, 4], [4, 1], [1, 3], [3, 2], [4, 3]])
	igual(quadro.pecas[3].saidas, [2], "atrás do servidor, o cache chega ao banco")
	igual(quadro.pecas[4].saidas, [1], "o balanceador não pode usar esse cache para pular o servidor")


## O fio novo toma o lugar do antigo, então só vale o caminho que sobra.
func teste_trocar_o_fio_dos_clientes_conta_so_o_novo() -> void:
	montar([Catalogo.CACHE], [[0, 1], [1, 3], [3, 2], [0, 3]])
	igual(quadro.pecas[0].saidas, [1], "o fio recusado não apaga o que já existia")


func teste_a_janela_menor_nao_deixa_peca_fora_do_quadro() -> void:
	arvore.root.size = Vector2i(900, 1000)
	await quadros(3)
	montar([Catalogo.SERVIDOR, Catalogo.SERVIDOR], [])
	quadro.pecas[3].pos = quadro.size - Vector2(80, 100)
	quadro.pecas[4].pos = quadro.size - Vector2(80, 500)
	await quadros(3)
	arvore.root.size = TELA
	await quadros(3)
	for id: int in quadro.pecas:
		conferir(Rect2(Vector2.ZERO, quadro.size).encloses(Quadro.area(quadro.pecas[id].pos)), "peça %d fora do quadro" % id)
	conferir(not Quadro.area(quadro.pecas[3].pos).intersects(Quadro.area(quadro.pecas[4].pos)), "uma peça não pode cobrir a outra")


func teste_a_janela_maior_nao_mexe_nas_pecas() -> void:
	var antes: Vector2 = quadro.pecas[1].pos
	arvore.root.size = Vector2i(900, 1000)
	await quadros(3)
	igual(quadro.pecas[1].pos, antes, "lugar da peça")
