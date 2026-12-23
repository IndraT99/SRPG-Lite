class_name Stats
extends Node
## Runtime unit statistics, MP, status effects, EXP progression and class skills.

## Dictionary to store optional stat modifiers
var modifiers: Dictionary = {}
## Display name for the character
var override_name: String = ""
## Expertise (class) of the character
var expertise: String = ""
## Short lore title for the character
var lore_title: String = ""
## Current level of the character
var level: int = 1
## Current experience points (100 to level up)
var exp: int = 0

#region Base Stats
## Movement Points (grid radius the pawn can move)
var movement: int = 3
## Jump height
var jump: int = 1
## Maximum health
var max_health: int = 30
## Current health
var curr_health: int = 30
## Maximum MP
var max_mp: int = 25
## Current MP
var curr_mp: int = 25
## Sprite path
var sprite: String = ""
#endregion

#region Combat Stats
## Attack power
var attack_power: int = 10
## Attack range
var attack_range: int = 1
## Defense mitigation
var defense: int = 2
## Critical strike chance (%)
var crit_rate: int = 10
#endregion

#region Status & Skills
## Active status effects mapping effect_name -> remaining turns
var status_effects: Dictionary = {}
## Signature skills loaded from class expertise
var skills: Array[TacticsSkillResource] = []
#endregion


## Initialize stats from a StatsResource
func import_stats(stats_res: StatsResource) -> void:
	override_name = stats_res.override_name
	expertise = stats_res.expertise
	lore_title = stats_res.lore_title
	level = stats_res.level
	exp = 0
	movement = stats_res.movement
	stats_res.set_jump()
	jump = int(max(1.0, floor(float(movement) / 2.0)))
	max_health = stats_res.max_health
	curr_health = max_health
	max_mp = stats_res.max_mp
	curr_mp = max_mp
	sprite = stats_res.sprite
	attack_power = stats_res.attack_power
	attack_range = stats_res.attack_range
	defense = stats_res.defense
	crit_rate = stats_res.crit_rate
	status_effects.clear()
	skills = TacticsSkillResource.get_skills_for_expertise(expertise)


## Adds delta (negative for damage, positive for healing) to current health, clamped to [0, max_health].
func apply_to_curr_health(delta_hp: int) -> void:
	curr_health = clampi(curr_health + delta_hp, 0, max_health)


## Returns effective attack power after status modifiers (e.g. Weaken = -30%).
func get_effective_attack() -> int:
	if status_effects.has("weaken"):
		return maxi(1, int(round(float(attack_power) * 0.7)))
	return attack_power


## Returns effective defense after status modifiers (e.g. Shield = +5 DEF).
func get_effective_defense() -> int:
	var total_def: int = defense
	if status_effects.has("shield"):
		total_def += 5
	return total_def


## Returns effective movement range after status modifiers (e.g. Haste = +2 MOV).
func get_effective_movement() -> int:
	var total_mov: int = movement
	if status_effects.has("haste"):
		total_mov += 2
	return total_mov


## Spends MP if available. Returns true if spent successfully.
func spend_mp(cost: int) -> bool:
	if curr_mp < cost:
		return false
	curr_mp -= cost
	return true


## Restores MP clamped to max_mp. Returns the actual MP restored.
func restore_mp(amount: int) -> int:
	var before: int = curr_mp
	curr_mp = clampi(curr_mp + amount, 0, max_mp)
	return curr_mp - before


## Applies a status effect or cleanses negative ailments.
func apply_status(effect: String, turns: int) -> void:
	if effect == "":
		return
	if effect == "cleanse":
		status_effects.erase("burn")
		status_effects.erase("weaken")
		return
	var prev_turns: int = int(status_effects.get(effect, 0))
	status_effects[effect] = maxi(prev_turns, turns)


## Ticks start-of-turn MP regeneration, Burn damage, and status duration decay.
## Returns Burn damage dealt (0 if none).
func tick_turn_start() -> int:
	restore_mp(5)
	var burn_dmg: int = 0
	if status_effects.has("burn") and curr_health > 1:
		burn_dmg = mini(5, maxi(0, curr_health - 1))
		apply_to_curr_health(-burn_dmg)
	var expired: Array[String] = []
	for effect_key: String in status_effects.keys():
		var next_turns: int = int(status_effects[effect_key]) - 1
		if next_turns <= 0:
			expired.append(effect_key)
		else:
			status_effects[effect_key] = next_turns
	for key: String in expired:
		status_effects.erase(key)
	return burn_dmg


## Awards EXP and triggers Level Up at 100 EXP. Returns true if leveled up.
func gain_exp(amount: int) -> bool:
	exp += amount
	if exp >= 100:
		exp -= 100
		level += 1
		max_health += 6
		curr_health = mini(max_health, curr_health + 6)
		max_mp += 5
		curr_mp = mini(max_mp, curr_mp + 5)
		attack_power += 3
		defense += 1
		return true
	return false


## Returns a compact uppercase string of active status tags.
func get_status_tags() -> String:
	if status_effects.is_empty():
		return ""
	var tags: Array[String] = []
	for effect_key: String in status_effects.keys():
		tags.append("[%s %dt]" % [effect_key.to_upper(), int(status_effects[effect_key])])
	return " ".join(tags)
