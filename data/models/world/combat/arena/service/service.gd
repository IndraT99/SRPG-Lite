class_name TacticsArenaService
extends RefCounted
## Service class for TacticsArena handling pathfinding, highlights, and AoE selection.

const TILE_SERVICE: GDScript = preload("res://data/models/world/combat/arena/tile_service/service.gd")

var res: TacticsArenaResource


func _init(_res: TacticsArenaResource) -> void:
	res = _res


## Set up the arena by safely connecting shared resource signals.
func setup(arena: TacticsArena) -> void:
	if not res:
		push_error("TacticsArena needs an ArenaResource from /data/models/world/combat/arena/")
		return
	if not res.called_reset_all_tile_markers.is_connected(arena.reset_all_tile_markers):
		res.called_reset_all_tile_markers.connect(arena.reset_all_tile_markers)
	if not res.called_get_pathfinding_tilestack.is_connected(arena.get_pathfinding_tilestack):
		res.called_get_pathfinding_tilestack.connect(arena.get_pathfinding_tilestack)
	if not res.called_mark_hover_tile.is_connected(arena.mark_hover_tile):
		res.called_mark_hover_tile.connect(arena.mark_hover_tile)


## Disconnect shared resource signals cleanly on chapter unload.
func cleanup(arena: TacticsArena) -> void:
	if not res:
		return
	if res.called_reset_all_tile_markers.is_connected(arena.reset_all_tile_markers):
		res.called_reset_all_tile_markers.disconnect(arena.reset_all_tile_markers)
	if res.called_get_pathfinding_tilestack.is_connected(arena.get_pathfinding_tilestack):
		res.called_get_pathfinding_tilestack.disconnect(arena.get_pathfinding_tilestack)
	if res.called_mark_hover_tile.is_connected(arena.mark_hover_tile):
		res.called_mark_hover_tile.disconnect(arena.mark_hover_tile)


## Reset markers for all tiles in the arena.
func reset_all_tile_markers(arena: TacticsArena) -> void:
	var tiles_node: Node = arena.get_node_or_null("Tiles")
	if not tiles_node:
		return
	for child: Node in tiles_node.get_children():
		var tile: TacticsTile = child as TacticsTile
		if tile:
			tile.reset_markers()


## Configure tiles in the arena.
func configure_tiles(arena: TacticsArena) -> void:
	var tiles_node: Node3D = arena.get_node("Tiles") as Node3D
	tiles_node.visible = true
	TILE_SERVICE.tiles_into_staticbodies(tiles_node)


## BFS tile processing around a root tile.
func process_surrounding_tiles(root_tile: TacticsTile, height: float, allies_on_map: Array = []) -> void:
	if not root_tile:
		return
	var tiles_process_q: Array[TacticsTile] = [root_tile]

	while not tiles_process_q.is_empty():
		var curr_tile: TacticsTile = tiles_process_q.pop_front() as TacticsTile
		var neighbors: Array = curr_tile.get_neighbors(height)
		for obj: Variant in neighbors:
			var neighbor: TacticsTile = obj as TacticsTile
			if not neighbor:
				continue
			if not neighbor.pf_root and neighbor != root_tile:
				var occupier: Object = neighbor.get_tile_occupier()
				if not neighbor.is_taken():
					neighbor.pf_root = curr_tile
					neighbor.pf_distance = curr_tile.pf_distance + 1.0
					tiles_process_q.push_back(neighbor)
				elif allies_on_map.size() == 0:
					# Ranged targeting BFS can pass over occupied tiles
					neighbor.pf_root = curr_tile
					neighbor.pf_distance = curr_tile.pf_distance + 1.0
					tiles_process_q.push_back(neighbor)
				elif occupier in allies_on_map:
					# Movement BFS may pass through living allies
					neighbor.pf_root = curr_tile
					neighbor.pf_distance = curr_tile.pf_distance + 1.0
					tiles_process_q.push_back(neighbor)


## Builds the pathfinding global position stack leading to `to`.
func get_pathfinding_tilestack(to: TacticsTile) -> Array:
	var path_tiles_stack: Array = []
	var cursor: TacticsTile = to
	while cursor:
		cursor.hover = true
		path_tiles_stack.push_front(cursor.global_position)
		cursor = cursor.pf_root

	res.path_tiles_stack = path_tiles_stack
	return path_tiles_stack


## Returns the nearest free tile adjacent to any living target pawn.
func get_nearest_target_adjacent_tile(pawn: TacticsPawn, target_pawns: Array) -> TacticsTile:
	var nearest_target: TacticsTile = null

	for node: Variant in target_pawns:
		var target_pawn: TacticsPawn = node as TacticsPawn
		if not is_instance_valid(target_pawn) or not target_pawn.is_alive():
			continue
		var target_tile: TacticsTile = target_pawn.get_tile()
		if not target_tile:
			continue
		for n_obj: Variant in target_tile.get_neighbors(float(pawn.stats.jump)):
			var neighbor: TacticsTile = n_obj as TacticsTile
			if not neighbor:
				continue
			if neighbor.pf_distance > 0.0 and not neighbor.is_taken():
				if not nearest_target or neighbor.pf_distance < nearest_target.pf_distance:
					nearest_target = neighbor

	while nearest_target and not nearest_target.reachable:
		nearest_target = nearest_target.pf_root

	if nearest_target:
		return nearest_target
	DebugLog.debug_nospam("nearest_target", pawn)
	return pawn.get_tile()


## Returns the weakest living attackable pawn from candidate pawns.
func get_weakest_attackable_pawn(pawn_arr: Array) -> TacticsPawn:
	var weakest: TacticsPawn = null
	for node: Variant in pawn_arr:
		var p: TacticsPawn = node as TacticsPawn
		if not is_instance_valid(p) or not p.is_alive():
			continue
		var p_tile: TacticsTile = p.get_tile()
		if not p_tile or not p_tile.attackable:
			continue
		if not weakest or p.stats.curr_health < weakest.stats.curr_health:
			weakest = p
	return weakest


## Returns all living candidate pawns inside an AoE radius around center_tile.
func get_pawns_in_aoe(center_tile: TacticsTile, radius: int, candidate_pawns: Array) -> Array[TacticsPawn]:
	var affected: Array[TacticsPawn] = []
	if not center_tile:
		return affected
	if radius <= 0:
		var occupier: TacticsPawn = center_tile.get_tile_occupier() as TacticsPawn
		if is_instance_valid(occupier) and occupier.is_alive() and occupier in candidate_pawns:
			affected.append(occupier)
		return affected
	var max_dist: float = float(radius) + 0.35
	for node: Variant in candidate_pawns:
		var p: TacticsPawn = node as TacticsPawn
		if not is_instance_valid(p) or not p.is_alive():
			continue
		if CalcVector.distance_without_y(p.global_position, center_tile.global_position) <= max_dist:
			affected.append(p)
	return affected


## Marks a tile as hovered and unmarks others.
func mark_hover_tile(arena: TacticsArena, tile: TacticsTile) -> void:
	for child: Node in arena.get_node("Tiles").get_children():
		var t: TacticsTile = child as TacticsTile
		if t:
			t.hover = false
	if tile:
		tile.hover = true


## Marks reachable tiles within movement distance from root tile.
func mark_reachable_tiles(arena: TacticsArena, root: TacticsTile, distance: float) -> void:
	for child: Node in arena.get_node("Tiles").get_children():
		var t: TacticsTile = child as TacticsTile
		if not t:
			continue
		var has_dist: bool = t.pf_distance > 0.0
		var within_range: bool = t.pf_distance <= distance
		var not_taken: bool = not t.is_taken()
		var is_root: bool = t == root
		t.reachable = (has_dist and within_range and not_taken) or is_root


## Marks attackable tiles within attack/skill range from root tile.
func mark_attackable_tiles(arena: TacticsArena, root: TacticsTile, distance: float) -> void:
	for child: Node in arena.get_node("Tiles").get_children():
		var t: TacticsTile = child as TacticsTile
		if not t:
			continue
		var has_dist: bool = t.pf_distance > 0.0
		var within_range: bool = t.pf_distance <= distance
		var is_root: bool = t == root
		t.attackable = (has_dist and within_range) or is_root


## Marks supportable (heal/buff/item) tiles within range from root tile.
func mark_supportable_tiles(arena: TacticsArena, root: TacticsTile, distance: float) -> void:
	for child: Node in arena.get_node("Tiles").get_children():
		var t: TacticsTile = child as TacticsTile
		if not t:
			continue
		var has_dist: bool = t.pf_distance > 0.0
		var within_range: bool = t.pf_distance <= distance
		var is_root: bool = t == root
		t.supportable = (has_dist and within_range) or is_root
