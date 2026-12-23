extends Node
## Niskala: Crown of Ashes — Title screen, 3-Chapter Campaign loader & progression tracker.

const CHAPTER_SCENES: Dictionary = {
	1: "res://assets/maps/level/chapter_1_level.tscn",
	2: "res://assets/maps/level/chapter_2_level.tscn",
	3: "res://assets/maps/level/chapter_3_level.tscn",
}

var level_instance: TacticsLevel = null
var current_chapter: int = 1
var cleared_chapters: Dictionary = {}

@onready var world: Node3D = $World
@onready var ui_root: Control = $UI
@onready var title_screen: ColorRect = %TitleScreen
@onready var codex_overlay: ColorRect = %CodexOverlay
@onready var tactics_controls: TacticsControls = $TacticsControls

@onready var ch1_badge: Label = %Ch1Badge
@onready var ch2_badge: Label = %Ch2Badge
@onready var ch3_badge: Label = %Ch3Badge

@onready var play_ch1_btn: Button = %PlayCh1Btn
@onready var play_ch2_btn: Button = %PlayCh2Btn
@onready var play_ch3_btn: Button = %PlayCh3Btn
@onready var codex_btn: Button = %CodexBtn
@onready var close_codex_btn: Button = %CloseCodexBtn
@onready var quit_btn: Button = %QuitBtn


func _ready() -> void:
	ui_root.theme = NiskalaTheme.create_theme()
	tactics_controls.visible = false
	title_screen.visible = true
	codex_overlay.visible = false
	play_ch1_btn.grab_focus()

	play_ch1_btn.pressed.connect(func() -> void: load_chapter(1))
	play_ch2_btn.pressed.connect(func() -> void: load_chapter(2))
	play_ch3_btn.pressed.connect(func() -> void: load_chapter(3))
	codex_btn.pressed.connect(func() -> void: codex_overlay.visible = true)
	close_codex_btn.pressed.connect(func() -> void: codex_overlay.visible = false)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())

	tactics_controls.retry_chapter_requested.connect(_on_retry_chapter)
	tactics_controls.next_chapter_requested.connect(_on_next_chapter)
	tactics_controls.return_to_title_requested.connect(return_to_title)
	tactics_controls.chapter_cleared.connect(_on_chapter_cleared)

	_refresh_chapter_badges()


func _refresh_chapter_badges() -> void:
	ch1_badge.text = "CHAPTER I  •  [CLEARED]" if cleared_chapters.has(1) else "CHAPTER I  •  THREAT: MODERATE"
	ch2_badge.text = "CHAPTER II  •  [CLEARED]" if cleared_chapters.has(2) else "CHAPTER II  •  THREAT: HIGH"
	ch3_badge.text = "CHAPTER III  •  [CLEARED]" if cleared_chapters.has(3) else "CHAPTER III  •  THREAT: SOVEREIGN"


## Unloads the active TacticsLevel instance safely.
func unload_level() -> void:
	if is_instance_valid(level_instance):
		level_instance.queue_free()
	level_instance = null


## Loads a campaign chapter scene by ID (1, 2, or 3).
func load_chapter(chapter_id: int) -> void:
	if not CHAPTER_SCENES.has(chapter_id):
		push_error("Invalid chapter ID: %d" % chapter_id)
		return
	Engine.time_scale = 1.0
	current_chapter = chapter_id
	unload_level()
	var level_path: String = str(CHAPTER_SCENES[chapter_id])
	var packed: PackedScene = load(level_path) as PackedScene
	if not packed:
		push_error("Failed to load chapter scene: " + level_path)
		return
	level_instance = packed.instantiate() as TacticsLevel
	world.add_child(level_instance)
	title_screen.visible = false
	codex_overlay.visible = false
	tactics_controls.visible = true
	tactics_controls.reset_battle_hud()


## Returns cleanly to the Niskala campaign title screen.
func return_to_title() -> void:
	Engine.time_scale = 1.0
	unload_level()
	tactics_controls.visible = false
	codex_overlay.visible = false
	title_screen.visible = true
	_refresh_chapter_badges()
	play_ch1_btn.grab_focus()


func _on_retry_chapter() -> void:
	load_chapter(current_chapter)


func _on_next_chapter() -> void:
	if current_chapter < 3:
		load_chapter(current_chapter + 1)
	else:
		return_to_title()


func _on_chapter_cleared(chapter_id: int) -> void:
	cleared_chapters[chapter_id] = true
	_refresh_chapter_badges()
