extends TesteTela
## O save automático: o que é guardado, quando, e o que acontece ao reabrir a fase.

const OUTRA := "res://scripts/fases/fase_1_1.gd"


func reabrir() -> void:
	await limpar()
	await preparar()


func teste_sem_save_nada_foi_vencido() -> void:
	conferir(not Progresso.venceu(FINAL), "nenhuma fase começa vencida")
	igual(Progresso.montagem_da(FINAL), {}, "montagem de uma fase nova")


func teste_abrir_a_fase_sem_mexer_nao_guarda_nada() -> void:
	conferir(not FileAccess.file_exists(Progresso.salvo), "só abrir a fase não deveria criar o save")


func teste_cada_fase_tem_o_seu_progresso() -> void:
	var montagem := {0: {"tipo": C, "pos": Vector2(0.1, 0.4), "saidas": [3], "fixa": true}}
	Progresso.vencer(OUTRA)
	Progresso.guardar_montagem(FINAL, montagem)
	conferir(Progresso.venceu(OUTRA) and not Progresso.venceu(FINAL), "só a fase vencida fica vencida")
	igual(Progresso.montagem_da(FINAL), montagem, "montagem guardada")
	igual(Progresso.montagem_da(OUTRA), {}, "montagem da outra fase")
	Progresso.vencer(FINAL)
	Progresso.esquecer_montagem(FINAL)
	igual(Progresso.montagem_da(FINAL), {}, "montagem esquecida")
	conferir(Progresso.venceu(FINAL), "esquecer a montagem não desfaz a vitória")


func teste_perder_nao_marca_a_fase_como_vencida() -> void:
	await puxar_fio(0, 1)
	await simular()
	conferir(not Progresso.venceu(FINAL), "a fase foi perdida")


func teste_reabrir_traz_pecas_fios_e_lugares() -> void:
	montar([S, K], [[0, 1], [1, 4], [4, 2]])
	quadro.selecionar(3)
	quadro.remover_selecao()
	await arrastar(na_tela(quadro.pecas[4].pos), na_tela(quadro.size * Vector2(0.7, 0.8)))
	var antes := quadro.montagem()
	await reabrir()
	igual(quadro.desenho(), {
		0: {"tipo": C, "saidas": [1]}, 1: {"tipo": S, "saidas": [4]},
		2: {"tipo": B, "saidas": []}, 4: {"tipo": K, "saidas": [2]},
	}, "desenho ao reabrir")
	for id: int in antes:
		conferir(quadro.pecas[id].pos.distance_to(antes[id].pos * quadro.size) < 1, "lugar da peça %d" % id)
	quadro.adicionar(S)
	conferir(quadro.pecas.has(5), "a peça nova não pode ocupar o número de outra")
	quadro.selecionar(0)
	quadro.remover_selecao()
	conferir(quadro.pecas.has(0), "a peça da fase continua sem poder sair")


func teste_apagar_um_fio_tambem_e_guardado() -> void:
	montar([], [[0, 1], [1, 2]])
	quadro.fio_selecionado = [1, 2]
	quadro.remover_selecao()
	await reabrir()
	igual(quadro.pecas[1].saidas, [], "fio apagado antes de fechar")


func teste_montagem_de_uma_fase_que_mudou_e_ignorada() -> void:
	var inicial := quadro.desenho()
	var sem_peca_da_fase := quadro.montagem()
	sem_peca_da_fase.erase(0)
	var com_outra_peca_fixa := quadro.montagem()
	com_outra_peca_fixa[0].tipo = B
	var fora_da_paleta := quadro.montagem()
	fora_da_paleta[9] = {"tipo": "peca_antiga", "pos": Vector2(0.5, 0.5), "saidas": [], "fixa": false}
	for antiga: Dictionary in [sem_peca_da_fase, com_outra_peca_fixa, fora_da_paleta]:
		Progresso.guardar_montagem(FINAL, antiga)
		await reabrir()
		igual(quadro.desenho(), inicial, "a fase deveria começar do zero")
