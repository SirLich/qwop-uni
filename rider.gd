@tool
extends Node2D

@export var pedal : Node2D
@export var pedal2 : Node
@export var seat : Node
@export var hub : Node
@export var shoulder : Node
@export var right_hand : Node
@export var forward_foot : Node2D

@export var thigh_length = 100
@export var leg_length = 100
@export var segments = 10
@export var back_bend = 10
@export var arm_bend = 5
@export var rider_height = 100.0

@export var arm_length = 100.0
@export var back_snap_time = 0.1
@export var shoulder_percent = 0.7

var foot_snap_distance = 10.0
var foot_return_time = 1.0
var back_tween : Tween
var forward_foot_tween : Tween

var can_re_attach = true 

enum FootState {
  ATTACHED_TO_PEDAL,
  RETURNING_TO_PEDAL,
  WAITING_IN_AIR,
  ATTACHED_TO_MOUSE,
}

@onready var detach_foot_sound: AudioStreamPlayer2D = $DetachFootSound
@onready var attach_foot_sound: AudioStreamPlayer2D = $AttachFootSound

var forward_foot_state = FootState.ATTACHED_TO_PEDAL

func set_foot_state(state : FootState):
	if forward_foot_state != state:
		if forward_foot_state == FootState.ATTACHED_TO_PEDAL:
			detach_foot_sound.play()
		if state == FootState.ATTACHED_TO_PEDAL:
			attach_foot_sound.play()
			
		forward_foot_state = state

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if back_tween:
		back_tween.kill()
	back_tween = get_tree().create_tween()
	back_tween.tween_property(shoulder, "global_position", seat.global_position + Vector2(0, -rider_height), back_snap_time)
	
	if not Engine.is_editor_hint():
		if forward_foot_state == FootState.RETURNING_TO_PEDAL:
			if forward_foot_tween:
				forward_foot_tween.kill()
			forward_foot_tween = get_tree().create_tween()
			forward_foot_tween.tween_property(forward_foot, "global_position", pedal.global_position, foot_return_time)
		elif forward_foot_state == FootState.ATTACHED_TO_PEDAL:
			forward_foot.global_position = pedal.global_position
		elif forward_foot_state == FootState.ATTACHED_TO_MOUSE:
			forward_foot.global_position = get_global_mouse_position()
		
		if can_re_attach:
			if forward_foot.global_position.distance_to(pedal.global_position) < 10.0:
				set_foot_state(FootState.ATTACHED_TO_PEDAL)
	
	queue_redraw()

func get_pedal_pos2():
	return pedal2.global_position - self.global_position
	
func get_peddle_pos():
	return forward_foot.global_position - self.global_position

func get_seat_pos():
	return seat.global_position - self.global_position

func get_hub_pos():
	return hub.global_position - self.global_position
	
func get_shoulder_pos():
	return shoulder.global_position - self.global_position

func get_right_hand_pos():
	return right_hand.global_position - self.global_position
	

	
func _draw() -> void:
	draw_line(get_seat_pos(), get_hub_pos(),Color.BLACK, 10,false)

	var seat = get_seat_pos()
	Draw.draw_bendy_bezier(self, seat, get_peddle_pos(), thigh_length, leg_length, segments, true)
	Draw.draw_bendy_bezier(self, seat, get_pedal_pos2(), thigh_length, leg_length, segments,  true)
	
	var shoulder_pos = get_shoulder_pos()
	var rider_height = shoulder_pos.distance_to(seat)
	var bendy_back_length = (rider_height/2) + back_bend
	Draw.draw_bendy_bezier(self, seat, shoulder_pos, bendy_back_length, bendy_back_length, segments, true)
	
			
	var center = Draw.get_mid_pos(get_seat_pos(), get_peddle_pos(), thigh_length, leg_length, true)
	
	# Head
	draw_circle(get_shoulder_pos(), 35, Color.DODGER_BLUE)

		
	draw_line(get_seat_pos(), center,Color.BLACK,1,false)
	draw_line(center, get_peddle_pos(),Color.BLACK,1,false)

func _input(event: InputEvent) -> void:
	if event.is_action_released("right_click"):
		if forward_foot_state == FootState.ATTACHED_TO_MOUSE:
			set_foot_state(FootState.RETURNING_TO_PEDAL)

func _on_forward_foot_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("right_click"):
		set_foot_state(FootState.ATTACHED_TO_MOUSE)
		can_re_attach = false
		await get_tree().create_timer(0.8)
		can_re_attach = true
