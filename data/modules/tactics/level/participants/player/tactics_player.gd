class_name TacticsPlayer
extends TacticsParticipant
## Handles Vanguard player-specific actions and targeting overlays.

var player_serv: TacticsPlayerService


func _ready() -> void:
	super._ready()
	player_serv = TacticsPlayerService.new(res, camera, controls, arena)


func _physics_process(_delta: float) -> void:
	var opp_node: Node = get_node_or_null("../TacticsOpponent")
	if opp_node:
		player_serv.toggle_enemy_stats(opp_node)


func is_pawn_configured() -> bool:
	return player_serv.is_pawn_configured(self)


func show_available_pawn_actions() -> void:
	player_serv.show_available_pawn_actions()


func show_available_movements() -> void:
	player_serv.show_available_movements()


func display_attackable_targets() -> void:
	player_serv.display_attackable_targets()


func display_skill_targets() -> void:
	player_serv.display_skill_targets()


func display_item_targets() -> void:
	player_serv.display_item_targets()


func move_pawn() -> void:
	player_serv.move_pawn()
