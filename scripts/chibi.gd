class_name Chibi
extends Node3D
## Customisable low-poly anime pilot, built to be rendered small as a pixel-art sprite (see ChibiSprite),
## matching the sprite row of the Developer's style sheet (docs/ref/pilot_style_sheet.png): flat vertex
## colours, per-vertex shading, ~1:2.8 sprite proportions (big readable head, short legs), big two-tone eyes,
## the navy fortified flight suit with olive harness, grey-blue knee/shin/shoulder armour, black gloves + boots.
## look["body"]: "female" (~1.08 m, default) or "male" (~1.12 m, broader shoulders, flat chest).
## Origin at the feet, facing -Z. Build with setup(look); animate via move (walk ~0.55, run 1), sitting, talking, using.
## The head is modelled in its own (large) unit space and the `head` node is scaled down by the body's
## head scale, so the face decals keep their resolution. The face is a plane leaning back by FACE_TILT so
## it stays readable from the 38° top-down sprite camera.
## Bone hierarchy: body (bob) > hips > [torso > [head > [eyes, mouth, tail_a/b], arm_l > elbow_l, arm_r > elbow_r],
##   thigh_l > knee_l, thigh_r > knee_r]
## look["officer"] = true gives the veteran/commander variant: darker fortified suit with gold trim, a navy
## captain's coat slung over the shoulders (accent-coloured lining), gold epaulettes and rank pips, a confident smirk.

const BODIES := ["female", "male"]
const BODY_NAMES := ["Woman", "Man"]
const HAIR_STYLES := ["Short", "Long", "Ponytail", "Twin tails", "Bob"]
const SKIN_TONES := [Color("#ffe1cc"), Color("#f2c49e"), Color("#c98f62"), Color("#8a5a3c")]
const HEADS := ["human", "frog", "apu", "peepo", "wojak", "doomer", "doge", "chad"]
const HEAD_NAMES := ["Human", "Frog", "Apu", "Peepo", "Wojak", "Doomer", "Doge", "Chad"]
## Benched heads (2026-10-20, copyright: Matt Furie's Apu and Peepo): kept as art, never offered, an old save's becomes the frog
## (the frog is now Froge "Ace" Ribbit, docs/art/frog_squad_ref.webp, not Pepe).
const BENCHED_HEADS := ["apu", "peepo"]  # (Peepo too: a Pepe derivative, the Developer 2026-10-20)


## The head a look actually shows: a benched head reads as the frog.
static func head_of(look: Dictionary) -> String:
	var h := String(look.get("head", "human"))
	return "frog" if h in BENCHED_HEADS else h

const HAIR_COLOURS := ["#1c1a24", "#3b2a22", "#6b4430", "#c99a5b", "#e8d9a8", "#b8332e",
	"#2a3a8c", "#c9ccd6", "#e58fb4", "#6a3e8e", "#2e6b5a", "#d9722b"]
const EYE_COLOURS := ["#c22a2a", "#2a5fd0", "#2e9a52", "#8a4bc9", "#c9862a", "#3a2a22", "#20a5b5", "#d04a8a"]
const SUIT_COLOURS := ["#d8dce6", "#3a6fe0", "#c8322e", "#e0b52a", "#e07a2a", "#2aa89a", "#8a52d0", "#e05a9a", "#5aa03a"]

const NAVY := Color("#1d2233")
# the style sheet's flight suit palette
const SUIT_NAVY := Color("#262e40")
const PLATE_BLUE := Color("#56627a")
const WEBBING := Color("#6a6248")
const BUCKLE := Color("#a8a49a")
const GLOVE := Color("#16151b")
const BOOT := Color("#121116")
const NAVY_DARK := Color("#12151f")
const PLATE_GREY := Color("#b9bec9")
const EYE_DARK := Color("#1a1420")
const UNIFORM := Color("#283043")
const GOLD := Color("#d4ab45")
const VET_SUIT := Color("#17161f")   # veteran's near-black suit
const COAT := Color("#2b3352")       # captain's coat
const BLUSH := Color("#ff6f8a")
const LIP := Color("#9a3442")

# Pixel-art heads (tools/pixel_heads/make_heads.py): the 3D body wears a 2D head, drawn at native sprite
# resolution and picked by the direction the pilot faces relative to the camera (see _update_pixel_head).
static var pixel_heads := true
const HEAD_ATLAS := preload("res://assets/sprites/pilot_heads.png")
const HEAD_SHADER := preload("res://shaders/pixel_head.gdshader")
const OUTFITS_LIB := preload("res://scripts/chibi_outfits.gd")  # look["outfit"]: the swappable suits
const HEAD_CELL := Vector2i(48, 64)
const HEAD_ANCHOR := Vector2i(24, 38)   # the neck point inside a cell
const HEAD_PPM := 96.0                  # texels per metre = ChibiSprite.PX_PER_M (1 texel = 1 sprite pixel)
const HEAD_LIFT_PX := 0.0               # nudge (sprite px) of the head above the 3D neck top
const APU_GREEN := Color("#5e9e3c")   # docs/art/apu_ref.png (the Developer's sheet)
const APU_LIP := Color("#a2654f")
const MEME_DROP_PX := 6.0               # meme heads have no neck: they sit straight on the collar
const HEAD_ROWS := ["f0", "f1", "f2", "f3", "f4", "m0", "m1", "m2", "m3", "m4", "f0o", "f1o", "f2o", "f3o", "f4o",
	"m0o", "m1o", "m2o", "m3o", "m4o", "frog", "apu", "peepo", "wojak", "doomer", "doge", "chad",
	"s1", "s2", "s3", "s5", "s6", "s7", "s4", "s8",  # Story 1's Hotaru Flight (s4: the premade Kirishima, s8: Asakura, appended) (named cast: look["head_row"], see LoungeCast)
	"army_helmet", "kuze_cap", "general_cap",  # FIREFLIES' funeral: honour-guard rifleman, Col. Kuze, the Lt. General (helmet/cap cloth = look "suit")
	"kuze",  # Col. Kuze bareheaded (the briefing room: LoungeGuest)
	"f4r"]  # the refine trial's face (look["refine"]; make_heads.py REFINE)
# palette slots of the head atlas (keep in sync with make_heads.py)
enum { P_LINE = 1, P_OUTER, P_SKIN_HI, P_SKIN, P_SKIN_SH, P_SKIN_DEEP, P_BLUSH, P_EYE_W, P_IRIS_D, P_IRIS, P_IRIS_L,
	P_SHINE, P_LASH, P_MOUTH, P_TONGUE, P_HAIR_HI, P_HAIR, P_HAIR_SH, P_HAIR_DEEP, P_ACC, P_ACC_D, P_GOLD, P_GOLD_D,
	P_GREY, P_WHITE, P_BLACK, P_LIP, P_LIP_D, P_CREAM, P_CREAM_D, P_GLOW }

const FACE_TILT := 0.3
const HEAD_LIFT := 0.22  # rad the whole head tips back: more face, less crown, for the 38° camera  # rad the face plane leans back (faces up toward the camera)
const FACE_Y := 0.12     # eye line (head space)
const FACE_Z := -0.19    # face plane z at the eye line

var move := 0.0      # 0..1 walk speed for the walk cycle
var sitting := false # sit pose (on a chibi-sized seat: hips at ~0.27 m over the origin, knees forward, feet on the floor)
## On a higher seat (a bed, a desk chair, a sofa at the room's human scale: the room raises the chibi by seat_drop()):
## the knees open a little so the shins clear the seat's front, and the legs swing.
var dangle := false
var legs_out := false  # a deep seat (a sofa): sat right back, the legs out along the seat, boots over the edge
## Lying on the back (a bed, 2026-10-24): rotated about the hips, which end up at the origin LIE_BACK over the
## surface (the pelvis's own depth: nothing sinks in); the shoulders propped LIE_PROP up (on a pillow), the legs level and
## straight, hands resting at the sides. The head end is the chibi's local +Z (so a chibi turned to yaw PI lies with its
## head north). (Knees up read as sitting hugging the knees from the room's camera.)
var lying := false
const LIE_BACK := 0.08
const LIE_PROP := 0.35  # rad the back is propped up
const SEAT_UNDER := 0.085  # seated, the underside (the thighs' backs) under the hips
var talking := false # officer gesturing/head bob while speaking
var using := false   # working a terminal/console: hands forward on the keys, looking down
var washing := false  # at a basin: hands low and forward under the tap, rubbing together (the Developer 2026-10-25)
var dance := ""      # a dance floor move (ChibiDance.MOVES; "" = none), on the beat:
var dance_beat := 0.0  # the music's beat count (continuous) the move loops on (scripts/dance_floor.gd)
var dance_clip := ""  # a Mixamo dance on a set 4 pilot (LobbyDance: G in the base), "" none; not while sat or lying
## (move above data/pilot_motion.json's Sprint "above": the base's Shift sprint, Mixamo's Sprint on a set 4 pilot)
var _dw := 0.0
var _dance_cur := ""
var _dance_prev := ""
var _dance_x := 1.0
## Drill (FIREFLIES' funeral, scripts/funeral.gd): "" none, or "port" / "present" / "aim" with a rifle
## in both hands (with_rifle()), or "salute" (right hand to the brow). The hands are put on the rifle
## by a two-bone IK each frame (_drill_arm), so they grip it in every pose and through the recoil.
var drill := ""
var drill_kick := 0.0  # 0..1: the recoil (the funeral sets it on a volley; it decays here)
## Dead (the firing squad, scripts/firing_squad.gd): limp, head down, eyes shut, and nothing moves any
## more (no breath, no sway, no blink: its clock stops once the slump has settled).
var dead := false
var _dead := 0.0
## A white cloth blindfold over the eyes (the firing squad): a band on the pixel head's own grid, placed
## with the head every frame (_update_pixel_head), so it goes wherever the head goes.
var blindfold := false
var _bf: MeshInstance3D
const BF_W := 32  # texels: across the face and a little round the sides (the head cell's face is ~x 9..39)
const BF_H := 6  # over the eyes (the cell's eye rows ~27..33)
const BF_UP := 3  # its centre above the head cell's centre (texels)
var rifle: Node3D
var _rif_p := Vector3.ZERO  # the rifle's grip (torso space), smoothed
var _rif_d := Vector3.UP  # its direction (to the muzzle), smoothed
var _sal := 0.0
var _B := {}

var look: Dictionary = {}
var tri_count := 0

var body: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var thigh_l: Node3D
var thigh_r: Node3D
var knee_l: Node3D
var knee_r: Node3D
var elbow_l: Node3D
var elbow_r: Node3D
var eyes: Node3D
var mouth: Node3D
var tail_a: Node3D
var tail_b: Node3D

var _t := 0.0
var _phase := 0.0
var _sit := 0.0
var _lie := 0.0
var _talk := 0.0
var _use := 0.0
var _wash := 0.0
var _move_s := 0.0
var _blink_at := 2.0
var _tail_rest := Vector3.ZERO
var _tail_b_rest := Vector3.ZERO
var _male := false
var _ph_front: MeshInstance3D   # pixel head (over the body) and its back layer (hair hanging behind the body)
var _ph_back: MeshInstance3D
var _ph_row := 0
var _meme_head := false
var _ph_dir := 0
var _ph_flip := false
var _ph_key := Vector3i(-1, -1, -1)
static var _ph_quad: QuadMesh
var _cos_quad: MeshInstance3D   # the WARDROBE's overlay quad over the pixel head (ChibiCosmetics), its layers, the hat's clip entry
var _cos_layers: Array = []
var _cos_clip := -1
var _rig: ChibiRig = null  # (look anim_rig: the Quaternius skeleton driving the joints)
var _s4: Set4Pilot = null  # (look set4: a Meshy pilot model instead of all of this)
var _hip_y := 0.86   # standing hip height
var _head_ppm := HEAD_PPM  # the pixel head's texels per metre (smaller head on the human trial)
var _head_atlas: Texture2D = HEAD_ATLAS  # (the HD head trial: its own atlas, cell and neck point)
var _head_cell := HEAD_CELL
var _gpt_row := 0  # (the c48 atlas: the hairstyle's row, GPT_C48_HAIR)
var _head_anchor := HEAD_ANCHOR
var _sit_y := 0.27   # hip height when seated (set from the leg lengths: feet on the floor)

static var _mat: StandardMaterial3D


## THE REFINED PILOT (the Developer 2026-10-28, approved step by step): the original chibi with the Sunburst-refined
## face (head_gpt "c48": no blush, the old 2-pixel mouth, short neck), the smoothed body, a slightly fuller seat, the
## plain body glove (no webbing or armour; gloves and boots) and legs 10 % longer. Not live in the lobby yet: merge
## it into a look to try it (look.merge(Chibi.REFINED_PILOT)).
const REFINED_PILOT := {"head_gpt": "c48", "smooth": true, "glutes": 1.0, "bodyglove": true, "leg_len": 1.21}
## THE REFINED HARDSUIT, so far (the Developer 2026-10-28, reference docs/art/pilots/refined_hardsuit/reference.png):
## merge onto a refined look: subdued pauldrons, the red piping, the latex finish, the anatomy lines.
const REFINED_HARDSUIT := {"armour": ["pauldrons", "tex", "knees", "wrists", "boots", "hips"], "piping": true, "gloss": "elastomer", "anatomy": true, "pixel_body": true}  # (piping off 2026-10-28, "remove all the red piping, we need to reapply"; weave, 2026-10-28: matte ballistic fabric, the shiny semi_light "isn't great")
## THE REFINED BASE CASUAL (the Developer 2026-10-29, reference docs/art/pilots/refined_casual/reference.webp): the
## refined base (below) with its clothes layered on: look["top"] "mockneck" (a black sleeveless mock-neck) and
## look["bottoms"] "cargo" (navy cargo trousers); boots, belt and dog tags come as their own pieces later. (Before:
## a copy of the refined hardsuit, stripped step by step.) Step 1: every metal piece stripped
## (pauldrons, knees, wrists, boot and hip plates) and the red piping off, the body down to the skinglove layer.
const REFINED_CASUAL := {"armour": [], "piping": false, "gloss": "skin", "anatomy": true, "pixel_body": true, "mannequin": true,
	"top": "mockneck", "bottoms": "cargo", "boots": "combat", "belt": "plain"}
## THE REFINED BASE (the Developer 2026-10-29: "underwear it up"): the bare mannequin every refined outfit layers on: the
## body in the head's skin tone, bare hands and feet, plain underwear (look["underwear"]: briefs, and a bra band on the
## women). Never seen in the game on its own.
const REFINED_BASE := {"armour": [], "piping": false, "gloss": "skin", "anatomy": true, "pixel_body": true, "mannequin": true}
## ... and the men's (the Developer 2026-10-28): the male body (broader shoulders than hips, a flat chest), no
## fuller seat, the refined male head; leaner than the plain male body (muscle -0.6, was 1.0: the Developer 2026-11-01
## "edit the male body to not be so absurdly hench")
const REFINED_PILOT_M := {"body": "male", "head_gpt": "c48", "gpt_hair": "m_short", "smooth": true, "bodyglove": true,
	"leg_len": 1.21, "muscle": -0.6}


## THE REFINED LOOK, AN OPTION (the Developer 2026-10-28: "make the new chibi body and head options available"; the
## existing characters stay as they are): a look with "refined": true (the creator's MODEL: Refined) is mapped in setup
## (_refine) to the refined head for its hairstyle and age, the smooth body, legs +10 %, the body glove for the default
## suit (other outfits keep their clothes). A named head (head_row), a meme head, an officer's headband head or a
## WARDROBE hairstyle keeps its old pixel head on the refined body; a unit uniform (suit_base) keeps its gear.
## Chibi.refined = false switches the option off everywhere.
static var refined := true
## The look's hair_style index (0..4) -> the refined hairstyle, per body; the creator shows hair_names().
const REFINED_HAIR_F := ["wolf", "long", "lowpony", "buns", "bob"]
const REFINED_HAIR_M := ["short", "shaggy", "slick", "undercut", "crew"]
const REFINED_HAIR_NAMES_F := ["Wolf cut", "Long", "Low ponytail", "Buns", "Bob"]
const REFINED_HAIR_NAMES_M := ["Short", "Shaggy", "Slicked back", "Undercut", "Crew cut"]
const AGES := ["young", "veteran"]
const AGE_NAMES := ["Young", "Veteran"]


## The hairstyle names the creator shows for a body (the refined ones, or the old list).
static func hair_names(male: bool, ref := true, mature := false) -> Array:
	if not refined or not (ref or mature):
		return HAIR_STYLES
	return REFINED_HAIR_NAMES_M if male else REFINED_HAIR_NAMES_F


static func _refine(lk: Dictionary) -> void:
	if not refined or not (bool(lk.get("refined", false)) or bool(lk.get("mature", false))):
		return
	var male := str(lk.get("body", "female")) == "male"
	var officer := bool(lk.get("officer", false))
	for k in (REFINED_PILOT_M if male else REFINED_PILOT):
		if k in ["head_gpt", "gpt_hair", "bodyglove"]:
			continue
		if not lk.has(k):
			lk[k] = (REFINED_PILOT_M if male else REFINED_PILOT)[k]
	# (the body glove is the pilots' suit: a unit's own uniform, look["suit_base"] (the army, the honour guard, CP staff),
	# keeps its webbing and plates)
	if str(lk.get("outfit", "")) == "" and not officer and not bool(lk.get("dress", false)) and not bool(lk.get("service", false)) 			and not lk.has("suit_base"):
		lk["bodyglove"] = lk.get("bodyglove", true)
	var own_head := str(lk.get("head_row", "")) != "" or str(lk.get("head", "human")) != "human" or officer 		or not Cosmetics.hair_info(lk).is_empty()
	if not own_head and not lk.has("head_gpt"):
		var i := clampi(int(lk.get("hair_style", 0)), 0, 4)
		var vet := str(lk.get("age", "young")) == "veteran"
		var st: String = (REFINED_HAIR_M if male else REFINED_HAIR_F)[i]
		lk["head_gpt"] = "c48"
		lk["gpt_hair"] = ("mo_" if vet else "m_") + st if male else ("fo_" + st if vet else st)
		if bool(lk.get("mature", false)) and not male:  # (MODEL: Mature, women only so far: the PixelLab anime head)
			lk["head_gpt"] = "aw"
			lk["gpt_hair"] = st


static func default_look() -> Dictionary:
	return {"hair_style": 0, "hair": "#3b2a22", "skin": 1, "eyes": "#2a5fd0", "suit": "#d8dce6",
		"officer": false, "head": "human", "body": "female"}


static func random_look(rng: RandomNumberGenerator) -> Dictionary:
	var male := rng.randf() < 0.5
	return {
		"body": "male" if male else "female",
		# men mostly get the short/messy cuts that suit them best
		"hair_style": [0, 0, 0, 4, 2, 1][rng.randi_range(0, 5)] if male else rng.randi_range(0, HAIR_STYLES.size() - 1),
		"hair": HAIR_COLOURS[rng.randi_range(0, HAIR_COLOURS.size() - 1)],
		"skin": rng.randi_range(0, SKIN_TONES.size() - 1),
		"eyes": EYE_COLOURS[rng.randi_range(0, EYE_COLOURS.size() - 1)],
		"suit": SUIT_COLOURS[rng.randi_range(0, SUIT_COLOURS.size() - 1)],
		"officer": false,
		"head": "human",
	}


func _ready() -> void:
	if body == null:
		setup(default_look())
	_t = randf() * 10.0
	_blink_at = _t + randf_range(1.0, 4.0)


## (Re)builds the mesh from a look dictionary; safe to call repeatedly (character creator).
func setup(p_look: Dictionary) -> void:
	look = default_look()
	look.merge(p_look, true)
	look["head"] = head_of(look)  # (a benched head shows as the frog, whoever's look it is)
	# (look["set4"], the Developer 2026-11-02 "obsolete the old pilot system": a Meshy pilot model, Set4Pilot, in place
	# of the procedural body and pixel head; ChibiLobby.iso_look picks it)
	if look.has("set4"):
		if body != null:
			remove_child(body)
			body.queue_free()
		if _rig != null:
			_rig.queue_free()
			_rig = null
		_s4 = Set4Pilot.new()
		add_child(_s4)
		_s4.build(Set4Pilot.HAIR.model(look, String(look["set4"])))
		if look.has("set4_skin"):  # (the look's skin tone, shaders/set4_skin.gdshader)
			_s4.set_skin(SKIN_TONES[clampi(int(look["set4_skin"]), 0, SKIN_TONES.size() - 1)])
		if look.has("set4_eyes"):  # (the look's eye colour through the model's iris mask)
			_s4.set_eyes(_col(look["set4_eyes"], Color("#c9862a")))
		if look.has("set4_suit"):  # (the look's suit colour on the trim, through the model's suit mask)
			_s4.set_suit(_col(look["set4_suit"], Color("#c8322e")))
		if look.has("set4_hair_col"):  # (a hair colour of its own, not the style's: Set4Pilot.set_hair_tint)
			_s4.set_hair_tint(_col(look["set4_hair_col"], Color("#3b2a22")))
		_s4.wear(look)
		body = _s4
		return
	_s4 = null
	_refine(look)
	# (look["anim_rig"], the Developer 2026-10-28: the Quaternius skeleton and its clips drive the joints, ChibiRig)
	if bool(look.get("anim_rig", false)) and _rig == null:
		_rig = ChibiRig.new()
		add_child(_rig)
	elif not bool(look.get("anim_rig", false)) and _rig != null:
		_rig.queue_free()
		_rig = null
	if body != null:
		remove_child(body)
		body.queue_free()
	tri_count = 0
	tail_a = null
	tail_b = null
	eyes = null
	mouth = null
	_build()


static func _col(v: Variant, fallback: Color) -> Color:
	if v is Color:
		return v
	if v is String and Color.html_is_valid(v):
		return Color.html(v)
	return fallback


## Vertex alpha on single-sided decals (piping, plates laid on the suit, rank bars, tags): the inverted-hull outline
## (shaders/chibi_outline3d.gdshader) skips them, else each one grows a black card floating off the body.
const DECAL := 0.5
const CLOTH_DENIM := 0.9
const CLOTH_KNIT := 0.79
const CLOTH_LEATHER := 0.835  # (the boots)
const CLOTH_DENIM_DECAL := 0.6
## The cargo trousers' thighs: the denim with the pockets drawn in by the shader (suit_gloss.gdshader: the back pocket
## and the cargo pocket as pixel patterns on the cloth itself, the Developer 2026-10-29 "the pockets hover off the
## model, make them pixel patterns on the trouser"); the byte values tell it which leg (the side of the pockets).
const CLOTH_DENIM_POCKETS_L := 231.0 / 255.0
const CLOTH_DENIM_POCKETS_R := 233.0 / 255.0  # (< 0.75: no outline hull, as any decal; the shader gives it the denim)


## The smooth body's material, drawn on both sides (the Developer 2026-10-28: "you end up seeing through the body"):
## where two parts pull apart as she moves (the waist, the hips), the suit's inside shows instead of the room behind.
static func _material_2s() -> StandardMaterial3D:
	if _mat_2s == null:
		_mat_2s = _material().duplicate() as StandardMaterial3D
		_mat_2s.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat_2s

static var _mat_2s: StandardMaterial3D


## THE SUIT'S GLOSS (look["gloss"]: "latex" or "satin", the Developer 2026-10-28): shaders/suit_gloss.gdshader, the
## cartoon bands plus a highlight and a rim, tuned two ways.
const GLOSS := {
	"latex": {"shininess": 70.0, "spec_strength": 0.8, "spec_cut": 0.55, "spec_soft": 0.06, "rim_strength": 0.4, "rim_power": 3.5},
	"satin": {"shininess": 6.0, "spec_strength": 0.12, "spec_cut": 0.55, "spec_soft": 0.25, "rim_strength": 0.1, "rim_power": 2.6},
	# semi-gloss (the Developer 2026-10-28: latex "too much sheen"): latex's crisp highlight, but dimmer, a cool blue-grey
	# instead of white, only on the most curved spots (a higher cut), half the rim
	"semi_light": {"shininess": 60.0, "spec_strength": 0.32, "spec_cut": 0.68, "spec_soft": 0.07, "rim_strength": 0.14,
		"rim_power": 3.5, "spec_tint": Vector3(0.62, 0.68, 0.82)},
	"semi_med": {"shininess": 60.0, "spec_strength": 0.48, "spec_cut": 0.64, "spec_soft": 0.07, "rim_strength": 0.2,
		"rim_power": 3.5, "spec_tint": Vector3(0.66, 0.72, 0.86)},
	"semi_strong": {"shininess": 64.0, "spec_strength": 0.62, "spec_cut": 0.6, "spec_soft": 0.06, "rim_strength": 0.26,
		"rim_power": 3.5, "spec_tint": Vector3(0.72, 0.77, 0.9)},
	"semi_med_stepped": {"shininess": 60.0, "spec_strength": 0.48, "spec_cut": 0.6, "spec_soft": 0.14, "rim_strength": 0.2,
		"rim_power": 3.5, "spec_tint": Vector3(0.66, 0.72, 0.86), "spec_steps": 2.0},
	# BALLISTIC WEAVE (the Developer 2026-10-28: "the ultra shiny look isn't great"): matte fabric, a broad faint sheen
	# and a soft rim only, the texture (assets/sprites/suit_weave.png: a pixel basket weave) carrying the material
	"weave": {"shininess": 8.0, "spec_strength": 0.0, "spec_cut": 0.5, "spec_soft": 0.3, "rim_strength": 0.08,
		"rim_power": 2.8, "spec_tint": Vector3(0.7, 0.74, 0.82), "use_weave": true},
	# MATTE ELASTOMER (the Developer 2026-10-28: "try a matte elastomer polymer"): moulded rubbery polymer: a soft, wide,
	# dim sheen on the rounder spots (rubber's), a gentle rim, a fine pebbled grain (assets/sprites/suit_elastomer.png)
	"elastomer": {"shininess": 26.0, "spec_strength": 0.0, "spec_cut": 0.6, "spec_soft": 0.15, "rim_strength": 0.0,
		"rim_power": 3.0, "spec_tint": Vector3(0.72, 0.75, 0.8), "use_weave": true, "weave_strength": 0.6,
		"tex": "res://assets/sprites/suit_elastomer.png"},
	# BARE SKIN (the refined base mannequin, 2026-10-29): no sheen, no rim, no grain; the pixel shading only
	"skin": {"shininess": 10.0, "spec_strength": 0.0, "spec_cut": 0.6, "spec_soft": 0.2, "rim_strength": 0.0, "rim_power": 3.0,
		"self_lit": true, "cloth_tex": true},
}
const WEAVE_TEX := "res://assets/sprites/suit_weave.png"
static var _gloss_mats := {}


static func _gloss_material(kind: String, pixel := false, ppm := HEAD_PPM) -> ShaderMaterial:
	var key := kind + ("/px%d" % int(ppm) if pixel else "")
	if not _gloss_mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/suit_gloss.gdshader")
		for k in GLOSS.get(kind, GLOSS["satin"]):
			mat.set_shader_parameter(k, GLOSS.get(kind, GLOSS["satin"])[k])
		if bool(GLOSS.get(kind, {}).get("cloth_tex", false)):  # (the base's clothes: denim and knit tiles)
			mat.set_shader_parameter("denim_tex", load("res://assets/sprites/cloth_denim.png"))
			mat.set_shader_parameter("knit_tex", load("res://assets/sprites/cloth_knit.png"))
			mat.set_shader_parameter("leather_tex", load("res://assets/sprites/cloth_leather.png"))
		if bool(GLOSS.get(kind, {}).get("use_weave", false)):
			mat.set_shader_parameter("weave_tex", load(str(GLOSS[kind].get("tex", WEAVE_TEX))))
		mat.set_shader_parameter("pixelate", pixel)  # (look["pixel_body"]: the shading in head-sized pixels)
		mat.set_shader_parameter("texels_per_m", ppm)  # (the head's own pixel size: the finer c70 head's too)
		_gloss_mats[key] = mat
	return _gloss_mats[key]


## The refined hardsuit's pauldron on an arm (side -1 left, 1 right; cw the shoulder dome's width). Round 5 (the
## Developer 2026-10-28: "contour the shoulder more, the edges are partial: not full and not nothing"): a faceted cap
## following the shoulder's curve, a slice of a flattened sphere round the joint: over the top, down the outer side
## the furthest, partway down the front and back (the edge rises towards them), open towards the armpit; a few flat
## facets (metal), some thickness, its own textured mesh, a red trim strip along the lower edge.
func _pauldron(m: MB, arm: Node3D, side: float, cw: float) -> void:
	var k := cw / 0.078
	# (round 6: a little bigger and higher, its inside clear of the shoulder dome (it clipped through), and further down
	# the arm)
	var r := 0.056 * k        # the cap's radius (over the shoulder dome's, with room for the plate's thickness)
	var ry := 0.85            # its height a little squashed: a low cap, not a ball
	var c := Vector3(side * 0.006, -0.022, 0.0)
	var t := 0.008 * k        # the plate's thickness
	var phi_max := deg_to_rad(105.0)  # round from the outside towards the front and back
	var nphi := 6
	var nth := 4
	var th_max := func(phi: float) -> float:  # how far down from the top: furthest on the outer side, rising to the edges
		return lerpf(deg_to_rad(136.0), deg_to_rad(80.0), pow(absf(phi) / phi_max, 1.4))
	var pt := func(th: float, phi: float, rr: float) -> Vector3:
		return c + Vector3(side * sin(th) * cos(phi) * rr, cos(th) * rr * ry, sin(th) * sin(phi) * rr)
	var pm := MB.new()
	pm.flat = true
	pm.uv_cyl = 14.0
	var plate_c := Color("#7d889c")  # (cool steel: the texture's grey shaded bluer, the Developer 2026-10-28)
	var under_c := plate_c.darkened(0.4)
	var grid_o := []  # [phi][th] outer points
	var grid_i := []
	for i in nphi + 1:
		var phi := lerpf(-phi_max, phi_max, float(i) / nphi)
		var ro := []
		var ri := []
		for j in nth + 1:
			var th: float = th_max.call(phi) * float(j) / nth
			ro.append(pt.call(th, phi, r))
			ri.append(pt.call(th, phi, r - t))
		grid_o.append(ro)
		grid_i.append(ri)
	for i in nphi:
		for j in nth:
			var a0: Vector3 = grid_o[i][j]
			var a1: Vector3 = grid_o[i + 1][j]
			var b0: Vector3 = grid_o[i][j + 1]
			var b1: Vector3 = grid_o[i + 1][j + 1]
			var out := (a0 + a1 + b0 + b1) * 0.25 - c
			pm.tri(a0, a1, b1, plate_c, out)
			pm.tri(a0, b1, b0, plate_c, out)
			var ia0: Vector3 = grid_i[i][j]
			var ia1: Vector3 = grid_i[i + 1][j]
			var ib0: Vector3 = grid_i[i][j + 1]
			var ib1: Vector3 = grid_i[i + 1][j + 1]
			pm.tri(ia0, ia1, ib1, under_c, -out)
			pm.tri(ia0, ib1, ib0, under_c, -out)
	# the rims: the lower edge (j = nth) and the two end edges (phi = -max, +max) closed with the thickness
	for i in nphi:
		var o0: Vector3 = grid_o[i][nth]
		var o1: Vector3 = grid_o[i + 1][nth]
		var i0: Vector3 = grid_i[i][nth]
		var i1: Vector3 = grid_i[i + 1][nth]
		var dn := (o0 + o1) * 0.5 - c
		dn.y -= 0.03
		pm.tri(o0, o1, i1, plate_c, dn)
		pm.tri(o0, i1, i0, plate_c, dn)
		# red trim just outside the lower edge, on the arm's mesh (untextured)
		var e0 := o0 + (o0 - c).normalized() * 0.0015
		var e1 := o1 + (o1 - c).normalized() * 0.0015
		var u0 := e0.lerp(grid_o[i][nth - 1], 0.22)
		var u1 := e1.lerp(grid_o[i + 1][nth - 1], 0.22)
		if bool(look.get("piping", false)):  # (it goes with the piping, in the piping's colour: the Developer 2026-10-28 "remove all the red piping")
			m.face(e0, e1, u1, u0, _col(look.get("suit"), Color("#c8322e")), (o0 + o1) * 0.5 - c)
	for e in [0, nphi]:
		var ez := Vector3(0, 0, -1.0 if e == 0 else 1.0)
		for j in nth:
			var o0: Vector3 = grid_o[e][j]
			var o1: Vector3 = grid_o[e][j + 1]
			var i0: Vector3 = grid_i[e][j]
			var i1: Vector3 = grid_i[e][j + 1]
			pm.tri(o0, o1, i1, plate_c, ez)
			pm.tri(o0, i1, i0, plate_c, ez)
	var pmi := pm.commit(arm, self, "pauldron")
	if "tex" in look.get("armour", []):
		pmi.material_override = _armour_material(bool(look.get("pixel_body", false)), _px_ppm())


## The refined hardsuit's knee guard on a shin (the knee's node; shs the shin's loft sections). Its look from the
## reference (docs/art/pilots/refined_hardsuit/reference.png) and the Developer's mock-up (knee_mockup.png): one cool
## steel piece, a long faceted hexagon, a narrow straight top edge, widest through the middle, a short flat bottom, a
## ridge down its centre; flat facets, the pauldrons' metal texture.
## (REBUILT 2026-10-28, the Developer: "rebuild it from scratch, contour the shape of the leg where the knee is, same
## style"): no longer a flat piece laid at the knee's front depth (its sides hung in front of the round leg): every
## point sits on the leg's own rounded surface (the shin's superellipse sections, the same the loft is built from),
## pushed out along the surface's normal, so the guard wraps round the knee: its edges ON the leg, the facets
## standing off most down the centre ridge.
func _knee_guard(kn: Node3D, shs: Array, side: float) -> void:
	# the rows, top to bottom: [y, half its span round the leg (radians from the front's centre), stand-off at the
	# ridge]; columns across each row: the edge, a facet line, the ridge, a facet line, the edge
	# (the Developer's side-view reference 2026-10-28: bigger, and standing out to a point at the knee in profile, the
	# top sloping back steeply)
	_wrap_plate(kn, shs, [[0.04, 0.6, 0.003], [0.008, 1.05, 0.027], [-0.036, 1.0, 0.022], [-0.076, 0.45, 0.006]], 0.0,
		"knee_guard", Vector2(-0.2, 0.02))


## A faceted steel plate wrapped onto a smooth loft (the refined hardsuit's pieces: knee guards, hip plates, boot
## plates): rows [y, half span round the surface (radians), stand-off at the ridge], centred at the angle `centre`
## round the section (0 the front, +PI/2 the +x side); five columns (the edge, a facet line, the ridge, a facet line, the
## edge); every point on the loft's own surface, pushed out along its normal: the edges on it, the ridge standing out;
## a rim all round back into the surface; flat facets, the pauldrons' textured metal. y_range: where the loft is read.
func _wrap_plate(node: Node3D, secs: Array, rows: Array, centre: float, mesh_name: String, y_range: Vector2,
		steel := Color("#6f7a8e")) -> void:
	var pm := MB.new()
	pm.flat = true
	pm.uv_cyl = 14.0
	var under := Color("#3c4049")  # (its thickness: the edges' rims)
	var cols := [-1.0, -0.5, 0.0, 0.5, 1.0]
	var lift := [0.0015, 0.6, 1.0, 0.6, 0.0015]  # (the edge: a whisker off the surface; the facet lines: 60 % of the ridge)
	var grid := []
	var base := []  # (each edge point's foot on the surface, a little inside it: the rim)
	for r in rows:
		var y: float = r[0]
		var q := _sec_at(secs, clampf(y, y_range.x, y_range.y))
		var row := []
		var feet := []
		for i in cols.size():
			var ang: float = centre + float(cols[i]) * float(r[1])
			var sp := _leg_surf(q, ang)
			var off: float = float(r[2]) * float(lift[i]) if i in [1, 2, 3] else float(lift[i])
			row.append(Vector3(sp[0].x, y, sp[0].y) + Vector3(sp[1].x, 0, sp[1].y) * off)
			feet.append(Vector3(sp[0].x, y, sp[0].y) - Vector3(sp[1].x, 0, sp[1].y) * 0.003)
		grid.append(row)
		base.append(feet)
	for j in rows.size() - 1:  # the facets: each cell of the grid, two flat triangles
		for i in cols.size() - 1:
			var a0: Vector3 = grid[j][i]
			var a1: Vector3 = grid[j][i + 1]
			var b0: Vector3 = grid[j + 1][i]
			var b1: Vector3 = grid[j + 1][i + 1]
			var out := Vector3((a0 + a1 + b0 + b1).x, 0, (a0 + a1 + b0 + b1).z).normalized()
			pm.tri(a0, a1, b1, steel, out)
			pm.tri(a0, b1, b0, steel, out)
	var outline := []  # its rim: round the outline a strip back into the surface, the plate's thickness
	for i in cols.size():
		outline.append([0, i])
	for j in range(1, rows.size()):
		outline.append([j, cols.size() - 1])
	for i in range(cols.size() - 2, -1, -1):
		outline.append([rows.size() - 1, i])
	for j in range(rows.size() - 2, 0, -1):
		outline.append([j, 0])
	for k in outline.size():
		var u: Array = outline[k]
		var v: Array = outline[(k + 1) % outline.size()]
		var p0: Vector3 = grid[u[0]][u[1]]
		var p1: Vector3 = grid[v[0]][v[1]]
		pm.face(p0, p1, base[v[0]][v[1]], base[u[0]][u[1]], under, Vector3((p0 + p1).x, 0, (p0 + p1).z).normalized())
	var pmi := pm.commit(node, self, mesh_name)
	pmi.material_override = _armour_material(bool(look.get("pixel_body", false)), _px_ppm()) if "tex" in look.get("armour", []) 		else _plate_material()


## A faceted steel band round a limb loft (the refined hardsuit's wrist cuffs): rings [y, how far out from the
## loft's surface there], an octagon each, the pauldrons' textured metal.
func _band(node: Node3D, secs: Array, rings: Array, mesh_name: String) -> void:
	var pm := MB.new()
	pm.flat = true
	pm.uv_cyl = 14.0
	var steel := Color("#6f7a8e")
	for i in rings.size() - 1:
		var qa := _sec_at(secs, float(rings[i][0]))
		var qb := _sec_at(secs, float(rings[i + 1][0]))
		var ga := float(rings[i][1]) * 2.0
		var gb := float(rings[i + 1][1]) * 2.0
		pm.frustum(Transform3D.IDENTITY, oct(float(qa[1]) + ga, float(qa[2]) + ga, 0.011, 0, float(qa[3])), rings[i][0],
			oct(float(qb[1]) + gb, float(qb[2]) + gb, 0.011, 0, float(qb[3])), rings[i + 1][0],
			steel.darkened(0.12) if i == 0 else steel, (1 if i == 0 else 0) | (2 if i == rings.size() - 2 else 0))
	var pmi := pm.commit(node, self, mesh_name)
	pmi.material_override = _armour_material(bool(look.get("pixel_body", false)), _px_ppm()) if "tex" in look.get("armour", []) 		else _plate_material()


## A point on a smooth loft's section (the superellipse _round_sec builds) at an angle round it from the front's centre
## (0 = straight ahead, -z; + towards +x), and the surface's outward normal there, both as (x, z).
static func _leg_surf(q: Array, ang: float) -> Array:
	var a := float(q[1]) * 0.5
	var b := float(q[2]) * 0.5
	var cz := float(q[3]) if q.size() > 3 else 0.0
	var t := -PI * 0.5 + ang
	var c := cos(t)
	var sn := sin(t)
	var x := a * signf(c) * pow(absf(c), 2.0 / ROUND_P)
	var z := b * signf(sn) * pow(absf(sn), 2.0 / ROUND_P)
	var nx := signf(x) * pow(absf(x) / a, ROUND_P - 1.0) / a
	var nz := signf(z) * pow(absf(z) / b, ROUND_P - 1.0) / b
	return [Vector2(x, cz + z), Vector2(nx, nz).normalized()]


## A raised, bevelled plate: its outline (x, y points) sits back at edge_z(y), an inset copy of it (the face, inset m
## towards the middle; along the ridge side too) stands forward at face_z(y); facets join them (the bevel), flat facets.
static func _bevel_plate(pm: MB, pts: Array, inset: float, face_z: Callable, edge_z: Callable, col: Color) -> void:
	var n := pts.size()
	var c := Vector2.ZERO
	for q in pts:
		c += q
	c /= n
	var o := []
	var f := []
	for q in pts:
		var d: Vector2 = c - q
		var qi: Vector2 = q + d.normalized() * minf(inset, d.length() * 0.5)
		o.append(Vector3(q.x, q.y, edge_z.call(q.y)))
		f.append(Vector3(qi.x, qi.y, face_z.call(qi.y)))
	var fc := Vector3(c.x, c.y, face_z.call(c.y))
	for i in n:  # the face: a fan from its centre (so a sloped face stays on its slope)
		var j := (i + 1) % n
		pm.tri(fc, f[i], f[j], col, Vector3(0, 0, -1))
	for i in n:  # the bevel round it, darker
		var j := (i + 1) % n
		var out: Vector3 = (o[i] + o[j]) * 0.5 - fc
		out.z = -0.4 * out.length()
		pm.tri(f[i], o[i], o[j], col.darkened(0.12), out)
		pm.tri(f[i], o[j], f[j], col.darkened(0.12), out)


## A flat plate (points in x, y) lying on a surface whose front z at height y is front(y), t thick behind it: the face,
## its back and its edge walls.
static func _flat_plate(pm: MB, pts: Array, front: Callable, t: float, col: Color) -> void:
	var f := []
	var b := []
	for q in pts:
		var z: float = front.call(q.y)
		f.append(Vector3(q.x, q.y, z))
		b.append(Vector3(q.x, q.y, z + t))
	var n := pts.size()
	var cf := Vector3.ZERO
	for v in f:
		cf += v
	cf /= n
	for i in range(1, n - 1):
		pm.tri(f[0], f[i], f[i + 1], col, Vector3(0, 0, -1))
	for i in n:
		var j := (i + 1) % n
		var out: Vector3 = ((f[i] + f[j]) * 0.5 - cf)
		out.z = 0.0
		pm.tri(f[i], f[j], b[j], col.darkened(0.15), out)
		pm.tri(f[i], b[j], b[i], col.darkened(0.15), out)


## The pauldrons' textured metal (the Developer 2026-10-28: "try a gpt texture"): the gloss shader with the texture
## Sunburst painted (assets/sprites/armour_plate.png, nearest-filtered: pixel art) multiplied over the vertex colours.
const ARMOUR_TEX := "res://assets/sprites/armour_plate.png"
static var _armour_mats := {}


## The body's pixel shading grid: the head's own pixels (texels per metre, without the ChibiPixel3D picture's k).
func _px_ppm() -> float:
	if look.has("body_ppm"):  # (the finer-head comparison, 2026-10-31: the c70 head on the 96 body)
		return float(look["body_ppm"])
	return HEAD_PPM * (GPT_C70_K if str(look.get("head_gpt", "")) == "c70" else 1.0)


static func _armour_material(pixel := false, ppm := HEAD_PPM) -> ShaderMaterial:
	var key := "%s/%d" % [pixel, int(ppm)]
	if not _armour_mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/suit_gloss.gdshader")
		for k in GLOSS["semi_med"]:
			mat.set_shader_parameter(k, GLOSS["semi_med"][k])
		mat.set_shader_parameter("albedo_tex", load(ARMOUR_TEX))
		mat.set_shader_parameter("use_tex", true)
		mat.set_shader_parameter("pixelate", pixel)
		mat.set_shader_parameter("texels_per_m", ppm)
		_armour_mats[key] = mat
	return _armour_mats[key]


## Plain metal plates (the knee guards): the gloss shader, no texture, no pixel dither: clean flat facets.
static var _plate_mat: ShaderMaterial


static func _plate_material() -> ShaderMaterial:
	if _plate_mat == null:
		_plate_mat = ShaderMaterial.new()
		_plate_mat.shader = load("res://shaders/suit_gloss.gdshader")
		for k in GLOSS["semi_med"]:
			_plate_mat.set_shader_parameter(k, GLOSS["semi_med"][k])
		_plate_mat.set_shader_parameter("band_soft", 0.0)
	return _plate_mat


## The surface z of a SMOOTH (rounded) loft at height y, across at x (front: side -1, back: 1): the superellipse the
## rounded sections are, so a line laid on it hugs the body instead of floating off its curve.
static func _round_z(secs: Array, y: float, x: float, side: float) -> float:
	var q := _sec_at(secs, y)
	var hw := float(q[1]) * 0.5
	var u := clampf(absf(x) / maxf(hw, 0.001), 0.0, 0.97)
	return float(q[3]) + side * float(q[2]) * 0.5 * pow(1.0 - pow(u, ROUND_P), 1.0 / ROUND_P)


## The smooth loft's surface z at (x, y) on the polygon itself (the ring's flat facets, not the ideal curve: the front's
## facet lies a little inside it).
static func _facet_z(secs: Array, y: float, x: float, side: float) -> float:
	var q := _sec_at(secs, y)
	var r := _round_sec(float(q[1]), float(q[2]), float(q[3]))
	for i in r.size():
		var a := r[i]
		var b := r[(i + 1) % r.size()]
		if signf(a.y - float(q[3])) == signf(side) and signf(b.y - float(q[3])) == signf(side) and (x - a.x) * (x - b.x) <= 0.0 and a.x != b.x:
			return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
	return _round_z(secs, y, x, side)


static var _mark_exact := false  # (the refined base: the marks laid on the smoothed surface itself)
## A line in any direction on a smooth loft's front / back (its width across the line, not just across x), from
## (x0, y0) to (x1, y1): the body glove's anatomy hints.
static func _mark(m: MB, secs: Array, x0: float, y0: float, x1: float, y1: float, w: float, col: Color, side := -1.0) -> void:
	# (the Developer 2026-10-29: on the base, the stomach's lines stuck out past its front edge in profile: they were laid
	# on the sections' straight-line surface, the mesh is the smoothed one between them)
	var off := 0.0025
	if _mark_exact and _smooth_build and secs.size() >= 3:
		secs = _subdivided(secs)
		off = 0.0003  # (a hair off the facet: any more stood out past the profile)
	var d := Vector2(x1 - x0, y1 - y0)
	var n := 6
	var pp := Vector2(-d.y, d.x).normalized() * w * 0.5 if d.length() > 0.0001 else Vector2(w * 0.5, 0)
	for k in n:
		var a := Vector2(x0, y0) + d * (float(k) / n)
		var b := Vector2(x0, y0) + d * (float(k + 1) / n)
		var pts: Array[Vector3] = []
		for q in [a - pp, a + pp, b + pp, b - pp]:
			pts.append(Vector3(q.x, q.y, (_facet_z(secs, q.y, q.x, side) if _mark_exact else _round_z(secs, q.y, q.x, side)) + side * off))
		m.face(pts[0], pts[1], pts[2], pts[3], col, Vector3(0, 0.1, side))


## A piping line on a smooth loft's front (side -1) or back (1), from (x0, y0) to (x1, y1), w wide.
static func _pipe(m: MB, secs: Array, x0: float, y0: float, x1: float, y1: float, w: float, col: Color, side := -1.0) -> void:
	var n := 12
	for k in n:
		var ta := float(k) / n
		var tb := float(k + 1) / n
		var ya := lerpf(y0, y1, ta)
		var yb := lerpf(y0, y1, tb)
		var xa := lerpf(x0, x1, ta)
		var xb := lerpf(x0, x1, tb)
		var za := _round_z(secs, ya, xa, side) + side * 0.002
		var zb := _round_z(secs, yb, xb, side) + side * 0.002
		m.face(Vector3(xa - w * 0.5, ya, za), Vector3(xa + w * 0.5, ya, za), Vector3(xb + w * 0.5, yb, zb),
			Vector3(xb - w * 0.5, yb, zb), col, Vector3(0, 0.2, side))


static func _material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = true
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		_mat.roughness = 1.0
		_mat.metallic_specular = 0.0
		_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return _mat


# ---------------------------------------------------------------- mesh builder
class MB:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var tris := 0
	var mark := 1.0  # vertex alpha: Chibi.DECAL on the flat decals (the outline shader leaves them out)
	var cloth := 1.0  # vertex alpha on the refined base's clothes (> 0.75, so they keep the outline): CLOTH_DENIM / CLOTH_KNIT
		# pick the fabric texture in shaders/suit_gloss.gdshader
	var decal_a := Chibi.DECAL  # (dq's vertex alpha: Chibi.CLOTH_DENIM_DECAL for the pockets, a decal in the denim)
	var flat := false  # (metal: keep the flat facets' own normals even in a smooth build)
	var uv_cyl := 0.0  # > 0: UVs projected round the part's Y axis, this many texture repeats per metre up it (a texture)

	## Adds a triangle; winding/normal chosen so the face points along `out`.
	func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector3) -> void:
		var n := (c - a).cross(b - a)
		if n.length_squared() < 1e-12:
			return
		if n.dot(out) < 0.0:
			var tmp := b
			b = c
			c = tmp
			n = -n
		n = n.normalized()
		var vc := Color(col.r, col.g, col.b, mark if mark < 1.0 else cloth)
		for v in [a, b, c]:
			verts.append(v)
			norms.append(n)
			cols.append(vc)
		tris += 1

	## Prism/frustum between two convex XZ polygons (same vertex count). caps: 1 bottom, 2 top.
	## `skip` = side indices (side i joins vertex i and i+1) left open; `inner` (alpha > 0) also adds
	## inward-facing walls in that colour (a lining you can see through the opening).
	func frustum(xf: Transform3D, p0: PackedVector2Array, y0: float, p1: PackedVector2Array, y1: float,
			col: Color, caps := 3, top_col := Color(0, 0, 0, 0), skip: Array = [], inner := Color(0, 0, 0, 0)) -> void:
		var n := p0.size()
		var ctr := Vector3.ZERO
		for i in n:
			ctr += Vector3(p0[i].x, y0, p0[i].y) + Vector3(p1[i].x, y1, p1[i].y)
		ctr /= 2.0 * n
		var tc := col if top_col.a == 0.0 else top_col
		for i in n:
			if i in skip:
				continue
			var j := (i + 1) % n
			var a := Vector3(p0[i].x, y0, p0[i].y)
			var b := Vector3(p0[j].x, y0, p0[j].y)
			var c := Vector3(p1[j].x, y1, p1[j].y)
			var d := Vector3(p1[i].x, y1, p1[i].y)
			var out := xf.basis * ((a + b + c + d) * 0.25 - ctr)
			tri(xf * a, xf * b, xf * c, col, out)
			tri(xf * a, xf * c, xf * d, col, out)
			if inner.a > 0.0:
				tri(xf * a, xf * b, xf * c, inner, -out)
				tri(xf * a, xf * c, xf * d, inner, -out)
		if caps & 1:
			for i in range(1, n - 1):
				tri(xf * Vector3(p0[0].x, y0, p0[0].y), xf * Vector3(p0[i].x, y0, p0[i].y),
					xf * Vector3(p0[i + 1].x, y0, p0[i + 1].y), col, xf.basis * Vector3.DOWN)
		if caps & 2:
			for i in range(1, n - 1):
				tri(xf * Vector3(p1[0].x, y1, p1[0].y), xf * Vector3(p1[i].x, y1, p1[i].y),
					xf * Vector3(p1[i + 1].x, y1, p1[i + 1].y), tc, xf.basis * Vector3.UP)

	## Axis-aligned box from min to max corner.
	func box(mn: Vector3, mx: Vector3, col: Color, caps := 3, xf := Transform3D.IDENTITY) -> void:
		var r := Chibi.rect(mx.x - mn.x, mx.z - mn.z, (mn.x + mx.x) * 0.5, (mn.z + mx.z) * 0.5)
		frustum(xf, r, mn.y, r, mx.y, col, caps)

	## Flat quad in the XY plane facing -Z (face decals). rot = roll in radians.
	func quad(c: Vector3, w: float, h: float, col: Color, rot := 0.0) -> void:
		dq(Transform3D(Basis.IDENTITY, c), 0.0, 0.0, w, h, col, 0.0, rot)

	## Decal quad centred at (cx, cy, z) in the frame `xf`, facing the frame's -Z.
	func dq(xf: Transform3D, cx: float, cy: float, w: float, h: float, col: Color, z := 0.0, rot := 0.0) -> void:
		var pts: Array[Vector3] = []
		for p in [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h)]:
			var q: Vector2 = (p * 0.5).rotated(rot)
			pts.append(xf * Vector3(cx + q.x, cy + q.y, z))
		var out := xf.basis * Vector3.FORWARD
		mark = decal_a
		tri(pts[0], pts[1], pts[2], col, out)
		tri(pts[0], pts[2], pts[3], col, out)
		mark = 1.0

	## Arbitrary quad a-b-c-d facing `out`.
	func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector3) -> void:
		mark = Chibi.DECAL
		tri(a, b, c, col, out)
		tri(a, c, d, col, out)
		mark = 1.0

	## Polygon (XY, may be concave) extruded from z0 (front, facing -Z) back to z1, in frame `xf`.
	## Back face omitted; edges in `skip_edges` (index i = edge i -> i+1) omitted; with `no_under`
	## downward-facing edges are omitted too (never seen from the top-down camera).
	func slab(poly: PackedVector2Array, z0: float, z1: float, col: Color, skip_edges: Array = [],
			xf := Transform3D.IDENTITY, no_under := false) -> void:
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
			var n0 := poly.size()
			var remap := []
			for e in skip_edges:
				remap.append((n0 - 2 - int(e) + n0) % n0)
			skip_edges = remap
		var idx := Geometry2D.triangulate_polygon(poly)
		var fwd := xf.basis * Vector3.FORWARD
		for k in range(0, idx.size(), 3):
			var a := poly[idx[k]]
			var b := poly[idx[k + 1]]
			var c := poly[idx[k + 2]]
			tri(xf * Vector3(a.x, a.y, z0), xf * Vector3(b.x, b.y, z0), xf * Vector3(c.x, c.y, z0), col, fwd)
		var n := poly.size()
		for i in n:
			if i in skip_edges:
				continue
			var a := poly[i]
			var b := poly[(i + 1) % n]
			var e := b - a
			var o2 := Vector2(e.y, -e.x)
			if no_under and o2.normalized().y < -0.35:
				continue
			var out := xf.basis * Vector3(o2.x, o2.y, 0)
			tri(xf * Vector3(a.x, a.y, z0), xf * Vector3(b.x, b.y, z0), xf * Vector3(b.x, b.y, z1), col, out)
			tri(xf * Vector3(a.x, a.y, z0), xf * Vector3(b.x, b.y, z1), xf * Vector3(a.x, a.y, z1), col, out)

	## The faceted mesh (flat normals: the low-poly shading) with SMOOTHED normals in the tangents: the outline grows
	## along those, one closed shell (grown along the flat normals its faces split apart and the ink floats, 2026-10-24).
	func _mesh() -> ArrayMesh:
		var acc := {}
		for i in verts.size():
			if cols[i].a < 0.75:
				continue  # (decals don't bend the body's shell)
			var k := Vector3i((verts[i] * 10000.0).round())
			acc[k] = acc.get(k, Vector3.ZERO) + norms[i]
		var tan := PackedFloat32Array()
		tan.resize(verts.size() * 4)
		for i in verts.size():
			var sn: Vector3 = norms[i]
			if cols[i].a >= 0.75:
				var a: Vector3 = acc[Vector3i((verts[i] * 10000.0).round())]
				if a.length_squared() > 1e-8:
					sn = a.normalized()
			tan[i * 4] = sn.x
			tan[i * 4 + 1] = sn.y
			tan[i * 4 + 2] = sn.z
			tan[i * 4 + 3] = 1.0
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_NORMAL] = norms
		if Chibi._smooth_build and not flat:  # (the smooth trial: shade with the smoothed normals too, decals keep their flat ones)
			var sm := PackedVector3Array(norms)
			for i in verts.size():
				if cols[i].a >= 0.75:
					sm[i] = Vector3(tan[i * 4], tan[i * 4 + 1], tan[i * 4 + 2])
			arr[Mesh.ARRAY_NORMAL] = sm
		arr[Mesh.ARRAY_TANGENT] = tan
		arr[Mesh.ARRAY_COLOR] = cols
		if uv_cyl > 0.0:  # (round the Y axis: u = the angle, two repeats round; v = the height)
			var uv := PackedVector2Array()
			uv.resize(verts.size())
			for i in verts.size():
				var v := verts[i]
				uv[i] = Vector2((atan2(v.x, v.z) / TAU + 0.5) * 2.0, -v.y * uv_cyl)
			arr[Mesh.ARRAY_TEX_UV] = uv
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return am

	func commit(parent: Node3D, chibi: Chibi, name := "mesh") -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.name = name
		if tris > 0:
			mi.mesh = _mesh()
		mi.material_override = Chibi._ramp_material() if bool(chibi.look.get("refine", false)) else (
			Chibi._gloss_material(str(chibi.look.get("gloss", "")), bool(chibi.look.get("pixel_body", false)), chibi._px_ppm()) if str(chibi.look.get("gloss", "")) != ""
			else Chibi._material_2s() if bool(chibi.look.get("smooth", false)) else Chibi._material())
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		chibi.tri_count += tris
		return mi


static func rect(w: float, d: float, cx := 0.0, cz := 0.0) -> PackedVector2Array:
	return PackedVector2Array([Vector2(cx - w * 0.5, cz - d * 0.5), Vector2(cx + w * 0.5, cz - d * 0.5),
		Vector2(cx + w * 0.5, cz + d * 0.5), Vector2(cx - w * 0.5, cz + d * 0.5)])


## Hexagon (front corners pointed sideways) in XZ: flat front and back.
static func hexa(w: float, d: float, c: float, cx := 0.0, cz := 0.0) -> PackedVector2Array:
	var hw := w * 0.5
	var hd := d * 0.5
	return PackedVector2Array([Vector2(cx - hw + c, cz - hd), Vector2(cx + hw - c, cz - hd), Vector2(cx + hw, cz),
		Vector2(cx + hw - c, cz + hd), Vector2(cx - hw + c, cz + hd), Vector2(cx - hw, cz)])


## Octagon (chamfered rectangle) in XZ.
static func oct(w: float, d: float, c: float, cx := 0.0, cz := 0.0) -> PackedVector2Array:
	var hw := w * 0.5
	var hd := d * 0.5
	return PackedVector2Array([
		Vector2(cx - hw + c, cz - hd), Vector2(cx + hw - c, cz - hd), Vector2(cx + hw, cz - hd + c),
		Vector2(cx + hw, cz + hd - c), Vector2(cx + hw - c, cz + hd), Vector2(cx - hw + c, cz + hd),
		Vector2(cx - hw, cz + hd - c), Vector2(cx - hw, cz - hd + c)])


static func _pivot(parent: Node3D, n: String, pos: Vector3) -> Node3D:
	var p := Node3D.new()
	p.name = n
	p.position = pos
	parent.add_child(p)
	return p


## Face plane z at head-space height y.
static func _fz(y: float) -> float:
	return FACE_Z + (y - FACE_Y) * tan(FACE_TILT)


## Frame on the (tilted) face plane: origin on the eye line, x across, y up the face, -z out of the face.
static func _face_xf(dz := 0.0) -> Transform3D:
	var b := Basis(Vector3.RIGHT, FACE_TILT)
	return Transform3D(b, Vector3(0, FACE_Y, FACE_Z) + b * Vector3(0, 0, dz))


# ---------------------------------------------------------------- build
## Body proportions (the style sheet's sprite row: ~2.8 sprite heads tall, head wider than the shoulders,
## short legs with big knee pads). Lofts are [y, width, depth, z-centre] sections (ascending y).
static func _body_def(male: bool) -> Dictionary:
	if male:  # broad shoulders, a straight flat torso, narrow hips
		return {
			"hip_y": 0.45, "leg_x": 0.054, "thigh": 0.21, "shin": 0.225, "head_s": 0.7, "sh_x": 0.124, "sh_y": 0.25,
			"head_y": 0.3, "arm_w": 1.0, "upper": 0.14, "fore": 0.125, "leg_w": 0.98, "k": 0.92,
			"pelvis": [[-0.05, 0.138, 0.098, 0.004], [-0.015, 0.16, 0.108, 0.004], [0.035, 0.168, 0.106, 0.0]],
			"torso": [[0.03, 0.17, 0.108, 0.0], [0.1, 0.184, 0.108, 0.0], [0.18, 0.24, 0.128, -0.004],
				[0.235, 0.266, 0.116, 0.0], [0.262, 0.19, 0.095, 0.008]],
			"plate": [[0.13, 0.062], [0.175, 0.09], [0.235, 0.08]],
		}
	# women: an hourglass, a narrow waist between a full bust and wide hips, narrower shoulders (arms 5 % thinner, 0.82 -> 0.779, the Developer 2026-11-01)
	return {
		"hip_y": 0.43, "leg_x": 0.06, "thigh": 0.2, "shin": 0.215, "head_s": 0.72, "sh_x": 0.094, "sh_y": 0.226,
		"head_y": 0.285, "arm_w": 0.779, "upper": 0.13, "fore": 0.118, "leg_w": 1.04, "k": 0.8,
		"pelvis": [[-0.05, 0.17, 0.112, 0.008], [-0.012, 0.236, 0.134, 0.01], [0.035, 0.168, 0.112, 0.0]],
		# (the bust over several rings, a fuller curve underneath: one ring pushed forward read as a wedge, 2026-10-24)
		"torso": [[0.03, 0.158, 0.106, 0.0], [0.075, 0.11, 0.086, 0.0], [0.11, 0.134, 0.104, -0.006],
			[0.122, 0.152, 0.13, -0.015], [0.134, 0.166, 0.146, -0.02], [0.15, 0.174, 0.152, -0.022],
			[0.166, 0.174, 0.144, -0.02], [0.184, 0.17, 0.13, -0.013], [0.2, 0.168, 0.112, -0.006],
			[0.218, 0.162, 0.1, 0.0], [0.235, 0.138, 0.088, 0.006]],
		"plate": [[0.118, 0.048], [0.15, 0.072], [0.2, 0.062]],
	}


## THE REFINE TRIAL (look["refine"], the Developer 2026-10-27, one chibi only): the body taller under
## the same head (legs, torso and arms stretched, widths kept), so slightly older proportions; see also _build's
## slimmer tapered limbs, the waist seam and the hand-set colour ramp (shaders/chibi_ramp.gdshader).
## Round 2: most of the extra height in the legs (REFINE_LEGS), the torso only a little (REFINE_TORSO): longer
## legs read older; a stretched waist read long-bodied. The legs a touch further apart (a gap between the thighs).
const REFINE_LEGS := 1.16
const REFINE_TORSO := 1.06
const REFINE_ARMS := 1.1


static func _refined(d: Dictionary) -> Dictionary:
	var k := REFINE_TORSO
	for key in ["hip_y", "thigh", "shin"]:
		d[key] = float(d[key]) * REFINE_LEGS
	for key in ["sh_y", "head_y"]:
		d[key] = float(d[key]) * k
	for key in ["upper", "fore"]:
		d[key] = float(d[key]) * REFINE_ARMS
	d["leg_x"] = float(d["leg_x"]) + 0.005
	d["pelvis"] = _scaled(d["pelvis"], 1.0, k)
	d["torso"] = _scaled(d["torso"], 1.0, k)
	var pl := []
	for p in d["plate"]:
		pl.append([float(p[0]) * k, p[1]])
	d["plate"] = pl
	return d


## THE HUMAN TRIAL (look["human"], the Developer 2026-10-28, for the new lobby): "a slightly more human chibi".
## The refine trial's slim limbs and ramp, pushed further: about 4 heads tall instead of 2.8 (legs and arms longer,
## the torso a little), and the pixel head drawn smaller (HUMAN_HEAD_PPM texels per metre instead of 96) with more
## pixels in the face (the new lobby renders at a bigger pixel size).
const HUMAN_LEGS := 1.22   # (on top of the refine's)
const HUMAN_TORSO := 1.1
const HUMAN_ARMS := 1.18
const HUMAN_HEAD_PPM := 128.0
## THE HD HEAD TRIAL (look["head_hd"], the Developer 2026-10-28): a modelled head with more realistic proportions
## (tools/pixel_heads/make_heads_hd.py), 64 x 80 cells with more pixels in the face, still recoloured per look.
const HD_HEAD_ATLAS := preload("res://assets/sprites/pilot_heads_hd.png")
const HD_HEAD_CELL := Vector2i(64, 80)
const HD_HEAD_ANCHOR := Vector2i(32, 62)  # (make_heads_hd.py ANCHOR: the model's own neck point)
const HD_HEAD_PPM := 144.0  # (its 1.45 px per model unit: the head ~0.86 x the old one's size)
## THE GPT HEAD TRIAL (look["head_gpt"] = 48 or 64, the Developer 2026-10-28): the head painted by GPT Image 2.5
## Sunburst and fitted to the atlas (tools/pixel_heads/gpt_heads.py): 48 = the current cell / neck point / size,
## 64 = the HD cell (as head_hd).
const GPT_HEAD_ATLAS_48 := preload("res://assets/sprites/pilot_heads_gpt48.png")
const GPT_HEAD_ATLAS_64 := preload("res://assets/sprites/pilot_heads_gpt64.png")
const GPT_HEAD_ATLAS_C48 := preload("res://assets/sprites/pilot_heads_gptc48.png")  # ("c48": the chibi head, face refined)
## The c48 atlas's rows: the refined face's hairstyles (look["gpt_hair"]; Sunburst takes in docs/art/pilots/gpt_heads/)
## Four faces x five hairstyles: the young woman (no prefix), the young man (m_), the older man (mo_), the older
## woman (fo_), every face drawn with every one of its sex's styles (tools/pixel_heads/build_gpt_c48.sh)
const GPT_C48_HAIR := ["bob", "long", "lowpony", "wolf", "buns", "m_short", "m_crew", "m_undercut", "m_shaggy", "m_slick",
	"mo_short", "mo_crew", "mo_undercut", "mo_shaggy", "mo_slick", "fo_bob", "fo_long", "fo_lowpony", "fo_wolf", "fo_buns",
	"a2_lowpony", "a3_lowpony",  # (TRIAL 2026-10-28: the Developer's adult-style sheet, styles 2 and 3, low ponytail only)
	"tachibana", "kurenai"]  # (the Developer 2026-10-30: the named cast's own hair on the veteran face; tools/pixel_heads/named_heads.py)
## THE 45-PIXEL HEAD TRIAL (look head_gpt "c70", the Developer 2026-10-28: "try again at 45 pix", after their adult-style
## sheet): Sunburst draws on a finer grid (docs/art/pilots/gpt_heads/prompt_adult*_45.txt), the head ~45 px wide
## instead of ~31: the 48 cell scaled 1.45 (cell, anchor, texels per metre), so the head is the same size in the world,
## its pixels smaller. gpt_heads.py --only=70 --f=5.514; rows GPT_C70_HAIR.
const GPT_C70_ATLAS := "res://assets/sprites/pilot_heads_gptc70.png"
const GPT_C70_K := 1.45
const GPT_C70_CELL := Vector2i(70, 92)
const GPT_C70_ANCHOR := Vector2i(35, 55)
const GPT_C70_HAIR := ["a2_lowpony", "a3_lowpony"]
## THE 62-PIXEL HEAD TRIAL (look head_gpt "c96", the Developer 2026-11-01): the 96 x 128 cell, drawn on the two-sheet
## grid (tools/pixel_heads/head_template.py --size=96), the 48 cell scaled 2.25 (texels per metre: the head a touch
## smaller than the cell, to match the others); the body stays at HEAD_PPM.
const GPT_C96_ATLAS := "res://assets/sprites/pilot_heads_gptc96.png"
const GPT_C96_K := 2.25  # (2.0 drew her face ~12% bigger than the others: the Developer 2026-11-01 "too big on the body")
const GPT_C96_CELL := Vector2i(96, 128)
const GPT_C96_ANCHOR := Vector2i(48, 76)
const GPT_C96_HAIR := ["new_lowpony"]
## THE MATURE HEAD (look head_gpt "pl", the creator's MODEL: Mature, the Developer 2026-11-02): the PixelLab adult
## face (docs/art/pilots/pixellab/mature_cute) and its hairstyles, recoloured through the look's palette like the others
## (tools/pixel_heads/pixellab_atlas.py); the head ~36 px wide, drawn the size of the c70 head in the world.
const PL_ATLAS := "res://assets/sprites/pilot_heads_pl.png"
const PL_K := 1.4  # (an adult head: ~85 % of the c70 head's width (1.45 x 36 / 44 = 1.19 would match it))
const PL_CELL := Vector2i(64, 80)
const PL_ANCHOR := Vector2i(32, 46)  # (the 3D neck top a few texels under the chin: a bit of neck shows)
const PL_HAIR := ["bald", "bob", "long", "lowpony", "pixie", "bun"]
## THE ANIME HEAD (look head_gpt "aw", the Developer 2026-11-02: "too big... attractive 2d anime woman style", "youve got
## a thick neck which will clash"): PixelLab again, finer (80 px images, the head ~45 px wide), no drawn neck (the 3D
## neck from the chin down), drawn smaller than the mature head; the refined hairstyles (pixellab_atlas.py --anime).
## The creator's MODEL: Mature is this head now.
const AW_ATLAS := "res://assets/sprites/pilot_heads_aw.png"
const AW_K := 2.6  # (~17 sprite px wide in the 96 px/m world: the body ~4.5 heads tall, adult anime proportions)
const AW_CELL := Vector2i(80, 112)
const AW_ANCHOR := Vector2i(40, 74)
const AW_HAIR := ["bald", "wolf", "long", "lowpony", "buns", "bob"]
const HD_NECK := 1.3  # the 3D neck a little thicker under it (a real neck, not a chibi's stalk)


static func _humanised(d: Dictionary) -> Dictionary:
	for key in ["hip_y", "thigh", "shin"]:
		d[key] = float(d[key]) * HUMAN_LEGS
	for key in ["sh_y", "head_y"]:
		d[key] = float(d[key]) * HUMAN_TORSO
	for key in ["upper", "fore"]:
		d[key] = float(d[key]) * HUMAN_ARMS
	d["pelvis"] = _scaled(d["pelvis"], 1.0, HUMAN_TORSO)
	d["torso"] = _scaled(d["torso"], 1.0, HUMAN_TORSO)
	var pl := []
	for p in d["plate"]:
		pl.append([float(p[0]) * HUMAN_TORSO, p[1]])
	d["plate"] = pl
	return d


## Measured limb sections (the GPT body trial: tools/pixel_heads/gpt_body_measure.py), stretched to reach `bottom`
## (and `top`, if given) with the end sections' own size, so the limb meets its joints.
static func _limb_secs(secs: Array, bottom: float, top := INF) -> Array:
	var r := []
	for q in secs:
		r.append([float(q[0]), float(q[1]), float(q[2]), float(q[3]) if q.size() > 3 else 0.0])
	r.sort_custom(func(a, b): return a[0] < b[0])
	if r[0][0] > bottom:
		r.insert(0, [bottom, r[0][1], r[0][2], r[0][3]])
	if top != INF and r[r.size() - 1][0] < top:
		var l: Array = r[r.size() - 1]
		r.append([top, l[1], l[2], l[3]])
	return r


## The ramp material (its own top-left sun, the shader's to_sun: the classic pixel-art key light).
static func _ramp_material() -> ShaderMaterial:
	if _ramp_mat == null:
		_ramp_mat = ShaderMaterial.new()
		_ramp_mat.shader = load("res://shaders/chibi_ramp.gdshader")
	return _ramp_mat

static var _ramp_mat: ShaderMaterial


## A flat strip on the OUTER SIDE of a limb loft (x = side), from y0 to y1, following its taper (the refine
## trial's piping: the old upright decal floated off the slimmer, tapered limbs).
## (2026-10-28: in short pieces along the limb, so it follows a calf's bulge instead of cutting a straight chord
## through it, where it sank under the surface)
static func _side_strip(m: MB, secs: Array, side: float, y0: float, y1: float, w: float, col: Color) -> void:
	var n := 6
	for k in n:
		var ya := lerpf(y0, y1, float(k) / n)
		var yb := lerpf(y0, y1, float(k + 1) / n)
		var a := _sec_at(secs, ya)
		var b := _sec_at(secs, yb)
		var xa := side * (float(a[1]) * 0.5 + 0.0015)
		var xb := side * (float(b[1]) * 0.5 + 0.0015)
		m.face(Vector3(xa, ya, a[3] - w * 0.5), Vector3(xa, ya, a[3] + w * 0.5), Vector3(xb, yb, b[3] + w * 0.5),
			Vector3(xb, yb, b[3] - w * 0.5), col, Vector3(side, 0, 0))


## Section polygon: chamfered octagon (or hexagon) of a loft section.
static func _sec(s: Array, octa: bool) -> PackedVector2Array:
	var c: float = minf(s[1], s[2]) * 0.3
	var cz: float = s[3] if s.size() > 3 else 0.0
	if _smooth_build:
		return _round_sec(s[1], s[2], cz)
	return oct(s[1], s[2], c, 0, cz) if octa else hexa(s[1], s[2], c, 0, cz)


## THE SMOOTH TRIAL (look["smooth"], the Developer 2026-10-28: "not quite so blocky"): the body's loft sections
## as rounded 12-gons (a squarish superellipse: still a little firm, not tubes) and smooth shading across each
## part (MB._mesh); the same sizes, so the proportions don't change. Armour, pads and boots keep their own shapes.
static var _smooth_build := false
const ROUND_N := 16
const ROUND_P := 2.3  # the superellipse power: 2 = an ellipse, higher = squarer (round 2: rounder, "a little more")


static func _round_sec(w: float, d: float, cz: float) -> PackedVector2Array:
	var r := PackedVector2Array()
	for i in ROUND_N:
		var t := TAU * (i + 0.5) / ROUND_N
		var c := cos(t)
		var sn := sin(t)
		r.append(Vector2(w * 0.5 * signf(c) * pow(absf(c), 2.0 / ROUND_P), cz + d * 0.5 * signf(sn) * pow(absf(sn), 2.0 / ROUND_P)))
	return r


## Stack of frustums through `secs`. caps: 1 bottom, 2 top.
static func _loft(m: MB, secs: Array, col: Color, octa := false, caps := 0, xf := Transform3D.IDENTITY) -> void:
	if _smooth_build and secs.size() >= 3:
		secs = _subdivided(secs)
	for k in secs.size() - 1:
		var a: Array = secs[k]
		var b: Array = secs[k + 1]
		var cp := (1 if (k == 0 and caps & 1) else 0) | (2 if (k == secs.size() - 2 and caps & 2) else 0)
		m.frustum(xf, _sec(a, octa), a[0], _sec(b, octa), b[0], col, cp)


## The smooth trial: a ring between each pair of sections, on a Catmull-Rom curve through them (the silhouette
## bends instead of kinking at each section).
static func _subdivided(secs: Array) -> Array:
	var r := []
	var n := secs.size()
	for k in n - 1:
		var p0: Array = secs[maxi(k - 1, 0)]
		var p1: Array = secs[k]
		var p2: Array = secs[k + 1]
		var p3: Array = secs[mini(k + 2, n - 1)]
		r.append(p1)
		var mid := []
		for i in 4:
			var a := float(p0[i]) if p0.size() > i else 0.0
			var b := float(p1[i]) if p1.size() > i else 0.0
			var c := float(p2[i]) if p2.size() > i else 0.0
			var d := float(p3[i]) if p3.size() > i else 0.0
			mid.append((-a + 9.0 * b + 9.0 * c - d) / 16.0)  # (Catmull-Rom at t = 0.5)
		mid[0] = (float(p1[0]) + float(p2[0])) * 0.5
		r.append(mid)
	r.append(secs[n - 1])
	return r


## A loft's section interpolated at height y.
static func _sec_at(secs: Array, y: float) -> Array:
	for k in secs.size() - 1:
		var a: Array = secs[k]
		var b: Array = secs[k + 1]
		if y <= b[0] or k == secs.size() - 2:
			var t := clampf((y - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			return [y, lerpf(a[1], b[1], t), lerpf(a[2], b[2], t),
				lerpf(a[3] if a.size() > 3 else 0.0, b[3] if b.size() > 3 else 0.0, t)]
	return secs[0]


## A section grown by `g` all round (a band over the surface).
static func _grown(sec: Array, g: float) -> Array:
	return [sec[0], sec[1] + g * 2.0, sec[2] + g * 2.0, sec[3] if sec.size() > 3 else 0.0]


static func _grown_secs(secs: Array, g: float) -> Array:
	var r := []
	for sc in secs:
		r.append(_grown(sc, g))
	return r


## Scales a loft's widths/depths (sx) and heights (sy).
## Leg sections drawn as a side-view outline: rows [y, width, z], z the front (or with back_given, the back) and the
## other edge from line(y), into the loft's [y, width, depth, centre z] (front -z, back +z).
static func _fb_secs(rows: Array, line: Callable, back_given := false) -> Array:
	var r := []
	for q in rows:
		var y := float(q[0])
		var f := line.call(y) as float if back_given else float(q[2])
		var b := float(q[2]) if back_given else line.call(y) as float
		r.append([y, q[1], b - f, (b + f) * 0.5])
	return r


static func _scaled(secs: Array, sx: float, sy := 1.0) -> Array:
	var r := []
	for s in secs:
		r.append([s[0] * sy, s[1] * sx, s[2] * sx, (s[3] if s.size() > 3 else 0.0) * sx])
	return r


## Front surface z (flat front of a loft) at height y; side = 1.0 gives the flat back instead.
static func _front_z(secs: Array, y: float, side := -1.0) -> float:
	for k in secs.size() - 1:
		var a: Array = secs[k]
		var b: Array = secs[k + 1]
		if y <= b[0] or k == secs.size() - 2:
			var t := clampf((y - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			return lerpf(a[3] + side * a[2] * 0.5, b[3] + side * b[2] * 0.5, t)
	return 0.0


## Half width of a loft at height y.
static func _half_w(secs: Array, y: float) -> float:
	for k in secs.size() - 1:
		var a: Array = secs[k]
		var b: Array = secs[k + 1]
		if y <= b[0] or k == secs.size() - 2:
			return lerpf(a[1], b[1], clampf((y - a[0]) / (b[0] - a[0]), 0.0, 1.0)) * 0.5
	return 0.1


## A strap (or any band) lying on the flat front (side -1) or back (side 1) of a loft, from (x0, y0) to
## (x1, y1), `w` wide, following the surface through the sections in between.
static func _strap(m: MB, secs: Array, x0: float, y0: float, x1: float, y1: float, w: float, col: Color, side := -1.0) -> void:
	if absf(y1 - y0) < 0.001:  # horizontal band
		var za := _front_z(secs, y0 - w * 0.5, side) + side * 0.005
		var zb := _front_z(secs, y0 + w * 0.5, side) + side * 0.005
		m.face(Vector3(x0, y0 - w * 0.5, za), Vector3(x1, y0 - w * 0.5, za), Vector3(x1, y0 + w * 0.5, zb),
			Vector3(x0, y0 + w * 0.5, zb), col, Vector3(0, 0.3, side))
		return
	var ys: Array = [y0]
	for s in secs:
		if float(s[0]) > minf(y0, y1) and float(s[0]) < maxf(y0, y1):
			ys.append(float(s[0]))
	ys.append(y1)
	ys.sort()
	if y0 > y1:
		ys.reverse()
	var off := side * 0.004
	for k in ys.size() - 1:
		var ya: float = ys[k]
		var yb: float = ys[k + 1]
		var xa := lerpf(x0, x1, (ya - y0) / (y1 - y0))
		var xb := lerpf(x0, x1, (yb - y0) / (y1 - y0))
		var za := _front_z(secs, ya, side) + off
		var zb := _front_z(secs, yb, side) + off
		m.face(Vector3(xa - w * 0.5, ya, za), Vector3(xa + w * 0.5, ya, za), Vector3(xb + w * 0.5, yb, zb),
			Vector3(xb - w * 0.5, yb, zb), col, Vector3(0, 0.3, side))


## A small flat buckle on the front/back of a loft.
static func _buckle(m: MB, secs: Array, x: float, y: float, w: float, h: float, col: Color, side := -1.0) -> void:
	var z := _front_z(secs, y, side) + side * 0.007
	m.face(Vector3(x - w * 0.5, y - h * 0.5, z), Vector3(x + w * 0.5, y - h * 0.5, z), Vector3(x + w * 0.5, y + h * 0.5, z),
		Vector3(x - w * 0.5, y + h * 0.5, z), col, Vector3(0, 0.3, side))


## THE REFINED BASE's bare foot (knee space, the floor at -s): heel, a high instep under the ankle, the arch, a broad
## ball and the toes, lofted heel to toe; the toes' gaps and the big toe's nail drawn on the top.
static func _bare_foot(m: MB, side: float, s: float, lw: float, skin: Color) -> void:
	var heel := 0.034 * lw
	# (lofted along the foot: local y heel -> toe = world -z, local z = up; sections [along, width, height, centre height])
	var ft := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, -s, heel))
	# (round 2: the instep sloping all the way down from the ankle to thin, rounded toes; not a slipper's flat top)
	_loft(m, _scaled([[-0.006, 0.018, 0.012, 0.008], [0.0, 0.03, 0.024, 0.012], [0.012, 0.04, 0.042, 0.021], [0.03, 0.044, 0.052, 0.026],
		[0.05, 0.048, 0.042, 0.021], [0.07, 0.054, 0.031, 0.0155], [0.088, 0.058, 0.023, 0.0115],
		[0.103, 0.056, 0.016, 0.008], [0.114, 0.048, 0.011, 0.0055], [0.121, 0.03, 0.007, 0.0035]], lw), skin, true, 1 | 2, ft)
	var crease := skin.darkened(0.28)
	var tilt := Basis(Vector3.RIGHT, PI * 0.5 - 0.36)  # (a quad lying on the toes' slope, facing up and forward)
	for u in [0.0105, 0.0, -0.0095, -0.018]:  # the gaps between the toes (u: towards the inside of the foot)
		m.dq(Transform3D(tilt, Vector3(-side * u * lw, -s + 0.0145 * lw, heel - 0.109)), 0, 0, 0.0022, 0.014, crease)
	m.dq(Transform3D(tilt, Vector3(-side * 0.019 * lw, -s + 0.0118 * lw, heel - 0.114)), 0, 0, 0.007 * lw, 0.006,
		skin.lightened(0.18))  # the big toe's nail


## THE BASE'S BELT (look["belt"] "plain", the Developer 2026-10-29, reference
## docs/art/pilots/refined_casual/reference.webp; only with trousers, it runs through their loops): a wide black belt
## round the waistband (torso space), the leather tile on it, a square silver buckle in front with an oval slot, the
## belt's end tucked past it on her right, five navy loops over it (two either side of the buckle, two behind, one at
## the back's middle).
static func _belt(m: MB, tor: Array, pants_col: Color, col: Color) -> void:
	# (round 2: on the waistband above the hips' top (0.035): lower, the seat in front of it hid its bottom edge)
	var y0 := 0.0362
	var y1 := 0.0512
	var g := 0.0088  # (out over the waistband, 5.5 mm, and its stitching, 7.8)
	var bs := [_grown(_sec_at(tor, y0), g - 0.0015), _grown(_sec_at(tor, y0 + 0.002), g), _grown(_sec_at(tor, y1 - 0.002), g),
		_grown(_sec_at(tor, y1), g - 0.0015)]
	m.cloth = CLOTH_LEATHER
	_loft(m, bs, col, true)
	m.cloth = 1.0
	var bss := _subdivided(bs)
	var ym := (y0 + y1) * 0.5
	var zf := _facet_z(bss, ym, 0.0, -1.0)
	var steel := Color("#a9acb4")
	# the belt's end, tucked past the buckle (on her right: -x), a shade lighter where it lies over the belt
	m.dq(Transform3D(Basis.IDENTITY, Vector3(-0.022, ym, _facet_z(bss, ym, -0.022, -1.0) - 0.0012)), 0, 0, 0.026, (y1 - y0) * 0.8,
		col.lightened(0.06))
	# the buckle: a square plate, its bevelled rim a shade darker, the oval slot in the middle
	m.dq(Transform3D(Basis.IDENTITY, Vector3(0, ym, zf - 0.0022)), 0, 0, 0.027, 0.021, steel.darkened(0.25))
	m.dq(Transform3D(Basis.IDENTITY, Vector3(0, ym, zf - 0.0026)), 0, 0, 0.024, 0.018, steel)
	m.dq(Transform3D(Basis.IDENTITY, Vector3(0, ym, zf - 0.003)), 0, 0, 0.012, 0.0055, steel.darkened(0.4))
	for sx in [-1.0, 1.0]:  # (the slot's rounded ends)
		m.dq(Transform3D(Basis.IDENTITY, Vector3(sx * 0.006, ym, zf - 0.003)), 0, 0, 0.003, 0.0038, steel.darkened(0.4))
	# the loops: navy strips across the belt, a little proud of it
	for lp in [[-0.034, -1.0], [0.034, -1.0], [-0.03, 1.0], [0.03, 1.0], [0.0, 1.0]]:
		var lx: float = lp[0]
		var sd: float = lp[1]
		var z := _facet_z(bss, ym, lx, sd) + sd * 0.0014
		m.dq(Transform3D(Basis.IDENTITY if sd < 0.0 else Basis(Vector3.UP, PI), Vector3(lx, ym, z)), 0, 0, 0.007, (y1 - y0) + 0.006,
			pants_col)


## THE BASE'S COMBAT BOOT (look["boots"] "combat", the Developer 2026-10-29, reference
## docs/art/pilots/refined_casual/reference.webp: "the boots modular too"; round 4, "make them read as boots, a bit
## more detail, then a texture"): a chunky platform boot to mid-calf in knee space: a midsole slab over a separate
## heel block and forefoot outsole (an arch gap between them, lug teeth along their bottoms), a tall round toe box under
## a faceted toe cap, a ladder of four buckled straps (two over the instep, two round the shaft), a faceted heel panel
## up the back with a pull tab, a padded collar. The leather (and the straps) in the leather tile, CLOTH_LEATHER.
static func _combat_boot(m: MB, side: float, s: float, lw: float, calf: Array, col: Color) -> void:
	var sole := Color("#2b2b30")
	var strap := col.lightened(0.07)
	var metal := Color("#9a9ca4")
	var out := Basis(Vector3.UP, -side * PI * 0.5)  # (a decal facing out from the boot's outer side)
	# the shaft round the calf first: the sole is laid out from it (round 3, "seat the sole properly, no gaps")
	var sh := []
	for y in [-s + 0.012, -s + 0.045, -s + 0.07, -s + 0.095, -s + 0.112]:  # (from down inside the sole up)
		var q := _sec_at(calf, y)
		var t := clampf((-s + 0.095 - y) / 0.05, 0.0, 1.0)  # (fuller behind at the bottom, over the heel)
		sh.append([y, float(q[1]) + 0.022 * lw, float(q[2]) + (0.024 + 0.016 * t) * lw, float(q[3]) + 0.008 * t * lw])
	var qt: Array = sh[sh.size() - 1]
	sh.append([-s + 0.118, float(qt[1]) + 0.006, float(qt[2]) + 0.006, qt[3]])
	sh.append([-s + 0.124, float(qt[1]) + 0.002, float(qt[2]) + 0.002, qt[3]])
	m.cloth = CLOTH_LEATHER
	_loft(m, sh, col, false, 2)
	m.cloth = 1.0
	var q0: Array = sh[1]
	var heel := float(q0[3]) + float(q0[2]) * 0.5 + 0.002  # (the sole's back 2 mm behind the shaft's)
	var hw := maxf(float(q0[1]) / lw + 0.006, 0.066)
	var ft := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, -s, heel))  # (local y heel -> toe, local z up)
	# THE SOLE (chamfered, crisp): a solid heel block and a solid forefoot platform, each one piece floor to top (round
	# 4b: a midsole slab over thinner blocks read as two stacked tyres from the front), a bridge over the open arch
	var sm := _smooth_build
	_smooth_build = false
	_loft(m, _scaled([[0.0, hw - 0.006, 0.031, 0.0155], [0.006, hw, 0.031, 0.0155], [0.05, hw - 0.002, 0.031, 0.0155]], lw),
		sole, true, 1 | 2, ft)
	_loft(m, _scaled([[0.074, 0.074, 0.031, 0.0155], [0.118, 0.078, 0.031, 0.0155], [0.136, 0.072, 0.029, 0.0155],
		[0.149, 0.052, 0.022, 0.0155]], lw), sole, true, 1 | 2, ft)
	_loft(m, _scaled([[0.045, hw - 0.004, 0.013, 0.0245], [0.08, 0.072, 0.013, 0.0245]], lw), sole, true, 1 | 2, ft)
	_smooth_build = sm
	# the lug teeth: dark notches up from the bottom edge, along both sides of the heel block and the outsole
	var groove := sole.darkened(0.5)
	for sd in [-1.0, 1.0]:
		for along in [0.008, 0.024, 0.04, 0.082, 0.098, 0.114, 0.13]:
			var sw: float = (hw if along < 0.06 else 0.078) * 0.5 * lw
			m.dq(Transform3D(Basis(Vector3.UP, -sd * PI * 0.5), Vector3(sd * (sw + 0.0008), -s + 0.005, heel - along)), 0, 0,
				0.0045, 0.01, groove)
	# THE UPPER, sunk into the midsole: the heel counter, the instep rising into the shaft, a TALL round toe box
	# (round 4: high and bulbous, not long and low); [along, width, height] from 0.026 up
	var up := []
	for r in [[0.006, 0.056, 0.05], [0.018, 0.062, 0.07], [0.044, 0.066, 0.07], [0.07, 0.068, 0.056], [0.092, 0.072, 0.05],
			[0.112, 0.072, 0.046], [0.128, 0.064, 0.039], [0.138, 0.05, 0.029], [0.143, 0.032, 0.017]]:
		up.append([r[0], r[1], r[2], 0.026 + float(r[2]) * 0.5])
	var ups := _scaled(up, lw)
	m.cloth = CLOTH_LEATHER
	_loft(m, ups, col, true, 1 | 2, ft)
	# the toe cap: faceted (chamfered, not smoothed), over the front of the toe box, a shade lighter
	_smooth_build = false
	var cap := []
	for a in [0.1, 0.112, 0.124, 0.134, 0.141, 0.1455]:
		var q := _sec_at(ups, a)
		cap.append([a, float(q[1]) + 0.004, float(q[2]) + 0.003, float(q[3]) + 0.0005])
	_loft(m, cap, col.lightened(0.05), true, 2, ft)
	_smooth_build = sm
	# THE STRAPS: two over the instep (bands round the upper, their ends down in the sole), two round the shaft, a
	# buckle on the outside of each
	for a in [0.056, 0.078]:
		var qa := _sec_at(ups, a)
		m.cloth = CLOTH_LEATHER
		_loft(m, [_grown(_sec_at(ups, a - 0.0045), 0.0026), _grown(_sec_at(ups, a + 0.0045), 0.0026)], strap, true, 0, ft)
		m.cloth = 1.0
		m.dq(Transform3D(out, Vector3(side * (float(qa[1]) * 0.5 + 0.0036), -s + float(qa[3]) + float(qa[2]) * 0.18, heel - a)),
			0, 0, 0.011 * lw, 0.01, metal)
	for y in [-s + 0.092, -s + 0.11]:
		var a2 := _grown(_sec_at(sh, y - 0.0045), 0.0028)
		m.cloth = CLOTH_LEATHER
		_loft(m, [a2, _grown(_sec_at(sh, y + 0.0045), 0.0028)], strap, false, 1 | 2)
		m.cloth = 1.0
		m.dq(Transform3D(out, Vector3(side * (float(_sec_at(sh, y)[1]) * 0.5 + 0.0042), y, float(a2[3]))), 0, 0, 0.012 * lw, 0.011, metal)
	# THE HEEL PANEL up the back (faceted: two flat faces meeting in a ridge), and the pull tab over the collar
	var shs := _subdivided(sh)
	var pw := 0.016 * lw
	var ys := [-s + 0.03, -s + 0.05, -s + 0.07, -s + 0.088]
	var panel := col.lightened(0.04)
	for k in ys.size() - 1:
		var ya: float = ys[k]
		var yb: float = ys[k + 1]
		var za := _round_z(shs, ya, 0.0, 1.0) + 0.0025
		var zb := _round_z(shs, yb, 0.0, 1.0) + 0.0025
		var zea := _round_z(shs, ya, pw, 1.0) + 0.0015
		var zeb := _round_z(shs, yb, pw, 1.0) + 0.0015
		for sx in [-1.0, 1.0]:
			m.face(Vector3(0, ya, za), Vector3(sx * pw, ya, zea), Vector3(sx * pw, yb, zeb), Vector3(0, yb, zb), panel, Vector3(sx * 0.4, 0, 1))
	var zt := _round_z(shs, -s + 0.124, 0.0, 1.0) + 0.001
	m.dq(Transform3D(Basis(Vector3.UP, PI), Vector3(0, -s + 0.13, zt)), 0, 0, 0.014 * lw, 0.018, strap)  # the pull tab


## THE REFINED BASE's bare hand (elbow space, hanging: the palm towards the thigh): a palm, four fingers curling in a
## little towards the leg, the longest in the middle, and a thumb down the front.
static func _bare_hand(m: MB, side: float, fo: float, aw: float, skin: Color) -> void:
	# (round 2: the palm narrowing up into the wrist, its top tucked inside the forearm's end; the hand a touch further out
	# from the hip, clear of it)
	var out := Transform3D(Basis.IDENTITY, Vector3(side * 0.004 * aw, 0, 0))
	_loft(m, _scaled([[-fo - 0.05, 0.026, 0.054, -0.003], [-fo - 0.038, 0.031, 0.058, -0.004], [-fo - 0.018, 0.032, 0.054, -0.003],
		[-fo - 0.006, 0.032, 0.044, -0.003], [-fo + 0.006, 0.027, 0.036, -0.003]], aw), skin, false, 1 | 2, out)
	# (round 2: the fingers longer and side by side, a gentle curl that stays clear of the thigh)
	var curl := Basis(Vector3.BACK, -side * 0.12)  # (the fingertips a little in towards the thigh)
	for fi in 4:  # index (front) .. little finger (back)
		var fz: float = [-0.0162, -0.0054, 0.0054, 0.0158][fi]  # (side by side, no gaps)
		var fl: float = [0.04, 0.045, 0.041, 0.032][fi]
		# (round 3, "a bit chunky, the fingers need tapering": slimmer, narrowing to the tips)
		_loft(m, _scaled([[-fl, 0.0068, 0.0062], [-fl * 0.8, 0.0088, 0.0082], [-fl * 0.45, 0.0105, 0.0098], [0.008, 0.0118, 0.0108]], aw),
			skin, false, 1 | 2, Transform3D(curl, Vector3(side * 0.007 * aw, -fo - 0.046 * aw, fz * aw)))
	var th := Basis(Vector3.BACK, -side * 0.3) * Basis(Vector3.RIGHT, 0.38)  # (down, a little forward and in)
	_loft(m, _scaled([[-0.034, 0.0085, 0.008], [-0.026, 0.011, 0.0105], [-0.012, 0.0145, 0.0135], [0.004, 0.017, 0.016]], aw),
		skin, false, 1 | 2, Transform3D(th, Vector3(0, -fo - 0.022 * aw, -0.022 * aw)))


func _build() -> void:
	var officer: bool = look.get("officer", false)
	var accent := _col(look.get("suit"), Color("#d8dce6"))
	var skin: Color = SKIN_TONES[clampi(int(look.get("skin", 1)), 0, SKIN_TONES.size() - 1)]
	var hk: String = str(look.get("head", "human"))
	if not hk in HEADS:
		hk = "human"
	_male = str(look.get("body", "female")) == "male"
	_meme_head = hk != "human"
	_smooth_build = bool(look.get("smooth", false))
	var hu := bool(look.get("human", false))  # the human trial (_humanised): implies the refine trial
	if hu:
		look["refine"] = true
	var rf := bool(look.get("refine", false))  # the refine trial (_refined)
	var B := _refined(_body_def(_male)) if rf else _body_def(_male)
	if hu:
		B = _humanised(B)
	_head_ppm = HUMAN_HEAD_PPM if hu else HEAD_PPM
	_head_ppm *= float(look.get("head_ppm_k", 1.0))  # (ChibiPixel3D: the head at its room size in a picture drawn k up)
	var hd := bool(look.get("head_hd", false))  # THE HD HEAD TRIAL (tools/pixel_heads/hd_head_from_sheet.py)
	_head_atlas = HD_HEAD_ATLAS if hd else HEAD_ATLAS
	_head_cell = HD_HEAD_CELL if hd else HEAD_CELL
	_head_anchor = HD_HEAD_ANCHOR if hd else HEAD_ANCHOR
	if hd:
		_head_ppm = HD_HEAD_PPM
	_gpt_row = 0
	var gpt := int(look.get("head_gpt", 0)) if not look.get("head_gpt", 0) is String else 0
	if str(look.get("head_gpt", "")) == "c48":  # the original chibi head, its face refined by Sunburst (2026-10-28)
		_head_atlas = GPT_HEAD_ATLAS_C48
		_gpt_row = maxi(GPT_C48_HAIR.find(str(look.get("gpt_hair", "bob"))), 0)
	elif str(look.get("head_gpt", "")) == "c70":  # TRIAL: the finer head (~45 px wide), the same size in the world
		_head_atlas = load(GPT_C70_ATLAS)
		_head_cell = GPT_C70_CELL
		_head_anchor = GPT_C70_ANCHOR
		_head_ppm = HEAD_PPM * GPT_C70_K * float(look.get("head_ppm_k", 1.0))
		_gpt_row = maxi(GPT_C70_HAIR.find(str(look.get("gpt_hair", ""))), 0)
	elif str(look.get("head_gpt", "")) == "aw":  # the anime head (PixelLab, MODEL: Mature)
		_head_atlas = load(AW_ATLAS)
		_head_cell = AW_CELL
		_head_anchor = AW_ANCHOR
		_head_ppm = HEAD_PPM * AW_K * float(look.get("head_ppm_k", 1.0))
		_gpt_row = maxi(AW_HAIR.find(str(look.get("gpt_hair", ""))), 0)
	elif str(look.get("head_gpt", "")) == "pl":  # the first mature head (PixelLab; too big, kept to compare)
		_head_atlas = load(PL_ATLAS)
		_head_cell = PL_CELL
		_head_anchor = PL_ANCHOR
		_head_ppm = HEAD_PPM * PL_K * float(look.get("head_ppm_k", 1.0))
		_gpt_row = maxi(PL_HAIR.find(str(look.get("gpt_hair", ""))), 0)
	elif str(look.get("head_gpt", "")) == "c96":  # TRIAL: the 62 px head, the same size in the world
		_head_atlas = load(GPT_C96_ATLAS)
		_head_cell = GPT_C96_CELL
		_head_anchor = GPT_C96_ANCHOR
		_head_ppm = HEAD_PPM * GPT_C96_K * float(look.get("head_ppm_k", 1.0))
		_gpt_row = maxi(GPT_C96_HAIR.find(str(look.get("gpt_hair", ""))), 0)
	elif gpt == 48:
		_head_atlas = GPT_HEAD_ATLAS_48
	elif gpt == 64:
		_head_atlas = GPT_HEAD_ATLAS_64
		_head_cell = HD_HEAD_CELL
		_head_anchor = HD_HEAD_ANCHOR
		_head_ppm = HD_HEAD_PPM
	var ll := float(look.get("leg_len", 1.0))  # (look["leg_len"], the Developer 2026-10-28: longer legs, the lower body only)
	if ll != 1.0:
		B = B.duplicate(true)
		for key in ["hip_y", "thigh", "shin"]:
			B[key] = float(B[key]) * ll
	_B = B
	var I := Transform3D.IDENTITY
	_hip_y = B["hip_y"]
	var thigh_len: float = B["thigh"]
	var shin_len: float = B["shin"]
	_sit_y = 0.035 + thigh_len * 0.07 + shin_len  # seated: thighs level, shins down, boots flat on the floor (a chibi-sized seat)
	# THE MUSCULAR BUILD (look["muscle"], the Developer 2026-10-28: the refined male pilot): a fuller chest and
	# upper back (the torso's upper rings wider and deeper), broader shoulders, thicker arms; under 0 the other way
	var mu := float(look.get("muscle", 0.0))
	if mu != 0.0:  # (under 0: leaner than the plain body)
		B = B.duplicate(true)
		var tq := []
		for q in B["torso"]:
			var t := clampf((float(q[0]) - 0.08) / 0.16, 0.0, 1.0)  # (0 at the waist, 1 across the chest)
			tq.append([q[0], float(q[1]) * (1.0 + 0.1 * mu * t), float(q[2]) * (1.0 + 0.1 * mu * t), q[3] if q.size() > 3 else 0.0])
		B["torso"] = tq
		B["sh_x"] = float(B["sh_x"]) * (1.0 + 0.08 * mu)
		B["arm_w"] = float(B["arm_w"]) * (1.0 + 0.14 * mu)
	var aw: float = B["arm_w"]
	var lw: float = B["leg_w"]
	var gk: float = B["k"]  # overall girth/size factor for the small details

	body = _pivot(self, "body", Vector3.ZERO)
	# THE ADULT TRIAL (look["body_scale"], the Developer 2026-10-28): the whole 3D body scaled up under the
	# pixel head, which keeps its own texel size, so an adult head gets an adult-proportioned body (~6 heads)
	body.scale = Vector3.ONE * float(look.get("body_scale", 1.0))
	hips = _pivot(body, "hips", Vector3(0, _hip_y, 0))
	torso = _pivot(hips, "torso", Vector3.ZERO)
	head = _pivot(torso, "head", Vector3(0, B["head_y"], 0.018))
	head.scale = Vector3.ONE * float(B["head_s"])
	arm_l = _pivot(torso, "arm_l", Vector3(-B["sh_x"], B["sh_y"], 0.005))
	arm_r = _pivot(torso, "arm_r", Vector3(B["sh_x"], B["sh_y"], 0.005))
	elbow_l = _pivot(arm_l, "elbow_l", Vector3(0, -B["upper"], 0))
	elbow_r = _pivot(arm_r, "elbow_r", Vector3(0, -B["upper"], 0))
	thigh_l = _pivot(hips, "thigh_l", Vector3(-B["leg_x"], -0.02, 0))
	thigh_r = _pivot(hips, "thigh_r", Vector3(B["leg_x"], -0.02, 0))
	knee_l = _pivot(thigh_l, "knee_l", Vector3(0, -thigh_len, 0))
	knee_r = _pivot(thigh_r, "knee_r", Vector3(0, -thigh_len, 0))

	# the style sheet's palette: navy suit, grey-blue armour, olive webbing, black gloves and boots
	# look["suit_base"] / ["plate"]: a unit's own suit (Hotaru Flight: charcoal with silver armour)
	var suit := VET_SUIT if officer else _col(look.get("suit_base"), SUIT_NAVY)
	var plate := Color("#3a3d52") if officer else _col(look.get("plate"), PLATE_BLUE)
	var glove := Color("#141218") if officer else GLOVE
	if bool(look.get("dress", false)):
		glove = Color("#f2f0ea")  # (dress uniform: white gloves)
	if str(look.get("head", "human")) == "apu":
		glove = APU_GREEN  # Apu's own little green frog hands (docs/art/apu_ref.png)
	var boot := Color("#0e0d12") if officer else BOOT
	var strap := Color("#4a4434") if officer else WEBBING
	var metal := GOLD if officer else BUCKLE
	var trim := GOLD if officer else accent
	# look["outfit"]: a swappable suit over the same body (scripts/chibi_outfits.gd); the officer keeps their own
	var of: Dictionary = {} if officer else OUTFITS_LIB.get_outfit(look.get("outfit", ""))
	var panel := Color(0, 0, 0, 0)
	var panel_w := 0.0
	var shoulder := plate
	var collar := Color(0, 0, 0, 0)
	var harness := true
	var rank: Dictionary = {}
	var sleeves := false       # (civilian tops: the arms in the top's colour)
	var casual := false        # the base casual outfit: a sleeveless top, bare arms, trousers, no armour
	var lower := suit          # the trousers (the suits: the suit itself)
	var accent_band := Color(0, 0, 0, 0)  # the hardsuit's cuffs and boot bands
	if not of.is_empty():
		suit = Color(of["suit"])
		plate = Color(of["plate"])
		strap = Color(of["strap"])
		metal = Color(of["buckle"])
		boot = Color(of["boot"])
		if glove == GLOVE:
			glove = Color(of["glove"])
		panel = OUTFITS_LIB.trim_colour(look, accent) if String(of["panel"]) == "trim" else Color(of["panel"])
		panel_w = of["panel_w"]
		trim = panel
		shoulder = Color(of.get("shoulder", of["plate"]))
		if of.has("collar"):
			collar = Color(of["collar"])
		harness = of.get("harness", true)
		if of.has("shoulder"):  # (the hardsuit: the pauldron tops carry the RANK, not the trim)
			rank = OUTFITS_LIB.RANK_MARKS.get(String(look.get("rank", "CADET")), {})
			trim = shoulder
		casual = of.get("casual", false)
		sleeves = of.get("sleeves", false)
		lower = Color(of.get("lower", of["suit"]))
		if of.has("band"):
			accent_band = Color(of["band"])
		if casual and glove == Color(of["glove"]):
			glove = skin  # bare hands

	# --- pelvis + hip armour plates on the sides + the harness leg loops
	var pel: Array = B["pelvis"]
	# (look["glutes"]: a fuller seat, built on the thigh tops below; round 2 "too much, a tiny increase": 1.0 = 35 %
	# of the first try)
	var gl := float(look.get("glutes", 0.0)) * 0.35
	if str(look.get("gloss", "")) != "" and bool(look.get("bodyglove", false)) and of.is_empty():
		suit = Color("#16171d")  # (the refined hardsuit's near-black: the gloss shows it's a material, not a hole)
		lower = suit
	# THE BODY GLOVE (look["bodyglove"], the Developer 2026-10-28): the suit alone: no webbing, no armour panels,
	# no pads or plates (gloves and boots stay)
	var bg := bool(look.get("bodyglove", false))
	if bg:
		harness = false
	var mq := bool(look.get("mannequin", false)) and bg and _smooth_build  # (THE REFINED BASE: bare skin + underwear)
	var under := _col(look.get("underwear"), Color("#2b2f3a"))
	# THE BASE'S CLOTHES, layers over the bare body (the Developer 2026-10-29): each part a shell a few mm out from the
	# skin, so they stack (skin < underwear < top < trousers) and any one can be swapped on its own
	var top_k := str(look.get("top", "")) if mq else ""
	var bottoms := str(look.get("bottoms", "")) if mq else ""
	var top_col := _col(look.get("top_col"), Color("#1e1e25"))
	var pants_col := _col(look.get("pants_col"), Color("#2e3d5e"))
	# (perf first: a layer wholly under another isn't built at all, the Developer 2026-10-29 "do what you think best":
	# the trousers hide the briefs and the bare hips and legs down to the ankle, the top the bra and the bare torso)
	var hid_legs := bottoms != ""
	var boots_k := str(look.get("boots", "")) if mq else ""  # (THE BASE'S BOOTS, their own piece: "combat")
	var hid_torso := top_k != "" and bottoms != ""
	if mq:
		suit = skin
		lower = skin
		glove = skin
		boot = skin
	if _smooth_build and not mq:  # (the base's briefs cover all this: no tucked front for the thighs' tops to poke through,
		# no gusset hanging below the leg line, the Developer 2026-10-29 "more tidying")
		# (smooth: the hips' underside rounds in between the thighs, no flat-bottomed block showing
		# between them as a lighter rectangle, the Developer 2026-10-28)
		pel = pel.duplicate(true)
		pel.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
		var p0: Array = pel[0]
		var y0 := float(p0[0])
		var z0: float = float(p0[3]) if p0.size() > 3 else 0.0
		pel.insert(0, [y0 - 0.012, float(p0[1]) * 0.78, float(p0[2]) * 0.86, z0])
		pel.insert(0, [y0 - 0.022, float(p0[1]) * 0.46, float(p0[2]) * 0.6, z0])
		# (round 2, "a lighter brief shape at the crotch": the lower hips, shaded as their own part, stood out in front of
		# the thighs; their front is tucked back behind the thighs' fronts so the legs' own surface shows there)
		for q in pel:
			var t := clampf((0.02 - float(q[0])) / 0.07, 0.0, 1.0)  # (0 at the waist, 1 at the bottom)
			q[2] = float(q[2]) * (1.0 - 0.22 * t)
			q[3] = float(q[3]) + 0.012 * t
	var m := MB.new()
	if not hid_legs:
		_loft(m, pel, under if mq else lower, false, 1 if _smooth_build else 0)
	var seam := pants_col.darkened(0.32)
	var stitch := pants_col.lightened(0.24)
	if bottoms != "":  # (the trousers' seat, over the briefs)
		var gp := _grown_secs(pel, 0.0045)
		m.cloth = CLOTH_DENIM
		_loft(m, gp, pants_col, false, 1)
		m.cloth = 1.0
		# (the Developer 2026-10-29, "a bit of detail, e.g. crotch seam, stitching"): the centre seam down the front and
		# the back to the crotch, the fly's J of stitching beside it in front
		_mark_exact = true
		for sd in [-1.0, 1.0]:
			_mark(m, gp, 0.0, 0.032, 0.0, -0.014 if sd < 0.0 else -0.046, 0.0026, seam, sd)  # (in front, to where the legs meet)
		_mark(m, gp, 0.016, 0.03, 0.016, -0.004, 0.0016, stitch)
		_mark(m, gp, 0.016, -0.004, 0.005, -0.02, 0.0016, stitch)
		_mark_exact = false
	if bg and _smooth_build:
		var yt := float(pel[pel.size() - 1][0])
		var yb := float(pel[0][0])
		if "hips" in look.get("armour", []):  # (the Developer's reference 2026-10-28: a small steel plate on the outside
			# of each hip, at the top of the hips under the waist)
			for sx in [-1.0, 1.0]:
				_wrap_plate(hips, pel, [[yt - 0.006, 0.3, 0.002], [yt - 0.022, 0.4, 0.009], [yt - 0.046, 0.36, 0.008],
					[yt - 0.062, 0.18, 0.002]], sx * PI * 0.5, "hip_plate", Vector2(yb, yt))
		if bool(look.get("piping", false)):  # (the reference's front lines carried on down the hips, in to the crotch)
			var pk := gk / 0.8
			for sx in [-1.0, 1.0]:
				_pipe(m, pel, sx * 0.034 * pk, yt - 0.002, sx * 0.014 * pk, yb + 0.03, 0.009 * pk, accent, -1.0)
	if casual:  # the belt round the top of the trousers, a buckle in front
		_loft(m, [_grown(_sec_at(pel, 0.004), 0.006), _grown(_sec_at(pel, 0.032), 0.006)], strap, false)
		_buckle(m, _grown_secs(pel, 0.007), 0.0, 0.018, 0.03 * gk / 0.8, 0.022, metal)
	for sx in ([] if casual or bg else [-1.0, 1.0]):
		var y0: float = pel[0][0] + 0.012
		var y1: float = pel[2][0] - 0.008
		var hw0 := _half_w(pel, y0) + 0.007
		var hw1 := _half_w(pel, y1) + 0.007
		m.face(Vector3(sx * hw0, y0, -0.035), Vector3(sx * hw0, y0, 0.04), Vector3(sx * hw1, y1, 0.035),
			Vector3(sx * hw1, y1, -0.03), plate, Vector3(sx, 0, 0))
		if harness:
			_strap(m, pel, sx * 0.02, pel[2][0] - 0.004, sx * 0.05, pel[0][0] + 0.004, 0.018, strap)  # leg loops
	m.commit(hips, self)

	# --- torso: waist, (bust), chest armour, harness front and back, high collar + neck
	var tor: Array = B["torso"]
	if _smooth_build:  # (smooth: the torso reaches down inside the hips, the rounded sections of the two parts left a gap
		# at the waist the floor showed through, the Developer 2026-10-28)
		tor = tor.duplicate(true)
		var pq: Array = _sec_at(B["pelvis"], 0.0)
		tor.insert(0, [-0.01, float(pq[1]) * 0.96, float(pq[2]) * 0.96, float(pq[3]) if pq.size() > 3 else 0.0])
	if bg:  # (the body glove: the top of the torso a little wider, so the shoulder line runs out to the arms)
		tor = tor.duplicate(true)
		for i in [tor.size() - 3, tor.size() - 2, tor.size() - 1]:
			tor[i][1] = float(tor[i][1]) * [1.06, 1.18, 1.32][i - (tor.size() - 3)]
		# (round 4, "the shoulders still have right angles": the torso's top edge bevelled round over its last 2.5 cm
		# instead of a flat lid meeting the sides at a corner)
		var tt: Array = tor[tor.size() - 1]
		var yt := float(tt[0])
		var b0: Array = _sec_at(tor, yt - 0.025)
		tor = tor.filter(func(q): return float(q[0]) < yt - 0.025)
		tor.append([yt - 0.025, b0[1], b0[2], b0[3]])
		tor.append([yt - 0.012, float(tt[1]) * 0.98, float(tt[2]) * 0.98, tt[3]])
		tor.append([yt - 0.004, float(tt[1]) * 0.88, float(tt[2]) * 0.9, tt[3]])
		tor.append([yt, float(tt[1]) * 0.7, float(tt[2]) * 0.76, tt[3]])
	var top_y: float = tor[tor.size() - 1][0]
	m = MB.new()
	if not hid_torso:
		_loft(m, tor, suit, true, 2)
	if mq and not hid_legs:  # (the base's briefs: their top over the torso's lowest part, which reaches down inside the hips)
		var wb := []
		for q in tor:
			if float(q[0]) < 0.042:
				wb.append(_grown(q, 0.003))
		wb.append(_grown(_sec_at(tor, 0.042), 0.003))
		_loft(m, wb, under, true)
	if mq and not _male and top_k == "":  # (the base's bra: a plain band over the bust, all the way round)
		var bra := [_grown(_sec_at(tor, 0.108), 0.0026)]
		for q in tor:
			if float(q[0]) > 0.108 and float(q[0]) < 0.19:
				bra.append(_grown(q, 0.0026))
		bra.append(_grown(_sec_at(tor, 0.19), 0.0026))
		_loft(m, bra, under, true)
	if top_k == "mockneck":  # (the top: the torso from the trousers' waist up, round the shoulders to the arms; sleeveless)
		var ts := [_grown(_sec_at(tor, 0.02), 0.0042)]
		for q in tor:
			if float(q[0]) > 0.02:
				ts.append(_grown(q, 0.0042))
		m.cloth = CLOTH_KNIT
		_loft(m, ts, top_col, true, 2)
		m.cloth = 1.0
	if bottoms != "":  # (the trousers' waistband, over the top's tucked-in hem)
		var wb2 := []
		for q in tor:
			if float(q[0]) < 0.05:
				wb2.append(_grown(q, 0.0055))
		wb2.append(_grown(_sec_at(tor, 0.05), 0.0055))
		m.cloth = CLOTH_DENIM
		_loft(m, wb2, pants_col, true)
		m.cloth = 1.0
		# the waistband: its lower seam and two lines of stitching
		# (round 2: on the band's visible part, above the hips' top at 0.035: lower, they hid inside the seat in front)
		_loft(m, [_grown(_sec_at(tor, 0.0365), 0.0078), _grown(_sec_at(tor, 0.0385), 0.0078)], seam, true)
		for yy in [0.0405, 0.0465]:  # (a touch proud of the band: flush, the band's smoothed curve buried them in places)
			_loft(m, [_grown(_sec_at(tor, yy), 0.0078), _grown(_sec_at(tor, yy + 0.0014), 0.0078)], stitch, true)
		if str(look.get("belt", "")) != "":
			_belt(m, tor, pants_col, _col(look.get("belt_col"), Color("#17171c")))
	var pl: Array = B["plate"]
	for k in (pl.size() - 1 if of.get("chest_plate", true) and not bg else 0):  # fortified chest panels (not on the hardsuit)
		var a: Array = pl[k]
		var b: Array = pl[k + 1]
		var za := _front_z(tor, a[0]) - 0.003
		var zb := _front_z(tor, b[0]) - 0.003
		m.face(Vector3(-a[1], a[0], za), Vector3(a[1], a[0], za), Vector3(b[1], b[0], zb), Vector3(-b[1], b[0], zb),
			suit.lightened(0.14), Vector3(0, 0.25 if k == 0 else 0.6, -1))
	if rf and not casual:  # (refine) a dark seam where the jacket meets the trousers
		_loft(m, [_grown(_sec_at(tor, tor[0][0] + 0.004), 0.003), _grown(_sec_at(tor, tor[0][0] + 0.016), 0.003)], suit.darkened(0.4), true)
	if of.get("piping", false):  # the trim's piping lines down the torso, front and back (the hardsuit)
		for sx in [-1.0, 1.0]:
			for sd in [-1.0, 1.0]:
				_strap(m, tor, sx * 0.05 * gk / 0.8, top_y - 0.02, sx * 0.03 * gk / 0.8, 0.02, panel_w, panel, sd)
	if harness:
		_harness(m, tor, top_y, gk, strap, metal)
	if of.get("spine", false):  # the reinforced spine piece down the back and the seat hardpoint on it
		_strap(m, tor, 0.0, top_y - 0.008, 0.0, 0.055, 0.026 * gk / 0.8, plate, 1.0)
		_buckle(m, tor, 0.0, 0.2 if not _male else 0.215, 0.036 * gk / 0.8, 0.03, metal, 1.0)
	# collar + neck
	var piping := bool(look.get("piping", false)) and bg and _smooth_build  # (the refined hardsuit's red lines)
	if bool(look.get("anatomy", false)) and bg and _smooth_build and top_k == "":  # (the Developer 2026-10-28, round 2 after the reference
		# docs/art/pilots/refined_hardsuit/reference_torso.png: not drawn-on abs, just HINTS, very faint: the arch where the
		# ribcage ends (two soft curves meeting under the sternum), a faint groove down to the navel, the navel a faint dot)
		var k := gk / 0.8
		_mark_exact = mq
		var faint := suit.darkened(0.07 if mq else 0.22)  # (the base's bare skin: fainter still)
		var rib := [Vector2(0.056, 0.084), Vector2(0.042, 0.096), Vector2(0.022, 0.106), Vector2(0.006, 0.112)]
		if mq:  # (the base: the arch lower, clear of the bra's bottom edge, "the diaphragm line clips over the bra")
			rib = [Vector2(0.036, 0.083), Vector2(0.029, 0.089), Vector2(0.019, 0.095), Vector2(0.006, 0.099)]  # (round 2: kept on the front)
		for sx in [-1.0, 1.0]:
			for i in rib.size() - 1:
				_mark(m, tor, sx * rib[i].x * k, rib[i].y, sx * rib[i + 1].x * k, rib[i + 1].y, 0.0032 * k, faint)
		_mark(m, tor, 0.0, 0.1 if mq else 0.104, 0.0, 0.058, 0.0028 * k, suit.darkened(0.05 if mq else 0.16))  # the groove
		if mq:  # (the base, the Developer 2026-10-29: "faint faint musculature on the stomach": the abs' two crossing lines
			# either side of the groove, the lowest fading out; no navel, the briefs' top is there)
			for ab in [[0.088, 0.024], [0.07, 0.022]]:
				for sx in [-1.0, 1.0]:
					_mark(m, tor, sx * 0.005 * k, ab[0], sx * ab[1] * k, ab[0] + 0.003, 0.0024 * k, suit.darkened(0.045))
		else:
			_mark(m, tor, 0.0, 0.049, 0.0, 0.043, 0.005 * k, suit.darkened(0.4))    # the navel
		_mark_exact = false
	if piping:  # two lines down the BACK from beside the collar in to the waist (the front's came off, the Developer 2026-10-28)
		var pw2 := 0.009 * gk / 0.8
		for sx in [-1.0, 1.0]:
			_pipe(m, tor, sx * 0.046 * gk / 0.8, top_y - 0.012, sx * 0.03 * gk / 0.8, 0.05, pw2, accent, 1.0)
			# (reapplied after the Developer's reference 2026-10-28: on the FRONT, a line from under each shoulder down the
			# side of the chest, curving in over the abdomen's side towards the crotch (it carries on down the hips))
			var k2 := gk / 0.8
			_pipe(m, tor, sx * 0.064 * k2, top_y - 0.03, sx * 0.058 * k2, 0.13, pw2, accent, -1.0)
			_pipe(m, tor, sx * 0.058 * k2, 0.13, sx * 0.036 * k2, 0.0, pw2, accent, -1.0)
	if bg:  # (the body glove, the Developer 2026-10-28: the old collar read as a big, lighter turtleneck block with the
		# 3D neck showing as a band under the chin: a slim collar in the suit's own colour, up to just under where the
		# pixel head's drawn neck ends (2 texels under its neck point), so no 3D neck shows between them)
		# (round 2, "the neck still has a seam": the collar's top right up to the neck point, behind the drawn neck's bottom
		# (the pixel head is drawn in front of the body), so no lit 3D neck ever shows under it; the drawn neck sits on it)
		var hy := float(B["head_y"]) + 0.004
		if mq:  # (THE REFINED BASE, the Developer 2026-10-29: "fix the neck seam, it's got the thick collar from the old
			# hardsuit, needs tapering": a bare neck instead, flaring out into the shoulders at its base (the trapezius
			# slope), slim in its upper part, up behind the drawn neck)
			var neck := [[top_y - 0.03, 0.15, 0.104, 0.01], [top_y - 0.012, 0.11, 0.086, 0.014], [top_y + 0.002, 0.078, 0.07, 0.016],
				[top_y + 0.016, 0.062, 0.06, 0.017], [hy, 0.056, 0.055, 0.017]]
			if top_k == "mockneck":  # (under the collar only the slim upper neck: the bare neck's flare poked out through the
				# top's back on the men's broader build, the Developer 2026-10-30 "check black top clipping on their back")
				neck = neck.slice(3)
			_loft(m, _scaled(neck, gk / 0.8), skin, true, 2)
			if top_k == "mockneck":  # (the mock neck: the top's collar up round the neck, a short way under the chin)
				var col_s := _scaled([[top_y - 0.016, 0.104, 0.084, 0.013], [top_y + 0.002, 0.086, 0.078, 0.016], [top_y + 0.016, 0.072, 0.07, 0.017],
					[top_y + 0.03, 0.068, 0.067, 0.017]], gk / 0.8)
				m.cloth = CLOTH_KNIT
				_loft(m, col_s, top_col, true, 2)
				m.cloth = 1.0
				# the collar's seam where it joins the body of the top
				var cq := _sec_at(col_s, top_y + 0.004)
				_loft(m, [_grown(cq, 0.0012), _grown(_sec_at(col_s, top_y + 0.0055), 0.0012)], top_col.darkened(0.45), true)
		else:
			_loft(m, _scaled([[top_y - 0.02, 0.104, 0.094, 0.012], [top_y + 0.008, 0.092, 0.086, 0.014],
				[hy - 0.008, 0.076, 0.072, 0.016], [hy, 0.068, 0.066, 0.016]], gk / 0.8), suit, true, 2)
		if "collar" in look.get("armour", []):  # THE REFINED HARDSUIT's neck ring (the Developer 2026-10-28: "a tapering
			# metal collar around the neck to help blend it to the head better"): faceted steel over the suit's collar,
			# widest where it sits on the shoulders, tapering up to just under the head, the pauldrons' textured metal
			var ck := gk / 0.8
			var cm := MB.new()
			cm.flat = true
			cm.uv_cyl = 14.0
			var steel := Color("#6f7a8e")
			# (round 2, "too big and chunky, something slender just around the neck": a thin band hugging the suit's
			# collar near its top, a whisker off it, tapering a little upwards)
			var cs := _scaled([[top_y - 0.02, 0.104, 0.094, 0.012], [top_y + 0.008, 0.092, 0.086, 0.014],
				[hy - 0.008, 0.076, 0.072, 0.016], [hy, 0.068, 0.066, 0.016]], ck)
			var rings := []
			for y in [hy - 0.03, hy - 0.016, hy - 0.004]:
				var q := _sec_at(cs, y)
				rings.append([y, float(q[1]) + 0.007 * ck, float(q[2]) + 0.007 * ck, q[3]])
			for i in rings.size() - 1:
				var a: Array = rings[i]
				var b: Array = rings[i + 1]
				cm.frustum(I, oct(a[1], a[2], 0.012 * ck, 0, a[3]), a[0], oct(b[1], b[2], 0.011 * ck, 0, b[3]), b[0],
					steel.darkened(0.1) if i == 0 else steel, 2 if i == rings.size() - 2 else 0)
			var cmi := cm.commit(torso, self, "neck_ring")
			cmi.material_override = _armour_material(bool(look.get("pixel_body", false)), _px_ppm()) if "tex" in look.get("armour", []) 				else _plate_material()
	else:
		_loft(m, _scaled([[top_y - 0.02, 0.112, 0.1, 0.012], [top_y + 0.032, 0.096, 0.088, 0.016]], gk / 0.8),
			suit.lightened(0.06) if collar.a == 0.0 else collar, true, 2)
	if of.get("collar_trim", false):  # the trim's line round the top of the collar (the loading art's suit)
		_loft(m, _scaled([[top_y + 0.022, 0.1, 0.091, 0.0155], [top_y + 0.033, 0.0975, 0.089, 0.016]], gk / 0.8), panel, true)
	if of.get("dog_tags", false) and not sleeves:  # the ball chain down from the neck and the two tags on it
		for sx in [-1.0, 1.0]:
			_strap(m, tor, sx * 0.03 * gk / 0.8, top_y - 0.004, sx * 0.004, top_y - 0.06, 0.004, metal)
		_buckle(m, tor, -0.004, top_y - 0.07, 0.014, 0.022, metal)
		_buckle(m, _grown_secs(tor, 0.002), 0.006, top_y - 0.074, 0.014, 0.022, metal.darkened(0.15))
	if not (_meme_head and pixel_heads):  # meme heads sit right on the collar: no neck
		var nk := gk / 0.8 * (HD_NECK if bool(look.get("head_hd", false)) or str(look.get("head_gpt", 0)) == "64" else 1.0)
		_loft(m, _scaled([[top_y + 0.02, 0.056, 0.054, 0.018], [float(B["head_y"]) + 0.02, 0.052, 0.052, 0.02]], nk), skin)
	if officer:
		var py: float = pl[2][0]
		var pz := _front_z(tor, py) - 0.009
		for sx in [-1.0, 1.0]:  # captain's pips on the collar
			m.dq(Transform3D(Basis.IDENTITY, Vector3(sx * 0.03, top_y + 0.01, -0.036 * gk / 0.8)), 0, 0, 0.014, 0.014, GOLD, 0.0, PI * 0.25)
		m.face(Vector3(-0.06, py - 0.02, pz), Vector3(0.06, py - 0.02, pz), Vector3(0.06, py - 0.01, pz),
			Vector3(-0.06, py - 0.01, pz), GOLD, Vector3(0, 0.4, -1))
		# the coat, slung over the shoulders: capelet yoke + long body open at the front, coloured lining
		var hw: float = float(B["sh_x"]) + 0.07
		var sy: float = B["sh_y"]
		var yb := sy - 0.07
		var bot := -0.15
		m.frustum(I, oct(hw * 2.0, 0.19, 0.06, 0, 0.015), yb, oct(hw * 1.3, 0.13, 0.045, 0, 0.012), sy + 0.025, COAT, 2,
			COAT.lightened(0.08), [0])
		m.frustum(I, oct(hw * 2.1, 0.23, 0.08, 0, 0.028), bot, oct(hw * 2.0, 0.19, 0.06, 0, 0.015), yb, COAT, 0,
			Color(0, 0, 0, 0), [0, 1, 7], accent.darkened(0.2))
		m.frustum(I, oct(hw * 2.12, 0.235, 0.08, 0, 0.028), bot - 0.004, oct(hw * 2.11, 0.23, 0.08, 0, 0.028), bot + 0.02, GOLD, 0,
			Color(0, 0, 0, 0), [0, 1, 7])
		for sx in [-1.0, 1.0]:  # gold edging down the open front
			var xb := hw * 1.05
			var zb2 := 0.028 - 0.115 + 0.08
			var zt := 0.015 - 0.095 + 0.06
			m.face(Vector3(sx * xb, bot, zb2 - 0.004), Vector3(sx * (xb - 0.02), bot, zb2 - 0.004),
				Vector3(sx * (hw - 0.02), yb, zt - 0.004), Vector3(sx * hw, yb, zt - 0.004), GOLD, Vector3(0, 0, -1))
		for sx in [-1.0, 1.0]:  # epaulettes on the yoke
			m.face(Vector3(sx * hw * 0.55, sy + 0.027, -0.034), Vector3(sx * hw * 0.98, sy - 0.015, -0.038),
				Vector3(sx * hw * 0.98, sy - 0.015, 0.046), Vector3(sx * hw * 0.55, sy + 0.027, 0.042), GOLD, Vector3(sx * 0.4, 1, 0))
	if bool(look.get("dress", false)) or bool(look.get("service", false)):
		_dress(m, tor, bool(look.get("dress", false)))
	m.commit(torso, self)

	# --- arms: upper arm under a grey-blue pauldron (accent patch on top), forearm, black glove
	var up: float = B["upper"]
	var fo: float = B["fore"]
	for side in [-1.0, 1.0]:
		var arm: Node3D = arm_l if side < 0 else arm_r
		var elb: Node3D = elbow_l if side < 0 else elbow_r
		m = MB.new()
		# (refine: slimmer, tapering to the elbow, a little fuller under the shoulder)
		var ua := _scaled([[-up - 0.01, 0.05, 0.054], [-up * 0.45, 0.058, 0.06], [0.0, 0.064, 0.066], [0.02, 0.06, 0.062]] if rf else
			[[-up - 0.01, 0.06, 0.062], [0.02, 0.074, 0.076]], aw)
		if B.has("upper_secs"):  # (the GPT body trial: the drawing's own sections, down to the elbow)
			ua = _limb_secs(B["upper_secs"], -up - 0.01)
		if bg and not officer and not casual:  # (the body glove: the arm tube ends inside the flattened shoulder dome;
			# its flat top poked out above it as a right angle)
			var ua2 := []
			for q in ua:
				if float(q[0]) < -0.03:
					ua2.append(q)
			var qa: Array = _sec_at(ua, -0.03)
			ua2.append([-0.03, qa[1], qa[2], qa[3]])
			ua = ua2
			if _smooth_build:  # (the Developer 2026-10-28, round the elbow off: the tube's bottom closes in a dome, no rim
				# to stick out as a corner when the arm bends)
				var q0: Array = ua[0]
				var y0 := float(q0[0])
				ua = [[y0 - 0.014, float(q0[1]) * 0.45, float(q0[2]) * 0.45, q0[3]],
					[y0 - 0.008, float(q0[1]) * 0.82, float(q0[2]) * 0.82, q0[3]]] + ua
		_loft(m, ua, skin if casual and not sleeves else suit, false, 0 if not officer else 2)
		if bool(look.get("piping", false)) and bg and _smooth_build:  # (the refined hardsuit: a line down the arm's outside)
			_side_strip(m, ua, side, -up - 0.005, -0.03, 0.008, accent)
		if casual and not sleeves:  # a rounded bare shoulder over the top's square edge (the suits hide it under the pauldron)
			var cw := (0.084 if _male else 0.078) * aw
			m.frustum(I, oct(cw, cw, cw * 0.32, side * 0.006), -0.05, oct(cw * 0.96, cw * 0.96, cw * 0.32, side * 0.006), 0.012, skin, 0)
			m.frustum(I, oct(cw * 0.96, cw * 0.96, cw * 0.32, side * 0.006), 0.012, oct(cw * 0.6, cw * 0.6, cw * 0.2, side * 0.006), 0.036, skin, 2)
		if bg and not officer and not casual:  # (the body glove, "round the shoulders off": a soft dome of suit over the
			# shoulder joint, a little wider than the arm, so the arm rolls into the torso's slope instead of a square top)
			var cw := (0.084 if _male else 0.078) * aw
			# (round 2, "smoother": a longer, more gradual curve over the top, a touch wider at the joint)
			# (round 3, "still a bit domed high": the dome's top flattened down to just over the joint)
			_loft(m, [[-0.08, cw * 0.88, cw * 0.9], [-0.045, cw * 1.02, cw * 1.02], [-0.02, cw * 1.0, cw * 1.0], [-0.006, cw * 0.92, cw * 0.93],
				[0.004, cw * 0.76, cw * 0.78], [0.01, cw * 0.52, cw * 0.56], [0.013, cw * 0.22, cw * 0.26]],
				suit, true, 2)  # (low: it read as a shrug)
			if "pauldrons" in look.get("armour", []):  # THE REFINED HARDSUIT's pauldrons (the Developer 2026-10-28, reference
				# docs/art/pilots/refined_hardsuit/reference.png). Round 3: a PARTIAL plate, as the reference: an angular metal
				# shell over the top and the outer side of the shoulder only (open underneath, nothing round the front, back or
				# inside of the arm), a few flat facets, its own mesh (textured: armour "tex"), red trim on its edges.
				_pauldron(m, arm, side, cw)
		if not officer and not casual and not bg:
			var pw := 0.088 if _male else 0.082
			if of.has("shoulder"):  # the hardsuit (the loading art): a low round cap hugging the shoulder, a thin trim rim
				# (2026-10-24: "round and subdued, not blocky and large")
				var q := pw * aw * 0.96
				var cx: float = side * 0.006
				var rim := panel if panel_w > 0.0 else shoulder.darkened(0.25)
				var dome := [[-0.05, 0.98], [-0.022, 1.0], [0.002, 0.95], [0.018, 0.84], [0.028, 0.66], [0.032, 0.5]]
				m.frustum(I, oct(q, q, q * 0.42, cx), -0.056, oct(q * 0.99, q * 0.99, q * 0.42, cx), -0.05, rim, 1)
				for k in dome.size() - 1:
					var a: Array = dome[k]
					var b: Array = dome[k + 1]
					m.frustum(I, oct(q * a[1], q * a[1], q * a[1] * 0.42, cx), a[0], oct(q * b[1], q * b[1], q * b[1] * 0.42, cx), b[0],
						shoulder, 2 if k == dome.size() - 2 else 0)
				_rank_marks(m, rank, cx, q * 0.5, 0.0332)
				if not rank.is_empty():
					_rank_side(m, rank, Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(cx + side * (q * 0.48 + 0.003), -0.004, 0.0)), aw)
			else:
				m.frustum(I, hexa(pw * aw, pw * aw, 0.022 * aw, side * 0.008), -0.06, hexa(pw * 0.86 * aw, pw * 0.86 * aw, 0.02 * aw, side * 0.008),
					0.034, shoulder, 2, trim)  # shoulder armour, the pilot's colour on top
				_rank_marks(m, rank, side * 0.008, pw * 0.86 * aw)
				if not rank.is_empty():  # ... and on the pauldron's outer face (where the old suit's colour patch was: it reads)
					_rank_side(m, rank, Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.008 + pw * aw * 0.5 + 0.003), 0.0, 0.0)), aw)
			if of.is_empty():  # the shoulder patch on the outside of the pauldron
				m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.008 + pw * aw * 0.5 + 0.003), -0.018, 0.0)),
					0, 0, 0.034 * aw, 0.036, trim)
		if panel_w > 0.0 and rf:
			_side_strip(m, ua, side, -up * 0.95, -up * 0.15, panel_w * aw, panel)
		elif panel_w > 0.0:  # the outfit's panel / piping down the outside of the upper arm
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.032 * aw + 0.004), -up * 0.55, 0.0)),
				0, 0, panel_w * aw, up * 0.8, panel)
		m.commit(arm, self)
		m = MB.new()
		var fa := _scaled([[-fo + 0.008, 0.042, 0.046, -0.002], [-fo * 0.45, 0.054, 0.058, -0.002], [0.012, 0.052, 0.056]] if rf else
			[[-fo + 0.01, 0.052, 0.058, -0.002], [0.015, 0.064, 0.068]], aw)
		if B.has("fore_secs"):
			fa = _limb_secs(B["fore_secs"], -fo + 0.008, 0.012)
		if mq:  # (the base, the Developer 2026-10-29, "the hand and wrist seam": the forearm tapers into a slim wrist that
			# ends just inside the top of the palm, no wider than it, so no rim shows where they meet)
			fa = _scaled([[-fo - 0.006, 0.03, 0.04, -0.003], [-fo + 0.01, 0.034, 0.044, -0.002], [-fo * 0.45, 0.05, 0.055, -0.002],
				[0.015, 0.062, 0.066]], aw)
		if bg and _smooth_build:  # (round the elbow off: the forearm's top closes in a dome inside the upper arm's end)
			var qt: Array = fa[fa.size() - 1]
			var yt := float(qt[0])
			var ct: float = qt[3] if qt.size() > 3 else 0.0
			fa = fa + [[yt + 0.008, float(qt[1]) * 0.82, float(qt[2]) * 0.82, ct], [yt + 0.014, float(qt[1]) * 0.45, float(qt[2]) * 0.45, ct]]
		_loft(m, fa, skin if casual and not sleeves else suit)
		if bool(look.get("piping", false)) and bg and _smooth_build:
			_side_strip(m, fa, side, -fo + 0.012, 0.01, 0.008, accent)
		if not casual and not bg:
			var ek := (0.86 if rf else 1.0) * (1.14 if _smooth_build else 1.0)  # (smooth: the rounder arm's sides would swallow it)
			m.frustum(I, hexa(0.07 * aw * ek, 0.07 * aw * ek, 0.02 * aw, 0, -0.004), -0.02, hexa(0.062 * aw * ek, 0.064 * aw * ek, 0.018 * aw, 0, -0.004), 0.02,
				plate, 3)  # elbow pad
		if panel_w > 0.0 and rf:
			_side_strip(m, fa, side, -fo * 0.85, -fo * 0.15, panel_w * aw * 0.9, panel)
		elif panel_w > 0.0:  # the panel / piping carries on down the forearm
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.03 * aw + 0.004), -fo * 0.5, 0.0)),
				0, 0, panel_w * aw * 0.9, fo * 0.7, panel)
		# the hand (2026-10-24: the old fist was a tapered blob, "they kinda look like hand amputees"): palm side-on to the
		# leg, fingers curled under, a thumb on the inner front, the finger creases on the back; gloves get the cuff
		if mq:  # (THE REFINED BASE, the Developer 2026-10-29: "make it into a human hand with a bit of detail")
			_bare_hand(m, side, fo, aw, skin)
		else:
			var bare := glove == skin
			var hand := [[-fo - 0.082, 0.03, 0.044, -0.004], [-fo - 0.072, 0.042, 0.062, -0.008], [-fo - 0.05, 0.046, 0.07, -0.008],
				[-fo - 0.024, 0.044, 0.062, -0.004]]
			hand += ([[-fo - 0.006, 0.042, 0.05, -0.002], [-fo + 0.01, 0.046, 0.052]] if bare else
				[[-fo - 0.012, 0.044, 0.056, -0.002], [-fo - 0.01, 0.058, 0.064, -0.004], [-fo + 0.022, 0.06, 0.064]])
			if not bare and bg and _smooth_build:  # (the Developer 2026-10-28, round it off: the glove's top edge rolls in
				# to the forearm instead of a flat ledge)
				hand += [[-fo + 0.029, 0.05, 0.054], [-fo + 0.034, 0.034, 0.038]]
			_loft(m, _scaled(hand, aw * (0.92 if rf else 1.0)), glove, false, 1 | 2)
			if "wrists" in look.get("armour", []) and bg and _smooth_build:  # (the Developer's reference 2026-10-28: a steel cuff
				# round each wrist over the glove's top, bevelled top and bottom)
				_band(elb, _scaled(hand, aw * (0.92 if rf else 1.0)), [[-fo - 0.008, 0.0005], [-fo - 0.002, 0.004], [-fo + 0.014, 0.004],
					[-fo + 0.02, 0.001]], "wrist_cuff")
			var thumb := Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(-side * 0.012 * aw, -fo - 0.02, -0.03 * aw))
			m.frustum(thumb, oct(0.018 * aw, 0.02 * aw, 0.005), -0.036, oct(0.024 * aw, 0.026 * aw, 0.007), 0.0, glove, 1)
			var crease := glove.darkened(0.3) if glove.get_luminance() > 0.25 else glove.lightened(0.2)
			for fz in [-0.017, 0.0, 0.017]:
				m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.0215 * aw + 0.0015), -fo - 0.064, -0.006 * aw)),
					fz * aw, 0, 0.003, 0.024, crease)
		if accent_band.a > 0.0:  # the hardsuit's cuff over the glove
			_loft(m, _scaled([[-fo - 0.03, 0.062, 0.068, -0.004], [-fo - 0.008, 0.064, 0.07, -0.003]], aw), accent_band, false, 1 | 2)
		m.commit(elb, self)

	# --- legs: thighs (side plates), big grey-blue knee pads, shin plates, black boots
	for side in [-1.0, 1.0]:
		var th: Node3D = thigh_l if side < 0 else thigh_r
		var kn: Node3D = knee_l if side < 0 else knee_r
		m = MB.new()
		var bag := 1.08 if casual else 1.0  # (the trousers: a little looser)
		# (refine: slimmer, tapering to the knee)
		var tl := _scaled([[-thigh_len - 0.01, 0.07 * bag, 0.076 * bag], [-thigh_len * 0.5, 0.092 * bag, 0.098 * bag, 0.002], [0.03, 0.108, 0.114, 0.004]] if rf else
			[[-thigh_len - 0.01, 0.082 * bag, 0.088 * bag], [0.03, 0.118, 0.124, 0.004]], lw)
		if _smooth_build and not rf:  # (the smooth trial: "less blocky rear legs": the thigh tapers in a curve to the knee,
			# fuller behind at the top)
			# (round 2, the Developer 2026-10-28: "more definition between the thigh and the calf, a leg not a sausage": the
			# thigh full at the top, the front of it filling forward mid-way, tapering hard into a narrow knee)
			# (round 3, the Developer 2026-10-28, a side-view leg drawing as the reference: the FRONT of the thigh curves
			# out, the BACK is almost a straight line from the seat to the knee; each section as [y, width, front z, back z])
			var yk := -thigh_len - 0.01
			var th_back := func(y: float) -> float: return 0.036 + 0.026 * (y - yk) / (0.03 - yk)
			tl = _scaled(_fb_secs([[yk, 0.068 * bag, -0.036], [-thigh_len * 0.85, 0.074 * bag, -0.045],
				[-thigh_len * 0.55, 0.096 * bag, -0.071], [-thigh_len * 0.25, 0.11, -0.074], [0.03, 0.118, -0.06]], th_back), lw)
		if B.has("thigh_secs"):
			tl = _limb_secs(B["thigh_secs"], -thigh_len - 0.01, 0.03)
		if gl > 0.0:  # (the Developer 2026-10-28: a fuller seat: each thigh's top rounded out behind into a cheek,
			# the gap between the thighs keeps them two; it rides on the thigh, so it moves with the stride)
			var t0: Array = _sec_at(tl, 0.03)
			var t1: Array = _sec_at(tl, -0.05)
			var t2: Array = _sec_at(tl, -0.12)
			tl = [tl[0]] if float(tl[0][0]) < -0.13 else []
			tl.append([-0.12, t2[1], t2[2], t2[3]])
			tl.append([-0.075, float(t1[1]) * 1.02, float(t1[2]) + 0.022 * gl, float(t1[3]) + 0.012 * gl])
			tl.append([-0.03, float(t1[1]) * 1.04, float(t1[2]) + 0.036 * gl, float(t1[3]) + 0.02 * gl])
			tl.append([0.01, float(t0[1]), float(t0[2]) + 0.03 * gl, float(t0[3]) + 0.017 * gl])
			tl.append([0.03, t0[1], float(t0[2]) + 0.012 * gl, float(t0[3]) + 0.007 * gl])
		if _smooth_build:  # (the Developer 2026-10-28: "right angles at the tops of the legs" from behind: the thigh's top
			# rounds in over its last few cm instead of ending at full width)
			tl.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
			var top: Array = tl[tl.size() - 1]
			var yt := float(top[0])
			var below: Array = _sec_at(tl, yt - 0.035)
			tl = tl.filter(func(q): return float(q[0]) < yt - 0.035)
			tl.append([yt - 0.035, below[1], below[2], below[3]])
			tl.append([yt - 0.012, float(top[1]) * 0.93, float(top[2]) * 0.95, top[3] if top.size() > 3 else 0.0])
			tl.append([yt, float(top[1]) * 0.72, float(top[2]) * 0.8, top[3] if top.size() > 3 else 0.0])
		if not hid_legs:
			_loft(m, tl, lower)
		if mq and not hid_legs:  # (the base's briefs carried over the top of the thigh and the seat)
			var ts: Array = tl.duplicate()
			ts.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
			# (round 2: a little lower, level with the gusset's bottom behind, so it doesn't bulge out below the leg line)
			var br := [_grown(_sec_at(ts, -0.042), 0.003)]
			for q in ts:
				if float(q[0]) > -0.042:
					br.append(_grown(q, 0.003))
			_loft(m, br, under)
		if bottoms != "":  # (the trousers' leg, a little loose, over the briefs; the cargo pocket on the outside of the thigh)
			var tt: Array = tl.duplicate()
			tt.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
			var tp := []
			for q in tt:
				tp.append([q[0], float(q[1]) + 0.008, float(q[2]) + 0.008, q[3] if q.size() > 3 else 0.0])  # (fitted, as the reference)
			# (the back and cargo pockets: pixel patterns the shader draws on this cloth, not quads over it)
			m.cloth = (CLOTH_DENIM_POCKETS_L if side < 0.0 else CLOTH_DENIM_POCKETS_R) if bottoms == "cargo" else CLOTH_DENIM
			_loft(m, tp, pants_col)
			m.cloth = 1.0
			var tps := _subdivided(tp)
			# the outside seam, broken by the cargo pocket (the shader's, y -0.152 +- 0.041)
			if bottoms == "cargo":
				_side_strip(m, tps, side, -thigh_len - 0.01, -0.195, 0.0024, seam)
				_side_strip(m, tps, side, -0.109, -0.01, 0.0024, seam)
			else:
				_side_strip(m, tps, side, -thigh_len - 0.01, -0.01, 0.0024, seam)
			_side_strip(m, tps, -side, -thigh_len - 0.01, -0.03, 0.0024, seam)  # the inside seam
		if bool(look.get("piping", false)) and bg and _smooth_build:  # (the refined hardsuit: down the leg's outside)
			_side_strip(m, tl, side, -thigh_len - 0.008, 0.0, 0.009, accent)
		if casual:  # the cargo pocket on the outside of the thigh, its flap
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.05 * lw + 0.002), -thigh_len * 0.6, 0.0)),
				0, 0, 0.06, thigh_len * 0.36, lower.darkened(0.14))
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.05 * lw + 0.004), -thigh_len * 0.45, 0.0)),
				0, 0, 0.064, thigh_len * 0.08, lower.darkened(0.3))
		elif panel_w > 0.0 and rf:
			_side_strip(m, tl, side, -thigh_len * 0.93, -thigh_len * 0.03, panel_w * 1.4, panel)
		elif panel_w > 0.0:  # the outfit's panel / piping full length down the outside of the thigh
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * 0.05 * lw, -thigh_len * 0.48, 0.0)),
				0, 0, panel_w * 1.4, thigh_len * 0.9, panel)
		elif not bg:
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * 0.05 * lw, -thigh_len * 0.45, 0.0)),
				0, 0, 0.07, thigh_len * 0.55, plate)  # thigh plate on the outside
		m.commit(th, self)
		m = MB.new()
		var s := shin_len
		var calf := []  # (the smooth shin's sections: the refined boot's shaft wraps round them)
		if casual:  # loose trousers, bloused over the boot tops
			_loft(m, _scaled([[-s + 0.07, 0.078, 0.086, 0.002], [-s + 0.11, 0.074, 0.08, 0.002], [0.02, 0.088, 0.092]], lw), lower)
		elif B.has("shin_secs"):  # (the GPT body trial: the drawing's sections, the lowest carried down into the boot)
			_loft(m, _limb_secs(B["shin_secs"], -s + 0.07, 0.02), suit)
		elif _smooth_build and not rf:  # (the smooth trial: a slim ankle, the calf rounding out behind, in to the knee)
			# (round 2: the calf a little slimmer, tapering down into the boot's shaft: "a bit chunky")
			# (round 3: tapered a little more)
			# (round 4, "a leg not a sausage": out of the narrow knee the calf swells out behind in its upper half, then
			# tapers to a slim ankle into the boot)
			# (round 5: the calf slimmer, "a bit too thicc")
			# (round 6, the reference drawing: the shin's FRONT a straight line from the knee to the ankle, the calf's BACK
			# curving out, fullest in its upper third, tapering in to the boot; [y, width, back z], the front from the line)
			var ya := -s + (0.034 if mq else 0.07)  # (the base: the bare leg on down to the ankle)
			# (round 7, the Developer 2026-10-28: "make the ankle a bit slender, not so chonky": the lowest sections slimmer)
			var sh_front := func(y: float) -> float: return -0.02 - 0.016 * (y - ya) / (0.02 - ya)
			var shs := _scaled(_fb_secs([[ya, 0.037, 0.015], [-s * 0.8, 0.041, 0.02], [-s * 0.6, 0.054, 0.043],
				[-s * 0.4, 0.063, 0.057], [-s * 0.25, 0.063, 0.054], [-0.03, 0.062, 0.038], [0.02, 0.068, 0.036]], sh_front, true), lw)
			if hid_legs and boots_k != "":
				pass  # (trousers down into boots: no bare leg shows at all)
			elif hid_legs:  # (only the bare ankle below the trousers' hem)
				_loft(m, shs.filter(func(q): return float(q[0]) < -s + 0.075), suit)
			elif boots_k != "":  # (bare legs in boots: the leg from the boot's top up)
				var leg_up := shs.filter(func(q): return float(q[0]) > -s + 0.11)
				leg_up.insert(0, _sec_at(shs, -s + 0.1))
				_loft(m, leg_up, suit)
			else:
				_loft(m, shs, suit)
			calf = shs
			if bottoms != "":  # (the trousers' lower leg, straight down to a hem just above the ankle)
				var sp := []
				var tuck := boots_k != ""  # (in boots: tucked in, the leg starting just inside the boot's top)
				for q in shs:
					if float(q[0]) >= (-s + 0.105 if tuck else -s + 0.05):
						sp.append([q[0], float(q[1]) + 0.011, float(q[2]) + 0.01, q[3]])
				if tuck:
					var q0 := _sec_at(shs, -s + 0.096)
					sp.insert(0, [-s + 0.096, float(q0[1]) + 0.013, float(q0[2]) + 0.012, q0[3]])
				else:
					sp.insert(0, [-s + 0.042, float(sp[0][1]) + 0.004, float(sp[0][2]) + 0.004, sp[0][3]])
				m.cloth = CLOTH_DENIM
				_loft(m, sp, pants_col, false, 1)
				m.cloth = 1.0
				var sps := _subdivided(sp)
				var sy0 := -s + (0.11 if tuck else 0.044)
				_side_strip(m, sps, side, sy0, 0.018, 0.0024, pants_col.darkened(0.32))
				_side_strip(m, sps, -side, sy0, 0.018, 0.0024, pants_col.darkened(0.32))
				if not tuck:
					var hq := _sec_at(sps, -s + 0.052)  # the hem's stitching
					_loft(m, [_grown(hq, 0.0012), _grown(_sec_at(sps, -s + 0.0535), 0.0012)], pants_col.lightened(0.24))
			if bool(look.get("piping", false)) and bg:
				_side_strip(m, shs, side, -s + 0.1, 0.015, 0.009, accent)
			if "knees" in look.get("armour", []):
				_knee_guard(kn, shs, side)
		else:  # (refine: a slim ankle, the calf filling out behind)
			_loft(m, _scaled([[-s + 0.07, 0.056, 0.062, 0.004], [-s * 0.55, 0.066, 0.078, 0.008], [-0.03, 0.066, 0.072, 0.002], [0.02, 0.072, 0.076]] if rf else
				[[-s + 0.07, 0.066, 0.074, 0.002], [0.02, 0.084, 0.088]], lw), suit)
		if not casual and not bg and of.get("shin_plates", true):  # (the hardsuit has none: a plain suit leg, as the loading art)
			# knee pad: a chunky rounded block in front of the knee
			m.frustum(I, oct(0.078 * lw, 0.05, 0.016, 0, -0.03 * lw), -0.045, oct(0.07 * lw, 0.044, 0.015, 0, -0.032 * lw), 0.03, plate, 3)
			# shin plate down to the boot
			m.face(Vector3(-0.026 * lw, -0.05, -0.043 * lw), Vector3(0.026 * lw, -0.05, -0.043 * lw),
				Vector3(0.022 * lw, -s + 0.1, -0.039 * lw), Vector3(-0.022 * lw, -s + 0.1, -0.039 * lw), plate.darkened(0.08), Vector3(0, 0.15, -1))
		if of.get("knee_light", false):  # the round light on the knee plate
			m.dq(Transform3D(Basis.IDENTITY, Vector3(0, -0.006, -0.03 * lw - 0.026)), 0, 0, 0.016, 0.016, Color("#ff3a3a"), 0.0, PI * 0.25)
		if panel_w > 0.0 and rf and not casual:
			_side_strip(m, _limb_secs(B["shin_secs"], -s + 0.07, 0.02) if B.has("shin_secs") else _scaled([[-s + 0.07, 0.056, 0.062, 0.004], [-s * 0.55, 0.066, 0.078, 0.008], [-0.03, 0.066, 0.072, 0.002], [0.02, 0.072, 0.076]], lw),
				side, -s + 0.1, -0.01, panel_w * 1.2, panel)
		elif panel_w > 0.0:  # the panel / piping down the outside of the shin to the boot
			m.dq(Transform3D(Basis(Vector3.UP, -side * PI * 0.5), Vector3(side * (0.039 * lw + 0.003), (-s + 0.09) * 0.5 - 0.01, 0.0)),
				0, 0, panel_w * 1.2, s - 0.1, panel)
		# boots: a lug sole a shade lighter, a rounded toe box, the instep up to an ankle shaft, laces on the front
		var sole := boot.lightened(0.1)
		var bw := lw * (0.88 if rf else 1.0)  # (refine: slimmer boots)
		if bg and _smooth_build:  # (the refined body, the Developer 2026-10-28: "the boots are a bit ultra chunky": a sleek
			# boot fitted to the slim ankle and the calf: a slimmer sole and toe, the shaft hugging the ankle up to the calf)
			# (round 3, with the slimmer ankle: the shaft narrower round it, a closer fit, the top a touch lower)
			if mq:  # (THE REFINED BASE, the Developer 2026-10-29: "make it into a human foot with a bit of detail")
				if boots_k == "combat":
					_combat_boot(m, side, s, lw, calf, _col(look.get("boot_col"), Color("#1d1d23")))
				else:
					_bare_foot(m, side, s, lw, skin)
				m.commit(kn, self)
				continue
			var bs := [[-s + 0.009, 0.064, 0.13, -0.025], [-s + 0.026, 0.064, 0.126, -0.024], [-s + 0.042, 0.056, 0.1, -0.014],
				[-s + 0.058, 0.048, 0.064, -0.002], [-s + 0.08, 0.046, 0.054, 0.0], [-s + 0.105, 0.048, 0.056, 0.001]]
			_loft(m, _scaled([[-s, 0.07, 0.138, -0.026], [-s + 0.01, 0.07, 0.138, -0.026]], lw), boot if mq else sole, true, 1 | 2)
			var bss := _scaled(bs, lw)
			if not calf.is_empty():  # (the shaft round the calf: never narrower than the leg there plus a little, centred on it)
				for q in bss:
					var y: float = q[0]
					if y > -s + 0.05:
						var cq := _sec_at(calf, y)
						q[1] = maxf(float(q[1]), float(cq[1]) + 0.005)
						q[2] = maxf(float(q[2]), float(cq[2]) + 0.006)
						q[3] = float(cq[3])
			_loft(m, bss, boot, true, 2)
			if "boots" in look.get("armour", []):  # (the Developer's reference 2026-10-28: a steel plate over the front of
				# the ankle, from the boot's top down onto the instep)
				_wrap_plate(kn, bss, [[-s + 0.104, 0.7, 0.002], [-s + 0.088, 1.0, 0.011], [-s + 0.064, 0.9, 0.011],
					[-s + 0.048, 0.5, 0.003]], 0.0, "boot_plate", Vector2(-s + 0.01, -s + 0.105))
			if mq:  # (the base: a bare foot, the boot's shape in skin, no toe cap or laces)
				m.commit(kn, self)
				continue
			var tz2 := (-0.025 - 0.132 * 0.5) * lw  # the toe's front
			m.frustum(I, oct(0.056 * lw, 0.024 * lw, 0.008, 0, tz2 + 0.011 * lw), -s + 0.009,
				oct(0.05 * lw, 0.02 * lw, 0.007, 0, tz2 + 0.012 * lw), -s + 0.024, boot.lightened(0.05), 2)  # the toe cap
			for k in 3:  # laces up the instep
				var ly := -s + 0.044 + k * 0.011
				m.dq(Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(0, ly, _front_z(bss, ly) - 0.003)), 0, 0, 0.026 * lw, 0.004, sole)
			m.commit(kn, self)
			continue
		_loft(m, _scaled([[-s, 0.09, 0.158, -0.031], [-s + 0.013, 0.09, 0.158, -0.031]], bw), sole, true, 1 | 2)
		_loft(m, _scaled([[-s + 0.012, 0.084, 0.15, -0.03], [-s + 0.03, 0.084, 0.148, -0.03], [-s + 0.046, 0.078, 0.124, -0.019],
			[-s + 0.062, 0.074, 0.094, -0.005], [-s + 0.105, 0.074, 0.086, 0.0]], bw), boot, true, 2)
		var tz := (-0.03 - 0.074 * 0.5) * bw  # the toe's front
		m.frustum(I, oct(0.07 * bw, 0.03 * bw, 0.01, 0, tz + 0.013 * bw), -s + 0.012,
			oct(0.064 * bw, 0.024 * bw, 0.008, 0, tz + 0.014 * bw), -s + 0.03, boot.lightened(0.05), 2)  # the toe cap
		for k in 3:  # laces up the instep
			var ly := -s + 0.045 + k * 0.012
			m.dq(Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(0, ly, _front_z(_scaled([[-s + 0.046, 0.078, 0.124, -0.019],
				[-s + 0.062, 0.074, 0.094, -0.005], [-s + 0.105, 0.074, 0.086, 0.0]], bw), ly) - 0.003)), 0, 0, 0.034 * bw, 0.004, sole)
		if accent_band.a > 0.0:  # the hardsuit's band round the boot top
			_loft(m, _scaled([[-s + 0.07, 0.078, 0.092, -0.004], [-s + 0.09, 0.077, 0.088, -0.001]], bw), accent_band, false, 1 | 2)
		m.commit(kn, self)
	_smooth_build = false  # (the smooth trial: the body only; cosmetics and the head build as ever)

	ChibiCosmetics.meshes(self)  # the WARDROBE's 3D items (look["cos"]: scripts/cosmetics.gd)

	# --- head (modelled in head units, node scaled down)
	_ph_front = null
	_ph_back = null
	if pixel_heads:
		_build_pixel_head()
		return
	var hm := MB.new()
	match hk:
		"human":
			_head_human(hm, skin, officer, accent)
		"frog", "apu", "peepo":
			_head_frog(hm, hk, officer)
		"wojak", "doomer":
			_head_wojak(hm, hk, skin, officer)
		"doge":
			_head_doge(hm, officer)
		"chad":
			_head_chad(hm, skin, officer)
	hm.commit(head, self)
	if hk != "human":  # the meme heads are modelled smaller than a head of hair: match the pilots' big heads
		head.scale *= 1.22
		head.position.y += 0.012


## The webbing harness (the old suit / the v2 suits): belt + buckle, shoulder straps to the belt, chest strap; an H on the back.
func _harness(m: MB, tor: Array, top_y: float, gk: float, strap: Color, metal: Color) -> void:
	var I := Transform3D.IDENTITY
	# belt (a ring a little proud of the waist) with a front buckle
	var bw := [[0.012, 0.0], [0.05, 0.0]]
	for s in bw:
		s[1] = _half_w(tor, s[0]) * 2.0 + 0.012
	m.frustum(I, oct(bw[0][1], 0.118 * gk / 0.8, 0.03), bw[0][0], oct(bw[1][1], 0.112 * gk / 0.8, 0.03), bw[1][0], strap, 2)
	_buckle(m, tor, 0.0, 0.031, 0.034, 0.026, metal)
	# harness: shoulder straps down the front to the belt, a chest strap with a buckle; an H on the back
	var sx_top := 0.045 * gk / 0.8
	for sx in [-1.0, 1.0]:
		_strap(m, tor, sx * sx_top, top_y, sx * 0.032, 0.05, 0.02 * gk / 0.8, strap)
		_strap(m, tor, sx * sx_top, top_y, sx * 0.04, 0.05, 0.02 * gk / 0.8, strap, 1.0)
		_buckle(m, tor, sx * 0.042, 0.19 if not _male else 0.205, 0.024, 0.02, metal)
		# over the shoulders (seen from above)
		var zf := _front_z(tor, top_y) - 0.002
		var zb := _front_z(tor, top_y, 1.0) + 0.002
		var w := 0.011 * gk / 0.8
		m.face(Vector3(sx * sx_top - w, top_y + 0.003, zf), Vector3(sx * sx_top + w, top_y + 0.003, zf),
			Vector3(sx * sx_top + w, top_y + 0.003, zb), Vector3(sx * sx_top - w, top_y + 0.003, zb), strap, Vector3.UP)
	var cy: float = 0.165 if not _male else 0.18
	_strap(m, tor, -0.05, cy, 0.05, cy, 0.016, strap)
	_buckle(m, tor, 0.0, cy, 0.03, 0.022, metal)
	_strap(m, tor, -0.055, 0.15, 0.055, 0.15, 0.016, strap, 1.0)


## A rank's bars, in order (OUTFITS_LIB.RANK_MARKS): ROOKIE / PILOT / VETERAN 1-3 dark bars; ACE one gold bar;
## KENSEI a gold bar and a red one. Simple marks: the plate itself never changes colour.
static func _rank_bars(rank: Dictionary) -> Array:
	var cols := []
	for k in int(rank.get("bars", 0)):
		cols.append(Color("#15151b"))
	if rank.get("gold", false):
		cols.append(GOLD)
	if rank.get("mark", false):
		cols.append(Color("#c8202a"))
	return cols


## RANK on a pauldron's top (y 0.034, `w` across, centred at x cx): the bars across it, front to back (dark, not
## the design sheet's white: white vanishes on the grey plate at sprite size).
static func _rank_marks(m: MB, rank: Dictionary, cx: float, w: float, y := 0.0352) -> void:
	var cols := _rank_bars(rank)
	var n := cols.size()
	var hx := w * 0.36
	var d := 0.011
	var pitch := 0.017
	for k in n:
		var z0 := -d * 0.5 + (k - (n - 1) * 0.5) * pitch
		m.face(Vector3(cx - hx, y, z0), Vector3(cx + hx, y, z0), Vector3(cx + hx, y, z0 + d), Vector3(cx - hx, y, z0 + d),
			cols[k], Vector3.UP)


## RANK on a pauldron's outer face (xf: that face's plane): the same bars stacked down it.
static func _rank_side(m: MB, rank: Dictionary, xf: Transform3D, aw: float) -> void:
	var cols := _rank_bars(rank)
	for k in cols.size():
		m.dq(xf, 0, -0.006 - k * 0.013, 0.036 * aw, 0.008, cols[k])

## Sensor headband: temple pods (accent shell, `band`-coloured sensor face); stays clear of the face.
func _headband(m: MB, accent: Color, band: Color, prof: Array, cz: float) -> void:
	for sx in [-1.0, 1.0]:
		var xf := Transform3D(Basis(Vector3.BACK, -sx * PI * 0.5), Vector3(sx * prof[0].x, prof[0].y, cz))
		m.frustum(xf, rect(0.08, 0.11), -0.01, rect(0.06, 0.08), 0.035, accent, 2, band)


func _eye(m: MB, x: float, side: float, iris: Color, sharp: bool) -> void:
	var w := 0.118
	var h := 0.128 if sharp else 0.14
	var xf := Transform3D.IDENTITY
	m.dq(xf, x, 0.0, w, h, EYE_DARK, -0.004)
	# heavy upper lid with an outer flick (cute lashes)
	m.dq(xf, x + side * 0.008, h * 0.47, w * 1.14, h * 0.2, EYE_DARK, -0.005, -side * (0.16 if sharp else 0.08))
	m.dq(xf, x + side * w * 0.6, h * 0.28, w * 0.22, h * 0.13, EYE_DARK, -0.005, side * 0.6)
	# two-tone iris: dark upper half, bright lower glow
	m.dq(xf, x, -h * 0.07, w * 0.72, h * 0.74, iris, -0.006)
	m.dq(xf, x, h * 0.17, w * 0.72, h * 0.28, iris.darkened(0.55), -0.007)
	m.dq(xf, x, -h * 0.31, w * 0.46, h * 0.16, iris.lightened(0.5), -0.007)
	# highlights (same side on both eyes: one light source)
	m.dq(xf, x - w * 0.17, h * 0.12, w * 0.34, h * 0.3, Color.WHITE, -0.008)
	m.dq(xf, x + w * 0.2, -h * 0.22, w * 0.15, h * 0.12, Color.WHITE, -0.008)


## Face decals + the eyes/mouth nodes on the tilted face plane.
func _face(hm: MB, skin: Color, iris: Color, officer: bool) -> void:
	var fx := _face_xf()
	var cheek := skin.lerp(BLUSH, 0.2 if _male else 0.42)
	var lip := skin.darkened(0.45) if _male else LIP
	for sx in [-1.0, 1.0]:
		hm.dq(fx, sx * 0.148, -0.092, 0.07, 0.03, cheek, -0.002)
	if officer:  # small old scar across the cheek
		hm.dq(fx, -0.16, -0.06, 0.055, 0.011, skin.darkened(0.28), -0.003, 0.7)
	var em := MB.new()
	_eye(em, -0.098, -1.0, iris, officer or _male)
	_eye(em, 0.098, 1.0, iris, officer or _male)
	eyes = em.commit(head, self, "eyes")
	eyes.transform = fx
	var mm := MB.new()
	if officer:  # confident smirk
		mm.dq(Transform3D.IDENTITY, -0.004, 0.0, 0.042, 0.014, lip, -0.004, 0.2)
		mm.dq(Transform3D.IDENTITY, 0.022, 0.009, 0.016, 0.014, lip, -0.004)
	else:  # small smile
		mm.dq(Transform3D.IDENTITY, 0.0, 0.0, 0.036, 0.014, lip, -0.004)
		for sx in [-1.0, 1.0]:
			mm.dq(Transform3D.IDENTITY, sx * 0.024, 0.008, 0.014, 0.014, lip, -0.004)
	mouth = mm.commit(head, self, "mouth")
	mouth.transform = fx * Transform3D(Basis.IDENTITY, Vector3(0, -0.122, 0))


func _head_human(hm: MB, skin: Color, officer: bool, accent: Color) -> void:
	var hair := _col(look.get("hair"), Color("#3b2a22"))
	var iris := _col(look.get("eyes"), Color("#2a5fd0"))
	var style := clampi(int(look.get("hair_style", 0)), 0, HAIR_STYLES.size() - 1)
	var hair_dk := hair.darkened(0.2)
	var hair_lt := hair.lightened(0.12)
	var I := Transform3D.IDENTITY
	var fx := _face_xf()
	# skull: round-bottomed hexagonal sections whose fronts lie on the tilted face plane
	var secs := [[-0.04, 0.33, 0.27, 0.085], [0.06, 0.47, 0.36, 0.06], [0.24, 0.48, 0.38, 0.07]]
	for k in secs.size() - 1:
		var a: Array = secs[k]
		var b: Array = secs[k + 1]
		hm.frustum(I, hexa(a[1], a[2], a[3], 0, _fz(a[0]) + a[2] * 0.5), a[0],
			hexa(b[1], b[2], b[3], 0, _fz(b[0]) + b[2] * 0.5), b[0], skin, 0)
	_face(hm, skin, iris, officer)

	# hair cap: three rounded rings, front edge sits just over the brow line
	# (a low crown: from the 38° sprite camera a tall one reads as a helmet and hides the face)
	var rings := [[0.19, 0.56, 0.47, 0.17, _fz(0.19) - 0.012], [0.27, 0.6, 0.51, 0.19, -0.205],
		[0.34, 0.58, 0.5, 0.2, -0.195], [0.4, 0.5, 0.44, 0.18, -0.165], [0.435, 0.3, 0.27, 0.11, -0.1]]
	for k in rings.size() - 1:
		var a: Array = rings[k]
		var b: Array = rings[k + 1]
		hm.frustum(I, oct(a[1], a[2], a[3], 0, a[4] + a[2] * 0.5), a[0], oct(b[1], b[2], b[3], 0, b[4] + b[2] * 0.5), b[0],
			hair, 2 if k == rings.size() - 2 else 0)
	# anime hair shine: a broken light arc across the front of the crown
	var shine := hair.lightened(0.3) if hair.get_luminance() < 0.6 else hair.darkened(0.1)
	m_face_strip(hm, -0.2, -0.1, 0.345, shine)
	m_face_strip(hm, 0.08, 0.13, 0.36, shine)

	# fringe on the face plane (strands with a centre part); bob gets a blunt cut
	var bang := PackedVector2Array([Vector2(-0.28, 0.24), Vector2(0.28, 0.24), Vector2(0.275, 0.09),
			Vector2(0.215, 0.03), Vector2(0.175, 0.095), Vector2(0.115, 0.06), Vector2(0.065, 0.11),
			Vector2(0.02, 0.045), Vector2(-0.01, 0.1), Vector2(-0.06, 0.05), Vector2(-0.105, 0.105),
			Vector2(-0.16, 0.06), Vector2(-0.2, 0.1), Vector2(-0.245, 0.025), Vector2(-0.275, 0.09)])
	var skip := [0]
	for e in range(2, bang.size() - 1):
		skip.append(e)
	hm.slab(bang, -0.045, 0.0, hair, skip, fx)

	# side locks framing the face (long, loose strands for long hair / ponytail)
	var lock_len := (0.3 if _male else 0.36) if (style == 1 or style == 2) else (0.13 if _male else 0.16)
	if style == 4:  # the style sheet's bob: locks down past the jaw
		lock_len = 0.17 if _male else 0.21
	for sx in [-1.0, 1.0]:
		var lk := PackedVector2Array([Vector2(sx * 0.205, 0.12), Vector2(sx * 0.29, 0.12),
			Vector2(sx * 0.285, -lock_len * 0.55), Vector2(sx * 0.255, -lock_len),
			Vector2(sx * 0.215, -lock_len * 0.45)])
		hm.slab(lk, -0.03, 0.03, hair, [0], fx, true)
	if style == 2 and officer:  # one loose strand falling across the forehead
		hm.slab(PackedVector2Array([Vector2(0.02, 0.11), Vector2(0.075, 0.11), Vector2(0.05, -0.04),
			Vector2(0.03, -0.085)]), -0.05, -0.03, hair_lt, [0], fx, true)

	# side + back hair wrapping the skull down to the jaw (keeps the hair from reading as a helmet)
	var hem := -0.05 if _male else (-0.11 if style == 4 else -0.08)
	hm.frustum(I, hexa(0.5, 0.36, 0.1, 0, 0.05), hem, hexa(0.565, 0.42, 0.11, 0, 0.03), 0.22, hair_dk, 0)
	# strand tips along the hem: a ragged anime edge instead of a cut line
	var tip3 := PackedVector2Array([Vector2(-0.045, -0.02), Vector2(0.045, -0.02), Vector2(0, 0.025)])
	var pt := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for k in 7:
		var ang := lerpf(-1.9, 1.9, k / 6.0)
		var at := Vector3(sin(ang) * 0.24, hem + 0.025, 0.05 + cos(ang) * 0.17)
		hm.frustum(Transform3D(Basis.from_euler(Vector3(PI, -ang, 0)), at), tip3, 0.0, pt, 0.07 + 0.02 * (k % 2), hair_dk, 0)

	match style:
		0:  # short, fluffy tufts + ahoge
			var tri3 := PackedVector2Array([Vector2(-0.07, -0.045), Vector2(0.07, -0.045), Vector2(0, 0.06)])
			var tip := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
			var tufts := [[Vector3(-0.15, 0.08, 0.2), Vector3(-2.3, 0, 0.5)], [Vector3(0.15, 0.08, 0.2), Vector3(-2.3, 0, -0.5)],
				[Vector3(0.0, 0.05, 0.23), Vector3(-2.6, 0, 0)], [Vector3(-0.27, 0.21, 0.06), Vector3(0.2, 0, 2.75)],
				[Vector3(0.27, 0.21, 0.06), Vector3(0.2, 0, -2.75)]]
			for s in tufts:
				hm.frustum(Transform3D(Basis.from_euler(s[1]), s[0]), tri3, 0.0, tip, 0.13, hair, 0)
			_ahoge(hm, hair)
		1:  # long straight, down the back
			var hb := -0.3 if _male else -0.44
			var hmid := hb * 0.35
			hm.frustum(I, oct(0.5, 0.2, 0.08, 0, 0.215), hmid, oct(0.6, 0.27, 0.1, 0, 0.16), 0.36, hair_dk, 0)
			hm.frustum(I, oct(0.34, 0.12, 0.05, 0, 0.25), hb, oct(0.5, 0.2, 0.08, 0, 0.215), hmid, hair_dk, 1)
			for sx in [-1.0, 0.0, 1.0]:  # lighter locks lying over the mass, so it reads as hair, not a cape
				hm.frustum(I, oct(0.07, 0.05, 0.02, sx * 0.13, 0.305), hb + 0.04, oct(0.11, 0.07, 0.025, sx * 0.15, 0.29), 0.2, hair, 1)
			var tip4 := PackedVector2Array([Vector2(-0.05, -0.03), Vector2(0.05, -0.03), Vector2(0.05, 0.03), Vector2(-0.05, 0.03)])
			var pt4 := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
			for k in 5:  # pointed strand ends
				hm.frustum(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(-0.13 + k * 0.065, hb + 0.01, 0.25)), tip4, 0.0, pt4,
					0.09 + 0.04 * (k % 2), hair_dk, 0)
		2:  # high ponytail
			hm.box(Vector3(-0.045, 0.3, 0.25), Vector3(0.045, 0.37, 0.3), accent, 0)
			tail_a = _pivot(head, "tail_a", Vector3(0, 0.34, 0.29))
			var tm := MB.new()
			var tl := (-0.62 if officer else -0.5) * (1.0 if _male else 1.15)
			tm.frustum(I, hexa(0.18, 0.15, 0.045, 0, 0.01), -0.12, hexa(0.09, 0.08, 0.025), 0.04, hair, 2)
			tm.frustum(I, hexa(0.03, 0.03, 0.008, 0, 0.05), tl, hexa(0.18, 0.15, 0.045, 0, 0.01), -0.12, hair, 0)
			tm.commit(tail_a, self)
			tail_a.rotation = Vector3(-0.55, 0.0, 0.32 if officer else 0.0)  # the captain's flips to one side
		3:  # twin tails with ribbons
			for sx in [-1.0, 1.0]:
				hm.box(Vector3(sx * 0.29 - 0.04, 0.29, 0.06), Vector3(sx * 0.29 + 0.04, 0.37, 0.14), accent, 2)
				var tp := _pivot(head, "tail_b" if sx > 0 else "tail_a", Vector3(sx * 0.3, 0.33, 0.1))
				var tm := MB.new()
				tm.frustum(I, hexa(0.16, 0.14, 0.04, sx * 0.01), -0.1, hexa(0.08, 0.08, 0.02), 0.03, hair, 2)
				tm.frustum(I, hexa(0.03, 0.03, 0.008, sx * 0.04), -0.5 if _male else -0.6, hexa(0.16, 0.14, 0.04, sx * 0.01), -0.1, hair, 0)
				tm.commit(tp, self)
				tp.rotation.z = sx * (0.35 if _male else 0.2)
				if sx < 0:
					tail_a = tp
				else:
					tail_b = tp
			_ahoge(hm, hair)
		4:  # bob: full rounded sides down to the chin
			for sx in [-1.0, 1.0]:
				hm.frustum(I, oct(0.1, 0.36, 0.035, sx * 0.268, 0.03), -0.09, oct(0.1, 0.42, 0.035, sx * 0.272, 0.02), 0.24,
					hair, 1)
			_ahoge(hm, hair)
	# the captain keeps her sensor headband (gold band); line pilots go bare-headed like the style sheet
	if officer:
		var prof := [Vector2(0.3, 0.3), Vector2(0.3, 0.37), Vector2(0.255, 0.458), Vector2(0.0, 0.512)]
		_headband(hm, accent, GOLD, prof, 0.03)
	if tail_a:
		_tail_rest = tail_a.rotation
	if tail_b:
		_tail_b_rest = tail_b.rotation


## Light strip on the front slope of the hair cap (between rings at y 0.34 and 0.4).
func m_face_strip(hm: MB, x0: float, x1: float, y: float, col: Color) -> void:
	var y0 := y - 0.016
	var y1 := y + 0.016
	var z0 := -0.195 + (y0 - 0.34) / 0.06 * 0.03 - 0.006
	var z1 := -0.195 + (y1 - 0.34) / 0.06 * 0.03 - 0.006
	hm.face(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1 - 0.01, y1, z1), Vector3(x0 + 0.01, y1, z1),
		col, Vector3(0, 0.6, -1))


func _ahoge(hm: MB, hair: Color) -> void:
	var tri3 := PackedVector2Array([Vector2(-0.035, -0.02), Vector2(0.035, -0.02), Vector2(0, 0.025)])
	var tip := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	hm.frustum(Transform3D(Basis.from_euler(Vector3(-0.5, 0, 0.35)), Vector3(0.03, 0.425, -0.02)), tri3, 0.0, tip, 0.12, hair, 0)


func _head_frog(hm: MB, kind: String, _officer: bool) -> void:
	var green := Color("#5f9a3a") if kind == "frog" else (APU_GREEN if kind == "apu" else Color("#4f8f3c"))
	var hat := _col(look.get("hair"), Color("#c8322e"))
	var white := Color("#eef0e8")
	if kind == "frog":
		hm.frustum(Transform3D.IDENTITY, oct(0.40, 0.32, 0.08), 0.03, oct(0.46, 0.36, 0.09), 0.18, green, 1)
		hm.frustum(Transform3D.IDENTITY, oct(0.46, 0.36, 0.09), 0.18, oct(0.38, 0.30, 0.09), 0.30, green, 2)
		# eye bulges with heavy droopy lids
		for sx in [-1.0, 1.0]:
			hm.frustum(Transform3D.IDENTITY, oct(0.17, 0.16, 0.04, sx * 0.1, -0.08), 0.22, oct(0.15, 0.14, 0.04, sx * 0.1, -0.08), 0.38, green, 2)
			hm.quad(Vector3(sx * 0.1, 0.285, -0.161), 0.13, 0.08, white)
			hm.quad(Vector3(sx * 0.1 + sx * 0.015, 0.28, -0.163), 0.045, 0.06, Color("#151515"))
			hm.quad(Vector3(sx * 0.1, 0.32, -0.165), 0.15, 0.06, green.darkened(0.1), sx * -0.18)  # lid
		# wide lips
		hm.box(Vector3(-0.17, 0.065, -0.205), Vector3(0.17, 0.115, -0.15), Color("#a8483a"), 3)
		hm.box(Vector3(-0.15, 0.06, -0.21), Vector3(0.15, 0.07, -0.16), Color("#6e2a22"), 0)
	elif kind == "apu":  # docs/art/apu_ref.png: round baby-frog head, big sparkly eyes under heavy lids, small brown mouth
		hm.frustum(Transform3D.IDENTITY, oct(0.34, 0.28, 0.09), 0.03, oct(0.42, 0.34, 0.11), 0.17, green, 1)
		hm.frustum(Transform3D.IDENTITY, oct(0.42, 0.34, 0.11), 0.17, oct(0.32, 0.26, 0.09), 0.30, green, 2)
		for sx in [-1.0, 1.0]:
			hm.frustum(Transform3D.IDENTITY, oct(0.16, 0.14, 0.04, sx * 0.1, -0.08), 0.22, oct(0.14, 0.12, 0.04, sx * 0.1, -0.08), 0.38, green, 2)
			hm.quad(Vector3(sx * 0.1, 0.27, -0.161), 0.13, 0.10, white)
			hm.quad(Vector3(sx * 0.1, 0.265, -0.163), 0.085, 0.085, Color("#151515"))
			hm.quad(Vector3(sx * 0.1 - 0.018, 0.282, -0.165), 0.024, 0.024, Color.WHITE)  # sparkles
			hm.quad(Vector3(sx * 0.1 + 0.02, 0.25, -0.165), 0.014, 0.014, Color.WHITE)
			hm.quad(Vector3(sx * 0.1, 0.315, -0.166), 0.15, 0.045, green.darkened(0.12), sx * 0.18)  # heavy sad lid
		hm.quad(Vector3(0, 0.115, -0.176), 0.09, 0.045, APU_LIP)
		hm.quad(Vector3(0, 0.113, -0.178), 0.05, 0.022, Color("#2a1410"))
	else:  # peepo
		hm.frustum(Transform3D.IDENTITY, oct(0.36, 0.30, 0.10), 0.03, oct(0.44, 0.36, 0.12), 0.18, green, 1)
		hm.frustum(Transform3D.IDENTITY, oct(0.44, 0.36, 0.12), 0.18, oct(0.34, 0.28, 0.10), 0.34, green, 2)
		for sx in [-1.0, 1.0]:
			hm.frustum(Transform3D.IDENTITY, oct(0.16, 0.10, 0.04, sx * 0.09, -0.16), 0.16, oct(0.16, 0.10, 0.04, sx * 0.09, -0.16), 0.31, white, 2)
			hm.quad(Vector3(sx * 0.09 + sx * 0.012, 0.23, -0.212), 0.08, 0.10, Color("#111111"))
			hm.quad(Vector3(sx * 0.09 - 0.014, 0.258, -0.214), 0.026, 0.03, Color.WHITE)
		hm.quad(Vector3(0, 0.10, -0.181), 0.10, 0.018, Color("#a83a3a"))
		# tiny cap
		hm.frustum(Transform3D.IDENTITY, oct(0.26, 0.24, 0.07, 0, 0.02), 0.31, oct(0.16, 0.15, 0.05, 0, 0.02), 0.40, hat, 2)
		hm.frustum(Transform3D.IDENTITY, rect(0.20, 0.16, 0, -0.17), 0.32, rect(0.20, 0.16, 0, -0.17), 0.335, hat.darkened(0.15), 3)


func _head_wojak(hm: MB, kind: String, skin: Color, _officer: bool) -> void:
	var pale := skin.lerp(Color("#f4efe8"), 0.5)
	var line := Color("#2a2622")
	hm.frustum(Transform3D.IDENTITY, oct(0.28, 0.30, 0.08), 0.03, oct(0.36, 0.36, 0.09), 0.20, pale, 1)
	hm.frustum(Transform3D.IDENTITY, oct(0.36, 0.36, 0.09), 0.20, oct(0.34, 0.34, 0.10), 0.38, pale, 0)
	hm.frustum(Transform3D.IDENTITY, oct(0.34, 0.34, 0.10), 0.38, oct(0.22, 0.24, 0.07), 0.45, pale, 2)
	for sx in [-1.0, 1.0]:
		hm.box(Vector3(sx * 0.19 - 0.025, 0.14, -0.02), Vector3(sx * 0.19 + 0.025, 0.24, 0.05), pale.darkened(0.08), 3)  # ears
		hm.quad(Vector3(sx * 0.07, 0.235, -0.181), 0.06, 0.014, line)  # eye slit
		hm.quad(Vector3(sx * 0.075, 0.275, -0.181), 0.075, 0.012, line, sx * -0.3)  # sad brows
		if kind == "doomer":
			hm.quad(Vector3(sx * 0.07, 0.21, -0.1805), 0.07, 0.03, Color("#6a5a70"))  # eye bags
	hm.box(Vector3(-0.022, 0.15, -0.22), Vector3(0.022, 0.23, -0.17), pale.darkened(0.05), 2)  # nose
	var mm := MB.new()
	mm.quad(Vector3(0, 0, -0.181), 0.07, 0.01, line)
	mouth = mm.commit(head, self, "mouth")
	mouth.position.y = 0.095
	if kind == "doomer":
		var beanie := _col(look.get("hair"), Color("#18181c")).darkened(0.35)
		hm.frustum(Transform3D.IDENTITY, oct(0.38, 0.38, 0.10), 0.30, oct(0.38, 0.38, 0.10), 0.37, beanie.lightened(0.08), 1)
		hm.frustum(Transform3D.IDENTITY, oct(0.37, 0.37, 0.10), 0.37, oct(0.20, 0.22, 0.06), 0.50, beanie, 2)
		# cigarette
		hm.box(Vector3(0.03, 0.087, -0.26), Vector3(0.045, 0.1, -0.18), Color("#f0ece4"), 2)
		hm.box(Vector3(0.03, 0.087, -0.272), Vector3(0.045, 0.1, -0.26), Color("#ff6a1a"), 1)


func _head_doge(hm: MB, _officer: bool) -> void:
	var fur := Color("#d9a35a")
	var cream := Color("#f4e6c8")
	hm.frustum(Transform3D.IDENTITY, oct(0.34, 0.30, 0.08), 0.03, oct(0.40, 0.34, 0.09), 0.20, fur, 1)
	hm.frustum(Transform3D.IDENTITY, oct(0.40, 0.34, 0.09), 0.20, oct(0.34, 0.30, 0.09), 0.35, fur, 2)
	hm.frustum(Transform3D.IDENTITY, oct(0.20, 0.12, 0.04, 0, -0.20), 0.04, oct(0.16, 0.12, 0.04, 0, -0.20), 0.16, cream, 3)  # muzzle
	hm.box(Vector3(-0.035, 0.125, -0.265), Vector3(0.035, 0.165, -0.24), Color("#141414"), 2)  # nose
	hm.quad(Vector3(0, 0.07, -0.261), 0.07, 0.012, Color("#3a2a22"))
	for sx in [-1.0, 1.0]:
		hm.quad(Vector3(sx * 0.085, 0.23, -0.171), 0.05, 0.035, Color("#1a1410"), sx * 0.25)
		hm.quad(Vector3(sx * 0.13, 0.15, -0.165), 0.06, 0.08, cream)
		var xf := Transform3D(Basis.from_euler(Vector3(0.1, 0, -sx * 0.35)), Vector3(sx * 0.12, 0.31, 0.02))
		hm.frustum(xf, rect(0.12, 0.08), 0.0, rect(0.0, 0.0, sx * 0.01), 0.15, fur, 0)
		hm.quad(Vector3(sx * 0.135, 0.37, -0.025), 0.04, 0.06, Color("#c0805a"), -sx * 0.35)


func _head_chad(hm: MB, skin: Color, _officer: bool) -> void:
	var hair := _col(look.get("hair"), Color("#e0c070"))
	var line := Color("#2a2420")
	hm.frustum(Transform3D.IDENTITY, rect(0.36, 0.30, 0, 0.0), 0.02, rect(0.40, 0.34), 0.14, skin, 1)  # big jaw
	hm.frustum(Transform3D.IDENTITY, rect(0.40, 0.34), 0.14, oct(0.36, 0.34, 0.07), 0.40, skin, 0)
	hm.box(Vector3(-0.12, 0.0, -0.20), Vector3(0.12, 0.08, -0.15), skin.darkened(0.05), 3)  # chin
	hm.box(Vector3(-0.022, 0.15, -0.225), Vector3(0.022, 0.24, -0.17), skin.darkened(0.06), 2)  # nose
	for sx in [-1.0, 1.0]:
		hm.quad(Vector3(sx * 0.075, 0.25, -0.171), 0.07, 0.022, line)
		hm.quad(Vector3(sx * 0.075, 0.285, -0.171), 0.09, 0.025, hair.darkened(0.3), sx * 0.12)
	hm.quad(Vector3(0, 0.07, -0.2005), 0.18, 0.06, skin.darkened(0.25))  # stubble
	var mm := MB.new()
	mm.quad(Vector3(0, 0, -0.2015), 0.09, 0.012, line)
	mouth = mm.commit(head, self, "mouth")
	mouth.position.y = 0.11
	# slicked-back hair block
	hm.frustum(Transform3D.IDENTITY, oct(0.40, 0.38, 0.08, 0, 0.02), 0.33, oct(0.34, 0.34, 0.08, 0, 0.04), 0.47, hair, 2)
	hm.slab(PackedVector2Array([Vector2(-0.2, 0.33), Vector2(0.2, 0.33), Vector2(0.17, 0.47), Vector2(-0.06, 0.49)]), -0.2, -0.16, hair, [])


# ---------------------------------------------------------------- animation
func _process(dt: float) -> void:
	if _s4 != null:  # (a dance or the sprint: Set4Pilot.dance_tick lays it on, after her clips)
		var d := dance_clip if dance_clip != "" else (LobbyDance.SPRINT if move > Set4Motion.above("sprint") and not _s4.ap.has_animation("sprint") else "")
		_s4.dance = d if not (sitting or dangle or legs_out or lying or dead) else ""
		_s4.drive(move, sitting or dangle or legs_out or lying, talking)
		_s4.face_tick(dt, talking, dead)
		return
	if body == null:
		return
	if dead:
		_dead = move_toward(_dead, 1.0, dt * 2.5)
		if _dead >= 1.0:
			dt = 0.0  # (settled: the clock stops; every pose term below holds still)
	_t += dt
	_move_s = move_toward(_move_s, clampf(move, 0.0, 1.0), dt * 4.0)
	_sit = move_toward(_sit, 1.0 if sitting and not lying else 0.0, dt * 3.0)
	_lie = move_toward(_lie, 1.0 if lying else 0.0, dt * 2.5)
	_talk = move_toward(_talk, 1.0 if talking else 0.0, dt * 3.0)
	_use = move_toward(_use, 1.0 if using and not sitting else 0.0, dt * 4.0)
	_wash = move_toward(_wash, 1.0 if washing and not sitting else 0.0, dt * 5.0)
	var m := _move_s * (1.0 - _sit)
	var run := clampf((m - 0.62) / 0.38, 0.0, 1.0)  # the lounge's walk is move ~0.55, its run 1.0
	if m > 0.001:
		_phase += dt * TAU * (1.6 + 0.6 * m + 0.5 * run)
	var sw := sin(_phase)
	var breath := sin(_t * 2.4)
	var idle := 1.0 - m

	# --- standing / walking (long legs: moderate stride, body lowest at full stride)
	var stride := (0.55 if _male else 0.5) * (1.0 + 0.3 * run)
	var bend := (0.18 if _male else 0.22) + 1.0 * run  # relaxed elbows; pumping when running
	var swing := 0.42 + 0.3 * run
	body.position.y = (absf(cos(_phase)) - 0.6) * (0.03 + 0.03 * run) * m + breath * 0.003 * idle
	body.rotation.z = sin(_t * 0.8) * 0.025 * idle * (1.0 - _sit) + sw * 0.025 * m
	hips.position.y = _hip_y
	hips.rotation = Vector3(0, -sw * 0.14 * m, sw * (0.03 if _male else 0.06) * m)
	torso.rotation = Vector3(-0.07 * m - 0.16 * run + breath * 0.012 * idle, sw * 0.2 * m, -sw * (0.03 if _male else 0.07) * m)
	torso.position.y = breath * 0.004 * idle
	head.rotation = Vector3(HEAD_LIFT + 0.03 * m + breath * 0.02 * idle, -sw * 0.08 * m, sin(_t * 0.65) * 0.06 * idle + sw * 0.03 * m)
	thigh_l.rotation = Vector3(sw * stride * m, 0, 0)
	thigh_r.rotation = Vector3(-sw * stride * m, 0, 0)
	knee_l.rotation = Vector3(-maxf(0.0, cos(_phase)) * (0.55 + 0.35 * m) * m - 0.04 * m, 0, 0)
	knee_r.rotation = Vector3(-maxf(0.0, -cos(_phase)) * (0.55 + 0.35 * m) * m - 0.04 * m, 0, 0)
	var splay := 0.09 if _male else 0.15  # women's arms clear the wider hips
	arm_l.rotation = Vector3(-sw * swing * m + breath * 0.03 * idle, 0, -splay - 0.05 * m - breath * 0.02 * idle)
	arm_r.rotation = Vector3(sw * swing * m + breath * 0.03 * idle, 0, splay + 0.05 * m + breath * 0.02 * idle)
	elbow_l.rotation = Vector3(bend + maxf(0.0, -sw) * 0.22 * m, 0, 0)
	elbow_r.rotation = Vector3(bend + maxf(0.0, sw) * 0.22 * m, 0, 0)

	# --- sit blend (hips at seat height, thighs level, shins down, hands resting on the lap)
	if _sit > 0.0:
		var s := _sit
		var kick := sin(_t * 2.2)
		hips.position.y = lerpf(_hip_y, _sit_y, s)
		hips.rotation.z *= 1.0 - s
		thigh_l.rotation.x = lerpf(thigh_l.rotation.x, 1.5, s)
		thigh_r.rotation.x = lerpf(thigh_r.rotation.x, 1.5, s)
		thigh_l.rotation.y = lerpf(0.0, 0.06 if _male else -0.04, s)
		thigh_r.rotation.y = lerpf(0.0, -0.06 if _male else 0.04, s)
		var kb := -0.25 if legs_out else (-1.3 if dangle else -1.45)  # (dangling: the shins a little forward, clear of the seat's front)
		var ka := 0.06 if legs_out else (0.13 if dangle else 0.04)  # (a fidget, the boots stay down; dangling, a slow swing)
		var kw := sin(_t * 1.5) if dangle else kick
		knee_l.rotation.x = lerpf(knee_l.rotation.x, kb + kw * ka, s)
		knee_r.rotation.x = lerpf(knee_r.rotation.x, kb - kw * ka, s)
		torso.rotation.x = lerpf(torso.rotation.x, 0.04 + breath * 0.012, s)
		torso.rotation.z *= 1.0 - s
		arm_l.rotation = arm_l.rotation.lerp(Vector3(0.15, 0, -0.1), s)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0.15, 0, 0.1), s)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 0.95, s)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 0.95, s)

	# --- lying on the back: the body turned up about the hips (hips at the origin, LIE_BACK up), knees up, arms down
	if _lie > 0.0:
		var l := smoothstep(0.0, 1.0, _lie)
		body.rotation = body.rotation.lerp(Vector3(PI * 0.5 - LIE_PROP, 0, 0), l)
		var la := PI * 0.5 - LIE_PROP  # (the hips land exactly LIE_BACK over the origin at this lean)
		body.position = body.position.lerp(Vector3(0, LIE_BACK - _hip_y * cos(la), -_hip_y * sin(la)), l)
		hips.position.y = _hip_y
		hips.rotation = hips.rotation.lerp(Vector3.ZERO, l)
		torso.rotation = torso.rotation.lerp(Vector3(breath * 0.015, 0, 0), l)
		torso.position.y = lerpf(torso.position.y, 0.0, l)
		thigh_l.rotation = thigh_l.rotation.lerp(Vector3(LIE_PROP - 0.03, 0, -0.04), l)  # (the legs resting on the mattress)
		thigh_r.rotation = thigh_r.rotation.lerp(Vector3(LIE_PROP - 0.03, 0, 0.04), l)
		knee_l.rotation.x = lerpf(knee_l.rotation.x, -0.08, l)
		knee_r.rotation.x = lerpf(knee_r.rotation.x, -0.08, l)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(0.12, 0, -0.16), l)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0.12, 0, 0.16), l)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 0.3, l)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 0.3, l)
	else:
		body.position.x = 0.0
		body.position.z = 0.0
		body.rotation.x = 0.0

	# --- at a terminal: both hands forward on the keys, typing, head down at the screen
	if _use > 0.0:
		var u := _use * idle
		var tap := sin(_t * 11.0)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(0.62, 0.12, -0.05), u)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0.62, -0.12, 0.05), u)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 0.85 + maxf(0.0, tap) * 0.12, u)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 0.85 + maxf(0.0, -tap) * 0.12, u)
		head.rotation.x -= 0.2 * u
		torso.rotation.x -= 0.05 * u

	# --- washing hands at a basin: both hands forward and low, meeting in the middle, rubbing round each other
	if _wash > 0.0:
		var w := _wash
		var rub := sin(_t * 9.0)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(0.5 + rub * 0.06, 0.38 + rub * 0.1, -0.08), w)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0.5 - rub * 0.06, -0.38 + rub * 0.1, 0.08), w)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 1.05 + rub * 0.1, w)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 1.05 - rub * 0.1, w)
		head.rotation.x -= 0.32 * w
		torso.rotation.x -= 0.08 * w

	# --- talking gesture (overrides the right arm, nods)
	if _talk > 0.0:
		var g := _talk
		var wave := sin(_t * 3.6)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(0.75 + wave * 0.2, 0.25, 0.25 + sin(_t * 2.3) * 0.1), g)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 1.15 + wave * 0.25, g)
		arm_l.rotation.x = lerpf(arm_l.rotation.x, 0.25 + sin(_t * 1.7) * 0.08, g * 0.6)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 0.6, g * 0.6)
		head.rotation.x += sin(_t * 6.5) * 0.06 * g
		head.rotation.y += sin(_t * 1.3) * 0.15 * g
		torso.rotation.y += sin(_t * 1.1) * 0.06 * g
	if mouth:
		mouth.scale.y = 1.0 + 2.6 * maxf(0.0, sin(_t * 13.0)) * _talk
	_drill_tick(dt)
	if dance != "" or _dw > 0.0:
		ChibiDance.tick(self, dt)  # (the dance floor's moves, over all of the above)
	if _dead > 0.0:
		# --- dead: slumped forward, the head dropped, the arms hanging limp
		var k := _dead
		torso.rotation = torso.rotation.lerp(Vector3(-0.38, 0.05, 0.06), k)
		torso.position.y = lerpf(torso.position.y, 0.0, k)
		head.rotation = head.rotation.lerp(Vector3(HEAD_LIFT - 0.62, 0.15, 0.22), k)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(-0.15, 0.0, -0.04), k)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(-0.1, 0.0, 0.06), k)
		elbow_l.rotation.x = lerpf(elbow_l.rotation.x, 0.12, k)
		elbow_r.rotation.x = lerpf(elbow_r.rotation.x, 0.08, k)
		body.rotation.z = lerpf(body.rotation.z, 0.0, k)

	# --- hair tails sway
	if tail_a:
		tail_a.rotation = _tail_rest + Vector3(sin(_phase * 2.0) * 0.18 * m + sin(_t * 1.7) * 0.05 + 0.25 * m, 0, sin(_phase) * 0.12 * m)
	if tail_b:
		tail_b.rotation = _tail_b_rest + Vector3(sin(_phase * 2.0 + 0.5) * 0.18 * m + sin(_t * 1.7 + 0.4) * 0.05 + 0.25 * m, 0, sin(_phase) * 0.12 * m)

	# --- blink
	if _t > _blink_at + 0.13:
		_blink_at = _t + randf_range(2.0, 4.5)
	if eyes:
		eyes.scale.y = 0.12 if _t > _blink_at or dead else 1.0
	if _rig:  # (the Quaternius skeleton's pose over the hand-made one)
		_rig.drive(self)
	_update_pixel_head()


## The dance's clock (s; 0 none), and set from another game's (IsoNet: only when it's drifted, so it doesn't stutter).
func dance_clock() -> float:
	return _s4.dance_t if _s4 != null and dance_clip != "" else 0.0


func sync_dance(t: float) -> void:
	if _s4 != null and dance_clip != "" and _s4.dance == dance_clip and absf(_s4.dance_t - t) > 0.3:
		_s4.dance_t = t


## Seated, the height of the chibi's underside over its origin (unscaled): a room lifts the chibi by
## seat height - seat_drop() * scale so it sits ON the seat, not in it.
func seat_drop() -> float:
	if _s4 != null:
		return _s4.sit_hip() - SEAT_UNDER
	if _rig:  # (the Quaternius rig: the sitting clip's own hip height)
		return _rig.sit_hip(self) - SEAT_UNDER
	return _sit_y - SEAT_UNDER


# ---------------------------------------------------------------- pixel head
## The look's colours for the head atlas' palette slots.
func head_palette() -> PackedColorArray:
	var hk := str(look.get("head", "human"))
	var skin: Color = SKIN_TONES[clampi(int(look.get("skin", 1)), 0, SKIN_TONES.size() - 1)]
	var hair := _col(look.get("hair"), Color("#3b2a22"))
	var iris := _col(look.get("eyes"), Color("#2a5fd0"))
	var acc := _col(look.get("suit"), Color("#d8dce6"))
	match hk:
		"frog": skin = Color("#5f963e")  # (Ace)
		"apu": skin = APU_GREEN
		"peepo": skin = Color("#4f9a40")
		"wojak", "doomer": skin = skin.lerp(Color("#f4efe8"), 0.6)
		"doge": skin = Color("#d9a35a")
	if hk == "doomer":
		hair = hair.darkened(0.35)
	var p := PackedColorArray()
	p.resize(32)
	var line := Color("#141019")
	p[P_LINE] = line
	p[P_OUTER] = line
	p[P_SKIN_HI] = skin.lightened(0.12)
	p[P_SKIN] = skin
	p[P_SKIN_SH] = Color.from_hsv(fposmod(skin.h - 0.015, 1.0), minf(skin.s * 1.15 + 0.04, 1.0), skin.v * 0.86)
	p[P_SKIN_DEEP] = Color.from_hsv(fposmod(skin.h - 0.03, 1.0), minf(skin.s * 1.3 + 0.1, 1.0), skin.v * 0.6)
	p[P_BLUSH] = skin.lerp(BLUSH, 0.45)
	p[P_EYE_W] = Color("#f2eef4")
	p[P_IRIS_D] = iris.darkened(0.5)
	p[P_IRIS] = iris
	p[P_IRIS_L] = iris.lightened(0.35)
	p[P_SHINE] = Color.WHITE
	p[P_LASH] = Color("#1a1220")
	p[P_MOUTH] = Color("#5a1e28")
	p[P_TONGUE] = Color("#d6606e")
	var lum := hair.get_luminance()
	# (human hair: a brighter anime shine band; the meme heads keep their old ramp)
	p[P_HAIR_HI] = hair.lightened((0.32 if lum < 0.5 else 0.16) if hk == "human" else (0.22 if lum < 0.5 else 0.1))
	p[P_HAIR] = hair
	p[P_HAIR_SH] = hair.darkened(0.2)
	p[P_HAIR_DEEP] = hair.darkened(0.45)
	p[P_ACC] = acc
	p[P_ACC_D] = acc.darkened(0.3)
	p[P_GOLD] = GOLD
	p[P_GOLD_D] = GOLD.darkened(0.3)
	p[P_GREY] = Color("#aaaab4")
	p[P_WHITE] = Color("#f0f0ec")
	p[P_BLACK] = Color("#141416")
	p[P_LIP] = APU_LIP if hk == "apu" else Color("#a8483a")
	p[P_LIP_D] = APU_LIP.darkened(0.32) if hk == "apu" else Color("#6e2a22")
	p[P_CREAM] = Color("#c8cf7e") if hk == "frog" else Color("#f4e6c8")  # (Ace's pale yellow-green throat)
	p[P_CREAM_D] = Color("#a8b062") if hk == "frog" else Color("#d6be96")
	if hk == "frog":  # Ace's green-gold eyes, whatever the look's eye colour
		p[P_IRIS_D] = Color("#3c4a1e")
		p[P_IRIS] = Color("#808c34")
		p[P_IRIS_L] = Color("#aab450")
	p[P_GLOW] = Color("#ff6a1a") if hk == "doomer" else _col(look.get("glow"), Color("#5ad8ff"))
	return p


## Atlas row for a look: body + hair style (+ "o" for the officer's headband), or the meme head's name.
static func head_row(lk: Dictionary) -> int:
	var hk := str(lk.get("head", "human"))
	if hk == "human" and str(lk.get("head_row", "")) in HEAD_ROWS:  # a named character's own head
		return HEAD_ROWS.find(str(lk["head_row"]))
	if hk != "human" and hk in HEAD_ROWS:
		return HEAD_ROWS.find(hk)
	var key := ("m" if str(lk.get("body", "female")) == "male" else "f") \
		+ str(clampi(int(lk.get("hair_style", 0)), 0, HAIR_STYLES.size() - 1)) + ("o" if lk.get("officer", false) else "")
	if bool(lk.get("refine", false)) and key + "r" in HEAD_ROWS:  # the refine trial's face
		key += "r"
	return maxi(HEAD_ROWS.find(key), 0)


func _build_pixel_head() -> void:
	if _ph_quad == null:
		_ph_quad = QuadMesh.new()
		_ph_quad.size = Vector2.ONE
	_ph_row = head_row(look)
	_ph_key = Vector3i(-1, -1, -1)
	var pal := head_palette()
	var quads: Array[MeshInstance3D] = []
	for n in ["pixel_head", "pixel_head_back"]:
		var mi := MeshInstance3D.new()
		mi.name = n
		mi.mesh = _ph_quad
		mi.top_level = true
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = HEAD_SHADER
		mat.set_shader_parameter("atlas", _head_atlas)
		mat.set_shader_parameter("cell_size", _head_cell)
		mat.set_shader_parameter("palette", pal)
		if bool(look.get("mannequin", false)):  # (the refined base: the row under the chin blends into the bare 3D neck)
			mat.set_shader_parameter("neck_row", _head_anchor.y + 1)
		mi.material_override = mat
		body.add_child(mi)
		quads.append(mi)
	_ph_front = quads[0]
	_ph_back = quads[1]
	tri_count += 4
	ChibiCosmetics.head(self)  # the WARDROBE: a cosmetic hairstyle, the overlay (hats, eyewear...), a hat's clip


## Places the pixel head on the neck (snapped to the sprite's pixel grid, facing the camera) and picks
## its cell: the direction from where the pilot faces relative to the camera, blink / talk frames.
func _update_pixel_head() -> void:
	if _ph_front == null or not is_inside_tree():
		return
	var vp := get_viewport()
	var cam := vp.get_camera_3d()
	if cam == null:
		return
	var vh := float((vp as SubViewport).size.y) if vp is SubViewport else vp.get_visible_rect().size.y * UiScale.k
	var ppm := vh / cam.size  # viewport pixels per metre (the preview's big renders zoom in)
	var ct := cam.global_transform
	# facing relative to the camera: 0 = towards it, + = to screen right
	var f := -global_basis.z
	var cr := Vector3(ct.basis.x.x, 0, ct.basis.x.z).normalized()
	var cb := Vector3(ct.basis.z.x, 0, ct.basis.z.z).normalized()
	var a := atan2(f.dot(cr), f.dot(cb))
	var deg := absf(rad_to_deg(a))
	if absf(deg - _ph_dir * 45.0) > 26.0:  # a little hysteresis between directions
		_ph_dir = clampi(roundi(deg / 45.0), 0, 4)
	if absf(a) > 0.08 and absf(absf(a) - PI) > 0.08:
		_ph_flip = a < 0.0
	var fr := 0
	if _ph_dir <= 2:
		if _t > _blink_at or dead:
			fr = 1
		elif _talk > 0.5 and sin(_t * 13.0) > 0.0:
			fr = 2
	var key := Vector3i(_ph_dir, fr, 1 if _ph_flip else 0)
	if key != _ph_key:
		_ph_key = key
		for k in 2:
			var mat: ShaderMaterial = (_ph_front if k == 0 else _ph_back).material_override
			mat.set_shader_parameter("cell", Vector2i((_ph_dir * 4 + (fr if k == 0 else 3)) * _head_cell.x, (_gpt_row if _head_atlas != HEAD_ATLAS else _ph_row) * _head_cell.y))
			mat.set_shader_parameter("flip", _ph_flip)
		ChibiCosmetics.cells(self, _ph_dir, _ph_flip)
	# position: the neck top, snapped to whole sprite pixels, the quad centred on the cell
	var p := ct.affine_inverse() * head.global_position
	var lift := HEAD_LIFT_PX + (-1.0 if _use > 0.5 else 0.0) - (MEME_DROP_PX if _meme_head else 0.0)
	var tx := _head_ppm if ppm < _head_ppm * 1.5 else ppm  # texel grid: one texel = one sprite pixel
	p.x = roundf(p.x * tx) / tx
	if _head_atlas == HEAD_ATLAS:
		p.y = (roundf(p.y * tx) + (float(HEAD_ANCHOR.y) - HEAD_CELL.y * 0.5 + lift) * HEAD_PPM / _head_ppm) / tx
	else:  # (the HD head: its neck point in its own texels)
		if _head_cell == GPT_C70_CELL:
			lift *= GPT_C70_K  # (the lift was counted in the 48 head's pixels)
		elif _head_cell == GPT_C96_CELL:
			lift *= GPT_C96_K
		elif _head_cell == PL_CELL:
			lift *= PL_K
		elif _head_cell == AW_CELL:
			lift *= AW_K
		p.y = roundf(p.y * tx) / tx + (float(_head_anchor.y) - _head_cell.y * 0.5 + lift) / _head_ppm
	var sz := Basis.from_scale(Vector3(_head_cell.x / _head_ppm, _head_cell.y / _head_ppm, 1.0))
	_ph_front.global_transform = ct * Transform3D(sz, p + Vector3(0, 0, 0.4))
	_ph_back.global_transform = ct * Transform3D(sz, p - Vector3(0, 0, 0.4))
	if blindfold:
		if _bf == null:
			_make_blindfold()
		_bf.visible = true
		_bf.global_transform = ct * Transform3D(Basis.from_scale(Vector3(BF_W / HEAD_PPM, BF_H / HEAD_PPM, 1.0)), p + Vector3(0, BF_UP / HEAD_PPM, 0.405))
	elif _bf != null:
		_bf.visible = false
	ChibiCosmetics.place(self, ct, p, tx)



## The blindfold's band: one quad on the head's texel grid, a 1 x BF_H cloth texture (lit edge, a fold,
## the shadowed lower edge), unshaded, just in front of the head quad (the sprite's outline rings it).
func _make_blindfold() -> void:
	var img := Image.create(1, BF_H, false, Image.FORMAT_RGBA8)
	var cols := [Color("#f2eee4"), Color("#e6e1d5"), Color("#e6e1d5"), Color("#d6d0c2"), Color("#c4bcab"), Color("#a59c8a")]
	for y in BF_H:
		img.set_pixel(0, y, cols[mini(y, cols.size() - 1)])
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.render_priority = 2
	_bf = MeshInstance3D.new()
	_bf.name = "blindfold"
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_bf.mesh = q
	_bf.material_override = mat
	_bf.top_level = true
	_bf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(_bf)
	tri_count += 2


# ---------------------------------------------------------------- drill (the funeral's honour guard)

const RIFLE_GRIP := 0.0  # the right hand on the pistol grip (rifle space, along its length)
const RIFLE_FORE := 0.115  # the left hand on the handguard
const RIFLE_MUZZLE := 0.29
const RIFLE_K := 1.35  # (drawn bigger than life, like everything a chibi holds: it has to read at sprite size)


## A chunky chibi service rifle, carried from now on (drill poses put both hands on it).
func with_rifle() -> void:
	if rifle != null or torso == null:
		return
	rifle = Node3D.new()
	rifle.name = "rifle"
	torso.add_child(rifle)
	var rm := Node3D.new()
	rm.scale = Vector3.ONE * RIFLE_K
	rifle.add_child(rm)
	var wood := Color("#6b4428")
	var dark := Color("#26272c")
	var m := MB.new()
	m.box(Vector3(-0.013, -0.135, -0.03), Vector3(0.013, -0.075, 0.012), wood)  # the butt
	m.box(Vector3(-0.011, -0.075, -0.02), Vector3(0.011, -0.015, 0.01), wood)  # the wrist of the stock
	m.box(Vector3(-0.012, -0.018, -0.022), Vector3(0.012, 0.07, 0.012), dark)  # the receiver
	m.box(Vector3(-0.009, 0.0, -0.06), Vector3(0.009, 0.045, -0.022), dark)  # the magazine
	m.box(Vector3(-0.011, 0.07, -0.016), Vector3(0.011, 0.16, 0.01), wood)  # the handguard
	m.box(Vector3(-0.005, 0.16, -0.008), Vector3(0.005, RIFLE_MUZZLE, 0.002), dark)  # the barrel
	m.box(Vector3(-0.004, 0.26, -0.024), Vector3(0.004, 0.275, -0.008), dark)  # the front sight
	m.box(Vector3(-0.004, -0.11, 0.012), Vector3(0.004, 0.14, 0.018), Color("#e8e6e0"))  # the white sling along the back
	m.commit(rm, self, "rifle_mesh")


## The rifle's muzzle in the chibi's world (its viewport): flashes and smoke start here.
func muzzle_global() -> Vector3:
	if rifle == null:
		return global_position
	return rifle.global_transform * Vector3(0, RIFLE_MUZZLE * RIFLE_K, 0)


## The drill pose: where the rifle is (grip, torso space) and which way it points.
func _drill_target(p: String) -> Array:
	var sx: float = float(_B.get("sh_x", 0.12))
	var sy: float = float(_B.get("sh_y", 0.24))
	match p:
		"present":  # upright before the face, held out
			return [Vector3(0.0, sy - 0.14, -0.16), Vector3(0.0, 1.0, -0.04).normalized()]
		"aim":  # butt in the right shoulder, raised high, forward
			var d := Vector3(-0.08, 0.85, -0.52).normalized()
			return [Vector3(sx * 0.55, sy + 0.0, -0.06) + d * 0.1 * RIFLE_K, d]
		"ready":  # (the firing squad: scripts/firing_squad.gd) brought down to the hip, the muzzle forward and low
			var d := Vector3(-0.05, 0.3, -1.0).normalized()
			return [Vector3(sx * 0.45, sy - 0.14, -0.12), d]
		"level":  # butt in the shoulder, levelled straight ahead
			var d := Vector3(-0.04, 0.05, -1.0).normalized()
			return [Vector3(sx * 0.55, sy + 0.02, -0.06) + d * 0.1 * RIFLE_K, d]
	# port arms: across the chest, the muzzle up by the left shoulder
	return [Vector3(sx * 0.35, sy - 0.17, -0.12), Vector3(-0.55, 1.0, -0.12).normalized()]


func _drill_tick(dt: float) -> void:
	drill_kick = maxf(drill_kick - dt * 5.0, 0.0)
	_sal = move_toward(_sal, 1.0 if drill == "salute" else 0.0, dt * 5.0)
	if _sal > 0.0:
		# The salute: right hand to the brow, the elbow out; the left at the side.
		var sx: float = float(_B.get("sh_x", 0.12))
		var sy: float = float(_B.get("sh_y", 0.24))
		var brow := Vector3(sx * 0.35, sy + 0.24, -0.1)
		var rest := arm_r.transform.basis
		_drill_arm(arm_r, elbow_r, 1.0, brow, Vector3(sx + 0.4, sy + 0.12, 0.05))
		arm_r.transform.basis = rest.slerp(arm_r.transform.basis.orthonormalized(), _sal)
		head.rotation.x += 0.05 * _sal
	if rifle == null or drill in ["", "salute"]:
		if rifle != null:
			rifle.visible = drill != "salute" and drill != ""
		return
	rifle.visible = true
	var tg := _drill_target(drill)
	var k := minf(dt * 7.0, 1.0)
	_rif_p = _rif_p.lerp(tg[0], k) if _rif_p != Vector3.ZERO else tg[0]
	_rif_d = _rif_d.lerp(tg[1], k).normalized()
	var d := _rif_d
	var p := _rif_p
	if drill_kick > 0.0:
		d = d.rotated(Vector3.RIGHT, drill_kick * 0.25).normalized()  # (the muzzle climbs)
		p -= _rif_d * drill_kick * 0.035  # (and the whole rifle comes back into the shoulder)
	var mag := (Vector3(0, 0, -1) - d * d.dot(Vector3(0, 0, -1)))
	mag = mag.normalized() if mag.length() > 0.05 else Vector3(0, -1, 0)
	var zb := -mag
	var xb := d.cross(zb).normalized()
	rifle.transform = Transform3D(Basis(xb, d, zb), p)
	# Both hands on it: the right on the grip, the left on the handguard.
	var sx2: float = float(_B.get("sh_x", 0.12))
	var sy2: float = float(_B.get("sh_y", 0.24))
	_drill_arm(arm_r, elbow_r, 1.0, p + d * RIFLE_GRIP * RIFLE_K + mag * 0.01, Vector3(sx2 + 0.2, sy2 - 0.25, 0.1))
	_drill_arm(arm_l, elbow_l, -1.0, p + d * RIFLE_FORE * RIFLE_K + mag * 0.005, Vector3(-sx2 - 0.2, sy2 - 0.25, 0.05))


## Two-bone IK for one arm (torso space): the hand (the glove's middle, the forearm's end) on `target`,
## the elbow toward `pole`.
func _drill_arm(arm: Node3D, elb: Node3D, _side: float, target: Vector3, pole: Vector3) -> void:
	var a: float = float(_B.get("upper", 0.14))
	var b: float = float(_B.get("fore", 0.125)) + 0.035
	var s := arm.position
	var to := target - s
	var dist := clampf(to.length(), absf(a - b) + 0.001, (a + b) * 0.999)
	var dir := to.normalized()
	var ca := clampf((a * a + dist * dist - b * b) / (2.0 * a * dist), -1.0, 1.0)
	var n := (pole - s) - dir * dir.dot(pole - s)
	n = n.normalized() if n.length() > 0.001 else Vector3(0, -1, 0)
	var e := s + dir * a * ca + n * a * sqrt(1.0 - ca * ca)
	var u := (e - s).normalized()
	var hand := s + dir * dist
	var f := (hand - e).normalized()
	var w := f - u * u.dot(f)
	w = w.normalized() if w.length() > 0.001 else Vector3(0, 0, -1)
	var yb := -u
	var zb := -w
	var xb := yb.cross(zb).normalized()
	arm.transform.basis = Basis(xb, yb, zb)
	elb.rotation = Vector3(acos(clampf(u.dot(f), -1.0, 1.0)), 0, 0)



## A senior officer's dress uniform on the chest (look "dress": FIREFLIES' funeral, Col. Kuze): rows of
## medal ribbons and a few hanging medals on the left breast, a gold aiguillette looped from the right
## shoulder to the chest, a row of gold buttons. (The cap is the head's: head_row kuze_cap.)
## full = false: service dress (look "service": Kuze briefing in the briefing room): the ribbons and
## buttons only, no hanging medals, no aiguillette (and no white gloves: "dress" only).
func _dress(m: MB, tor: Array, full := true) -> void:
	var cols := [Color("#b8262c"), Color("#2c5aa8"), Color("#e8c23a"), Color("#2e7a3a"), Color("#e8e6e0"), Color("#7a2a8a")]
	var k := 0
	for row in 3:  # ribbon bars: three rows of three, over the left breast (the wearer's left: -x)
		var y := 0.205 - row * 0.016
		var z := _front_z(tor, y) - 0.006
		for c in 3:
			var x := -0.075 + c * 0.021 + row * 0.004
			m.face(Vector3(x - 0.01, y - 0.006, z), Vector3(x + 0.01, y - 0.006, z), Vector3(x + 0.01, y + 0.006, z),
				Vector3(x - 0.01, y + 0.006, z), cols[k % cols.size()], Vector3(0, 0.3, -1))
			k += 1
	for c in (3 if full else 0):  # hanging medals under the ribbons
		var x := -0.07 + c * 0.022
		var y := 0.15
		var z := _front_z(tor, y) - 0.007
		m.face(Vector3(x - 0.003, y + 0.012, z), Vector3(x + 0.003, y + 0.012, z), Vector3(x + 0.003, y, z), Vector3(x - 0.003, y, z),
			cols[(c + 2) % cols.size()], Vector3(0, 0.3, -1))
		m.dq(Transform3D(Basis.IDENTITY, Vector3(x, y - 0.006, z - 0.001)), 0, 0, 0.014, 0.014, GOLD, 0.0, PI * 0.25)
	# the aiguillette: gold cords from the right shoulder down across the chest to a button
	for loop in (2 if full else 0):
		var pts := [Vector3(0.1, 0.245, 0.0), Vector3(0.08, 0.2 - loop * 0.015, 0.0), Vector3(0.04, 0.17 - loop * 0.012, 0.0), Vector3(0.012, 0.19, 0.0)]
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var za := _front_z(tor, a.y) - 0.009
			var zb := _front_z(tor, b.y) - 0.009
			m.face(Vector3(a.x, a.y - 0.004, za), Vector3(a.x, a.y + 0.004, za), Vector3(b.x, b.y + 0.004, zb), Vector3(b.x, b.y - 0.004, zb),
				GOLD, Vector3(0, 0.3, -1))
	for i in 4:  # the tunic's buttons
		var y := 0.215 - i * 0.04
		m.dq(Transform3D(Basis.IDENTITY, Vector3(0.0, y, _front_z(tor, y) - 0.008)), 0, 0, 0.012, 0.012, GOLD, 0.0, PI * 0.25)
