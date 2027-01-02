extends RefCounted
## What another player's machine may tell this one (the multiplayer security pass, the Developer 2026-12-23: "Fix all four").
## Net asks it before a message reaches the game: looks cleaned, records rebuilt from known fields, effects checked against
## who sent them. Static and side by side, so tools/net_guard_test.gd can try each rule without a connection.
## The rules in words: docs/architecture/NET_RULES.md.

const LOOK_KEYS := ["look", "iso_look"]
const LOOK_MAX := 96  # entries in one look
const TEXT_MAX := 200

## Effects only the host sends (its own BETA, its word on orders, rides and carries): from a guest they're forged.
const FX_HOST := ["lord", "gride", "scar", "podc", "ft", "ftk", "fth", "hl", "flt", "wall", "wallgun", "wallgunx", "wallsq", "ridge", "ridgegun"]
## Effects about one machine -> where its slot is in the message: a guest sends them for its own only.
const FX_OWN := {"blast": "by", "lk": "bx", "breach": "bx", "sdab": "bx", "ejdoor": "bx", "wear": "ax", "gridj": "ax", "scag": "ax", "podg": "az",
	"rack": "ax", "drop": "ax", "hands": "ax", "pylon": "ax", "nofoot": "ax", "spw": "ax", "dance": "ax", "wpn": "ay"}
const FX_HIVE_GUEST := [6, 7, 8]  # (HiveDefences.HV_RD_*: a guest's rounds into a pustule, a turret, a gate)
const BOOM_MAX := 3.2  # (the fuel depot's, the biggest there is)
const BLAST_EVERY_MS := 4000  # (one machine can't blow up again before it has been replaced)
const BLAST_REACH := 400.0  # m from where the host has their machine: the link's delay at full speed


# --- looks ---

## Text that could be read as a place on a disk or another computer. ("//host/share" makes Windows sign in to that computer.)
static func is_path(s: String) -> bool:
	return s.contains("//") or s.contains("\\") or s.contains("..") or s.begins_with("/") or (s.length() > 1 and s[1] == ":")


## Plain values only, in the sizes a look uses; null for anything else.
static func plain(v: Variant, depth := 0) -> Variant:
	if v is bool or v is int or v is Color:
		return v
	if v is float:
		return v if is_finite(v) else null
	if v is String or v is StringName:
		return null if is_path(String(v)) else String(v).left(TEXT_MAX)
	if depth < 3 and v is Array:
		var out := []
		for x in (v as Array).slice(0, 64):
			var c: Variant = plain(x, depth + 1)
			if c != null:
				out.append(c)
		return out
	if depth < 3 and v is Dictionary:
		var out := {}
		for k in (v as Dictionary).keys().slice(0, LOOK_MAX):
			var c: Variant = plain(v[k], depth + 1)
			if c != null and (k is String or k is StringName or k is int):
				out[k] = c
		return out
	return null


static func clean_look(look: Dictionary) -> Dictionary:
	var out: Dictionary = plain(look)
	out.erase("body_file")
	if look.has("set4"):  # (the one path a look carries: one of the game's own pilot models)
		var p: String = look["set4"] if look["set4"] is String else ""
		var ok := p.get_base_dir() + "/" == Set4Pilot.DIR and p.ends_with(".glb") and not is_path(p.trim_prefix("res://"))
		out["set4"] = p if ok else Set4Pilot.DIR + "master_bob.glb"
	return out


## Every look anywhere in a message, cleaned in place (a hello's, a roster's, the Hall of Heroes').
static func clean_looks(v: Variant, depth := 0) -> void:
	if depth > 8:
		return
	if v is Dictionary:
		for k in v:
			if v[k] is Dictionary and k in LOOK_KEYS:
				v[k] = clean_look(v[k])
			elif v[k] is Dictionary or v[k] is Array:
				clean_looks(v[k], depth + 1)
	elif v is Array:
		for x in v:
			if x is Dictionary or x is Array:
				clean_looks(x, depth + 1)


# --- a guest's records on the host's save ---

## Is this id one no guest can speak for: the host's own pilots, its AI roster (the dead too), the story's?
static func is_protected(id: String) -> bool:
	if id == "" or id.begins_with("zero:") or id.begins_with("premade-") or id.begins_with(LoungeCast.MISSION + "-"):
		return true
	if id == String(Pilots.me.get("id", "")):
		return true
	for i in Pilots.SLOTS:
		if String(Pilots.pilot_in(i).get("id", "")) == id:
			return true
	for m in PilotGen.roster().get("members", []):
		if String(m.get("id", "")) == id:
			return true
	return false


static func _n(d: Dictionary, k: String) -> int:
	var v: Variant = d.get(k, 0)
	return clampi(int(v), 0, 1000000) if v is int or (v is float and is_finite(v)) else 0


## A guest pilot's death ("kia") or execution ("struck"), rebuilt from the fields Pilots.finish_mission writes.
## ("generated" and "zero" never: a guest's own pilot is neither.)
static func clean_record(d: Dictionary) -> Dictionary:
	var out := {}
	for k in ["id", "name", "callsign", "rank", "mission", "cause", "grade", "tier", "class", "date", "partner"]:
		if d.get(k) is String:
			out[k] = (d[k] as String).left(80 if k in ["mission", "cause"] else 64)
	for k in ["sorties", "kills", "laser_kills"]:
		out[k] = _n(d, k)
	if d.get("look") is Dictionary:
		out["look"] = clean_look(d["look"])
	for k in ["awards", "squad", "charges"]:
		if d.get(k) is Array:
			out[k] = plain(d[k])
	if d.get("executed") is bool:
		out["executed"] = d["executed"]
	return out


## A guest's room claim; {} if it isn't one.
static func clean_claim(d: Dictionary) -> Dictionary:
	var room := _n(d, "room")
	if room < 1 or room > 99 or not d.get("pilot") is Dictionary:
		return {}
	var p: Dictionary = d["pilot"]
	return {"room": room, "pilot": {"name": str(p.get("name", "?")).left(40), "id": str(p.get("id", "")).left(64)}, "reclaim": d.get("reclaim") is bool and d["reclaim"]}


# --- effects ---

## The slot an effect is about (FX_OWN), or -1.
static func fx_slot(kind: String, a: Vector3, b: Vector3) -> int:
	if kind == "hv" and int(a.x) in [12, 18]:  # Black Marrow, own rounds or escape inputs
		return int(a.z)
	match String(FX_OWN.get(kind, "")):
		"ax": return int(a.x)
		"ay": return int(a.y)
		"az": return int(a.z)
		"bx": return int(b.x)
		"by": return int(b.y)
	return -1


## May a guest send this effect? (`own`: it's about the sender's own machine, for the kinds in FX_OWN; `leads`: the sender is the flight lead.)
static func guest_fx_ok(kind: String, a: Vector3, b: Vector3, own: bool, leads: bool) -> bool:
	if kind in FX_HOST or (FX_OWN.has(kind) and not own):
		return false
	match kind:
		"blast":  # (LastResort._detonate's two: the self-destruct, and a wreck going up)
			return (is_equal_approx(b.x, LastResort.SD_RADIUS) and is_equal_approx(b.z, 1.0)) or (is_equal_approx(b.x, 30.0) and absf(b.z - 0.55) < 0.01)
		"boom":
			return b.x >= 0.0 and b.x <= BOOM_MAX
		"wpn":
			return leads
		"sdab":
			return b.y < 0.5  # (an AI wingman's is the host's)
		"hv":
			if a.x == 18.0:  # Black Marrow, one movement change or melee swing from the captured pilot
				return own and a.y in [0.0, 1.0] and b.x in [-1.0, 1.0, 2.0] and b.y == 0.0 and b.z == 0.0
			return int(a.x) in FX_HIVE_GUEST or (int(a.x) == 12 and own and a.y >= 1.0 and a.y <= 12.0)
		"hlhit", "fthit":
			return a.y >= 0.0
	return true
