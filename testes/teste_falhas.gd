extends Teste
## Regras das falhas e das peças do capítulo 2, em uma fase de laboratório.

var fase := Fase.new()


func preparar() -> void:
	fase.trafego = [[0, 100], [2400, 100]]
	fase.max_erros = 100.0 # nenhuma simulação termina antes da hora


func provocar(tipo: Fase.Falha, de: int, ate: int) -> void:
	fase.falhas = [{"tipo": tipo, "de": de, "ate": ate}] as Array[Dictionary]


func vender(por_segundo := 40) -> void:
	fase.usa_pagamento = true
	fase.porcento_escritas = 100
	fase.trafego = [[0, por_segundo], [2400, por_segundo]]


func avancar(sim: Simulacao, ate: int) -> void:
	while sim.agora < ate and not sim.terminou:
		sim.passo()


func dois_servidores(com_vigia: bool) -> Simulacao:
	return criar_simulacao(fase, [C, L, S, S, B] + ([V] if com_vigia else []), [[1], [2, 3], [4], [4], []] + ([[1]] if com_vigia else []))


func teste_a_queda_derruba_o_servidor_que_mais_trabalhou() -> void:
	provocar(Fase.Falha.QUEDA, 500, 1000)
	var sim := criar_simulacao(fase, [C, S, S, B], [[2], [3], [3], []])
	avancar(sim, 600)
	conferir(sim.nos[2].caido and not sim.nos[1].caido, "cai o que atende, e não o que está sem fio")
	conferir(Simulacao.Motivo.QUEDA in sim.perdas, "os pedidos dele se perdem")
	avancar(sim, 1000)
	conferir(not sim.nos[2].caido, "volta no fim da falha")
	var antes := sim.concluidos
	avancar(sim, 1400)
	conferir(sim.concluidos > antes, "volta a atender")


func teste_a_queda_solta_as_vagas_do_banco() -> void:
	provocar(Fase.Falha.QUEDA, 500, 2400)
	var sim := criar_simulacao(fase, [C, S, B], [[1], [2], []])
	avancar(sim, 700)
	igual([sim.nos[1].atendendo, sim.nos[2].atendendo], [0, 0], "vagas ocupadas depois da queda")


func teste_sem_vigia_o_balanceador_insiste_no_servidor_caido() -> void:
	provocar(Fase.Falha.QUEDA, 500, 2400)
	var sim := dois_servidores(false)
	avancar(sim, 1000)
	var antes := sim.erros
	avancar(sim, 1400)
	conferir(sim.erros - antes >= 15, "metade dos pedidos continua se perdendo")


func teste_o_vigia_tira_e_devolve_o_servidor() -> void:
	provocar(Fase.Falha.QUEDA, 500, 1200)
	var sim := dois_servidores(true)
	avancar(sim, 510)
	conferir(sim.nos[1].fora.is_empty(), "o aviso só chega no próximo teste")
	avancar(sim, 700)
	igual(sim.nos[1].fora.size(), 1, "servidores fora do rodízio")
	var antes := sim.erros
	avancar(sim, 1200)
	igual(sim.erros, antes, "erros depois do aviso")
	avancar(sim, 1400)
	conferir(sim.nos[1].fora.is_empty(), "o servidor volta ao rodízio")


func teste_vigia_sem_nenhum_servidor_de_pe_nao_trava() -> void:
	fase.falhas = [
		{"tipo": Fase.Falha.QUEDA, "de": 500, "ate": 1200},
		{"tipo": Fase.Falha.QUEDA, "de": 600, "ate": 1200},
	] as Array[Dictionary]
	var sim := dois_servidores(true)
	avancar(sim, 800)
	igual(sim.nos[1].fora.size(), 2, "servidores fora do rodízio")


func teste_a_compra_e_cobrada_antes_de_ir_ao_banco() -> void:
	vender(20)
	var sim := simular_desenho(fase, [C, S, B, P], [[1], [2, 3], [], []])
	igual([sim.erros, sim.nos[3].atendidos, sim.nos[2].atendidos], [0, sim.criados, sim.criados], "erros, cobranças e escritas")


func teste_leitura_nao_passa_pelo_pagamento() -> void:
	vender()
	fase.porcento_escritas = 0
	igual(simular_desenho(fase, [C, S, B, P], [[1], [2, 3], [], []]).nos[3].atendidos, 0, "cobranças")


func teste_esperar_o_pagamento_prende_a_vaga() -> void:
	vender()
	provocar(Fase.Falha.LENTIDAO, 0, 2400)
	var sim := criar_simulacao(fase, [C, S, B, P], [[1], [2, 3], [], []])
	avancar(sim, 600)
	igual([sim.nos[1].atendendo, sim.nos[1].esperando], [4, 4], "vagas ocupadas e vagas esperando")


func teste_pagamento_instavel_falha_e_volta() -> void:
	vender()
	provocar(Fase.Falha.INSTABILIDADE, 400, 1400)
	var sim := simular_desenho(fase, [C, S, B, P], [[1], [2, 3], [], []])
	igual(sim.perdas.keys(), [Simulacao.Motivo.PAGAMENTO], "motivos das perdas")
	igual(sim.nos[1].atendendo, 0, "a vaga é solta quando a cobrança falha")


func teste_o_repetidor_precisa_de_pausa() -> void:
	vender(20)
	provocar(Fase.Falha.INSTABILIDADE, 400, 1400)
	var desenho := [[C, S, B, R, P], [[1], [2, 3], [], [4], []]]
	var sem := simular_desenho(fase, desenho[0], desenho[1], Catalogo.SEM_PAUSA)
	var com := simular_desenho(fase, desenho[0], desenho[1], COM_PAUSA)
	conferir(sem.erros > 0, "sem pausa, as tentativas acabam durante a falha")
	igual(com.erros, 0, "com pausa, a última tentativa alcança o pagamento de volta")


func teste_o_repetidor_tem_limite_de_tentativas() -> void:
	vender()
	fase.trafego = [[0, 1], [1100, 1], [1101, 0], [2400, 0]]
	var sim := criar_simulacao(fase, [C, S, B, R], [[1], [2, 3], [], []])
	avancar(sim, 1300)
	igual([sim.criados, sim.erros], [1, 1], "sem fio de saída, a compra se perde uma vez só")


func teste_o_disjuntor_abre_recusa_testa_e_fecha() -> void:
	vender()
	provocar(Fase.Falha.LENTIDAO, 300, 1200)
	var sim := criar_simulacao(fase, [C, L, S, S, S, B, D, P], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], [7], []])
	avancar(sim, 1000)
	conferir(sim.nos[6].aberto, "abre depois de várias falhas seguidas")
	conferir(Simulacao.Motivo.PRAZO in sim.perdas and Simulacao.Motivo.DISJUNTOR in sim.perdas, "desiste de esperar e depois recusa na hora")
	conferir(sim.nos[2].esperando < sim.nos[2].vagas, "as vagas dos servidores ficam livres")
	avancar(sim, 1900)
	conferir(not sim.nos[6].aberto, "fecha quando o pagamento melhora")
	var antes := sim.erros
	avancar(sim, 2400)
	igual(sim.erros, antes, "erros depois de fechar")


func teste_o_repetidor_nao_insiste_com_o_disjuntor() -> void:
	vender()
	provocar(Fase.Falha.LENTIDAO, 0, 2400)
	var sim := simular_desenho(fase, [C, L, S, S, S, B, R, D, P], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], [7], [8], []], COM_PAUSA)
	conferir(sim.nos[7].atendidos <= sim.criados, "cada compra passa uma vez só pelo disjuntor")


## O servidor cai enquanto o disjuntor espera o resultado do teste.
func teste_a_queda_nao_deixa_o_disjuntor_testando_para_sempre() -> void:
	vender()
	fase.falhas = [
		{"tipo": Fase.Falha.LENTIDAO, "de": 100, "ate": 900},
		{"tipo": Fase.Falha.QUEDA, "de": 0, "ate": 1200},
	] as Array[Dictionary]
	var tipos := [C, S, B, D, P]
	var saidas := [[1], [2, 3], [], [4], []]
	var ensaio := criar_simulacao(fase, tipos, saidas)
	while not ensaio.nos[3].testando and ensaio.agora < 900:
		ensaio.passo()
	conferir(ensaio.nos[3].testando, "o ensaio deveria chegar a um teste")
	fase.falhas[1].de = ensaio.agora + 5
	var sim := criar_simulacao(fase, tipos, saidas)
	avancar(sim, 2300)
	conferir(not sim.nos[3].aberto, "o disjuntor deveria testar de novo e fechar")


func teste_o_limitador_barra_o_robo_e_nao_o_cliente() -> void:
	fase.trafego = [[0, 60], [2400, 60]]
	fase.trafego_robos = [[0, 200], [2400, 200]]
	var sem := simular_desenho(fase, [C, S, B], [[1], [2], []])
	conferir(sem.erros > 0 and sem.robos_a_solta(), "sem limitador, os robôs derrubam clientes")
	var com := simular_desenho(fase, [C, T, S, B], [[1], [2], [3], []])
	igual(com.erros, 0, "clientes perdidos com o limitador")
	conferir(com.nos[1].barrados > 0 and not com.robos_a_solta(), "a maior parte dos robôs fica de fora")


func teste_robos_nao_contam_nas_metas() -> void:
	fase.trafego = [[0, 20], [2400, 20]]
	var sem := simular_desenho(fase, [C, S, B], [[1], [2], []])
	fase.trafego_robos = [[0, 20], [2400, 20]]
	var com := simular_desenho(fase, [C, S, B], [[1], [2], []])
	igual([com.criados, com.concluidos], [sem.criados, sem.concluidos], "pedidos criados e concluídos")


func teste_a_vitrine_so_olha_as_leituras() -> void:
	vender()
	fase.porcento_escritas = 50
	fase.min_vitrine = 99.0
	var sim := simular_desenho(fase, [C, S, B], [[1], [2], []])
	conferir(sim.erros > 0, "sem pagamento, as compras se perdem")
	igual(sim.porcento_vitrine(), 100.0, "vitrine")
	conferir(Fase.Meta.VITRINE not in fase.metas_perdidas(sim, 0), "a meta da vitrine é cumprida")


func teste_periodos_de_falha_juntam_os_que_se_encostam() -> void:
	fase.falhas = [
		{"tipo": Fase.Falha.QUEDA, "de": 800, "ate": 1500},
		{"tipo": Fase.Falha.LENTIDAO, "de": 200, "ate": 900},
		{"tipo": Fase.Falha.INSTABILIDADE, "de": 1800, "ate": 2000},
	] as Array[Dictionary]
	igual(fase.periodos_de_falha(), [Vector2i(200, 1500), Vector2i(1800, 2000)] as Array[Vector2i], "períodos")


## Com dois disjuntores no caminho, cada um tem o seu prazo e o seu teste.
func teste_dois_disjuntores_voltam_a_fechar() -> void:
	vender()
	provocar(Fase.Falha.INSTABILIDADE, 100, 1400)
	var sim := criar_simulacao(fase, [C, L, S, S, S, B, D, R, D, P],
			[[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], [7], [8], [9], []])
	var abriram := {}
	while sim.agora < 2300:
		sim.passo()
		for id: int in [6, 8]:
			if sim.nos[id].aberto:
				abriram[id] = true
	igual(abriram.size(), 2, "disjuntores que abriram")
	conferir(not sim.nos[6].aberto and not sim.nos[8].aberto, "os dois deveriam testar de novo e fechar")


## Cada repetidor conta as suas tentativas: o de fora repete quando o de dentro esgota as dele.
func teste_dois_repetidores_contam_separado() -> void:
	vender()
	provocar(Fase.Falha.INSTABILIDADE, 100, 2400)
	fase.trafego = [[0, 0], [1, 2000], [2, 0], [2400, 0]]
	var sim := criar_simulacao(fase, [C, S, B, R, D, R, P], [[1], [2, 3], [], [4], [5], [6], []])
	avancar(sim, 260)
	conferir(sim.criados > 0 and sim.nos[4].atendidos > sim.criados, "a compra deveria passar pelo disjuntor mais de uma vez")


## O prazo pode vencer quando a resposta já está no fio de volta até o disjuntor.
## Isso depende do instante de cada compra. Várias sementes garantem que aconteça, mesmo se os números da fase mudarem.
func teste_o_prazo_que_vence_na_volta_nao_pula_o_servidor() -> void:
	var fases: Array = Capitulos.LISTA[1].fases
	for semente in range(1, 5):
		conferir_volta_pelo_servidor(fases[7], semente,
				[C, L, B, P, D, R, S, S, S], [[1], [6, 7, 8], [], [], [3], [4], [2, 4], [2, 4], [2, 5]])
		conferir_volta_pelo_servidor(fases[8], semente,
				[C, T, K, L, S, S, S, B, D, P, V], [[1], [2], [3], [4, 5, 6], [7, 8], [7, 8], [7, 8], [], [9], [], [3]])


func conferir_volta_pelo_servidor(arquivo: String, semente: int, tipos: Array, saidas: Array) -> void:
	var f := Capitulos.abrir(arquivo)
	f.semente = semente
	f.max_erros = 100.0
	var sim := criar_simulacao(f, tipos, saidas, COM_PAUSA)
	var com_erro := 0
	while not sim.terminou:
		sim.passo()
		com_erro += sim.pedidos.filter(func(p: Simulacao.Pedido) -> bool:
			return p.falhou and sim.nos[p.para].tipo in [L, C]).size()
	igual(com_erro, 0, "%s, semente %d: pedidos com erro que passaram do servidor" % [f.titulo, semente])
	igual(Explorador.defeitos_de(sim), [] as Array[String], "%s, semente %d: defeitos" % [f.titulo, semente])


func explicar(numero: int, tipos: Array, saidas: Array) -> String:
	var f := Capitulos.abrir(Capitulos.LISTA[1].fases[numero - 1])
	var sim := simular_desenho(f, tipos, saidas, COM_PAUSA)
	return Orientacao.diagnostico(sim, f.metas_perdidas(sim, 0))


func teste_a_derrota_nao_culpa_o_banco_pelo_pagamento_lento() -> void:
	var texto := explicar(8, [C, L, S, S, S, B, P], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], []])
	conferir("presas esperando o pagamento" in texto, "veio “%s”" % texto)


func teste_a_derrota_nao_culpa_a_fila_pela_demora_do_pagamento() -> void:
	vender()
	provocar(Fase.Falha.LENTIDAO, 1000, 1600)
	var sim := simular_desenho(fase, [C, L, S, S, S, B, P], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], []])
	var perdidas := fase.metas_perdidas(sim, 0)
	conferir(Fase.Meta.P95 in perdidas and Fase.Meta.ERROS not in perdidas, "só a demora deveria falhar")
	var texto := Orientacao.diagnostico(sim, perdidas)
	conferir("esperando a resposta do pagamento" in texto, "veio “%s”" % texto)
