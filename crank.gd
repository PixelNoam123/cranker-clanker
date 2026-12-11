extends TextureRect

var mouse_touch :bool=false
var mouse_held:bool=false
var one_crank_degree:float =360.0/11.0
var angle :float
var switch_cooldown:float = 0
var mouse_angle :float
var starting_level :int = 1

func _ready() -> void:
	angle = one_crank_degree*1
	$".".rotation=deg_to_rad(one_crank_degree*1)
	$RedIndicator.self_modulate.a = ease(angle,0.2) / 360
	switch_cooldown = 0

func _process(delta: float) -> void:
	mouse_angle = fposmod(rad_to_deg(get_parent().get_global_rect().get_center().angle_to_point(get_global_mouse_position())) + 90, 360.0)
	if roundi(angle/one_crank_degree) ==11:
		if switch_cooldown <=0:
			Variables.crankLevel = 11
			switch_cooldown = 5

	else:
		Variables.crankLevel = roundi(angle / one_crank_degree)
	switch_cooldown -= 1 * delta
	$"../../MarginContainer/ProgressBar".value=abs(5-switch_cooldown)
	$"../../CrankLabelMarginContainer/Label".text = str(roundi(angle / one_crank_degree))
	if mouse_touch == true and Input.is_action_pressed("left_click"):
		mouse_held=true
	if mouse_held==true:
		change_angle(mouse_angle)
	if Input.is_action_just_released("left_click"):
		mouse_held=false
		rotation_degrees = angle
	if Input.is_action_just_pressed("scroll_wheel_up"):
		change_angle(angle + one_crank_degree)
	if Input.is_action_just_pressed("scroll_wheel_down"):
		change_angle(angle - one_crank_degree)
		

func _on_mouse_entered() -> void:
	mouse_touch = true


func _on_mouse_exited() -> void:
	mouse_touch = false

func change_angle(target: float) -> void:
	angle = round(target / one_crank_degree) * one_crank_degree
	angle = fposmod(angle, 360.0)
	if is_zero_approx(angle):
		angle = 360.0
	var pull_offset: float = rad_to_deg(angle_difference(deg_to_rad(angle), deg_to_rad(target)))
	rotation_degrees = angle + (pull_offset * 0.2)
	var top_proximity: float = abs(target - 180.0) / 180.0
	$RedIndicator.self_modulate.a = ease(top_proximity, 6.0)
