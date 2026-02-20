extends Control

@export var dropArea: Array[DropArea] = []
signal on_pass_signal
signal on_fail_signal

func _ready() -> void:
	await get_tree().process_frame
	load_DropArea()

func load_DropArea():
	dropArea = []
	for n in get_tree().get_nodes_in_group("DropArea"):
		if n is DropArea:
			dropArea.append(n)
	print("Found DropAreas: ", dropArea.size())

func confirm_button() -> void:
	if dropArea.is_empty():
		return
		
		
	var all_true := true
	for area in dropArea:
		var correct : bool = area.is_placed_correctly()
		print("Area: %s, Correct: %s" % [area.name, str(correct)])
		if not correct:
			all_true = false
			break

	if all_true:
		emit_signal("on_pass_signal")
	else:
		emit_signal("on_fail_signal")

	print("Todos posicionados corretamente!" if all_true else "Algum drag'ndrop está errado")
