class_name TacticsParticipantCombatService
extends RefCounted
## Service class for executing basic attacks, skills, and War Supply items.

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


## Advances stage after an attack, skill, or item resolves.
func _finish_action(is_player: bool) -> void:
	res.attackable_pawn = null
	res.selected_skill = null
	res.selected_item_id = ""
	res.target_tile = null
	if res.display_opponent_stats:
		res.display_opponent_stats = false

	if not is_instance_valid(res.curr_pawn) or not res.curr_pawn.can_act() or not is_player:
		res.stage = res.STAGE_SELECT_PAWN
	else:
		res.stage = res.STAGE_SHOW_ACTIONS


## Handles a basic attack action.
func attack_pawn(delta: float, is_player: bool) -> void:
	if not is_instance_valid(res.curr_pawn):
		res.stage = res.STAGE_SELECT_PAWN
		return
	if not is_instance_valid(res.attackable_pawn) or not res.attackable_pawn.is_alive():
		res.curr_pawn.res.can_attack = false
	else:
		if not res.curr_pawn.attack_target_pawn(res.attackable_pawn, delta, res):
			return
		controls.set_actions_menu_visibility(false, res.attackable_pawn)
		camera.target = res.curr_pawn
	_finish_action(is_player)


## Handles a class skill or dark art execution.
func execute_skill(delta: float, is_player: bool, participant: TacticsParticipant) -> void:
	if not is_instance_valid(res.curr_pawn) or not res.selected_skill or not res.target_tile:
		if is_instance_valid(res.curr_pawn):
			res.curr_pawn.res.can_attack = false
		_finish_action(is_player)
		return

	var target_group: Node3D = participant.player if (
		(is_player and res.selected_skill.is_healing)
		or (not is_player and not res.selected_skill.is_healing)
	) else participant.opponent
	var candidates: Array = target_group.get_children()

	if not res.curr_pawn.execute_skill(
			res.target_tile, res.selected_skill, candidates, delta, is_player, res, participant.arena):
		return

	camera.target = res.curr_pawn
	_finish_action(is_player)


## Handles a War Supply consumable item execution.
func execute_item(delta: float, _participant: TacticsParticipant) -> void:
	if not is_instance_valid(res.curr_pawn) or not is_instance_valid(res.attackable_pawn) or res.selected_item_id == "":
		_finish_action(true)
		return

	if not res.curr_pawn.execute_supply_item(res.attackable_pawn, res.selected_item_id, delta, res):
		return

	camera.target = res.curr_pawn
	_finish_action(true)
