class_name TacticsParticipantTurnService
extends RefCounted
## Service class for handling player and opponent turn stages.

var res: TacticsParticipantResource
var camera: TacticsCameraResource
var controls: TacticsControlsResource


func _init(
		_res: TacticsParticipantResource,
		_camera: TacticsCameraResource,
		_controls: TacticsControlsResource) -> void:
	res = _res
	camera = _camera
	controls = _controls


## Handles the Vanguard player's turn state machine.
func handle_player_turn(delta: float, player: TacticsPlayer, participant: TacticsParticipant) -> void:
	if res.turn_just_started:
		for child: Node in player.get_children():
			var first_alive: TacticsPawn = child as TacticsPawn
			if is_instance_valid(first_alive) and first_alive.is_alive():
				camera.target = first_alive
				res.inspected_pawn = first_alive
				break
		res.turn_just_started = false

	controls.move_camera(delta)
	var show_menu: bool = res.stage in [
		res.STAGE_SHOW_ACTIONS,
		res.STAGE_SHOW_MOVEMENTS,
		res.STAGE_SELECT_LOCATION,
		res.STAGE_DISPLAY_TARGETS,
		res.STAGE_SELECT_ATTACK_TARGET,
		res.STAGE_DISPLAY_SKILL_TARGETS,
		res.STAGE_SELECT_SKILL_TARGET,
		res.STAGE_DISPLAY_ITEM_TARGETS,
		res.STAGE_SELECT_ITEM_TARGET,
	]
	controls.set_actions_menu_visibility(show_menu, res.curr_pawn)

	match res.stage:
		res.STAGE_SELECT_PAWN:
			controls.select_pawn(player)
		res.STAGE_SHOW_ACTIONS:
			player.show_available_pawn_actions()
		res.STAGE_SHOW_MOVEMENTS:
			player.show_available_movements()
		res.STAGE_SELECT_LOCATION:
			controls.select_new_location()
		res.STAGE_MOVE_PAWN:
			player.move_pawn()
		res.STAGE_DISPLAY_TARGETS:
			player.display_attackable_targets()
		res.STAGE_SELECT_ATTACK_TARGET:
			controls.select_pawn_to_attack()
		res.STAGE_ATTACK:
			participant.serv.combat_service.attack_pawn(delta, true)
		res.STAGE_DISPLAY_SKILL_TARGETS:
			player.display_skill_targets()
		res.STAGE_SELECT_SKILL_TARGET:
			controls.select_skill_target(player, participant.opponent)
		res.STAGE_EXECUTE_SKILL:
			participant.serv.combat_service.execute_skill(delta, true, participant)
		res.STAGE_DISPLAY_ITEM_TARGETS:
			player.display_item_targets()
		res.STAGE_SELECT_ITEM_TARGET:
			controls.select_item_target(player)
		res.STAGE_EXECUTE_ITEM:
			participant.serv.combat_service.execute_item(delta, participant)


## Handles the Ashen Legion AI turn state machine.
func handle_opponent_turn(delta: float, opponent: TacticsOpponent, participant: TacticsParticipant) -> void:
	res.targets = participant.get_node("%TacticsPlayer")
	controls.set_actions_menu_visibility(false, null)
	if res.stage > res.STAGE_MOVE_PAWN:
		res.stage = res.STAGE_SELECT_PAWN
	match res.stage:
		res.STAGE_SELECT_PAWN:
			opponent.choose_pawn()
		res.STAGE_SHOW_ACTIONS:
			opponent.chase_nearest_enemy()
		res.STAGE_SHOW_MOVEMENTS:
			opponent.is_pawn_done_moving()
		res.STAGE_SELECT_LOCATION:
			opponent.choose_pawn_to_attack()
		res.STAGE_MOVE_PAWN:
			if res.selected_skill and res.target_tile:
				participant.serv.combat_service.execute_skill(delta, false, participant)
			else:
				participant.serv.combat_service.attack_pawn(delta, false)


## Checks if any living pawn belonging to the participant can still act.
func can_act(parent: Node3D) -> bool:
	for child: Node in parent.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.can_act():
			return true
	return false


## Resets the participant's turn for all living pawns.
func reset_turn(parent: Node3D) -> void:
	res.turn_just_started = true
	for child: Node in parent.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.is_alive():
			p.reset_turn()


## Ends all remaining Vanguard actions for this phase.
func skip_turn(player: TacticsPlayer) -> void:
	for child: Node in player.get_children():
		var pawn: TacticsPawn = child as TacticsPawn
		if is_instance_valid(pawn) and pawn.is_alive():
			pawn.end_pawn_turn()
	res.selected_skill = null
	res.selected_item_id = ""
	res.target_tile = null
	res.stage = res.STAGE_SELECT_PAWN
