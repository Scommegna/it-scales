extends Teste
## Regras da simulação e equilíbrio da fase final do capítulo 1.
## O equilíbrio das outras fases está em teste_fases.gd.

var fase := Capitulos.abrir("res://scripts/fases/fase_1_10.gd")


func rodar(tipos: Array, saidas: Array) -> Simulacao:
	return simular_desenho(fase, tipos, saidas)


func passa(tipos: Array, saidas: Array) -> bool:
	return cumpre_metas(fase, tipos, saidas)


func teste_sem_fio_todos_os_pedidos_falham() -> void:
	var sim := rodar([C, S, B], [[], [], []])
	igual(sim.concluidos, 0, "respostas")
	conferir(sim.sem_caminho.has(C), "deveria apontar que falta fio nos clientes")


func teste_servidor_sem_banco_nao_responde() -> void:
	var sim := rodar([C, S, B], [[1], [], []])
	igual(sim.concluidos, 0, "respostas")
	conferir(sim.sem_caminho.has(S), "deveria apontar que falta fio no servidor")


func teste_um_servidor_vira_o_gargalo() -> void:
	igual(rodar([C, S, B], [[1], [2], []]).gargalo().tipo, S, "gargalo")


func teste_sem_cache_o_banco_vira_o_gargalo() -> void:
	igual(rodar([C, L, S, S, S, B], [[1], [2, 3, 4], [5], [5], [5], []]).gargalo().tipo, B, "gargalo")


func teste_balanceador_reparte_por_igual() -> void:
	var desenho := {0: {"tipo": C, "saidas": [1]}, 1: {"tipo": L, "saidas": [2, 3]},
			2: {"tipo": S, "saidas": []}, 3: {"tipo": S, "saidas": []}}
	var sim := Simulacao.new(desenho, fase)
	while sim.erros < 20:
		sim.passo()
	conferir(absi(sim.falhas_novas.count(2) - sim.falhas_novas.count(3)) <= 1, "a divisão deveria ser igual")


func teste_cache_responde_leituras_repetidas() -> void:
	var sim := rodar([C, L, S, S, S, K, B], [[1], [2, 3, 4], [5], [5], [5], [6], []])
	conferir(sim.nos[5].acertos > 0, "o cache deveria ter acertos")
	conferir(sim.nos[5].acertos < sim.nos[5].consultas, "o cache começa vazio, então deve errar no início")


func teste_cache_ao_lado_do_servidor_aprende() -> void:
	var sim := rodar([C, L, S, S, S, K, B], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], []])
	conferir(sim.nos[5].acertos > 0, "o cache deveria ter acertos")


func teste_mesmo_desenho_da_o_mesmo_resultado() -> void:
	var a := rodar([C, S, B], [[1], [2], []])
	var b := rodar([C, S, B], [[1], [2], []])
	igual([a.erros, a.latencias], [b.erros, b.latencias], "resultado")


func teste_solucoes_que_devem_passar() -> void:
	conferir(passa([C, L, S, S, S, K, B], [[1], [2, 3, 4], [5], [5], [5], [6], []]), "3 servidores e cache no caminho")
	conferir(passa([C, L, S, S, S, K, B], [[1], [2, 3, 4], [5, 6], [5, 6], [5, 6], [], []]), "3 servidores e cache ao lado")
	conferir(passa([C, K, L, S, S, B], [[1], [2], [3, 4], [5], [5], []]), "cache na frente e 2 servidores")


func teste_solucoes_que_nao_podem_passar() -> void:
	conferir(not passa([C, S, B], [[1], [2], []]), "1 servidor")
	conferir(not passa([C, S, K, B], [[1], [2], [3], []]), "1 servidor e cache")
	conferir(not passa([C, L, S, S, K, B], [[1], [2, 3], [4], [4], [5], []]), "2 servidores e cache")
	conferir(not passa([C, L, S, S, S, S, B], [[1], [2, 3, 4, 5], [6], [6], [6], [6], []]), "4 servidores sem cache")
	conferir(not passa([C, K, S, B], [[1], [2], [3], []]), "cache na frente e 1 servidor")


func teste_trafego_previsto() -> void:
	igual(fase.taxa(0), 60.0, "começo")
	igual(fase.taxa(1500), 240.0, "pico")
