extends Node

signal settings_changed

const SETTINGS_PATH := "user://settings.json"

const GRAPHICS_MEDIUM := "medium"
const GRAPHICS_HIGH := "high"

const LANG_RU := "ru"
const LANG_EN := "en"
const LANG_JA := "ja"

var graphics_quality: String = GRAPHICS_HIGH
var language: String = LANG_RU
var master_volume: float = 0.8
var sfx_volume: float = 0.8
var music_volume: float = 0.6


func _ready() -> void:
	load_settings()
	call_deferred("apply_graphics")


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	graphics_quality = str(parsed.get("graphics_quality", GRAPHICS_HIGH))
	language = str(parsed.get("language", LANG_RU))
	master_volume = clampf(float(parsed.get("master_volume", 0.8)), 0.0, 1.0)
	sfx_volume = clampf(float(parsed.get("sfx_volume", 0.8)), 0.0, 1.0)
	music_volume = clampf(float(parsed.get("music_volume", 0.6)), 0.0, 1.0)
	_normalize_language()
	_normalize_graphics()


func save_settings() -> void:
	var data := {
		"graphics_quality": graphics_quality,
		"language": language,
		"master_volume": master_volume,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
	}
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func set_graphics(quality: String) -> void:
	graphics_quality = quality if quality in [GRAPHICS_MEDIUM, GRAPHICS_HIGH] else GRAPHICS_HIGH
	save_settings()
	apply_graphics()
	settings_changed.emit()


func set_language(lang: String) -> void:
	language = lang
	_normalize_language()
	save_settings()
	settings_changed.emit()


func set_master_volume(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	save_settings()
	settings_changed.emit()


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	save_settings()
	settings_changed.emit()


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	save_settings()
	settings_changed.emit()


func is_high_graphics() -> bool:
	return graphics_quality == GRAPHICS_HIGH


func get_fx_multiplier() -> float:
	return 1.0 if is_high_graphics() else 0.45


func get_particle_amount() -> int:
	return 48 if is_high_graphics() else 14


func apply_graphics() -> void:
	var vp := get_tree().root
	if vp == null:
		return
	if is_high_graphics():
		ProjectSettings.set_setting("rendering/textures/default_filters/linear", true)
		Engine.max_fps = 0
	else:
		Engine.max_fps = 60
	var bg := vp.find_child("BackgroundFX", true, false)
	if bg and bg.has_method("apply_quality") and bg.is_node_ready():
		bg.apply_quality(graphics_quality)


func _normalize_language() -> void:
	if language not in [LANG_RU, LANG_EN, LANG_JA]:
		language = LANG_RU


func _normalize_graphics() -> void:
	if graphics_quality not in [GRAPHICS_MEDIUM, GRAPHICS_HIGH]:
		graphics_quality = GRAPHICS_HIGH
