class_name UIEffects
extends RefCounted

static func shake(node: Control, intensity: float = 6.0, duration: float = 0.25) -> void:
	if node == null or not is_instance_valid(node):
		return
	intensity *= SettingsManager.get_fx_multiplier()
	if intensity < 0.5:
		return
	var orig: Vector2 = node.position
	var tw := node.create_tween()
	tw.set_parallel(true)
	for i in 4:
		var off := Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		tw.tween_property(node, "position", orig + off, duration / 5.0)
	tw.chain().tween_property(node, "position", orig, duration / 5.0)


static func flash(control: Control, color: Color, duration: float = 0.15) -> void:
	if control == null or not is_instance_valid(control):
		return
	if not SettingsManager.is_high_graphics():
		duration *= 0.6
	var flash_rect := ColorRect.new()
	flash_rect.color = Color(color.r, color.g, color.b, 0.0)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_child(flash_rect)
	var tw := flash_rect.create_tween()
	tw.tween_property(flash_rect, "color:a", 0.35, duration * 0.3)
	tw.tween_property(flash_rect, "color:a", 0.0, duration * 0.7)
	tw.tween_callback(flash_rect.queue_free)


static func tween_bar(bar: ProgressBar, value: float, duration: float = 0.35) -> void:
	var tw := bar.create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(bar, "value", value, duration)


static func pop_in(panel: Control) -> void:
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	var tw := panel.create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)


static func fade_page(page: Control, show: bool) -> void:
	page.modulate.a = 0.0 if show else 1.0
	page.visible = true
	var tw := page.create_tween()
	tw.tween_property(page, "modulate:a", 1.0 if show else 0.0, 0.22)
	if not show:
		tw.tween_callback(func(): page.visible = false)


static func play_action_fx(target: Control, fx_type: String, damage: int = 0,
		hit_player: bool = false) -> void:
	if target == null or not is_instance_valid(target):
		return
	match fx_type:
		"slash":
			shake(target, 5.0)
			flash(target, Color("#fbbf24"), 0.14)
			if damage > 0:
				_float_text(target, "-%d" % damage, Color("#fbbf24"))
		"skill", "ultimate":
			shake(target, 8.0)
			var col := Color("#a855f7") if fx_type == "skill" else Color("#ef4444")
			flash(target, col, 0.2)
			if damage > 0:
				_float_text(target, "-%d" % damage, col)
		"shield":
			flash(target, Color("#3b82f6"), 0.22)
			_pulse_scale(target)
		"heal":
			flash(target, Color("#22c55e"), 0.18)
			if damage > 0:
				_float_text(target, "+%d" % damage, Color("#22c55e"))
		"boss_hit", "aoe":
			shake(target, 9.0)
			flash(target, Color("#ef4444"), 0.25)
			if damage > 0:
				_float_text(target, "-%d" % damage, Color("#ef4444"))
		"stun", "seal":
			flash(target, Color("#f97316"), 0.2)
			shake(target, 4.0)
		"burn":
			flash(target, Color("#ef4444"), 0.22)
			shake(target, 5.0)
			if damage > 0:
				_float_text(target, "-%d" % damage, Color("#ef4444"))
		"poison":
			flash(target, Color("#84cc16"), 0.2)
			if damage > 0:
				_float_text(target, "-%d" % damage, Color("#84cc16"))
		"curse":
			flash(target, Color("#a855f7"), 0.18)
			shake(target, 3.0)
		"slow":
			flash(target, Color("#38bdf8"), 0.18)
		"jackpot":
			shake(target, 10.0)
			flash(target, Color("#fde047"), 0.3)
			if damage > 0:
				_float_text(target, "-%d!" % damage, Color("#fde047"))
		"victory":
			flash(target, Color("#22c55e"), 0.35)
		_:
			if damage > 0:
				_float_text(target, "-%d" % damage, Color.WHITE)


static func _float_text(parent: Control, text: String, color: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", color)
	lbl.position = Vector2(parent.size.x * 0.35, parent.size.y * 0.15)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 40.0, 0.7)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)


static func _pulse_scale(node: Control) -> void:
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2(1.04, 1.04), 0.12)
	tw.tween_property(node, "scale", Vector2.ONE, 0.18)
