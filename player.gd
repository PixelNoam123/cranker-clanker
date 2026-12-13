extends CharacterBody2D

var air_gravity: float = 750.0
var uphill_gravity_scale: float = 0.25
var downhill_gravity_scale: float = 1.2
var launch_boost: float = 1.3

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
@onready var level = get_tree().current_scene
var tile_map_layer :TileMapLayer

var engine_speed: float = 0.0
var current_belt_speed: float = 0.0

var animation_frame :float = 0

@onready var left_ray: RayCast2D = $LeftWHeelRaycast
@onready var right_ray: RayCast2D = $RightWheelRaycast

var offset_dir := 5

var direction :int = 1

var piston_velocity: Vector2 = Vector2.ZERO

var active_conveyors: Dictionary = {}

var piston_launch_timer: float = 0.0

var _cone_phase: float = 0.0

var targetMoveSpeed :float = 1.0

var piston_launch:float=0



func _on_hazard_hurt_box_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body is TileMapLayer:
		var tile_coords: Vector2i = body.get_coords_for_body_rid(body_rid)
		var tile_data: TileData = body.get_cell_tile_data(tile_coords)
		if tile_data and tile_data.get_custom_data("is_dangerous"):
			get_tree().reload_current_scene()
	elif body is SpikeHazard or body is GearHazard:
		get_tree().reload_current_scene()
		

func _on_trigger_box_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body is TileMapLayer:
		var tile_map_coords: Vector2i = body.get_coords_for_body_rid(body_rid)
		var tile_local_coords: Vector2 = body.map_to_local(tile_map_coords)
		var tile_global_coords: Vector2 = body.to_global(tile_local_coords)
		var tile_data: TileData = body.get_cell_tile_data(tile_map_coords)
		var alt_id: int = body.get_cell_alternative_tile(tile_map_coords)
		if tile_data:
			if tile_data.get_custom_data("is_piston"):
				var piston_fps: float = tile_data.get_custom_data("piston_speed")
				var launch_normal: Vector2 = get_tile_facing_direction(body, tile_map_coords)
				var to_body: Vector2 = (global_position - tile_global_coords).normalized()
				if to_body.dot(launch_normal) > 0.4:
					body.trigger_tile_animation(tile_map_coords, piston_fps)
				piston_launch=800
			var belt_speed: float = tile_data.get_custom_data("conveyor_speed")
			if belt_speed != 0.0:
				active_conveyors[body_rid] = -belt_speed if alt_id and TileSetAtlasSource.TRANSFORM_FLIP_H else belt_speed
func _on_down_piston_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body is TileMapLayer:
		var tile_map_coords: Vector2i = body.get_coords_for_body_rid(body_rid)
		var tile_local_coords: Vector2 = body.map_to_local(tile_map_coords)
		var tile_global_coords: Vector2 = body.to_global(tile_local_coords)
		var tile_data: TileData = body.get_cell_tile_data(tile_map_coords)
		var alt_id: int = body.get_cell_alternative_tile(tile_map_coords)
		if tile_data:
			if tile_data.get_custom_data("is_piston"):
				var piston_fps: float = tile_data.get_custom_data("piston_speed")
				var launch_normal: Vector2 = get_tile_facing_direction(body, tile_map_coords)
				var to_body: Vector2 = (global_position - tile_global_coords).normalized()
				if to_body.dot(launch_normal) > 0.4:
					body.trigger_tile_animation(tile_map_coords, piston_fps)
				piston_launch=-800

func _on_trigger_box_body_shape_exited(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if active_conveyors.has(body_rid):
		active_conveyors.erase(body_rid)



func get_tile_facing_direction(layer: TileMapLayer, coords: Vector2i) -> Vector2:
	var alt_id: int = layer.get_cell_alternative_tile(coords)
	var dir := Vector2.UP # (0, -1)
	if alt_id & TileSetAtlasSource.TRANSFORM_TRANSPOSE:
		dir = Vector2(dir.y, dir.x)
	if alt_id & TileSetAtlasSource.TRANSFORM_FLIP_H:
		dir.x = -dir.x
	if alt_id & TileSetAtlasSource.TRANSFORM_FLIP_V:
		dir.y = -dir.y
	return dir

func reset() -> void:
	map_x = 0
	position = spawnVector
	velocity = Vector2.ZERO
	engine_speed = 0.0
	piston_velocity = Vector2.ZERO
	piston_launch_timer = 0.0
	active_conveyors.clear()
	$AnimatedSprite2D.rotation = 0
	$"../../UI/Game/MarginContainer/VBoxContainer/Control/Crank".switch_cooldown = 0
	direction = 1

	
func _ready() -> void:
	tile_map_layer = $"../TileMapLayer"
	reset()

func _physics_process(delta: float) -> void:
	var move_scale: float = Variables.move_speed
	var scaled_delta: float = delta * move_scale

	if Variables.crankLevel == 11:
		direction *= -1
		Variables.crankLevel = 10

	if piston_launch_timer > 0.0:
		piston_launch_timer -= scaled_delta
	
	engine_speed += engine_accel * scaled_delta * Variables.crankLevel * direction
	engine_speed *= pow(0.925, move_scale)

	if piston_velocity != Vector2.ZERO:
		velocity += piston_velocity
		velocity.x /= 1.5
		engine_speed = velocity.x
		piston_velocity = Vector2.ZERO
		was_on_floor = false
		piston_launch_timer = 0.15
		floor_snap_length = 0.0
	elif is_on_floor() and piston_launch_timer <= 0.0:
		floor_snap_length = 1.0
		var floor_normal := get_floor_normal()
		var surface_right := Vector2(floor_normal.y, -floor_normal.x)
		var slope_dir := surface_right
		$".".rotation = move_toward($".".rotation, -slope_dir.y - deg_to_rad(offset_dir)*direction, scaled_delta * 4)
		if slope_dir.x * Variables.direction < 0:
			slope_dir = -slope_dir
		var current_belt_speed: float = active_conveyors.values().back() if not active_conveyors.is_empty() else 0.0
		velocity = (slope_dir * engine_speed)
		velocity.x += current_belt_speed
		if piston_launch!=0:
			velocity.y=-piston_launch
			piston_launch=0
		last_velocity = velocity
		was_on_floor = true
	else:
		if $".".rotation!=0:
			$".".rotation-=$".".rotation*scaled_delta/5
		velocity.x = engine_speed
		if was_on_floor:
			velocity = last_velocity
			if velocity.y < -50.0:
				velocity.y *= launch_boost
			was_on_floor = false
		velocity.y += air_gravity * scaled_delta
	if is_on_ceiling():
		velocity.y=0
		piston_launch=0
	if piston_launch!=0:
		velocity.y=-piston_launch
		piston_launch=0
	var saved_velocity := velocity
	velocity *= move_scale
	
	move_and_slide()
	velocity = saved_velocity
	
	if level.name!="game":
		if level.name!="level10":
			var level_num_bad :String=str(level.name)
			var level_num =int(level_num_bad[5])
			$"../../UI".get_child(0).get_child(0).text="level "+str(level_num)
		else:
			$"../../UI".get_child(0).get_child(0).text="level 10"
	else:
		$"../../UI".get_child(0).get_child(0).text="level 1"
	
		
	
	animation_frame = fmod((animation_frame + (Variables.crankLevel / 10.0) * move_scale), $AnimatedSprite2D.sprite_frames.get_frame_count($AnimatedSprite2D.animation))
	$AnimatedSprite2D.frame = floori(animation_frame)  
	
	var zoomFactor = pow(velocity.length(), 0.5) / 100.0
	$Camera2D.zoom.x = move_toward($Camera2D.zoom.x, 1.0 - zoomFactor, delta / 10)
	$Camera2D.zoom.y = move_toward($Camera2D.zoom.y, 1.0 - zoomFactor, delta / 10)

	#strech player
	$AnimatedSprite2D.scale.x = (1-min(abs(velocity.y*0.001),0.2))*direction
	$AnimatedSprite2D.scale.y =1+min(abs(velocity.y*0.001),0.2)
	
	#rotate cone
	_cone_phase += scaled_delta * 2.5
	$AnimatedSprite2D/cone.rotation=deg_to_rad(-Variables.crankLevel*2) +sin(_cone_phase)/5000*abs(Variables.crankLevel*100)
	
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("escape"):
		get_tree().change_scene_to_file("res://title.tscn")
		
	if get_tree().current_scene.scene_file_path == "res://game.tscn":
		$"../../UI/Game/Instructions".visible = true
		Variables.can_crank11 = false
		if position.x < 1500:
			$"../../UI/Game/Instructions".text = "Lets start! Set your crank level to 7 to move fast. \n to crank it up, simply drag the edge of the knob"
			if Variables.crankLevel != 7:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 1500 and position.x < 3750:
			$"../../UI/Game/Instructions".text = "Set your crank level to 9 to jump over the spikes!"
			if Variables.crankLevel != 9:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 3750 and position.x < 4500:
			$"../../UI/Game/Instructions".text = "Set your crank level to 6 to slow down a bit.\n And skip between the gear!"
			if Variables.crankLevel != 6:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 4500 and position.x < 5000:
			$"../../UI/Game/Instructions".text = "Slow down to 3. \n So you dont accidentally overshoot the piston!"
			if Variables.crankLevel != 3:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 5000 and position.x < 5900:
			$"../../UI/Game/Instructions".text = "Speed up just to 6, \n so you get over the gears and wont overspeed"
			if Variables.crankLevel != 6:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 5900 and position.x < 6660 and position.y < 200:
			$"../../UI/Game/Instructions".text = "Speed up to 8! \n to trip over the edge and jump across the spikes!"
			if Variables.crankLevel != 8:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 6660 and position.x < 7000 and position.y < 1000:
			Variables.can_crank11 = true
			$"../../UI/Game/Instructions".text = "Set crank to 11 to switch direction and then \n switch to 1 to slow down!"
			if direction != -1 or Variables.crankLevel != 1:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		elif position.x > 5900 and position.x < 7000 and position.y > 200:
			$"../../UI/Game/Instructions".text = "Set crank to 7 to speed back up."
			if Variables.crankLevel != 7:
				targetMoveSpeed = 0
			else:
				targetMoveSpeed = 1
		else:
			$"../../UI/Game/Instructions".text = ""
			targetMoveSpeed = 1

		Variables.move_speed += ((targetMoveSpeed - Variables.move_speed) * 5) * delta
	else:
		Variables.can_crank11 = true
		Variables.move_speed = 1
		$"../../UI/Game/Instructions".visible = false
		


func _on_timer_11_crank_timeout() -> void:
	Variables.direction = 1
