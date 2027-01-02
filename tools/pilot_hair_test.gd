extends SceneTree
## HAIRSTYLES FROM MODS (scripts/set4_hair.gd): the creator's list and what a pick puts in the look; on every model a look can
## wear, the mod's hair in the place of the game's; none under a hat, on another body, on the named cast or the pets, or without
## the mod; a mod's whole pilots, in the base, on the comms and in the still portrait; and every field of an entry left out or given
## each wrong kind of value. The hairstyles are made here, from the game's own models.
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
	await _whole(guard)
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


## Whole pilots: the game's own with a braid, under the names of those with medium hair. None for the slimmer hardsuit, a uniform with no
## skeleton, a flight suit that is a picture, and a picture of the irises beside the casual one.
func _whole(guard: GDScript) -> void:
	var at := "res://t_whole/"
	var held := []
	for f in [["master_medium.glb", DIR + "master_braid.glb"], ["hsd_medium.glb", DIR + "hsd_braid.glb"], ["master_cap.glb", DIR + "master_pixie.glb"],
			["fu_medium.glb", "res://assets/wardrobe/hats/hat_boonie.glb"], ["flightf_medium.glb", DIR + "masks/apose_web_rigged_iris.png"], ["masks/master_medium_iris.png", DIR + "masks/apose_web_rigged_iris.png"]]:
		held.append(load(f[1]).duplicate())
		held[-1].take_over_path(at + f[0])
	var it := {"name": "W", "body": "female", "pilots": at, "like": "medium", "color": "#c89a5a"}
	H._read({"styles": {"t_w": it, "t_bare": it.merged({"pilots": at.trim_suffix("/")}, true), "t_both": it.merged({"model": DIR + "master_bob.glb"}),
		"t_gone": it.merged({"pilots": "res://t_gone/"}, true), "t_game": it.merged({"pilots": DIR}, true), "t_odd": it.merged({"pilots": 5.0}, true),
		"t_half": it.merged({"pilots": "res://t_gone/", "model": DIR + "master_bob.glb"}, true), "t_late": it.merged({"model": "res://no_such.glb"})}})
	_ok(H.ids(false) == ["t_w", "t_bare", "t_both", "t_half", "t_late"], "the list with whole pilots: %s" % [H.ids(false)])
	_ok(H._opened.is_empty(), "a whole pilot is opened as the file is read")
	for id: String in H.ids(false):
		var lk := {"body": "female", "refined": true}
		H.choose(lk, id)
		for outfit: String in ["casual", "hardsuit", "mediumsuit", "uniform", "flight"]:
			var game: String = DIR + S4.PREFIX.female[outfit] + "medium.glb"
			var path: String = H.model(lk, game)
			var whole: bool = id != "t_half" and outfit != "mediumsuit" and H._opened.get(at + game.get_file(), true)  # (one that was no use is the game's from then on)
			_ok(path == (at + game.get_file() if whole else game), "%s %s: %s" % [id, outfit, path])
			var hangs := _on(lk, path) != null
			whole = whole and not outfit in ["uniform", "flight"]  # (there, but they can't be worn)
			_ok(_p._path == (path if whole else game) and hangs == (not whole and H._styles[id].model != ""), "%s %s is built from %s" % [id, outfit, _p._path])
			_ok((_p._sk.get_node_or_null("hair_roots") == null) == whole, "%s %s: the game's roots" % [id, outfit])
			if whole:
				# (the third is the colour of the game's "medium", which needs no dye on that one)
				for t in [["#c89a5a", false], ["#d04a8c", true], [S4.hair_hex("medium", false), true]]:
					_on(lk.merged({"hair": t[0]}, true), path)
					_ok(_dyed(_p, t[0] if t[1] else ""), "%s %s dyed %s" % [id, outfit, t[0]])
			_ok(_p._iris_mask() == held[-1] or outfit != "casual" or not whole, "%s: the mod's picture of the irises" % id)
	_on({}, DIR + "master_bob.glb")
	_p.set_hair_tint(Color.WHITE)
	_ok(_dyed(_p, "#ffffff"), "the game's hair dyed white")

	var hers := {"body": "female", "refined": true, "skin": 1, "eyes": "#3a7fd0"}
	H.choose(hers, "t_w")
	_ok(H.model(hers, S4.path_for(hers.merged({"cos": {"head": "hat_boonie"}}), "casual")) == at + "master_cap.glb", "the mod's hat hair")
	for f in [S4.KURENAI, S4.KUZE, "master_bob.glb"]:
		_ok(H.model(hers, DIR + f) == DIR + f, "another model than the mod has: " + f)
	# what the others get is the game's file, and only that is taken from them
	var base: GDScript = load("res://scripts/chibi_lobby.gd")
	var seen: Dictionary = base.iso_look(hers, "casual")
	_ok(seen.set4 == DIR + "master_medium.glb" and guard.clean_look(seen).set4 == seen.set4, "over the network: %s" % seen.set4)
	_ok(guard.clean_look(seen.merged({"set4": at + "master_medium.glb"}, true)).set4 == DIR + "master_bob.glb", "a mod's file from the network")
	_ok(guard.clean_look({"set4": DIR + "mymod/master_medium.glb"}).set4 == DIR + "master_bob.glb", "a mod's file below the game's folder, from the network")
	var chibi: Node3D = load("res://scripts/chibi.gd").new()
	root.add_child(chibi)
	chibi.setup(seen)
	_ok(chibi._s4._path == at + "master_medium.glb" and _dyed(chibi._s4, ""), "in the base: %s" % chibi._s4._path)
	chibi.free()
	var brown: String = S4.hair_hex("medium", false)
	chibi = load("res://scripts/chibi.gd").new()
	root.add_child(chibi)
	chibi.setup(base.iso_look(hers.merged({"hair": brown}, true), "casual"))
	_ok(_dyed(chibi._s4, brown), "in the base, dyed the colour of the game's hairstyle")
	chibi.free()
	var figure: Node3D = load("res://scripts/set4_figure.gd").new()
	root.add_child(figure)
	figure.setup(hers.merged({"hair": brown}, true))
	_ok(figure.s4._path == at + "hsd_medium.glb" and _dyed(figure.s4, brown), "in a mission, dyed the colour of the game's hairstyle")
	figure.free()

	# the comms and the still portrait
	_ok(load("res://scripts/pilot_comms/comms.gd").model_for(hers) == at + "hsd_medium.glb", "filmed by the comms")
	var face: RefCounted = load("res://scripts/pilot_comms/face.gd").new()
	_ok(face.prepare(0, hers, load(at + "hsd_medium.glb")), "the comms' head of a whole pilot")
	face.finish(hers)
	_ok(face.sk.get_node_or_null("HairAt") == null, "hair on a whole pilot on the comms")
	face.finish(hers.merged({"hair": brown}, true))
	_ok(_dyed(face, brown), "on the comms, dyed the colour of the game's hairstyle")
	face.model.free()
	# a head painted another way has no drawn face: the still picture is kept
	var odd: Node3D = load(at + "hsd_medium.glb").instantiate()
	for mi: MeshInstance3D in odd.find_children("Head*", "MeshInstance3D", true, false):
		mi.mesh = mi.mesh.duplicate()
		mi.mesh.surface_set_material(0, ShaderMaterial.new())
	var painted := PackedScene.new()
	painted.pack(odd)
	odd.free()
	var other: RefCounted = face.get_script().new()
	_ok(not other.prepare(0, hers, painted), "the comms' head of a model with a material of its own")
	other.model.free()
	var still: GDScript = load("res://scripts/pilot_portrait.gd")
	var dressed: Dictionary = hers.merged({"cos": {"head": "hat_boonie", "jacket": "jacket_bomber"}})
	_ok(still.layer_paths(dressed) == [at + "hsd_medium.glb"], "the still portrait, in a hat and a jacket: %s" % [still.layer_paths(dressed)])
	H.choose(hers, "t_half")
	_ok(still.layer_paths(hers) == [DIR + "hsd_medium.glb", DIR + "master_bob.glb"], "the still portrait with the hair alone: %s" % [still.layer_paths(hers)])
	_ok(still._key(hers, false) != still._key(dressed, false), "two hairstyles of mods have one portrait")
	for t in [["the game's hairstyle", {"hair_part": "gone"}], ["a painted one", {"portrait": "kagari"}], ["the dog", {"head": "doge"}]]:
		_ok(not still._filmed(hers.merged(t[1], true)), "filmed: " + t[0])
	# a mod's hardsuit and the models of the picture are only named for it: reading one is the background's
	var cos: GDScript = load("res://scripts/cosmetics.gd")
	var suit := {"id": "t_suit", "name": "T", "slot": "hardsuit", "tier": "B", "models": {"female": DIR + "fu_cap.glb"}}
	_ok(cos._usable(suit), "the test's hardsuit")
	cos._items["t_suit"] = suit
	cos._opened.clear()
	H.choose(hers, "t_w")
	var suited: Dictionary = hers.merged({"cos": {"hardsuit": "t_suit"}})
	_ok(still.layer_paths(suited) == [at + "hsd_medium.glb", DIR + "fu_cap.glb"] and still._key(suited, false) != still._key(hers, false) and cos._opened.is_empty(), "the models of a portrait in a mod's hardsuit: %s, opened %s" % [still.layer_paths(suited), cos._opened.keys()])
	cos._items.erase("t_suit")

	# two hairstyles in one folder, each with its own colour, one of them with hat hair alone; and a hardsuit and a hat hair that can't be worn
	H._opened.clear()
	for f in [["hsd_bob.glb", DIR + "masks/apose_web_rigged_iris.png"], ["master_bob.glb", DIR + "master_pixie.glb"]]:
		held.append(load(f[1]).duplicate())
		held[-1].take_over_path(at + f[0])
	held.append(load("res://assets/wardrobe/hats/hat_boonie.glb").duplicate())
	held[-1].take_over_path("res://t_cap/master_cap.glb")
	H._styles.clear()
	H._read({"styles": {"t_w": it, "t_bob": it.merged({"like": "bob", "color": "#c0392b", "model": DIR + "master_bob.glb"}, true), "t_cap": it.merged({"pilots": "res://t_cap"}, true)}})
	_ok(H.ids(false) == ["t_w", "t_bob", "t_cap"], "two hairstyles in a folder, and hat hair alone: %s" % [H.ids(false)])
	var bob := {"body": "female", "refined": true}
	H.choose(bob, "t_bob")
	for t in [["#c0392b", ""], ["#c89a5a", "#c89a5a"]]:  # (the second is the other one's own colour)
		_on(bob.merged({"hair": t[0]}, true), H.model(bob, DIR + "master_bob.glb"))
		_ok(_p._path == at + "master_bob.glb" and _dyed(_p, t[1]), "the second hairstyle in a folder in %s" % t[0])
	_ok(H.model(bob, DIR + "master_medium.glb") == DIR + "master_medium.glb", "a hairstyle takes the other's pilot")
	_ok(still.layer_paths(bob) == [at + "hsd_bob.glb"], "a hardsuit nobody has opened yet: %s" % [still.layer_paths(bob)])
	var film: Control = await still._film(bob, false)  # (the first to open it)
	_ok(film != null and H._opened.get(at + "hsd_bob.glb") == false, "the portrait of a pilot whose hardsuit can't be read")
	if film != null:
		film.free()
	_ok(_on(bob, H.model(bob, DIR + "hsd_bob.glb")) != null and _p._path == DIR + "hsd_bob.glb", "a hardsuit that can't be worn")
	_ok(still.layer_paths(bob) == [DIR + "hsd_bob.glb", DIR + "master_bob.glb"], "the portrait then: %s" % [still.layer_paths(bob)])
	H.look_over()
	_ok(H._opened.get("res://t_cap/master_cap.glb") == false, "broken hat hair isn't looked over")
	_clear()


## Whether a pilot's hair is dyed this colour, "" for as painted.
func _dyed(p, col: String) -> bool:
	return H._hair(p.model).all(func(m):
		var sm := m.get_surface_override_material(0) as ShaderMaterial
		return sm == null if col == "" else sm != null and sm.get_shader_parameter("hair").is_equal_approx(Color(col)))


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
