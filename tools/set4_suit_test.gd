extends SceneTree
## A SET 4 PILOT'S SUIT COLOUR (Set4Pilot.set_suit: look["suit"] on the trim, through masks/<model>_suit.png). The game has no
## such mask, so some are made here, in memory.
##   godot --headless --audio-driver Dummy --path . -s tools/set4_suit_test.gd
## Prints SET4 SUIT lines and PASS or FAIL last; exit 1 on a failure.

const DIR := "res://assets/pilots/set4/"
const MOD := "res://assets/pilots/t_hair/"  # (a mod's whole pilots)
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
			_ok(_tinted(p).size() == 1 and _tinted(p)[0][1].get_shader_parameter("suit") == Color.RED, f + ": a second colour isn't taken")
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
	# before the skin: only the surface the mask fits is touched; the eyes still reach every one after it
	one = _pilot("msf_bob.glb")
	var boots := MeshInstance3D.new()
	boots.name = "Boots"
	boots.mesh = BoxMesh.new()
	var blue := StandardMaterial3D.new()
	blue.albedo_color = Color.BLUE
	blue.albedo_texture = ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGB8))
	boots.mesh.surface_set_material(0, blue)
	one.model.add_child(boots)
	boots.owner = one.model
	one.set_suit(Color.GREEN)
	_ok(_tinted(one).size() == 1 and boots.get_active_material(0) == blue, "the suit's colour changes a mesh its mask doesn't fit")
	one.set_eyes(Color.BLUE)
	_ok(one._skin_mats().size() == 2 and one._skin_mats().all(func(m): return m.get_shader_parameter("eyes") == Color.BLUE), "the eyes miss a mesh after the suit")
	one.set_skin(Color("#8a5a3c"))
	_ok(_tinted(one).size() == 1 and _tinted(one)[0][1].get_shader_parameter("skin") == Color("#8a5a3c"), "the skin after the suit")
	one.free()
	# after she's dressed: what she wears keeps its own material, whatever the size of its texture
	one = _pilot("msf_bob.glb")
	one.wear({"body": "female", "cos": {"head": "hat_bucket", "eyes": "eye_glasses"}})
	var hat: MeshInstance3D = one._sk.get_node("HatAt").find_children("*", "MeshInstance3D", true, false)[0]
	var felt := hat.get_active_material(0)
	_ok((felt as BaseMaterial3D).albedo_texture.get_size() == own.get_size(), "the hat's texture isn't of the mask's size any more: take another hat here")
	one.set_suit(Color.GREEN)
	_ok(_tinted(one).size() == 1 and hat.get_active_material(0) == felt, "the suit's colour is on the hat")
	one.free()
	# two pilots of a model that comes in our shader: each in her own colour
	var two := [_pilot("msf_bob.glb"), _pilot("msf_bob.glb")]
	var body: MeshInstance3D = two[0].model.find_children("Mesh*", "MeshInstance3D", true, false)[0]
	var shared := body.mesh.duplicate()
	shared.surface_set_material(0, S4._skin_material(body.mesh.surface_get_material(0)))
	for t in two:
		t.model.find_children("Mesh*", "MeshInstance3D", true, false)[0].mesh = shared
	two[0].set_suit(Color.RED)
	_ok(_tinted(two[0]).size() == 1 and _tinted(two[1]).is_empty(), "one pilot's suit colour is on another")
	two[1].set_suit(Color.BLUE)
	_ok(_tinted(two[0])[0][1].get_shader_parameter("suit") == Color.RED, "another pilot's suit colour is on the first")
	for t in two:
		t.free()
	_mask("msm", Vector2i(128, 64))
	var off = _pilot("msm_crewcut.glb")
	off.set_suit(Color.GREEN)
	_ok(_tinted(off).is_empty(), "a mask of another size is used")
	off.free()
	# the suit's own mesh: what doesn't fit is left alone, and the body never stands in for it
	_mask("hsd_pixie", Vector2i(4, 4))
	var p = _pilot("hsd_pixie.glb")
	p.set_skin(Color("#8a5a3c"))
	var had := _mats(p)
	p.set_suit(Color.GREEN)
	_ok(_mats(p) == had, "a mask of another size changes the suit's material")
	_mask("hsd_pixie", _body_tex("hsd_pixie.glb").get_size())
	_suit_with(p, func(m): m.albedo_texture = null)
	p.set_suit(Color.GREEN)
	_ok(_tinted(p).is_empty(), "a suit without a texture: the body is tinted")
	# every kind of material a mod's suit can have: drawn the same, or left as it is
	_mask("hsd_pixie", Vector2i(128, 64))
	for k in [["nearest", "filter_nearest\n", func(m): m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST],
			["linear", "filter_linear_mipmap\n", func(m): m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS],
			["repeat", "repeat_enable\n", func(m): m.texture_repeat = true], ["one side", "cull_back\n", func(m): m.cull_mode = BaseMaterial3D.CULL_BACK],
			["both sides", "cull_disabled\n", func(m): m.cull_mode = BaseMaterial3D.CULL_DISABLED],
			["cutouts", "define CUTOUT\n", func(m): m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR],
			["see-through", "", func(m): m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA], ["vertex colours", "", func(m): m.vertex_color_use_as_albedo = true],
			["texture moved", "", func(m): m.uv1_scale = Vector3(2, 2, 1)], ["another channel", "", func(m): m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED]]:
		_suit_with(p, k[2])
		had = _mats(p)
		p.set_suit(Color.GREEN)
		if k[1] == "":
			_ok(_mats(p) == had, k[0] + ": a suit this shader can't draw is changed")
		else:
			_ok(_tinted(p).size() == 1 and String(k[1]) in (_tinted(p)[0][1] as ShaderMaterial).shader.code.get_slice("shader_type", 0).get_slice("//", 0), k[0] + ": lost")
	var orm := ORMMaterial3D.new()
	orm.albedo_texture = (_suit_of(p).mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture
	_suit_of(p).set_surface_override_material(0, orm)
	p.set_suit(Color.GREEN)
	_ok(orm in _mats(p), "an ORM material is changed")
	_suit_with(p, func(m):
		m.normal_scale = 0.3
		m.alpha_scissor_threshold = 0.7
		m.albedo_color = Color.GRAY)
	p.set_suit(Color.GREEN)
	var had_sm: ShaderMaterial = _tinted(p)[0][1]
	_ok(is_equal_approx(had_sm.get_shader_parameter("normal_scale"), 0.3) and is_equal_approx(had_sm.get_shader_parameter("cutoff"), 0.7)
		and had_sm.get_shader_parameter("albedo") == Color.GRAY, "the normal's strength, the cutout's edge or the colour is lost")
	# a suit that comes in one of our shaders takes the suit's colour, never the eyes'
	_mask("hsd_pixie", Vector2i(128, 64))
	for sh in [S4.SUIT_SHADER, S4.SKIN_SHADER]:
		for first in ["set_suit", "set_eyes"]:
			_suit_with(p, func(_m): pass)
			var ours := S4._as_shader(_suit_of(p).get_active_material(0), sh) as ShaderMaterial
			_suit_of(p).set_surface_override_material(0, ours)
			p.call(first, Color.BLUE)
			p.call("set_eyes" if first == "set_suit" else "set_suit", Color.BLUE)
			var now := _suit_of(p).get_active_material(0) as ShaderMaterial
			_ok(_tinted(p).size() == 1 and now != ours and now.get_shader_parameter("has_iris") == null, "a suit in our shader, %s first" % first)
	# a surface named for the eyes takes their colour, whichever is set first
	for first in ["set_suit", "set_eyes"]:
		_suit_with(p, func(m): m.resource_name = "iris_blue", true)
		p.call(first, Color.BLUE)
		p.call("set_eyes" if first == "set_suit" else "set_suit", Color.BLUE)
		_ok(_tinted(p).is_empty() and _mats(p).any(func(m): return m is BaseMaterial3D and m.albedo_color == Color.BLUE), "an iris on the suit, %s first" % first)
	p.free()
	# numbers no colour has, from another player
	var odd = _pilot("hsd_bob.glb")
	for v in [[Color(NAN, 0, 0), Color("#c8322e")], [Color(INF, 0, -INF), Color("#c8322e")], [Color(1e30, -5, 0.5), Color(1, 0, 0.5)]]:
		odd.set_suit(v[0])
		_ok(_tinted(odd)[0][1].get_shader_parameter("suit") == v[1], "the suit's colour isn't made safe: %s" % v[0])
	odd.free()
	# the PILOT COMMS picture
	var face = load("res://scripts/pilot_comms/face.gd").new()
	_ok(face.prepare(0, {"body": "female", "suit": "#2c6ac0"}, load(DIR + "hsd_ponytail.glb")), "PILOT COMMS has no face")
	face.finish({"body": "female", "suit": "#2c6ac0"})
	_ok(_tinted(face).size() == 1 and _tinted(face)[0][1].get_shader_parameter("suit") == Color("#2c6ac0"), "PILOT COMMS: not in the suit's colour")
	face.model.free()
	# the same with a suit painted on the body: nobody re-tones a skin there, so it keeps all of its own material
	face = load("res://scripts/pilot_comms/face.gd").new()
	face.prepare(0, {"body": "female", "suit": "#2c6ac0"}, load(DIR + "hsd_ponytail.glb"))
	var torso: MeshInstance3D = face.model.find_children("suit*", "MeshInstance3D", true, false)[0]
	torso.name = "Torso"
	var dyed := torso.mesh.surface_get_material(0).duplicate() as BaseMaterial3D
	dyed.albedo_color = Color.RED
	torso.set_surface_override_material(0, dyed)
	face.finish({"body": "female", "suit": "#2c6ac0"})
	_ok(_tinted(face).size() == 1 and _tinted(face)[0][0] == torso and _tinted(face)[0][1].get_shader_parameter("albedo") == Color.RED
		and _tinted(face)[0][1].get_shader_parameter("glow_tex") == dyed.emission_texture, "PILOT COMMS: a body's own material is lost")
	face.model.free()
	_from_the_slot()
	# a mod's whole pilot for a hairstyle: the mask beside it goes before the game's
	_mask("hsd", Vector2i(128, 64))
	var whole = _pilot("hsd_bob.glb")
	whole._path = MOD + "hsd_bob.glb"
	_ok(whole._suit_mask() == load(DIR + "masks/hsd_suit.png"), "a whole pilot without a mask of its own hasn't the game's")
	for f in ["hsd", "hsd_bob"]:
		_ok(_mask(f, Vector2i(128, 64), MOD) == whole._suit_mask(), "a whole pilot's own mask isn't used: " + f)
	whole.free()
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


## A mod's hardsuit from the slot takes the colour through its own "suit_mask", and never through the game's mask: in the base, on the field,
## in PILOT COMMS, and under a jacket. Without one, or with one of another size, it stays as made.
func _from_the_slot() -> void:
	var cos: GDScript = load("res://scripts/cosmetics.gd")
	var lobby: GDScript = load("res://scripts/chibi_lobby.gd")
	var item := {"id": "t_suit", "name": "T", "slot": "hardsuit", "tier": "B", "price": 1, "models": {"female": DIR + "fu_cap.glb", "male": DIR + "mu_cap.glb"}, "under_jacket": {"female": DIR + "fu_bob.glb"}}
	_mask("hsd", Vector2i(128, 64))
	_mask("t_f", _body_tex("fu_cap.glb").get_size(), MOD)
	_mask("t_m", _body_tex("mu_cap.glb").get_size(), MOD)
	_mask("t_small", Vector2i(4, 4), MOD)
	var both := {"female": MOD + "masks/t_f_suit.png", "male": MOD + "masks/t_m_suit.png"}
	var small := {"female": MOD + "masks/t_small_suit.png", "male": MOD + "masks/t_small_suit.png"}
	for t in [["female", "fu_cap", {}], ["male", "mu_cap", {}], ["female", "fu_bob", {"jacket": "jacket_varsity"}]]:
		var look := {"body": t[0], "set4_hair": "bob" if t[0] == "female" else "crewcut", "skin": 3, "eyes": "#c9862a", "suit": "#2c6ac0", "cos": {"hardsuit": "t_suit"}.merged(t[2])}
		for masks in [{}, both, small]:
			var masked: bool = masks == both
			cos._opened.clear()
			cos._items[item.id] = item.merged({"suit_mask": masks}).duplicate(true)
			_ok(cos._usable(cos._items[item.id]) and cos._items[item.id].suit_mask == masks, "the test's hardsuit isn't usable: %s" % masks)
			var what := "%s from the slot, %s: " % [t[1], "its mask" if masked else "a small one" if masks else "no mask"]
			var c = load("res://scripts/chibi.gd").new()
			root.add_child(c)
			c.setup(lobby.iso_look(look, "hardsuit"))
			_worn(c._s4, masked, what + "the base")
			c.free()
			var g = load("res://scripts/set4_figure.gd").new()
			root.add_child(g)
			g.setup(look)
			_worn(g.s4, masked, what + "the field")
			for col in [Color.GREEN, Color.BLACK]:
				g.s4.set_suit(col)
				_worn(g.s4, masked, what + "on the field, then in another colour", col)
			g.setup(look.merged({"suit": "#000000"}, true))
			_worn(g.s4, masked, what + "the field, in black", Color.BLACK)
			g.free()
			if t[2].is_empty():
				var face = load("res://scripts/pilot_comms/face.gd").new()
				_ok(face.prepare(0, look, load(DIR + ("hsd_ponytail.glb" if t[0] == "female" else "mhs_spiky.glb"))), what + "no face")
				face.finish(look)
				_worn(face, masked, what + "PILOT COMMS")
				_ok(not face._lums.is_empty() and face._lums.keys().all(func(k): return S4._hair_lum.has(k)), what + "PILOT COMMS read the hair's brightness for nothing")
				face.model.free()
	cos._items.erase(item.id)


## Whether the suit from the slot is in the look's colour (or, without a mask, in no colour), and nothing else on her that's drawn, but for the
## head of the model in one piece (under a jacket), which the game's own mask lies on.
func _worn(p, masked: bool, what: String, col := Color("#2c6ac0")) -> void:
	var worn: Array = p.model.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.has_meta("worn"))
	var on := _tinted(p).filter(func(t): return t[0].visible and not t[0].name.begins_with("Mesh"))
	_ok(not worn.is_empty(), what + ": not on")
	_ok((not on.is_empty()) == masked and on.all(func(t): return t[0] in worn and t[1].get_shader_parameter("suit") == col), "%s: %s" % [what, on])


func _pilot(f: String):
	var p = S4.new()
	root.add_child(p)
	p.build(DIR + f)
	return p


func _suit_of(p) -> MeshInstance3D:
	return p.model.find_children("suit*", "MeshInstance3D", true, false)[0]


## The suit mesh of this pilot in its own material with something changed (named: on the mesh itself, where _eye_part looks).
func _suit_with(p, change: Callable, named := false) -> void:
	var mi := _suit_of(p)
	var m := mi.mesh.surface_get_material(0).duplicate()
	change.call(m)
	mi.set_surface_override_material(0, null if named else m)
	if named:
		mi.mesh = mi.mesh.duplicate()
		mi.mesh.surface_set_material(0, m)


func _rigged(f: String) -> bool:
	var s := (load(DIR + f) as PackedScene).instantiate()
	var sk := s.find_children("*", "Skeleton3D", true, false)
	var ok: bool = not sk.is_empty() and (sk[0] as Skeleton3D).find_bone("Head") >= 0
	s.free()
	return ok


func _has_mask(f: String) -> bool:
	return ResourceLoader.exists(DIR + "masks/%s_suit.png" % f) or ResourceLoader.exists(DIR + "masks/%s_suit.png" % f.get_slice("_", 0))


func _mask(f: String, size: Vector2i, dir := DIR) -> Texture2D:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_L8)
	img.fill(Color.WHITE)
	var t := ImageTexture.create_from_image(img)
	t.take_over_path(dir + "masks/%s_suit.png" % f)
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
