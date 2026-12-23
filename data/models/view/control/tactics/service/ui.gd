class_name TacticsUIService
extends RefCounted
## Service class for managing action menu state and controller hint overlays.

var controls: TacticsControlsResource


func _init(_controls: TacticsControlsResource) -> void:
	controls = _controls


## Updates the controller hints texture based on the current input device.
func update_controller_hints(ctrl: TacticsControls) -> void:
	var hint_rect: TextureRect = ctrl.get_node_or_null("%ControllerHints") as TextureRect
	if not hint_rect:
		return
	if controls.is_joystick:
		hint_rect.texture = ctrl.layout_xbox
	else:
		hint_rect.texture = ctrl.layout_pc


## Sets visibility and enabled state of the tactical command deck.
func set_actions_menu_visibility(v: bool, p: TacticsPawn, ctrl: TacticsControls) -> void:
	var actions_box: VBoxContainer = ctrl.get_node_or_null("%Actions") as VBoxContainer
	if not actions_box:
		return
	var can_show: bool = v and is_instance_valid(p) and p.can_act()
	var was_visible: bool = actions_box.visible
	actions_box.visible = can_show

	if not can_show:
		ctrl.hide_submenu()
		return

	if not was_visible:
		var move_btn: Button = actions_box.get_node_or_null("Move") as Button
		if move_btn and not move_btn.disabled:
			move_btn.grab_focus()

	var move_b: Button = actions_box.get_node_or_null("Move") as Button
	var atk_b: Button = actions_box.get_node_or_null("Attack") as Button
	var skills_b: Button = actions_box.get_node_or_null("Skills") as Button
	var items_b: Button = actions_box.get_node_or_null("Items") as Button

	if move_b:
		move_b.disabled = not p.res.can_move
	if atk_b:
		atk_b.disabled = not p.res.can_attack
	if skills_b:
		skills_b.disabled = not p.res.can_attack or p.stats.skills.is_empty()
	if items_b:
		items_b.disabled = not p.res.can_attack or not ctrl.participant.supplies.has_any_items()
