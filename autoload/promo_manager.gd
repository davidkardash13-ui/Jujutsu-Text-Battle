extends Node

signal promo_redeemed(message: String)

const PROMO_CODES: Dictionary = {
	"JJK2026": {"yen": 5000},
	"CURSED": {"yen": 10000},
	"INFINITY": {"yen": 15000},
	"SIXEYES": {"yen": 20000},
	"EVOLVE": {"yen": 25000},
	"ZENIN": {"char": "maki"},
	"GOJOSEI": {"char": "gojo_student"},
	"SHIBUYA": {"yen": 8000, "upgrade_all": 1},
	"GUGUGAGA": {"char": "tsukuna"},
}


func redeem(code: String) -> Dictionary:
	var key := code.strip_edges().to_upper()
	if key.is_empty():
		return {"ok": false, "error": "Введите промокод"}
	if key in SaveData.redeemed_promos:
		return {"ok": false, "error": "Промокод уже использован"}
	if not PROMO_CODES.has(key):
		return {"ok": false, "error": "Неверный промокод"}

	var reward: Dictionary = PROMO_CODES[key]
	var parts: PackedStringArray = []

	if reward.has("yen"):
		SaveData.yen += int(reward["yen"])
		parts.append("¥ %s" % _fmt(int(reward["yen"])))

	if reward.has("char"):
		var char_id: String = reward["char"]
		if SaveData.owns_character(char_id):
			SaveData.yen += 3000
			parts.append("дубликат → ¥ 3 000")
		else:
			SaveData.owned_characters.append(char_id)
			parts.append(GameData.get_character(char_id)["name"])

	if reward.get("upgrade_all", 0) > 0:
		var levels: int = int(reward["upgrade_all"])
		for cid in SaveData.owned_characters:
			var cur: int = int(SaveData.character_upgrades.get(cid, 0))
			SaveData.character_upgrades[cid] = mini(
				GameData.MAX_UPGRADE_LEVEL, cur + levels)
		parts.append("+%d ур. улучшения всем" % levels)

	SaveData.redeemed_promos.append(key)
	SaveData.save_game()
	SaveData.profile_changed.emit()

	var msg := "Промокод активирован: " + ", ".join(parts)
	promo_redeemed.emit(msg)
	return {"ok": true, "message": msg}


func _fmt(n: int) -> String:
	var s := str(n)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = " " + out
		out = s[i] + out
		count += 1
	return out
