extends Node

signal raid_started(snapshot: Dictionary)
signal raid_updated(snapshot: Dictionary)
signal raid_ended(won: bool, yen_earned: int, new_skills: Array, new_forms: Array, loot: Array)
signal raid_lobby_changed(text: String)
signal raid_error(message: String)

var raid: RaidEngine = null
var local_slot_id: String = "p1"
var in_raid: bool = false
var is_raid_host: bool = false
var selected_boss_id: String = ""
var _fill_timer: Timer
var _actor_timer: Timer
var _lobby_slots: Array = [null, null, null]
var _waiting_lobby: bool = false
var _peer_slots: Dictionary = {}


func _ready() -> void:
	_fill_timer = Timer.new()
	_fill_timer.one_shot = true
	_fill_timer.timeout.connect(_on_lobby_timeout)
	add_child(_fill_timer)
	_actor_timer = Timer.new()
	_actor_timer.one_shot = true
	_actor_timer.timeout.connect(_on_actor_turn)
	add_child(_actor_timer)
	multiplayer.peer_connected.connect(_on_peer_joined)
	multiplayer.connected_to_server.connect(_on_connected_to_server)


func start_solo_raid(boss_id: String) -> void:
	if in_raid:
		return
	disconnect_raid()
	selected_boss_id = boss_id
	local_slot_id = "p1"
	_begin_raid(_build_solo_slots())


func host_raid_lobby(boss_id: String) -> bool:
	if in_raid:
		return false
	disconnect_raid()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(RaidData.RAID_PORT) != OK:
		raid_error.emit("Порт рейда занят (%d)" % RaidData.RAID_PORT)
		return false
	multiplayer.multiplayer_peer = peer
	is_raid_host = true
	selected_boss_id = boss_id
	_waiting_lobby = true
	_lobby_slots = [
		_make_slot("p1", SaveData.player_name, SaveData.selected_character, false),
		null, null,
	]
	raid_lobby_changed.emit("Рейд-лобби 1/3. Ожидание... (%d сек.)" % int(RaidData.FILL_BOTS_SEC))
	_fill_timer.start(RaidData.FILL_BOTS_SEC)
	return true


func join_raid_lobby(address: String, boss_id: String) -> bool:
	disconnect_raid()
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address, RaidData.RAID_PORT) != OK:
		raid_error.emit("Не удалось подключиться")
		return false
	multiplayer.multiplayer_peer = peer
	is_raid_host = false
	selected_boss_id = boss_id
	raid_lobby_changed.emit("Подключение к рейд-лобби...")
	return true


func disconnect_raid() -> void:
	_waiting_lobby = false
	_fill_timer.stop()
	_actor_timer.stop()
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	is_raid_host = false
	_lobby_slots = [null, null, null]
	_peer_slots.clear()


func leave_raid_battle() -> void:
	in_raid = false
	raid = null


func raid_action(action: String, skill_id: String = "") -> void:
	if not in_raid:
		return
	if multiplayer.multiplayer_peer and not multiplayer.is_server():
		_submit_raid_action.rpc_id(1, action, skill_id)
		return
	if raid == null or raid.status != "active":
		return
	if not raid.is_player_turn(local_slot_id):
		return
	var result: Dictionary = raid.process_action(local_slot_id, action, skill_id)
	if not result.get("ok", false):
		raid_error.emit(result.get("error", ""))
		return
	if result.get("swapped", false):
		_broadcast_raid_snap(false)
		return
	_step_after_action()


func _build_solo_slots() -> Array:
	return [
		_make_slot("p1", SaveData.player_name, SaveData.selected_character, false),
		_make_bot_slot("p2"),
		_make_bot_slot("p3"),
	]


func _make_slot(pid: String, pname: String, char_id: String, is_bot: bool) -> Dictionary:
	return {
		"player_id": pid, "name": pname, "char_id": char_id,
		"wins": SaveData.get_wins(char_id), "is_bot": is_bot,
	}


func _make_bot_slot(pid: String) -> Dictionary:
	return _make_slot(pid, BotAI.random_name(), GameData.pick_random_bot_character(), true)


func _begin_raid(slots: Array) -> void:
	_waiting_lobby = false
	_fill_timer.stop()
	in_raid = true
	var members: Array[Dictionary] = []
	for s in slots:
		members.append(BattleEngine.create_fighter(
			s["player_id"], s["name"], s["char_id"], s["wins"], s["is_bot"]))
	raid = RaidEngine.new(members, selected_boss_id)
	var b: Dictionary = RaidData.get_boss(selected_boss_id)
	raid.add_log("🌐 РЕЙД: 3 бойца против %s!" % b.get("name", ""), "system")
	raid.add_log("💰 Награда: ¥ %s" % _fmt_reward(b.get("reward", 0)), "system")
	for m in members:
		raid.add_log("  • %s — %s" % [m["char_name"], m["display_name"]], "system")
	_broadcast_raid_snap(true)
	_schedule_actor()


func _step_after_action() -> void:
	_broadcast_raid_snap(false)
	if raid.status == "finished":
		_finish_raid()
	else:
		_schedule_actor()


func _broadcast_raid_snap(is_start: bool) -> void:
	if raid == null:
		return
	var my_snap: Dictionary = raid.get_snapshot(local_slot_id)
	if is_start:
		raid_started.emit(my_snap)
	else:
		raid_updated.emit(my_snap)
	if not multiplayer.is_server() or multiplayer.get_peers().is_empty():
		return
	for peer_id in multiplayer.get_peers():
		var slot_id: String = _peer_slots.get(peer_id, "p2")
		var peer_snap: Dictionary = raid.get_snapshot(slot_id)
		if is_start:
			_recv_raid_started.rpc_id(peer_id, peer_snap)
		else:
			_recv_raid_updated.rpc_id(peer_id, peer_snap)


func _schedule_actor() -> void:
	if raid == null or raid.status != "active":
		return
	if multiplayer.multiplayer_peer and not multiplayer.is_server():
		return
	if raid.is_boss_turn() or raid.current_actor().get("is_bot", false):
		_actor_timer.start(0.85)


func _on_actor_turn() -> void:
	if raid == null or raid.status != "active":
		return
	if raid.is_boss_turn():
		raid._process_boss_turn()
		_step_after_action()
		return
	var actor: Dictionary = raid.current_actor()
	if actor.get("is_bot", false):
		raid.process_bot_turn(actor["player_id"])
		_step_after_action()


func _on_lobby_timeout() -> void:
	if not _waiting_lobby:
		return
	if multiplayer.is_server():
		for i in range(1, 3):
			if _lobby_slots[i] == null:
				_lobby_slots[i] = _make_bot_slot("p%d" % (i + 1))
		local_slot_id = "p1"
		raid_lobby_changed.emit("Боты заполнили отряд! Старт рейда...")
		_begin_raid(_lobby_slots.duplicate())


func _on_peer_joined(id: int) -> void:
	if not _waiting_lobby or not multiplayer.is_server() or id == 1:
		return
	for i in range(1, 3):
		if _lobby_slots[i] == null:
			_assign_slot.rpc_id(id, i)
			return


func _on_connected_to_server() -> void:
	if is_raid_host:
		return
	_join_raid_request.rpc_id(1, SaveData.player_name, SaveData.selected_character)


@rpc("any_peer", "reliable")
func _join_raid_request(p_name: String, char_id: String) -> void:
	if not multiplayer.is_server() or not _waiting_lobby:
		return
	for i in range(1, 3):
		if _lobby_slots[i] == null:
			_lobby_slots[i] = _make_slot("p%d" % (i + 1), p_name, char_id, false)
			_peer_slots[multiplayer.get_remote_sender_id()] = "p%d" % (i + 1)
			raid_lobby_changed.emit("Отряд: %d/3 игроков" % _count_filled())
			if _count_filled() >= 3:
				_fill_timer.stop()
				_on_lobby_timeout()
			return


@rpc("authority", "reliable")
func _assign_slot(slot_idx: int) -> void:
	local_slot_id = "p%d" % (slot_idx + 1)
	raid_lobby_changed.emit("Вы в отряде! Слот %d/3" % (slot_idx + 1))


func _count_filled() -> int:
	var n := 0
	for s in _lobby_slots:
		if s != null:
			n += 1
	return n


func _finish_raid() -> void:
	if raid == null:
		return
	var snap: Dictionary = raid.get_snapshot(local_slot_id)
	if multiplayer.is_server():
		for peer_id in multiplayer.get_peers():
			var slot_id: String = _peer_slots.get(peer_id, "p2")
			_recv_raid_finished.rpc_id(peer_id, raid.get_snapshot(slot_id))
	_finalize_raid(snap)


func _finalize_raid(snap: Dictionary) -> void:
	var won: bool = snap.get("won", false)
	var boss_id: String = snap.get("boss_id", selected_boss_id)
	var reward: int = RaidData.calc_raid_reward(boss_id, won, 3)
	var result: Dictionary = SaveData.apply_battle_result(
		SaveData.selected_character, won, reward, {
			"source": "raid",
			"opponent_id": boss_id,
		})
	var earned: int = reward if won else maxi(20, int(reward * 0.2))
	in_raid = false
	raid = null
	raid_ended.emit(won, earned, result.get("skills", []), result.get("forms", []),
		result.get("loot", []))


@rpc("authority", "reliable")
func _recv_raid_started(snap: Dictionary) -> void:
	in_raid = true
	raid_started.emit(snap)


@rpc("authority", "reliable")
func _recv_raid_updated(snap: Dictionary) -> void:
	raid_updated.emit(snap)


@rpc("authority", "reliable")
func _recv_raid_finished(snap: Dictionary) -> void:
	_finalize_raid(snap)


@rpc("any_peer", "reliable")
func _submit_raid_action(action: String, skill_id: String) -> void:
	if not multiplayer.is_server() or raid == null or raid.status != "active":
		return
	var sender: int = multiplayer.get_remote_sender_id()
	var slot_id: String = _peer_slots.get(sender, "")
	if slot_id.is_empty() or not raid.is_player_turn(slot_id):
		return
	var result: Dictionary = raid.process_action(slot_id, action, skill_id)
	if not result.get("ok", false):
		return
	if result.get("swapped", false):
		_broadcast_raid_snap(false)
		return
	_step_after_action()


func _fmt_reward(n: int) -> String:
	var s := str(n)
	var out := ""
	for i in range(s.length() - 1, -1, -1):
		if out.length() > 0 and (out.length() - out.count(" ")) % 3 == 0:
			out = " " + out
		out = s[i] + out
	return out
