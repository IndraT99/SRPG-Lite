class_name TacticsControlsService
extends RefCounted
## Service class coordinating tactics input, HUD updates, camera, and board selection.

var controls: TacticsControlsResource
var t_cam: TacticsCameraResource
var participant: TacticsParticipantResource
var arena: TacticsArenaResource
var input_capture: Node
var input_service: TacticsControlsInputService
var ui_service: TacticsUIService
var camera_service: TacticsControlsCameraService
var pawn_selection_service: TacticsControlsSelectionService


func _init(
		_controls: TacticsControlsResource,
		_t_cam: TacticsCameraResource,
		_participant: TacticsParticipantResource,
		_arena: TacticsArenaResource,
		_input_capture: Node) -> void:
	controls = _controls
	t_cam = _t_cam
	participant = _participant
	arena = _arena
	input_capture = _input_capture
	input_service = TacticsControlsInputService.new(controls, input_capture)
	ui_service = TacticsUIService.new(controls)
	camera_service = TacticsControlsCameraService.new(t_cam)
	pawn_selection_service = TacticsControlsSelectionService.new(
		participant, arena, controls, t_cam, input_service)


func setup(ctrl: TacticsControls) -> void:
	if not controls:
		push_error("TacticsControls needs a TacticsControlsResource.")
		return
	if not controls.called_set_actions_menu_visibility.is_connected(ctrl.set_actions_menu_visibility):
		controls.called_set_actions_menu_visibility.connect(ctrl.set_actions_menu_visibility)
	if not controls.called_set_cursor_shape_to_move.is_connected(ctrl.set_cursor_shape_to_move):
		controls.called_set_cursor_shape_to_move.connect(ctrl.set_cursor_shape_to_move)
	if not controls.called_set_cursor_shape_to_arrow.is_connected(ctrl.set_cursor_shape_to_arrow):
		controls.called_set_cursor_shape_to_arrow.connect(ctrl.set_cursor_shape_to_arrow)
	if not controls.called_select_pawn.is_connected(ctrl.select_pawn):
		controls.called_select_pawn.connect(ctrl.select_pawn)
	if not controls.called_select_pawn_to_attack.is_connected(ctrl.select_pawn_to_attack):
		controls.called_select_pawn_to_attack.connect(ctrl.select_pawn_to_attack)
	if not controls.called_select_skill_target.is_connected(ctrl.select_skill_target):
		controls.called_select_skill_target.connect(ctrl.select_skill_target)
	if not controls.called_select_item_target.is_connected(ctrl.select_item_target):
		controls.called_select_item_target.connect(ctrl.select_item_target)
	if not controls.called_select_new_location.is_connected(ctrl.select_new_location):
		controls.called_select_new_location.connect(ctrl.select_new_location)


func physics_process(_delta: float, ctrl: TacticsControls) -> void:
	input_service.update_mouse_mode()
	ui_service.update_controller_hints(ctrl)


func handle_input(event: InputEvent) -> void:
	input_service.handle_input(event)


func move_camera(delta: float) -> void:
	camera_service.move_camera(delta, controls.is_joystick)


func set_actions_menu_visibility(v: bool, p: TacticsPawn, ctrl: TacticsControls) -> void:
	ui_service.set_actions_menu_visibility(v, p, ctrl)


func select_pawn(player: TacticsPlayer, ctrl: TacticsControls) -> void:
	pawn_selection_service.select_pawn(player, ctrl)


func select_new_location(ctrl: TacticsControls) -> void:
	pawn_selection_service.select_new_location(ctrl)


func select_pawn_to_attack(ctrl: TacticsControls) -> void:
	pawn_selection_service.select_pawn_to_attack(ctrl)


func select_skill_target(player: TacticsPlayer, opponent: TacticsOpponent, ctrl: TacticsControls) -> void:
	pawn_selection_service.select_skill_target(player, opponent, ctrl)


func select_item_target(player: TacticsPlayer, ctrl: TacticsControls) -> void:
	pawn_selection_service.select_item_target(player, ctrl)


func player_wants_to_move() -> void:
	pawn_selection_service.player_wants_to_move()


func player_wants_to_cancel() -> void:
	pawn_selection_service.player_wants_to_cancel()


func player_wants_to_wait() -> void:
	pawn_selection_service.player_wants_to_wait()


func player_wants_to_skip_turn() -> void:
	pawn_selection_service.player_wants_to_skip_turn()


func player_wants_to_attack() -> void:
	pawn_selection_service.player_wants_to_attack()


func player_wants_to_use_skill(skill: TacticsSkillResource) -> void:
	pawn_selection_service.player_wants_to_use_skill(skill)


func player_wants_to_use_item(item_id: String) -> void:
	pawn_selection_service.player_wants_to_use_item(item_id)
