extends Node

var balance = 0

signal on_balance_changed(old_balance, new_balance)

func on_attach(container : AttachmentContainer, attachable : LimbLeaf):
	add_balance(container.balance_when_filled)

func get_balance_ratio():
	return 1.0 - (balance / 100.0)
	
func on_detach(container: AttachmentContainer, attachable: LimbLeaf):
	add_balance(-container.balance_when_filled)
	
func _ready() -> void:
	Bus.attachment_confirmed.connect(on_attach)
	Bus.detachment_confirmed.connect(on_detach)

func add_balance(new_balance):
	set_balance(balance + new_balance)
	
func set_balance(new_balance):
	on_balance_changed.emit(balance, new_balance)
	balance = new_balance
