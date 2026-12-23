class_name TacticsPawn
extends CharacterBody3D
## Represents a tactical unit on the grid handling movement, combat, popups, and defeat state.

@export var controls: TacticsControlsResource = load("res://data/models/view/control/tactics/control.tres")

var res: TacticsPawnResource
var serv: TacticsPawnService

@onready var stats: Stats = $Expertise/Stats
@onready var expertise: String = $Expertise/Stats.expertise
@onready var character: TacticsPawnSprite = $Character


func _ready() -> void:
	res = TacticsPawnResource.new()
	serv = TacticsPawnService.new()
	serv.setup(self)
	controls.set_actions_menu_visibility(false, self)
	show_pawn_stats(false)


func _physics_process(delta: float) -> void:
	if res.is_defeated:
		return
	serv.process(self, delta)


## Centers the pawn on its current tile.
func center() -> bool:
	if res.is_defeated:
		return true
	return character.adjust_to_center(self)


## Returns the human-readable display name for this unit.
func get_display_name() -> String:
	if stats.override_name != "":
		return stats.override_name
	if stats.expertise != "":
		return stats.expertise
	return name


## Shows or hides the pawn's floating 3D stats UI.
func show_pawn_stats(v: bool) -> void:
	if res.is_defeated:
		$Character/CharacterUI.visible = false
		return
	$Character/CharacterUI.visible = v


## Gets the tile the pawn is currently standing on.
func get_tile() -> TacticsTile:
	return $Tile.get_collider() as TacticsTile


## Checks if the pawn is alive.
func is_alive() -> bool:
	return stats.curr_health > 0 and not res.is_defeated


## Checks if the pawn can move.
func can_pawn_move() -> bool:
	return res.can_move and is_alive()


## Checks if the pawn can attack.
func can_pawn_attack() -> bool:
	return res.can_attack and is_alive()


## Checks if the pawn can perform any action.
func can_act() -> bool:
	return (res.can_move or res.can_attack) and is_alive()


## Resets the pawn's turn state.
func reset_turn() -> void:
	if is_alive():
		res.reset_turn()


## Called at the beginning of this pawn's faction phase.
## Returns a combat log message if Burn damage triggered.
func on_turn_start() -> String:
	if not is_alive():
		return ""
	reset_turn()
	var burn_dmg: int = stats.tick_turn_start()
	if burn_dmg > 0:
		flash_sprite(Color(1.0, 0.45, 0.15, 1.0))
		spawn_floating_text("-%d BURN" % burn_dmg, Color(1.0, 0.52, 0.18, 1.0))
		return "[color=#ff944d]%s suffers %d Burn damage.[/color]" % [get_display_name(), burn_dmg]
	return ""


## Ends the pawn's turn.
func end_pawn_turn() -> void:
	res.end_pawn_turn()


## Spawns a rising billboard 3D combat popup label above the unit.
func spawn_floating_text(msg: String, col: Color) -> void:
	var popup: Label3D = Label3D.new()
	popup.text = msg
	popup.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	popup.font_size = 46
	popup.outline_size = 10
	popup.outline_modulate = Color(0.05, 0.05, 0.08, 0.96)
	popup.modulate = col
	popup.position = Vector3(0.0, 2.05, 0.0)
	add_child(popup)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position:y", 2.95, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "modulate:a", 0.0, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(popup.queue_free)


## Flashes the unit sprite with a brief impact or heal tint.
func flash_sprite(col: Color) -> void:
	var base_color: Color = Color(1.0, 1.0, 1.0, 1.0) if can_act() else Color(0.55, 0.55, 0.6, 1.0)
	var char_sprite: TacticsPawnSprite = $Character as TacticsPawnSprite
	char_sprite.modulate = col
	var tween: Tween = create_tween()
	tween.tween_property(char_sprite, "modulate", base_color, 0.25)


## Marks unit defeated, disables tile collision immediately, and fades out sprite.
## Returns true only on the transition into defeat.
func check_and_handle_defeat() -> bool:
	if stats.curr_health > 0 or res.is_defeated:
		return false
	res.is_defeated = true
	res.can_move = false
	res.can_attack = false
	collision_layer = 0
	$Character/CharacterUI.visible = false
	var char_sprite: TacticsPawnSprite = $Character as TacticsPawnSprite
	char_sprite.modulate = Color(0.95, 0.2, 0.25, 1.0)
	var tween: Tween = create_tween()
	tween.tween_property(char_sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func() -> void: visible = false)
	return true


## Executes a basic attack against target_pawn.
func attack_target_pawn(target_pawn: TacticsPawn, delta: float, participant_res: TacticsParticipantResource = null) -> bool:
	return serv.attack_target_pawn(self, target_pawn, delta, participant_res)


## Executes a class skill or dark art on target_tile.
func execute_skill(
		target_tile: TacticsTile,
		skill: TacticsSkillResource,
		candidates: Array,
		delta: float,
		is_player: bool,
		participant_res: TacticsParticipantResource,
		arena: TacticsArena) -> bool:
	return serv.execute_skill(self, target_tile, skill, candidates, delta, is_player, participant_res, arena)


## Uses a shared Vanguard supply item on target_pawn.
func execute_supply_item(
		target_pawn: TacticsPawn,
		item_id: String,
		delta: float,
		participant_res: TacticsParticipantResource) -> bool:
	return serv.execute_supply_item(self, target_pawn, item_id, delta, participant_res)


## Moves the pawn along its designated path.
func move_along_path(delta: float) -> void:
	serv.movement.move_along_path(self, delta)
