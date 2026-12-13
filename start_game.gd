extends TextureButton

func _on_pressed() -> void:
	Variables.can_crank11 = true
	get_tree().change_scene_to_file("res://level_select.tscn")
