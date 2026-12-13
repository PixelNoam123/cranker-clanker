class_name GearHazard
extends CharacterBody2D
var gear_point :Vector2
var og_postion :Vector2
var vector


var rotation_speed_deg: float = 400.0

var _phase: float = 0.0
const BASE_FREQUENCY: float = 1000.0 / 400.0

func _ready() -> void:
	call_deferred("_snap_to_closest_point")
	og_postion=global_position

func _snap_to_closest_point() -> void:
	var closest_distance: float = INF
	var found_point: bool = false

	for i in get_parent().get_children():
		if i.is_in_group("gear_points"):
			var distance: float = global_position.distance_to(i.global_position)
			if distance < closest_distance:
				closest_distance = distance
				gear_point = i.global_position
				found_point = true

func _process(delta: float) -> void:
	var middle: Vector2 = (og_postion + gear_point) / 2.0
	var vector: Vector2 = gear_point - middle

	# Advance phase smoothly using delta so changing move_speed never snaps position
	_phase += delta * BASE_FREQUENCY * Variables.move_speed
	global_position = middle + vector * sin(_phase)

	$Sprite2D.rotation += deg_to_rad(rotation_speed_deg) * delta
