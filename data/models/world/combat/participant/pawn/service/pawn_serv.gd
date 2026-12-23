class_name TacticsPawnService
extends RefCounted
## Service class for managing pawn operations in Niskala: Crown of Ashes.

var movement: TacticsPawnMovementService
var combat: TacticsPawnCombatService
var animation: TacticsPawnAnimationService
var ui: TacticsPawnHudService
var character: TacticsPawnSprite


func _init() -> void:
	movement = TacticsPawnMovementService.new()
	combat = TacticsPawnCombatService.new()
	animation = TacticsPawnAnimationService.new()
	ui = TacticsPawnHudService.new()


func setup(pawn: TacticsPawn) -> void:
	animation.setup(pawn)


func process(pawn: TacticsPawn, delta: float) -> void:
	var char_sprite: TacticsPawnSprite = pawn.get_node("Character") as TacticsPawnSprite
	char_sprite.rotate_sprite(pawn.global_basis)
	movement.move_along_path(pawn, delta)
	animation.start_animator(pawn)
	ui.tint_when_unable_to_act(pawn)
	ui.update_character_health(pawn)


func attack_target_pawn(
		pawn: TacticsPawn,
		target_pawn: TacticsPawn,
		delta: float,
		participant_res: TacticsParticipantResource = null) -> bool:
	return combat.attack_target_pawn(pawn, target_pawn, delta, participant_res)


func execute_skill(
		caster: TacticsPawn,
		target_tile: TacticsTile,
		skill: TacticsSkillResource,
		candidates: Array,
		delta: float,
		is_player: bool,
		participant_res: TacticsParticipantResource,
		arena: TacticsArena) -> bool:
	return combat.execute_skill(caster, target_tile, skill, candidates, delta, is_player, participant_res, arena)


func execute_supply_item(
		user: TacticsPawn,
		target_pawn: TacticsPawn,
		item_id: String,
		delta: float,
		participant_res: TacticsParticipantResource) -> bool:
	return combat.execute_supply_item(user, target_pawn, item_id, delta, participant_res)
