extends RefCounted
## CLOTHES FROM MODS (the slots "outfit", "top", "bottom", "legwear", "shoes" and "hardsuit" of data/wardrobe.json, docs/MODDING.md "Pilot
## outfits"): a hardsuit in the place of the game's, wherever that is worn, and the others in the place of the casual clothes, about the base.
## The pilot wears the same model as ever, so the head, the hair, the hats and the clips are that one's: the parts of its body an item "covers"
## are left out, and the item's meshes go on its skeleton by the names of the bones.
## Only ever on the casual and the hardsuit models: the uniforms, the dog, the frog and the named cast stay as they are.

## The parts of a body, each by how the names of its bones begin.
const PARTS := {"neck": ["neck_"], "torso": ["spine_", "clavicle_"], "arms": ["upperarm_", "lowerarm_"],
	"hands": ["hand_", "thumb_", "index_", "middle_", "ring_", "pinky_"], "hips": ["pelvis"], "legs": ["thigh_", "calf_"], "feet": ["foot_", "ball_"]}
## The casual clothes don't end where the bones do, but each of their edges is level. Heights on the models (m): the top of the boots, the
## waist of the trousers, and the collar at the nape (behind the middle of the neck: the chin is in front).
const BOOTS := 0.254
const WAIST := {"female": 1.087, "male": 1.045}
const COLLAR := 1.505
## The slots, and what an item of each covers if it doesn't say.
const COVERS := {"outfit": ["neck", "torso", "arms", "hips", "legs", "feet"], "top": ["neck", "torso", "arms"], "bottom": ["hips", "legs"],
	"shoes": ["feet"], "legwear": ["legs", "feet"], "hardsuit": []}  # (the hardsuit takes the place of the whole suit: _wear_suit)

static var _bones := {}  # a body -> the names of its casual pilots' bones
static var _bodies := {}  # [a mesh, the parts left out of it, the height of the waist] -> [what's left, its surfaces' places in the mesh]


## Puts the look's clothes on, and says whether a jacket goes over them. An outfit leaves no room for an item that covers one of the same
## parts. Legwear is worn on the legs that a skirt or shorts bring, never under trousers, and covers only skin.
static func wear(p: Set4Pilot, look: Dictionary) -> bool:
	var body := Set4Pilot.FIT.body_of(look)
	var jackets := true
	if not p._path.get_file().begins_with(Set4Pilot.PREFIX[body].casual):
		return _wear_suit(p, look)
	var casual := p.model.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.skin != null and not m.name.begins_with("hair"))
	var gone := []  # what the items leave out of the casual body, in one cut: a triangle between two of them would stay in each
	var skin := []  # what the legwear goes on: the bare legs of the bottom, the ankles of the shoes
	var legs := false
	var full := []
	for slot: String in COVERS:
		var item := Set4Pilot.FIT.worn(look, slot)
		if slot == "hardsuit" or item.is_empty() or item.covers.any(func(part): return part in full) or slot == "legwear" and not legs:
			continue
		if not Cosmetics.opens(item, "models", body):
			continue
		var ps := load(item.models[body]) as PackedScene
		if slot == "legwear":
			for m: MeshInstance3D in skin:
				_leave_out(m, p._sk, item.covers, WAIST[body])
		else:
			gone += item.covers
		var bare := _put(p, ps).filter(func(m): return m.name.begins_with("skin"))
		if slot in ["bottom", "shoes"]:
			skin.append_array(bare)
			legs = legs or slot == "bottom" and not bare.is_empty()
		jackets = jackets and item.jackets
		if slot == "outfit":
			full = item.covers
	if not gone.is_empty():
		for m: MeshInstance3D in casual:
			_leave_out(m, p._sk, PARTS.keys().filter(func(part): return part in gone), WAIST[body])
	return jackets


## A mod's hardsuit in the place of the game's: that one's mesh isn't drawn, and a model in one piece with its head (the slimmer suit under a
## jacket) is cut off at the collar.
static func _wear_suit(p: Set4Pilot, look: Dictionary) -> bool:
	var path := suit(look, p._path)
	if path == "":
		return true
	var ps := load(path) as PackedScene
	var body := p.model.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.skin != null and not m.name.begins_with("hair"))
	var own := body.filter(func(m): return m.name.begins_with("suit"))
	for m: MeshInstance3D in own:
		m.hide()
	if own.is_empty():
		for m: MeshInstance3D in body:
			_leave_out(m, p._sk, PARTS.keys(), WAIST[Set4Pilot.FIT.body_of(look)])
	var put := _put(p, ps)
	var mask := Mods.picture(hardsuit(look).get("suit_mask", {}).get(Set4Pilot.FIT.body_of(look), ""))
	p.slot_suit = [] if mask == null else [_surfaces(put), mask]
	if mask != null and p.trim != null:
		Set4Pilot._paint_suit(p.slot_suit[0], mask, p.trim, true)
	return jacket_over(look, p._path.get_file())


## The mod's hardsuit a look wears, {} for none; one whose model can't be worn is none, and the pilot has the game's.
static func hardsuit(look: Dictionary) -> Dictionary:
	var item := Set4Pilot.FIT.worn(look, "hardsuit")
	return item if not item.is_empty() and Cosmetics.opens(item, "models", Set4Pilot.FIT.body_of(look)) else {}


## Whether the look has a jacket that goes over its hardsuit on this model's file. What isn't worn isn't opened: no suit for a look without a
## jacket, no jacket for a suit that takes none, and no suit for under a jacket without a cut for the model.
static func jacket_over(look: Dictionary, file: String) -> bool:
	if Set4Pilot.FIT.jacket(look).is_empty():
		return false
	var item := hardsuit(look)
	var body := Set4Pilot.FIT.body_of(look)
	if not item.is_empty() and not takes_jacket(item, body):
		return false
	return Set4Pilot.FIT.cut_for(Set4Pilot.FIT.jacket(look), file) != "" and (item.is_empty() or under_jacket(item, body) != "")


## Whether a jacket goes over an item, as it says; a hardsuit that doesn't say takes one where it has a model for under it.
static func takes_jacket(item: Dictionary, body: String) -> bool:
	return item.jackets if item.has("jackets") else item.under_jacket.has(body)


## The model of a mod's hardsuit under a jacket, "" if none goes over it. One that can't be worn is as one that isn't there.
static func under_jacket(item: Dictionary, body: String) -> String:
	if takes_jacket(item, body) and item.under_jacket.has(body) and Cosmetics.opens(item, "under_jacket", body):
		return item.under_jacket[body]
	return item.models[body] if item.get("jackets", false) else ""


## The model of the mod's hardsuit that a look wears on one of the game's hardsuit models, "" for none. On the slimmer one, which the game
## takes under a jacket (Set4Pilot.path_for), it's the item's own for there, if it has one.
static func suit(look: Dictionary, path: String) -> String:
	var body := Set4Pilot.FIT.body_of(look)
	var slim := path.get_file().begins_with(Set4Pilot.PREFIX[body].mediumsuit)
	var item := hardsuit(look) if slim or path.get_file().begins_with(Set4Pilot.PREFIX[body].hardsuit) else {}
	if item.is_empty():
		return ""
	var own := under_jacket(item, body) if slim else ""
	return own if own != "" else item.models[body]


static func _surfaces(meshes: Array) -> Array:
	var out := []
	for m: MeshInstance3D in meshes:
		for s in m.mesh.get_surface_count():
			out.append([m, s])
	return out


## Whether a picture can be the mask for the SUIT colour on a hardsuit: it has the size of one of its textures.
static func masked(src: Node, path: String) -> bool:
	var mask := Mods.picture(path)
	return mask != null and _surfaces(src.find_children("*", "MeshInstance3D", true, false)).any(func(o): return Set4Pilot._fits(o[0], o[1], mask))


## An item's meshes on the pilot's skeleton.
static func _put(p: Set4Pilot, ps: PackedScene) -> Array:
	var put := []
	var src := ps.instantiate()
	for m: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
		var mi := MeshInstance3D.new()
		mi.name = "%s_%d" % ["skin" if m.name.to_lower().begins_with("skin") else "outfit", p._sk.get_child_count()]
		mi.set_meta("worn", ps)  # (a player's own character can have a mesh called "skin" or "outfit" too. The model stays loaded while it's worn)
		mi.mesh = m.mesh
		mi.skin = _skin(m.skin, m.get_node(m.skeleton), p._sk)
		p._sk.add_child(mi)
		mi.skeleton = NodePath("..")
		if p.tone != Color() and mi.name.begins_with("skin"):  # (the rest keeps its materials as made: a skirt seen from inside, lace, orange cloth)
			p.set_skin(p.tone, mi)
		put.append(mi)
	src.free()
	return put


## Why a model can't be worn by a body, "" if it can: it has meshes, all on bones that body's casual pilots have, or on ones below those.
static func misfit(src: Node, body: String) -> String:
	var meshes := src.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		return "has no mesh"
	if not _bones.has(body):
		var pilot := (load(Set4Pilot.path_for({"body": body}, "casual")) as PackedScene).instantiate()
		_bones[body] = _names(pilot.find_children("*", "Skeleton3D", true, false)[0])
		pilot.free()
	for m: MeshInstance3D in meshes:
		var own := m.get_node_or_null(m.skeleton) as Skeleton3D
		if m.mesh == null or m.skin == null or own == null:
			return "has a mesh with nothing in it or no bones, \"%s\"" % m.name
		for i in m.skin.get_bind_count():
			var bone := String(m.skin.get_bind_name(i))
			if _shared(own, own.find_bone(bone), _bones[body]) < 0:
				return "has a bone that isn't one of the pilots' or below one, \"%s\"" % bone
	return ""


static func _names(sk: Skeleton3D) -> PackedStringArray:
	return PackedStringArray(range(sk.get_bone_count()).map(sk.get_bone_name))


## An outfit's bone that the pilot has too: this one, or for one of its own (a helper joint, a skirt's) the nearest above it. -1 for none,
## and where only the root is left.
static func _shared(own: Skeleton3D, bone: int, pilots: PackedStringArray) -> int:
	var at := bone
	while at >= 0 and not own.get_bone_name(at) in pilots:
		at = own.get_bone_parent(at)
	return at if at == bone or at >= 0 and own.get_bone_parent(at) >= 0 else -1


## An outfit's skin for the pilot's skeleton: what hangs on a bone the pilot hasn't got moves with the one above it. A glove's fingers go
## where they lie from the hand: the finger bones don't point the same way on all the pilots' models.
static func _skin(skin: Skin, own: Skeleton3D, sk: Skeleton3D) -> Skin:
	var out := skin
	var pilots := _names(sk)
	for i in skin.get_bind_count():
		var bone := own.find_bone(skin.get_bind_name(i))
		var to := _shared(own, bone, pilots)
		var shared := own.get_bone_name(to)
		var turn := Transform3D()
		if Set4Pilot.FINGERS.any(func(f): return shared.begins_with(f)):
			var hand := own.find_bone("hand_" + shared.right(1))
			if hand >= 0:  # (one with a hand of another name has it in the same place)
				turn = sk.get_bone_global_rest(sk.find_bone(own.get_bone_name(hand))) * own.get_bone_global_rest(hand).affine_inverse()
			turn = sk.get_bone_global_rest(sk.find_bone(shared)).affine_inverse() * turn * own.get_bone_global_rest(to)
		if to != bone or not turn.is_equal_approx(Transform3D()):
			if out == skin:
				out = skin.duplicate()
			out.set_bind_name(i, shared)
			out.set_bind_pose(i, turn * own.get_bone_global_rest(to).affine_inverse() * own.get_bone_global_rest(bone) * skin.get_bind_pose(i))
	return out


## Draws a mesh without the triangles that lie in these parts of the body, its blend shapes and materials kept. Made once for a mesh and
## a set of parts: everyone with this hairstyle shares it.
static func _leave_out(m: MeshInstance3D, sk: Skeleton3D, parts: Array, waist: float) -> void:
	var key := [m.mesh, parts, waist]  # (one skirt may be for both bodies)
	if not _bodies.has(key):
		var out := PackedByteArray()  # for each bone of the skin: is what it carries left out, at each of the four levels
		for i in m.skin.get_bind_count():
			var bind := m.skin.get_bind_name(i)
			var part := _part(sk, sk.find_bone(bind) if bind != "" else m.skin.get_bind_bone(i))
			for level in 4:
				out.append(int(_worn_part(part, level) in parts))
		var left := Set4Pilot.FIT._blank(m.mesh)
		var at := PackedInt32Array()
		for s in m.mesh.get_surface_count():
			var arr := m.mesh.surface_get_arrays(s)
			arr[Mesh.ARRAY_INDEX] = _still_seen(arr, out, waist)
			if not arr[Mesh.ARRAY_INDEX].is_empty():
				Set4Pilot.FIT._surface(left, m.mesh, s, arr, Set4Pilot.FIT._shapes(left, m.mesh, s, arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_VERTEX]))
				at.append(s)
		_bodies[key] = [left, at]
	var was := range(m.mesh.get_surface_count()).map(func(s): return m.get_surface_override_material(s))
	m.mesh = _bodies[key][0]
	for s in _bodies[key][1].size():
		m.set_surface_override_material(s, was[_bodies[key][1][s]])


## A surface's triangles without those left out: where all three corners are, by the bone that weighs most on each. The level is that of the
## triangle's middle: an edge of the clothes runs through the triangles, and by their corners a rag of the trousers stays on the boots.
static func _still_seen(arr: Array, out: PackedByteArray, waist: float) -> PackedInt32Array:
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n := vs.size()
	var per := bones.size() / n
	var bone := PackedInt32Array()
	bone.resize(n)
	for i in n:
		var best := i * per
		for k in range(best + 1, best + per):
			if weights[k] > weights[best]:
				best = k
		bone[i] = bones[best] * 4
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var seen := PackedInt32Array()
	for t in range(0, ix.size(), 3):
		var mid := (vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0
		var level := 0 if mid.y < BOOTS else 1 if mid.y < waist else 2 if mid.y < COLLAR and mid.z < 0.0 else 3
		if out[bone[ix[t]] + level] + out[bone[ix[t + 1]] + level] + out[bone[ix[t + 2]] + level] < 3:
			seen.append_array([ix[t], ix[t + 1], ix[t + 2]])
	return seen


## The part of the casual clothes that a part of the body wears at a level: 0 up to the top of the boots, 1 to the waist, 2 above it, 3 above
## the collar and in front of it.
static func _worn_part(part: String, level: int) -> String:
	if part == "head":
		return "neck" if level < 3 else part
	if not part in ["torso", "hips", "legs", "feet"]:
		return part
	return "feet" if level == 0 else "torso" if level > 1 else "hips" if part == "torso" else part


## The part of the body a bone belongs to, "head" for the head, "" for the root: its own, or for a bone with another name (a model's
## helper joints) that of the nearest one above it.
static func _part(sk: Skeleton3D, bone: int) -> String:
	while bone >= 0:
		if sk.get_bone_name(bone) == "Head":
			return "head"
		for part: String in PARTS:
			if PARTS[part].any(func(b): return sk.get_bone_name(bone).begins_with(b)):
				return part
		bone = sk.get_bone_parent(bone)
	return ""
