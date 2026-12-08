class_name Hazard
extends CharacterBody2D

var air_gravity: float = 750.0
var uphill_gravity_scale: float = 0.25
var downhill_gravity_scale: float = 1.2
var launch_boost: float = 1.15 
var rolling_drag: float = 0.1

var direction: float = 1.0
var was_on_floor: bool = false
var last_slope_velocity: Vector2 = Vector2.ZERO
var rotation_acceleration :float = 0

func _physics_process(delta: float) -> void:
	if is_on_floor():
		var floor_normal := get_floor_normal()
		var slope_dir := Vector2(floor_normal.y, -floor_normal.x)
		$".".rotation = -slope_dir.y
		if slope_dir.x * direction < 0:
			slope_dir = -slope_dir

		var speed := velocity.length()
		
		var slope_gravity := Vector2(0, air_gravity).dot(slope_dir)
		if slope_gravity < 0:
			speed += slope_gravity * uphill_gravity_scale * delta
		else:
			speed += slope_gravity * downhill_gravity_scale * delta

		speed = move_toward(speed, 0.0, rolling_drag * 100.0 * delta)

		velocity = slope_dir * max(speed, 0.0)
		last_slope_velocity = velocity
		was_on_floor = true
	else:
		#rotation_acceleration += 
		$".".rotation += (180 - rad_to_deg($".".rotation)) / 20 * delta
		if was_on_floor:
			velocity = last_slope_velocity
			if velocity.y < -50.0:
				velocity.y *= launch_boost
			was_on_floor = false
		
		velocity.y += air_gravity * delta
		
	var prev_pos := position
	move_and_slide()
	var moved := position - prev_pos
	
