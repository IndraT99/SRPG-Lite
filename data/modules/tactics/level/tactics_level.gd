class_name TacticsLevel
extends Node3D
## Chapter initialization, atmosphere styling, turn phase tracking & victory/defeat management.

#region: --- Props ---
@export var camera: TacticsCameraResource = load("res://data/models/view/camera/tactics/camera.tres")
@export var camera_boundary_radius: float = 13.0
@export var ui_control: TacticsControlsResource = load("res://data/models/view/control/tactics/control.tres")

@export_category("Chapter Presentation")
@export var chapter_id: int = 1
@export var chapter_title: String = "Chapter I — Outpost of Whispers"
@export var terrain_albedo: Color = Color(0.27, 0.28, 0.34, 1.0)
@export var light_color: Color = Color(1.0, 0.90, 0.78, 1.0)
@export var sky_color: Color = Color(0.07, 0.08, 0.13, 1.0)

var participant: TacticsParticipant
var player: TacticsPlayer = null
var opponent: TacticsOpponent = null
var arena: TacticsArena = null
## 0: init, 1: active battle, 2: battle finished
var turn_stage: int = 0
var _last_phase_is_player: bool = true
var _initial_hero_count: int = 0
#endregion

#region: --- Processing ---
func _ready() -> void:
	if not ui_control:
		push_error("TacticsLevel needs a TacticsControlsResource.")
	if not camera:
		push_error("TacticsLevel needs a TacticsCameraResource.")

	participant = $TacticsParticipant as TacticsParticipant
	player = $TacticsParticipant/TacticsPlayer as TacticsPlayer
	opponent = $TacticsParticipant/TacticsOpponent as TacticsOpponent
	arena = $TacticsArena as TacticsArena

	_initial_hero_count = player.get_child_count()
	participant.res.reset_battle_state(chapter_id, chapter_title)
	arena.configure_tiles()
	_apply_chapter_atmosphere()
	participant.configure(camera, ui_control)

	if camera.boundary_radius != camera_boundary_radius:
		camera.boundary_radius = camera_boundary_radius

	_last_phase_is_player = true
	participant.res.turn_banner_changed.emit(1, true)
	participant.res.log_combat("[color=#f2ca62]=== %s ===[/color]" % chapter_title)
	participant.res.log_combat("Vanguard deploys %d heroes against %d Ashen foes." % [
		_count_living(player), _count_living(opponent)
	])


func _physics_process(delta: float) -> void:
	match turn_stage:
		0:
			_init_turn()
		1:
			_handle_turn(delta)
		2:
			pass
#endregion

#region: --- Methods ---
func _apply_chapter_atmosphere() -> void:
	var terrain_mesh: MeshInstance3D = arena.get_node_or_null("Terrain") as MeshInstance3D
	if terrain_mesh:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = terrain_albedo
		mat.roughness = 0.85
		mat.metallic_specular = 0.08
		terrain_mesh.material_override = mat

	var sun: DirectionalLight3D = arena.get_node_or_null("s") as DirectionalLight3D
	if sun:
		sun.light_color = light_color
		sun.light_energy = 1.15

	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky_color
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = sky_color.lerp(Color(0.55, 0.56, 0.65, 1.0), 0.55)
	env.ambient_light_energy = 0.9
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "ChapterEnvironment"
	world_env.environment = env
	add_child(world_env)


func _count_living(group_node: Node3D) -> int:
	if not group_node:
		return 0
	var count: int = 0
	for child: Node in group_node.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.is_alive():
			count += 1
	return count


func _tick_faction_turn_start(group_node: Node3D) -> void:
	for child: Node in group_node.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.is_alive():
			var log_msg: String = p.on_turn_start()
			if log_msg != "":
				participant.res.log_combat(log_msg)


func _check_battle_outcome() -> bool:
	var living_heroes: int = _count_living(player)
	var living_foes: int = _count_living(opponent)

	if living_foes == 0 or living_heroes == 0:
		turn_stage = 2
		var is_victory: bool = living_foes == 0
		ui_control.set_actions_menu_visibility(false, null)
		arena.reset_all_tile_markers()
		var summary: Dictionary = {
			"turns": participant.res.turn_number,
			"survivors": living_heroes,
			"total_heroes": _initial_hero_count,
			"defeated_foes": participant.res.enemies_defeated,
			"chapter_id": chapter_id,
			"chapter_title": chapter_title,
		}
		if is_victory:
			participant.res.log_combat("[color=#f2ca62]VICTORY! The Ashen Legion has been broken.[/color]")
		else:
			participant.res.log_combat("[color=#ff4d5a]DEFEAT! The Vanguard has fallen.[/color]")
		participant.res.battle_finished.emit(is_victory, summary)
		return true
	return false


func _init_turn() -> void:
	if participant.is_configured(player) and participant.is_configured(opponent):
		turn_stage = 1


func _handle_turn(delta: float) -> void:
	if _check_battle_outcome():
		return

	if participant.can_act(player):
		if not _last_phase_is_player:
			_last_phase_is_player = true
			participant.res.is_player_phase = true
			participant.res.turn_banner_changed.emit(participant.res.turn_number, true)
			participant.res.log_combat("[color=#f2ca62]Turn %d — Vanguard Phase[/color]" % participant.res.turn_number)
		if not participant.is_configured(player):
			participant.configure(camera, ui_control)
		participant.act(delta, true, player)

	elif participant.can_act(opponent):
		if _last_phase_is_player:
			_last_phase_is_player = false
			participant.res.is_player_phase = false
			participant.res.stage = participant.res.STAGE_SELECT_PAWN
			participant.res.turn_banner_changed.emit(participant.res.turn_number, false)
			participant.res.log_combat("[color=#ff5c66]Turn %d — Ashen Legion Phase[/color]" % participant.res.turn_number)
		if not participant.is_configured(opponent):
			participant.configure(camera, ui_control)
		participant.act(delta, false, opponent)

	else:
		participant.res.turn_number += 1
		_tick_faction_turn_start(player)
		_tick_faction_turn_start(opponent)
		player.reset_turn(player)
		opponent.reset_turn(opponent)
		_last_phase_is_player = true
		participant.res.is_player_phase = true
		participant.res.stage = participant.res.STAGE_SELECT_PAWN
		participant.res.turn_banner_changed.emit(participant.res.turn_number, true)
		participant.res.log_combat("[color=#f2ca62]Turn %d — Vanguard Phase (MP +5)[/color]" % participant.res.turn_number)
#endregion
