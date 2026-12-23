class_name NiskalaTheme
extends RefCounted
## Procedural obsidian, ember-crimson, and molten-gold UI Theme for Niskala: Crown of Ashes.

const COLOR_OBSIDIAN: Color = Color(0.06, 0.07, 0.11, 0.92)
const COLOR_OBSIDIAN_ALT: Color = Color(0.10, 0.11, 0.16, 0.95)
const COLOR_GOLD: Color = Color(0.84, 0.66, 0.27, 0.95)
const COLOR_GOLD_BRIGHT: Color = Color(0.97, 0.82, 0.43, 1.0)
const COLOR_CRIMSON: Color = Color(0.72, 0.18, 0.22, 0.95)
const COLOR_CRIMSON_BRIGHT: Color = Color(0.92, 0.28, 0.32, 1.0)
const COLOR_AZURE: Color = Color(0.15, 0.60, 0.88, 1.0)
const COLOR_EMERALD: Color = Color(0.18, 0.78, 0.48, 1.0)
const COLOR_TEXT: Color = Color(0.94, 0.92, 0.88, 1.0)
const COLOR_TEXT_MUTED: Color = Color(0.68, 0.66, 0.64, 1.0)


## Builds a StyleBoxFlat with obsidian glass aesthetics.
static func make_panel_style(
		bg: Color = COLOR_OBSIDIAN,
		border: Color = COLOR_GOLD,
		border_width: int = 2,
		radius: int = 6,
		pad_h: int = 12,
		pad_v: int = 10) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 6
	return sb


## Builds a compact StyleBoxFlat for ProgressBar fills or backgrounds.
static func make_bar_style(col: Color, radius: int = 4) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	return sb


## Creates and returns the complete Niskala UI Theme.
static func create_theme() -> Theme:
	var theme: Theme = Theme.new()

	var btn_normal: StyleBoxFlat = make_panel_style(Color(0.11, 0.12, 0.18, 0.95), Color(0.66, 0.52, 0.22, 0.9), 1, 5, 12, 6)
	var btn_hover: StyleBoxFlat = make_panel_style(Color(0.18, 0.16, 0.22, 0.98), COLOR_GOLD_BRIGHT, 2, 5, 12, 6)
	var btn_pressed: StyleBoxFlat = make_panel_style(Color(0.45, 0.12, 0.16, 0.98), COLOR_GOLD_BRIGHT, 2, 5, 12, 6)
	var btn_disabled: StyleBoxFlat = make_panel_style(Color(0.08, 0.08, 0.11, 0.65), Color(0.28, 0.26, 0.25, 0.5), 1, 5, 12, 6)
	var btn_focus: StyleBoxFlat = make_panel_style(Color(0.16, 0.14, 0.20, 0.98), COLOR_GOLD_BRIGHT, 2, 5, 12, 6)

	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	theme.set_stylebox("focus", "Button", btn_focus)

	theme.set_color("font_color", "Button", COLOR_TEXT)
	theme.set_color("font_hover_color", "Button", COLOR_GOLD_BRIGHT)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_focus_color", "Button", COLOR_GOLD_BRIGHT)
	theme.set_color("font_disabled_color", "Button", Color(0.45, 0.44, 0.46, 0.7))
	theme.set_font_size("font_size", "Button", 14)

	var panel_style: StyleBoxFlat = make_panel_style(COLOR_OBSIDIAN, COLOR_GOLD, 2, 6, 10, 8)
	theme.set_stylebox("panel", "PanelContainer", panel_style)
	theme.set_color("font_color", "Label", COLOR_TEXT)
	theme.set_font_size("font_size", "Label", 13)
	theme.set_color("default_color", "RichTextLabel", COLOR_TEXT)
	theme.set_font_size("normal_font_size", "RichTextLabel", 12)
	theme.set_font_size("bold_font_size", "RichTextLabel", 12)

	theme.set_stylebox("background", "ProgressBar", make_bar_style(Color(0.13, 0.13, 0.18, 0.95), 4))
	theme.set_stylebox("fill", "ProgressBar", make_bar_style(COLOR_EMERALD, 4))

	return theme
