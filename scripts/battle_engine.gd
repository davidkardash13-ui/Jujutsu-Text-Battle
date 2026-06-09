class_name BattleEngine
extends RefCounted

const MAX_TURNS := 30

var fighters: Array[Dictionary] = []
var current_turn_idx: int = 0
var turn: int = 1
var log: Array[Dictionary] = []
var status: String = "active"
var winner_idx: int = -1


static func create_fighter(player_id: String, display_name: String, char_id: String,
		wins: int, is_bot: bool = false) -> Dictionary:
	var char_data: Dictionary = GameData.get_character(char_id)
	var stats: Dictionary = GameData.get_battle_stats(char_id)
	var skills: Array = GameData.get_unlocked_skills(char_id, wins)
	return {
		"player_id": player_id,
		"display_name": display_name,
		"char_id": char_id,
		"char_name": char_data["name"],
		"is_bot": is_bot,
		"max_hp": stats["hp"],
		"hp": stats["hp"],
		"max_ce": stats["ce"],
		"ce": stats["ce"],
		"atk": stats["atk"],
		"def": stats["def"],
		"skills": skills,
		"defending": false,
		"stunned": 0,
		"slowed": 0,
		"def_debuff": 0,
		"burning": 0,
		"poisoned": 0,
		"cursed": 0,
		"artifact_slot": 0 if char_id == SaveData.selected_character else -1,
	}


func _init(f1: Dictionary, f2: Dictionary) -> void:
	fighters = [f1, f2]


func current_fighter() -> Dictionary:
	return fighters[current_turn_idx]


func opponent_of(idx: int) -> Dictionary:
	return fighters[1 - idx]


func fighter_index(player_id: String) -> int:
	for i in fighters.size():
		if fighters[i]["player_id"] == player_id:
			return i
	return -1


func add_log(message: String, type: String = "info", fx: String = "", damage: int = 0) -> void:
	log.append({"turn": turn, "message": message, "type": type, "fx": fx, "damage": damage})


func is_my_turn(player_id: String) -> bool:
	return current_fighter()["player_id"] == player_id


func process_action(player_id: String, action: String, skill_id: String = "") -> Dictionary:
	if status != "active":
		return {"ok": false, "error": "Бой завершён"}
	var idx: int = fighter_index(player_id)
	if idx < 0:
		return {"ok": false, "error": "Боец не найден"}
	if idx != current_turn_idx:
		return {"ok": false, "error": "Не ваш ход"}

	var attacker: Dictionary = fighters[idx]
	var defender: Dictionary = opponent_of(idx)

	if attacker["stunned"] > 0:
		add_log("%s не может действовать!" % attacker["char_name"], "stun", "stun")
		_end_turn()
		return {"ok": true, "skipped": true}

	if action == "swap_artifact":
		var swap_r: Dictionary = _swap_artifact(attacker)
		if not swap_r.get("ok", false):
			return swap_r
		return {"ok": true, "swapped": true}

	var result: Dictionary
	match action:
		"attack":
			result = _basic_attack(attacker, defender)
		"defend":
			result = _defend(attacker)
		"skill":
			result = _use_skill(attacker, defender, skill_id)
			if result.get("type") == "error":
				return {"ok": false, "error": result["message"]}
		_:
			return {"ok": false, "error": "Неизвестное действие"}

	add_log(result["message"], result.get("type", "info"),
		result.get("fx", ""), int(result.get("damage", 0)))

	if defender["hp"] <= 0:
		status = "finished"
		winner_idx = idx
		add_log("⚔️ %s побеждает!" % attacker["char_name"], "victory", "victory")
		return {"ok": true, "finished": true, "winner_id": attacker["player_id"]}

	_end_turn()
	return {"ok": true, "finished": false}


func _calc_damage(attacker: Dictionary, defender: Dictionary, base: int,
		ignore_def: bool = false) -> int:
	var dmg: float = float(base) + attacker["atk"] * 0.3
	if not ignore_def:
		var def_mod: float = defender["def"] * (1.5 if defender["defending"] else 1.0)
		dmg = maxf(1.0, dmg - def_mod * 0.4)
	dmg *= StatusEffects.damage_multiplier(defender)
	return LootData.apply_damage_bonus(attacker, int(dmg))


func _try_artifact_seal(attacker: Dictionary, defender: Dictionary) -> void:
	if attacker["char_id"] != SaveData.selected_character:
		return
	var b: Dictionary = LootData.get_fighter_bonuses(attacker)
	if b.get("passive", "") != "seal":
		return
	var chance: float = 0.15 + float(b.get("seal_bonus", 0.0))
	if randf() < chance:
		defender["stunned"] = 1
		add_log("⛓ Тюремное Царство сковывает %s!" % defender["char_name"], "stun", "seal")


func _try_artifact_burn(attacker: Dictionary, defender: Dictionary) -> void:
	if attacker["char_id"] != SaveData.selected_character:
		return
	var b: Dictionary = LootData.get_fighter_bonuses(attacker)
	if b.get("passive", "") != "burn_chance":
		return
	if randf() < 0.22:
		defender["burning"] = maxi(int(defender.get("burning", 0)), 2)
		add_log("🔥 Проклятый жар опаляет %s!" % defender["char_name"], "burn", "burn")


func _basic_attack(attacker: Dictionary, defender: Dictionary) -> Dictionary:
	var dmg: int = _calc_damage(attacker, defender, attacker["atk"] * 2)
	defender["hp"] = maxi(0, defender["hp"] - dmg)
	defender["defending"] = false
	_try_artifact_seal(attacker, defender)
	_try_artifact_burn(attacker, defender)
	return {
		"type": "attack", "fx": "slash", "damage": dmg,
		"message": "%s наносит удар! %d урона." % [attacker["char_name"], dmg],
	}


func _swap_artifact(fighter: Dictionary) -> Dictionary:
	if fighter["char_id"] != SaveData.selected_character:
		return {"ok": false, "error": "Только для вашего персонажа"}
	if not LootData.has_any_equipped_artifact():
		return {"ok": false, "error": "Нет экипированных артефактов"}
	var next_slot: int = (int(fighter.get("artifact_slot", 0)) + 1) % LootData.ARTIFACT_SLOT_COUNT
	fighter["artifact_slot"] = next_slot
	var name: String = LootData.get_artifact_name_for_slot(next_slot)
	add_log("🔄 Слот %d: %s" % [next_slot + 1, name], "system", "swap")
	return {"ok": true, "swapped": true}


func _defend(fighter: Dictionary) -> Dictionary:
	fighter["defending"] = true
	var regen: Dictionary = LootData.apply_defend_bonus(fighter, 15)
	fighter["ce"] = mini(fighter["max_ce"], fighter["ce"] + regen["ce"])
	fighter["hp"] = mini(fighter["max_hp"], fighter["hp"] + regen["hp"])
	var msg := "%s защищается. +%d CE" % [fighter["char_name"], regen["ce"]]
	if regen["hp"] > 0:
		msg += ", +%d HP" % regen["hp"]
	msg += "."
	return {"type": "defend", "fx": "shield", "message": msg}


func _use_skill(attacker: Dictionary, defender: Dictionary, skill_id: String) -> Dictionary:
	var skill: Dictionary = {}
	for s in attacker["skills"]:
		if s["id"] == skill_id:
			skill = s
			break
	if skill.is_empty():
		return {"type": "error", "message": "Навык недоступен"}
	if attacker["ce"] < skill["ce_cost"]:
		return {"type": "error", "message": "Недостаточно CE"}

	attacker["ce"] -= skill["ce_cost"]
	var effect: String = skill.get("effect", "")
	var fx_type: String = "skill"

	if effect == "heal_self":
		var heal: int = skill.get("effect_value", 30)
		attacker["hp"] = mini(attacker["max_hp"], attacker["hp"] + heal)
		return {
			"type": "skill", "fx": "heal", "damage": heal,
			"message": "%s: «%s»! +%d HP." % [attacker["char_name"], skill["name"], heal],
		}
	if effect in ["stun", "sleep"]:
		defender["stunned"] = 1
		return {
			"type": "skill", "fx": "stun",
			"message": "%s: «%s»! %s парализован!" % [attacker["char_name"], skill["name"], defender["char_name"]],
		}
	if effect == "slow" and skill["damage"] <= 0:
		defender["slowed"] = maxi(int(defender.get("slowed", 0)), maxi(1, int(skill.get("effect_value", 2))))
		return {
			"type": "skill", "fx": "slow",
			"message": "%s: «%s»! Время врага замедлено!" % [attacker["char_name"], skill["name"]],
		}
	if effect in ["swap_def", "def_debuff"]:
		defender["def_debuff"] = maxi(int(defender.get("def_debuff", 0)), 2)
		var debuff_msg := "%s: «%s»! Защита врага ослаблена!" % [attacker["char_name"], skill["name"]]
		if skill["damage"] > 0:
			var debuff_dmg: int = _calc_damage(attacker, defender, skill["damage"], skill.get("ignore_def", false))
			defender["hp"] = maxi(0, defender["hp"] - debuff_dmg)
			debuff_msg = "%s: «%s»! %d урона, защита ослаблена!" % [
				attacker["char_name"], skill["name"], debuff_dmg]
			return {"type": "skill", "fx": "debuff", "damage": debuff_dmg, "message": debuff_msg}
		return {"type": "skill", "fx": "debuff", "message": debuff_msg}
	if effect == "block_domain":
		return {
			"type": "skill", "fx": "domain",
			"message": "%s разворачивает «%s»!" % [attacker["char_name"], skill["name"]],
		}
	if effect == "gamble":
		if randf() < 0.3:
			attacker["ce"] = mini(attacker["max_ce"], attacker["ce"] + 60)
			var dmg: int = 50
			defender["hp"] = maxi(0, defender["hp"] - dmg)
			return {
				"type": "skill", "fx": "jackpot", "damage": dmg,
				"message": "ДЖЕКПОТ! %s — «%s»! %d урона, +60 CE!" % [attacker["char_name"], skill["name"], dmg],
			}
		return {"type": "skill", "fx": "miss", "message": "%s рискует... Неудача!" % attacker["char_name"]}

	var dmg: int = skill["damage"]
	if effect == "gamble_door":
		dmg = randi_range(10, 40)
	if effect == "copy":
		dmg = 35 + int(defender["atk"] * 0.5)

	var ignore: bool = skill.get("ignore_def", false)
	dmg = _calc_damage(attacker, defender, dmg, ignore)
	defender["hp"] = maxi(0, defender["hp"] - dmg)
	defender["defending"] = false
	if skill.get("ignore_def", false):
		fx_type = "ultimate"
	_try_artifact_seal(attacker, defender)
	_try_artifact_burn(attacker, defender)
	var status: Dictionary = StatusEffects.apply_from_skill(defender, skill)
	var msg := "%s: «%s»! %d урона!" % [attacker["char_name"], skill["name"], dmg]
	if status.get("applied", false):
		msg = "%s: «%s»! %d урона.%s" % [
			attacker["char_name"], skill["name"], dmg, status["message"]]
		if status.get("fx", "") != "":
			fx_type = status["fx"]
	return {"type": "skill", "fx": fx_type, "damage": dmg, "message": msg}


func _tick_status(fighter: Dictionary) -> void:
	for entry in StatusEffects.tick_dots(fighter):
		add_log(entry["message"], entry.get("type", "info"), entry.get("fx", ""), int(entry.get("damage", 0)))
	StatusEffects.decrement(fighter)
	fighter["defending"] = false


func advance_turn() -> void:
	_end_turn()


func _end_turn() -> void:
	_tick_status(fighters[0])
	_tick_status(fighters[1])
	current_turn_idx = 1 - current_turn_idx
	turn += 1
	if turn > MAX_TURNS and status == "active":
		status = "finished"
		if fighters[0]["hp"] > fighters[1]["hp"]:
			winner_idx = 0
		elif fighters[1]["hp"] > fighters[0]["hp"]:
			winner_idx = 1
		else:
			winner_idx = 0 if fighters[0]["hp"] >= fighters[1]["hp"] else 1
		add_log("⏱️ Лимит ходов! Победа: %s" % fighters[winner_idx]["char_name"], "victory", "victory")


func get_snapshot(for_player_id: String) -> Dictionary:
	var my_idx: int = fighter_index(for_player_id)
	if my_idx < 0:
		my_idx = 0
	var opp_idx: int = 1 - my_idx
	return {
		"turn": turn,
		"status": status,
		"is_my_turn": current_turn_idx == my_idx and status == "active",
		"me": _serialize(fighters[my_idx], true),
		"opponent": _serialize(fighters[opp_idx], false),
		"log": log.slice(maxi(0, log.size() - 25)),
		"winner_id": fighters[winner_idx]["player_id"] if winner_idx >= 0 else "",
	}


func _serialize(f: Dictionary, show_skills: bool) -> Dictionary:
	var skills_out: Array = []
	if show_skills:
		for s in f["skills"]:
			skills_out.append({
				"id": s["id"], "name": s["name"], "ce_cost": s["ce_cost"],
				"damage": s["damage"], "effect": s.get("effect", ""),
			})
	else:
		for s in f["skills"]:
			skills_out.append(s["name"])
	return {
		"player_id": f["player_id"],
		"display_name": f["display_name"],
		"char_id": f["char_id"],
		"char_name": f["char_name"],
		"is_bot": f["is_bot"],
		"hp": f["hp"], "max_hp": f["max_hp"],
		"ce": f["ce"], "max_ce": f["max_ce"],
		"atk": f["atk"], "def": f["def"],
		"defending": f["defending"],
		"stunned": f["stunned"],
		"burning": f.get("burning", 0),
		"poisoned": f.get("poisoned", 0),
		"cursed": f.get("cursed", 0),
		"artifact_slot": f.get("artifact_slot", -1),
		"active_artifact": _active_artifact_name(f),
		"skills": skills_out,
	}


func _active_artifact_name(f: Dictionary) -> String:
	if f.get("artifact_slot", -1) < 0:
		return ""
	return LootData.get_artifact_name_for_slot(int(f["artifact_slot"]))
