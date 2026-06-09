extends Control

@onready var _shader_bg: ColorRect = $ShaderBG
@onready var _particles: CPUParticles2D = $Particles
@onready var _vignette: ColorRect = $Vignette

var _shader_mat: ShaderMaterial
var _pending_quality: String = ""


func _ready() -> void:
	var shader := load("res://shaders/background.gdshader") as Shader
	if shader:
		_shader_mat = ShaderMaterial.new()
		_shader_mat.shader = shader
		_shader_bg.material = _shader_mat
	_setup_particles()
	_setup_vignette()
	if not SettingsManager.settings_changed.is_connected(_on_settings_changed):
		SettingsManager.settings_changed.connect(_on_settings_changed)
	var quality: String = _pending_quality if not _pending_quality.is_empty() else SettingsManager.graphics_quality
	_apply_quality_now(quality)


func _on_settings_changed() -> void:
	apply_quality(SettingsManager.graphics_quality)


func apply_quality(quality: String) -> void:
	_pending_quality = quality
	if not is_node_ready():
		return
	_apply_quality_now(quality)


func _apply_quality_now(quality: String) -> void:
	var high: bool = quality != SettingsManager.GRAPHICS_MEDIUM
	if _particles:
		_particles.emitting = high
		_particles.amount = SettingsManager.get_particle_amount()
	if _vignette:
		_vignette.visible = high
	if _shader_mat:
		_shader_mat.set_shader_parameter("pulse_strength", 0.18 if high else 0.06)
		_shader_mat.set_shader_parameter("time_scale", 0.35 if high else 0.15)


func _setup_particles() -> void:
	if _particles == null:
		return
	var vp := get_viewport_rect().size
	_particles.position = vp * 0.5
	_particles.emission_rect_extents = vp * 0.55
	_particles.amount = SettingsManager.get_particle_amount()
	_particles.lifetime = 6.0
	_particles.preprocess = 3.0
	_particles.direction = Vector2(0, -1)
	_particles.spread = 180.0
	_particles.gravity = Vector2(0, -8)
	_particles.initial_velocity_min = 8.0
	_particles.initial_velocity_max = 22.0
	_particles.scale_amount_min = 1.5
	_particles.scale_amount_max = 4.0
	_particles.color = Color("#7c3aed", 0.35)
	_particles.color_ramp = _make_ramp()


func _make_ramp() -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color("#a855f7", 0.0))
	g.set_color(1, Color("#3b82f6", 0.5))
	g.add_point(0.5, Color("#7c3aed", 0.25))
	return g


func _setup_vignette() -> void:
	if _vignette == null:
		return
	var vig_shader := load("res://shaders/vignette.gdshader") as Shader
	if vig_shader:
		var mat := ShaderMaterial.new()
		mat.shader = vig_shader
		_vignette.material = mat
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
