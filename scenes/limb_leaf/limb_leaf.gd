@tool

extends Node2D
class_name LimbLeaf

@export var top_length : float
@export var bottom_length : float
@export var inverse_joint : bool

@export var state : LimbState
@export var root : Node2D
@export var attachment_container : AttachmentContainer


enum LimbState {
  ATTACHED,
  ATTACHED_TO_MOUSE,
  RETURNING,
  FLOATING
}

var desired_relative_position : Vector2

func local(pos):
	return pos - global_position
	
func _ready() -> void:
	Bus.leave_attachment_container.connect(leave_attachment_container)
	Bus.enter_attachment_container.connect(enter_attachment_container)
	desired_relative_position = global_position - root.global_position
	
func enter_attachment_container(container : AttachmentContainer):
	if state == LimbState.ATTACHED_TO_MOUSE:
		attachment_container = container
		set_state(LimbState.ATTACHED)
		Bus.attachment_confirmed.emit(container, self)
		
func leave_attachment_container(container : AttachmentContainer):
	if state == LimbState.ATTACHED_TO_MOUSE:
		Bus.detachment_confirmed.emit(container, self)
	

func _handle_attached():
	global_position = attachment_container.global_position
	
func _handle_attached_to_mouse():
	global_position = get_global_mouse_position()

func _input(event: InputEvent) -> void:
	if event.is_action_released("right_click"):
		match state:
			LimbState.ATTACHED_TO_MOUSE:
				set_state(LimbState.FLOATING)
	
func set_state(new_state : LimbState):
	match state:
		_:
			pass
			
	match new_state:
		LimbState.FLOATING:
			desired_relative_position = global_position - root.global_position
			
	state = new_state


func _handle_floating():
	global_position = root.global_position + desired_relative_position
	
func _ensure_distance_to_root():
	var max_distance = top_length + bottom_length
	if global_position.distance_to(root.global_position) > max_distance:
		global_position = root.global_position + root.global_position.direction_to(get_global_mouse_position()) * max_distance

func _draw() -> void:
	Draw.draw_bendy_bezier(self, local(root.global_position), Vector2(0,0), bottom_length, top_length, 10, inverse_joint)
	
func _process(delta: float) -> void:
	queue_redraw()
	if not Engine.is_editor_hint():
		match state:
			LimbState.ATTACHED:
				_handle_attached()
			LimbState.ATTACHED_TO_MOUSE:
				_handle_attached_to_mouse()
			LimbState.RETURNING:
				pass
			LimbState.FLOATING:
				_handle_floating()
		
		_ensure_distance_to_root()


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("right_click"):
		set_state(LimbState.ATTACHED_TO_MOUSE)
