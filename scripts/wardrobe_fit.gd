extends RefCounted
## Fitted Set 4 wardrobe. All positions are metres in the imported A-pose.
## Keep the pilot's original rig, materials, head, animation libraries and hair.
## Deform private mesh arrays only. A second pilot can wear a different cut.

const FROG := "frog2_rigged.glb"
const DOG := "doge_rigged.glb"
static var _garments := {}
static var _accessories := {}
static var _roots := {}

## Whether an item is made for a body ("female", "male"): a jacket by the cuts it has, clothes by their models, anything else by
## its "bodies" (left out: both).
static func fits(item: Dictionary, body: String) -> bool:
	if item.get("slot") in Set4Pilot.OUTFIT.COVERS:
		return item.models.has(body)
	if item.get("slot") == "jacket" and item.get("cuts") is Dictionary:
		return item.cuts.keys().any(func(k): return Set4Pilot.PREFIX[body].values().any(func(prefix): return k.begins_with(prefix)))
	return not item.get("bodies") is Array or body in item.bodies


## Who an item is for, at the COMMISSARY; "" for everyone.
static func made_for(item: Dictionary) -> String:
	var women := fits(item, "female")
	return "" if women == fits(item, "male") else ("For women. " if women else "For men. ")


## What an item does to the rest of the clothes; "" for a hat, a jacket ..
static func how_worn(item: Dictionary) -> String:
	if not item.get("slot") in Set4Pilot.OUTFIT.COVERS:
		return ""
	var open: Dictionary = item.under_jacket if item.slot == "hardsuit" else item.models if item.jackets else {}
	var closed: Array = item.models.keys().filter(func(body): return not open.has(body))
	return ("Replaces the casual clothes. " if item.slot == "outfit" else "Shows under a skirt or shorts. " if item.slot == "legwear" else "Replaces the hardsuit, in missions too. " if item.slot == "hardsuit" else "") + ("" if closed.is_empty() else "No jacket over it. " if closed.size() == item.models.size() else "No jacket over the %s's. " % ("woman" if closed[0] == "female" else "man"))


## The dog and the frog have the men's body, whatever the look says.
static func body_of(look: Dictionary) -> String:
	return "male" if str(look.get("body", "female")) == "male" or Chibi.head_of(look) in Set4Pilot.PETS else "female"


## The item a look wears in a slot, {} for none. The loadout is the account's, for every pilot it flies: an item that isn't
## made for this one's body stays in it, and isn't worn.
static func worn(look: Dictionary, slot: String) -> Dictionary:
	var slots = look.get("cos")
	if not slots is Dictionary or not slots.has(slot):
		return {}
	var item := Cosmetics.item(str(slots[slot]))
	return item if item.get("slot") == slot and fits(item, body_of(look)) else {}


static func jacket(look: Dictionary) -> Dictionary:
	var item := worn(look, "jacket")
	return item if item.get("cuts") is Dictionary else {}


static func _surface(dst: ArrayMesh, src: Mesh, i: int, arrays: Array, shapes: Array[Array] = []) -> void:
	var flags: int = src.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	dst.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, shapes, {}, flags)
	dst.surface_set_material(dst.get_surface_count() - 1, src.surface_get_material(i))


## Pet lenses sit further apart on the frog and closer together over the dog's
## muzzle. Wrap each rim in depth around the eye, curving the arms back around
## the temples. Apply the same map to the lens, rim and bridge surfaces.
static func _frames(v: Vector3, frog: bool) -> Vector3:
	var x := absf(v.x)
	var arm := smoothstep(0.0, 0.135, -v.z)
	var lens := smoothstep(0.0, 0.036, x)
	var xx := x + 0.028 * lens if frog else x * 0.80
	var seat := 0.130 if frog else 0.114
	xx = lerpf(xx, seat + (x - 0.151) * 0.65, arm)
	var y := (1.674 if frog else 1.706) + v.y * (0.89 if frog else 0.73)
	var z := (0.113 if frog else 0.123) + v.z * (1.09 if frog else 0.96)
	z -= (0.043 if frog else 0.053) * smoothstep(0.040, 0.143, x) * (1.0 - arm)
	var muzzle := 1.0 - smoothstep(0.025, 0.092, x)
	z += muzzle * smoothstep(0.0, 0.026, -v.y) * (0.028 if frog else 0.046)
	# Curve the tips back into the head behind the temples.
	xx -= (0.021 if frog else 0.018) * smoothstep(0.115, 0.169, -v.z)
	return Vector3(signf(v.x) * xx, y - 0.009 * arm, z)


## The loose ends of the boonie cord protruded through the scalp and ears.
## Tuck just that inner edge up inside the crown, keeping the brim intact.
static func tuck_cord(scene: Node3D) -> void:
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var dst := ArrayMesh.new()
		for i in part.mesh.get_surface_count():
			var arr := part.mesh.surface_get_arrays(i)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for j in vs.size():
				var v := vs[j]
				if v.y < 0.18 and Vector2(v.x, v.z).length() < 0.59:
					v.y = 0.18 + v.y * 0.06
					v.z -= 0.12 * smoothstep(0.12, 0.40, v.z)
					vs[j] = v
			arr[Mesh.ARRAY_VERTEX] = vs
			_surface(dst, part.mesh, i, arr)
		part.mesh = dst


## Roll the brim up over the frog's raised eyes. Expand the crown over the
## dog's ears, keeping its brim low enough to meet the fur.
static func _hat(v: Vector3, frog: bool, id: String) -> Vector3:
	if id in ["hat_ace", "hat_beret", "hat_pit", "hat_watch"]:
		# The new caps have fitted crowns and raised insignia. Lift the front
		# as one piece so the goggles, badges and ribs keep their proportions.
		var local := v - Vector3(0, 1.703, -0.041)
		var rise := smoothstep(-0.120, 0.088, local.z)
		if frog:
			local *= Vector3(0.91, 0.81, 0.86)
			local.y += 1.663 + 0.083 * rise
			local.z -= 0.024
		else:
			local *= Vector3(0.86, 0.86, 0.82)
			local.y += 1.713 + 0.043 * rise
			local.z -= 0.010
		return local
	var cowboy := id == "hat_cowboy"
	var q := v - Vector3(0.01, 1.703, -0.041)
	var brim := 1.0 - smoothstep(0.035, 0.100, q.y)
	var front := smoothstep(-0.035, 0.12, q.z)
	if frog:
		q *= Vector3(0.89, 0.78, 0.83)
		q.y += brim * (0.032 * front - 0.025 * (1.0 - front))
		q += Vector3(0, 1.697 if cowboy else 1.681, -0.044)
	else:
		q *= Vector3(0.85, 0.84, 0.82)
		q.y += 0.025 * brim * front
		q.x *= 1.0 + 0.08 * (1.0 - brim)
		q += Vector3(0, 1.735 if cowboy else 1.714, -0.012)
	return q


static func pet_accessory(p: Set4Pilot, item: Dictionary, seat := Transform3D.IDENTITY) -> bool:
	var file := p._path.get_file()
	if file not in [DOG, FROG]:
		return false
	var hat: bool = item.slot == "head"
	if hat and file == DOG:
		# Fold ear tips inside the crown. The dog keeps the full ear shape
		# in every look without a hat.
		for body: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
			if not body.skin or body.name.begins_with("jacket"):
				continue
			var folded := _blank(body.mesh)
			for i in body.mesh.get_surface_count():
				var a := body.mesh.surface_get_arrays(i)
				var points: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var was := points.duplicate()
				for j in points.size():
					var v := points[j]
					if v.y > 1.755:
						v.y = 1.755 + 0.32 * (v.y - 1.755)
						points[j] = v
				a[Mesh.ARRAY_VERTEX] = points
				_surface(folded, body.mesh, i, a, _shapes(folded, body.mesh, i, was, points))
			body.mesh = folded
	var key := file + str(item.id)
	var sk := p._sk
	var att := BoneAttachment3D.new()
	att.name = "HatAt" if hat else "EyesAt"
	att.bone_name = "Head"
	sk.add_child(att)
	if not _accessories.has(key):
		var scene := (load(item.model) as PackedScene).instantiate() as Node3D
		if item.id == "hat_boonie":
			tuck_cord(scene)
		var fitted := ArrayMesh.new()
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			var trans := seat * Set4Hat._in_model(part, scene)
			for i in part.mesh.get_surface_count():
				var arr := part.mesh.surface_get_arrays(i)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
				for j in vs.size():
					var v := trans * vs[j]
					vs[j] = _hat(v, file == FROG, item.id) if hat else _frames(v, file == FROG)
					ns[j] = (trans.basis.inverse().transposed() * ns[j]).normalized()
				arr[Mesh.ARRAY_VERTEX] = vs
				arr[Mesh.ARRAY_NORMAL] = ns
				_surface(fitted, part.mesh, i, arr)
		scene.free()
		_accessories[key] = fitted
	var mi := MeshInstance3D.new()
	mi.mesh = _accessories[key]
	mi.transform = (Set4Hat._in_model(sk, p.model) * sk.get_bone_global_rest(sk.find_bone("Head"))).affine_inverse()
	att.add_child(mi)
	return true


## Use the same A-pose shoulder, elbow and wrist landmarks as the skin.
## Preserve the hands, hem below the waistband, open front, and exposed neck.
static func _shape(v: Vector3, file: String, male: bool, cloth: bool) -> Vector3:
	var frog := file == FROG
	var dog := file == DOG
	var x := absf(v.x)
	var y := v.y
	var arm_x := (0.20 + (1.403 - y) * 0.423) if male else (0.167 + (1.403 - y) * 0.47)
	var arm := smoothstep(arm_x - 0.114, arm_x - 0.045, x)
	var chest := smoothstep(0.95, 1.14, y) * (1.0 - smoothstep(1.38, 1.51, y))
	var neck := smoothstep(1.37, 1.49, y) * (1.0 - smoothstep(0.09, 0.21, x))
	if cloth:
		# Shift sleeve centres with the shoulder before adding ease around
		# the bicep. Drop the frog's collar and open the dog's for its ruff.
		var delta := (-0.008 if frog else (0.018 if dog else 0.0)) * smoothstep(1.02, 1.43, y)
		var ease := 0.16 if frog or dog else 0.065
		var cuff := smoothstep(0.94, 1.07, y)
		v.x += signf(v.x) * (arm * (delta + (x - arm_x) * ease * cuff) + (1.0 - arm) * x * (0.035 + (0.19 if dog else 0.13 if frog else 0.0) * neck))
		v.z += (v.z + 0.015) * (0.04 + (0.11 if frog or dog else 0.0) * chest + 0.14 * neck)
		v.z -= 0.016 * chest if frog else 0.0
		v.y += 0.019 * arm * smoothstep(1.32, 1.47, y)
		v.y += (0.048 if dog else 0.002 if frog else 0.0) * smoothstep(1.08, 1.43, y)
		v.y -= (0.016 if frog else 0.012 if dog else 0.0) * neck
	else:
		var under := smoothstep(0.919, 1.004, y) * (1.0 - smoothstep(1.40 if not dog else 1.47, 1.495 if not dog else 1.565, y))
		var shoulder := smoothstep(1.20, 1.40, y) * smoothstep(0.072, 0.15, x)
		shoulder *= 1.0 - smoothstep(1.44 if not dog else 1.5, 1.51 if not dog else 1.55, y)
		under = maxf(under, shoulder)
		v.y -= 0.055 * shoulder
		var centre := arm_x + (-0.018 if frog else 0.022 if dog else 0.0) * smoothstep(1.02, 1.43, y)
		v.x -= signf(v.x) * under * lerpf(x * 0.105, (x - centre) * 0.52 + 0.023 * shoulder, arm)
		var front := smoothstep(0.0, 0.095, v.z) * (1.0 - smoothstep(0.045, 0.099, x))
		v.z = lerpf(v.z, -0.012, under * lerpf(0.22 - front * 0.14, 0.57, arm))
	return v


## A mesh with no surface yet, for a re-cut src: its blend shapes kept (Set4Face).
static func _blank(src: Mesh) -> ArrayMesh:
	var dst := ArrayMesh.new()
	var own := src as ArrayMesh
	if own != null:
		dst.blend_shape_mode = own.blend_shape_mode
		for k in own.get_blend_shape_count():
			dst.add_blend_shape(own.get_blend_shape_name(k))
	return dst


static func _tailor(src: Mesh, file: String, male: bool, cloth: bool) -> ArrayMesh:
	var dst := _blank(src)
	for i in src.get_surface_count():
		var arr := src.surface_get_arrays(i)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var was := vs.duplicate()
		for j in vs.size():
			if vs[j].y >= 0.92 and vs[j].y < 1.57:
				vs[j] = _shape(vs[j], file, male, cloth)
		arr[Mesh.ARRAY_VERTEX] = vs
		_surface(dst, src, i, arr, _shapes(dst, src, i, was, vs))
	return dst


## A surface's blend shapes for its re-cut self: NORMALIZED ones hold whole positions, so they move with the cut (RELATIVE
## ones hold only the difference).
static func _shapes(dst: ArrayMesh, src: Mesh, i: int, was: PackedVector3Array, now: PackedVector3Array) -> Array[Array]:
	if dst.get_blend_shape_count() == 0:
		return []
	var out := src.surface_get_blend_shape_arrays(i)
	if dst.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED:
		for a in out:
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for j in vs.size():
				vs[j] += now[j] - was[j]
			a[Mesh.ARRAY_VERTEX] = vs
	return out


## A jacket's cut for a pilot model's file: the longest its name begins with, else the men's for the dog and the frog; "" for none that
## can be worn.
static func cut_for(item: Dictionary, file: String) -> String:
	var cuts: Dictionary = item.get("cuts", {})
	var cut := ""
	for prefix: String in cuts:
		if file.begins_with(prefix) and prefix.length() > cut.length() and Cosmetics.opens(item, cuts[prefix]):
			cut = prefix
	for prefix in ["msm_", "m_"] if file in [DOG, FROG] else []:
		if cut == "" and cuts.has(prefix) and Cosmetics.opens(item, cuts[prefix]):
			cut = prefix
	return cut


static func dress(p: Set4Pilot, look: Dictionary) -> void:
	var item := jacket(look)
	if item.is_empty():
		return
	var file := p._path.get_file()
	var pet := file in [DOG, FROG]
	var cut := cut_for(item, file)
	if cut == "":
		return
	var male := p._male()
	var key := (file if pet else cut) + str(item.id)
	if not _garments.has(key):
		# The old male medium Sherpa includes stray gloves and belt strips.
		# Its catalogue cut uses the clean casual garment on the same rig.
		var src := (load(item.cuts[cut]) as PackedScene).instantiate()
		for m: MeshInstance3D in src.find_children("jacket*", "MeshInstance3D", true, false):
			# A "fitted" one was modelled over this body, so it's worn as made. The dog's and the frog's borrow the men's.
			_garments[key] = [m.mesh if is_same(item.get("fitted"), true) and not pet else _tailor(m.mesh, file, male, true), m.skin]
		src.free()
	if not _garments.has(key):
		push_error("Missing jacket mesh for " + key)
		return
	for m: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
		if m.skin and not m.name.begins_with("hair"):
			m.mesh = _tailor(m.mesh, file, male, false)
	var mi := MeshInstance3D.new()
	mi.name = "jacket_mesh"
	mi.mesh = _garments[key][0]
	mi.skin = _garments[key][1]
	p._sk.add_child(mi)
	mi.skeleton = NodePath("..")


## Make a narrow root layer from the hairstyle's actual tucked scalp. Reuse
## the skin weights so it follows the skull even when a figure scales its head.
static func roots(p: Set4Pilot) -> void:
	var file := p._path.get_file().get_basename()
	var style := file.get_slice("_", 1)
	if style not in ["pixie", "spiky", "sidepart", "medium", "bob", "ponytail", "messy"]:
		return
	var male := file.get_slice("_", 0) in ["m", "mhs", "msm", "mu", "flightm"]
	var col := Color(String(Set4Pilot.HAIR_HEX_M.get(style, Set4Pilot.HAIR_HEX[style]) if male else Set4Pilot.HAIR_HEX[style]))
	if style in ["pixie", "spiky", "sidepart", "medium"]:
		p.set_hair_tint(col)
	if not _roots.has(file):
		for m: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
			if not m.skin or m.name.begins_with("hair") or m.name.begins_with("suit"):
				continue
			var layer := ArrayMesh.new()
			for i in m.mesh.get_surface_count():
				if Set4Pilot._eye_part(m, i):  # (lashes reach the hairline)
					continue
				var arr := m.mesh.surface_get_arrays(i)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				var tris := PackedInt32Array()
				var border := 1.716 if male else 1.696
				if style == "pixie" or style == "bob":
					border = 1.655
				var mask := PackedColorArray()
				mask.resize(vs.size())
				mask.fill(Color.TRANSPARENT)
				for j in vs.size():
					var v := vs[j]
					if v.y < 1.585:
						continue
					# A continuous hairline across triangle boundaries. Offset
					# radially so coincident UV seam vertices stay together.
					var line := border - 0.028 * smoothstep(0.055, 0.138, absf(v.x))
					mask[j] = Color(1,1,1,clampf(0.5 + (v.y - line) * 9.0, 0.0, 1.0))
					vs[j] += (v - Vector3(0,1.63,-0.036)).normalized() * 0.0014
				for t in range(0, ix.size(), 3):
					if mask[ix[t]].a > 0.49 or mask[ix[t+1]].a > 0.49 or mask[ix[t+2]].a > 0.49:
						tris.append(ix[t])
						tris.append(ix[t+1])
						tris.append(ix[t+2])
				if tris.is_empty():
					continue
				arr[Mesh.ARRAY_COLOR] = mask
				arr[Mesh.ARRAY_VERTEX] = vs
				arr[Mesh.ARRAY_INDEX] = tris
				_surface(layer, m.mesh, i, arr)
				var mat := StandardMaterial3D.new()
				mat.vertex_color_use_as_albedo = true
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mat.alpha_scissor_threshold = 0.5
				mat.albedo_color = col.darkened(0.26)
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
				layer.surface_set_material(layer.get_surface_count()-1, mat)
			if layer.get_surface_count() > 0:
				_roots[file] = [layer, m.skin]
				break
	if _roots.has(file):
		var mi := MeshInstance3D.new()
		mi.name = "hair_roots"
		mi.mesh = _roots[file][0]
		mi.skin = _roots[file][1]
		p._sk.add_child(mi)
		mi.skeleton = NodePath("..")
