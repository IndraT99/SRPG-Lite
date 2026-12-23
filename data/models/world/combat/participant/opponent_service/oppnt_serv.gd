class_name TacticsOpponentService
extends RefCounted
## Service class for Ashen Legion enemy AI decision-making.

var res: TacticsParticipantResource
var camera: TacticsCameraResource
var controls: TacticsControlsResource
var arena: TacticsArena


func _init(
		_res: TacticsParticipantResource,
		_camera: TacticsCameraResource,
		_controls: TacticsControlsResource,
		_arena: TacticsArena) -> void:
	res = _res
	camera = _camera
	controls = _controls
	arena = _arena


## Checks if all living opponent pawns are centered on valid tiles.
func is_pawn_configured(opponent: TacticsOpponent) -> bool:
	for child: Node in opponent.get_children():
		var pawn: TacticsPawn = child as TacticsPawn
		if is_instance_valid(pawn) and pawn.is_alive():
			if not pawn.center():
				return false
	return true


## Picks the next living opponent pawn able to act.
func choose_pawn(opponent: TacticsOpponent) -> void:
	arena.reset_all_tile_markers()
	res.selected_skill = null
	res.target_tile = null
	for child: Node in opponent.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.can_act() and p.is_alive():
			res.curr_pawn = p
			res.inspected_pawn = p
			res.stage = res.STAGE_SHOW_ACTIONS
			return


## Moves the enemy pawn toward the nearest living Vanguard hero.
func chase_nearest_enemy(opponent: TacticsOpponent, player_node: Node) -> void:
	if not is_instance_valid(res.curr_pawn) or not res.curr_pawn.is_alive():
		res.stage = res.STAGE_SELECT_PAWN
		return
	if not res.curr_pawn.res.can_move:
		# Fix infinite loop: evaluate attack/skill immediately if already unable to move
		res.stage = res.STAGE_SELECT_LOCATION
		return

	arena.reset_all_tile_markers()
	var mov_range: int = res.curr_pawn.stats.get_effective_movement()
	arena.process_surrounding_tiles(
		res.curr_pawn.get_tile(),
		float(res.curr_pawn.stats.jump),
		opponent.get_children())
	arena.mark_reachable_tiles(res.curr_pawn.get_tile(), float(mov_range))

	var to_tile: TacticsTile = arena.get_nearest_target_adjacent_tile(res.curr_pawn, player_node.get_children())
	if to_tile and to_tile != res.curr_pawn.get_tile():
		res.curr_pawn.res.pathfinding_tilestack = arena.get_pathfinding_tilestack(to_tile)
		camera.target = to_tile
		res.stage = res.STAGE_SHOW_MOVEMENTS
	else:
		res.curr_pawn.res.can_move = false
		res.stage = res.STAGE_SELECT_LOCATION


## Advances once pathfinding stack finishes emptying.
func is_pawn_done_moving() -> void:
	if not is_instance_valid(res.curr_pawn):
		res.stage = res.STAGE_SELECT_PAWN
		return
	if res.curr_pawn.res.pathfinding_tilestack.is_empty():
		res.stage = res.STAGE_SELECT_LOCATION


## Evaluates offensive skills first (if MP allows), then falls back to basic attack.
func choose_pawn_to_attack() -> void:
	if not is_instance_valid(res.curr_pawn) or not res.curr_pawn.is_alive():
		res.stage = res.STAGE_SELECT_PAWN
		return

	res.selected_skill = null
	res.target_tile = null
	res.attackable_pawn = null

	# 1. Try dark skill if available and affordable
	for skill: TacticsSkillResource in res.curr_pawn.stats.skills:
		if not skill.is_healing and res.curr_pawn.stats.curr_mp >= skill.mp_cost:
			arena.reset_all_tile_markers()
			arena.process_surrounding_tiles(res.curr_pawn.get_tile(), max(float(skill.skill_range), 2.0))
			arena.mark_attackable_tiles(res.curr_pawn.get_tile(), float(skill.skill_range))
			var skill_target: TacticsPawn = arena.get_weakest_attackable_pawn(res.targets.get_children())
			if is_instance_valid(skill_target) and skill_target.is_alive():
				res.selected_skill = skill
				res.target_tile = skill_target.get_tile()
				res.attackable_pawn = skill_target
				camera.target = skill_target
				res.stage = res.STAGE_MOVE_PAWN
				return

	# 2. Fallback to basic attack
	arena.reset_all_tile_markers()
	var atk_rng: float = float(res.curr_pawn.stats.attack_range)
	arena.process_surrounding_tiles(res.curr_pawn.get_tile(), max(atk_rng, 2.0))
	arena.mark_attackable_tiles(res.curr_pawn.get_tile(), atk_rng)

	res.attackable_pawn = arena.get_weakest_attackable_pawn(res.targets.get_children())
	if is_instance_valid(res.attackable_pawn):
		camera.target = res.attackable_pawn

	res.stage = res.STAGE_MOVE_PAWN
