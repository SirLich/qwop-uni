@tool

extends Node2D
class_name LimbRoot

@export var attached_to : Node2D

func _process(delta: float) -> void:
	global_position = attached_to.global_position
