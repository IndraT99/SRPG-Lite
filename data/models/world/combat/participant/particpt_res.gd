class_name TacticsParticipantResource
extends Resource
## Shared attributes, turn state & signals for tactical battle participants.

signal called_skip_turn
signal combat_logged(message: String)
signal turn_banner_changed(turn_number: int, is_player_phase: bool)
signal battle_finished(is_victory: bool, summary: Dictionary)

#region Stage Selection
const STAGE_SELECT_PAWN: int = 0
const STAGE_SHOW_ACTIONS: int = 1
const STAGE_SHOW_MOVEMENTS: int = 2
const STAGE_SELECT_LOCATION: int = 3
const STAGE_MOVE_PAWN: int = 4
const STAGE_DISPLAY_TARGETS: int = 5
const STAGE_SELECT_ATTACK_TARGET: int = 6
const STAGE_ATTACK: int = 7
const STAGE_DISPLAY_SKILL_TARGETS: int = 8
const STAGE_SELECT_SKILL_TARGET: int = 9
const STAGE_EXECUTE_SKILL: int = 10
const STAGE_DISPLAY_ITEM_TARGETS: int = 11
const STAGE_SELECT_ITEM_TARGET: int = 12
const STAGE_EXECUTE_ITEM: int = 13

var stage: int = STAGE_SELECT_PAWN
#endregion

var curr_pawn: TacticsPawn = null:
	set(val):
		curr_pawn = val
		DebugLog.debug_nospam("pawn", val)
var attackable_pawn: TacticsPawn = null
var inspected_pawn: TacticsPawn = null
var selected_skill: TacticsSkillResource = null
var selected_item_id: String = ""
var target_tile: TacticsTile = null
var targets: Node = null

var display_opponent_stats: bool = false
var turn_just_started: bool = true

var supplies: TacticalSupplyService = TacticalSupplyService.new()
var turn_number: int = 1
var is_player_phase: bool = true
var enemies_defeated: int = 0
var current_chapter_id: int = 1
var current_chapter_title: String = "Chapter I — Outpost of Whispers"


## Resets all runtime battle state when loading or retrying a chapter.
func reset_battle_state(chapter_id: int = 1, chapter_title: String = "") -> void:
	stage = STAGE_SELECT_PAWN
	curr_pawn = null
	attackable_pawn = null
	inspected_pawn = null
	selected_skill = null
	selected_item_id = ""
	target_tile = null
	targets = null
	display_opponent_stats = false
	turn_just_started = true
	turn_number = 1
	is_player_phase = true
	enemies_defeated = 0
	current_chapter_id = chapter_id
	current_chapter_title = chapter_title
	supplies.reset_supplies()


## Emits the skip_turn signal.
func skip_turn() -> void:
	called_skip_turn.emit()


## Emits a formatted combat event to the Battle Chronicle HUD.
func log_combat(message: String) -> void:
	combat_logged.emit(message)
