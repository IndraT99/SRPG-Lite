class_name TacticsControlsSelectionService
extends RefCounted
## Service class for managing pawn, tile, skill, and item selection on the board.

var participant: TacticsParticipantResource
var arena: TacticsArenaResource
var controls: TacticsControlsResource
var t_cam: TacticsCameraResource
var input_service: TacticsControlsInputService
var _prev_rmb: bool = false


func _init(
		_participant: TacticsParticipantResource,
		_arena: TacticsArenaResource,
		_controls: TacticsControlsResource,
		_t_cam: TacticsCameraResource,
		_input_service: TacticsControlsInputService) -> void:
	participant = _participant
	arena = _arena
	controls = _controls
	t_cam = _t_cam
	input_service = _input_service


func _is_cancel_just_pressed() -> bool:
	var rmb_down: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var rmb_just: bool = rmb_down and not _prev_rmb
	_prev_rmb = rmb_down
	return rmb_just or Input.is_action_just_pressed("ui_cancel")


## Handles hovering and selecting a Vanguard pawn during STAGE_SELECT_PAWN.
func select_pawn(player: TacticsPlayer, ctrl: TacticsControls) -> void:
	arena.reset_all_tile_markers()
	if is_instance_valid(ctrl.curr_pawn):
		controls.set_actions_menu_visibility(false, participant.curr_pawn)
		ctrl.curr_pawn.show_pawn_stats(false)

	ctrl.curr_pawn = _select_hovered_pawn(ctrl)
	if is_instance_valid(ctrl.curr_pawn) and ctrl.curr_pawn.is_alive():
		ctrl.curr_pawn.show_pawn_stats(true)
		participant.inspected_pawn = ctrl.curr_pawn
	else:
		return

	if Input.is_action_just_pressed("ui_accept") and ctrl.curr_pawn.can_act():
		if ctrl.curr_pawn in player.get_children():
			t_cam.target = ctrl.curr_pawn
			participant.curr_pawn = ctrl.curr_pawn
			participant.inspected_pawn = ctrl.curr_pawn
			controls.set_actions_menu_visibility(true, participant.curr_pawn)
			participant.stage = participant.STAGE_SHOW_ACTIONS


func _select_hovered_pawn(ctrl: TacticsControls) -> TacticsPawn:
	var pawn: TacticsPawn = input_service.get_3d_canvas_mouse_position(2, ctrl) as TacticsPawn
	var tile: TacticsTile = input_service.get_3d_canvas_mouse_position(1, ctrl) as TacticsTile if not pawn else pawn.get_tile()
	arena.mark_hover_tile(tile)
	if pawn and pawn.is_alive():
		return pawn
	if tile:
		var occ: TacticsPawn = tile.get_tile_occupier() as TacticsPawn
		if occ and occ.is_alive():
			return occ
	return null


func _select_hovered_tile(ctrl: TacticsControls) -> TacticsTile:
	var pawn: TacticsPawn = input_service.get_3d_canvas_mouse_position(2, ctrl) as TacticsPawn
	var tile: TacticsTile = input_service.get_3d_canvas_mouse_position(1, ctrl) as TacticsTile if not pawn else pawn.get_tile()
	arena.mark_hover_tile(tile)
	return tile


## Handles selecting a destination tile during STAGE_SELECT_LOCATION.
func select_new_location(ctrl: TacticsControls) -> void:
	if _is_cancel_just_pressed():
		player_wants_to_cancel()
		return
	var tile: TacticsTile = input_service.get_3d_canvas_mouse_position(1, ctrl) as TacticsTile
	arena.mark_hover_tile(tile)
	if Input.is_action_just_pressed("ui_accept") and tile and tile.reachable:
		if is_instance_valid(ctrl.curr_pawn):
			ctrl.curr_pawn.res.pathfinding_tilestack = arena.get_pathfinding_tilestack(tile)
			t_cam.target = tile
			participant.stage = participant.STAGE_MOVE_PAWN


## Handles selecting an enemy target for basic attack.
func select_pawn_to_attack(ctrl: TacticsControls) -> void:
	if _is_cancel_just_pressed():
		player_wants_to_cancel()
		return
	controls.set_actions_menu_visibility(true, participant.curr_pawn)
	if is_instance_valid(participant.attackable_pawn):
		participant.attackable_pawn.show_pawn_stats(false)
	var tile: TacticsTile = _select_hovered_tile(ctrl)
	var hovered_occ: TacticsPawn = tile.get_tile_occupier() as TacticsPawn if tile else null
	participant.attackable_pawn = hovered_occ if (hovered_occ and hovered_occ.is_alive()) else null
	if is_instance_valid(participant.attackable_pawn):
		participant.inspected_pawn = participant.attackable_pawn
		participant.attackable_pawn.show_pawn_stats(true)
	if Input.is_action_just_pressed("ui_accept") and tile and tile.attackable and is_instance_valid(participant.attackable_pawn):
		if participant.attackable_pawn.get_parent() and participant.attackable_pawn.get_parent().name == "TacticsOpponent":
			t_cam.target = participant.attackable_pawn
			participant.stage = participant.STAGE_ATTACK


## Handles selecting a target tile for the chosen class skill (single-target or AoE).
func select_skill_target(player: TacticsPlayer, opponent: TacticsOpponent, ctrl: TacticsControls) -> void:
	if _is_cancel_just_pressed():
		player_wants_to_cancel()
		return
	var skill: TacticsSkillResource = participant.selected_skill
	if not skill:
		participant.stage = participant.STAGE_SHOW_ACTIONS
		return
	var tile: TacticsTile = _select_hovered_tile(ctrl)
	var occ: TacticsPawn = tile.get_tile_occupier() as TacticsPawn if tile else null
	if is_instance_valid(occ) and occ.is_alive():
		participant.inspected_pawn = occ

	if Input.is_action_just_pressed("ui_accept") and tile:
		if skill.is_healing and tile.supportable:
			if (is_instance_valid(occ) and occ in player.get_children()) or skill.aoe_radius > 0:
				participant.target_tile = tile
				t_cam.target = tile
				participant.stage = participant.STAGE_EXECUTE_SKILL
		elif not skill.is_healing and tile.attackable:
			if (is_instance_valid(occ) and occ in opponent.get_children()) or skill.aoe_radius > 0:
				participant.target_tile = tile
				t_cam.target = tile
				participant.stage = participant.STAGE_EXECUTE_SKILL


## Handles selecting a living Vanguard pawn to receive a War Supply item.
func select_item_target(player: TacticsPlayer, ctrl: TacticsControls) -> void:
	if _is_cancel_just_pressed():
		player_wants_to_cancel()
		return
	var tile: TacticsTile = _select_hovered_tile(ctrl)
	var occ: TacticsPawn = tile.get_tile_occupier() as TacticsPawn if tile else null
	if is_instance_valid(occ) and occ.is_alive():
		participant.inspected_pawn = occ
	if Input.is_action_just_pressed("ui_accept") and tile and tile.supportable:
		if is_instance_valid(occ) and occ.is_alive() and occ in player.get_children():
			participant.attackable_pawn = occ
			t_cam.target = occ
			participant.stage = participant.STAGE_EXECUTE_ITEM


func player_wants_to_move() -> void:
	participant.display_opponent_stats = false
	participant.selected_skill = null
	participant.selected_item_id = ""
	participant.stage = participant.STAGE_SHOW_MOVEMENTS


func player_wants_to_cancel() -> void:
	participant.display_opponent_stats = false
	participant.selected_skill = null
	participant.selected_item_id = ""
	participant.target_tile = null
	participant.stage = participant.STAGE_SHOW_ACTIONS if participant.stage > participant.STAGE_SHOW_ACTIONS else participant.STAGE_SELECT_PAWN


func player_wants_to_wait() -> void:
	participant.display_opponent_stats = false
	participant.selected_skill = null
	participant.selected_item_id = ""
	if is_instance_valid(participant.curr_pawn):
		participant.curr_pawn.end_pawn_turn()
	participant.stage = participant.STAGE_SELECT_PAWN


func player_wants_to_skip_turn() -> void:
	participant.display_opponent_stats = false
	participant.skip_turn()


func player_wants_to_attack() -> void:
	participant.selected_skill = null
	participant.selected_item_id = ""
	participant.stage = participant.STAGE_DISPLAY_TARGETS


func player_wants_to_use_skill(skill: TacticsSkillResource) -> void:
	participant.selected_item_id = ""
	participant.selected_skill = skill
	participant.stage = participant.STAGE_DISPLAY_SKILL_TARGETS


func player_wants_to_use_item(item_id: String) -> void:
	participant.selected_skill = null
	participant.selected_item_id = item_id
	participant.stage = participant.STAGE_DISPLAY_ITEM_TARGETS
