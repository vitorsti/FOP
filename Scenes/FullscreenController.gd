extends Node

@export var fullscreenEnabled: bool = true

func _ready() -> void:
	if fullscreenEnabled:
		show_button()
	else:
		hide_button()
	
func show_button():
	if OS.has_feature("web"):
		JavaScriptBridge.eval("ShowFullscreenButton()")

func hide_button():
	if OS.has_feature("web"):
		JavaScriptBridge.eval("HideFullscreenButton()")

func set_fullscreen(value: bool):
	if OS.has_feature("web"):
		var v = "true" if value else "false"
		JavaScriptBridge.eval("SetFullscreen(%s)" % v)
