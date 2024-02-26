extends CanvasItem
class_name Draw

static func circle_intersections(c1: Vector2, r1: float,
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
	
static func quadratic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var q0 = p0.lerp(p1, t)
	var q1 = p1.lerp(p2, t)
	var r = q0.lerp(q1, t)
	return r

static func extract_bezier_points(p0: Vector2, p1: Vector2, p2: Vector2, segments : int):
	var step_size = 1.0 / segments
	var points = [p0]
	for i in segments:
		var t = step_size * i
		points.append(quadratic_bezier(p0, p1, p2, t))
	points.append(p2)
	return points
	
static func draw_bezier(ptr, p0: Vector2, p1: Vector2, p2: Vector2, segments : int):
	ptr.draw_polyline(extract_bezier_points(p0, p1, p2, segments), Color.DODGER_BLUE, 10, false)

static func draw_bendy_bezier(ptr : CanvasItem, p0, p1, l0, l1, segments, reverse):
	var pos = Draw.quadratic_bezier(p0, Draw.get_mid_pos(p0, p1, l0, l1, reverse), p1, 0.5)
	#ptr.draw_circle(pos, 10, Color.DEEP_PINK)
	draw_bezier(ptr, p0, get_mid_pos(p0, p1, l0, l1, reverse), p1, segments)

static func get_mid_pos(p0: Vector2, p1: Vector2, l0: float, l1: float, reverse: bool):
	var intersections = circle_intersections(p0, l0, p1, l1)
	if reverse:
		return intersections[0]
	return intersections[1]
	
