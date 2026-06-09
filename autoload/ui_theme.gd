extends Node

const C_BG := Color("#0a0614")
const C_PANEL := Color(0.078, 0.063, 0.122, 0.92)
const C_BORDER := Color("#5b21b6")
const C_BORDER_HOVER := Color("#a855f7")
const C_ACCENT := Color("#7c3aed")
const C_TEXT := Color("#e8e4f3")
const C_TEXT_DIM := Color("#9d8ec4")
const C_GOLD := Color("#fbbf24")
const C_HP := Color("#ef4444")
const C_HP_DARK := Color("#7f1d1d")
const C_CE := Color("#3b82f6")
const C_CE_DARK := Color("#1e3a5f")
const C_DANGER := Color("#dc2626")

var font_body: Font
var font_title: Font
var font_ui: Font
var _theme: Theme


func _ready() -> void:
	_load_fonts()
	_build_theme()


func _load_fonts() -> void:
	if ResourceLoader.exists("res://assets/fonts/NotoSans.ttf"):
		font_body = load("res://assets/fonts/NotoSans.ttf") as Font
		font_ui = font_body
	if ResourceLoader.exists("res://assets/fonts/RussoOne.ttf"):
		font_title = load("res://assets/fonts/RussoOne.ttf") as Font
	if font_body == null:
		font_body = ThemeDB.fallback_font
	if font_ui == null:
		font_ui = font_body
	if font_title == null:
		font_title = font_body


func get_theme() -> Theme:
	return _theme


func apply(node: Node) -> void:
	if _theme:
		node.theme = _theme


func setup_button(btn: Button, accent: String = "default") -> void:
	if btn.has_meta("ui_hooked"):
		return
	btn.set_meta("ui_hooked", true)
	btn.mouse_entered.connect(func(): _tween_btn(btn, 1.04))
	btn.mouse_exited.connect(func(): _tween_btn(btn, 1.0))
	btn.button_down.connect(func(): _tween_btn(btn, 0.96))
	btn.button_up.connect(func(): _tween_btn(btn, 1.04 if btn.is_hovered() else 1.0))
	if accent == "danger":
		btn.add_theme_stylebox_override("normal", _make_btn_style(Color("#3b0f0f"), Color("#ef4444")))
		btn.add_theme_stylebox_override("hover", _make_btn_style(Color("#5c1515"), Color("#f87171")))
	elif accent == "gold":
		btn.add_theme_stylebox_override("normal", _make_btn_style(Color("#3d2e0a"), Color("#fbbf24")))
		btn.add_theme_stylebox_override("hover", _make_btn_style(Color("#5c4510"), Color("#fde047")))
	elif accent == "skill":
		btn.add_theme_stylebox_override("normal", _make_btn_style(Color("#1a1040"), Color("#6366f1")))
		btn.add_theme_stylebox_override("hover", _make_btn_style(Color("#2a1860"), Color("#818cf8")))


func setup_progress_hp(bar: ProgressBar) -> void:
	bar.add_theme_stylebox_override("background", _bar_bg(C_HP_DARK))
	bar.add_theme_stylebox_override("fill", _bar_fill(C_HP, Color("#fca5a5")))


func setup_progress_ce(bar: ProgressBar) -> void:
	bar.add_theme_stylebox_override("background", _bar_bg(C_CE_DARK))
	bar.add_theme_stylebox_override("fill", _bar_fill(C_CE, Color("#93c5fd")))


func make_title_settings(size: int = 32) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = font_title
	ls.font_size = size
	ls.font_color = C_TEXT
	ls.outline_size = 6
	ls.outline_color = Color("#4c1d95")
	ls.shadow_size = 8
	ls.shadow_color = Color("#7c3aed", 0.45)
	ls.shadow_offset = Vector2(0, 3)
	return ls


func make_gold_settings(size: int = 22) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = font_title
	ls.font_size = size
	ls.font_color = C_GOLD
	ls.outline_size = 3
	ls.outline_color = Color("#78350f")
	return ls


func _tween_btn(btn: Control, scale: float) -> void:
	var tw := btn.create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", Vector2(scale, scale), 0.12)


func _build_theme() -> void:
	_theme = Theme.new()

	_theme.set_default_font(font_body)
	_theme.set_default_font_size(16)

	_theme.set_font("font", "Label", font_body)
	_theme.set_font_size("font_size", "Label", 16)
	_theme.set_color("font_color", "Label", C_TEXT)
	_theme.set_color("font_outline_color", "Label", Color("#2e1065"))
	_theme.set_constant("outline_size", "Label", 0)

	_theme.set_stylebox("normal", "Button", _make_btn_style(Color("#1a1030"), C_BORDER))
	_theme.set_stylebox("hover", "Button", _make_btn_style(Color("#261850"), C_BORDER_HOVER))
	_theme.set_stylebox("pressed", "Button", _make_btn_style(Color("#120820"), C_ACCENT))
	_theme.set_stylebox("disabled", "Button", _make_btn_style(Color("#15121c"), Color("#3f3f50")))
	_theme.set_stylebox("focus", "Button", _make_btn_style(Color("#261850"), C_BORDER_HOVER))
	_theme.set_color("font_color", "Button", C_TEXT)
	_theme.set_color("font_hover_color", "Button", Color.WHITE)
	_theme.set_color("font_pressed_color", "Button", Color("#ddd6fe"))
	_theme.set_color("font_disabled_color", "Button", C_TEXT_DIM)
	_theme.set_font("font", "Button", font_ui)
	_theme.set_font_size("font_size", "Button", 17)

	_theme.set_stylebox("panel", "PanelContainer", _make_panel())
	_theme.set_stylebox("normal", "LineEdit", _make_input())
	_theme.set_stylebox("focus", "LineEdit", _make_input(true))
	_theme.set_color("font_color", "LineEdit", C_TEXT)
	_theme.set_color("font_placeholder_color", "LineEdit", C_TEXT_DIM)
	_theme.set_font_size("font_size", "LineEdit", 16)

	_theme.set_stylebox("panel", "ItemList", _make_panel(10))
	_theme.set_color("font_color", "ItemList", C_TEXT)
	_theme.set_color("font_selected_color", "ItemList", Color.WHITE)
	_theme.set_color("font_hovered_color", "ItemList", Color("#ddd6fe"))
	_theme.set_color("guide_color", "ItemList", Color("#2e1065", 0.5))
	_theme.set_stylebox("selected", "ItemList", _make_item_selected())
	_theme.set_stylebox("selected_focus", "ItemList", _make_item_selected())
	_theme.set_font_size("font_size", "ItemList", 15)

	_theme.set_stylebox("normal", "RichTextLabel", _make_panel(12))
	_theme.set_color("default_color", "RichTextLabel", C_TEXT)
	_theme.set_color("font_selected_color", "RichTextLabel", C_ACCENT)
	_theme.set_font_size("normal_font_size", "RichTextLabel", 15)

	_theme.set_stylebox("background", "ProgressBar", _bar_bg(Color("#1a1028")))
	_theme.set_stylebox("fill", "ProgressBar", _bar_fill(C_ACCENT, C_BORDER_HOVER))


func _make_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = border
	s.corner_radius_top_left = 10
	s.corner_radius_top_right = 10
	s.corner_radius_bottom_left = 10
	s.corner_radius_bottom_right = 10
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	s.shadow_color = Color(border, 0.35)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 2)
	s.anti_aliasing = true
	return s


func _make_panel(radius: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = C_PANEL
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = Color("#3b1d6e", 0.8)
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.shadow_color = Color("#000000", 0.45)
	s.shadow_size = 12
	s.shadow_offset = Vector2(0, 4)
	return s


func _make_input(focused: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#0d0818") if not focused else Color("#150d28")
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = C_BORDER if not focused else C_BORDER_HOVER
	s.corner_radius_top_left = 8
	s.corner_radius_top_right = 8
	s.corner_radius_bottom_left = 8
	s.corner_radius_bottom_right = 8
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _make_item_selected() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#4c1d95", 0.55)
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_left = 6
	s.corner_radius_bottom_right = 6
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = C_BORDER_HOVER
	return s


func _bar_bg(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.corner_radius_top_left = 6
	s.corner_radius_top_right = 6
	s.corner_radius_bottom_left = 6
	s.corner_radius_bottom_right = 6
	s.border_width_bottom = 1
	s.border_width_top = 1
	s.border_width_left = 1
	s.border_width_right = 1
	s.border_color = Color("#000000", 0.4)
	return s


func _bar_fill(c1: Color, c2: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c1
	s.corner_radius_top_left = 5
	s.corner_radius_top_right = 5
	s.corner_radius_bottom_left = 5
	s.corner_radius_bottom_right = 5
	return s
