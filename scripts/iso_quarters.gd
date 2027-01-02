class_name IsoQuarters
extends Node
## THE QUARTERS in the iso base (the lounge port, phase 7: docs/lobby_iso_port_plan.md): the eight bedrooms off the
## corridor (data/iso_rooms/bedroom<k>.json: quarters 01-08, the base record's first eight rooms, Pilots.server).
##   * Doors: a free room's and your own open for you; another pilot's stay shut; a fallen pilot's room is SEALED
##     (shut, a memorial left on the floor outside). The corridor's floor stencils name each room and who holds it.
##   * Claim: E at a free room's desk or its door (the host writes the record; a client asks the host, as in the old lounge).
##     None free: whoever's here without a room is given one of somebody who isn't (room_everyone).
##   * Your room: the desk's CRT is TSF-NET with the COMMISSARY (furniture for your room, bought with chits from the
##     bedroom save, user://bedroom.json, shared with the old lounge's bedroom); the wardrobe the WARDROBE; the card
##     box your BETA-BASH binder.
##   * EDIT MODE (B in your room): click a piece to pick it up, it follows the mouse (snapped to 25 cm), R turns it,
##     click to put it down (inside the room, clear of the other pieces and the doorway), Delete puts it in storage;
##     the bar at the bottom is storage (click one to take it out). B / Esc leaves. Your layout: the save's "iso".
##   * THE RADIO (2026-11-07, bought at the COMMISSARY): E switches it on / off (saved, "radio_on"); on, it plays the
##     radio station (RadioStation: Beta Late Than Never) through a small speaker while you're in your room, live off
##     the clock so it's always mid-show. Only on your own machine: visitors don't hear it.
##   * THE WALL (phase 9): four places on your room's back wall for posters and wall pieces, the old bedroom's (the save's
##     hub "posters": the same four, so both lobbies show the same wall); in edit mode click a frame to change it (the
##     posters and pieces you own, then bare). The COMMISSARY sells posters again.

const SAVE := "user://bedroom.json"
const CAT := "res://data/bedroom_catalog.json"
const Gear = preload("res://scripts/commissary_gear.gd")
const SidearmT = preload("res://scripts/sidearm.gd")  # (the EQUIPMENT tab's SIDEARMS: list item 33)
const ITEMS := "res://assets/lounge/bedroom/items/%s.glb"
const MEMORIAL := "res://assets/iso/props/memorial.glb"
const SNAP := 0.25
const DOOR_KEEP := 1.1  # m in from the south wall, the doorway's x span: kept clear
const WALL_DIR := "res://assets/lounge/hub_bedroom/"  # (the wall's pictures: items/<id>.png pieces, posters/<id>.png)
const WALL_X := [0.95, 2.15, 4.6, 5.45]  # m along the back wall: the four places (the lamp's at 3.4)
const WALL_Y := 1.6
const WALL_H := 0.8  # m: a picture's height on the wall
const KEEP_FREE := 2  # rooms the roster's AI pilots leave free for the humans (Pilots.house_roster)

var L  # the iso base (scripts/chibi_lobby.gd)
var bedrooms := {}  # k -> IsoRoom
var cat: Dictionary
var save: Dictionary
var save_path := SAVE
var editing := false
var _held: Node3D  # the piece in hand (edit mode)
var _held_from := Transform3D.IDENTITY
var _grab := Vector3.ZERO  # from where the mouse points on the floor to the piece in hand: it stays under the mouse where you took hold
var _held_was_stored := false
var _memorials := {}  # k -> Node3D
var _stencils := {}  # k -> Label3D (the corridor's floor name)
var _bar: HBoxContainer
var _help: Label
var _mine := 0  # my room's number (0: none)
var _frames: Array = []  # [MeshInstance3D, place index] on my room's back wall
var _radio: AudioStreamPlayer  # the bedroom radio's sound (RADIO_BUS), faded in while you're in your room with it on
var _radio_gate := -60.0
const RADIO_DB := -10.0
const RADIO_BUS := "BedRadio"


func _init(lobby) -> void:
	L = lobby
	name = "IsoQuarters"


func _ready() -> void:
	cat = Mods.read_json(CAT)
	for ir in L.rooms:
		if ir.data.has("bedroom"):
			bedrooms[int(ir.data["bedroom"])] = ir
	_load()
	_radio = AudioStreamPlayer.new()
	_radio.bus = _radio_bus()
	_radio.volume_db = -80.0
	_radio.finished.connect(func(): RadioStation.tune(_radio))  # (an episode ended: the next)
	add_child(_radio)
	_bar = HBoxContainer.new()
	_bar.add_theme_constant_override("separation", 6)
	_bar.visible = false
	L._ui.add_child(_bar)
	_help = L._label("EDIT MODE:  click a piece to pick it up, click to put it down   R turn   Delete store   click the wall: a poster   B / Esc done", 16, Color(1, 0.85, 0.5))
	_help.position = Vector2(16, 76)
	_help.visible = false
	L._ui.add_child(_help)
	if Pilots.house_roster(bedrooms.keys(), KEEP_FREE) and Net.is_host():
		Net.send_lounge("server", Pilots.server)
	for k in bedrooms:  # (E at a door: a free one claimed, a sealed one cleared out and taken: a use point in the corridor, by the memorial)
		var ir: IsoRoom = bedrooms[k]
		var p := _outside(ir)
		L._uses.append([p, "reclaim", L._room_at(p), Rect2(p.x - 0.7, p.z - 0.7, 1.4, 1.4), null, {"bedroom": k}])
	refresh()
	_apply_layout()


# --- the record: who holds which room ---

func state(k: int) -> Dictionary:
	return Pilots.server["rooms"].get(str(k), {"pilot": "", "state": "free"})


func mine(k: int) -> bool:
	var st := state(k)
	return Pilots.has_pilot() and String(st["state"]) == "claimed" and String(st.get("id", "")) == String(Pilots.me.get("id", "x"))


func title(k: int) -> String:
	var st := state(k)
	match String(st["state"]):
		"claimed":
			return "QUARTERS %02d  -  %s" % [k, "YOU" if mine(k) else String(st.get("pilot", "?")).to_upper()]
		"sealed":
			return "QUARTERS %02d  -  %s  (SEALED)" % [k, String(st.get("pilot", "?")).to_upper()]
	return "QUARTERS %02d  -  FREE" % k


## Host or solo: with no room free, whoever's here without one is given an AI pilot's or an absent one's; hosting, a free one too (Pilots.room_everyone). True if the record
## changed: the guests need it sent.
func room_everyone() -> bool:
	var guests := []
	var here := []
	if Net.role == "host":
		for s in Net._announced:
			here.append_array(Net._announced[s])
		if L.net != null:
			for s in L.net.others:
				var d: Dictionary = L.net.others[s]["data"]
				var id := String(d.get("id", ""))
				if id in Net._announced.get(s, []) and int(Net._announced_by.get(id, s)) == s:  # (NET_RULES 4: their own pilot only)
					guests.append({"name": String(d.get("name", "?")), "id": id})
	return Pilots.room_everyone(bedrooms.keys(), guests, here, Net.role == "host")


## The doors and the corridor's names from the record; a memorial outside each sealed room.
func refresh() -> void:
	if room_everyone() and Net.is_host():
		Net.send_lounge("server", Pilots.server)
	_mine = 0
	for k in bedrooms:
		var ir: IsoRoom = bedrooms[k]
		var st := String(state(k)["state"])
		if mine(k):
			_mine = k
		var lock := st == "sealed" or (st == "claimed" and not mine(k))
		for dd in ir.doors:
			for ch in dd.get("chevrons", []):
				(ch as Node3D).visible = not lock
			if bool(dd["locked"]) != lock:
				dd["locked"] = lock
				var c: Vector3 = ir.position + (dd["centre"] as Vector3)
				L.nav_refresh(Rect2(c.x - 1.0, c.z - 1.2, 2.0, 2.4))
		if _stencils.has(k):
			(_stencils[k] as Label3D).text = title(k)
		if st == "sealed" and not _memorials.has(k) and ResourceLoader.exists(MEMORIAL):
			var m: Node3D = (load(MEMORIAL) as PackedScene).instantiate()
			m.position = _outside(ir)
			m.rotation.y = 0.0 if ir.doors[0].get("side", "") == "s" else -PI * 0.5
			L.add_child(m)
			_memorials[k] = m
		elif st != "sealed" and _memorials.has(k):
			(_memorials[k] as Node).queue_free()
			_memorials.erase(k)


## Just outside room ir's door in the corridor, against the wall past the frame: where a sealed room's memorial lies.
func _outside(ir: IsoRoom) -> Vector3:
	var c: Vector3 = ir.position + (ir.doors[0]["centre"] as Vector3)
	if ir.doors[0].get("side", "") == "s":  # (the hub's bedrooms: the door on the wing corridor's north wall)
		return c + Vector3(1.3, 0, 0.32)
	return c + Vector3(-0.32, 0, 1.3)


## Is room k sealed (a fallen pilot's)?
func sealed(k: int) -> bool:
	return String(state(k)["state"]) == "sealed"


## A claimed room nobody of mine holds, and I'm a pilot who could take it.
func _orphan_ok(k: int) -> bool:
	return Pilots.orphan_room(k) and Pilots.has_pilot() and not Pilots.is_stand_in()


## Is room k's door shut to me because another pilot holds it (claimed, not mine)? Its E says so (a nobody's room offers a clear-out).
func shut_to_me(k: int) -> bool:
	return String(state(k)["state"]) == "claimed" and not mine(k)


## Does room k's door offer anything at E (ChibiLobby._use_dist)? A free room's CLAIM and a sealed one's CLEAR OUT, to a pilot who
## could take it; another pilot's says so. (NDIV-33: a FREE room's door said nothing, only its desk inside could claim it, while every
## taken door had something to say: a pilot new to the iso base found no way to take a room marked FREE.)
func door_offer(k: int) -> bool:
	return (String(state(k)["state"]) in ["free", "sealed"] and Pilots.has_pilot() and not Pilots.is_stand_in()) or shut_to_me(k)


## The corridor's floor stencil for room k (ChibiLobby's signs hand it over).
func set_stencil(k: int, l: Label3D) -> void:
	_stencils[k] = l
	l.text = title(k)
	l.font_size = 40


## The bedroom she's in, or 0.
func room_here() -> int:
	var ir: IsoRoom = L.room
	return int(ir.data.get("bedroom", 0)) if ir != null else 0


# --- E at a bedroom's desk / wardrobe / card box ---

func use_label(kind: String, k := 0) -> String:
	if kind == "reclaim":  # (k: the room's number, from the use point by its door)
		if shut_to_me(k):
			return "QUARTERS %02d: ITS PILOT ISN'T ON THE BASE. CLEAR IT OUT?" % k if _orphan_ok(k) else "QUARTERS %02d: ANOTHER PILOT'S ROOM." % k
		if String(state(k)["state"]) == "free":
			return "CLAIM QUARTERS %02d" % k
		return "CLEAR OUT QUARTERS %02d  (in memory of %s)" % [k, String(state(k).get("pilot", "?")).to_upper()]
	k = room_here()
	match kind:
		"desk":
			if String(state(k)["state"]) == "free" and Pilots.has_pilot() and not Pilots.is_stand_in():
				return "CLAIM QUARTERS %02d" % k
			return "COMPUTER (TSF-NET, the COMMISSARY: %d credits)" % int(save["credits"]) if mine(k) else "DESK"
		"wardrobe":
			return "WARDROBE" if mine(k) else "WARDROBE (not yours)"
		"cardbox":
			return "BETA-BASH CARDS" if mine(k) else "CARD BOX"
		"radio":
			return ("RADIO: switch off" if bool(save.get("radio_on", false)) else "RADIO: switch on (%s)" % RadioStation.NAME) if mine(k) else "RADIO"
	return kind.to_upper()


func use(kind: String, k := 0) -> void:
	if kind == "reclaim":
		if shut_to_me(k) and not _orphan_ok(k):
			L._say("QUARTERS", "Quarters %02d: another pilot's room." % k, 2.5)
			return
		claim(k, String(state(k)["state"]) != "free")
		return
	k = room_here()
	match kind:
		"desk":
			if String(state(k)["state"]) == "free":
				claim(k)
			elif mine(k):
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				var t := TsfNet.new()
				t.set_meta("closable", true)
				t.shop = self
				L._ui.add_child(t)
				L.panel = t
				t.closed.connect(func():
					t.queue_free()
					L.panel = null)
			else:
				L._say("QUARTERS", "Someone else's desk. Leave it be.", 2.5)
		"wardrobe":
			if not mine(k):
				L._say("QUARTERS", "That's not your locker.", 2.5)
				return
			var p: Control = L._panel("WARDROBE  /  衣装", true)
			var box: VBoxContainer = p.get_meta("box")
			if L.swappable(Pilots.me.get("look", {})):  # (the base outfit: casual or hardsuit, the lobby's change_outfit)
				var row := HBoxContainer.new()
				var lab := Label.new()
				lab.text = "WEAR ABOUT THE BASE:"
				lab.add_theme_font_override("font", Game.font)
				row.add_child(lab)
				for o in ["casual", "hardsuit"]:
					var b := Button.new()
					b.text = "CASUAL CLOTHES" if o == "casual" else "HARDSUIT"
					b.add_theme_font_override("font", Game.font)
					b.toggle_mode = true
					b.button_pressed = L.base_outfit(Pilots.me.get("look", {})) == o
					b.pressed.connect(func():
						L.change_outfit(o)
						for c in box.get_children():
							if c is Wardrobe:
								(c as Wardrobe)._refresh()  # (the preview in the clothes you just put on)
						for c in row.get_children():
							if c is Button:
								(c as Button).button_pressed = c == b)
					row.add_child(b)
				box.add_child(row)
			var w := Wardrobe.new()
			w.closed.connect(L._close_panel)
			w.applied.connect(func():
				L._say("WARDROBE", "Saved to your pilot's record.", 2.5)
				L.wear_pilot()  # (her new look about the base)
				L.renamed())  # (online: the others see it)
			box.add_child(w)
		"cardbox":
			if mine(k):
				L.games._open_cards()
			else:
				L._say("QUARTERS", "Someone else's cards.", 2.5)
		"radio":
			if not mine(k):
				L._say("QUARTERS", "Someone else's radio.", 2.5)
				return
			save["radio_on"] = not bool(save.get("radio_on", false))
			_write()
			if save["radio_on"]:
				RadioStation.tune(_radio)
				_radio_gate = maxf(_radio_gate, -18.0)  # (a click on: up quick, not the walk-in fade)
			L._say("RADIO", "...you're listening to %s." % RadioStation.NAME if save["radio_on"] else "Click. Quiet again.", 2.5)


## The radio's sound: on, owned and placed, and you in your room with it, it fades up; out of the room it fades and stops
## (back in, it's tuned again: live, so the show has gone on without you).
func _process(dt: float) -> void:
	if _radio == null:
		return
	var placed := false
	if _mine != 0 and bool(save.get("radio_on", false)):
		for n in (bedrooms[_mine] as IsoRoom).props:
			if String(n.get_meta("item", "")) == "radio" and not _stored(n):
				placed = true
	var want := 0.0 if placed and room_here() == _mine else -60.0
	_radio_gate = move_toward(_radio_gate, want, 45.0 * dt)
	if _radio_gate > -60.0 and not _radio.playing:
		RadioStation.tune(_radio)
	elif _radio_gate <= -60.0 and _radio.playing:
		_radio.stop()
	_radio.volume_db = RADIO_DB + _radio_gate
	if _radio.playing and Game.voice_heard():
		MyMusic.give_way()  # (the player's own music waits while it's on)


## The radio's speaker, made once: a small cabinet's band, a little grit, a bedroom's short reverb.
static func _radio_bus() -> String:
	if AudioServer.get_bus_index(RADIO_BUS) >= 0:
		return RADIO_BUS
	AudioServer.add_bus()
	var bi := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bi, RADIO_BUS)
	AudioServer.set_bus_send(bi, Game.voice_bus())  # (the bedroom radio plays only the radio show) (VOICE ACTING: muted with the setting)
	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 220.0
	AudioServer.add_bus_effect(bi, hp)
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 5000.0
	AudioServer.add_bus_effect(bi, lp)
	var dist := AudioEffectDistortion.new()
	dist.mode = AudioEffectDistortion.MODE_OVERDRIVE
	dist.drive = 0.1
	dist.post_gain = -2.0
	AudioServer.add_bus_effect(bi, dist)
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.2
	rv.damping = 0.7
	rv.dry = 0.85
	rv.wet = 0.15
	AudioServer.add_bus_effect(bi, rv)
	return RADIO_BUS


## Claim free room k (`reclaim`: a sealed one, cleared out first): the host writes the record (solo: this machine), a
## client asks the host.
func claim(k: int, reclaim := false) -> void:
	if not Pilots.has_pilot() or Pilots.is_stand_in():
		L._say("QUARTERS", "候補生は訓練生宿舎へ。\nCadets bunk in the training barracks. (Rooms come with your own pilot, after the prologue.)", 4.0)
		return
	var p := {"name": Pilots.me["name"], "id": Pilots.me["id"]}
	if Net.is_host() or not Net.online():
		if Pilots.reclaim(k, p) if reclaim else Pilots.claim(k, p):
			Net.send_lounge("server", Pilots.server)
			L._say("QUARTERS", ("Quarters %02d cleared out. They're yours now. B to rearrange." if reclaim else "Quarters %02d are yours now. B to rearrange.") % k, 3.5)
	else:
		Net.send_lounge("claim", {"room": k, "pilot": p, "reclaim": reclaim}, Net.lobby_slot_of_host())
	refresh()
	_apply_layout()


# --- the save: chits, what you own, your room's layout ---

func _load() -> void:
	if Pilots._testing:
		save_path = Crash.test_path("test_bedroom.json")  # (tests never touch the real save)
	var j = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if j is Dictionary:
		save = j
	else:
		var owned := []
		for kk in ["furniture", "rugs", "posters"]:
			for id in cat[kk]:
				if bool(cat[kk][id].get("default", false)):
					owned.append(id)
		save = {"credits": int(cat["start_credits"]), "owned": owned}
	if not save.has("credits"):
		save["credits"] = int(cat["start_credits"])
	if not save.has("owned"):
		save["owned"] = []


func _write() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(save, " "))


## My room's pieces: the room's issue furniture moved / stored as saved, and anything bought added.
func _apply_layout() -> void:
	if _mine == 0:
		return
	var ir: IsoRoom = bedrooms[_mine]
	var lay: Dictionary = save["iso"] if save.get("iso") is Dictionary else {}  # (a null in a player's save: NDIV-63)
	var have := {}
	for n in ir.props:
		if n.has_meta("item"):
			have[String(n.get_meta("item"))] = n
	for i in ir.props.size():
		var e: Dictionary = ir.data["props"][i]
		if e.has("item"):
			ir.props[i].set_meta("item", String(e["item"]))
			have[String(e["item"])] = ir.props[i]
	for id in save["owned"]:
		if cat["furniture"].has(id) and not have.has(id) and ResourceLoader.exists(ITEMS % id):
			var n: Node3D = (load(ITEMS % id) as PackedScene).instantiate()
			n.set_meta("item", String(id))
			_store(n, true)  # (bought: in storage till it's placed)
			ir.add_child(n)
			IsoRoom.crisp(n)
			ir.props.append(n)
			L.add_prop(ir, n, String(cat["furniture"][id].get("use", "")))
			have[id] = n
	for id in have:
		var n: Node3D = have[id]
		if lay.has(id):
			var v = lay[id]
			var sz: Array = ir.data["size"]
			if v is Array and (float(v[0]) > float(sz[0]) - 0.2 or float(v[1]) > float(sz[1]) - 0.2):
				v = null  # (laid out in the old 6 x 4 room: outside the hub's 4 x 6 one, back to its issue place)
			if v is Array:
				_store(n, false)
				n.position = Vector3(float(v[0]), 0, float(v[1]))
				n.rotation.y = deg_to_rad(float(v[2]))
			elif v != null:
				_store(n, true)
		L.refit_prop(n)
	L.nav_refresh(Rect2(ir.position.x, ir.position.z, float(ir.data["size"][0]), float(ir.data["size"][1])))
	_hang()


# --- THE WALL: posters and wall pieces ---

func _wall_list() -> Array:
	if not save.has("hub"):
		save["hub"] = {}
	var posters: Array = save["hub"].get("posters", ["f22", "", "corkboard", ""])
	while posters.size() < WALL_X.size():
		posters.append("")
	return posters


func _wall_tex(pid: String) -> String:
	if pid == "":
		return ""
	var path := WALL_DIR + ("items/%s.png" if LoungeBedroom.WALL.has(pid) else "posters/%s.png") % pid
	return path if ResourceLoader.exists(path) else ""


## My room's four places, from the save: each a picture on the wall (an empty place: nothing; in edit mode a faint frame).
func _hang() -> void:
	for f in _frames:
		(f[0] as Node).queue_free()
	_frames.clear()
	if _mine == 0:
		return
	var ir: IsoRoom = bedrooms[_mine]
	var posters := _wall_list()
	for i in WALL_X.size():
		var path := _wall_tex(String(posters[i]))
		var mi := MeshInstance3D.new()
		var qm := QuadMesh.new()
		var m := StandardMaterial3D.new()
		m.roughness = 1.0
		m.metallic_specular = 0.1
		if path != "":
			var tex: Texture2D = load(path)
			qm.size = Vector2(WALL_H * tex.get_width() / float(tex.get_height()), WALL_H)
			m.albedo_texture = tex
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		else:
			qm.size = Vector2(0.6, WALL_H)
			m.albedo_color = Color(1, 0.85, 0.5, 0.25)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mi.mesh = qm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(float(WALL_X[i]), WALL_Y, 0.016)
		mi.visible = path != "" or editing
		ir.add_child(mi)
		_frames.append([mi, i])


## Edit mode, a click on the back wall: the place there changes to the next poster / piece you have that isn't up.
func _click_wall(mp: Vector2) -> bool:
	if _mine == 0:
		return false
	var ir: IsoRoom = bedrooms[_mine]
	var cam: Camera3D = L.cam
	var o := cam.project_ray_origin(mp)
	var dir := cam.project_ray_normal(mp)
	var wz := ir.position.z + 0.016
	if absf(dir.z) < 1e-4:
		return false
	var hit := o + dir * ((wz - o.z) / dir.z)
	for f in _frames:
		var mi: MeshInstance3D = f[0]
		var sz: Vector2 = (mi.mesh as QuadMesh).size
		var c := ir.position + mi.position
		if absf(hit.x - c.x) <= sz.x * 0.5 + 0.05 and absf(hit.y - c.y) <= sz.y * 0.5 + 0.05:
			_cycle(int(f[1]))
			return true
	return false


func _cycle(i: int) -> void:
	var posters := _wall_list()
	var owned: Array = save["owned"]
	var choices: Array = ["f22", "corkboard"] + ["shelf", "shelf2"].filter(func(id): return owned.has(id)) + (cat["posters"] as Dictionary).keys().filter(func(id): return owned.has(id))
	var mine_p := choices.filter(func(id): return id == posters[i] or not (id in posters))
	var k := mine_p.find(String(posters[i]))
	posters[i] = "" if mine_p.is_empty() or k == mine_p.size() - 1 else String(mine_p[k + 1])
	save["hub"]["posters"] = posters
	_write()
	_hang()
	L._say("THE WALL", String(LoungeBedroom.WALL.get(posters[i], cat["posters"].get(posters[i], {}).get("name", "(left bare)"))), 1.6)


func _save_layout() -> void:
	var ir: IsoRoom = bedrooms[_mine]
	var lay := {}
	for n in ir.props:
		if n.has_meta("item"):
			lay[String(n.get_meta("item"))] = [snappedf(n.position.x, 0.01), snappedf(n.position.z, 0.01), roundi(rad_to_deg(n.rotation.y))] if not _stored(n) else "stored"
	save["iso"] = lay
	_write()


# --- the COMMISSARY (TsfNet's shop hook): posters and furniture for your room, and CLOTHING (the WARDROBE's items, 2026-12-17) ---

func shop_items() -> Array:
	var out := []
	for id in cat["posters"]:  # (THE WALL's)
		var pt: Dictionary = cat["posters"][id]
		var pp := int(pt.get("price", 0))
		out.append({"id": id, "name": String(pt["name"]), "cat": "POSTERS", "price": pp, "owned": (save["owned"] as Array).has(id),
			"can": pp <= int(save["credits"]), "thumb": WALL_DIR + "posters/%s.png" % id, "note": String(pt.get("note", ""))})
	for id in cat["furniture"]:
		if not ResourceLoader.exists(ITEMS % id):
			continue
		var it: Dictionary = cat["furniture"][id]
		var price := int(it.get("price", 0))
		out.append({"id": id, "name": String(it["name"]), "cat": "FURNITURE", "price": price, "owned": (save["owned"] as Array).has(id),
			"can": price <= int(save["credits"]), "thumb": "res://assets/lounge/bedroom/items/%s.png" % id, "note": String(it.get("note", ""))})
	for slot in Cosmetics.SLOTS:  # (its own tab; owned = the account's, as the WARDROBE reads it)
		for c in Cosmetics.by_slot(slot):
			var cid := String(c["id"])
			var cp := Cosmetics.price(cid)
			out.append({"id": "cos:" + cid, "name": String(c["name"]), "tab": "CLOTHING", "cat": Cosmetics.slot_name(slot), "price": cp, "owned": Cosmetics.owned(cid),
				"can": cp <= int(save["credits"]), "thumb": "res://assets/wardrobe/thumbs/%s.png" % cid, "square": true, "note": Set4Pilot.FIT.made_for(c) + Set4Pilot.FIT.how_worn(c) + String(c.get("desc", ""))})
	out.append(Gear.listing(cat, save))
	out.append_array(SidearmT.listings(int(save["credits"])))
	return out


func shop_credits() -> int:
	return int(save["credits"])


func shop_buy(id: String) -> bool:
	if id == Gear.WEEV:
		return Gear.buy(cat, save, save_path)
	if id.begins_with("cos:"):
		return _buy_clothing(id.substr(4))
	if id.begins_with(SidearmT.UNLOCK):
		return _take_sidearm(id.substr(SidearmT.UNLOCK.length()))
	var poster: bool = cat["posters"].has(id)
	var it: Dictionary = cat["posters" if poster else "furniture"].get(id, {})
	var price := int(it.get("price", 0))
	if it.is_empty() or (save["owned"] as Array).has(id) or price > int(save["credits"]):
		return false
	save["credits"] = int(save["credits"]) - price
	save["owned"].append(id)
	_write()
	_apply_layout()
	L._say("COMMISSARY", "Bought: %s.\n%s" % [it["name"], "Hang it: B in your room, click a place on the wall." if poster else "It's in storage: B in your room to place it."], 3.0)
	return true


func _buy_clothing(cid: String) -> bool:
	var price := Cosmetics.price(cid)
	if price > int(save["credits"]):
		return false
	if not Cosmetics.buy(cid):
		if price > 0 and not Cosmetics.owned(cid):  # (a mod's, with no model that can be worn)
			L._say("COMMISSARY", "%s can't be worn: a mistake in its mod.\nMODS says which. Nothing was paid." % String(Cosmetics.item(cid)["name"]), 4.0)
		return false
	save["credits"] = int(save["credits"]) - price
	_write()
	L._say("COMMISSARY", "Bought: %s.\nIt's in the wardrobe in your room." % String(Cosmetics.item(cid)["name"]), 3.0)
	return true


## A sidearm bought (its credits from this save) or, owned, carried from the next sortie (SidearmT.take).
func _take_sidearm(sid: String) -> bool:
	var paid := SidearmT.take(sid, int(save["credits"]))
	if paid < 0:
		return false
	if paid > 0:
		save["credits"] = int(save["credits"]) - paid
		_write()
	L._say("COMMISSARY", "%s: %s.\nYou carry it out of the machine." % ["Bought" if paid > 0 else "Carried", String(SidearmT.item(sid)["name"])], 3.0)
	return true


# --- EDIT MODE ---

func can_edit() -> bool:
	return _mine != 0 and room_here() == _mine and L.seat < 0 and L.panel == null


func toggle_edit() -> void:
	if editing:
		if _held != null:
			_drop_back()
		editing = false
		_bar.visible = false
		_help.visible = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_save_layout()
		_hang()
		return
	if not can_edit():
		return
	editing = true
	_help.visible = true
	_fill_bar()
	_hang()  # (the empty places shown as faint frames)


func _fill_bar() -> void:
	for c in _bar.get_children():
		c.queue_free()
	var ir: IsoRoom = bedrooms[_mine]
	var any := false
	for n in ir.props:
		if n.has_meta("item") and _stored(n):
			var id := String(n.get_meta("item"))
			_bar.add_child(L._button("STORAGE: " + String(cat["furniture"].get(id, {}).get("name", id)), _take_out.bind(n)))
			any = true
	if not any:
		_bar.add_child(L._label("(storage empty)", 14, Color(0.7, 0.75, 0.8)))
	_bar.visible = true
	var vs: Vector2 = L.get_viewport().get_visible_rect().size
	_bar.position = Vector2(16, vs.y - 52)


func _take_out(n: Node3D) -> void:
	if _held != null:
		return
	_store(n, false)
	_held = n
	_held_from = n.transform
	_grab = Vector3.ZERO
	_held_was_stored = true
	_fill_bar()


func _drop_back() -> void:
	if _held_was_stored:
		_store(_held, true)
	else:
		_held.transform = _held_from
	L.refit_prop(_held)
	_held = null


## Where the mouse points on the floor (world).
func _floor_at(mp: Vector2) -> Vector3:
	var cam: Camera3D = L.cam
	var o := cam.project_ray_origin(mp)
	var dir := cam.project_ray_normal(mp)
	if absf(dir.y) < 1e-4:
		return Vector3.INF
	var t := -o.y / dir.y
	return o + dir * t


## The piece whose picture is under the mouse, the nearest one; null: none. `solid`: on the piece itself, else anywhere in the box
## round it. (It went by the floor under the mouse: a click on anything but a piece's feet missed it, a player's report on 0.7.11.)
func _piece_at(mp: Vector2, solid: bool) -> Node3D:
	var cam: Camera3D = L.cam
	var o := cam.project_ray_origin(mp)
	var dir := cam.project_ray_normal(mp)
	var best: Node3D = null
	var bd := INF
	for n in (bedrooms[_mine] as IsoRoom).props:
		if not n.has_meta("item") or _stored(n):
			continue
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null:
				continue
			var inv := mi.global_transform.affine_inverse()
			var lo := inv * o
			var ld := (inv.basis * dir).normalized()
			var hit = null
			if not solid:
				hit = mi.get_aabb().intersects_ray(lo, ld)
			else:
				var tm := mi.mesh.generate_triangle_mesh()
				var got := tm.intersect_ray(lo, ld) if tm != null else {}
				hit = got.get("position")
			if hit != null:
				var d := o.distance_to(mi.global_transform * (hit as Vector3))
				if d < bd:
					bd = d
					best = n
	return best


## Does piece n fit where it is: inside the room, clear of the doorway and the other pieces?
func _fits(n: Node3D) -> bool:
	var ir: IsoRoom = bedrooms[_mine]
	var sz: Array = ir.data["size"]
	var room := Rect2(ir.position.x + 0.05, ir.position.z + 0.05, float(sz[0]) - 0.1, float(sz[1]) - 0.1)
	var fp: Rect2 = L.prop_foot(n)
	if not room.encloses(fp):
		return false
	var door := Rect2(ir.position.x + 1.0, ir.position.z + float(sz[1]) - DOOR_KEEP, 2.0, DOOR_KEEP)
	if fp.intersects(door):
		return false
	for m in ir.props:
		if m != n and not _stored(m) and fp.grow(-0.02).intersects(L.prop_foot(m)):
			return false
	return true


func _input(ev: InputEvent) -> void:
	if XinbaMake.board_open():
		return
	if not editing:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).physical_keycode
		if (ev as InputEventKey).keycode == KEY_DELETE:
			k = KEY_DELETE  # (the number pad's Del too, as the BUG NOTE reads it)
		match k:
			KEY_R:
				if _held != null:
					_held.rotation.y += PI * 0.5
					get_viewport().set_input_as_handled()
			KEY_DELETE, KEY_BACKSPACE:
				if _held != null:
					_store(_held, true)
					L.refit_prop(_held)
					_held = null
					_fill_bar()
				elif k == KEY_DELETE:
					L._say("QUARTERS", "Pick a piece up first, then Delete stores it.", 2.5)
				get_viewport().set_input_as_handled()  # (in here Delete is the storage's, never the BUG NOTE's)
			KEY_ESCAPE, KEY_B:
				toggle_edit()
				get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion and _held != null:
		var p := _floor_at((ev as InputEventMouseMotion).position)
		if p != Vector3.INF:
			var ir: IsoRoom = bedrooms[_mine]
			_held.position = Vector3(snappedf(p.x + _grab.x - ir.position.x, SNAP), 0, snappedf(p.z + _grab.z - ir.position.z, SNAP))
			_tint(_held, Color(1, 1, 1) if _fits(_held) else Color(1.0, 0.45, 0.4))
	elif ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if L._ui.get_viewport().gui_get_hovered_control() != null:
			return  # (the storage bar's buttons)
		if _held == null:
			var mp := (ev as InputEventMouseButton).position
			var n := _piece_at(mp, true)
			if n == null and _click_wall(mp):
				get_viewport().set_input_as_handled()
				return
			if n == null:
				n = _piece_at(mp, false)
			if n != null:
				_held = n
				_held_from = n.transform
				_held_was_stored = false
				var p := _floor_at(mp)
				_grab = n.global_position - p if p != Vector3.INF else Vector3.ZERO
		elif _fits(_held):
			_tint(_held, Color(1, 1, 1))
			L.refit_prop(_held)
			var ir: IsoRoom = bedrooms[_mine]
			L.nav_refresh(Rect2(ir.position.x, ir.position.z, float(ir.data["size"][0]), float(ir.data["size"][1])))
			_held = null
			_save_layout()
		get_viewport().set_input_as_handled()


func _tint(n: Node3D, c: Color) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if c == Color(1, 1, 1):
			mi.material_overlay = null
		else:
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(c.r, c.g, c.b, 0.35)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mi.material_overlay = m


## Put away in storage (or out of it): hidden, its footprint and seats gone (ChibiLobby.refit_prop reads the flag).
func _store(n: Node3D, on: bool) -> void:
	n.set_meta("stored", on)
	n.visible = not on


func _stored(n: Node3D) -> bool:
	return bool(n.get_meta("stored", false))
