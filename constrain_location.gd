extends Area2D
class_name ConstrainArea

@export var poly_shape : CollisionPolygon2D

func get_polygon():
	return poly_shape.polygon
