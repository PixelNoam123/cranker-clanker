extends TextureRect

var mouse_touch :bool=false
var mouse_held:bool=false
var one_crank_degree:int=360/11
var angle :int= one_crank_degree*5


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$".".rotation=0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	Variables.crankLevel = angle / one_crank_degree
	$"../../MarginContainer2/Label".text = str(angle / one_crank_degree)
	if mouse_touch == true and Input.is_action_pressed("left_click"):
		mouse_held=true
	if mouse_held==true:
		change_angle(rad_to_deg(get_parent().get_global_rect().get_center().angle_to_point(get_global_mouse_position())) + 90)
	if Input.is_action_just_released("left_click"):
		mouse_held=false
	if Input.is_action_just_pressed("scroll_wheel_up"):
		change_angle(angle + one_crank_degree)
	if Input.is_action_just_pressed("scroll_wheel_down"):
		change_angle(angle - one_crank_degree)

func _on_mouse_entered() -> void:
	mouse_touch = true


func _on_mouse_exited() -> void:
	mouse_touch = false
	
func change_angle(target: int) -> void:
	angle = round(target / one_crank_degree) * one_crank_degree
	angle = (((angle % 360) + 360 - 1) % 360) + 1
	$".".rotation=deg_to_rad(angle + target / 10)
	
