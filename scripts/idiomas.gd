class_name Idiomas
extends RefCounted
## Os idiomas do jogo, a escolha da pessoa e a tradução dos textos.
## O código é escrito em português. As traduções ficam em traducoes/*.po, e um texto
## sem tradução aparece em português.

const PADRAO := "en" ## quando o jogo não fala o idioma do sistema
const LISTA := [
	{"codigo": "pt", "nome": "Português", "decimal": ","},
	{"codigo": "en", "nome": "English", "decimal": "."},
	{"codigo": "es", "nome": "Español", "decimal": ","},
]
const SECAO := "jogo"
const CHAVE := "idioma"

static var preferencias := "user://preferencias.cfg" ## os testes usam outro arquivo


## Usa o idioma escolhido antes ou, na primeira vez, o do sistema.
static func iniciar() -> void:
	var salvas := ConfigFile.new()
	salvas.load(preferencias) # na primeira vez o arquivo não existe, e vale o idioma do sistema
	TranslationServer.set_locale(mais_proximo(salvas.get_value(SECAO, CHAVE, OS.get_locale())))


static func escolher(codigo: String) -> void:
	TranslationServer.set_locale(codigo)
	var salvas := ConfigFile.new()
	salvas.load(preferencias)
	salvas.set_value(SECAO, CHAVE, codigo)
	salvas.save(preferencias)


## Posição em LISTA do idioma em uso.
static func atual() -> int:
	return maxi(0, _codigos().find(_lingua(TranslationServer.get_locale())))


## "pt_PT" vira "pt". O que não está na lista vira o padrão.
static func mais_proximo(localidade: String) -> String:
	var lingua := _lingua(localidade)
	return lingua if lingua in _codigos() else PADRAO


## O mesmo que tr(), para as classes que não são telas.
static func traduzir(texto: String) -> String:
	return TranslationServer.translate(texto)


## Troca o ponto do número pelo separador do idioma.
static func decimal(numero: String) -> String:
	return numero.replace(".", LISTA[atual()].decimal)


static func _lingua(localidade: String) -> String:
	return localidade.get_slice("_", 0)


static func _codigos() -> Array:
	return LISTA.map(func(i: Dictionary) -> String: return i.codigo)
