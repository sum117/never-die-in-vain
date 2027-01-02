class_name PilotPortrait
extends RefCounted
## Dialogue portraits for created pilots, in the anime look of the Developer's style sheet.
## Layers (assets/portraits/pilot/, made by tools/portraits/): one keyed bust per body + hair style
## (f0..f4, m0..m4) and per meme head (frog, apu, ...), each with a mouth-open "_talk" frame and a
## recolour mask. A look is assembled once in a small SubViewport (background + bust through
## shaders/portrait_recolour.gdshader for the hair, eye and skin colours), read back into an
## ImageTexture and cached, so drawing a portrait costs no more than drawing any texture.
## A mod's hairstyle (Set4Hair) has no bust: that picture is taken of the 3D pilot with PILOT COMMS' camera (_film).
##   PilotPortrait.texture(look)         neutral
##   PilotPortrait.texture(look, true)   speaking
## The texture is returned at once and filled in a frame or two later (blank until then).

const DIR := "res://assets/portraits/pilot/"
const SIZE := 384
const MAX_CACHED := 48
const RECOLOUR := preload("res://shaders/portrait_recolour.gdshader")
const BG_TOP := Color("#0b1230")
const BG_BOTTOM := Color("#1b2b58")
## Heads with two moods (Frog Squad: Ace the frog, Rex the shiba): a pilot keeps one
const MOODS := {"frog": ["frog", "frog_smug"], "doge": ["doge", "doge_smug"]}

static var _cache := {}   # key -> Texture2D (a built face's ImageTexture; a finished picture by its path)
static var _order: Array = []
static var _meta := {}
static var _there := {}


## Is this picture in the game? Looked up once: a face asks for up to nine files, and the HUD asked again for every face each frame while
## they loaded (11 ms in one frame as a new flight checked in, perf 2026-12-24).
static func _has(f: String) -> bool:
	var h = _there.get(f)
	if h == null:
		h = ResourceLoader.exists(f)
		_there[f] = h
	return h


## ZERO WING'S FACES ON ANY PILOT (nen, Discord 2026-12-20: "Portraits for other pilots"; the Developer "add them now"): a look's
## "portrait" may be "kagari", "tsukikage" or "hayabusa" (PilotGen.ZERO's ids), their painted pictures (assets/portraits/0N.png,
## the mission board's and the debrief's), drawn as they are: no recolour, no talking frame. Never in the pilot pool, so no
## generated pilot gets one; only a look someone set by hand.
static func cast_path(id: String) -> String:
	var k := id.to_lower()
	if not PilotGen.ZERO.has(k):
		return ""
	var p := "res://assets/portraits/0%d.png" % int(PilotGen.ZERO[k]["slot"])
	return p if _has(p) else ""


## The portrait layer id for a look: "f3", "m0", "frog", ...
static func layer_id(look: Dictionary) -> String:
	var own := String(look.get("portrait", ""))  # a named character's own bust (FIREFLIES' Kirishima; generated pilots g00...: scripts/pilot_gen.gd)
	if cast_path(own) != "":
		return own.to_lower()
	if own in Chibi.BENCHED_HEADS:
		own = "frog"
	if own != "" and _has(DIR + own + ".png"):
		return own
	var head := Chibi.head_of(look)
	if MOODS.has(head):  # Ace (frog: disinterested, frog_smug), Rex (doge: the grin, doge_smug)
		var ms: Array = MOODS[head]
		return ms[absi(hash(str(look.get("suit", "")) + str(look.get("eyes", "")))) % ms.size()]
	if head != "human" and _has(DIR + head + ".png"):
		return head
	var body := "m" if String(look.get("body", "female")) == "male" else "f"
	if Set4Pilot.on():  # (the set 4 busts, 2026-11-02: one per set 4 hairstyle, in the new hardsuit; s4_<f|m><style>)
		# (the player's layered portrait, 2026-11-02: the bald base s5_<f|m> with the hairstyle's own layer on top,
		# s5h_<f|m><style>, when that layer is made)
		if _has(DIR + "s5h_%s%s.png" % [body, set4_hair_of(look)]):
			return "s5_" + body
		var s4 := "s4_%s%s" % [body, set4_hair_of(look)]
		if _has(DIR + s4 + ".png"):
			return s4
	var id := "%s%d" % [body, clampi(int(look.get("hair_style", 0)), 0, Chibi.HAIR_STYLES.size() - 1)]
	return id if _has(DIR + id + ".png") else "f4"


## A look's set 4 hairstyle: its own (the creator's), else its old hair_style mapped across (as Set4Pilot.path_for).
static func set4_hair_of(look: Dictionary) -> String:
	var male := String(look.get("body", "female")) == "male"
	var h := String(look.get("set4_hair", ""))
	if h in (Set4Pilot.HAIR_M + Set4Pilot.SPECIAL_M if male else Set4Pilot.HAIR_F):
		return h
	var old: Array = Set4Pilot.FROM_OLD_M if male else Set4Pilot.FROM_OLD_F
	return old[posmod(int(look.get("hair_style", 0)), old.size())]


## A pilot's face from a FACE descriptor (what the debrief's rows and the Hall of Heroes carry):
## {"zero": "kagari"} the Zero wing's own portrait (assets/portraits/0N.png, as the lounge's wing
## list), {"portrait": "02"} a painted one by id, {"look": {...}} a created / generated pilot's.
static func face(desc: Dictionary) -> Texture2D:
	var own := CustomPilots.face("zero:" + String(desc["zero"])) if desc.has("zero") else null
	if own != null:  # (a player's own character in her place: scripts/custom_pilots.gd)
		return own
	if desc.has("zero") and PilotGen.ZERO.has(String(desc["zero"])):
		var zp := "res://assets/portraits/0%d.png" % int(PilotGen.ZERO[String(desc["zero"])]["slot"])
		if _has(zp):
			return _pic(zp)
	if desc.has("portrait"):
		var swap := PortraitSwap.face(String(desc["portrait"]).to_lower())
		if swap != null:
			return swap
		var pp := "res://assets/portraits/%s.png" % String(desc["portrait"]).to_lower()
		if _has(pp):
			return _pic(pp)
	if desc.get("look") is Dictionary and not (desc["look"] as Dictionary).is_empty():
		return texture(desc["look"])
	return null


## The FACE descriptor of a roster member or a Hall of Heroes entry (the Zero wing by name, else the look).
static func desc_of(m: Dictionary) -> Dictionary:
	if m.has("zero"):
		return {"zero": String(m["zero"])}
	return {"look": m.get("look", {})}


## A face as the memorial shows the dead (the debrief, the Hall of Heroes): the portrait dimmed and
## cooled, a thin frame, the black mourning ribbon across the top corners (a funeral portrait's).
static func draw_memorial(ci: CanvasItem, tex: Texture2D, r: Rect2, dead: bool) -> void:
	ci.draw_rect(r, Color(0.02, 0.03, 0.05))
	if tex != null:
		ci.draw_texture_rect(tex, r, false, Color(0.62, 0.6, 0.62) if dead else Color(1, 1, 1))
	if dead:
		ci.draw_rect(r, Color(0.05, 0.05, 0.08, 0.25))
		var k := r.size.x * 0.3
		ci.draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(k, 0), r.position + Vector2(0, k)]), Color(0.02, 0.02, 0.02))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + k), Vector2(r.end.x - k, r.position.y)]), Color(0.02, 0.02, 0.02))
	ci.draw_rect(r, Color(0.85, 0.82, 0.75, 0.9) if dead else Color(0.45, 0.85, 1.0, 0.7), false, 1.5)


static func _key(look: Dictionary, talk: bool) -> String:
	return "%s|%s|%s|%s|%d|%s|%s%s" % [layer_id(look), set4_hair_of(look), look.get("hair", ""), look.get("eyes", ""), int(look.get("skin", 1)), look.get("suit", ""), talk,  # (suit: the set 4 busts' trim)
		"|%s|%s" % [look["hair_part"], _bare(look).cos.hardsuit] if _filmed(look) else ""]


## A picture's other version ("_casual", "_talk") at base (its path without .png), if it's there and of the same person: with
## a mod's picture at base.png and the game's own version beside it, the face changed to the game's as they spoke.
static func variant(base: String, suffix: String) -> bool:
	return _has(base + suffix + ".png") and (not Mods.replaces(base + ".png") or Mods.replaces(base + suffix + ".png"))


## Finished art (a picture with a casual version beside it), "" for a layered one: no tint masks, drawn as it is. The radio,
## board and memorial always use the flight suit.
static func paired_path(id: String, casual := false, talk := false) -> String:
	if id.is_empty() or not id.is_valid_identifier():
		return ""
	var base := DIR + id
	if not _has(base + "_casual.png") or not _has(base + ".png"):
		return ""
	if not variant(base, "_casual"):  # (a mod's own picture of them)
		if _has(base + "_mask.png"):
			return ""  # (made to be tinted, as Kirishima's was till 0.7.12)
	elif casual:
		base += "_casual"
	if talk and variant(base, "_talk"):
		base += "_talk"
	return base + ".png"


## A finished picture, held in the cache with the built ones: drawn straight from a _draw (the debrief, the board), one nobody
## holds is let go of before it reaches the screen; and the radio asks for both mouth frames many times a second.
static func _pic(path: String) -> Texture2D:
	if not _cache.has(path):
		_keep(path, load(path))
	return _cache[path]


static func _keep(key: String, tex: Texture2D) -> void:
	_cache[key] = tex
	_order.append(key)
	if _order.size() > MAX_CACHED:
		_cache.erase(_order.pop_front())


static func texture(look: Dictionary, talk := false, casual := false) -> Texture2D:
	var own := CustomPilots.portrait(look, talk)  # (a player's own character in their place: scripts/custom_pilots.gd)
	if own != null:
		return own
	var painted := paired_path(String(look.get("portrait", "")), casual, talk)
	if painted != "":
		return _pic(painted)
	var key := _key(look, talk)
	if _cache.has(key):
		return _cache[key]
	var tex := ImageTexture.create_from_image(_blank())
	_keep(key, tex)
	_render(look.duplicate(true), talk, tex)  # (a copy: the creator changes its look while a model is still on its way)
	return tex


static func _blank() -> Image:
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(BG_TOP)
	return img


static func _skin_base(id: String) -> Color:
	if _meta.is_empty():
		var txt := FileAccess.get_file_as_string(DIR + "portraits.json")
		var d = JSON.parse_string(txt) if txt != "" else null
		_meta = d if d is Dictionary else {"_": {}}
	var s := String((_meta.get(id, {}) as Dictionary).get("skin", ""))
	return Color.html(s) if Color.html_is_valid(s) else Color("#fccfac")


## The recolour shader compiled now (the HUD's load), not by the first face built in the sortie (9 ms
## there; perf 2026-10-21). Its first material compiles it; the shader stays compiled while it's held (RECOLOUR).
static var _warm_mat: ShaderMaterial


static func warm() -> void:
	if _warm_mat == null:
		_warm_mat = ShaderMaterial.new()
		_warm_mat.shader = RECOLOUR
	_skin_base("")  # (portraits.json read once)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or DisplayServer.get_name() == "headless":
		return
	_vps = _vps.filter(func(v): return is_instance_valid(v))
	while _vps.size() < VP_KEEP:
		_vps.append(_new_vp(tree))


## The little viewports the faces are drawn in, kept and used again: on RENDER THREAD SEPARATE a SubViewport.new() waits for the
## renderer, up to a frame of a slow graphics card, and the HUD makes eight faces or more in a mission's first second
## (docs/perf_audit.md 2026-12-16). The HUD's load makes them (warm); one more is made if they're all out.
const VP_KEEP := 4
static var _vps: Array = []  # (the idle ones)


## No idle viewport: a face asked for now makes a new one, and waits for the renderer. (Headless draws no faces: never busy.)
static func busy() -> bool:
	return _vps.is_empty() and DisplayServer.get_name() != "headless"


static func _new_vp(tree: SceneTree) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(SIZE, SIZE)
	vp.transparent_bg = false
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child.call_deferred(vp)
	return vp


static func _take_vp(tree: SceneTree) -> SubViewport:
	while not _vps.is_empty():
		var v = _vps.pop_back()
		if is_instance_valid(v):
			return v
	return _new_vp(tree)


## A face done with its viewport: emptied, and back with the idle ones.
static func _give_vp(vp: SubViewport) -> void:
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for c in vp.get_children():
		vp.remove_child(c)
		c.queue_free()
	if _vps.size() < VP_KEEP and not vp in _vps:
		_vps.append(vp)
	elif not vp in _vps:
		vp.queue_free()


## The image files build() loads for a look (both mouth frames): for a background load ahead of it (the HUD).
static func layer_paths(look: Dictionary) -> Array:
	if CustomPilots.of(look) != "":
		return []
	var id := layer_id(look)
	if cast_path(id) != "":
		return [cast_path(id)]
	var painted := paired_path(id)
	if painted != "":
		var speaking := paired_path(id, false, true)
		return [painted] if speaking == painted else [painted, speaking]
	if _filmed(look):
		return _models(look)
	var out := []
	var bases := [DIR + id, DIR + id + "_talk"]
	if id.begins_with("s5_"):  # (its hair's own layer)
		bases.append(DIR + "s5h_%s%s" % [id.substr(3), set4_hair_of(look)])
	for base in bases:
		for f in [base + ".png", base + "_mask.png", base + "_trim.png"]:
			if _has(f):
				out.append(f)
	return out


## Builds the layer stack for a look (also used by tools/preview_portraits.gd), or puts the picture that was filmed on its background.
static func build(look: Dictionary, talk := false, film: Control = null) -> Control:
	var id := layer_id(look)
	var root := Control.new()
	root.size = Vector2(SIZE, SIZE)
	var bg := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, BG_TOP)
	grad.set_color(1, BG_BOTTOM)
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.size = root.size
	root.add_child(bg)
	if film != null:
		root.add_child(film)
		return root
	var painted := cast_path(id)
	if painted == "":
		painted = paired_path(id, false, talk)
	if painted != "":
		var pic := TextureRect.new()
		pic.texture = load(painted)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.size = root.size
		root.add_child(pic)
		return root
	var path := DIR + id + ("_talk" if talk and variant(DIR + id, "_talk") else "")
	var bust := TextureRect.new()
	bust.texture = load(path + ".png")
	bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bust.size = root.size
	var mat := ShaderMaterial.new()
	mat.shader = RECOLOUR
	mat.set_shader_parameter("mask_tex", load(path + "_mask.png"))
	var hair_c := _col(look.get("hair"), Color("#3b2a22"))
	if id.begins_with("s4_") and not look.has("set4_hair"):  # (an older look: the hair as its 3D model wears it, the sheet's)
		var lk := {"body": look.get("body", "female")}
		Set4Pilot.set_hair(lk, Set4Pilot.hairs(String(lk["body"]) == "male").find(set4_hair_of(look)))
		hair_c = Color(lk["hair"]) if set4_hair_of(look) in Set4Pilot.hairs(String(lk["body"]) == "male") else Color(Set4Pilot.HAIR_HEX.get(set4_hair_of(look), "#3b2a22"))
	mat.set_shader_parameter("hair_col", hair_c)
	mat.set_shader_parameter("eye_col", _col(look.get("eyes"), Color("#2a5fd0")))
	var tones: Array = Chibi.SKIN_TONES
	mat.set_shader_parameter("skin_col", tones[clampi(int(look.get("skin", 1)), 0, tones.size() - 1)])
	mat.set_shader_parameter("skin_base", _skin_base(id))
	if _has(path + "_trim.png"):  # (the set 4 hardsuit's piping: the look's SUIT colour, its trim)
		mat.set_shader_parameter("trim_tex", load(path + "_trim.png"))
		mat.set_shader_parameter("has_trim", true)
		mat.set_shader_parameter("trim_col", _col(look.get("suit"), Color("#ff7a1a")))
	bust.material = mat
	root.add_child(bust)
	if id.begins_with("s5_"):  # (the hair on its own layer over the bald base, through the same recolour: its hair key only)
		var hid := DIR + "s5h_%s%s" % [id.substr(3), set4_hair_of(look)]
		var hair := TextureRect.new()
		hair.texture = load(hid + ".png")
		hair.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hair.size = root.size
		var hm := ShaderMaterial.new()
		hm.shader = RECOLOUR
		hm.set_shader_parameter("mask_tex", load(hid + "_mask.png"))
		hm.set_shader_parameter("hair_col", hair_c)
		hm.set_shader_parameter("skin_col", tones[clampi(int(look.get("skin", 1)), 0, tones.size() - 1)])  # (its edges' skin)
		hm.set_shader_parameter("skin_base", _skin_base(id))
		hair.material = hm
		root.add_child(hair)
	return root


## A pilot with a mod's hairstyle, which none of the busts has: the picture is taken of the 3D pilot, as PILOT COMMS films them (_film).
static func _filmed(look: Dictionary) -> bool:
	return look.has("hair_part") and not Set4Pilot.HAIR.of(look).is_empty() and layer_id(look).left(3) in ["s4_", "s5_"]


## The look as the busts show it: in the hardsuit, with no hat, glasses or jacket.
static func _bare(look: Dictionary) -> Dictionary:
	var lk := look.duplicate()
	lk["cos"] = {"hardsuit": Set4Pilot.FIT.worn(look, "hardsuit").get("id", "")}
	return lk


## The models in that picture: the pilot, and a mod's hardsuit and hair. Only named here, none is opened.
static func _models(look: Dictionary) -> Array:
	var was := Cosmetics.ahead
	Cosmetics.ahead = func(_path): pass
	var lk := _bare(look)
	var path := Set4Figure.model_of(lk)
	var hair: String = Set4Pilot.HAIR.of(lk).model if Set4Pilot.HAIR.whole(path).is_empty() else ""
	var out := [path, Set4Pilot.OUTFIT.suit(lk, path), hair].filter(func(f): return f != "")
	Cosmetics.ahead = was
	return out


## The game closing with one still being made: waited for, as CustomPilots._let_go.
static var _films := []
static func _let_go() -> void:
	for job in _films:
		CustomPilots._collect(job)
		job["face"].model.free()
		job["feed"].free()
	_films.clear()


## The picture of a pilot who is filmed, null if the model has no face to draw on (a mod's may not): then it's the bust. The models are
## read, and the face prepared, in the background.
static func _film(look: Dictionary, talk: bool) -> Control:
	var tree := Engine.get_main_loop() as SceneTree
	var held := []
	for f in _models(look):
		var asked := ResourceLoader.load_threaded_request(f) == OK
		while asked and ResourceLoader.load_threaded_get_status(f) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.process_frame
		held.append(ResourceLoader.load_threaded_get(f) if asked else null)
	if held.is_empty() or not held[0] is PackedScene:
		return null
	var path: String = held[0].resource_path
	if not Set4Pilot.HAIR.whole(path).is_empty() and not Set4Pilot.HAIR.stands(path):
		return await _film(look, talk)  # (a mod's whole pilot that can't be worn: now it's the game's, as in the base)
	var lk := _bare(look)
	var male := int(String(look.get("body", "female")) == "male")
	var feed: SubViewport = load("res://scripts/pilot_comms/feed.gd").new()  # (not loaded with this script: only such a pilot needs it)
	var face = feed.Face.new()
	face.suit = Set4Pilot.OUTFIT.suit(lk, path)
	var job := {"face": face, "feed": feed, "held": held, "good": false}
	job["task"] = WorkerThreadPool.add_task(func(): feed.Face.Atlas.draw(); job["good"] = face.prepare(male, lk, held[0]), false, "filmed portrait")
	_films.append(job)
	Crash.at_quit(_let_go)
	while not WorkerThreadPool.is_task_completed(job["task"]):
		await tree.process_frame
	CustomPilots._collect(job)
	_films.erase(job)
	if not job["good"]:
		face.model.free()
		feed.free()
		return null
	face.finish(lk)
	feed.setup(Vector2i(SIZE, SIZE))
	feed.use(face)
	feed.animate(-2.43 * male, 0, 2 if talk else -1, Vector4.ZERO)  # (the moment the head is level: feed.gd's "phase" is 0)
	feed._cam.position.z = 1.05  # (the head as big as on the busts, over their background)
	feed._cam.environment.background_mode = Environment.BG_CLEAR_COLOR
	feed.transparent_bg = true
	feed.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var pic := TextureRect.new()
	pic.size = Vector2(SIZE, SIZE)
	pic.add_child(feed)  # (drawn before the picture it's in, and freed with it)
	pic.texture = feed.get_texture()
	return pic


static func _col(v: Variant, fallback: Color) -> Color:
	if v is Color:
		return v
	if v is String and Color.html_is_valid(v):
		return Color.html(v)
	return fallback


static func _render(look: Dictionary, talk: bool, tex: ImageTexture, tries := 0) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or DisplayServer.get_name() == "headless":
		return
	var film: Control = await _film(look, talk) if _filmed(look) else null
	var vp := _take_vp(tree)
	vp.add_child(build(look, talk, film))
	_stamp_n = _stamp_n % 4094 + 1  # (1..4094: never all black, never all white)
	var stamp := _stamp_n
	for r in _stamp_rects(stamp):
		vp.add_child(r)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	for i in 2 + tries:
		await RenderingServer.frame_post_draw
	if not is_instance_valid(vp):
		return
	if tries >= MAX_TRIES:  # (the last go: the read that waits for the GPU, which can't come too early)
		_read_slow(vp, tex, look, talk, tries, stamp)
		return
	# Read back without waiting on the GPU (perf, 2026-10-20): Texture2D.get_image() stalls the main thread
	# until every frame in flight is done (~15-30 ms); the HUD makes the flight's portraits in the mission's
	# first second, a stall each. The RenderingDevice's async read hands the pixels over a frame or two
	# later; the Compatibility renderer (no RenderingDevice) reads them the old way.
	# (The RenderingDevice may only be used on the render thread: with a separate render thread
	# (scripts/render_thread.gd) the read is started there, and its pixels picked up here;
	# with the default model call_on_render_thread runs it here and now.)
	if RenderingServer.get_rendering_device() != null:
		var got := [PackedByteArray()]  # (not handed back by call_deferred: while the render thread loads a file for the ResourceLoader, a deferred call stays on it)
		var done := Semaphore.new()
		RenderingServer.call_on_render_thread(_read_on_render_thread.bind(vp.get_texture().get_rid(), got, done))
		while not done.try_wait():
			await tree.process_frame
			if not is_instance_valid(vp):
				return
		_apply(got[0], vp, tex, look, talk, tries, stamp)
		return
	_read_slow(vp, tex, look, talk, tries, stamp)


static func _read_on_render_thread(vtex: RID, got: Array, done: Semaphore) -> void:
	var rd := RenderingServer.get_rendering_device()
	var rid := RenderingServer.texture_get_rd_texture(vtex)
	if rid.is_valid() and rd.texture_get_format(rid).format in [RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB]:
		# (Never a lambda here: a read still on its way as the game closes is let go of after the scripts are gone, and a
		# lambda takes its script with it, which crashed the exit. 2026-12-13, 2 closes in 45 of a short mission.)
		if rd.texture_get_data_async(rid, 0, _read_done.bind(got, done)) == OK:
			return
	done.post()  # (nothing in it: _apply reads it the old way)


static func _read_done(data: PackedByteArray, got: Array, done: Semaphore) -> void:
	got[0] = data
	done.post()


## THE STAMP: a number of this read-back's own in the picture's four corners (3 px squares, drawn over everything, a bit
## each of red, green and blue: 12 bits), checked when the pixels come back and then painted out. A target read before
## it was drawn holds whatever was in that memory: scraps of mask textures (the Developer 2026-11-06 #23 the creator's
## portrait; 2026-12-11 a wingman "blue with red hair", your own face flashing as you talk, its mouth-open frame being
## one of those) or an older portrait. Neither has this one's stamp.
const STAMP := 3  # px
const MAX_TRIES := 5
static var _stamp_n := 0


static func _stamp_at(i: int) -> Vector2i:
	return Vector2i((i & 1) * (SIZE - STAMP), (i >> 1) * (SIZE - STAMP))


static func _stamp_col(stamp: int, i: int) -> Color:
	var b := (stamp >> (i * 3)) & 7
	return Color(float(b & 1), float((b >> 1) & 1), float(b >> 2))


static func _stamp_rects(stamp: int) -> Array:
	var out := []
	for i in 4:
		var r := ColorRect.new()
		r.color = _stamp_col(stamp, i)
		r.position = Vector2(_stamp_at(i))
		r.size = Vector2(STAMP, STAMP)
		out.append(r)
	return out


static func _stamped(img: Image, stamp: int) -> bool:
	for i in 4:
		var c := img.get_pixelv(_stamp_at(i) + Vector2i.ONE)
		var w := _stamp_col(stamp, i)
		if absf(c.r - w.r) + absf(c.g - w.g) + absf(c.b - w.b) > 0.15:
			return false
	return true


## The read-back handed over, its stamp painted out with the pixels beside it; one without its stamp is drawn again (a
## frame longer each time, MAX_TRIES goes), keeping the blank till then.
static func _accept(img: Image, look: Dictionary, talk: bool, tex: ImageTexture, tries: int, stamp: int) -> void:
	if not _stamped(img, stamp):
		print("PORTRAIT garbled read-back (%s%s), try %d" % [layer_id(look), " talking" if talk else "", tries + 1])
		if tries < MAX_TRIES:
			_render(look, talk, tex, tries + 1)
		return
	for i in 4:
		var at := _stamp_at(i)
		img.blit_rect(img, Rect2i(at + Vector2i(STAMP if at.x == 0 else -STAMP, 0), Vector2i(STAMP, STAMP)), at)
	tex.set_image(img)


static func _apply(data: PackedByteArray, vp: Variant, tex: ImageTexture, look: Dictionary, talk: bool, tries: int, stamp: int) -> void:
	if data.size() != SIZE * SIZE * 4:
		_read_slow(vp, tex, look, talk, tries, stamp)
		return
	_accept(Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, data), look, talk, tex, tries, stamp)
	if is_instance_valid(vp):
		_give_vp(vp)


static func _read_slow(vp: Variant, tex: ImageTexture, look: Dictionary, talk: bool, tries: int, stamp: int) -> void:
	if not is_instance_valid(vp):
		return
	var img: Image = vp.get_texture().get_image()
	if img:
		img.convert(Image.FORMAT_RGBA8)
		_accept(img, look, talk, tex, tries, stamp)
	_give_vp(vp)
