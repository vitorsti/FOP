extends Control
class_name DraggableUI

@export var Enabled := true

@export_group("Settings")
@export var initializeOnReady := true
@export var resetPositionOnRelease := true

@export_subgroup("Smooth Movement")
@export var smoothMovement := true
@export var smoothMovementSpeed := 12.0

@export_subgroup("Drag&Drop")
@export var allowDragAndDrop := true
@export var dropStyle := DropStyle.MATCH_SIZE
@export var dropSize := Vector2.ZERO
@export var dropAtStart := false
@export var disableOnDropSuccesfull := false
@export var dropKey := ""

enum DropStyle { STATIC, MATCH_SIZE, SPECIFIC_SIZE }

var is_dragging := false
var is_hovering := false
var is_animating := false

var start_size: Vector2
var start_pivot_global: Vector2
var target_pivot_global: Vector2

var dropped_on: DropArea
var dragging_tween: Tween

# ----------------------------------------------------

func _ready():
	if initializeOnReady:
		initialize()

	if dropAtStart and allowDragAndDrop:
		drop()

func initialize():
	start_size = size
	recalc_pivot()

	start_pivot_global = get_global_pivot(self)
	target_pivot_global = start_pivot_global

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# ----------------------------------------------------

func _process(delta):
	if not Enabled or not is_dragging or is_animating:
		return

	target_pivot_global = get_viewport().get_mouse_position()

	move_object(delta)

func move_object(delta):
	var target_top_left = target_pivot_global - pivot_offset * scale

	if smoothMovement:
		global_position = global_position.lerp(
			target_top_left,
			smoothMovementSpeed * delta
		)
	else:
		global_position = target_top_left

# ----------------------------------------------------

func start_drag():
	if is_animating:
		return

	is_dragging = true

	if dragging_tween:
		dragging_tween.kill()

	if dropped_on != null:
		dropped_on.unset_drop(self)
		dropped_on = null

	UpdateSizeReset()
	recalc_pivot()

	start_pivot_global = get_global_pivot(self)
	z_index = 999

# ----------------------------------------------------

func drop():
	if is_animating:
		return

	is_dragging = false

	var closest_drop = find_closest_drop()
	if closest_drop == null:
		return_to_start()
		return

	closest_drop.try_drop(self)
	dropped_on = closest_drop

	var target = closest_drop.dropPlacement

	var final_size = (
		target.size if dropStyle == DropStyle.MATCH_SIZE else dropSize
	)
	var final_pivot = final_size / 2
	var final_pivot_global = get_global_pivot(target)
	var final_top_left = final_pivot_global - final_pivot * scale

	if dragging_tween:
		dragging_tween.kill()

	is_animating = true

	dragging_tween = create_tween()
	dragging_tween.set_parallel(true)
	dragging_tween.set_trans(Tween.TRANS_QUAD)
	dragging_tween.set_ease(Tween.EASE_OUT)

	dragging_tween.tween_property(self, "size", final_size, 0.25)
	dragging_tween.tween_property(self, "global_position", final_top_left, 0.25)

	dragging_tween.tween_callback(func():
		pivot_offset = final_pivot
		target_pivot_global = final_pivot_global
		is_animating = false
	)

	if disableOnDropSuccesfull:
		Enabled = false

# ----------------------------------------------------

func return_to_start():
	var final_top_left = start_pivot_global - pivot_offset * scale

	if dragging_tween:
		dragging_tween.kill()

	is_animating = true

	dragging_tween = create_tween()
	dragging_tween.set_trans(Tween.TRANS_QUAD)
	dragging_tween.set_ease(Tween.EASE_OUT)
	dragging_tween.tween_property(self, "global_position", final_top_left, 0.25)
	dragging_tween.tween_callback(func():
		is_animating = false
	)

# ----------------------------------------------------

func UpdateSizeReset():
	if dragging_tween:
		dragging_tween.kill()

	dragging_tween = create_tween()
	dragging_tween.tween_property(self, "size", start_size, 0.15)
	dragging_tween.tween_callback(recalc_pivot)

# ----------------------------------------------------

func find_closest_drop() -> DropArea:
	var this_rect = Rect2(global_position, size)
	var this_center = this_rect.get_center()

	var closest: DropArea = null
	var min_dist := INF

	for node in get_tree().get_nodes_in_group("DropArea"):
		if node is DropArea:
			var area = node as DropArea
			if area.can_snap(self):
				var rect = Rect2(area.global_position, area.size)
				if this_rect.intersects(rect):
					var center = rect.get_center()
					var dist = this_center.distance_to(center)
					if dist < min_dist:
						min_dist = dist
						closest = area

	return closest

# ----------------------------------------------------

func recalc_pivot():
	pivot_offset = size / 2

func get_global_pivot(control: Control) -> Vector2:
	return control.global_position + control.pivot_offset * control.scale

# ----------------------------------------------------

func _on_mouse_entered():
	is_hovering = true

func _on_mouse_exited():
	is_hovering = false

func _input(event):
	if not Enabled:
		return

	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if e.button_index == MOUSE_BUTTON_LEFT:
			if is_dragging and e.is_released():
				drop()
			elif is_hovering and e.is_pressed():
				start_drag()

# ----------------------------------------------------

func unset_drop(drop_area: DropArea):
	if dropped_on == drop_area:
		dropped_on = null
		UpdateSizeReset()
		target_pivot_global = start_pivot_global
