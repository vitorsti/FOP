extends Node

@export var good: Control
@export var bad: Control

func trigger_modal(value: bool) -> void:
	if value:
		good.visible = true
	else:
		bad.visible = true

func hide_modal(value: bool) -> void:
	if value:
		good.visible = false
	else:
		bad.visible = false
