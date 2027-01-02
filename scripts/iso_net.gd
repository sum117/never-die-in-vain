class_name IsoNet
extends Node
## The iso base as the multiplayer lobby (the lounge port, phase 8: docs/lobby_iso_port_plan.md): the old lounge's
## message set (lounge.gd _on_msg: hello, server, prime, wing, ready / phase / countdown / launch, sortie / back, the
## games' bb_ / pl_, juke, vend, follow, chat) answered by the iso base, and the other humans as walkers about it. Their
## lounge state is in metres: [x, z, yaw, move, seat, room, 0] (seat: an index into ChibiLobby._seats, room: into its
## rooms; both from data/iso_rooms/base.json, the same on every machine). Both ends run the iso base (LobbyLayout
## "iso": the join handshake refuses the old lounge). The host owns the base record (Pilots.server), the sortie's leader
## its phases (SortieFlow), as in the old lounge.

const STATE_RATE := 0.1
const VEND: Array = preload("res://scripts/lobby_consts.gd").VEND
const COL := Color(0.6, 0.9, 1.0)  # (another human's name: the old lounge's cyan)
var L  # the iso base (scripts/chibi_lobby.gd)
var others := {}  # slot -> {"w": IsoWalker, "data": their hello, "seat", "room", "tx", "tz", "yaw", "move", "away"}
var _state_t := 0.0
var _sent_cs := ""
var _said := false  # (my hello sent: online from the start, or once I host / join from here)
var _chat_edit: LineEdit
var _card: PanelContainer  # (a nearby pilot's ID card, top right: their comm portrait, name and callsign, as the old lounge's)
var _card_face: TextureRect
var _card_name: Label
var _card_slot := -1
const CARD_REACH := 1.6  # m
const WatchAlong := preload("res://scripts/watch_along.gd")


func _init(lobby) -> void:
	L = lobby
	name = "IsoNet"


func _ready() -> void:
	Net.lounge_msg.connect(_on_msg)
	Net.lounge_state.connect(_on_state)
	Net.roster_changed.connect(_on_roster)
	Net.chat.connect(_on_chat)
	Net.peer_rejected.connect(func(msg: String): L._say("BASE NETWORK", "A pilot couldn't join. " + msg, 8.0))
	Net.guest_code_mod.connect(func(_s: int, nm: String): L._say("BASE NETWORK", "%s's game is running scripts that aren't part of the game (added through an override.cfg). The game's checks can't see what they change." % nm, 8.0))  # (Net._apply_hello, host only)
	# THE HOST LOST IN THE BASE (docs/MP_AUDIT.md 14: nothing listened here since the iso port, so a guest stood in a dead base,
	# the others frozen, the story lock on, no word why): out of its game and to the menu, which says so.
	Net.connection_failed.connect(_on_host_lost)
	_chat_edit = LineEdit.new()
	_chat_edit.placeholder_text = "Say something (Enter sends, Esc cancels)"
	_chat_edit.max_length = 140
	_chat_edit.add_theme_font_override("font", Game.font)
	_chat_edit.add_theme_font_size_override("font_size", 16)
	_chat_edit.size = Vector2(520, 34)
	_chat_edit.visible = false
	_chat_edit.text_submitted.connect(_chat_submit)
	L._ui.add_child(_chat_edit)
	_place_chat.call_deferred()
	_card = PanelContainer.new()
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.02, 0.05, 0.08, 0.85)
	csb.border_color = Color(0.45, 0.85, 1.0, 0.8)
	csb.set_border_width_all(1)
	csb.set_content_margin_all(8)
	_card.add_theme_stylebox_override("panel", csb)
	_card.anchor_left = 1.0
	_card.anchor_right = 1.0
	_card.offset_left = -330
	_card.offset_right = -20
	_card.offset_top = 60
	_card.visible = false
	var chb := HBoxContainer.new()
	chb.add_theme_constant_override("separation", 10)
	_card.add_child(chb)
	_card_face = TextureRect.new()
	_card_face.custom_minimum_size = Vector2(112, 112)
	_card_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	chb.add_child(_card_face)
	_card_name = L._label("", 15, Color(0.6, 0.9, 1.0))
	_card_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_name.custom_minimum_size = Vector2(170, 0)
	chb.add_child(_card_name)
	L._ui.add_child(_card)
	if Net.online():
		_hello.call_deferred()


func _place_chat() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	_chat_edit.position = Vector2(16, vs.y - 200.0)


## Into the lobby (or back from a sortie): who I am, to everyone; a client asks the host for the base record.
func _hello() -> void:
	_said = true
	L.wear_pilot()
	Net.rename(_my_name(), Pilots.session_callsign() if Pilots.has_pilot() else "")
	Net.send_lounge("hello", hello_data())
	OwnPilot.send_face()  # (my pilot's own picture, if any: after the hello, whose look says whose it is)
	if Net.role == "client":
		Net.send_lounge("want_server", {}, Net.lobby_slot_of_host())  # (the host: slot 04, not 1)


func _my_name() -> String:
	return String(Pilots.me.get("name", Net.callsign)) if Pilots.has_pilot() else Net.callsign


## "look": the pilot's own (the mission's 3D figures use it, Net.looks); "iso_look": the refined chibi walking the base.
## My own body (OwnPilot) never goes: the look names its file's MD5, and the walker sent is the stock one.
func hello_data() -> Dictionary:
	if Pilots.has_pilot():
		Net.liveries[Net.my_slot] = Livery.pack(Pilots.livery()) + "|" + MechModel.wire_style()  # (+ its TSF model: Net.style_of)
	_sent_cs = Pilots.session_callsign() if Pilots.has_pilot() else ""
	var il: Dictionary = L.look
	if String(il.get("set4", "")).begins_with(CustomPilots.PATH) and Pilots.has_pilot():
		var plain: Dictionary = (Pilots.me.get("look", {}) as Dictionary).duplicate()
		plain.erase("who")
		il = L.iso_look(plain)
	return {"name": _my_name(), "callsign": _sent_cs, "look": OwnPilot.wire_look(),
		"iso_look": il, "sorties": Pilots.me.get("sorties", 0), "tsf": Net.liveries.get(Net.my_slot, ""),
		"id": Pilots.me.get("id", ""), "class": PilotRanks.player_class(), "tv": Terrain.version, "rank": Pilots.me.get("rank", ""),
		"slots": Pilots.other_slots().map(func(i): return String(Pilots.pilot_in(i).get("id", ""))) + Pilots.gone_ids().slice(0, GONE_SENT)}  # (my other pilots, then those gone: _guest_room)


## THE PLAYER'S ROOM online (the host; Pilots.share_room): a guest's room on this base follows the pilot it flies. Its hello names its
## other living pilots ("slots", 0.7.9; an older guest's has none and keeps its room per pilot) and its last GONE_SENT gone ones
## (0.7.13: replaced or lost elsewhere; one that fell here has its room sealed, which stays): a room one of them holds here is
## handed to the one it flies now. Never one of the host's own pilots, nor one another pilot here has announced (NET_RULES 4). True if
## the record changed.
const GONE_SENT := 8
func _guest_room(slot: int, data: Dictionary) -> bool:
	var id := String(data.get("id", ""))
	if not data.get("slots") is Array or id == "":
		return false
	var theirs := {}
	for s in Net._announced:
		if s != slot:
			for a in Net._announced[s]:
				theirs[String(a)] = true
	for i in Pilots.SLOTS:
		theirs[String(Pilots.pilot_in(i).get("id", ""))] = true
	theirs[String(Pilots.me.get("id", ""))] = true
	if theirs.has(id):
		return false
	var ids := [id]
	for a in (data["slots"] as Array).slice(0, Pilots.SLOTS + GONE_SENT):
		if a is String and a != "" and not theirs.has(a) and not ids.has(a):
			ids.append(a.left(64))
	return ids.size() > 1 and Pilots.hand_room({"name": String(data.get("name", "?")), "id": id.left(64)}, ids)


# --- my state out, theirs in ---

func _process(d: float) -> void:
	if not Net.online():
		_card.visible = false
		return
	_state_t -= d
	if _state_t <= 0.0:
		_state_t = STATE_RATE
		var h: Node3D = L.her
		Net.send_lounge_state(PackedFloat32Array([h.position.x, h.position.z, h.rotation.y, L.chibi.move, float(L.seat),
			float(L.rooms.find(L.room)), 1.0 if L.hidden else 0.0, float(LobbyDance.code(L.chibi.dance_clip)), L.chibi.dance_clock()]))
	_update_card()
	_npc_tick(d)
	_cer_tick(d)
	for s in others:
		var o: Dictionary = others[s]
		var w: IsoWalker = o["w"]
		if o["away"] or int(o["seat"]) >= 0:
			continue
		var to := Vector3(o["tx"], 0.0, o["tz"])
		w.position = to if w.position.distance_to(to) > 3.0 else w.position.lerp(to, minf(d * 10.0, 1.0))
		w.rotation.y = lerp_angle(w.rotation.y, float(o["yaw"]), minf(d * 10.0, 1.0))
		w.chibi.move = float(o["move"])


## The closest other human within a few steps: their ID card (none while a panel's open).
func _update_card() -> void:
	var best := -1
	var bd := CARD_REACH
	if L.panel == null:
		for s in others:
			var w: IsoWalker = others[s]["w"]
			var dd := Vector2(w.position.x - L.her.position.x, w.position.z - L.her.position.z).length()
			if w.visible and not others[s]["away"] and dd < bd:
				bd = dd
				best = s
	_card.visible = best >= 0
	if best < 0 or best == _card_slot:
		_card_slot = best
		return
	_card_slot = best
	var data: Dictionary = others[best]["data"]
	_card_face.texture = PilotPortrait.texture(data.get("look", {}))
	var cs := String(data.get("callsign", ""))
	_card_name.text = String(data.get("name", "?")) + ("\n\"%s\"" % cs if cs != "" else "")


func _on_state(slot: int, d: PackedFloat32Array) -> void:
	if not others.has(slot) or d.size() < 6:
		return
	var o: Dictionary = others[slot]
	o["tx"] = d[0]
	o["tz"] = d[1]
	o["yaw"] = d[2]
	o["move"] = d[3]
	o["room"] = int(d[5])
	(o["w"] as IsoWalker).set_meta("hidden", d.size() > 6 and d[6] > 0.5)  # (in a shower or a stall)
	var ch := (o["w"] as IsoWalker).chibi  # (their dance and its clock: LobbyDance; nothing from an older game)
	ch.dance_clip = LobbyDance.from_code(int(d[7])) if d.size() > 8 else ""
	if d.size() > 8:
		ch.sync_dance(d[8])
	var si := int(d[4])
	if si != int(o["seat"]):
		_seat_other(slot, si)


## Another human sat down in chair si (or got up: -1). Their chair is theirs: a roster pilot sat (or on the way) there
## here moves to another.
func _seat_other(slot: int, si: int) -> void:
	var o: Dictionary = others[slot]
	var w: IsoWalker = o["w"]
	o["seat"] = si
	L.free_seat_of(w)
	if si < 0 or si >= L._seats.size():
		o["seat"] = -1
		w.stand_up()
		w.position = Vector3(o["tx"], 0.0, o["tz"])
		return
	var had: IsoWalker = L._seat_owner.get(si)
	L._seat_owner[si] = w
	w.sit_now(L._seats[si][0], float(L._seats[si][1]))
	if had != null and had != w and is_instance_valid(had):
		_reseat(had)
	L.games.others[slot]["sitting"] = si


## A roster pilot (or wingmate) bumped out of a chair a human took: to another free one about the base.
func _reseat(w: IsoWalker) -> void:
	var in_room := String((L.room_of(w.position) as IsoRoom).data["name"]) if L.room_of(w.position) != null else "rec"
	var si: int = L.free_seat([in_room])
	if si < 0:
		si = L.free_seat(IsoRoster.HUB_ROOMS)
	if si >= 0:
		L.seat_walker(w, si, true)
	else:
		w.stand_up()
		w.go(L.nav_path(w.position, L.stand_spot()))


## The other humans sat in the briefing room (SortieFlow: whose readiness the leader waits for).
func seated_in(room_name: String) -> Array:
	var out := []
	for s in others:
		var o: Dictionary = others[s]
		var si := int(o["seat"])
		if not o["away"] and si >= 0 and String((L._seats[si][2] as IsoRoom).data["name"]) == room_name and Net.roster.has(s):
			out.append(s)
	return out


# --- the others: spawned from their hello, gone when they leave the roster ---

func _spawn(slot: int, data: Dictionary) -> void:
	if data.has("tsf"):
		Net.liveries[slot] = String(data["tsf"])  # their TSF's paint, for the mission
	if data.get("look") is Dictionary and not (data["look"] as Dictionary).is_empty():
		Net.looks[slot] = data["look"]  # their pilot's look, for the mission's 3D figures
	if String(data.get("class", "")) in PilotRanks.ids():
		Net.classes[slot] = String(data["class"])
	var lk: Dictionary = data.get("iso_look", {}) if data.get("iso_look") is Dictionary else {}
	if lk.is_empty():
		lk = {"refined": true, "body": "female", "hair_style": 1, "hair": "#644034", "skin": 1, "eyes": "#2a5fd0"}
		lk.merge(Chibi.REFINED_CASUAL, true)
	var nm: String = L.plate(String(data.get("rank", "")), String(data.get("name", "?")))
	if others.has(slot):
		var o: Dictionary = others[slot]
		o["data"] = data
		(o["w"] as IsoWalker).chibi.setup(lk.duplicate())
		(o["w"] as IsoWalker)._label.text = nm
		if o["away"]:  # back from a sortie
			_back(slot)
		L.games.others[slot]["data"] = data
		_own_body(slot, data)
		return
	var w: IsoWalker = L.add_walker(lk.duplicate(), nm, "slot%d" % slot, COL)
	w.remote = true
	w.set_meta("slot", slot)
	var sp: Vector3 = L.spawn_at
	w.position = sp
	others[slot] = {"w": w, "data": data, "seat": -1, "room": -1, "tx": sp.x, "tz": sp.z, "yaw": 0.0, "move": 0.0, "away": false}
	L.games.others[slot] = {"data": data, "area": "lounge", "sitting": -1}
	print("ISONET slot %d in: %s" % [slot, nm])
	_own_body(slot, data)


## Their pilot's own body (OwnPilot), if this machine has the same file (CustomPilots.by_md5): their walker in it. Still being
## hashed or read here: looked at again a few times; never found: the stock walker they sent.
func _own_body(slot: int, data: Dictionary, tries := 10) -> void:
	if not others.has(slot) or not is_same(others[slot]["data"], data) or not data.get("look") is Dictionary:
		return
	var own := CustomPilots.path_of(data["look"])
	if own != "":
		var lk: Dictionary = (others[slot]["w"] as IsoWalker).chibi.look.duplicate()
		lk["set4"] = own
		for k in ["set4_skin", "set4_eyes", "set4_suit", "set4_hair_col", "cos"]:  # (as their maker made them, as ChibiLobby.iso_look)
			lk.erase(k)
		(others[slot]["w"] as IsoWalker).chibi.setup(lk)
	elif tries > 0 and CustomPilots.matching(data["look"]):
		get_tree().create_timer(1.5).timeout.connect(_own_body.bind(slot, data, tries - 1))


func _drop(slot: int) -> void:
	var o: Dictionary = others[slot]
	L.drop_walker(o["w"])
	others.erase(slot)
	L.games.others.erase(slot)
	WatchAlong.others.erase(slot)  # (gone from the base: whoever sits there next hasn't picked WATCH)
	L.flow.readies.erase(slot)
	L.flow.pre_ready.erase(slot)


func _away(slot: int) -> void:
	var o: Dictionary = others[slot]
	o["away"] = true
	L.free_seat_of(o["w"])
	o["seat"] = -1
	(o["w"] as IsoWalker).stand_up()
	(o["w"] as IsoWalker).position = Vector3(0, -50, 0)  # (out on the sortie: not about the base)
	L.flow.readies.erase(slot)
	L.flow.pre_ready.erase(slot)


func _back(slot: int) -> void:
	var o: Dictionary = others[slot]
	o["away"] = false
	(o["w"] as IsoWalker).position = Vector3(o["tx"], 0.0, o["tz"])


func _on_host_lost() -> void:
	if not is_inside_tree():
		return
	LogBatch.out("ISO NET the host is lost: to the menu")
	Net.menu_note = Net.reject_reason if Net.reject_reason != "" else "The host left, or the connection was lost."  # (the first: kicked)
	Net.leave()
	get_tree().change_scene_to_file("res://menu.tscn")


func _on_roster() -> void:
	if Net.online() and not _said:
		_hello()
	for s in others.keys():
		if not Net.roster.has(s):
			print("ISONET slot %d left" % s)
			_drop(s)
	var fl = L.flow
	if fl.primed and fl.leader > 0 and fl.leader != Net.my_slot and not Net.roster.has(fl.leader):
		fl.leader = -1  # the leader left: the sortie is scrubbed
		L._prime(false, fl.cfg_ai, true)
	# The host settled my callsign (another lobby pilot held it): my hello again, with it.
	if Pilots.has_pilot() and Net.roster.has(Net.my_slot) and String(Net.roster[Net.my_slot].get("cs", "")) not in ["", _sent_cs]:
		Net.send_lounge("hello", hello_data())


# --- the messages (the old lounge's set: lounge.gd _on_msg) ---

func _on_msg(slot: int, kind: String, data: Dictionary) -> void:
	if slot == Net.my_slot:
		return
	if kind.begins_with("bb_"):  # BETA-BASH (LoungeBetaBash, through IsoGamesHost)
		L.games.bb.on_msg(slot, kind, data)
		return
	if kind.begins_with("pl_"):  # 8-ball (PoolGame)
		PoolGame.route(L.games, slot, kind, data)
		return
	var fl = L.flow
	var board = L.board
	match kind:
		"npc":
			_npc_in(data)
		"cer_req":
			if Net.is_host() and data.get("c") is Dictionary:
				_cer_add(slot, data["c"])
		"cer_go":
			if not Net.is_host() and data.get("list") is Array:
				_cer_start(data["list"], int(data.get("seed", 1)))
		"cer_skip":
			var cn = L.get_node_or_null("AwardsCeremony")
			if cn != null and not Net.is_host():
				cn.net_skip()
		"npc_say":
			var nw := _npc_of(String(data.get("id", "")))
			if nw != null and not Net.is_host():
				nw.say(String(data.get("t", "")).left(200), clampf(float(data.get("s", 0.0)), 0.0, 20.0))
		"hello":
			_terrain(slot, data)
			_spawn(slot, data)
			Net.send_lounge("hi_back", hello_data(), slot)
			OwnPilot.send_face(slot)
			if WatchAlong.wants:
				Net.send_lounge("watching", {"on": true}, slot)
			if Net.is_host():
				if _guest_room(slot, data) or (L.quarters != null and L.quarters.room_everyone()):
					_server_changed()  # (everyone's, theirs too)
				else:
					Net.send_lounge("server", Pilots.server, slot)
				Net.send_lounge("mission", {"id": Game.mission_id, "tv": Terrain.version}, slot)
				if fl.primed:
					Net.send_lounge("prime", _prime_snap(), slot)
			elif fl.primed and fl.is_leader() and (slot == Net.slot_of_peer(1) or bool(others.get(Net.slot_of_peer(1), {}).get("away", false))):
				# (a guest primed it while the host was out on a sortie: no lobby there to hear it, and only the host tells a
				# newcomer what's primed. The Developer 2026-12-16: the friend had one primed, the host came back to an empty
				# board, and the friend's READY flew it alone. The leader tells the host back, and anyone in while it's out.)
				Net.send_lounge("prime", _prime_snap(), slot)
				LogBatch.out("ISONET told slot %d of my primed sortie (%s)" % [slot, Game.mission_id])
			if fl.primed and fl.is_leader() and fl.phase in ["briefing", "launch"]:
				# (docs/MP_AUDIT.md 2: a pilot who joined after the briefing began never heard its phase (sent only as it
				# changes) and couldn't ready up for that sortie. The leader tells the newcomer where it is: it takes a seat
				# and readies as anyone.)
				Net.send_lounge("phase", {"phase": fl.phase}, slot)
		"hi_back":
			_terrain(slot, data)
			_spawn(slot, data)
			if Net.is_host() and (_guest_room(slot, data) or (L.quarters != null and L.quarters.room_everyone())):  # (the host in after them: back from a sortie)
				_server_changed()
		"face":
			OwnPilot.take(slot, data)  # (their pilot's own picture: checked there)
		"livery":
			Net.liveries[slot] = String(data.get("tsf", ""))
		"want_server":
			if Net.is_host():
				Net.send_lounge("server", Pilots.server, slot)
				if Net.role == "host":
					Net.send_lounge("flown", SortiesFlown.wire(), slot)
		"server":
			if not Net.is_host():
				var old: Dictionary = Pilots.server
				Pilots.adopt_server(data)  # (the host's, memory only: never saved here, ours back on leaving)
				Pilots.server_synced(old)
				var f2n := FlightTwo.news_between(old, data)
				if f2n != "":
					L._say("FLIGHT 2", f2n, 9.0)
				_server_shown()
		"claim":
			if Net.is_host() and (Pilots.reclaim(int(data["room"]), data["pilot"], true) if bool(data.get("reclaim", false)) else Pilots.claim(int(data["room"]), data["pilot"])):
				_server_changed()
		"recruit":
			if Net.is_host() and Recruitment.host_request(slot, data, fl.leader) == "":
				_server_changed()
		"kia":
			if Net.is_host():
				Pilots.memorialise(data)
				_server_changed()
		"struck":
			if Net.is_host():
				Pilots.strike_from_roll(data)
				_server_changed()
		"ready", "phase", "countdown", "launch":
			fl.on_msg(slot, kind, data)
		"prime":
			_on_prime(slot, data)
		"watching":  # who of the wing watches the primed custom mission (scripts/watch_along.gd): the board's line only
			WatchAlong.heard(slot, data)
			if is_instance_valid(L.panel) and L.panel.has_meta("board"):
				board.open()
		"wing":  # the leader changed the WING picks (or the FLIGHT CALLSIGN)
			if fl.primed and slot == fl.leader:
				PilotGen.apply_wire(data.get("wing", {}))
				var fl0 := Game.flight_callsign
				board.apply_flight(data.get("flight", Game.flight_callsign))
				if Game.flight_callsign != fl0:
					board.flight_recompile()
				L._reseat_mates()
				if is_instance_valid(L.panel) and L.panel.has_meta("board"):
					board.open()
		"sortie":
			_sortie_left(data)
		"back":
			if others.has(slot) and others[slot]["away"]:
				_back(slot)
		"mission":
			if not Net.is_host():
				_terrain(slot, data)
				board.pick_mission(String(data["id"]))
		"juke":
			L.lmusic.on_juke(data)
		"vend":
			if others.has(slot):
				var it: Array = VEND[clampi(int(data.get("item", 0)), 0, VEND.size() - 1)]
				(others[slot]["w"] as IsoWalker).say("*CLUNK*  %s" % it[0], 3.0)
		"smoke":  # (another pilot's INVENTORY use: a cigarette in the mouth, lit, stubbed out; a drink or a snack)
			if others.has(slot):
				var oc: Chibi = (others[slot]["w"] as IsoWalker).chibi
				var rig = Set4Pilot.holder(oc)
				if rig != null:
					match String(data.get("st", "")):
						"mouth":
							rig.set_smoke("cig", "mouth")
						"light":
							if rig.smoke != null:
								rig.smoke.light()
						"eat":  # (a can or a packet in hand a while)
							rig.set_smoke(String(data.get("k", "can")), "lit", Color.html(String(data.get("col", "#ffffff"))), String(data.get("item", "")))
						_:
							rig.set_smoke("")
		"romance_ask", "romance_reply", "romance_state":
			if L.romance != null:
				L.romance.on_msg(slot, kind, data)
		"follow":
			if L.follow != null:
				L.follow.on_msg(slot, data)


## What's primed here, for a pilot who wasn't there to hear it (no PA call: "snap").
func _prime_snap() -> Dictionary:
	return {"on": true, "id": Game.mission_id, "ai": L.flow.cfg_ai, "snap": true, "leader": L.flow.leader,
		"roll": SortieGen.roll_of(Game.mission_id) if L._is_modular() else {}, "wing": PilotGen.picks_wire(),
		"flight": Game.flight_callsign, "tv": Terrain.version}


## "prime": a sortie primed (or scrubbed) by another pilot; the old lounge's rules (the first stands, only the leader or
## the host scrubs, the story lock).
func _on_prime(slot: int, data: Dictionary) -> void:
	var fl = L.flow
	var on := bool(data["on"])
	if on and fl.primed and fl.leader > 0 and fl.leader != int(data.get("leader", slot)) and Net.roster.has(fl.leader):
		return  # two pilots primed at once: the first one stands
	if not on and fl.primed and slot != fl.leader and slot != Net.slot_of_peer(1) and Net.roster.has(fl.leader):
		return  # only the leader or the host scrubs it
	if on and slot != Net.slot_of_peer(1) and MissionBoard.mission_category(MissionBoard.load_mission(String(data.get("id", "")))) == "story":
		print("STORY LOCK: ignored slot %d priming story mission %s (host only)" % [slot, data.get("id", "")])
		return
	if on and data.get("roll") is Dictionary:
		var bad := SortieGen.roll_issue(String(data.get("id", Game.mission_id)), data["roll"])
		if bad != "":
			LogBatch.out("ISONET refused slot %d's prime of %s: %s" % [slot, String(data.get("id", "")).left(80), bad.left(200)])
			L._say("BASE NETWORK", "Another pilot's mission failed the game's checks, so it wasn't loaded.", 8.0)
			return
	fl.leader = int(data.get("leader", slot)) if on else -1
	_terrain(slot, data)
	L.board.pick_mission(String(data.get("id", Game.mission_id)))
	if on and data.get("roll") is Dictionary:
		SortieGen.set_roll(Game.mission_id, data["roll"])  # (the leader's roll: everyone flies the same sortie)
	if on:
		PilotGen.apply_wire(data.get("wing", {}))
		L.board.apply_flight(data.get("flight", ""))
		L._sortie_compile()
	print("ISONET prime %s from slot %d: %s (leader %d)" % [on, slot, Game.mission_id, fl.leader])
	L._prime(on, bool(data.get("ai", true)), bool(data.get("snap", false)))
	fl.phase_pending()


## A sortie launched: its pilots are gone until they walk back in (their hello); if it was the one primed here, the
## board stands down for whoever stayed.
func _sortie_left(data: Dictionary) -> void:
	var slots: Array = data.get("slots", [])
	if Net.my_slot in slots:
		return
	for s in slots:
		if others.has(s):
			_away(s)
	var fl = L.flow
	if fl.primed and fl.leader in slots:
		fl.leader = -1
		L._prime(false, fl.cfg_ai, true)
		L._say("CAPT. KURENAI  (PA)", "%s is away. The rest of you, stand by." % String(data.get("name", "The sortie")), 5.0)


## TERRAIN VERSIONS: a client flies the host's terrain version (its hello, "mission" and "prime" carry "tv").
func _terrain(slot: int, data: Dictionary) -> void:
	if Net.is_host() or not data.has("tv") or slot != Net.slot_of_peer(1):
		return
	Terrain.set_version(int(data["tv"]))


## Host: the base record changed here: everyone gets it.
func _server_changed() -> void:
	Net.send_lounge("server", Pilots.server)
	_server_shown()


## The base record's news shown: the quarters' doors and names, my room (claimed through the host), the roster.
func _server_shown() -> void:
	if L.quarters != null:
		var had: int = L.quarters._mine
		L.quarters.refresh()
		if L.quarters._mine != had:
			L.quarters._apply_layout()
	if L.board != null and is_instance_valid(L.panel) and L.panel.has_meta("board"):
		L.board.open()


# --- typed chat: Enter, a bubble over the speaker, the chat log ---

func chat_open() -> bool:
	return _chat_edit.visible


func open_chat() -> void:
	_chat_edit.text = ""
	_chat_edit.visible = true
	_chat_edit.grab_focus()


func close_chat() -> void:
	_chat_edit.visible = false
	_chat_edit.release_focus()


func _chat_submit(text: String) -> void:
	close_chat()
	if text.strip_edges() != "":
		Net.send_chat(text)


func _on_chat(slot: int, text: String) -> void:
	var who := "?"
	if slot == Net.my_slot:
		who = _my_name()
		L.say_me(text)
	elif others.has(slot):
		who = String(others[slot]["data"].get("name", "?"))
		(others[slot]["w"] as IsoWalker).say(text)
	elif Net.roster.has(slot):
		who = String(Net.roster[slot]["name"])
	L.games.log_line("%s: %s" % [who, text])
	print("ISONET chat %s: %s" % [who, text])


func _input(e: InputEvent) -> void:
	if not _chat_edit.visible or not (e is InputEventKey and e.pressed and (e as InputEventKey).keycode == KEY_ESCAPE):
		return
	close_chat()
	get_viewport().set_input_as_handled()


## THE BASE'S NPCS ARE THE HOST'S (the Developer 2026-12-02: "base NPC's need syncing to the hosts"; docs/MP_AUDIT.md 2: the
## roster, Yashiro and the cast were simulated on each machine, everyone saw them somewhere else). The host sends where each
## of its walkers that isn't a human is, NPC_RATE times a second those that moved, all of them every NPC_ALL s (a newcomer's):
## "npc" {ids, d: 5 floats each: x, y, z, yaw, 1 sat + 2 legs dangling}. A guest's walker of that id becomes its puppet
## (IsoWalker.pup_set); one the host hasn't (or not yet) lives on by this machine's own life.
const NPC_RATE := 0.2
const NPC_ALL := 3.0
var _npc_t := 0.0
var _npc_all_t := 0.0
var _npc_sent := {}
var _npc_logged := false
func _npc_tick(d: float) -> void:
	if not Net.is_host():
		return
	_npc_t -= d
	_npc_all_t -= d
	if _npc_t > 0.0:
		return
	_npc_t = NPC_RATE
	var all := _npc_all_t <= 0.0
	if all:
		_npc_all_t = NPC_ALL
	var ids := PackedStringArray()
	var fs := PackedFloat32Array()
	for w in L.walkers:
		if not is_instance_valid(w) or w.remote or w.id == "":
			continue
		var e := [snappedf(w.position.x, 0.01), snappedf(w.position.y, 0.01), snappedf(w.position.z, 0.01), snappedf(w.rotation.y, 0.02),
			(1.0 if w.seated else 0.0) + (2.0 if w.chibi.dangle else 0.0)]
		if not all and _npc_sent.get(w.id) == e:
			continue
		_npc_sent[w.id] = e
		ids.append(w.id)
		fs.append_array(PackedFloat32Array(e))
	if not ids.is_empty():
		Net.send_lounge("npc", {"ids": ids, "d": fs})


func _npc_of(id: String) -> IsoWalker:
	if id == "":
		return null
	for w in L.walkers:
		if is_instance_valid(w) and not w.remote and w.id == id:
			return w
	return null


func _npc_in(data: Dictionary) -> void:
	if Net.is_host() or not data.get("ids") is PackedStringArray or not data.get("d") is PackedFloat32Array:
		return
	var ids: PackedStringArray = data["ids"]
	var fs: PackedFloat32Array = data["d"]
	var got := 0
	if fs.size() < ids.size() * 5 or ids.size() > 200:
		return
	for i in ids.size():
		var w := _npc_of(ids[i])
		var o := i * 5
		if w == null or not (is_finite(fs[o]) and is_finite(fs[o + 1]) and is_finite(fs[o + 2]) and is_finite(fs[o + 3])):
			continue
		got += 1
		w.pup_set(Vector3(fs[o], fs[o + 1], fs[o + 2]), fs[o + 3], (int(fs[o + 4]) & 1) != 0, (int(fs[o + 4]) & 2) != 0)
	if not _npc_logged and ids.size() > 1:
		_npc_logged = true
		LogBatch.out("NPC SYNC: the host's %d NPCs, %d of them here as its puppets" % [ids.size(), got])


## THE AWARD CEREMONY, ONLINE (the Developer 2026-12-02: "let others see the award ceremony for someone, and merge them if
## multiple awards for multiple players"; scripts/awards_ceremony.gd). A pilot home with a commendation asks the host
## ("cer_req"); the host waits for the rest of the sortie to walk in (nobody still away, CER_MIN s at least, CER_MAX at most)
## and calls one ceremony for all of them ("cer_go": the list, a seed for the lines), which every machine in the base plays.
## One at a time: more that come while it runs wait for the next.
const CER_MIN := 3.0
const CER_MAX := 25.0
var _cer_wait: Array = []
var _cer_t := 0.0
func ceremony_request(c: Dictionary) -> void:
	if Net.is_host():
		_cer_add(Net.my_slot, c)
	else:
		Net.send_lounge("cer_req", {"c": c}, Net.slot_of_peer(1))


func _cer_add(slot: int, c: Dictionary) -> void:
	if Awards.def(String(c.get("id", ""))).is_empty() or var_to_bytes(c).size() > 4096:
		return  # (not an award this game knows, or not a ceremony's worth of data)
	for en in _cer_wait:
		if int(en["slot"]) == slot:
			return
	if _cer_wait.is_empty():
		_cer_t = 0.0
	_cer_wait.append({"slot": slot, "c": c})
	LogBatch.out("CEREMONY asked for slot %d (%s): %d waiting" % [slot, c.get("id", "?"), _cer_wait.size()])


## (tests, --cer-net-test: 6 s after another pilot is in the base, this machine's pilot asks for a ceremony of the first
## commendation there is, as if home with one: two machines with it = a merged one)
var _cer_test := "--cer-net-test" in OS.get_cmdline_user_args()
var _cer_test_t := 0.0
func _cer_tick(d: float) -> void:
	if _cer_test and not others.is_empty():
		_cer_test_t += d
		if _cer_test_t > 6.0:
			_cer_test = false
			for aid in Awards.defs():
				if String(Awards.def(aid).get("kind", "")) == "commendation":
					ceremony_request({"id": aid, "mission": "OPERATION: TEST", "kills": 40 + Net.my_slot, "lasers": 3, "fallen": [], "x": 2.0,
						"rank": "2ND LT.", "name": "TEST %d" % Net.my_slot, "cs": "TEST", "came_home": []})
					break
	if not Net.is_host() or _cer_wait.is_empty():
		return
	_cer_t += d
	var away := false
	for s in others:
		away = away or bool(others[s]["away"])
	if _cer_t < CER_MIN or (away and _cer_t < CER_MAX) or L.get_node_or_null("AwardsCeremony") != null:
		return
	var list := _cer_wait.duplicate(true)
	_cer_wait.clear()
	list.sort_custom(func(a, b): return int(a["slot"]) < int(b["slot"]))
	var seed_n := (randi() % 2000000000) + 1
	Net.send_lounge("cer_go", {"list": list, "seed": seed_n})
	_cer_start(list, seed_n)


func _cer_start(list: Array, seed_n: int) -> void:
	if list.is_empty() or L.get_node_or_null("AwardsCeremony") != null:
		return
	var clean: Array = []
	for en in list:
		if en is Dictionary and en.get("c") is Dictionary and not Awards.def(String((en["c"] as Dictionary).get("id", ""))).is_empty():
			clean.append({"slot": int(en.get("slot", -1)), "c": en["c"]})
	if clean.is_empty():
		return
	L.add_child(AwardsCeremony.new(L, clean[0]["c"], clean, seed_n))
