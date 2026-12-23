class_name TacticsControls
extends Control
## Manages the Niskala: Crown of Ashes battle HUD, command deck, sub-menus, inspector, and modals.

signal retry_chapter_requested
signal next_chapter_requested
signal return_to_title_requested
signal chapter_cleared(chapter_id: int)

@export var controls: TacticsControlsResource = load("res://data/models/view/control/tactics/control.tres")
@export var t_cam: TacticsCameraResource = load("res://data/models/view/camera/tactics/camera.tres")
@export var participant: TacticsParticipantResource = load("res://data/models/world/combat/participant/participant.tres")
@export var arena: TacticsArenaResource = load("res://data/models/world/combat/arena/arena.tres")

var curr_pawn: TacticsPawn = null
var serv: TacticsControlsService
var _is_fast_mode: bool = false
var _last_summary: Dictionary = {}

@onready var layout_xbox: Texture2D = load("res://assets/textures/ui/labels/controls-ui-xbox.png")
@onready var layout_pc: Texture2D = load("res://assets/textures/ui/labels/controls-ui.png")
@onready var input_capture: InputCapture = $InputCapture

# Top Bar
@onready var chapter_label: Label = %ChapterLabel
@onready var phase_label: Label = %PhaseLabel
@onready var tally_label: Label = %TallyLabel
@onready var speed_button: Button = %SpeedButton
@onready var retreat_button: Button = %RetreatButton

# Combat Log
@onready var combat_log_label: RichTextLabel = %CombatLog

# Unit Inspector
@onready var unit_inspector: PanelContainer = %UnitInspector
@onready var unit_name_label: Label = %UnitNameLabel
@onready var unit_faction_label: Label = %UnitFactionLabel
@onready var unit_class_label: Label = %UnitClassLabel
@onready var unit_level_label: Label = %UnitLevelLabel
@onready var hp_bar: ProgressBar = %HPBar
@onready var hp_text_label: Label = %HPTextLabel
@onready var mp_bar: ProgressBar = %MPBar
@onready var mp_text_label: Label = %MPTextLabel
@onready var unit_stats_label: Label = %UnitStatsLabel
@onready var unit_status_label: Label = %UnitStatusLabel

# Submenu Drawer
@onready var submenu_panel: PanelContainer = %SubMenuPanel
@onready var submenu_title: Label = %SubMenuTitle
@onready var submenu_list: VBoxContainer = %SubMenuList

# Result Modal
@onready var result_overlay: Control = %ResultOverlay
@onready var result_card: PanelContainer = %ResultCard
@onready var result_title_label: Label = %ResultTitleLabel
@onready var result_summary_label: Label = %ResultSummaryLabel
@onready var next_chapter_btn: Button = %NextChapterBtn
@onready var retry_btn: Button = %RetryBtn
@onready var title_btn: Button = %TitleBtn


func _ready() -> void:
	theme = NiskalaTheme.create_theme()
	serv = TacticsControlsService.new(controls, t_cam, participant, arena, input_capture)
	serv.setup(self)

	_apply_hud_styles()

	for action: String in controls.actions.keys():
		var btn: Button = get_act(action)
		if btn:
			var handler_name: StringName = StringName(str(controls.actions[action]))
			if not btn.pressed.is_connected(Callable(self, handler_name)):
				btn.pressed.connect(Callable(self, handler_name))

	if not speed_button.pressed.is_connected(_on_speed_button_pressed):
		speed_button.pressed.connect(_on_speed_button_pressed)
	if not retreat_button.pressed.is_connected(_on_retreat_button_pressed):
		retreat_button.pressed.connect(_on_retreat_button_pressed)
	if not next_chapter_btn.pressed.is_connected(_on_next_chapter_pressed):
		next_chapter_btn.pressed.connect(_on_next_chapter_pressed)
	if not retry_btn.pressed.is_connected(_on_retry_pressed):
		retry_btn.pressed.connect(_on_retry_pressed)
	if not title_btn.pressed.is_connected(_on_title_pressed):
		title_btn.pressed.connect(_on_title_pressed)

	if participant:
		if not participant.combat_logged.is_connected(_on_combat_logged):
			participant.combat_logged.connect(_on_combat_logged)
		if not participant.turn_banner_changed.is_connected(_on_turn_banner_changed):
			participant.turn_banner_changed.connect(_on_turn_banner_changed)
		if not participant.battle_finished.is_connected(_on_battle_finished):
			participant.battle_finished.connect(_on_battle_finished)

	result_overlay.visible = false
	submenu_panel.visible = false


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if participant:
		if participant.combat_logged.is_connected(_on_combat_logged):
			participant.combat_logged.disconnect(_on_combat_logged)
		if participant.turn_banner_changed.is_connected(_on_turn_banner_changed):
			participant.turn_banner_changed.disconnect(_on_turn_banner_changed)
		if participant.battle_finished.is_connected(_on_battle_finished):
			participant.battle_finished.disconnect(_on_battle_finished)


func _apply_hud_styles() -> void:
	hp_bar.add_theme_stylebox_override("fill", NiskalaTheme.make_bar_style(Color(0.20, 0.78, 0.45, 1.0), 4))
	mp_bar.add_theme_stylebox_override("fill", NiskalaTheme.make_bar_style(Color(0.20, 0.62, 0.92, 1.0), 4))
	result_card.add_theme_stylebox_override("panel", NiskalaTheme.make_panel_style(
		Color(0.05, 0.06, 0.10, 0.97), NiskalaTheme.COLOR_GOLD_BRIGHT, 3, 10, 26, 22))


func _physics_process(delta: float) -> void:
	serv.physics_process(delta, self)
	if visible:
		_refresh_live_hud()


func _input(event: InputEvent) -> void:
	serv.handle_input(event)


## Clears the battle log and hides end-of-battle modal when starting a new chapter.
func reset_battle_hud() -> void:
	result_overlay.visible = false
	submenu_panel.visible = false
	combat_log_label.text = ""
	chapter_label.text = participant.current_chapter_title
	phase_label.text = "TURN 1 — VANGUARD PHASE"
	phase_label.modulate = NiskalaTheme.COLOR_GOLD_BRIGHT
	_is_fast_mode = false
	Engine.time_scale = 1.0
	speed_button.text = "1x Speed"


func _refresh_live_hud() -> void:
	chapter_label.text = participant.current_chapter_title

	var level_root: Node = get_tree().root.get_node_or_null("Main/World")
	if level_root and level_root.get_child_count() > 0:
		var active_level: Node = level_root.get_child(0)
		var p_node: Node = active_level.get_node_or_null("TacticsParticipant/TacticsPlayer")
		var o_node: Node = active_level.get_node_or_null("TacticsParticipant/TacticsOpponent")
		var p_alive: int = _count_living_in_node(p_node)
		var o_alive: int = _count_living_in_node(o_node)
		tally_label.text = "Vanguard: %d  |  Ashen: %d" % [p_alive, o_alive]

	var target_pawn: TacticsPawn = participant.inspected_pawn
	if not is_instance_valid(target_pawn) or not target_pawn.is_alive():
		target_pawn = participant.curr_pawn
	if is_instance_valid(target_pawn) and target_pawn.is_alive():
		unit_inspector.visible = true
		var is_ally: bool = target_pawn.get_parent() != null and target_pawn.get_parent().name == "TacticsPlayer"
		unit_name_label.text = target_pawn.get_display_name()
		unit_faction_label.text = "VANGUARD" if is_ally else "ASHEN LEGION"
		unit_faction_label.modulate = NiskalaTheme.COLOR_GOLD_BRIGHT if is_ally else NiskalaTheme.COLOR_CRIMSON_BRIGHT
		var title_part: String = target_pawn.stats.expertise
		if target_pawn.stats.lore_title != "":
			title_part += " — " + target_pawn.stats.lore_title
		unit_class_label.text = title_part
		unit_level_label.text = "Lv.%d  (EXP %d/100)" % [target_pawn.stats.level, target_pawn.stats.exp]
		hp_bar.max_value = float(maxi(1, target_pawn.stats.max_health))
		hp_bar.value = float(target_pawn.stats.curr_health)
		hp_text_label.text = "HP  %d / %d" % [target_pawn.stats.curr_health, target_pawn.stats.max_health]
		mp_bar.max_value = float(maxi(1, target_pawn.stats.max_mp))
		mp_bar.value = float(target_pawn.stats.curr_mp)
		mp_text_label.text = "MP  %d / %d" % [target_pawn.stats.curr_mp, target_pawn.stats.max_mp]
		unit_stats_label.text = "ATK %d | DEF %d | MOV %d | RNG %d | CRIT %d%%" % [
			target_pawn.stats.get_effective_attack(),
			target_pawn.stats.get_effective_defense(),
			target_pawn.stats.get_effective_movement(),
			target_pawn.stats.attack_range,
			target_pawn.stats.crit_rate,
		]
		var tags: String = target_pawn.stats.get_status_tags()
		unit_status_label.text = tags if tags != "" else "No active statuses"
		unit_status_label.modulate = Color(0.95, 0.78, 0.35, 1.0) if tags != "" else NiskalaTheme.COLOR_TEXT_MUTED
	else:
		unit_inspector.visible = false


func _count_living_in_node(node: Node) -> int:
	if not node:
		return 0
	var count: int = 0
	for child: Node in node.get_children():
		var p: TacticsPawn = child as TacticsPawn
		if is_instance_valid(p) and p.is_alive():
			count += 1
	return count


func hide_submenu() -> void:
	submenu_panel.visible = false


func _clear_submenu() -> void:
	for child: Node in submenu_list.get_children():
		child.queue_free()


func _open_skills_menu() -> void:
	var p: TacticsPawn = participant.curr_pawn
	if not is_instance_valid(p) or p.stats.skills.is_empty():
		return
	_clear_submenu()
	submenu_title.text = "%s — SKILLS" % p.get_display_name().to_upper()
	for skill: TacticsSkillResource in p.stats.skills:
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(260.0, 52.0)
		var aoe_tag: String = "  AoE %d" % skill.aoe_radius if skill.aoe_radius > 0 else ""
		var kind_tag: String = "HEAL" if skill.is_healing else "ATK"
		btn.text = "%s  [%d MP]\n%s | RNG %d%s | PWR %d" % [
			skill.skill_name, skill.mp_cost, kind_tag, skill.skill_range, aoe_tag, skill.power
		]
		btn.tooltip_text = skill.description
		btn.disabled = p.stats.curr_mp < skill.mp_cost
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void:
			submenu_panel.visible = false
			serv.player_wants_to_use_skill(skill))
		submenu_list.add_child(btn)
	submenu_panel.visible = true


func _open_items_menu() -> void:
	_clear_submenu()
	submenu_title.text = "VANGUARD WAR SUPPLIES"
	var items: Array[Dictionary] = participant.supplies.get_available_items()
	if items.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "No supplies remaining."
		submenu_list.add_child(empty_lbl)
	else:
		for item: Dictionary in items:
			var item_id: String = str(item.get("id", ""))
			var btn: Button = Button.new()
			btn.custom_minimum_size = Vector2(260.0, 52.0)
			btn.text = "%s  (x%d)\n%s" % [
				str(item.get("name", "Item")),
				int(item.get("count", 0)),
				str(item.get("desc", "")),
			]
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.pressed.connect(func() -> void:
				submenu_panel.visible = false
				serv.player_wants_to_use_item(item_id))
			submenu_list.add_child(btn)
	submenu_panel.visible = true


func _on_combat_logged(message: String) -> void:
	if combat_log_label.text != "":
		combat_log_label.append_text("\n")
	combat_log_label.append_text(message)


func _on_turn_banner_changed(turn_number: int, is_player_phase: bool) -> void:
	if is_player_phase:
		phase_label.text = "TURN %d — VANGUARD PHASE" % turn_number
		phase_label.modulate = NiskalaTheme.COLOR_GOLD_BRIGHT
	else:
		phase_label.text = "TURN %d — ASHEN LEGION PHASE" % turn_number
		phase_label.modulate = NiskalaTheme.COLOR_CRIMSON_BRIGHT


func _on_battle_finished(is_victory: bool, summary: Dictionary) -> void:
	_last_summary = summary
	submenu_panel.visible = false
	var ch_id: int = int(summary.get("chapter_id", 1))
	if is_victory:
		result_title_label.text = "VICTORY — ASHES CONQUERED"
		result_title_label.modulate = NiskalaTheme.COLOR_GOLD_BRIGHT
		chapter_cleared.emit(ch_id)
	else:
		result_title_label.text = "DEFEAT — VANGUARD FALLEN"
		result_title_label.modulate = NiskalaTheme.COLOR_CRIMSON_BRIGHT

	result_summary_label.text = "%s\n\nTurns Elapsed:  %d\nVanguard Survivors:  %d / %d\nAshen Foes Vanquished:  %d" % [
		str(summary.get("chapter_title", "")),
		int(summary.get("turns", 1)),
		int(summary.get("survivors", 0)),
		int(summary.get("total_heroes", 4)),
		int(summary.get("defeated_foes", 0)),
	]
	next_chapter_btn.visible = is_victory and ch_id < 3
	result_overlay.visible = true


func _on_speed_button_pressed() -> void:
	_is_fast_mode = not _is_fast_mode
	Engine.time_scale = 1.8 if _is_fast_mode else 1.0
	speed_button.text = "2x Speed" if _is_fast_mode else "1x Speed"


func _on_retreat_button_pressed() -> void:
	Engine.time_scale = 1.0
	result_overlay.visible = false
	submenu_panel.visible = false
	return_to_title_requested.emit()


func _on_next_chapter_pressed() -> void:
	result_overlay.visible = false
	next_chapter_requested.emit()


func _on_retry_pressed() -> void:
	result_overlay.visible = false
	retry_chapter_requested.emit()


func _on_title_pressed() -> void:
	Engine.time_scale = 1.0
	result_overlay.visible = false
	return_to_title_requested.emit()


func set_cursor_shape_to_move() -> void:
	CursorService.set_cursor_shape_to_move()


func set_cursor_shape_to_arrow() -> void:
	CursorService.set_cursor_shape_to_arrow()


func move_camera(delta: float) -> void:
	serv.move_camera(delta)


func get_act(action: String = "") -> Button:
	if action == "":
		return null
	return %Actions.get_node_or_null(action) as Button


func is_mouse_hovering_ui_elem() -> bool:
	return serv.is_mouse_hovering_ui_elem(self)


func set_actions_menu_visibility(v: bool, p: TacticsPawn) -> void:
	serv.set_actions_menu_visibility(v, p, self)


func get_3d_canvas_mouse_position(collision_mask: int) -> Object:
	return serv.get_3d_canvas_mouse_position(collision_mask, self)


func select_pawn(player: TacticsPlayer) -> void:
	serv.select_pawn(player, self)


func select_new_location() -> void:
	serv.select_new_location(self)


func select_pawn_to_attack() -> void:
	serv.select_pawn_to_attack(self)


func select_skill_target(player: TacticsPlayer, opponent: TacticsOpponent) -> void:
	serv.select_skill_target(player, opponent, self)


func select_item_target(player: TacticsPlayer) -> void:
	serv.select_item_target(player, self)


func _player_wants_to_move() -> void:
	submenu_panel.visible = false
	serv.player_wants_to_move()


func _player_wants_to_cancel() -> void:
	submenu_panel.visible = false
	serv.player_wants_to_cancel()


func _player_wants_to_wait() -> void:
	submenu_panel.visible = false
	serv.player_wants_to_wait()


func _player_wants_to_skip_turn() -> void:
	submenu_panel.visible = false
	serv.player_wants_to_skip_turn()


func _player_wants_to_attack() -> void:
	submenu_panel.visible = false
	serv.player_wants_to_attack()


func _player_wants_to_open_skills() -> void:
	_open_skills_menu()


func _player_wants_to_open_items() -> void:
	_open_items_menu()
