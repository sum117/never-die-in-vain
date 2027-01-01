extends Node3D
## CHIBI LOBBY (ChibiLobby.bat, the Developer 2026-10-28: "make a new lobby" from KagariWalk's): KagariWalk's iso
## briefing room, cleared of every character, with one pilot in the refined chibi look (Chibi look "refined": the
## Sunburst face, the smooth body, legs +10 %, the refined hardsuit; here the long hair) under your control: WASD walks
## (screen-relative), Shift runs, E by a chair sits her down / stands her up, mouse wheel zooms. KagariWalk itself
## is unchanged. No collisions, only the room's floor as a fence (as KagariWalk).

const LOOK := {"refined": true, "body": "female", "hair_style": 1, "hair": "#644034", "skin": 1, "eyes": "#2a5fd0"}
const PILOT_SCALE := 1.3       # (KagariWalk's / iso_test's: the chibi at the iso rooms' scale)
const AT := Vector3(3.0, 0.0, 4.0)
const WALK_SPEED := 1.25       # m/s
const RUN_SPEED := LobbyDance.SPRINT_SPEED  # (Shift: the sprint; was a 2.7 m/s run)
const TURN := 10.0
const SIT_REACH := 0.9

var room: IsoRoom
var her: Node3D                # the pilot's holder (scaled to the room), the chibi inside it
var chibi: Chibi
var seat := -1
var _stand_at := Vector3.ZERO
var _zoom := ZOOM_DEF
var cam: Camera3D
# THE ROOM'S LIGHT (the Developer 2026-10-29: "atmospheric lighting, not too much; the room dims when you sit for the
# briefing so the screen's light is more prominent than the room's"): a warm pool under each wall lamp, a cool blue
# wash off the briefing screen; seated, the room light (sun, ambient, lamps) fades down and the screen's wash up
var sun: DirectionalLight3D
var _env: Environment
var _lamps: Array[Light3D] = []
var _screen_lights := {}  # IsoRoom -> its wall screen's cool wash (the briefing room, the classroom)
var _dim := 0.0  # 0 the room lit .. 1 dimmed for the briefing
var _sun_e := 0.6
var _amb_e := 0.42
var _sun_now := 0.6
var _amb_now := 0.42
const SUN_E := 0.6
const AMB_E := 0.42
const LAMP_E := 1.1
const SCREEN_E := 0.9
var _focus := Vector3.INF  # (where the camera looks, eased)
var _cam_yaw := 45.0  # (degrees: the iso diagonal; seated, it turns to look the way the chair faces)
var _cam_pitch := -30.0  # (degrees: the iso look down; THE VIEW of the names wall: near level)
var names_wall: IsoHallWall  # (the HALL OF HEROES room's wall of names: scripts/iso_hall_wall.gd)
var look := {}                 # the pilot's look as the editor sets it (passed to setup as a fresh copy each time)
var editor: PanelContainer     # TAB: the look editor
## THE BASE'S ROOMS (the Developer 2026-10-29: "build some other rooms"; tools/iso/rooms.py): which room, picked by
## --room=<name> or the editor's ROOM row (the scene reloads into it, her look kept)
const ROOMS := [["base", "Whole base"], ["briefing_v2", "Briefing"], ["ready", "Ready room"], ["hall", "Main hall"], ["heroes", "Hall of Heroes"], ["rec", "Rec room"],
	["classroom", "Classroom"], ["washroom", "Washroom"], ["corridor", "Corridor"], ["office", "Office"], ["hangar", "Hangar"]]
static var room_name := ""
static var kept_look := {}
var _ed_rows: VBoxContainer
## THE CONNECTED BASE (the Developer 2026-10-29: "connect them" / "consider Crusader: No Remorse type wall use and
## perspective"): room "base" (the default) lays every room out on one floor plan (data/iso_rooms/base.json,
## tools/iso/rooms.py) and she walks between them through the sliding doors, no loading; the walls between her and the
## camera drop to stubs (IsoRoom.cut_walls). Her floor: any room's, inset from its walls, and the open doorways.
var rooms: Array[IsoRoom] = []
var _seats: Array = []  # [world position, yaw, IsoRoom] of every chair
var _cut_at := Vector3.INF
## The view's height in metres (the Developer 2026-12-11: "dont allow super close zoom in, this should be the default
## zoom level", a screenshot ten notches out from the old 3.2): where the wheel starts, and how near it goes.
const ZOOM_DEF := 8.3
const ZOOM_MIN := 5.0
const ZOOM_MAX := 22.0
var _zoom_user := ZOOM_DEF  # (the mouse wheel's; a room with its own "zoom" scales it, the hangar wider)
const DOOR_OPEN := 1.6  # m: a door slides open with her this near
const PASS_HALF := 0.45  # m: half the open doorway's width she can walk through
# THE ROOM VEIL (the Developer 2026-10-29: only the room she's in is seen, the rest black): each room's light, fading
# in / out as she walks between them; an open door shows a dim glimpse of what's through it
var _veil: ShaderMaterial
var _lit := {}  # IsoRoom -> 0 dark .. 1 lit
var _door_rooms: Array = []  # [the room the door's in, its index, the room on its other side]
const VEIL_FADE := 0.3  # s
# THE SORTIE (the lounge port, phase 4: docs/lobby_iso_port_plan.md): the old lounge's own SortieFlow and MissionBoard,
# with the iso base as their world: the board in the ready room, Kurenai walking from her office to the podium, the
# briefing room's seats (R ready), the briefing on its wall screen with her voice, the countdown, the launch; the
# sortie comes back here (Game.lobby_scene) into the hangar
const LoungeScript := preload("res://scripts/lobby_consts.gd")
const WatchAlong := preload("res://scripts/watch_along.gd")
const WINGMATES := LoungeScript.WINGMATES
var flow := SortieFlow.new(self)
var board := MissionBoard.new(self)
var mission: Dictionary = MissionBoard.load_mission(Game.mission_id)
var kurenai: IsoWalker
var kuze: IsoWalker  # (a guest briefer: Col. Kuze takes the podium for his own briefings, LASERJAGD's; Kurenai stands aside)
var _k_podium := false  # the briefer at the podium (the briefing can start)
# THE PEOPLE (the lounge port, phase 6): walkers on a navigation grid (the rooms' floors, the open doorways, round the
# furniture), the roster's pilots (IsoRoster), the primed sortie's AI wingmates walking to the briefing room
var walkers: Array[IsoWalker] = []
var roster: IsoRoster
var life: IsoLife  # (the roster's day about the base: toilets, showers, the PEEPMASTER, a smoke, pool...)
var games: IsoGamesHost  # (pool, BETA-BASH, the CRT: the old lounge's, scripts/iso_games_host.gd)
var follow: IsoFollow  # ("come with me": your partner follows you, visits your room: scripts/iso_follow.gd; CharChat finds it)
var quarters: IsoQuarters  # (the bedrooms: claim, sealed, your room, edit mode: scripts/iso_quarters.gd)
var net: IsoNet  # (online: the other humans, the lobby's messages, typed chat: scripts/iso_net.gd)
var cast: IsoCast  # (the prologue's Hotaru Flight about the base: scripts/iso_cast.gd)
var staff: IsoStaff  # (1st Lt. Yashiro in her classroom, her day run by IsoLife: scripts/iso_staff.gd)
var muster: IsoMuster  # (flight 2 to the briefing room, then out through the hangar, before it flies: scripts/iso_muster.gd)
var romance: IsoRomance  # (dating: the heart, her answer, CLOSE, the keepsake, approaches: scripts/iso_romance.gd)
# (LoungeRomance's lobby: the whole base is "the lounge" to it; the sortie's phase; no walk-in from the hangar)
var area := "lounge"
var phase: String:
	get:
		return flow.phase
var _walk_out := 0.0
var _romance_test := ""
var _test_t := 0.0
var spawn_at := Vector3.ZERO  # (the base's spawn: where she, and another human joining, appear)
## HOME FROM A SORTIE (the Developer 2026-11-02 note 13: "When we return from a mission, the survivors should all be in
## the corridor walking out into the ready room"): she's at the head of the hangar corridor, the wingmates who came home
## (PilotGen.finish_sortie's came_home) in a file behind her; they walk out into the ready room, stop a moment, then
## go about the base (IsoRoster).
const HOME_LEAD := Vector3(1.4, 0, 1.6)  # hangar_way's own metres: her spot, at the back (she'd block them at the front)
const HOME_FILE := [Vector3(6.6, 0, 1.2), Vector3(5.5, 0, 2.0), Vector3(4.4, 0, 1.0), Vector3(3.3, 0, 2.0), Vector3(2.4, 0, 1.0)]
const HOME_STOP := [Vector3(3.0, 0, 3.6), Vector3(4.4, 0, 4.4), Vector3(2.2, 0, 4.8), Vector3(5.2, 0, 3.2), Vector3(3.6, 0, 5.2)]  # the ready room's
var homecoming := {}  # member id -> their place in the file
var _my_bubble: Label3D  # (what she typed, over her head)
var _my_bubble_t := 0.0
var _bed_stencils := {}  # bedroom k -> the corridor's floor stencil naming it (IsoQuarters keeps it up to date)
var _mates := {}  # AI slot -> IsoWalker, seated (or on the way) in the briefing room
var _seat_owner := {}  # seat index -> IsoWalker sat in it (or on the way)
var _nav: AStarGrid2D
var _nav_o := Vector2.ZERO
const NAV_CELL := 0.25
var _talk_to: IsoWalker  # the person E would talk to
var intro: IsoIntro = null  # (THE NEW INTRO, while it runs: scripts/iso_intro.gd; the roster, the day and flight 2 are off)
var intro_hold := false  # (the intro's talks: she stands still)
const CREATOR_AT := Vector3(1.0, 0, 3.0)  # (the creator's stage, in the entrance: where the new intro's first walk starts)
var creator_on := false  # (the creator and its callsign step up: she stands on that stage, framed right of the form)
var intro_focus := Vector3.INF  # (the intro: the view held on this spot)
var intro_wall := false  # (the intro's briefing: the view frames the wall screen, as the plotter's does)
var seat_locked := false  # (the intro: the class and the briefing, she stays in her chair)
var creator_seam := false  # (the intro starts straight from the creator: no fade from black)
## E's CHOICES (the Developer 2026-11-02: "allow for use of seats, computer, and talking to someone if they are all
## activators near each other"): everything in reach just now, ["talk" / "use" / "sit", its label, where the prompt
## floats], the default first (as before: a seated person over what they're sat at, the nearer over a seat); Q steps
## through them, E does the highlighted one.
var _opts: Array = []
var _opt_i := 0
var _opt_key := ""
const K_ASIDE := Vector3(19.7, 0, 1.0)  # Kurenai's spot by the flag while a guest briefs
const ROOM_WHERE := {"lobby": "the lobby", "bedhall": "the quarters", "wing1": "the quarters", "wing2": "the quarters",
	"entrance": "the entrance", "hangar": "the hangar", "hangar_way": "the hangar corridor", "briefing_v2": "the briefing room", "ready": "the ready room",
	"classroom": "the classroom", "office": "the captain's office", "hall": "the main hall", "heroes": "the Hall of Heroes", "rec": "the rec room",
	"washroom": "the washroom", "corridor": "the quarters"}
## (the Developer 2026-10-29: "just do her in a hardsuit, purple piping, match her hairstyle with the new system": the
## refined pilot in the hardsuit, her dark violet hair gathered back as in her portrait, violet eyes, violet piping)
const KURENAI_LOOK := {"refined": true, "body": "female", "hair_style": 2, "hair": "#2e2240", "skin": 0, "eyes": "#8a4bd0",
	"suit": "#8a4bd0", "age": "veteran", "head_gpt": "c48", "gpt_hair": "kurenai"}  # (her greatcoat, ChibiCoat, is parked: not wired into Chibi yet)
## (the Developer 2026-10-30: the named cast's own refined looks, by their look's head_row: their own heads, the c48
## atlas's named rows, in place of the old pixel heads, and the pilots' flight suit (the refined hardsuit, as in their
## portraits: Tachibana's lime piping is Hotaru Flight's) in place of the unit's old harness)
const NAMED_LOOKS := Set4Pilot.NAMED_LOOKS  # (kept in Set4Pilot: a mission's pilot figures read it without compiling the lobby)
## (the Developer 2026-10-30: "tachibana and kurenai should be in their flight suits, pending further customisation":
## about the base too, never the casual the other pilots wear there)
const NAMED_HAIR := ["tachibana", "kurenai"]


## Kurenai's look built up: the hardsuit under the coat, its pauldrons left off (the coat's epaulettes sit there).
static func kurenai_look() -> Dictionary:
	var kl := KURENAI_LOOK.duplicate(true)
	kl.merge(Chibi.REFINED_HARDSUIT, true)
	if kl.has("coat"):
		kl["armour"] = (kl["armour"] as Array).filter(func(a): return a != "pauldrons")
	return kl
const K_SPEED := 1.3  # m/s
## Her spot in the office, beside her desk (office.json: the desk at 4, 1.9, its chair behind at 4, 1.15). Was a fixed
## world point from before the hub relayout (41.4, 10.4): since the relayout that's the bedroom wing, so she walked off
## through the walls to it (the Developer 2026-10-31: "nobody moves through zones correctly").
const K_DESK_IN := Vector3(4.9, 0, 1.0)
const K_PODIUM := Vector3(24.6, 0, 0.75)  # behind the briefing room's lectern (briefing_v2 "briefer")
var _sub: Label  # the subtitles
var _sub_t := 0.0
var _banner: Label  # the seated prompt / the countdown
var _brief_q: Array = []  # [who, text, voice id] still to play
var _brief_t := 0.0
var _voice: AudioStreamPlayer
var _slide: Label  # on the briefing room's wall screen
var _slide_mat: StandardMaterial3D  # (the wall screen's glass: the slide, or the tactical plotter's picture, brief_wall)
var _slide_tex: Texture2D
var hint: Label  # (the keys along the top: hidden under the tactical plotter's panels)
var _slide_box := AABB()  # (the wall screen's glass in the world: the plotter's view frames it)
var _plotter: BriefingScreen  # the tactical plotter running the briefing (scripts/briefing.gd)
var _welcome_ids: Array = []
var _ready_t := 0.0
# THE SIGNS (the Developer 2026-10-29: "add clear signs around the base for the rooms, make the doors a bit more obvious,
# e.g. if I'm far away, so I know where to go"; then "actual in game signs, not random big yellow text"): a steel name
# plate over each door, the room's name stencilled on the floor where the wall is cut away, a painted threshold
# (_make_signs)
const ROOM_SIGNS := {"lobby": "LOBBY", "bedhall": "QUARTERS", "wing1": "QUARTERS WING 1", "wing2": "QUARTERS WING 2",
	"entrance": "MAIN ENTRANCE", "hangar": "HANGAR", "briefing_v2": "BRIEFING ROOM", "ready": "READY ROOM", "classroom": "CLASSROOM",
	"office": "C.O. OFFICE", "hall": "MAIN HALL", "heroes": "HALL OF HEROES", "rec": "REC ROOM", "washroom": "WASHROOM", "corridor": "QUARTERS CORRIDOR",
	"hangar_way": "HANGAR"}  # (the hangar corridor, the Developer 2026-11-02 note 13: the ready room's door to it says where it goes)
## A room's floor stencil where it isn't its sign: the hangar corridor's, on the hangar floor, says where it leads.
const ROOM_STENCILS := {"hangar_way": "READY ROOM"}
var _sill_mat: StandardMaterial3D
var lmusic := LobbyMusic.new(self)  # (the old lounge's music and JUKEBOX: scripts/lobby_music.gd)
# THE USE POINTS (the lounge port, phase 2: docs/lobby_iso_port_plan.md): props tagged "use" in the room files (the old
# lounge's fixture kinds); E on the nearest within reach. Only the ARCHIVE opens yet (TsfNet stands alone); the rest
# wait on the lounge's logic being drawn out of lounge.gd (phase 3)
const USE_REACH := 0.9  # m, from the edge of the prop's footprint
const USE_NAMES := {"board": "MISSION BOARD", "watch": "MISSION WATCH", "archive": "ARCHIVE", "crt": "COMPUTER",
	"tv": "TV", "jukebox": "JUKEBOX", "peep": "PEEPMASTER", "vend": "VENDING MACHINE", "pool": "POOL",
	"cards": "BETA-BASH", "pingpong": "PING-PONG", "tsf": "TSF TERMINAL", "sim": "SIMULATOR", "hall": "HALL OF HEROES: read the names",
	"recruit": "RECRUITMENT", "shower": "Take a shower", "wash": "Wash up (and check the mirror)", "stall": "Use the toilet",
	"darts": "Throw some darts", "arcade": "Play STAR GUARDIAN", "lore": "ARCHIVE (lore)",
	"uniform": "DRESS UNIFORM: your ribbons and commendations"}
const BODY := 0.18  # m: her half-width against the furniture
const TALK_REACH := 1.1  # m: E talks to someone this near
var _uses: Array = []  # [world position, kind, IsoRoom, footprint Rect2 (world x, z)]
var _blocks: Array = []  # [Rect2 (world x, z), IsoRoom]: the furniture she walks round
var _use_now := -1
var _prompt: Label
var _toast: Label
var _toast_t := 0.0
var _ui: CanvasLayer
var panel: Node
const GLIMPSE := 0.3  # how lit the glimpse through an open door is
const GLIMPSE_R := 3.2  # m
## The room through an open door from hers lit this much (x how open the door is), but only what's seen THROUGH the
## doorway (room_veil.gdshader's holes: along the camera's line through the opening), the rest of it kept dark (the
## Developer 2026-11-02: "when a door opens, can it show the room rather than being black?"; 2026-11-03, player-debug
## 10-33-41 #1: "not the rest of the room visible, only the silhouette through the open door")
const PEEK := 0.9
const PEEK_HALF := 0.7  # m: the opening's half width (the door texture's leaves, IsoRoom.LEAF_PX, 90 of 128 px of 2 m)
const PEEK_H := 2.11  # m: its height (131 of 179 px of the 2.8 m wall)


func _ready() -> void:
	# Everything here moves in _process, none of it on the physics step: physics interpolation can only leave stale
	# transforms (the camera's "outside physics process" warnings; suspected in the Developer's 2026-10-31 heads seated
	# in the chairs, their bodies by the door: not reproduced).
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Game.setup_inputs()  # (the game's input actions, as the old lounge: the Esc menu's net_panel and the rest; existing ones kept)
	Pilots.sync_stand_in()  # (a new game's prologue: Kirishima is "me" until FIREFLIES is done, as in the old lounge)
	hint = Label.new()
	hint.text = "WASD walk     SHIFT sprint     E use / sit / talk     G dance     mouse wheel zoom     B rearrange your room     ESC menu" + ("     ENTER chat" if Net.online() else "") 		+ ("     TAB look / room (dev)" if DevFlags.quick else "")
	hint.position = Vector2(16, 12)
	hint.add_theme_font_size_override("font_size", 18)
	add_child(hint)
	hint.visible = not Game.vr_on  # (in the headset the strip under the screen says it: VrFront)
	if room_name == "":
		room_name = "base"
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--room="):
				room_name = a.substr(7)
	spawn_at = Vector3(AT.x, 0, AT.z)
	if room_name == "base":
		var bd: Dictionary = Mods.read_json("res://data/iso_rooms/base.json")
		for e in bd["rooms"]:
			var ir := IsoRoom.open(String(e["room"]))
			ir.position = Vector3(float(e["at"][0]), 0.0, float(e["at"][1]))
			ir.rim_skip = e.get("rim_skip", ir.rim_skip)
			add_child(ir)
			rooms.append(ir)
		spawn_at = Vector3(float(bd["spawn"][0]), 0.0, float(bd["spawn"][1]))
		room = _room_at(spawn_at)
	else:
		room = IsoRoom.open(room_name)
		add_child(room)
		rooms.append(room)
		var sp0: Array = room.data.get("spawn", [AT.x, AT.z])
		spawn_at = Vector3(float(sp0[0]), 0.0, float(sp0[1]))
	for ir in rooms:
		for s in ir.seats:
			_seats.append([ir.position + (s[0] as Vector3), s[1], ir, s[2], s[3], s[4]])  # (world point, yaw, room, prop, its place on the prop, its yaw there)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.93, 0.84)
	env.ambient_light_energy = float(room.data.get("ambient", AMB_E))
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	var sd: Dictionary = room.data.get("sun", {})
	var sc0: Array = sd.get("color", [1.0, 0.88, 0.7])
	sun.light_color = Color(float(sc0[0]), float(sc0[1]), float(sc0[2]))
	_sun_e = float(sd.get("energy", SUN_E))
	_amb_e = float(room.data.get("ambient", AMB_E))
	sun.light_energy = _sun_e
	_sun_now = _sun_e
	_amb_now = _amb_e
	sun.rotation_degrees = Vector3(-38, 70, 0)
	sun.shadow_enabled = true
	add_child(sun)
	_env = env
	_make_lights()
	if rooms.size() > 1:
		_make_veil()
		_make_signs()
	_make_uses()
	for ir in rooms:
		if ir.data.has("names_wall"):
			names_wall = IsoHallWall.new(self, ir)
			add_child(names_wall)
	if rooms.size() > 1:
		_make_sortie()
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = _zoom
	cam.far = 120.0
	cam.rotation_degrees = Vector3(-30.0, 45.0, 0)
	add_child(cam)
	cam.current = true
	her = Node3D.new()
	her.position = spawn_at
	her.scale = Vector3.ONE * PILOT_SCALE
	her.rotation.y = deg_to_rad(45.0) + PI  # (facing the camera: the chibi's front is -Z)
	add_child(her)
	chibi = Chibi.new()
	var lk := LOOK.duplicate()
	lk.merge(Chibi.REFINED_CASUAL, true)  # (the Developer 2026-10-29: running about the base in the casual outfit; --hardsuit: the suit)
	lk["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()  # (the Quaternius clips; --procedural: the old poses)
	lk["suit"] = "#c8322e"  # (the piping's red)
	for a in OS.get_cmdline_user_args():  # --hair=<0..4> (wolf, long, low ponytail, buns, bob), --age=young|veteran
		if a.begins_with("--hair="):
			lk["hair_style"] = int(a.substr(7))
		elif a.begins_with("--age="):
			lk["age"] = a.substr(6)
		elif a.begins_with("--skin="):  # --skin=<0..3>
			lk["skin"] = int(a.substr(7))
		elif a == "--base":  # the refined base mannequin (Chibi.REFINED_BASE: skin + underwear)
			for k in Chibi.REFINED_CASUAL:
				lk.erase(k)
			lk.merge(Chibi.REFINED_BASE, true)
		elif a == "--casual":  # (the default now)
			pass
		elif a == "--hardsuit":  # the refined hardsuit instead of the casual outfit
			for k in Chibi.REFINED_CASUAL:
				lk.erase(k)
			lk.merge(Chibi.REFINED_HARDSUIT, true)
	if "--as-kurenai" in OS.get_cmdline_user_args():  # (a look test: the pilot dressed as Kurenai; --hair / --age still apply)
		var hs := int(lk.get("hair_style", 2))
		var ag := String(lk.get("age", "veteran"))
		lk = kurenai_look()
		lk["hair_style"] = hs if "--hair=" in " ".join(OS.get_cmdline_user_args()) else 2
		lk["age"] = ag if "--age=" in " ".join(OS.get_cmdline_user_args()) else "veteran"
	if "--as-kurenai-old" in OS.get_cmdline_user_args():  # (her old look, the lounge's OFFICER_LOOK, to compare)
		lk = LoungeScript.OFFICER_LOOK.duplicate()
		lk["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()
	look = lk
	if not kept_look.is_empty():
		look = kept_look.duplicate()
	if not look.has("set4") and "--old-pilots" not in OS.get_cmdline_user_args() and Chibi.head_of(look) in SET4_HEADS:
		look["set4"] = set4_model(look, "hardsuit" if "--hardsuit" in OS.get_cmdline_user_args() else "casual")
		if Chibi.head_of(look) == "human":  # (Dog, Frog: as built)
			look["set4_skin"] = clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)
			if look.has("eyes"):
				look["set4_eyes"] = String(look["eyes"]) if look["eyes"] is String else (look["eyes"] as Color).to_html(false)
			if look.has("suit"):
				look["set4_suit"] = look["suit"]
	chibi.setup(look.duplicate())
	_build_editor()
	her.add_child(chibi)
	if "--compare" in OS.get_cmdline_user_args():
		_compare()
	if "--sit-test" in OS.get_cmdline_user_args():  # (a test: put her by the first chair and sit her down)
		her.position = (_seats[0][0] as Vector3) + Vector3(0.3, 0, 0)
		her.position.y = 0.0
		_sit_toggle.call_deferred()
	if "--walk-test" in OS.get_cmdline_user_args():  # (a test: walking towards the camera)
		Input.action_press("ui_down")
	if "--walk-up" in OS.get_cmdline_user_args():  # (a test: walking away from the camera, through a door)
		Input.action_press("ui_up")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--at="):  # --at=x,z: start there (world metres)
			var xz := a.substr(5).split(",")
			her.position = Vector3(float(xz[0]), 0.0, float(xz[1]))
		elif a.begins_with("--turn="):  # --turn=<degrees>: turned that far from facing the camera (90 side, 180 back)
			her.rotation.y += deg_to_rad(float(a.substr(7)))
		elif a.begins_with("--zoom="):
			_zoom_user = float(a.substr(7))
			_zoom = _zoom_user
	if "--end-test" in OS.get_cmdline_user_args():  # (a test: End's debug shot, then quit)
		get_tree().create_timer(3.0).timeout.connect(func():
			var ev := InputEventKey.new()
			ev.physical_keycode = KEY_END
			ev.pressed = true
			Input.parse_input_event(ev)
			get_tree().create_timer(1.0).timeout.connect(get_tree().quit))
	if "--use" in OS.get_cmdline_user_args():  # (a test: E on the use point nearest --at)
		get_tree().create_timer(0.4).timeout.connect(func():
			if "--test-pilot" in OS.get_cmdline_user_args() and not Pilots.has_pilot():
				Pilots.create("TESTER", "TEST", Chibi.default_look())  # (--test-pilot: one to use it as)
			if _use_now >= 0:
				_use(String(_uses[_use_now][1])))
	if "--who" in OS.get_cmdline_user_args():  # (a check: where everyone is, and in which chair)
		get_tree().create_timer(2.0).timeout.connect(func():
			for w in walkers:
				var si := -1
				for k in _seat_owner:
					if _seat_owner[k] == w:
						si = k
				print("WHO %s at %s seat %d %s" % [w._label.text, w.position, si, (str(_seats[si][0]) + " " + String((_seats[si][2] as IsoRoom).data["name"])) if si >= 0 else ""]))
	if "--nav-show" in OS.get_cmdline_user_args() and _nav != null:  # (a check: the walkable grid, green dots on the floor)
		_nav_show()
	if "--nav-test" in OS.get_cmdline_user_args() and _nav != null:
		_nav_test()
	if "--muster-test" in OS.get_cmdline_user_args():
		_muster_test.call_deferred()
	for a2 in OS.get_cmdline_user_args():
		if a2.begins_with("--life-test="):
			_life_test.call_deferred(a2.substr(12))
		if a2.begins_with("--outfit-test="):
			_outfit_test.call_deferred(a2.substr(14))
	if "--fill-seats" in OS.get_cmdline_user_args() and roster != null:  # (a check: a pilot in every free rec-room seat)
		get_tree().create_timer(1.5).timeout.connect(func():
			var tl := LOOK.duplicate()
			tl.merge(Chibi.REFINED_HARDSUIT, true)
			while true:
				var si := free_seat(["rec"])
				if si < 0:
					break
				seat_walker(add_walker(tl.duplicate(), "SEAT %d" % si, "test%d" % si), si, false))
	if "--bb-bot" in OS.get_cmdline_user_args() and games != null:  # (a test: a BETA-BASH game against the nearest pilot)
		get_tree().create_timer(1.2).timeout.connect(func(): games.open_cards(her.position); games.bb.start_bot())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--follow-test=") and follow != null:
			_follow_test.call_deferred(a.substr(14))
		if a.begins_with("--quarters-test=") and quarters != null:
			_quarters_test.call_deferred(a.substr(16))
		if a.begins_with("--hold-test="):
			_hold_test.call_deferred(a.substr(12))
		if a.begins_with("--seat-test="):
			_seat_survey.call_deferred(a.substr(12))
		if a.begins_with("--crowd-test=") and kurenai != null:
			_crowd_test.call_deferred(a.substr(13))
		if a.begins_with("--reclaim-test=") and quarters != null:
			_reclaim_test.call_deferred(a.substr(15))
		if a == "--wall-prompt-test":
			_wall_prompt_test.call_deferred()
		if a.begins_with("--hall-test=") and names_wall != null:
			_hall_test.call_deferred(a.substr(12))
		if a.begins_with("--cast-iso-test=") and cast != null:
			_cast_iso_test.call_deferred(a.substr(16))
		if a.begins_with("--prologue-iso-test=") and cast != null:
			_prologue_iso_test.call_deferred(a.substr(20))
		if a.begins_with("--campaign-test=") and cast != null:
			_campaign_test.call_deferred(a.substr(16))
		if a.begins_with("--romance-iso-test=") and romance != null:
			_romance_iso_test.call_deferred(a.substr(19))
		if a.begins_with("--enlist-test=") and kurenai != null:
			_enlist_test.call_deferred(a.substr(14))
		if a.begins_with("--enlist-cycle=") and kurenai != null:
			_enlist_cycle_test.call_deferred(a.substr(15))
		if a.begins_with("--iso-test-") and net != null:  # (aishare / bb / pool online: scripts/iso_net_tests.gd)
			add_child.call_deferred(IsoNetTests.new(self, a))
		for k in ["fallen", "boardtalk", "moods"]:  # (the old lounge's lobby tests: scripts/iso_net_tests.gd "lobby")
			if a.begins_with("--lounge-test-%s=" % k):
				add_child.call_deferred(IsoNetTests.new(self, "--iso-test-lobby=%s:%s" % [k, a.get_slice("=", 1)]))
		if a.begins_with("--lounge-test-chatround="):
			add_child.call_deferred(IsoNetTests.new(self, "--iso-test-lobby=chatround-" + a.substr(24)))
		if a.begins_with("--briefing-test="):
			add_child.call_deferred(IsoNetTests.new(self, "--iso-test-lobby=briefing-" + a.substr(16)))
		if a.begins_with("--romance-test=") and romance != null:  # (the old lounge's dating tests, run on IsoRomance)
			add_child.call_deferred(IsoNetTests.new(self, "--iso-test-romance=" + a.substr(15)))
		if a.begins_with("--mp-test=") and net != null:
			_mp_test.call_deferred(a.substr(10).get_slice(":", 0), a.substr(10).substr(a.substr(10).find(":") + 1) if ":" in a.substr(10) else "")
		if a.begins_with("--board-reveal-test=") and kurenai != null:
			_board_reveal_test.call_deferred(a.substr(20))
		if a.begins_with("--sortie-test") and kurenai != null:
			_sortie_test.call_deferred(a.get_slice("=", 1) if "=" in a else "")
	if "--sit" in OS.get_cmdline_user_args():  # (a test: sit in the chair nearest --at)
		_sit_toggle.call_deferred()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--iso-audit="):  # (the clipping audit: scripts/iso_audit.gd)
			add_child(load("res://scripts/iso_audit.gd").new(self, a.substr(12)))
		if a.begins_with("--shot="):  # --shot=<png>: settled, one screenshot, quit
			_shot(a.substr(7))
		elif a.begins_with("--vend-test="):  # --vend-test=<dir>: the PEEPMASTER and the INVENTORY clicked through, shots
			_vend_test.call_deferred(a.substr(12))
		elif a.begins_with("--radio-test="):  # --radio-test=<dir>: the jukebox on the station, a bedroom radio bought and on
			_radio_test.call_deferred(a.substr(13))
		elif a.begins_with("--bed-test="):  # --bed-test=<cid>:<png>: the fade to black's voiced line and its subtitle, a shot, quit
			_bed_test.call_deferred(a.substr(11).get_slice(":", 0), a.substr(11).substr(a.substr(11).find(":") + 1))


## --compare (the Developer 2026-10-28, choosing how "pixelly" the body is): the pilot in the refined hardsuit three
## ways side by side, all facing the camera: the real pixel sprite (ChibiPixel3D, left), the pixel shading (look
## pixel_body, middle) and smooth 3D (right: yours).
func _compare() -> void:
	var lk := LOOK.duplicate()
	lk.merge(Chibi.REFINED_HARDSUIT, true)
	chibi.setup(lk)
	var right := cam.global_transform.basis.x
	var lk2 := lk.duplicate()
	lk2["pixel_body"] = true
	var h2 := Node3D.new()
	h2.position = AT - right * 0.75
	h2.scale = Vector3.ONE * PILOT_SCALE
	h2.rotation.y = her.rotation.y
	add_child(h2)
	var c2 := Chibi.new()
	c2.setup(lk2)
	h2.add_child(c2)
	var p3 := ChibiPixel3D.new(lk, Vector2i(100, 170), PILOT_SCALE)
	p3.position = AT - right * 1.5
	p3.rotation.y = her.rotation.y
	add_child(p3)


## TAB's editor (the Developer 2026-10-28: "a simple editor in game to swap head types and hairstyles, colour, eye
## colour"): body, face (young / veteran), hairstyle, hair colour, eye colour, skin; every change rebuilds her at once.
func _build_editor() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	editor = PanelContainer.new()
	editor.position = Vector2(16, 48)
	editor.visible = false
	layer.add_child(editor)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 10)
	editor.add_child(m)
	_ed_rows = VBoxContainer.new()
	_ed_rows.add_theme_constant_override("separation", 8)
	m.add_child(_ed_rows)
	_fill_editor()


func _fill_editor() -> void:
	for ch in _ed_rows.get_children():
		ch.queue_free()
	var male := str(look.get("body", "female")) == "male"
	var title := Label.new()
	title.text = "PILOT  (TAB to close)"
	_ed_rows.add_child(title)
	var rn: Array = []
	for r in ROOMS:
		rn.append(r[1])
	_choice_row("Room", rn, ROOMS.map(func(r): return r[0]).find(room_name if room_name != "base" else room.data["name"]),
		func(i: int) -> void:
			var want: String = ROOMS[i][0]
			if room_name == "base" and want != "base":  # (the whole base: she's taken to that room's spawn)
				for ir in rooms:
					if String(ir.data["name"]) == want:
						var sp: Array = ir.data.get("spawn", [2.0, 2.0])
						her.position = ir.position + Vector3(float(sp[0]), 0.0, float(sp[1]))
						if seat >= 0:
							_sit_toggle()
							her.position = ir.position + Vector3(float(sp[0]), 0.0, float(sp[1]))
				return
			kept_look = look.duplicate()
			room_name = want
			get_tree().reload_current_scene.call_deferred())
	_choice_row("Props", ["Classic", "Toon", "Authored"], ["classic", "toon", "authored"].find(IsoRoom.style()), func(i: int) -> void:
		IsoRoom.set_style(["classic", "toon", "authored"][i])  # (the toon set where it has the piece: the base rebuilt)
		kept_look = look.duplicate()
		get_tree().reload_current_scene.call_deferred())
	_choice_row("Body", ["Female", "Male"], 1 if male else 0, func(i: int) -> void:
		look["body"] = "male" if i == 1 else "female")
	_choice_row("Face", Chibi.AGE_NAMES, Chibi.AGES.find(str(look.get("age", "young"))), func(i: int) -> void:
		look["age"] = Chibi.AGES[i])
	_choice_row("Hair", Chibi.hair_names(male), int(look.get("hair_style", 0)), func(i: int) -> void:
		look["hair_style"] = i)
	_swatch_row("Hair colour", Chibi.HAIR_COLOURS, "hair")
	_swatch_row("Eyes", Chibi.EYE_COLOURS, "eyes")
	var skins: Array = []
	for c in Chibi.SKIN_TONES:
		skins.append("#" + (c as Color).to_html(false))
	_swatch_row("Skin", skins, "skin", true)


func _row(label: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size.x = 100
	h.add_child(l)
	_ed_rows.add_child(h)
	return h


func _choice_row(label: String, names: Array, cur: int, set_it: Callable) -> void:
	var h := _row(label)
	for i in names.size():
		var b := Button.new()
		b.text = str(names[i])
		b.toggle_mode = true
		b.button_pressed = i == cur
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			set_it.call(i)
			_restyle())
		h.add_child(b)


## A row of colour swatches; index: the look stores the swatch's index (skin) instead of its colour.
func _swatch_row(label: String, cols: Array, key: String, index := false) -> void:
	var h := _row(label)
	for i in cols.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(28, 28)
		b.focus_mode = Control.FOCUS_NONE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(str(cols[i]))
		var on: bool = int(look.get(key, -1)) == i if index else str(look.get(key, "")).to_lower() == str(cols[i]).to_lower()
		sb.border_color = Color.WHITE if on else Color(0, 0, 0, 0.6)
		sb.set_border_width_all(3 if on else 1)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, sb)
		b.pressed.connect(func() -> void:
			look[key] = i if index else cols[i]
			_restyle())
		h.add_child(b)


## The pilot rebuilt with the editor's look (sitting / moving state kept), the editor redrawn to show it.
func _restyle() -> void:
	var sit := chibi.sitting
	var dang := chibi.dangle
	chibi.setup(look.duplicate())
	chibi.sitting = sit
	chibi.dangle = dang
	_fill_editor()


func _shot(path: String) -> void:
	await get_tree().create_timer(float(OS.get_environment("SHOT_WAIT")) if OS.get_environment("SHOT_WAIT") != "" else 1.5).timeout
	get_viewport().get_texture().get_image().save_png(path)
	get_tree().quit()


func _process(d: float) -> void:
	# the room she's in (the base: the one whose floor she stands on; in a doorway, the last)
	var now := _room_at(her.position)
	if now != room and now != null:
		room = now
		_room_light()
		if kurenai != null:
			lmusic.room_music(_music_key(room))
	# (the Developer 2026-10-29: "sitting in a chair should snap to the north-south camera view": seated, the camera
	# swings round to look straight the way the chair faces (at the screen), as the game's briefing room is seen; up,
	# back to the iso diagonal)
	var sat_in: IsoRoom = _seats[seat][2] if seat >= 0 else null
	var tv_on := sat_in != null and panel is LoungeAmenities.TvView and _tv_use() >= 0  # (watching it sat down: _tv_use)
	var turn := sat_in != null and (bool(sat_in.data.get("seated_view", String(sat_in.data["name"]) == "briefing_v2")) or tv_on)
	var walling := names_wall != null and names_wall.active  # (THE VIEW: straight on to the names wall)
	var want := rad_to_deg(float(_seats[seat][1])) + 180.0 if turn else (rad_to_deg(names_wall.yaw) if walling else 45.0)
	_cam_yaw = rad_to_deg(lerp_angle(deg_to_rad(_cam_yaw), deg_to_rad(want), minf(1.0, 6.0 * d)))
	var plotting := (_plotter != null or intro_wall) and turn and brief_seen() and _slide_box.size != Vector3.ZERO  # (the tactical plotter: in on it)
	if not plotting:
		# (the plotter frames the screen on its own: with this pulling at the zoom too, the two lerps settled somewhere
		# that moved with the frame time, and the view crept in and out through the briefing, the Developer 2026-11-02 #1)
		var zf := maxf(float(room.data.get("zoom", ZOOM_DEF)) / ZOOM_DEF, 1.0)
		_zoom = lerpf(_zoom, TV_ZOOM if tv_on else _zoom_user * zf, minf(1.0, 3.0 * d))
		cam.size = _zoom
	_cam_pitch = lerpf(_cam_pitch, -3.0 if walling else (-10.0 if plotting else -30.0), minf(1.0, 6.0 * d))
	cam.rotation_degrees = Vector3(_cam_pitch, _cam_yaw, 0)
	her.visible = not walling and not hidden  # (out of shot; in a shower or a stall, out of sight: it was shown again here every frame)
	# (the east wall only once the camera has swung most of the way round: in the iso view it would hide the room)
	var swung := absf(angle_difference(deg_to_rad(_cam_yaw), deg_to_rad(45.0))) > deg_to_rad(28.0)
	for ir in rooms:
		ir.show_seated(swung and ir == room)
	# the sliding doors: each open while she's near it (the bedrooms' stay shut)
	for ir in rooms:
		for i in ir.doors.size():
			var dd: Dictionary = ir.doors[i]
			var c: Vector3 = ir.position + (dd["centre"] as Vector3)
			var near := (not bool(dd["locked"]) and (_near(her, c) or walkers.any(func(w): return _near(w, c)))) \
				or float(dd.get("let_in", 0.0)) > 0.0  # (IsoLife's ROOM: someone going into or out of their quarters)
			if dd.has("let_in"):
				dd["let_in"] = maxf(0.0, float(dd["let_in"]) - d)
			var was := float(dd.get("open", 0.0))
			if near != bool(dd.get("opening", false)) and (was <= 0.0 if near else was >= 1.0):
				_door_sfx(c, near)  # (the hiss: starting to open from shut, or to shut from open)
			dd["opening"] = near
			dd["open"] = move_toward(was, 1.0 if near else 0.0, d * 2.5)
			ir.set_door(float(dd["open"]), i)
	if _veil:
		_update_veil(d)
	_update_steam(d)
	# THE CUT-AWAY: the walls between her and the camera down to stubs (rooms lying south / east of hers, whole), and
	# only the lamps near her lit
	if her.position.distance_to(_cut_at) > 0.04:
		_cut_at = her.position
		for ir in rooms:
			var front := ir != room and (ir.position.z > room.position.z + 0.05 or ir.position.x > room.position.x + 0.05)
			ir.cut_walls(her.position - ir.position, front)
		for l in _lamps:
			l.visible = l.global_position.distance_to(her.position) < 13.0
	# (the briefing dim: only in a room with a briefing screen)
	_dim = move_toward(_dim, 1.0 if sat_in != null and _screen_lights.has(sat_in) else 0.0, d / 1.2)
	var k := smoothstep(0.0, 1.0, _dim)
	_sun_now = lerpf(_sun_now, _sun_e, minf(1.0, 2.0 * d))
	_amb_now = lerpf(_amb_now, _amb_e, minf(1.0, 2.0 * d))
	sun.light_energy = lerpf(_sun_now, _sun_now * 0.22, k)
	_env.ambient_light_energy = lerpf(_amb_now, _amb_now * 0.35, k)
	for l in _lamps:
		var e0 := float(l.get_meta("e", LAMP_E))
		l.light_energy = lerpf(e0, e0 * 0.45, k)
	for ir in _screen_lights:
		(_screen_lights[ir] as SpotLight3D).light_energy = lerpf(SCREEN_E, SCREEN_E * 2.4, k if ir == sat_in else 0.0)
		if ir.has_meta("video_vp"):  # (the footage plays only while the room's seen)
			var vp: SubViewport = ir.get_meta("video_vp")
			vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if ir.visible else SubViewport.UPDATE_DISABLED
			(vp.get_child(0) as VideoStreamPlayer).paused = not ir.visible or intro != null
			(vp.get_child(0) as VideoStreamPlayer).visible = intro == null  # (the intro: the classroom's film off)
	# (seated: the view framed between her and the screen, the briefing in shot, as the game's room)
	var look_at := her.position + Vector3(0, 0.75, 0)
	if tv_on:
		look_at = look_at.lerp((_uses[_tv_use()][0] as Vector3) + Vector3(0, 0.9, 0), 0.6)
	elif turn and sat_in.data.has("screen"):
		var sc: Array = sat_in.data["screen"]
		look_at = look_at.lerp(sat_in.position + Vector3(float(sc[0]), 1.4, float(sc[1])), 0.42)
	if creator_on:  # (the creator up: she stands right of its form, zoomed in)
		look_at -= cam.global_transform.basis.x * _zoom * 0.62
		her.rotation.y = lerp_angle(her.rotation.y, deg_to_rad(45.0) + PI, minf(1.0, 8.0 * d))  # (facing you)
		look_at.y += 0.15
		_zoom = lerpf(_zoom, 3.0, minf(1.0, 3.0 * d))
		cam.size = _zoom
	if plotting:  # (the screen across the view, its top just under the view's, the front row's heads along the bottom)
		var vs := get_viewport().get_visible_rect().size
		var want_size := maxf(_slide_box.size.x * 1.06 * vs.y / vs.x, _slide_box.size.y / 0.6)
		_zoom = lerpf(_zoom, want_size, minf(1.0, 4.0 * d))
		cam.size = _zoom
		var c := _slide_box.get_center()
		look_at = Vector3(c.x, _slide_box.end.y + _zoom * 0.05 - _zoom * 0.5, c.z)
	if intro_focus != Vector3.INF:
		look_at = intro_focus
	if walling:
		look_at = names_wall.view_centre()
		_zoom = lerpf(_zoom, names_wall.view_size(), minf(1.0, 6.0 * d))
		cam.size = _zoom
	_focus = look_at if _focus == Vector3.INF else _focus.lerp(look_at, minf(1.0, 6.0 * d))
	cam.global_position = _focus + cam.global_transform.basis.z * 40.0
	_separate(d)
	_update_use(d)
	if tsf != null and not (is_instance_valid(panel) and panel.has_meta("tsf")):
		tsf.queue_free()  # (the terminal closed)
		tsf = null
	if kurenai != null:
		_update_sortie(d)
	if _my_bubble_t > 0.0:
		_my_bubble_t -= d
		_my_bubble.visible = _my_bubble_t > 0.0
	if seat >= 0 or intro_hold:
		chibi.dance_clip = ""  # (a chair, or the intro: the dance is over, not waiting for her to stand)
	if intro_hold or seat >= 0 or editor.visible or panel != null or (games != null and games.busy()) or (quarters != null and quarters.editing) or _busy 			or (net != null and net.chat_open()) or BugNote.holding():
		chibi.move = 0.0
		return
	var inp := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if inp == Vector2.ZERO:
		inp = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))).limit_length(1.0)
	var b := Basis.from_euler(Vector3(0, deg_to_rad(45.0), 0))  # (input stays screen-relative)
	var dir := b.x * inp.x + b.z * inp.y
	var run := Input.is_physical_key_pressed(KEY_SHIFT)
	if dir.length() > 0.1:
		var step := dir * (RUN_SPEED if run else WALK_SPEED) * d
		# (her floor: the whole step if it lands on floor, else along whichever axis does: she slides along walls)
		for s in [step, Vector3(step.x, 0, 0), Vector3(0, 0, step.z)]:
			if _walkable(her.position + s) and not _blocked(her.position, her.position + s):
				her.position += s
				break
		her.rotation.y = lerp_angle(her.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, TURN * d))
		chibi.move = LobbyDance.SPRINT_MOVE if run else 0.55  # (the walk cycle, or the sprint: LobbyDance)
		chibi.dance_clip = ""  # (walking off ends the dance: LobbyDance)
	else:
		chibi.move = 0.0


const SEP := 0.52  # m between two people's centres, arms and hips clear
## NOBODY CLIPS INTO ANYBODY (the Developer 2026-11-07: "make sure chibis dont clip into each other"): whoever's on their feet, closer than
## shoulder to shoulder, eases apart, never into a wall. On top of IsoWalker's giving way, which only looks ahead on a walk. Not someone
## settling into a chair (the last half metre), someone seated, or another player (their own machine moves them).
func _separate(d: float) -> void:
	var bodies: Array[Node3D] = []
	for w: IsoWalker in walkers:
		if w.visible and not bool(w.get_meta("hidden", false)) and not w.seated and not w.remote and not (w._sit_at != Vector3.INF and w.path.size() <= 1):
			bodies.append(w)
	if her != null and seat < 0 and her.visible and not hidden:
		bodies.append(her)
	var push := 2.2 * d  # m this frame: a quick side-step, not a shove
	for i in bodies.size():
		for j in range(i + 1, bodies.size()):
			var a := bodies[i]
			var b := bodies[j]
			var o := Vector3(b.position.x - a.position.x, 0.0, b.position.z - a.position.z)
			var dist := o.length()
			if dist >= SEP:
				continue
			# (exactly on top of each other: a way picked from who they are, so it's the same each frame)
			var way := o / dist if dist > 0.001 else Vector3(cos(float(i * 2 + j)), 0.0, sin(float(i * 2 + j)))
			var mv := minf((SEP - dist) * 0.5, push)
			_nudge(a, -way * mv)
			_nudge(b, way * mv)


func _nudge(n: Node3D, by: Vector3) -> void:
	var to := n.position + by
	if _walkable(to) and not _blocked(n.position, to):
		n.position = to


## The use points and the furniture's footprints, from every room's props; the prompt and the note labels.
func _make_uses() -> void:
	for ir in rooms:
		var pe: Array = ir.data.get("props", [])
		for i in ir.props.size():
			var n := ir.props[i]
			var bb := AABB()
			var first := true
			for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				var b := mi.global_transform * mi.get_aabb()
				bb = b if first else bb.merge(b)
				first = false
			var fp := Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z)
			if pe[i].has("use"):
				_uses.append([ir.position + n.position, String(pe[i]["use"]), ir, fp, n])
			if pe[i].has("block"):  # (an L sofa: its own footprint, [x0, z0, x1, z1] rects in the prop's metres)
				var yw := deg_to_rad(float(pe[i].get("yaw", 0.0)))
				for b in pe[i]["block"]:
					var c0 := n.global_position + Vector3(float(b[0]), 0, float(b[1])).rotated(Vector3.UP, yw)
					var c1 := n.global_position + Vector3(float(b[2]), 0, float(b[3])).rotated(Vector3.UP, yw)
					_blocks.append([Rect2(Vector2(minf(c0.x, c1.x), minf(c0.z, c1.z)), (Vector2(c1.x, c1.z) - Vector2(c0.x, c0.z)).abs()).grow(BODY), ir])
			elif not first and bb.size.y > 0.05:  # (not a flat thing on the floor)
				_blocks.append([fp.grow(BODY), ir, n])
			if pe[i].get("steam", false) or String(pe[i].get("use", "")) == "shower":  # (the tub, a shower: steam while in use)
				var st: IsoSteam
				if pe[i].has("use"):  # (a shower: the stall between its dividers, 1.3 m out from the wall, from the floor up)
					st = IsoSteam.new(Vector3(1.0, 0.1, 0.9))  # (only this one: a shower also made the tub's kind first and dropped it unfreed, 3 orphans per base load)
					st.position = n.global_position + (n.global_basis * Vector3(0, 0, 0.35)) + Vector3(0, 1.1, 0)
				else:
					st = IsoSteam.new(Vector3(maxf(bb.size.x - 0.4, 0.3), 0.1, maxf(bb.size.z - 0.4, 0.3)))
					st.position = Vector3(bb.get_center().x, bb.end.y, bb.get_center().z)
				add_child(st)
				_steam.append([n, st])
		# (spots: a use point with no prop of its own, the dartboard's throwing line: {"use", "at": [x, z]})
		for e in ir.data.get("spots", []):
			var at: Array = e["at"]
			var p := ir.position + Vector3(float(at[0]), 0, float(at[1]))
			_uses.append([p, String(e["use"]), ir, Rect2(p.x - 0.45, p.z - 0.45, 0.9, 0.9), null, e])
	_ui = CanvasLayer.new()
	add_child(_ui)
	for k in 2:
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 18)
		l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 6)
		l.visible = false
		_ui.add_child(l)
		if k == 0:
			_prompt = l
		else:
			_toast = l
			l.position = Vector2(16, 44)


## The nearest use point within reach (none while she's sat, or a panel's up), its prompt floated over it.
func _update_use(d: float) -> void:
	_toast_t -= d
	_toast.visible = _toast_t > 0.0
	_use_now = -1
	if seat < 0 and panel == null and not editor.visible and not hidden:  # (not from inside a shower)
		var best := USE_REACH
		for i in _uses.size():
			var dd := _use_dist(i)
			if dd < best:
				best = dd
				_use_now = i
	_talk_to = null
	if seat < 0 and panel == null and not editor.visible:
		# (someone sat down beats the thing they're sat at: a pilot at the computer is who you came to talk to, the
		# Developer 2026-11-01; someone standing only when nearer than the use point)
		var ud := _use_dist(_use_now) if _use_now >= 0 else INF
		var bt := TALK_REACH + 0.3  # (a seated one's chair keeps you a little further off)
		for w in walkers:
			var dw := Vector2(w.position.x - her.position.x, w.position.z - her.position.z).length()
			if w.visible and dw < minf(bt, TALK_REACH + (0.3 if w.seated else 0.0)) and (w.seated or dw < ud) and not w.remote:  # (another human: typed chat, not E)
				bt = dw
				_talk_to = w
	var opts := []
	if seat >= 0 and panel == null and _tv_use() >= 0:  # (sat facing the TV: watch it, or get up)
		var hp := her.position + Vector3(0, 1.6, 0)
		opts.append(["tv", "Watch TV", hp, 0.0])
		opts.append(["sit", "Stand up", hp, 1.0])
	var sd := _seat_dist() if seat < 0 and panel == null and not editor.visible and not hidden else INF
	if _talk_to != null:
		opts.append(["talk", "Talk to %s" % _talk_to._label.text, _talk_to.position + Vector3(0, 1.95, 0),
			Vector2(_talk_to.position.x - her.position.x, _talk_to.position.z - her.position.z).length()])
	if _use_now >= 0:
		var uk := String(_uses[_use_now][1])
		opts.append(["use", (quarters.use_label(uk, int(_uses[_use_now][5]["bedroom"]) if uk == "reclaim" else 0) 			if quarters != null and uk in ["desk", "wardrobe", "cardbox", "radio", "reclaim"] else (_lockers_label() if uk == "lockers" 			else String(USE_NAMES.get(uk, uk.to_upper())))), (_uses[_use_now][0] as Vector3) + Vector3(0, 1.9, 0),
			_use_dist(_use_now) if _talk_to == null else INF])  # (with someone to talk to there, the talk comes first)
	if sd < INF:
		opts.append(["sit", "Sit down", her.position + Vector3(0, 1.95, 0), sd + 0.001])
	opts.sort_custom(func(a, b): return float(a[3]) < float(b[3]))
	var key := ",".join(opts.map(func(o): return String(o[0]) + String(o[1])))
	if key != _opt_key:
		_opt_key = key
		_opt_i = 0
	_opts = opts
	_prompt.visible = not opts.is_empty() and (seat < 0 or String(opts[0][0]) == "tv")
	if not _prompt.visible:
		return
	var lines := []
	for i in opts.size():
		lines.append((VrFront.key("E") + "  " if i == _opt_i else "    ") + String(opts[i][1]))
	if opts.size() > 1:
		lines.append(VrFront.key("Q") + "  next")
	_prompt.text = "\n".join(lines)
	_prompt.reset_size()  # (a Label never shrinks by itself: after a longer prompt a short one sat off to the left)
	var at := cam.unproject_position(opts[_opt_i][2] as Vector3)
	var vs := get_viewport().get_visible_rect().size  # (kept on screen: over a seated one close up it went off the top)
	_prompt.position = (at - Vector2(_prompt.size.x * 0.5, _prompt.size.y)).clamp(Vector2(8, 48), vs - _prompt.size - Vector2(8, 8))


func _use_dist(i: int) -> float:
	if _uses[i][2] != _room_at(her.position):
		return INF  # (only her own room's: the washroom's showers came up through the wall in the hall)
	if _uses[i][1] == "reclaim" and not quarters.door_offer(int(_uses[i][5]["bedroom"])):
		return INF  # (a bedroom door's: free or sealed, for a pilot who could take it, or shut to you as another pilot's: it says so, NDIV-23 / NDIV-33)
	var r: Rect2 = _uses[i][3]
	var q := Vector2(her.position.x, her.position.z)
	return q.distance_to(q.clamp(r.position, r.end))


func _seat_dist() -> float:
	var bd := INF
	var here := _room_at(her.position)
	for i in _seats.size():
		if not _seat_free(i, here):
			continue
		var p: Vector3 = _seats[i][0]
		bd = minf(bd, Vector2(p.x - her.position.x, p.z - her.position.z).length())
	return bd if bd < SIT_REACH else INF


## A chair E sits her in: free, in her own room (a player's report on 0.7.8: "E Sit down" came through the wall in
## the quarters' corridor, a bedroom's bed against it on the far side), not a bed's place looking at the wall.
func _seat_free(i: int, here: IsoRoom) -> bool:
	if _seat_owner.has(i) or _seats[i][2] != here:
		return false
	return not (_seats[i][3] is Node and String((_seats[i][3] as Node).get_meta("item", "")) == "bed" and seat_faces_wall(i))


## E on a use point: the ARCHIVE opens its terminal; the others aren't wired to the base yet (a note says so).
func _lockers_label() -> String:
	var lk: Dictionary = Pilots.me.get("look", {}) if Pilots.has_pilot() else {}
	if lk.is_empty() or not swappable(lk):
		return "LOCKERS"
	return "LOCKERS: change into your %s" % ("casual clothes" if base_outfit(lk) == "hardsuit" else "hardsuit")


func _use(kind: String) -> void:
	if intro != null and intro.use(kind):
		return
	match kind:
		"lockers":
			change_outfit()
		"crt", "archive":  # (the rec room's computer too: TSF-NET, the period desktop, as the office's archive and the
			# bedrooms' desks; 2026-12-01 report "this computer is the old style need the windows 95 style one": it was
			# the green-screen terminal, LoungeAmenities.CrtTerminal, whose watch and recruitment have their own places)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var t := TsfNet.new()
			t.set_meta("closable", true)
			_ui.add_child(t)
			panel = t
			t.closed.connect(func():
				t.queue_free()
				panel = null)
		"board":
			board.open()
		"sim":  # (the simulator pods: the board's TRAINING, Kurenai's simulator)
			board.view("training")
		"jukebox":
			lmusic.open_jukebox()
		"pool":
			games.open_pool(_uses[_use_now][0] if _use_now >= 0 else her.position)
		"pingpong":
			games.open_pingpong(_uses[_use_now][0] if _use_now >= 0 else her.position)
		"cards":
			games.open_cards(_uses[_use_now][0] if _use_now >= 0 else her.position)
		"uniform":  # (your quarters' uniform display: the close-up of your awards, scripts/awards_display.gd)
			var ad := get_node_or_null("AwardsDisplay")
			if ad != null:
				ad.open()
		"desk", "wardrobe", "cardbox", "radio":  # (the bedrooms': IsoQuarters)
			quarters.use(kind)
		"reclaim":  # (a sealed bedroom's door, in the corridor: IsoQuarters)
			quarters.use(kind, int(_uses[_use_now][5]["bedroom"]))
		"peep", "vend":  # (the PEEPMASTER close up: its keypad, the flap, into the Inventory)
			_close_panel()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var pv := PeepVend.new(self)
			_ui.add_child(pv)
			panel = pv
		"watch":  # (the MISSION WATCH: a sortie in progress, as the old lounge's)
			_close_panel()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var w := MissionWatch.new()
			w.set_meta("closable", true)
			w.look_of = func(slot: int) -> Dictionary: return Pilots.me.get("look", {}) if slot == Net.my_slot else {}
			_ui.add_child(w)
			panel = w
			w.closed.connect(_close_panel)
		"shower", "stall", "wash":  # (the washroom, as the old lounge's: behind the curtain / the door a while; the mirror)
			_washroom(kind, _uses[_use_now][0] if _use_now >= 0 else her.position)
		"recruit":  # (the C.O. office's console: RECRUITMENT, the MISSION BOARD's tab, as the old lounge's)
			open_recruitment()
		"hall":  # (the HALL OF HEROES room's wall of names: THE VIEW, IsoHallWall; else the old lounge's panel, HallWall)
			if names_wall != null:
				names_wall.open()
				return
			if hall_wall == null:
				hall_wall = HallWall.new(self)
				_ui.add_child(hall_wall)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			hall_wall.open_panel()
		"tsf":  # (the hangar's TSF TERMINAL: your machine's paint and loadout, the old lounge's: TsfTerminal)
			if Pilots.is_stand_in() or not Pilots.has_pilot():
				tsf_term.open()  # (it says why not)
				return
			if tsf == null:
				tsf = MechSprite.new()
				tsf.scale = Vector2(2.0, 2.0)
				var vs := get_viewport().get_visible_rect().size
				tsf.position = Vector2(vs.x - 190.0, vs.y - 40.0)  # (its feet: right of the panel)
				_ui.add_child(tsf)
				tsf.set_livery(Pilots.livery(), Net.my_slot)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			tsf_term.open()
		"darts":  # (the rec room's dartboard, the old lounge's: three darts, the score in her bubble)
			_throw_darts(_uses[_use_now] if _use_now >= 0 else [])
		"arcade":  # (the cabinet, the old lounge's STAR GUARDIAN: a go, the score, the hi-score)
			_play_arcade(_uses[_use_now][0] if _use_now >= 0 else her.position)
		"lore":  # (the classroom's terminals: the ARCHIVE's lore pages, as the old lecture hall's)
			games._open_archive()
		"tv":  # (the TV: its channels, as on the old lounge's sofa; Esc turns it off)
			var tv := LoungeAmenities.TvView.new()
			add_child(tv)
			panel = tv
			tv.closed.connect(func(): panel = null)
		_:
			_toast.text = "%s: not wired into the base yet (the lounge port)" % USE_NAMES.get(kind, kind)
			_toast_t = 2.5


## The furniture: a step that would take her into a prop's footprint (from outside it) is blocked.
func _blocked(from: Vector3, to: Vector3) -> bool:
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	for bl in _blocks:
		var r: Rect2 = bl[0]
		if r.has_point(b) and not r.has_point(a):
			return true
	return false


## The signs (the Developer 2026-10-29: "actual in game signs, not random big yellow text"): over each door in its
## room's upright north / west wall, a dark steel plate with the room beyond in lit lettering; on the other side, where
## that wall is the room's cut-away south / east edge, the room's name stencilled on the floor by the doorway, like
## the hangar's markings; and a painted threshold across each doorway. Each is its room's: hidden with it, the plate
## cut away with its wall.
func _make_signs() -> void:
	_sill_mat = StandardMaterial3D.new()
	_sill_mat.albedo_color = Color(0.86, 0.66, 0.2, 0.55)
	_sill_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sill_mat.roughness = 1.0
	var plate_m := StandardMaterial3D.new()
	plate_m.albedo_color = Color(0.11, 0.13, 0.17)
	plate_m.metallic = 0.4
	plate_m.roughness = 0.6
	var rim_m := StandardMaterial3D.new()
	rim_m.albedo_color = Color(0.62, 0.5, 0.24)
	rim_m.metallic = 0.6
	rim_m.roughness = 0.45
	# (two rooms each with a door in one doorway, the lobby's south and the entrance's north: one drawn, one threshold)
	var sills := {}
	for dr in _door_rooms:
		var r1: IsoRoom = dr[0]
		var d1: Dictionary = r1.doors[int(dr[1])]
		if String(d1.get("side", "")) != "s":
			continue
		var twin := false
		for d2 in _door_rooms:
			if d2[0] == dr[2] and d2[2] == r1:
				var r2: IsoRoom = d2[0]
				if (r1.position + (d1["centre"] as Vector3)).distance_to(r2.position + (r2.doors[int(d2[1])]["centre"] as Vector3)) < 0.1:
					r1.hide_door(int(dr[1]))
					twin = true
		# (a doorway with this room's leaves in the other room's door piece, a bedroom's in its wing corridor's wall,
		# 2026-12-01 report "quarters 01 door is buggy, opens but shows as closed": the piece's painted shut door stood over
		# the open leaves: IsoRoom.hand_door)
		if not twin:
			r1.hand_door(int(dr[1]), dr[2])
	for dr in _door_rooms:
		var ir: IsoRoom = dr[0]
		var other: IsoRoom = dr[2]
		var dd: Dictionary = ir.doors[int(dr[1])]
		var west := int(dd["yaw"]) == 90
		var c: Vector3 = ir.position + (dd["centre"] as Vector3)
		var into := Vector3(1, 0, 0) if west else Vector3(0, 0, 1)  # (into the door's own room)
		if dd.get("side", "") == "s":
			into = Vector3(0, 0, -1)
		var face := Basis(Vector3.UP, PI * 0.5) if west else Basis.IDENTITY  # (a plate facing into the room)
		# the plate over the door, on ir's wall: the room beyond
		var plate := Node3D.new()
		plate.position = c - ir.position + into * 0.035 + Vector3(0, 2.58, 0)  # (over the 2.35 m door's frame, tools/iso/doors.py)
		plate.basis = face
		ir.add_child(plate)
		var rim := MeshInstance3D.new()
		var rb := BoxMesh.new()
		rb.size = Vector3(1.9, 0.42, 0.03)
		rim.mesh = rb
		rim.material_override = rim_m
		plate.add_child(rim)
		var pm := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(1.84, 0.36, 0.04)
		pm.mesh = pb
		pm.material_override = plate_m
		plate.add_child(pm)
		var txt := _sign_text(String(ROOM_SIGNS.get(String(other.data["name"]), String(other.data["name"]).to_upper())), 50)
		txt.position = Vector3(0, 0, 0.022)
		txt.modulate = Color(1.0, 0.86, 0.5)
		plate.add_child(txt)
		ir._walls.append([plate, "w" if west else "n", float((dd["centre"] as Vector3).x if west else (dd["centre"] as Vector3).z), 0.0, 0.0, false])
		# the stencil on the other room's floor, just inside the doorway: the door's own room
		var st := _sign_text(String(ROOM_STENCILS.get(String(ir.data["name"]), ROOM_SIGNS.get(String(ir.data["name"]), String(ir.data["name"]).to_upper()))), 56)
		st.shaded = true
		st.modulate = Color(0.86, 0.68, 0.24, 0.9)
		st.outline_size = 0
		st.basis = Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)) if west else Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))
		st.position = c - other.position - into * 1.7 + Vector3(0, 0.014, 0)
		# (the audit 2026-11-30: "READY ROOM" cut to "ADY ROOM" by the floor's edge, "LOBBY" printed over "QUARTERS WING 2":
		# the stencil kept on its room's floor, and stepped further in from its doorway while it lies over another)
		var half := Vector2(st.font.get_string_size(Lang.t(st.text), HORIZONTAL_ALIGNMENT_LEFT, -1, st.font_size).x * st.pixel_size * 0.5 + 0.1, st.font_size * st.pixel_size * 0.6)
		var osz: Array = other.data["size"]
		if west:
			st.position.z = clampf(st.position.z, minf(half.x, float(osz[1]) * 0.5), maxf(float(osz[1]) - half.x, float(osz[1]) * 0.5))
		else:
			st.position.x = clampf(st.position.x, minf(half.x, float(osz[0]) * 0.5), maxf(float(osz[0]) - half.x, float(osz[0]) * 0.5))
		# (and clear of the low south / east rim, which hides the 0.75 m of floor behind it from the camera)
		st.position.z = minf(st.position.z, float(osz[1]) - (half.x + 0.65 if west else 0.75))
		st.position.x = minf(st.position.x, float(osz[0]) - (0.75 if west else half.x + 0.65))
		var taken: Array = other.get_meta("stencils", [])
		var box := Vector2(half.y, half.x) if west else half
		for tries in 4:
			var sr := Rect2(Vector2(st.position.x, st.position.z) - box, box * 2.0)
			if not taken.any(func(o: Rect2): return o.intersects(sr)):
				taken.append(sr)
				break
			st.position -= into * 0.55
		other.set_meta("stencils", taken)
		other.add_child(st)
		if ir.data.has("bedroom"):  # (a bedroom's: its number and who holds it, IsoQuarters)
			_bed_stencils[int(ir.data["bedroom"])] = st
		# the painted threshold across the doorway
		var sill := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(1.9, 0.36)
		q.orientation = PlaneMesh.FACE_Y
		sill.mesh = q
		sill.material_override = _sill_mat
		sill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sill.position = c - ir.position + Vector3(0, 0.012, 0)
		sill.rotation.y = PI * 0.5 if west else 0.0
		if not sills.has(Vector3i(c * 10.0)):  # (one a doorway)
			sills[Vector3i(c * 10.0)] = true
			ir.add_child(sill)
		else:
			sill.free()
		# (the Developer 2026-10-29: "I can't actually see where the door I came in is, needs some kind of cue": on a
		# cut-away edge the door goes down with its wall) chevrons on the floor pointing out through the doorway (the
		# hazard posts tried with them: "lose the hazard posts, keep the chevrons")
		for k in 2:
			var ch := _chevron()
			ch.position = c - other.position - into * (0.42 + 0.4 * k) + Vector3(0, 0.016, 0)
			ch.rotation.y = atan2(into.x, into.z)
			other.add_child(ch)
			if not dd.has("chevrons"):
				dd["chevrons"] = []
			(dd["chevrons"] as Array).append(ch)  # (IsoQuarters hides them on a door that's shut to her)


## A floor chevron pointing along +Z: two amber bars in a V.
func _chevron() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for sgn: float in [-1.0, 1.0]:
		var a := Vector3(sgn * 0.42, 0, -0.12)
		var b := Vector3(0, 0, 0.18)
		var w := Vector3(0, 0, -0.13)
		for v in [a, b, b + w, a, b + w, a + w]:
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.66, 0.18, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _sign_text(t: String, size: int) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = Game.font
	l.font_size = size
	l.pixel_size = 0.0042
	l.outline_size = 4
	l.outline_modulate = Color(0.05, 0.04, 0.03)
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	l.double_sided = false
	return l


## The veil: a quad over the camera (room_veil.gdshader), and each door's two rooms.
func _make_veil() -> void:
	_veil = ShaderMaterial.new()
	_veil.shader = load("res://shaders/room_veil.gdshader")
	_veil.render_priority = 100  # (over everything, the chibi's see-through bits too)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.material = _veil
	q.mesh = qm
	q.extra_cull_margin = 16384.0
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(q)
	for ir in rooms:
		_lit[ir] = 1.0 if ir == room else 0.0
		for i in ir.doors.size():
			var dd: Dictionary = ir.doors[i]
			var c: Vector3 = ir.position + (dd["centre"] as Vector3)
			# (a door on its room's south edge, "side": "s": the room beyond is south of it, the hub's bedrooms off their wing
			# corridors, the Developer 2026-10-30)
			var other := _room_at(c + Vector3(0, 0, 0.5) if dd.get("side", "") == "s" 				else c - (Vector3(0.5, 0, 0) if int(dd["yaw"]) == 90 else Vector3(0, 0, 0.5)))
			if other != null and other != ir:
				_door_rooms.append([ir, i, other])


## Her room fades up, the others down; a room fully dark and behind no open door is hidden (no draws, no lights).
## (--see-all: every room lit, the whole base's overview shot)
var _see_all := "--see-all" in OS.get_cmdline_user_args()
func _update_veil(d: float) -> void:
	var rects := PackedVector4Array()
	var lits := PackedFloat32Array()
	var seen := {}
	var holes := PackedVector4Array()  # an open door from hers: centre x, z, along z (yaw 90) 1 / along x 0, half width
	var holes_b := PackedVector4Array()  # its height, how lit, the room beyond's index in rects
	for dr in _door_rooms:
		var dd: Dictionary = (dr[0] as IsoRoom).doors[int(dr[1])]
		var op := float(dd.get("open", 0.0))
		if op > 0.01 and (dr[0] == room or dr[2] == room) and holes.size() < 16:
			var o: IsoRoom = dr[2] if dr[0] == room else dr[0]
			var c: Vector3 = (dr[0] as IsoRoom).position + (dd["centre"] as Vector3)
			holes.append(Vector4(c.x, c.z, 1.0 if int(dd["yaw"]) == 90 else 0.0, PEEK_HALF * op))
			holes_b.append(Vector4(PEEK_H, PEEK * op, rooms.find(o), 0.0))
	for ir in rooms:
		var want := 1.0 if ir == room or _see_all else 0.0
		_lit[ir] = move_toward(float(_lit[ir]), want, d / VEIL_FADE)
		var sz: Array = ir.data["size"]
		rects.append(Vector4(ir.position.x - 0.3, ir.position.z - 0.3, ir.position.x + float(sz[0]) + 0.1,
			ir.position.z + float(sz[1]) + 0.1))
		lits.append(float(_lit[ir]))
		if float(_lit[ir]) > 0.0:
			seen[ir] = true
	var spots := PackedVector4Array()
	for dr in _door_rooms:
		var ir: IsoRoom = dr[0]
		var dd: Dictionary = ir.doors[int(dr[1])]
		var op := float(dd.get("open", 0.0))
		if op <= 0.01 or not (seen.has(ir) or seen.has(dr[2])):
			continue
		var c: Vector3 = ir.position + (dd["centre"] as Vector3)
		spots.append(Vector4(c.x, c.z, GLIMPSE_R, GLIMPSE * op))
		seen[ir] = true
		seen[dr[2]] = true
	for ir in rooms:
		ir.visible = seen.has(ir)
	_veil.set_shader_parameter("rects", rects)
	_veil.set_shader_parameter("lit", lits)
	_veil.set_shader_parameter("count", mini(rects.size(), 32))  # (room_veil.gdshader's arrays hold 32)
	_veil.set_shader_parameter("spots", spots)
	_veil.set_shader_parameter("spot_count", mini(spots.size(), 32))
	_veil.set_shader_parameter("holes", holes)
	_veil.set_shader_parameter("holes_b", holes_b)
	_veil.set_shader_parameter("hole_count", holes.size())


## The room whose floor p stands on (its walls' line included), or null.
func _room_at(p: Vector3) -> IsoRoom:
	for ir in rooms:
		var sz: Array = ir.data["size"]
		if Rect2(ir.position.x, ir.position.z, float(sz[0]), float(sz[1])).has_point(Vector2(p.x, p.z)):
			return ir
	return null


## Her floor: inside a room, clear of its walls; or through an open doorway.
func _walkable(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for ir in rooms:
		var sz: Array = ir.data["size"]
		if Rect2(ir.position.x + 0.3, ir.position.z + 0.3, float(sz[0]) - 0.6, float(sz[1]) - 0.6).has_point(q):
			return true
	for ir in rooms:
		for dd in ir.doors:
			if bool(dd["locked"]) or float(dd.get("open", 0.0)) < 0.6:
				continue
			var c: Vector3 = ir.position + (dd["centre"] as Vector3)
			var r := Rect2(c.x - 0.7, c.z - PASS_HALF, 1.4, PASS_HALF * 2.0) if int(dd["yaw"]) == 90 \
				else Rect2(c.x - PASS_HALF, c.z - 0.7, PASS_HALF * 2.0, 1.4)
			if r.has_point(q):
				return true
	return false


## The room's own light (its sun's colour and strength, its ambient), eased in as she walks into it.
func _room_light() -> void:
	var sd: Dictionary = room.data.get("sun", {})
	var sc0: Array = sd.get("color", [1.0, 0.88, 0.7])
	sun.light_color = Color(float(sc0[0]), float(sc0[1]), float(sc0[2]))
	_sun_e = float(sd.get("energy", SUN_E))
	_amb_e = float(room.data.get("ambient", AMB_E))


## E: into the nearest chair within SIT_REACH (facing the way it faces, sat ON its seat), or back up where she stood.
func _sit_toggle() -> void:
	if seat_locked:
		return
	if seat >= 0:
		seat = -1
		her.position = _stand_at
		chibi.sitting = false
		chibi.dangle = false
		return
	var best := -1
	var bd := SIT_REACH
	var here := _room_at(her.position)
	for i in _seats.size():
		if not _seat_free(i, here):
			continue  # (someone's sat there, it's through a wall, or a bed's place looking straight at the wall)
		var p: Vector3 = _seats[i][0]
		var dd := Vector2(p.x - her.position.x, p.z - her.position.z).length()
		if dd < bd:
			best = i
			bd = dd
	if best < 0:
		return
	seat = best
	_stand_at = her.position
	var sp: Vector3 = _seats[best][0]
	chibi.move = 0.0
	chibi.sitting = true
	var lift := sp.y - chibi.seat_drop() * PILOT_SCALE  # (the seat's height over the chibi's own seated hips)
	chibi.dangle = lift > 0.03
	var sy := float(_seats[best][1])
	her.position = Vector3(sp.x - sin(sy) * IsoWalker.SIT_BACK, maxf(lift - IsoWalker.SIT_SINK, 0.0), sp.z - cos(sy) * IsoWalker.SIT_BACK)
	her.rotation.y = sy + PI  # (the seat's front is +Z, the chibi's -Z)


static var _fps_was := "detailed"  # what the FPS COUNTER was before F11 turned it off (off since the game started: F11 brings DETAILED)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and TypingGuard.active():
		return  # (a line is being typed, chat or a field: E / G / R / X / I and the rest aren't the base's; an input method's composition keys fall through the LineEdit)
	if _card_skip.is_valid() and e is InputEventKey and e.pressed and (e as InputEventKey).keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		var f := _card_skip  # (the new pilot's card: on to the enlist)
		_card_skip = Callable()
		f.call()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER] and net != null 			and Net.online() and panel == null and not net.chat_open() and not editor.visible:
		net.open_chat()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_I 			and not editor.visible and not (net != null and net.chat_open()) and not BugNote.holding():
		if panel is InventoryPanel:  # (I: the INVENTORY, open / shut)
			_close_panel()
		elif panel == null and not (games != null and games.busy()) and not (quarters != null and quarters.editing):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var ip := InventoryPanel.new(self)
			_ui.add_child(ip)
			panel = ip
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_B and quarters != null 			and not quarters.editing and quarters.can_edit():
		quarters.toggle_edit()
	if (e.is_action_pressed("music_channel") or e.is_action_pressed("music_next")) and kurenai != null and intro == null and not editor.visible \
			and not (net != null and net.chat_open()) and not BugNote.holding():  # , and . : the MUSIC CHANNEL, your own music's next song (MyMusic)
		if e.is_action_pressed("music_channel"):
			MyMusic.step_channel("base")
		else:
			MyMusic.next_track()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_E and panel == null 			and not (games != null and games.busy()) and not (quarters != null and quarters.editing):
		var pick := String(_opts[_opt_i][0]) if (seat < 0 or _tv_use() >= 0) and _opt_i < _opts.size() else "sit"
		match pick:
			"talk":
				_talk(_talk_to)
			"tv":
				_use("tv")
			"use":
				_use(String(_uses[_use_now][1]))
			_:
				_sit_toggle()
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_G and panel == null and seat < 0 \
			and not intro_hold and not editor.visible and not (net != null and net.chat_open()) and not BugNote.holding() and not hidden \
			and not (games != null and games.busy()) and not (quarters != null and quarters.editing):  # G: DANCE, again the next one (LobbyDance)
		chibi.dance_clip = LobbyDance.next(chibi.dance_clip)
		_toast.text = "DANCE: %s      G  next      walk to stop" % LobbyDance.name_of(chibi.dance_clip)
		_toast_t = 3.0
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_Q and panel == null and _opts.size() > 1 and (seat < 0 or _tv_use() >= 0):
		_opt_i = (_opt_i + 1) % _opts.size()  # (E's choices: the next one highlighted)
	if e is InputEventKey and e.pressed and not e.echo and kurenai != null:
		match (e as InputEventKey).physical_keycode:
			KEY_R:  # (sat in the briefing room: ready for the briefing / to sortie)
				if flow_me_seated() and panel == null:
					flow.set_ready(not (flow.pre_ready.get(Net.my_slot, false) if flow.phase == "briefing" else flow.is_ready))
			KEY_X:  # (CANCEL SORTIE)
				if flow.primed and panel == null:
					_cancel_sortie()
			KEY_SPACE:  # (the briefing: the next line, offline)
				if flow.phase == "briefing" and not Net.online():
					_brief_t = 0.0
			KEY_ESCAPE:
				if panel != null and panel.has_meta("closable") and not panel is TsfNet:
					_close_panel()
	if e.is_action_pressed("counters"):  # (F11: the FPS COUNTER setting off, or back as it was; in a mission the key is the big counters', main.gd)
		var fps_now := String(Game.gfx_sel.get("fps", "off"))
		if fps_now != "off":
			_fps_was = fps_now
		Game.set_gfx("fps", "off" if fps_now != "off" else _fps_was)
		_toast.text = "FPS COUNTER: %s" % ("OFF" if fps_now != "off" else "ON")
		_toast_t = 2.0
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_END:
		_debug_shot()
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_TAB and (DevFlags.quick or rooms.size() == 1):
		editor.visible = not editor.visible  # (the look editor and room switcher: a dev tool now the base is the game's lobby)
	if e is InputEventMouseButton and e.pressed and panel == null:  # (an open panel owns the wheel: the hangar's own zoom must not move the base's)
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_user = maxf(ZOOM_MIN, _zoom_user * 0.9)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_user = minf(ZOOM_MAX, _zoom_user * 1.1)


## End: a debug screenshot (the Developer 2026-10-31: "a new debug key for end that captures images, so I can debug
## visual glitches in the lobby"): the frame as it is to shots/debug/lobby_<time>.png in the project (user://
## lobby_shots in an exported game), and beside it a .txt of where it was: the room, her place, the zoom, and the
## arguments that put a test run there (--at= --zoom=) to look at the same spot again. A note on screen says so.
func _debug_shot() -> void:
	var dir := "res://shots/debug" if OS.has_feature("editor") or not OS.has_feature("template") else "user://lobby_shots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var stamp := Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var base := ProjectSettings.globalize_path("%s/lobby_%s" % [dir, stamp])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(base + ".png")
	var ir := _room_at(her.position)
	var lines := [
		"time: %s" % Time.get_datetime_string_from_system(),
		"room: %s" % (String(ir.data.get("name", "?")) if ir != null else "-"),
		"at: %.2f, %.2f   (in the room: %s)" % [her.position.x, her.position.z,
			("%.2f, %.2f" % [her.position.x - ir.position.x, her.position.z - ir.position.z]) if ir != null else "-"],
		"zoom: %.2f   seat: %d   panel: %s" % [_zoom_user, seat, panel.get_class() if panel != null else "-"],
		"props style: %s   fps: %d   window: %s" % [IsoRoom.style(), Engine.get_frames_per_second(), str(get_viewport().get_visible_rect().size)],
		"repro: scenes/chibi_lobby.tscn -- --at=%.2f,%.2f --zoom=%.2f" % [her.position.x, her.position.z, _zoom_user],
	]
	var f := FileAccess.open(base + ".txt", FileAccess.WRITE)
	if f != null:
		f.store_string("
".join(lines) + "
")
	print("DEBUG SHOT ", base, ".png")
	var cl := CanvasLayer.new()
	cl.layer = 120
	var lb := Label.new()
	lb.text = "Debug shot saved: %s.png" % base.get_file()
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 6)
	lb.position = Vector2(16, get_viewport().get_visible_rect().size.y - 72)
	cl.add_child(lb)
	add_child(cl)
	var tw := lb.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(lb, "modulate:a", 0.0, 0.6)
	tw.tween_callback(cl.queue_free)


## The lamps' warm pools (one at each "glow" decal, a little out from its wall; "range" for the hangar's floodlights)
## and the briefing screen's cool wash, in every room.
func _make_lights() -> void:
	for ir in rooms:
		# (a room's "ceiling_lights" [x, z]: broad soft pools from overhead, the lobby trial's even wash in place of the
		# wall lamps' small round ones, the Developer 2026-10-30: "the old version had very blocky lighting")
		for c in ir.data.get("ceiling_lights", []):
			var cl := OmniLight3D.new()
			cl.light_color = Color(1.0, 0.86, 0.66)
			if "--skin-light=cool" in OS.get_cmdline_user_args() or ir.data.get("ceiling_cool", false):
				cl.light_color = Color(0.84, 0.92, 1.0)  # (fluorescent tubes: the cool military trial)
			cl.omni_range = float(ir.data.get("ceiling_range", 6.5))
			cl.omni_attenuation = 0.8
			cl.set_meta("e", LAMP_E * 0.7)
			cl.light_energy = float(cl.get_meta("e"))
			cl.position = Vector3(float(c[0]), 2.7, float(c[1]))
			ir.add_child(cl)
			_lamps.append(cl)
		# (a room's "spot_lights" [x, z]: a warm spot from the ceiling straight down on a feature, the lobby's statue corner)
		for c in ir.data.get("spot_lights", []):
			var sl := SpotLight3D.new()
			sl.light_color = Color(1.0, 0.82, 0.6)
			sl.spot_range = 4.5
			sl.spot_angle = 32.0
			sl.spot_attenuation = 0.6
			sl.set_meta("e", LAMP_E * 2.2)
			sl.light_energy = float(sl.get_meta("e"))
			sl.position = Vector3(float(c[0]), 3.4, float(c[1]))
			sl.rotation_degrees = Vector3(-90, 0, 0)
			ir.add_child(sl)
			_lamps.append(sl)
		for e in ir.data.get("decals", []):
			if not e.get("glow", false):
				continue
			var at: Array = e["at"]
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.78, 0.5)
			l.omni_range = float(e.get("range", 2.8))
			l.set_meta("e", LAMP_E * (1.6 if l.omni_range > 4.0 else 1.0))
			l.light_energy = float(l.get_meta("e"))
			l.omni_attenuation = 1.6
			match String(e["on"]):
				"west":
					l.position = Vector3(0.35, float(at[1]), float(at[0]))
				"east":  # (the seated view's wall: its lamps come and go with it)
					l.position = Vector3(float((ir.data["size"] as Array)[0]) - 0.35, float(at[1]), float(at[0]))
				"floor":
					l.position = Vector3(float(at[0]), 1.0, float(at[1]))
				_:
					l.position = Vector3(float(at[0]), float(at[1]), 0.35)
			(ir.seated_only if String(e["on"]) == "east" else ir as Node).add_child(l)
			_lamps.append(l)
		if not ir.data.has("screen") or not (String(ir.data["name"]) == "briefing_v2" or ir.data.has("video")):
			continue  # (the briefing screen's light: the briefing room's own)
		var sc: Array = ir.data.get("screen", [4.0, 0.0])
		var sl := SpotLight3D.new()
		sl.light_color = Color(0.45, 0.65, 1.0)
		sl.light_energy = SCREEN_E
		sl.spot_range = 9.0
		sl.spot_angle = 62.0
		sl.spot_attenuation = 1.2
		sl.position = Vector3(float(sc[0]), 1.6, float(sc[1]) + 0.25)
		sl.rotation_degrees = Vector3(-18, 180, 0)  # (facing +z: into the room, a little down)
		ir.add_child(sl)
		_screen_lights[ir] = sl
		if ir.data.has("video"):
			_screen_video(ir, String(ir.data["video"]))


## A room's wall screen playing low-res footage on a loop (the classroom, the Developer 2026-10-29): the clip in a small
## SubViewport, its picture on the screen's glass ("mission_screen") with hard pixels.
func _screen_video(ir: IsoRoom, path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(480, 192)  # (the picture's own pixels are 240 x 96; this keeps the Volk Data's subtitles sharp over them)
	vp.disable_3d = true
	var vsp := VideoStreamPlayer.new()
	vsp.stream = load(path)
	vsp.expand = true
	vsp.size = Vector2(vp.size)
	vsp.loop = true
	vsp.volume_db = float(ir.data.get("video_db", -80.0))  # (the classroom's has its own sound: it's paused when the room's not seen)
	vsp.autoplay = true
	vp.add_child(vsp)
	ir.add_child(vp)
	ir.set_meta("video_vp", vp)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = vp.get_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	for mi: MeshInstance3D in ir.find_children("*", "MeshInstance3D", true, false):
		for si in mi.mesh.get_surface_count():
			var sm := mi.mesh.surface_get_material(si)
			if sm != null and sm.resource_name.begins_with("mission_screen"):
				mi.set_surface_override_material(si, m)


# --- THE SORTIE (the lounge port, phase 4): SortieFlow's and MissionBoard's world ---

## Kurenai at her office desk, the subtitles, the banner, the briefing room's wall screen; the launch hook.
func _make_sortie() -> void:
	Game.lobby_scene = "res://scenes/chibi_lobby.tscn"  # (a sortie from here comes back here)
	WatchAlong.clear()
	Net.start_mission.connect(_launch)
	lmusic.rec_only = true  # (the jukebox heard only in the rec room; the base's quiet hum elsewhere)
	lmusic.area = _music_key(room)
	lmusic.start(self, "--sortie-test" not in " ".join(OS.get_cmdline_user_args()))
	lmusic.room_music(_music_key(room))
	_make_nav()
	PilotGen.ensure()  # (host / solo) the base's roster of generated pilots, topped up (as the old lounge does)
	PilotGen.next_picks()  # (the WING: pre-filled afresh for each sortie, but for the slots you left empty)
	var kl := kurenai_look()
	var k_yaw := INF
	for a in OS.get_cmdline_user_args():  # (--k-hair=<0..4>, --k-age=young|veteran, --k-yaw=<deg>: trying her look)
		if a.begins_with("--k-hair="):
			kl["hair_style"] = int(a.substr(9))
		elif a.begins_with("--k-age="):
			kl["age"] = a.substr(8)
		elif a.begins_with("--k-yaw="):
			k_yaw = deg_to_rad(float(a.substr(8)))
	kurenai = add_walker(kl, "CAPT. KURENAI", "kurenai", Color(0.85, 0.7, 1.0))
	kurenai.position = open_spot(at_room("office", K_DESK_IN))
	kurenai.rotation.y = deg_to_rad(45.0) + PI if k_yaw == INF else k_yaw
	kurenai.arrived.connect(func():
		if kuze == null and _briefer() == kurenai:  # (Lt. Tachibana briefing: Kurenai reaching the flag isn't the briefer's arrival; it cleared hers and the briefing never started)
			_k_podium = flow.primed and kurenai.position.distance_to(K_PODIUM) < 0.3
		kurenai.rotation.y = PI if flow.primed else deg_to_rad(45.0) + PI)  # (up front: facing the seats)
	roster = IsoRoster.new(self)
	life = IsoLife.new(self)
	staff = IsoStaff.new(self)
	muster = IsoMuster.new(self)
	games = IsoGamesHost.new(self)
	add_child(games)
	quarters = IsoQuarters.new(self)
	add_child(quarters)
	add_child(AwardsDisplay.new(self))  # (your dress uniform and its ribbons on your quarters' wall: scripts/awards_display.gd)
	for k in _bed_stencils:
		quarters.set_stencil(k, _bed_stencils[k])
	follow = IsoFollow.new(self)
	add_child(follow)
	net = IsoNet.new(self)
	add_child(net)
	romance = IsoRomance.new(self)
	add_child(romance)
	cast = IsoCast.new(self)
	_voice = AudioStreamPlayer.new()
	_voice.bus = Game.voice_bus()  # (VOICE ACTING: muted with the setting)
	add_child(_voice)
	var vs := get_viewport().get_visible_rect().size
	_sub = _label("", 18, Color(1, 1, 1))
	_sub.add_theme_color_override("font_outline_color", Color.BLACK)
	_sub.add_theme_constant_override("outline_size", 6)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.size = Vector2(minf(900.0, vs.x - 32.0), 0)
	_sub.position = Vector2((vs.x - _sub.size.x) * 0.5, vs.y - 120.0)
	_ui.add_child(_sub)
	_banner = _label("", 22, Color(1, 0.8, 0.35))
	_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	_banner.add_theme_constant_override("outline_size", 6)
	_banner.position = Vector2(16, 76)
	_ui.add_child(_banner)
	for ir in rooms:
		if String(ir.data["name"]) == "briefing_v2":
			_screen_slide(ir)
	if "--home-test" in OS.get_cmdline_user_args():  # (a check: back from a sortie with the Zero wing home: _home_test)
		Pilots.last_mission = {"returned": true, "kia": {}, "came_home": PilotGen.living().filter(func(m): return m.has("zero")).map(func(m): return String(m["id"]))}
		_home_test.call_deferred()
	if "--home-dup-test" in OS.get_cmdline_user_args():  # (a check: back from a sortie with a commendation, the WING home: _home_dup_test)
		var wing := PilotGen.assign(PilotGen.ai_slots())
		var home_ids: Array = PilotGen.ai_slots().filter(func(s): return not (wing.get(s, {}) as Dictionary).is_empty()).map(func(s): return String(wing[s]["id"]))
		print("DUP TEST the flight home: %s (the flight lead first)" % str(home_ids))
		Pilots.last_mission = {"returned": true, "kia": {}, "came_home": home_ids, "ceremony": {"id": Awards.defs().keys().filter(func(a): return String(Awards.def(a).get("kind", "")) == "commendation")[0],
			"mission": "OPERATION: TEST", "kills": 40, "lasers": 3, "fallen": [], "x": 2.0, "rank": "2ND LT.", "name": "TEST", "cs": "TEST"}}
		_home_dup_test.call_deferred()
	if Pilots.last_mission.get("returned", false) and not Pilots.last_mission.get("iso_back", false):
		if Pilots.last_mission.get("glitch") is Dictionary:  # (THE CAUSALITY GLITCH: the flight surgeon's word on the way back in)
			get_tree().create_timer(3.0).timeout.connect(func():
				_say("FLIGHT SURGEON", "You walked off the pad without a scratch, and you keep telling me you died out there. I'm writing it up as GIDS, a mild case. You're cleared to fly.", 9.0))
		Pilots.last_mission["iso_back"] = true  # (back from a sortie: up the hangar corridor, into the ready room)
		spawn_at = at_room("hangar_way", HOME_LEAD)  # (not her.position: she's made after this, from spawn_at; the old line crashed here and _arrive never ran)
		var home: Array = Pilots.last_mission.get("came_home", [])
		for i in home.size():
			homecoming[String(home[i])] = i
		if not (Pilots.last_mission.get("ceremony", {}) as Dictionary).is_empty():  # (a commendation: the captain's ceremony here)
			if Net.online() and net != null:
				net.ceremony_request.call_deferred((Pilots.last_mission["ceremony"] as Dictionary).merged({"came_home": home}))  # (everyone's in one, for all to see: IsoNet)
			else:
				add_child.call_deferred(AwardsCeremony.new(self, (Pilots.last_mission["ceremony"] as Dictionary).merged({"came_home": home})))
		# (home from a sortie, everyone's still in their hardsuit, you too, until they change at the lockers or their
		# wardrobe: the Developer 2026-11-02, "when coming back, everyone should be in hardsuits"; the wing's in IsoRoster)
		if Pilots.has_pilot() and not Pilots.is_stand_in() and swappable(Pilots.me.get("look", {})):
			var lk: Dictionary = Pilots.me["look"]
			lk["base_outfit"] = "hardsuit"
			Pilots.save_pilot()
	var esc_menu := PauseMenu.new()  # (Esc with nothing open: settings, the main menu, quit, as the old lounge's)
	esc_menu.setup(self, false)
	add_child(esc_menu)
	_arrive.call_deferred()


# --- ARRIVING (the lounge port, phase 9): as the old lounge's: the base's news, then your pilot, or the enlist ---

var enlist := PilotEnlist.new(self)  # (the creator, the callsign step, the cards before them: scripts/pilot_enlist.gd)
var tsf_term := TsfTerminal.new(self)  # (the hangar's TSF TERMINAL: scripts/tsf_terminal.gd)
var tsf: MechSprite  # (your TSF, shown beside the terminal while it's open)
var hall_wall: HallWall  # (the HALL OF HEROES' names panel: scripts/hall_wall.gd; its wall is the hall's decal)
var tsf_console = null  # (the old lounge's workbench console: none here)
var _look := {}  # (the look the enlist is making)
var _card_skip := Callable()  # (the new pilot's card up: a key skips it)
var _await_result := false  # (back early from a sortie still being flown: its result read out when it ends)
var _f2_t := 2.0
var chat_edit: LineEdit:  # (PauseMenu: no pause while typing)
	get:
		return net._chat_edit if net != null else null
var _screen: Object:  # (PauseMenu: no pause over the look editor, the room edit, a game, the new pilot's card)
	get:
		var busy := editor.visible or (quarters != null and quarters.editing) or (games != null and games.busy()) or _card_skip.is_valid()
		return self if busy else null
var ui: CanvasLayer:
	get:
		return _ui


## Into the base: the PERSONNEL news, a fallen or executed pilot's card, the prologue's new-pilot card or the enlist,
## else your own pilot (the half-done intro first). Tests that drive the base themselves (any of its --*-test flags,
## --shot, --use...) skip the enlist: they make their own pilot.
func _arrive() -> void:
	var back: Dictionary = Pilots.last_mission
	Pilots.last_mission = {}
	enlist.refined_default = true  # (the base's style: a new pilot starts on the refined model)
	LoungeCast.on_return(back)  # (FIREFLIES flown: the flight's names on the wall)
	_prologue_mission(back)
	LobbyNews.transfer_notice(self)
	LobbyNews.gen_losses(self, back)
	if romance != null:
		romance.on_return(back)  # (a partner lost ends it, with a word; one due an answer comes over)
	Pilots.roster_report.connect(func(dead: Array, recruits: Array): LobbyNews.gen_losses(self, {"gen_kia": dead, "gen_new": recruits}))
	if bool(back.get("left_early", false)):
		_left_early()
	var drive_self := Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--") and (a.contains("-test") or a.begins_with("--shot") or a == "--use" or a == "--sit")) as bool
	if not back.get("kia", {}).is_empty():
		LobbyNews.report_kia(self, back["kia"])
		enlist.show_kia(back["kia"], _await_result)
	elif not back.get("executed", {}).is_empty():
		LobbyNews.report_struck(self, back["executed"].get("entry", {}))
		enlist.show_executed(back["executed"])
	elif not Pilots.has_pilot():
		if IsoIntro.forced():
			Pilots.create("SAKURA", "BLOSSOM", Chibi.default_look())  # (the new intro's tests)
			_enter_pilot()
			_intro_start()
			return
		if drive_self:
			return
		if Pilots.account.get("new_pilot_due", false):
			enlist.new_pilot_card()
		else:
			enlist.open_creator()
	elif IsoIntro.wanted() and not (Game.automated() and not IsoIntro.forced()) and (not drive_self or IsoIntro.forced()) and (not Net.online() or IsoIntro.forced()):  # (never online: a half-finished intro waits for the next time alone, docs/MP_AUDIT.md 2)
		_enter_pilot()
		_intro_start()  # (the new intro: a new pilot's, or left half-way, on where it was saved)
	else:
		_enter_pilot()
		if Pilots.me.get("callsign_prompt", false) and not drive_self:
			enlist.open_callsign_step(true)  # (an older save: pick a callsign; one was assigned meanwhile)
		elif Pilots.story_so_far:
			enlist.story_so_far()  # (the campaign finished by a player who has a pilot already)


## The prologue's board: the next prologue mission selected (the stand-in's), or Story Mission 2 for the new pilot due. A sortie
## pilot's: never one of the campaign's, LASERJAGD instead (its cast waits about the base while it's selected).
func _prologue_mission(back: Dictionary) -> void:
	var want := ""
	if Pilots.is_stand_in():
		if board.prologue_lock(MissionBoard.load_mission(Game.mission_id)) != "" or not Pilots.PROLOGUE.has(Game.mission_id) and not Training.is_sim(Game.mission_id):
			want = Pilots.next_prologue()
			if want == "":
				want = Pilots.PROLOGUE[0]  # (all flown: CAMPAIGN's flying it again)
		elif Pilots.campaign_replay and back.get("prologue", false):
			want = Pilots.PROLOGUE[mini(Pilots.PROLOGUE.find(Game.mission_id) + 1, Pilots.PROLOGUE.size() - 1)]
	elif Pilots.split() and not Pilots.campaign and MissionBoard.mission_category(MissionBoard.load_mission(Game.mission_id)) == "story":
		want = "hunt_laser_horde"  # (the game's default sortie: Game.mission_id, MissionBoard.load_mission)
	elif not Pilots.has_pilot() and Pilots.account.get("new_pilot_due", false) and not bool(MissionBoard.load_mission("story_02").get("obsolete", false)):
		want = "story_02"  # (THE MINAMIDA LINE: off the board 2026-11-27, so nothing picked)
	if want != "" and want != Game.mission_id:
		board.pick_mission(want)
		print("PROLOGUE board: %s" % want)


## Your pilot about the base: her look, and online, the others told.
func _enter_pilot() -> void:
	if Pilots.campaign_ends() and not IsoIntro.forced() and bool(Pilots.me.get("look", {}).get("iso_uniform", false)):
		Pilots.me["look"].erase("iso_uniform")  # (the intro's dress uniform, left half-way through it: only the intro takes it off)
		Pilots.save_pilot()
	wear_pilot()
	if net != null and Net.online():
		net._hello()


## Back from a sortie still being flown (a dead client's RETURN TO LOBBY): its result read out when it ends.
func _left_early() -> void:
	_await_result = true
	Net.watch_text.connect(func(_slot: int, kind: String, text: String) -> void:
		if kind != "end" or not _await_result:
			return
		_await_result = false
		var parts := text.split("
")
		_say("BASE NETWORK", "The sortie you left is over: %s
%s" % [parts[0], parts[1] if parts.size() > 1 else ""], 10.0))


# --- PilotEnlist's and LobbyNews's world ---

## The creator's preview: her own figure in the base, framed right of the form and portrait (the old 2D sprite hidden).
func enlist_preview(lk: Dictionary) -> void:
	lk["base_outfit"] = "hardsuit"  # (what the SUIT colour shows on; she enlists in it)
	if Pilots.account.get("new_pilot_due", false) and not Pilots.campaign_ends():
		lk["iso_uniform"] = true  # (a new game: she arrives at the base in her dress uniform, the Developer 2026-11-06)
	chibi.setup(iso_look(lk))
	if is_instance_valid(enlist.creator_preview):
		enlist.creator_preview.visible = false


## The creator's backdrop (the Developer 2026-11-06): the entrance, the walking hints off; the view snaps there.
func creator_stage(on: bool) -> void:
	if on == creator_on:
		return
	creator_on = on
	intro_hold = on
	hint.visible = not on and not Game.vr_on
	if on:
		her.position = at_room("entrance", CREATOR_AT)
		_focus = Vector3.INF
		_zoom = 3.0


func _intro_start() -> void:
	if intro == null:
		intro = IsoIntro.new(self)
		add_child(intro)


func enlisted() -> void:
	creator_stage(false)
	if quarters != null:  # (who's here now, NDIV-33: FLY ANOTHER PILOT changes pilot with no new base; their own door opens, the rest by the record)
		var had := quarters._mine
		quarters.refresh()
		if quarters._mine != had:
			quarters._apply_layout()
		if Net.role == "host":
			_server_changed()  # (THE PLAYER'S ROOM handed to who I fly now, Pilots.share_room: the guests' doors say so too)
	if IsoIntro.pending():
		creator_seam = true
		_enter_pilot()
		_intro_start()
		return
	print("ISO enlisted %s \"%s\" look %s" % [Pilots.me.get("name", "?"), Pilots.me.get("callsign", ""), JSON.stringify(Pilots.me.get("look", {}))])
	_enter_pilot()
	her.position = spawn_at


func renamed() -> void:
	if net != null:
		Net.send_lounge("hello", net.hello_data())


func _server_changed() -> void:
	if net != null:
		net._server_changed()


func refresh_roster() -> void:
	pass  # (IsoRoster keeps itself up to date, once a second)


## Host / solo, once a second: FLIGHT 2's clock (LobbyNews.flight2_tick).
func _flight2(d: float) -> void:
	_f2_t -= d
	if _f2_t > 0.0:
		return
	_f2_t = 1.0
	if "--sortie-test" in " ".join(OS.get_cmdline_user_args()):
		return
	if muster.busy():
		return  # (mustering: IsoMuster launches them once they're out through the hangar)
	if muster.due():
		muster.start()
		return
	LobbyNews.flight2_tick(self, mate_ids())


## --muster-test (test saves): flight 2's turn made due at once, then the muster followed at triple speed (MUSTER lines:
## the phase and where each of them is) until they've launched; quits.
func _muster_test() -> void:
	var t := get_tree()
	Engine.time_scale = 3.0
	PilotGen.ensure(false)
	FlightTwo.organise()
	FlightTwo.set_freq("normal")
	FlightTwo.set_ask(false)
	var st := FlightTwo.state()
	st["out"] = {}
	st["f1"] = 9
	st["f1_at"] = 0.0
	st["last_back"] = 0.0
	await t.create_timer(6.0 * 3.0).timeout  # (the roster in)
	print("MUSTER TEST flight 2: %d members, %d at home" % [FlightTwo.members(2).size(), FlightTwo.crew_now(mate_ids()).size()])
	var last := ""
	for i in 120:
		await t.create_timer(1.5 * 3.0).timeout
		var where := muster.crew.map(func(c): return "%s@%s" % [String(c[0]["id"]), "-" if c[1] == null else room_of((c[1] as IsoWalker).position).data["name"] if room_of((c[1] as IsoWalker).position) != null else "?"])
		var line := "%s %s" % [muster.phase, where]
		if line != last:
			print("MUSTER TEST %s" % line)
			last = line
		if FlightTwo.is_out():
			print("MUSTER TEST launched: %s, out %s, on the roster %s" % [FlightTwo.status(), FlightTwo.out_crew(), FlightTwo.out_crew().filter(func(id): return roster.npcs.has(id))])
			for a in OS.get_cmdline_user_args():  # (--watch-shot=<png>: the MISSION WATCH on flight 2, a few minutes in)
				if a.begins_with("--watch-shot="):
					FlightTwo.skew = 260.0
					var mw := MissionWatch.new()
					_ui.add_child(mw)
					await t.create_timer(1.0 * 3.0).timeout
					get_viewport().get_texture().get_image().save_png(a.substr(13))
			break
	print("MUSTER TEST %s" % ("PASS" if FlightTwo.is_out() else "FAIL"))
	Engine.time_scale = 1.0
	t.quit()


## The MISSION BOARD's SEND THEM (BoardWingTabs): flight 2 musters first (IsoMuster), then flies.
func send_flight2() -> void:
	muster.start()


## The briefing room's wall screen: the mission's name and the line being briefed, on a small picture.
func _screen_slide(ir: IsoRoom) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(400, 128)
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.08, 0.14)
	bg.size = Vector2(vp.size)
	vp.add_child(bg)
	_slide = _label("", 15, Color(0.55, 0.85, 1.0))
	_slide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_slide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_slide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_slide.position = Vector2(12, 8)
	_slide.size = Vector2(vp.size) - Vector2(24, 16)
	vp.add_child(_slide)
	ir.add_child(vp)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = vp.get_texture()
	_slide_mat = m
	_slide_tex = vp.get_texture()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	for mi: MeshInstance3D in ir.find_children("*", "MeshInstance3D", true, false):
		for si in mi.mesh.get_surface_count():
			var sm := mi.mesh.surface_get_material(si)
			if sm != null and sm.resource_name.begins_with("mission_screen"):
				mi.set_surface_override_material(si, m)
				_slide_box = mi.global_transform * mi.get_aabb()
	board_mission_shown()


## BriefingScreen: its picture on the wall screen (null: the slide back).
func brief_wall(tex: Texture2D) -> void:
	if _slide_mat != null:
		_slide_mat.albedo_texture = tex if tex != null else _slide_tex


## BriefingScreen: she's in the briefing room to see and hear it.
func brief_seen() -> bool:
	return room != null and String(room.data["name"]) == "briefing_v2"


## The room's name as the music knows it (the briefing room has its own track).
## WATCHING THE TV SAT DOWN (2026-12-01 report "can we watch TV whilst sat down, a zoom in when TV is on like mission
## briefing"): the room's TV her seat looks at (within TV_SEAT_R and 50 degrees of the way she faces), its use index,
## or -1. Sat there, E offers the TV or getting up; with it on, the camera swings round behind her and closes in on the
## set as the briefing room's seated view does.
const TV_SEAT_R := 6.0
const TV_ZOOM := 2.6
func _tv_use() -> int:
	if seat < 0:
		return -1
	var sp: Vector3 = _seats[seat][0]
	var y := float(_seats[seat][1])
	var fwd := Vector2(sin(y), cos(y))
	for i in _uses.size():
		if String(_uses[i][1]) != "tv" or _uses[i][2] != _seats[seat][2]:
			continue
		var to := Vector2((_uses[i][0] as Vector3).x - sp.x, (_uses[i][0] as Vector3).z - sp.z)
		if to.length() < TV_SEAT_R and fwd.dot(to.normalized()) > cos(deg_to_rad(50.0)):
			return i
	return -1


func _music_key(ir: IsoRoom) -> String:
	return "briefing" if String(ir.data["name"]) == "briefing_v2" else String(ir.data["name"])


## The sliding door's hiss as the old lounge's doors (LoungeDoor's door_open / door_close), fainter the further it is
## from her and not heard at all past DOOR_SFX_R (the Developer 2026-10-31: the old lobby's sounds).
const DOOR_SFX_R := 9.0
## The base's own door sound: a space-station airlock, a motor whirr, a pneumatic hiss and a clunk (the Developer
## 2026-11-02: "better door sound, something electrical and whirring?", then "look for the space station 13 / star trek
## type door sounds"; ElevenLabs sound effects, sound-inbox/sfx_gen door_airlock_3, picked). The same on the way shut,
## pitched a touch lower (DOOR_CLOSE_PITCH). (Was a soft rumble and a padded stop: door_open_soft / door_close_soft.)
const DOOR_OPEN_SFX := preload("res://audio/base/door_airlock.ogg")
const DOOR_CLOSE_SFX := DOOR_OPEN_SFX
const DOOR_CLOSE_PITCH := 0.92
const DOOR_DB := -17.0  # (the Developer 2026-11-03, player-debug 10-33-41 #6: "door sounds too loud"; was -8)
var _door_players: Array[AudioStreamPlayer] = []
func _door_sfx(c: Vector3, opening: bool) -> void:
	var dist := Vector2(c.x - her.position.x, c.z - her.position.z).length()
	if dist > DOOR_SFX_R:
		return
	var p: AudioStreamPlayer = null
	for q in _door_players:
		if not q.playing:
			p = q
			break
	if p == null:
		if _door_players.size() >= 4:
			return
		p = AudioStreamPlayer.new()
		p.bus = Game.sfx_bus()
		add_child(p)
		_door_players.append(p)
	p.stream = DOOR_OPEN_SFX if opening else DOOR_CLOSE_SFX
	p.pitch_scale = 1.0 if opening else DOOR_CLOSE_PITCH
	p.volume_db = DOOR_DB - dist * 2.0
	p.play()


func _near(n: Node3D, c: Vector3) -> bool:
	return n != null and Vector2(n.position.x - c.x, n.position.z - c.z).length() < DOOR_OPEN


## Every frame: Kurenai's walk, the briefing's lines, the leader's countdown and readiness, the banner, the subtitles.
func _update_sortie(d: float) -> void:
	if intro == null:
		_flight2(d)
		cast.update(d)
	for w in walkers:  # (seen only in a lit room)
		var wr := _room_at(w.position)
		var show := (_veil == null or (wr != null and float(_lit.get(wr, 0.0)) > 0.05)) and not bool(w.get_meta("hidden", false)) 			and not (names_wall != null and names_wall.active and wr == names_wall.ir)  # (THE VIEW: nobody in front of the wall)
		if show and not w.visible:
			_refresh_body.call_deferred(w)
		w.visible = show
	if intro == null:
		roster.update(d)
		life.update(d)
		muster.update(d)
	# (the base's routine PA every few minutes, while nothing's primed and nobody's being briefed or flying)
	_amb_pa_t -= d
	if _amb_pa_t <= 0.0:
		_amb_pa_t = randf_range(AMB_PA_GAP.x, AMB_PA_GAP.y)
		if not flow.primed and flow.phase == "idle" and not Game.automated() and intro == null:
			_pa.ambient(_say)
	if _plotter != null:
		# (whoever the step's is: Capt. Kurenai's welcome for the newcomers comes before Col. Kuze's briefing too, and his
		# figure mouthed it in her voice, the Developer 2026-12-12)
		var who := kurenai if _plotter.speaker_id() == "kurenai" else _briefer()
		who.talk_t = 0.2 if _plotter._speaking() and brief_seen() else 0.0
	if flow.phase == "briefing" and not _brief_q.is_empty():
		_brief_t -= d
		_briefer().talk_t = 0.2 if _voice.playing else 0.0
		if _brief_t <= 0.0:
			_brief_q.pop_front()
			if _brief_q.is_empty():
				_briefing_over()
			else:
				_play_brief_line()
	_ready_t -= d
	if flow.phase == "seating" and flow.is_ready and _ready_t <= 0.0:
		_ready_t = 0.25
		flow.check_all_ready()  # (the captain may just have reached the podium)
	if flow.countdown >= 0.0:
		flow.tick(d)
	_sub_t -= d
	_sub.visible = _sub_t > 0.0
	lmusic.duck(d, panel is LoungeAmenities.TvView)  # (the TV's sound on: the music under it)
	var seated := flow_me_seated()
	var big := ""
	if flow.countdown >= 0.0:
		big = "SORTIE IN %d" % ceili(maxf(flow.countdown, 0.0))
	elif seated and flow.phase == "launch":
		big = "WAITING FOR THE WING" if flow.is_ready else "PRESS R  -  READY TO SORTIE"
	elif seated and flow.phase == "briefing":
		big = "READY - sortie launches after the briefing" if flow.pre_ready.get(Net.my_slot, false) else ("R: ready to sortie" if Net.online() else "R: ready to sortie     SPACE: next line")
	elif seated and flow.phase == "seating":
		big = (("WAITING FOR %s" % _briefer_name()) if not _k_podium else "WAITING FOR THE WING") if flow.is_ready else "PRESS R  -  READY FOR THE BRIEFING"
	elif flow.primed:
		big = "SORTIE PRIMED: %s  -  take a seat in the briefing room     (X: cancel)" % mission.get("name", "?")
	if WatchAlong.wants and flow.primed and flow.countdown < 0.0:
		big += "     (you're WATCHING this one)"
	_banner.text = VrFront.words(big)


## The briefer to the podium (primed) or back (stood down): Kurenai, or Col. Kuze for his own briefings with Kurenai
## by the flag; the wingmates to the briefing room, or back.
func _k_go(to_podium: bool, snap := false) -> void:
	_k_podium = false
	var guest := to_podium and String(mission.get("briefer", {}).get("portrait", "")) == "hq"
	if to_podium and guest and kuze == null:
		var g: Dictionary = LoungeGuest.GUESTS["hq"]
		kuze = add_walker(g["look"].duplicate(), String(g["name"]), "kuze", Color(0.75, 0.85, 0.6))
		kuze.position = Vector3(22.0, 0, 11.0)  # (in from the ready room)
		var kw := kuze
		kuze.arrived.connect(func():
			if flow.primed and kuze == kw:  # (not once he's been stood down: kuze is null then, he's only walking out)
				_k_podium = kw.position.distance_to(K_PODIUM) < 0.3
				kw.rotation.y = PI)
	if not to_podium and kuze != null:
		var kz := kuze
		kuze = null
		kz.arrived.connect(func(): drop_walker(kz))
		kz.go(nav_path(kz.position, Vector3(22.0, 0, 11.0)))
	if guest:
		_walk(kuze, K_PODIUM, snap)
	var hotaru := to_podium and not guest and cast != null and cast.briefs()  # (the prologue's: Lt. Tachibana briefs her flight)
	if hotaru:
		var tb := cast.tachibana()
		if not tb.arrived.is_connected(_tachibana_up):
			tb.arrived.connect(_tachibana_up)
		free_seat_of(tb)
		_walk(tb, K_PODIUM, snap)
	_walk(kurenai, (K_ASIDE if guest or hotaru else K_PODIUM) if to_podium else open_spot(at_room("office", K_DESK_IN)), snap)
	if to_podium:
		_seat_mates(snap)
	else:
		_clear_mates()


func _walk(w: IsoWalker, to: Vector3, snap: bool) -> void:
	if snap:
		w.path = []
		w.position = to
		w.arrived.emit()
		return
	w.go(nav_path(w.position, to))


func _briefer() -> IsoWalker:
	if kuze != null:
		return kuze
	return cast.tachibana() if cast != null and cast.briefs() and flow.primed else kurenai


func _briefer_name() -> String:
	if kuze != null:
		return "COL. KUZE"
	return "LT. TACHIBANA" if cast != null and cast.briefs() and flow.primed else "CAPTAIN KURENAI"


## Lt. Tachibana at the lectern: the briefing can start.
func _tachibana_up() -> void:
	var tb := cast.tachibana()
	if flow.primed and tb != null and tb.position.distance_to(K_PODIUM) < 0.3:
		_k_podium = true
		tb.rotation.y = PI


## Is the story's Kirishima the player here (the prologue's stand-in, or his story primed)? Then the flight's own
## Kirishima stays out of sight.
func kirishima_is_player() -> bool:
	return Pilots.is_stand_in() or (flow.primed and String(Story.persona_of(mission).get("name", "")) == "KIRISHIMA"
		and (not Net.online() or flow.leader == Net.my_slot))  # (online: only the one who primed it is him; the others see the flight's own)


## The sortie's AI wingmates (the WING's picks, or a story's own Zero wing) up from wherever they are and into the
## briefing room's back seats; Game.ai_wing follows.
func _seat_mates(snap := false) -> void:
	_clear_mates()
	if not flow.cfg_ai or (cast != null and cast.own_flight()):
		return  # (a story with its own flight: Hotaru's rookies fill the seats)
	for s in PilotGen.AI_SLOTS:
		if Net.is_human(s) or s == Net.my_slot or (flow.wing_open() and PilotGen.mate(s).is_empty()):
			continue
		var def := _mate_def(s)
		if PilotGen.is_merc(def.get("member", {})):
			continue  # (a MERC ACE: hired for the sortie, never in the base; it meets the flight at the launch)
		var mid := String(def["member"]["id"]) if def.has("member") else _zero_id(s)
		var w: IsoWalker = roster.take(mid)
		if w == null and follow != null:
			w = follow.release_walker(mid)  # (with you: she goes from where she is)
		if w == null:
			w = _from_other_hands(mid)
		if w == null:
			var mem: Dictionary = def.get("member", PilotGen.by_id(mid))
			w = add_walker(def["look"], plate(String(mem.get("rank", def.get("rank", ""))), String(def["name"])), mid)
			w.position = Vector3(22.0, 0, 16.0)  # (in from the lobby)
		w.set_meta("member", def.get("member", PilotGen.by_id(mid)))
		var si := free_seat(["briefing_v2"], true)
		if si >= 0:
			seat_walker(w, si, not snap)
		_mates[s] = w
	Game.ai_wing = _mates.keys()


## Roster pilot `id`'s walker out of the captain's ceremony, flight 2's muster or a visit to you, or null: the briefing room takes that
## one. It made a second of them before: the flight home in the ceremony in hardsuits, and again in casual clothes on its way to
## the briefing room (the Developer 2026-12-29, a picture of two CAPT. PENSIONs). --home-dup-test --dup-prime.
func _from_other_hands(id: String) -> IsoWalker:
	var w: IsoWalker = null
	var cer := get_node_or_null("AwardsCeremony") as AwardsCeremony
	if cer != null:
		w = cer.let_go(id)
	if w == null and muster != null:
		w = muster.let_go(id)
	if w == null and romance != null and romance.holds(id):
		w = romance._w  # (as IsoFollow.start takes her)
		romance._w = null
		romance._her = null
		romance._walk_t = -1.0
	return w


## A walker seen again after walking (and sitting down) out of sight: the renderer still had the body where it last saw
## it (its labels too), the head quads (placed fresh each frame) where they belong (the Developer 2026-10-31: "something nightmarish
## happened here with pilots sitting": heads in the chairs, the coated and suited bodies headless by the door they'd
## gone dark at). Its transform pushed down again, its skeletons re-posed.
func _refresh_body(w: Node3D) -> void:
	if not is_instance_valid(w):
		return
	var t := w.transform  # (moved while hidden, the move never reached its children's cached transforms: pushed again)
	w.transform = Transform3D.IDENTITY
	w.transform = t
	for sk: Skeleton3D in w.find_children("*", "Skeleton3D", true, false):
		sk.force_update_all_bone_transforms()


## The roster pilot following her about (the romance follow), or null: theirs to lead, not IsoLife's.
func follow_walker() -> IsoWalker:
	return follow.walker if follow != null else null


func _clear_mates() -> void:
	for s in _mates:
		var w: IsoWalker = _mates[s]
		free_seat_of(w)
		if (w.get_meta("member", {}) as Dictionary).is_empty():
			drop_walker(w)
		else:
			roster.give_back(w)
	_mates.clear()


## The roster ids sat (or walking) in the briefing room as wingmates (IsoRoster leaves them out).
func mate_ids() -> Dictionary:
	var out := {}
	for s in _mates:
		out[(_mates[s] as IsoWalker).id] = true
	return out


func _zero_id(slot: int) -> String:
	for zid in PilotGen.ZERO:
		if int(PilotGen.ZERO[zid]["slot"]) == slot:
			return "zero:" + zid
	return "slot%d" % slot


# --- the people: walkers, chairs, the navigation grid ---

## THE BASE IN ONE STYLE (the Developer 2026-10-29: "I'm still seeing old style chibis walking around"): a classic
## look as the refined chibi, kept to the person (body, hairstyle, hair colour, eyes, skin, age, a meme head): the pilots in
## the outfit they have on about the base (`outfit`, or the look's own base_outfit: casual or hardsuit, changed at the
## ready room's lockers or their bedroom's wardrobe); a unit's uniform or an officer (suit_base, officer: Col. Kuze, the
## CP staff) keeps its uniform on the refined body.
static func iso_look(look: Dictionary, outfit := "") -> Dictionary:
	if outfit == "":
		outfit = base_outfit(look)
	var r := _iso_look_old(look, outfit)
	if CustomPilots.of(look) != "" and Set4Pilot.on():  # (a player's own character in their place, as built: scripts/custom_pilots.gd)
		r["set4"] = CustomPilots.path_of(look)
		r.erase("cos")  # (hats and glasses are fitted to our heads)
		return r
	if "--old-pilots" not in OS.get_cmdline_user_args() and Chibi.head_of(look) in SET4_HEADS:  # (the other meme heads: the old chibi)
		r["set4"] = set4_model(look, outfit)
		if Chibi.head_of(look) == "human" and not String(r["set4"]).get_file().begins_with("kurenai") 				and String(r["set4"]).get_file() != Set4Pilot.KUZE and String(r["set4"]).get_file() != Set4Pilot.YASHIRO:  # (Dog, Frog: as built, like Kurenai and Kuze)
			r["set4_skin"] = clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)  # (Kurenai and Kuze: as built)
			if look.has("eyes"):
				r["set4_eyes"] = String(look["eyes"]) if look["eyes"] is String else (look["eyes"] as Color).to_html(false)
			if look.has("suit"):
				r["set4_suit"] = look["suit"]
			var hc := Set4Pilot.hair_tint_of(look)  # (Zero wing's own hair, a generated pilot's portrait's)
			if hc != "":
				r["set4_hair_col"] = hc
	return r


const SET4_HEADS := ["human", "doge", "frog"]  # (the looks Set4Pilot has a model for)


## THE SET 4 PILOTS (the Developer 2026-11-02: "obsolete the old pilot system and import all this into the current in
## game lobby, replace Kurenai, Kuze will just be the uniform+receding look until I do him his own model"): the Meshy
## model a look wears about the base (Set4Pilot). Kurenai in her coat; Col. Kuze the male uniform with receding hair;
## officers in service or dress uniform (and the staff with their own heads) the uniform; the named cast in the
## hardsuit, as before; everyone else the casual about the base, the hardsuit for briefings. (--old-pilots: the old chibi.)
static func set4_model(look: Dictionary, outfit := "casual") -> String:
	var own := CustomPilots.path_of(look)
	if own != "":
		return own  # (one outfit: their own)
	if Chibi.head_of(look) in Set4Pilot.PETS:  # (Dog and Frog, the Developer 2026-11-02: one flight suit for everything)
		return Set4Pilot.DIR + String(Set4Pilot.PETS[Chibi.head_of(look)])
	var row := String(look.get("head_row", ""))
	if String(look.get("gpt_hair", "")) == "kurenai" or row == "kurenai":
		return Set4Pilot.DIR + (Set4Pilot.KURENAI if ResourceLoader.exists(Set4Pilot.DIR + Set4Pilot.KURENAI) else "kurenai_coat_rigged.glb")
	if row.begins_with("kuze"):
		return Set4Pilot.DIR + Set4Pilot.KUZE
	if row == "yashiro":
		return Set4Pilot.DIR + Set4Pilot.YASHIRO
	var o := "hardsuit" if outfit == "hardsuit" else "casual"
	if bool(look.get("iso_uniform", false)) or bool(look.get("service", false)) or bool(look.get("dress", false)) or look.has("suit_base") 			or (bool(look.get("officer", false)) and row != ""):
		o = "uniform"
	elif (NAMED_LOOKS.has(row) or String(look.get("gpt_hair", "")) in NAMED_HAIR) and not look.has("base_outfit"):
		o = "hardsuit"  # (the named cast in their suits until they change)
	return Set4Pilot.path_for(NAMED_LOOKS.get(row, look), o)


## (the old chibi's look about the base, kept for --old-pilots and for what the chibi's own fields still drive)
static func _iso_look_old(look: Dictionary, outfit := "casual") -> Dictionary:
	if NAMED_LOOKS.has(String(look.get("head_row", ""))):
		var n: Dictionary = NAMED_LOOKS[String(look["head_row"])].duplicate(true)
		n.merge(Chibi.REFINED_HARDSUIT, true)
		n["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()
		return n
	if String(look.get("gpt_hair", "")) in NAMED_HAIR:  # (Kurenai: her flight suit, not the base's casual, as Tachibana's)
		var k := look.duplicate(true)
		k.erase("outfit")
		k.merge(Chibi.REFINED_HARDSUIT, true)
		k["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()
		return k
	# (a pilot's "officer": a generated veteran or a transfer-in lead, a captain: only the in-mission suit's trim. About
	# the base they're dressed as everyone, refined; the Developer 2026-11-01 "randomly old characters showing up in the
	# old body style at rank of captain". Staff, with their own head or uniform, keep theirs)
	if bool(look.get("officer", false)) and not look.has("suit_base") and String(look.get("head_row", "")) == "" 			and not bool(look.get("service", false)) and not bool(look.get("dress", false)):
		look = look.duplicate(true)
		look.erase("officer")
	if bool(look.get("refined", false)):
		var r := look.duplicate(true)
		if not r.has("top") and not r.has("suit_base") and not bool(r.get("officer", false)):
			r.erase("outfit")  # (the record's classic outfit, "hardsuit": the base's clothes instead)
			r.merge(Chibi.REFINED_HARDSUIT if outfit == "hardsuit" else Chibi.REFINED_CASUAL, false)
		r["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()
		return r
	if look.has("suit_base") or bool(look.get("officer", false)):
		var u := look.duplicate(true)
		u["refined"] = true
		return u
	var lk := {"refined": true, "body": String(look.get("body", "female")), "hair_style": int(look.get("hair_style", 0)) % 5,
		"hair": look.get("hair", "#3b2a22"), "skin": clampi(int(look.get("skin", 1)), 0, 3), "eyes": look.get("eyes", "#2a5fd0"),
		"suit": look.get("suit", "#c8322e"), "age": String(look.get("age", "young"))}
	if String(look.get("head", "human")) != "human":
		lk["head"] = look["head"]  # (a meme head stays: it shows in-mission too)
	if look.has("cos"):
		lk["cos"] = look["cos"]  # (the WARDROBE's hat, eyewear...: lobby-only, as ever)
	lk.merge(Chibi.REFINED_HARDSUIT if outfit == "hardsuit" else Chibi.REFINED_CASUAL, true)
	lk["anim_rig"] = "--procedural" not in OS.get_cmdline_user_args()
	return lk


## THE BASE OUTFIT (the Developer 2026-11-02: "they can wear their hardsuits and casual outfit around the base, they can
## swap to and from using lockers in the ready room or the wardrobes in their own bedroom"): a look's base_outfit.
static func base_outfit(look: Dictionary) -> String:
	if not look.has("base_outfit"):  # (the named cast start in their suits; everyone else in casual clothes)
		var named := NAMED_LOOKS.has(String(look.get("head_row", ""))) or String(look.get("gpt_hair", "")) in NAMED_HAIR
		return "hardsuit" if named else "casual"
	return "hardsuit" if String(look["base_outfit"]) == "hardsuit" else "casual"


## Whether a look has two outfits to change between (Dog and Frog: the one flight suit; officers: their uniform).
static func swappable(look: Dictionary) -> bool:
	if "--old-pilots" in OS.get_cmdline_user_args() or Chibi.head_of(look) != "human":
		return false
	var a := set4_model(look, "casual")
	var lk := look.duplicate()
	lk["base_outfit"] = "hardsuit"
	return a != set4_model(lk, "hardsuit")


## My pilot into the other outfit (or `to`): kept on the record, worn at once, the others told.
func change_outfit(to := "") -> void:
	if not Pilots.has_pilot() or Pilots.is_stand_in():
		_say("LOCKERS", "Your locker comes with your own pilot.", 2.5)
		return
	var lk: Dictionary = Pilots.me.get("look", {})
	if not swappable(lk):
		_say("LOCKERS", "Just the one flight suit in here.", 2.5)
		return
	if to == "":
		to = "casual" if base_outfit(lk) == "hardsuit" else "hardsuit"
	lk["base_outfit"] = to
	Pilots.me["look"] = lk
	Pilots.save_pilot()
	wear_pilot()
	renamed()  # (online: the others see it)
	_say("LOCKERS", "Changed into your %s." % ("hardsuit" if to == "hardsuit" else "casual clothes"), 2.0)


func walker_outfit(w: IsoWalker) -> String:
	return base_outfit(w.get_meta("src_look", {}))


## An AI pilot re-dressed (IsoLife's change at the lockers; their first outfit).
func set_walker_outfit(w: IsoWalker, to: String) -> void:
	var lk: Dictionary = (w.get_meta("src_look", {}) as Dictionary).duplicate()
	lk["base_outfit"] = to
	w.set_meta("src_look", lk)
	w.chibi.setup(iso_look(lk))


## A nameplate: the rank before the name, as the old lounge's roll ("2ND LT. HAYABUSA"); a story's posthumous mark
## left off (they're alive here), CAPTAIN as CAPT.
static func plate(rank: String, name_text: String) -> String:
	var r := rank.replace(" (POSTH.)", "").replace("CAPTAIN", "CAPT.").strip_edges().to_upper()
	return ("%s %s" % [r, name_text.to_upper()]).strip_edges()


func add_walker(look: Dictionary, name_text: String, wid: String, col := Color(0.85, 0.9, 1.0), outfit := "") -> IsoWalker:
	var w := IsoWalker.new()
	w.id = wid
	w.set_meta("src_look", look.duplicate())  # (what set_walker_outfit re-dresses)
	w.setup(iso_look(look, outfit), name_text, PILOT_SCALE, col)
	add_child(w)
	walkers.append(w)
	return w


func drop_walker(w: IsoWalker) -> void:
	free_seat_of(w)
	walkers.erase(w)
	w.queue_free()


## A free chair in those rooms (none sat in, nobody on their way to it, not hers): the back rows first in the briefing
## room (`back`), else the first free; -1 if none.
func free_seat(room_names: Array, back := false) -> int:
	var best := -1
	for i in _seats.size():
		if _seat_owner.has(i) or i == seat or not String((_seats[i][2] as IsoRoom).data["name"]) in room_names:
			continue
		if _by_use(_seats[i][0], 1.0):
			continue  # (the computer desk's chair and the like: left for her)
		if best < 0 or (back and (_seats[i][0] as Vector3).z > (_seats[best][0] as Vector3).z + 0.1):
			best = i
	return best


## --outfit-test=<dir> (test saves): a test pilot at the ready room's lockers, E (shots before and after: casual, then
## the hardsuit), E again; then a roster pilot sent to change there (shot). OUTFIT TEST lines; quits.
func _outfit_test(dir: String) -> void:
	var t := get_tree()
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "sorties": 3,
		"look": {"refined": true, "body": "female", "hair_style": 4, "set4_hair": "bob", "hair": "#3b2a22", "skin": 1, "eyes": "#7a4cc9"}}
	kept_look = {}
	wear_pilot()
	var li := -1
	for i in _uses.size():
		if String(_uses[i][1]) == "lockers":
			li = i
	print("OUTFIT TEST lockers use %s" % ("found" if li >= 0 else "MISSING"))
	if li < 0:
		t.quit()
		return
	her.position = open_spot((_uses[li][0] as Vector3) + Vector3(0.7, 0, 0))
	_zoom_user = 4.0
	var shot := func(n: String):
		await t.create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	await shot.call("outfit_1_before")
	print("OUTFIT TEST before: %s, prompt '%s'" % [base_outfit(Pilots.me["look"]), _lockers_label()])
	_use("lockers")
	await shot.call("outfit_2_after")
	print("OUTFIT TEST after E: %s (model %s), prompt '%s'" % [base_outfit(Pilots.me["look"]), String(look.get("set4", "")).get_file(), _lockers_label()])
	_use("lockers")
	print("OUTFIT TEST again: %s (model %s)" % [base_outfit(Pilots.me["look"]), String(look.get("set4", "")).get_file()])
	if roster != null and life != null:
		await t.create_timer(3.0).timeout
		for w: IsoWalker in roster.npcs.values():
			var was := walker_outfit(w)
			if life.force(w, "change"):
				print("OUTFIT TEST %s off to the lockers in %s" % [w._label.text, was])
				Engine.time_scale = 3.0
				var tt := 0.0
				while walker_outfit(w) == was and tt < 40.0:
					await t.create_timer(1.0 * 3.0).timeout
					tt += 1.0
				Engine.time_scale = 1.0
				print("OUTFIT TEST %s %s: %s -> %s (model %s)" % [w._label.text, "PASS" if walker_outfit(w) != was else "FAIL", was,
					walker_outfit(w), String(w.chibi.look.get("set4", "")).get_file() if w.chibi.look is Dictionary else "?"])
				her.position = open_spot(w.position + Vector3(0.8, 0, 0.8))
				await shot.call("outfit_3_ai")
				break
	t.quit()


## --life-test=<dir>: the roster pilots set going at once (at triple speed), one on each of IsoLife's activities, shots of
## the rec room and the washroom as they get on with them, LIFE lines of what everyone's doing; quits.
func _life_test(dir: String) -> void:
	var t := get_tree()
	_see_all = true
	Engine.time_scale = 3.0
	await t.create_timer(2.0 * 3.0).timeout  # (the roster in)
	var acts := ["vend", "toilet", "shower", "soak", "darts", "arcade", "smoke", "loiter", "sit", "pool"]
	var where := {"vend": "rec", "toilet": "wash", "shower": "wash", "soak": "wash", "darts": "rec", "arcade": "rec",
		"smoke": "rec", "loiter": "rec", "sit": "rec", "pool": "rec"}
	var spots := {"rec": [Vector3(35.0, 0, 23.0), 10.0], "wash": [Vector3(33.5, 0, 16.0), 8.0]}
	var wave := 0
	while not acts.is_empty() and wave < 6:
		var done := []
		for w: IsoWalker in roster.npcs.values():
			for a in acts:
				if a in done:
					continue
				if life.force(w, a):
					done.append(a)
					break
		for a in done:
			acts.erase(a)
		print("LIFE TEST wave %d: %s  (left %s)" % [wave, life.describe(), str(acts)])
		await t.create_timer(9.0 * 3.0).timeout
		print("LIFE TEST wave %d later: %s" % [wave, life.describe()])
		var rooms_shot := {}
		for a in done:
			rooms_shot[where[a]] = true
		for r in rooms_shot:
			her.position = spots[r][0]
			_zoom_user = spots[r][1]
			await t.create_timer(0.3 * 3.0).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/wave%d_%s.png" % [dir, wave, r])
		await t.create_timer(14.0 * 3.0).timeout  # (done and back: free for the next)
		wave += 1
	Engine.time_scale = 1.0
	t.quit()


## --nav-test: routes between every seat's front, Kurenai's desk, the podium and the stand spots; a leg crossing a
## blocked cell (furniture, a wall) or a route that never gets there is a FAIL. NAV TEST lines, then quits.
func _nav_test() -> void:
	var pts: Array = [open_spot(at_room("office", K_DESK_IN)), K_PODIUM, stand_spot(), stand_spot()]
	for st in _seats:
		var sp: Vector3 = st[0]
		if sp.x > -9000:
			pts.append(approach(sp, float(st[1])))
	var bad := 0
	var short := 0
	var n := 0
	for i in pts.size():
		for j in pts.size():
			if i == j or (i * 7 + j) % 3 != 0:
				continue  # (a third of the pairs: enough, and quick)
			n += 1
			var a: Vector3 = pts[i]
			var r := nav_path(a, pts[j])
			var prev := Vector2(open_spot(a).x, open_spot(a).z)  # (the start's cell: where the grid's route begins)
			var start_ok := true
			for k in r.size():
				var q := Vector2((r[k] as Vector3).x, (r[k] as Vector3).z)
				if k < r.size() - 1 and (k > 0 or start_ok) and not _clear_line(prev, q):
					bad += 1
					print("NAV TEST FAIL leg %s -> %s (%s to %s)" % [prev, q, room_of(a).data["name"] if room_of(a) else "?", room_of(pts[j]).data["name"] if room_of(pts[j]) else "?"])
					break
				prev = q
			if r.is_empty() or (r[r.size() - 1] as Vector3).distance_to(pts[j]) > 0.6:
				short += 1
				print("NAV TEST SHORT %s -> %s ends %s" % [a, pts[j], r[r.size() - 1] if not r.is_empty() else "nowhere"])
	# (stood up out of every chair: where she stands is open floor, and her first step from there crosses nothing)
	var up_bad := 0
	for si in _seats.size():
		var st: Array = _seats[si]
		var up := approach(st[0], float(st[1]))
		var r := nav_path(up, pts[(si * 5) % pts.size()])
		var k := Vector2i(((Vector2(up.x, up.z) - _nav_o) / NAV_CELL).floor())
		if _nav.is_point_solid(k) or (not r.is_empty() and not _clear_line(Vector2(up.x, up.z), Vector2((r[0] as Vector3).x, (r[0] as Vector3).z))):
			up_bad += 1
			print("NAV TEST FAIL stand-up from seat %d (%s) at %s" % [si, String((st[2] as IsoRoom).data["name"]), up])
	print("NAV TEST stood up from %d chairs: %d into or through something" % [_seats.size(), up_bad])
	print("NAV TEST %d routes: %d crossing something, %d not getting there" % [n, bad, short])
	get_tree().quit()


## --nav-show: a dot on every open cell of the navigation grid.
func _nav_show() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var q := QuadMesh.new()
	q.size = Vector2(0.09, 0.09)
	q.orientation = PlaneMesh.FACE_Y
	mm.mesh = q
	var open: Array = []
	for x in _nav.region.size.x:
		for y in _nav.region.size.y:
			if not _nav.is_point_solid(Vector2i(x, y)):
				open.append(_nav_o + (Vector2(x, y) + Vector2(0.5, 0.5)) * NAV_CELL)
	mm.instance_count = open.size()
	for i in open.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(open[i].x, 0.03, open[i].y)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.2, 1.0, 0.3)
	mi.material_override = m
	add_child(mi)


## Is p this near a use point's footprint (a chair at the computer desk)?
func _by_use(p: Vector3, reach: float) -> bool:
	for u in _uses:
		if String(u[1]) in ["crt"] and (u[3] as Rect2).grow(reach).has_point(Vector2(p.x, p.z)):
			return true
	return false


## Walker w to chair i: walked there (round the furniture) and sat down, or put straight in it.
func seat_walker(w: IsoWalker, i: int, walk: bool) -> void:
	free_seat_of(w)
	_seat_owner[i] = w
	var sp: Vector3 = _seats[i][0]
	var yaw := float(_seats[i][1])
	if not walk:
		w.sit_now(sp, yaw)
		return
	var front := approach(sp, yaw)
	w.go(nav_path(w.position if not w.seated else front, front), sp, yaw)


## Seat i looks straight at a wall of its own room (0.6 m out in front is past the wall line): a bed's head-end or
## foot-end place with the bed pushed into a corner (the Developer 2026-11-01: "beds need to be checked they dont sit
## facing a wall").
func seat_faces_wall(i: int) -> bool:
	var ir: IsoRoom = _seats[i][2]
	var yaw := float(_seats[i][1])
	var p: Vector3 = (_seats[i][0] as Vector3) + Vector3(sin(yaw), 0, cos(yaw)) * 0.6
	var sz: Array = ir.data["size"]
	return not Rect2(ir.position.x + 0.3, ir.position.z + 0.3, float(sz[0]) - 0.6, float(sz[1]) - 0.6).has_point(Vector2(p.x, p.z))


## Where to walk to before sitting in the chair at sp (yaw: its front is +Z turned yaw): in front of it, or, if that's
## a wall or furniture (a desk chair facing the wall, the Developer 2026-10-31 "through walls"), beside or behind it;
## always open floor in the chair's own room.
func approach(sp: Vector3, yaw: float) -> Vector3:
	var home := _room_at(sp)
	for o: Vector2 in [Vector2(0, 0.45), Vector2(0.5, 0.1), Vector2(-0.5, 0.1), Vector2(0, -0.6), Vector2(0.6, -0.4), Vector2(-0.6, -0.4)]:
		var p := sp + Vector3(o.x, 0, o.y).rotated(Vector3.UP, yaw)
		p.y = 0.0
		var k := Vector2i(((Vector2(p.x, p.z) - _nav_o) / NAV_CELL).floor())
		if _nav != null and _nav.is_in_boundsv(k) and not _nav.is_point_solid(k) and _room_at(p) == home:
			return p
	return open_spot(Vector3(sp.x + sin(yaw) * 0.45, 0.0, sp.z + cos(yaw) * 0.45))


## p moved onto the nearest open cell's centre (in p's room where there is one).
func open_spot(p: Vector3) -> Vector3:
	if _nav == null:
		return p
	var w := _nav_o + (Vector2(_cell(p)) + Vector2(0.5, 0.5)) * NAV_CELL
	return Vector3(w.x, 0.0, w.y)


func free_seat_of(w: IsoWalker) -> void:
	for i in _seat_owner.keys():
		if _seat_owner[i] == w:
			_seat_owner.erase(i)


## A spot to stand about in the rec room (when every chair's taken): the open floor between the sofa and the pool
## table, snapped to the walkable grid (was a fixed world box from before the hub relayout, in the lobby's corner).
func stand_spot() -> Vector3:
	return open_spot(at_room("rec", Vector3(randf_range(4.8, 6.4), 0.0, randf_range(1.8, 4.2))))


## A point in room `room_name` (its own metres, from its north-west corner) in the world: the room's place in the base
## file, so a spot follows the room when the layout changes.
func at_room(room_name: String, local: Vector3) -> Vector3:
	for ir in rooms:
		if String(ir.data["name"]) == room_name:
			return ir.position + local
	push_warning("at_room: no room %s" % room_name)
	return local


func room_of(p: Vector3) -> IsoRoom:
	return _room_at(p)


## The base's floor as a grid (NAV_CELL): a cell is open on a room's floor (clear of its walls) or in a doorway, and
## not in a piece of furniture's footprint.
func _make_nav() -> void:
	var r := Rect2()
	for ir in rooms:
		var sz: Array = ir.data["size"]
		var rr := Rect2(ir.position.x, ir.position.z, float(sz[0]), float(sz[1]))
		r = rr if r.size == Vector2.ZERO else r.merge(rr)
	_nav_o = r.position
	_nav = AStarGrid2D.new()
	_nav.region = Rect2i(0, 0, ceili(r.size.x / NAV_CELL), ceili(r.size.y / NAV_CELL))
	_nav.cell_size = Vector2(NAV_CELL, NAV_CELL)
	_nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_nav.update()
	for x in _nav.region.size.x:
		for y in _nav.region.size.y:
			var q := _nav_o + (Vector2(x, y) + Vector2(0.5, 0.5)) * NAV_CELL
			_nav.set_point_solid(Vector2i(x, y), not _nav_ok(q))


func _nav_ok(q: Vector2) -> bool:
	var floor := false
	for ir in rooms:
		var sz: Array = ir.data["size"]
		if Rect2(ir.position.x + 0.35, ir.position.z + 0.35, float(sz[0]) - 0.7, float(sz[1]) - 0.7).has_point(q):
			floor = true
			break
	if not floor:
		for ir in rooms:
			for dd in ir.doors:
				if bool(dd["locked"]):
					continue
				var c: Vector3 = ir.position + (dd["centre"] as Vector3)
				var dr := Rect2(c.x - 0.8, c.z - 0.4, 1.6, 0.8) if int(dd["yaw"]) == 90 else Rect2(c.x - 0.4, c.z - 0.8, 0.8, 1.6)
				if int(dd["yaw"]) == 90:
					dr = Rect2(c.x - 0.8, c.z - 0.4, 1.6, 0.8)
				else:
					dr = Rect2(c.x - 0.4, c.z - 0.8, 0.8, 1.6)
				if dr.has_point(q):
					floor = true
	if not floor:
		return false
	for bl in _blocks:
		if (bl[0] as Rect2).has_point(q):
			return false
	return true


func _cell(p: Vector3) -> Vector2i:
	var c := Vector2i(((Vector2(p.x, p.z) - _nav_o) / NAV_CELL).floor())
	c = c.clamp(Vector2i.ZERO, _nav.region.size - Vector2i.ONE)
	if not _nav.is_point_solid(c):
		return c
	# In a chair or by a wall: the nearest open cell by distance, in the same room as p where there is one (the first
	# found in scan order could be across a wall or a table: the Developer 2026-10-31, "move through furniture, through
	# walls").
	var home := _room_at(p)
	var q := Vector2(p.x, p.z)
	var best := c
	var best_d := INF
	var best_other := c
	var best_other_d := INF
	for rr in range(1, 9):
		for dx in range(-rr, rr + 1):
			for dy in range(-rr, rr + 1):
				if maxi(absi(dx), absi(dy)) != rr:
					continue  # (the ring's edge only: the inside was looked at already)
				var k := c + Vector2i(dx, dy)
				if not _nav.is_in_boundsv(k) or _nav.is_point_solid(k):
					continue
				var w := _nav_o + (Vector2(k) + Vector2(0.5, 0.5)) * NAV_CELL
				var dd := w.distance_squared_to(q)
				if _room_at(Vector3(w.x, 0, w.y)) == home:
					if dd < best_d:
						best_d = dd
						best = k
				elif dd < best_other_d:
					best_other_d = dd
					best_other = k
		if best_d < INF and rr >= 2:
			return best  # (a ring further out can't be nearer than this by much: done)
	return best if best_d < INF else best_other


## Clear floor all the way from a to b (world x, z)? Sampled every half cell on the grid.
func _clear_line(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / (NAV_CELL * 0.5))
	for i in range(1, n):
		var q := a.lerp(b, float(i) / n)
		var k := Vector2i(((q - _nav_o) / NAV_CELL).floor())
		if not _nav.is_in_boundsv(k) or _nav.is_point_solid(k):
			return false
	return true


## A prop's footprint on the floor (world x, z): its meshes' box.
func prop_foot(n: Node3D) -> Rect2:
	var bb := AABB()
	var first := true
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var b := mi.global_transform * mi.get_aabb()
		bb = b if first else bb.merge(b)
		first = false
	return Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z)


## Prop n moved, turned or put away (hidden): its use point, footprint and seats follow; the grid round it too.
func refit_prop(n: Node3D) -> void:
	var gone := bool(n.get_meta("stored", false))  # (put away in storage: IsoQuarters; not the front rooms' hiding)
	var fp := prop_foot(n)
	var far := Rect2(-9999, -9999, 0.01, 0.01)
	for u in _uses:
		if u.size() > 4 and u[4] == n:
			u[0] = n.global_position
			u[3] = far if gone else fp
	for b in _blocks:
		if b.size() > 2 and b[2] == n:
			b[0] = far if gone else fp.grow(BODY)
	for st in _seats:
		if st.size() > 3 and st[3] == n:
			st[0] = Vector3(-9999, 0, -9999) if gone else n.global_position + (st[4] as Vector3).rotated(Vector3.UP, n.rotation.y)
			st[1] = n.rotation.y + float(st[5])


## A piece added to a room after the start (a bedroom's bought furniture): its footprint blocks her; `use` (the
## catalogue's, the radio's "radio"): E at it, the point following the piece as refit_prop moves or stores it.
func add_prop(ir: IsoRoom, n: Node3D, use := "") -> void:
	_blocks.append([prop_foot(n).grow(BODY), ir, n])
	if use != "":
		_uses.append([n.global_position, use, ir, prop_foot(n), n])


## The navigation grid again over rect r (world x, z): a door locked or opened, furniture moved.
func nav_refresh(r: Rect2) -> void:
	if _nav == null:
		return
	var c0 := Vector2i(((r.position - _nav_o) / NAV_CELL).floor()).clamp(Vector2i.ZERO, _nav.region.size - Vector2i.ONE)
	var c1 := Vector2i(((r.end - _nav_o) / NAV_CELL).ceil()).clamp(Vector2i.ZERO, _nav.region.size - Vector2i.ONE)
	for x in range(c0.x, c1.x + 1):
		for y in range(c0.y, c1.y + 1):
			_nav.set_point_solid(Vector2i(x, y), not _nav_ok(_nav_o + (Vector2(x, y) + Vector2(0.5, 0.5)) * NAV_CELL))


## A walk from `from` to `to` round the furniture and through the doorways: world points, the corners only.
## The grid's cells are strung tight (a corner kept only where the straight line to the next kept point would cross a
## blocked cell), so they walk round furniture in a few straight legs instead of the grid's stairs. No route (a door
## shut, an island): as far as the grid gets, never a straight line through the walls to `to`.
func nav_path(from: Vector3, to: Vector3) -> Array:
	var goal := _cell(to)
	var cells := _nav.get_id_path(_cell(from), goal, true)
	var pts: Array[Vector2] = []
	for k in cells:
		pts.append(_nav_o + (Vector2(k) + Vector2(0.5, 0.5)) * NAV_CELL)
	var out: Array = []
	if pts.is_empty():
		return out
	var at := 0
	while at < pts.size() - 1:
		var nx := pts.size() - 1
		while nx > at + 1 and not _clear_line(pts[at], pts[nx]):
			nx -= 1
		out.append(Vector3(pts[nx].x, 0.0, pts[nx].y))
		at = nx
	if not out.is_empty() and not _clear_line(Vector2(from.x, from.z), Vector2((out[0] as Vector3).x, (out[0] as Vector3).z)):
		out.push_front(Vector3(pts[0].x, 0.0, pts[0].y))  # (from off the grid's line, a chair, a corner: to the start cell first)
	var end := Vector2(to.x, to.z)
	if cells[cells.size() - 1] == goal and pts[pts.size() - 1].distance_to(end) < 1.0:
		if not out.is_empty():
			out.pop_back()  # (the last cell's centre: straight on to the point itself, it's within a step)
		out.append(Vector3(to.x, 0.0, to.z))
	return out


## The conversation window (scripts/char_chat.gd), as the old lounge opens it; talk_cb(secs) lip-syncs the speaker.
## LoungeRomance's: the chat with a scene or an approach in it (`extra` into the context); `_spr` is the old lounge's.
func _open_char_chat(cid: String, greeting: String, _spr = null, talk_cb := Callable(), extra := {}) -> CharChat:
	return open_char_chat(cid, greeting, talk_cb, extra)


## Is this character pencilled in on the board's WING for the selected sortie? (Their chat prompt says so: "You are in
## its wing" once it's primed. The old lounge's _on_board_wing; the iso base had it false for everyone.)
func _on_board_wing(cid: String) -> bool:
	if mission.is_empty() or not flow.wing_open():
		return false
	for m in PilotGen.board_wing(flow.wing_slots()).values():
		if not (m as Dictionary).is_empty() and PilotGen.chat_id(m) == cid:
			return true
	return false


func open_char_chat(cid: String, greeting: String, talk_cb := Callable(), extra := {}) -> CharChat:
	if Pilots.is_stand_in():
		_say(cid.trim_prefix("gen:").to_upper(), "会話はプロローグの後で。\n%s   (Conversations open with your own pilot, after the prologue.)" % greeting, 4.5)
		return null
	_close_panel()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var c := CharChat.new()
	c.set_meta("closable", true)
	_ui.add_child(c)
	panel = c
	c.closed.connect(_close_panel)
	var ctx := {"primed": flow.primed or flow.phase != "idle", "mission": mission,
		"where": ROOM_WHERE.get(String(room.data["name"]), "the base"), "flown": LoungeCast.flown(), "on_wing": _on_board_wing(cid)}
	ctx.merge(extra, true)  # (a scripted VN scene, an approach: LoungeRomance)
	# The lockers change the walker, independently of the saved roster look.
	var who := "zero:" + cid if PilotGen.ZERO.has(cid) else cid.trim_prefix("gen:")
	for w in walkers:
		if is_instance_valid(w) and w.id in [who, "cast:" + cid, "i2_" + cid]:
			ctx["base_outfit"] = walker_outfit(w)
			break
	c.open(cid, greeting, ctx, null, talk_cb)
	return c


## E on someone: Kurenai (a tip, then her conversation), Kuze (a word in passing), a roster pilot (IsoRoster.talk).
func _talk(w: IsoWalker) -> void:
	if intro != null and intro.on_talk(w):
		w.rotation.y = atan2(w.position.x - her.position.x, w.position.z - her.position.z)
		return
	if not w.seated:  # (sat down, she stays as she sits: turned, she'd swing round off her chair, the Developer 2026-11-02)
		w.rotation.y = atan2(w.position.x - her.position.x, w.position.z - her.position.z)  # (turned to her)
	if w == kurenai:
		var line := "No mission primed yet. Check the MISSION BOARD in the ready room, pick a sortie and prime it. I'll meet you in the briefing room." \
			if not flow.primed and randf() < 0.4 else String(LoungeScript.KURENAI_TIPS[randi() % LoungeScript.KURENAI_TIPS.size()])
		if flow.primed:
			line = "Get to your machine. Good hunting." if flow.phase == "launch" else "Take a seat and press R when you're ready."
		w.say(line)
		open_char_chat("kurenai", line, func(secs: float): w.talk_t = secs)
	elif w == kuze:
		w.say("Eyes front, pilot. Take your seat.")
	elif cast != null and cast.has(w):
		cast.talk(w)
	elif staff != null and staff.has(w):
		staff.talk(w)
	else:
		roster.talk(w)


# --- SortieFlow's world (scripts/sortie_flow.gd) ---

func flow_mission() -> Dictionary:
	return mission


func flow_category(m: Dictionary) -> String:
	return MissionBoard.mission_category(m)


func flow_me_seated() -> bool:
	return seat >= 0 and String((_seats[seat][2] as IsoRoom).data["name"]) == "briefing_v2"


func flow_seated_others() -> Array:
	return net.seated_in("briefing_v2") if net != null else []


## The other humans about the base, not out on a sortie (SortieFlow: who a launch leaves behind, NDIV-1Q).
func flow_base_others() -> Array:
	return net.others.keys().filter(func(s): return not bool(net.others[s]["away"]) and Net.roster.has(s)) if net != null else []


## (A guest's briefer is the host's puppet: her walk here ends at once, wherever she is (IsoWalker.go), so _k_podium was
## read before she'd got there and never again: a sortie a guest led stayed in "seating" with everyone ready. Players
## 2026-12-14: "network players can start sorties, but the ready for sortie becomes desynced". Her place is asked now.)
func flow_captain_at_podium() -> bool:
	var b := _briefer()
	if not _k_podium and flow.primed and b != null and b.puppet and b.position.distance_to(K_PODIUM) < 0.4:
		_k_podium = true
	return _k_podium


func flow_on_phase(p: String) -> void:
	if p == "briefing":
		_begin_briefing()
	else:
		_brief_q.clear()
		_voice.stop()
		if _plotter != null:
			_plotter.close()
			_plotter = null
		board_mission_shown()


func flow_say(who: String, text: String, secs: float) -> void:
	_say(who, text, secs)


func flow_note(text: String) -> void:
	board.note = text


## Prime (or stand down): Kurenai to the podium (or back to her office), the PA.
const AMB_PA_GAP := Vector2(120.0, 240.0)  # s between the routine announcements
var _amb_pa_t := 2.0 if "--amb-pa-soon" in OS.get_cmdline_user_args() else randf_range(45.0, 90.0)  # (the first a little after arriving; --amb-pa-soon: at once, a check)
@onready var _pa := LobbyPa.new(self)  # (the base PA: the recorded calls, shared with the old lounge's lines)


func _prime(on: bool, ai: bool, snap: bool) -> void:
	if not on:
		WatchAlong.clear()  # (who picked WATCH: that sortie's only)
	if on and not Net.online():
		match flow_category(mission):  # (the simulator's on either side)
			"sortie":
				_set_side(true, snap)
			"story":
				_set_side(false, snap)
	flow.primed = on
	flow.cfg_ai = ai
	if on:
		flow.set_phase("seating")
		_k_go(true, snap)
		if not snap:
			_pa.call_out("pa_" + Game.mission_id, "All pilots: %s is primed. Report to the briefing room." % mission.get("name", "the sortie"), _say)
	else:
		flow.set_phase("idle")
		PilotGen.next_picks()
		_k_go(false, snap)
		if not snap:
			_pa.call_out("pa_scrub_hq", "All pilots. Stand down. The sortie is scrubbed. Return to your posts.", _say)


# --- MissionBoard's lobby (scripts/mission_board.gd) ---

## THE SORTIE SIDE: always online (the Developer 2026-12-11: "yes, take them out there too"), and alone once a sortie's primed
## (Game.sortie_side): the story's characters (Zero wing,
## Yashiro; Hotaru Flight go with their missions: IsoCast) are out of it, the generated pilots stay, Kurenai still briefs.
func sortie_side() -> bool:
	return Game.sortie_side or Net.online()


## Over to the sortie side (a sortie primed offline), or back to the story's base (a story primed): a fade to black and
## back over the change, or at once (`snap`).
func _set_side(sorties: bool, snap: bool) -> void:
	if Game.sortie_side == sorties:
		return
	LogBatch.out("BASE SIDE: %s" % ("sorties (offline)" if sorties else "story"))
	if snap:
		Game.sortie_side = sorties
		_side_changed()
		return
	if _side_fade != null:
		_side_fade.kill()
	if _side_black == null:
		_side_black = ColorRect.new()
		_side_black.color = Color(0, 0, 0, 0)
		_side_black.set_anchors_preset(Control.PRESET_FULL_RECT)
		_side_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_side_black.z_index = 100
		_ui.add_child(_side_black)
	_side_fade = create_tween()
	_side_fade.tween_property(_side_black, "color:a", 1.0, 0.35)
	_side_fade.tween_callback(func():  # (nobody's seen to go)
		Game.sortie_side = sorties
		_side_changed())
	_side_fade.tween_interval(0.15)
	_side_fade.tween_property(_side_black, "color:a", 0.0, 0.5)


var _side_black: ColorRect
var _side_fade: Tween


func _side_changed() -> void:
	if follow != null and sortie_side() and not PilotGen.flies(follow.member):
		follow.send_home("side")  # (walking with you: she's not on this side; a Zero wing pilot recruited into the wing is)
	staff.set_side(sortie_side())
	roster._sync()


func _sortie_compile() -> void:
	if not _is_modular():
		return
	mission = SortieGen.load_mission(Game.mission_id)
	Game.sortie_revealed = []
	Game.sortie_revealed_key = ""
	board_mission_shown()


func _is_modular() -> bool:
	return SortieGen.is_template(MissionBoard.load_mission(Game.mission_id))


func _reseat_mates() -> void:
	if flow.primed:
		_seat_mates()  # (the WING changed while primed: the briefing room's wingmates follow)


func _mate_def(s: int) -> Dictionary:
	var g := PilotGen.mate(s)
	return g if not g.is_empty() else WINGMATES[s]


## The PEEPMASTER vends item i (LobbyPanels.open_peep): its clunk and its line.
func _vend(i: int) -> void:
	var it: Array = LoungeScript.VEND[i]
	var sfx := AudioStreamPlayer.new()
	sfx.bus = Game.sfx_bus()
	add_child(sfx)
	if ResourceLoader.exists("res://audio/lounge/vend.mp3"):
		sfx.stream = load("res://audio/lounge/vend.mp3")
		sfx.play()
	sfx.finished.connect(sfx.queue_free)
	_say("PEEPMASTER", "*whirr* ... *CLUNK*  %s. %s" % [it[0], it[3]], 3.0)
	Net.send_lounge("vend", {"item": i})


## THE INVENTORY's use of an item (InventoryPanel; Inventory): the pack puts one between her lips, the lighter lights
## it, a drink or a snack is had a while (held like the cigarette: sips, bites, ChibiSmoke's food); "" stubs out / puts
## away the one going. Returns what to tell her.
func use_item(n: String) -> String:
	var rig = Set4Pilot.holder(chibi)
	if rig == null:
		return "(Needs the animated pilot: not with --procedural.)"
	if n == "":
		if rig.smoke != null:
			var was_food: bool = rig.smoke.food
			rig.set_smoke("")
			Net.send_lounge("smoke", {"st": ""})
			return "Put it away." if was_food else "Stubbed out."
		return ""
	var it: Array = Inventory.info(n)
	if it.is_empty() or Inventory.count(n) <= 0:
		return ""
	match it[1]:
		"smokes":
			if rig.smoke != null:
				return "One's already going." if rig.smoke.stage != "mouth" else "There's one in your mouth already. Light it."
			Inventory.take(n)
			rig.set_smoke("cig", "mouth")
			_last_held = "cig"
			if not rig.smoke_finished.is_connected(_smoked):
				rig.smoke_finished.connect(_smoked)
			Net.send_lounge("smoke", {"st": "mouth"})
			return "One between the lips. Now the lighter."
		"lighter":
			if rig.smoke == null:
				return "*flick*  Nothing to light."
			if not rig.smoke.light():
				return "*flick*  It's already lit."
			Net.send_lounge("smoke", {"st": "light"})
			return "*flick*  ...lit."
		_:  # (a can or a packet: in her hand, sipped / nibbled a while)
			if rig.smoke != null:
				return "Finish the one you've got first." if rig.smoke.food else "Not with a cigarette going."
			Inventory.take(n)
			rig.set_smoke(it[1], "lit", Color.html(it[2]), n)
			_last_held = it[1]
			if not rig.smoke_finished.is_connected(_smoked):
				rig.smoke_finished.connect(_smoked)
			Net.send_lounge("smoke", {"st": "eat", "k": it[1], "col": it[2], "item": n})
			return ("Cracked open the %s. %s" if it[1] == "can" else "Opened the %s. %s") % [n, it[3]]


var _last_held := ""  # (what the one that ran out was: its line)


## The cigarette, can or packet in hand ("" none): for the panel's STUB OUT / PUT AWAY.
func smoking() -> String:
	var rig = Set4Pilot.holder(chibi)
	return rig.smoke.kind if rig != null and rig.smoke != null else ""


func _smoked() -> void:
	var line: String = {"can": "*crushes the empty can*", "packet": "*crumples the empty packet*"}.get(_last_held, "*flicks the butt into the bin*")
	_say(Pilots.me.get("callsign", "YOU") if Pilots.has_pilot() else "YOU", line, 2.5)
	Net.send_lounge("smoke", {"st": ""})


## --vend-test (a test): the PEEPMASTER close up (C, 1, VEND; the flap), the lighter too, then the INVENTORY: the pack,
## the lighter; a shot at each step into dir.
func _vend_test(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var shot := func(n: String) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	var wait := func(s: float) -> void:
		await get_tree().create_timer(s).timeout
	await wait.call(2.5)
	await shot.call("0_room")
	_use("peep")
	var pv := panel as PeepVend
	await wait.call(0.3)
	await shot.call("1_menu")
	for k in ["C", "1"]:
		pv._click(k)
		await wait.call(0.2)
	pv._hover = "VEND"
	await shot.call("2_code")
	pv._click("VEND")
	await wait.call(0.45)
	await shot.call("3_dropping")
	await wait.call(0.6)
	await shot.call("4_flap")
	pv._click("flap")
	for k in ["C", "3", "VEND"]:
		pv._click(k)
	await wait.call(1.2)
	pv._click("flap")
	pv._click("B")
	pv._click("2")
	pv._click("VEND")
	await wait.call(1.2)
	pv._click("flap")
	await wait.call(0.2)
	await shot.call("5_taken")
	_close_panel()
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_I
	ev.pressed = true
	Input.parse_input_event(ev)
	await wait.call(0.4)
	await shot.call("6_inventory")
	var ip := panel as InventoryPanel
	print("VEND TEST smokes ", Inventory.count("PEEP SMOKES"), " -> ", use_item("PEEP SMOKES"))
	ip.refresh()
	await wait.call(0.6)
	await shot.call("7_in_mouth")
	print("VEND TEST lighter -> ", use_item("CROAK LIGHTER"))
	await wait.call(1.25)
	await shot.call("8_lighting")
	_close_panel()
	await wait.call(1.6)
	await shot.call("9_lit")
	await wait.call(2.0)
	await shot.call("10_smoking")
	use_item("")
	for n in ["PEEP-COLA", "RIBBIT RINGS"]:  # (a drink, then a snack: the hand at the hip, at the mouth)
		Inventory.add(n)
		print("VEND TEST %s -> %s" % [n, use_item(n)])
		await wait.call(0.3)
		await shot.call("11_%s_hold" % n.to_lower().replace(" ", "_"))
		await wait.call(1.2)
		await shot.call("12_%s_mouth" % n.to_lower().replace(" ", "_"))
		use_item("")
	get_tree().quit()


# (BoardWingTabs's lobby: RECRUITMENT and FLIGHT 2 on the board, as in the old lounge)
var primed: bool:
	get:
		return flow.primed
var roster_npcs = null  # (IsoRoster keeps itself up to date)


func _wing_face(m: Dictionary) -> Texture2D:
	return board.wing_face(m)


func _is_leader() -> bool:
	return flow.is_leader()


func _open_board() -> void:
	board.open()


func seated_ids() -> Dictionary:
	return mate_ids()


func _flight2_notice(ev: Dictionary) -> void:
	LobbyNews.flight2_notice(self, ev)
	if is_instance_valid(panel) and panel.has_meta("board"):
		board.open()


# --- THE REC ROOM'S DARTS AND ARCADE, THE STEAM (the Developer 2026-10-31: "finish the lobby ... same level as the old
# lobby": LoungeFixtures.throw_darts / play_arcade, ShowerFx / TubSteam) ---

var _steam: Array = []  # [prop, IsoSteam]: a shower or the tub, steaming while someone's in it
var _darts: Array[Node3D] = []
var _arcade_hi := 0
var _steam_t := 0.0


## Every half second: each steamer on while she's showering in it or anyone sits in it.
func _update_steam(d: float) -> void:
	_steam_t -= d
	if _steam_t > 0.0:
		return
	_steam_t = 0.5
	for ps in _steam:
		var n: Node3D = ps[0]
		var on := (hidden and _shower_at != null and _shower_at == n) or (life != null and life.steaming(n))
		for i in _seats.size():
			if _seats[i][3] == n and (i == seat or _seat_owner.has(i)):
				on = true
		(ps[1] as IsoSteam).emitting = on and n.is_visible_in_tree()


func _throw_darts(u: Array) -> void:
	if _busy or u.is_empty():
		return
	_busy = true
	var e: Dictionary = u[5] if u.size() > 5 else {}
	var aim_l: Array = e.get("aim", [0, 1.55, 0])
	var ir: IsoRoom = u[2]
	var board := ir.position + Vector3(float(aim_l[0]), float(aim_l[1]), float(aim_l[2]))
	her.position = Vector3((u[0] as Vector3).x, 0, (u[0] as Vector3).z)
	her.rotation.y = atan2(her.position.x - board.x, her.position.z - board.z)
	for dt in _darts:
		dt.queue_free()
	_darts.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var total := 0
	var shots := []
	const R := 0.21  # m: the board's double ring
	for k in 3:
		await get_tree().create_timer(0.15 if k == 0 else 0.55).timeout
		chibi.using = true
		_sfx(LoungeFixtures.DARTS_SFX)
		var r := absf(rng.randfn(0.0, 0.55))  # (mostly near the middle, sometimes the wall)
		var a := rng.randf() * TAU
		var dart := _dart()
		dart.position = board + Vector3(cos(a) * r * R, sin(a) * r * R, 0.0)
		add_child(dart)
		_darts.append(dart)
		var pts := 0
		if r < 0.06:
			pts = 50
		elif r < 0.13:
			pts = 25
		elif r <= 1.0:
			var seg: int = [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5][int(fposmod(a + PI * 0.5 + PI / 20.0, TAU) / (TAU / 20.0)) % 20]
			pts = seg * (3 if absf(r - 0.6) < 0.05 else (2 if r > 0.93 else 1))
		shots.append(pts)
		total += pts
		await get_tree().create_timer(0.1).timeout
		chibi.using = false
	var line := "%s. %d!" % [" - ".join(shots.map(func(x): return str(x) if x > 0 else "wall")), total]
	if total >= 100:
		line += " Ton up!"
	elif total < 20:
		line += " ...Don't tell anyone."
	say_me(line)
	_busy = false
	get_tree().create_timer(6.0).timeout.connect(func():
		for dt in _darts:
			if is_instance_valid(dt):
				dt.queue_free()
		_darts.clear())


## A dart in the board: a steel barrel out of the cork, a red flight towards the room.
func _dart() -> Node3D:
	var root := Node3D.new()
	var barrel := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.012, 0.012, 0.09)
	barrel.mesh = bm
	barrel.position = Vector3(0, 0, 0.045)
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.3, 0.32, 0.35)
	barrel.material_override = dm
	root.add_child(barrel)
	var flight := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.045, 0.045, 0.004)
	flight.mesh = fm
	flight.position = Vector3(0, 0, 0.09)
	flight.rotation.z = PI * 0.25
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.15, 0.12)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flight.material_override = m
	root.add_child(flight)
	return root


func _play_arcade(at: Vector3) -> void:
	if _busy:
		return
	_busy = true
	her.rotation.y = atan2(her.position.x - at.x, her.position.z - at.z)
	chibi.using = true
	_sfx(LoungeFixtures.ARCADE_SFX)
	await get_tree().create_timer(5.2).timeout
	chibi.using = false
	var score := randi_range(8, 140) * 250
	var line := "STAR GUARDIAN: %06d." % score
	if score > _arcade_hi:
		_arcade_hi = score
		line += " NEW HIGH SCORE!"
	else:
		line += " Hi-score %06d." % _arcade_hi
	say_me(line)
	_busy = false


# --- THE WASHROOM (the lounge port, phase 9: the old lounge's LoungeAmenities.shower / stall, _wash) ---

var _shower_at: Node3D  # (the shower she's in: its steam)
var hidden := false  # (in a shower or a stall: out of sight; online, the others see her go too: IsoNet's state)
var _busy := false


func _washroom(kind: String, at: Vector3) -> void:
	if _busy:
		return
	_busy = true
	var back := her.position
	if kind == "wash":
		her.rotation.y = atan2(her.position.x - at.x, her.position.z - at.z)  # (facing the basin)
		chibi.washing = true
		_sfx("res://audio/lounge/tap.mp3")
		await get_tree().create_timer(2.2).timeout
		chibi.washing = false
		_busy = false
		var p := _panel("MIRROR", true)
		var box: VBoxContainer = p.get_meta("box")
		var face := TextureRect.new()
		face.texture = PilotPortrait.texture(Pilots.me.get("look", look))
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.custom_minimum_size = Vector2(260, 260)
		face.flip_h = true  # it's a mirror
		box.add_child(face)
		box.add_child(_label(LoungeScript.MIRROR_LINES[randi() % LoungeScript.MIRROR_LINES.size()], 16, Color(0.9, 0.95, 1.0)))
		box.add_child(_button("CLOSE", _close_panel))
		return
	her.position = Vector3(at.x, 0.0, at.z)
	_shower_at = _uses[_use_now][4] if _use_now >= 0 and kind == "shower" else null
	hidden = true
	her.visible = false
	if kind == "shower":
		_sfx("res://audio/lounge/tap.mp3")
		_say("", ["Hot water's working today. Small mercies.", "Two minutes. Base regulations. ...Make it three.", "Washing off the cockpit sweat."][randi() % 3], 3.0)
		var water := AudioStreamPlayer.new()  # (the water running all the while, as the old lounge's shower stall)
		water.bus = Game.sfx_bus()
		var st: AudioStream = load(LoungeFixtures.SHOWER_SFX)
		if st is AudioStreamMP3:
			st = st.duplicate()
			(st as AudioStreamMP3).loop = true
		water.stream = st
		water.volume_db = -8.0
		add_child(water)
		water.play()
		await get_tree().create_timer(LoungeAmenities.SHOWER_SECS).timeout
		water.queue_free()
		_sfx("res://audio/lounge/tap.mp3")
	else:
		await get_tree().create_timer(LoungeAmenities.STALL_SECS).timeout
		_sfx("res://audio/lounge/flush.mp3")
		await get_tree().create_timer(1.6).timeout
	if not is_inside_tree():
		return
	her.position = back
	her.visible = true
	hidden = false
	_refresh_body.call_deferred(her)  # (moved while hidden: as a walker seen again)
	_busy = false


func _sfx(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var s := AudioStreamPlayer.new()
	s.bus = Game.sfx_bus()
	s.stream = load(path)
	add_child(s)
	s.play()
	s.finished.connect(s.queue_free)


## RECRUITMENT (and the board's other wing tabs): the MISSION BOARD opened on that tab.
func open_recruitment(tab := "recruit") -> void:
	board.tab = tab
	board.open()


func _cancel_sortie() -> bool:
	var ok: bool = flow.cancel()
	if ok:
		brief_wall(null)  # (the briefing's map left on the wall: the slide back)
	return ok


func board_mission_shown() -> void:
	if _slide != null:
		_slide.text = "%s\n%s" % [board.slide_name() if board != null else String(mission.get("name", "")), "PRIMED" if flow.primed else "STANDBY"]


## The briefing: a mission with a "briefing" runs the tactical plotter (BriefingScreen, shared with the old lounge) on the
## wall screen, the newcomers' welcome first; its end or a skip (ESC) ends ours. Otherwise the mission's lines in
## Kurenai's voice (data/briefing_lines.json, audio/briefing/<id>.wav), each on the wall screen and in the subtitles;
## SPACE skips a line offline.
func _begin_briefing() -> void:
	if mission.has("sortie_facts"):
		Game.sortie_revealed = []
		Game.sortie_revealed_key = SortieGen.reveal_key(Game.mission_id)
		for f in mission["sortie_facts"]:
			if String(f.get("when", "")) == "brief":
				Game.sortie_revealed.append(String(f["en"]))
	_welcome_ids = []
	var pre := PilotGen.welcome_pre(mission, _welcome_ids)
	if BriefingScreen.has_briefing(mission):
		if _plotter != null:
			_plotter.close()
		_brief_q.clear()
		_plotter = BriefingScreen.open(self, mission, self, pre)
		_plotter.finished.connect(func(_skipped: bool):
			_plotter = null
			_briefing_over())
		return
	var by_id := {}
	for l in Mods.read_json("res://data/briefing_lines.json")["lines"]:
		by_id[String(l["id"])] = l
	var who := String(mission.get("briefer", {}).get("name", "CAPT. KURENAI"))
	_brief_q.clear()
	for st in mission.get("briefing", []):
		if st.has("line") and by_id.has(String(st["line"])):
			var l: Dictionary = by_id[String(st["line"])]
			_brief_q.append([who, "%s\n%s" % [l.get("ja", ""), l.get("en", "")], String(l["id"])])
		elif st.has("en"):
			_brief_q.append([who, "%s\n%s" % [st.get("ja", ""), st["en"]], ""])
	if _brief_q.is_empty():
		for sl in mission.get("slides", []):
			for id in sl.get("lines", []):
				if by_id.has(String(id)):
					var l: Dictionary = by_id[String(id)]
					_brief_q.append([who, "%s\n%s" % [l.get("ja", ""), l.get("en", "")], String(id)])
	if _brief_q.is_empty():
		_brief_q.append([who, "Nothing more to add. Get to your machines.", ""])
	_play_brief_line()


func _briefing_over() -> void:
	PilotGen.welcome_done(_welcome_ids)
	_welcome_ids = []
	flow.briefing_done = true
	flow.set_phase("launch")


func _play_brief_line() -> void:
	var it: Array = _brief_q[0]
	var en := String(it[1]).get_slice("\n", 1)
	_brief_t = 2.5 + en.length() * 0.055
	var path := "res://audio/briefing/%s.wav" % String(it[2])
	_voice.stop()
	if String(it[2]) != "" and ResourceLoader.exists(path):
		_voice.stream = load(path)
		_voice.play()
		_brief_t = (_voice.stream as AudioStream).get_length() + 0.6
	_say(String(it[0]), String(it[1]), _brief_t)
	if _slide != null:
		_slide.text = "%s\n\n%s" % [mission.get("name", ""), en]


## The launch (Net.start_mission): the WING picked on the board flies the AI slots; then the mission.
func _launch() -> void:
	if flow.cfg_ai and flow.wing_open():
		var ai: Array = PilotGen.AI_SLOTS.filter(func(s): return not Net.is_human(s) and s != Net.my_slot)
		var who := PilotGen.assign(ai)
		PilotGen.fix_picks(ai)
		Game.ai_wing = who.keys()
	elif flow.cfg_ai:
		Game.ai_wing = WINGMATES.keys()
	else:
		Game.ai_wing = []
	print("ISO LAUNCH %s, wing %s" % [Game.mission_id, str(Game.ai_wing)])
	if "--sortie-test" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	LoadingScreen.go(get_tree(), "res://main.tscn", LoadingScreen.mission_title(Game.mission_id))


# --- the panels and subtitles (as the old lounge's) ---

## The BUG NOTE's ISO BASE section (scripts/bug_note.gd): where she is, the sortie, who else is about.
func bug_state() -> Dictionary:
	var d := {"room": String(room.data["name"]) if room != null else "?", "at": "%.1f, %.1f" % [her.position.x, her.position.z], "seat": seat,
		"panel": panel.get_class() if is_instance_valid(panel) else ""}
	if kurenai != null:
		d.merge({"phase": flow.phase, "primed": flow.primed, "leader": flow.leader, "ready": flow.is_ready, "mission": Game.mission_id,
			"quarters": quarters._mine, "follow": follow.cid})
	if net != null and Net.online():
		var o := {}
		for s in net.others:
			var e: Dictionary = net.others[s]
			o[s] = "%s at %.1f, %.1f seat %d%s" % [e["data"].get("name", "?"), e["tx"], e["tz"], e["seat"], " (away)" if e["away"] else ""]
		d["others"] = o
		d["role"] = Net.role
		d["slot"] = Net.my_slot
	return d


## Online: the refined chibi in my saved pilot's colours (hair, its colour, eyes, skin), so the others can tell us
## apart; her clothes stay the base's. (The full pilot, the wardrobe's look, comes with the switch-over: phase 9.)
func wear_pilot() -> void:
	if not Pilots.has_pilot() or not kept_look.is_empty():
		return
	var src: Dictionary = Pilots.me.get("look", {})
	look = iso_look(IsoCast.in_suit(src) if Pilots.is_stand_in() else src)  # (the prologue's Kirishima: in his hardsuit, as his flight)
	chibi.setup(look.duplicate())


## What she typed (IsoNet's chat), in a bubble over her head a while.
func say_me(text: String) -> void:
	if _my_bubble == null:
		_my_bubble = Label3D.new()
		_my_bubble.font = Game.font
		_my_bubble.font_size = 30
		_my_bubble.outline_size = 10
		_my_bubble.outline_modulate = Color(0.02, 0.03, 0.05)
		_my_bubble.pixel_size = 0.0028
		_my_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_my_bubble.no_depth_test = true
		_my_bubble.render_priority = 105
		_my_bubble.width = 900.0
		_my_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_my_bubble.position = Vector3(0, 1.42, 0)
		her.add_child(_my_bubble)
	_my_bubble.position.y = 1.12 if seat >= 0 else 1.42
	_my_bubble.text = text
	_my_bubble.visible = true
	_my_bubble_t = 2.5 + text.length() * 0.045


func _say(who: String, text: String, secs: float, _face: Texture2D = null) -> void:
	if _sub == null:
		return
	_sub.text = "%s:  %s" % [who, Game.subtitle(text)]
	_sub_t = secs


func _panel(title: String, closable: bool) -> Control:
	_close_panel()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.05, 0.08, 0.9)
	sb.border_color = Color(0.45, 0.85, 1.0)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(18)
	p.add_theme_stylebox_override("panel", sb)
	p.position = Vector2(60, 40)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	p.add_child(box)
	box.add_child(_label(title, 26, Color(0.45, 0.85, 1.0)))
	p.set_meta("box", box)
	if closable:
		p.set_meta("closable", true)
	_ui.add_child(p)
	panel = p
	p.resized.connect(_fit_panel)
	if not get_viewport().size_changed.is_connected(_fit_panel):
		get_viewport().size_changed.connect(_fit_panel)
	return p


## A panel bigger than the window is drawn smaller, whole: on a laptop's 1366 x 768 the MISSION BOARD's PRIME MISSION was
## under the screen's edge (2026-12-12).
func _fit_panel() -> void:
	var p := panel as Control
	if p == null or not p.has_meta("box"):
		return
	if not p.has_meta("at"):
		p.set_meta("at", p.position)  # (where it was put: it goes back there in a bigger window)
	var vs := get_viewport().get_visible_rect().size
	var k := minf(1.0, minf((vs.x - 24.0) / maxf(p.size.x, 1.0), (vs.y - 24.0) / maxf(p.size.y, 1.0)))
	UiFrame.sharp(p, k)
	p.position = (p.get_meta("at") as Vector2).min(vs - p.size * k - Vector2(12, 12)).max(Vector2(12, 12))


func _close_panel() -> void:
	if panel != null and not panel is TsfNet:
		panel.queue_free()
	panel = null


func _label(t: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", Game.font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _button(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", Game.font)
	b.add_theme_font_size_override("font_size", 16)
	b.pressed.connect(cb)
	return b


func _small_button(t: String, cb: Callable) -> Button:
	var b := _button(t, cb)
	b.add_theme_font_size_override("font_size", 12)
	return b


## --board-reveal-test=<dir> (test saves): a flown LINE CULL's reveals kept, then the board's BRIEFED line on LINE CULL, on
## another template mission and on LINE CULL's 20-minute operation: only the first may show them. BOARD REVEAL lines + shots.
func _board_reveal_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	var brief := func() -> String:
		for l in t.root.find_children("*", "Label", true, false):
			var tx := (l as Label).text
			if tx.begins_with("BRIEFED:") or tx.begins_with("VARIABLE:"):
				return tx
		return "(none)"
	await t.create_timer(1.0).timeout
	board.view("line_cull")
	Game.sortie_revealed = ["FIRST REVEAL", "SECOND REVEAL"]
	Game.sortie_revealed_key = SortieGen.reveal_key("line_cull")
	board.view("line_cull")
	await t.create_timer(0.5).timeout
	print("BOARD REVEAL line_cull: ", brief.call())
	await shot.call("reveal_1_line_cull")
	board.view("hunt_laser_horde")
	await t.create_timer(0.5).timeout
	print("BOARD REVEAL hunt_laser_horde: ", brief.call())
	await shot.call("reveal_2_other")
	board.view("line_cull")
	board.custom_pick("res://data/operations/line_cull_twenty.json")
	await t.create_timer(0.5).timeout
	print("BOARD REVEAL line_cull + 20 MIN: ", brief.call())
	var off := t.root.find_child("orders_off_record", true, false)
	print("BOARD OFF THE RECORD line_cull + 20 MIN: ", (off as Label).text if off is Label else "(none)")
	await shot.call("reveal_3_operation")
	for mt in Mods.mission_tabs:  # (a mod's own tab: --mods=example_big_beta)
		board.set_tab("mod:" + String(mt["id"]))
		await t.create_timer(0.5).timeout
		var rows := t.root.find_child("custom_list", true, false)
		print("BOARD MOD TAB %s: picked %s, %d on the list" % [mt["tab"], MissionBoard.custom.get_file(), rows.find_children("custom_*", "Button", true, false).size() if rows else -1])
		await shot.call("reveal_4_mod_tab")
		board.tab_cycle(1)
		print("BOARD MOD TAB then E: tab %s, shelf '%s'" % [board.tab, MissionBoard.shelf])
		board.tab_cycle(-1)
		print("BOARD MOD TAB then Q: tab %s, shelf '%s'" % [board.tab, MissionBoard.shelf])
		board.set_tab("custom")
		await t.create_timer(0.5).timeout  # (the board before it is gone)
		print("BOARD MOD TAB then CUSTOM MISSIONS: shelf '%s', %d on the list" % [MissionBoard.shelf, t.root.find_child("custom_list", true, false).find_children("custom_*", "Button", true, false).size()])
	t.quit()


## --sortie-test[=<shots dir>]: the loop driven quickly, a shot at each stage: the board in the ready room, primed,
## Kurenai on her way, sat in the briefing room, the briefing (lines skipped; the tactical plotter's first steps shot),
## ready, the countdown, the launch (quits). --sortie-mission=<id> primes that mission instead of hunt_laser.
func _sortie_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		if dir != "":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	her.position = Vector3(19.8, 0, 9.3)
	await t.create_timer(1.0).timeout
	var mid := "hunt_laser"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sortie-mission="):  # (a mission with a tactical briefing: story_01)
			mid = a.substr(17)
	board.view(mid)
	await t.create_timer(0.5).timeout
	await shot.call("sortie_1_board")
	board.host_prime(true)
	_close_panel()
	print("SORTIE TEST primed=%s phase=%s leader=%d mission=%s" % [flow.primed, flow.phase, flow.leader, mission.get("name", "?")])
	if "--sortie-stay" in OS.get_cmdline_user_args():  # (waiting in the briefing room while the wing walks in unseen)
		# (--sortie-stay-out: in the ready room while they sit down in the dark briefing room, then in: the Developer's
		# 2026-10-31 heads in the chairs, bodies by the door)
		her.position = Vector3(22.0, 0, 11.5) if "--sortie-stay-out" in OS.get_cmdline_user_args() else Vector3(20.5, 0, 6.5)
		await t.create_timer(25.0).timeout
		her.position = Vector3(20.5, 0, 6.5)
		await t.create_timer(1.5).timeout
		await shot.call("sortie_stay")
		print("SORTIE TEST stay: mates %s" % str(_mates.values().map(func(w): return [w.position, w.seated, w.chibi.global_position])))
		get_tree().quit()
		return
	await t.create_timer(9.0).timeout
	await t.create_timer(4.0).timeout
	her.position = kurenai.position + Vector3(1.2, 0, 0.6)  # (beside her, wherever she's got to)
	await t.create_timer(0.6).timeout
	print("SORTIE TEST Kurenai walking at %s (path %d points left), mates %s" % [kurenai.position, kurenai.path.size(), str(_mates.keys())])
	await shot.call("sortie_2_kurenai_walking")
	_walk(_briefer(), K_PODIUM, true)
	her.position = Vector3(23.45, 0, 4.6)
	_sit_toggle()
	await t.create_timer(1.0).timeout
	flow.set_ready(true)
	await t.create_timer(1.5).timeout
	print("SORTIE TEST seated=%s podium=%s phase=%s" % [flow_me_seated(), _k_podium, flow.phase])
	await shot.call("sortie_3_briefing")
	var n := 0
	while flow.phase == "briefing":
		await t.create_timer(0.6).timeout
		_brief_t = 0.0
		if _plotter != null:
			if n < 3:
				await t.create_timer(2.5).timeout  # (the plotter boots, then the step draws in)
				await shot.call("sortie_3_plot_%d" % n)
				if n == 2:  # (the view held still on the plotter: its zoom over 2 s, the Developer 2026-11-02 #1)
					var zs: Array = []
					for f in 120:
						await t.process_frame
						zs.append(cam.size)
					print("SORTIE TEST plotter zoom over 2 s: min %.4f max %.4f" % [zs.min(), zs.max()])
			n += 1
			_plotter.next()
	print("SORTIE TEST after the briefing: phase=%s" % flow.phase)
	flow.set_ready(true)
	await t.create_timer(1.0).timeout
	print("SORTIE TEST countdown=%.1f" % flow.countdown)
	await shot.call("sortie_4_countdown")


## --cast-iso-test=<dir> (test saves): FIREFLIES selected, first time: Hotaru Flight about the ready room and the rec room
## (shot); primed: the rookies in the briefing room, Tachibana up at the lectern, Kurenai aside (shot), the briefing
## starts with her; then flown: their names on the wall, the memorial by the bench. CAST ISO lines.
## --hall-test=<dir> (test saves): THE HALL OF HEROES room's wall of names with 51 fallen (three walls, the canon dead
## first, long names): walked in (the wall from the iso view), E at the bench (THE VIEW), a plate brought up, put back,
## the wall turned. Shots hall_1_room, hall_2_view, hall_3_up, hall_4_wall2; HALL TEST lines.
func _hall_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	var ok := func(what: String, good: bool): print("HALL TEST %s: %s" % ["ok" if good else "FAIL", what])
	Pilots.create("TESTER", "TEST", Chibi.default_look())
	Pilots.server["hall"] = HallWall.fake_hall(43)  # (+ the canon 8: three walls, one plate on the last, as a player had it 2026-12-13)
	for k in (Pilots.server["hall"] as Array).size():  # (faces for the plates brought up)
		var lk := Chibi.default_look()
		lk.merge(Chibi.REFINED_CASUAL, true)
		lk["hair_style"] = k % 5
		Pilots.server["hall"][k]["look"] = lk
	var bare := "--hall-empty" in OS.get_cmdline_user_args()
	if bare or "--hall-hotaru" in OS.get_cmdline_user_args():  # (TSF-NET's pictures of the wall: only Hotaru Flight's real names, or before them nobody's)
		Pilots.server["hall"] = []
		for e in (Mods.read_json("res://data/terminal_lore.json") as Dictionary)["entries"]:
			for r in ([] if bare else (e as Dictionary).get("roll", [])):
				(Pilots.server["hall"] as Array).append({"name": r[1], "callsign": r[2], "rank": r[0], "mission": "FIREFLIES",
					"id": "%s-s%d" % [LoungeCast.MISSION, (Pilots.server["hall"] as Array).size() + 1]})
		her.position = names_wall.ir.position + Vector3(names_wall.x_c, 0, 2.0)
		await t.create_timer(2.5).timeout
		_use("hall")
		await t.create_timer(2.6).timeout
		for c in t.root.find_children("*", "CanvasLayer", true, false):
			(c as CanvasLayer).visible = false  # (the FPS panel, the key hints)
		await t.process_frame
		await shot.call("hall_empty" if bare else "hall_hotaru")
		t.quit()
		return
	her.position = names_wall.ir.position + Vector3(names_wall.x_c, 0, 3.4)
	_zoom_user = 6.0
	await t.create_timer(2.5).timeout
	ok.call("%d names on %d walls, the newest's wall shown (%d)" % [names_wall.order.size(), names_wall.pages, names_wall.page + 1], names_wall.pages == ceili(names_wall.order.size() / float(names_wall.per_page)) and names_wall.page == names_wall.newest / names_wall.per_page)
	await shot.call("hall_1_room")
	her.position = names_wall.ir.position + Vector3(names_wall.x_c, 0, 2.0)  # (the head of the runner, before the dais: the proper hall, 2026-11-30)
	await t.create_timer(0.4).timeout
	ok.call("E before the dais: %s" % (String(_uses[_use_now][1]) if _use_now >= 0 else "none"), _use_now >= 0 and String(_uses[_use_now][1]) == "hall")
	_use("hall")
	names_wall.flip(-9)
	await t.create_timer(1.6).timeout
	ok.call("THE VIEW up, she's out of shot", names_wall.active and not her.visible)
	names_wall.pan = -names_wall.pan_max()
	await t.create_timer(1.0).timeout
	var sp := names_wall.screen_rect(12).get_center()
	ok.call("the mouse over plate 12 finds it (%d)" % names_wall.slot_at(sp), names_wall.slot_at(sp) == 12)
	names_wall._hover_at(sp)
	await shot.call("hall_2_view")
	ok.call("plate 12 lit (hover %d)" % names_wall.hover, names_wall.hover == 12)
	names_wall.bring_up(12)
	await t.create_timer(0.6).timeout
	ok.call("plate 12 brought up: %s" % String(names_wall.order[12].get("name", "?")), names_wall._card != null)
	await shot.call("hall_3_up")
	names_wall._drop_card(true)
	await t.create_timer(0.4).timeout
	var p0: int = names_wall.page
	var way := -1.0 if p0 == names_wall.pages - 1 else 1.0
	for k in 12:  # (scrolled along to the end, then on: the next wall, or the one before from the last)
		names_wall.scroll(IsoHallWall.STEP * way)
		await t.process_frame
		if names_wall.page != p0:
			break
	await t.create_timer(1.0).timeout
	ok.call("the wall turned: %d / %d" % [names_wall.page + 1, names_wall.pages], names_wall.page == p0 + int(way))
	await shot.call("hall_4_wall2")
	# The picture on the wall is the page the mouse picks from, however quickly the pages turn (a player, 2026-12-13: the
	# plate brought up came from another page than the one shown)
	for c in [["one turn", [-9, 1], 0], ["two turns in a frame", [-9, 1, 1], 0], ["two turns, a frame apart", [-9, 1, 1], 1],
			["two turns, two frames apart", [-9, 1, 1], 2], ["there and back", [9, -1, 1], 1]]:
		for by: int in c[1]:
			names_wall.flip(by)
			for _f in int(c[2]):
				await t.process_frame
		await t.create_timer(0.8).timeout
		var same: bool = await names_wall.test_picture_right()
		ok.call("%s: the picture is wall %d / %d" % [c[0], names_wall.page + 1, names_wall.pages], same)
	names_wall.flip(9)
	await t.create_timer(0.8).timeout
	names_wall._hover_at(names_wall.screen_rect(0).get_center())
	ok.call("the last wall's one plate can be picked (hover %d)" % names_wall.hover, names_wall.hover == 0)
	await shot.call("hall_5_last")
	names_wall._find()
	await t.create_timer(0.4).timeout
	ok.call("F: the search has the names (%d)" % hall_wall.order.size(), hall_wall.order.size() == names_wall.order.size() and is_instance_valid(hall_wall._list))
	if is_instance_valid(hall_wall._search):
		hall_wall._search.text = "pilot 030"
		hall_wall._panel_fill()
		hall_wall._first_match()
		ok.call("a name found: %s" % hall_wall._detail.text.get_slice("\n", 0), hall_wall._matches().size() == 1 and hall_wall._detail.text.contains("PILOT 030"))
	await t.create_timer(0.4).timeout
	await shot.call("hall_6_find")
	_close_panel()
	await t.create_timer(1.2).timeout
	ok.call("Esc: THE VIEW down, she's back", not names_wall.active and her.visible)
	t.quit()


func _cast_iso_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.create("TESTER", "TEST", Chibi.default_look())
	board.pick_mission("story_01")
	await t.create_timer(2.5).timeout
	var seated := cast.walkers.values().filter(func(w): return w.seated).size()
	print("CAST ISO %s: in the base %d, sat %d, about %s" % ["PASS" if cast.active and cast.walkers.size() >= 7 else "FAIL", cast.walkers.size(), seated,
		str(cast.walkers.values().map(func(w): return String((room_of(w.position) as IsoRoom).data["name"]) if room_of(w.position) != null else "?"))])
	her.position = Vector3(34.0, 0, 22.0)
	await t.create_timer(1.5).timeout
	await shot.call("cast_1_rec")
	board.view("story_01")
	board.host_prime(true)
	_close_panel()
	her.position = Vector3(22.5, 0, 5.5)
	await t.create_timer(14.0).timeout
	var tb := cast.tachibana()
	print("CAST ISO %s: primed: Tachibana at the lectern %s (%.2f m), the briefer %s, rookies in the briefing room %d, AI mates %d" % [
		"PASS" if _k_podium and _briefer() == tb else "FAIL", _k_podium, tb.position.distance_to(K_PODIUM), _briefer_name(),
		cast.walkers.values().filter(func(w): return room_of(w.position) != null and String((room_of(w.position) as IsoRoom).data["name"]) == "briefing_v2").size(), _mates.size()])
	await shot.call("cast_2_primed")
	flow.cancel()
	LoungeCast.record_flown()
	await t.create_timer(1.5).timeout
	print("CAST ISO %s: flown: the hall %d names, the memorial %s" % ["PASS" if cast._memento != null else "FAIL", (Pilots.server.get("hall", []) as Array).size(), cast._memento != null])
	her.position = at_room("lobby", cast.MEMORIAL_IN + Vector3(1.2, 0, 1.2))  # (in the lobby, before the wall of names)
	await t.create_timer(1.0).timeout
	await shot.call("cast_3_memorial")
	t.quit()


## --newgame-test=x --prologue-iso-test=<dir> (test saves): a brand-new game: who the player is and what the flight
## wears (shot); PROLOGUE I primed, the player sat and ready: the briefing has to start with Lt. Tachibana (shot).
## PROLOGUE ISO lines.
func _prologue_iso_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	await t.create_timer(2.5).timeout
	await shot.call("prologue_start")
	var models := {}
	for id in cast.walkers:
		models[id] = String((cast.walkers[id] as IsoWalker).chibi.look.get("set4", "")).get_file()
	print("PROLOGUE ISO player: stand_in %s, %s \"%s\", model %s, mission %s" % [Pilots.is_stand_in(), Pilots.me.get("name"), Pilots.me.get("callsign"), String(look.get("set4", "")).get_file(), Game.mission_id])
	print("PROLOGUE ISO flight (%d, Kirishima %s): %s" % [cast.walkers.size(), "out" if not cast.walkers.has("s4") else "IN", models])
	var seats := _seats.size()
	board.view(Game.mission_id)
	board.host_prime(true)
	_close_panel()
	var si := free_seat(["briefing_v2"])
	print("PROLOGUE ISO primed: seat %d of %d" % [si, seats])
	her.position = _seats[si][0]
	_sit_toggle()
	await t.create_timer(30.0).timeout  # (as a player walking over: everyone who's going anywhere has got there)
	print("PROLOGUE ISO before ready: at the podium %s, Tachibana %.2f m from the lectern, Kurenai %.2f m from the flag" % [_k_podium, cast.tachibana().position.distance_to(K_PODIUM), kurenai.position.distance_to(K_ASIDE)])
	flow.set_ready(true)
	var waited := 0.0
	while flow.phase == "seating" and waited < 6.0:
		await t.create_timer(0.5).timeout
		waited += 0.5
	var tb := cast.tachibana()
	print("PROLOGUE ISO %s: phase %s after %.1f s, at the podium %s, Tachibana %.2f m from the lectern, Kurenai %.2f m from the flag, briefer %s" % [
		"PASS" if flow.phase == "briefing" and _briefer() == tb else "FAIL", flow.phase, waited, _k_podium, tb.position.distance_to(K_PODIUM), kurenai.position.distance_to(K_ASIDE), _briefer_name()])
	await t.create_timer(2.0).timeout
	await shot.call("prologue_briefing")
	t.quit()


## --newgame-test=x --campaign-test=<dir> (test saves): where the campaign ends for now (Pilots.CAMPAIGN_IS_PROLOGUE). A new
## game's board; then FIREFLIES over: the new pilot signed up through the real form, no intro after it (even with one left
## half-way), the dress uniform off, the board again. CAMPAIGN TEST: PASS / FAIL, shots.
func _campaign_test(dir: String) -> void:
	var t := get_tree()
	var fails := []
	var shot := func(n: String):
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	var locks := func() -> Dictionary:
		var d := {}
		for m in MissionBoard.all_missions():
			d[String(m["id"])] = board.prologue_lock(m)
		return d
	await t.create_timer(2.5).timeout
	var a: Dictionary = locks.call()
	if a["prologue_01"] != "" or a["tutorial_02"] != "LOCKED" or a["story_01"] != "LOCKED" or a["story_alarm"] != "COMING LATER" or a["training"] != "" or a["hunt_laser_horde"] != "SORTIE PILOTS ONLY":
		fails.append("a new game's board: %s" % a)
	board.set_tab("story")
	await t.create_timer(0.5).timeout
	await shot.call("campaign_new_game")
	print("CAMPAIGN TEST board: %s at %s, scale %s, the screen %s" % [(panel as Control).size, (panel as Control).position, (panel as Control).scale, get_viewport().get_visible_rect().size])
	_close_panel()
	Pilots.finish_prologue()  # (FIREFLIES' debrief: main_debrief.gd)
	IsoIntro.begin()  # (and an intro left half-way, as in a save from before)
	_look["iso_uniform"] = true
	enlist.open_creator()
	await t.create_timer(0.5).timeout
	enlist.enlist_name = "TESTER"
	enlist.open_callsign_step()
	await t.create_timer(0.5).timeout
	enlist.cs_picker.value = "Osprey Test"
	enlist.cs_confirm.pressed.emit()
	await t.create_timer(1.0).timeout
	if not Pilots.has_pilot() or Pilots.is_stand_in():
		fails.append("no pilot of my own after signing up")
	if intro != null or IsoIntro.pending():
		fails.append("the intro came on")
	if bool(Pilots.me.get("look", {}).get("iso_uniform", false)):
		fails.append("still in the intro's dress uniform")
	if _sub == null or not _sub.text.contains("story so far"):
		fails.append("no word that the story ends here: '%s'" % ("" if _sub == null else _sub.text))
	await shot.call("campaign_signed_up")
	a = locks.call()
	for id in a:  # (a sortie pilot now: the sorties and the simulator, none of the campaign's: Pilots, PILOT SLOTS AND THE CAMPAIGN)
		if (a[id] != "") != (MissionBoard.mission_category(MissionBoard.load_mission(id)) == "story"):
			fails.append("after the prologue, %s: '%s'" % [id, a[id]])
	if Pilots.campaign or Pilots.PILOT_FILE != Pilots.slot_file(0):
		fails.append("still on the campaign's side (%s)" % Pilots.PILOT_FILE)
	board.open()
	if board.tab == "story":
		fails.append("the board opened on the story")
	await t.create_timer(0.5).timeout
	await shot.call("campaign_after")
	board.view("story_alarm")
	board.pick_mission("story_alarm")
	board.host_prime(true)
	if flow.primed:
		fails.append("THE ALARM could be primed")
	board.open()
	await t.create_timer(0.5).timeout
	var pr := Rect2((panel as Control).position, (panel as Control).size * (panel as Control).scale)
	if not get_viewport().get_visible_rect().encloses(pr):
		fails.append("the board runs off the screen: %s" % pr)
	IsoIntro.clear()
	# A mission held back ("unreleased") is nowhere in a build: not on the board, in PLAYTESTING or flown by flight 2.
	var held := Array(DirAccess.get_files_at("res://data/missions")).map(func(f): return String(f).get_basename()).filter(func(id): return bool(MissionBoard.load_mission(id).get("unreleased", false)))
	var lists := {"board": MissionBoard.all_missions().map(func(m): return String(m["id"])), "flight 2": FlightTwo.pool().keys(), "scenes": []}
	for e in DebugScenes.by_category():
		for p in e[1]:
			if p.get("story") is Dictionary and p["story"].has("mission"):
				lists["scenes"].append(String(p["story"]["mission"]))
	for id in held:
		for k in lists:
			if OS.has_feature("template") and id in lists[k]:
				fails.append("%s is held back but in %s" % [id, k])
	print("CAMPAIGN TEST held back %s; board %s; flight 2 %s; held back in the scenes %d" % [held, lists["board"], lists["flight 2"], lists["scenes"].filter(func(x): return x in held).size()])
	print("CAMPAIGN TEST: %s %s" % ["PASS" if fails.is_empty() else "FAIL", fails])
	t.quit()


func _bed_test(cid: String, png: String) -> void:
	await get_tree().create_timer(1.0).timeout
	var bs := BedScene.play(self, cid, func(): pass)
	await get_tree().create_timer(5.5).timeout  # (the line comes in ~4 s: the black, the music up)
	print("BED TEST subtitle '%s' alpha %.2f" % [bs._sub.text, bs._sub.modulate.a])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(png)
	get_tree().quit()


## --radio-test=<dir> (test saves): the jukebox tuned to the radio station; a free room claimed, the radio bought at the
## COMMISSARY, placed, switched on with E's use; out of the room it goes quiet. RADIO TEST lines, two shots.
func _radio_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "look": {}, "sorties": 3}
	await t.create_timer(1.5).timeout
	lmusic.radio_pick()
	await t.create_timer(1.0).timeout
	print("RADIO TEST jukebox: %s at %.1f s, playing %s" % [lmusic.music.stream.resource_path.get_file(), lmusic.music.get_playback_position(), lmusic.music.playing])
	lmusic.open_jukebox()
	await t.create_timer(0.3).timeout
	await shot.call("jukebox")
	# NO MUSIC: silent, still silent when the base is built again (back from a sortie), over once something's picked.
	lmusic.no_music_pick()
	lmusic.open_jukebox()
	await t.create_timer(0.3).timeout
	await shot.call("jukebox_no_music")
	var off: bool = not lmusic.music.playing and LobbyMusic.no_music
	var again := LobbyMusic.new(self)
	again.start(self)
	var stays: bool = not again.music.playing
	again.music.queue_free()
	lmusic.jukebox_pick(lmusic.track)
	var rec: bool = lmusic.music.playing and not LobbyMusic.no_music
	lmusic.on_juke({"off": true})  # (another pilot's pick)
	var theirs: bool = not lmusic.music.playing
	lmusic.on_juke({"radio": true})
	var back: bool = lmusic.music.playing and lmusic.on_radio and not LobbyMusic.no_music
	print("RADIO TEST no music %s: silent %s, still silent after a sortie %s, a record plays again %s, another pilot's pick %s, the radio after it %s" % [
		"PASS" if off and stays and rec and theirs and back else "FAIL", off, stays, rec, theirs, back])
	_close_panel()
	var k := 0
	for kk in quarters.bedrooms:
		if String(quarters.state(kk)["state"]) == "free":
			k = kk
			break
	quarters.claim(k)
	quarters.save["credits"] = 1000
	print("RADIO TEST claimed %02d (mine %d), bought %s" % [k, quarters._mine, quarters.shop_buy("radio")])
	var ir: IsoRoom = quarters.bedrooms[k]
	var n: Node3D = null
	for p in ir.props:
		if String(p.get_meta("item", "")) == "radio":
			n = p
	quarters._store(n, false)
	var sz: Array = ir.data["size"]
	n.position = Vector3(float(sz[0]) * 0.5, 0, float(sz[1]) * 0.5)
	refit_prop(n)
	her.position = n.global_position + Vector3(0, 0, 0.7)
	await t.create_timer(0.6).timeout
	print("RADIO TEST at the radio: use '%s' -> '%s'" % [_uses[_use_now][1] if _use_now >= 0 else "none", quarters.use_label("radio") if _use_now >= 0 else ""])
	quarters.use("radio")
	await t.create_timer(2.0).timeout
	print("RADIO TEST on: %s playing %s at %.1f dB, in step with the jukebox %.1f s apart" % [quarters._radio.stream.resource_path.get_file(), quarters._radio.playing,
		quarters._radio.volume_db, absf(quarters._radio.get_playback_position() - lmusic.music.get_playback_position())])
	await shot.call("bedroom")
	her.position = spawn_at
	await t.create_timer(2.5).timeout
	print("RADIO TEST out of the room: playing %s" % quarters._radio.playing)
	get_tree().quit()


## --romance-iso-test=<dir> (test saves, --chat-nokey): dating a roster pilot; she comes over to talk (an approach),
## walking across the base to you; the scene opens; she lingers, then goes back. ROMANCE ISO lines.
func _romance_iso_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "look": {}, "sorties": 3}
	await t.create_timer(1.5).timeout
	var w: IsoWalker = roster.npcs.values().filter(func(x): return not (x.get_meta("member", {"zero": ""}) as Dictionary).has("zero"))[0]
	var c := PilotGen.chat_id(w.get_meta("member", {}))
	Romance._set_mine(c, "dating")
	her.position = w.position + Vector3(3.5, 0, 1.5)
	her.position = nav_path(w.position, her.position).back() if not nav_path(w.position, her.position).is_empty() else her.position
	await t.create_timer(0.5).timeout
	print("ROMANCE ISO dating %s (%s): block '%s'" % [c, w._label.text, romance._approach_block(c)])
	romance.debug_approach("any")
	var left := 25.0
	while not (panel is CharChat) and left > 0.0:
		await t.create_timer(0.25).timeout
		left -= 0.25
		if romance._w != null and left > 24.0 - 1.0 and left < 24.0:
			await shot.call("romance_1_walking")
	var dist := Vector2(romance._w.position.x - her.position.x, romance._w.position.z - her.position.z).length() if romance._w != null else -1.0
	print("ROMANCE ISO %s: she came over (%s, %.1f m away), the scene open %s" % ["PASS" if panel is CharChat and dist >= 0.0 and dist < 1.6 else "FAIL", romance._came_as, dist, panel is CharChat])
	await t.create_timer(1.0).timeout
	await shot.call("romance_2_scene")
	if panel is CharChat:  # (typed into mid-scene: the scene skips to its end and the reply goes)
		var cc: CharChat = panel
		cc._field.text = "Hey. What's up?"
		cc._field.text_submitted.emit(cc._field.text)
		await t.create_timer(1.0).timeout
		var said: bool = cc._entries.any(func(e): return String(e[1]) == "Hey. What's up?")
		var picks: Array = cc._choices.get_children().map(func(n): return String(n.name))
		print("ROMANCE ISO %s: typed a reply mid-scene (scene over %s, said %s, choices %s, panel %s)" % [
			"PASS" if not cc._scene and said and panel == cc else "FAIL", not cc._scene, said, picks, panel == cc])
		await shot.call("romance_3_reply")
	_close_panel()
	romance._answer = ""
	romance._linger = 0.5
	await t.create_timer(2.0).timeout
	print("ROMANCE ISO %s: she went back (with me %s, in the roster %s)" % ["PASS" if romance._w == null and roster.npcs.has(w.id) else "FAIL", romance._w != null, roster.npcs.has(w.id)])
	t.quit()


## --enlist-test=<dir> (test saves, no pilot): the creator (shot), a name, the callsign step (shot), ENLIST; the new
## pilot walks the base in her look (shot). ENLIST TEST lines.
func _enlist_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.me = {}
	await t.create_timer(1.0).timeout
	if not is_instance_valid(enlist.creator_face):  # (no pilot: _arrive opened it already; a second open left the first's form on screen)
		enlist.open_creator()
	_look["hair_style"] = 3
	_look["hair"] = "#c0392b"
	_look["body"] = "female"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--enlist-pet="):  # (Dog or Frog picked on the BODY row, as a player would: doge / frog)
			for ob in ui.find_children("*", "OptionButton", true, false):
				if (ob as OptionButton).item_count == 4 and (ob as OptionButton).get_item_text(2) == "Dog":
					var k := 2 if a.substr(13) == "doge" else 3
					(ob as OptionButton).select(k)
					(ob as OptionButton).item_selected.emit(k)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--enlist-man="):  # (--enlist-man=<eyes>: a man, crew cut, those eyes)
			_look["body"] = "male"
			Set4Pilot.set_hair(_look, 0)
			_look["eyes"] = "#" + a.substr(13)
			_look["hair"] = "#c0392b"
		if a == "--enlist-garble":  # (a garbled read-back is drawn again)
			var blank := Image.create(PilotPortrait.SIZE, PilotPortrait.SIZE, false, Image.FORMAT_RGBA8)
			print("ENLIST GARBLE drawn %s" % PilotPortrait._stamped(blank, 1))
	enlist.preview()
	await t.create_timer(2.0).timeout
	print("ENLIST LOOK %s" % JSON.stringify(iso_look(_look)).left(400))
	await shot.call("enlist_1_creator")
	enlist.enlist_name = "AOI"
	enlist.open_callsign_step()
	await t.create_timer(0.4).timeout
	enlist.cs_picker.pick("REAPER")
	await shot.call("enlist_2_callsign")
	enlist.cs_confirm.pressed.emit()
	await t.create_timer(1.5).timeout
	print("ENLIST TEST %s: pilot %s \"%s\", refined %s, panel %s" % ["PASS" if Pilots.has_pilot() and panel == null else "FAIL",
		Pilots.me.get("name", "?"), Pilots.me.get("callsign", "?"), (Pilots.me.get("look", {}) as Dictionary).get("refined", false), panel])
	await shot.call("enlist_3_in_base")
	t.quit()


## --enlist-cycle=<dir> (test saves, no pilot made): the creator, its BODY / HAIR / SKIN rows and colour swatches
## picked as a player would (a pause after each, then a quick burst of clicks); a shot of the screen after each step.
## ENLIST CYCLE lines.
func _enlist_cycle_test(dir: String) -> void:
	var t := get_tree()
	var n := [0]
	var shot := func(what: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/cycle_%02d_%s.png" % [dir, n[0], what])
		n[0] += 1
	await t.create_timer(1.0).timeout
	if not is_instance_valid(enlist.creator_face):  # (no pilot: _arrive has opened it already, as a player sees it)
		enlist.open_creator()
	await t.create_timer(1.0).timeout
	await shot.call("open")
	var row_of := func(label: String) -> HBoxContainer:
		for l in ui.find_children("*", "Label", true, false):
			if (l as Label).text == label and l.get_parent() is HBoxContainer:
				return l.get_parent() as HBoxContainer
		return null
	var swatch := func(label: String, k: int) -> void:
		var r: HBoxContainer = row_of.call(label)
		if r != null and r.visible and 1 + k < r.get_child_count():
			(r.get_child(1 + k) as Button).pressed.emit()
	var pick := func(label: String, k: int) -> void:
		var r: HBoxContainer = row_of.call(label)
		var ob: OptionButton = r.get_child(1) as OptionButton if r != null else null
		if ob != null and k < ob.item_count:
			ob.select(k)
			ob.item_selected.emit(k)
	var steps := [["BODY", 0], ["HAIR", 1], ["HAIR", 2], ["SKIN", 3], ["HAIR", 4], ["BODY", 1], ["HAIR", 1], ["HAIR", 3], ["SKIN", 0], ["BODY", 2], ["BODY", 3], ["BODY", 0], ["HAIR", 5]]
	for st in steps:
		pick.call(st[0], st[1])
		await t.create_timer(0.6).timeout
		await shot.call("%s%d" % [String(st[0]).to_lower(), st[1]])
	for k in 4:
		swatch.call("HAIR COLOUR", k * 2)
		swatch.call("EYES", k)
		await t.create_timer(0.6).timeout
		await shot.call("colour%d" % k)
	# (a burst: a player clicking down the hair list and swatches quickly, a frame or two apart)
	for k in 8:
		pick.call("HAIR", k % 6)
		swatch.call("HAIR COLOUR", k)
		await t.process_frame
	await t.create_timer(0.8).timeout
	await shot.call("burst_settled")
	print("ENLIST CYCLE done: %d shots" % n[0])
	t.quit()


## --mp-test=host:<dir> / client:<dir> (two processes, port 7797, test saves): the iso base online. The client walks in
## and stands by the host; a typed line each way; the host primes a sortie, both sit in the briefing room and press R,
## the leader sees the client seated and ready and the briefing starts on both; the host scrubs it, the client stands
## down. MP TEST lines, one PASS / FAIL each, and shots.
func _mp_test(role: String, dir: String) -> void:
	var t := get_tree()
	var host := role == "host"
	var fails := [0]
	var ok := func(what: String, cond: bool):
		print("MP TEST %s %s: %s" % [role, "PASS" if cond else "FAIL", what])
		if not cond:
			fails[0] += 1
	var shot := func(n: String):
		if dir != "" and DisplayServer.get_name() != "headless":  # (tools/iso_mp_test.sh runs headless: no pixels)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	var until := func(cond: Callable, secs: float) -> bool:
		var left := secs
		while not cond.call() and left > 0.0:
			await t.create_timer(0.2).timeout
			left -= 0.2
		return cond.call()
	Net.port = 7797
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--port="):
			Net.port = int(a.substr(7))
	# (a guest's copies of the host's NPCs: how evenly they walk, frame to frame, while their legs go; --pup-old: the old easing)
	var pup := {"last": {}, "n": 0, "sum": 0.0, "sq": 0.0, "still": 0}
	if not host:
		t.process_frame.connect(func():
			var dt := get_process_delta_time()
			for w in walkers:
				if not is_instance_valid(w) or not w.puppet or w._pup_sit or dt <= 0.0:
					continue
				var was: Vector3 = pup["last"].get(w, w.position)
				pup["last"][w] = w.position
				var sp := Vector2(w.position.x - was.x, w.position.z - was.z).length() / dt
				if w.chibi.move > 0.0 and sp < 6.0:
					pup["n"] += 1
					pup["sum"] += sp
					pup["sq"] += sp * sp
					if sp < 0.4:
						pup["still"] += 1)
	var tl := Chibi.default_look()
	if not host:
		tl.merge({"hair_style": 4, "hair": "#c9a25a", "eyes": "#3a9a5a", "skin": 0}, true)  # (told apart: a blonde bob)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mp-wear="):  # (a wardrobe item id worn by this pilot: the join test with a mod's own item)
			tl["cos"] = {a.get_slice("=", 1).get_slice(":", 0): a.get_slice("=", 1).get_slice(":", 1)}
	Pilots.create("HOSTY" if host else "CLIENTO", "HOST" if host else "CLIENT", tl)
	if tl.has("cos"):  # (worn through the account's WARDROBE, as a player's is)
		Pilots.account["wardrobe"] = (tl["cos"] as Dictionary).duplicate()
		Cosmetics.apply_to_me()
		wear_pilot()
	if host:
		Net.host("HOSTY")
		her.position = Vector3(34.0, 0, 22.0)  # (the rec room)
	else:
		await t.create_timer(1.5).timeout
		Net.join("127.0.0.1", "CLIENTO")
	ok.call("the other pilot walks about my base", await until.call(func(): return not net.others.is_empty(), 20.0))
	var o: Dictionary = net.others.values()[0] if not net.others.is_empty() else {}
	if not o.is_empty():  # (a worn wardrobe item: the id each side holds for the guest, and whether this machine knows it)
		var wc = (o["w"] as IsoWalker).chibi.look.get("cos", {})
		print("MP TEST %s: the other pilot wears %s (known here: %s); mine: %s" % [role, wc, wc is Dictionary and wc.values().any(func(v): return not Cosmetics.item(String(v)).is_empty()), chibi.look.get("cos", {})])
	if not host:
		await until.call(func(): return Vector2(float(o.get("tx", 0.0)) - spawn_at.x, float(o.get("tz", 0.0)) - spawn_at.z).length() > 0.5, 8.0)  # (their first state in)
		her.position = Vector3(float(o.get("tx", 27.0)) + 1.0, 0, float(o.get("tz", 20.0)) + 0.4)  # (beside the host)
		print("MP TEST client: the host at %.1f, %.1f; me now %s" % [float(o.get("tx", 0.0)), float(o.get("tz", 0.0)), her.position])
		await t.create_timer(1.0).timeout
		Net.send_chat("Morning. Who drank all the COFEFE?")
	else:
		await until.call(func(): return (o["w"] as IsoWalker).position.distance_to(her.position) < 2.5, 8.0)
		print("MP TEST host: me %s, the client %s (their state %.1f, %.1f)" % [her.position, (o["w"] as IsoWalker).position, float(o["tx"]), float(o["tz"])])
		ok.call("the client's walker came to stand by me (%.1f m)" % (o["w"] as IsoWalker).position.distance_to(her.position),
			(o["w"] as IsoWalker).position.distance_to(her.position) < 2.5)
		await until.call(func(): return (o["w"] as IsoWalker)._bubble.visible, 5.0)
		ok.call("the client's typed line over their head: '%s'" % (o["w"] as IsoWalker)._bubble.text, (o["w"] as IsoWalker)._bubble.visible)
		ok.call("the client's ID card shows (%s)" % net._card_name.text.replace("
", " "), net._card.visible and net._card_name.text.begins_with("CLIENTO"))
		await shot.call("mp_1_host_rec")
		Net.send_chat("Not me. Briefing in five.")
		await t.create_timer(1.5).timeout
		board.view("hunt_laser")
		await t.create_timer(0.3).timeout
		board.host_prime(true)
		_close_panel()
		ok.call("primed here (leader %d = me %d)" % [flow.leader, Net.my_slot], flow.primed and flow.leader == Net.my_slot)
	if not host:
		ok.call("the host's line came through", await until.call(func(): return (o["w"] as IsoWalker)._bubble.visible, 6.0))
		await shot.call("mp_1_client_rec")
		ok.call("the client sees the host's sortie primed (%s, leader %d)" % [Game.mission_id, flow.leader],
			await until.call(func(): return flow.primed and flow.leader != Net.my_slot, 10.0))
	# both into the briefing room, a seat each, R
	_walk(_briefer(), K_PODIUM, true)
	var si0 := free_seat(["briefing_v2"])  # (a chair the AI wingmates haven't taken)
	her.position = (_seats[si0][0] as Vector3) + Vector3(0, 0, 0.3)
	her.position.y = 0.0
	_sit_toggle()
	await t.create_timer(1.0).timeout
	ok.call("sat in the briefing room (seat %d)" % seat, flow_me_seated())
	if host:
		ok.call("the host sees the client seated", await until.call(func(): return flow_seated_others().size() == 1, 10.0))
	await t.create_timer(1.0).timeout
	flow.set_ready(true)
	ok.call("the briefing starts (phase %s)" % flow.phase, await until.call(func(): return flow.phase == "briefing", 12.0))
	await t.create_timer(1.0).timeout
	await shot.call("mp_2_%s_briefing" % role)
	if not host:
		var n := maxi(int(pup["n"]), 1)
		var mean := float(pup["sum"]) / n
		print("MP TEST client: the host's NPCs walking here (%s): %d frames with the legs going, %.2f m/s mean, sd %.2f, %d %% of them under 0.4 m/s" % [
			"the OLD easing" if IsoWalker.PUP_OLD else "at the host's pace", int(pup["n"]), mean, sqrt(maxf(float(pup["sq"]) / n - mean * mean, 0.0)), 100 * int(pup["still"]) / n])
		# typing through the briefing: Space is the chat line's, not the slides'
		var key := func():
			for down in [true, false]:
				var ev := InputEventKey.new()
				ev.keycode = KEY_SPACE
				ev.physical_keycode = KEY_SPACE
				ev.unicode = 32 if down else 0
				ev.pressed = down
				Input.parse_input_event(ev)
		var bs := _plotter
		ok.call("the briefing's on the wall here", is_instance_valid(bs) and brief_seen())
		if is_instance_valid(bs):
			var st0: int = bs.step
			net.open_chat()
			await t.create_timer(0.2).timeout
			key.call()
			await t.create_timer(0.3).timeout
			ok.call("Space typed in the chat stays in the chat (line '%s', slide %d -> %d)" % [net._chat_edit.text, st0, bs.step], bs.step == st0 and net._chat_edit.text == " ")
			net.close_chat()
			await t.create_timer(0.2).timeout
			key.call()
			await t.create_timer(0.3).timeout
			ok.call("Space with the chat shut turns the slide (%d -> %d)" % [st0, bs.step], bs.step == st0 + 1 or bs._done)
	if host:
		await t.create_timer(7.0).timeout
		ok.call("the host scrubs it", flow.cancel())
		await t.create_timer(3.0).timeout
	else:
		ok.call("the client stands down when the host scrubs it", await until.call(func(): return not flow.primed and flow.phase == "idle", 15.0))
		await t.create_timer(0.5).timeout
	print("MP TEST %s done: %d failed" % [role, fails[0]])
	t.quit()


## --crowd-test=<shots dir>: the sortie primed, the wing walks into the briefing room at once; then two pilots sent head
## on at each other in the ready room. The closest any two walking pilots came (IsoWalker._give_way: the Developer
## 2026-11-02 note 8, "pilots need to have collision so they dont walk over each other when entering briefing").
func _crowd_test(dir: String) -> void:
	var t := get_tree()
	var close := [INF]
	var watch := func():
		for a in walkers:
			for b in walkers:
				if a != b and a.walking() and b.walking() and a.visible and b.visible:
					close[0] = minf(close[0], Vector2(a.position.x - b.position.x, a.position.z - b.position.z).length())
	get_tree().process_frame.connect(watch)
	her.position = Vector3(22.1, 0, 3.7)
	await t.create_timer(1.0).timeout
	board.view("hunt_laser_v2")
	await t.create_timer(0.3).timeout
	board.host_prime(true)
	_close_panel()
	for k in 25:  # (till they're all sat down: they come from about the base)
		await t.create_timer(2.0).timeout
		if k >= 6:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/crowd_%02d.png" % [dir, k])
		if not _mates.is_empty() and _mates.values().all(func(w): return w.seated):
			break
	print("CROWD TEST briefing: closest two walking pilots came %.2f m; seated %d/%d" % [close[0], _mates.values().filter(func(w): return w.seated).size(), _mates.size()])
	close[0] = INF
	var a: IsoWalker = add_walker(LOOK.duplicate(), "A", "crowd_a")
	var b: IsoWalker = add_walker(LOOK.duplicate(), "B", "crowd_b")
	a.position = at_room("ready", Vector3(1.5, 0, 3.0))
	b.position = at_room("ready", Vector3(5.5, 0, 3.0))
	her.position = at_room("ready", Vector3(3.5, 0, 5.0))
	a.go(nav_path(a.position, b.position))
	b.go(nav_path(b.position, a.position))
	await t.create_timer(1.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/crowd_headon.png" % dir)
	await t.create_timer(4.0).timeout
	print("CROWD TEST head on: closest %.2f m, both through: %s" % [close[0], not a.walking() and not b.walking()])
	t.quit()


## --hold-test=<dir>: set 4 pilots holding the PEEPMASTER's things (seated and standing: a cigarette, a cigar, a
## Croaka Cola, a COFEFE, another can), shot close a few times over (hold_<n>.png); one sent to the quarters (ROOM: in
## out of sight, door let in); then E's choices by the rec room's computer with a pilot sat at it (choices.png).
func _hold_test(dir: String) -> void:
	var t := get_tree()
	await t.create_timer(2.5).timeout
	var ws: Array = roster.npcs.values().filter(func(w): return w.chibi._s4 != null)
	if ws.size() < 6:
		print("HOLD TEST FAIL only %d set 4 roster pilots" % ws.size())
		t.quit()
		return
	life.release(ws[0])
	var kit := [["cig", "", true], ["cigar", "", false], ["can", "CROAKA COLA", true], ["can", "COFEFE", false], ["can", "LILYPAD LEMONADE", true]]
	var c0 := at_room("rec", Vector3(5.0, 0, 4.5))
	for i in kit.size():
		var w: IsoWalker = ws[i]
		life.release(w)
		life._st[w] = {"act": "test", "t": 9999.0, "phase": ""}  # (held still for the shots)
		free_seat_of(w)
		w.stand_up()
		w.path = []
		if bool(kit[i][2]):
			var si: int = free_seat(["rec"])
			if si >= 0:
				seat_walker(w, si, false)
		else:
			w.position = open_spot(c0 + Vector3(i * 0.7 - 1.4, 0, 1.2))
			w.rotation.y = deg_to_rad(-45.0)
		var h = Set4Pilot.holder(w.chibi)
		h.set_smoke(String(kit[i][0]), "lit", Color.html("#d8c838"), String(kit[i][1]))
		print("HOLD TEST %s %s seated %s holds %s" % [w.id, kit[i], w.seated, h.smoke.kind if h.smoke != null else "-"])
	chibi.visible = false
	var rw: IsoWalker = ws[5]
	life.release(rw)
	print("HOLD TEST room forced: ", life.force(rw, "room"))
	for k in 4:
		for i in kit.size():
			var w: IsoWalker = ws[i]
			if k > 0 and i > 1:
				continue
			her.position = Vector3(w.position.x, 0, w.position.z)
			_zoom_user = 1.8
			_zoom = 1.8
			_focus = Vector3.INF
			await t.create_timer(0.4).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/hold_%d_%d.png" % [dir, i, k])
		await t.create_timer(2.5).timeout
	for k in 20:
		await t.create_timer(2.0).timeout
		if bool(rw.get_meta("hidden", false)):
			break
	print("HOLD TEST room: %s hidden %s at %s" % [life.describe().get(rw.id, "?"), rw.get_meta("hidden", false), rw.position])
	# E's choices: by the rec room's computer, a pilot sat at it, a free chair near
	var crt := -1
	for i in _uses.size():
		if String(_uses[i][1]) == "crt":
			crt = i
	if crt >= 0:
		var cw: IsoWalker = ws[6] if ws.size() > 6 else ws[1]
		life.release(cw)
		life._st[cw] = {"act": "test", "t": 9999.0, "phase": ""}
		var near := -1
		var bd := INF
		for i in _seats.size():
			var dd := (_seats[i][0] as Vector3).distance_to(_uses[crt][0])
			if dd < bd and not _seat_owner.has(i):
				bd = dd
				near = i
		seat_walker(cw, near, false)
		chibi.visible = true
		var up: Vector3 = _uses[crt][0]
		her.position = open_spot(Vector3(up.x + 0.4, 0, up.z + 0.9))
		_zoom_user = 3.2
		_zoom = 3.2
		_focus = Vector3.INF
		await t.create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		print("HOLD TEST choices: ", _opts.map(func(o): return o[1]), " picked ", _opt_i)
		get_viewport().get_texture().get_image().save_png("%s/choices.png" % dir)
		_opt_i = (_opt_i + 1) % maxi(1, _opts.size())
		await t.create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/choices_q.png" % dir)
	t.quit()


## --seat-test=<dir>: a pilot sat on one of every kind of seat (chair, bed, bench, sofa, tub, ...), each shot close
## (seat_<kind>.png), then one talked to while seated (talk_before / talk_after: she must not turn or move).
func _seat_survey(dir: String) -> void:
	var t := get_tree()
	var kinds := {}
	for i in _seats.size():
		var ir: IsoRoom = _seats[i][2]
		var pi := ir.props.find(_seats[i][3])
		var k := String((ir.data["props"][pi] as Dictionary).get("p", "src")) if pi >= 0 else "?"
		if not kinds.has(k) and not seat_faces_wall(i):
			kinds[k] = i
	var ws := {}
	var n := 0
	for k in kinds:
		var lk := LOOK.duplicate()
		if n % 2 == 1:
			lk["body"] = "male"
		var w := add_walker(lk, k, "survey_" + k)
		seat_walker(w, int(kinds[k]), false)
		ws[k] = w
		n += 1
	await t.create_timer(1.0).timeout
	chibi.visible = false
	for k in kinds:
		var w: IsoWalker = ws[k]
		her.position = Vector3(w.position.x, 0.0, w.position.z)
		_focus = Vector3.INF
		await t.create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/seat_%s.png" % [dir, k])
		print("SEAT SURVEY ", k, " at ", w.position, " yaw ", rad_to_deg(w.rotation.y), " seat ", _seats[kinds[k]][0])
	var tw: IsoWalker = ws[kinds.keys()[0]]
	for w in roster.npcs.values():  # (a real wingmate sat down: the roster's own talk)
		if w.seated:
			tw = w
			break
	her.position = Vector3(tw.position.x + 0.8, 0.0, tw.position.z + 0.5)
	_focus = Vector3.INF
	await t.create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/talk_before.png" % dir)
	var p0 := tw.position
	var r0 := tw.rotation.y
	_talk(tw)
	tw.talk_t = 4.0  # (as her voiced line plays: CharChat's talk callback)
	await t.create_timer(1.5).timeout
	print("SEAT SURVEY talk clip: ", tw.chibi._s4.ap.current_animation if tw.chibi._s4 != null else "-")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/talk_after.png" % dir)
	print("SEAT SURVEY talk: moved %.3f m, turned %.1f deg" % [tw.position.distance_to(p0), rad_to_deg(angle_difference(r0, tw.rotation.y))])
	t.quit()


## --home-test (with --shots-dir=<dir>): back from a sortie, the Zero wing home: the corridor walk into the ready room,
## then the rooms note 13 changed (the ready room, the hangar corridor, the office's ARCHIVE, the rec room's computer).
func _home_test() -> void:
	var t := get_tree()
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots-dir="):
			dir = a.substr(12)
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	_zoom_user = 5.0
	for k in [0.6, 2.2, 3.0, 4.0]:
		await t.create_timer(k).timeout
		await shot.call("home_%.1f" % t.get_frame())
	await t.create_timer(6.0).timeout
	print("HOME TEST roster: %s" % str(roster.npcs.values().map(func(w): return "%s %s %s" % [w.id, String(room_of(w.position).data["name"]) if room_of(w.position) != null else "-", "seated" if w.seated else ("walking" if w.walking() else "standing")])))
	for r in [["ready", Vector3(4.0, 0, 4.5)], ["hangar_way", Vector3(4.0, 0, 1.8)], ["hangar", Vector3(15.5, 0, 11.0)], ["office", Vector3(5.0, 0, 2.5)], ["rec", Vector3(9.0, 0, 1.8)]]:
		her.position = at_room(r[0], r[1])
		_zoom_user = 12.0 if r[0] == "hangar" else 7.0
		await t.create_timer(1.6).timeout
		await shot.call("room_" + String(r[0]))
	t.quit()


## --home-dup-test: back from a sortie with a commendation, the WING home (the flight lead first): everyone in the base by
## id, where and in what, during the captain's ceremony in the hangar corridor and after it (DUP TEST lines). Nobody twice
## (the 0.7.8 report: the flight lead on the ready room's bench in casual clothes, and again about the base in a
## hardsuit).
func _home_dup_test() -> void:
	var t := get_tree()
	Engine.time_scale = 4.0  # (the ceremony's half a minute in a few seconds)
	var list := func(when: String) -> Array:
		var n := {}
		for w: IsoWalker in walkers:
			if not is_instance_valid(w):
				continue
			var wr := _room_at(w.position)
			var cid := PilotGen.chat_id(w.get_meta("member")) if w.has_meta("member") else "-"
			print("DUP TEST %s: %s (%s) %s, %s, %s, %s%s" % [when, w.id, cid, w._label.text if w._label != null else "?", String(wr.data["name"]) if wr != null else "-",
				"seated" if w.seated else ("walking" if w.walking() else "standing"), walker_outfit(w), "" if roster.npcs.get(w.id) == w else " (not the roster's)"])
			n[w.id] = int(n.get(w.id, 0)) + 1
		var twice: Array = n.keys().filter(func(k): return int(n[k]) > 1)
		print("DUP TEST %s: %d people, twice: %s" % [when, walkers.size(), ", ".join(twice) if not twice.is_empty() else "nobody"])
		return twice
	await t.create_timer(6.0).timeout  # (the flight fallen in before the captain)
	var during: Array = list.call("in the ceremony")
	if "--dup-prime" in OS.get_cmdline_user_args():  # (a sortie picked while it runs: its wingmates called to the briefing room)
		_seat_mates()
		await t.create_timer(1.0).timeout
		during += list.call("a sortie picked in the ceremony")
	var waited := 0.0
	while get_node_or_null("AwardsCeremony") != null and waited < 120.0:
		await t.create_timer(1.0).timeout
		waited += 1.0
	await t.create_timer(4.0).timeout  # (the roster's checks after it)
	var after: Array = list.call("after it")
	print("DUP TEST %s (ceremony %s)" % ["PASS" if during.is_empty() and after.is_empty() else "FAIL", "over" if get_node_or_null("AwardsCeremony") == null else "STILL ON"])
	Engine.time_scale = 1.0
	t.quit()


## --reclaim-test=<shots dir> (test saves): the roster's AI pilots hold rooms of their own (Pilots.house_roster); a
## sealed room's door offers E CLEAR OUT, which frees it and makes it hers (the Developer 2026-11-02, notes 15/16).
func _reclaim_test(dir: String) -> void:
	var t := get_tree()
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "look": {}}
	for k in quarters.bedrooms:
		print("RECLAIM TEST %s" % quarters.title(k))
	Pilots.server["rooms"]["1"] = {"pilot": "Hikari Mori", "id": "qt-dead", "state": "sealed"}
	quarters.refresh()
	her.position = quarters._outside(quarters.bedrooms[1]) + Vector3(0.3, 0, 0.6)
	await t.create_timer(1.2).timeout
	print("RECLAIM TEST at the sealed door, prompt: %s" % _prompt.text)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/reclaim_1_sealed.png" % dir)
	_use("reclaim")
	await t.create_timer(1.2).timeout
	print("RECLAIM TEST after E: %s, mine=%s, door locked=%s, memorial=%s" % [quarters.title(1), quarters.mine(1), quarters.bedrooms[1].doors[0]["locked"], quarters._memorials.has(1)])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/reclaim_2_cleared.png" % dir)
	t.quit()


## --wall-prompt-test (test saves; a player's report on 0.7.8, "E Sit down" through the wall): every spot of open
## floor with a free chair of another room within SIT_REACH through the wall; she's stood at each, the prompt printed
## (none wanted) and E pressed (she mustn't end up sat through the wall); then each chair from its own room's floor,
## after a long prompt: "Sit down", the label no wider than its text, and E sits her. Then "Talk to" with a stand-in
## pilot: in her room, across an open doorway, through the wall, sat in a chair in a wall's band.
func _wall_prompt_test() -> void:
	var t := get_tree()
	await t.create_timer(1.0).timeout
	var near := {}  # seat index -> [spot, her room's name]
	for ir in rooms:
		var sz: Array = ir.data["size"]
		for xi in int(float(sz[0]) / 0.2):
			for zi in int(float(sz[1]) / 0.2):
				var p := ir.position + Vector3(xi * 0.2 + 0.1, 0, zi * 0.2 + 0.1)
				if _room_at(p) != ir or not _walkable(p):
					continue
				var own := false  # (a chair of her own room in reach too: not a test of the wall)
				var through := -1
				for i in _seats.size():
					if Vector2(p.x - (_seats[i][0] as Vector3).x, p.z - (_seats[i][0] as Vector3).z).length() < SIT_REACH:
						if _seats[i][2] == ir:
							own = true
						elif not near.has(i) and not _seat_owner.has(i):
							through = i
				if through >= 0 and not own:
					near[through] = [p, String(ir.data["name"])]
	print("WALL PROMPT TEST %d chairs within reach through a wall" % near.size())
	var bad := 0
	var n := 0
	for i in near:
		var item := String((_seats[i][3] as Node).get_meta("item", "")) if _seats[i][3] is Node else ""
		her.position = near[i][0]
		await t.create_timer(0.3).timeout
		var shown := _prompt.text.replace("\n", " / ") if _prompt.visible else "none"
		var sat_in := "-"
		if _opts.is_empty() or String(_opts[_opt_i][0]) == "sit":  # (E as the key does it; not on a door or someone to talk to)
			var ev := InputEventKey.new()
			ev.physical_keycode = KEY_E
			ev.pressed = true
			_unhandled_input(ev)
			sat_in = String((_seats[seat][2] as IsoRoom).data["name"]) if seat >= 0 else "-"
		if seat >= 0:
			_sit_toggle()
		if "Sit down" in shown or sat_in != "-":
			bad += 1
		if n < 8:
			print("WALL PROMPT TEST in %s at (%.1f, %.1f), %s's %s %d behind the wall: prompt '%s' (label %d px wide, its text %d), E sat her in: %s" % [near[i][1],
				her.position.x, her.position.z, String((_seats[i][2] as IsoRoom).data["name"]), item if item != "" else "chair", i, shown,
				_prompt.size.x, _prompt.get_combined_minimum_size().x, sat_in])
		n += 1
	var off := _seats.size()  # (every chair is in the room _room_at finds at it: sat in when stood on, as the intro does)
	for i in _seats.size():
		if _room_at(_seats[i][0]) != _seats[i][2]:
			print("WALL PROMPT TEST chair %d of %s is in %s by _room_at" % [i, String((_seats[i][2] as IsoRoom).data["name"]), _room_at(_seats[i][0])])
		else:
			off -= 1
	var good := 0  # (the same chairs from in front of them, in their own room, after a long prompt: still sat in)
	var lone := 0
	for i in near:
		_prompt.text = "E  QUARTERS 05: ANOTHER PILOT'S ROOM."
		_prompt.visible = true
		await t.process_frame
		var was := _prompt.size.x
		var sp: Vector3 = _seats[i][0]
		var spot := Vector3.INF  # (the nearest open floor of the chair's own room)
		for xi in range(-9, 10):
			for zi in range(-9, 10):
				var p := Vector3(sp.x + xi * 0.1, 0, sp.z + zi * 0.1)
				var k := Vector2i(((Vector2(p.x, p.z) - _nav_o) / NAV_CELL).floor())
				if _room_at(p) == _seats[i][2] and _walkable(p) and _nav.is_in_boundsv(k) and not _nav.is_point_solid(k) \
						and Vector2(p.x - sp.x, p.z - sp.z).length() < minf(SIT_REACH - 0.05, Vector2(spot.x - sp.x, spot.z - sp.z).length()):
					spot = p
		if spot == Vector3.INF:  # (only ever reached through the wall: a bed's place against it)
			lone += 1
			print("WALL PROMPT TEST chair %d of %s %s (%s): no open floor of its own room within reach" % [i, String((_seats[i][2] as IsoRoom).data["name"]), sp, (_seats[i][3] as Node).name if _seats[i][3] is Node else "-"])
			continue
		her.position = spot
		await t.create_timer(0.3).timeout
		var shown := _prompt.text.replace("\n", " / ") if _prompt.visible else "none"
		var wide := "label %d px wide after a %d px one, its text %d" % [_prompt.size.x, was, _prompt.get_combined_minimum_size().x]
		var fits := absf(_prompt.size.x - _prompt.get_combined_minimum_size().x) < 1.0
		var stood := her.position
		var e2 := InputEventKey.new()
		e2.physical_keycode = KEY_E
		e2.pressed = true
		_opt_i = maxi(_opts.find_custom(func(o): return String(o[0]) == "sit"), 0)
		_unhandled_input(e2)
		var ok: bool = seat >= 0 and _seats[seat][2] == _seats[i][2]
		if seat >= 0:
			_sit_toggle()
		var fine := ok and "Sit down" in shown and fits
		good += 1 if fine else 0
		if not fine or good == 1:
			print("WALL PROMPT TEST in front of chair %d in %s at %s (%.2f m off; her room %s, panel %s, hidden %s, owner %s): prompt '%s' (%s), E sat her in it: %s" % [i,
				String((_seats[i][2] as IsoRoom).data["name"]), stood, Vector2(stood.x - (_seats[i][0] as Vector3).x, stood.z - (_seats[i][0] as Vector3).z).length(),
				String(_room_at(stood).data["name"]) if _room_at(stood) else "-", panel, hidden, _seat_owner.has(i), shown, wide, ok])
	var seats_ok := bad == 0 and good + lone == near.size() and off == 0
	print("WALL PROMPT TEST seats %s (%d of %d spots offered a seat through the wall; %d of %d chairs sat in from their own room, %d with none of its floor in reach; %d chairs out of their room)" % [
		"PASS" if seats_ok else "FAIL", bad, near.size(), good, near.size(), lone, off])
	# Talk to (the Developer 2026-12-19: "talk to should stop through walls"): a stand-in pilot 0.9 m off in her room
	# (wanted), across an open doorway and through the wall beside it (not: a room she isn't in is dark, its people
	# not drawn, and E only talks to someone drawn), sat in a chair in a wall's band of her room (wanted)
	var tw := add_walker(LOOK.duplicate(), "WALLTEST", "walltest")
	var cases := []  # [what, her spot, its spot, its chair or -1, wanted]
	for ir in rooms:
		for dd in ir.doors:
			if bool(dd["locked"]) or not cases.is_empty():
				continue
			var c: Vector3 = ir.position + (dd["centre"] as Vector3)
			var nv := Vector3(1, 0, 0) if int(dd["yaw"]) == 90 else Vector3(0, 0, 1)
			var a0 := c - nv * 0.45
			var b0 := c + nv * 0.45
			if _room_at(a0) == null or _room_at(b0) == null or _room_at(a0) == _room_at(b0) or not _walkable(a0) or not _walkable(b0):
				continue
			for s in [1.3, -1.3, 1.6, -1.6]:
				var a: Vector3 = a0 + Vector3(nv.z, 0, nv.x) * s
				var b: Vector3 = b0 + Vector3(nv.z, 0, nv.x) * s
				if cases.is_empty() and _walkable(a) and _walkable(b) and _room_at(a) == _room_at(a0) and _room_at(b) == _room_at(b0):
					var nm := "%s / %s" % [_room_at(a0).data["name"], _room_at(b0).data["name"]]
					cases.append(["in her own room (%s)" % _room_at(a0).data["name"], a0, a0 + (a - a0) * (0.9 / absf(s)), -1, true])
					cases.append(["across the open doorway " + nm, a0, b0, -1, false])
					cases.append(["through the wall %.1f m along from it" % s, a, b, -1, false])
	for i in _seats.size():  # (a chair in a wall's band, out of her floor: its sitter talked to from her room)
		if cases.size() > 3 or _seat_owner.has(i) or _walkable(_seats[i][0]):
			continue
		var sp: Vector3 = _seats[i][0]
		for o: Vector3 in [Vector3(0.8, 0, 0), Vector3(-0.8, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8), Vector3(0.6, 0, 0.6), Vector3(-0.6, 0, 0.6), Vector3(0.6, 0, -0.6), Vector3(-0.6, 0, -0.6)]:
			var p := Vector3(sp.x, 0, sp.z) + o
			if cases.size() < 4 and _walkable(p) and _room_at(p) == _seats[i][2]:
				cases.append(["by a chair in the wall's band of %s (%s)" % [(_seats[i][2] as IsoRoom).data["name"], (_seats[i][3] as Node).name if _seats[i][3] is Node else "-"], p, sp, i, true])
	var talk_bad := 0
	for cs in cases:
		if int(cs[3]) >= 0:
			seat_walker(tw, int(cs[3]), false)
		else:
			tw.position = cs[2]
		her.position = cs[1]
		await t.create_timer(0.3).timeout
		var shown := _prompt.text.replace("\n", " / ") if _prompt.visible else "none"
		var pick := String(_opts[_opt_i][1]) if _opt_i < _opts.size() else "(no choice: sits, if a chair's in reach)"
		var got := _talk_to == tw
		talk_bad += 0 if got == bool(cs[4]) else 1
		print("WALL PROMPT TEST talk %s: her at (%.2f, %.2f), the pilot at (%.2f, %.2f) %.2f m, drawn %s: prompt '%s', E: %s -> %s" % [cs[0], her.position.x, her.position.z,
			tw.position.x, tw.position.z, Vector2(tw.position.x - her.position.x, tw.position.z - her.position.z).length(), tw.visible, shown, pick,
			"ok" if got == bool(cs[4]) else "WRONG"])
	var talk_ok := talk_bad == 0 and cases.size() == 4
	print("WALL PROMPT TEST talk %s (%d of %d cases wrong)" % ["PASS" if talk_ok else "FAIL", talk_bad, cases.size()])
	print("WALL PROMPT TEST %s" % ("PASS" if seats_ok and talk_ok else "FAIL"))
	t.quit()


## --quarters-test=<shots dir> (test saves): a test pilot; quarters 03 sealed, 05 another pilot's; claim 02, its door,
## the corridor's names; edit mode: the desk moved and turned, the shelf stored, the layout saved and read back.
func _quarters_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "look": {}}
	Pilots.server["rooms"]["3"] = {"pilot": "Hikari Mori", "id": "qt-dead", "state": "sealed"}
	Pilots.server["rooms"]["5"] = {"pilot": "Ren Kato", "id": "qt-other", "state": "claimed"}
	quarters.refresh()
	her.position = Vector3(38.0, 0, 2.5)  # (the hub's wing 1 corridor, before quarters 02-03)
	await t.create_timer(1.5).timeout
	await shot.call("q1_corridor")
	print("QUARTERS TEST memorial at quarters 03: %s" % (quarters._memorials.has(3) and (quarters._memorials[3] as Node3D).visible))
	print("QUARTERS TEST doors: 2 locked=%s 3 locked=%s 5 locked=%s" % [quarters.bedrooms[2].doors[0]["locked"], quarters.bedrooms[3].doors[0]["locked"], quarters.bedrooms[5].doors[0]["locked"]])
	her.position = Vector3(34.3, 0, -3.0)  # (in quarters 02, by the desk)
	await t.create_timer(1.0).timeout
	print("QUARTERS TEST in room %d, prompt: %s" % [quarters.room_here(), _prompt.text])
	quarters.claim(2)
	await t.create_timer(0.6).timeout
	print("QUARTERS TEST claimed: mine(2)=%s record=%s" % [quarters.mine(2), Pilots.server["rooms"].get("2")])
	quarters.save["owned"].append("croaka")
	quarters._cycle(1)  # (the wall's second place: the next poster you own)
	quarters._cycle(3)
	print("QUARTERS TEST the wall: %s, frames shown %d" % [str(quarters._wall_list()), quarters._frames.filter(func(f): return (f[0] as Node3D).visible).size()])
	her.position = Vector3(34.6, 0, -2.6)
	await t.create_timer(0.6).timeout
	await shot.call("q2_room")
	quarters.toggle_edit()
	var ir: IsoRoom = quarters.bedrooms[2]
	var desk: Node3D
	var shelf: Node3D
	for n in ir.props:
		if n.get_meta("item", "") == "desk":
			desk = n
		elif n.get_meta("item", "") == "shelf":
			shelf = n
	desk.position = Vector3(3.4, 0, 3.2)
	desk.rotation.y = PI
	print("QUARTERS TEST desk fits at the south west: %s" % quarters._fits(desk))
	refit_prop(desk)
	quarters._store(shelf, true)
	refit_prop(shelf)
	quarters.toggle_edit()
	await t.create_timer(0.8).timeout
	await shot.call("q3_rearranged")
	var tn := TsfNet.new()  # (the desk's computer: the COMMISSARY, its notes whole)
	tn.shop = quarters
	_ui.add_child(tn)
	await t.create_timer(4.0).timeout
	if "--quarters-docs" in OS.get_cmdline_user_args():  # (every document in the archive, one picture each; before FIREFLIES first, those that differ)
		var ids := func() -> Array: return TsfNet.entries().map(func(e): return String(e["id"]))
		Pilots.server.erase(LoungeCast.DONE_KEY)
		var early: Array = ids.call()
		print("QUARTERS TEST docs before FIREFLIES: %d, base_hotaru listed=%s, opens=%s" % [early.size(),
			tn.folder_items("base").any(func(it): return it["id"] == "base_hotaru"), tn.open_entry("base_hotaru") != null])
		for id in ["base_hall", "per_kuze"]:
			tn.open_entry(id)
			await t.create_timer(0.4).timeout
			await shot.call("early_" + id)
		tn.open_folder("base")
		await t.create_timer(0.3).timeout
		await shot.call("early_folder")
		Pilots.server[LoungeCast.DONE_KEY] = {LoungeCast.MISSION: "test"}
		tn._items_cache.clear()
		print("QUARTERS TEST docs after: %d, base_hotaru listed=%s" % [ids.call().size(), tn.folder_items("base").any(func(it): return it["id"] == "base_hotaru")])
		for id in ids.call() + ["per:me", "lore:1:WEAPONS AND SAFETIES"]:
			var dw := tn.open_entry(id)
			await t.create_timer(0.4).timeout
			await shot.call("doc_" + String(id).validate_filename().replace(" ", "_"))
			if id in ["base_hotaru", "tsf_overview", "tsf_type77", "tsf_type89", "tsf_type94", "tsf_type87"]:  # (the long ones: their ends too)
				dw.scroll = maxf(0.0, dw.content_h - dw.client.size.y)
				dw.client.queue_redraw()
				await t.create_timer(0.2).timeout
				await shot.call("end_" + String(id))
			tn._close(dw)
		t.quit()
		return
	tn.open_shop()
	await t.create_timer(0.6).timeout
	await shot.call("q4_commissary")
	tn.shop_tab("CLOTHING")
	await t.create_timer(0.3).timeout
	await shot.call("q5_clothing")
	var had := quarters.shop_credits()
	print("QUARTERS TEST clothing: bought=%s credits %d -> %d owned=%s, again=%s" % [quarters.shop_buy("cos:hat_cowboy"), had, quarters.shop_credits(),
		Cosmetics.owned("hat_cowboy"), quarters.shop_buy("cos:hat_cowboy")])
	quarters.save["credits"] = 50
	print("QUARTERS TEST clothing: 50 credits, the aviators refused=%s, still 50=%s" % [not quarters.shop_buy("cos:eye_aviators"), quarters.shop_credits() == 50])
	quarters.save["credits"] = had - Cosmetics.price("hat_cowboy")
	tn.refresh_shop()
	await t.create_timer(0.3).timeout
	await shot.call("q6_clothing_bought")
	var rg := RandomNumberGenerator.new()
	var kinds := {}
	for tier in Cosmetics.ROLL_TIERS:
		for i in 200:
			for e in Cosmetics.roll(tier, MissionStatus.VICTORY, rg, {"none": true}):
				kinds[e["kind"]] = int(kinds.get(e["kind"], 0)) + 1
	print("QUARTERS TEST 1000 victories' rewards: %s" % kinds)
	tn.queue_free()
	print("QUARTERS TEST saved layout: %s" % JSON.stringify(quarters.save.get("iso", {})))
	t.quit()


## --follow-test=<shots dir> (test saves; with --follow-visit=<s>): dating the first roster pilot about, "come with me",
## she walks behind you into your claimed room, sits a while, then heads back.
func _follow_test(dir: String) -> void:
	var t := get_tree()
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	Pilots.me = {"name": "Aoi Saeki", "id": "qt-me", "callsign": "TESTER", "rank": "2nd Lt.", "look": {}}
	await t.create_timer(1.5).timeout
	var w: IsoWalker = roster.npcs.values().filter(func(x): return not (x.get_meta("member", {"zero": ""}) as Dictionary).has("zero"))[0]
	var c := PilotGen.chat_id(w.get_meta("member", {}))
	Romance._set_mine(c, "dating")
	her.position = w.position + Vector3(1.0, 0, 0.6)
	await t.create_timer(0.5).timeout
	print("FOLLOW TEST dating %s: %s, can_start: '%s', current(): %s" % [c, Romance.stage_with(c), follow.can_start(c), LoungeFollow.current() == follow])
	print("FOLLOW TEST start: %s" % follow.start(c))
	quarters.claim(2)
	for p in [at_room("bedroom2", Vector3(2.0, 0, 4.2))]:  # (into my room, by its door)
		var path := nav_path(her.position, p)
		for q in path:
			while Vector2(her.position.x - q.x, her.position.z - q.z).length() > 0.05:
				var dv: Vector3 = q - her.position
				dv.y = 0
				her.position += dv.normalized() * minf(dv.length(), RUN_SPEED * 0.016)
				await t.process_frame
	await t.create_timer(9.0).timeout
	var on := String((_seats[follow._visit_seat][3] as Node).get_meta("item", "?")) if follow._visit_seat >= 0 and _seats[follow._visit_seat][3] != null else "none"
	for i in _seats.size():  # (the bed's places: which look at a wall)
		if _seats[i][2] == quarters.bedrooms[2] and _seats[i][3] != null and String((_seats[i][3] as Node).get_meta("item", "")) == "bed":
			print("FOLLOW TEST bed place %d: faces a wall %s" % [i, seat_faces_wall(i)])
	print("FOLLOW TEST in my room: mode %s, her room %s, sat on the %s (%s)" % [follow.mode, String(room_of(w.position).data["name"]) if room_of(w.position) else "?", on, "PASS" if on == "bed" and not seat_faces_wall(follow._visit_seat) else "FAIL"])
	her.position = w.position + (her.position - w.position).normalized() * 1.0  # (beside her: E talks to her, not the furniture)
	await t.create_timer(0.3).timeout
	print("FOLLOW TEST the prompt by her: '%s' (%s)" % [_prompt.text, "PASS" if _prompt.visible and _prompt.text.begins_with("E  Talk") else "FAIL"])
	await shot.call("f1_visit")
	await t.create_timer(float(follow.left) + 1.5).timeout
	print("FOLLOW TEST after the visit: following %s, back in the roster %s" % [follow.cid, roster.npcs.has(w.id)])
	t.quit()
