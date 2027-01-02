class_name Cosmetics
extends RefCounted
## 2026-12-17 (the Developer: "clothing is still rewarded not bought from commisary"): an item is BOUGHT, at the COMMISSARY on your
## room's computer (its CLOTHING tab: IsoQuarters.shop_items), for its 'price' in data/wardrobe.json. A sortie's rolls are Beta-Bash
## cards only. What was earned before stays owned. Below, as it was first made:
## The WARDROBE: cosmetic rewards that outlive pilots (the Developer, 2026-10-10: "a variety of hairstyles,
## hats, accessories and other cosmetics ... graded according to what a mission might reward per difficulty
## ... kept across dead pilots, so there is SOME progression"). Looks only, never power.
##
##   data/wardrobe.json         the catalogue: id, name, slot, tier (starter, D..S, story), desc, the model's fields
##
## 2026-11-03 (the Developer: "Wardrobe still works on the old model system, everything needs obsoleting and we can
## start filling with new goodies"): the old pixel-head catalogue (data/cosmetics.json: hair, hats, auras... drawn by
## data/cosmetics_atlas.json) is MOTHBALLED. The catalogue is now data/wardrobe.json, for the Set 4 pilot models, and
## starts empty: no old item is worn or rolled (an old loadout id isn't in it, so loadout() drops it), every debrief
## roll falls back to a Beta-Bash card. Old "cos:" unlocks stay in the accounts, unused. The drawing code below
## (layers, hair_info, icon) is the old chibi's and finds nothing to draw.
##
## Owning: a starter item is everyone's; anything else is an account unlock "cos:<id>" (Pilots.grant_unlock),
## so a dead pilot's successor keeps the whole wardrobe. Beta-Bash cards ride the same rolls ("card:<id>").
## Wearing: the account's LOADOUT (Pilots.account["wardrobe"]: slot -> item id), copied onto whichever pilot
## is flying as look["cos"] (apply_to / apply_to_me), so it travels with the look everywhere a look goes: the
## lounge chibi, the multiplayer "hello" (other players see it), the Hall of Heroes entry.
## Drawing: Chibi (scripts/chibi.gd) asks layers() / hair_info() for the pixel-head art and mesh_items()
## for the 3D bits on the body.
## Rewards: debrief_rewards() at the debrief (main.gd _show_results): a sortie's DIFFICULTY letter decides
## the tier rolled (a small chance of the tier above), the mission status how many rolls; a story mission's
## first completion gives its signature item.

const CATALOGUE := "res://data/wardrobe.json"
const ATLAS_INDEX := "res://data/cosmetics_atlas.json"  # (the old pixel art's, mothballed)
const OVERLAY_ATLAS := "res://assets/sprites/pilot_cosmetics.png"
const HAIR_ATLAS := "res://assets/sprites/pilot_hair_cos.png"
const SLOTS := ["jacket", "outfit", "top", "bottom", "legwear", "shoes", "hardsuit", "head", "eyes", "acc"]
const ROLL_TIERS := ["D", "C", "B", "A", "S"]
const TIERS := ["starter", "D", "C", "B", "A", "S", "story"]
const TIER_COLOURS := {"starter": Color(0.7, 0.74, 0.8), "D": Color(0.5, 0.85, 1.0), "C": Color(0.5, 1.0, 0.5), "B": Color(1.0, 0.8, 0.3),
	"A": Color(1.0, 0.5, 0.25), "S": Color(1.0, 0.3, 0.45), "story": Color(0.85, 0.95, 0.4)}
const TIER_NAMES := {"starter": "ISSUE", "D": "D", "C": "C", "B": "B", "A": "A", "S": "S", "story": "STORY"}
## The overlay layers on the pixel head, bottom to top (one quad: shaders/pixel_cosmetic.gdshader).
const LAYER_ORDER := ["face", "eyes", "acc", "hat", "aura"]
const FX := {"glow": 1, "sparkle": 2, "charge": 3, "rainbow": 4}
const HAIR_FX := {"flame": 1, "starlight": 2}

static var _cat := {}
static var _items := {}
static var _index := {}
static var _opened := {}  # [an item, the field, its part, the model] -> whether that one can be worn (opens)
static var _last: PackedScene  # the last model found good, which is put on next: not read from the disk twice
static var ahead := Callable()  # set while models are only asked for (Set4Figure.request): called with each that isn't opened yet
static var _cards: Array = []
static var _overlay_tex: Texture2D
static var _hair_tex: Texture2D


## The Pilots autoload, looked up rather than named: Chibi (and so this) must still compile in tool scripts
## run without the autoloads (tools/preview_chibi.gd ...). No Pilots = nothing owned, no loadout.
static func _p():
	var ml := Engine.get_main_loop()
	return (ml as SceneTree).root.get_node_or_null("Pilots") if ml is SceneTree else null


static func _load() -> void:
	if not _cat.is_empty():
		return
	var d = Mods.read_json(CATALOGUE)
	_cat = d if d is Dictionary else {}
	for k in ["slot_names", "rolls", "story_rewards"]:
		if _cat.has(k) and not _cat[k] is Dictionary:
			_cat.erase(k)
			Mods.problem_in(CATALOGUE, "\"%s\" must be an object: left out" % k, k)
	_cat["items"] = (_cat["items"] as Array).filter(_usable) if _cat.get("items") is Array else []
	for it in _cat["items"]:
		_items[it.id] = it
	var x = JSON.parse_string(FileAccess.get_file_as_string(ATLAS_INDEX))
	_index = x if x is Dictionary else {}


## How the paths of the game's own models for a slot begin.
const MODELS := {"head": ["res://assets/wardrobe/hats/"], "eyes": ["res://assets/wardrobe/eyes/"], "jacket": ["res://assets/wardrobe/jackets/",
	"res://assets/pilots/set4/bm_", "res://assets/pilots/set4/ct_", "res://assets/pilots/set4/jk2_", "res://assets/pilots/set4/mbm_",
	"res://assets/pilots/set4/mct_", "res://assets/pilots/set4/mjk_", "res://assets/pilots/set4/mpf_", "res://assets/pilots/set4/pf_"]}


## Whether the game can use an item. What it can't read in one it can is taken out of it here, so nothing that reads an item checks
## it again. A mod's mistakes, each said in the log and on the MODS page.
static func _usable(it) -> bool:
	var id = it.get("id") if it is Dictionary else null
	if not id is String or id == "":
		return _note(it, "", "has no \"id\", in text: left out")
	for k in ["name", "slot", "tier"]:
		if not it.get(k) is String:
			return _note(it, k, "needs a \"%s\", in text: left out" % k)
	if not it.slot in SLOTS:
		return _note(it, "slot", "\"slot\" can be %s: left out" % ", ".join(SLOTS))
	for k in ["desc", "story", "render", "fx", "shape"]:
		if it.has(k) and not it[k] is String:
			_drop(it, k, "must be text")
	if it.has("price") and not (it.price is float or it.price is int):
		_drop(it, "price", "must be a number")
	for k in ["fitted", "clip", "jackets"]:
		if it.has(k) and not it[k] is bool:
			_drop(it, k, "must be true or false")
	if it.has("bodies"):
		var known: Array = it.bodies.filter(func(b): return b is String and Set4Pilot.PREFIX.has(b)) if it.bodies is Array else []
		if known.is_empty():
			_drop(it, "bodies", "must be a list with \"female\" or \"male\"")
		elif known != it.bodies:
			it.bodies = known
			_note(it, "bodies", "\"bodies\" can hold \"female\" and \"male\": the rest left out")
	if it.slot == "jacket":
		return _cuts(it)
	if it.slot in Set4Pilot.OUTFIT.COVERS:
		return _outfit(it)
	if it.slot in ["head", "eyes"] and not _there(it.get("model")):
		return _note(it, "model", "\"model\": %s isn't there: left out" % _short(it.get("model")), _short(it.get("model")))
	if it.slot == "head" and Set4Hat.fit_of(it).is_empty():
		return _note(it, "fit", "a new hat needs a \"fit\" with scale, up, fwd and pitch: left out")
	return true


## A jacket's cuts, by the start of a pilot model's name ("master_"; "master" is taken for it): those the game can use. One for the
## dog's or the frog's file alone goes with the men's.
static func _cuts(it: Dictionary) -> bool:
	var pre: Array = Set4Pilot.PREFIX.female.values() + Set4Pilot.PREFIX.male.values()
	var out := {}
	var worn := false
	for k: String in (it.cuts if it.get("cuts") is Dictionary else {}):
		var p := k + "_" if k + "_" in pre else k
		var base := pre.any(func(x): return p.begins_with(x))
		if not base and not Set4Pilot.PETS.keys().any(func(pet): return p.begins_with(pet)):
			_note(it, "cuts", "cuts \"%s\" isn't a pilot model's (master_, msf_, m_, msm_): left out" % _short(k))
		elif not _there(it.cuts[k]):
			_note(it, "cuts", "cuts \"%s\": %s isn't there: left out" % [k, _short(it.cuts[k])], _short(it.cuts[k]))
		else:
			out[p] = it.cuts[k]
			worn = worn or base
	if not worn:
		return _note(it, "cuts", "a jacket with no \"cuts\" the game can use: left out")
	it.cuts = out
	return true


## An outfit's or a garment's models, one for each body, those that are there; the parts it "covers", and whether "jackets" go over it, as said or the usual.
## A hardsuit takes the place of the whole suit, and can have models of its own "under_jacket" (Set4Outfit.under_jacket) and a "suit_mask".
static func _outfit(it: Dictionary) -> bool:
	it.models = _bodies(it, "models")
	if it.models.is_empty():
		return _note(it, "models", "no \"models\" the game can use: left out")
	if it.slot == "hardsuit":
		if it.has("covers"):
			_drop(it, "covers", "isn't for a hardsuit, which takes the place of the whole suit")
		it.under_jacket = _bodies(it, "under_jacket")
		it.suit_mask = _bodies(it, "suit_mask", _pictured, "isn't a .png, .jpg or .webp that is there")
		for key in ["under_jacket", "suit_mask"]:
			for body: String in it[key].keys():
				if not it.models.has(body):
					_note(it, key, "%s \"%s\" needs a model in \"models\" too: left out" % [key, body])
					it[key].erase(body)
	elif not it.has("jackets"):
		it.jackets = not it.slot in ["outfit", "top"]
	var known: Array = Set4Pilot.OUTFIT.PARTS.keys()
	if it.has("covers") and not (it.covers is Array and it.covers.all(func(p): return p in known)):
		_drop(it, "covers", "must be a list of %s" % ", ".join(known))
	it.covers = known.filter(func(p): return p in it.get("covers", Set4Pilot.OUTFIT.COVERS[it.slot]))  # (in one order: the cut bodies are kept by it)
	return true


## The models in an item's field, by body, that are there; or other files, by how to see that.
static func _bodies(it: Dictionary, key: String, there := _there, why := "isn't there") -> Dictionary:
	var out := {}
	if it.has(key) and not it[key] is Dictionary:
		_note(it, key, "\"%s\" must be an object with \"female\" or \"male\": left out" % key)
	for body: String in (it[key] if it.get(key) is Dictionary else {}):
		if not Set4Pilot.PREFIX.has(body):
			_note(it, key, "\"%s\" can hold \"female\" and \"male\", not \"%s\": left out" % [key, _short(body)])
		elif not there.call(it[key][body]):
			_note(it, key, "%s \"%s\": %s %s: left out" % [key, body, _short(it[key][body]), why], _short(it[key][body]))
		else:
			out[body] = it[key][body]
	return out


static func _there(path) -> bool:
	return path is String and ResourceLoader.exists(path, "PackedScene")


## Whether Mods.picture() can have it.
static func _pictured(path) -> bool:
	return path is String and path.begins_with("res://") and not path.contains("..") and path.get_extension().to_lower() in Mods.RAW_IMG \
			and (ResourceLoader.exists(path) or FileAccess.file_exists(path))


## Whether the model in an item's field (and its part: the body, or a jacket's cut) can be worn: a jacket's has a mesh named "jacket..", clothes
## have the bones of the body's pilots. A mod's is opened to see, and its pictures with it: when it's first worn or bought, and by look_over().
## (All of a mod's, opened as the catalogue is read, held the game for seconds.)
static func opens(it: Dictionary, field: String, part := "") -> bool:
	var path: String = it[field] if part == "" else it[field][part]
	if path.ends_with(".glb") and MODELS.get(it.slot, []).any(func(own): return path.begins_with(own)) and not Mods.replaces(path):
		return ResourceLoader.exists(path)
	var key := _key(it, field, part)
	if not _opened.has(key):
		if ahead.is_valid():
			ahead.call(path)
			return true
		var ps := load(path) as PackedScene  # (a picture or a sound passes for one until it's loaded)
		var n := ps.instantiate() if ps != null and ps.can_instantiate() else null
		var why := "isn't a model"
		if n is Node3D:
			why = Set4Pilot.OUTFIT.misfit(n, part) if it.slot in Set4Pilot.OUTFIT.COVERS else ""
			if it.slot == "jacket" and n.find_children("jacket*", "MeshInstance3D", true, false).is_empty():
				why = "has no mesh named \"jacket..\""
			if why == "" and it.slot == "hardsuit" and it.get("suit_mask", {}).has(part) and not Set4Pilot.OUTFIT.masked(n, it.suit_mask[part]):
				_note(it, "suit_mask", "suit_mask \"%s\": %s isn't a picture of the size of a texture in %s: not used on it" % [part, _short(it.suit_mask[part]), _short(path)], _short(it.suit_mask[part]))
		if n != null:
			n.free()
		_opened[key] = why == ""
		if why == "":
			_last = ps
		else:
			_note(it, field, "%s: %s %s: not worn" % [field if part == "" else "%s \"%s\"" % [field, part], _short(path), why], path)
	return _opened[key]


static func _key(it: Dictionary, field: String, part: String) -> Array:
	return [it.get("id"), field, part, it[field] if part == "" else it[field][part]]


## Where an item has its models, each [field, part] for opens().
static func _models(it: Dictionary) -> Array:
	if it.slot in ["head", "eyes"]:
		return [["model", ""]]
	var out := []
	for field in ["cuts"] if it.slot == "jacket" else ["models", "under_jacket"] if it.slot == "hardsuit" else ["models"] if it.slot in Set4Pilot.OUTFIT.COVERS else []:
		for part: String in it[field]:
			out.append([field, part])
	return out


## Those that somebody can wear it with: a suit for under a jacket, or a jacket's cut for the dog alone, isn't enough.
static func _needed(it: Dictionary) -> Array:
	return _models(it).filter(func(m): return m[0] != "under_jacket" and not Set4Pilot.PETS.keys().any(func(pet): return m[1].begins_with(pet)))


static func _wearable(it: Dictionary) -> bool:
	var models := _needed(it)
	return models.is_empty() or models.any(func(m): return opens(it, m[0], m[1]))


## Whether an item is known to be one that nobody can wear: its models were all opened, and none was good. (Opens none itself.)
static func broken(it: Dictionary) -> bool:
	var models := _needed(it)
	return not models.is_empty() and models.all(func(m): return not _opened.get(_key(it, m[0], m[1]), true))


## Opens every model the mods bring, for the MODS page (Mods.look_over): what's wrong with one is said there before anybody wears it.
static func look_over() -> void:
	for it: Dictionary in items():
		for m: Array in _models(it):
			opens(it, m[0], m[1])
	_last = null


static func _drop(it: Dictionary, key: String, why: String) -> void:
	_note(it, key, "\"%s\" %s: left out" % [key, why])
	it.erase(key)


## A mistake in an item's field (key), said once for the mod that made it; model: the file it's about.
static func _note(it, key: String, s: String, model := "") -> bool:
	var id := str(it.id) if it is Dictionary and it.has("id") else "an item"
	print("WARDROBE: %s %s" % [id, s])
	Mods.problem_in(CATALOGUE, "%s %s" % [id, s], id + "." + key if it is Dictionary and it.has(key) else id, model)
	return false


static func _short(v) -> String:
	return str(v).left(120)


static func items() -> Array:
	_load()
	return _cat.get("items", [])


static func item(id: String) -> Dictionary:
	_load()
	return _items.get(id, {})


static func by_slot(slot: String) -> Array:
	return items().filter(func(it): return String(it["slot"]) == slot)


static func slot_name(slot: String) -> String:
	_load()
	return str(_cat.get("slot_names", {}).get(slot, slot.to_upper()))


static func rules() -> Dictionary:
	_load()
	return _cat.get("rolls", {"victory": 2, "pyrrhic": 1, "bump_chance": 0.0})


static func overlay_texture() -> Texture2D:
	if _overlay_tex == null:
		_overlay_tex = load(OVERLAY_ATLAS)
	return _overlay_tex


static func hair_texture() -> Texture2D:
	if _hair_tex == null:
		_hair_tex = load(HAIR_ATLAS)
	return _hair_tex


static func _col(v, fallback: Color) -> Color:
	return Color.html(String(v)) if v is String and Color.html_is_valid(v) else fallback


# ---------------------------------------------------------------- owning and wearing

static func owned(id: String) -> bool:
	var it := item(id)
	if it.is_empty():
		return false
	var pl = _p()
	return String(it["tier"]) == "starter" or (pl != null and pl.has_unlock("cos:" + id))


## What it costs at the COMMISSARY (0 = not for sale: a starter item, issued).
static func price(id: String) -> int:
	return int(item(id).get("price", 0))


## Bought (the COMMISSARY has checked the credits and takes them): the account's. False = owned already, not for sale, or nothing in it can be worn.
static func buy(id: String) -> bool:
	var pl = _p()
	var it := item(id)
	return pl != null and price(id) > 0 and not owned(id) and _wearable(it) and pl.grant_unlock("cos:" + id, "commissary")


## The account's loadout (slot -> item id; a slot left out = nothing / the creator's own hair). An id no
## longer in the catalogue (a retired item, e.g. "acc_headset", the Comms Headset dropped 2026-10-25: no
## headsets) is left out, so an old save loads clean and the next apply forgets it; its "cos:" unlock stays
## in the account, unused. Elsewhere an unknown id is skipped already (item() = {}, owned() = false).
static func loadout() -> Dictionary:
	var pl = _p()
	if pl == null:
		return {}
	var lo = pl.account.get("wardrobe", {})
	if not lo is Dictionary:
		return {}
	var out := {}
	for s in lo:
		if String(s) == "trim" or not item(String(lo[s])).is_empty():
			out[s] = lo[s]
	return out


## Save the account's loadout and put it on the pilot I'm flying (and save that).
static func set_loadout(lo: Dictionary) -> void:
	var clean := {}
	for s in lo:
		var id := String(lo[s])
		if s in SLOTS and id != "" and owned(id) and String(item(id)["slot"]) == s:
			clean[s] = id
	if ChibiOutfits.TRIMS.has(String(lo.get("trim", ""))):
		clean["trim"] = String(lo["trim"])  # the hardsuit's TRIM colour (ChibiOutfits.TRIMS; none = the pilot's own colour)
	var pl = _p()
	if pl == null:
		return
	pl.account["wardrobe"] = clean
	pl.save_account()
	apply_to_me()


## look["cos"] = the loadout (only what is owned); the pilot hardsuit with the loadout's TRIM and the RANK of
## rec, the pilot record (scripts/chibi_outfits.gd: look "outfit", "rank", "trim"). Returns the look.
static func apply_to(look: Dictionary, lo: Dictionary = {}, rec: Dictionary = {}) -> Dictionary:
	var src := loadout() if lo.is_empty() else lo
	ChibiOutfits.dress(look, rec, String(src.get("trim", "")))
	var cos := {}
	for s in src:
		var id := String(src[s])
		if s in SLOTS and owned(id):
			cos[s] = id
	if cos.is_empty():
		look.erase("cos")
	else:
		look["cos"] = cos
	return look


static func apply_to_me() -> void:
	var pl = _p()
	if pl == null or pl.me.is_empty() or pl.is_stand_in():
		return
	var lk: Dictionary = pl.me.get("look", {})
	apply_to(lk, {}, pl.me)
	pl.me["look"] = lk
	pl.save_pilot()


# ---------------------------------------------------------------- drawing (Chibi)

## The head-art class a look's cosmetics are fitted to (make_cosmetics.py CLASSES).
static func head_class(look: Dictionary) -> String:
	var hk := String(look.get("head", "human"))
	if hk == "doomer":
		return "wojak"
	if hk in ["frog", "apu", "peepo", "wojak", "doge", "chad"]:
		return hk
	return "human"


static func _worn(look: Dictionary) -> Dictionary:
	var c = look.get("cos", {})
	return c if c is Dictionary else {}


## The overlay layers to draw on a look's pixel head, bottom to top: [{entry, a, b, glow, fx, clip, id}].
static func layers(look: Dictionary) -> Array:
	_load()
	var worn := _worn(look)
	if worn.is_empty() or _index.is_empty():
		return []
	var cls := head_class(look)
	var out: Array = []
	for slot in LAYER_ORDER:
		var id := String(worn.get(slot, ""))
		var it := item(id)
		if it.is_empty() or String(it.get("render", "")) != "overlay":
			continue
		var ents: Dictionary = _index.get("overlay", {}).get("entries", {}).get(id, {})
		if not ents.has(cls):
			continue
		out.append({"id": id, "entry": int(ents[cls]), "a": _col(it.get("a"), Color("#8a8e96")), "b": _col(it.get("b"), Color("#3a3e4a")),
			"glow": _col(it.get("glow"), Color("#5ad8ff")), "fx": int(FX.get(String(it.get("fx", "")), 0)), "clip": bool(it.get("clip", false))})
	return out


## The top-left texel of an overlay entry's cell for a direction (0 front .. 4 back).
static func entry_cell(entry: int, dir: int) -> Vector2i:
	var ov: Dictionary = _index.get("overlay", {})
	var cols := int(ov.get("cols", 20))
	var cs: Array = ov.get("cell", [48, 56])
	var k := entry * 5 + dir
	return Vector2i((k % cols) * int(cs[0]), (k / cols) * int(cs[1]))


static func overlay_cell_size() -> Vector2i:
	_load()
	var cs: Array = _index.get("overlay", {}).get("cell", [48, 56])
	return Vector2i(int(cs[0]), int(cs[1]))


## A cosmetic hairstyle on a human head: {row (in hair_texture()), fx} or {} (the look's own hair).
static func hair_info(look: Dictionary) -> Dictionary:
	_load()
	if String(look.get("head", "human")) != "human" or String(look.get("head_row", "")) != "":
		return {}
	var id := String(_worn(look).get("hair", ""))
	var it := item(id)
	if it.is_empty() or String(it.get("render", "")) != "hair":
		return {}
	var key := id + ("_m" if String(look.get("body", "female")) == "male" else "_f")
	var rows: Dictionary = _index.get("hair", {}).get("rows", {})
	if not rows.has(key):
		return {}
	return {"row": int(rows[key]), "fx": int(HAIR_FX.get(String(it.get("fx", "")), 0))}


## The 3D cosmetics on a look's body: [item dict].
static func mesh_items(look: Dictionary) -> Array:
	var out: Array = []
	for slot in _worn(look):
		var it := item(String(_worn(look)[slot]))
		if not it.is_empty() and String(it.get("render", "")) == "mesh":
			out.append(it)
	return out


# ---------------------------------------------------------------- rewards

## THE COUPLING to the trading cards (kept to this one function so a merge can fix it in one place): the
## reward cards as [{id, name, tier}], from data/beta_bash.json (Beta-Bash: each card's "unlock" tier and
## "id") if it exists, else data/battlemon.json (no "unlock" field: every card counts as starter = owned).
static func reward_cards() -> Array:
	if not _cards.is_empty():
		return _cards
	var path := "res://data/beta_bash.json" if FileAccess.file_exists("res://data/beta_bash.json") else "res://data/battlemon.json"
	var d = Mods.read_json(path)
	var cards: Array = d.get("cards", []) if d is Dictionary else (d if d is Array else [])
	for c in cards:
		if not c is Dictionary:
			continue
		var nm := String(c.get("name", c.get("id", "?")))
		var id := String(c.get("id", nm)).to_lower().replace(" ", "_")
		var tier := String(c.get("unlock", "starter"))
		_cards.append({"id": id, "name": nm, "tier": tier if tier in TIERS else "starter"})
	return _cards


## Everything a roll of `tier` can give: [{uid ("cos:x" / "card:y"), kind, id, name, tier, slot}].
static func pool(tier: String, kind := "") -> Array:
	var out: Array = []
	if kind == "" or kind == "cos":
		for it in items():
			if String(it["tier"]) == tier:
				out.append({"uid": "cos:" + String(it["id"]), "kind": "cos", "id": String(it["id"]), "name": String(it["name"]), "tier": tier, "slot": String(it["slot"])})
	if kind == "" or kind == "card":
		for c in reward_cards():
			if String(c["tier"]) == tier:
				out.append({"uid": "card:" + String(c["id"]), "kind": "card", "id": String(c["id"]), "name": String(c["name"]), "tier": tier, "slot": "card"})
	return out


static func _has(uid: String, have: Dictionary) -> bool:
	return have.has(uid) if have != null and not have.is_empty() else (_p() != null and _p().has_unlock(uid))


## One debrief's rolls (pure: nothing granted). tier: the sortie's DIFFICULTY letter; grade: the mission
## status id. `have`: owned unlock ids to avoid (tests pass their own; {} = the account's). Each roll: the
## sortie's own tier (bump_chance, 0 since LJ round 3 report #8: never the one above, a C sortie never
## pays a B), a Beta-Bash card not owned yet (clothing is bought, not rolled);
## a tier you own all of falls back down the tiers; nothing left = no reward.
static func roll(tier: String, grade: String, rng: RandomNumberGenerator, have := {}) -> Array:
	var r := rules()
	var n := 0
	if grade == MissionStatus.VICTORY:
		n = int(r.get("victory", 2))
	elif grade == MissionStatus.PYRRHIC:
		n = int(r.get("pyrrhic", 1))
	var ti := ROLL_TIERS.find(tier)
	if ti < 0 or n <= 0:
		return []
	var got: Array = []
	var taken := {}
	for k in n:
		var t := ti
		if rng.randf() < float(r.get("bump_chance", 0.0)):
			t = mini(ti + 1, ROLL_TIERS.size() - 1)
		var pick := {}
		for tt in range(t, -1, -1):
			var cands := pool(ROLL_TIERS[tt], "card").filter(func(e): return not taken.has(e["uid"]) and not _has(e["uid"], have))
			if not cands.is_empty():
				pick = cands[rng.randi_range(0, cands.size() - 1)]
				break
		if pick.is_empty():
			continue
		pick["rolled"] = ROLL_TIERS[t]
		taken[pick["uid"]] = true
		got.append(pick)
	return got


## The debrief's rewards for this machine's player, granted to the account: [{uid, kind, id, name, tier,
## slot, new, why}]. tier "" (no DIFFICULTY: an operation, the demo sortie) rolls as C; a story mission rolls
## nothing but its signature item on its first completion (success: Story.success()).
static func debrief_rewards(tier: String, grade: String, story_id := "", story_ok := false, is_story := false, rng: RandomNumberGenerator = null) -> Array:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var out: Array = []
	if is_story:
		var sig := String(rules_story().get(story_id, ""))
		if story_ok and sig != "" and not item(sig).is_empty() and _wearable(item(sig)):
			var it := item(sig)
			var e := {"uid": "cos:" + sig, "kind": "cos", "id": sig, "name": String(it["name"]), "tier": "story", "slot": String(it["slot"]), "why": "FIRST COMPLETION"}
			e["new"] = _p().grant_unlock(e["uid"], story_id)
			if e["new"]:
				out.append(e)
		return out
	for e in roll(tier if tier != "" else "C", grade, rng):
		e["new"] = _p().grant_unlock(e["uid"], "%s %s" % [tier if tier != "" else "-", grade])
		e["why"] = "%s TIER %s" % [String(e["rolled"]), "VICTORY" if grade == MissionStatus.VICTORY else "PYRRHIC VICTORY"]
		out.append(e)
	return out


static func rules_story() -> Dictionary:
	_load()
	return _cat.get("story_rewards", {})


# ---------------------------------------------------------------- icons (the WARDROBE's tiles)

## A tile icon: {tex (an AtlasTexture of one cell), palette (PackedColorArray: shaders/cosmetic_icon.gdshader)},
## or {} for the 3D items (the WARDROBE draws those as a swatch). `look`: whose hair / skin colours.
static func icon(it: Dictionary, look: Dictionary) -> Dictionary:
	_load()
	var id := String(it.get("id", ""))
	match String(it.get("render", "")):
		"overlay":
			var ents: Dictionary = _index.get("overlay", {}).get("entries", {}).get(id, {})
			if not ents.has("human") or overlay_texture() == null:
				return {}
			var at := AtlasTexture.new()
			at.atlas = overlay_texture()
			at.region = Rect2(Vector2(entry_cell(int(ents["human"]), 0)), Vector2(overlay_cell_size()))
			return {"tex": at, "palette": icon_palette(it, look)}
		"hair":
			var lk := look.duplicate()
			lk["head"] = "human"
			lk.erase("head_row")
			lk["cos"] = {"hair": id}
			var hi := hair_info(lk)
			if hi.is_empty() or hair_texture() == null:
				return {}
			var at := AtlasTexture.new()
			at.atlas = hair_texture()
			at.region = Rect2(0, int(hi["row"]) * 64, 48, 64)
			var ch := Chibi.new()
			ch.look = lk
			var pal := ch.head_palette()
			ch.free()
			if int(hi["fx"]) == 1:  # (the flame's colours, as the head shader paints them)
				pal[Chibi.P_HAIR_HI] = Color(1.0, 0.85, 0.3)
				pal[Chibi.P_HAIR] = Color(1.0, 0.5, 0.08)
				pal[Chibi.P_HAIR_SH] = Color(0.85, 0.22, 0.04)
				pal[Chibi.P_HAIR_DEEP] = Color(0.55, 0.08, 0.03)
			return {"tex": at, "palette": pal}
	return {}


## The overlay palette for an item (keep in sync with shaders/pixel_cosmetic.gdshader's pal()).
static func icon_palette(it: Dictionary, look: Dictionary) -> PackedColorArray:
	var a := _col(it.get("a"), Color("#8a8e96"))
	var b := _col(it.get("b"), Color("#3a3e4a"))
	var g := _col(it.get("glow"), Color("#5ad8ff"))
	var skin: Color = Chibi.SKIN_TONES[clampi(int(look.get("skin", 1)), 0, Chibi.SKIN_TONES.size() - 1)]
	var hair := _col(look.get("hair"), Color("#3b2a22"))
	var line := Color(0.071, 0.059, 0.09)
	var dk := func(c: Color, k: float) -> Color: return Color(c.r * k, c.g * k, c.b * k, c.a)
	return PackedColorArray([Color(0, 0, 0, 0), line, Color(line, 0.8),
		a.lerp(Color.WHITE, 0.22), a, dk.call(a, 0.7), b.lerp(Color.WHITE, 0.22), b, dk.call(b, 0.7),
		Color(0.965, 0.84, 0.43), Color(0.83, 0.67, 0.27), Color(0.59, 0.44, 0.16),
		Color(0.84, 0.855, 0.886), Color(0.643, 0.659, 0.698), Color(0.431, 0.447, 0.494),
		Color(0.94, 0.94, 0.925), Color(0.745, 0.76, 0.8), Color(0.102, 0.094, 0.118), Color(0.306, 0.33, 0.408),
		g, g.lerp(Color.WHITE, 0.55), Color(0.667, 0.843, 0.94, 0.6), Color(0.92, 0.97, 1.0, 0.85),
		skin, dk.call(skin, 0.85), hair, dk.call(hair, 0.75),
		Color(0.77, 0.11, 0.2), Color(1.0, 0.51, 0.59), Color(0, 0, 0, 0.3), Color(0.157, 0.376, 0.863), Color(1, 0, 1)])


## Where an item you don't own comes from (the WARDROBE's info line).
static func how_to_get(it: Dictionary) -> String:
	if int(it.get("price", 0)) > 0:
		return "On sale at the COMMISSARY, on the computer in your room: %d credits." % int(it["price"])
	var tier := String(it.get("tier", ""))
	if tier == "starter":
		return "Standard issue."
	if tier == "story":
		var sid := String(it.get("story", ""))
		var nm := sid
		var md = Mods.read_json("res://data/missions/%s.json" % sid) if sid != "" else null
		if md is Dictionary:
			nm = String(md.get("name", sid))
		return "Complete %s for the first time." % nm
	return "Not on sale yet."
