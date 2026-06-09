extends Node

signal language_changed

const UI: Dictionary = {
	"ru": {
		"app_title": "呪術廻戦 — Текстовый Бой",
		"name_label": "Имя:",
		"name_placeholder": "Введите имя...",
		"menu_title": "Главное меню",
		"menu_battle": "⚔  Быстрый бой",
		"menu_roster": "👤  Персонажи и навыки",
		"menu_shop": "🛒  Магазин персонажей",
		"menu_loot": "🎒  Лут, крафт и скупщик",
		"menu_online": "🌐  Онлайн PvP",
		"menu_event": "⚖  Временный ивент",
		"menu_raid": "👹  Рейды на боссов",
		"menu_settings": "⚙  Настройки",
		"menu_hint": "Побеждайте — йены и лут. Магазин, крафт артефактов, промокод GUGUGAGA для Тукуны.",
		"menu_reset": "↺  Сбросить прогресс",
		"reset_title": "Сброс прогресса",
		"reset_ok": "Сбросить",
		"reset_cancel": "Отмена",
		"reset_text": "Удалить весь прогресс? Йены, персонажи, победы и ивент будут сброшены. Имя игрока сохранится.",
		"back": "←  Назад",
		"settings_title": "Настройки",
		"settings_graphics": "Графика",
		"settings_language": "Язык",
		"settings_sound": "Звук",
		"settings_master": "Общая громкость",
		"settings_sfx": "Эффекты",
		"settings_music": "Музыка",
		"settings_test_sound": "🔊  Проверить звук",
		"gfx_medium": "Средняя",
		"gfx_high": "Высокая",
		"lang_ru": "Русский",
		"lang_en": "English",
		"lang_ja": "日本語",
		"loot_title": "Лут · Крафт · Скупщик",
		"loot_inv": "Инвентарь",
		"loot_craft": "Крафт",
		"loot_vendor": "Скупщик",
		"loot_art": "Артефакты",
		"loot_combo": "Комбинации",
		"roster_title": "Персонажи",
		"shop_title": "Магазин",
		"shop_promo_ph": "Промокод...",
		"shop_promo_btn": "Активировать",
		"shop_buy": "Купить",
		"shop_upgrade": "Улучшить",
		"online_title": "Онлайн PvP",
		"raid_title": "Рейды на боссов",
		"event_title": "Ивент",
		"attack": "👊  Атака",
		"defend": "🛡  Защита",
		"swap_artifact": "🔄  Артефакт",
		"battle_back": "←  Сдаться",
		"result_back": "В меню",
		"your_turn": "ВАШ ХОД",
		"opp_turn": "ход противника",
		"turn_n": "Ход %d",
		"raid_turn": "Рейд — ход %d",
		"allies": "Союзники:",
		"vs": "VS",
		"boss": "BOSS",
	},
	"en": {
		"app_title": "Jujutsu Kaisen — Text Fight",
		"name_label": "Name:",
		"name_placeholder": "Enter name...",
		"menu_title": "Main Menu",
		"menu_battle": "⚔  Quick Battle",
		"menu_roster": "👤  Characters & Skills",
		"menu_shop": "🛒  Character Shop",
		"menu_loot": "🎒  Loot, Craft & Vendor",
		"menu_online": "🌐  Online PvP",
		"menu_event": "⚖  Limited Event",
		"menu_raid": "👹  Boss Raids",
		"menu_settings": "⚙  Settings",
		"menu_hint": "Win battles for yen and loot. Craft artifacts. Promo GUGUGAGA unlocks Tsukuna.",
		"menu_reset": "↺  Reset Progress",
		"reset_title": "Reset Progress",
		"reset_ok": "Reset",
		"reset_cancel": "Cancel",
		"reset_text": "Delete all progress? Yen, characters, wins and events will be reset. Player name is kept.",
		"back": "←  Back",
		"settings_title": "Settings",
		"settings_graphics": "Graphics",
		"settings_language": "Language",
		"settings_sound": "Sound",
		"settings_master": "Master Volume",
		"settings_sfx": "SFX",
		"settings_music": "Music",
		"settings_test_sound": "🔊  Test Sound",
		"gfx_medium": "Medium",
		"gfx_high": "High",
		"lang_ru": "Русский",
		"lang_en": "English",
		"lang_ja": "日本語",
		"loot_title": "Loot · Craft · Vendor",
		"loot_inv": "Inventory",
		"loot_craft": "Craft",
		"loot_vendor": "Vendor",
		"loot_art": "Artifacts",
		"loot_combo": "Combos",
		"roster_title": "Roster",
		"shop_title": "Shop",
		"shop_promo_ph": "Promo code...",
		"shop_promo_btn": "Redeem",
		"shop_buy": "Buy",
		"shop_upgrade": "Upgrade",
		"online_title": "Online PvP",
		"raid_title": "Boss Raids",
		"event_title": "Event",
		"attack": "👊  Attack",
		"defend": "🛡  Defend",
		"swap_artifact": "🔄  Artifact",
		"battle_back": "←  Surrender",
		"result_back": "Main Menu",
		"your_turn": "YOUR TURN",
		"opp_turn": "opponent's turn",
		"turn_n": "Turn %d",
		"raid_turn": "Raid — turn %d",
		"allies": "Allies:",
		"vs": "VS",
		"boss": "BOSS",
	},
	"ja": {
		"app_title": "呪術廻戦 — テキストバトル",
		"name_label": "名前:",
		"name_placeholder": "名前を入力...",
		"menu_title": "メインメニュー",
		"menu_battle": "⚔  クイックバトル",
		"menu_roster": "👤  キャラとスキル",
		"menu_shop": "🛒  キャラショップ",
		"menu_loot": "🎒  ルート・クラフト",
		"menu_online": "🌐  オンライン対戦",
		"menu_event": "⚖  期間イベント",
		"menu_raid": "👹  ボスレイド",
		"menu_settings": "⚙  設定",
		"menu_hint": "勝利で円とルート。アーティファクトクラフト。GUGUGAGAでツクナ解放。",
		"menu_reset": "↺  進行リセット",
		"reset_title": "進行リセット",
		"reset_ok": "リセット",
		"reset_cancel": "キャンセル",
		"reset_text": "全進行を削除しますか？円・キャラ・勝利数・イベントがリセットされます。名前は保持されます。",
		"back": "←  戻る",
		"settings_title": "設定",
		"settings_graphics": "グラフィック",
		"settings_language": "言語",
		"settings_sound": "サウンド",
		"settings_master": "マスター音量",
		"settings_sfx": "効果音",
		"settings_music": "音楽",
		"settings_test_sound": "🔊  テスト再生",
		"gfx_medium": "中",
		"gfx_high": "高",
		"lang_ru": "Русский",
		"lang_en": "English",
		"lang_ja": "日本語",
		"loot_title": "ルート · クラフト · 売買",
		"loot_inv": "インベントリ",
		"loot_craft": "クラフト",
		"loot_vendor": "売買",
		"loot_art": "アーティファクト",
		"loot_combo": "コンボ",
		"roster_title": "キャラクター",
		"shop_title": "ショップ",
		"shop_promo_ph": "プロモコード...",
		"shop_promo_btn": "適用",
		"shop_buy": "購入",
		"shop_upgrade": "強化",
		"online_title": "オンライン対戦",
		"raid_title": "ボスレイド",
		"event_title": "イベント",
		"attack": "👊  攻撃",
		"defend": "🛡  防御",
		"swap_artifact": "🔄  アーティファクト",
		"battle_back": "←  降伏",
		"result_back": "メニューへ",
		"your_turn": "あなたのターン",
		"opp_turn": "相手のターン",
		"turn_n": "ターン %d",
		"raid_turn": "レイド — ターン %d",
		"allies": "味方:",
		"vs": "VS",
		"boss": "BOSS",
	},
}


var _prev_lang: String = ""


func _ready() -> void:
	_prev_lang = SettingsManager.language
	SettingsManager.settings_changed.connect(_on_settings_changed)


func _on_settings_changed() -> void:
	if SettingsManager.language == _prev_lang:
		return
	_prev_lang = SettingsManager.language
	language_changed.emit()


func get_lang() -> String:
	return SettingsManager.language


func get_text(key: String) -> String:
	var lang: String = get_lang()
	var table: Dictionary = UI.get(lang, UI["ru"])
	return str(table.get(key, UI["ru"].get(key, key)))


func char_name(char_id: String) -> String:
	var c: Dictionary = GameData.get_character(char_id)
	if c.is_empty():
		return char_id
	var lang: String = get_lang()
	if lang == "ru":
		return c["name"]
	var names: Dictionary = _CHAR_NAMES.get(char_id, {})
	return str(names.get(lang, c["name"]))


const _CHAR_NAMES: Dictionary = {
	"itadori": {"en": "Yuji Itadori", "ja": "虎杖悠仁"},
	"nobara": {"en": "Nobara Kugisaki", "ja": "釘崎野薔薇"},
	"megumi": {"en": "Megumi Fushiguro", "ja": "伏黒恵"},
	"gojo": {"en": "Satoru Gojo", "ja": "五条悟"},
	"sukuna": {"en": "Ryomen Sukuna", "ja": "両面宿儺"},
	"jogo": {"en": "Jogo", "ja": "漏瑚"},
	"dagon_weak": {"en": "Dagon: Weak Form", "ja": "陀艮：弱体"},
	"dagon": {"en": "Dagon", "ja": "陀艮"},
	"uro": {"en": "Uro Takako", "ja": "烏鷺亨子"},
	"locust_guy": {"en": "Locust Guy", "ja": "ローカス・ガイ"},
}
