extends Node

static func set_parent(node: Node, parent: Node) -> void:
	if node == null or parent == null:
		return
	
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	
	parent.add_child(node)

static func shuffle_children(node: Node, seed_value: int = -1) -> void:
	if node == null:
		return
	
	var child_count = node.get_child_count()
	if seed_value == -1:
		for i in range(child_count):
			var random_index = randi_range(0, child_count - 1)
			var child = node.get_child(i)
			node.move_child(child, random_index)
	else:
		var rng = RandomNumberGenerator.new()
		rng.seed = seed_value
		for i in range(child_count):
			var random_index = rng.randi_range(0, child_count - 1)
			var child = node.get_child(i)
			node.move_child(child, random_index)

static func get_random_position_inside(control_node: Control, padding: Vector2 = Vector2.ZERO, avoid_positions: Array[Control] = []) -> Vector2:
	var size = control_node.size
	
	var random_x = randf_range(0, size.x - padding.x)
	var random_y = randf_range(0, size.y - padding.y)
	var random_position = control_node.global_position + Vector2(random_x, random_y)
	
	if avoid_positions.is_empty():
		return random_position
	
	var overlaps = true
	var max_iterations = 1000
	var iterations = 0
	
	while overlaps and iterations < max_iterations:
		random_x = randf_range(0, size.x - padding.x)
		random_y = randf_range(0, size.y - padding.y)
		random_position = control_node.global_position + Vector2(random_x, random_y)
		
		overlaps = false
		for avoid_position in avoid_positions:
			var dist = random_position.distance_to(avoid_position.global_position)
			
			if dist <= avoid_position.size.x:
				overlaps = true
				break
		
		iterations += 1
	
	return random_position

static func get_closest_node_of_group_2d(main_node: Node2D, distance: float, group: String, position: Vector2 = Vector2.ZERO) -> Node:
	if position == Vector2.ZERO:
		position = main_node.global_position
	
	var closest_node: Node = null
	var closest_distance = INF
	for node in main_node.get_tree().get_nodes_in_group(group):
		if node is Node2D:
			var distance_f = position.distance_to((node as Node2D).global_position)
			if distance_f < closest_distance and distance_f < distance:
				closest_distance = distance_f
				closest_node = node
	return closest_node

static func get_closest_node_of_group_control(main_node: Control, distance: float, group: String, position: Vector2 = Vector2.ZERO) -> Node:
	if position == Vector2.ZERO:
		position = main_node.global_position
	
	var closest_node: Node = null
	var closest_distance = INF
	for node in main_node.get_tree().get_nodes_in_group(group):
		if node is Control:
			var distance_f = position.distance_to((node as Control).global_position)
			if distance_f < closest_distance and distance_f < distance:
				closest_distance = distance_f
				closest_node = node
	return closest_node

static func get_closest_node_of_group_3d(main_node: Node3D, distance: float, group: String, position: Vector3 = Vector3.ZERO) -> Node:
	if position == Vector3.ZERO:
		position = main_node.global_position
	
	var closest_node: Node = null
	var closest_distance = INF
	for node in main_node.get_tree().get_nodes_in_group(group):
		if node is Node3D:
			var distance_f = position.distance_to((node as Node3D).global_position)
			if distance_f < closest_distance and distance_f < distance:
				closest_distance = distance_f
				closest_node = node
	return closest_node

static func set_as_first_sibling(node: Node) -> void:
	if node == null:
		return
	var parent = node.get_parent()
	if parent == null:
		return
	parent.move_child(node, 0)

static func set_as_last_sibling(node: Node) -> void:
	if node == null:
		return
	var parent = node.get_parent()
	if parent == null:
		return
	parent.move_child(node, parent.get_child_count() - 1)

static func get_sibling_index(node: Node) -> int:
	if node == null:
		return -1
	
	var parent = node.get_parent()
	if parent == null:
		return -1
	
	for i in range(parent.get_child_count()):
		if parent.get_child(i) == node:
			return i
	return -1

static func get_child_index(node: Node) -> int:
	return get_sibling_index(node)

static func get_random_from_array(values: Array) -> Variant:
	if values == null or values.is_empty():
		return null
	
	var index = randi_range(0, values.size() - 1)
	return values[index]

static func get_random_from_array_with_index(values: Array) -> Dictionary:
	var result = {"value": null, "index": -1}
	
	if values == null or values.is_empty():
		return result
	
	var index = randi_range(0, values.size() - 1)
	result["value"] = values[index]
	result["index"] = index
	return result

static func destroy_all_children(node: Node) -> void:
	if node == null:
		return
	
	for child in node.get_children():
		child.queue_free()

static func get_nodes_of_type_from_root(node: Node, type: String) -> Array:
	var root = node.get_tree().root
	var nodes: Array = []
	
	if root == null:
		push_error("Root node is null. Cannot search for nodes.")
		return nodes
	
	for child in root.get_children():
		if child.is_class(type):
			print("Collecting...")
			nodes.append(child)
		else:
			nodes.append_array(get_nodes_of_type(child, type))
	
	return nodes

static func get_nodes_of_type(node: Node, type: String) -> Array:
	var nodes: Array = []
	
	if node == null:
		push_error("Root node is null. Cannot search for nodes.")
		return nodes
	
	for child in node.get_children():
		if child.is_class(type):
			nodes.append(child)
		else:
			nodes.append_array(get_nodes_of_type(child, type))
	
	return nodes
