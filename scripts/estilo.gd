class_name Estilo
extends RefCounted
## Os valores visuais do jogo: cores, fontes, tamanhos e medidas. GUIA-VISUAL.md diz quando usar cada um.
## A cor de cada componente fica em scripts/catalogo.gd.


## Tamanhos de texto, pelo papel de cada um.
class Tamanho:
	const MARCA := 88
	const NUMERO := 34
	const TITULO := 30
	const CAPITULO := 28
	const COMPONENTE := 24
	const PAINEL := 22
	const ORIENTACAO := 20
	const SECAO := 18
	const CORPO := 17
	const TEXTO := 16
	const DETALHE := 15
	const LEGENDA := 14
	const GRAFICO := 13


const FUNDO := Color("f3efe4")
const PAPEL := Color("fbf9f3")
const LINHA := Color("e6dfcd")
const TINTA := Color("1d2b3a")
const SUAVE := Color("5b6675")
const BOM := Color("23745c")
const ERRO := Color("c62f3b")
const LEITURA := Color("2f7fb8")
const ESCRITA := Color("e0662f")
const ROBO := Color("3d4450")
const DESTAQUE := Color("e0662f")
const SOBRE_COR := Color.WHITE
const VAGA_LIVRE := Color(0, 0, 0, 0.28)

const BOTAO := Color("e2dac6")
const BOTAO_SOBRE := Color("d6ccb3")
const BOTAO_APERTADO := Color("bfb498")
const BOTAO_DESLIGADO := Color("ebe5d6")
const TEXTO_DESLIGADO := Color("a39c8a")

const NORMAL: Font = preload("res://fontes/Inter-Regular.otf")
const NEGRITO: Font = preload("res://fontes/Inter-Bold.otf")

const MARGEM := 20
const RAIO_BOTAO := 8
const RAIO_PECA := 10
const RAIO_PAINEL := 12
const LARGURA_FIO := 3.0

static var acao := DESTAQUE.darkened(0.18)
static var fio := TINTA.lightened(0.45)
static var trilho := LINHA.darkened(0.12)
static var veu := Color(TINTA, 0.55)
static var texto_leitura := LEITURA.darkened(0.2)
static var texto_escrita := ESCRITA.darkened(0.25)


## Nome de um componente, na cor dele, sobre o fundo creme.
static func cor_de_titulo(cor: Color) -> Color:
	return cor.darkened(0.25)


## Botão de um componente, com texto branco.
static func cor_de_botao(cor: Color) -> Color:
	return cor.darkened(0.2)


## Botão colorido com o mouse em cima.
static func cor_sobre(cor: Color) -> Color:
	return cor.lightened(0.12)


static func cor_apertada(cor: Color) -> Color:
	return cor.darkened(0.15)
