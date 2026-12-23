class_name TacticsPawnHudService
extends RefCounted
## Service class for managing the overhead HUD of a pawn on the tactical board.


## Updates the health display of the pawn's overhead 3D label.
func update_character_health(pawn: TacticsPawn) -> void:
	var health_label: Label3D = pawn.get_node_or_null("Character/CharacterUI/HealthLabel") as Label3D
	if health_label:
		health_label.text = "%d/%d" % [pawn.stats.curr_health, pawn.stats.max_health]


## Applies a subdued tint to a pawn's sprite when it has finished acting this phase.
func tint_when_unable_to_act(pawn: TacticsPawn) -> void:
	if pawn.res.is_defeated:
		return
	var char_node: TacticsPawnSprite = pawn.get_node("Character") as TacticsPawnSprite
	if not pawn.can_act():
		char_node.modulate = Color(0.55, 0.55, 0.62, 1.0)
	elif char_node.modulate.is_equal_approx(Color(0.55, 0.55, 0.62, 1.0)):
		char_node.modulate = Color(1.0, 1.0, 1.0, 1.0)
