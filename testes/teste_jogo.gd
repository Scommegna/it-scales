extends TesteTela
## Painéis, controles da simulação, dicas e resultado.

const SOLUCAO := [Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.SERVIDOR, Catalogo.CACHE]
const FIOS := [[0, 3], [3, 1], [3, 4], [3, 5], [1, 6], [4, 6], [5, 6], [6, 2]]
const BARATA := [Catalogo.CACHE, Catalogo.BALANCEADOR, Catalogo.SERVIDOR]
const FIOS_BARATA := [[0, 3], [3, 4], [4, 1], [4, 5], [1, 2], [5, 2]]


func teste_solucao_vence_a_fase() -> void:
	montar(SOLUCAO, FIOS)
	await simular()
	conferir(jogo._resultado.visible, "deveria mostrar o resultado")
	conferir("aguentou a promoção" in texto_resultado(), "deveria mostrar vitória")
	conferir("dá para passar gastando" in texto_resultado(), "deveria propor o desafio extra")


func teste_solucao_barata_vence_o_desafio_extra() -> void:
	montar(BARATA, FIOS_BARATA)
	await simular()
	conferir("Desafio extra vencido" in texto_resultado(), "deveria reconhecer o desafio extra")


func teste_um_servidor_perde_e_explica() -> void:
	montar([], [[0, 1], [1, 2]])
	await simular()
	conferir("O sistema caiu" in texto_resultado(), "deveria mostrar derrota")
	conferir("A fila do servidor encheu" in texto_resultado(), "deveria explicar o gargalo")


func teste_fio_faltando_e_explicado() -> void:
	montar([], [[0, 1]])
	await simular()
	conferir("Falta ligar um fio" in texto_resultado(), "deveria falar do fio")


func teste_banco_sobrecarregado_e_explicado() -> void:
	montar([Catalogo.BALANCEADOR, Catalogo.SERVIDOR, Catalogo.SERVIDOR],
			[[0, 3], [3, 1], [3, 4], [3, 5], [1, 2], [4, 2], [5, 2]])
	await simular()
	conferir("mesmo banco" in texto_resultado(), "deveria explicar o gargalo do banco")


func teste_custo_acima_do_limite_perde() -> void:
	montar(SOLUCAO + [Catalogo.SERVIDOR], FIOS)
	await simular()
	conferir("passou do orçamento" in texto_resultado(), "deveria falar do orçamento")


func teste_fechar_resultado_permite_editar() -> void:
	montar([], [[0, 1], [1, 2]])
	await simular()
	await clicar(meio(jogo._resultado.find_children("*", "Button", true, false)[-1]))
	conferir(not jogo._resultado.visible, "o resultado deveria fechar")
	await clicar(meio(jogo._paleta[0]))
	igual(quadro.pecas.size(), 4, "peças")


func teste_durante_a_simulacao_nao_da_para_editar() -> void:
	montar([], [[0, 1], [1, 2]])
	await clicar(meio(jogo._rodar))
	await clicar(meio(jogo._paleta[0]))
	await clicar(na_tela((quadro.porta_saida(0) + quadro.porta_entrada(1)) / 2), MOUSE_BUTTON_RIGHT)
	igual(quadro.pecas.size(), 3, "peças")
	igual(quadro.pecas[0].saidas, [1], "saídas dos clientes")


func teste_parar_interrompe_e_libera_a_edicao() -> void:
	montar([], [[0, 1], [1, 2]])
	await clicar(meio(jogo._rodar))
	await clicar(meio(jogo._rodar))
	conferir(not jogo._rodando and not quadro.travado, "deveria parar e liberar")
	conferir(not jogo._resultado.visible, "parar não é perder")


func teste_botoes_de_velocidade() -> void:
	for b: Button in jogo._rodar.get_parent().find_children("*", "Button", false, false):
		if b.text == "3×":
			await clicar(meio(b))
	igual(jogo._velocidade, 3.0, "velocidade")


func teste_dicas_avancam_uma_por_vez() -> void:
	for esperada: String in jogo._fase.dicas:
		await clicar(meio(jogo._botao_dica))
		igual(jogo._texto_dica.text, esperada, "dica")


func teste_clicar_na_peca_mostra_a_explicacao() -> void:
	await clicar(na_tela(quadro.pecas[2].pos))
	var textos: Array = jogo._ficha.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	conferir(Catalogo.TIPOS[Catalogo.BANCO].simples in textos, "explicação simples")
	conferir(Catalogo.TIPOS[Catalogo.BANCO].tecnico in textos, "explicação técnica")


func teste_orientacao_muda_conforme_os_fios() -> void:
	conferir("Clientes" in jogo._guia.text, "primeiro passo")
	montar([], [[0, 1]])
	conferir("servidor sem saída" in jogo._guia.text, "segundo passo")
	montar([], [[1, 2]])
	conferir("Rode a simulação" in jogo._guia.text, "terceiro passo")


func teste_recomecar_volta_ao_inicio() -> void:
	montar(SOLUCAO, FIOS)
	await clicar(meio(jogo._botao_dica))
	await clicar(meio(jogo._editar[0]))
	igual(quadro.pecas.size(), 3, "peças")
	igual(jogo._texto_dica.text, "", "dica")
	igual(jogo._metas[Fase.Meta.CUSTO].text, "R$ 100", "custo mostrado")


func teste_aviso_repetido_fica_na_tela_o_tempo_todo() -> void:
	Engine.time_scale = 10.0
	jogo._avisar("aviso")
	await arvore.create_timer(3.0).timeout
	jogo._avisar("aviso")
	await arvore.create_timer(3.0).timeout
	conferir(jogo._aviso.visible, "o segundo aviso não pode sumir com o tempo do primeiro")
	await arvore.create_timer(3.0).timeout
	conferir(not jogo._aviso.visible, "o aviso deveria sumir depois")
	Engine.time_scale = 1.0


## Quem clica duas vezes para abrir a fase pode acertar o botão antes de as peças entrarem.
func teste_rodar_antes_de_as_pecas_entrarem_nao_quebra() -> void:
	await limpar()
	criar_fase()
	await quadros(1)
	var pos := meio(jogo._rodar)
	for apertar: bool in [true, false]:
		arvore.root.push_input(Eventos.clique(pos, apertar), true)
	await quadros(5)
	conferir(not jogo._rodando, "sem peças, não há o que rodar")
	await clicar(meio(jogo._rodar))
	conferir(jogo._rodando, "depois, o botão funciona")


## Em um computador lento, dá para apertar Esc antes de as peças entrarem.
func teste_sair_logo_ao_abrir_nao_amontoa_as_pecas() -> void:
	await limpar()
	criar_fase()
	jogo.hide()
	await quadros(5)
	jogo.show()
	await quadros(5)
	quadro = jogo._quadro
	for i: int in quadro.pecas:
		var certo: Vector2 = jogo._fase.inicio[i].pos * quadro.size
		conferir(quadro.pecas[i].pos.distance_to(certo) < 1, "lugar da peça %d: %s" % [i, quadro.pecas[i].pos])
	igual(quadro.pecas.size(), 3, "peças")
