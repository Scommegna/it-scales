extends Teste
## As ferramentas de quem testa: o explorador de desenhos.

const POUCOS := 100


func teste_explorar_acha_a_solucao_de_uma_fase_simples() -> void:
	var e := Explorador.new()
	e.explorar(Capitulos.abrir(Capitulos.LISTA[0].fases[1]), POUCOS)
	conferir(e.solucoes.has("banco clientes servidor"), "deveria achar servidor e banco, veio %s" % [e.solucoes.keys()])
	igual(e.defeitos, {}, "defeitos")


func teste_explorar_e_sempre_igual_com_a_mesma_semente() -> void:
	var achadas := []
	for i in 2:
		var e := Explorador.new()
		e.explorar(Capitulos.abrir(Capitulos.LISTA[0].fases[4]), POUCOS, 3)
		achadas.append(e.solucoes)
	igual(achadas[0], achadas[1], "soluções")


func teste_defeito_na_simulacao_e_percebido() -> void:
	var sim := criar_simulacao(Capitulos.abrir(Capitulos.LISTA[0].fases[1]), [C, S, B], [[1], [2], []])
	igual(Explorador.defeitos_de(sim), [] as Array[String], "simulação sadia")
	sim.nos[1].atendendo = 1
	igual(Explorador.defeitos_de(sim).size(), 1, "uma vaga que ninguém solta")
