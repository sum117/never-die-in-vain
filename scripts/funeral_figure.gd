class_name FuneralFigure
extends Node3D
## A PERSON AT THE FUNERAL (the Developer 2026-11-06: "the funeral scene ported over to our new lobby style i.e. fully 3d
## characters"): a set 4 pilot model (Set4Pilot, as the lobby's) at the lobby's scale, standing, with the funeral's own
## clips (tools/blender/drill_anims.py, Set4Pilot's "drill/<name>"): attention, the salute, and for the honour guard the
## rifle (the Quaternius pack's, tools/blender/funeral_rifle.py) on the right hand: port, present, aim, the kick of a
## shot. Origin at the feet, facing -Z.

const RIFLE := "res://assets/iso/props/hand/drill_rifle.glb"
const RIFLE_FIT := "res://assets/iso/props/hand/drill_rifle_fit.json"
const RIFLE_META := "res://assets/iso/props/hand/drill_rifle.json"
const RIFLE_K := Vector3(1.45, 1.45, 1.1)  # (chunkier than life, as the props are: a thin rifle was lost at the iso camera)
const HATS := "res://assets/wardrobe/hats/hat_%s.glb"
const POSES := {"attention": "drill/Attention", "salute": "drill/Salute", "port": "drill/Drill_Port",
	"present": "drill/Drill_Present", "aim": "drill/Drill_Aim", "fire": "drill/Drill_Fire"}
const BLEND := 0.35  # s between the drill's positions

static var _fit := {}
static var _meta := {}

var s4: Set4Pilot
var pose := ""
var rifle: Node3D
var muzzle: Marker3D
var _clips := {}
var _hold_after := ""


func _init(model_path: String) -> void:
	s4 = Set4Pilot.new()
	add_child(s4)
	s4.build(model_path)
	scale = Vector3.ONE * Set4Pilot.LOBBY_SCALE


func tint(look: Dictionary) -> void:
	if look.has("skin"):
		s4.set_skin(Chibi.SKIN_TONES[clampi(int(look["skin"]), 0, Chibi.SKIN_TONES.size() - 1)])
	if look.has("eyes"):
		s4.set_eyes(Chibi._col(look["eyes"], Color("#c9862a")))
	if look.has("suit"):
		s4.set_suit(Chibi._col(look["suit"], Color("#c8322e")))
	if look.has("hair"):
		s4.set_hair_tint(Chibi._col(look["hair"], Color("#3b2a22")))


func _clip(p: String) -> String:
	if not _clips.has(p):
		_clips[p] = s4.pack_clip(String(POSES[p]), p != "fire")
	return String(_clips[p])


## Into a position of the drill (POSES), or "talk" / "idle".
func set_pose(p: String, blend := BLEND) -> void:
	if p == pose:
		return
	pose = p
	_hold_after = ""
	s4.ap.speed_scale = 1.0
	match p:
		"talk":
			s4.ap.play("idle_talking", blend)
		"idle":
			s4.ap.play("idle", blend)
		_:
			var c := _clip(p)
			if c != "":
				s4.ap.play(c, blend)
				if p in ["attention", "salute"]:
					s4.ap.seek(randf() * s4.ap.current_animation_length)  # (a crowd breathing out of step)


## The kick of one shot, from the aim and back to it.
func fire() -> void:
	var c := _clip("fire")
	if c != "":
		s4.ap.stop()
		s4.ap.play(c, 0.0)
		pose = "fire"
		_hold_after = "aim"


func _process(_dt: float) -> void:
	if _hold_after != "" and not s4.ap.is_playing():
		var p := _hold_after
		_hold_after = ""
		set_pose(p, 0.05)


## The rifle on the right hand, where the clips' hands hold it.
func give_rifle() -> void:
	if _fit.is_empty():
		_fit = JSON.parse_string(FileAccess.get_file_as_string(RIFLE_FIT))
		_meta = JSON.parse_string(FileAccess.get_file_as_string(RIFLE_META))
	var att := BoneAttachment3D.new()
	att.bone_name = "hand_r"
	s4._sk.add_child(att)
	rifle = (load(RIFLE) as PackedScene).instantiate() as Node3D
	# in the bone's own frame (units: the pack's metres, this body's by the Head bone)
	var hb := s4._sk.find_bone("Head")
	var k: float = s4._sk.get_bone_global_rest(hb).origin.length() / _rest_head_len()
	var b: Array = _fit["basis"]
	var o: Array = _fit["origin"]
	var basis := Basis(Vector3(b[0][0], b[1][0], b[2][0]), Vector3(b[0][1], b[1][1], b[2][1]), Vector3(b[0][2], b[1][2], b[2][2]))
	rifle.transform = Transform3D(basis.scaled(Vector3.ONE * k) * Basis.from_scale(RIFLE_K), Vector3(o[0], o[1], o[2]) * k)
	att.add_child(rifle)
	muzzle = Marker3D.new()
	var m: Array = _meta["muzzle"]
	muzzle.position = Vector3(m[0], m[1], m[2])
	rifle.add_child(muzzle)
	var g := s4.own_grip("can")  # (the fingers round the grip)
	if g != "":
		s4.ap_grip.play(g)


static var _pack_head := 0.0


## The pack skeleton's Head bone from its root at rest, for the rifle's size against a body.
static func _rest_head_len() -> float:
	if _pack_head <= 0.0:
		var src: Array = Set4Pilot._source(Set4Pilot.DRILL_LIB)
		var sk: Skeleton3D = src[1]
		_pack_head = sk.get_bone_global_rest(sk.find_bone("Head")).origin.length()
	return _pack_head


## A hat on the Head bone (Set4Hat's fits, assets/wardrobe/hats): the General's peaked cap;
## the model under it is the body's hat hair (<prefix>cap.glb).
func wear_hat(id: String) -> void:
	Set4Hat.wear_model(s4, HATS % id)
