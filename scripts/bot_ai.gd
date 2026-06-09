class_name BotAI
extends RefCounted

const BOT_NAMES: Array[String] = [
	"Бот-Кэнсэй", "Бот-Мэгуми", "Бот-Нобара", "Бот-Тодзи",
	"Бот-Годжо", "Бот-Сукуна", "Бот-Панда", "Тренировочный Дух",
]


static func random_name() -> String:
	return BOT_NAMES[randi() % BOT_NAMES.size()]


static func decide(battle: BattleEngine, bot_idx: int) -> Dictionary:
	var bot: Dictionary = battle.fighters[bot_idx]
	var opp: Dictionary = battle.opponent_of(bot_idx)

	if bot["stunned"] > 0:
		return {}

	var hp_ratio: float = float(bot["hp"]) / float(bot["max_hp"])
	var opp_ratio: float = float(opp["hp"]) / float(opp["max_hp"])

	if hp_ratio < 0.25:
		return {"action": "defend"}

	var usable: Array = []
	for s in bot["skills"]:
		if bot["ce"] >= s["ce_cost"]:
			usable.append(s)

	if usable.size() > 0:
		usable.sort_custom(func(a, b): return a["damage"] > b["damage"])
		if opp_ratio < 0.3:
			return {"action": "skill", "skill_id": usable[0]["id"]}
		for s in usable:
			if s.get("effect", "") == "heal_self" and hp_ratio < 0.4:
				return {"action": "skill", "skill_id": s["id"]}
		for s in usable:
			if s.get("effect", "") in ["stun", "sleep"] and randf() < 0.4:
				return {"action": "skill", "skill_id": s["id"]}
		if randf() < 0.55:
			return {"action": "skill", "skill_id": usable[0]["id"]}

	if hp_ratio < 0.35 and randf() < 0.35:
		return {"action": "defend"}

	return {"action": "attack"}


static func decide_raid(raid_engine: RaidEngine, member_idx: int) -> Dictionary:
	var member: Dictionary = raid_engine.party[member_idx]
	if member["stunned"] > 0:
		return {}
	var hp_ratio: float = float(member["hp"]) / float(member["max_hp"])
	var boss_ratio: float = float(raid_engine.boss["hp"]) / float(raid_engine.boss["max_hp"])
	if hp_ratio < 0.45:
		return {"action": "defend"}
	if hp_ratio < 0.65 and randf() < 0.35:
		return {"action": "defend"}
	var usable: Array = []
	for s in member["skills"]:
		if member["ce"] >= s["ce_cost"] and s.get("damage", 0) > 0:
			usable.append(s)
	if usable.size() > 0:
		usable.sort_custom(func(a, b): return a["damage"] > b["damage"])
		if boss_ratio < 0.25 or randf() < 0.6:
			return {"action": "skill", "skill_id": usable[0]["id"]}
	return {"action": "attack"}
