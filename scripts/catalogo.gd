class_name Catalogo
extends RefCounted
## Tudo que o jogo sabe sobre cada componente: números, custos e textos.
## Para equilibrar o jogo, mexa aqui e rode os testes (veja o LEIA-ME.md).

const CLIENTES := "clientes"
const BALANCEADOR := "balanceador"
const SERVIDOR := "servidor"
const CACHE := "cache"
const BANCO := "banco"

## vagas: pedidos atendidos ao mesmo tempo
## tempo: milissegundos para atender um pedido
## fila: pedidos que podem esperar; acima disso, o pedido vira erro
## liga_em: tipos que podem receber um fio saindo deste componente
const TIPOS := {
	CLIENTES: {
		"nome": "Clientes", "cor": Color("4a5d73"), "custo": 0,
		"vagas": 0, "tempo": 0, "fila": 0,
		"liga_em": [BALANCEADOR, SERVIDOR, CACHE], "muitas_saidas": false,
		"simples": "As pessoas usando a loja pelo celular ou computador. Cada bolinha que sai daqui é um pedido: abrir a página de um produto ou fechar uma compra.",
		"tecnico": "Os clientes conhecem um único endereço, por isso só sai um fio daqui.",
	},
	BALANCEADOR: {
		"nome": "Balanceador", "cor": Color("8a5a9e"), "custo": 20,
		"vagas": 20, "tempo": 2, "fila": 40,
		"liga_em": [SERVIDOR, CACHE], "muitas_saidas": true,
		"simples": "Funciona como quem organiza a fila do mercado: recebe todo mundo e manda cada pedido para um caixa diferente.",
		"tecnico": "Distribui em rodízio (round-robin). Aceita vários fios de saída.",
	},
	SERVIDOR: {
		"nome": "Servidor", "cor": Color("2f7fb8"), "custo": 40,
		"vagas": 4, "tempo": 40, "fila": 12,
		"liga_em": [CACHE, BANCO], "muitas_saidas": true,
		"simples": "O computador que roda o programa da loja. Ele monta a resposta de cada pedido, mas só consegue cuidar de alguns por vez. O resto espera na fila.",
		"tecnico": "Não guarda dados, então dá para ter vários iguais. Com um cache e um banco ligados, procura no cache primeiro.",
	},
	CACHE: {
		"nome": "Cache", "cor": Color("d99a1c"), "custo": 30,
		"vagas": 20, "tempo": 3, "fila": 40,
		"liga_em": [SERVIDOR, BALANCEADOR, BANCO], "muitas_saidas": false,
		"simples": "Um bloquinho de anotações rápido. Guarda as respostas já vistas para não precisar buscar tudo de novo. Começa vazio e só ajuda em leituras.",
		"tecnico": "Guarda cada produto depois da primeira busca. Escritas sempre passam direto. Funciona no caminho do banco ou ao lado do servidor (cache-aside).",
	},
	BANCO: {
		"nome": "Banco", "cor": Color("2b8a6e"), "custo": 60,
		"vagas": 6, "tempo": 40, "fila": 18,
		"liga_em": [], "muitas_saidas": false,
		"simples": "O banco de dados é o arquivo oficial da loja: produtos, preços e compras. É onde a informação fica guardada de verdade.",
		"tecnico": "Por enquanto a loja usa um só. Dividir ou copiar um banco traz problemas novos, assunto para outros capítulos.",
	},
}


## O nome no idioma em uso.
static func nome(tipo: String) -> String:
	return Idiomas.traduzir(TIPOS[tipo].nome)


static func capacidade(tipo: String) -> int:
	var d: Dictionary = TIPOS[tipo]
	return 0 if d.tempo == 0 else int(d.vagas * 1000.0 / d.tempo)


static func custo(tipos: Array) -> int:
	return tipos.reduce(func(total: int, tipo: String) -> int: return total + TIPOS[tipo].custo, 0)


## Os componentes lentos, que podem virar gargalo, mostram as vagas e a fila.
static func mostra_vagas(tipo: String) -> bool:
	return tipo in [SERVIDOR, BANCO]


static func recebe_fio(tipo: String) -> bool:
	return tipo != CLIENTES


static func envia_fio(tipo: String) -> bool:
	return not TIPOS[tipo].liga_em.is_empty()


## Devolve "" quando o fio é permitido, ou a explicação de por que não é.
static func motivo_recusa(de: String, para: String) -> String:
	if para in TIPOS[de].liga_em:
		return ""
	if para == CLIENTES:
		return "Os clientes só fazem pedidos. A resposta volta sozinha pelo mesmo fio."
	if de == BANCO:
		return "O banco só responde. A resposta volta sozinha pelo mesmo fio."
	if para == BANCO:
		return "Sem um servidor no caminho, qualquer pessoa mexeria direto no banco."
	return Idiomas.traduzir("%s não envia pedidos para %s.") % [nome(de), nome(para)]
