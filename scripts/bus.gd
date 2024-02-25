extends Node

signal enter_attachment_container(container: AttachmentContainer)
signal leave_attachment_container(container: AttachmentContainer)

signal attachment_confirmed(container: AttachmentContainer, attachment : LimbLeaf)
signal detachment_confirmed(container: AttachmentContainer, attachment : LimbLeaf)
