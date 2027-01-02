class_name Set4Hat
extends RefCounted
## HATS ON THE SET 4 PILOTS (the Developer 2026-11-03: "I need more goodies, can you try some hats ... Beanies, caps of
## various brands, cowboy hat etc"; "create a layer system so they slot over the baldos hair"; "id make the hats
## generously proportioned and thick"; then, of the first cut, sized off each head and hair: "the alignment is all over
## the place", "different sizes etc", "bald hair is gonna be required, make a generic hat layer that sits a few mm over
## the bald hair that can be used for all other hat meshes"):
##
##   * under ANY hat every pilot wears its body's hat hair (<prefix>cap.glb, the smooth scalp in the hair colour):
##     Set4Pilot.path_for;
##   * over that, THE HAT LAYER: a shell a few mm over the hat hair, per body (tools/blender/hat_base.py:
##     assets/wardrobe/hats/base/, hat_bases.json its middle, size and rim);
##   * each hat is fitted ONCE to the reference body's layer (master_, tools/blender/hat_fit.py: made to hold it, then
##     checked front / side / back): assets/wardrobe/hats/hat_fits.json {scale, sy, up, fwd, pitch} (a mod's hat: a "fit" on its wardrobe item, Set4Hat.fit_of);
##   * worn, that fit is carried to the body's own layer (its middle, scaled by the two layers' sizes) and hung on the
##     Head bone: one fixed size and seat per hat, the same on every pilot.
## A hat is a wardrobe item in the "head" slot (data/wardrobe.json "model": its GLB, tools/blender/hat_prep.py).
##
## EYEWEAR (the Developer 2026-11-03: "build a basic glasses model that can be used as the blueprint for other models
## size/rigging wise"): an "eyes" slot item, rigid on the Head bone too. Every pair is built round the reference face
## with its origin at the bridge (tools/blender/glasses_from_meshy.py: a Meshy pair split off a Meshy head, assets/wardrobe/eyes/glasses_plain.glb, and
## its .blend with the head to model new pairs over); worn, it is put on this body's bridge and scaled to its ears'
## spread and depth (tools/blender/face_points.py: face_points.json, per body, off its iris mask).

const FITS := "res://assets/wardrobe/hats/hat_fits.json"
const FACES := "res://assets/wardrobe/eyes/face_points.json"
const BASES := "res://assets/wardrobe/hats/base/hat_bases.json"
const REF := "master_"

static var _fits := {}
static var _bases := {}
static var _faces := {}


## The hat a look wears: its wardrobe item, or {} none.
static func of(look: Dictionary) -> Dictionary:
	var it: Dictionary = Set4Pilot.FIT.worn(look, "head")
	return it if it.has("model") and Cosmetics.opens(it, it.model) else {}


## Whether a look goes to hat hair: under any hat, every style (the hat layer is fitted over the hat hair).
static func hides_hair(look: Dictionary, _style: String) -> bool:
	return not of(look).is_empty()


static func _json(path: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}


## A node's transform in the model's frame (the model need not be in the tree yet).
static func _in_model(n: Node3D, model: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != null and n != model:
		t = n.transform * t
		n = n.get_parent() as Node3D
	return t


## The body's hat layer, by its model file's prefix (the named cast's own models: the reference's).
static func _base(path: String) -> Dictionary:
	var f := path.get_file().replace("msf_", "hsd_").replace("msm_", "mhs_").replace("flightf_", "hsd_").replace("flightm_", "mhs_")
	var best := ""
	for pre in _bases:
		if f.begins_with(String(pre)) and String(pre).length() > best.length():
			best = String(pre)
	return _bases.get(best if best != "" else REF, {})


## The hat's seat in the reference model's frame (y up, z her front): as tools/blender/hat_fit.py places it.
static func _seat(f: Dictionary, base: Dictionary) -> Transform3D:
	var p := deg_to_rad(float(f["pitch"]))
	var fr := Vector3(base["front"][0], base["front"][1], base["front"][2])
	var a := fr + Vector3(0, -sin(p), -cos(p)) * float(base["size"][2]) * 0.5 + Vector3(0, float(f["up"]), float(f["fwd"]))
	var s := float(f["scale"])
	return Transform3D(Basis(Vector3.RIGHT, -p).scaled(Vector3(s, s * float(f.get("sy", 1.0)), s)), a)


## The fit a hat is worn with: its item's own "fit" {scale, sy, up, fwd, pitch} (a mod's hat: it travels with the item,
## data/wardrobe.json), over the model's entry in hat_fits.json (the built-in hats; a "fit" names only the keys it changes).
## {} = no usable fit (scale, up, fwd and pitch all numbers needed): the hat is not drawn.
static func fit_of(it: Dictionary) -> Dictionary:
	if _fits.is_empty():
		_fits = _json(FITS)
		_bases = _json(BASES)
	var f: Dictionary = (_fits.get(String(it.get("model", "")).get_file().get_basename().trim_prefix("hat_"), {}) as Dictionary).duplicate()
	var own = it.get("fit", null)
	if own is Dictionary:
		for k in own:
			if String(k) in ["scale", "sy", "up", "fwd", "pitch"] and (own[k] is float or own[k] is int):
				f[String(k)] = float(own[k])
	for k in ["scale", "up", "fwd", "pitch"]:
		if not (f.get(k) is float or f.get(k) is int):
			return {}
	return f


## Puts the look's hat on (or takes it off): its fixed fit, carried to this body's layer, on the Head bone.
static func wear(p: Set4Pilot, look: Dictionary) -> void:
	var old := p._sk.get_node_or_null("HatAt")
	if old != null:
		old.queue_free()
	var it := of(look)
	if it.is_empty() or not ResourceLoader.exists(String(it["model"])):
		return
	if _fits.is_empty():
		_fits = _json(FITS)
		_bases = _json(BASES)
	var f := fit_of(it)
	var ref: Dictionary = _bases.get(REF, {})
	var mine := _base(p._path)
	if f.is_empty() or ref.is_empty() or mine.is_empty():
		return
	if Set4Pilot.FIT.pet_accessory(p, it, _seat(f, ref)):
		return
	# the reference layer onto this body's: its middle, its size (across and along: a head is scaled, not stretched)
	var rc := Vector3(ref["centre"][0], ref["centre"][1], ref["centre"][2])
	var mc := Vector3(mine["centre"][0], mine["centre"][1], mine["centre"][2])
	var k := (float(mine["size"][0]) / float(ref["size"][0]) + float(mine["size"][2]) / float(ref["size"][2])) * 0.5
	var carry := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), mc) * Transform3D(Basis.IDENTITY, -rc)
	var hb := p._sk.find_bone("Head")
	var att := BoneAttachment3D.new()
	att.name = "HatAt"
	att.bone_name = "Head"
	p._sk.add_child(att)
	var head := _in_model(p._sk, p.model) * p._sk.get_bone_global_rest(hb)
	var hat := (load(String(it["model"])) as PackedScene).instantiate() as Node3D
	if it.id == "hat_boonie":
		Set4Pilot.FIT.tuck_cord(hat)
	hat.transform = head.affine_inverse() * carry * _seat(f, ref)
	att.add_child(hat)


## A hat model not from the wardrobe (the funeral's steel helmets and peaked caps: FuneralFigure), on its own fit as wear().
static func wear_model(p: Set4Pilot, model: String) -> void:
	if not ResourceLoader.exists(model):
		return
	if _fits.is_empty():
		_fits = _json(FITS)
		_bases = _json(BASES)
	var f: Dictionary = _fits.get(model.get_file().get_basename().trim_prefix("hat_"), {})
	var ref: Dictionary = _bases.get(REF, {})
	var mine := _base(p._path)
	if f.is_empty() or ref.is_empty() or mine.is_empty():
		return
	var rc := Vector3(ref["centre"][0], ref["centre"][1], ref["centre"][2])
	var mc := Vector3(mine["centre"][0], mine["centre"][1], mine["centre"][2])
	var k := (float(mine["size"][0]) / float(ref["size"][0]) + float(mine["size"][2]) / float(ref["size"][2])) * 0.5
	var carry := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), mc) * Transform3D(Basis.IDENTITY, -rc)
	var hb := p._sk.find_bone("Head")
	var att := BoneAttachment3D.new()
	att.name = "HatAt"
	att.bone_name = "Head"
	p._sk.add_child(att)
	var head := _in_model(p._sk, p.model) * p._sk.get_bone_global_rest(hb)
	var hat := (load(model) as PackedScene).instantiate() as Node3D
	hat.transform = head.affine_inverse() * carry * _seat(f, ref)
	att.add_child(hat)


## The body's face points, by its model file's prefix ({} for a model with none: the named cast's own, the pets).
static func _face(path: String) -> Dictionary:
	var f := path.get_file().replace("msf_", "hsd_").replace("msm_", "mhs_").replace("flightf_", "hsd_").replace("flightm_", "mhs_")
	var best := ""
	for pre in _faces:
		if f.begins_with(String(pre)) and String(pre).length() > best.length():
			best = String(pre)
	return _faces.get(best, {})


static func _v(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


## Puts the look's eyewear on (or takes it off): its bridge on this face's, sized to its ears, on the Head bone.
static func wear_eyes(p: Set4Pilot, look: Dictionary) -> void:
	var old := p._sk.get_node_or_null("EyesAt")
	if old != null:
		old.queue_free()
	var it: Dictionary = Set4Pilot.FIT.worn(look, "eyes")
	if not it.has("model") or not Cosmetics.opens(it, it.model):
		return
	if Set4Pilot.FIT.pet_accessory(p, it):
		return
	if _faces.is_empty():
		_faces = _json(FACES)
	var ref: Dictionary = _faces.get(REF, {})
	var mine := _face(p._path)
	if ref.is_empty() or mine.is_empty():
		return
	var spread := func(fp: Dictionary) -> float: return _v(fp["ear_l"]).x - _v(fp["ear_r"]).x
	var depth := func(fp: Dictionary) -> float: return _v(fp["bridge"]).z - (_v(fp["ear_l"]).z + _v(fp["ear_r"]).z) * 0.5
	var sx: float = spread.call(mine) / spread.call(ref)
	var sz: float = depth.call(mine) / depth.call(ref)
	# The reference plane is at the iris. Clear the nose as well, while
	# keeping the tips of the arms seated at the ears.
	var bridge := _v(mine["bridge"])
	var extra := 0.011 if it.id == "eye_glasses" else 0.008
	bridge.z += extra
	var on := Transform3D(Basis.IDENTITY.scaled(Vector3(sx, (sx + sz) * 0.5, sz + extra / depth.call(ref))), bridge)
	var att := BoneAttachment3D.new()
	att.name = "EyesAt"
	att.bone_name = "Head"
	p._sk.add_child(att)
	var head := _in_model(p._sk, p.model) * p._sk.get_bone_global_rest(p._sk.find_bone("Head"))
	var pair := (load(String(it["model"])) as PackedScene).instantiate() as Node3D
	pair.transform = head.affine_inverse() * on
	att.add_child(pair)
