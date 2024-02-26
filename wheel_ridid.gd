extends RigidBody2D

@export var seat_area : Node
@export var seat_root : Node2D
@export var player : EasyAudioPlayer

var pedal_area : Area2D

var speed_tilt = 0.015
var unstable_uni = 0.01
var seat_control_speed = 0.4

var base_tilt_speed = 0.8
var moving_tilt_speed = 1.1
var input_tilt_speed = 0.5

var max_speed = 2000

var is_peddling
var peddle_direction : int
var is_seating

var seat_tween 

func _ready() -> void:
	Bus.pedal_input_event.connect(_on_pedal_area_input_event)
	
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
		## Fall off if you go too fast 
		#if peddle_direction != get_direction() and get_distance() > 120:
			#is_peddling = false
			#player.play()
		#else:
		state.angular_velocity = get_distance() / 20 * get_direction()

func _process(delta: float) -> void:
	# Range: Roughly -1 to 1 
	var speed = linear_velocity.x / max_speed
	
	seat_root.global_rotation -= speed * moving_tilt_speed * delta
	
	var lean_direction = 0
	if Input.is_action_pressed("lean_left"):
		lean_direction = -1
	elif Input.is_action_pressed("lean_right"):
		lean_direction = 1
		
	seat_root.global_rotation += input_tilt_speed * delta * lean_direction
	
	if is_seating:
		if seat_tween:
			seat_tween.kill()
		seat_tween = get_tree().create_tween()
		seat_tween.tween_property(seat_root, "global_rotation", get_global_mouse_position().angle_to_point(seat_root.global_position) - PI/2, seat_control_speed)
	else:
		# Essentially let 
		#seat_root.global_rotation *= (1 + (remap(abs(speed), 0, 1, unstable_uni, 0)))
		pass
		print(BalanceManager.get_balance_ratio())
		seat_root.global_rotation += base_tilt_speed * delta * seat_root.global_rotation * BalanceManager.get_balance_ratio()
	
func get_direction():
	var a = pedal_area.global_position
	var b  = global_position
	var c = get_global_mouse_position()
	return -sign((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))
	
func get_distance():
	return pedal_area.global_position.distance_to(get_global_mouse_position())
	
func _input(event: InputEvent) -> void:
	if event.is_action_released("left_click"):
		is_peddling = false
		is_seating = false
		if seat_tween:
			seat_tween.kill()

func _on_pedal_area_input_event(event: InputEvent, area : Area2D) -> void:
	if event.is_action_pressed("left_click"):
		is_peddling = true
		pedal_area = area
		peddle_direction = get_direction()

func _on_seat_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		is_seating = true
