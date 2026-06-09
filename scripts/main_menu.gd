extends Control

@onready var yen_label: Label = %YenLabel
@onready var name_edit: LineEdit = %NameEdit
@onready var pages: Control = %Pages
@onready var menu_page: Control = %MenuPage
@onready var roster_page: Control = %RosterPage
@onready var shop_page: Control = %ShopPage
@onready var online_page: Control = %OnlinePage
@onready var battle_page: Control = %BattlePage
@onready var roster_list: ItemList = %RosterList
@onready var roster_info: RichTextLabel = %RosterInfo
@onready var shop_list: ItemList = %ShopList
@onready var shop_info: RichTextLabel = %ShopInfo
@onready var buy_btn: Button = %BuyBtn
@onready var upgrade_btn: Button = %UpgradeBtn
@onready var promo_edit: LineEdit = %PromoEdit
@onready var battle_log: RichTextLabel = %BattleLog
@onready var my_hp: ProgressBar = %MyHP
@onready var my_ce: ProgressBar = %MyCE
@onready var opp_hp: ProgressBar = %OppHP
@onready var my_name_lbl: Label = %MyNameLabel
@onready var opp_name_lbl: Label = %OppNameLabel
@onready var turn_label: RichTextLabel = %TurnLabel
@onready var action_box: HBoxContainer = %ActionBox
@onready var skill_box: VBoxContainer = %SkillBox
@onready var attack_btn: Button = %AttackBtn
@onready var defend_btn: Button = %DefendBtn
@onready var swap_artifact_btn: Button = %SwapArtifactBtn
@onready var online_status: Label = %OnlineStatus
@onready var ip_edit: LineEdit = %IpEdit
@onready var result_panel: PanelContainer = %ResultPanel
@onready var result_label: RichTextLabel = %ResultLabel
@onready var title_label: Label = %TitleLabel
@onready var vs_label: Label = %VSLabel
@onready var battle_panel: PanelContainer = %BattlePanel
@onready var fighters_panel: PanelContainer = %FightersPanel
@onready var log_panel: PanelContainer = %LogPanel
@onready var content_panel: PanelContainer = %ContentPanel
@onready var my_hp_text: Label = %MyHPText
@onready var my_ce_text: Label = %MyCEText
@onready var opp_hp_text: Label = %OppHPText
@onready var roster_variant_box: HBoxContainer = %RosterVariantBox
@onready var event_page: Control = %EventPage
@onready var event_info: RichTextLabel = %EventInfo
@onready var event_claim_btn: Button = %EventClaimBtn
@onready var event_banner: Label = %EventBanner
@onready var raid_page: Control = %RaidPage
@onready var raid_boss_list: ItemList = %RaidBossList
@onready var raid_info: RichTextLabel = %RaidInfo
@onready var raid_status: Label = %RaidStatus
@onready var raid_ip_edit: LineEdit = %RaidIpEdit
@onready var allies_label: Label = %AlliesLabel
@onready var reset_confirm: ConfirmationDialog = %ResetConfirm
@onready var loot_page: Control = %LootPage
@onready var loot_list: ItemList = %LootList
@onready var loot_info: RichTextLabel = %LootInfo
@onready var loot_action_btn: Button = %LootActionBtn
@onready var loot_buy_btn: Button = %LootBuyBtn
@onready var settings_page: Control = %SettingsPage
@onready var gfx_option: OptionButton = %GfxOption
@onready var lang_option: OptionButton = %LangOption
@onready var master_slider: HSlider = %MasterSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var master_value_lbl: Label = %MasterValue
@onready var sfx_value_lbl: Label = %SfxValue
@onready var music_value_lbl: Label = %MusicValue

var _shop_selected: String = ""
var _settings_syncing: bool = false
var _loot_mode: String = "inventory"
var _loot_selected: String = ""
var _last_log_size: int = 0
var _raid_boss_id: String = ""
var _in_raid_mode: bool = false
var _roster_group: String = ""
var _roster_char_id: String = ""
var _prev_my_hp: float = -1.0
var _prev_opp_hp: float = -1.0
var _current_page: Control = null
var _toast_timer: float = 0.0
var _toast_restore: String = ""


func _ready() -> void:
	_setup_visuals()
	_refresh_header()
	SaveData.profile_changed.connect(func(): _refresh_header(); _refresh_event_ui())
	NetworkManager.battle_started.connect(_on_battle_started)
	NetworkManager.battle_updated.connect(_on_battle_updated)
	NetworkManager.battle_ended.connect(_on_battle_ended)
	NetworkManager.queue_status_changed.connect(_on_queue_status)
	NetworkManager.online_error.connect(_show_toast)
	name_edit.text = SaveData.player_name
	name_edit.text_submitted.connect(_on_name_changed)
	attack_btn.pressed.connect(_on_attack_pressed)
	defend_btn.pressed.connect(_on_defend_pressed)
	swap_artifact_btn.pressed.connect(_on_swap_artifact_pressed)
	EventManager.event_updated.connect(_refresh_event_ui)
	RaidManager.raid_started.connect(_on_raid_started)
	RaidManager.raid_updated.connect(_on_raid_updated)
	RaidManager.raid_ended.connect(_on_raid_ended)
	RaidManager.raid_lobby_changed.connect(_on_raid_lobby_status)
	RaidManager.raid_error.connect(_show_toast)
	_populate_raid_bosses()
	_show_page(menu_page)
	_populate_roster()
	_populate_shop()
	_refresh_event_ui()
	_pulse_vs()
	_setup_settings_ui()
	LocaleManager.language_changed.connect(_apply_locale)
	call_deferred("_apply_locale")


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_restore != "":
			turn_label.text = _toast_restore


func _setup_visuals() -> void:
	UITheme.apply(self)
	title_label.label_settings = UITheme.make_title_settings(30)
	yen_label.label_settings = UITheme.make_gold_settings(24)
	%MenuTitle.label_settings = UITheme.make_title_settings(18)
	%MenuTitle.add_theme_color_override("font_color", UITheme.C_TEXT_DIM)
	vs_label.label_settings = UITheme.make_title_settings(42)
	vs_label.add_theme_color_override("font_color", UITheme.C_DANGER)

	UITheme.setup_progress_hp(my_hp)
	UITheme.setup_progress_ce(my_ce)
	UITheme.setup_progress_hp(opp_hp)

	var accent_map: Dictionary = {
		%BattleBtn: "danger",
		%ShopBtn: "gold",
		%BuyBtn: "gold",
		attack_btn: "danger",
	}
	for child in _gather_all_buttons():
		var accent: String = accent_map.get(child, "default")
		UITheme.setup_button(child, accent)


func _gather_all_buttons() -> Array[Button]:
	var list: Array[Button] = []
	_walk_buttons(self, list)
	return list


func _walk_buttons(node: Node, list: Array[Button]) -> void:
	if node is Button:
		list.append(node)
	for child in node.get_children():
		_walk_buttons(child, list)


func _pulse_vs() -> void:
	var tw := vs_label.create_tween().set_loops()
	tw.tween_property(vs_label, "modulate", Color(1.4, 0.5, 0.5, 1.0), 0.8)
	tw.tween_property(vs_label, "modulate", Color.WHITE, 0.8)


func _refresh_header() -> void:
	yen_label.text = "¥ %s" % _fmt(SaveData.yen)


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


func _on_name_changed(new_name: String) -> void:
	if new_name.strip_edges().length() > 0:
		SaveData.player_name = new_name.strip_edges()
		SaveData.save_game()


func _show_page(page: Control) -> void:
	if _current_page and _current_page != page:
		var tw_out := _current_page.create_tween()
		tw_out.tween_property(_current_page, "modulate:a", 0.0, 0.12)
	for child in pages.get_children():
		child.visible = child == page
		if child == page:
			child.modulate.a = 0.0
			var tw_in := child.create_tween()
			tw_in.tween_property(child, "modulate:a", 1.0, 0.25)
	_current_page = page


func _on_menu_battle_pressed() -> void:
	NetworkManager.start_quick_battle()


func _on_menu_roster_pressed() -> void:
	_show_page(roster_page)
	_populate_roster()


func _on_menu_shop_pressed() -> void:
	_show_page(shop_page)
	_populate_shop()


func _on_menu_loot_pressed() -> void:
	_show_page(loot_page)
	_on_loot_tab_inv()


func _on_menu_online_pressed() -> void:
	_show_page(online_page)


func _on_menu_event_pressed() -> void:
	_show_page(event_page)
	_refresh_event_ui()


func _on_menu_raid_pressed() -> void:
	_show_page(raid_page)
	_populate_raid_bosses()


func _on_menu_settings_pressed() -> void:
	_show_page(settings_page)
	_sync_settings_ui()


func _setup_settings_ui() -> void:
	_sync_settings_ui()


func _sync_settings_ui() -> void:
	_settings_syncing = true
	gfx_option.clear()
	gfx_option.add_item(LocaleManager.get_text("gfx_medium"))
	gfx_option.add_item(LocaleManager.get_text("gfx_high"))
	gfx_option.selected = 0 if SettingsManager.graphics_quality == SettingsManager.GRAPHICS_MEDIUM else 1
	lang_option.clear()
	lang_option.add_item(LocaleManager.get_text("lang_ru"))
	lang_option.add_item(LocaleManager.get_text("lang_en"))
	lang_option.add_item(LocaleManager.get_text("lang_ja"))
	match SettingsManager.language:
		SettingsManager.LANG_EN:
			lang_option.selected = 1
		SettingsManager.LANG_JA:
			lang_option.selected = 2
		_:
			lang_option.selected = 0
	master_slider.value = SettingsManager.master_volume * 100.0
	sfx_slider.value = SettingsManager.sfx_volume * 100.0
	music_slider.value = SettingsManager.music_volume * 100.0
	_update_volume_labels()
	_settings_syncing = false


func _update_volume_labels() -> void:
	master_value_lbl.text = "%d%%" % int(master_slider.value)
	sfx_value_lbl.text = "%d%%" % int(sfx_slider.value)
	music_value_lbl.text = "%d%%" % int(music_slider.value)


func _on_gfx_option_selected(index: int) -> void:
	if _settings_syncing:
		return
	SettingsManager.set_graphics(
		SettingsManager.GRAPHICS_MEDIUM if index == 0 else SettingsManager.GRAPHICS_HIGH)
	AudioManager.play_ui_click()


func _on_lang_option_selected(index: int) -> void:
	if _settings_syncing:
		return
	var lang: String = SettingsManager.LANG_RU
	if index == 1:
		lang = SettingsManager.LANG_EN
	elif index == 2:
		lang = SettingsManager.LANG_JA
	SettingsManager.set_language(lang)
	AudioManager.play_ui_click()


func _on_master_volume_changed(value: float) -> void:
	if _settings_syncing:
		return
	SettingsManager.set_master_volume(value / 100.0)
	_update_volume_labels()


func _on_sfx_volume_changed(value: float) -> void:
	if _settings_syncing:
		return
	SettingsManager.set_sfx_volume(value / 100.0)
	_update_volume_labels()


func _on_music_volume_changed(value: float) -> void:
	if _settings_syncing:
		return
	SettingsManager.set_music_volume(value / 100.0)
	_update_volume_labels()


func _on_test_sound_pressed() -> void:
	AudioManager.play_test_sfx()


func _apply_locale() -> void:
	title_label.text = LocaleManager.get_text("app_title")
	%NameLabel.text = LocaleManager.get_text("name_label")
	name_edit.placeholder_text = LocaleManager.get_text("name_placeholder")
	%MenuTitle.text = LocaleManager.get_text("menu_title")
	%BattleBtn.text = LocaleManager.get_text("menu_battle")
	%RosterBtn.text = LocaleManager.get_text("menu_roster")
	%ShopBtn.text = LocaleManager.get_text("menu_shop")
	%LootBtn.text = LocaleManager.get_text("menu_loot")
	%OnlineBtn.text = LocaleManager.get_text("menu_online")
	%EventBtn.text = LocaleManager.get_text("menu_event")
	%RaidBtn.text = LocaleManager.get_text("menu_raid")
	%SettingsBtn.text = LocaleManager.get_text("menu_settings")
	%Hint.text = LocaleManager.get_text("menu_hint")
	%ResetBtn.text = LocaleManager.get_text("menu_reset")
	reset_confirm.title = LocaleManager.get_text("reset_title")
	reset_confirm.ok_button_text = LocaleManager.get_text("reset_ok")
	reset_confirm.cancel_button_text = LocaleManager.get_text("reset_cancel")
	reset_confirm.dialog_text = LocaleManager.get_text("reset_text")
	%SettingsTitle.text = LocaleManager.get_text("settings_title")
	%GfxLabel.text = LocaleManager.get_text("settings_graphics")
	%LangLabel.text = LocaleManager.get_text("settings_language")
	%SoundTitle.text = LocaleManager.get_text("settings_sound")
	%MasterLabel.text = LocaleManager.get_text("settings_master")
	%SfxLabel.text = LocaleManager.get_text("settings_sfx")
	%MusicLabel.text = LocaleManager.get_text("settings_music")
	%TestSoundBtn.text = LocaleManager.get_text("settings_test_sound")
	%SettingsBack.text = LocaleManager.get_text("back")
	%LootTitle.text = LocaleManager.get_text("loot_title")
	%LootInvTab.text = LocaleManager.get_text("loot_inv")
	%LootCraftTab.text = LocaleManager.get_text("loot_craft")
	%LootVendorTab.text = LocaleManager.get_text("loot_vendor")
	%LootArtTab.text = LocaleManager.get_text("loot_art")
	%LootComboTab.text = LocaleManager.get_text("loot_combo")
	%LootBack.text = LocaleManager.get_text("back")
	%RosterBack.text = LocaleManager.get_text("back")
	%ShopBack.text = LocaleManager.get_text("back")
	%OnlineBack.text = LocaleManager.get_text("back")
	%EventBack.text = LocaleManager.get_text("back")
	%RaidBack.text = LocaleManager.get_text("back")
	%RaidTitle.text = LocaleManager.get_text("raid_title")
	promo_edit.placeholder_text = LocaleManager.get_text("shop_promo_ph")
	%PromoBtn.text = LocaleManager.get_text("shop_promo_btn")
	buy_btn.text = LocaleManager.get_text("shop_buy")
	upgrade_btn.text = LocaleManager.get_text("shop_upgrade")
	attack_btn.text = LocaleManager.get_text("attack")
	defend_btn.text = LocaleManager.get_text("defend")
	swap_artifact_btn.text = LocaleManager.get_text("swap_artifact")
	%BattleBack.text = LocaleManager.get_text("battle_back")
	%ResultBack.text = LocaleManager.get_text("result_back")
	if _current_page == settings_page:
		_sync_settings_ui()
	if _current_page == roster_page:
		_populate_roster()
	if _current_page == shop_page:
		_populate_shop()


func _on_reset_pressed() -> void:
	reset_confirm.popup_centered()


func _on_reset_confirmed() -> void:
	NetworkManager.leave_queue()
	NetworkManager.disconnect_online()
	RaidManager.leave_raid_battle()
	RaidManager.disconnect_raid()
	_in_raid_mode = false
	SaveData.reset_progress()
	name_edit.text = SaveData.player_name
	_refresh_header()
	_populate_roster()
	_populate_shop()
	_populate_raid_bosses()
	_refresh_event_ui()
	result_panel.visible = false
	_show_page(menu_page)
	_show_toast("Прогресс сброшен")


func _populate_raid_bosses() -> void:
	raid_boss_list.clear()
	for bid in RaidData.get_all_boss_ids():
		var b: Dictionary = RaidData.get_boss(bid)
		raid_boss_list.add_item("★%d  %s — ¥ %s" % [b["tier"], b["name"], _fmt(b["reward"])])
		raid_boss_list.set_item_metadata(raid_boss_list.item_count - 1, bid)
	if raid_boss_list.item_count > 0:
		raid_boss_list.select(0)
		_on_raid_boss_selected(0)


func _on_raid_boss_selected(index: int) -> void:
	_raid_boss_id = raid_boss_list.get_item_metadata(index)
	var b: Dictionary = RaidData.get_boss(_raid_boss_id)
	raid_info.text = "[b][font_size=20]%s[/font_size][/b]\n[i]%s[/i]\n\n%s\n\n" % [
		b["name"], b["title"], b["desc"]]
	raid_info.text += "[color=#ef4444]HP босса: %d[/color]  ATK: %d  DEF: %d\n" % [b["hp"], b["atk"], b["def"]]
	raid_info.text += "[color=#fbbf24][b]Награда: ¥ %s[/b][/color]\n" % _fmt(b["reward"])
	raid_info.text += "[color=#94a3b8]Утешение: ¥ %s[/color]\n\n" % _fmt(b["consolation"])
	raid_info.text += "[color=#a855f7]Отряд: 3 бойца (вы + 2 союзника)[/color]\n"
	raid_info.text += "[color=#64748b]Пустые слоты заполняют боты. Фаза 2 босса при 50%% HP.[/color]"


func _on_raid_solo_pressed() -> void:
	if _raid_boss_id.is_empty():
		return
	RaidManager.start_solo_raid(_raid_boss_id)


func _on_raid_host_pressed() -> void:
	if _raid_boss_id.is_empty():
		return
	RaidManager.host_raid_lobby(_raid_boss_id)


func _on_raid_join_pressed() -> void:
	if _raid_boss_id.is_empty():
		return
	var ip := raid_ip_edit.text.strip_edges()
	if ip.is_empty():
		ip = "127.0.0.1"
	RaidManager.join_raid_lobby(ip, _raid_boss_id)


func _on_raid_lobby_status(text: String) -> void:
	raid_status.text = text


func _on_raid_started(snap: Dictionary) -> void:
	_in_raid_mode = true
	_last_log_size = 0
	_show_page(battle_page)
	result_panel.visible = false
	vs_label.text = "BOSS"
	_prev_my_hp = -1.0
	_prev_opp_hp = -1.0
	UIEffects.pop_in(fighters_panel)
	_update_raid_ui(snap)


func _on_raid_updated(snap: Dictionary) -> void:
	_update_raid_ui(snap)


func _on_raid_ended(won: bool, yen_earned: int, new_skills: Array, new_forms: Array, loot: Array) -> void:
	_in_raid_mode = false
	vs_label.text = "VS"
	allies_label.visible = false
	result_panel.visible = true
	UIEffects.pop_in(result_panel)
	var txt := ""
	if won:
		txt = "[center][color=#4ade80][font_size=26]🏆 РЕЙД ПРОЙДЕН![/font_size][/color]\n+[color=#fbbf24]¥ %s[/color][/center]" % _fmt(yen_earned)
		UIEffects.flash(battle_page, Color("#22c55e"), 0.35)
	else:
		txt = "[center][color=#f87171][font_size=26]💀 Рейд провален[/font_size][/color]\nУтешение: [color=#fbbf24]¥ %s[/color][/center]" % _fmt(yen_earned)
		UIEffects.flash(battle_page, Color("#ef4444"), 0.35)
	if new_skills.size() > 0:
		txt += "\n\n[color=#a855f7]Новый навык:[/color] "
		for s in new_skills:
			txt += s["name"] + " "
	txt += _format_loot_text(loot)
	_populate_roster()
	result_label.text = txt
	action_box.visible = false
	skill_box.visible = false


func _update_raid_ui(snap: Dictionary) -> void:
	var me: Dictionary = snap["me"]
	var boss: Dictionary = snap["boss"]
	my_name_lbl.text = me["char_name"]
	my_name_lbl.add_theme_color_override("font_color", Color("#93c5fd"))
	opp_name_lbl.text = "%s  [Фаза %d]" % [boss["name"], boss["phase"]]
	opp_name_lbl.add_theme_color_override("font_color", Color("#ef4444"))

	if _prev_my_hp >= 0.0 and me["hp"] < _prev_my_hp:
		UIEffects.shake(fighters_panel, 6.0)
		UIEffects.flash(fighters_panel, Color("#ef4444"), 0.18)
	if _prev_opp_hp >= 0.0 and boss["hp"] < _prev_opp_hp:
		UIEffects.flash(opp_hp, Color("#f97316"), 0.15)

	UIEffects.tween_bar(my_hp, me["hp"])
	UIEffects.tween_bar(my_ce, me["ce"])
	UIEffects.tween_bar(opp_hp, boss["hp"])
	my_hp.max_value = me["max_hp"]
	my_ce.max_value = me["max_ce"]
	opp_hp.max_value = boss["max_hp"]
	_prev_my_hp = me["hp"]
	_prev_opp_hp = boss["hp"]
	my_hp_text.text = "HP %d / %d" % [me["hp"], me["max_hp"]]
	my_ce_text.text = "CE %d / %d" % [me["ce"], me["max_ce"]]
	opp_hp_text.text = "BOSS %d / %d" % [boss["hp"], boss["max_hp"]]

	var allies_txt := "Союзники: "
	for a in snap.get("allies", []):
		allies_txt += "%s (%d HP)  " % [a["char_name"], a["hp"]]
	allies_label.visible = true
	allies_label.text = allies_txt.strip_edges()

	var art_line: String = _artifact_turn_line(me)
	if snap["is_my_turn"]:
		turn_label.text = "[center]%s  [color=#4ade80][b]%s[/b][/color]%s[/center]" % [
			LocaleManager.get_text("raid_turn") % snap["turn"], LocaleManager.get_text("your_turn"), art_line]
	else:
		turn_label.text = "[center]%s  [color=#9d8ec4]%s[/color]%s[/center]" % [
			LocaleManager.get_text("raid_turn") % snap["turn"], snap.get("current_actor", "..."), art_line]

	var log_entries: Array = snap["log"]
	battle_log.text = _format_battle_log(log_entries)
	_play_battle_fx_from_log(log_entries, snap)

	var active: bool = snap["status"] == "active" and snap["is_my_turn"]
	action_box.visible = active
	swap_artifact_btn.visible = active and LootData.has_any_equipped_artifact()
	_clear_skills()
	if active:
		for skill in me["skills"]:
			var btn := Button.new()
			btn.text = "  %s  (%d CE)" % [skill["name"], skill["ce_cost"]]
			btn.disabled = me["ce"] < skill["ce_cost"]
			UITheme.setup_button(btn, "skill")
			var sid: String = skill["id"]
			btn.pressed.connect(func(): RaidManager.raid_action("skill", sid))
			skill_box.add_child(btn)
	skill_box.visible = active and me["skills"].size() > 0


func _artifact_turn_line(me: Dictionary) -> String:
	var art: String = me.get("active_artifact", "")
	if art.is_empty():
		return ""
	return "\n[color=#f59e0b]🔄 %s[/color]" % art


func _on_swap_artifact_pressed() -> void:
	if _in_raid_mode:
		RaidManager.raid_action("swap_artifact")
	else:
		NetworkManager.player_action("swap_artifact")


func _on_attack_pressed() -> void:
	if _in_raid_mode:
		RaidManager.raid_action("attack")
	else:
		NetworkManager.player_action("attack")


func _on_defend_pressed() -> void:
	if _in_raid_mode:
		RaidManager.raid_action("defend")
	else:
		NetworkManager.player_action("defend")


func _on_back_pressed() -> void:
	NetworkManager.leave_queue()
	RaidManager.leave_raid_battle()
	RaidManager.disconnect_raid()
	_in_raid_mode = false
	allies_label.visible = false
	vs_label.text = "VS"
	_show_page(menu_page)


func _populate_roster() -> void:
	roster_list.clear()
	for group_key in GameData.get_roster_entries():
		var active_id: String = SaveData.get_active_form_for_group(group_key)
		var c: Dictionary = GameData.get_character(active_id)
		if c.is_empty():
			if not GameData.get_character(group_key).is_empty():
				active_id = group_key
			else:
				active_id = GameData.get_default_form_for_group(group_key)
			c = GameData.get_character(active_id)
		if c.is_empty():
			continue
		var owned: bool = SaveData.owns_any_in_group(group_key)
		var sel: String = " ★" if GameData.get_win_group(SaveData.selected_character) == group_key else ""
		var lock: String = "" if owned else " 🔒"
		var forms_n: int = GameData.get_variant_forms(group_key).size()
		var form_tag: String = " [%d форм]" % forms_n if forms_n > 1 else ""
		roster_list.add_item("%s%s%s%s — %d побед" % [
			LocaleManager.char_name(active_id), sel, lock, form_tag, SaveData.get_wins(active_id)])
		roster_list.set_item_metadata(roster_list.item_count - 1, group_key)
	if roster_list.item_count > 0:
		roster_list.select(0)
		_on_roster_selected(0)


func _on_roster_selected(index: int) -> void:
	_roster_group = roster_list.get_item_metadata(index)
	var active_id: String = SaveData.get_active_form_for_group(_roster_group)
	_show_roster_detail(active_id)
	_rebuild_variant_buttons()


func _show_roster_detail(char_id: String) -> void:
	_roster_char_id = char_id
	var c: Dictionary = GameData.get_character(char_id)
	if c.is_empty():
		roster_info.text = "[color=#ef4444]Персонаж не найден[/color]"
		upgrade_btn.disabled = true
		return
	var wins: int = SaveData.get_wins(char_id)
	var next: Dictionary = GameData.get_next_skill(char_id, wins)
	var stats: Dictionary = GameData.get_battle_stats(char_id)
	var lvl: int = stats["upgrade_level"]
	var rarity_col: Color = GameData.RARITY_COLORS.get(c["rarity"], Color.WHITE)
	var txt := "[color=#%s][b][font_size=20]%s[/font_size][/b][/color]  [i](%s)[/i]\n%s\n\n" % [
		rarity_col.to_html(false), LocaleManager.char_name(char_id), c["rarity"], c["desc"]]
	if c.get("variant_group", "") != "":
		txt += "[color=#a855f7][i]Группа форм — победы общие[/i][/color]\n"
	txt += _evolution_section_for_group(c.get("variant_group", _roster_group))
	txt += "[b]Улучшение:[/b] [color=#fbbf24]ур. %d / %d[/color]  (+6%% за уровень)\n" % [
		lvl, GameData.MAX_UPGRADE_LEVEL]
	if char_id == SaveData.selected_character:
		for i in range(LootData.ARTIFACT_SLOT_COUNT):
			var aid: String = SaveData.get_equipped_slot(i)
			if aid.is_empty():
				continue
			txt += "[b]Слот %d:[/b] [color=#f59e0b]%s[/color]\n" % [
				i + 1, LootData.get_artifact(aid).get("name", aid)]
		var combo: Dictionary = LootData.get_active_combo()
		if not combo.is_empty():
			txt += "[b]Комбо:[/b] [color=#a855f7]%s[/color] — %s\n" % [
				combo["name"], LootData.format_bonus_text(combo.get("bonus", {}))]
	txt += "[color=#94a3b8]HP[/color] [color=#ef4444]%d[/color]  " % stats["hp"]
	txt += "[color=#94a3b8]CE[/color] [color=#3b82f6]%d[/color]  " % stats["ce"]
	txt += "[color=#94a3b8]ATK[/color] %d  [color=#94a3b8]DEF[/color] %d\n" % [stats["atk"], stats["def"]]
	if lvl > 0:
		txt += "[color=#64748b][i]База: HP %d  CE %d  ATK %d  DEF %d[/i][/color]\n" % [
			c["hp"], c["ce"], c["atk"], c["def"]]
	txt += "Побед: [color=#fbbf24]%d[/color]\n\n[b]Навыки:[/b]\n" % wins
	for s in c["skills"]:
		var unlocked: bool = wins >= s["unlock_wins"]
		if unlocked:
			txt += "[color=#22c55e]✦ %s[/color] — %d CE, %d урон\n" % [s["name"], s["ce_cost"], s["damage"]]
		else:
			txt += "[color=#64748b]🔒 %s[/color] [i](%d побед)[/i]\n" % [s["name"], s["unlock_wins"]]
	if not next.is_empty():
		txt += "\n[color=#a855f7][i]Следующий: %s через %d побед[/i][/color]" % [
			next["name"], next["unlock_wins"] - wins]
	roster_info.text = txt
	_refresh_upgrade_btn()


func _refresh_upgrade_btn() -> void:
	if _roster_char_id.is_empty() or not SaveData.owns_character(_roster_char_id):
		upgrade_btn.disabled = true
		upgrade_btn.text = "⬆  Улучшить"
		return
	var lvl: int = SaveData.get_upgrade_level(_roster_char_id)
	if lvl >= GameData.MAX_UPGRADE_LEVEL:
		upgrade_btn.disabled = true
		upgrade_btn.text = "⬆  Макс. ур."
		return
	var cost: int = GameData.get_upgrade_cost(_roster_char_id)
	upgrade_btn.text = "⬆  Улучшить (¥ %s)" % _fmt(cost)
	upgrade_btn.disabled = SaveData.yen < cost


func _rebuild_variant_buttons() -> void:
	for child in roster_variant_box.get_children():
		child.queue_free()
	var forms: Array = GameData.get_variant_forms(_roster_group)
	if forms.size() <= 1:
		return
	for fid in forms:
		var fc: Dictionary = GameData.get_character(fid)
		var btn := Button.new()
		var owned: bool = SaveData.owns_character(fid)
		var active: bool = SaveData.selected_character == fid
		var label: String = ("★ " if active else "") + fc["name"]
		if not owned and GameData.is_evolution_form(fid):
			label += " 🔒 (¥ %s)" % _fmt(GameData.get_shop_price(fid))
		elif not owned:
			label += " 🔒"
		btn.text = label
		btn.disabled = not owned
		UITheme.setup_button(btn, "skill" if owned else "default")
		var form_id: String = fid
		btn.pressed.connect(func(): _switch_variant(form_id))
		roster_variant_box.add_child(btn)


func _switch_variant(char_id: String) -> void:
	if not SaveData.owns_character(char_id):
		return
	SaveData.select_character(char_id)
	_show_roster_detail(char_id)
	_rebuild_variant_buttons()
	_populate_roster()
	_show_toast("Форма: %s" % GameData.get_character(char_id)["name"])


func _on_upgrade_pressed() -> void:
	if _roster_char_id.is_empty():
		return
	var result: Dictionary = SaveData.upgrade_character(_roster_char_id)
	if result["ok"]:
		_show_toast("Улучшение ур. %d!" % result["level"])
		_show_roster_detail(_roster_char_id)
		_refresh_header()
	else:
		_show_toast(result["error"])


func _on_promo_pressed() -> void:
	var result: Dictionary = PromoManager.redeem(promo_edit.text)
	if result["ok"]:
		_show_toast(result["message"])
		promo_edit.text = ""
		_refresh_header()
		_populate_shop()
		_populate_roster()
		if not _roster_char_id.is_empty():
			_show_roster_detail(_roster_char_id)
	else:
		_show_toast(result["error"])


func _on_select_char_pressed() -> void:
	if _roster_group.is_empty():
		return
	var active_id: String = SaveData.get_active_form_for_group(_roster_group)
	if not SaveData.owns_character(active_id):
		_show_toast("Сначала купите персонажа!")
		return
	SaveData.select_character(active_id)
	_populate_roster()
	_show_toast("Выбран: %s" % GameData.get_character(active_id)["name"])


func _populate_shop() -> void:
	shop_list.clear()
	var ids: Array = GameData.get_all_ids()
	ids.sort_custom(func(a, b): return GameData.get_shop_price(a) < GameData.get_shop_price(b))
	for id in ids:
		var c: Dictionary = GameData.get_character(id)
		if SaveData.owns_character(id):
			continue
		if not GameData.can_buy_in_shop(id):
			continue
		var price: int = GameData.get_shop_price(id)
		var tag := ""
		if GameData.is_evolution_form(id):
			tag = " [Эволюция]"
		elif c.get("secret_shop", false):
			tag = " [🔒Секрет]"
		var price_txt := "Бесплатно" if price == 0 else "¥ %s" % _fmt(price)
		shop_list.add_item("%s%s — %s" % [LocaleManager.char_name(id), tag, price_txt])
		shop_list.set_item_metadata(shop_list.item_count - 1, id)
	if shop_list.item_count > 0:
		shop_list.select(0)
		_on_shop_selected(0)
	else:
		shop_info.text = "[center][color=#22c55e][font_size=18]Все персонажи куплены![/font_size][/color][/center]"


func _on_shop_selected(index: int) -> void:
	_shop_selected = shop_list.get_item_metadata(index)
	var c: Dictionary = GameData.get_character(_shop_selected)
	var color: Color = GameData.RARITY_COLORS.get(c["rarity"], Color.WHITE)
	shop_info.text = "[color=#%s][b][font_size=22]%s[/font_size][/b][/color]\n[color=#9d8ec4]%s[/color]\n\n" % [
		color.to_html(false), LocaleManager.char_name(_shop_selected), c["desc"]]
	var stats: Dictionary = GameData.get_battle_stats(_shop_selected)
	shop_info.text += "[color=#ef4444]HP %d[/color]  [color=#3b82f6]CE %d[/color]  ATK %d  DEF %d\n" % [
		stats["hp"], stats["ce"], stats["atk"], stats["def"]]
	var price: int = GameData.get_shop_price(_shop_selected)
	if GameData.is_evolution_form(_shop_selected):
		shop_info.text += "[color=#a855f7][b]Эволюция — покупка в магазине[/b][/color]\n"
	shop_info.text += "[color=#fbbf24][b]Цена: ¥ %s[/b][/color]" % _fmt(price)
	var grp: String = c.get("variant_group", "")
	if not grp.is_empty():
		shop_info.text += "\n\n" + _evolution_section_for_group(grp)
	buy_btn.disabled = price > 0 and SaveData.yen < price


func _on_buy_pressed() -> void:
	if _shop_selected.is_empty():
		return
	var result: Dictionary = SaveData.buy_character(_shop_selected)
	if result["ok"]:
		_show_toast("Куплен: %s!" % GameData.get_character(_shop_selected)["name"])
		_populate_shop()
		_populate_roster()
	else:
		_show_toast(result["error"])


func _on_host_pressed() -> void:
	if NetworkManager.host_game():
		NetworkManager.join_queue()


func _on_join_pressed() -> void:
	var ip := ip_edit.text.strip_edges()
	if ip.is_empty():
		ip = "127.0.0.1"
	NetworkManager.join_game(ip)


func _on_disconnect_pressed() -> void:
	NetworkManager.disconnect_online()
	online_status.text = "Отключено"


func _on_queue_status(text: String) -> void:
	online_status.text = text


func _on_battle_started(snap: Dictionary, _is_online: bool) -> void:
	_in_raid_mode = false
	allies_label.visible = false
	_last_log_size = 0
	_show_page(battle_page)
	result_panel.visible = false
	_prev_my_hp = -1.0
	_prev_opp_hp = -1.0
	UIEffects.pop_in(fighters_panel)
	_update_battle_ui(snap)


func _on_battle_updated(snap: Dictionary) -> void:
	_update_battle_ui(snap)


func _evolution_section_for_group(group_key: String) -> String:
	if group_key.is_empty():
		return ""
	var forms: Array = GameData.get_evolution_forms_in_group(group_key)
	if forms.is_empty():
		return ""
	var txt := "[b]✦ Эволюции (магазин):[/b]\n"
	for fid in forms:
		var fc: Dictionary = GameData.get_character(fid)
		var price: int = GameData.get_shop_price(fid)
		if SaveData.owns_character(fid):
			txt += "[color=#22c55e]✓ %s[/color] — куплено\n" % fc["name"]
		else:
			txt += "[color=#fbbf24]🔒 %s[/color] — [color=#94a3b8]¥ %s[/color]\n" % [
				fc["name"], _fmt(price)]
	return txt


func _on_battle_ended(won: bool, yen_earned: int, new_skills: Array, new_forms: Array, loot: Array) -> void:
	result_panel.visible = true
	UIEffects.pop_in(result_panel)
	var txt := ""
	if won:
		txt = "[center][color=#4ade80][font_size=26]⚔ ПОБЕДА![/font_size][/color]\n+[color=#fbbf24]¥ %s[/color][/center]" % _fmt(yen_earned)
		UIEffects.flash(battle_page, Color("#22c55e"), 0.35)
	else:
		txt = "[center][color=#f87171][font_size=26]💀 Поражение[/font_size][/color]\nУтешение: [color=#fbbf24]¥ %s[/color][/center]" % _fmt(yen_earned)
		UIEffects.flash(battle_page, Color("#ef4444"), 0.35)
	if new_skills.size() > 0:
		txt += "\n\n[color=#a855f7]Новый навык:[/color] "
		for s in new_skills:
			txt += s["name"] + " "
	txt += _format_loot_text(loot)
	_populate_roster()
	result_label.text = txt
	action_box.visible = false
	skill_box.visible = false
	_last_log_size = 0


func _update_battle_ui(snap: Dictionary) -> void:
	var me: Dictionary = snap["me"]
	var opp: Dictionary = snap["opponent"]
	my_name_lbl.text = "%s" % me["char_name"]
	my_name_lbl.add_theme_color_override("font_color", Color("#93c5fd"))
	opp_name_lbl.text = "%s" % opp["char_name"]
	opp_name_lbl.add_theme_color_override("font_color", Color("#fca5a5"))

	if _prev_my_hp >= 0.0 and me["hp"] < _prev_my_hp:
		UIEffects.shake(fighters_panel, 5.0)
		UIEffects.flash(fighters_panel, Color("#ef4444"), 0.15)
	if _prev_opp_hp >= 0.0 and opp["hp"] < _prev_opp_hp:
		UIEffects.flash(fighters_panel, Color("#f97316"), 0.12)

	UIEffects.tween_bar(my_hp, me["hp"])
	UIEffects.tween_bar(my_ce, me["ce"])
	UIEffects.tween_bar(opp_hp, opp["hp"])
	my_hp.max_value = me["max_hp"]
	my_ce.max_value = me["max_ce"]
	opp_hp.max_value = opp["max_hp"]
	_prev_my_hp = me["hp"]
	_prev_opp_hp = opp["hp"]

	my_hp_text.text = "HP %d / %d" % [me["hp"], me["max_hp"]]
	my_ce_text.text = "CE %d / %d" % [me["ce"], me["max_ce"]]
	opp_hp_text.text = "HP %d / %d" % [opp["hp"], opp["max_hp"]]

	var art_line: String = _artifact_turn_line(me)
	if snap["is_my_turn"]:
		turn_label.text = "[center]%s  —  [color=#4ade80][b]%s[/b][/color]%s[/center]" % [
			LocaleManager.get_text("turn_n") % snap["turn"], LocaleManager.get_text("your_turn"), art_line]
	else:
		turn_label.text = "[center]%s  —  [color=#9d8ec4]%s[/color]%s[/center]" % [
			LocaleManager.get_text("turn_n") % snap["turn"], LocaleManager.get_text("opp_turn"), art_line]

	var log_entries: Array = snap["log"]
	battle_log.text = _format_battle_log(log_entries)
	_play_battle_fx_from_log(log_entries, snap)

	var active: bool = snap["status"] == "active" and snap["is_my_turn"]
	action_box.visible = active
	swap_artifact_btn.visible = active and LootData.has_any_equipped_artifact()
	_clear_skills()
	if active:
		for skill in me["skills"]:
			var btn := Button.new()
			btn.text = "  %s  (%d CE)" % [skill["name"], skill["ce_cost"]]
			btn.disabled = me["ce"] < skill["ce_cost"]
			UITheme.setup_button(btn, "skill")
			var sid: String = skill["id"]
			btn.pressed.connect(func(): NetworkManager.player_action("skill", sid))
			skill_box.add_child(btn)
	skill_box.visible = active and me["skills"].size() > 0


func _format_battle_log(entries: Array) -> String:
	var lines: PackedStringArray = []
	for entry in entries:
		var msg: String = entry.get("message", "")
		var type: String = entry.get("type", "info")
		match type:
			"attack":
				lines.append("[color=#fbbf24]▸ %s[/color]" % msg)
			"skill":
				lines.append("[color=#a855f7]✦ %s[/color]" % msg)
			"defend":
				lines.append("[color=#3b82f6]🛡 %s[/color]" % msg)
			"victory":
				lines.append("[color=#22c55e][b]%s[/b][/color]" % msg)
			"stun":
				lines.append("[color=#f97316]⚡ %s[/color]" % msg)
			"burn":
				lines.append("[color=#ef4444]🔥 %s[/color]" % msg)
			"poison":
				lines.append("[color=#84cc16]☠ %s[/color]" % msg)
			"curse":
				lines.append("[color=#a855f7]💀 %s[/color]" % msg)
			"system":
				lines.append("[color=#64748b][i]%s[/i][/color]" % msg)
			"boss":
				lines.append("[color=#ef4444][b]☠ %s[/b][/color]" % msg)
			_:
				lines.append(msg)
	return "\n".join(lines)


func _clear_skills() -> void:
	for child in skill_box.get_children():
		child.queue_free()


func _show_toast(msg: String) -> void:
	if battle_page.visible and turn_label:
		_toast_restore = turn_label.text
		turn_label.text = msg
		_toast_timer = 2.5


func _play_battle_fx_from_log(entries: Array, snap: Dictionary) -> void:
	if entries.size() <= _last_log_size:
		return
	for i in range(_last_log_size, entries.size()):
		var entry: Dictionary = entries[i]
		var fx: String = entry.get("fx", "")
		if fx.is_empty():
			continue
		var dmg: int = int(entry.get("damage", 0))
		var msg: String = entry.get("message", "")
		var opp_name: String = ""
		if snap.has("opponent"):
			opp_name = snap["opponent"].get("char_name", "")
		elif snap.has("boss"):
			opp_name = snap["boss"].get("name", "")
		var hit_me: bool = msg.find(snap["me"]["char_name"]) >= 0 and fx in ["boss_hit", "aoe"]
		if fx in ["slash", "skill", "ultimate", "jackpot"] and (opp_name.is_empty() or msg.find(opp_name) >= 0 or msg.find("босса") >= 0):
			UIEffects.play_action_fx(opp_hp, fx, dmg)
		elif fx in ["boss_hit", "aoe", "slash"] and hit_me:
			UIEffects.play_action_fx(my_hp, fx, dmg)
		elif fx == "shield" and msg.find(snap["me"]["char_name"]) >= 0:
			UIEffects.play_action_fx(my_hp, fx)
		elif fx in ["skill", "ultimate", "slash", "heal", "stun", "seal", "burn", "poison", "curse", "slow"]:
			UIEffects.play_action_fx(fighters_panel, fx, dmg)
	_last_log_size = entries.size()


func _format_loot_text(loot: Array) -> String:
	if loot.is_empty():
		return ""
	var txt := "\n\n[b]🎁 Добыча:[/b]\n"
	for d in loot:
		var mat: Dictionary = LootData.get_material(d.get("id", ""))
		txt += "  %s x%d\n" % [mat.get("name", d.get("id", "")), int(d.get("amount", 0))]
	return txt


func _on_loot_tab_inv() -> void:
	_loot_mode = "inventory"
	_populate_loot_list()


func _on_loot_tab_craft() -> void:
	_loot_mode = "craft"
	_populate_loot_list()


func _on_loot_tab_vendor() -> void:
	_loot_mode = "vendor"
	_populate_loot_list()


func _on_loot_tab_art() -> void:
	_loot_mode = "artifacts"
	_populate_loot_list()


func _on_loot_tab_combo() -> void:
	_loot_mode = "combo"
	_populate_loot_list()


func _populate_loot_list() -> void:
	loot_list.clear()
	_loot_selected = ""
	match _loot_mode:
		"inventory":
			loot_action_btn.visible = false
			loot_buy_btn.visible = false
			for mid in LootData.MATERIALS:
				var cnt: int = LootData.get_inventory_count(mid)
				if cnt <= 0:
					continue
				var m: Dictionary = LootData.get_material(mid)
				loot_list.add_item("%s  x%d" % [m["name"], cnt])
				loot_list.set_item_metadata(loot_list.item_count - 1, mid)
			if loot_list.item_count == 0:
				loot_info.text = "[center][i]Побеждайте врагов, чтобы добыть материалы[/i][/center]"
			elif loot_list.item_count > 0:
				loot_list.select(0)
				_on_loot_selected(0)
		"craft":
			loot_action_btn.visible = true
			loot_buy_btn.visible = false
			loot_action_btn.text = "🔨  Скрафтить"
			for aid in LootData.ARTIFACTS:
				var a: Dictionary = LootData.get_artifact(aid)
				var tag: String = " ✓" if SaveData.owns_artifact(aid) else ""
				loot_list.add_item("%s%s [%s]" % [a["name"], tag, a["rarity"]])
				loot_list.set_item_metadata(loot_list.item_count - 1, aid)
			if loot_list.item_count > 0:
				loot_list.select(0)
				_on_loot_selected(0)
		"vendor":
			loot_action_btn.visible = true
			loot_buy_btn.visible = true
			for mid in LootData.MATERIALS:
				var m: Dictionary = LootData.get_material(mid)
				loot_list.add_item("%s" % m["name"])
				loot_list.set_item_metadata(loot_list.item_count - 1, mid)
			if loot_list.item_count > 0:
				loot_list.select(0)
				_on_loot_selected(0)
		"artifacts":
			loot_action_btn.visible = true
			loot_buy_btn.visible = true
			for aid in LootData.ARTIFACTS:
				if not SaveData.owns_artifact(aid):
					continue
				var a: Dictionary = LootData.get_artifact(aid)
				var tags: String = ""
				for si in range(LootData.ARTIFACT_SLOT_COUNT):
					if LootData.is_artifact_in_slot(aid, si):
						tags += " [%d]" % (si + 1)
				loot_list.add_item("%s%s" % [a["name"], tags])
				loot_list.set_item_metadata(loot_list.item_count - 1, aid)
			if loot_list.item_count == 0:
				loot_info.text = "[center][i]Скрафтите артефакты во вкладке Крафт[/i][/center]"
			elif loot_list.item_count > 0:
				loot_list.select(0)
				_on_loot_selected(0)
		"combo":
			loot_action_btn.visible = false
			loot_buy_btn.visible = false
			var active_combo: Dictionary = LootData.get_active_combo()
			for combo_id in LootData.COMBOS:
				var combo: Dictionary = LootData.COMBOS[combo_id]
				var tag: String = " ✓" if active_combo.get("name", "") == combo.get("name", "") else ""
				loot_list.add_item("%s%s" % [combo["name"], tag])
				loot_list.set_item_metadata(loot_list.item_count - 1, combo_id)
			if loot_list.item_count > 0:
				loot_list.select(0)
				_on_loot_selected(0)
			else:
				loot_info.text = "[center][i]Комбинации появятся после добавления пар[/i][/center]"


func _on_loot_selected(index: int) -> void:
	_loot_selected = loot_list.get_item_metadata(index)
	match _loot_mode:
		"inventory":
			var m: Dictionary = LootData.get_material(_loot_selected)
			loot_info.text = "[b]%s[/b]  (%s)\n\nВ наличии: [color=#4ade80]%d[/color]\nПродажа: ¥ %s/шт." % [
				m["name"], m["rarity"], LootData.get_inventory_count(_loot_selected), _fmt(m["sell"])]
		"craft":
			var a: Dictionary = LootData.get_artifact(_loot_selected)
			var txt := "[b][color=#f59e0b]%s[/color][/b]  (%s)\n%s\n\n" % [a["name"], a["rarity"], a["desc"]]
			if SaveData.owns_artifact(_loot_selected):
				txt += "[color=#22c55e]Уже создан[/color]"
			else:
				txt += "[b]Рецепт:[/b]\n"
				for mid in a.get("recipe", {}):
					var need: int = int(a["recipe"][mid])
					var have: int = LootData.get_inventory_count(mid)
					var col := "#22c55e" if have >= need else "#ef4444"
					txt += "  [color=%s]%s: %d / %d[/color]\n" % [
						col, LootData.get_material(mid)["name"], have, need]
			loot_info.text = txt
			loot_action_btn.disabled = not LootData.can_craft(_loot_selected)
		"vendor":
			var vm: Dictionary = LootData.get_material(_loot_selected)
			var have_v: int = LootData.get_inventory_count(_loot_selected)
			loot_info.text = "[b]%s[/b]\n\nУ вас: %d\n[b]Продать[/b] (скупщик): ¥ %s\n[b]Купить[/b]: ¥ %s" % [
				vm["name"], have_v, _fmt(vm["sell"]), _fmt(vm["buy"])]
			loot_action_btn.text = "💴  Продать 1"
			loot_action_btn.disabled = have_v <= 0
			var vm2: Dictionary = LootData.get_material(_loot_selected)
			loot_buy_btn.disabled = SaveData.yen < int(vm2.get("buy", 0))
		"artifacts":
			var art: Dictionary = LootData.get_artifact(_loot_selected)
			var txt_art := "[b][color=#f59e0b]%s[/color][/b]  (%s)\n%s\n\n" % [
				art["name"], art["rarity"], art["desc"]]
			txt_art += "[b]Бонусы:[/b] %s\n\n" % LootData.format_bonus_text(art.get("bonus", {}))
			txt_art += "[b]Слоты:[/b]\n"
			for si in range(LootData.ARTIFACT_SLOT_COUNT):
				var sid: String = SaveData.get_equipped_slot(si)
				var slot_name: String = "— пусто —"
				if not sid.is_empty():
					slot_name = LootData.get_artifact(sid).get("name", sid)
				txt_art += "  %d: %s\n" % [si + 1, slot_name]
			var combo: Dictionary = LootData.get_active_combo()
			if not combo.is_empty():
				txt_art += "\n[color=#a855f7][b]Активное комбо:[/b] %s[/color]\n%s" % [
					combo["name"], LootData.format_bonus_text(combo.get("bonus", {}))]
			loot_info.text = txt_art
			loot_action_btn.text = _loot_slot_btn_text(_loot_selected, 0)
			loot_buy_btn.text = _loot_slot_btn_text(_loot_selected, 1)
			loot_action_btn.disabled = false
			loot_buy_btn.disabled = false
		"combo":
			var combo_data: Dictionary = LootData.COMBOS.get(_loot_selected, {})
			if combo_data.is_empty():
				return
			var pair: Array = combo_data.get("pair", [])
			var n1: String = LootData.get_artifact(str(pair[0])).get("name", str(pair[0]))
			var n2: String = LootData.get_artifact(str(pair[1])).get("name", str(pair[1]))
			var active: bool = LootData.get_active_combo().get("name", "") == combo_data.get("name", "")
			var txt_c := "[b][color=#a855f7]%s[/color][/b]\n\n" % combo_data["name"]
			txt_c += "%s\n\n" % combo_data.get("desc", "")
			txt_c += "[b]Пара:[/b] %s + %s\n" % [n1, n2]
			txt_c += "[b]Доп. бонусы:[/b] %s\n\n" % LootData.format_bonus_text(combo_data.get("bonus", {}))
			if active:
				txt_c += "[color=#22c55e]✓ Комбинация активна (оба артефакта в слотах)[/color]"
			else:
				txt_c += "[color=#94a3b8]Экипируйте оба артефакта в слоты 1 и 2[/color]"
			loot_info.text = txt_c


func _on_loot_buy() -> void:
	if _loot_mode == "artifacts":
		_on_loot_slot_action(1)
		return
	if _loot_mode != "vendor" or _loot_selected.is_empty():
		return
	var b: Dictionary = LootData.buy_material(_loot_selected, 1)
	if b["ok"]:
		_show_toast("Куплено за ¥ %s" % _fmt(b["cost"]))
		var sel: String = _loot_selected
		_populate_loot_list()
		for i in range(loot_list.item_count):
			if loot_list.get_item_metadata(i) == sel:
				loot_list.select(i)
				_on_loot_selected(i)
				break
		_refresh_header()
	else:
		_show_toast(b["error"])


func _on_loot_action() -> void:
	if _loot_selected.is_empty():
		return
	match _loot_mode:
		"craft":
			var r: Dictionary = LootData.craft_artifact(_loot_selected)
			if r["ok"]:
				_show_toast("Создан: %s!" % r["name"])
				_populate_loot_list()
				_refresh_header()
			else:
				_show_toast(r["error"])
		"vendor":
			var s: Dictionary = LootData.sell_material(_loot_selected, 1)
			if s["ok"]:
				_show_toast("Продано за ¥ %s" % _fmt(s["yen"]))
				_populate_loot_list()
				_refresh_header()
			else:
				_show_toast(s["error"])
		"artifacts":
			_on_loot_slot_action(0)


func _loot_slot_btn_text(artifact_id: String, slot_idx: int) -> String:
	if LootData.is_artifact_in_slot(artifact_id, slot_idx):
		return "Снять слот %d" % (slot_idx + 1)
	return "★  Слот %d" % (slot_idx + 1)


func _on_loot_slot_action(slot_idx: int) -> void:
	if _loot_mode != "artifacts" or _loot_selected.is_empty():
		return
	if LootData.is_artifact_in_slot(_loot_selected, slot_idx):
		LootData.unequip_slot(slot_idx)
		_show_toast("Слот %d очищен" % (slot_idx + 1))
	else:
		var e: Dictionary = LootData.equip_artifact_to_slot(_loot_selected, slot_idx)
		if e["ok"]:
			_show_toast("Слот %d: %s" % [e["slot"], e["name"]])
		else:
			_show_toast(e.get("error", "Ошибка"))
			return
	var sel: String = _loot_selected
	_populate_loot_list()
	for i in range(loot_list.item_count):
		if loot_list.get_item_metadata(i) == sel:
			loot_list.select(i)
			_on_loot_selected(i)
			break


func _refresh_event_ui() -> void:
	var prog: Dictionary = EventManager.get_progress()
	var ev: Dictionary = GameData.EVENT_HIGURUMA
	var char_name: String = GameData.get_character(ev["char_id"])["name"]
	if EventManager.is_event_active() and not prog["claimed"]:
		event_banner.visible = true
		event_banner.text = "⚖ ИВЕНТ: %d/%d  серия %d/%d — %s" % [
			prog["wins"], prog["required"], prog["streak"], prog["streak_needed"],
			EventManager.get_time_left_text()]
	else:
		event_banner.visible = false
	var txt := "[center][color=#fbbf24][font_size=22]%s[/font_size][/color][/center]\n\n" % ev["name"]
	txt += "%s\n\n" % ev["desc"]
	txt += "[b]Прогресс квеста:[/b] [color=#4ade80]%d / %d[/color]\n" % [prog["wins"], prog["required"]]
	txt += "[b]Текущая серия:[/b] [color=#fbbf24]%d / %d[/color]  [color=#94a3b8](поражение = сброс)[/color]\n" % [
		prog["streak"], prog["streak_needed"]]
	txt += "[color=#64748b]Засчитываются только дуэли против [b]%s+[/b] персонажей[/color]\n\n" % ev.get(
		"min_opponent_rarity", "rare")
	txt += "[b]%s[/b]\n\n" % EventManager.get_time_left_text()
	txt += "[b]Награда:[/b] Ранний доступ к [color=#a855f7]%s[/color]" % char_name
	if prog["claimed"]:
		txt += "\n\n[color=#22c55e]✓ Награда получена![/color]"
	elif not EventManager.is_event_active():
		txt += "\n\n[color=#94a3b8]Ивент завершён. Хигурума появится в магазине позже.[/color]"
	event_info.text = txt
	event_claim_btn.visible = EventManager.can_claim_reward()
	event_claim_btn.disabled = not EventManager.can_claim_reward()


func _on_event_claim_pressed() -> void:
	var result: Dictionary = EventManager.claim_reward()
	if result["ok"]:
		_show_toast("Получен: %s!" % GameData.get_character(GameData.EVENT_HIGURUMA["char_id"])["name"])
		_refresh_event_ui()
		_populate_roster()
		_populate_shop()
	else:
		_show_toast(result.get("error", "Ошибка"))
