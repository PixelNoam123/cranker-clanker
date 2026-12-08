extends CharacterBody2D

@export
var air_gravity: float = 750.0
var uphill_gravity_scale: float = 0.25
var downhill_gravity_scale: float = 1.2
var launch_boost: float = 1.15 

var engine_accel: float = 100
var max_engine_speed: float = 800.0
var rolling_drag: float = 0.1

var was_on_floor: bool = false
var last_slope_velocity: Vector2 = Vector2.ZERO

var screen_width = DisplayServer.window_get_size().x
var screen_height = DisplayServer.window_get_size().y
var map_x = 0
var map_y = 0

var spawnVector = Vector2(400,300)

var offsetDir := 5

func _on_hazard_hurt_box_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body is TileMapLayer:
		var tile_coords: Vector2i = body.get_coords_for_body_rid(body_rid)
		var tile_data: TileData = body.get_cell_tile_data(tile_coords)
		if tile_data and tile_data.get_custom_data("is_dangerous"):
			reset()
	elif body is Hazard:
		reset()
				

func reset() -> void:
	map_x = 0
	position = spawnVector
	velocity = Vector2.ZERO

func _on_ready() -> void:
	reset()

func _physics_process(delta: float) -> void:
	
	if is_on_floor():
		var floor_normal := get_floor_normal()
		var slope_dir := Vector2(floor_normal.y, -floor_normal.x)
		$".".rotation = -slope_dir.y - deg_to_rad(offsetDir)
		if slope_dir.x * Variables.direction < 0:
			slope_dir = -slope_dir

		var speed := velocity.length()
		
		#var slope_gravity := Vector2(0, air_gravity).dot(slope_dir)
		#if slope_gravity < 0:
		#	speed += slope_gravity / * uphill_gravity_scale * delta
		#else:
		#	speed += slope_gravity / * downhill_gravity_scale * delta

		if speed < max_engine_speed:
			speed = move_toward(speed, max_engine_speed, engine_accel * delta * Variables.crankLevel)
		else:
			speed = move_toward(speed, 0.0, rolling_drag * 100.0 * delta)

		velocity = slope_dir * max(speed, 0.0)
		last_slope_velocity = velocity
		was_on_floor = true
	else:
		$".".rotation -= $".".rotation * delta
		if was_on_floor:
			velocity = last_slope_velocity
			if velocity.y < -50.0:
				velocity.y *= launch_boost
			was_on_floor = false
		
		velocity.y += air_gravity * delta

	move_and_slide()
