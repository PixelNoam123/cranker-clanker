extends CharacterBody2D

func _ready() -> void:
	add_to_group("gear_points")
	$Sprite2D.visible=false
