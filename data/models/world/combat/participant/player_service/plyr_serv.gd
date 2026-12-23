class_name TacticsPlayerService
extends RefCounted
## Service class for Vanguard player overlays and action staging.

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


## Toggles floating overhead stats on living opponent units when targeting.
func toggle_enemy_stats(opponent_node: Node) -> void:
	for child: Node in opponent_node.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if not is_instance_valid(p) or not p.is_alive():
			continue
		if res.display_opponent_stats:
			p.res.pawn_hud_enabled = true
			p.show_pawn_stats(true)
		elif p.res.pawn_hud_enabled:
			p.show_pawn_stats(false)
			p.res.pawn_hud_enabled = false


## Checks if all living player pawns are centered on valid tiles.
func is_pawn_configured(player: TacticsPlayer) -> bool:
	for child: Node in player.get_children():
		var pawn: TacticsPawn = child as TacticsPawn
		if is_instance_valid(pawn) and pawn.is_alive():
			if not pawn.center():
				return false
	return true


## Displays available actions for the current pawn.
func show_available_pawn_actions() -> void:
	if not is_instance_valid(res.curr_pawn):
		res.stage = res.STAGE_SELECT_PAWN
		return
	controls.set_actions_menu_visibility(true, res.curr_pawn)
	arena.reset_all_tile_markers()
	arena.mark_hover_tile(res.curr_pawn.get_tile())


## Displays reachable movement tiles respecting Haste bonus.
func show_available_movements() -> void:
	arena.reset_all_tile_markers()
	var p: TacticsPawn = res.curr_pawn
	if not is_instance_valid(p):
		res.stage = res.STAGE_SELECT_PAWN
		return
	var mov_range: int = p.stats.get_effective_movement()
	camera.target = p
	arena.process_surrounding_tiles(p.get_tile(), float(p.stats.jump), p.get_parent().get_children())
	arena.mark_reachable_tiles(p.get_tile(), float(mov_range))
	res.stage = res.STAGE_SELECT_LOCATION


## Displays basic attack range tiles.
func display_attackable_targets() -> void:
	arena.reset_all_tile_markers()
	var p: TacticsPawn = res.curr_pawn
	if not is_instance_valid(p):
		res.stage = res.STAGE_SELECT_PAWN
		return
	res.display_opponent_stats = true
	camera.target = p
	arena.process_surrounding_tiles(p.get_tile(), float(p.stats.attack_range))
	arena.mark_attackable_tiles(p.get_tile(), float(p.stats.attack_range))
	res.stage = res.STAGE_SELECT_ATTACK_TARGET


## Displays range tiles for the currently selected class skill.
func display_skill_targets() -> void:
	arena.reset_all_tile_markers()
	var p: TacticsPawn = res.curr_pawn
	var skill: TacticsSkillResource = res.selected_skill
	if not is_instance_valid(p) or not skill:
		res.stage = res.STAGE_SHOW_ACTIONS
		return
	camera.target = p
	var rng: float = float(skill.skill_range)
	arena.process_surrounding_tiles(p.get_tile(), max(rng, 2.0))
	if skill.is_healing:
		res.display_opponent_stats = false
		arena.mark_supportable_tiles(p.get_tile(), rng)
	else:
		res.display_opponent_stats = true
		arena.mark_attackable_tiles(p.get_tile(), rng)
	res.stage = res.STAGE_SELECT_SKILL_TARGET


## Displays range tiles (self or adjacent allies) for War Supply items.
func display_item_targets() -> void:
	arena.reset_all_tile_markers()
	var p: TacticsPawn = res.curr_pawn
	if not is_instance_valid(p) or res.selected_item_id == "":
		res.stage = res.STAGE_SHOW_ACTIONS
		return
	res.display_opponent_stats = false
	camera.target = p
	arena.process_surrounding_tiles(p.get_tile(), 2.0)
	arena.mark_supportable_tiles(p.get_tile(), 1.0)
	res.stage = res.STAGE_SELECT_ITEM_TARGET


## Monitors movement completion for the active pawn.
func move_pawn() -> void:
	var p: TacticsPawn = res.curr_pawn
	if not is_instance_valid(p):
		res.stage = res.STAGE_SELECT_PAWN
		return
	controls.set_actions_menu_visibility(false, p)
	if p.res.pathfinding_tilestack.is_empty():
		res.stage = res.STAGE_SELECT_PAWN if not p.can_act() else res.STAGE_SHOW_ACTIONS
