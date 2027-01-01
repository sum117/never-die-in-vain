extends SceneTree
## A SET 4 PILOT'S SUIT COLOUR (Set4Pilot.set_suit: look["suit"] on the trim, through masks/<model>_suit.png). The game has no
## such mask, so some are made here, in memory.
##   godot --headless --audio-driver Dummy --path . -s tools/set4_suit_test.gd
## Prints SET4 SUIT lines and PASS or FAIL last; exit 1 on a failure.

const DIR := "res://assets/pilots/set4/"
var bad := 0
var n := 0
var S4: GDScript
var held := []  # (the masks: a texture is at its path only while something holds it)


func _initialize() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	n += 1
	if not good:
		bad += 1
		print("SET4 SUIT FAIL: ", what)


func _run() -> void:
	S4 = load("res://scripts/set4_pilot.gd")
	# no mask: every shipped pilot keeps the materials she has
	for f in DirAccess.get_files_at(DIR):
		f = f.trim_suffix(".import")
		if not f.ends_with(".glb") or _has_mask(f.get_basename()) or not _rigged(f):
			continue
		var p = _pilot(f)
		var was := _mats(p)
		p.set_suit(Color.GREEN)
		_ok(_mats(p) == was, f + ": changed without a mask")
		p.free()
	# the hardsuit's palette ("suit" mesh), one mask for every hairstyle: the glow and the rest of the material kept
	_mask("hsd", Vector2i(128, 64))
	for f in ["hsd_bob.glb", "hsd_braid.glb"]:
		var p = _pilot(f)
		p.set_skin(Color("#8a5a3c"))
		p.set_suit(Color.GREEN)
		p.set_eyes(Color.BLUE)
		var on := _tinted(p)
		_ok(on.size() == 1 and String(on[0][0].name).begins_with("suit"), f + ": the trim isn't on the suit mesh alone")
		if on.size() == 1:
			var sm: ShaderMaterial = on[0][1]
			var bm := (on[0][0] as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
			_ok(sm.get_shader_parameter("suit") == Color.GREEN, f + ": not in the suit's colour")
			_ok(sm.get_shader_parameter("albedo_tex") == bm.albedo_texture and sm.get_shader_parameter("glow_tex") == bm.emission_texture
				and bm.emission_texture != null and (sm.get_shader_parameter("glow_mul") as Vector3).length() > 0.0, f + ": the suit's own material is lost")
			_ok(sm.get_shader_parameter("has_iris") == null, f + ": the eye colour is on the suit")
			p.set_suit(Color.RED)
			_ok(_tinted(p).size() == 1 and sm.get_shader_parameter("suit") == Color.RED, f + ": a second colour isn't taken")
		p.free()
	# a suit painted on the body, in a jacket too; the eyes and the skin stay as chosen
	_mask("msf", _body_tex("msf_bob.glb").get_size())
	for cos in [{}, {"jacket": "jacket_bomber"}]:
		var p = _pilot("msf_bob.glb")
		p.set_skin(Color("#8a5a3c"))
		p.set_eyes(Color.BLUE)
		p.set_suit(Color.GREEN)
		p.wear({"body": "female", "cos": cos})
		var what := "msf_bob.glb, %s" % ("a jacket" if cos else "no jacket")
		var on := _tinted(p)
		_ok((p._sk.find_child("jacket_mesh", false, false) != null) == not cos.is_empty(), what + ": the jacket")
		_ok(on.size() == 1 and on[0][1].get_shader_parameter("suit") == Color.GREEN, what + ": the trim isn't in the suit's colour")
		_ok(on.size() == 1 and on[0][1].get_shader_parameter("eyes") == Color.BLUE and on[0][1].get_shader_parameter("skin") == Color("#8a5a3c"), what + ": the eyes or the skin changed")
		p.free()
	# a hairstyle's own mask goes before the outfit's; one of another size than the texture isn't used
	var own := _mask("msf_bob", _body_tex("msf_bob.glb").get_size())
	var one = _pilot("msf_bob.glb")
	one.set_suit(Color.GREEN)
	_ok(not _tinted(one).is_empty() and _tinted(one)[0][1].get_shader_parameter("suit_mask") == own, "the hairstyle's own mask isn't used")
	one.free()
	_mask("msm", Vector2i(128, 64))
	var off = _pilot("msm_crewcut.glb")
	off.set_suit(Color.GREEN)
	_ok(_tinted(off).is_empty(), "a mask of another size is used")
	off.free()
	# a mod's zip with a plain .png in it
	var zip := "user://set4_suit_test.zip"
	var size := _body_tex("msm_spiky.glb").get_size()
	var img := Image.create(int(size.x), int(size.y), false, Image.FORMAT_L8)
	img.fill(Color.WHITE)
	var z := ZIPPacker.new()
	z.open(zip)
	z.start_file("assets/pilots/set4/masks/msm_spiky_suit.png")
	z.write_file(img.save_png_to_buffer())
	z.close_file()
	z.close()
	_ok(ProjectSettings.load_resource_pack(zip), "the mod's zip doesn't load")
	var mod = _pilot("msm_spiky.glb")
	mod.set_suit(Color.GREEN)
	_ok(_tinted(mod).size() == 1 and (_tinted(mod)[0][1].get_shader_parameter("suit_mask") as Texture2D).get_image().has_mipmaps(),
		"a mod's plain .png isn't used, or has no mipmaps")
	mod.free()
	# from a look, as the base and the field make them, with whatever a mod or another player put there
	var lobby: GDScript = load("res://scripts/chibi_lobby.gd")
	for v in ["#2c6ac0", Color("#2c6ac0"), "nonsense", "", 5, null, [], {}, true]:
		var look := {"body": "female", "set4_hair": "bob", "skin": 1, "eyes": "#c9862a", "suit": v}
		var want := Color("#2c6ac0") if v is Color or str(v) == "#2c6ac0" else Color("#c8322e")
		var c = load("res://scripts/chibi.gd").new()
		root.add_child(c)
		c.setup(lobby.iso_look(look, "hardsuit"))
		_ok(_tinted(c._s4).size() == 1 and _tinted(c._s4)[0][1].get_shader_parameter("suit") == want, "the base, suit %s" % [v])
		c.free()
		var g = load("res://scripts/set4_figure.gd").new()
		root.add_child(g)
		g.setup(look)
		_ok(_tinted(g.s4).size() == 1 and _tinted(g.s4)[0][1].get_shader_parameter("suit") == want, "the field, suit %s" % [v])
		g.free()
	# the funeral's people
	var mourner = load("res://scripts/funeral_figure.gd").new(DIR + "hsd_bob.glb")
	root.add_child(mourner)
	mourner.tint({"skin": 1, "suit": "#2c6ac0"})
	_ok(_tinted(mourner.s4).size() == 1 and _tinted(mourner.s4)[0][1].get_shader_parameter("suit") == Color("#2c6ac0"), "the funeral")
	mourner.free()
	print("SET4 SUIT %s: %d checks, %d bad" % ["FAIL" if bad else "PASS", n, bad])
	quit(1 if bad else 0)


func _pilot(f: String):
	var p = S4.new()
	root.add_child(p)
	p.build(DIR + f)
	return p


func _rigged(f: String) -> bool:
	var s := (load(DIR + f) as PackedScene).instantiate()
	var sk := s.find_children("*", "Skeleton3D", true, false)
	var ok: bool = not sk.is_empty() and (sk[0] as Skeleton3D).find_bone("Head") >= 0
	s.free()
	return ok


func _has_mask(f: String) -> bool:
	return ResourceLoader.exists(DIR + "masks/%s_suit.png" % f) or ResourceLoader.exists(DIR + "masks/%s_suit.png" % f.get_slice("_", 0))


func _mask(f: String, size: Vector2i) -> Texture2D:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_L8)
	img.fill(Color.WHITE)
	var t := ImageTexture.create_from_image(img)
	t.take_over_path(DIR + "masks/%s_suit.png" % f)
	held.append(t)
	return t


func _body_tex(f: String) -> Texture2D:
	var p = _pilot(f)
	p.set_skin(Color.WHITE)
	var t: Texture2D = p._skin_mats()[0].get_shader_parameter("albedo_tex")
	p.free()
	return t


func _mats(p) -> Array:
	var out := []
	for mi: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			out.append(mi.get_active_material(s))
	return out


## [mesh, material] of every surface that takes the suit's colour.
func _tinted(p) -> Array:
	var out := []
	for mi: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var sm := mi.get_active_material(s) as ShaderMaterial
			if sm != null and sm.get_shader_parameter("has_suit") == true:
				out.append([mi, sm])
	return out
