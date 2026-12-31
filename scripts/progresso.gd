class_name Progresso
extends RefCounted
## O save automático: as fases vencidas e o que a pessoa montou em cada uma.
## Cada fase é uma seção do arquivo, com o caminho dela como nome.

const VENCIDA := "vencida"
const MONTAGEM := "montagem"

static var salvo := "user://progresso.cfg" ## os testes usam outro arquivo


static func vencer(fase: String) -> void:
	_guardar(fase, VENCIDA, true)


static func venceu(fase: String) -> bool:
	return _ler().get_value(fase, VENCIDA, false)


## montagem: o que Quadro.montagem() devolve
static func guardar_montagem(fase: String, montagem: Dictionary) -> void:
	_guardar(fase, MONTAGEM, montagem)


## Vazia quando a pessoa ainda não mexeu na fase.
static func montagem_da(fase: String) -> Dictionary:
	var guardada: Variant = _ler().get_value(fase, MONTAGEM, {})
	return guardada if guardada is Dictionary else {} # o arquivo pode ter sido editado à mão


static func esquecer_montagem(fase: String) -> void:
	_guardar(fase, MONTAGEM, null) # um valor nulo apaga a chave


static func _ler() -> ConfigFile:
	var dados := ConfigFile.new()
	dados.load(salvo) # na primeira vez o arquivo não existe, e tudo começa vazio
	return dados


## Escreve ao lado e troca no fim, para uma queda de energia não estragar o progresso.
static func _guardar(fase: String, chave: String, valor: Variant) -> void:
	var dados := _ler()
	dados.set_value(fase, chave, valor)
	var novo := salvo + ".novo"
	if dados.save(novo) == OK:
		DirAccess.rename_absolute(novo, salvo)
