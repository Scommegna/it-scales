extends Teste
## Equilíbrio das fases do capítulo 2: o que deve passar e o que não pode.


func passa(numero: int, tipos: Array, saidas: Array, ajuste := 0) -> bool:
	return cumpre_metas(Capitulos.abrir(Capitulos.LISTA[1].fases[numero - 1]), tipos, saidas, ajuste)


## Loja comum: clientes, balanceador, servidores e banco, com o que mais a fase pedir.
## cobranca: as peças entre os servidores e o fim do caminho do pagamento, na ordem
## extras: vigia, limitador e cache, que fica na frente do balanceador
func loja(servidores: int, cobranca: Array, extras := []) -> Array:
	var tipos := [C, L, B]
	var saidas := [[1], [], []]
	for i in cobranca.size():
		tipos.append(cobranca[i])
		saidas.append([tipos.size()] if i + 1 < cobranca.size() else [])
	for i in servidores:
		saidas[1].append(tipos.size())
		tipos.append(S)
		saidas.append([2] if cobranca.is_empty() else [2, 3])
	for tipo: String in [K, T]:
		if tipo in extras:
			tipos.append(tipo)
			saidas.append(saidas[0])
			saidas[0] = [tipos.size() - 1]
	if V in extras:
		tipos.append(V)
		saidas.append([1])
	return [tipos, saidas]


## Loja em que cada servidor escolhe a peça por onde cobra, e todas elas vão ao pagamento.
## fios: um por servidor, com a posição da peça em pecas, ou -1 para ir direto ao pagamento
func loja_com_fios(pecas: Array, fios: Array, extras := []) -> Array:
	var montada := loja(fios.size(), [P], extras)
	var tipos: Array = montada[0]
	var saidas: Array = montada[1]
	var pagamento := tipos.find(P)
	var primeira := tipos.size()
	for peca: String in pecas:
		tipos.append(peca)
		saidas.append([pagamento])
	var servidor := tipos.find(S)
	for i in fios.size():
		if fios[i] >= 0:
			saidas[servidor + i] = [2, primeira + fios[i]]
	return montada


func loja_passa(numero: int, montada: Array, ajuste := COM_PAUSA) -> bool:
	return passa(numero, montada[0], montada[1], ajuste)


func teste_caiu_e_agora() -> void:
	conferir(loja_passa(1, loja(2, [])), "2 servidores")
	conferir(not loja_passa(1, loja(1, [])), "1 servidor com balanceador")
	conferir(not loja_passa(1, loja(3, [])), "3 servidores custam demais")


func teste_quem_esta_vivo() -> void:
	conferir(loja_passa(2, loja(2, [], [V])), "com vigia")
	conferir(not loja_passa(2, loja(2, [])), "sem vigia")
	conferir(not passa(2, [C, L, S, S, B, V], [[1], [2, 3], [4], [4], [], []]), "vigia sem fio")


func teste_folga_na_medida() -> void:
	conferir(loja_passa(3, loja(3, [], [V])), "3 servidores e vigia")
	conferir(loja_passa(3, loja(2, [], [V, K])), "cache na frente, 2 servidores e vigia")
	igual(Catalogo.custo(loja(2, [], [V, K])[0]), Capitulos.abrir(Capitulos.LISTA[1].fases[2]).custo_extra, "custo do desafio extra")
	conferir(not loja_passa(3, loja(2, [], [V])), "2 servidores não têm folga")
	conferir(not loja_passa(3, loja(3, [])), "3 servidores sem vigia")
	conferir(not loja_passa(3, loja(4, [], [V])), "4 servidores custam demais")


func teste_credito_ou_debito() -> void:
	conferir(loja_passa(4, loja(2, [P])), "os dois servidores cobram")
	conferir(not passa(4, [C, L, S, S, B, P], [[1], [2, 3], [4, 5], [4], [], []]), "só um servidor cobra")


func teste_tenta_de_novo() -> void:
	conferir(loja_passa(5, loja(2, [R, P])), "com pausa")
	conferir(not loja_passa(5, loja(2, [R, P]), Catalogo.SEM_PAUSA), "sem pausa")


func teste_melhor_desistir() -> void:
	conferir(loja_passa(6, loja(2, [D, P])), "com disjuntor")
	conferir(not loja_passa(6, loja(2, [P])), "sem disjuntor")


func teste_robos_na_porta() -> void:
	conferir(loja_passa(7, loja(2, [], [T])), "com limitador")
	conferir(not loja_passa(7, loja(2, [])), "sem limitador")
	conferir(not loja_passa(7, loja(3, [])), "com mais um servidor")


func teste_efeito_domino() -> void:
	conferir(loja_passa(8, loja(3, [R, D, P])), "repetidor com pausa, disjuntor e 3 servidores")
	conferir(not loja_passa(8, loja(3, [R, D, P]), Catalogo.SEM_PAUSA), "sem pausa")
	conferir(not loja_passa(8, loja(3, [D, R, P])), "disjuntor antes do repetidor")
	conferir(not loja_passa(8, loja(3, [R, P])), "sem disjuntor")
	conferir(not loja_passa(8, loja(3, [D, P])), "sem repetidor")
	conferir(not loja_passa(8, loja(2, [R, D, P])), "2 servidores")


## Dois disjuntores no lugar do repetidor já venceram as fases 2.8 e 2.9.
func teste_mais_disjuntores_nao_substituem_o_repetidor() -> void:
	for fios: Array in [[0, 1, 1], [1, 0, 1], [0, 0, 1], [-1, 0, 0], [0, -1, 1]]:
		conferir(not loja_passa(8, loja_com_fios([D, D], fios)), "2.8 com os fios %s" % [fios])
		conferir(not loja_passa(9, loja_com_fios([D, D], fios, [V, T, K])), "2.9 com os fios %s" % [fios])


func teste_sabado_de_azar_tem_mais_de_uma_solucao() -> void:
	conferir(loja_passa(9, loja(3, [R, D, P], [V, T, K])), "cache na frente e 3 servidores")
	conferir(loja_passa(9, loja(4, [R, D, P], [V, T])), "4 servidores sem cache")


func teste_sabado_de_azar_exige_todas_as_defesas() -> void:
	for extras: Array in [[T, K], [V, K]]:
		conferir(not loja_passa(9, loja(3, [R, D, P], extras)), "cache na frente, só com %s" % [extras])
	for extras: Array in [[T], [V]]:
		conferir(not loja_passa(9, loja(4, [R, D, P], extras)), "4 servidores, só com %s" % [extras])
	for cobranca: Array in [[P], [R, P], [D, P], [D, R, P]]:
		conferir(not loja_passa(9, loja(3, cobranca, [V, T, K])), "cache na frente, cobrança com %s" % [cobranca])
		conferir(not loja_passa(9, loja(4, cobranca, [V, T])), "4 servidores, cobrança com %s" % [cobranca])
	conferir(not loja_passa(9, loja(4, [P], [K])), "só servidores e cache")


## Estes desenhos já venceram a fase final sem o vigia.
func teste_sabado_de_azar_sem_vigia_nao_passa_com_fios_misturados() -> void:
	for fios: Array in [[-1, 0, 0], [0, -1, 0], [0, 0, -1]]:
		conferir(not loja_passa(9, loja_com_fios([D], fios, [T, K])), "um servidor direto no pagamento, fios %s" % [fios])
	for fios: Array in [[0, 1], [1, 0]]:
		for ajuste: int in [COM_PAUSA, Catalogo.SEM_PAUSA]:
			conferir(not loja_passa(9, loja_com_fios([R, D], fios, [T, K]), ajuste), "2 servidores, fios %s" % [fios])
