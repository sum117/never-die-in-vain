class_name Funeral3D
extends CanvasLayer
## FIREFLIES' FUNERAL IN THE BASE'S 3D STYLE (the Developer 2026-11-06: "Start work on the funeral scene ported over to our
## new lobby style i.e. fully 3d characters. You have a gun pack for the soldiers to shoot, create a suitable outdoor area
## and port the funeral scene best you can"). The same funeral as scripts/funeral.gd (kept behind --old-funeral, and the
## home of its words: CAPTIONS, NAME_MARKS, NAMES, the takes, the timings): the same sequence, the same audio, the same
## hooks (Story's "funeral" cue, Story.funeral_done, funeral_scene.gd), now in a real 3D world of its own under a
## fixed camera (orthographic, 30 degrees down as the lobby's, facing north; half-res hard pixels):
##   * THE GROUND (tools/blender/funeral_ground.py, tools/blender/iso_kit.py funeral_*): the painted parade ground as
##     pieces: apron, dark strip, dais, flag at half mast, hangars, tower, wire, wet grass, bare trees.
##   * THE PEOPLE (FuneralFigure, the lobby's set 4 models): Col. Kuze at the lectern, Lt. Gen. Arisaka in his peaked cap,
##     the honour guard and the soldiers from the line as the generic army private (male_soldier), Capt. Kurenai in her coat and Zero wing in their hardsuits, the CP staff in uniform.
##   * THE VOLLEY: the guard's rifles (the Quaternius pack's, tools/blender/funeral_rifle.py) through the drill's clips
##     (tools/blender/drill_anims.py): port, present, aim, each rifle's own kick, flash and smoke at its own moment.
## Lives in its own SubViewport (own_world_3d), so nothing of the mission shows through or lights it; the mission's 3D view is
## switched off underneath, as the old one's. Tests: --shots=<dir> as the old one's, --funeral-t=<s> starts s seconds in
## (the plan's poses caught up, silent until then).

const F := preload("res://scripts/funeral.gd")
const SKIP_AFTER := 4.0
const SHRINK := 2  # (the style guide's half-res world, scaled up 2x by nearest neighbour)
const GROUND := "res://assets/funeral/ground.glb"
const FLAG := "res://assets/funeral/flag.glb"
const PLATE := "res://assets/funeral/name_plate.glb"
const FLAG_SHADER := preload("res://shaders/funeral_flag.gdshader")
const DAIS := 0.46  # m: the dais's top
## Where each coffin lies (F.COFFINS' order): metres, the lectern at the origin, the column south of it (+z)
## (a row 4 m on: under the north-facing camera a coffin hides the ground behind it, and the plate at its foot must clear the next)
const COFFINS := [Vector2(0, 3.4), Vector2(-1.55, 7.4), Vector2(0, 7.4), Vector2(-1.55, 11.4), Vector2(0, 11.4), Vector2(1.55, 11.4),
	Vector2(0, 15.4), Vector2(1.55, 7.4)]
const COFFIN_TURN := 90.0  # (the prop's long axis, turned onto the column)
const LECTERN_AT := Vector3(0, DAIS, 0.0)
const KUZE_AT := Vector3(0, DAIS, -0.5)
const GENERAL_AT := Vector3(-5.0, 0.03, 1.9)
const SERGEANT_AT := Vector3(-6.3, 0.03, 2.8)
const GUARD_X := 4.4
const GUARD_Z0 := 4.6
const GUARD_DZ := 2.7
const MOURNERS_Z := 19.0
const SOLDIERS_Z := 20.6
## The camera: the base's pitch, orthographic
const CAM_ROT := Vector3(-30.0, 0.0, 0.0)  # (facing north, the Developer 2026-11-06: the column straight up the screen to the lectern, as the old painting)
const CAM_BACK := 90.0
const SOLDIER := "male_soldier_rigged.glb"  # (the generic army private: helmet, fatigues, webbing; the Developer 2026-11-02: "can be used for shooting squad scenes")
const CAPPED := "mu_cap"  # (the body's hat hair, under the General's peaked cap)
## [where, its yaw (degrees)]: the buildings and things round the ground (assets/iso/props/funeral_*)
const PROPS := [["funeral_hangar", Vector3(-11.0, 0, -18.5), 0.0], ["funeral_hangar", Vector3(11.0, 0, -18.5), 0.0],
	["funeral_tower", Vector3(0.0, 0, -19.0), 0.0],
	["funeral_tree", Vector3(-22.0, 0, 4.0), 0.0], ["funeral_tree", Vector3(21.0, 0, 7.5), 130.0], ["funeral_tree", Vector3(-20.0, 0, 15.0), 240.0],
	["funeral_tree", Vector3(24.0, 0, 21.0), 60.0], ["funeral_tree", Vector3(-30.0, 0, -6.0), 300.0], ["funeral_tree", Vector3(31.0, 0, -4.0), 15.0],
	["funeral_tree", Vector3(-12.0, 0, 33.0), 90.0], ["funeral_tree", Vector3(14.0, 0, 36.0), 200.0],
	["funeral_lamp", Vector3(-15.0, 0, -0.2), 0.0], ["funeral_lamp", Vector3(15.0, 0, -0.2), 0.0], ["funeral_lamp", Vector3(-7.0, 0, -11.6), 0.0],
	["funeral_lamp", Vector3(7.0, 0, -11.6), 0.0], ["funeral_lamp", Vector3(-15.0, 0, 11.0), 0.0], ["funeral_lamp", Vector3(15.0, 0, 11.0), 0.0],
	["funeral_lamp", Vector3(-15.0, 0, 22.0), 0.0], ["funeral_lamp", Vector3(15.0, 0, 22.0), 0.0]]
const SMOKE_PUFFS := 3
const AMB := Color(0.66, 0.70, 0.82)
const AMB_E := 0.95
const SUN := Color(0.86, 0.89, 1.0)
const SUN_E := 0.62

var s  # Story
var t := 0.0
var host = null
var _log := true
signal finished
var _done := false
var _shots_dir := ""
var _shot_taken := {}
var _caption_until := INF

var _vpc: SubViewportContainer
var _vp: SubViewport
var _world: Node3D
var _people: Node3D  # (funeral_scene.gd's --funeral-stale-room counts them)
var _cam: Camera3D
var _env: Environment
var _sun: DirectionalLight3D
var _guards: Array = []  # FuneralFigure
var _flashes: Array = []  # per guard: its muzzle's flash quad
var _flash_t: Array = []  # per guard: s of it left
var _smokes: Array = []  # per guard: its puffs (MeshInstance3D)
var _flash_light: OmniLight3D
var _flash_light_t := 0.0
var _mourners: Array = []
var _speaker: FuneralFigure
var _spots: Array = []  # per coffin: SpotLight3D
var _plates: Array = []  # per coffin: Label3D
var _lit: Array = []
var _lit_to: Array = []
var _dim := 0.0
var _bugle: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _bark: AudioStreamPlayer
var _crack: AudioStreamPlayer
var _shots: Array = []
var _fired := 0
var _crack_t := INF
var _vt: Array = []
var _bugle_at := 0.3
var _keys: Array = []  # [t, size, focus]
var _plan: Array = []
var _fade := 1.0
var _card := 0.0
var _card_at := INF
var _end_at := INF
var _pose_now := "port"
var _prepping := false
var _steps: Array = []
var _pre := {}
var _silent := false
var _over: _Draw
var _perf_said := false
var _perf_at := 2.0


func setup(story) -> void:
	s = story
	host = story.m
	_log = story._log
	_shots_dir = story.m.shots_dir
	if _prepping:
		_start()
	else:
		_build()
	MyMusic.hold(self)  # (the player's own music waits)
	MissionHush.hush(host, self, [_crack.bus], 0.0, "the funeral")
	AudioLog.dump(get_tree(), "funeral start, hushed")


func setup_standalone(shots_dir := "") -> void:
	_shots_dir = shots_dir
	_build()


## Built ahead, hidden, while the epilogue plays (as the old one's: the models and the sound loaded on a thread, the
## people one a frame), so the cue only shows it.
func prepare(story) -> void:
	s = story
	host = story.m
	_log = story._log
	_prepping = true
	visible = false
	var paths: Array = [GROUND, FLAG, PLATE, F.LAST_POST, F.PA_KUZE, FuneralFigure.RIFLE, Set4Pilot.DRILL_LIB] + F.VOLLEY_SFX + F.SHOT_SFX
	for p in PROPS:
		paths.append(IsoRoom.PROPS % String(p[0]))
	paths.append(Set4Pilot.DIR + SOLDIER)
	for path in paths:
		if ResourceLoader.exists(path) and not _pre.has(path):
			ResourceLoader.load_threaded_request(path)
			_pre[path] = null
	_build_stage()
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_steps = _cast_steps()


func _prep_step() -> void:
	var h0 := Hitch.t()
	var f: Callable = _steps.pop_front()
	f.call()
	Hitch.lap("funeral.prep", h0)


func _start() -> void:
	var h0 := Hitch.t()
	while not _steps.is_empty():
		_prep_step()
	for path in _pre:
		if _pre[path] == null:
			_pre[path] = ResourceLoader.load_threaded_get(path)
	_prepping = false
	visible = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	Hitch.lap("funeral.start", h0)
	_build_rest()


func _build() -> void:
	var h0 := Hitch.t()
	_build_stage()
	Hitch.lap("funeral.stage", h0)
	h0 = Hitch.t()
	for f in _cast_steps():
		f.call()
	Hitch.lap("funeral.cast", h0)
	_build_rest()


# --- the world ---

func _fit_stage() -> void:
	UiScale.fill_sharp(_vpc, get_viewport().get_visible_rect().size)


func _build_stage() -> void:
	layer = 120
	_vpc = SubViewportContainer.new()
	_vpc.stretch = true
	_vpc.stretch_shrink = SHRINK
	_vpc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vpc)
	_fit_stage()
	get_viewport().size_changed.connect(_fit_stage)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.world_3d = World3D.new()
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_vp.use_taa = false
	_vp.audio_listener_enable_3d = false
	_vpc.add_child(_vp)
	_world = Node3D.new()
	_vp.add_child(_world)
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.16, 0.17, 0.18)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = AMB
	_env.ambient_light_energy = AMB_E
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = _env
	_world.add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.light_color = SUN
	_sun.light_energy = SUN_E
	_sun.rotation_degrees = Vector3(-58, 70, 0)  # (a high, thin overcast: short soft shadows)
	_sun.shadow_enabled = true
	_sun.shadow_opacity = 0.75
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = CAM_BACK + 70.0
	_world.add_child(_sun)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.size = 9.0
	_cam.far = CAM_BACK + 140.0
	_cam.rotation_degrees = CAM_ROT
	_world.add_child(_cam)
	_cam.current = true
	_place(GROUND, Vector3.ZERO)
	var fl := _place(FLAG, Vector3(1.9, DAIS, -2.6))  # (off the centre line: not growing out of Kuze's head from the north-facing camera)
	_flag_cloth(fl)
	var lect := _place(IsoRoom.prop_path("lectern"), LECTERN_AT)
	lect.scale = Vector3.ONE * 0.95
	for p in PROPS:
		var n := _place(IsoRoom.PROPS % String(p[0]), p[1])
		n.rotation_degrees.y = float(p[2])
		if String(p[0]) == "funeral_lamp":
			var om := OmniLight3D.new()
			om.light_color = Color(1.0, 0.8, 0.5)
			om.light_energy = 0.9
			om.omni_range = 3.5
			om.position = Vector3(0, 0.7, 0)
			n.add_child(om)
	for i in COFFINS.size():
		_coffin(i)
	_people = Node3D.new()
	_world.add_child(_people)
	_build_fx_light()
	_over = _Draw.new(self)
	add_child(_over)


func _place(path: String, at: Vector3) -> Node3D:
	var n := (load(path) as PackedScene).instantiate() as Node3D
	IsoRoom.crisp(n)
	n.position = at
	_world.add_child(n)
	return n


## The flag's cloth on the wind's shader, its own texture kept.
func _flag_cloth(fl: Node3D) -> void:
	for mi: MeshInstance3D in fl.find_children("*", "MeshInstance3D", true, false):
		var m := mi.mesh.surface_get_material(0) as StandardMaterial3D
		if m != null and m.albedo_texture != null:
			var sm := ShaderMaterial.new()
			sm.shader = FLAG_SHADER
			sm.set_shader_parameter("tex", m.albedo_texture)
			mi.material_override = sm


func _coffin(i: int) -> void:
	var c: Vector2 = COFFINS[i]
	var n := _place(IsoRoom.PROPS % "funeral_coffin", Vector3(c.x, 0.04, c.y))
	n.rotation_degrees.y = COFFIN_TURN
	var pl := _place(PLATE, Vector3(c.x, 0.04, c.y + 1.42))
	var lb := Label3D.new()
	lb.pixel_size = 0.0048
	lb.font_size = 28
	lb.outline_size = 0
	lb.double_sided = false
	lb.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var nm: Array = F.NAMES[i]
	lb.text = "%s\n%s" % [nm[0], String(nm[1]).get_slice(" ", String(nm[1]).get_slice_count(" ") - 1)]
	lb.modulate = Color("#d8c27a")
	lb.position = Vector3(0, 0.49, 0.045)
	lb.rotation.x = -0.42
	pl.add_child(lb)
	_plates.append(lb)
	var sp := SpotLight3D.new()
	sp.light_color = Color(1.0, 0.9, 0.7)
	sp.light_energy = 0.0
	sp.spot_range = 13.0
	sp.spot_angle = 11.0
	sp.spot_attenuation = 0.6
	sp.position = Vector3(c.x, 11.0, c.y + 0.1)
	sp.rotation_degrees.x = -90.0
	_world.add_child(sp)
	_spots.append(sp)
	_lit.append(0.0)
	_lit_to.append(0.0)


func _build_fx_light() -> void:
	_flash_light = OmniLight3D.new()
	_flash_light.light_color = Color(1.0, 0.85, 0.55)
	_flash_light.light_energy = 0.0
	_flash_light.omni_range = 16.0
	_flash_light.position = Vector3(0, 2.6, 10.0)
	_world.add_child(_flash_light)


# --- the people ---

func _fig(model: String, at: Vector3, face: Vector2, pose := "attention", look := {}) -> FuneralFigure:
	var f := FuneralFigure.new(model)
	f.position = at
	f.rotation.y = atan2(-face.x, -face.y)
	_people.add_child(f)
	if not look.is_empty():
		f.tint(look)
	f.set_pose(pose, 0.0)
	return f


func _cast_steps() -> Array:
	var st: Array = []
	var north := Vector2(0, -1)
	st.append(func(): _speaker = _fig(Set4Pilot.DIR + Set4Pilot.KUZE, KUZE_AT, Vector2(0, 1)))
	st.append(func():
		var g := _fig(Set4Pilot.DIR + CAPPED + ".glb", GENERAL_AT, Vector2(0.4, 1), "attention", {"hair": "#c8c8cc", "skin": 1})
		g.wear_hat("peakcap"))
	for side: float in [-1.0, 1.0]:
		for k in 5:
			st.append(func(): _guard(Vector3(side * GUARD_X, 0.03, GUARD_Z0 + k * GUARD_DZ), side, k))
	st.append(func(): _fig(Set4Pilot.DIR + SOLDIER, SERGEANT_AT, Vector2(1, 0.3), "attention", {"skin": 1}))
	st.append(func(): _fig(Set4Pilot.DIR + Set4Pilot.KURENAI, Vector3(-2.31, 0.03, MOURNERS_Z), north))
	var zero: Array = ["kagari", "tsukikage", "hayabusa"]
	for k in 3:
		st.append(func():
			var lk: Dictionary = PilotGen.ZERO[zero[k]]["look"]
			var tn := {"skin": int(lk.get("skin", 1)), "eyes": lk.get("eyes", "#c9862a")}
			if lk.has("suit"):
				tn["suit"] = lk["suit"]
			var hc := Set4Pilot.hair_tint_of(lk)
			if hc != "":
				tn["hair"] = hc
			_fig(Set4Pilot.path_for(lk, "hardsuit"), Vector3(-0.77 + k * 1.54, 0.03, MOURNERS_Z + 0.1), north, "attention", tn))
	st.append(func(): _fig(Set4Pilot.DIR + "fu_bob.glb", Vector3(-4.4, 0.03, MOURNERS_Z + 0.2), north))
	st.append(func(): _fig(Set4Pilot.DIR + "mu_sidepart.glb", Vector3(3.96, 0.03, MOURNERS_Z + 0.2), north))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for row in 2:
		for i in 9:
			var at := Vector3((-320.0 + i * 80.0 + rng.randf_range(-8, 8) + row * 40.0) * 0.022, 0.03, SOLDIERS_Z + row * 1.1)
			var skin := (i + row) % 3
			st.append(func(): _fig(Set4Pilot.DIR + SOLDIER, at, north, "attention", {"skin": skin}))
	return st


func _guard(at: Vector3, side: float, k: int) -> void:
	var g := _fig(Set4Pilot.DIR + SOLDIER, at, Vector2(-side, 0), "port", {"skin": k % 3})
	g.give_rifle()
	_guards.append(g)
	# the flash on the muzzle, the smoke from it
	var fm := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.55, 0.55)
	fm.mesh = q
	fm.material_override = _flash_mat()
	fm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fm.visible = false
	g.muzzle.add_child(fm)
	_flashes.append(fm)
	_flash_t.append(0.0)
	var puffs: Array = []
	for j in SMOKE_PUFFS:
		var pm := MeshInstance3D.new()
		var pq := QuadMesh.new()
		pq.size = Vector2.ONE
		pm.mesh = pq
		var mat := _smoke_mat().duplicate() as StandardMaterial3D
		pm.material_override = mat
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pm.visible = false
		_world.add_child(pm)
		puffs.append(pm)
	_smokes.append(puffs)


static var _flash_m: StandardMaterial3D
static var _smoke_m: StandardMaterial3D


static func _radial(inner: Color, outer: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, inner)
	g.set_color(1, outer)
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.0, 0.5)
	tx.width = 32
	tx.height = 32
	return tx


static func _flash_mat() -> StandardMaterial3D:
	if _flash_m == null:
		_flash_m = StandardMaterial3D.new()
		_flash_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flash_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_flash_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flash_m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_flash_m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_flash_m.albedo_texture = _radial(Color(1, 0.95, 0.7, 1), Color(1, 0.6, 0.15, 0))
		_flash_m.no_depth_test = false
	return _flash_m


static func _smoke_mat() -> StandardMaterial3D:
	if _smoke_m == null:
		_smoke_m = StandardMaterial3D.new()
		_smoke_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_smoke_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_smoke_m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_smoke_m.billboard_keep_scale = true
		_smoke_m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_smoke_m.albedo_texture = _radial(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	return _smoke_m


# --- the sequence (funeral.gd's) ---

func _build_rest() -> void:
	var h0 := Hitch.t()
	for c in _people.get_children():
		if c is FuneralFigure and not _guards.has(c) and c != _speaker:
			_mourners.append(c)
	_bugle = _player(F.LAST_POST, -3.0)
	_bugle.bus = Game.music_bus()  # (SETTINGS > AUDIO: MUSIC, MUSIC VOLUME)
	_voice = _player(F.PA_KUZE, 1.0)
	_voice.bus = Game.voice_bus()  # (VOICE ACTING: muted with the setting)
	_bark = AudioStreamPlayer.new()
	_bark.bus = Game.voice_bus()
	_bark.volume_db = -9.0
	add_child(_bark)
	_crack = AudioStreamPlayer.new()
	_crack.bus = F._echo_bus()
	add_child(_crack)
	for i in 10:
		var sp := AudioStreamPlayer.new()
		sp.volume_db = -3.0
		sp.bus = _crack.bus
		add_child(sp)
		_shots.append(sp)
	var v0 := F.T_WORDS + _voice_len() + 1.5
	_vt = [v0, v0 + F.VOLLEY_GAP, v0 + F.VOLLEY_GAP * 2.0]
	var blen: float = _bugle.stream.get_length() if _bugle.stream != null else 70.0
	_bugle_at = maxf(0.3, _vt[2] + F.UTE_AFTER + 0.7 + 2.5 - blen)
	_plan = [[_bugle_at, "bugle"], [F.T_WORDS - 0.8, "present"], [F.T_WORDS, "words"], [F.T_WORDS + _voice_len() + 0.3, "port"]]
	for m in F.NAME_MARKS:
		_plan.append([F.T_WORDS + float(m[0]), "name%d" % int(m[1])])
	_plan.append([F.T_WORDS + F.NAMES_END, "named"])
	for k in _vt.size():
		_plan.append([_vt[k], "ready"])
		_plan.append([_vt[k] + F.UTE_AFTER, "fire%d" % (k + 1)])
		_plan.append([_vt[k] + F.UTE_AFTER + 2.0, "port"])
	_plan.append([_vt[2] + F.UTE_AFTER + 3.4, "present"])
	_plan.append([_vt[2] + F.UTE_AFTER + 3.0, "salute_off"])
	_plan.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	_card_at = maxf(_bugle_at + blen + 0.8, _vt[2] + 12.0)
	_end_at = _card_at + 8.0
	_build_camera()
	get_viewport().disable_3d = true
	Hitch.lap("funeral.rest", h0)
	AudioLog.dump(get_tree(), "funeral start")
	if _log:
		LogBatch.out("FUNERAL 3D starts (%d people; the words %.0f s from %.1f s; the volleys at %.1f / %.1f / %.1f s; The Last Post %.0f s from %.1f s; the card at %.0f s)" % [
			_people.get_child_count(), _voice_len(), F.T_WORDS, _vt[0], _vt[1], _vt[2], blen, _bugle_at, _card_at])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--funeral-t="):
			_jump(float(a.substr(12)))


## (a test) Straight to s seconds in: what the plan has done by then, in silence.
func _jump(to: float) -> void:
	_silent = true
	t = to
	while not _plan.is_empty() and t >= float(_plan[0][0]):
		_do(String(_plan.pop_front()[1]))
	_silent = false
	_fade = 0.0
	_perf_at = to + 2.0
	_camera()
	LogBatch.out("FUNERAL 3D jumped to %.1f s" % t)


func _player(path: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = Game.sfx_bus()
	if ResourceLoader.exists(path):
		p.stream = load(path)
	p.volume_db = db
	add_child(p)
	return p


func _voice_len() -> float:
	return _voice.stream.get_length() if _voice.stream != null else 24.0


func _process(dt: float) -> void:
	if _done:
		return
	if _prepping:
		if not _steps.is_empty():
			_prep_step()
		return
	t += dt
	while not _plan.is_empty() and t >= float(_plan[0][0]):
		_do(String(_plan.pop_front()[1]))
	_camera()
	if t < _card_at - 7.0:
		_fade = maxf(_fade - dt * 0.45, 0.0)
	else:
		_fade = minf(_fade + dt / 6.5, 1.0)
	if _bugle.playing:
		var want := -3.0
		if t > F.T_WORDS - 1.0 and t < F.T_WORDS + _voice_len() + 0.8:
			want = -17.0
		elif t > _vt[0] - 0.5 and t < _vt[2] + F.UTE_AFTER + 2.0:
			want = -10.0
		_bugle.volume_db = move_toward(_bugle.volume_db, want, dt * 9.0)
	if t >= _card_at:
		_card = minf(_card + dt / 1.5, 1.0)
	if t >= _end_at - 1.6:
		_card = maxf(_card - dt / 1.5, 0.0)
	if t >= _end_at:
		finish()
		return
	_speaker.set_pose("talk" if _voice.playing else "attention", 0.4)
	var naming := t > F.T_WORDS + float(F.NAME_MARKS[0][0]) - 0.6 and t < F.T_WORDS + F.NAMES_END + 1.0
	_dim = move_toward(_dim, 1.0 if naming else 0.0, dt * 0.8)
	_env.ambient_light_energy = AMB_E * (1.0 - 0.5 * _dim)
	_sun.light_energy = SUN_E * (1.0 - 0.65 * _dim)
	for i in _lit.size():
		_lit[i] = move_toward(float(_lit[i]), float(_lit_to[i]), dt * (2.5 if float(_lit_to[i]) > float(_lit[i]) else 0.5))
		(_spots[i] as SpotLight3D).light_energy = float(_lit[i]) * 13.0
		(_spots[i] as SpotLight3D).visible = float(_lit[i]) > 0.01
		var pc := Color("#d8c27a").lerp(Color("#fff1b8"), float(_lit[i]))
		pc.a = 1.0 - smoothstep(8.5, 11.0, _cam.size)  # (the names only where they can be read)
		(_plates[i] as Label3D).modulate = pc
	for i in _flash_t.size():
		if float(_flash_t[i]) > 0.0:
			_flash_t[i] = float(_flash_t[i]) - dt
			if float(_flash_t[i]) <= 0.0:
				_flashes[i].visible = false
	if _flash_light_t > 0.0:
		_flash_light_t -= dt
		_flash_light.light_energy = maxf(_flash_light_t, 0.0) * 40.0
	_over.queue_redraw()
	_test_shots()
	if not _perf_said and t > _perf_at and "--funeral-perf" in OS.get_cmdline_user_args():
		_perf_said = true
		LogBatch.out("FUNERAL 3D perf: %d fps, %.1f ms process, %d tris, %d draw calls (the funeral's viewport: %d tris, %d draws)" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.viewport_get_render_info(_vp.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME),
			RenderingServer.viewport_get_render_info(_vp.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])


func _build_camera() -> void:
	var lect := Vector3(0, 1.0, -0.4)
	var yard := Vector3(0.0, 1.5, -12.0)  # (the opening: the hangars, the tower, the flag)
	var foot := Vector3(0, 0.6, 19.5)
	var ground := Vector3(0, 0.6, 6.5)
	_keys = [[0.0, 21.0, yard], [2.5, 21.0, yard], [F.T_WORDS - 2.0, 11.0, foot], [F.T_WORDS + 0.8, 7.5, lect]]
	for k in F.NAME_MARKS.size():
		var at: float = F.T_WORDS + float(F.NAME_MARKS[k][0])
		var c: Vector2 = COFFINS[int(F.NAME_MARKS[k][1])]
		var fo := Vector3(c.x, 0.5, c.y)
		var nxt: float = F.T_WORDS + (float(F.NAME_MARKS[k + 1][0]) if k + 1 < F.NAME_MARKS.size() else F.NAMES_END)
		_keys.append([at + 1.1, 6.5, fo])
		_keys.append([nxt - 0.2, 6.5, fo])
	_keys.append([F.T_WORDS + F.NAMES_END + 2.5, 7.5, lect])
	_keys.append([F.T_WORDS + _voice_len() - 3.0, 6.8, lect])
	_keys.append([_vt[0], 20.0, ground])  # (the flag in the frame over the guard)
	_keys.append([_vt[2] + 4.0, 20.0, ground])
	_keys.append([_card_at, 11.0, ground])


func _camera() -> void:
	var z: float = _keys[0][1]
	var fo: Vector3 = _keys[0][2]
	for i in range(_keys.size() - 1):
		var a: Array = _keys[i]
		var b: Array = _keys[i + 1]
		if t >= float(a[0]) and t < float(b[0]):
			var u := smoothstep(float(a[0]), float(b[0]), t)
			z = lerpf(float(a[1]), float(b[1]), u)
			fo = (a[2] as Vector3).lerp(b[2], u)
			break
		elif t >= float(b[0]):
			z = float(b[1])
			fo = b[2]
	_cam.size = z
	# on whole internal pixels (the style guide's): the world doesn't swim under the grid
	var bs := _cam.global_transform.basis
	var px := z / maxf(float(_vp.size.y), 1.0)
	var rx := roundf(fo.dot(bs.x) / px) * px
	var ry := roundf(fo.dot(bs.y) / px) * px
	var rz := fo.dot(bs.z)
	_cam.global_position = bs.x * rx + bs.y * ry + bs.z * (rz + CAM_BACK)


func _do(what: String) -> void:
	match what:
		"words":
			if _voice.stream and not _silent:
				_voice.play()
				DevFlags.note("funeral", "pa_fu_kuze", _voice)
			_caption_until = F.T_WORDS + _voice_len() + 1.5
		"port", "present":
			_pose(what)
		"named":
			for i in _lit_to.size():
				_lit_to[i] = 0.0
		"ready":
			if not _silent:
				_play_bark("res://audio/radio/st_fu_kamae.wav")
			_pose("aim")
			if _fired == 0:
				for c in _mourners:
					_later(randf_range(0.0, 0.3), func(): c.set_pose("salute", 0.3))
		"salute_off":
			for c in _mourners:
				_later(randf_range(0.0, 0.3), func(): c.set_pose("attention", 0.35))
		"fire1", "fire2", "fire3":
			if _silent:
				_fired += 1
				return
			var path := "res://audio/radio/st_fu_ute%s.wav" % F.UTE_TAKE[what]
			_play_bark(path)
			var lag := 0.0
			if ResourceLoader.exists(path):
				lag = clampf(((load(path) as AudioStream).get_length() - 1.6) * 0.75, 0.25, 0.9)
			get_tree().create_timer(lag).timeout.connect(_volley)
		"bugle":
			if _bugle.stream and not _silent:
				_bugle.play()
		_:
			if what.begins_with("name"):
				var k := int(what.substr(4))
				for i in _lit_to.size():
					if float(_lit_to[i]) > 0.0:
						_lit_to[i] = 0.3
				_lit_to[k] = 1.0
				if _log:
					LogBatch.out("FUNERAL named %s at %.1f s" % [F.NAMES[k][1], t])


func _later(d: float, f: Callable) -> void:
	if _silent:
		f.call()
	else:
		get_tree().create_timer(d).timeout.connect(f)


func _pose(p: String) -> void:
	_pose_now = p
	for g in _guards:
		g.set_pose(p)


func _caption_now() -> String:
	if t < F.T_WORDS or t >= _caption_until:
		return ""
	var c := ""
	for cap in F.CAPTIONS:
		if t - F.T_WORDS >= float(cap[0]) - 0.15:
			c = "%s\n%s" % [cap[1], cap[2]]
	return c


func _play_bark(path: String) -> void:
	if ResourceLoader.exists(path):
		_bark.stream = load(path)
		_bark.play()
		DevFlags.note("funeral", path.get_file().get_basename(), _bark)


## The guard fires: each rifle at its own moment (F.RAGGED_MIN .. MAX after the command lands), its own report, its kick
## (the clip), flash and smoke; a ragged crackle that's still one volley (the Developer, 2026-10-09).
func _volley() -> void:
	_fired += 1
	if _crack_t == INF:
		_crack_t = t + F.RAGGED_MIN
	for i in _guards.size():
		var d := randf_range(F.RAGGED_MIN, F.RAGGED_MAX)
		var sp: AudioStreamPlayer = _shots[i % _shots.size()]
		var rp: String = F.SHOT_SFX[(i + _fired) % F.SHOT_SFX.size()]
		if ResourceLoader.exists(rp):
			sp.stream = load(rp)
			sp.pitch_scale = randf_range(0.95, 1.05)
			sp.volume_db = randf_range(-5.0, -2.0)
		get_tree().create_timer(d).timeout.connect(func(): _shot(i, sp))
	if _log:
		LogBatch.out("FUNERAL 3D volley %d at %.1f s" % [_fired, t])


func _shot(i: int, sp: AudioStreamPlayer) -> void:
	if _done:
		return
	if sp.stream != null:
		sp.play()
	var g: FuneralFigure = _guards[i]
	g.fire()
	_flashes[i].visible = true
	_flash_t[i] = 0.07
	_flash_light_t = 0.09
	var at: Vector3 = g.muzzle.global_position
	for j in SMOKE_PUFFS:
		var pm: MeshInstance3D = _smokes[i][j]
		var mat := pm.material_override as StandardMaterial3D
		pm.visible = true
		pm.global_position = at + Vector3(randf_range(-0.05, 0.05), randf_range(0, 0.1), randf_range(-0.05, 0.05))
		pm.scale = Vector3.ONE * 0.1
		mat.albedo_color = Color(0.86, 0.86, 0.84, 0.42)
		var life := randf_range(1.9, 2.8)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(pm, "global_position", pm.global_position + Vector3(randf_range(0.2, 0.6), randf_range(0.5, 0.95), randf_range(-0.25, 0.25)), life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(pm, "scale", Vector3.ONE * randf_range(0.45, 0.7), life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(mat, "albedo_color:a", 0.0, life)
		tw.chain().tween_callback(pm.hide)


func _unhandled_input(e: InputEvent) -> void:
	if _done or t < SKIP_AFTER:
		return
	if e is InputEventKey and e.pressed and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE, KEY_R]:
		get_viewport().set_input_as_handled()
		if _log:
			LogBatch.out("FUNERAL skipped at %.1f s" % t)
		finish()


func finish() -> void:
	if _done:
		return
	_done = true
	for p in [_bugle, _voice]:
		p.stop()
	get_viewport().disable_3d = false
	finished.emit()
	if s != null:
		s.funeral_done()
	queue_free()


func _test_shots() -> void:
	if _shots_dir == "":
		return
	for a in OS.get_cmdline_user_args():  # --funeral-shot=<s>,<s>: stills at those moments
		if a.begins_with("--funeral-shot="):
			for v in a.substr(15).split(","):
				if t >= float(v) and not _shot_taken.has(v):
					_shot_taken[v] = true
					DirAccess.make_dir_recursive_absolute(_shots_dir)
					get_viewport().get_texture().get_image().save_png("%s/funeral_t%s.png" % [_shots_dir, v])
			return
	for pair in [["flag", 1.6], ["pan", 7.0], ["kuze", F.T_WORDS + 1.6], ["names", F.T_WORDS + float(F.NAME_MARKS[2][0]) + 1.5], ["aim", _vt[1] + 1.0], ["volley", _crack_t + 0.09],
			["bugle", _vt[2] + 7.0], ["card", _card_at + 3.0]]:
		if t >= float(pair[1]) and not _shot_taken.has(pair[0]):
			_shot_taken[pair[0]] = true
			DirAccess.make_dir_recursive_absolute(_shots_dir)
			var path := "%s/funeral_%s.png" % [_shots_dir, pair[0]]
			if DisplayServer.get_name() != "headless":
				get_viewport().get_texture().get_image().save_png(path)
			print("FUNERAL shot ", path)


func draw_over(ci: CanvasItem) -> void:
	var sw: Vector2 = get_viewport().get_visible_rect().size
	var f := ThemeDB.fallback_font
	ci.draw_rect(Rect2(0, 0, sw.x, sw.y * 0.07), Color.BLACK)
	ci.draw_rect(Rect2(0, sw.y * 0.93, sw.x, sw.y * 0.07), Color.BLACK)
	var cap := _caption_now()
	if cap != "":
		var lines := cap.split("\n")
		var y := sw.y * 0.8
		ci.draw_rect(Rect2(sw.x * 0.06, y - 24, sw.x * 0.88, lines.size() * 24 + 14), Color(0, 0, 0, 0.55))
		for i in lines.size():
			ci.draw_string(f, Vector2(sw.x * 0.06, y + i * 24), Lang.t(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, sw.x * 0.88, 18 if i < 1 else 16, Color("#e8e2cc") if i < 1 else Color("#c8d0d8"))
	ci.draw_rect(Rect2(Vector2.ZERO, sw), Color(0, 0, 0, _fade))
	if _card > 0.0:
		var c := Color(0.92, 0.88, 0.74, _card)
		var cy := sw.y * 0.2
		ci.draw_string(f, Vector2(0, cy), Lang.t("HOTARU FLIGHT   ホタル小隊"), HORIZONTAL_ALIGNMENT_CENTER, sw.x, 34, c)
		ci.draw_string(f, Vector2(0, cy + 34), Lang.t("THE KAMIYAMA DEPOT AND THE NISHI-SAWA, KITAYAMA VALLEY"), HORIZONTAL_ALIGNMENT_CENTER, sw.x, 15, Color(0.7, 0.72, 0.7, _card))
		ci.draw_string(f, Vector2(0, cy + 54), Lang.t("KILLED IN ACTION - PROMOTED POSTHUMOUSLY"), HORIZONTAL_ALIGNMENT_CENTER, sw.x, 13, Color(0.6, 0.62, 0.6, _card))
		for i in F.NAMES.size():
			var nm: Array = F.NAMES[i]
			ci.draw_string(f, Vector2(0, cy + 80 + i * 30), Lang.t("%s   %s   %s" % [nm[0], nm[1], nm[2]]), HORIZONTAL_ALIGNMENT_CENTER, sw.x, 18, c)
		ci.draw_string(f, Vector2(0, cy + 80 + F.NAMES.size() * 30 + 40), Lang.t("NEVER DIE IN VAIN"), HORIZONTAL_ALIGNMENT_CENTER, sw.x, 26, Color(0.78, 0.9, 0.3, _card))
	if t > SKIP_AFTER and _card <= 0.0 and _fade < 0.9:
		ci.draw_string(f, Vector2(sw.x - 260, sw.y - 14), Lang.t("SPACE: SKIP"), HORIZONTAL_ALIGNMENT_RIGHT, 240, 12, Color(0.6, 0.6, 0.6, 0.6))


class _Draw:
	extends Node2D
	var f

	func _init(owner_f) -> void:
		f = owner_f

	func _draw() -> void:
		f.draw_over(self)
