class_name TacticsConfig
extends Node3D
## Niskala: Crown of Ashes — Tactical system visual & gameplay configuration.

#region: --- Props ---
## Dictionary of hex color codes used for tactical grid overlays.
static var color: Dictionary = {
	"hover": "FFE9A359", # Gilded ivory
	"reachable": "1CA3ECBF", # Arcane azure
	"reachable_hover": "5CE1FFDF", # Bright arcane azure
	"attackable": "D92332BF", # Ember crimson
	"hover_attackable": "FF5C66E6", # Bright ember crimson
	"supportable": "1FD17ABF", # Emerald gold
	"hover_supportable": "5CFFB0E6", # Bright emerald glow
}

## Dictionary of materials used for different tile overlay states.
static var mat_color: Dictionary = {
	"hover": create_material(str(color.hover)),
	"reachable": create_material(str(color.reachable)),
	"reachable_hover": create_material(str(color.reachable_hover)),
	"attackable": create_material(str(color.attackable)),
	"hover_attackable": create_material(str(color.hover_attackable)),
	"supportable": create_material(str(color.supportable)),
	"hover_supportable": create_material(str(color.hover_supportable)),
}

## Dictionary of pawn-related configuration values.
static var pawn: Dictionary = {
	"base_walk_speed": 8,
	"animation_frames": 1,
	"min_height_to_jump": 1,
	"gravity_strength": 6,
	"min_time_for_attack": 0.85,
}

## Dictionary of view-related configuration values.
static var view: Dictionary = {
	"default_t_cam_zoom": 30,
}

## Array of interactive UI node names filtered from 3D raycast picking.
static var ui_elem: Array[String] = [
	"%Actions", "%SubMenuPanel", "%TopBar", "%ResultOverlay", "%Hints",
]
#endregion


## Creates a StandardMaterial3D with specified color, texture, and shading mode.
static func create_material(
		color_hex: Variant,
		texture: Texture2D = null,
		shaded_mode: BaseMaterial3D.ShadingMode = BaseMaterial3D.SHADING_MODE_PER_PIXEL) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(str(color_hex))
	material.albedo_texture = texture
	material.shading_mode = shaded_mode
	return material
