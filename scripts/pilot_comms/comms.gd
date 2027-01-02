extends Node
## PILOT COMMS (SETTINGS > AESTHETICS; Game.pilot_comms, the Developer 2026-12-25: "the new radio system put in as aesthetic
## option , default off"): while a radio line is up, whoever is talking is seen moving in a window low on the screen, the mouth
## following their voice; their name and words stay in the radio box at the top. By Codex. CAMERA: small. VN LARGE: bigger.
## A child of the Hud only while the setting is on (Hud._sync_pilot_comms): OFF loads none of this.
##
## The voice is read from the radio's own player (speech.gd), so a chosen take or an assembled call moves the right mouth.
## Anyone with no model of their own to film (CP, the cast in paint, a pet's head, a pilot in a jacket), a picture chosen in the
## chat and a player's own custom pilot keep the ordinary still picture in the box; so does everyone in VR, out of the machine,
## and while another screen (the hatch camera, the pintle guns' camera) has that corner.
const Feed = preload("res://scripts/pilot_comms/feed.gd")
const Face = preload("res://scripts/pilot_comms/face.gd")
const Speech = preload("res://scripts/pilot_comms/speech.gd")
const MAX_FACES := 6  # kept; the one longest unused goes first
const PIXELS := Vector2i(480, 360)
const NO_FACE := {}
const GUN_ROWS_UP := 200.0  # the STANDARD HUD's gun rows: their foot, px up from the bottom (Hud._weapon_text)
const GUN_ROWS_HALF := 250.0  # ...and how far out from the middle they reach

var faces := {}  # speaker -> Face, the last used at the end
var speaker := ""  # whose line is up
var shown := 0  # (tests) lines that had the window
var _feed: Feed
var _voice := Speech.new()
var _moods := {}  # a line's id -> its mood (Feed.MOODS), from the tags it was recorded with
var _started := -1.0
var _mood := 0
var _filmed := false  # this line's speaker has a face, ready or on its way
var _blocked := false  # another screen took the corner during this line: the still picture till it's over
var _on := false
var _age := 0.0
var _blink_in := 0.0
var _looks := {}  # speaker -> [their look, its model's path] being made or waiting to be
var _todo: Array[String] = []
var _making := ""
var _loading := ""
var _new: Face
var _scene: PackedScene  # the model being prepared: held here till its task is let go (_let_go)
var _new_ok := false
var _task := -1
var _asked := {}  # speaker -> the look's hash warmed already
var _bad := {}  # a model with no head to draw on
var _warm_t := 0.0
var _lines_tex: Texture2D
var _trace := "--trace-faces" in OS.get_cmdline_user_args()


func _ready() -> void:
	name = "PilotComms"
	var data = Mods.read_json("res://data/radio_lines.json")
	if data is Dictionary:
		var lines: Dictionary = data.get("lines", {})
		for id in lines:
			var m := emotion(lines[id])
			if m != 0:
				_moods[id] = m
	_feed = Feed.new()
	add_child(_feed)
	_feed.setup(PIXELS)
	var img := Image.create(1, 3, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color(0, 0, 0, 0.1))
	_lines_tex = ImageTexture.create_from_image(img)


## A line's mood by its recording tags (data/radio_lines.json "tags", "v4_tag").
static func emotion(row: Dictionary) -> int:
	var tag := (str(row.get("tags", "")) + " " + str(row.get("v4_tag", ""))).to_lower()
	if "panic" in tag or "scared" in tag:
		return 4
	if "urgent" in tag or "shout" in tag or "focus" in tag:
		return 2
	if "nervous" in tag or "wistful" in tag or "strained" in tag:
		return 3
	if "relieved" in tag:
		return 5
	if "warm" in tag or "teasing" in tag:
		return 1
	return 0


## The look to film a speaker by; NO_FACE: they keep their still picture.
static func look_of(who: String) -> Dictionary:
	var sp := Radio.speaker_info(who)
	if PortraitSwap.face(String(sp.get("portrait", who)).to_lower()) != null:
		return NO_FACE
	var lk: Dictionary = sp.get("look", {})
	if who == "ME":
		lk = Pilots.flying_look()
	elif lk.is_empty() and who in ["S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8"]:
		lk = PilotFigure.look_for(who)
	elif lk.is_empty() and who in ["01", "02", "03"]:
		for z in PilotGen.ZERO.values():
			if int(z["slot"]) == int(who):
				lk = z["look"]
	if lk.is_empty() or Chibi.head_of(lk) != "human" or CustomPilots.of(lk) != "" or CustomPilots.portrait(lk) != null:
		return NO_FACE
	return lk


## Only the hardsuits' heads have the flat face the shader draws on.
static func model_for(lk: Dictionary) -> String:
	if lk.is_empty():
		return ""
	var path := Set4Figure.model_of(lk)
	var ok := path.get_file().begins_with("hsd_") or path.get_file().begins_with("mhs_")
	return path if ok and ResourceLoader.exists(path) else ""


func _process(delta: float) -> void:
	_make_step()
	var hud := get_parent() as Hud
	var r := hud.radio
	if r == null:
		return
	if r.current.is_empty():
		if speaker != "":
			_off()
		_warm(delta, r)
		return
	_age += delta
	if speaker != String(r.current[1]) or _started != r.started_at:
		_select(r)
	if not _filmed:
		return
	_blocked = _blocked or _corner_taken(hud)
	var on := not _blocked and faces.has(speaker)
	if on != _on:
		_on = on
		if on:
			_feed.use(faces[speaker])
			_blink_in = 1.05 + 0.001 * float(absi(hash(r.current[0])) % 1000)
			shown += 1
		_feed.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on:
		return
	_blink_in -= delta
	if _blink_in <= 0.0:
		_feed.blink_at = _age
		_blink_in = 3.43 + 0.6 * sin(_age)
	_feed.animate(_age, _mood, -1, _mouth(r))


## The mouth now: from the voice; a line with no clip (a muted voice, words alone) moves it while the words type out.
func _mouth(r: Radio) -> Vector4:
	if r._play_end >= 0.0:
		return _voice.playing(r._player)
	if r.shown < Lang.t(String(r.current[2])).length():
		var a := absf(sin(_age * 9.0)) * (0.65 + 0.35 * sin(_age * 3.7))
		return Vector4(0.45 * a, 0.3, 0.2 + 0.2 * sin(_age * 5.3), 0.0)
	return Vector4.ZERO


func _off() -> void:
	speaker = ""
	_filmed = false
	_blocked = false
	_on = false
	_feed.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_voice.clear()


func _select(r: Radio) -> void:
	_off()
	_started = r.started_at
	speaker = String(r.current[1])
	_mood = int(_moods.get(String(r.current[0]), 0))
	if _mood == 0 and String(r.current[2]).ends_with("!"):
		_mood = 2
	_filmed = _want(speaker, true)


## A speaker's face made ready (now: before the ones only being warmed). False: they have none.
func _want(who: String, now := false) -> bool:
	var lk := look_of(who)
	var path := model_for(lk)
	if path == "" or _bad.has(path):
		return false
	var key := lk.hash()
	if faces.has(who):
		if int(_asked.get(who, 0)) == key:
			var f: Face = faces[who]
			faces.erase(who)
			faces[who] = f
			return true
		_drop(who)  # (somebody else in that slot now, or a new haircut)
	_asked[who] = key
	if _making == who and (_looks[who][0] as Dictionary).hash() == key:
		return true
	_looks[who] = [lk, path]
	if who in _todo:
		_todo.erase(who)
	if now:
		_todo.push_front(who)
	else:
		_todo.append(who)
	return true


## The flight's faces made while nobody's talking, one at a time, so a first line has its picture at once.
func _warm(delta: float, r: Radio) -> void:
	_warm_t -= delta
	if _warm_t > 0.0 or _making != "" or not _todo.is_empty():
		return
	_warm_t = 0.5
	var who: Array = ["ME"]
	who.append_array(r.allowed.keys())
	if r.allowed.is_empty():
		for w in Game.wing:
			who.append(String(w.callsign))
	for s in who:
		if faces.size() >= MAX_FACES:
			return
		if not _asked.has(s) and r.speaker_ok(String(s)):
			if _want(String(s)):
				return
			_asked[s] = 0


## The next face: its model loaded in the background, prepared on a worker, then added.
func _make_step() -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		_let_go()
		_made()
		return
	if _loading != "":
		var st := ResourceLoader.load_threaded_get_status(_loading)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		_scene = ResourceLoader.load_threaded_get(_loading) as PackedScene if st == ResourceLoader.THREAD_LOAD_LOADED else null
		_loading = ""
		if _scene == null:
			_making = ""
			return
		var lk: Dictionary = _looks[_making][0]
		_new = Face.new()
		_new.suit = Set4Pilot.OUTFIT.suit(lk, _looks[_making][1])
		_task = WorkerThreadPool.add_task(_prepare.bind(_new, lk, _scene), false, "pilot comms face")
		return
	if _making == "" and not _todo.is_empty():
		_making = _todo.pop_front()
		_loading = _looks[_making][1]
		if ResourceLoader.load_threaded_request(_loading, "PackedScene") != OK:
			_loading = ""
			_making = ""


## The task finished with, waited for if it's still going. It frees what it was given while the engine holds the pool's lock: with
## RENDER THREAD on SEPARATE (every build's default, never the editor's) a model let go of there, nobody else holding it, asked
## for that lock again and the engine aborted (0.7.12, NDIV-76, 7E, 7F, 7H). So the model is let go of here, after. On SINGLE the
## worker needs this thread to answer the renderer (CustomPilots._collect).
func _let_go() -> void:
	while not WorkerThreadPool.is_task_completed(_task):
		RenderingServer.force_sync()
		OS.delay_msec(1)
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_scene = null


func _prepare(f: Face, lk: Dictionary, scene: PackedScene) -> void:
	Face.Atlas.draw()
	_new_ok = f.prepare(int(String(lk.get("body", "female")) == "male"), lk, scene)


func _made() -> void:
	var who := _making
	_making = ""
	if not _new_ok or who in _todo:  # (changed while it was being made: made again)
		_new.model.free()
		_new = null
		if not _new_ok:
			_bad[_looks[who][1]] = true
			if speaker == who:
				_filmed = false
		return
	var t0 := Time.get_ticks_usec()
	_new.finish(_looks[who][0])
	if faces.size() >= MAX_FACES:
		for k in faces.keys():
			if k != speaker:
				_drop(k)
				break
	faces[who] = _new
	_new.model.visible = false
	_feed.add_child(_new.model)
	_new = null
	if _trace:
		print("PILOT COMMS face %s %s, %.2f ms on the main thread" % [who, String(_looks[who][1]).get_file(), (Time.get_ticks_usec() - t0) / 1000.0])


func _drop(who: String) -> void:
	var f: Face = faces[who]
	if _feed.face == f:
		_feed.face = null
		_on = false
	f.model.queue_free()
	faces.erase(who)
	_asked.erase(who)


func _exit_tree() -> void:
	_voice.clear()
	if _task >= 0:
		_let_go()
	if _new != null and _new.model != null:
		_new.model.free()
	_new = null


## Is this speaker in the window (so the box at the top is only their words)? True from the line's start, while their face loads.
func has_window(who: String) -> bool:
	var hud := get_parent() as Hud
	if speaker != who:
		return false
	return _filmed and not _blocked and not _corner_taken(hud)


func _corner_taken(hud: Hud) -> bool:
	if hud.p == null or not hud.p.alive or hud.p.phase != "mech" or (hud.cockpit != null and hud.cockpit.vr != null):
		return true
	if HatchCam.inst != null and HatchCam.inst.active:
		return true
	var m := get_tree().current_scene
	if m == null or m.get("pintle_cam") == null:
		return false
	var r := window_rect(hud)
	if m.pintle_cam.shown and m.pintle_cam._tex.get_rect().grow(6.0).intersects(r):
		return true
	# The datalink corner, which it shares in the others: the zoom, the Laser-class camera, a wingman's last moments, the evacuation.
	if m.zoom.shown or m.laser_cam.shown:
		return true
	if (SoldierInCam.inst != null and SoldierInCam.inst.vp != null) or (BreachScene.inst != null and BreachScene.inst._shown != null):
		return true
	var st: Story = m.story
	return st != null and ((st.death_cam != null and st.death_cam.vp != null) or (st.ss != null and st.ss.evac != null and st.ss.evac.cam != null and st.ss.evac.cam.vp != null))


## The window's place, kept free between lines so nothing near it moves when one starts. Right of the middle at
## the bottom: the gauges, the radio log and the little TSF have the left.
func window_rect(hud: Hud) -> Rect2:
	var w := hud.size.x
	var h := hud.size.y
	var large: bool = Game.pilot_comms == Game.CommsMode.VN
	var tall := minf(h * (0.32 if large else 0.20), 420.0 if large else 264.0)
	if hud.fan:  # (where RING SIGHT and LORE have every datalink picture: at the foot, between the two sides' panels)
		tall = minf(tall, h * 0.23)
		var at := hud.inset_place(Rect2(0, 0, roundf(tall * 4.0 / 3.0), roundf(tall)))
		if hud.lore:
			at.position.y -= 48.0  # (over its lower compass)
		return at
	var right := minf(DamageHolo.panel_rect(w, h).position.x, w * 0.852) - 10.0
	# (under the gun rows, or as tall as fits beside them)
	tall = minf(tall, maxf(GUN_ROWS_UP - 34.0, (right - w * 0.5 - GUN_ROWS_HALF) * 0.75))
	if hud.weapons != null and (hud.weapons.pauldron != null or hud.weapons.aux != null):  # (the racks' and pylon arms' rows, over it)
		tall = minf(tall, GUN_ROWS_UP - 34.0 - (40.0 if hud.weapons.aux != null else 18.0))
	return Rect2(roundf(right - tall * 4.0 / 3.0), roundf(h - 34.0 - tall), roundf(tall * 4.0 / 3.0), roundf(tall))


## The window (Hud._radio_box), `still` in it till their face is ready.
func draw_window(ci: CanvasItem, still: Texture2D, col: Color) -> void:
	var r := window_rect(get_parent() as Hud)
	ci.draw_rect(r.grow(2.0), Color("071320"))
	if _on:
		ci.draw_texture_rect(_feed.get_texture(), r, false)
	elif still != null:
		ci.draw_texture_rect(still, Rect2(r.position.x + (r.size.x - r.size.y) * 0.5, r.position.y, r.size.y, r.size.y), false)
	ci.draw_texture_rect(_lines_tex, r, true)
	ci.draw_rect(r, Color(col, 0.65), false, 1.0)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var pt := r.get_center() + corner * r.size * 0.5
		ci.draw_line(pt, pt - Vector2(corner.x * 14, 0), col, 2.0)
		ci.draw_line(pt, pt - Vector2(0, corner.y * 14), col, 2.0)
	ci.draw_circle(r.position + Vector2(10, 10), 2.5, col)
