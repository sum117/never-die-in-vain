extends SceneTree
## A SET 4 PILOT'S OWN FACE SHAPES AND EYES (scripts/set4_face.gd; Set4Pilot.set_eyes, set_skin; wardrobe_fit.gd _tailor). The game
## has no model with them, so a shipped pilot is given some here: a copy of her body with the shapes blink and mouth_open, and
## an iris of its own.
##   godot --headless --audio-driver Dummy --path . -s tools/set4_face_test.gd
## Prints SET4 FACE lines and PASS or FAIL last; exit 1 on a failure.

const MODEL := "res://assets/pilots/set4/master_bob.glb"
var bad := 0
var n := 0


func _initialize() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	n += 1
	if not good:
		bad += 1
		print("SET4 FACE FAIL: ", what)


func _run() -> void:
	var S4: GDScript = load("res://scripts/set4_pilot.gd")
	var Face: GDScript = load("res://scripts/set4_face.gd")
	# a shipped pilot: no face of her own, nothing changed
	var plain = _pilot(S4)
	plain.set_eyes(Color.GREEN)
	plain.face_tick(0.1, true, false)
	_ok(plain._face == null, "a shipped pilot has a face of shapes")
	_ok(not plain._skin_mats().is_empty() and bool(plain._skin_mats()[0].get_shader_parameter("has_iris")), "a shipped pilot's eyes aren't coloured by the mask")
	# one with shapes, without and with a jacket
	for mode in [Mesh.BLEND_SHAPE_MODE_NORMALIZED, Mesh.BLEND_SHAPE_MODE_RELATIVE]:
		for cos in [{}, {"jacket": _jacket()}]:
			var what := "%s, %s" % ["normalized" if mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED else "relative", "a jacket" if cos else "no jacket"]
			var p = _pilot(S4)
			var body := _body(p)
			body.mesh = _with_shapes(body.mesh, mode)
			var iris := _iris(p)
			p.set_skin(Color("#8a5a3c"))
			p.set_eyes(Color.GREEN)
			p.wear({"body": "female", "cos": cos})
			_ok((p._sk.find_child("jacket_mesh", false, false) != null) == not cos.is_empty(), what + ": the jacket")
			var im := iris.get_active_material(0) as StandardMaterial3D
			_ok(im != null and im.albedo_color.is_equal_approx(Color.GREEN), what + ": the iris isn't in the eye colour")
			_ok(im != null and im.albedo_texture != null, what + ": the iris lost its texture")
			var am := body.mesh as ArrayMesh
			_ok(am.get_blend_shape_count() == 2, what + ": the shapes are gone")
			_ok(_moved(am) < 0.0001, what + ": a shape moves the body (%.4f m)" % _moved(am))
			var lid := 0.0
			var lid_min := 1.0
			var jaw := 0.0
			for k in 600:  # (10 s at 60)
				p.face_tick(1.0 / 60.0, k >= 300, false)
				if k == 299:
					_ok(body.get_blend_shape_value(1) == 0.0, what + ": the mouth moves in silence")
				lid = maxf(lid, body.get_blend_shape_value(0))
				lid_min = minf(lid_min, body.get_blend_shape_value(0))
				jaw = maxf(jaw, body.get_blend_shape_value(1))
			_ok(lid > 0.9 and lid_min == 0.0, what + ": no blink in 10 s (%.2f to %.2f)" % [lid_min, lid])
			_ok(jaw > 0.4 and jaw <= 1.0, what + ": the mouth opens to %.2f in talk" % jaw)
			for k in 60:
				p.face_tick(1.0 / 60.0, true, true)
			_ok(body.get_blend_shape_value(0) == 1.0 and body.get_blend_shape_value(1) == 0.0, what + ": the dead's eyes open or mouth moving")
	# blink, blink_l and blink_r on one mesh: blink alone, or the lids close twice over
	var three = _pilot(S4)
	var tb := _body(three)
	tb.mesh = _with_shapes(tb.mesh, Mesh.BLEND_SHAPE_MODE_NORMALIZED, ["Blink", "Blink_L", "Blink_R", "mouth_open"])
	_ok(Face.of(three.model)._lids == [[tb, 0]], "blink with blink_l and blink_r: all three move")
	tb.mesh = _with_shapes(tb.mesh, Mesh.BLEND_SHAPE_MODE_NORMALIZED, ["blink_l", "blink_r"])
	_ok(Face.of(three.model)._lids == [[tb, 0], [tb, 1]], "blink_l and blink_r alone don't move")
	# the dog under a hat: its ears folded in, its face kept
	for mode in [Mesh.BLEND_SHAPE_MODE_NORMALIZED, Mesh.BLEND_SHAPE_MODE_RELATIVE]:
		var dog = _pilot(S4, "res://assets/pilots/set4/doge_rigged.glb")
		var db := _body(dog)
		db.mesh = _with_shapes(db.mesh, mode)
		var ears := db.mesh.get_aabb().end.y
		dog.wear({"body": "doge", "cos": {"head": "hat_cowboy"}})
		_ok(db.mesh.get_aabb().end.y < ears - 0.01, "the dog's ears aren't folded under a hat")
		var kept: bool = (db.mesh as ArrayMesh).get_blend_shape_count() == 2
		_ok(kept and not Face.of(dog.model)._lids.is_empty(), "the dog's face is gone under a hat")
		_ok(not kept or _moved(db.mesh) < 0.0001, "the dog's blink moves its body under a hat")
	print("SET4 FACE %s: %d checks, %d bad" % ["FAIL" if bad else "PASS", n, bad])
	quit(1 if bad else 0)


func _pilot(S4: GDScript, model := MODEL):
	var p = S4.new()
	root.add_child(p)
	p.build(model)
	return p


func _body(p) -> MeshInstance3D:
	for mi: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
		if not mi.name.begins_with("hair"):
			return mi
	return null


## The first jacket of the catalogue cut for the female casual body.
func _jacket() -> String:
	var C: GDScript = load("res://scripts/cosmetics.gd")
	for it: Dictionary in C.items():
		var cuts: Dictionary = it.get("cuts", {})
		if it.get("slot") == "jacket" and cuts.has("master_") and ResourceLoader.exists(cuts["master_"]):
			return it.id
	return ""


## The mesh again with blink (the face down 1 cm) and mouth_open (the chin down 2 cm).
func _with_shapes(src: Mesh, mode: int, names := ["blink", "mouth_open"]) -> ArrayMesh:
	var out := ArrayMesh.new()
	out.blend_shape_mode = mode
	for k in names:
		out.add_blend_shape(k)
	for i in src.get_surface_count():
		var arr := src.surface_get_arrays(i)
		var shapes: Array[Array] = []
		for k in names:
			var d := [1.50, 0.02] if k == "mouth_open" else [1.58, 0.01]
			var s := []
			s.resize(Mesh.ARRAY_MAX)
			var vs: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			for v in vs.size():
				var by := Vector3(0, -d[1], 0) if vs[v].y > d[0] else Vector3.ZERO
				vs[v] = by if mode == Mesh.BLEND_SHAPE_MODE_RELATIVE else vs[v] + by
			s[Mesh.ARRAY_VERTEX] = vs
			for at in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]:
				s[at] = arr[at]
			shapes.append(s)
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, shapes)
		out.surface_set_material(i, src.surface_get_material(i))
	return out


## How far the blink moves the chest: nothing below the face may move, jacket or not.
func _moved(am: ArrayMesh) -> float:
	var base: PackedVector3Array = am.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var sh: PackedVector3Array = am.surface_get_blend_shape_arrays(0)[0][Mesh.ARRAY_VERTEX]
	var far := 0.0
	for v in base.size():
		if base[v].y < 1.45:
			far = maxf(far, sh[v].length() if am.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE else sh[v].distance_to(base[v]))
	return far


func _iris(p) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "face"
	mi.mesh = QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.resource_name = "iris"
	m.albedo_texture = PlaceholderTexture2D.new()
	(mi.mesh as QuadMesh).material = m
	p.model.add_child(mi)
	return mi
