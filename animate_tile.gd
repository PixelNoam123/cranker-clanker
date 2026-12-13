extends TileMapLayer

var active_cells: Dictionary = {}

func trigger_tile_animation(cell: Vector2i, fps: float = 12.0) -> void:
	if active_cells.has(cell) or fps <= 0.0:
		return
	
	var source_id := get_cell_source_id(cell)
	if source_id == -1:
		return
	
	var atlas := tile_set.get_source(source_id) as TileSetAtlasSource
	if not atlas:
		return
	
	active_cells[cell] = {
		"source_id": source_id,
		"start_coords": get_cell_atlas_coords(cell),
		"alt_tile": get_cell_alternative_tile(cell),
		"columns": atlas.get_atlas_grid_size().x,
		"fps": fps,
		"elapsed": 0.0,
		"current_step": 0
	}

func _process(delta: float) -> void:
	if active_cells.is_empty():
		return
		
	var completed: Array[Vector2i] = []
	
	for cell: Vector2i in active_cells:
		if get_cell_source_id(cell) == -1:
			completed.append(cell)
			continue
			
		var data: Dictionary = active_cells[cell]
		data["elapsed"] += delta * Variables.move_speed
		var target_step := int(data["elapsed"] * data["fps"])
		
		if target_step > data["current_step"]:
			data["current_step"] = mini(target_step, data["columns"])
			var next_x: int = (data["start_coords"].x + data["current_step"]) % data["columns"]
			set_cell(cell, data["source_id"], Vector2i(next_x, data["start_coords"].y), data["alt_tile"])
			
			if data["current_step"] >= data["columns"]:
				completed.append(cell)
				
	for cell in completed:
		active_cells.erase(cell)
