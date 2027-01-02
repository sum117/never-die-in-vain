class_name Set4Figure
extends Node3D
## THE SET 4 PILOT OUT OF THE MACHINE (the Developer 2026-11-02: "now we have proper 3d models, can these guys be used
## for the loading/unloading TSF scenes?"): the lobby's Meshy pilot (Set4Pilot) at full size in the world, in the
## hardsuit, for the boarding and getting out (Embark, BoardingB's rider), the hangar's rookies on their hoists
## (HangarBase) and another player boarding or on foot (RemotePilot). Dog and Frog in their one flight suit.
## The same surface as PilotFigure for those callers: `anim` ("auto": idle / walk / run from how it's moved; "idle",
## "walk", "run", "climb", "ride", "hold": stood still, feet together, a hand up on a pole), `footsteps`, origin at the feet, facing -Z. `phase` (0..1) puts a one-shot clip
## (the climb) where the caller's timeline is; < 0 plays it by its own clock.
## The pack's clips (Set4Pilot's conversions): Idle / Walk / Jog_Fwd, ual2 ClimbUp_1m over the sill (backwards on the
## way out), Idle_Torch on the stirrup (the hand up on the cable). Since 2026-11-19 (the Developer: "use the newer model") also
## the drag-out (BreachScene), the soldier-cam, the flight recorder's replays and the ejected (LastResort.figure_node): "squirm"
## (SQUIRM, slowed as squirm_k falls), "dead" (DEAD) "sit" (SIT) and lose() (a limb bitten off).
## --old-figure: PilotFigure everywhere, as before.

const HEIGHT_F := 1.56  # m
const HEIGHT_M := 1.65
const WALK_V := 1.4  # m/s the walk clip's stride matches at full size (faster or slower: the clip sped up or slowed)
const JOG_V := 3.6
const RUN_AT := 3.4  # m/s ("auto": jog above this, walk above WALK_AT)
const WALK_AT := 0.35
const CLIMB := "ual2/ClimbUp_1m"
const RIDE := "Idle_Torch"  # (one hand up: on the cable)
const SQUIRM := "ual2/LiftAir_Idle"  # (held up in a BETA's grip, flailing: the replays' drag-out)
const DEAD := "Death01"  # (limp: the clip once, held on its last frame)
const SIT := "Sitting_Idle"
const STEP_WALK := 0.72  # m between footfalls
const STEP_RUN := 1.15
## The head and hair out in the world, of the lobby's (the Developer 2026-11-02: "in the lobby it looks good, but in the
## real world it does look oversized ... the top down iso lobby view needed a larger head"): the Head bone scaled after
## the clips (HeadScale), so the hair, skinned to it, goes with it. --head-scale=<k> to try others.
const HEAD_K := 0.85  # (the Developer 2026-11-02: "try 85%")

var anim := "auto"
var footsteps := false
var phase := -1.0
var height := HEIGHT_F
var s4: Set4Pilot
var _last := Vector3.INF
var _spd := 0.0
var _stride := 0.0
var _climb := ""
var _ride := ""
var _hold_up := ""  # (the ride clip's upper body alone, over the idle's legs: "hold")
var _squirm := ""
var _dead := ""
var _sit := ""
var squirm_k := 1.0  # "squirm": the fight left in them (1 .. 0: the clip slows to a stop)
var squirm_seed := randf() * 100.0  # (PilotFigure.squirm_effort's: the drag-out twists the whole body by it)
var _limbs: LimbScale
var head_k := HEAD_K:
	set(v):
		head_k = v
		if _hs != null:
			_hs.k = v
var _hs: HeadScale


## The Head bone's scale, set each frame after the AnimationPlayer has posed the skeleton.
class HeadScale extends SkeletonModifier3D:
	var k := 1.0
	var bone := -1

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if bone < 0:
			bone = sk.find_bone("Head")
		if bone >= 0:
			sk.set_bone_pose_scale(bone, Vector3.ONE * k)


## The limbs bitten off (lose): their bones scaled to nothing, after the clips have posed the skeleton.
class LimbScale extends SkeletonModifier3D:
	var gone: Array[int] = []

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		for b in gone:
			sk.set_bone_pose_scale(b, Vector3.ONE * 0.001)


const LIMB_BONE := {"arm_l": "upperarm_l", "arm_r": "upperarm_r", "leg_l": "thigh_l", "leg_r": "thigh_r"}


## A part bitten off (BreachScene: arm_l/r, leg_l/r), as PilotFigure.lose: the limb from the shoulder / hip gone.
func lose(part: String) -> void:
	if _limbs == null or not LIMB_BONE.has(part):
		return
	var b := _limbs.get_skeleton().find_bone(LIMB_BONE[part]) if _limbs.get_skeleton() != null else -1
	if b >= 0 and b not in _limbs.gone:
		_limbs.gone.append(b)


## Built ahead, at the mission's load (main, after the wing): a figure for each look that will need one, held (out of the
## tree) for the mission so its model and its clips' retargets stay loaded. The first figure built mid-fight (a wingman's
## eject, a drag-out) cost 0.4 - 2.7 s in one tick (the Developer 2026-11-19 player-debug 22-53-17 #1/#2: "fps hitch").
static var _warm: Array = []


static func warm(looks: Array) -> int:
	var held := []  # (request's worker loads, collected: held till the figures are built from them)
	for p in _pending:
		held.append(ResourceLoader.load_threaded_get(p))
	_pending.clear()
	for f in _warm:
		if is_instance_valid(f):
			f.free()
	_warm.clear()
	_warm_keys.clear()
	warm_more(looks)
	held.clear()
	return _warm.size()


## More figures built ahead, kept with warm()'s (none cleared): the pilots that join after the wing's warm-up, the
## other flights (OtherWing.setup, still at the load). A SHIDEN pilot's eject mid-fight built its figure from disk:
## 426 ms in one tick (the Developer 2026-12-06 player-debug 12-55-27 #4: "huge hitch there what happened").
static var _warm_keys := {}
static func warm_more(looks: Array) -> int:
	Crash.at_quit(_let_go)
	var n := 0
	for look in looks:
		if not wears(look):
			continue
		var key := model_of(look) + "|" + str(look.get("hair_style", "")) + "|" + str(look.get("set4_hair", "")) + "|" + str(look.get("hair_part", "")) + "|" + Set4Pilot.OUTFIT.suit(look, model_of(look))
		if _warm_keys.has(key):
			continue
		_warm_keys[key] = true
		var f := Set4Figure.new()
		f.setup(look)
		_warm.append(f)
		n += 1
	return n


## The game closing: the held figures freed (they're out of the tree, nothing else would: Crash.at_quit).
static func _let_go() -> void:
	for f in _warm:
		if is_instance_valid(f):
			f.free()
	_warm.clear()
	_warm_keys.clear()


## The models warm() will build from, read from disk on a worker thread now (main.gd: as soon as the wing is
## known, collected after the cockpit's built): ~0.45 s a model off the load's main thread. The same files load()
## would read; warm() waits for any still loading.
static var _pending := PackedStringArray()
static func request(looks: Array) -> void:
	_pending.clear()
	if DisplayServer.get_name() == "headless":  # (the dummy renderer's textures and meshes aren't safe to make on two threads: a test's
		return  # load now and then lost one, 2026-12-11; warm() reads them itself)
	Cosmetics.ahead = _ask  # (a mod's clothes, not opened yet: here on this thread it would hold the mission)
	for look in looks:
		if wears(look):
			_ask(model_of(look))
			_ask(Set4Pilot.OUTFIT.suit(look, model_of(look)))
	Cosmetics.ahead = Callable()


static func _ask(p: String) -> void:
	if not p in _pending and not ResourceLoader.has_cached(p) and ResourceLoader.exists(p) and ResourceLoader.load_threaded_request(p, "PackedScene") == OK:
		_pending.append(p)


## The figure for a look: a Set4Figure where there's a set 4 model for it, else PilotFigure's.
static func make(look: Dictionary = {}) -> Node3D:
	if not wears(look):
		return PilotFigure.make(look)
	var f := Set4Figure.new()
	f.setup(look)
	return f


static func wears(look: Dictionary) -> bool:
	return Set4Pilot.on() and "--old-figure" not in OS.get_cmdline_user_args() \
		and (Chibi.head_of(look) in ["human", "doge", "frog"] or CustomPilots.of(look) != "")


## The model a look boards in: the pets' own, else the look's hardsuit (the named cast by their lobby look, as
## ChibiLobby.set4_model; never the coat or a uniform: they're climbing into a TSF).
static func model_of(look: Dictionary) -> String:
	var own := CustomPilots.path_of(look)  # (a player's own character in their place: scripts/custom_pilots.gd)
	if own != "":
		return own
	var h := Chibi.head_of(look)
	if h in Set4Pilot.PETS:
		return Set4Pilot.DIR + String(Set4Pilot.PETS[h])
	var named: Dictionary = Set4Pilot.NAMED_LOOKS
	var lk: Dictionary = named.get(String(look.get("head_row", "")), look)
	return Set4Pilot.HAIR.model(lk, Set4Pilot.path_for(lk, "hardsuit"))


func setup(look: Dictionary) -> void:
	s4 = Set4Pilot.new()
	add_child(s4)
	s4.build(model_of(look))
	var own := CustomPilots.of(look) != ""  # (as their maker made them: no skin, eyes or hair colours, the head its own size)
	var male := String(look.get("body", "female")) == "male" or Chibi.head_of(look) != "human"
	height = HEIGHT_M if male else HEIGHT_F
	s4.scale *= height / Set4Pilot.HEIGHT
	if Chibi.head_of(look) == "human" and not own:
		s4.set_skin(Chibi.SKIN_TONES[clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)])
		if look.has("eyes"):
			s4.set_eyes(Chibi._col(look["eyes"], Color("#c9862a")))
		if look.has("suit"):
			s4.set_suit(Chibi._col(look["suit"], Color("#c8322e")))
		var hc := Set4Pilot.hair_tint_of(look)  # (Zero wing's own hair, a generated pilot's portrait's)
		if hc != "":
			s4.set_hair_tint(Color(hc))
	s4.wear(look)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--head-scale="):
			head_k = float(a.substr(13))
	_hs = HeadScale.new()
	if own:
		head_k = 1.0
	_hs.k = head_k
	s4.model.find_children("*", "Skeleton3D", true, false)[0].add_child(_hs)
	_limbs = LimbScale.new()
	s4.model.find_children("*", "Skeleton3D", true, false)[0].add_child(_limbs)
	_climb = s4.pack_clip(CLIMB, false)
	_ride = s4.pack_clip(RIDE)
	_hold_up = s4.pack_clip(RIDE, true, true)
	_squirm = s4.pack_clip(SQUIRM)
	_dead = s4.pack_clip(DEAD, false)
	_sit = s4.pack_clip(SIT)


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		_last = Vector3.INF
		return
	var gp := global_position
	var moved := 0.0
	if _last != Vector3.INF:
		moved = Vector2(gp.x - _last.x, gp.z - _last.z).length()
		if moved > 20.0 * maxf(dt, 0.001):
			moved = 0.0  # (a teleport or the origin shift)
	_last = gp
	_spd = lerpf(_spd, moved / maxf(dt, 0.001), minf(dt * 8.0, 1.0))
	var mode := anim
	if mode == "auto":
		mode = "run" if _spd > RUN_AT else ("walk" if _spd > WALK_AT else "idle")
	var ap := s4.ap
	if mode != "hold" and _hold_up != "" and s4.ap_up.assigned_animation == _hold_up:
		s4.ap_up.stop()
	match mode:
		"walk", "run":
			var run := mode == "run"
			_play("jog_fwd" if run else "walk", 0.2)
			ap.speed_scale = clampf(_spd / (JOG_V if run else WALK_V), 0.6, 1.6) if _spd > 0.05 else 1.0
			_stride += moved
			if footsteps and _stride > (STEP_RUN if run else STEP_WALK):
				_stride = 0.0
				var cam := get_viewport().get_camera_3d()
				if cam != null:
					var d := gp.distance_to(cam.global_position)
					if d < PilotFigure.STEP_HEAR_M:
						PilotFigure.step_sound(gp + Game.origin, run, d)
		"climb":
			_play(_climb, 0.1)
			if phase >= 0.0:  # (the caller's timeline: 0 at the stirrup, 1 in the seat; reversed on the way out)
				ap.speed_scale = 0.0
				ap.seek(clampf(phase, 0.0, 1.0) * ap.current_animation_length, true)
			else:
				ap.speed_scale = 1.0
		"squirm":
			_play(_squirm, 0.2)
			ap.speed_scale = clampf(squirm_k, 0.0, 1.0)
		"dead":
			_play(_dead, 0.3)
			ap.speed_scale = 1.0
		"sit":
			_play(_sit, 0.3)
			ap.speed_scale = 1.0
		"ride":
			_play(_ride, 0.25)
			ap.speed_scale = 1.0
		"hold":  # (on the boarding pole, the Developer 2026-11-17: facing it, a hand on it, both feet on its plates: the ride's stagger left out)
			_play("idle", 0.25)
			ap.speed_scale = 1.0
			if _hold_up != "" and s4.ap_up.assigned_animation != _hold_up:
				s4.ap_up.play(_hold_up, 0.25)
		_:
			_play("idle", 0.25)
			ap.speed_scale = 1.0


func _play(clip: String, blend: float) -> void:
	if clip != "" and s4.ap.assigned_animation != clip:
		s4.ap.play(clip, blend)
