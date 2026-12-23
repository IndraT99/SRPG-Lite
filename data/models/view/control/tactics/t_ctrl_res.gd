class_name TacticsControlsResource
extends Resource
## Resource class for managing tactics controls, action signals, and UI routing.

signal called_set_actions_menu_visibility(v: bool, p: TacticsPawn)
signal called_move_camera(delta: float)
signal called_select_pawn(player: TacticsPlayer)
signal called_select_pawn_to_attack
signal called_select_skill_target(player: TacticsPlayer, opponent: TacticsOpponent)
signal called_select_item_target(player: TacticsPlayer)
signal called_select_new_location
signal called_set_cursor_shape_to_move
signal called_set_cursor_shape_to_arrow

@export var is_joystick: bool = false
@export var input_hints_folded: bool = true

## Mapping of primary action button node names to handler methods on TacticsControls.
var actions: Dictionary = {
	"Move": "_player_wants_to_move",
	"Attack": "_player_wants_to_attack",
	"Skills": "_player_wants_to_open_skills",
	"Items": "_player_wants_to_open_items",
	"Wait": "_player_wants_to_wait",
	"Debug_next_turn": "_player_wants_to_skip_turn",
	"Cancel": "_player_wants_to_cancel",
}


func set_actions_menu_visibility(v: bool, p: TacticsPawn) -> void:
	called_set_actions_menu_visibility.emit(v, p)


func move_camera(delta: float) -> void:
	called_move_camera.emit(delta)


func select_pawn(player: TacticsPlayer) -> void:
	called_select_pawn.emit(player)


func select_pawn_to_attack() -> void:
	called_select_pawn_to_attack.emit()


func select_skill_target(player: TacticsPlayer, opponent: TacticsOpponent) -> void:
	called_select_skill_target.emit(player, opponent)


func select_item_target(player: TacticsPlayer) -> void:
	called_select_item_target.emit(player)


func select_new_location() -> void:
	called_select_new_location.emit()


func set_cursor_shape_to_move() -> void:
	called_set_cursor_shape_to_move.emit()


func set_cursor_shape_to_arrow() -> void:
	called_set_cursor_shape_to_arrow.emit()
