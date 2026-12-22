class_name Eventos
extends RefCounted
## Eventos de mouse prontos para simular o que a pessoa faria.


static func clique(pos: Vector2, apertar: bool, qual := MOUSE_BUTTON_LEFT, duplo := false) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.global_position = pos
	e.button_index = qual
	e.pressed = apertar
	e.double_click = duplo
	return e
