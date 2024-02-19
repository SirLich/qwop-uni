extends RigidBody2D

@onready var pedal_area: Area2D = $"../Pedal1/PedalArea"

var is_peddling
func is_on_floor():
	var check = transform * Transform2D(1,Vector2(1.1, 1.1), 1, Vector2(1, 1) )
	if test_move(check, Vector2(0, 0)) == false:
		angular_damp = 1
	else:
		angular_damp = 0
	
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var engine = 0
	if Input.is_action_pressed("lean_left"):
		engine = -1
	if Input.is_action_pressed("lean_right"):
		engine = 1
	
	if is_peddling:
		state.angular_velocity = get_distance() / 20 * get_direction()

func get_direction():
	var a = pedal_area.global_position
	var b  = global_position
	var c = get_global_mouse_position()
	return -sign((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))
	
func get_distance():
	return pedal_area.global_position.distance_to(get_global_mouse_position())
	
func _physics_process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_released("left_click"):
		is_peddling = false

func _on_pedal_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		is_peddling = true
