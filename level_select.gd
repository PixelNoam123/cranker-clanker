extends Control
var button_scene:PackedScene=preload("res://button.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(0,5):
		var button = button_scene.instantiate()
		$VBoxContainer/HBoxContainer.add_child(button)
		button.get_children()[0].text=str(i)
	for i in range(5,10):
		var button = button_scene.instantiate()
		$VBoxContainer/HBoxContainer2.add_child(button)
		button.get_children()[0].text=str(i)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
