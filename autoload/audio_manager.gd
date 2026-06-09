extends Node

var _sfx_player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _click_stream: AudioStreamWAV


func _ready() -> void:
	_setup_buses()
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	add_child(_sfx_player)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)
	_click_stream = _make_click_stream()
	SettingsManager.settings_changed.connect(_apply_volumes)
	_apply_volumes()


func _setup_buses() -> void:
	if AudioServer.get_bus_index("Music") < 0:
		AudioServer.add_bus()
		var music_idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(music_idx, "Music")
		AudioServer.set_bus_send(music_idx, "Master")
	if AudioServer.get_bus_index("SFX") < 0:
		AudioServer.add_bus()
		var sfx_idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(sfx_idx, "SFX")
		AudioServer.set_bus_send(sfx_idx, "Master")


func _apply_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), _vol_to_db(SettingsManager.master_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), _vol_to_db(SettingsManager.music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), _vol_to_db(SettingsManager.sfx_volume))


func _vol_to_db(linear: float) -> float:
	if linear <= 0.001:
		return -80.0
	return linear_to_db(linear)


func play_ui_click() -> void:
	if SettingsManager.sfx_volume <= 0.001:
		return
	_sfx_player.stream = _click_stream
	_sfx_player.play()


func play_test_sfx() -> void:
	play_ui_click()


func _make_click_stream() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration: float = 0.06
	var sample_count: int = int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var t: float = float(i) / float(sample_rate)
		var env: float = 1.0 - t / duration
		var sample: float = sin(t * 880.0 * TAU) * env * 0.35
		var s16: int = int(clampf(sample, -1.0, 1.0) * 32767.0)
		data[i * 2] = s16 & 0xFF
		data[i * 2 + 1] = (s16 >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream
