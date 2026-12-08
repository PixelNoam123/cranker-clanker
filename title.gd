extends Control

const TITLE_MUSIC = preload("res://audio/music/Project Ex - In Orbit (freetouse.com).mp3")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$".".visible = true
	#MusicManager.play_music(TITLE_MUSIC, 1.5)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
