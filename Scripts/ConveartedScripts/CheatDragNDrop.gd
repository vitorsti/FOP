extends Node

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var input_key = event as InputEventKey
		if input_key.pressed and not input_key.is_echo() and input_key.keycode == KEY_INSERT:
			cheat()

func cheat() -> void:
	var draggable_uis = get_nodes_with_script_from_root("DraggableUI.gd")
	var drop_areas = get_nodes_with_script_from_root("DropArea.gd")
	
	if draggable_uis.is_empty() or drop_areas.is_empty():
		push_error("No DraggableUI or DropArea nodes found in the scene.")
		return
	
	print("Collected Draggable: %d or DropArea: %d" % [draggable_uis.size(), drop_areas.size()])
	
	for drop_area in drop_areas:
		drop_area.unset_drops()
	
	for draggable_ui in draggable_uis:
		for drop_area in drop_areas:
			var keep_drop = drop_area.allowAnyDrop
			
			drop_area.allowAnyDrop = false
			
			if draggable_ui.dropKey == drop_area.dropKey:
				draggable_ui.drop_on_area(drop_area, false)
			
			drop_area.allowAnyDrop = keep_drop

func get_nodes_with_script_from_root(script_name: String) -> Array:
	var root = get_tree().root
	var nodes: Array = []
	
	if root == null:
		push_error("Root node is null. Cannot search for nodes.")
		return nodes
	
	for child in root.get_children():
		nodes.append_array(get_nodes_with_script_recursive(child, script_name))
	
	return nodes

func get_nodes_with_script_recursive(node: Node, script_name: String) -> Array:
	var nodes: Array = []
	
	if node == null:
		return nodes
	
	var node_script = node.get_script()
	if node_script != null:
		var script_path = node_script.resource_path
		if script_path.ends_with(script_name):
			nodes.append(node)
	
	for child in node.get_children():
		nodes.append_array(get_nodes_with_script_recursive(child, script_name))
	
	return nodes
