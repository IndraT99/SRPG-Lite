class_name StatsResource
extends Resource
## The attributes of a game actor in Niskala: Crown of Ashes.

#region Properties
## Display name for the actor
@export var override_name: String = ""
## Expertise (class archetype) of the actor
@export var expertise: String = ""
## Short lore epithet for the actor
@export var lore_title: String = ""

@export_category("Init")
## Strategy type of the actor
@export_enum("Tank", "Flank", "Physical", "Distance", "Support") var strategy: int
## Current level of the actor
@export var level: int = 1
## Path to the actor's sprite
@export_file("*.png") var sprite: String = "res://assets/textures/actor/"
#endregion

#region Base Stats
@export_category("Base")
## Movement range in grid tiles
@export var movement: int = 3
## Jump height, calculated as half of movement
@export var jump: float = 1.5
## Maximum health of the actor
@export var max_health: int = 30
## Maximum mana / aether points of the actor
@export var max_mp: int = 25
#endregion

#region Offensive & Defensive Stats
@export_category("Offensive")
## How far basic attacks reach in grid tiles
@export var attack_range: int = 1
## Base attack power of the actor
@export var attack_power: int = 10
## Base defense mitigation of the actor
@export var defense: int = 2
## Base critical hit chance percentage (0-100)
@export var crit_rate: int = 10
#endregion


#region Methods
## Calculates and sets the jump height based on movement
func set_jump() -> void:
	jump = max(1.0, floor(float(movement) / 2.0))
#endregion
