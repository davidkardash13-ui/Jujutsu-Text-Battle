class_name StatusEffects
extends RefCounted

const BURN_DMG_PCT := 0.05
const POISON_DMG_PCT := 0.03
const CURSE_CE_DRAIN := 8


static func empty_fields() -> Dictionary:
	return {"burning": 0, "poisoned": 0, "cursed": 0}


static func apply_from_skill(target: Dictionary, skill: Dictionary) -> Dictionary:
	var effect: String = skill.get("effect", "")
	var dur: int = maxi(1, int(skill.get("effect_value", 2)))
	var out := {"message": "", "fx": "", "applied": false}
	match effect:
		"burn":
			target["burning"] = maxi(int(target.get("burning", 0)), dur)
			out["message"] = " %s объят пламенем!" % target.get("char_name", "Цель")
			out["fx"] = "burn"
			out["applied"] = true
		"poison":
			target["poisoned"] = maxi(int(target.get("poisoned", 0)), dur)
			out["message"] = " %s отравлен проклятой энергией!" % target.get("char_name", "Цель")
			out["fx"] = "poison"
			out["applied"] = true
		"curse":
			target["cursed"] = maxi(int(target.get("cursed", 0)), dur)
			out["message"] = " %s проклят!" % target.get("char_name", "Цель")
			out["fx"] = "curse"
			out["applied"] = true
		"slow":
			target["slowed"] = maxi(int(target.get("slowed", 0)), dur)
			out["message"] = " время %s замедлено!" % target.get("char_name", "цели")
			out["fx"] = "slow"
			out["applied"] = true
	return out


static func damage_multiplier(defender: Dictionary) -> float:
	var mult: float = 1.0
	if int(defender.get("burning", 0)) > 0:
		mult *= 1.15
	if int(defender.get("poisoned", 0)) > 0:
		mult *= 1.08
	if int(defender.get("cursed", 0)) > 0:
		mult *= 1.12
	if int(defender.get("slowed", 0)) > 0:
		mult *= 1.2
	if int(defender.get("def_debuff", 0)) > 0:
		mult *= 1.3
	return mult


static func tick_dots(fighter: Dictionary) -> Array:
	var logs: Array = []
	if int(fighter.get("burning", 0)) > 0:
		var bdmg: int = maxi(1, int(float(fighter["max_hp"]) * BURN_DMG_PCT))
		fighter["hp"] = maxi(0, fighter["hp"] - bdmg)
		logs.append({
			"message": "🔥 %s горит! -%d HP" % [fighter.get("char_name", ""), bdmg],
			"type": "burn", "fx": "burn", "damage": bdmg,
		})
	if int(fighter.get("poisoned", 0)) > 0:
		var pdmg: int = maxi(1, int(float(fighter["max_hp"]) * POISON_DMG_PCT))
		fighter["hp"] = maxi(0, fighter["hp"] - pdmg)
		logs.append({
			"message": "☠ %s отравлен! -%d HP" % [fighter.get("char_name", ""), pdmg],
			"type": "poison", "fx": "poison", "damage": pdmg,
		})
	if int(fighter.get("cursed", 0)) > 0:
		fighter["ce"] = maxi(0, fighter["ce"] - CURSE_CE_DRAIN)
		logs.append({
			"message": "💀 Проклятие высасывает CE у %s! -%d CE" % [
				fighter.get("char_name", ""), CURSE_CE_DRAIN],
			"type": "curse", "fx": "curse", "damage": 0,
		})
	return logs


static func decrement(fighter: Dictionary) -> void:
	if int(fighter.get("burning", 0)) > 0:
		fighter["burning"] -= 1
	if int(fighter.get("poisoned", 0)) > 0:
		fighter["poisoned"] -= 1
	if int(fighter.get("cursed", 0)) > 0:
		fighter["cursed"] -= 1
	if int(fighter.get("stunned", 0)) > 0:
		fighter["stunned"] -= 1
	if int(fighter.get("slowed", 0)) > 0:
		fighter["slowed"] -= 1
	if int(fighter.get("def_debuff", 0)) > 0:
		fighter["def_debuff"] -= 1
