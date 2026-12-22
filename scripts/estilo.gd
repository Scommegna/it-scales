class_name Estilo
extends RefCounted
## Cores e fontes do jogo. A cor de cada componente fica em scripts/catalogo.gd.

const FUNDO := Color("f3efe4")
const PAPEL := Color("fbf9f3")
const LINHA := Color("e6dfcd")
const TINTA := Color("1d2b3a")
const SUAVE := Color("5b6675")
const BOM := Color("23745c")
const ERRO := Color("c62f3b")
const LEITURA := Color("2f7fb8")
const ESCRITA := Color("e0662f")
const DESTAQUE := Color("e0662f")

const NORMAL: Font = preload("res://fontes/Inter-Regular.otf")
const NEGRITO: Font = preload("res://fontes/Inter-Bold.otf")

static var acao := DESTAQUE.darkened(0.18) ## botão principal e capítulo que dá para jogar
static var fio := TINTA.lightened(0.45)
