extends Node

# Enter/leave signals. Does NOT suggest a connection is existing.
signal enter_attachment_container(container: AttachmentContainer)
signal leave_attachment_container(container: AttachmentContainer)

signal start_mouse_follow(leaf : LimbLeaf)
signal end_mouse_follow(leaf : LimbLeaf)

signal attachment_confirmed(container: AttachmentContainer, attachment : LimbLeaf)
signal detachment_confirmed(container: AttachmentContainer, attachment : LimbLeaf)

signal pedal_input_event(event : InputEvent, area : Area2D)
