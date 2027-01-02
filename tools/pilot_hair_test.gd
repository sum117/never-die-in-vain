extends SceneTree
## HAIRSTYLES FROM MODS (scripts/set4_hair.gd): the creator's list and what a pick puts in the look; on every model a look can
## wear, the mod's hair in the place of the game's; none under a hat, on another body, on the named cast or the pets, or without
## the mod; and every field of an entry left out or given each wrong kind of value. The hairstyles are made here, from the game's own models.
##   godot --headless --audio-driver Dummy --path . -s tools/pilot_hair_test.gd
## Prints PILOT HAIR lines and PASS or FAIL last; exit 1 on a failure.

class Errors extends Logger:
	var got := {}
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _e: bool, type: int, _b: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			got["%s:%d %s: %s" % [file.get_file(), line, function, rationale if rationale != "" else code]] = true

const DIR := "res://assets/pilots/set4/"
const CASUAL := {"female": "master_", "male": "m_"}
const GOOD := {"name": "Z", "body": "female", "model": DIR + "master_braid.glb", "like": "medium", "color": "#c89a5a",
	"ears": [[0.14, 1.59, -0.06], [-0.14, 1.59, -0.06]]}
const BROKEN := ["res://assets/wardrobe/hats/hat_boonie.glb", DIR + "masks/apose_web_rigged_iris.png"]  # (there, with no hair in it)
const WRONG := [null, true, 0.0, 1.5, "", " ", "x", "male", "res://no_such.glb", "res://data/wardrobe.json", DIR + "masks/apose_web_rigged_iris.png",
	"res://assets/wardrobe/hats/hat_boonie.glb", [], ["x"], {}, {"scale": 1.0}, [null, null], [[0.1, 1.0], [-0.1, 1.0]], [[0.1, 1.0, "x"], [-0.1, 1.0, 0.0]],
	[[-0.1, 1.0, 0.0], [0.1, 1.0, 0.0]], [[1e-40, 1.0, 0.0], [-1e-40, 1.0, 0.0]], [[1e40, 1.0, 0.0], [-0.1, 1.0, 0.0]], [[0.0, 1.0, 0.0], [0.0, 1.0, 0.0]], [[0.1, 1.0, 0.0]], [[0.1, 1.0, 0.0], 5.0]]
var S4: GDScript
var H: GDScript
var errors := Errors.new()
var bad := 0
var n := 0


func _initialize() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	n += 1
	if not good:
		bad += 1
		print("PILOT HAIR FAIL: ", what)


func _run() -> void:
	S4 = load("res://scripts/set4_pilot.gd")
	H = S4.HAIR
	var guard: GDScript = load("res://scripts/net_guard.gd")
	_ok(H.ids(false).is_empty() and H.ids(true).is_empty() and S4.hair_names(false) == S4.HAIR_NAMES_F and S4.hair_names(true) == S4.HAIR_NAMES_M, "the game's own list, without a mod")
	OS.add_logger(errors)
	_entries()
	H._styles.clear()
	_heads()
	H._read({"styles": {
		"t_hers": _with("name", "Hers"), "t_his": {"name": "His", "body": "male", "model": DIR + "m_spiky.glb", "like": "sidepart", "color": "#4a2e20"},
		"t_last": _with("name", "Last")}})

	# the creator
	for male in [false, true]:
		var body := "male" if male else "female"
		var game: Array = S4.hairs(male)
		_ok(S4.hair_names(male) == (S4.HAIR_NAMES_M + ["His"] if male else S4.HAIR_NAMES_F + ["Hers", "Last"]), "the %s list: %s" % [body, S4.hair_names(male)])
		for i in S4.hair_names(male).size():
			var lk := {"body": body, "hair_part": "t_last"}
			S4.set_hair(lk, i)
			_ok(S4.hair_index(lk) == i, "%s %d comes back as %d" % [body, i, S4.hair_index(lk)])
			_ok(lk.has("hair_part") == (i >= game.size()) and lk.set4_hair in game and lk.hair.begins_with("#"), "%s %d: %s" % [body, i, lk])
			_ok(guard.clean_look(lk) == lk, "%s %d over the network" % [body, i])

	# worn
	for body: String in S4.PREFIX:
		for like: String in S4.hairs(body == "male"):
			for outfit: String in S4.PREFIX[body]:
				if ResourceLoader.exists(DIR + S4.PREFIX[body][outfit] + like + ".glb"):
					_worn(body, like, outfit)
	var hers := {"body": "female", "set4_hair": "medium", "hair_part": "t_hers", "hair": "#c89a5a"}
	for t in [["another body", {"body": "male", "set4_hair": "medium"}], ["a mod that isn't here", {"hair_part": "gone"}], ["a wrong kind", {"hair_part": ["t_hers"]}]]:
		var lk: Dictionary = hers.merged(t[1], true)
		_ok(H.of(lk).is_empty() and S4.path_for(lk, "casual").ends_with("_medium.glb") and _on(lk, S4.path_for(lk, "casual")) == null, t[0])
	for f in [S4.KURENAI, S4.KUZE, S4.YASHIRO] + S4.PETS.values():
		_ok(_on(hers, DIR + f) == null, "the mod's hair is on " + f)
	var hat: Dictionary = hers.merged({"cos": {"head": "hat_boonie"}})
	_ok(S4.path_for(hat, "casual").ends_with("master_cap.glb") and _on(hat, S4.path_for(hat, "casual")) == null, "the mod's hair under a hat")

	# (two meshes more: the same again, and a hair card, cut out by its texture's alpha)
	_on(hers, S4.path_for(hers, "casual"))
	var card: Mesh = H._meshes.t_hers[0][0].duplicate()
	var cut: BaseMaterial3D = card.surface_get_material(0).duplicate()
	cut.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	card.surface_set_material(0, cut)
	H._meshes.t_hers.append_array([H._meshes.t_hers[0], [card, H._meshes.t_hers[0][1]]])
	# its colour: its own as made, another tinted, and the game's hair under it (a guest without the mod, the roots) in the look's
	for t in [["#c89a5a", false], ["#d04a8c", true]]:
		var lk: Dictionary = hers.merged({"hair": t[0]}, true)
		var at := _on(lk, S4.path_for(lk, "casual"))
		_ok(at != null and at.get_child_count() == 3 and at.get_children().all(func(m): return (m.get_active_material(0) is ShaderMaterial) == t[1]), "hair %s, on each of its meshes" % t[0])
		_ok(not t[1] or at.get_child(1).get_active_material(0).shader == S4.HAIR_SHADER and at.get_child(2).get_active_material(0).shader == S4.HAIR_CUT_SHADER, "the cut-out hair in %s" % t[0])
		_ok(S4.hair_tint_of(lk) == t[0], "the game's hair for %s: %s" % [t[0], S4.hair_tint_of(lk)])

	# the PILOT COMMS picture's head
	var face: RefCounted = load("res://scripts/pilot_comms/face.gd").new()
	_ok(face.prepare(0, hers, load(DIR + "hsd_medium.glb")), "the comms' head")
	face.finish(hers)
	_ok(face.sk.get_node_or_null("HairAt") != null, "the mod's hair on the comms")
	face.model.free()
	for e in errors.got:
		_ok(false, "error " + e)
	_clear()
	print("PILOT HAIR %d checks, %d failed: %s" % [n, bad, "FAIL" if bad else "PASS"])
	quit(1 if bad else 0)


## A hairstyle made from the game's own of the same name lies where that one does: to the millimetre on the casual model it comes from, near
## it and about its size on the others (the game's is made anew for each).
func _worn(body: String, like: String, outfit: String) -> void:
	H._read({"styles": {"t_self": {"name": "S", "body": body, "model": DIR + CASUAL[body] + like + ".glb", "like": like}}})
	H._meshes.erase("t_self")
	var lk := {"body": body, "set4_hair": "bob", "hair_part": "t_self", "hair": S4.hair_hex(like, body == "male")}
	var path := DIR + String(S4.PREFIX[body][outfit]) + like + ".glb"
	if outfit != "mediumsuit" and outfit != "flight":
		_ok(S4.path_for(lk, outfit) == path, "%s %s: %s" % [like, outfit, S4.path_for(lk, outfit)])
	var at := _on(lk, path)
	_ok(at != null and at.bone_name == "Head" and at.get_child_count() > 0, "%s isn't on" % path)
	if at == null:
		return
	var own: Array[MeshInstance3D] = H._hair(_p.model).filter(func(m): return not at.is_ancestor_of(m))
	_ok(not own.is_empty() and own.all(func(m): return not m.visible), "%s: the game's hair shows too" % path)
	var head: Transform3D = load("res://scripts/set4_hat.gd")._in_model(_p._sk, _p.model) * _p._sk.get_bone_global_rest(_p._sk.find_bone("Head"))
	var mine := AABB()
	for m: MeshInstance3D in at.get_children():
		var b := head * m.transform * m.mesh.get_aabb()
		mine = b if not mine.has_volume() else mine.merge(b)
	var game := AABB()
	for m in own:
		var b: AABB = load("res://scripts/set4_hat.gd")._in_model(m, _p.model) * m.mesh.get_aabb()
		game = b if not game.has_volume() else game.merge(b)
	var off := mine.get_center().distance_to(game.get_center())
	var size := (mine.size.x + mine.size.z) / (game.size.x + game.size.z)
	_ok(off < 0.001 and absf(size - 1.0) < 0.003 if outfit == "casual" else off < 0.05 and absf(size - 1.0) < 0.2, "%s: %.3f m off, %.2f of the size" % [path, off, size])


var _p: Node3D
func _clear() -> void:
	if _p != null:
		_p.free()
		_p = null


## The pilot with the look on this model: where her hair from a mod hangs, null for none.
func _on(look: Dictionary, path: String) -> BoneAttachment3D:
	_clear()
	_p = S4.new()
	root.add_child(_p)
	_p.build(path)
	_p.wear(look)
	return _p._sk.get_node_or_null("HairAt")


func _with(k: String, v) -> Dictionary:
	var e := GOOD.duplicate(true)
	e[k] = v
	return e


## Every mistake in an entry: what can't be used is left out, what can is listed and worn. A model is opened when it's first worn: without
## hair in it, the pilot has the hairstyle it's "like".
func _entries() -> void:
	for d in [null, 5.0, [], "x", {}, {"styles": []}, {"styles": null}]:
		H._read(d)
		_ok(H.ids(false).is_empty(), "a file holding %s" % [d])
	var all := {"good": GOOD.duplicate(true), "a comment": _with("_note", "x"), "not an entry": 5.0, "a list": [], "nothing": {}}
	for k: String in GOOD:
		var e := GOOD.duplicate(true)
		e.erase(k)
		all["without " + k] = e
		for v in WRONG:
			all["%s = %s" % [k, JSON.stringify(v)]] = _with(k, v)
	H._read({"styles": all})
	var right := ["good", "a comment", "without color", "without ears", "body = \"male\"", "name = \"x\"", "name = \"male\"", "like = \"medium\""]
	for id: String in all:
		var usable: bool = id in right or id.begins_with("color = ") or id.begins_with("ears = ") or (id.begins_with("name = \"") and id.length() > 10) or BROKEN.any(func(f): return id == "model = \"%s\"" % f)
		_ok((id in H.ids(false) + H.ids(true)) == usable, "the entry \"%s\" is %s" % [id, "left out" if usable else "used"])
	_ok(H._meshes.is_empty(), "a model is opened as the file is read")
	for id: String in H.ids(false):
		var lk := {"body": "female"}
		H.choose(lk, id)
		_ok(lk.set4_hair == "medium" and Color.html_is_valid(lk.hair) and (_on(lk, S4.path_for(lk, "casual")) != null) != (H._styles[id].model in BROKEN), "\"%s\" worn" % id)


## The "heads": the game's own for every kind of body but the casual one, and a wrong one not used.
func _heads() -> void:
	for body: String in S4.PREFIX:
		for outfit: String in S4.PREFIX[body]:
			_ok(H._heads.has(S4.PREFIX[body][outfit]) == (outfit != "casual"), "the \"heads\" entry of %s" % S4.PREFIX[body][outfit])
	var faces: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/wardrobe/eyes/face_points.json"))
	for body: String in CASUAL:
		var f: Array = H._ears([faces[CASUAL[body]].ear_l, faces[CASUAL[body]].ear_r])
		_ok(f[0].distance_to(H.EARS[body][0]) < 0.0001 and f[1].distance_to(H.EARS[body][1]) < 0.0001, "the ears of the %s casual pilot are %s" % [body, f])
	H._heads.clear()
	H._read(root.get_node("Mods").read_json(H.PATH))
	_ok(H._heads == H.HEADS, "the script's HEADS aren't the file's: %s" % H._heads)
	var was: Dictionary = H._heads.duplicate()
	for d in [null, 5.0, "x", [], {"hsd_": null}, {"hsd_": 1.0}, {"hsd_": []}, {"hsd_": {}}, {"hsd_": {"scale": 1.0}}, {"hsd_": {"scale": 0.0, "move": [0.0, 0.0, 0.0]}},
			{"hsd_": {"scale": "1", "move": [0.0, 0.0, 0.0]}}, {"hsd_": {"scale": 1.0, "move": [0.0, 0.0]}}, {"hsd_": {"scale": INF, "move": [0.0, 0.0, 0.0]}},
			{"hsd_": {"scale": 1e-60, "move": [0.0, 0.0, 0.0]}}, {"hsd_": {"scale": 1e40, "move": [0.0, 0.0, 0.0]}}, {"hsd_": {"scale": 1.0, "move": [0.0, 1e40, 0.0]}}]:
		H._read({"styles": {}, "heads": d})
		_ok(H._heads == was, "the \"heads\" %s are used" % [d])
