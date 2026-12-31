class_name Catalogo
extends RefCounted
## Tudo que o jogo sabe sobre cada componente: números, custos e textos.
## Para equilibrar o jogo, mexa aqui e rode os testes (veja o LEIA-ME.md).

const CLIENTES := "clientes"
const BALANCEADOR := "balanceador"
const SERVIDOR := "servidor"
const CACHE := "cache"
const BANCO := "banco"
const VIGIA := "vigia"
const PAGAMENTO := "pagamento"
const REPETIDOR := "repetidor"
const DISJUNTOR := "disjuntor"
const LIMITADOR := "limitador"

const BANCO_EXPOSTO := "Sem um servidor no caminho, qualquer pessoa mexeria direto no banco."

const INTERVALO_VIGIA := 100 ## ms entre dois testes

const TEMPO_PAGAMENTO := 60 ## ms de cada cobrança
const TEMPO_LENTO := 1500 ## ms, quando o pagamento está lento
const CICLO_INSTAVEL := 320 ## ms entre o começo de uma falha curta e o da seguinte
const TEMPO_FORA := 150 ## ms que cada falha curta dura

const SEM_PAUSA := 0 ## posição em "opcoes" do ajuste do repetidor
const PAUSAS := [40, 80, 160] ## ms antes de cada nova tentativa

const PRAZO_DISJUNTOR := 200 ## ms de espera por uma resposta
const FALHAS_PARA_ABRIR := 8 ## seguidas
const DESCANSO_DISJUNTOR := 200 ## ms aberto antes de testar de novo

const LIMITE_POR_ENDERECO := 20 ## pedidos por segundo

## vagas: pedidos atendidos ao mesmo tempo
## tempo: milissegundos para atender um pedido
## fila: pedidos que podem esperar; acima disso, o pedido vira erro
## liga_em: tipos que podem receber um fio saindo deste componente
## ajuste: opção que a pessoa escolhe na ficha da peça. A primeira é a que vem escolhida
## numeros: valores que entram, na ordem, no texto técnico
const TIPOS := {
	CLIENTES: {
		"nome": "Clientes", "cor": Color("4a5d73"), "custo": 0,
		"vagas": 0, "tempo": 0, "fila": 0,
		"liga_em": [BALANCEADOR, SERVIDOR, CACHE, LIMITADOR], "muitas_saidas": false,
		"simples": "As pessoas usando a loja pelo celular ou computador. Cada bolinha que sai daqui é um pedido: abrir a página de um produto ou fechar uma compra.",
		"tecnico": "Os clientes conhecem um único endereço, por isso só sai um fio daqui.",
	},
	BALANCEADOR: {
		"nome": "Balanceador", "cor": Color("8a5a9e"), "custo": 20,
		"vagas": 20, "tempo": 2, "fila": 40,
		"liga_em": [SERVIDOR, CACHE], "muitas_saidas": true,
		"simples": "Funciona como quem organiza a fila do mercado: recebe todo mundo e manda cada pedido para um caixa diferente.",
		"tecnico": "Distribui em rodízio (round-robin). Aceita vários fios de saída. No jogo ele nunca cai. Na vida real, ele também precisa de um reserva.",
	},
	SERVIDOR: {
		"nome": "Servidor", "cor": Color("2f7fb8"), "custo": 40,
		"vagas": 4, "tempo": 40, "fila": 12,
		"liga_em": [CACHE, BANCO, PAGAMENTO, REPETIDOR, DISJUNTOR], "muitas_saidas": true,
		"simples": "O computador que roda o programa da loja. Ele monta a resposta de cada pedido, mas só consegue cuidar de alguns por vez. O resto espera na fila.",
		"tecnico": "Não guarda dados, então dá para ter vários iguais. Com um cache e um banco ligados, procura no cache primeiro.",
	},
	CACHE: {
		"nome": "Cache", "cor": Color("d99a1c"), "custo": 30,
		"vagas": 20, "tempo": 3, "fila": 40,
		"liga_em": [SERVIDOR, BALANCEADOR, BANCO], "muitas_saidas": false,
		"simples": "Um bloquinho de anotações rápido. Guarda as respostas já vistas para não precisar buscar tudo de novo. Começa vazio e só ajuda em leituras.",
		"tecnico": "Guarda cada produto depois da primeira busca. Escritas sempre passam direto. Funciona no caminho do banco ou ao lado do servidor (cache-aside). Na vida real, a anotação fica velha quando o preço muda, e é preciso apagá-la ou atualizá-la.",
	},
	BANCO: {
		"nome": "Banco", "cor": Color("2b8a6e"), "custo": 60,
		"vagas": 6, "tempo": 40, "fila": 18,
		"liga_em": [], "muitas_saidas": false,
		"simples": "O banco de dados é o arquivo oficial da loja: produtos, preços e compras. É onde a informação fica guardada de verdade.",
		"tecnico": "Por enquanto a loja usa um só. Dividir ou copiar um banco traz problemas novos, assunto para outros capítulos.",
	},
	VIGIA: {
		"nome": "Vigia", "cor": Color("66701f"), "custo": 10,
		"vagas": 0, "tempo": 0, "fila": 0,
		"liga_em": [BALANCEADOR], "muitas_saidas": false,
		"simples": "Como o gerente que passa de caixa em caixa perguntando “tudo bem?”. Quando um servidor não responde, ele avisa o balanceador para não mandar mais ninguém para lá.",
		"tecnico": "É o health check. Testa cada servidor do balanceador a cada %d ms e o devolve ao rodízio quando ele volta. Testar mais vezes acha a queda antes, mas na vida real um servidor só lento pode parecer morto. O losango nos fios é o teste.",
		"numeros": [INTERVALO_VIGIA],
	},
	PAGAMENTO: {
		"nome": "Pagamento", "cor": Color("a83a78"), "custo": 0,
		"vagas": 40, "tempo": TEMPO_PAGAMENTO, "fila": 40,
		"liga_em": [], "muitas_saidas": false,
		"simples": "A maquininha do cartão. É de outra empresa: a loja pede a cobrança e espera a resposta, sem poder consertar nada do lado de lá.",
		"tecnico": "Serviço externo. Só as compras passam por ele, em cerca de %d ms, antes de ir ao banco. Enquanto espera, o servidor mantém a vaga ocupada: é o quadradinho vazado.",
		"numeros": [TEMPO_PAGAMENTO],
	},
	REPETIDOR: {
		"nome": "Repetidor", "cor": Color("0f7480"), "custo": 10,
		"vagas": 20, "tempo": 2, "fila": 40,
		"liga_em": [DISJUNTOR, PAGAMENTO], "muitas_saidas": false,
		"simples": "Como quem liga de novo quando dá ocupado. Se a cobrança falha, ele tenta outra vez antes de desistir da compra.",
		"tecnico": "São as novas tentativas (retry): até três depois da primeira. Com pausa crescente (backoff), espera %d, %d e %d ms. Na vida real, repetir pode cobrar duas vezes, assunto para outro capítulo. Ele não insiste se o disjuntor desistiu antes.",
		"numeros": [PAUSAS[0], PAUSAS[1], PAUSAS[2]],
		"ajuste": {"nome": "Pausa entre tentativas", "opcoes": ["Sem pausa", "Crescente"]},
	},
	DISJUNTOR: {
		"nome": "Disjuntor", "cor": Color("4b4fb0"), "custo": 10,
		"vagas": 20, "tempo": 2, "fila": 40,
		"liga_em": [REPETIDOR, PAGAMENTO], "muitas_saidas": false,
		"simples": "Como o disjuntor de casa: quando algo vai mal do outro lado, ele desarma. As compras recebem um “agora não dá” na hora, em vez de deixar todo mundo esperando.",
		"tecnico": "Circuit breaker. Espera no máximo %d ms por resposta. Depois de %d falhas seguidas ele abre e recusa tudo. A cada %d ms deixa passar uma compra de teste, e fecha se ela der certo.",
		"numeros": [PRAZO_DISJUNTOR, FALHAS_PARA_ABRIR, DESCANSO_DISJUNTOR],
	},
	LIMITADOR: {
		"nome": "Limitador", "cor": Color("8a5a33"), "custo": 20,
		"vagas": 20, "tempo": 2, "fila": 40,
		"liga_em": [BALANCEADOR, SERVIDOR, CACHE], "muitas_saidas": false,
		"simples": "Como o cartaz “máximo de 3 unidades por cliente”. Quem pede demais é barrado na porta, para sobrar lugar para os outros.",
		"tecnico": "É o rate limiting. Cada endereço pode fazer até %d pedidos por segundo. Clientes ficam bem abaixo disso, e robôs não. Na vida real, pessoas na mesma rede podem dividir um endereço e ser barradas juntas.",
		"numeros": [LIMITE_POR_ENDERECO],
	},
}


## O nome no idioma em uso.
static func nome(tipo: String) -> String:
	return Idiomas.traduzir(TIPOS[tipo].nome)


## A explicação técnica no idioma em uso, com os números no lugar.
static func tecnico(tipo: String) -> String:
	return Idiomas.traduzir(TIPOS[tipo].tecnico) % TIPOS[tipo].get("numeros", [])


## Peças que ocupam o mesmo lugar na saída de um servidor: ele tem um caminho só até o pagamento.
static func papel(tipo: String) -> String:
	return PAGAMENTO if tipo in [REPETIDOR, DISJUNTOR] else tipo


static func capacidade(tipo: String) -> int:
	var d: Dictionary = TIPOS[tipo]
	return 0 if d.tempo == 0 else int(d.vagas * 1000.0 / d.tempo)


static func custo(tipos: Array) -> int:
	return tipos.reduce(func(total: int, tipo: String) -> int: return total + TIPOS[tipo].custo, 0)


## Os componentes lentos, que podem virar gargalo, mostram as vagas e a fila.
static func mostra_vagas(tipo: String) -> bool:
	return tipo in [SERVIDOR, BANCO]


static func recebe_fio(tipo: String) -> bool:
	return tipo not in [CLIENTES, VIGIA]


static func envia_fio(tipo: String) -> bool:
	return not TIPOS[tipo].liga_em.is_empty()


## Devolve "" quando o fio é permitido, ou a explicação de por que não é.
static func motivo_recusa(de: String, para: String) -> String:
	if para in TIPOS[de].liga_em:
		return ""
	if para == CLIENTES:
		return "Os clientes só fazem pedidos. A resposta volta sozinha pelo mesmo fio."
	if para == VIGIA:
		return "O vigia não recebe pedidos. O fio sai dele e vai até o balanceador."
	if de == VIGIA:
		return "O vigia avisa o balanceador, que é quem escolhe o servidor de cada pedido."
	if de == PAGAMENTO:
		return "O pagamento só responde. A resposta volta sozinha pelo mesmo fio."
	if papel(para) == PAGAMENTO and papel(de) != PAGAMENTO:
		return "Quem pede a cobrança é o servidor."
	if de == BANCO:
		return "O banco só responde. A resposta volta sozinha pelo mesmo fio."
	if para == BANCO:
		return BANCO_EXPOSTO
	return Idiomas.traduzir("%s não envia pedidos para %s.") % [nome(de), nome(para)]
