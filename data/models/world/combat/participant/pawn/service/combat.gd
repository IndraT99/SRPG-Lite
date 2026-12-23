class_name TacticsPawnCombatService
extends RefCounted
## Service class for managing tactical combat, skills, items, elevation, flanking, and EXP.


## Computes tactical damage factoring elevation, flanking/backstab, defense, and crit.
func _compute_tactical_damage(
		attacker: TacticsPawn,
		defender: TacticsPawn,
		raw_power: int,
		ignores_half_def: bool,
		bonus_crit: int) -> Dictionary:
	var def_val: int = defender.stats.get_effective_defense()
	if ignores_half_def:
		def_val = int(floor(float(def_val) * 0.5))
	var base: float = float(maxi(1, raw_power - def_val))
	var tags: Array[String] = []
	var crit_chance: int = attacker.stats.crit_rate + bonus_crit

	# Elevation bonus / penalty
	var height_diff: float = attacker.global_position.y - defender.global_position.y
	if height_diff > 0.4:
		base *= 1.2
		tags.append("HIGH GROUND")
	elif height_diff < -0.4:
		base *= 0.9

	# Facing / Flanking / Backstab bonus
	var dir_to_def: Vector3 = defender.global_position - attacker.global_position
	dir_to_def.y = 0.0
	var def_fwd: Vector3 = defender.global_basis.z
	def_fwd.y = 0.0
	if dir_to_def.length() > 0.01 and def_fwd.length() > 0.01:
		var alignment: float = dir_to_def.normalized().dot(def_fwd.normalized())
		if alignment > 0.5:
			base *= 1.3
			crit_chance += 15
			tags.append("BACKSTAB")
		elif abs(alignment) <= 0.5:
			base *= 1.15
			tags.append("FLANK")

	# Critical strike check
	var is_crit: bool = (randi() % 100) < clampi(crit_chance, 0, 95)
	if is_crit:
		base *= 1.5
		tags.append("CRIT!")

	return {
		"damage": maxi(1, int(round(base))),
		"tags": tags,
		"is_crit": is_crit,
	}


## Awards EXP to a player unit and handles Level Up popup/log.
func _grant_player_exp(
		actor: TacticsPawn,
		amount: int,
		participant_res: TacticsParticipantResource) -> void:
	if not is_instance_valid(actor) or not actor.is_alive():
		return
	var leveled_up: bool = actor.stats.gain_exp(amount)
	if leveled_up:
		actor.flash_sprite(Color(1.0, 0.88, 0.35, 1.0))
		actor.spawn_floating_text("LEVEL UP! Lv.%d" % actor.stats.level, Color(1.0, 0.86, 0.3, 1.0))
		if participant_res:
			participant_res.log_combat(
				"[color=#f2ca62]%s ascends to Level %d! (+HP/+MP/+ATK/+DEF)[/color]" % [
					actor.get_display_name(), actor.stats.level
				])


## Executes a basic attack from pawn to target_pawn.
func attack_target_pawn(
		pawn: TacticsPawn,
		target_pawn: TacticsPawn,
		delta: float,
		participant_res: TacticsParticipantResource = null) -> bool:
	if not is_instance_valid(target_pawn) or not target_pawn.is_alive():
		pawn.res.wait_delay = 0.0
		pawn.res.set_attacking(false)
		return true

	pawn.serv.movement.look_at_direction(pawn, target_pawn.global_position - pawn.global_position)

	if pawn.res.can_attack and pawn.res.wait_delay > TacticsPawnResource.MIN_TIME_FOR_ATTACK / 4.0:
		var result: Dictionary = _compute_tactical_damage(
			pawn, target_pawn, pawn.stats.get_effective_attack(), false, 0)
		var dmg: int = int(result["damage"])
		var tags: Array[String] = result["tags"] as Array[String]
		var is_crit: bool = bool(result["is_crit"])

		target_pawn.stats.apply_to_curr_health(-dmg)
		target_pawn.flash_sprite(Color(1.0, 0.25, 0.28, 1.0))
		var popup_txt: String = "-%d" % dmg
		if not tags.is_empty():
			popup_txt += " " + " ".join(tags)
		var popup_col: Color = Color(1.0, 0.82, 0.25, 1.0) if is_crit else Color(1.0, 0.36, 0.36, 1.0)
		target_pawn.spawn_floating_text(popup_txt, popup_col)

		var was_defeated: bool = target_pawn.check_and_handle_defeat()
		var is_player_attacker: bool = pawn.get_parent() and pawn.get_parent().name == "TacticsPlayer"
		if participant_res:
			var tag_str: String = " [" + ", ".join(tags) + "]" if not tags.is_empty() else ""
			participant_res.log_combat(
				"%s strikes %s for [color=#ff6b6b]%d[/color]%s." % [
					pawn.get_display_name(), target_pawn.get_display_name(), dmg, tag_str
				])
			if was_defeated:
				if not is_player_attacker:
					participant_res.log_combat("[color=#ff4d5a]%s has fallen![/color]" % target_pawn.get_display_name())
				else:
					participant_res.enemies_defeated += 1
					participant_res.log_combat("[color=#f2ca62]%s is vanquished![/color]" % target_pawn.get_display_name())

		if is_player_attacker:
			var exp_gain: int = 35 + (65 if was_defeated else 0)
			_grant_player_exp(pawn, exp_gain, participant_res)

		pawn.res.set_attacking(false)

	if pawn.res.wait_delay < TacticsPawnResource.MIN_TIME_FOR_ATTACK:
		pawn.res.wait_delay += delta
		return false

	pawn.res.wait_delay = 0.0
	return true


## Executes a class skill or dark art targeting a tile (single-target or AoE).
func execute_skill(
		caster: TacticsPawn,
		target_tile: TacticsTile,
		skill: TacticsSkillResource,
		candidates: Array,
		delta: float,
		is_player: bool,
		participant_res: TacticsParticipantResource,
		arena: TacticsArena) -> bool:
	if not skill or not target_tile:
		caster.res.wait_delay = 0.0
		caster.res.set_attacking(false)
		return true

	caster.serv.movement.look_at_direction(caster, target_tile.global_position - caster.global_position)

	if caster.res.can_attack and caster.res.wait_delay > TacticsPawnResource.MIN_TIME_FOR_ATTACK / 4.0:
		if not caster.stats.spend_mp(skill.mp_cost):
			caster.res.wait_delay = 0.0
			caster.res.set_attacking(false)
			return true

		var targets: Array[TacticsPawn] = arena.get_pawns_in_aoe(target_tile, skill.aoe_radius, candidates)
		var total_exp: int = 0
		if skill.is_healing:
			for ally: TacticsPawn in targets:
				ally.stats.apply_to_curr_health(skill.power)
				if skill.status_effect != "":
					ally.stats.apply_status(skill.status_effect, skill.status_duration)
				ally.flash_sprite(Color(0.32, 1.0, 0.65, 1.0))
				var heal_msg: String = "+%d HP" % skill.power
				if skill.status_effect == "cleanse":
					heal_msg += " CLEANSED"
				elif skill.status_effect != "":
					heal_msg += " +" + skill.status_effect.to_upper()
				ally.spawn_floating_text(heal_msg, Color(0.38, 1.0, 0.68, 1.0))
				if participant_res:
					participant_res.log_combat(
						"[color=#5cffb0]%s casts %s on %s (+%d HP).[/color]" % [
							caster.get_display_name(), skill.skill_name, ally.get_display_name(), skill.power
						])
				if is_player:
					total_exp += 35
		else:
			for foe: TacticsPawn in targets:
				var dmg_info: Dictionary = _compute_tactical_damage(
					caster, foe, skill.power, skill.ignores_half_def, skill.bonus_crit)
				var dmg: int = int(dmg_info["damage"])
				var tags: Array[String] = dmg_info["tags"] as Array[String]
				foe.stats.apply_to_curr_health(-dmg)
				if skill.status_effect != "" and foe.stats.curr_health > 0:
					foe.stats.apply_status(skill.status_effect, skill.status_duration)
				foe.flash_sprite(Color(1.0, 0.35, 0.22, 1.0))
				var msg: String = "-%d" % dmg
				if skill.status_effect != "" and foe.stats.curr_health > 0:
					msg += " " + skill.status_effect.to_upper()
				if not tags.is_empty():
					msg += " " + tags[0]
				foe.spawn_floating_text(msg, Color(1.0, 0.68, 0.25, 1.0))
				var was_defeated: bool = foe.check_and_handle_defeat()
				if participant_res:
					participant_res.log_combat(
						"[color=#ffd166]%s[/color] uses [b]%s[/b] on %s for [color=#ff6b6b]%d[/color]!" % [
							caster.get_display_name(), skill.skill_name, foe.get_display_name(), dmg
						])
					if was_defeated:
						if is_player:
							participant_res.enemies_defeated += 1
							participant_res.log_combat("[color=#f2ca62]%s is vanquished![/color]" % foe.get_display_name())
						else:
							participant_res.log_combat("[color=#ff4d5a]%s has fallen![/color]" % foe.get_display_name())
				if is_player:
					total_exp += 40 + (60 if was_defeated else 0)

		if is_player and total_exp > 0:
			_grant_player_exp(caster, total_exp, participant_res)
		elif is_player and targets.is_empty() and participant_res:
			participant_res.log_combat("%s casts %s, hitting no targets." % [caster.get_display_name(), skill.skill_name])

		caster.res.set_attacking(false)

	if caster.res.wait_delay < TacticsPawnResource.MIN_TIME_FOR_ATTACK:
		caster.res.wait_delay += delta
		return false

	caster.res.wait_delay = 0.0
	return true


## Uses a shared Vanguard supply item on target_pawn.
func execute_supply_item(
		user: TacticsPawn,
		target_pawn: TacticsPawn,
		item_id: String,
		delta: float,
		participant_res: TacticsParticipantResource) -> bool:
	if not is_instance_valid(target_pawn) or not target_pawn.is_alive() or not participant_res:
		user.res.wait_delay = 0.0
		user.res.set_attacking(false)
		return true

	user.serv.movement.look_at_direction(user, target_pawn.global_position - user.global_position)

	if user.res.can_attack and user.res.wait_delay > TacticsPawnResource.MIN_TIME_FOR_ATTACK / 4.0:
		var item: Dictionary = participant_res.supplies.get_item(item_id)
		if item.is_empty() or not participant_res.supplies.consume_item(item_id):
			user.res.wait_delay = 0.0
			user.res.set_attacking(false)
			return true

		var heal_hp: int = int(item.get("heal_hp", 0))
		var restore_mp: int = int(item.get("restore_mp", 0))
		var statuses: Array = item.get("statuses", []) as Array
		var status_turns: int = int(item.get("status_turns", 0))
		var popup_parts: Array[String] = []

		if heal_hp > 0:
			target_pawn.stats.apply_to_curr_health(heal_hp)
			popup_parts.append("+%d HP" % heal_hp)
		if restore_mp > 0:
			var got_mp: int = target_pawn.stats.restore_mp(restore_mp)
			popup_parts.append("+%d MP" % got_mp)
		for st: Variant in statuses:
			var st_name: String = str(st)
			target_pawn.stats.apply_status(st_name, status_turns)
			popup_parts.append("+" + st_name.to_upper())

		target_pawn.flash_sprite(Color(0.35, 0.95, 1.0, 1.0) if restore_mp > 0 else Color(0.35, 1.0, 0.65, 1.0))
		target_pawn.spawn_floating_text(
			" ".join(popup_parts),
			Color(0.38, 0.92, 1.0, 1.0) if restore_mp > 0 else Color(0.4, 1.0, 0.68, 1.0))
		participant_res.log_combat(
			"[color=#5ce1ff]%s uses %s on %s (%s).[/color]" % [
				user.get_display_name(), str(item.get("name", "Item")), target_pawn.get_display_name(), ", ".join(popup_parts)
			])
		user.res.set_attacking(false)

	if user.res.wait_delay < TacticsPawnResource.MIN_TIME_FOR_ATTACK:
		user.res.wait_delay += delta
		return false

	user.res.wait_delay = 0.0
	return true
