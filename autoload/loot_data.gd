extends Node

const ARTIFACT_SLOT_COUNT := 2

const MATERIALS: Dictionary = {
	"cursed_shard": {
		"id": "cursed_shard", "name": "Осколок Проклятия", "rarity": "common",
		"sell": 80, "buy": 200,
	},
	"finger_fragment": {
		"id": "finger_fragment", "name": "Сегмент Пальца Сукуны", "rarity": "uncommon",
		"sell": 220, "buy": 550,
	},
	"curse_core": {
		"id": "curse_core", "name": "Ядро Проклятия", "rarity": "rare",
		"sell": 500, "buy": 1200,
	},
	"domain_shard": {
		"id": "domain_shard", "name": "Осколок Домена", "rarity": "epic",
		"sell": 1100, "buy": 2800,
	},
	"relic_metal": {
		"id": "relic_metal", "name": "Сплав Проклятого Орудия", "rarity": "legendary",
		"sell": 3000, "buy": 7500,
	},
}

const ARTIFACTS: Dictionary = {
	"cursed_blade": {
		"id": "cursed_blade", "name": "Проклятый Инструмент: Слэшер", "rarity": "uncommon",
		"desc": "Оружие мага. +8% ATK.",
		"bonus": {"atk_pct": 0.08},
		"recipe": {"cursed_shard": 8, "finger_fragment": 2},
	},
	"ce_amulet": {
		"id": "ce_amulet", "name": "Обмотка Проклятой Энергии", "rarity": "rare",
		"desc": "Как у Нанами. +10% CE.",
		"bonus": {"ce_pct": 0.10},
		"recipe": {"cursed_shard": 5, "curse_core": 2},
	},
	"shadow_veil": {
		"id": "shadow_veil", "name": "Пелена Теневой Техники", "rarity": "epic",
		"desc": "Защита шикигами. +10% DEF.",
		"bonus": {"def_pct": 0.10},
		"recipe": {"finger_fragment": 4, "domain_shard": 1},
	},
	"prison_realm": {
		"id": "prison_realm", "name": "Тюремное Царство", "rarity": "legendary",
		"desc": "+12% ко всем статам. 15% шанс сковать врага.",
		"bonus": {"all_pct": 0.12},
		"passive": "seal",
		"recipe": {"domain_shard": 5, "relic_metal": 3, "curse_core": 8},
	},
	"punisher_talisman": {
		"id": "punisher_talisman", "name": "Печать Приговора", "rarity": "rare",
		"desc": "Отголосок суда Хигурумы. +10% урон, защита: +5% CE, +10% HP.",
		"bonus": {"dmg_pct": 0.10, "defend_ce_pct": 0.05, "defend_hp_pct": 0.10},
		"recipe": {"finger_fragment": 4, "curse_core": 3},
	},
	"crusher_talisman": {
		"id": "crusher_talisman", "name": "Коготь Расщепления", "rarity": "epic",
		"desc": "Сила «Расщепления». +20% урон, защита: +20% CE, +15% HP.",
		"bonus": {"dmg_pct": 0.20, "defend_ce_pct": 0.20, "defend_hp_pct": 0.15},
		"passive": "burn_chance",
		"recipe": {"curse_core": 5, "domain_shard": 2},
	},
	"pusher_talisman": {
		"id": "pusher_talisman", "name": "Импульс Небесной Грани", "rarity": "epic",
		"desc": "Техника Уро. +30% урон, защита: +5% CE, +5% HP.",
		"bonus": {"dmg_pct": 0.30, "defend_ce_pct": 0.05, "defend_hp_pct": 0.05},
		"recipe": {"domain_shard": 4, "relic_metal": 1},
	},
	"chaos_sphere": {
		"id": "chaos_sphere", "name": "Ядро Проклятого Хаоса", "rarity": "legendary",
		"desc": "Концентрат чистой проклятой силы. +30% урон, защита: +25% CE, +25% HP.",
		"bonus": {"dmg_pct": 0.30, "defend_ce_pct": 0.25, "defend_hp_pct": 0.25},
		"passive": "burn_chance",
		"recipe": {"relic_metal": 4, "domain_shard": 6},
	},
}

# Пары артефактов (порядок слотов не важен) — доп. бонусы
const COMBOS: Dictionary = {
	"punisher_crusher": {
		"name": "Двойной Приговор",
		"pair": ["punisher_talisman", "crusher_talisman"],
		"bonus": {"dmg_pct": 0.08, "defend_ce_pct": 0.05, "defend_hp_pct": 0.05},
		"desc": "Печать Приговора + Коготь Расщепления: суд и казнь.",
	},
	"crusher_pusher": {
		"name": "Расщепление Небес",
		"pair": ["crusher_talisman", "pusher_talisman"],
		"bonus": {"dmg_pct": 0.10, "defend_hp_pct": 0.08},
		"desc": "Коготь Расщепления + Импульс Небесной Грани.",
	},
	"pusher_chaos": {
		"name": "Горизонт Хаоса",
		"pair": ["pusher_talisman", "chaos_sphere"],
		"bonus": {"dmg_pct": 0.12, "defend_ce_pct": 0.10, "defend_hp_pct": 0.10},
		"desc": "Импульс Небесной Грани + Ядро Проклятого Хаоса.",
	},
	"punisher_chaos": {
		"name": "Вердикт Проклятия",
		"pair": ["punisher_talisman", "chaos_sphere"],
		"bonus": {"dmg_pct": 0.08, "defend_ce_pct": 0.15},
		"desc": "Печать Приговора + Ядро Проклятого Хаоса.",
	},
	"crusher_chaos": {
		"name": "Королевское Расщепление",
		"pair": ["crusher_talisman", "chaos_sphere"],
		"bonus": {"dmg_pct": 0.15, "defend_ce_pct": 0.10, "defend_hp_pct": 0.10},
		"desc": "Коготь Расщепления + Ядро Проклятого Хаоса.",
	},
	"punisher_pusher": {
		"name": "Точка Равновесия",
		"pair": ["punisher_talisman", "pusher_talisman"],
		"bonus": {"dmg_pct": 0.06, "defend_ce_pct": 0.08},
		"desc": "Печать Приговора + Импульс Небесной Грани.",
	},
	"prison_chaos": {
		"name": "Тюрьма Хаоса",
		"pair": ["prison_realm", "chaos_sphere"],
		"bonus": {"dmg_pct": 0.10, "seal_bonus": 0.05},
		"desc": "Тюремное Царство + Ядро Проклятого Хаоса: +5% к сковыванию.",
	},
	"prison_crusher": {
		"name": "Сокрушение в Царстве",
		"pair": ["prison_realm", "crusher_talisman"],
		"bonus": {"dmg_pct": 0.12, "defend_hp_pct": 0.08},
		"desc": "Тюремное Царство + Коготь Расщепления.",
	},
	"blade_punisher": {
		"name": "Исполнение Приговора",
		"pair": ["cursed_blade", "punisher_talisman"],
		"bonus": {"dmg_pct": 0.06, "atk_pct": 0.05},
		"desc": "Слэшер + Печать Приговора.",
	},
}

const DROP_BY_RARITY: Dictionary = {
	"common": [
		{"id": "cursed_shard", "chance": 0.55, "min": 1, "max": 2},
		{"id": "finger_fragment", "chance": 0.12, "min": 1, "max": 1},
	],
	"uncommon": [
		{"id": "cursed_shard", "chance": 0.45, "min": 1, "max": 3},
		{"id": "finger_fragment", "chance": 0.35, "min": 1, "max": 2},
	],
	"rare": [
		{"id": "finger_fragment", "chance": 0.40, "min": 1, "max": 2},
		{"id": "curse_core", "chance": 0.30, "min": 1, "max": 1},
	],
	"epic": [
		{"id": "curse_core", "chance": 0.45, "min": 1, "max": 2},
		{"id": "domain_shard", "chance": 0.25, "min": 1, "max": 1},
	],
	"legendary": [
		{"id": "domain_shard", "chance": 0.40, "min": 1, "max": 2},
		{"id": "relic_metal", "chance": 0.18, "min": 1, "max": 1},
	],
	"mythic": [
		{"id": "domain_shard", "chance": 0.35, "min": 1, "max": 2},
		{"id": "relic_metal", "chance": 0.30, "min": 1, "max": 1},
		{"id": "curse_core", "chance": 0.50, "min": 2, "max": 3},
	],
}


func get_material(id: String) -> Dictionary:
	return MATERIALS.get(id, {})


func get_artifact(id: String) -> Dictionary:
	return ARTIFACTS.get(id, {})


func get_equipped_slots() -> Array:
	var out: Array = []
	for i in range(ARTIFACT_SLOT_COUNT):
		out.append(SaveData.get_equipped_slot(i))
	return out


func get_active_combo() -> Dictionary:
	var slots: Array = get_equipped_slots()
	var filled: Array = []
	for s in slots:
		if not str(s).is_empty():
			filled.append(str(s))
	if filled.size() < 2:
		return {}
	for combo_id in COMBOS:
		var combo: Dictionary = COMBOS[combo_id]
		var pair: Array = combo["pair"]
		if pair[0] in filled and pair[1] in filled:
			return combo.duplicate()
	return {}


func _merge_bonus(target: Dictionary, add: Dictionary) -> void:
	for key in add:
		if key == "passive" or key == "seal_bonus":
			target[key] = add[key]
		else:
			target[key] = float(target.get(key, 0.0)) + float(add[key])


func get_fighter_bonuses(fighter: Dictionary) -> Dictionary:
	if fighter.get("char_id", "") != SaveData.selected_character:
		return {}
	var slot: int = int(fighter.get("artifact_slot", 0))
	var aid: String = SaveData.get_equipped_slot(slot)
	if aid.is_empty():
		var merged := _combo_bonus_only()
		return merged
	var art: Dictionary = get_artifact(aid)
	var out: Dictionary = art.get("bonus", {}).duplicate()
	if art.has("passive"):
		out["passive"] = art["passive"]
	var combo: Dictionary = get_active_combo()
	if not combo.is_empty():
		_merge_bonus(out, combo.get("bonus", {}))
		out["combo_name"] = combo.get("name", "")
	return out


func _combo_bonus_only() -> Dictionary:
	var combo: Dictionary = get_active_combo()
	if combo.is_empty():
		return {}
	var out: Dictionary = combo.get("bonus", {}).duplicate()
	out["combo_name"] = combo.get("name", "")
	return out


func get_menu_stat_bonuses() -> Dictionary:
	var out: Dictionary = {}
	for i in range(ARTIFACT_SLOT_COUNT):
		var aid: String = SaveData.get_equipped_slot(i)
		if aid.is_empty():
			continue
		_merge_bonus(out, get_artifact(aid).get("bonus", {}))
	var combo: Dictionary = get_active_combo()
	if not combo.is_empty():
		_merge_bonus(out, combo.get("bonus", {}))
	return out


func roll_battle_loot(opponent_char_id: String, is_raid: bool = false) -> Array:
	var rarity: String = "common"
	var c: Dictionary = GameData.get_character(opponent_char_id)
	if not c.is_empty():
		rarity = c.get("rarity", "common")
	elif is_raid:
		var b: Dictionary = RaidData.get_boss(opponent_char_id)
		if b.is_empty():
			return []
		match int(b.get("tier", 1)):
			1: rarity = "rare"
			2: rarity = "epic"
			3: rarity = "epic"
			4: rarity = "legendary"
			_: rarity = "mythic"
	else:
		return []
	var table: Array = DROP_BY_RARITY.get(rarity, DROP_BY_RARITY["common"])
	var drops: Array = []
	for entry in table:
		var chance: float = float(entry["chance"])
		if is_raid:
			chance *= 1.35
		if randf() > chance:
			continue
		var amount: int = randi_range(int(entry["min"]), int(entry["max"]))
		if is_raid:
			amount += 1
		drops.append({"id": entry["id"], "amount": amount})
	return drops


func add_drops_to_inventory(drops: Array) -> void:
	for d in drops:
		var mid: String = d.get("id", "")
		var amt: int = int(d.get("amount", 0))
		if mid.is_empty() or amt <= 0:
			continue
		SaveData.inventory[mid] = int(SaveData.inventory.get(mid, 0)) + amt


func get_inventory_count(mat_id: String) -> int:
	return int(SaveData.inventory.get(mat_id, 0))


func can_craft(artifact_id: String) -> bool:
	if SaveData.owns_artifact(artifact_id):
		return false
	var art: Dictionary = get_artifact(artifact_id)
	if art.is_empty():
		return false
	for mid in art.get("recipe", {}):
		if get_inventory_count(mid) < int(art["recipe"][mid]):
			return false
	return true


func craft_artifact(artifact_id: String) -> Dictionary:
	if not can_craft(artifact_id):
		return {"ok": false, "error": "Недостаточно материалов"}
	var art: Dictionary = get_artifact(artifact_id)
	for mid in art.get("recipe", {}):
		var need: int = int(art["recipe"][mid])
		SaveData.inventory[mid] = get_inventory_count(mid) - need
		if SaveData.inventory[mid] <= 0:
			SaveData.inventory.erase(mid)
	SaveData.artifacts_owned.append(artifact_id)
	SaveData.save_game()
	return {"ok": true, "name": art["name"]}


func sell_material(mat_id: String, amount: int = 1) -> Dictionary:
	var have: int = get_inventory_count(mat_id)
	if have < amount:
		return {"ok": false, "error": "Недостаточно материала"}
	var mat: Dictionary = get_material(mat_id)
	var total: int = int(mat.get("sell", 50)) * amount
	SaveData.inventory[mat_id] = have - amount
	if SaveData.inventory[mat_id] <= 0:
		SaveData.inventory.erase(mat_id)
	SaveData.yen += total
	SaveData.save_game()
	return {"ok": true, "yen": total}


func buy_material(mat_id: String, amount: int = 1) -> Dictionary:
	var mat: Dictionary = get_material(mat_id)
	if mat.is_empty():
		return {"ok": false, "error": "Материал не найден"}
	var cost: int = int(mat.get("buy", 100)) * amount
	if SaveData.yen < cost:
		return {"ok": false, "error": "Недостаточно йен"}
	SaveData.yen -= cost
	SaveData.inventory[mat_id] = get_inventory_count(mat_id) + amount
	SaveData.save_game()
	return {"ok": true, "cost": cost}


func equip_artifact_to_slot(artifact_id: String, slot_idx: int) -> Dictionary:
	if not SaveData.owns_artifact(artifact_id):
		return {"ok": false, "error": "Артефакт не создан"}
	if slot_idx < 0 or slot_idx >= ARTIFACT_SLOT_COUNT:
		return {"ok": false, "error": "Неверный слот"}
	for i in range(ARTIFACT_SLOT_COUNT):
		if i != slot_idx and SaveData.get_equipped_slot(i) == artifact_id:
			SaveData.set_equipped_slot(i, "")
	SaveData.set_equipped_slot(slot_idx, artifact_id)
	SaveData.save_game()
	return {"ok": true, "name": get_artifact(artifact_id)["name"], "slot": slot_idx + 1}


func unequip_slot(slot_idx: int) -> void:
	if slot_idx >= 0 and slot_idx < ARTIFACT_SLOT_COUNT:
		SaveData.set_equipped_slot(slot_idx, "")
		SaveData.save_game()


func apply_stat_bonuses(base_stats: Dictionary) -> Dictionary:
	var b: Dictionary = get_menu_stat_bonuses()
	if b.is_empty():
		return base_stats.duplicate()
	var out: Dictionary = base_stats.duplicate()
	var all_pct: float = float(b.get("all_pct", 0.0))
	out["hp"] = int(out["hp"] * (1.0 + float(b.get("hp_pct", 0.0)) + all_pct))
	out["ce"] = int(out["ce"] * (1.0 + float(b.get("ce_pct", 0.0)) + all_pct))
	out["atk"] = int(out["atk"] * (1.0 + float(b.get("atk_pct", 0.0)) + all_pct))
	out["def"] = int(out["def"] * (1.0 + float(b.get("def_pct", 0.0)) + all_pct))
	return out


func apply_defend_bonus(fighter: Dictionary, base_ce: int = 15) -> Dictionary:
	var b: Dictionary = get_fighter_bonuses(fighter)
	var ce_gain: int = int(float(base_ce) * (1.0 + float(b.get("defend_ce_pct", 0.0))))
	var hp_gain: int = int(float(fighter["max_hp"]) * float(b.get("defend_hp_pct", 0.0)))
	return {"ce": ce_gain, "hp": hp_gain}


func apply_damage_bonus(fighter: Dictionary, base_dmg: int) -> int:
	var b: Dictionary = get_fighter_bonuses(fighter)
	var mult: float = 1.0 + float(b.get("dmg_pct", 0.0))
	return maxi(1, int(float(base_dmg) * mult))


func get_artifact_name_for_slot(slot_idx: int) -> String:
	var aid: String = SaveData.get_equipped_slot(slot_idx)
	if aid.is_empty():
		return "— пусто —"
	return get_artifact(aid).get("name", aid)


func has_any_equipped_artifact() -> bool:
	for i in range(ARTIFACT_SLOT_COUNT):
		if not SaveData.get_equipped_slot(i).is_empty():
			return true
	return false


func is_artifact_in_slot(artifact_id: String, slot_idx: int) -> bool:
	return SaveData.get_equipped_slot(slot_idx) == artifact_id


func format_bonus_text(bonus: Dictionary) -> String:
	var parts: PackedStringArray = []
	if float(bonus.get("dmg_pct", 0.0)) > 0.0:
		parts.append("+%d%% урон" % int(float(bonus["dmg_pct"]) * 100.0))
	if float(bonus.get("defend_ce_pct", 0.0)) > 0.0:
		parts.append("+%d%% CE за защиту" % int(float(bonus["defend_ce_pct"]) * 100.0))
	if float(bonus.get("defend_hp_pct", 0.0)) > 0.0:
		parts.append("+%d%% HP за защиту" % int(float(bonus["defend_hp_pct"]) * 100.0))
	if float(bonus.get("atk_pct", 0.0)) > 0.0:
		parts.append("+%d%% ATK" % int(float(bonus["atk_pct"]) * 100.0))
	if float(bonus.get("hp_pct", 0.0)) > 0.0:
		parts.append("+%d%% HP" % int(float(bonus["hp_pct"]) * 100.0))
	if float(bonus.get("ce_pct", 0.0)) > 0.0:
		parts.append("+%d%% CE" % int(float(bonus["ce_pct"]) * 100.0))
	if float(bonus.get("def_pct", 0.0)) > 0.0:
		parts.append("+%d%% DEF" % int(float(bonus["def_pct"]) * 100.0))
	if float(bonus.get("all_pct", 0.0)) > 0.0:
		parts.append("+%d%% ко всем статам" % int(float(bonus["all_pct"]) * 100.0))
	if float(bonus.get("seal_bonus", 0.0)) > 0.0:
		parts.append("+%d%% к шансу сковывания" % int(float(bonus["seal_bonus"]) * 100.0))
	return ", ".join(parts)
