class_name Set4Pilot
extends Node3D
## THE SET 4 PILOT IN THE LOBBY (2026-11-02, the Developer: "obsolete the old pilot system and import all this into the
## current in game lobby, replace Kurenai, Kuze will just be the uniform+receding look"): one of the Meshy pilots built
## from the A-pose masters (assets/pilots/set4, docs/art/pilots/PILOT_MODEL_PIPELINE.md) in place of the procedural
## chibi body and pixel head. A Chibi whose look carries "set4" (a model path, ChibiLobby.iso_look) builds one of these
## instead of its own mesh and plays its clips by its move / sitting (KagariWalk's loading, sizing and clip fixes).
## Lobby only: portraits, the cockpit and the mission figures still read the old look fields.

const FIT := preload("res://scripts/wardrobe_fit.gd")
const HAIR := preload("res://scripts/set4_hair.gd")
const OUTFIT := preload("res://scripts/set4_outfit.gd")
const DIR := "res://assets/pilots/set4/"
const WALK_LIB := "res://assets/quaternius/ual/UAL1_Standard.glb"
const LIB2 := "res://assets/quaternius/ual2/UAL2.glb"  # (IsoLife's "ual2/<name>" clips)
const HAND_LIB := "res://assets/quaternius/hand/UAL_Hand.glb"  # ("hand/<name>": tools/blender/hand_hold_anims.py)
const SMOKE_LIB := "res://assets/quaternius/hand/UAL_Smoke.glb"  # ("smoke/<name>": tools/blender/smoke_anims.py)
const DRILL_LIB := "res://assets/quaternius/hand/UAL_Drill.glb"  # ("drill/<name>": tools/blender/drill_anims.py, the funeral's rifle drill)
const LOBBY_SCALE := 1.3          # (ChibiLobby.PILOT_SCALE: the Chibi's holder is scaled by it)
const HEIGHT := 1.437 / LOBBY_SCALE  # every pilot's height in the Chibi's own units (KagariWalk.SET4_HEIGHT in the room)
const HEAD_AT := 0.90 / 1.10      # the Head bone's height on the bald master, of her full height (KagariWalk.SET4_HEAD)
const HEAD_UP := 25.0             # (KagariWalk's clip fixes: the walk's head tipped back, the idle slowed and eased)
const IDLE_LEGS := 0.6
const IDLE_TRUNK := 0.6
const CLAVICLES := 0.6
const IDLE_SPEED := 0.55
const APOSE_S := 0.944 / 0.565
# Kurenai's coat-tail springs (KagariWalk's tuning: keep the two in step)
const COAT_STIFF := 2.0
const COAT_DRAG := 0.5
const COAT_GRAVITY := 0.4
const COAT_R := 0.015
const COAT_LEG_R := 0.05
const TRUNK := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head"]
const LEGS := ["thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]
const SKIN_SHADER := preload("res://shaders/set4_skin.gdshader")
const HAIR_SHADER := preload("res://shaders/set4_hair_tint.gdshader")
const HAIR_CUT_SHADER := preload("res://shaders/set4_hair_tint_cut.gdshader")  # (a mod's hair cards)
const SUIT_SHADER := preload("res://shaders/set4_suit.gdshader")
const SUIT_FILTERS := ["filter_nearest", "filter_linear", "filter_nearest_mipmap", "filter_linear_mipmap",
	"filter_nearest_mipmap_anisotropic", "filter_linear_mipmap_anisotropic"]  # (BaseMaterial3D.TextureFilter's order)
const SUIT_DRAWN := ["albedo_texture", "albedo_color", "metallic", "metallic_texture", "metallic_texture_channel", "roughness",
	"roughness_texture", "roughness_texture_channel", "normal_enabled", "normal_texture", "normal_scale", "emission_enabled",
	"emission", "emission_texture", "emission_operator", "emission_energy_multiplier", "cull_mode", "transparency",
	"alpha_scissor_threshold", "texture_filter", "texture_repeat"]  # (the settings _suit_material carries over)
static var _suit_shaders := {}  # [filter, repeat, culling, transparency] -> SUIT_SHADER for that kind of material
static var _hair_lum := {}  # a hair texture's path -> its texels' mean brightness (linear), for the tint
const SHEET_SKIN := Color(0.98, 0.77, 0.63)  # the peach Meshy paints the skin (sRGB)
## Seated (the Developer 2026-11-02: "fix seats ... so that they align properly, dont move around when you talk to them,
## maybe play a resting upper body idle"): the pack's Sitting_Idle eased towards rest above the hips and slowed, so she
## sits still; spoken to, its Sitting_Talking (a little calmer too).
const SIT_TRUNK := 0.5
const SIT_SPEED := 0.6
const SIT_TALK_TRUNK := 0.25

## The hairstyles, per body: the regular choice (the creator's HAIR), then the special ones (named cast, never offered)
const HAIR_F := ["bob", "ponytail", "pigtails", "medium", "pixie", "braid", "twintails", "topbun", "spacebuns"]
const HAIR_NAMES_F := ["Bob", "Ponytail", "Low pigtails", "Medium", "Pixie", "Braid", "Twintails", "Top bun", "Space buns"]
const HAIR_M := ["crewcut", "spiky", "medium", "sidepart", "slickback", "messy"]
const HAIR_NAMES_M := ["Crew cut", "Spiky", "Medium", "Side part", "Slicked back", "Messy"]
const SPECIAL_M := ["receding"]
## Each style's hair colour, as drawn on its sheet (the look's "hair", so the old portraits match the model)
const HAIR_HEX := {"bob": "#3b2a22", "ponytail": "#1c1a1c", "pigtails": "#6b4a32", "medium": "#6e2a22", "pixie": "#1c1a1c",
	"braid": "#c89a5a", "twintails": "#b88a5e", "topbun": "#d08e62", "spacebuns": "#1c1a1c",
	"crewcut": "#1c1a1c", "spiky": "#4a2e20", "sidepart": "#3b2a22", "slickback": "#1c1a1c", "messy": "#7a4a2e",
	"receding": "#3b2a22"}
const HAIR_HEX_M := {"medium": "#1c1a1c"}  # (the men's styles of the same name as a woman's)
## The old looks' hair_style index (0..4, Chibi.REFINED_HAIR_F/M: wolf, long, low ponytail, buns, bob / short, shaggy,
## slick, undercut, crew) -> the nearest set 4 style
const FROM_OLD_F := ["medium", "ponytail", "braid", "spacebuns", "bob"]
const FROM_OLD_M := ["sidepart", "messy", "slickback", "spiky", "crewcut"]
## Each body's files: prefix per outfit (casual about the base, hardsuit for briefings, uniform for officers)
## 2026-12-15 (Codex's packs): "hardsuit" (hsd_ / mhs_) is the lore-accurate suit; the Meshy suit it replaced is
## "mediumsuit" (msf_ / msm_); "flight" is Codex's flight suit (no hat-hair file). The last two are loadable, not yet offered.
const PREFIX := {"female": {"casual": "master_", "hardsuit": "hsd_", "mediumsuit": "msf_", "flight": "flightf_", "uniform": "fu_"},
	"male": {"casual": "m_", "hardsuit": "mhs_", "mediumsuit": "msm_", "flight": "flightm_", "uniform": "mu_"}}
## A model file's prefix -> its body (the iris masks): the longer prefixes first
const BODY_OF := {"apose_web": "apose_web_rigged", "hardsuit_v2": "hardsuit_v2_rigged", "hardsuit_hd": "hardsuit_hd_rigged", "female_uniform": "female_uniform_rigged",
	"male_casual": "male_casual_rigged", "male_hardsuit": "male_hardsuit_rigged", "male_uniform": "male_uniform_rigged",
	"master_": "apose_web_rigged", "hs_": "hardsuit_v2_rigged", "hsd_": "hardsuit_hd_rigged", "fu_": "female_uniform_rigged", "mhs_": "male_hardsuit_rigged",
	"msf_": "hardsuit_hd_rigged", "msm_": "male_hardsuit_rigged", "flightf_": "hardsuit_hd_rigged", "flightm_": "male_hardsuit_rigged",
	"mu_": "male_uniform_rigged", "m_": "male_casual_rigged"}
const KURENAI := "kurenai_coat_rigged.glb"  # (the coat-spring version is parked, 2026-11-02)
const KUZE := "kuze_rigged.glb"  # (his own Meshy model, 2026-11-02; was the male uniform with receding hair)
const YASHIRO := "yashiro_rigged.glb"  # (1st Lt. Yashiro, the teacher: IsoStaff)
## The meme-head pilots' own models (Chibi.head_of -> file): Froge and Doggo in the navy flight suit, as built (no hair,
## skin or eye options, the Developer 2026-11-02)
## The named cast's own looks by head_row (ChibiLobby.NAMED_LOOKS, the Developer 2026-10-30): here, not in chibi_lobby.gd,
## so Set4Figure.model_of reads it without loading the lobby's script (2.2 s of every mission's load).
const NAMED_LOOKS := {"s1": {"refined": true, "body": "female", "hair_style": 1, "hair": "#3a271e", "skin": 0,
	"eyes": "#c08a2a", "suit": "#b8cc30", "age": "veteran", "head_gpt": "c48", "gpt_hair": "tachibana"}}
const PETS := {"doge": "doge_rigged.glb", "frog": "frog2_rigged.glb"}  # (frog2: the v2 body on the male base proportions, 2026-11-04; v1 frog_rigged.glb kept)

static var _libs := {}  # model path -> AnimationLibrary (its tracks aimed at that model's skeleton)
## THE ROSTER'S DAY ON A SET 4 PILOT (the Developer 2026-11-02: "put in some general alive behaviour ... smoke etc"):
## IsoLife plays its clips and hands its things through the same calls as the old ChibiRig (play_clip, set_smoke,
## smoke), so every routine it has works on these models: any pack clip converted for this model when first asked for
## (library "x"), and a thing held in the right hand (Set4Hold) with its sips or drags over the upper body alone.
static var _srcs := {}  # pack file -> [its AnimationPlayer, its Skeleton3D, its root] (kept loaded once asked for)
static var _xlibs := {}  # model path -> AnimationLibrary "x"
const UPPER := ["spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "upperarm_l", "lowerarm_l", "hand_l",
	"clavicle_r", "upperarm_r", "lowerarm_r", "hand_r"]
const FINGERS := ["index", "middle", "ring", "pinky", "thumb"]
signal smoke_finished
var clip := ""  # IsoLife's clip over the state's ("x/<name>"), "" none
var _clip_new := false
var smoke: Set4Hold = null  # what she holds (a cigarette, a drink), null nothing
var ap_up: AnimationPlayer  # (the held thing's sips / drags: the upper body's bones only, played over ap's)
var ap_grip: AnimationPlayer  # (the fingers round what she holds: hand/Grip_<name>, over both)

var model: Node3D
var _toned := false  # (set_skin has run: every body surface is in SKIN_SHADER)
var ap: AnimationPlayer
var _sk: Skeleton3D
var _sit_hip := -1.0
## The clip sits her down behind her feet (the hips ~25 cm back of where she stood); a Chibi's seat has the hips over
## its origin, so seated the model is drawn forward by this (the Chibi's frame, x / z), eased in with the clip.
var _sit_shift := Vector3.INF
var _sit_k := 0.0
var _model_at := Vector3.ZERO
var _path := ""
var tone := Color()  # the skin tone she was given last, for the skin of clothes put on after it (Color(): none)
var trim = null  # the suit's colour likewise, null for none given
var slot_suit := []  # a mod's hardsuit put on: [its surfaces, its mask] (Set4Outfit), to be coloured with it
## A Mixamo dance over everything else (LobbyDance: G in the base), its name or "" none; dance_t its clock (s).
var dance := ""
var dance_t := 0.0
var _dance_rig := {}  # (DanceClip.figure_rig, once; empty: a model without these bones, which doesn't dance)
var _dance_on := ""  # the one on her now
var _dance_in := 0.0  # s since it (or the one before it) began
var _dance_from := []  # [bone: [position, rotation]]: the pose it began from
var _dance_rate := 1.0  # (the clip's speed: the sprint's, her legs' own)
var _dance_blend := 0.0  # s it takes to blend in, and once it has ended, out
var _dance_out := -1.0  # s since it ended (blended back into her clips), < 0 not
var _dance_home := []  # her pose before it began: what the bones her clips never move go back to
var _dance_free := PackedInt32Array()  # those bones (spine_01, the fingers, ..: a dance left them bent, the Developer
                                       # 2026-12-19 "slight lean" after the sprint)
var _seen := ""  # what she was doing last frame, and where in it (s): the clip, or the sprint laid over it (Set4Motion's names)
var _seen_at := 0.0
var _fade := 0.0  # how long what she did before still shows in her clips (s): held, as they are, while the sprint is laid over them
var _face: Set4Face = null  # (her model's own blink and mouth shapes; null none: face_tick)
var _face_read := false
var _keep_mats: Array[Material] = []  # (her meshes' own materials, held till she's gone: _notification)


## Freed, a MeshInstance3D lets go of its override material before the engine drops its render instance. A figure made
## and dropped before a frame is drawn (a walker re-dressed as it's made: IsoLife's hardsuit roll, the character
## creator) has instances the engine hasn't updated since their materials were set, and it updates them as they go: the
## freed material is read ('Parameter "material" is null' x4 in the log, often after a return to the base: the engine
## checks first, so it's noise, not a crash). Her meshes' override materials (the skin, the hair tint, the hair roots'
## colour, a held can's) are held here, so they go after the meshes (a script's own variables outlive the node's children).
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE or not is_instance_valid(model):
		return
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.material_override != null:
			_keep_mats.append(mi.material_override)
		for s in mi.get_surface_override_material_count():
			var om := mi.get_surface_override_material(s)
			if om != null:
				_keep_mats.append(om)


## The model a look wears: look["set4_hair"] (the creator's choice) or its old hairstyle mapped across.
static func path_for(look: Dictionary, outfit: String) -> String:
	var male := String(look.get("body", "female")) == "male"
	var hairs: Array = HAIR_M + SPECIAL_M if male else HAIR_F
	var h := String(HAIR.of(look).get("like", look.get("set4_hair", "")))
	if h not in hairs:
		var old: Array = FROM_OLD_M if male else FROM_OLD_F
		h = old[posmod(int(look.get("hair_style", 0)), old.size())]
	var pres: Dictionary = PREFIX["male" if male else "female"]
	if outfit == "hardsuit":  # (the fitted medium underlayer, only under a jacket cut for it)
		var under := _file_for(look, String(pres["mediumsuit"]), h)
		if OUTFIT.jacket_over(look, under):
			return DIR + under
	return DIR + _file_for(look, String(pres[outfit]), h)


static func _file_for(look: Dictionary, pre: String, h: String) -> String:
	if Set4Hat.hides_hair(look, h) and ResourceLoader.exists(DIR + pre + "cap.glb"):  # (under a hat: hat hair)
		h = "cap"
	return pre + h + ".glb"


## Sets a look's set 4 hairstyle (by the creator's index) and the hair colour that goes with it.
## The hair colour a look's model is tinted to, or "" for the style's own: Zero wing's (look "hair_tint"), and any look
## whose hair isn't its style's (the generated pilots' portraits are drawn in look "hair": the Developer 2026-11-03,
## player-debug 10-33-41 #7: "crow has black portrait hair but brown in game hair").
static func hair_tint_of(look: Dictionary) -> String:
	if not look.has("hair"):
		return ""
	var col := String(look["hair"]) if look["hair"] is String else (look["hair"] as Color).to_html(false)
	if bool(look.get("hair_tint", false)):
		return col
	var male := String(look.get("body", "female")) == "male"
	var h := path_for(look, "hardsuit").get_file().get_basename()
	for k in (HAIR_M + SPECIAL_M if male else HAIR_F):
		if h.ends_with(String(k)):
			h = String(k)
	return "" if same_hair(Color(col), Color(hair_hex(h, male))) else col


static func same_hair(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) <= 0.12


static func hair_hex(style: String, male: bool) -> String:
	return HAIR_HEX_M.get(style, HAIR_HEX.get(style, "#3b2a22")) if male else HAIR_HEX.get(style, "#3b2a22")


static func set_hair(look: Dictionary, i: int) -> void:
	var male := String(look.get("body", "female")) == "male"
	var hs := hairs(male)
	var mods := HAIR.ids(male)
	i = posmod(i, hs.size() + mods.size())
	look.erase("hair_part")
	if i >= hs.size():
		HAIR.choose(look, mods[i - hs.size()])
		return
	look["set4_hair"] = hs[i]
	look["hair"] = hair_hex(hs[i], male)


## Where a look's hairstyle is in hair_names, -1 for one that isn't offered.
static func hair_index(look: Dictionary) -> int:
	var male := String(look.get("body", "female")) == "male"
	var part := HAIR.of(look)
	return hairs(male).find(look.get("set4_hair", "")) if part.is_empty() else hairs(male).size() + HAIR.ids(male).find(part.id)


static func on() -> bool:  # (--old-pilots: the old chibi and creator rows)
	return "--old-pilots" not in OS.get_cmdline_user_args()


## The creator's HAIR list: the game's own (hairs), then the mods'.
static func hair_names(male: bool) -> Array:
	return (HAIR_NAMES_M if male else HAIR_NAMES_F) + HAIR.names(male)


static func hairs(male: bool) -> Array:
	return HAIR_M if male else HAIR_F


func build(path: String) -> void:
	var own := CustomPilots.is_path(path)  # (a player's own character: scripts/custom_pilots.gd)
	var whole := not HAIR.whole(path).is_empty()  # (a mod's pilot with a hairstyle of its own: Set4Hair.model)
	if whole and not HAIR.stands(path):
		whole = false
		path = DIR + path.get_file()
	if not own and not whole and (not (path.begins_with(DIR) and path.ends_with(".glb")) or not ResourceLoader.exists(path)):  # (it comes over the network too)
		push_warning("Set4Pilot: no model " + path)
		path = DIR + "master_bob.glb"
	_path = path
	var ps: PackedScene = CustomPilots.scene(path) if own else load(path) as PackedScene
	if ps == null:  # (in the pack but damaged, so exists() passed: calling a null scene closed the game, NDIV-9B, 2026-12-29)
		push_warning("Set4Pilot: the model can't be read, a damaged game file? " + path)
		own = false
		path = DIR + "master_bob.glb"
		_path = path
		ps = load(path) as PackedScene
	model = ps.instantiate()
	add_child(model)
	_model_at = model.position
	rotation.y = PI  # (glTF: her front is +Z; a Chibi's is -Z)
	_sk = model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	# sized by the Head bone (KagariWalk: hair in the box stood a tall bun shorter)
	var hb := _sk.find_bone("Head")
	var hy := (_chain(_sk) * _sk.get_bone_global_rest(hb)).origin.y
	scale = Vector3.ONE * HEIGHT * HEAD_AT / hy * (CustomPilots.height(path) if own else 1.0)
	if not own and not whole:
		FIT.roots(self)
	_coat_springs()
	process_priority = 10  # (after the clips have posed her this frame: dance_tick blends from and into them)
	ap = AnimationPlayer.new()
	model.add_child(ap)
	ap.root_node = ap.get_path_to(model)
	ap.add_animation_library("", _lib(path))
	ap_up = AnimationPlayer.new()  # (after ap in the tree: its bones set last)
	model.add_child(ap_up)
	ap_up.root_node = ap_up.get_path_to(model)
	ap_grip = AnimationPlayer.new()
	model.add_child(ap_grip)
	ap_grip.root_node = ap_grip.get_path_to(model)
	ap.play("idle")
	ap.seek(randf() * 2.0)  # (a crowd out of step)


## Called once after skin and hair tint, for both the lobby and field figures.
func wear(look: Dictionary) -> void:
	if CustomPilots.is_path(_path):
		return
	if OUTFIT.wear(self, look):
		FIT.dress(self, look)
	HAIR.wear(self, look)
	Set4Hat.wear(self, look)
	Set4Hat.wear_eyes(self, look)


## A surface that keeps its own material: an eye part, by its mesh's or its material's name ("iris", "eye_white", "eye_lash" ..).
static func _eye_part(mi: MeshInstance3D, s: int, pre: Array = ["eye", "iris"]) -> bool:
	var m := mi.mesh.surface_get_material(s)
	return pre.any(func(p): return String(mi.name).to_lower().begins_with(p) or (m != null and m.resource_name.to_lower().begins_with(p)))


## The skin re-toned (shaders/set4_skin.gdshader: the texture's peach moved to this colour) on every body surface; the
## hair keeps its own material. On: only this mesh (the skin of a mod's outfit, put on after the rest).
func set_skin(col: Color, on: MeshInstance3D = null) -> void:
	tone = col
	_toned = _toned or on == null
	for m in model.find_children("*", "MeshInstance3D", true, false) if on == null else [on]:
		var mi := m as MeshInstance3D
		if mi.has_meta("worn") and mi.name.begins_with("outfit") or mi.name.begins_with("hair") or mi.name.begins_with("jacket") or String(mi.name).to_lower().begins_with("suit"):  # ("suit*": Codex's palette-textured hardsuit, no skin on it, 2026-12-15)
			continue
		for s in mi.mesh.get_surface_count():
			if _eye_part(mi, s):
				continue
			var cur := mi.get_active_material(s)
			var sm := cur as ShaderMaterial
			if sm == null or sm.shader != SKIN_SHADER:
				sm = _skin_material(cur as BaseMaterial3D, mi.has_meta("worn"))
				if sm == null:
					continue
				mi.set_surface_override_material(s, sm)
			sm.set_shader_parameter("skin", col)


## A body surface's own material in shaders/set4_skin.gdshader, the skin as drawn; null if it has no texture. Plain: one colour will do
## (an outfit's skin).
static func _skin_material(bm: BaseMaterial3D, plain := false) -> ShaderMaterial:
	if bm == null or bm.albedo_texture == null and not plain:
		return null
	var sm := _as_shader(bm, SKIN_SHADER)
	if bm.albedo_texture == null:
		var dot := Image.create_empty(1, 1, false, Image.FORMAT_RGB8)
		dot.fill(bm.albedo_color)
		sm.set_shader_parameter("albedo_tex", ImageTexture.create_from_image(dot))
	sm.set_shader_parameter("sheet_skin", SHEET_SKIN)
	sm.set_shader_parameter("skin", SHEET_SKIN)
	return sm


## A model's own material, its textures handed to one of our shaders.
static func _as_shader(bm: BaseMaterial3D, shader: Shader) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = shader
	sm.set_shader_parameter("albedo_tex", bm.albedo_texture)
	sm.set_shader_parameter("has_normal", bm.normal_enabled and bm.normal_texture != null)
	sm.set_shader_parameter("normal_tex", bm.normal_texture)
	sm.set_shader_parameter("has_orm", bm.roughness_texture != null)
	sm.set_shader_parameter("orm_tex", bm.roughness_texture)
	sm.set_shader_parameter("roughness", bm.roughness)
	sm.set_shader_parameter("metallic", bm.metallic)
	return sm


## The hair in this colour (shaders/set4_hair_tint.gdshader: the strands' shading kept, the hue this), for a look with a
## hair colour of its own (Zero wing, PilotGen.ZERO "hair_tint"); everyone else wears their style's own.
func set_hair_tint(col: Color) -> void:
	if HAIR.whole(_path).is_empty():  # (a mod's whole pilot: Set4Hair.wear, which knows the hair's own colour)
		dye(col, model)


func dye(col: Color, on: Node) -> void:
	for m in on.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.name.begins_with("hair"):
			continue
		for s in mi.mesh.get_surface_count():
			if _eye_part(mi, s):  # (a head modelled in one piece)
				continue
			var tinted := mi.get_active_material(s) as ShaderMaterial
			if tinted != null and tinted.shader in [HAIR_SHADER, HAIR_CUT_SHADER]:
				tinted.set_shader_parameter("hair", col)
				continue
			var bm := mi.get_active_material(s) as BaseMaterial3D
			if bm == null:
				continue
			if bm.albedo_texture == null:  # (a plain-coloured hair surface: Codex's root fill under the strands, 2026-12-15)
				var rm := bm.duplicate() as BaseMaterial3D
				rm.albedo_color = col.darkened(0.35)
				mi.set_surface_override_material(s, rm)
				continue
			var sm := ShaderMaterial.new()
			sm.shader = HAIR_SHADER
			if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				sm.shader = HAIR_CUT_SHADER
				sm.set_shader_parameter("cut", bm.alpha_scissor_threshold / maxf(bm.albedo_color.a, 0.01))  # (the material's own alpha counts too)
			sm.set_shader_parameter("albedo_tex", bm.albedo_texture)
			sm.set_shader_parameter("has_normal", bm.normal_enabled and bm.normal_texture != null)
			sm.set_shader_parameter("normal_tex", bm.normal_texture)
			sm.set_shader_parameter("has_orm", bm.roughness_texture != null)
			sm.set_shader_parameter("orm_tex", bm.roughness_texture)
			sm.set_shader_parameter("roughness", bm.roughness)
			sm.set_shader_parameter("metallic", bm.metallic)
			sm.set_shader_parameter("hair", col)
			sm.set_shader_parameter("base_lum", _mean_lum(bm.albedo_texture))
			mi.set_surface_override_material(s, sm)


static func _mean_lum(t: Texture2D) -> float:
	var k := t.resource_path
	if _hair_lum.has(k):
		return _hair_lum[k]
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	img = img.duplicate()
	img.resize(32, 32, Image.INTERPOLATE_BILINEAR)
	var sum := 0.0
	var n := 0
	for y in 32:
		for x in 32:
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var l := c.srgb_to_linear()
			sum += l.r * 0.2126 + l.g * 0.7152 + l.b * 0.0722
			n += 1
	_hair_lum[k] = sum / maxf(n, 1)
	return _hair_lum[k]


## The irises in this colour: a model's own iris surfaces (a mesh or a material named "iris..": its colour, over any texture it
## has), else the body's mask (masks/<body>_iris.png; none for Kurenai: as built).
func set_eyes(col: Color) -> void:
	var own := false
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var bm := mi.get_active_material(s) as BaseMaterial3D
			if bm != null and _eye_part(mi, s, ["iris"]):
				bm = bm.duplicate()
				bm.albedo_color = Color(col, bm.albedo_color.a)
				mi.set_surface_override_material(s, bm)
				own = true
	if own:
		return
	var mask := _iris_mask()
	if mask == null:
		return
	if not _toned:
		set_skin(SHEET_SKIN)  # (the shader swapped in, the skin as drawn)
	for sm in _skin_mats():
		sm.set_shader_parameter("iris_mask", mask)
		sm.set_shader_parameter("has_iris", true)
		sm.set_shader_parameter("eyes", col)


func _skin_mats() -> Array:
	var out := []
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if String(mi.name).to_lower().begins_with("suit"):  # (no skin and no eyes on it: as set_skin)
			continue
		for s in mi.mesh.get_surface_count():
			var sm := mi.get_surface_override_material(s) as ShaderMaterial
			if sm != null and sm.shader == SKIN_SHADER:
				out.append(sm)
	return out


## The body a model's file is built on, by its prefix (every hairstyle shares its body's texture layout).
func _iris_mask() -> Texture2D:
	var f := _path.get_file()
	for dir in [_path.get_base_dir() + "/", DIR]:  # (a mod's whole pilot may have its own beside it)
		var own: String = dir + "masks/%s_iris.png" % f.get_basename()  # (a hairstyle's own: its body texture was re-baked, laid out anew)
		if ResourceLoader.exists(own):
			return load(own) as Texture2D
	var body := ""
	for pre in BODY_OF:
		if f.begins_with(pre):
			body = BODY_OF[pre]
			break
	var mp := DIR + "masks/%s_iris.png" % body
	return load(mp) as Texture2D if body != "" and ResourceLoader.exists(mp) else null


## The suit's trim and lights in this colour, where the model's mask is white (_suit_mask; none: as built). The mask lies on
## the "suit*" mesh of a model that has one (the hardsuit's palette), else on the body. A surface whose texture has another
## size keeps its material: the mask was drawn for another one (a mod's suit under the game's mask). `own_look`: a body
## that set_skin never sees (PILOT COMMS) is drawn on as it was, not in the skin's shader.
func set_suit(col: Color, own_look := false) -> void:
	trim = col.clamp() if is_finite(col.r + col.g + col.b) else Color("#c8322e")  # (another player's can be any number, and it glows)
	if not slot_suit.is_empty():
		_paint_suit(slot_suit[0], slot_suit[1], trim, true)
	var mask := _suit_mask()
	if mask == null:
		return
	var on := []  # [mesh, surface]: the "suit*" meshes', or the body's
	var body := []
	var has_mesh := false
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.owner != model:  # (a hat, glasses, what she holds: put on her, not the model's own)
			continue
		var nm := String(mi.name).to_lower()
		var is_suit := nm.begins_with("suit")
		has_mesh = has_mesh or is_suit
		if nm.begins_with("hair") or nm.begins_with("jacket"):
			continue
		for s in mi.mesh.get_surface_count():
			(on if is_suit else body).append([mi, s])
	_paint_suit(on if has_mesh else body, mask, trim, has_mesh or own_look)


## These surfaces, each [mesh, surface], in this colour where the mask is white; one whose texture has another size stays as it is. Plain: in
## the suit's own shader, not in the skin's.
static func _paint_suit(on: Array, mask: Texture2D, col: Color, plain: bool) -> void:
	for o: Array in on:
		var mi: MeshInstance3D = o[0]
		if not _fits(mi, o[1], mask):
			continue
		var m := mi.get_active_material(o[1])
		var sm: ShaderMaterial
		if m is ShaderMaterial:
			sm = m.duplicate()  # (her own copy: a mod's mesh can come in our shader, and every pilot shares it)
		else:
			sm = _suit_material(m as BaseMaterial3D) if plain else _skin_material(m as BaseMaterial3D)
		if sm == null or not (sm.shader in [SKIN_SHADER, SUIT_SHADER] or sm.shader in _suit_shaders.values()):
			continue
		mi.set_surface_override_material(o[1], sm)
		sm.set_shader_parameter("suit_mask", mask)
		sm.set_shader_parameter("has_suit", true)
		sm.set_shader_parameter("suit", col)


## Whether a mask has the size of a surface's texture. Never an eye's.
static func _fits(mi: MeshInstance3D, s: int, mask: Texture2D) -> bool:
	var m := mi.get_active_material(s)
	var tex: Texture2D = m.get_shader_parameter("albedo_tex") if m is ShaderMaterial else m.albedo_texture if m is BaseMaterial3D else null
	return tex != null and tex.get_size() == mask.get_size() and not _eye_part(mi, s)


## A suit's own material in shaders/set4_suit.gdshader, which draws it the same; null if it has something that shader doesn't
## draw (see-through, vertex colours ..): that suit stays as built.
static func _suit_material(bm: BaseMaterial3D) -> ShaderMaterial:
	if not bm is StandardMaterial3D or not bm.transparency in [BaseMaterial3D.TRANSPARENCY_DISABLED, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR] or bm.metallic_texture != bm.roughness_texture \
			or (bm.metallic_texture != null and (bm.roughness_texture_channel != BaseMaterial3D.TEXTURE_CHANNEL_GREEN or bm.metallic_texture_channel != BaseMaterial3D.TEXTURE_CHANNEL_BLUE)):
		return null
	var plain := StandardMaterial3D.new()
	for p in bm.get_property_list():
		var k := String(p.name)
		if p.usage & PROPERTY_USAGE_STORAGE and not k in SUIT_DRAWN and not k.begins_with("resource_") and not k.begins_with("metadata/") \
				and bm.get(k) != plain.get(k):
			return null
	var kind := [bm.texture_filter, bm.texture_repeat, bm.cull_mode, bm.transparency]
	if not _suit_shaders.has(kind):
		var sh := Shader.new()
		sh.code = "#define FILTER %s\n#define REPEAT %s\n#define CULL %s\n%s" % [SUIT_FILTERS[bm.texture_filter],
			"repeat_enable" if bm.texture_repeat else "repeat_disable", ["cull_back", "cull_front", "cull_disabled"][bm.cull_mode],
			"#define CUTOUT\n" if bm.transparency else ""] + SUIT_SHADER.code
		_suit_shaders[kind] = sh
	var sm := _as_shader(bm, _suit_shaders[kind])
	sm.set_shader_parameter("normal_scale", bm.normal_scale)
	sm.set_shader_parameter("albedo", bm.albedo_color)
	sm.set_shader_parameter("cutoff", bm.alpha_scissor_threshold)
	if bm.emission_enabled:  # (a colour, a texture, or both: added or multiplied, as BaseMaterial3D does)
		var e := bm.emission.srgb_to_linear() * bm.emission_energy_multiplier
		var col := Vector3(e.r, e.g, e.b)
		var mul := bm.emission_operator == BaseMaterial3D.EMISSION_OP_MULTIPLY  # (no texture: black, so no glow, there too)
		sm.set_shader_parameter("glow_tex", bm.emission_texture)
		sm.set_shader_parameter("glow_mul", col if mul else Vector3.ONE * bm.emission_energy_multiplier)
		sm.set_shader_parameter("glow_add", Vector3.ZERO if mul else col)
	return sm


## masks/<model>_suit.png (hsd_bob_suit.png), else the one all hairstyles of its outfit share (hsd_suit.png): beside a mod's whole pilot, else
## the game's. A mod's can be a plain .png (Mods.picture).
func _suit_mask() -> Texture2D:
	var f := _path.get_file().get_basename()
	for dir in [_path.get_base_dir() + "/", DIR]:
		for of in [f, f.get_slice("_", 0)]:
			var mask := Mods.picture("%smasks/%s_suit.png" % [dir, of])
			if mask != null:
				return mask
	return null


## Each frame from the Chibi: the clip for how it moves (the sprint only where a mod brings one: _own_clip; else the Chibi's).
func drive(move: float, sitting: bool, talking := false) -> void:
	var want := ("sitting_talking" if talking else "sitting_idle") if sitting else ("sprint" if move > Set4Motion.above("sprint") and ap.has_animation("sprint") else "jog_fwd" if move > Set4Motion.above("jog_fwd") else ("walk" if move > Set4Motion.above("walk") else ("idle_talking" if talking and smoke == null else "idle")))
	if clip != "" and want.begins_with("idle"):
		want = clip
	if _seen == "":  # (the idle she was built with, at the table's speed)
		_seen = ap.assigned_animation
		ap.play(_seen, 0.0, Set4Motion.num(Set4Motion.key(_seen), "", "speed"))
	var goes := ap.assigned_animation != want or (want == clip and _clip_new)
	var off := _dance_on == LobbyDance.SPRINT and dance != _dance_on  # (the sprint laid over her lets go: her jog was on under it)
	if goes or off:
		_clip_new = false
		var to := Set4Motion.key(want)
		var speed := Set4Motion.num(to, Set4Motion.key(_seen), "speed")
		var out := Set4Motion.num(to, LobbyDance.SPRINT, "blend")
		if off and _fade > out:  # (nothing under the sprint shows for longer than she takes out of it)
			ap.play(ap.assigned_animation, 0.0, ap.get_playing_speed())
			_fade = 0.0
		if goes:
			var blend := Set4Motion.num(to, Set4Motion.key(ap.assigned_animation), "blend")
			if sitting != ap.assigned_animation.begins_with("sitting"):  # (in or out of a chair: at once, as she's moved onto or off it)
				blend = 0.0
			elif off:
				blend = minf(blend, out)
			elif dance == LobbyDance.SPRINT:  # (the jog under the sprint: the game's own, so that it never shows before the sprint does)
				blend = Set4Motion.GAME[Set4Motion.ANY]["blend"]
			ap.play(want, blend, speed)
			_fade = maxf(_fade, blend) if blend > 0.0 else 0.0
		elif speed != ap.get_playing_speed():
			ap.play(want, 0.0, speed)
		var at := Set4Motion.start(self, to, ap.get_animation(want).length)
		if at > 0.0:
			_skip_to(at)
	var k := 1.0 if sitting else 0.0
	if k != _sit_k:
		_sit_k = k
		model.position = _model_at - transform.basis.inverse() * sit_shift() * k


## Each frame from the Chibi: the model's own face shapes, where it has them (Set4Face). Read at the first frame, not in
## build(): a jacket puts new meshes on her (wear).
func face_tick(dt: float, talking: bool, dead: bool) -> void:
	if not _face_read:
		_face_read = true
		_face = Set4Face.of(model)
	if _face != null:
		_face.tick(dt, talking, dead)


func _process(dt: float) -> void:
	if ap.active:
		_fade -= dt
	dance_tick(dt)
	var laid := _dance_on == LobbyDance.SPRINT
	_seen = LobbyDance.SPRINT if laid else ap.assigned_animation
	_seen_at = dance_t if laid else (ap.current_animation_position if ap.is_playing() else 0.0)


## Her clip at this point of it (s), her pose as it was: a seek in a clip that has just begun poses her in it at once, and the
## sprint begins and ends from the pose she's in.
func _skip_to(at: float) -> void:
	var was := _pose()
	var on := ap.active
	ap.active = true  # (off while the sprint is laid over her, and then a seek does nothing)
	ap.seek(at)
	ap.active = on
	for b in was.size():
		_sk.set_bone_pose_position(b, was[b][0])
		_sk.set_bone_pose_rotation(b, was[b][1])


## Each frame after the clips (process_priority): a dance or the sprint (LobbyDance; `dance`, set by the Chibi) laid over her,
## the clips held still while it lasts; blended in from the pose she was in, and back into the clips when it ends.
func dance_tick(dt: float) -> void:
	if dance != "" and _dance_rig.is_empty():
		_dance_rig = DanceClip.figure_rig(_sk, _chain(_sk).basis)
	if dance == "" or _dance_rig.is_empty():
		if _dance_on != "":
			_dance_blend = Set4Motion.num(Set4Motion.key(ap.assigned_animation), _dance_on, "blend") if _dance_on == LobbyDance.SPRINT else LobbyDance.BLEND_OUT
			_dance_on = ""
			_dance_out = 0.0
			_dance_from = _pose()
			for a: AnimationPlayer in [ap, ap_up, ap_grip]:
				a.active = true
		elif _dance_out >= 0.0:
			_ease_out(dt)
		return
	if dance != _dance_on:
		if _dance_on == "":
			if _dance_out >= 0.0 and _dance_blend > LobbyDance.BLEND_OUT:  # (again before a mod's longer way out is over: on from the pose it had reached; the game's own starts from her clips')
				_ease_out(dt)
			if _dance_out < 0.0:  # (from her own pose, not one still blending back)
				_dance_home = _pose()
				_dance_free = _free_bones()
			for a: AnimationPlayer in [ap, ap_up, ap_grip]:
				a.active = false
		_dance_on = dance
		dance_t = 0.0
		_dance_in = 0.0
		_dance_out = -1.0
		_dance_from = _pose()
		_dance_rate = 1.0
		_dance_blend = LobbyDance.BLEND
		if dance == LobbyDance.SPRINT:  # (her feet down at the walker's speed: her legs, in the world)
			var legs := LobbyDance.stride(dance) * float(_dance_rig["leg"]) * _sk.global_transform.basis.get_scale().y
			_dance_rate = clampf(LobbyDance.SPRINT_SPEED / legs, 0.5, 2.0) if legs > 0.0 else 1.0
			var from := Set4Motion.key(_seen)
			_dance_rate *= Set4Motion.num(dance, from, "speed")
			_dance_blend = Set4Motion.num(dance, from, "blend")
			dance_t = Set4Motion.start(self, dance, DanceClip.length(dance))
	dance_t += dt * _dance_rate
	_dance_in += dt
	var s := DanceClip.sample(dance, dance_t)
	if s.is_empty():
		return
	var tr := LobbyDance.travel(dance)
	s["h"] = (s["h"] as Vector3) * Vector3(tr, 1.0, tr)
	DanceClip.apply_figure(_sk, _dance_rig, s)
	_blend_from(smoothstep(0.0, _dance_blend, _dance_in))


## A frame of the way back into her clips, from the pose a dance left her in.
func _ease_out(dt: float) -> void:
	_dance_out += dt
	var ko := smoothstep(0.0, _dance_blend, _dance_out)
	if _dance_home.size() == _sk.get_bone_count():
		for b in _dance_free:
			_sk.set_bone_pose_position(b, _dance_home[b][0])
			_sk.set_bone_pose_rotation(b, _dance_home[b][1])
	_blend_from(ko)
	if ko >= 1.0:
		_dance_out = -1.0


## The bones no clip of hers keys (her players' every animation): a dance moves them, nothing else puts them back.
func _free_bones() -> PackedInt32Array:
	var keyed := {}
	for a: AnimationPlayer in [ap, ap_up, ap_grip]:
		for an in a.get_animation_list():
			var anim := a.get_animation(an)
			for i in anim.get_track_count():
				keyed[String(anim.track_get_path(i)).get_slice(":", 1)] = true
	var out := PackedInt32Array()
	for b in _sk.get_bone_count():
		if not keyed.has(_sk.get_bone_name(b)):
			out.append(b)
	return out


## Every bone's pose now: [position, rotation].
func _pose() -> Array:
	var out := []
	for b in _sk.get_bone_count():
		out.append([_sk.get_bone_pose_position(b), _sk.get_bone_pose_rotation(b)])
	return out


## The pose now taken k of the way from _dance_from (k 1: as it is).
func _blend_from(k: float) -> void:
	if k >= 1.0 or _dance_from.size() != _sk.get_bone_count():
		return
	for b in _dance_from.size():
		_sk.set_bone_pose_position(b, (_dance_from[b][0] as Vector3).lerp(_sk.get_bone_pose_position(b), k))
		_sk.set_bone_pose_rotation(b, (_dance_from[b][1] as Quaternion).slerp(_sk.get_bone_pose_rotation(b), k))


## Where the seated clip puts the hips, off the standing ones, flat (the Chibi's frame).
func sit_shift() -> Vector3:
	if _sit_shift == Vector3.INF:
		var d := _pelvis("sitting_idle") - _pelvis("idle")
		_sit_shift = Vector3(d.x, 0.0, d.z)
	return _sit_shift


func _pelvis(clip: String) -> Vector3:  # the clip's first hip position, in the Chibi's frame
	var a := ap.get_animation(clip)
	var pt := a.find_track(NodePath(String(model.get_path_to(_sk)) + ":pelvis"), Animation.TYPE_POSITION_3D)
	var pb := _sk.find_bone("pelvis")
	var par := _sk.get_bone_global_rest(_sk.get_bone_parent(pb)) if _sk.get_bone_parent(pb) >= 0 else Transform3D()
	var v: Vector3 = a.track_get_key_value(pt, 0) if pt >= 0 else _sk.get_bone_rest(pb).origin
	var mt := model.transform
	mt.origin = _model_at  # (as built, not drawn forward)
	return transform * mt * (model.transform.affine_inverse() * _chain(_sk)) * par * v


## What a Chibi holds things with and plays IsoLife's clips on (set_smoke, smoke, play_clip): a set 4 pilot's model,
## else the old ChibiRig; null neither.
static func holder(c: Chibi):
	if c == null:
		return null
	return c._s4 if c._s4 != null else c._rig


## Any clip of the two packs ("Interact", "ual2/Idle_FoldArms"), looped or once, over the state's; "" back to it.
func play_clip(n: String, loop := true) -> void:
	clip = pack_clip(n, loop) if n != "" else ""
	_clip_new = clip != ""


## "cig" / "cigar" / "can" / "packet" in her right hand (Set4Hold; item, the PEEPMASTER's name: COFEFE a mug, CROAKA
## COLA its own can), "" put away; smoke_finished when it's done. st "mouth": a cigarette not lit yet (smoke.light()).
func set_smoke(k: String, st := "lit", col := Color.WHITE, item := "") -> void:
	if k == "":
		if smoke != null:
			smoke.queue_free()
			smoke = null
			ap_up.stop()
			ap_grip.stop()
		return
	if smoke == null:
		smoke = Set4Hold.new()
		add_child(smoke)
		smoke.finished.connect(func():
			set_smoke("")
			smoke_finished.emit())
	smoke.setup(self, k, col, st, item)


## A pack clip converted for this model (library "x", once per model): its name there, "" if the pack hasn't it;
## upper: the upper body's tracks only (arms, hands and fingers, the spine and head: for ap_up).
func pack_clip(n: String, loop := true, upper := false) -> String:
	var key := n.replace("/", "_").to_lower() + ("_up" if upper else "")
	var lib: AnimationLibrary = _xlibs.get(_path)
	if lib == null:
		lib = AnimationLibrary.new()
		_xlibs[_path] = lib
	if not lib.has_animation(key):
		var hand := n.begins_with("hand/") or n.begins_with("smoke/")  # (the right arm alone)
		var drill := n.begins_with("drill/")
		var pack := DRILL_LIB if drill else (LIB2 if n.begins_with("ual2/") else (SMOKE_LIB if n.begins_with("smoke/") else (HAND_LIB if hand else WALK_LIB)))
		var bare := n.trim_prefix("ual2/").trim_prefix("hand/").trim_prefix("smoke/").trim_prefix("drill/")
		var a := _own_clip(pack, bare)
		if a == null:
			var src: Array = _source(pack)
			a = _clip_of(src, bare)
			if a == null:
				return ""
			_convert(a, src[1], false, not drill)  # (the drill's hands are placed on the rifle: its clavicles as baked)
		if upper:
			for i in range(a.get_track_count() - 1, -1, -1):
				var b := String(a.track_get_path(i)).get_slice(":", 1)
				var finger: bool = FINGERS.any(func(f): return b.begins_with(f) and (b.ends_with("_r") or not hand))
				if (bare.begins_with("Grip_") and not finger) or ((b not in UPPER or (hand and not b.ends_with("_r"))) and not finger):
					a.remove_track(i)
		lib.add_animation(key, a)
	for p in [ap, ap_up, ap_grip]:
		if not p.has_animation_library("x"):
			p.add_animation_library("x", lib)
	lib.get_animation(key).loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	return "x/" + key


## A grip baked on this model's own hand (tools/blender/pilot_fingers.py: Grip_open / fist / can / mug / pinch, in
## the model's own animations), the fingers alone, looped, in library "x" as "own_grip_<name>"; "" if the model has none.
func own_grip(n: String) -> String:
	var key := "own_grip_" + n
	var lib: AnimationLibrary = _xlibs.get(_path)
	if lib == null:
		lib = AnimationLibrary.new()
		_xlibs[_path] = lib
	if not lib.has_animation(key):
		var mine: AnimationPlayer = null
		for c in model.find_children("*", "AnimationPlayer", true, false):
			if c != ap and c != ap_up and c != ap_grip:
				mine = c
		if mine == null or not mine.has_animation("Grip_" + n):
			return ""
		var a := mine.get_animation("Grip_" + n).duplicate() as Animation
		var skp := String(model.get_path_to(_sk))
		for i in range(a.get_track_count() - 1, -1, -1):
			var b := String(a.track_get_path(i)).get_slice(":", 1)
			if not FINGERS.any(func(f): return b.begins_with(f) and b.ends_with("_r")):
				a.remove_track(i)
				continue
			a.track_set_path(i, NodePath(skp + ":" + b))  # (aimed from our players' root, the model)
		a.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(key, a)
	for p in [ap, ap_up, ap_grip]:
		if not p.has_animation_library("x"):
			p.add_animation_library("x", lib)
	return "x/" + key


## Whether a pack has a clip that plays over the whole of her, by pack_clip's name for it, any case.
static func has_clip(n: String) -> bool:
	var lib := "ual2/" if n.to_lower().begins_with("ual2/") else ""
	var sap: AnimationPlayer = _source(LIB2 if lib != "" else WALK_LIB)[0]
	return sap != null and Array(sap.get_animation_list()).any(func(c): return String(c).get_file().to_lower() == n.to_lower().trim_prefix(lib))


static func _source(file: String) -> Array:
	Crash.at_quit(_let_go)
	if not _srcs.has(file):
		var ps := load(file) as PackedScene
		if ps == null:  # (a mod's file without its import, say: exists() passes. _own_clip leaves it out)
			_srcs[file] = [null, null, null]
			return _srcs[file]
		var src: Node = ps.instantiate()
		_srcs[file] = [src.find_child("AnimationPlayer", true, false), src.find_children("*", "Skeleton3D", true, false).pop_front(), src]
	return _srcs[file]


## A pack's clip by its name, a copy; null if it hasn't it.
static func _clip_of(src: Array, n: String) -> Animation:
	var sap: AnimationPlayer = src[0]
	var ln := String(sap.get_animation_library_list()[0])
	var full := n if ln == "" else ln + "/" + n
	return sap.get_animation(full).duplicate() as Animation if sap.has_animation(full) else null


## A MOD'S OWN CLIPS, for the women or for the men: a file beside a pack, UAL1_Standard.glb -> UAL1_Female.glb, UAL1_Male.glb
## (UAL2, UAL_Hand and UAL_Smoke the same way; not the drill, whose hands are placed on the rifle). A clip found there by the
## pack's name plays as it was made: none of what _lib and _convert change in the pack's posture and speed, only the hips and
## fingers fitted to a body of other proportions. null: no such file or clip, so the pack's.
func _own_clip(pack: String, n: String) -> Animation:
	var file := pack.trim_suffix(".glb").trim_suffix("_Standard") + ("_Male.glb" if _male() else "_Female.glb")
	if pack == DRILL_LIB or CustomPilots.is_path(_path) or not ResourceLoader.exists(file):
		return null
	var first := not _srcs.has(file)
	var src := _source(file)
	if src[0] == null or src[1] == null or String((src[2] as Node).get_path_to(src[1])) != "Armature/Skeleton3D":
		if first:
			push_warning("Set4Pilot: %s can't be read, or has no clips or no skinned mesh on an armature named Armature: left out" % file)
		return null
	var a := _clip_of(src, n)
	if a != null:
		_fit_hips(a, src[1])
		if _mitten() and _same_hand(src[1], _source(pack)[1]):  # (made on the pack's mannequin, not on a pilot: its curl shears a mitten)
			_drop_fingers(a)
		else:
			_fingers_from_rest(a, src[1])
		_aim(a)
	return a


func _male() -> bool:
	var f := _path.get_file()
	return f.begins_with("male_") or f == KUZE or f in PETS.values() or PREFIX["male"].values().any(func(pre): return f.begins_with(pre))


## The game closing: the clip packs' scenes freed (they're out of the tree, nothing else would: Crash.at_quit).
static func _let_go() -> void:
	for s in _srcs.values():
		if is_instance_valid(s[2]):
			(s[2] as Node).free()
	_srcs.clear()


## The seated hips' height in the Chibi's own units (Chibi.seat_drop: a room lifts her onto a seat by it).
func sit_hip() -> float:
	if _sit_hip < 0.0:
		_sit_hip = _pelvis("sitting_idle").y
	return _sit_hip


func _chain(n: Node3D) -> Transform3D:  # the node's transform in the model's frame
	var t := Transform3D()
	while n != null and n != model:
		t = n.transform * t
		n = n.get_parent() as Node3D
	return model.transform * t


## The pack's Idle, Walk, Jog_Fwd and Sitting_Idle on this model's skeleton (KagariWalk._anims), once per model.
func _lib(path: String) -> AnimationLibrary:
	if _libs.has(path):
		return _libs[path]
	var src: Node = (load(WALK_LIB) as PackedScene).instantiate()
	var sap := src.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var ln := String(sap.get_animation_library_list()[0])
	var pk := src.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var sk := _sk
	var axis := (sk.get_bone_global_rest(sk.get_bone_parent(sk.find_bone("Head"))).basis.inverse() * Vector3.RIGHT).normalized()
	var lib := AnimationLibrary.new()
	for n in ["Idle", "Walk", "Jog_Fwd", "Sitting_Idle", "Sitting_Talking", "Idle_Talking", "Sprint"]:
		var own := _own_clip(WALK_LIB, n)
		if own == null and n == "Sitting_Talking":  # (a mod's seat, not the pack's: its hips may be elsewhere, and she'd shift when spoken to)
			own = _own_clip(WALK_LIB, "Sitting_Idle")
		if own != null:
			own.loop_mode = Animation.LOOP_LINEAR
			lib.add_animation(n.to_lower(), own)
			continue
		if n == "Sprint":  # (the game's own is LobbyDance's)
			continue
		var a := sap.get_animation(n if ln == "" else ln + "/" + n).duplicate() as Animation
		a.loop_mode = Animation.LOOP_LINEAR
		if n == "Idle":
			_ease(a, TRUNK, IDLE_TRUNK)
			_stretch(a, 1.0 / IDLE_SPEED)
		elif n == "Sitting_Idle":  # (resting: still above the hips, and slow)
			_ease(a, TRUNK, SIT_TRUNK)  # (not the arms: their rest is the A-pose)
			_stretch(a, 1.0 / SIT_SPEED)
		elif n == "Sitting_Talking":
			_ease(a, TRUNK, SIT_TALK_TRUNK)
		if n == "Idle":
			var t := a.find_track(NodePath("Armature/Skeleton3D:Head"), Animation.TYPE_ROTATION_3D)
			var undo := Quaternion(axis, deg_to_rad(HEAD_UP * IDLE_TRUNK))  # (the idle's head tipped less: _convert tips it all)
			for i in a.track_get_key_count(t):
				a.track_set_key_value(t, i, undo * (a.track_get_key_value(t, i) as Quaternion))
		_convert(a, pk, n == "Idle")
		lib.add_animation(n.to_lower(), a)
	src.free()
	_libs[path] = lib
	return lib


## A pack clip made this model's (KagariWalk's fixes): the clavicles eased, the head tipped back, the hips fitted to
## hers, the tracks aimed at her skeleton.
func _convert(a: Animation, pk: Skeleton3D, calm := false, ease_clavicles := true) -> Animation:
	var axis := (_sk.get_bone_global_rest(_sk.get_bone_parent(_sk.find_bone("Head"))).basis.inverse() * Vector3.RIGHT).normalized()
	if ease_clavicles:
		_ease(a, ["clavicle_l", "clavicle_r"], CLAVICLES)
	var t := a.find_track(NodePath("Armature/Skeleton3D:Head"), Animation.TYPE_ROTATION_3D)
	if t >= 0:
		var back := Quaternion(axis, deg_to_rad(-HEAD_UP))
		for i in a.track_get_key_count(t):
			a.track_set_key_value(t, i, back * (a.track_get_key_value(t, i) as Quaternion))
	_fit_hips(a, pk)
	if _mitten():
		_drop_fingers(a)
	else:
		_fingers_from_rest(a, pk)
	if calm:
		_calm_legs(a)
	_aim(a)
	return a


## A clip's tracks aimed at her skeleton.
func _aim(a: Animation) -> void:
	var skp := String(model.get_path_to(_sk))
	for i in a.get_track_count():
		var tp := String(a.track_get_path(i))
		if tp.begins_with("Armature/Skeleton3D:"):
			a.track_set_path(i, NodePath(skp + tp.substr(19)))


## A mitten-and-thumb hand (pilot_fingers.py: its own Grip_ clips): the pack's clips leave its fingers alone (the
## Developer 2026-11-03: "i still see them as mangled": the idle's curl, a little more each finger from index to pinky,
## sheared the four chains laid across the one block); only her own grips (ap_grip) close them.
func _mitten() -> bool:
	if model == null:
		return false
	if not model.has_meta("mitten"):
		var m := false
		for c in model.find_children("*", "AnimationPlayer", true, false):
			if c != ap and c != ap_up and c != ap_grip and (c as AnimationPlayer).has_animation("Grip_open"):
				m = true
		model.set_meta("mitten", m)
	return bool(model.get_meta("mitten"))


## Whether two skeletons have the same fingers at rest.
static func _same_hand(a: Skeleton3D, b: Skeleton3D) -> bool:
	for i in b.get_bone_count():
		var j := a.find_bone(b.get_bone_name(i))
		if j >= 0 and FINGERS.any(func(f): return b.get_bone_name(i).begins_with(f)) \
				and a.get_bone_rest(j).basis.get_rotation_quaternion().angle_to(b.get_bone_rest(i).basis.get_rotation_quaternion()) > 0.1:
			return false
	return true


func _drop_fingers(a: Animation) -> void:
	for i in range(a.get_track_count() - 1, -1, -1):
		var b := String(a.track_get_path(i)).get_slice(":", 1)
		if FINGERS.any(func(f): return b.begins_with(f)):
			a.remove_track(i)


## The fingers turned from THEIR rest, not set outright (tools/blender/pilot_fingers.py, 2026-11-02): her finger bones
## were laid along her own mitten and thumb, so the pack's absolute finger angles (made for its own hand) pulled the
## thumb out into a flap; each key becomes her rest turned by what the pack's key turns its rest by.
func _fingers_from_rest(a: Animation, pk: Skeleton3D) -> void:
	for i in a.get_track_count():
		if a.track_get_type(i) != Animation.TYPE_ROTATION_3D:
			continue
		var b := String(a.track_get_path(i)).get_slice(":", 1)
		if not FINGERS.any(func(f): return b.begins_with(f)):
			continue
		var ob := _sk.find_bone(b)
		var tb := pk.find_bone(b)
		if ob < 0 or tb < 0:
			continue
		var fix := _sk.get_bone_rest(ob).basis.get_rotation_quaternion() * pk.get_bone_rest(tb).basis.get_rotation_quaternion().inverse()
		for k in a.track_get_key_count(i):
			a.track_set_key_value(i, k, fix * (a.track_get_key_value(i, k) as Quaternion))


func _fit_hips(a: Animation, pk: Skeleton3D) -> void:
	var pt := a.find_track(NodePath("Armature/Skeleton3D:pelvis"), Animation.TYPE_POSITION_3D)
	if pt < 0:
		return
	var pb := pk.find_bone("pelvis")
	var sb := _sk.find_bone("pelvis")
	var p_par := pk.get_bone_global_rest(pk.get_bone_parent(pb)) if pk.get_bone_parent(pb) >= 0 else Transform3D()
	var s_par := _sk.get_bone_global_rest(_sk.get_bone_parent(sb)) if _sk.get_bone_parent(sb) >= 0 else Transform3D()
	var d := _sk.get_bone_global_rest(sb).origin - pk.get_bone_global_rest(pb).origin
	for i in a.track_get_key_count(pt):
		var v: Vector3 = a.track_get_key_value(pt, i)
		a.track_set_key_value(pt, i, s_par.affine_inverse() * (p_par * v + d))


func _calm_legs(a: Animation) -> void:
	for b in LEGS:
		var t := a.find_track(NodePath("Armature/Skeleton3D:" + b), Animation.TYPE_ROTATION_3D)
		if t < 0:
			continue
		var rest := _sk.get_bone_rest(_sk.find_bone(b)).basis.get_rotation_quaternion()
		for i in a.track_get_key_count(t):
			a.track_set_key_value(t, i, (a.track_get_key_value(t, i) as Quaternion).slerp(rest, IDLE_LEGS))
	var pt := a.find_track(NodePath("Armature/Skeleton3D:pelvis"), Animation.TYPE_POSITION_3D)
	if pt >= 0:
		var ry := _sk.get_bone_rest(_sk.find_bone("pelvis")).origin.y
		for i in a.track_get_key_count(pt):
			var v: Vector3 = a.track_get_key_value(pt, i)
			v.y = lerpf(v.y, ry, IDLE_LEGS)
			a.track_set_key_value(pt, i, v)


func _ease(a: Animation, bones: Array, k: float) -> void:
	for b in bones:
		var t := a.find_track(NodePath("Armature/Skeleton3D:" + b), Animation.TYPE_ROTATION_3D)
		var bi := _sk.find_bone(b)
		if t < 0 or bi < 0:
			continue
		var rest := _sk.get_bone_rest(bi).basis.get_rotation_quaternion()
		for i in a.track_get_key_count(t):
			a.track_set_key_value(t, i, (a.track_get_key_value(t, i) as Quaternion).slerp(rest, k))


func _stretch(a: Animation, f: float) -> void:
	for t in a.get_track_count():
		for i in range(a.track_get_key_count(t) - 1, -1, -1):
			a.track_set_key_time(t, i, a.track_get_key_time(t, i) * f)
	a.length *= f


## Kurenai's coat-tail chains (KagariWalk._coat_springs): springs, kept off the legs.
func _coat_springs() -> void:
	var roots: Array[String] = []
	for b in _sk.get_bone_count():
		var n := _sk.get_bone_name(b)
		if n.begins_with("coat_") and n.ends_with("_1"):
			roots.append(n)
	if roots.is_empty():
		return
	var sim := SpringBoneSimulator3D.new()
	_sk.add_child(sim)
	for bn in ["thigh_l", "calf_l", "thigh_r", "calf_r"]:
		var c := SpringBoneCollisionCapsule3D.new()
		var ln := _sk.get_bone_rest(_sk.find_bone(bn.replace("thigh", "calf") if bn.begins_with("thigh") else bn.replace("calf", "foot"))).origin.length()
		c.bone_name = bn
		c.radius = COAT_LEG_R * APOSE_S
		c.height = ln + 2.0 * c.radius
		c.position_offset = Vector3(0, ln * 0.5, 0)
		sim.add_child(c)
	sim.setting_count = roots.size()
	for i in roots.size():
		var r := roots[i]
		var e := r.trim_suffix("_1") + "_3"
		sim.set_root_bone_name(i, r)
		sim.set_end_bone_name(i, e)
		sim.set_extend_end_bone(i, true)
		sim.set_end_bone_length(i, _sk.get_bone_rest(_sk.find_bone(e)).origin.length())
		sim.set_stiffness(i, COAT_STIFF)
		sim.set_drag(i, COAT_DRAG)
		sim.set_gravity(i, COAT_GRAVITY)
		sim.set_radius(i, COAT_R * APOSE_S)
		sim.set_enable_all_child_collisions(i, true)
