extends Node

var current_attachable : LimbLeaf

func leave_attachment_container(container: AttachmentContainer):
	if current_attachable:
		Bus.detachment_confirmed.emit(container, current_attachable)
	
func enter_attachment_container(container: AttachmentContainer):
	if current_attachable and current_attachable.is_connection_ok(container) and container.is_connection_ok(current_attachable):
		Bus.attachment_confirmed.emit(container, current_attachable)
	
func start_mouse_follow(leaf: LimbLeaf):
	current_attachable = leaf
	
func end_mouse_follow(leaf: LimbLeaf):
	current_attachable = null
	
func _ready() -> void:
	Bus.leave_attachment_container.connect(leave_attachment_container)
	Bus.enter_attachment_container.connect(enter_attachment_container)
	
	Bus.start_mouse_follow.connect(start_mouse_follow)
	Bus.end_mouse_follow.connect(end_mouse_follow)

func _process(delta: float) -> void:
	pass
