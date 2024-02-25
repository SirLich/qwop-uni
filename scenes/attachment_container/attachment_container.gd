extends Node2D
class_name AttachmentContainer

@export var attach_sound : AudioStream
@export var dettach_sound : AudioStream

@export_group("Private")
@export var player : AudioStreamPlayer2D

func _ready() -> void:
	Bus.attachment_confirmed.connect(_on_attachment_confirmed)
	Bus.detachment_confirmed.connect(_on_detachment_confirmed)
	
func _on_area_2d_mouse_entered() -> void:
	Bus.enter_attachment_container.emit(self)

func _on_area_2d_mouse_exited() -> void:
	Bus.leave_attachment_container.emit(self)

func _on_attachment_confirmed(container : AttachmentContainer, attachable : LimbLeaf):
	if container == self:
		player.play_stream(attach_sound)
	
func _on_detachment_confirmed(container : AttachmentContainer, attachable : LimbLeaf):
	if container == self:
		player.play_stream(dettach_sound)
