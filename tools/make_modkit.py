"""THE MODDING KIT (the Developer 2026-12-04: "build a modders guide/package containing stuff they can take away to mod
externally, e.g. the lobby models and skeleton (so someone could build their own model on our skeleton if they chose), the
TSF skeleton + models, models for all the TSF bits, with a full readme explaining how to organise / layout files so the game
can read them"; "so it would sit in /mods/ folder as a starter pack type thing").

Builds builds/modkit/MODDING_KIT/ (no mod.json at its root, so the game's MODS page never lists it):
  README.txt          the guide (tools/modkit/README.txt)
  MODDING.txt         docs/MODDING.md without its project-only parts (guide())
  CREDITS.txt         who made what in the kit, and what may be shared
  MOD_REFERENCE.md    every file a mod can add, replace or patch, every key the game reads in it (docs/; made from the JSON
                      by tools/check_mod_reference.py --write-md); MOD_REFERENCE_LARGE.md: the largest files' full tables
  mod_reference.json  the same as data, for tools and AI assistants (tools/modkit/mod_reference.json)
  ndiv.pot            the game's text, to translate (localisation/ndiv.pot, as tools/localisation/make_template.py left it)
  game_files/         the game's own model files at their res:// paths, each with its .import (the import settings)
  reference/          the TSF skeletons (assembled, rest pose, joints named), the part and bone lists, the pilot file table,
                      the gun sounds (which weapon plays which file: GUN_SOUNDS)
  template_mod/       a mod folder ready to copy into mods/ and rename
  equipment_example/  a working mod that ADDS a shield and two hand guns (mods_example/example_equipment)
  research_example/   a working mod with a small research tree that locks one hand gun (mods_example/example_research)
  patch_example/      a working mod of PATCH FILES: one gun's damage, one more COMMISSARY hat (mods_example/example_patch)
  settings_example/   a working mod with two on/off switches of its own (mods_example/example_settings)
  beta_class_example/ two new BETA classes and a custom mission with both (mods_example/example_beta_class)
  big_beta_example/   three big BETA made from the prototypes, and a custom mission with them (mods_example/example_big_beta)

Only what may be shared: the project's own models, EXcaliburK117's TSF models (openly released, credit + link), Quaternius'
UAL1 animations (CC0). Never the bought packs or Giovanni Rossi's guns (given to the Developer only). The sound files aren't in
it, only their list: most have pieces of ElevenLabs sound effects mixed in, which its terms (Exhibit 4, section 2, read 2026-12-16)
don't let anyone hand out as loose audio files, and l36_* / many36_* came from someone else.

Run: python tools/make_modkit.py [--out builds/modkit] [--no-skeletons]
The skeletons are exported by the game itself (pose_lab.gd --pl-export), headless, ~30 s each.
"""
import argparse, json, os, re, shutil, struct, subprocess, sys, wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# (res path, why it's in the kit) - every one loaded by the game as it is (the survey 2026-12-04)
FILES = [
	# lobby pilots: the bald base bodies (templates for a new pilot), two finished pilots to show the naming, their eye masks
	"assets/pilots/set4/apose_web_rigged.glb", "assets/pilots/set4/hardsuit_hd_rigged.glb", "assets/pilots/set4/female_uniform_rigged.glb",
	"assets/pilots/set4/male_casual_rigged.glb", "assets/pilots/set4/male_hardsuit_rigged.glb", "assets/pilots/set4/male_uniform_rigged.glb",
	"assets/pilots/set4/master_bob.glb", "assets/pilots/set4/m_crewcut.glb",
	"assets/pilots/set4/masks/apose_web_rigged_iris.png", "assets/pilots/set4/masks/master_bob_iris.png", "assets/pilots/set4/masks/m_crewcut_iris.png",
	"assets/pilots/set4/masks/male_casual_rigged_iris.png",
	# the animations the pilots play (Quaternius UAL1, CC0), retargeted by the game at runtime
	"assets/quaternius/ual/UAL1_Standard.glb", "assets/quaternius/ual/License.txt",
	# TSF: the F-4 (the default), its pylons, tiles, bake, decal spots, finger skeleton. (The F-15 isn't here: it came as
	# EXcaliburK117's own work file, not one of his released models, with Giovanni Rossi's cockpit in its chest; 2026-12-11)
	"assets/tsf/f4/f4_torso.glb", "assets/tsf/f4/f4_pylons.glb", "assets/tsf/f4/f4_pylons.json", "assets/tsf/f4/f4_hands.json",
	"assets/tsf/f4/f4_decals.json", "assets/tsf/f4/f4_bake.png", "assets/tsf/f4/f4_pylons_bake.png",
	"assets/tsf/f4/f4_surface.png", "assets/tsf/f4/f4_frame.png", "assets/tsf/f4/f4_dark.png",
	# TSF bits: hand guns, sword, knife, the fallback fist, the shields, the eject pod
	"assets/tsf/v3/v3_type87.glb", "assets/tsf/v3/v3_type87_support.glb", "assets/tsf/v3/v3_amws21h.glb", "assets/tsf/v3/v3_amws21s.glb",
	"assets/tsf/v3/v3_type79.glb", "assets/tsf/v3/v3_type65.glb", "assets/tsf/v3/v3_sword_fist.glb",
	"assets/tsf/k89/k89_shield_tex.glb", "assets/tsf/k89/k89_shield_albedo.png",
	"assets/tsf/jian/jian_shield_tex.glb", "assets/tsf/jian/jian_shield_albedo.png",
	"assets/tsf/k89/k89_pod.glb", "assets/tsf/k89/k89_pod_albedo.png",
	# the cockpit view's own arms (first person: never the TSF model's)
	"assets/tsf/fp/box/fp_forearm_k180.glb", "assets/tsf/fp/box/fp_upperarm_k180.glb", "assets/tsf/fp/box/fp_fist_l.glb",
	"assets/tsf/fp/box/fp_fist_r.glb", "assets/tsf/fp/box/fp_cradle_l.glb", "assets/tsf/fp/fp_arm_white.png", "assets/tsf/fp/fp_arm_dark.png",
	# THE EQUIPMENT REGISTRY: the game's own guns and shields as item files, the pattern for a modded one (README 4d)
	"data/equipment/guns/type87v3.json", "data/equipment/guns/amws21.json", "data/equipment/guns/t87s.json", "data/equipment/guns/amws21s.json",
	"data/equipment/shields/t92.json", "data/equipment/shields/jian.json",
	# TSF STATS (0.7.10): each machine's drag in THE AIR DRAG TRIAL (MODDING.md "TSF stats"; README 4e)
	"data/tsf_stats/f4.json", "data/tsf_stats/f15.json", "data/tsf_stats/t94.json", "data/tsf_stats/a10k.json",
	# BETA KINDS (0.7.10): the BETA classes' numbers, every key with the game's own (MODDING.md "BETA classes"; README 5b)
	"data/beta_kinds.json",
	# BIG BETA (0.7.12): the prototypes modders build on, every number written out (MODDING.md "Big BETA"; README 5b)
	"data/beta_big.json",
]
NEVER = ("assets/tsf/rossi/", "assets/tsf/f15/", "assets/vehicles/", "assets/quaternius/ubc_src", "assets/civilians/")  # (bought packs, Giovanni Rossi's)

# THE GUN SOUNDS (README 4f): weapon -> the audio/sfx names it plays, as scripts/rifle_fx.gd (your own guns), scripts/gun_audio.gd
# (other pilots') and scripts/weapons.gd / slug_fx.gd (reloads, the 120 mm) play them. Change a gun's sound there: change it here.
GUN_SOUNDS = [
	("YOUR HAND GUNS (AC TYPE 87, TYPE 87 SUPPORT, AMWS-21, AMWS-21 SUPPORT)",
		"These can be changed without Godot (README 4f, way A).", [
		("l36_loop", "AUTO and BURST: loops for as long as you hold the trigger"),
		("l36_tail", "AUTO and BURST: the ending, as you let go"),
		("ac36_single", "SEMI: one whole shot"),
		("ac36_clank", "the gun's mechanism, on every shot, heard only from the cockpit"),
		("mag_release", "reload, 1st sound: the old magazine drops"),
		("mag_seat", "reload, 2nd sound: the new magazine goes in"),
		("rifle_cock", "reload, 3rd sound: the bolt"),
		("sw_detent", "the fire selector (and other cockpit switches)")]),
	("YOUR PYLON GUNS (AC TYPE 87-P)",
		"The hand guns' AUTO files, played 10% deeper. Replace them and both change, unless the hand gun has its own \"fire\".", [
		("l36_loop", "loops for as long as it fires"),
		("l36_tail", "the ending"),
		("ac36_clank", "the mechanism, heard only from the cockpit")]),
	("YOUR 120 MM", "", [
		("slug120b", "the shot"),
		("slug120_hit", "the round going into a BETA"),
		("slug120_boom", "the explosion where it lands"),
		("slug120_clang", "the explosion on a Destroyer-class's front plate"),
		("ac120_armour", "the crack of that plate")]),
	("OTHER PILOTS' GUNS (your wingmen and other players)",
		"Near and far sounds cross over between 150 m and 400 m. A hand gun with its own \"fire\" plays that at any distance.", [
		("l36_loop", "36 mm, near: your hand guns' AUTO loop, for as long as they fire"),
		("l36_tail", "36 mm, near: the ending"),
		("ac36_single", "36 mm, near: one shot on its own, and the first of a burst"),
		("ar_far", "36 mm, far: one shot"),
		("many36_loop", "36 mm: a loop under the shots when two or more are firing within 500 m"),
		("slug120_near", "120 mm, near"),
		("slug120_far", "120 mm, far")]),
	("57 MM AUTOCANNON (not in the hangar any more)",
		"The sounds are still in the game. \"ac57\" makes a good heavy \"fire\".", [
		("ac57", "the shot"),
		("ac57_hit", "the round going into a BETA"),
		("cannon_near", "another pilot's, near"),
		("cannon_far", "another pilot's, far")]),
]

PILOT_PREFIX = {"female": {"casual": "master_", "hardsuit": "hsd_", "uniform": "fu_"}, "male": {"casual": "m_", "hardsuit": "mhs_", "uniform": "mu_"}}
PILOT_HAIR = {"female": ["bob", "ponytail", "pigtails", "medium", "pixie", "braid", "twintails", "topbun", "spacebuns", "cap"],
	"male": ["crewcut", "spiky", "medium", "sidepart", "slickback", "messy", "receding", "cap"]}


def glb_json(path):
	b = open(path, "rb").read()
	n = struct.unpack("<I", b[12:16])[0]
	return json.loads(b[20:20 + n])


def godot_exe():
	for line in open(os.path.join(ROOT, "tools", "godot_path.sh"), encoding="utf-8"):
		if line.startswith("G="):
			p = line.split("=", 1)[1].strip().strip('"')
			if p.startswith("/c/"):
				p = "C:/" + p[3:]
			return p
	sys.exit("no Godot in tools/godot_path.sh")


def copy_files(out):
	n = size = 0
	for rel in FILES:
		assert not rel.startswith(NEVER), rel
		src = os.path.join(ROOT, rel)
		if not os.path.isfile(src):
			sys.exit("missing: " + rel)
		for s in (src, src + ".import"):
			if os.path.isfile(s):
				d = os.path.join(out, "game_files", os.path.relpath(s, ROOT))
				os.makedirs(os.path.dirname(d), exist_ok=True)
				shutil.copy2(s, d)
				size += os.path.getsize(s)
		n += 1
	print("  game_files: %d files, %.0f MB" % (n, size / 1e6))


def skeletons(out):
	g = godot_exe()
	os.makedirs(os.path.join(out, "reference"), exist_ok=True)
	for style in ("f4",):
		dst = os.path.join(out, "reference", "tsf_%s_skeleton.glb" % style)
		r = subprocess.run([g, "--headless", "--path", ROOT, "--", "--debug-scene=pose_lab", "--pl-mech=" + style, "--pl-hands=gun,gun",
			"--pl-export=" + dst.replace("\\", "/")], capture_output=True, text=True, timeout=240)
		ok = os.path.isfile(dst) and "PL EXPORT" in r.stdout and " OK " in r.stdout
		print("  skeleton %s: %s" % (style, "OK %.1f MB" % (os.path.getsize(dst) / 1e6) if ok else "FAILED"))
		if not ok:
			sys.exit(r.stdout[-2000:] + r.stderr[-2000:])


def tree_lines(j, i, d, out):
	nd = j["nodes"][i]
	nm = nd.get("name", "")
	if nm.startswith("JOINT_") or d == 0:
		t = nd.get("translation", [0, 0, 0])
		out.append("%s%-22s at (%6.2f, %6.2f, %6.2f) from its parent" % ("  " * d, nm, t[0], t[1], t[2]))
	for c in nd.get("children", []):
		tree_lines(j, c, d + (1 if nm.startswith("JOINT_") or d == 0 else 0), out)


def reference(out):
	ref = os.path.join(out, "reference")
	os.makedirs(ref, exist_ok=True)
	# the TSF part lists: every object in each torso glb, by part, with the colours used
	lines = ["TSF PARTS: the objects inside each <style>_torso.glb, named <part>_<colour>.", "Every object of one part is merged into that part's mesh and hung on its joint (reference/tsf_<style>_skeleton.glb).", ""]
	for style in ("f4",):
		parts = {}
		for nd in glb_json(os.path.join(ROOT, "assets/tsf/%s/%s_torso.glb" % (style, style)))["nodes"]:
			nm = nd.get("name", "")
			if "mesh" in nd and "_" in nm:
				p, c = nm.split("_", 1)
				parts.setdefault(p, set()).add(c)
		lines.append("== %s_torso.glb (%d parts)" % (style, len(parts)))
		for p in sorted(parts):
			lines.append("  %-10s %s" % (p, " ".join(sorted(parts[p]))))
		lines.append("")
		sk = os.path.join(ref, "tsf_%s_skeleton.glb" % style)
		if os.path.isfile(sk):
			j = glb_json(sk)
			kids = {c for nd in j["nodes"] for c in nd.get("children", [])}
			tl = []
			for i in range(len(j["nodes"])):
				if i not in kids:
					tree_lines(j, i, 0, tl)
			lines += ["   its joints (rest pose, metres; +X the machine's right, +Y up, it faces -Z), from tsf_%s_skeleton.glb:" % style] + ["   " + x for x in tl] + [""]
	parts_p = {}
	for nd in glb_json(os.path.join(ROOT, "assets/tsf/f4/f4_pylons.glb"))["nodes"]:
		nm = nd.get("name", "")
		if "mesh" in nd and "_" in nm:
			p, c = nm.split("_", 1)
			parts_p.setdefault(p, set()).add(c)
	lines.append("== f4_pylons.glb (the back pylons; pivots in f4_pylons.json)")
	for p in sorted(parts_p):
		lines.append("  %-10s %s" % (p, " ".join(sorted(parts_p[p]))))
	open(os.path.join(ref, "tsf_parts.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
	# the pilots' skeleton: bone names and parents from the base body
	j = glb_json(os.path.join(ROOT, "assets/pilots/set4/apose_web_rigged.glb"))
	skin = j["skins"][0]
	idx = set(skin["joints"])
	parent = {c: i for i, nd in enumerate(j["nodes"]) for c in nd.get("children", [])}
	bl = ["PILOT SKELETON: %d bones, the same names in every lobby pilot and in Quaternius UAL1 (the animations)." % len(idx),
		"A pilot model is skinned to these exact names. Indented under its parent.", ""]
	def walk(i, d):
		bl.append("  " * d + j["nodes"][i].get("name", "?"))
		for c in j["nodes"][i].get("children", []):
			if c in idx:
				walk(c, d + 1)
	for i in skin["joints"]:
		if parent.get(i) not in idx:
			walk(i, 0)
	clips = [a.get("name", "") for a in j.get("animations", [])]
	bl += ["", "Clips carried inside every pilot glb (the hands' grips; keep them in yours): " + ", ".join(clips)]
	open(os.path.join(ref, "pilot_skeleton.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(bl) + "\n")
	# the pilot file table
	pl = ["LOBBY PILOT FILES: res://assets/pilots/set4/<prefix><hair>.glb, one finished model each (body + outfit + hair).",
		"Under a hat the game loads the <prefix>cap.glb one (the scalp under the hat). A missing file falls back to master_bob.glb.",
		"Eye colour mask: res://assets/pilots/set4/masks/<file name without .glb>_iris.png.",
		"Suit colour mask: res://assets/pilots/set4/masks/<file name without .glb>_suit.png, or <prefix>suit.png for every hairstyle.", ""]
	for body in ("female", "male"):
		for outfit, pre in PILOT_PREFIX[body].items():
			pl.append("%-6s %-8s %s" % (body, outfit, "  ".join(pre + h + ".glb" for h in PILOT_HAIR[body])))
	pl += ["", "Bald bodies (start a new pilot from these): apose_web_rigged.glb (female casual), hardsuit_hd_rigged.glb, female_uniform_rigged.glb,",
		"male_casual_rigged.glb, male_hardsuit_rigged.glb, male_uniform_rigged.glb (in game_files/assets/pilots/set4/)."]
	open(os.path.join(ref, "pilot_files.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(pl) + "\n")


def sound_len(path):
	"""Seconds, for the list: a .wav's header, an .ogg's last page, an .mp3's Xing / Info frame."""
	if path.endswith(".wav"):
		with wave.open(path, "rb") as w:
			return w.getnframes() / w.getframerate()
	b = open(path, "rb").read()
	if path.endswith(".ogg"):
		rate = struct.unpack("<I", b[b.index(b"\x01vorbis") + 12:][:4])[0]
		return struct.unpack("<q", b[b.rindex(b"OggS") + 6:][:8])[0] / rate
	at = next(i for i in (b.find(b"Info"), b.find(b"Xing")) if i > 0)
	skip = b[at + 141] << 16 | b[at + 142] << 8 | b[at + 143]  # (LAME's delay and padding, 12 bits each)
	return (struct.unpack(">I", b[at + 8:at + 12])[0] * 1152 - (skip >> 12) - (skip & 0xFFF)) / 44100


def gun_sounds(out):
	sfx = os.path.join(ROOT, "audio", "sfx")
	have = os.listdir(sfx)
	ln = ["GUN SOUNDS: which weapon plays which file. How to change one: README.txt, 4f.", "",
		"Every file is in res://audio/sfx/. Where a sound has several files (_1, _2 ...), the game picks one at random each time.",
		"As a name in a gun's \"sounds\", leave out the number and the ending: \"ac57\", not \"ac57_1.wav\".", ""]
	for head, note, rows in GUN_SOUNDS:
		ln += ["", head] + (["  " + note] if note else []) + [""]
		for name, what in rows:
			fs = sorted(f for f in have if re.fullmatch(re.escape(name) + r"_[1-8]\.(wav|ogg|mp3)", f))
			if not fs:
				sys.exit("gun sound missing: audio/sfx/%s_1" % name)
			secs = [sound_len(os.path.join(sfx, f)) for f in fs]
			lo, hi = ("%.2f" % min(secs), "%.2f" % max(secs))
			files = fs[0] if len(fs) == 1 else "%s to _%s" % (fs[0], fs[-1].rsplit("_", 1)[1].split(".")[0])
			ln.append("  %-26s %-13s %s" % (files, (lo if lo == hi else lo + "-" + hi) + " s", what))
	open(os.path.join(out, "reference", "gun_sounds.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(ln) + "\n")
	print("  gun sounds: %d listed" % len({r[0] for g in GUN_SOUNDS for r in g[2]}))


def template(out):
	t = os.path.join(out, "template_mod")
	os.makedirs(os.path.join(t, "data"), exist_ok=True)
	json.dump({"id": "my_mod", "name": "My Mod", "version": "1.0", "author": "", "description": "One line for the MODS page.",
		"game_version": "0.7"}, open(os.path.join(t, "mod.json"), "w", encoding="utf-8", newline="\n"), indent="\t")
	open(os.path.join(t, "CHANGELOG.txt"), "w", encoding="utf-8", newline="\n").write("My Mod\n\n1.0\n  - First version.\n")
	open(os.path.join(t, "README.txt"), "w", encoding="utf-8", newline="\n").write(
		"My Mod\n\nWHAT IT CHANGES\n  (Say what this mod changes, so players know before they tick it.)\n\n"
		"FILES\n  mod.json       id, name, version, author, the game version it's for\n  CHANGELOG.txt  what changed in each version\n"
		"  data/, assets/ the game's own files this mod replaces, at the same paths\n")
	open(os.path.join(t, "data", "PUT_DATA_FILES_HERE.txt"), "w", encoding="utf-8", newline="\n").write(
		"A data file goes here at the game's own path, e.g. data/player_callsigns.json. Delete this note.\n")



# THE GUIDE (the Developer 2026-12-21: "Add it", "maybe use txt file instead"): docs/MODDING.md for players, as MODDING.txt.
# Left out: what stands between the "project only" marks, the Code: and Tests: lines, the project's own list and ticket numbers.
# PRIVATE: words that must never go out (rights notes, how the safety check remembers a mod); one left in stops the build.
PRIVATE = ["rossi", "bought pack", "its maker is", "mods_checked", "project only", "export_release", "ndiv-"]


def guide(out):
	t = open(os.path.join(ROOT, "docs", "MODDING.md"), encoding="utf-8").read()
	if t.count("<!-- project only -->") != t.count("<!-- /project only -->"):
		sys.exit("docs/MODDING.md: a 'project only' mark has no partner")
	t = re.sub(r"<!-- project only -->.*?<!-- /project only -->", "", t, flags=re.S)
	t = re.sub(r"^Code: .*?\.(?=\s)\s?", "", t, flags=re.S | re.M)
	t = re.sub(r"^Tests: .*?(?=\n\n|\Z)", "", t, flags=re.S | re.M)
	t = re.sub(r"^- \*\*(Tests|Code):\*\* .*?(?=\n- |\n\n|\Z)\n?", "", t, flags=re.S | re.M)
	t = re.sub(r" \((?:list item |NDIV-)\d+\)|, list item \d+", "", t).replace("NDIV-45: ", "")
	t = re.sub(r"\[([^\]]+)\]\((?:#[^)]*|[\w./-]+\.md(?:#[^)]*)?)\)", r"\1", t)  # (links: a .txt has none)
	t = kit_names(t.replace("tools/modkit/", ""))
	t = re.sub(r"\n{3,}", "\n\n", t).strip() + "\n"
	bad = [w for w in PRIVATE if w in t.lower()]
	if bad:
		sys.exit("MODDING.txt would carry %s: mark it 'project only' in docs/MODDING.md" % ", ".join(bad))
	open(os.path.join(out, "MODDING.txt"), "w", encoding="utf-8", newline="\n").write(t)


# The guide's name in the kit, for the files that point at it.
def kit_names(t):
	return t.replace("docs/MODDING.md", "MODDING.txt").replace("[MODDING.md](MODDING.md)", "MODDING.txt").replace("MODDING.md", "MODDING.txt")


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument("--out", default=os.path.join(ROOT, "builds", "modkit"))
	ap.add_argument("--no-skeletons", action="store_true")
	a = ap.parse_args()
	out = os.path.join(a.out, "MODDING_KIT")
	if os.path.isdir(out):
		shutil.rmtree(out)
	os.makedirs(out)
	print("MODDING KIT -> " + out)
	copy_files(out)
	if not a.no_skeletons:
		skeletons(out)
	reference(out)
	gun_sounds(out)
	template(out)
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_equipment"), os.path.join(out, "equipment_example"))
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_research"), os.path.join(out, "research_example"))  # (RESEARCH TREES, list item 12: README 4g)
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_patch"), os.path.join(out, "patch_example"))  # (PATCH FILES, list item 1: README 5a)
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_settings"), os.path.join(out, "settings_example"))  # (A MOD'S OWN SETTINGS: README 5g)
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_beta_class"), os.path.join(out, "beta_class_example"))  # (NEW BETA CLASSES: README 5b)
	shutil.copytree(os.path.join(ROOT, "mods_example", "example_big_beta"), os.path.join(out, "big_beta_example"))  # (BIG BETA: README 5b)
	shutil.copy2(os.path.join(ROOT, "tools", "modkit", "README.txt"), os.path.join(out, "README.txt"))
	shutil.copy2(os.path.join(ROOT, "tools", "modkit", "CREDITS.txt"), os.path.join(out, "CREDITS.txt"))
	for f in ["docs/MOD_REFERENCE.md", "docs/MOD_REFERENCE_LARGE.md", "tools/modkit/mod_reference.json"]:  # (THE MOD REFERENCE: README "Contents")
		text = open(os.path.join(ROOT, *f.split("/")), encoding="utf-8", newline="").read()
		open(os.path.join(out, os.path.basename(f)), "w", encoding="utf-8", newline="").write(kit_names(text))
	guide(out)
	shutil.copy2(os.path.join(ROOT, "tools", "modkit", "MOD_CHANGES.txt"), os.path.join(out, "MOD_CHANGES.txt"))  # (what changed for modders, by version: tools/mod_changes.py)
	shutil.copy2(os.path.join(ROOT, "tools", "modkit", "tsf_check_bones.py"), os.path.join(out, "tsf_check_bones.py"))  # (MODS > TSF BUILDER: README 4e)
	shutil.copy2(os.path.join(ROOT, "localisation", "ndiv.pot"), os.path.join(out, "ndiv.pot"))
	total = sum(os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(out) for f in fs)
	print("  total %.0f MB" % (total / 1e6))


if __name__ == "__main__":
	main()
