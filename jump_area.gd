extends Area2D

@export var neck : Node2D
@export var wheel : RigidBody2D
@export var crouch_ammount : float
@export var crouch_time : float
@export var jump_time : float
@export var jump_power : float

var can_jump = false
var is_jumping = false
var original_y
var jump_start_time
var jump_tween : Tween

func _ready() -> void:
	Bus.attachment_confirmed.connect(on_attach)
	Bus.detachment_confirmed.connect(on_detach)
	
func on_attach(container : AttachmentContainer, leaf : LimbLeaf):
	if container.id == "SEAT_HANDLE":
		can_jump = true
	
func on_detach(container : AttachmentContainer, leaf : LimbLeaf):
	if container.id == "SEAT_HANDLE":
		can_jump = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start_jump():
	if can_jump and not is_jumping:
		is_jumping = true
		original_y = neck.desired_relative_position.y
		if jump_tween:
			jump_tween.kill()
		jump_tween = get_tree().create_tween()
		jump_start_time = Time.get_ticks_msec()
		jump_tween.tween_property(neck, "desired_relative_position:y", neck.desired_relative_position.y + crouch_ammount, crouch_time)
		jump_tween.finished.connect(end_jump)
	
func end_jump():
	if is_jumping:
		is_jumping = false
		var seconds_passed = (Time.get_ticks_msec() - jump_start_time) / 1000.0
		var power_percent = seconds_passed / crouch_time
		var power = jump_power * power_percent
		
		wheel.apply_central_impulse(Vector2(0,power))
		if jump_tween:
			jump_tween.kill()
		jump_tween = get_tree().create_tween()
		jump_tween.tween_property(neck, "desired_relative_position:y", original_y, jump_time)
	
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click"):
		start_jump()
	if event.is_action_released("left_click"):
		end_jump()
