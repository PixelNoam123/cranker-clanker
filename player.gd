extends CharacterBody2D

@export
var air_gravity: float = 750.0
var uphill_gravity_scale: float = 0.25
var downhill_gravity_scale: float = 1.2
var launch_boost: float = 1.15

var engine_accel: float = 500
var max_engine_speed: float = 1500.0
var rolling_drag: float = 0.1

var was_on_floor: bool = false
var last_velocity: Vector2 = Vector2.ZERO

var screen_width = DisplayServer.window_get_size().x
var screen_height = DisplayServer.window_get_size().y
var map_x = 0
var map_y = 0

var spawnVector = Vector2(400,300)

var tile_map_layer :TileMapLayer

var engine_speed: float = 0.0
var current_belt_speed: float = 0.0

var animationFrame :float = 0

@onready var left_ray: RayCast2D = $LeftWHeelRaycast
@onready var right_ray: RayCast2D = $RightWheelRaycast

var offset_dir := 5

var direction :int = 1

var piston_velocity: Vector2 = Vector2.ZERO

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
	engine_speed = 0.0
	current_belt_speed = 0.0
	$AnimatedSprite2D.rotation = 0
	$"../../UI/Game/MarginContainer/VBoxContainer/Control/Crank".switch_cooldown=0
func _ready() -> void:
	tile_map_layer = $"../TileMapLayer"
	reset()

func _physics_process(delta: float) -> void:
	if Variables.crankLevel == 11:
		direction *= -1
		Variables.crankLevel = 10
	
	if piston_velocity != Vector2.ZERO:
		velocity += piston_velocity
		velocity.x /= 1.05
		piston_velocity = Vector2.ZERO
		was_on_floor = false	
	elif is_on_floor():
		var floor_normal := get_floor_normal()
		var surface_right := Vector2(floor_normal.y, -floor_normal.x)
		var slope_dir := surface_right
		
		$".".rotation = move_toward($".".rotation, -slope_dir.y - deg_to_rad(offset_dir), delta * 4)
		if slope_dir.x * Variables.direction < 0:
			slope_dir = -slope_dir

		engine_speed += engine_accel * delta * Variables.crankLevel * direction
		engine_speed *= 0.925

		velocity = (slope_dir * engine_speed)
		velocity.x += current_belt_speed
		
		last_velocity = velocity
		was_on_floor = true
	else:
		$AnimatedSprite2D.rotation -= $AnimatedSprite2D.rotation * delta
		if was_on_floor:
			velocity = last_velocity
			if velocity.y < -50.0:
				velocity.y *= launch_boost
			was_on_floor = false
		
		velocity.y += air_gravity * delta
		
	var zoomFactor = pow(velocity.length(), 0.5) / 100.0
	$Camera2D.zoom.x = move_toward($Camera2D.zoom.x, 1.0 - zoomFactor, delta / 10)
	$Camera2D.zoom.y = move_toward($Camera2D.zoom.y, 1.0 - zoomFactor, delta / 10)

	#strech player
	$AnimatedSprite2D.scale.x = (1-min(abs(velocity.y*0.001),0.2))*direction
	$AnimatedSprite2D.scale.y =1+min(abs(velocity.y*0.001),0.2)
	
	#rotate cone
	$AnimatedSprite2D/cone.rotation=deg_to_rad(-abs(velocity.x/30)) +sin(Time.get_ticks_msec()*delta/4)/5000*abs(velocity.x)
	
	move_and_slide()
	
	current_belt_speed = 0.0
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		if collision.get_collider() == tile_map_layer:
			var coords := tile_map_layer.get_coords_for_body_rid(collision.get_collider_rid())
			var tile_data := tile_map_layer.get_cell_tile_data(coords)
			var alt := tile_map_layer.get_cell_alternative_tile(coords)

			if tile_data:
				if alt & TileSetAtlasSource.TRANSFORM_FLIP_H:
					current_belt_speed = -tile_data.get_custom_data("conveyor_speed")
				else:
					current_belt_speed = tile_data.get_custom_data("conveyor_speed")
				if tile_data.get_custom_data("is_piston"):
					var piston_fps: float = tile_data.get_custom_data("piston_speed")
					$"../TileMapLayer".trigger_tile_animation(coords, piston_fps)
					piston_velocity = collision.get_normal() * piston_fps * launch_boost/1.5


func _on_timer_11_crank_timeout() -> void:
	Variables.direction = 1
