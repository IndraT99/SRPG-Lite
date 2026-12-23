class_name TacticsControlsInputService
extends RefCounted
## Service class for managing mouse/controller input and HUD hover filtering.

var controls: TacticsControlsResource
var input_capture: Node


func _init(_controls: TacticsControlsResource, _input_capture: Node) -> void:
	controls = _controls
	input_capture = _input_capture


func update_mouse_mode() -> void:
	Input.set_mouse_mode(int(controls.is_joystick) as Input.MouseMode)


func handle_input(event: InputEvent) -> void:
	controls.is_joystick = event is InputEventJoypadButton or event is InputEventJoypadMotion


func get_3d_canvas_mouse_position(collision_mask: int, ctrl: TacticsControls) -> Object:
	if is_mouse_hovering_ui_elem(ctrl):
		return null
	if input_capture:
		return input_capture.project_mouse_position(collision_mask, controls.is_joystick)
	push_error("InputCapture node not found")
	return null


## Returns true if the mouse cursor is hovering over any active interactive HUD panel.
func is_mouse_hovering_ui_elem(
		ctrl: TacticsControls, elm: Array[String] = TacticsConfig.ui_elem) -> bool:
	var mouse_pos: Vector2 = ctrl.get_viewport().get_mouse_position()
	for node_name: String in elm:
		var node: Control = ctrl.get_node_or_null(node_name) as Control
		if not node or not node.visible:
			continue
		if node_name == "%Hints":
			if not controls.input_hints_folded:
				for hint_child: Node in node.get_children():
					var hint: Control = hint_child as Control
					if hint and hint.visible and hint.get_global_rect().has_point(mouse_pos):
						return true
		elif node_name == "%Actions":
			for child: Node in node.get_children():
				var btn: Control = child as Control
				if btn and btn.visible and btn.get_global_rect().has_point(mouse_pos):
					return true
		else:
			if node.get_global_rect().has_point(mouse_pos):
				return true
	return false
