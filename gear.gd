class_name GearHazard
extends CharacterBody2D
var gear_point :Vector2
var og_postion :Vector2
var vector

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
	var middle :Vector2= (og_postion+gear_point)/2
	var vector = gear_point-middle
	global_position=middle+vector*sin(Time.get_ticks_msec()/400.0)
	$Sprite2D.rotation+=deg_to_rad(400)*delta
