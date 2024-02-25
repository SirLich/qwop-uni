@tool
extends Node2D

@export var pedal : Node2D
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

var back_tween : Tween

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if back_tween:
		back_tween.kill()
	back_tween = get_tree().create_tween()
	back_tween.tween_property(shoulder, "global_position", seat.global_position + Vector2(0, -rider_height), back_snap_time)

	queue_redraw()

func get_seat_pos():
	return seat.global_position - self.global_position

func get_hub_pos():
	return hub.global_position - self.global_position
	
func get_shoulder_pos():
	return shoulder.global_position - self.global_position

func get_right_hand_pos():
	return right_hand.global_position - self.global_position
	

	
func _draw() -> void:
	var seat = get_seat_pos()
	#Draw.draw_bendy_bezier(self, seat, get_peddle_pos(), thigh_length, leg_length, segments, true)
	
	var shoulder_pos = get_shoulder_pos()
	var rider_height = shoulder_pos.distance_to(seat)
	var bendy_back_length = (rider_height/2) + back_bend
	Draw.draw_bendy_bezier(self, seat, shoulder_pos, bendy_back_length, bendy_back_length, segments, true)
	
			
	#var center = Draw.get_mid_pos(get_seat_pos(), get_peddle_pos(), thigh_length, leg_length, true)
	
	# Head
	draw_circle(get_shoulder_pos(), 35, Color.DODGER_BLUE)

		
	#draw_line(get_seat_pos(), center,Color.BLACK,1,false)
	#draw_line(center, get_peddle_pos(),Color.BLACK,1,false)

