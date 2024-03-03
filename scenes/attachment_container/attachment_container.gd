extends Node2D
class_name AttachmentContainer

@export var id : String
@export var attach_sound : AudioStream
@export var dettach_sound : AudioStream
@export var is_pedal = false
@export var balance_when_filled : int 
@export var allowed_attachables : Array[String]


@export_group("Private")
@export var player : AudioStreamPlayer2D

@export var max_attachments = 1
var num_attachments = 0

func _ready() -> void:
	Bus.attachment_confirmed.connect(_on_attachment_confirmed)
	Bus.detachment_confirmed.connect(_on_detachment_confirmed)

func has_any_attachments():
	return num_attachments > 0
	
func is_container_full():
	return num_attachments >= max_attachments
	
func _on_area_2d_mouse_entered() -> void:
	Bus.enter_attachment_container.emit(self)

func notify_initial_attachment():
	BalanceManager.add_balance(balance_when_filled)
	num_attachments += 1
	
func is_connection_ok(attachable : LimbLeaf):
	return not is_container_full() and attachable.id in allowed_attachables
	
func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if is_pedal and has_any_attachments():
		Bus.pedal_input_event.emit(event, $Area2D)

func _on_attachment_confirmed(container : AttachmentContainer, attachable : LimbLeaf):
	if container == self:
		num_attachments += 1
		player.play_stream(attach_sound)
	
func _on_detachment_confirmed(container : AttachmentContainer, attachable : LimbLeaf):
	if container == self:
		num_attachments -= 1
		player.play_stream(dettach_sound)


