class_name RaidEngine
extends RefCounted

const MAX_TURNS := 80
const BOSS_IDX := 3
const PARTY_DAMAGE_BONUS := 1.25
const BOSS_DAMAGE_MULT := 0.72

var party: Array[Dictionary] = []
var boss: Dictionary = {}
var boss_data: Dictionary = {}
var current_idx: int = 0
var turn: int = 1
var log: Array[Dictionary] = []
var status: String = "active"
var won: bool = false


func _init(members: Array[Dictionary], boss_id: String) -> void:
	boss_data = RaidData.get_boss(boss_id)
	party = members
	boss = {
		"id": boss_id,
		"name": boss_data["name"],
		"title": boss_data.get("title", ""),
		"hp": boss_data["hp"],
		"max_hp": boss_data["hp"],
		"atk": boss_data["atk"],
		"def": boss_data["def"],
		"phase": 1,
		"defending": false,
		"burning": 0,
		"poisoned": 0,
		"cursed": 0,
	}


func living_party() -> Array:
	var alive: Array = []
	for m in party:
		if m["hp"] > 0:
			alive.append(m)
	return alive


func fighter_index(player_id: String) -> int:
	for i in party.size():
		if party[i]["player_id"] == player_id:
			return i
	return -1


func is_boss_turn() -> bool:
	return current_idx == BOSS_IDX


func current_actor() -> Dictionary:
	if is_boss_turn():
		return boss
	return party[current_idx]


func add_log(message: String, type: String = "info", fx: String = "", damage: int = 0) -> void:
	log.append({"turn": turn, "message": message, "type": type, "fx": fx, "damage": damage})


func is_player_turn(player_id: String) -> bool:
	return not is_boss_turn() and party[current_idx]["player_id"] == player_id


func process_action(player_id: String, action: String, skill_id: String = "") -> Dictionary:
	if status != "active":
		return {"ok": false, "error": "Рейд завершён"}
	if is_boss_turn():
		return {"ok": false, "error": "Ход босса"}
	var idx: int = fighter_index(player_id)
	if idx < 0 or idx != current_idx:
		return {"ok": false, "error": "Не ваш ход"}
	var actor: Dictionary = party[idx]
	if actor["hp"] <= 0:
		_advance_turn()
		return {"ok": true, "skipped": true}
	if actor["stunned"] > 0:
		add_log("%s оглушён!" % actor["char_name"], "stun")
		_advance_turn()
		return {"ok": true, "skipped": true}

	if action == "swap_artifact":
		if actor["char_id"] != SaveData.selected_character:
			return {"ok": false, "error": "Только для вашего персонажа"}
		if not LootData.has_any_equipped_artifact():
			return {"ok": false, "error": "Нет артефактов"}
		var next: int = (int(actor.get("artifact_slot", 0)) + 1) % LootData.ARTIFACT_SLOT_COUNT
		actor["artifact_slot"] = next
		add_log("🔄 Слот %d: %s" % [next + 1, LootData.get_artifact_name_for_slot(next)], "system", "swap")
		return {"ok": true, "swapped": true}

	var result: Dictionary
	match action:
		"attack":
			result = _party_attack(actor)
		"defend":
			result = _party_defend(actor)
		"skill":
			result = _party_skill(actor, skill_id)
			if result.get("type") == "error":
				return {"ok": false, "error": result["message"]}
		_:
			return {"ok": false, "error": "Неизвестное действие"}

	add_log(result["message"], result.get("type", "info"),
		result.get("fx", ""), int(result.get("damage", 0)))
	if boss["hp"] <= 0:
		status = "finished"
		won = true
		add_log("🏆 БОСС ПОВЕРЖЕН! Рейд пройден!", "victory")
		return {"ok": true, "finished": true}

	_advance_turn()
	return {"ok": true, "finished": status == "finished"}


func process_bot_turn(bot_player_id: String) -> Dictionary:
	var idx: int = fighter_index(bot_player_id)
	if idx < 0 or idx != current_idx or is_boss_turn():
		return {"ok": false}
	var decision: Dictionary = BotAI.decide_raid(self, idx)
	return process_action(bot_player_id, decision.get("action", "attack"), decision.get("skill_id", ""))


func _party_attack(actor: Dictionary) -> Dictionary:
	actor["defending"] = false
	var dmg: int = _calc_party_damage(actor, actor["atk"] * 2, actor["atk"], boss["def"], boss["defending"])
	boss["hp"] = maxi(0, boss["hp"] - dmg)
	boss["defending"] = false
	return {"type": "attack", "fx": "slash", "damage": dmg,
		"message": "%s бьёт босса! %d урона." % [actor["char_name"], dmg]}


func _party_defend(actor: Dictionary) -> Dictionary:
	actor["defending"] = true
	var regen: Dictionary = LootData.apply_defend_bonus(actor, 22)
	if actor["char_id"] != SaveData.selected_character:
		regen = {"ce": 22, "hp": 10}
	actor["ce"] = mini(actor["max_ce"], actor["ce"] + regen["ce"])
	actor["hp"] = mini(actor["max_hp"], actor["hp"] + regen["hp"])
	return {"type": "defend", "fx": "shield",
		"message": "%s защищается. +%d CE, +%d HP." % [actor["char_name"], regen["ce"], regen["hp"]]}


func _party_skill(actor: Dictionary, skill_id: String) -> Dictionary:
	var skill: Dictionary = {}
	for s in actor["skills"]:
		if s["id"] == skill_id:
			skill = s
			break
	if skill.is_empty():
		return {"type": "error", "message": "Навык недоступен"}
	if actor["ce"] < skill["ce_cost"]:
		return {"type": "error", "message": "Недостаточно CE"}
	actor["defending"] = false
	actor["ce"] -= skill["ce_cost"]
	var dmg: int = _calc_party_damage(actor,
		skill["damage"], actor["atk"], boss["def"], boss["defending"], skill.get("ignore_def", false))
	boss["hp"] = maxi(0, boss["hp"] - dmg)
	boss["defending"] = false
	var fx: String = "ultimate" if skill.get("ignore_def", false) else "skill"
	var msg := "%s: «%s»! %d урона боссу!" % [actor["char_name"], skill["name"], dmg]
	boss["char_name"] = boss["name"]
	var status: Dictionary = StatusEffects.apply_from_skill(boss, skill)
	if status.get("applied", false):
		msg = "%s: «%s»! %d урона боссу.%s" % [
			actor["char_name"], skill["name"], dmg, status["message"]]
		if status.get("fx", "") != "":
			fx = status["fx"]
	return {"type": "skill", "fx": fx, "damage": dmg, "message": msg}


func _process_boss_turn() -> void:
	if status != "active":
		return
	_check_boss_phase()
	var skills: Array = boss_data.get("skills", [])
	var skill: Dictionary = skills[randi() % skills.size()]
	if boss["phase"] >= 2 and skills.size() > 0 and randf() < 0.45:
		skill = skills[skills.size() - 1]

	if skill.get("aoe", false):
		var total_msg := "💀 %s: «%s»! AOE — " % [boss["name"], skill["name"]]
		for m in party:
			if m["hp"] <= 0:
				continue
			var dmg: int = _calc_boss_damage(skill["damage"], m)
			m["hp"] = maxi(0, m["hp"] - dmg)
			m["defending"] = false
			total_msg += "%s -%d  " % [m["char_name"], dmg]
		add_log(total_msg.strip_edges(), "boss", "aoe")
	else:
		var targets: Array = living_party()
		if targets.is_empty():
			_finish_lose()
			return
		var target: Dictionary = targets[randi() % targets.size()]
		var dmg: int = _calc_boss_damage(skill["damage"], target)
		target["hp"] = maxi(0, target["hp"] - dmg)
		target["defending"] = false
		add_log("💀 %s: «%s»! %s получает %d урона!" % [
			boss["name"], skill["name"], target["char_name"], dmg], "boss", "boss_hit", dmg)

	if living_party().is_empty():
		_finish_lose()
		return
	for m in party:
		m["defending"] = false
	_advance_turn()


func _calc_boss_damage(base: int, target: Dictionary) -> int:
	return int(_calc_damage(base, boss["atk"], target["def"], target["defending"]) * BOSS_DAMAGE_MULT)


func _calc_party_damage(actor: Dictionary, base: int, atk: int, def_val: int,
		defending: bool, ignore: bool = false) -> int:
	var dmg: float = _calc_damage(base, atk, def_val, defending, ignore, boss)
	var out: int = maxi(1, int(dmg * PARTY_DAMAGE_BONUS))
	if actor.get("char_id", "") == SaveData.selected_character:
		out = LootData.apply_damage_bonus(actor, out)
	return out


func _calc_damage(base: int, atk: int, def_val: int, defending: bool, ignore: bool = false,
		status_target: Dictionary = {}) -> float:
	var dmg: float = float(base) + atk * 0.35
	if not status_target.is_empty():
		dmg *= StatusEffects.damage_multiplier(status_target)
	if not ignore:
		var def_mod: float = def_val * (1.6 if defending else 1.0)
		dmg = maxf(1.0, dmg - def_mod * 0.22)
	if boss.get("phase", 1) >= 2 and not ignore:
		dmg *= 1.06
	return dmg


func _check_boss_phase() -> void:
	var ratio: float = float(boss["hp"]) / float(boss["max_hp"])
	if ratio <= 0.5 and boss["phase"] < 2:
		boss["phase"] = 2
		add_log("⚠️ %s — ФАЗА 2! Атаки усилены!" % boss["name"], "system")


func _finish_lose() -> void:
	status = "finished"
	won = false
	add_log("💀 Отряд уничтожен... Рейд провален.", "victory")


func _advance_turn() -> void:
	if status != "active":
		return
	boss["char_name"] = boss["name"]
	for entry in StatusEffects.tick_dots(boss):
		add_log(entry["message"], entry.get("type", "info"), entry.get("fx", ""),
			int(entry.get("damage", 0)))
	StatusEffects.decrement(boss)
	for m in party:
		for entry in StatusEffects.tick_dots(m):
			add_log(entry["message"], entry.get("type", "info"), entry.get("fx", ""),
				int(entry.get("damage", 0)))
		StatusEffects.decrement(m)

	var attempts: int = 0
	while attempts < 5:
		current_idx = (current_idx + 1) % (BOSS_IDX + 1)
		if current_idx == BOSS_IDX:
			break
		if party[current_idx]["hp"] > 0:
			break
		attempts += 1

	if current_idx == 0 and not is_boss_turn():
		turn += 1
	if turn > MAX_TURNS and status == "active":
		_finish_lose()
		add_log("⏱️ Лимит ходов! Рейд провален.", "system")


func get_snapshot(for_player_id: String) -> Dictionary:
	var allies_out: Array = []
	for m in party:
		if m["player_id"] == for_player_id:
			continue
		allies_out.append(_serialize_member(m, false))

	var me_idx: int = fighter_index(for_player_id)
	var me: Dictionary = party[me_idx] if me_idx >= 0 else party[0]

	return {
		"mode": "raid",
		"turn": turn,
		"status": status,
		"is_my_turn": is_player_turn(for_player_id),
		"current_actor": current_actor().get("char_name", current_actor().get("name", "")),
		"me": _serialize_member(me, true),
		"allies": allies_out,
		"boss": {
			"name": boss["name"],
			"title": boss.get("title", ""),
			"hp": boss["hp"],
			"max_hp": boss["max_hp"],
			"phase": boss["phase"],
			"atk": boss["atk"],
		},
		"log": log.slice(maxi(0, log.size() - 30)),
		"won": won,
		"boss_id": boss_data.get("id", ""),
	}


func _serialize_member(m: Dictionary, show_skills: bool) -> Dictionary:
	var skills_out: Array = []
	if show_skills:
		for s in m["skills"]:
			skills_out.append({
				"id": s["id"], "name": s["name"], "ce_cost": s["ce_cost"], "damage": s["damage"],
			})
	return {
		"player_id": m["player_id"],
		"display_name": m["display_name"],
		"char_name": m["char_name"],
		"is_bot": m["is_bot"],
		"hp": m["hp"], "max_hp": m["max_hp"],
		"ce": m["ce"], "max_ce": m["max_ce"],
		"artifact_slot": m.get("artifact_slot", -1),
		"active_artifact": LootData.get_artifact_name_for_slot(int(m.get("artifact_slot", 0)))
			if m.get("artifact_slot", -1) >= 0 else "",
		"skills": skills_out,
	}
