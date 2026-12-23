class_name TacticsTile
extends StaticBody3D
## Handles individual grid tiles, hover/reach/attack/support overlays, and pathfinding state.

#region: --- Props ---
var tile_raycast: Resource = load("res://data/modules/tactics/level/arena/tile/raycast/tile_raycasting.tscn")

var reachable: bool = false
var attackable: bool = false
var supportable: bool = false
var hover: bool = false

var pf_root: TacticsTile
var pf_distance: float = 0.0

var hover_mat: StandardMaterial3D = TacticsConfig.mat_color.hover
var reachable_mat: StandardMaterial3D = TacticsConfig.mat_color.reachable
var hover_reachable_mat: StandardMaterial3D = TacticsConfig.mat_color.reachable_hover
var attackable_mat: StandardMaterial3D = TacticsConfig.mat_color.attackable
var hover_attackable_mat: StandardMaterial3D = TacticsConfig.mat_color.hover_attackable
var supportable_mat: StandardMaterial3D = TacticsConfig.mat_color.supportable
var hover_supportable_mat: StandardMaterial3D = TacticsConfig.mat_color.hover_supportable
#endregion

#region: --- Processing ---
func _process(_delta: float) -> void:
	var tile: MeshInstance3D = get_node_or_null("Tile") as MeshInstance3D
	if not tile:
		return

	tile.visible = attackable or reachable or supportable or hover

	if hover:
		if reachable:
			tile.material_override = hover_reachable_mat
		elif attackable:
			tile.material_override = hover_attackable_mat
		elif supportable:
			tile.material_override = hover_supportable_mat
		else:
			tile.material_override = hover_mat
	else:
		if reachable:
			tile.material_override = reachable_mat
		elif attackable:
			tile.material_override = attackable_mat
		elif supportable:
			tile.material_override = supportable_mat
#endregion

#region: --- Methods ---
## Returns all 4 directly adjacent tiles within jump height.
func get_neighbors(height: float) -> Array:
	return $RayCasting.get_all_neighbors(height)


## Returns any collider directly (<=1m) above this tile.
func get_tile_occupier() -> Object:
	return $RayCasting.get_object_above()


## Returns whether target tile is occupied by a living pawn collider.
func is_taken() -> bool:
	return get_tile_occupier() != null


## Resets the tile's pathfinding and highlight markers.
func reset_markers() -> void:
	pf_root = null
	pf_distance = 0.0
	reachable = false
	attackable = false
	supportable = false


## Initializes tile (disable hover, instantiate raycast & reset state).
func configure_tile() -> void:
	hover = false
	var instance: Node = tile_raycast.instantiate()
	add_child(instance)
	reset_markers()
#endregion
