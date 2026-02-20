extends Control
class_name DropArea

@export var Enabled := true
@export var maxDropCount := 1
@export var onDropReset := false

@export var allowAnyDrop := false
@export var dropKey := ""
@export var dropPlacement: Control

var current_drop_count := 0
var draggables_in: Array = []

func _ready():
	add_to_group("DropArea")
	if dropPlacement == null:
		dropPlacement = self

func can_snap(drag_ui, allow_reset := true) -> bool:
	if drag_ui == null or not Enabled:
		return false

	if (onDropReset and allow_reset) or allowAnyDrop:
		return true

	if maxDropCount > 0 and current_drop_count >= maxDropCount:
		return false

	if dropKey == "" or drag_ui.dropKey.to_lower() == dropKey.to_lower():
		return true

	return false

func try_drop(drag_ui, allow_reset := true) -> bool:
	if not can_snap(drag_ui, allow_reset):
		return false

	if onDropReset and allow_reset:
		unset_drops()

	current_drop_count += 1
	draggables_in.append(drag_ui)
	return true

func unset_drops():
	for d in draggables_in:
		d.unset_drop(self)
	draggables_in.clear()
	current_drop_count = 0

func unset_drop(drag_ui):
	if draggables_in.has(drag_ui):
		draggables_in.erase(drag_ui)
		current_drop_count = max(current_drop_count - 1, 0)
