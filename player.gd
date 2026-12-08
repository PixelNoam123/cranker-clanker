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

var x_speed :float = 0
var y_speed :float = 0

var sprite_scale :Vector2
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
	var sprite_scale = $AnimatedSprite2D.scale
	reset()

func _physics_process(delta: float) -> void:
	
	y_speed+=air_gravity*delta
	#finds slopes direction
	if is_on_floor():
		y_speed=0
		var floor_normal := get_floor_normal()
		var slope_dir := Vector2(floor_normal.y, -floor_normal.x)
		$".".rotation = -slope_dir.y - deg_to_rad(offsetDir)
		if slope_dir.x * Variables.direction < 0:
			slope_dir = -slope_dir
	x_speed =(Variables.crankLevel*0.5+2)*100
		
	

	$".".rotation -= $".".rotation * delta
	velocity = Vector2(x_speed,y_speed)
	
	
	$AnimatedSprite2D.scale = Vector2(1-min(abs(y_speed*0.001),0.4),1+min(abs(y_speed*0.001),0.4))

	move_and_slide()
