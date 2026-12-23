class_name TacticsArena
extends Node3D
## Tile config & sorting, neighbors, hover/reach/attack/support overlay, pathfinding and AoE utilities.

@export var res: TacticsArenaResource = load("res://data/models/world/combat/arena/arena.tres")
var serv: TacticsArenaService


func _ready() -> void:
	serv = TacticsArenaService.new(res)
	serv.setup(self)


func _exit_tree() -> void:
	if serv:
		serv.cleanup(self)


## Resets all tile markers in the arena.
func reset_all_tile_markers() -> void:
	serv.reset_all_tile_markers(self)


## Configures all tiles in the arena.
func configure_tiles() -> void:
	serv.configure_tiles(self)


## Processes tiles surrounding a given root tile.
func process_surrounding_tiles(root_tile: TacticsTile, height: float, allies_on_map: Array = []) -> void:
	serv.process_surrounding_tiles(root_tile, height, allies_on_map)


## Returns an array of positions representing the pathfinding stack to a given tile.
func get_pathfinding_tilestack(to: TacticsTile) -> Array:
	return serv.get_pathfinding_tilestack(to)


## Finds the nearest tile adjacent to any living target pawn.
func get_nearest_target_adjacent_tile(pawn: TacticsPawn, target_pawns: Array) -> TacticsTile:
	return serv.get_nearest_target_adjacent_tile(pawn, target_pawns)


## Identifies the weakest attackable living pawn from an array of pawns.
func get_weakest_attackable_pawn(pawn_arr: Array) -> TacticsPawn:
	return serv.get_weakest_attackable_pawn(pawn_arr)


## Returns all living candidate pawns inside an AoE radius around center_tile.
func get_pawns_in_aoe(center_tile: TacticsTile, radius: int, candidate_pawns: Array) -> Array[TacticsPawn]:
	return serv.get_pawns_in_aoe(center_tile, radius, candidate_pawns)


## Marks a tile as hovered.
func mark_hover_tile(tile: TacticsTile) -> void:
	serv.mark_hover_tile(self, tile)


## Marks tiles reachable within a certain distance from a root tile.
func mark_reachable_tiles(root: TacticsTile, distance: float) -> void:
	serv.mark_reachable_tiles(self, root, distance)


## Marks tiles attackable within a certain distance from a root tile.
func mark_attackable_tiles(root: TacticsTile, distance: float) -> void:
	serv.mark_attackable_tiles(self, root, distance)


## Marks tiles supportable (heal/buff/item) within a certain distance from a root tile.
func mark_supportable_tiles(root: TacticsTile, distance: float) -> void:
	serv.mark_supportable_tiles(self, root, distance)
