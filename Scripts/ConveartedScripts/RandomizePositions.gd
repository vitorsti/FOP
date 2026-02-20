extends Node

@export var randomize_parent: Control
@export var controls_to_randomize: Array[Control]

func _ready() -> void:
	var controls_array: Array[Node] = []
	controls_array.append_array(controls_to_randomize)
	
	shuffle_randomizer_parent()
	shuffle_randomizer(controls_array)

func shuffle_randomizer_parent() -> void:
	if randomize_parent == null:
		return
	
	var array = randomize_parent.get_children()
	shuffle_randomizer(array)

func shuffle_randomizer(nodes: Array[Node]) -> void:
	if nodes == null or nodes.is_empty():
		return
	
	var rng = RandomNumberGenerator.new()
	var positions: Array[Vector2] = []
	
	# Store original positions
	for i in range(nodes.size()):
		positions.append((nodes[i] as Control).global_position)
	
	# Shuffle positions
	for i in range(positions.size()):
		var j = rng.randi_range(i, positions.size() - 1)
		var temp = positions[i]
		positions[i] = positions[j]
		positions[j] = temp
	
	# Apply shuffled positions
	for i in range(nodes.size()):
		(nodes[i] as Control).global_position = positions[i]
