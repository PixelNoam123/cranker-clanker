extends TextureButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print($Label.text)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	if $Label.text!="1":
		get_tree().change_scene_to_file("res://level"+$Label.text+".tscn")
	else:
		get_tree().change_scene_to_file("res://game.tscn")
