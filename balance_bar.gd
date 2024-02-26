extends ProgressBar


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	BalanceManager.on_balance_changed.connect(on_balance_changed)
	
func on_balance_changed(old, new):
	value = new


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
