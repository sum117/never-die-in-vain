extends SceneTree
## OUTFITS FROM MODS (scripts/set4_outfit.gd): on every casual model, the covered parts of the body left out and the outfit on its bones,
## the head, the hair and the materials as they were; a hardsuit in the place of the game's on every model of it, in the base, a mission and
## the comms; none on a uniform, the named cast, the dog, the frog or the other body; jackets, the WARDROBE's list, and every field of an
## item left out or given each wrong kind of value. The clothes are the game's own uniforms, put in as a mod's would be.
##   godot --headless --audio-driver Dummy --path . -s tools/pilot_outfit_test.gd
## Prints PILOT OUTFIT lines and PASS or FAIL last; exit 1 on a failure.

class Errors extends Logger:
	var got := {}
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _e: bool, type: int, _b: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			got["%s:%d %s: %s" % [file.get_file(), line, function, rationale if rationale != "" else code]] = true

const DIR := "res://assets/pilots/set4/"
const HAT := "res://assets/wardrobe/hats/hat_boonie.glb"
const JACKET := "res://assets/wardrobe/jackets/jacket_varsity_f.glb"
const MODELS := {"female": DIR + "fu_cap.glb", "male": DIR + "mu_cap.glb"}
const UNDER := {"female": DIR + "fu_bob.glb", "male": DIR + "mu_crewcut.glb"}
const GOOD := {"id": "good", "name": "Z", "slot": "outfit", "tier": "starter", "price": 5.0, "desc": "", "models": MODELS, "covers": ["torso", "arms"], "jackets": true}
const PICTURE := DIR + "masks/apose_web_rigged_iris.png"
const WRONG := [null, true, 0.0, 1.5, "", "x", "torso", "res://no_such.glb", HAT, [], ["x"], ["torso", 5.0], [null], {}, {"x": 1.0}, {"female": null}, {"female": 5.0},
	{"female": "res://no_such.glb"}, {"female": "res://data/wardrobe.json"}, {"female": PICTURE}, {"female": HAT}, {"her": MODELS.female}]
var S4: GDScript
var Cos: GDScript
var O: GDScript
var Tones: Array
var errors := Errors.new()
var bad := 0
var n := 0
var _p: Node3D


func _initialize() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	n += 1
	if not good:
		bad += 1
		print("PILOT OUTFIT FAIL: ", what)


func _run() -> void:
	S4 = load("res://scripts/set4_pilot.gd")
	Cos = load("res://scripts/cosmetics.gd")
	O = S4.OUTFIT
	Tones = load("res://scripts/chibi.gd").SKIN_TONES
	OS.add_logger(errors)
	_ok(Cos.by_slot("outfit").is_empty(), "the game has an outfit of its own")
	_ok(_wardrobe({"body": "female"})._slot_btns.keys() == ["jacket", "head", "eyes", "acc"], "the WARDROBE's slots without a mod: %s" % [_w._slot_btns.keys()])
	_entries()

	_add(GOOD.merged({"id": "t_all"}, true), ["covers", "jackets"])
	_add(GOOD.merged({"id": "t_top"}, true))
	_add(GOOD.merged({"id": "t_trousers", "covers": ["hips", "legs"]}, true))
	_add(GOOD.merged({"id": "t_hers", "models": {"female": MODELS.female}}, true), ["jackets"])
	_ok(S4.FIT.made_for(Cos.item("t_hers")) == "For women. " and S4.FIT.made_for(Cos.item("t_all")) == "", "the COMMISSARY's label")
	for body: String in MODELS:
		for h: String in S4.hairs(body == "male") + ["cap"]:
			for id in ["t_all", "t_top"] + (["t_trousers"] if h == "cap" else []):
				_worn(body, h, id)
	_others()
	_jackets()
	_holds()
	_bones()
	_gloves()
	_skins()
	_slots()
	_suits()
	_terminal()
	for e in errors.got:
		_ok(false, "error " + e)
	_clear()
	print("PILOT OUTFIT %d checks, %d failed: %s" % [n, bad, "FAIL" if bad else "PASS"])
	quit(1 if bad else 0)


## On a casual model: what it covers is gone, the rest of the body and the hair are as they were.
func _worn(body: String, h: String, id: String) -> void:
	var path: String = DIR + S4.PREFIX[body].casual + h + ".glb"
	var was := _body(_on({"body": body}, path))
	_on({"body": body, "set4_skin": 2, "cos": {"outfit": id}}, path)
	var item: Dictionary = Cos.item(id)
	var now := _body(_p)
	var mine := _outfit()
	_ok(mine.size() == 2 and mine.all(func(m): return m.skin != null and m.get_node(m.skeleton) == _p._sk), "%s on %s: %s" % [id, path, mine])
	for at: Array in was:
		var part: String = O._worn_part(O._part(_p._sk, _p._sk.find_bone(at[0])), at[1])
		var left := int(now.get(at, 0))
		_ok(left == 0 if part in item.covers else left == was[at], "%s on %s: %d of %d triangles on %s (%s)" % [id, path, left, was[at], at, part])
	_ok(now.has(["Head", 3]) and now[["Head", 3]] == was[["Head", 3]], "%s on %s: the head" % [id, path])
	for m: MeshInstance3D in _p.model.find_children("*", "MeshInstance3D", true, false):
		if m.skin != null and not m.name.begins_with("hair") and not m.name.begins_with("outfit_"):
			for s in m.mesh.get_surface_count():
				var mat := m.get_active_material(s) as ShaderMaterial
				_ok(mat != null and mat.shader == S4.SKIN_SHADER and mat.get_shader_parameter("skin") == Tones[2], "%s on %s: the skin of %s" % [id, path, m.name])


## Who doesn't wear one.
func _others() -> void:
	var on := {"body": "female", "set4_hair": "bob", "cos": {"outfit": "t_all"}}
	_ok(S4.path_for(on, "casual") == DIR + "master_bob.glb" and S4.path_for(on, "hardsuit") == DIR + "hsd_bob.glb", "the model under an outfit")
	_ok(load("res://scripts/net_guard.gd").clean_look(on) == on, "over the network")
	for f in ["hsd_bob.glb", "msf_bob.glb", "fu_bob.glb", "flightf_bob.glb", S4.KURENAI, S4.KUZE, S4.YASHIRO] + S4.PETS.values():
		_on(on, DIR + f)
		_ok(_outfit().is_empty(), "an outfit on " + f)
	for pet: String in S4.PETS:
		_on(on.merged({"head": pet}, true), DIR + S4.PETS[pet])
		_ok(_outfit().is_empty(), "an outfit on the " + pet)
	for t in [["male", {"outfit": "t_hers"}], ["female", {"outfit": "gone"}], ["female", {"outfit": ["t_all"]}], ["female", {"outfit": "jacket_varsity"}], ["female", {"jacket": "t_all"}]]:
		_on({"body": t[0], "cos": t[1]}, DIR + ("master_bob.glb" if t[0] == "female" else "m_crewcut.glb"))
		_ok(_outfit().is_empty(), "%s wears an outfit by %s" % t)


func _jackets() -> void:
	for t in [["t_top", true], ["t_all", false]]:
		_on({"body": "female", "cos": {"outfit": t[0], "jacket": "jacket_varsity"}}, DIR + "master_bob.glb")
		_ok((_p._sk.get_node_or_null("jacket_mesh") != null) == t[1] and _outfit().size() == 2, "a jacket over %s: %s" % [t[0], not t[1]])
		_on({"body": "female", "cos": {"outfit": t[0], "jacket": "jacket_varsity"}}, S4.path_for({"body": "female", "cos": {"jacket": "jacket_varsity"}}, "hardsuit"))
		_ok(_p._sk.get_node_or_null("jacket_mesh") != null, "no jacket in the hardsuit with %s picked" % t[0])


## What a hand holds sits by the model's own hand, whoever holds something first.
func _holds() -> void:
	var Hold = load("res://scripts/set4_hold.gd")
	var frames := []
	for t in [[{}, ""], [{"outfit": "t_all"}, ""], [{}, "skin_body"], [{}, "outfit_body"]]:  # (the last two: a player's own character with such a mesh)
		_on({"body": "female", "cos": t[0]}, DIR + "master_bob.glb")
		if t[1] != "":
			var own: MeshInstance3D = _p.model.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.skin != null and not m.name.begins_with("hair"))[0]
			own.name = t[1]
			_p.set_skin(Tones[3])
			var mat := own.get_active_material(0) as ShaderMaterial
			_ok(mat != null and mat.get_shader_parameter("skin") == Tones[3], "the skin tone on a pilot's own mesh \"%s\"" % t[1])
		var h = Hold.new()
		h._p = _p
		Hold._frames.clear()
		h._hand_frame()
		frames.append(h._hf)
		h.free()
	Hold._frames.clear()
	_ok(frames.all(func(f): return f == frames[0]), "the hand without an outfit, with one, and of a mesh called skin and outfit: %s" % [frames])


## Bones of other names, and a model that can't be worn.
func _bones() -> void:
	_on({"body": "female"}, DIR + "master_bob.glb")
	var sk: Skeleton3D = _p._sk
	for t in [["calf_knee_l", "calf_l", "legs"], ["spine_03_helper", "spine_03", "torso"], ["jaw", "Head", "head"], ["other", "root", ""]]:
		var b := sk.add_bone(t[0])
		sk.set_bone_parent(b, sk.find_bone(t[1]))
		_ok(O._part(sk, b) == t[2], "%s on %s is part of \"%s\"" % [t[0], t[1], O._part(sk, b)])
	for t in [["feet", 0, "feet"], ["legs", 0, "feet"], ["legs", 1, "legs"], ["hips", 1, "hips"], ["torso", 1, "hips"], ["hips", 2, "torso"], ["legs", 2, "torso"],
			["torso", 3, "torso"], ["arms", 1, "arms"], ["hands", 1, "hands"], ["neck", 2, "neck"], ["neck", 3, "neck"], ["head", 2, "neck"], ["head", 3, "head"], ["", 1, ""]]:
		_ok(O._worn_part(t[0], t[1]) == t[2], "%s at level %d is \"%s\"" % [t[0], t[1], O._worn_part(t[0], t[1])])
	# an outfit with a joint of its own between two of the pilots', and then with other bones than theirs
	var src: Node = (load(MODELS.female) as PackedScene).instantiate()
	var own: Skeleton3D = src.find_children("*", "Skeleton3D", true, false)[0]
	var m: MeshInstance3D = src.find_children("Mesh_0", "MeshInstance3D", true, false)[0]
	_ok(O.misfit(src, "female") == "" and O.misfit(src, "male") == "", "the uniform: " + O.misfit(src, "female"))
	var calf := own.find_bone("calf_l")
	var knee := own.add_bone("knee_helper")
	own.set_bone_parent(knee, calf)
	own.set_bone_rest(knee, Transform3D(Basis(Vector3.UP, 0.7), Vector3(0.02, 0.1, 0.0)))
	m.skin = m.skin.duplicate()
	var i: int = range(m.skin.get_bind_count()).filter(func(k): return m.skin.get_bind_name(k) == "calf_l")[0]
	var was: Transform3D = m.skin.get_bind_pose(i)
	m.skin.set_bind_name(i, "knee_helper")
	m.skin.set_bind_pose(i, own.get_bone_global_rest(knee).affine_inverse())
	_ok(O.misfit(src, "female") == "", "a helper joint: " + O.misfit(src, "female"))
	var skin: Skin = O._skin(m.skin, own, sk)
	_ok(skin.get_bind_name(i) == "calf_l" and skin.get_bind_pose(i).is_equal_approx(was), "a helper joint's mesh goes with %s, %s from %s" % [skin.get_bind_name(i), skin.get_bind_pose(i), was])
	own.set_bone_parent(knee, own.find_bone("root"))
	_ok(O.misfit(src, "female").contains("\"knee_helper\""), "a bone that's only on the root: " + O.misfit(src, "female"))
	own.set_bone_parent(knee, calf)
	for part in ["skin", "mesh"]:
		var had = m.get(part)
		m.set(part, null)
		_ok(O.misfit(src, "female").contains("\"Mesh_0\""), "a mesh without its %s: %s" % [part, O.misfit(src, "female")])
		m.set(part, had)
	src.free()


## A glove's fingers stay on the hand: with the pilot at rest, all of a base body is where it was made, on every model.
func _gloves() -> void:
	for t in [["female", "apose_web_rigged.glb"], ["male", "male_casual_rigged.glb"], ["female", "female_uniform_rigged.glb"], ["male", "male_uniform_rigged.glb"],
			["female", "hardsuit_hd_rigged.glb"], ["male", "male_hardsuit_rigged.glb"]]:
		var src: Node = (load(DIR + t[1]) as PackedScene).instantiate()
		var own: Skeleton3D = src.find_children("*", "Skeleton3D", true, false)[0]
		var m: MeshInstance3D = src.find_children("*", "MeshInstance3D", true, false).filter(func(x): return x.skin != null)[0]
		for h: String in S4.hairs(t[0] == "male") + (S4.SPECIAL_M if t[0] == "male" else []) + ["cap"]:
			for kind in ["hardsuit", "mediumsuit"] if t[1].contains("hardsuit") else ["casual"]:
				_on({"body": t[0]}, DIR + S4.PREFIX[t[0]][kind] + h + ".glb")
				var off := _off(m.skin, own, _p._sk)
				_ok(off.is_empty(), "%s on %s, %s: away from where they were made %s" % [t[1], kind, h, off])
				_ok(h == "cap" or t[1].contains("uniform") or kind == "hardsuit" and t[0] == "female" or O._skin(m.skin, own, _p._sk) == m.skin, "%s on %s, %s: a skin on the same bones is made anew" % [t[1], kind, h])
		# (an outfit made with the arms another way: the fingers still go by the hand)
		var arm := own.find_bone("upperarm_l")
		own.set_bone_rest(arm, own.get_bone_rest(arm) * Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3.ZERO))
		var was: Skin = O._skin(m.skin, own, _p._sk)
		own.set_bone_rest(arm, own.get_bone_rest(arm) * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3.ZERO))
		var now: Skin = O._skin(m.skin, own, _p._sk)
		_ok(range(now.get_bind_count()).all(func(i): return now.get_bind_pose(i).origin.distance_to(was.get_bind_pose(i).origin) < 0.001), "the %s's fingers go by the arm" % t[0])
		# (one whose hand has another name, which then goes with the arm)
		own.set_bone_name(own.find_bone("hand_l"), "wrist")
		m.skin = m.skin.duplicate()
		m.skin.set_bind_name(range(m.skin.get_bind_count()).filter(func(i): return m.skin.get_bind_name(i) == "hand_l")[0], "wrist")
		_ok(_off(m.skin, own, _p._sk).is_empty(), "%s with a wrist for a hand: away from where they were made %s" % [t[1], _off(m.skin, own, _p._sk)])
		src.free()


## The bones of a skin that put what hangs on them elsewhere (by 1 mm) on a pilot at rest than on the model it was made on.
func _off(skin: Skin, own: Skeleton3D, sk: Skeleton3D) -> Array:
	var on: Skin = O._skin(skin, own, sk)
	return range(skin.get_bind_count()).filter(func(i):
		var bone := own.find_bone(skin.get_bind_name(i))
		var made := own.get_bone_global_rest(bone) * skin.get_bind_pose(i)
		var worn := sk.get_bone_global_rest(sk.find_bone(on.get_bind_name(i))) * on.get_bind_pose(i)
		return [Vector3.ZERO, Vector3(0.1, 0.1, 0.0)].any(func(d): return (made * (own.get_bone_global_rest(bone).origin + d)).distance_to(worn * (own.get_bone_global_rest(bone).origin + d)) > 0.001)
	).map(func(i): return skin.get_bind_name(i))


## Only a mesh called "skin.." takes the skin tone; the others keep the materials they came with.
func _skins() -> void:
	_scene = _skin_scene("res://t_skin.scn")
	Cos._items["t_skin"] = Cos.item("t_all").merged({"id": "t_skin", "models": {"female": "res://t_skin.scn"}}, true)
	_on({"body": "female", "set4_skin": 3, "cos": {"outfit": "t_skin"}}, DIR + "master_bob.glb")
	var on := _outfit()
	_ok(on.size() == 2 and on.filter(func(m): return m.name.begins_with("skin_")).size() == 1, "the meshes %s" % [on])
	for m: MeshInstance3D in on:
		var mat := m.get_active_material(0) as ShaderMaterial
		_ok(mat != null and mat.shader == S4.SKIN_SHADER and mat.get_shader_parameter("skin") == Tones[3] if m.name.begins_with("skin_") else mat == null, "the skin tone on %s" % m.name)
	var hand := MeshInstance3D.new()
	hand.name = "skin_plain"
	hand.set_meta("worn", true)
	hand.mesh = BoxMesh.new()
	hand.mesh.material = StandardMaterial3D.new()
	hand.mesh.material.albedo_color = S4.SHEET_SKIN
	_p._sk.add_child(hand)
	_p.set_skin(Tones[3], hand)
	var toned := hand.get_active_material(0) as ShaderMaterial
	_ok(toned != null and toned.get_shader_parameter("skin") == Tones[3] and absf(toned.get_shader_parameter("albedo_tex").get_image().get_pixel(0, 0).g - S4.SHEET_SKIN.g) < 0.01, "skin in one plain colour")
	hand.free()
	_p.set_skin(Tones[0])
	_ok(_outfit().filter(func(m): return m.get_active_material(0) is ShaderMaterial).size() == 1, "the clothes take a skin tone set later")


## The uniform with its body named as skin.
var _scene: PackedScene  # (kept, or its path is gone)
func _skin_scene(path: String) -> PackedScene:
	var src: Node = (load(MODELS.female) as PackedScene).instantiate()
	src.find_children("Mesh_0", "MeshInstance3D", true, false)[0].name = "Skin_body"
	for m in src.find_children("*", "", true, false):
		m.owner = src
	var ps := PackedScene.new()
	ps.pack(src)
	src.free()
	ps.take_over_path(path)
	return ps


## The garments on their own slots: each covers its part, under an outfit only where it leaves room; legwear on bare legs alone.
func _slots() -> void:
	for slot: String in ["top", "bottom", "legwear", "shoes"]:
		_add(GOOD.merged({"id": "t_" + slot + "s", "slot": slot}, true), ["covers", "jackets"])
	_add(GOOD.merged({"id": "t_skirt", "slot": "bottom", "models": {"female": "res://t_skin.scn"}}, true), ["covers", "jackets"])
	var casual := _body(_on({"body": "female"}, DIR + "master_bob.glb"))
	for t in [  # what is picked, what of the casual body is gone, how many items show, a jacket over them
		[{"top": "t_tops"}, ["neck", "torso", "arms"], 1, false],
		[{"bottom": "t_bottoms"}, ["hips", "legs"], 1, true],
		[{"shoes": "t_shoess"}, ["feet"], 1, true],
		[{"legwear": "t_legwears"}, [], 0, true],
		[{"legwear": "t_legwears", "bottom": "t_bottoms"}, ["hips", "legs"], 1, true],
		[{"legwear": "t_legwears", "bottom": "t_skirt"}, ["hips", "legs"], 2, true],
		[{"legwear": "t_legwears", "bottom": "t_skirt", "shoes": "t_shoess"}, ["hips", "legs", "feet"], 3, true],
		[{"top": "t_tops", "bottom": "t_bottoms", "shoes": "t_shoess"}, ["neck", "torso", "arms", "hips", "legs", "feet"], 3, false],
		[{"outfit": "t_all", "top": "t_tops", "bottom": "t_skirt", "shoes": "t_shoess", "legwear": "t_legwears"}, ["neck", "torso", "arms", "hips", "legs", "feet"], 1, false],
		[{"outfit": "t_top", "top": "t_tops", "bottom": "t_skirt", "shoes": "t_shoess", "legwear": "t_legwears"}, ["torso", "arms", "hips", "legs", "feet"], 4, true]]:
		_on({"body": "female", "cos": t[0].merged({"jacket": "jacket_varsity"})}, DIR + "master_bob.glb")
		_ok((_p._sk.get_node_or_null("jacket_mesh") != null) == t[3], "%s: a jacket: %s" % [t[0], not t[3]])
		_on({"body": "female", "set4_skin": 2, "cos": t[0]}, DIR + "master_bob.glb")
		_ok(_outfit().size() == 2 * t[2], "%s: %d meshes" % [t[0], _outfit().size()])
		var now := _body(_p)
		for at: Array in casual:
			var part: String = O._worn_part(O._part(_p._sk, _p._sk.find_bone(at[0])), at[1])
			_ok(now.get(at, 0) == (0 if part in t[1] else casual[at]), "%s: %d of %d triangles on %s (%s)" % [t[0], now.get(at, 0), casual[at], at, part])
	# together the pieces leave out what an outfit of the same parts does: no rag where two of them meet
	var left := func(cos): return _on({"body": "female", "cos": cos}, DIR + "master_bob.glb").model.find_children("*", "MeshInstance3D", true, false).filter(
		func(m): return m.skin != null and not m.name.get_slice("_", 0) in ["hair", "outfit", "skin"]).map(func(m): return m.mesh)
	_ok(left.call({"top": "t_tops", "bottom": "t_bottoms", "shoes": "t_shoess"}) == left.call({"outfit": "t_all"}), "the pieces leave more of the casual clothes than an outfit")
	# the skirt's own legs, with and without legwear; its cloth stays
	var bare := _triangles({"bottom": "t_skirt"})
	var worn := _triangles({"bottom": "t_skirt", "legwear": "t_legwears"})
	_ok(worn.size() == 2 and worn[0] < bare[0] and worn[1] == bare[1], "the legs under the legwear: %s, %s without" % [worn, bare])
	var kept: int = O._bodies.size()
	_triangles({"bottom": "t_skirt", "legwear": "t_legwears"})
	_ok(O._bodies.size() == kept, "the same clothes are cut again")
	# one model for both bodies, whose waists aren't as high: who wears it first changes nothing for the other
	_add(GOOD.merged({"id": "t_kilt", "slot": "bottom", "models": {"female": "res://t_skin.scn", "male": "res://t_skin.scn"}}, true), ["covers", "jackets"])
	_add(GOOD.merged({"id": "t_tights", "slot": "legwear", "covers": ["hips", "legs", "feet"]}, true), ["jackets"])
	var kilt := {"bottom": "t_kilt", "legwear": "t_tights"}
	O._bodies.clear()
	var his := _triangles(kilt, "male")
	O._bodies.clear()
	var hers := _triangles(kilt)
	_ok(hers != his and _triangles(kilt, "male") == his, "a kilt on a man after a woman: %s, %s alone, hers %s" % [_triangles(kilt, "male"), his, hers])


## A hardsuit on every model of the game's: that suit gone, the head, the hair and the skin as they were, and the slimmer model under a jacket.
func _suits() -> void:
	var held := (MODELS.values() + UNDER.values()).map(func(m): return load(m))  # (let go and read again they'd be other meshes)
	var suit: Dictionary = GOOD.merged({"slot": "hardsuit"}, true)
	_add(suit.merged({"id": "t_suit", "under_jacket": UNDER}, true), ["covers", "jackets"])
	_add(suit.merged({"id": "t_wide"}, true), ["covers", "jackets"])
	_add(suit.merged({"id": "t_closed", "under_jacket": UNDER, "jackets": false}, true), ["covers"])
	_add(suit.merged({"id": "t_open", "jackets": true}, true), ["covers"])
	_add(suit.merged({"id": "t_half", "under_jacket": {"female": UNDER.female}}, true), ["covers", "jackets"])
	_add(suit.merged({"id": "t_both", "under_jacket": {"female": UNDER.female}, "jackets": true}, true), ["covers"])
	_add(suit.merged({"id": "t_bare", "models": {"female": "res://t_skin.scn"}}, true), ["covers", "jackets"])
	for body: String in MODELS:
		for h: String in S4.hairs(body == "male") + (S4.SPECIAL_M if body == "male" else []) + ["cap"]:
			for kind in ["hardsuit", "mediumsuit"]:
				var path: String = DIR + S4.PREFIX[body][kind] + h + ".glb"
				_ok(ResourceLoader.exists(path), path + " isn't there")
				_on({"body": body, "set4_skin": 2}, path)
				var of_suit: Array = _p.model.find_children("suit*", "MeshInstance3D", true, false)
				_ok(of_suit.is_empty() == (kind == "mediumsuit"), "%s: the suit's meshes %s" % [path, of_suit])
				var hair := _hair_of(_p)
				var head: Array = _p.model.find_children("Head*", "MeshInstance3D", true, false).map(func(m): return m.mesh)
				for m in of_suit:
					m.hide()
				var was := _body(_p)
				_on({"body": body, "set4_skin": 2, "cos": {"hardsuit": "t_suit", "outfit": "t_all", "top": "t_tops"}}, path)
				_ok(_meshes() == _meshes_in(MODELS[body] if kind == "hardsuit" else UNDER[body]), "a hardsuit on %s: %s" % [path, _outfit()])
				_ok(_p.model.find_children("suit*", "MeshInstance3D", true, false).all(func(m): return not m.is_visible_in_tree()), "the game's suit under a mod's on " + path)
				_ok(_hair_of(_p) == hair, "the hair with a hardsuit on " + path)
				var now := _body(_p)
				_ok(now.has(["Head", 3]), "no head on " + path)
				for at: Array in was:
					var part: String = O._worn_part(O._part(_p._sk, _p._sk.find_bone(at[0])), at[1])
					_ok(now.get(at, 0) == (was[at] if kind == "hardsuit" or part == "head" else 0), "a hardsuit on %s: %d of %d triangles on %s (%s)" % [path, now.get(at, 0), was[at], at, part])
				for m: MeshInstance3D in _p.model.find_children("Head*", "MeshInstance3D", true, false):
					_ok(m.visible and m.mesh in head, "the head on " + path)
					_ok(m.get_active_material(0) is ShaderMaterial and m.get_active_material(0).get_shader_parameter("skin") == Tones[2], "the skin of the head on " + path)
	# where it isn't worn
	for f in ["master_bob.glb", "fu_bob.glb", "flightf_bob.glb", S4.KURENAI, S4.KUZE, S4.YASHIRO] + S4.PETS.values():
		_on({"body": "female", "cos": {"hardsuit": "t_suit"}}, DIR + f)
		_ok(_outfit().is_empty(), "a hardsuit on " + f)
	for pet: String in S4.PETS:
		_on({"body": "female", "head": pet, "cos": {"hardsuit": "t_suit"}}, DIR + S4.PETS[pet])
		_ok(_outfit().is_empty(), "a hardsuit on the " + pet)
	for t in [["male", "t_bare"], ["female", "gone"], ["female", ["t_suit"]], ["female", "t_all"]]:
		_on({"body": t[0], "cos": {"hardsuit": t[1]}}, DIR + S4.PREFIX[t[0]].hardsuit + "cap.glb")
		_ok(_outfit().is_empty() and _p.model.find_children("suit*", "MeshInstance3D", true, false).all(func(m): return m.is_visible_in_tree()), "%s wears the hardsuit %s" % t)
	# with a jacket picked, which draws in what's below it: on which model, which of the suit's (by their sizes), and whether the jacket shows
	var sizes := func(meshes): return meshes.map(func(m): return range(m.get_surface_count()).map(m.surface_get_array_len))
	_ok(MODELS.keys().all(func(b): return sizes.call(_meshes_in(MODELS[b])) != sizes.call(_meshes_in(UNDER[b]))), "the two suits are as big")
	var Comms = load("res://scripts/pilot_comms/comms.gd")
	const HALF := {"female": UNDER.female, "male": MODELS.male}
	for t in [["t_suit", UNDER, ["female", "male"], ""], ["t_wide", MODELS, [], "No jacket over it. "], ["t_closed", MODELS, [], "No jacket over it. "], ["t_open", MODELS, ["female", "male"], ""],
			["t_half", HALF, ["female"], "No jacket over the man's. "], ["t_both", HALF, ["female", "male"], ""]]:
		_ok(S4.FIT.how_worn(Cos.item(t[0])) == "Replaces the hardsuit, in missions too. " + t[3], "%s in the shop: %s" % [t[0], S4.FIT.how_worn(Cos.item(t[0]))])
		for body: String in MODELS:
			var over: bool = body in t[2]
			var look := {"body": body, "cos": {"hardsuit": t[0], "jacket": "jacket_varsity"}}
			var path: String = S4.path_for(look, "hardsuit")
			_ok(path.get_file().begins_with(S4.PREFIX[body].mediumsuit if over else S4.PREFIX[body].hardsuit), "%s with a jacket: %s" % [t[0], path])
			_ok(Comms.model_for(look) == ("" if over else path), "the comms of %s with a jacket: %s" % [t[0], Comms.model_for(look)])
			_on(look, path)
			_ok(sizes.call(_meshes()) == sizes.call(_meshes_in(t[1][body])) and (_p._sk.get_node_or_null("jacket_mesh") != null) == over, "%s under a jacket, %s: %s" % [t[0], body, _outfit()])
	# (a mod's jacket cut for the full suit: that stays on, as the game's own does)
	_add({"id": "t_over", "name": "Z", "slot": "jacket", "tier": "starter", "cuts": {"hsd_": JACKET}})
	for t in [["t_suit", MODELS.female, true], ["t_open", MODELS.female, true], ["t_wide", MODELS.female, false]]:
		var look := {"body": "female", "cos": {"hardsuit": t[0], "jacket": "t_over"}}
		_on(look, S4.path_for(look, "hardsuit"))
		_ok(_p._path.get_file().begins_with("hsd_") and sizes.call(_meshes()) == sizes.call(_meshes_in(t[1])) and (_p._sk.get_node_or_null("jacket_mesh") != null) == t[2], "%s under a jacket for the full suit: %s %s" % [t[0], _p._path, _outfit()])
	# in a mission and on the comms, where it's made on a worker: its skin has the pilot's tone too
	var hers := {"body": "female", "set4_hair": "bob", "skin": 3, "cos": {"hardsuit": "t_bare", "jacket": "jacket_varsity"}}
	var Figure = load("res://scripts/set4_figure.gd")
	var figure: Node3D = Figure.make(hers)
	root.add_child(figure)
	_bare(figure.s4._sk, "in a mission")
	figure.free()
	hers.cos = {"hardsuit": "t_bare"}
	_ok(Figure.warm([hers, hers, hers.merged({"cos": {"hardsuit": "t_wide"}}, true), hers.merged({"cos": {}}, true)]) == 3, "the figures made ahead: one for each suit")
	Figure._let_go()
	var face: RefCounted = load("res://scripts/pilot_comms/face.gd").new()
	face.suit = O.suit(hers, Comms.model_for(hers))
	_ok(face.prepare(0, hers, load(Comms.model_for(hers))), "the comms' head")
	_ok(face._suit != null and face._suit.resource_path == "res://t_skin.scn", "the comms' worker leaves the suit to be read on the main thread")
	face.finish(hers)
	_bare(face.sk, "on the comms")
	_ok(not face.sk.find_children("suit*", "MeshInstance3D", true, false).any(func(m): return m.visible), "the game's suit on the comms")
	face.model.free()
	# one made ahead keeps the suit loaded for the mission
	held.clear()
	_clear()
	_ok(not ResourceLoader.has_cached(MODELS.female), "somebody still has the suit's model")
	Figure.warm([hers.merged({"cos": {"hardsuit": "t_wide"}}, true)])
	_ok(ResourceLoader.has_cached(MODELS.female), "a suit made ahead is read again in the mission")
	Figure._let_go()


func _bare(sk: Skeleton3D, where: String) -> void:
	var skin := sk.find_children("skin_*", "MeshInstance3D", false, false)
	_ok(skin.size() == 1 and sk.find_children("outfit_*", "MeshInstance3D", false, false).size() == 1, "a hardsuit %s: %s" % [where, sk.get_children()])
	_ok(skin.all(func(m): return m.get_active_material(0) is ShaderMaterial and m.get_active_material(0).get_shader_parameter("skin") == Tones[3]), "the skin tone of a hardsuit " + where)


## The meshes put on, and those of a model.
func _meshes() -> Array:
	return _p._sk.get_children().filter(func(m): return m is MeshInstance3D and m.has_meta("worn")).map(func(m): return m.mesh)


func _meshes_in(path: String) -> Array:
	var src: Node = (load(path) as PackedScene).instantiate()
	var out := src.find_children("*", "MeshInstance3D", true, false).map(func(m): return m.mesh)
	src.free()
	return out


func _hair_of(p: Node3D) -> Array:
	return p.model.find_children("hair*", "MeshInstance3D", true, false).map(func(m): return [m.mesh, m.visible, range(m.mesh.get_surface_count()).map(func(s): return _looks(m.get_active_material(s)))])


## A material by what it shows (some are made for each pilot).
func _looks(mat: Material) -> Array:
	return [mat.albedo_texture, mat.albedo_color] if mat is BaseMaterial3D else [mat.shader, mat.shader.get_shader_uniform_list().map(func(u): return mat.get_shader_parameter(u.name))] if mat is ShaderMaterial else [mat]


## The triangles of the meshes of the first item put on.
func _triangles(cos: Dictionary, body := "female") -> Array:
	_on({"body": body, "cos": cos}, DIR + ("master_bob.glb" if body == "female" else "m_crewcut.glb"))
	var first: Array = _p._sk.get_children().filter(func(m): return m is MeshInstance3D and (m.name.begins_with("skin_") or m.name.begins_with("outfit_"))).slice(0, 2)
	first.sort_custom(func(a, _b): return a.name.begins_with("skin_"))
	return first.map(func(m): return range(m.mesh.get_surface_count()).reduce(func(t, s): return t + m.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3, 0))


## The WARDROBE: who is offered what, and the casual clothes in the preview of an outfit.
func _terminal() -> void:
	for t in [["female", "human", ["t_all", "t_hers", "t_top", "t_trousers"]], ["male", "human", ["t_all", "t_top", "t_trousers"]], ["male", "doge", []], ["female", "frog", []]]:
		var w = _wardrobe({"body": t[0], "head": t[1], "base_outfit": "hardsuit"})
		_ok(w._slot_btns.has("outfit") and String(w.preview.look.set4).get_file().begins_with("hsd_") == (t[0] == "female" and t[1] == "human"), "%s: the preview %s" % [t, w.preview.look.set4])
		_ok(w._slot_btns.size() == 10 and w.get_child(0).get_combined_minimum_size().y <= w.get_child(1).get_combined_minimum_size().y, "%s: %d slots make the window higher" % [t, w._slot_btns.size()])
		w.select_slot("outfit")
		var ids: Array = w._grid.get_children().filter(func(c): return not c.is_queued_for_deletion() and c.get_meta("id") != "").map(func(c): return String(c.get_meta("id")))
		ids.sort()
		_ok(ids == t[2], "%s: the list %s" % [t, ids])
		_ok(String(w._info.text).contains("more made for the women") == (t[0] == "male" or t[1] != "human"), "%s: %s" % [t, w._info.text])
		if t[1] == "human":
			w.pick("t_all")
			_p = null
			_ok(String(w.preview.look.set4).get_file().begins_with(S4.PREFIX[t[0]].casual) and w.preview._s4._sk.find_children("outfit_*", "MeshInstance3D", true, false).size() == 2, "%s: the preview %s" % [t, w.preview.look.set4])
			_ok(String(w._info.text).contains("No jacket over it"), "%s: %s" % [t, w._info.text])


var _w: Control
func _wardrobe(look: Dictionary) -> Control:
	if _w != null:
		_w.free()
	var pilots := root.get_node("Pilots")
	pilots.account = {"wardrobe": {}}
	pilots.me = {"look": look}
	_w = load("res://scripts/wardrobe.gd").new()
	root.add_child(_w)
	return _w


func _clear() -> void:
	if _p != null:
		_p.free()
		_p = null


func _on(look: Dictionary, path: String) -> Node3D:
	_clear()
	_p = S4.new()
	root.add_child(_p)
	_p.build(path)
	if look.has("set4_skin"):
		_p.set_skin(Tones[look.set4_skin])
	_p.wear(look)
	return _p


func _outfit() -> Array:
	return _p._sk.find_children("outfit_*", "MeshInstance3D", true, false) + _p._sk.find_children("skin_*", "MeshInstance3D", true, false)


## The triangles of the pilot's own body by the bone that carries all three corners and the level of its middle (below the top of the boots,
## the waist, and for the head the collar at the nape): [bone, level] -> how many.
func _body(p: Node3D) -> Dictionary:
	var out := {}
	var waist: float = O.WAIST["male" if p._male() else "female"]
	for m: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null or not m.visible or m.name.begins_with("hair") or m.name.begins_with("outfit_") or m.name.begins_with("skin_"):
			continue
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var per := bones.size() / vs.size()
			var main := PackedInt32Array()
			for i in vs.size():
				var w := weights.slice(i * per, i * per + per)
				var most := 0.0
				for x in w:
					most = maxf(most, x)
				main.append(bones[i * per + w.find(most)])
			for t in range(0, ix.size(), 3):
				var b := main[ix[t]]
				if b == main[ix[t + 1]] and b == main[ix[t + 2]]:
					var bone := String(m.skin.get_bind_name(b))
					var mid := (vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0
					var at := [bone, 0 if mid.y < O.BOOTS else 1 if mid.y < waist else 2 if bone != "Head" or mid.y < O.COLLAR and mid.z < 0.0 else 3]
					out[at] = out.get(at, 0) + 1
	return out


func _add(it: Dictionary, without := []) -> void:
	it = it.duplicate(true)
	for k in without:
		it.erase(k)
	_ok(Cos._usable(it), "%s isn't usable" % it.id)
	Cos.items().append(it)
	Cos._items[it.id] = it


## Every mistake in an item: what can't be used is left out, what can be is worn. A model is opened when it's first worn: one that can't be used
## is never on, and the pilot keeps her own clothes.
func _entries() -> void:
	_ok(Cos._usable(GOOD.duplicate(true)) and Cos._opened.is_empty(), "a model is opened as the catalogue is read")
	_on({"body": "female"}, DIR + "master_bob.glb")
	var own := _body(_p)
	var all := {}
	for k: String in GOOD:
		var e := GOOD.duplicate(true)
		e.erase(k)
		all["without " + k] = e
		for v in WRONG:
			e = GOOD.duplicate(true)
			e[k] = v
			all["%s = %s" % [k, JSON.stringify(v)]] = e
	for what: String in all:
		var it: Dictionary = all[what]
		var usable: bool = not what.begins_with("without ") and not what.contains("models") and not what.contains("slot") or what in ["without price", "without desc", "without covers", "without jackets"]
		var broken: bool = it.get("models") is Dictionary and it.models.get("female") in [HAT, PICTURE]
		usable = usable or broken
		if what.begins_with("id = ") or what.begins_with("name = ") or what.begins_with("tier = "):
			usable = WRONG.any(func(v): return v is String and (v != "" or not what.begins_with("id")) and what.ends_with("= " + JSON.stringify(v)))
		_ok(Cos._usable(it) == usable, "the item \"%s\" is %s" % [what, "left out" if usable else "used"])
		if usable:
			_ok(it.covers is Array and it.jackets is bool and it.models == (MODELS if not broken else {"female": it.models.female}), "\"%s\": %s" % [what, it])
			Cos._items[it.id] = it
			_on({"body": "female", "cos": {"outfit": it.id}}, DIR + "master_bob.glb")
			_ok(_outfit().size() == (0 if broken else 2) and (not broken or _body(_p) == own), "\"%s\" %s" % [what, "changed the pilot" if broken else "isn't on"])
			Cos._items.erase(it.id)
	var mixed: Dictionary = GOOD.merged({"covers": ["arms", "torso", "arms"]}, true)
	_ok(Cos._usable(mixed) and mixed.covers == GOOD.covers, "the covered parts in one order: %s" % [mixed.covers])
	for v in WRONG + [UNDER]:  # (what a hardsuit has of its own, and what it hasn't)
		for k in ["under_jacket", "jackets", "covers", "suit_mask"]:
			var suit: Dictionary = GOOD.merged({"id": "w_suit", "slot": "hardsuit", k: v}, true).duplicate(true)
			var broken: bool = k == "under_jacket" and v is Dictionary and v.get("female") in [HAT, PICTURE]
			_ok(Cos._usable(suit) and suit.covers == [] and suit.under_jacket == (v if k == "under_jacket" and (broken or v is Dictionary and v == UNDER) else {}) and suit.has("jackets") == (k != "jackets" or v is bool)
				and suit.suit_mask == ({"female": PICTURE} if k == "suit_mask" and v is Dictionary and is_same(v.get("female"), PICTURE) else {}), "a hardsuit's %s = %s: %s" % [k, v, suit])
			Cos._items["w_suit"] = suit
			_on({"body": "female", "cos": {"hardsuit": "w_suit", "jacket": "jacket_varsity"}}, DIR + "msf_bob.glb")
			_ok(_outfit().size() == 2, "a hardsuit with %s = %s isn't on" % [k, v])
		for slot in ["outfit", "bottom"]:  # (and on clothes, which have no such field)
			var it: Dictionary = GOOD.merged({"slot": slot, "under_jacket": v}, true).duplicate(true)
			_ok(Cos._usable(it) and not S4.FIT.how_worn(it).contains("jacket"), "the %s with under_jacket = %s in the shop: %s" % [slot, v, S4.FIT.how_worn(it)])
	Cos._items.erase("w_suit")
	for t in [[["female", "male"], ["female"]], [["male"], []]]:  # (a slimmer suit for a body that has no other)
		var suit: Dictionary = GOOD.merged({"slot": "hardsuit", "models": {"female": MODELS.female}, "under_jacket": {}}, true).duplicate(true)
		for body in t[0]:
			suit.under_jacket[body] = UNDER[body]
		suit.erase("jackets")
		_ok(Cos._usable(suit) and suit.under_jacket.keys() == t[1] and O.takes_jacket(suit, "female") == (t[1] != []), "under_jacket for %s with a model for her: %s" % [t[0], suit])
	for t in [["male", PICTURE], ["female", "res://data/../" + PICTURE.trim_prefix("res://")], ["female", ProjectSettings.globalize_path(PICTURE)], ["female", MODELS.female]]:  # (no model for him, and what isn't a mod's picture)
		var suit: Dictionary = GOOD.merged({"id": "w_suit", "slot": "hardsuit", "models": {"female": MODELS.female}, "suit_mask": {t[0]: t[1]}}, true).duplicate(true)
		_ok(Cos._usable(suit) and suit.suit_mask.is_empty(), "suit_mask for %s is %s: %s" % [t[0], t[1], suit.suit_mask])
	# a hardsuit that can't be worn is as none, and one for under a jacket as one that isn't there: which of the game's models, whether the jacket is on,
	# and whether it's for sale
	for t in [[{"models": {"female": HAT}}, "msf_", true, false], [{"models": {"female": HAT}, "under_jacket": {"female": UNDER.female}}, "msf_", true, false],
			[{"models": MODELS, "under_jacket": {"female": HAT}}, "hsd_", false, true], [{"models": MODELS, "under_jacket": {"female": HAT}, "jackets": true}, "msf_", true, true],
			[{"models": MODELS, "under_jacket": {"female": HAT}, "jackets": false}, "hsd_", false, true], [{"models": {"female": HAT, "male": MODELS.male}}, "msf_", true, true]]:
		var suit: Dictionary = GOOD.merged({"id": "w_suit", "slot": "hardsuit"}, true).merged(t[0], true).duplicate(true)
		if not t[0].has("jackets"):
			suit.erase("jackets")
		_ok(Cos._usable(suit), "%s left out" % suit)
		Cos._items["w_suit"] = suit
		var look := {"body": "female", "set4_hair": "bob", "cos": {"hardsuit": "w_suit", "jacket": "jacket_varsity"}}
		_on(look, S4.path_for(look, "hardsuit"))
		_ok(_p._path == DIR + t[1] + "bob.glb" and (_p._sk.get_node_or_null("jacket_mesh") != null) == t[2], "%s: %s, a jacket: %s" % [suit, _p._path, not t[2]])
		_ok(_outfit().size() == (0 if suit.models.female == HAT else 2), "%s: %s" % [suit, _outfit()])
		_ok(Cos._wearable(suit) == t[3], "%s is for sale: %s" % [suit, not t[3]])
		Cos._opened.clear()
	# (a jacket for the casual clothes alone: the suit for under a jacket isn't read from the disk for it)
	Cos._items["w_suit"] = GOOD.merged({"id": "w_suit", "slot": "hardsuit", "under_jacket": UNDER}, true).duplicate(true)
	_add({"id": "w_casual", "name": "Z", "slot": "jacket", "tier": "starter", "cuts": {"master_": JACKET}})
	_on({"body": "female", "cos": {"hardsuit": "w_suit", "jacket": "w_casual"}}, S4.path_for({"body": "female", "cos": {"hardsuit": "w_suit", "jacket": "w_casual"}}, "hardsuit"))
	_ok(_outfit().size() == 2 and Cos._opened.keys().all(func(k): return k[1] != "under_jacket"), "opened for a jacket that isn't worn: %s" % [Cos._opened.keys()])
	# (no jacket: which of the game's models it is, and the hair's colour, which asks that too, are known without reading the suit)
	Cos._opened.clear()
	_ok(S4.path_for({"body": "female", "cos": {"hardsuit": "w_suit"}}, "hardsuit").get_file().begins_with("hsd_") and Cos._opened.is_empty(), "a hardsuit opened to choose the model")
	# (a suit that no jacket goes over: the jacket isn't read either, in any cut)
	Cos._items["w_suit"].jackets = false
	Cos._items["w_casual"].cuts = {"msf_": HAT, "hsd_": HAT}
	Cos._opened.clear()
	_on({"body": "female", "cos": {"hardsuit": "w_suit", "jacket": "w_casual"}}, S4.path_for({"body": "female", "cos": {"hardsuit": "w_suit", "jacket": "w_casual"}}, "hardsuit"))
	_ok(_outfit().size() == 2 and Cos._opened.keys().all(func(k): return k[1] != "cuts"), "a jacket opened for a suit that takes none: %s" % [Cos._opened.keys()])
	Cos._items.erase("w_suit")
	for it in [GOOD.merged({"models": {"female": MODELS.female, "male": "res://no_such.glb"}}, true), GOOD.merged({"models": {"female": MODELS.female, "x": HAT}}, true)]:
		it = it.duplicate(true)
		_ok(Cos._usable(it) and it.models == {"female": MODELS.female}, "one good model of two: %s" % it.models)
