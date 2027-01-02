extends RefCounted
## One pilot's head for the PILOT COMMS picture (comms.gd): their own Set 4 model with the mouth, eyes and brows drawn over the
## face by shaders/pilot_comms_face.gdshader. prepare() is the slow half (the model made, its meshes copied) and touches nothing
## in the scene, so comms.gd runs it on a worker thread; finish() is the rest, on the main thread.
const Atlas = preload("res://scripts/pilot_comms/atlas.gd")
const FACE = preload("res://shaders/pilot_comms_face.gdshader")
const MODELS = ["hsd_ponytail", "mhs_messy"]  # (no look given, the studio in tools/face_link: a woman's and a man's)

var male := 0  # (0 / 1: the man's face sits a little higher)
var model: Node3D
var sk: Skeleton3D
var head := -1
var path := ""
var rest: Quaternion
var mat: ShaderMaterial
var suit := ""  # the model of a mod's hardsuit (Set4Pilot.OUTFIT), "" the game's own
var _suit: PackedScene  # it, and a mod's hairstyle (Set4Hair), loaded on the worker for finish()
var _hair: PackedScene
var _lums := {}  # a hair texture's path -> its mean brightness (Set4Pilot._mean_lum reads the picture back: done on the worker)


## False: this model has no head to draw a face on (comms.gd keeps the still picture).
func prepare(index: int, look: Dictionary, scene: PackedScene) -> bool:
	male = index
	path = scene.resource_path
	model = scene.instantiate()
	var found := model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty():
		return false
	sk = found[0]
	head = sk.find_bone("Head")
	if head < 0:
		return false
	rest = sk.get_bone_pose_rotation(head)
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.name.begins_with("Head"):
			_bind_face(mesh)
		elif mesh.name.begins_with("hair"):
			if look.is_empty():
				var hair: BaseMaterial3D = mesh.get_active_material(0).duplicate()
				hair.albedo_color = Color("ff925e") if male == 0 else Color("959bb8")
				mesh.material_override = hair
			else:
				_read_hair(mesh)
			if male == 0 and path == Set4Pilot.DIR + "hsd_ponytail.glb":
				_clear_lashes(mesh)
	if mat == null:
		return false
	if suit != "":
		_suit = load(suit) as PackedScene
	var part: Dictionary = Set4Pilot.HAIR.of(look)
	if part.get("model", "") != "" and Set4Pilot.HAIR.whole(path).is_empty():
		_hair = load(part.model) as PackedScene
		var src := _hair.instantiate() if _hair != null and _hair.can_instantiate() else null
		for mesh in Set4Pilot.HAIR._hair(src) if src is Node3D else []:
			_read_hair(mesh)
		if src != null:
			src.free()
	if not look.is_empty():
		var skin: Color = Chibi.SKIN_TONES[clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)].srgb_to_linear()
		mat.set_shader_parameter("skin_gain", Vector3(skin.r, skin.g, skin.b) / Vector3(0.96, 0.55, 0.365))
		mat.set_shader_parameter("iris", Chibi._col(look.get("eyes"), Color("ba7130")))
	return true


func finish(look: Dictionary) -> void:
	mat.set_shader_parameter("sheet", Atlas.texture())
	if look.is_empty():
		return
	Set4Pilot._hair_lum.merge(_lums)
	var painter := Set4Pilot.new()
	painter.model = model
	painter._sk = sk
	painter._path = path
	var tint := Set4Pilot.hair_tint_of(look)
	if tint != "":
		painter.set_hair_tint(Color(tint))
	Set4Pilot.HAIR.wear(painter, look)
	_hair = null
	painter.tone = Chibi.SKIN_TONES[clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)]
	if look.has("suit"):
		painter.set_suit(Chibi._col(look["suit"], Color("#c8322e")), true)
	Set4Pilot.OUTFIT.wear(painter, look)
	_suit = null
	painter.model = null
	painter.free()


func _read_hair(mi: MeshInstance3D) -> void:
	for s in mi.mesh.get_surface_count():
		var bm := mi.get_active_material(s) as BaseMaterial3D
		if bm == null or bm.albedo_texture == null:
			continue
		var img := bm.albedo_texture.get_image()
		if img.is_compressed():
			img.decompress()
		img.resize(32, 32, Image.INTERPOLATE_BILINEAR)
		var sum := 0.0
		var n := 0
		for y in 32:
			for x in 32:
				var c := img.get_pixel(x, y)
				if c.a >= 0.5:
					var l := c.srgb_to_linear()
					sum += l.r * 0.2126 + l.g * 0.7152 + l.b * 0.0722
					n += 1
		_lums[bm.albedo_texture.resource_path] = sum / maxf(n, 1)


## The ponytail's file has black lash triangles in the HAIR surface. Set those round each eye back into the head, the longer
## forelock and side locks left alone.
func _clear_lashes(mi: MeshInstance3D) -> void:
	var arrays := mi.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var p := points[i]
		var x := absf(p.x)
		if x > 0.025 and x < 0.093 and p.z > 0.05 and p.z < 0.121 and p.y > 1.569 and p.y < 1.626:
			p.z -= 0.05 * (1.0 - smoothstep(1.612, 1.626, p.y))
			points[i] = p
	arrays[Mesh.ARRAY_VERTEX] = points
	var copy := ArrayMesh.new()
	copy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	copy.surface_set_material(0, mi.mesh.surface_get_material(0))
	mi.mesh = copy


## The face's own coordinates (UV2: the front of the head seen flat on, at rest) on a private copy of the head's mesh.
func _bind_face(mi: MeshInstance3D) -> void:
	var skin := mi.get_active_material(0) as BaseMaterial3D if mi.mesh != null and mi.mesh.get_surface_count() > 0 else null
	if skin == null:  # (a mod's head may be painted another way)
		return
	var arrays := mi.mesh.surface_get_arrays(0)
	var uv := PackedVector2Array()
	var eye_y := 1.595 if male == 0 else 1.611
	for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		var p := Vector2(v.x, eye_y - v.y) * 2000.0
		if v.z < 0.015:
			p.y = 500.0
		uv.append((p + Vector2(512, 512)) / 1024.0)
	arrays[Mesh.ARRAY_TEX_UV2] = uv
	var copy := ArrayMesh.new()
	copy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mat = ShaderMaterial.new()
	mat.shader = FACE
	mat.set_shader_parameter("original", skin.albedo_texture)
	mat.set_shader_parameter("male", float(male))
	mat.set_shader_parameter("iris", Color("48c2bd") if male == 0 else Color("ed9630"))
	mi.mesh = copy
	mi.material_override = mat
