extends SceneTree
## A MOD'S MISTAKES IN THE WARDROBE (scripts/cosmetics.gd _usable): every field of an item left out or given each wrong kind of
## value, all in one catalogue. The WARDROBE and the COMMISSARY open without a script error, and what the WARDROBE lists is worn. A
## mod's models aren't opened for that: one that can't be used shows when it's put on or bought, and on the MODS page.
##   godot --headless --audio-driver Dummy --path . -s tools/wardrobe_entries_test.gd
## Prints WARDROBE ENTRIES lines and PASS or FAIL last; exit 1 on a failure.

class Errors extends Logger:
	var got := {}
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _e: bool, type: int, _b: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			got["%s:%d %s: %s" % [file.get_file(), line, function, rationale if rationale != "" else code]] = true

const HERS := "res://assets/wardrobe/jackets/jacket_varsity_f.glb"
const HIS := "res://assets/wardrobe/jackets/jacket_varsity_m.glb"
const PICTURE := "res://assets/pilots/set4/masks/apose_web_rigged_iris.png"
const GOOD := {
	"jacket": {"name": "Z", "slot": "jacket", "tier": "starter", "price": 5, "desc": "", "fitted": true, "cuts": {"master_": HERS, "msf_": HERS, "m_": HIS, "msm_": HIS}},
	"head": {"name": "Z", "slot": "head", "tier": "starter", "price": 5, "desc": "", "bodies": ["female", "male"], "model": "res://assets/wardrobe/hats/hat_boonie.glb"},
	"eyes": {"name": "Z", "slot": "eyes", "tier": "starter", "price": 5, "desc": "", "model": "res://assets/wardrobe/eyes/glasses_plain.glb"}}
const WRONG := [null, true, false, 0, 1.5, -5, "", "x", "true", "res://no_such.glb", "res://data/wardrobe.json", PICTURE, [], ["x"], ["male", 5], [1], [null], {}, {"x": 1}, {"master_": null}, {"m_": 5}]
const OUTFITS := ["casual", "hardsuit"]
const NO_MODEL := "res://tools/mod_problems_test.tscn"  # (a scene that isn't 3D)
const NO_JACKET := "res://assets/pilots/set4/msf_bob.glb"
## Listed, as the file is there, and never worn.
const BROKEN := ["msf_ is hat_boonie.glb", "msf_ is msf_bob.glb", "msf_ is apose_web_rigged_iris.png", "a scene that isn't 3D", "a hat that isn't a model", "eyes model = \"%s\"" % PICTURE, "for sale: msf_bob.glb", "for the dog alone"]
var S4: GDScript
var Cos: GDScript
var errors := Errors.new()
var seen := {}
var bad := 0
var n := 0


func _initialize() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	n += 1
	if not good:
		bad += 1
		print("WARDROBE ENTRIES FAIL: ", what)


func _run() -> void:
	S4 = load("res://scripts/set4_pilot.gd")
	Cos = load("res://scripts/cosmetics.gd")
	var game: int = Cos.items().size()
	_ok(game > 20, "the game's own items: %d" % game)
	var all: Array = [null, 5, "x", [], {}, {"id": 5}, {"id": ""}]
	for slot: String in GOOD:
		all.append(_with(GOOD[slot], "id", slot + " good"))
		for k: String in GOOD[slot].keys() + ["bodies", "fitted", "fit", "story", "render", "fx", "shape", "clip", "a", "glow"]:
			var e: Dictionary = _with(GOOD[slot], "id", "%s without %s" % [slot, k])
			e.erase(k)
			all.append(e)
			for v in WRONG:
				all.append(_with(_with(GOOD[slot], k, v), "id", "%s %s = %s" % [slot, k, JSON.stringify(v)]))
	# the cuts: each of the four there, left out, or its file gone; keys as mods have them
	for i in 81:
		var cuts := {}
		var k := i
		for p: String in GOOD.jacket.cuts:
			if k % 3:
				cuts[p] = GOOD.jacket.cuts[p] if k % 3 == 1 else "res://no_such.glb"
			k /= 3
		all.append(_with(_with(GOOD.jacket, "cuts", cuts), "id", "cuts %d" % i))
	for keys in [["master", "msf"], ["m", "msm"], ["master_bob"], ["m_crewcut"], ["hsd_"], ["doge"], ["f", "m"], [""], ["m_", "doge_"], ["master_bob", "msf_bob"], ["msf_bob"]]:
		var cuts := {}
		for k: String in keys:
			cuts[k] = HIS if k.begins_with("m_") or k in ["m", "msm"] else HERS
		all.append(_with(_with(GOOD.jacket, "cuts", cuts), "id", "keys %s" % [keys]))
	for f: String in [GOOD.head.model, NO_JACKET, PICTURE, "res://data/wardrobe.json"]:  # (no jacket in any)
		all.append(_with(_with(GOOD.jacket, "cuts", {"msf_": f}), "id", "msf_ is " + f.get_file()))
		all.append(_with(_with(GOOD.jacket, "cuts", {"master_": HERS, "msf_": f}), "id", "msf_ is %s, master_ good" % f.get_file()))
	all.append(_with(_with(_with(GOOD.head, "model", GOOD.eyes.model), "fit", {"scale": 1, "up": 0, "fwd": 0, "pitch": 0}), "id", "a new hat with a fit"))
	all.append(_with(_with(_with(GOOD.head, "model", PICTURE), "fit", {"scale": 1, "up": 0, "fwd": 0, "pitch": 0}), "id", "a hat that isn't a model"))
	all.append(_with(_with(GOOD.head, "model", GOOD.eyes.model), "id", "a new hat with no fit"))
	all.append(_with(_with(GOOD.eyes, "model", NO_MODEL), "id", "a scene that isn't 3D"))
	for f: String in [HERS, NO_JACKET]:
		all.append(_with(_with(_with(GOOD.jacket, "cuts", {"master_": f}), "tier", "C"), "id", "for sale: " + f.get_file()))
	all.append(_with(_with(_with(GOOD.jacket, "cuts", {"m_": NO_JACKET, "doge_": HIS}), "tier", "C"), "id", "for the dog alone"))
	all.append(_with(_with(GOOD.head, "slot", "hat"), "id", "slot hat"))
	all = JSON.parse_string(JSON.stringify(all))  # (the types a file gives)

	var mods := root.get_node("Mods")
	mods.replaces("")
	mods._own[HIS] = true  # (as if a mod's: opened)
	OS.add_logger(errors)
	Cos._cat["items"] = Cos.items() + all.filter(Cos._usable)
	_ok(Cos._opened.is_empty() and not ResourceLoader.has_cached(HIS), "a mod's model is opened as the catalogue is read")
	for it in Cos.items():
		Cos._items[it.id] = it
	for id in ["jacket good", "head good", "eyes good", "head bodies = [\"x\"]", "jacket fitted = \"true\"", "jacket desc = 5", "keys [\"master\", \"msf\"]", "keys [\"m\", \"msm\"]", "keys [\"master_bob\"]", "a new hat with a fit"] + BROKEN:
		_ok(id.contains("= 5") or not Cos.item(id).is_empty(), "%s: left out" % id)
	for id in ["jacket without name", "jacket cuts = null", "head model = \"x\"", "eyes without model", "cuts 0", "keys [\"doge\"]", "msf_ is wardrobe.json", "a new hat with no fit", "slot hat"]:
		_ok(Cos.item(id).is_empty(), "%s: kept" % id)
	_ok(Cos.item("keys [\"m_\", \"doge_\"]").get("cuts", {}).has("doge_"), "the dog's own cut beside the men's is left out")
	# whose mistake: the mod that wrote the field, not another with a patch on the item
	_ok(mods._writes({"items": {"__merge_by_id": [{"id": "a.b", "name": 5}]}}, "a.b.name".split(".")) and mods._writes([{"id": "a.b"}], "a.b".split("."))
		and not mods._writes({"items": {"__merge_by_id": [{"id": "a.b", "price": 5}]}}, "a.b.name".split(".")), "a mistake isn't given to the mod that made it")
	_ok(Cos.item("keys [\"f\", \"m\"]").get("cuts", {}).keys() == ["m_"], "\"f\" is taken for the frog")
	for keys in [["master_", "master_bob"], ["master_bob", "master_"]]:
		var both := {"slot": "jacket", "cuts": {keys[0]: HERS, keys[1]: HERS}}
		_ok(S4.FIT.cut_for(both, "master_bob.glb") == "master_bob" and S4.FIT.cut_for(both, "master_pixie.glb") == "master_", "%s: not the closest cut" % [keys])
	var pilots := root.get_node("Pilots")
	var listed := {}
	for b in ["female", "male"]:
		pilots.account = {"wardrobe": {}}
		pilots.me = {"look": _look(b, {})}
		var w = load("res://scripts/wardrobe.gd").new()
		root.add_child(w)
		for slot: String in GOOD:
			w.select_slot(slot)
			var ids: Array = w._grid.get_children().filter(func(c): return not c.is_queued_for_deletion()).map(func(c): return String(c.get_meta("id")))
			ids.erase("")
			for id in ids.slice(-3):
				w.pick(id)
			w.pick("")
			for id in ids:
				listed[id] = true
				_ok(OUTFITS.any(func(o): return _worn(b, slot, id, o)) != (id in BROKEN), "%s: the WARDROBE lists it for the %s one, and it %s worn" % [id, b, "is" if id in BROKEN else "isn't"])
		w.free()
	_ok(_worn("male", "jacket", "keys [\"m\", \"msm\"]", "hardsuit"), "\"msm\" isn't taken for msm_")
	_ok(_worn("female", "jacket", "keys [\"msf_bob\"]", "hardsuit"), "\"msf_bob\" isn't worn with the hardsuit")
	_ok(_worn("female", "jacket", "msf_ is hat_boonie.glb, master_ good", "casual") and not _worn("female", "jacket", "msf_ is hat_boonie.glb, master_ good", "hardsuit"), "a jacket with one cut that can't be used")
	_ok(S4.path_for(_look("female", {"head": "a hat that isn't a model"}), "casual").ends_with("master_bob.glb"), "hat hair without a hat")
	pilots.account = {}
	for id: String in ["for sale: " + HERS.get_file(), "for sale: " + NO_JACKET.get_file(), "for the dog alone"]:
		var good := id.ends_with(HERS.get_file())
		Cos._opened.clear()
		_ok(not Cos.broken(Cos.item(id)), "%s: known to be broken before it was opened" % id)
		_ok(Cos.buy(id) == good and Cos.owned(id) == good, "%s: %s" % [id, "can't be bought" if good else "bought"])
		_ok(Cos.broken(Cos.item(id)) != good, "%s: %s" % [id, "broken" if good else "not known to be broken"])
	for id in ["jacket good", "msf_ is msf_bob.glb"]:  # (a story's gift)
		Cos._cat.story_rewards = {"story_x": id}
		_ok(Cos.debrief_rewards("", "", "story_x", true, true).size() == (1 if id == "jacket good" else 0), "%s: a story's gift: %s" % [id, id != "jacket good"])
	Cos._opened.clear()
	Cos.look_over()
	var wrong: Array = Cos._opened.keys().filter(func(k): return not Cos._opened[k]).map(func(k): return k[0])
	_ok(BROKEN.all(func(id): return id in wrong) and not "jacket good" in wrong, "not named on the MODS page: %s" % [BROKEN.filter(func(id): return not id in wrong)])
	var q = load("res://scripts/iso_quarters.gd").new(null)
	q.cat = mods.read_json(q.CAT)
	q.save = {"owned": [], "credits": 999}
	var sold: Array = q.shop_items().filter(func(s): return String(s.id).begins_with("cos:")).map(func(s): return String(s.id).substr(4))
	q.free()
	_ok(sold.size() > game and sold.all(func(id): return listed.has(id)), "sold, and in nobody's WARDROBE: %s" % [sold.filter(func(id): return not listed.has(id))])
	OS.remove_logger(errors)
	_ok(errors.got.is_empty(), "errors:\n  " + "\n  ".join(errors.got.keys().slice(0, 12)))
	print("WARDROBE ENTRIES %s: %d checks, %d bad (%d entries, %d usable)" % ["FAIL" if bad else "PASS", n, bad, all.size(), Cos.items().size() - game])
	quit(1 if bad else 0)


func _with(e: Dictionary, k: String, v) -> Dictionary:
	var out := e.duplicate(true)
	out[k] = v
	return out


func _look(body: String, cos: Dictionary) -> Dictionary:
	return {"body": body, "refined": true, "set4_hair": "bob" if body == "female" else "crewcut", "cos": cos}


## Whether the pilot has it on. Where a jacket isn't, the hardsuit's armour is. (Items that differ in words only: worn once.)
func _worn(body: String, slot: String, id: String, outfit: String) -> bool:
	var it: Dictionary = Cos.item(id).duplicate()
	for k in ["id", "name", "desc", "price", "tier", "story", "render", "fx"]:
		it.erase(k)
	var key := JSON.stringify([body, outfit, it])
	if seen.has(key):
		return seen[key]
	var look := _look(body, {slot: id})
	var p = S4.new()
	root.add_child(p)
	p.build(S4.path_for(look, outfit))
	p.wear(look)
	var on: bool = p._sk.get_node_or_null({"jacket": "jacket_mesh", "head": "HatAt", "eyes": "EyesAt"}[slot]) != null
	if not on and outfit == "hardsuit":
		_ok(p._path.get_file().begins_with(S4.PREFIX[body].hardsuit), "%s: no jacket, and the armour is off" % id)
	p.free()
	seen[key] = on
	return on
