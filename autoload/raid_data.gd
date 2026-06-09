extends Node

const PARTY_SIZE := 3
const RAID_PORT := 7778
const FILL_BOTS_SEC := 6.0

const BOSSES: Dictionary = {
	"mahito_raid": {
		"id": "mahito_raid",
		"name": "Махито [Рейд]",
		"title": "Проклятие Душ",
		"hp": 420,
		"atk": 11,
		"def": 5,
		"reward": 8000,
		"consolation": 1500,
		"tier": 1,
		"desc": "Искажение душ. Вводный рейд-босс.",
		"skills": [
			{"id": "touch", "name": "Прикосновение", "damage": 16, "aoe": false},
			{"id": "soul_blast", "name": "Взрыв Души", "damage": 11, "aoe": true},
			{"id": "idle_strike", "name": "Праздный Удар", "damage": 24, "aoe": false},
		],
	},
	"jogo_raid": {
		"id": "jogo_raid",
		"name": "Дзёго [Рейд]",
		"title": "Проклятие Огня",
		"hp": 650,
		"atk": 14,
		"def": 7,
		"reward": 14000,
		"consolation": 2500,
		"tier": 2,
		"desc": "Вулканическая ярость. AOE-атаки.",
		"skills": [
			{"id": "ember", "name": "Угольная Арахнида", "damage": 20, "aoe": false},
			{"id": "magma_wave", "name": "Волна Магмы", "damage": 14, "aoe": true},
			{"id": "meteor", "name": "Метеор", "damage": 34, "aoe": false},
		],
	},
	"hanami_raid": {
		"id": "hanami_raid",
		"name": "Ханами [Рейд]",
		"title": "Проклятие Природы",
		"hp": 750,
		"atk": 13,
		"def": 9,
		"reward": 15000,
		"consolation": 2800,
		"tier": 2,
		"desc": "Растительный домен. Высокая защита.",
		"skills": [
			{"id": "roots", "name": "Корни", "damage": 18, "aoe": false},
			{"id": "spore_cloud", "name": "Облако Спор", "damage": 13, "aoe": true},
			{"id": "bloom", "name": "Цветение Смерти", "damage": 30, "aoe": false},
		],
	},
	"cursed_womb": {
		"id": "cursed_womb",
		"name": "Эмбрио Проклятия",
		"title": "Трёхпальцевый Дух",
		"hp": 1050,
		"atk": 16,
		"def": 8,
		"reward": 22000,
		"consolation": 4000,
		"tier": 3,
		"desc": "Эмбрион с тремя пальцами. Мощные удары.",
		"skills": [
			{"id": "womb_slash", "name": "Разрез Эмбриона", "damage": 24, "aoe": false},
			{"id": "cursed_scream", "name": "Крик Проклятия", "damage": 16, "aoe": true},
			{"id": "evolve", "name": "Эволюция", "damage": 38, "aoe": false},
		],
	},
	"kenjaku_raid": {
		"id": "kenjaku_raid",
		"name": "Кэндзяку [Рейд]",
		"title": "Древний Мозг",
		"hp": 1800,
		"atk": 18,
		"def": 10,
		"reward": 40000,
		"consolation": 7000,
		"tier": 4,
		"desc": "Манипулятор. Фаза 2 усиливает атаки.",
		"skills": [
			{"id": "gravity_well", "name": "Гравитация", "damage": 26, "aoe": false},
			{"id": "domain_pulse", "name": "Импульс Домена", "damage": 18, "aoe": true},
			{"id": "brain_storm", "name": "Шторм Мозга", "damage": 44, "aoe": false},
		],
	},
	"sukuna_raid": {
		"id": "sukuna_raid",
		"name": "Рёмэн Сукуна [Рейд]",
		"title": "Король Проклятий",
		"hp": 2700,
		"atk": 20,
		"def": 12,
		"reward": 65000,
		"consolation": 12000,
		"tier": 5,
		"desc": "Финальный рейд. Огромная награда.",
		"skills": [
			{"id": "dismantle_raid", "name": "Расщепление", "damage": 30, "aoe": false},
			{"id": "shrine_slash", "name": "Святилище", "damage": 22, "aoe": true},
			{"id": "flame_arrow_raid", "name": "Огненная Стрела", "damage": 52, "aoe": false},
		],
	},
}


func get_boss(id: String) -> Dictionary:
	return BOSSES.get(id, {})


func get_all_boss_ids() -> Array:
	var ids: Array = BOSSES.keys()
	ids.sort_custom(func(a, b): return BOSSES[a]["tier"] < BOSSES[b]["tier"])
	return ids


func calc_raid_reward(boss_id: String, won: bool, party_size: int = 3) -> int:
	var b: Dictionary = get_boss(boss_id)
	if b.is_empty():
		return 0
	var base: int = b["reward"] if won else int(b["consolation"])
	var bonus: float = 1.0 + float(party_size - 1) * 0.08
	return int(base * bonus)
