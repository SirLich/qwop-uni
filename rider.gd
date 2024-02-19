@tool
extends Node2D

@export var pedal : Node
@export var pedal2 : Node
@export var seat : Node

@export var thigh_length = 100
@export var leg_length = 100
@export var segments = 10
@export var rider_height = 150
@export var back_bend = 10

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()

func circle_intersections(c1: Vector2, r1: float,
							c2: Vector2, r2: float):
	# Calculate the distance between the centers of the circles
	var distance = c1.distance_to(c2)
	
	# Check if circles are overlapping or one circle is within the other
	if distance > r1 + r2 or distance < abs(r1 - r2):
		# Circles do not intersect
		return [Vector2(0,0),Vector2(0,0)]
	
	# Calculate the intersection points
	var a = (r1**2 - r2**2 + distance**2) / (2 * distance)
	var h = sqrt(r1**2 - a**2)
	
	# Calculate the intersection points
	var intersection1 = c1 + (c2 - c1).normalized() * a
	var intersection2 = Vector2(
		intersection1.x + h * (c2.y - c1.y) / distance,
		intersection1.y - h * (c2.x - c1.x) / distance
	)
	
	var intersection3 = Vector2(
		intersection1.x - h * (c2.y - c1.y) / distance,
		intersection1.y + h * (c2.x - c1.x) / distance
	)
	
	return [intersection2,intersection3]

func get_mid_pos(p0: Vector2, p1: Vector2, l0: float, l1: float, reverse: bool):
	var intersections = circle_intersections(p0, l0, p1, l1)
	if reverse:
		return intersections[0]
	return intersections[1]

func get_pedal_pos2():
	return pedal2.global_position - self.global_position
	
func get_peddle_pos():
	return pedal.global_position - self.global_position

func get_seat_pos():
	return seat.global_position - self.global_position

func _quadratic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var q0 = p0.lerp(p1, t)
	var q1 = p1.lerp(p2, t)
	var r = q0.lerp(q1, t)
	return r

func _extract_bezier_points(p0: Vector2, p1: Vector2, p2: Vector2, segments : int):
	var step_size = 1.0 / segments
	var points = [p0]
	for i in segments:
		var t = step_size * i
		points.append(_quadratic_bezier(p0, p1, p2, t))
	points.append(p2)
	return points
	

func _draw_bendy_bezier(p0, p1, l0, l1, segments):
	_draw_bezier(p0, get_mid_pos(p0, p1, l0, l1, true), p1, segments)
	
func _draw_bezier(p0: Vector2, p1: Vector2, p2: Vector2, segments : int):
	draw_polyline(_extract_bezier_points(p0, p1, p2, segments), Color.DODGER_BLUE, 10, false)	
	
func _draw() -> void:
	

	var seat = get_seat_pos()
	_draw_bendy_bezier(seat, get_peddle_pos(), thigh_length, leg_length, segments)
	_draw_bendy_bezier(seat, get_pedal_pos2(), thigh_length, leg_length, segments)
	
	var bendy_back_length = (rider_height/2) + back_bend
	_draw_bendy_bezier(seat, seat + Vector2(0,-rider_height), bendy_back_length, bendy_back_length, segments)
		
	var center = get_mid_pos(get_seat_pos(), get_peddle_pos(), thigh_length, leg_length, true)
	
	draw_line(get_seat_pos(), center,Color.BLACK,1,false)
	draw_line(center, get_peddle_pos(),Color.BLACK,1,false)

