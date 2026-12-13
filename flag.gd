extends Area2D
@onready var level = get_tree().current_scene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(level.name)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	print(level.name)
	if level.name!="game":
		var level_num_bad :String=str(level.name)
		var level_num =int(level_num_bad[5])
		get_tree().change_scene_to_file("res://level"+str(level_num+1)+".tscn")
	else:
		get_tree().change_scene_to_file("res://level2.tscn")
