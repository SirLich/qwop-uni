extends CharacterBody2D

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

var MOVE_SPEED = 200
var GRAVITY = 200.0
var REVS_PER_SEC = 3

var WHEEL_RAD : float
var WHEEL_CIRC : float
var RADS_PER_SEC : float

func rotation_to_linear(rot):
	if rot == 0:
		return 0
	
	var ret = (rot / TAU) * WHEEL_CIRC
	return ret
	

func _ready() -> void:
	WHEEL_RAD = collision_shape_2d.shape.radius
	WHEEL_CIRC = 2 * PI * WHEEL_RAD
	RADS_PER_SEC = REVS_PER_SEC * TAU
	
#func _physics_process(delta: float) -> void:		
	## Gravity
	#velocity.y += delta * GRAVITY
	#
	## Movement
	#var movement_direction = 0
	#if Input.is_action_pressed("lean_left"):
		#movement_direction = -1
	#elif Input.is_action_pressed("lean_right"):
		#movement_direction = 1
	#
	## Rotation (delta inside)
	#rotation += REVS_PER_SEC * delta * movement_direction
	#
	## Movement (delta not inside)
	#velocity.x = rotation_to_linear(REVS_PER_SEC) * movement_direction
		#
	#if not is_on_floor():
		#velocity.x = 0
		#
	#move_and_slide()
	
	
	#var c = move_and_collide(Vector2(0, 1))
		
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var engine = 0
	if Input.is_action_pressed("lean_left"):
		engine = -1
	if Input.is_action_pressed("lean_right"):
		engine = 1
	
	state.apply_torque(engine * MOVE_SPEED)
