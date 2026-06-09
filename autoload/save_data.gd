extends Node

signal profile_changed

const SAVE_PATH := "user://player_save.json"

var player_name: String = "Игрок"
var yen: int = 0
var owned_characters: Array[String] = []
var character_wins: Dictionary = {}
var character_upgrades: Dictionary = {}
var inventory: Dictionary = {}
var artifacts_owned: Array[String] = []
var equipped_slots: Array[String] = ["", ""]
var redeemed_promos: Array[String] = []
var selected_character: String = "itadori"
var total_wins: int = 0
var total_losses: int = 0
var event_wins: int = 0
var event_streak: int = 0
var event_higuruma_claimed: bool = false


func _ready() -> void:
	owned_characters = GameData.FREE_CHARS.duplicate()
	load_game()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	player_name = parsed.get("player_name", player_name)
	yen = int(parsed.get("yen", 0))
	var owned: Array = parsed.get("owned_characters", [])
	owned_characters.clear()
	for id in owned:
		owned_characters.append(str(id))
	for free_id in GameData.FREE_CHARS:
		if free_id not in owned_characters:
			owned_characters.append(free_id)
	character_wins = parsed.get("character_wins", {})
	character_upgrades = parsed.get("character_upgrades", {})
	inventory = parsed.get("inventory", {})
	artifacts_owned.clear()
	for a in parsed.get("artifacts_owned", []):
		artifacts_owned.append(str(a))
	_migrate_artifact_slots(parsed)
	var promos: Array = parsed.get("redeemed_promos", [])
	redeemed_promos.clear()
	for p in promos:
		redeemed_promos.append(str(p))
	selected_character = parsed.get("selected_character", "itadori")
	total_wins = int(parsed.get("total_wins", 0))
	total_losses = int(parsed.get("total_losses", 0))
	event_wins = int(parsed.get("event_wins", 0))
	event_streak = int(parsed.get("event_streak", 0))
	event_higuruma_claimed = bool(parsed.get("event_higuruma_claimed", false))
	_migrate_wins()
	_fix_selected_character()
	profile_changed.emit()


func _migrate_artifact_slots(parsed: Dictionary) -> void:
	equipped_slots = ["", ""]
	if parsed.has("equipped_slots"):
		var slots: Array = parsed.get("equipped_slots", [])
		for i in range(mini(slots.size(), LootData.ARTIFACT_SLOT_COUNT)):
			equipped_slots[i] = str(slots[i])
	elif parsed.has("equipped_artifact"):
		equipped_slots[0] = str(parsed.get("equipped_artifact", ""))


func get_equipped_slot(idx: int) -> String:
	if idx < 0 or idx >= equipped_slots.size():
		return ""
	return equipped_slots[idx]


func set_equipped_slot(idx: int, artifact_id: String) -> void:
	while equipped_slots.size() < LootData.ARTIFACT_SLOT_COUNT:
		equipped_slots.append("")
	if idx >= 0 and idx < LootData.ARTIFACT_SLOT_COUNT:
		equipped_slots[idx] = artifact_id


func _migrate_wins() -> void:
	var merged: Dictionary = {}
	for char_id in character_wins:
		var grp: String = GameData.get_win_group(str(char_id))
		merged[grp] = maxi(int(merged.get(grp, 0)), int(character_wins[char_id]))
	character_wins = merged


func _fix_selected_character() -> void:
	if owns_character(selected_character):
		return
	for id in owned_characters:
		selected_character = id
		return
	selected_character = "itadori"


func reset_progress() -> void:
	_apply_defaults()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	save_game()
	profile_changed.emit()
	EventManager.event_updated.emit()


func _apply_defaults() -> void:
	yen = 0
	owned_characters = GameData.FREE_CHARS.duplicate()
	character_wins = {}
	character_upgrades = {}
	inventory = {}
	artifacts_owned.clear()
	equipped_slots = ["", ""]
	redeemed_promos.clear()
	selected_character = "itadori"
	total_wins = 0
	total_losses = 0
	event_wins = 0
	event_streak = 0
	event_higuruma_claimed = false


func save_game() -> void:
	var data := {
		"player_name": player_name,
		"yen": yen,
		"owned_characters": owned_characters,
		"character_wins": character_wins,
		"character_upgrades": character_upgrades,
		"inventory": inventory,
		"artifacts_owned": artifacts_owned,
		"equipped_slots": equipped_slots,
		"redeemed_promos": redeemed_promos,
		"selected_character": selected_character,
		"total_wins": total_wins,
		"total_losses": total_losses,
		"event_wins": event_wins,
		"event_streak": event_streak,
		"event_higuruma_claimed": event_higuruma_claimed,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func owns_character(char_id: String) -> bool:
	return char_id in owned_characters


func owns_artifact(artifact_id: String) -> bool:
	return artifact_id in artifacts_owned


func owns_base_in_group(group_key: String) -> bool:
	for fid in GameData.get_variant_forms(group_key):
		if GameData.is_evolution_form(fid):
			continue
		if fid in owned_characters:
			return true
	return false


func owns_any_in_group(group_key: String) -> bool:
	for fid in GameData.get_variant_forms(group_key):
		if owns_character(fid):
			return true
	return false


func get_owned_forms_in_group(group_key: String) -> Array[String]:
	var result: Array[String] = []
	for fid in GameData.get_variant_forms(group_key):
		if owns_character(fid):
			result.append(fid)
	return result


func get_active_form_for_group(group_key: String) -> String:
	var grp: String = GameData.get_character(selected_character).get("variant_group", selected_character)
	if grp == group_key and owns_character(selected_character):
		return selected_character
	var owned := get_owned_forms_in_group(group_key)
	if owned.size() > 0:
		return owned[0]
	return GameData.get_default_form_for_group(group_key)


func get_wins(char_id: String) -> int:
	var grp: String = GameData.get_win_group(char_id)
	return int(character_wins.get(grp, 0))


func get_upgrade_level(char_id: String) -> int:
	return int(character_upgrades.get(char_id, 0))


func buy_character(char_id: String) -> Dictionary:
	var char_data: Dictionary = GameData.get_character(char_id)
	if char_data.is_empty():
		return {"ok": false, "error": "Персонаж не найден"}
	if owns_character(char_id):
		return {"ok": false, "error": "Уже куплен"}
	if char_data.get("event_only", false) or char_data.get("promo_only", false):
		return {"ok": false, "error": "Недоступен в магазине"}
	if not GameData.can_buy_in_shop(char_id):
		if GameData.is_evolution_form(char_id):
			return {"ok": false, "error": "Сначала купите базовую форму"}
		return {"ok": false, "error": "Сейчас недоступен в магазине"}
	var req: String = char_data.get("requires", "")
	if not req.is_empty() and not owns_character(req):
		return {"ok": false, "error": "Нужен: %s" % GameData.get_character(req)["name"]}
	var price: int = GameData.get_shop_price(char_id)
	if yen < price:
		return {"ok": false, "error": "Недостаточно йен (%d нужно)" % price}
	yen -= price
	owned_characters.append(char_id)
	save_game()
	profile_changed.emit()
	return {"ok": true}


func upgrade_character(char_id: String) -> Dictionary:
	if not owns_character(char_id):
		return {"ok": false, "error": "Персонаж не куплен"}
	var level: int = get_upgrade_level(char_id)
	if level >= GameData.MAX_UPGRADE_LEVEL:
		return {"ok": false, "error": "Максимальный уровень улучшения"}
	var cost: int = GameData.get_upgrade_cost(char_id)
	if yen < cost:
		return {"ok": false, "error": "Недостаточно йен (%d нужно)" % cost}
	yen -= cost
	character_upgrades[char_id] = level + 1
	save_game()
	profile_changed.emit()
	return {"ok": true, "level": level + 1}


func select_character(char_id: String) -> bool:
	if not owns_character(char_id):
		return false
	selected_character = char_id
	save_game()
	profile_changed.emit()
	return true


func apply_battle_result(char_id: String, won: bool, reward: int,
		battle_context: Dictionary = {}) -> Dictionary:
	var new_skills: Array = []
	var loot: Array = []
	var grp: String = GameData.get_win_group(char_id)
	if not character_wins.has(grp):
		character_wins[grp] = 0
	if won:
		character_wins[grp] += 1
		total_wins += 1
		yen += reward
		EventManager.on_duel_won(battle_context)
		for skill in GameData.get_character(char_id).get("skills", []):
			if skill["unlock_wins"] == character_wins[grp]:
				new_skills.append(skill)
		var opp_id: String = battle_context.get("opponent_id", "")
		if not opp_id.is_empty():
			loot = LootData.roll_battle_loot(opp_id, battle_context.get("source") == "raid")
			LootData.add_drops_to_inventory(loot)
	else:
		total_losses += 1
		yen += maxi(20, int(reward * 0.2))
		EventManager.on_duel_lost(battle_context)
	save_game()
	profile_changed.emit()
	return {"skills": new_skills, "forms": [], "loot": loot}
