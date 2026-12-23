class_name TacticalSupplyService
extends RefCounted
## Manages shared Vanguard consumable War Supplies during battle.

var inventory: Dictionary = {}


func _init() -> void:
	reset_supplies()


## Restores the standard Vanguard supply stock at the start of each chapter.
func reset_supplies() -> void:
	inventory = {
		"crimson_draught": {
			"id": "crimson_draught",
			"name": "Crimson Draught",
			"desc": "Restores 28 HP to self or an adjacent ally.",
			"count": 2,
			"range": 1,
			"heal_hp": 28,
			"restore_mp": 0,
			"statuses": [],
			"status_turns": 0,
		},
		"aether_vial": {
			"id": "aether_vial",
			"name": "Aether Vial",
			"desc": "Restores 25 MP to self or an adjacent ally.",
			"count": 2,
			"range": 1,
			"heal_hp": 0,
			"restore_mp": 25,
			"statuses": [],
			"status_turns": 0,
		},
		"ironbark_tonic": {
			"id": "ironbark_tonic",
			"name": "Ironbark Tonic",
			"desc": "Heals 10 HP + grants Shield & Haste (2t).",
			"count": 1,
			"range": 1,
			"heal_hp": 10,
			"restore_mp": 0,
			"statuses": ["shield", "haste"],
			"status_turns": 2,
		},
	}


## Returns all supply items that still have at least 1 charge left.
func get_available_items() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for key: String in inventory.keys():
		var item: Dictionary = inventory[key] as Dictionary
		if int(item.get("count", 0)) > 0:
			result.append(item)
	return result


## Returns whether any supply item remains available.
func has_any_items() -> bool:
	return get_available_items().size() > 0


## Returns the dictionary entry for an item id (or empty Dictionary if missing).
func get_item(item_id: String) -> Dictionary:
	if inventory.has(item_id):
		return inventory[item_id] as Dictionary
	return {}


## Consumes 1 charge of the given item id. Returns true if successful.
func consume_item(item_id: String) -> bool:
	if not inventory.has(item_id):
		return false
	var item: Dictionary = inventory[item_id] as Dictionary
	var curr_count: int = int(item.get("count", 0))
	if curr_count <= 0:
		return false
	item["count"] = curr_count - 1
	return true
