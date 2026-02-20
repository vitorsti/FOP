extends Node

@export var screenDisplay: TextureRect
@export var images: Array[Texture2D]

signal  on_reach_final_screen
signal  on_reach_initial_screen

var index: int = 0

func Next() -> void:

	if (index==(images.size()-1)):
		on_reach_final_screen.emit()
		return
	
	index += 1

	SetImage() 

func  Previous() -> void:

	if(index==0):
		on_reach_initial_screen.emit()
		return
	
	index -=1
	
	SetImage()

func SetImage() -> void:
	
	if(images.size()>0):
		screenDisplay.texture = images[index]
	else:
		printerr("Images is empty")

