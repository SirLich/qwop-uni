@tool

extends Node2D
class_name LimbLeaf

@export var id : String
@export var state : LimbState
@export var root : Node2D
@export var attachment_container : AttachmentContainer

@export_group("drawing")
@export var do_drawing : bool
@export var inverse_joint : bool
@export var top_length : float
@export var bottom_length : float

@export_group("private")
@export var raycast : RayCast2D
@export var constrain_location : ConstrainArea

enum LimbState {
  ATTACHED,
  ATTACHED_TO_MOUSE,
  RETURNING,
  FLOATING
}

var desired_relative_position : Vector2
var original_relative_position : Vector2

func local(pos):
	return pos - global_position
	
func _ready() -> void:
	original_relative_position = global_position - root.global_position
	
	Bus.attachment_confirmed.connect(on_attached)
	if attachment_container:
		attachment_container.notify_initial_attachment()
	desired_relative_position = global_position - root.global_position

func is_connection_ok(container : AttachmentContainer):
	return true
	
func on_attached(container : AttachmentContainer, attachment):
	if attachment == self:
		if state == LimbState.ATTACHED_TO_MOUSE:
			attachment_container = container
			set_state(LimbState.ATTACHED)
	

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
	if state == LimbState.ATTACHED and new_state == LimbState.ATTACHED_TO_MOUSE:
		Bus.detachment_confirmed.emit(attachment_container, self)
	
	match state:
		LimbState.ATTACHED_TO_MOUSE:
			Bus.end_mouse_follow.emit(self)
			
	match new_state:
		LimbState.FLOATING:
			desired_relative_position = global_position - root.global_position
		LimbState.ATTACHED_TO_MOUSE:
			Bus.start_mouse_follow.emit(self)
			
	state = new_state


func _handle_floating():
	global_position = root.global_position + desired_relative_position
	
func _ensure_distance_to_root():
	if constrain_location:
		raycast.force_raycast_update()
		if not Geometry2D.is_point_in_polygon(position, constrain_location.get_polygon()):
			global_position = raycast.get_collision_point()
	
	#var max_distance = top_length + bottom_length
	#if global_position.distance_to(root.global_position) > max_distance:
		#global_position = root.global_position + root.global_position.direction_to(get_global_mouse_position()) * max_distance

func _draw() -> void:
	var pos = local(raycast.get_collision_point())
	draw_circle(pos, 10, Color.BLACK)
	if do_drawing:
		Draw.draw_bendy_bezier(self, local(root.global_position), Vector2(0,0), bottom_length, top_length, 10, inverse_joint)
	
func _process(delta: float) -> void:

	if constrain_location:
		for n in get_tree().get_nodes_in_group("constrain_location"):
			raycast.add_exception(n)
		raycast.remove_exception(constrain_location)
		raycast.global_position = global_position
		raycast.target_position = constrain_location.global_position - raycast.global_position
	
	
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
