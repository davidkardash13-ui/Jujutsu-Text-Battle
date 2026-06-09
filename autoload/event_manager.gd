extends Node

signal event_updated

var _end_unix: int = -1


func _ready() -> void:
	_cache_end_time()


func _cache_end_time() -> void:
	var e: Dictionary = GameData.EVENT_HIGURUMA
	_end_unix = Time.get_unix_time_from_datetime_dict({
		"year": e["end_year"], "month": e["end_month"], "day": e["end_day"],
		"hour": 23, "minute": 59, "second": 59,
	})


func is_event_active() -> bool:
	if _end_unix < 0:
		_cache_end_time()
	return Time.get_unix_time_from_system() <= _end_unix


func get_time_left_text() -> String:
	if not is_event_active():
		return "Ивент завершён"
	var left: int = _end_unix - Time.get_unix_time_from_system()
	var days: int = left / 86400
	var hours: int = (left % 86400) / 3600
	return "Осталось: %d дн. %d ч." % [days, hours]


func get_progress() -> Dictionary:
	var ev: Dictionary = GameData.EVENT_HIGURUMA
	return {
		"wins": SaveData.event_wins,
		"required": ev["wins_required"],
		"streak": SaveData.event_streak,
		"streak_needed": ev.get("streak_per_point", 1),
		"claimed": SaveData.event_higuruma_claimed,
		"active": is_event_active(),
	}


func on_duel_won(battle_context: Dictionary) -> void:
	if not is_event_active() or SaveData.event_higuruma_claimed:
		return
	if battle_context.get("source", "duel") == "raid":
		return
	var opp_id: String = battle_context.get("opponent_id", "")
	if opp_id.is_empty():
		return
	var min_rarity: String = GameData.EVENT_HIGURUMA.get("min_opponent_rarity", "common")
	if not GameData.rarity_meets_minimum(opp_id, min_rarity):
		return
	var streak_need: int = int(GameData.EVENT_HIGURUMA.get("streak_per_point", 1))
	SaveData.event_streak += 1
	if SaveData.event_streak >= streak_need:
		SaveData.event_wins += 1
		SaveData.event_streak = 0
	SaveData.save_game()
	event_updated.emit()


func on_duel_lost(battle_context: Dictionary) -> void:
	if not is_event_active() or SaveData.event_higuruma_claimed:
		return
	if battle_context.get("source", "duel") == "raid":
		return
	if SaveData.event_streak <= 0:
		return
	SaveData.event_streak = 0
	SaveData.save_game()
	event_updated.emit()


func can_claim_reward() -> bool:
	return is_event_active() and not SaveData.event_higuruma_claimed \
		and SaveData.event_wins >= GameData.EVENT_HIGURUMA["wins_required"]


func claim_reward() -> Dictionary:
	if not can_claim_reward():
		return {"ok": false, "error": "Награда недоступна"}
	var char_id: String = GameData.EVENT_HIGURUMA["char_id"]
	if SaveData.owns_character(char_id):
		SaveData.event_higuruma_claimed = true
		SaveData.save_game()
		event_updated.emit()
		return {"ok": true, "already": true}
	SaveData.owned_characters.append(char_id)
	SaveData.event_higuruma_claimed = true
	SaveData.save_game()
	SaveData.profile_changed.emit()
	event_updated.emit()
	return {"ok": true}


func is_shop_available(char_id: String) -> bool:
	if char_id != GameData.EVENT_HIGURUMA["char_id"]:
		return true
	if SaveData.owns_character(char_id):
		return false
	if SaveData.event_higuruma_claimed:
		return false
	return not is_event_active()
