extends RefCounted
## HAIRSTYLES FROM MODS (data/hairstyles.json, which a mod patches: docs/MODDING.md "Pilot hairstyles"). Each of the game's own is a whole
## pilot model; a mod's is the hair alone. The pilot wears the model of the hairstyle it is "like" (Set4Pilot.path_for), so the
## head, the hat hair, the glasses, the eyes, the jackets and the portrait are that one's, and the mod's hair takes the place of its hair.
## The look keeps both: "set4_hair" the game's, "hair_part" the mod's id. A machine without the mod doesn't know the id and draws
## the game's: only how this machine draws the pilots, so the file isn't in the gameplay key (Mods.LOCAL_ONLY).
## Or a mod brings whole pilots with the hair on ("pilots"), for hair that needs a head of its own: the folder with them, each under the
## name of the game's file it's worn in the place of (model).

const PATH := "res://data/hairstyles.json"
const KEYS := ["name", "body", "model", "pilots", "like", "color", "ears"]
## The ears (left, right) of the game's casual pilots, over which a mod's hair is made, as its face_points.json has them for the
## eyewear. On another body the hair goes from these to that one's ears, then by its "heads" entry. (Not read from that file: a
## mod with bodies of its own puts its own there.)
const EARS := {
	"female": [Vector3(0.1438, 1.5926, -0.0567), Vector3(-0.1439, 1.5959, -0.0609)],
	"male": [Vector3(0.1434, 1.6102, -0.0512), Vector3(-0.1432, 1.6052, -0.0510)]}
## The game's own "heads" (the file the game ships holds these): what stays when a mod's is wrong.
const HEADS := {"hsd_": [0.97, Vector3(0, -0.005, -0.004)], "mhs_": [0.97, Vector3(0, -0.005, 0.01)], "msf_": [1.07, Vector3(0, -0.005, 0.004)],
	"msm_": [1.04, Vector3(0, 0, 0.016)], "flightf_": [1.12, Vector3(0, 0, -0.01)], "flightm_": [1.04, Vector3(0, 0, 0.016)],
	"fu_": [1.07, Vector3(0, -0.005, 0)], "mu_": [1.1, Vector3(0, -0.005, 0)]}

static var _styles := {}  # id -> the mod's entry, checked, with its "id" and its "ears" two Vector3
static var _heads := HEADS.duplicate()  # the start of a model's file name -> [scale, move], the "heads" of the file
static var _loaded := false
static var _meshes := {}
static var _opened := {}  # a mod's whole pilot's path -> whether it can be worn


## The ids for a body, in the order the creator lists them.
static func ids(male: bool) -> Array:
	_load()
	return _styles.keys().filter(func(id): return _styles[id].body == _body(male))


static func names(male: bool) -> Array:
	return ids(male).map(func(id): return _styles[id].name)


## The mod's hairstyle a look wears, {} for none (one of the game's own, a mod that isn't here, or another body's).
static func of(look: Dictionary) -> Dictionary:
	if not look.has("hair_part"):
		return {}
	_load()
	var part: Dictionary = _styles.get(str(look["hair_part"]), {})
	return part if part.get("body") == _body(String(look.get("body", "female")) == "male") else {}


static func choose(look: Dictionary, id: String) -> void:
	look["hair_part"] = id
	look["set4_hair"] = _styles[id].like
	look["hair"] = _styles[id].color


## The model a pilot with this look is built from, for one of the game's: the mod's whole pilot of the same name, where it has one. Only
## for this machine: look["set4"], which the others get too, stays the game's path.
static func model(look: Dictionary, path: String) -> String:
	var part := of(look)
	if part.get("pilots", "") == "" or not path.begins_with(Set4Pilot.DIR) or not path.get_file() in _files(part):
		return path
	var own: String = part.pilots + path.get_file()
	return own if _opened.get(own, true) and ResourceLoader.exists(own, "PackedScene") else path


## A hairstyle whose whole pilot a model is, {} for any other model. (Two may share a file: what's in the look is of().)
static func whole(path: String) -> Dictionary:
	_load()
	for id in _styles:
		if _styles[id].pilots != "" and _styles[id].pilots == path.get_base_dir() + "/" and path.get_file() in _files(_styles[id]):
			return _styles[id]
	return {}


## Whether a pilot can be built from a mod's whole one. Seen when it's first worn, as _made.
static func stands(path: String) -> bool:
	if not _opened.has(path):
		var ps := load(path) as PackedScene
		var n := ps.instantiate() if ps != null and ps.can_instantiate() else null
		var sk: Array = n.find_children("*", "Skeleton3D", true, false) if n is Node3D else []
		_opened[path] = not sk.is_empty() and sk[0].find_bone("Head") >= 0
		if n != null:
			n.free()
		if not _opened[path]:
			var part := whole(path)
			_note(part.id, part, "pilots", "%s can't be read, or has no skeleton with a bone \"Head\": not worn" % path.left(120), path)
	return _opened[path]


## Puts the look's hairstyle on, in the place of the model's own hair, on the Head bone (the roots' colour on the scalp stays).
## Not on a model whose hair isn't the one it's like: the hat hair, the named cast, the pets. A mod's whole pilot has it, and is only dyed.
static func wear(p: Set4Pilot, look: Dictionary) -> void:
	var part := of(look)
	if part.is_empty():
		return
	var col := Chibi._col(look.get("hair"), Color(part.color))
	var dyed := not Set4Pilot.same_hair(col, Color(part.color))
	if not whole(p._path).is_empty():
		if dyed:
			p.dye(col, p.model)
		return
	if part.model == "" or not p._path.get_file().get_basename().ends_with("_" + part.like):
		return
	var own := _hair(p.model)
	var made := _made(part)
	if own.is_empty() or made.is_empty():
		return
	var carry := _carry(part, p._path)
	var head := Set4Hat._in_model(p._sk, p.model) * p._sk.get_bone_global_rest(p._sk.find_bone("Head"))
	for mi in own:
		mi.visible = false
	var att := BoneAttachment3D.new()
	att.name = "HairAt"
	att.bone_name = "Head"
	p._sk.add_child(att)
	for m: Array in made:
		var mi := MeshInstance3D.new()
		mi.name = "hair_part_%d" % att.get_child_count()  # (each its own: a second of the same name gets one that set_hair_tint passes over)
		mi.mesh = m[0]
		mi.transform = head.affine_inverse() * carry * m[1]
		att.add_child(mi)
	if dyed:
		p.dye(col, att)


## A hairstyle's meshes, each [mesh, where it is in the file]; kept once worn (a base full of it reads it once). The model is opened for it,
## and its pictures with it. [] with no hair in it, said once.
static func _made(part: Dictionary) -> Array:
	if not _meshes.has(part.id):
		var ps := load(part.model) as PackedScene
		var src := ps.instantiate() if ps != null and ps.can_instantiate() else null
		_meshes[part.id] = _hair(src).map(func(h): return [h.mesh, Set4Hat._in_model(h, src)]) if src is Node3D else []
		if src != null:
			src.free()
		if _meshes[part.id].is_empty():
			_note(part.id, part, "model", "%s has no mesh named \"hair..\": \"%s\" worn" % [str(part.model).left(120), part.like], part.model)
	return _meshes[part.id]


static func _hair(model: Node3D) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for mi: MeshInstance3D in model.find_children("hair*", "MeshInstance3D", true, false):
		if mi.mesh != null and mi.name != "hair_roots":
			out.append(mi)
	return out


## From the head a hairstyle was made over to the one of a model: ear to ear, and what its "heads" entry adds to that.
static func _carry(part: Dictionary, path: String) -> Transform3D:
	if Set4Hat._faces.is_empty():
		Set4Hat._faces = Set4Hat._json(Set4Hat.FACES)
	var face: Dictionary = Set4Hat._face(path)
	var to := _ears([face.get("ear_l"), face.get("ear_r")])
	if to.is_empty():
		to = EARS[part.body]
	var fit: Array = _heads.get(path.get_file().get_slice("_", 0) + "_", [1.0, Vector3.ZERO])
	var k: float = (to[0].x - to[1].x) / (part.ears[0].x - part.ears[1].x) * fit[0]
	return Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), (to[0] + to[1]) * 0.5 + fit[1] - (part.ears[0] + part.ears[1]) * 0.5 * k)


static func _body(male: bool) -> String:
	return "male" if male else "female"


# --- the file ---

static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_read(Mods.read_json(PATH))


static func _read(d) -> void:
	var styles = d.get("styles") if d is Dictionary else null
	if not styles is Dictionary:
		_note("styles", null, "", "must be an object: no hairstyle added")
		return
	for id in styles:
		var it = styles[id]
		if _usable(id, it):
			_styles[id] = {"id": id, "name": it.name, "body": it.body, "model": it.get("model", ""), "pilots": it.get("pilots", ""), "like": it.like, "color": it.color, "ears": it.ears}
	var heads = d.get("heads", {})
	if not heads is Dictionary:
		_note("heads", null, "", "must be an object: the game's own used")
		return
	for k in heads:
		var h = heads[k]
		var move = _point(h.get("move")) if h is Dictionary else null
		if move == null or not h.get("scale") is float or not (h.scale >= 0.1 and h.scale <= 10.0):
			_note("heads", heads, k, "\"%s\" must be {\"scale\": 0.1 to 10, \"move\": [x, y, z]}: the game's own used" % String(k).left(60))
		else:
			_heads[k] = [h.scale, move]


## Whether the game can use a mod's entry. What it can do without is put right in it; a mod's mistakes are each said in the log and
## on the MODS page.
static func _usable(id: String, it) -> bool:
	if not it is Dictionary:
		return _note(id, it, "", "must be an object: left out")
	for k in it:
		if not k in KEYS and not String(k).begins_with("_"):
			_note(id, it, k, "has no \"%s\": not used" % String(k).left(60))
	if not it.get("name") is String or it.name.strip_edges() == "":
		return _note(id, it, "name", "needs a \"name\", in text: left out")
	if not it.get("body") is String or not EARS.has(it.body):
		return _note(id, it, "body", "needs a \"body\", \"female\" or \"male\": left out")
	var game := Set4Pilot.hairs(it.body == "male")
	if not it.get("like") is String or not it.like in game:
		return _note(id, it, "like", "needs a \"like\", one of %s: left out" % ", ".join(game))
	if it.has("pilots") and not _has_pilot(it):
		_note(id, it, "pilots", "\"pilots\": %s has none of %s: %s" % [str(it.pilots).left(120), ", ".join(_files(it)), "not used" if it.has("model") else "left out"])
		if not it.has("model"):
			return false
		it.erase("pilots")
	if it.has("model") or not it.has("pilots"):
		if not it.get("model") is String or not ResourceLoader.exists(it.model, "PackedScene"):
			_note(id, it, "model", "\"model\": %s isn't there: %s" % [str(it.get("model")).left(120), "not used" if it.has("pilots") else "left out"], str(it.get("model")))
			if not it.has("pilots"):
				return false
			it.erase("model")
	if not it.get("color") is String or not Color.html_is_valid(it.color):
		if it.has("color"):
			_note(id, it, "color", "\"color\" must be a colour like \"#3b2a22\": the colour of \"%s\" used" % it.like)
		it.color = Set4Pilot.hair_hex(it.like, it.body == "male")
	var ears := _ears(it.get("ears"))
	if it.has("ears") and ears.is_empty():
		_note(id, it, "ears", "\"ears\" must be [[x, y, z], [x, y, z]], the left ear and the right: the ears of the game's casual pilot used")
	it.ears = EARS[it.body] if ears.is_empty() else ears
	return true


## Whether a mod's entry has a folder with a whole pilot in it, one that its hairstyle can be worn on. Its name then ends in "/".
static func _has_pilot(it: Dictionary) -> bool:
	if not it.pilots is String or it.pilots.strip_edges() == "":
		return false
	it.pilots = it.pilots.trim_suffix("/") + "/"
	return it.pilots != Set4Pilot.DIR and _files(it).any(func(f): return ResourceLoader.exists(it.pilots + f, "PackedScene"))


## The names of the game's files that a mod's whole pilots can stand in for, one for each outfit: with the hairstyle it is like, and the hat hair.
static func _files(it: Dictionary) -> Array:
	var pres: Array = Set4Pilot.PREFIX[it.body].values()
	return pres.map(func(pre): return pre + it.like + ".glb") + pres.map(func(pre): return pre + "cap.glb")


## Opens every model the mods bring, for the MODS page (Mods.look_over). One nobody wears yet isn't kept.
static func look_over() -> void:
	_load()
	for id in _styles:
		if _styles[id].model != "" and not _meshes.has(id) and not _made(_styles[id]).is_empty():
			_meshes.erase(id)
		for f in _files(_styles[id]) if _styles[id].pilots != "" else []:
			if ResourceLoader.exists(_styles[id].pilots + f, "PackedScene"):
				stands(_styles[id].pilots + f)


## Two points, the left ear (+x) and the right, [] for anything else.
static func _ears(v) -> Array:
	var l = _point(v[0]) if v is Array and v.size() == 2 else null
	var r = _point(v[1]) if l != null else null
	return [l, r] if r != null and l.x - r.x > 0.01 else []


## A point, null for anything else and for one more than 10 m away.
static func _point(v):
	var p := Vector3(v[0], v[1], v[2]) if v is Array and v.size() == 3 and v.all(func(x): return x is float) else Vector3.INF
	return p if p.length() < 10.0 else null


## Said of an entry (or "styles", "heads") and, where the file has it, of the key in it: that one's mod is named.
static func _note(id: String, it, key: String, s: String, model := "") -> bool:
	var text := "%s %s" % [id.left(60), s]
	print("HAIRSTYLES: ", text)
	Mods.problem_in(PATH, text, id + "." + key if it is Dictionary and it.has(key) else id, model)
	return false
