class_name TacticsSkillResource
extends Resource
## Defines a tactical class skill or dark art in Niskala: Crown of Ashes.

@export var skill_id: String = ""
@export var skill_name: String = ""
@export var description: String = ""
@export var mp_cost: int = 10
@export var skill_range: int = 1
@export var aoe_radius: int = 0
@export var power: int = 15
@export var is_healing: bool = false
@export var ignores_half_def: bool = false
@export var bonus_crit: int = 0
@export var status_effect: String = ""
@export var status_duration: int = 0


## Helper factory to create a configured TacticsSkillResource instance.
static func create_skill(
		id: String,
		name_val: String,
		desc: String,
		cost: int,
		rng: int,
		aoe: int,
		pwr: int,
		healing: bool = false,
		ignore_def: bool = false,
		crit_bonus: int = 0,
		effect: String = "",
		duration: int = 0) -> TacticsSkillResource:
	var s: TacticsSkillResource = TacticsSkillResource.new()
	s.skill_id = id
	s.skill_name = name_val
	s.description = desc
	s.mp_cost = cost
	s.skill_range = rng
	s.aoe_radius = aoe
	s.power = pwr
	s.is_healing = healing
	s.ignores_half_def = ignore_def
	s.bonus_crit = crit_bonus
	s.status_effect = effect
	s.status_duration = duration
	return s


## Returns the signature skill list for a given class expertise name.
static func get_skills_for_expertise(expertise_name: String) -> Array[TacticsSkillResource]:
	var list: Array[TacticsSkillResource] = []
	match expertise_name:
		"Aegis Bastion":
			list.append(create_skill(
				"crushing_aegis", "Crushing Aegis",
				"Heavy shield strike that weakens foe ATK by 30%.",
				10, 1, 0, 24, false, false, 0, "weaken", 2))
			list.append(create_skill(
				"iron_bulwark", "Iron Bulwark",
				"Restores HP and grants +5 DEF Shield for 2 turns.",
				12, 1, 0, 14, true, false, 0, "shield", 2))
		"Shadowbow":
			list.append(create_skill(
				"tempest_bolt", "Tempest Bolt",
				"Armor-piercing arrow ignoring 50% DEF with high Crit.",
				12, 6, 0, 21, false, true, 25, "", 0))
			list.append(create_skill(
				"gale_stride", "Gale Stride",
				"Restores light HP and grants +2 Move Haste for 2 turns.",
				10, 2, 0, 10, true, false, 0, "haste", 2))
		"Pyro Alchemist":
			list.append(create_skill(
				"cinder_flask", "Cinder Flask",
				"Explosive alchemical bomb dealing AoE damage + Burn.",
				15, 3, 1, 16, false, false, 0, "burn", 2))
			list.append(create_skill(
				"elixir_mist", "Elixir Mist",
				"Restorative vapor healing all allies in a 1-tile splash.",
				14, 3, 1, 18, true, false, 0, "", 0))
		"Astral Luminary":
			list.append(create_skill(
				"radiant_mend", "Radiant Mend",
				"Potent astral heal that purges Burn and Weaken.",
				12, 4, 0, 26, true, false, 0, "cleanse", 0))
			list.append(create_skill(
				"starfall_judgment", "Starfall Judgment",
				"Calls down astral fire in a 1-tile AoE.",
				18, 4, 1, 20, false, false, 10, "", 0))
		"Ash Weaver":
			list.append(create_skill(
				"necro_bolt", "Necro Bolt",
				"Blighted bolt that saps the target's strength.",
				12, 4, 0, 17, false, false, 0, "weaken", 2))
		"Ashen Sovereign":
			list.append(create_skill(
				"cataclysm_cleave", "Cataclysm Cleave",
				"Scorching royal wave dealing AoE damage + Burn.",
				16, 2, 1, 24, false, false, 10, "burn", 2))
	return list
