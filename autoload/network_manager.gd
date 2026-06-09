extends Node

signal battle_started(snapshot: Dictionary, is_online: bool)
signal battle_updated(snapshot: Dictionary)
signal battle_ended(won: bool, yen_earned: int, new_skills: Array, new_forms: Array, loot: Array)
signal queue_status_changed(text: String)
signal connection_changed(connected: bool, role: String)
signal online_error(message: String)

const PORT := 7777
const BOT_WAIT_SEC := 5.0

var battle: BattleEngine = null
var local_player_id: String = ""
var is_host: bool = false
var peer_connected: bool = false
var in_queue: bool = false
var in_battle: bool = false
var is_bot_match: bool = false

var _bot_timer: Timer
var _bot_turn_timer: Timer
var _remote_char: String = ""
var _remote_name: String = ""
var _remote_wins: int = 0
var _last_snapshot: Dictionary = {}


func _ready() -> void:
	local_player_id = str(randi() % 900000 + 100000)
	_bot_timer = Timer.new()
	_bot_timer.one_shot = true
	_bot_timer.timeout.connect(_on_bot_timer)
	add_child(_bot_timer)
	_bot_turn_timer = Timer.new()
	_bot_turn_timer.one_shot = true
	_bot_turn_timer.timeout.connect(_on_bot_turn)
	add_child(_bot_turn_timer)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func host_game() -> bool:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT)
	if err != OK:
		online_error.emit("Не удалось создать сервер (порт %d)" % PORT)
		return false
	multiplayer.multiplayer_peer = peer
	is_host = true
	peer_connected = false
	connection_changed.emit(true, "host")
	queue_status_changed.emit("Лобби создано. Ожидание игрока...")
	return true


func join_game(address: String) -> bool:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address, PORT)
	if err != OK:
		online_error.emit("Не удалось подключиться")
		return false
	multiplayer.multiplayer_peer = peer
	is_host = false
	connection_changed.emit(false, "client")
	queue_status_changed.emit("Подключение к %s..." % address)
	return true


func disconnect_online() -> void:
	leave_queue()
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	is_host = false
	peer_connected = false
	connection_changed.emit(false, "")


func start_quick_battle() -> void:
	_start_bot_match()


func join_queue() -> void:
	if in_battle:
		return
	in_queue = true
	if is_host and multiplayer.is_server():
		queue_status_changed.emit("Поиск противника... Бот через %d сек." % int(BOT_WAIT_SEC))
		_bot_timer.start(BOT_WAIT_SEC)
	elif not multiplayer.multiplayer_peer:
		start_quick_battle()
	else:
		queue_status_changed.emit("В очереди...")


func leave_queue() -> void:
	in_queue = false
	_bot_timer.stop()


func _on_peer_connected(id: int) -> void:
	if id == 1:
		return
	peer_connected = true
	_bot_timer.stop()
	queue_status_changed.emit("Противник подключился!")
	if multiplayer.is_server():
		_start_online_match.rpc_id(id, SaveData.player_name, SaveData.selected_character, 0)


func _on_peer_disconnected(id: int) -> void:
	peer_connected = false
	if in_battle and not is_bot_match:
		online_error.emit("Противник отключился")
		_end_battle_disconnect()


func _on_connected_to_server() -> void:
	connection_changed.emit(true, "client")
	queue_status_changed.emit("Подключено! Ожидание боя...")
	_request_match.rpc_id(1, SaveData.player_name, SaveData.selected_character, SaveData.get_wins(SaveData.selected_character))


func _on_connection_failed() -> void:
	online_error.emit("Ошибка подключения")
	disconnect_online()


func _on_server_disconnected() -> void:
	online_error.emit("Сервер отключился")
	disconnect_online()


@rpc("any_peer", "reliable")
func _request_match(p_name: String, char_id: String, p_wins: int) -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	_remote_name = p_name
	_remote_char = char_id
	_remote_wins = p_wins
	_start_online_match.rpc(sender, SaveData.player_name, SaveData.selected_character, SaveData.get_wins(SaveData.selected_character))


@rpc("authority", "reliable")
func _start_online_match(host_name: String, host_char: String, host_wins: int) -> void:
	if multiplayer.is_server():
		_begin_pvp(SaveData.player_name, SaveData.selected_character, SaveData.get_wins(SaveData.selected_character), _remote_name, _remote_char, _remote_wins)
	else:
		_begin_pvp(host_name, host_char, host_wins, SaveData.player_name, SaveData.selected_character, SaveData.get_wins(SaveData.selected_character))


func _begin_pvp(p1_name: String, p1_char: String, p1_wins: int, p2_name: String, p2_char: String, p2_wins: int) -> void:
	leave_queue()
	in_battle = true
	is_bot_match = false
	local_player_id = "p1" if multiplayer.is_server() else "p2"
	if multiplayer.is_server():
		var f1 := BattleEngine.create_fighter("p1", p1_name, p1_char, p1_wins)
		var f2 := BattleEngine.create_fighter("p2", p2_name, p2_char, p2_wins)
		battle = BattleEngine.new(f1, f2)
		battle.add_log("⚔️ %s vs %s — онлайн-бой!" % [f1["char_name"], f2["char_name"]], "system")
		_emit_battle_start()
		_sync_snapshot.rpc(battle.get_snapshot("p2"))
	else:
		battle = null
		_last_snapshot = {}


func _start_bot_match() -> void:
	leave_queue()
	in_battle = true
	is_bot_match = true
	local_player_id = "player"
	var bot_char: String = GameData.pick_random_bot_character()
	var bot_wins: int = randi() % 8
	var f1 := BattleEngine.create_fighter(
		"player", SaveData.player_name, SaveData.selected_character,
		SaveData.get_wins(SaveData.selected_character))
	var f2 := BattleEngine.create_fighter(
		"bot", BotAI.random_name(), bot_char, bot_wins, true)
	battle = BattleEngine.new(f1, f2)
	battle.add_log("🤖 Противник не найден — бот «%s» (%s)!" % [
		f2["display_name"], f2["char_name"]], "system")
	battle.add_log("⚔️ %s vs %s!" % [f1["char_name"], f2["char_name"]], "system")
	_emit_battle_start()
	if battle.current_fighter()["is_bot"]:
		_bot_turn_timer.start(1.0)


func _on_bot_timer() -> void:
	if in_queue and not peer_connected and not in_battle:
		_start_bot_match()


func player_action(action: String, skill_id: String = "") -> void:
	if not in_battle:
		return
	if is_bot_match:
		if battle == null or battle.status != "active" or not battle.is_my_turn(local_player_id):
			return
		_process_local_action(action, skill_id)
	elif multiplayer.is_server():
		if battle == null or battle.status != "active" or not battle.is_my_turn(local_player_id):
			return
		_process_local_action(action, skill_id)
	else:
		if _last_snapshot.is_empty() or _last_snapshot.get("status") != "active":
			return
		if not _last_snapshot.get("is_my_turn", false):
			return
		_send_action.rpc_id(1, action, skill_id)


@rpc("any_peer", "reliable")
func _send_action(action: String, skill_id: String) -> void:
	if not multiplayer.is_server():
		return
	_process_action("p2", action, skill_id)


func _process_local_action(action: String, skill_id: String) -> void:
	_process_action(local_player_id, action, skill_id)


func _process_action(player_id: String, action: String, skill_id: String) -> void:
	var result: Dictionary = battle.process_action(player_id, action, skill_id)
	if not result.get("ok", false):
		online_error.emit(result.get("error", ""))
		return
	_sync_battle()
	if result.get("swapped", false):
		return
	if result.get("finished", false):
		_finish_battle()
	elif battle.current_fighter()["is_bot"]:
		_bot_turn_timer.start(1.0)


func _on_bot_turn() -> void:
	if battle == null or battle.status != "active":
		return
	var bot_idx: int = 0 if battle.fighters[0]["is_bot"] else 1
	if battle.current_turn_idx != bot_idx:
		return
	var decision: Dictionary = BotAI.decide(battle, bot_idx)
	if decision.is_empty():
		battle.advance_turn()
		_sync_battle()
		return
	var result: Dictionary = battle.process_action(
		battle.fighters[bot_idx]["player_id"],
		decision.get("action", "attack"),
		decision.get("skill_id", ""))
	if result.get("finished", false):
		_finish_battle()
	else:
		_sync_battle()
		if battle.current_fighter()["is_bot"]:
			_bot_turn_timer.start(1.0)


func _sync_battle() -> void:
	var snap: Dictionary = battle.get_snapshot(local_player_id)
	_last_snapshot = snap
	battle_updated.emit(snap)
	if not is_bot_match and multiplayer.is_server():
		_sync_snapshot.rpc(battle.get_snapshot("p2"))


@rpc("authority", "reliable")
func _sync_snapshot(snap: Dictionary) -> void:
	if multiplayer.is_server():
		return
	var first: bool = _last_snapshot.is_empty() and in_battle
	_last_snapshot = snap
	if first:
		battle_started.emit(snap, true)
	battle_updated.emit(snap)
	if snap.get("status") == "finished":
		_finish_from_snapshot(snap)


func _finish_battle() -> void:
	var snap: Dictionary = battle.get_snapshot(local_player_id)
	_finish_from_snapshot(snap)


func _finish_from_snapshot(snap: Dictionary) -> void:
	if not in_battle:
		return
	var won: bool = snap.get("winner_id", "") == local_player_id
	var my_char: String = snap["me"]["char_id"]
	var opp_char: String = snap["opponent"]["char_id"]
	var reward: int = GameData.calc_yen_reward(
		my_char if won else opp_char,
		opp_char if won else my_char,
		is_bot_match)
	var result: Dictionary = SaveData.apply_battle_result(my_char, won, reward, {
		"source": "duel",
		"opponent_id": opp_char,
	})
	var earned: int = reward if won else maxi(20, int(reward * 0.2))
	in_battle = false
	battle = null
	_last_snapshot = {}
	battle_ended.emit(won, earned, result.get("skills", []), result.get("forms", []),
		result.get("loot", []))


func _end_battle_disconnect() -> void:
	in_battle = false
	battle = null


func _emit_battle_start() -> void:
	var snap: Dictionary = battle.get_snapshot(local_player_id)
	battle_started.emit(snap, not is_bot_match)
