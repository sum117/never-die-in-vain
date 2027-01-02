"""A mod's problems reach the MODS page (Mods.problems, scripts/mods.gd "what's wrong with each mod"; 0.8.0). Two test mods in a temp
folder, one broken in every way below, one with a patch on the same file as the broken one, and the kit's own examples; the game
started headless once (tools/mod_problems_test.tscn looks them over and prints each line). Pass: every broken thing named, on the
broken mod only; none on the others.

    python tools/mod_problems_check.py [--keep]     (--keep: leaves the mods folder and prints it, for a look at the page)
Headless, about 30 s. Prints a line per check and "MOD PROBLEMS CHECK: PASS|FAIL" last; exit 1 on a failure.
"""
import json, os, re, shutil, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mod_media_check import ROOT, godot, manifest, put

BAD, GOOD = "ndiv_mp_bad", "ndiv_mp_good"
EXAMPLES = ["example_equipment", "example_patch", "example_research", "example_beta_class", "example_big_beta"]
GUN = json.load(open(os.path.join(ROOT, "mods_example/example_equipment/data/equipment/guns/t87_carbine.json"), encoding="utf8"))
P = "patches/%s/data/" % BAD
HAT = "res://assets/wardrobe/hats/hat_boonie.glb"  # (a model that isn't hair, a jacket or clothes)
FILES = {  # the broken mod's files
    P + "beta_kinds.json": {"kinds": {"tank": {"hp": 1e9, "hpp": 5, "speed": "fast"}}},
    P + "beta_kindz.json": {"kinds": {}},
    P + "servo_strain.json": b'{"moves": {,}}',
    P + "wardrobe.json": {"items": {"__merge_by_id": [{"name": "no id"}]}},
    P + "hairstyles.json": {"styles": {"mp_bald": {"body": "female", "like": "bob"}, "mp_hime": {"name": "Hime", "body": "female", "like": "mullet"},
                                       "mp_lost": {"name": "Lost", "body": "male", "like": "spiky", "model": "res://mp_none.glb"},
                                       "mp_hat": {"name": "Hat", "body": "female", "like": "bob", "model": HAT},
                                       "mp_whole": {"name": "Whole", "body": "female", "like": "bob", "pilots": "res://mp_none"}}},
    P + "pilot_motion.json": {"clips": {"Walk": {"blend": "slow", "start": "step"}, "Wlak": {"blend": 1}, "Idle": {"speed": 90}}},
    "data/wardrobe.json": {"rolls": 5, "items": [{"id": "mp_coat", "name": "MP coat", "slot": "jacket", "tier": "C", "cuts": {"master_": "res://mp_none.glb"}},
                                     {"id": "mp_vest", "name": "MP vest", "slot": "jacket", "tier": "C", "cuts": {"master_": HAT}},
                                     {"id": "mp_dress", "name": "MP dress", "slot": "outfit", "tier": "C", "models": {"female": HAT}},
                                     {"id": "mp_plate", "name": "MP plate", "slot": "hardsuit", "tier": "C", "jackets": False, "under_jacket": {"female": HAT},
                                      "models": {"female": "res://assets/pilots/set4/fu_bob.glb"}},
                                     {"id": "mp_cap", "slot": "head", "tier": "C"},
                                     {"id": "mp_suit", "name": "MP suit", "slot": "outfit", "tier": "C", "models": {"female": "res://mp_none.glb"}},
                                     {"id": "mp_armour", "name": "MP armour", "slot": "hardsuit", "tier": "C", "covers": ["legs"],
                                      "models": {"female": "res://assets/pilots/set4/fu_cap.glb"}, "under_jacket": {"female": "res://mp_none.glb", "male": "res://assets/pilots/set4/mu_cap.glb"},
                                      "suit_mask": {"female": "res://assets/wardrobe/thumbs/eye_aviators.png", "male": "res://mp_none.png"}}]},
    P + "tsf_stats/f4.json": {"move": {"runn": 2.0}, "armour": 5},
    "data/tsf_stats/f44.json": {"move": {}},
    "data/equipment/guns/mp_typo.json": b'{\n"name": "Typo",\n"stats": {"rate": 5\n',
    "data/equipment/guns/mp_gun.json": dict(GUN, name="MP gun", stats={"rate": 900, "damage": 3}),
    "data/equipment/guns/mp_noname.json": {k: v for k, v in GUN.items() if k != "name"},
    "data/pylon_fcs.json": {"profiles": {"standard": {"nope": 1}}},
    "data/research/mp_tree.json": {"tree": "mp_tree", "nodes": [{"id": "mp_n", "name": "N", "cost": {"gold": 5}}]},
    "tsf/mp_tsf/tsf.json": b"{oops",
}
WANT = [  # each: words one of the broken mod's lines must hold
    ("beta_kinds.json", "tank.hp ", "->"), ("beta_kinds.json", "tank.hpp", "isn't one"), ("beta_kinds.json", "tank.speed", "must be a number"),
    ("beta_kindz.json", "the game has no"), ("servo_strain.json", "not JSON (line 1:"), ("wardrobe.json", 'has no "id"'),
    ("hairstyles.json", 'mp_bald needs a "name"'), ("hairstyles.json", 'mp_hime needs a "like", one of bob'), ("hairstyles.json", "mp_lost", "mp_none.glb isn't there"), ("hairstyles.json", "mp_hat", 'has no mesh named "hair..'),
    ("hairstyles.json", 'mp_whole "pilots": res://mp_none/ has none of master_bob.glb'),
    ("wardrobe.json", "mp_vest", 'cuts "master_"', 'has no mesh named "jacket..'), ("wardrobe.json", "mp_dress", 'models "female"', "hat_boonie.glb has a mesh with"),
    ("wardrobe.json", "mp_plate", 'under_jacket "female"', "hat_boonie.glb has a mesh with"),
    ("pilot_motion.json", "Walk.blend must be a number"), ("pilot_motion.json", 'no clip is called "Wlak"'), ("pilot_motion.json", "Idle.speed 90.0 -> 4.0"),
    ("wardrobe.json", "mp_coat", 'cuts "master_"'), ("wardrobe.json", "mp_cap", 'needs a "name"'), ("wardrobe.json", "mp_suit", 'models "female"', "mp_none.glb isn't there"), ("wardrobe.json", '"rolls" must be an object'),
    ("wardrobe.json", "mp_armour", "covers", "isn't for a hardsuit"), ("wardrobe.json", "mp_armour", 'under_jacket "female"', "mp_none.glb isn't there"), ("wardrobe.json", "mp_armour", 'under_jacket "male"', "needs a model"),
    ("wardrobe.json", "mp_armour", 'suit_mask "male"', "mp_none.png isn't a .png, .jpg or .webp that is there"), ("wardrobe.json", "mp_armour", 'suit_mask "female"', "isn't a picture of the size"),
    ("tsf_stats/f4.json", "runn"), ("tsf_stats/f4.json", '"armour" must be an object'), ("tsf_stats/f44.json", "no machine is called f44"),
    ("mp_typo.json", "not JSON (line"), ("mp_gun.json", '"rate" 900'), ("mp_gun.json", '"damage" isn\'t one'), ("mp_noname.json", "skipped"),
    ("pylon_fcs.json", '"nope"'), ("mp_tree.json", "mp_n can't be researched"), ("tsf/mp_tsf/tsf.json", "skipped"),
    ("PNG", "not a PNG"), ("OGG", "not an OGG sound"),
]


def main():
    tracked = subprocess.run(["git", "ls-files", "assets/loading/*.jpg", "audio/sfx/*.ogg"], cwd=ROOT, capture_output=True, text=True).stdout.split("\n")
    pic = next(f for f in tracked if f.endswith(".jpg") and 'type="CompressedTexture2D"' in open(os.path.join(ROOT, f + ".import"), encoding="utf8").read())
    snd = next(f for f in tracked if f.endswith(".ogg") and os.path.exists(os.path.join(ROOT, f + ".import"))
               and 'type="AudioStreamOggVorbis"' in open(os.path.join(ROOT, f + ".import"), encoding="utf8").read())
    tmp = tempfile.mkdtemp(prefix="ndiv_modproblems_")
    mods = os.path.join(tmp, "mods")
    for i in (BAD, GOOD):
        manifest(os.path.join(mods, i), i, "0.7")
    for f, d in FILES.items():
        put(os.path.join(mods, BAD), f, d if isinstance(d, bytes) else json.dumps(d, indent="\t").encode())
    put(os.path.join(mods, BAD), pic, b"this is no picture at all")
    put(os.path.join(mods, BAD), snd, b"this is no sound at all..")
    put(os.path.join(mods, GOOD), "patches/%s/data/beta_kinds.json" % GOOD, b'{"kinds": {"warrior": {"hp": 3}}}')
    for e in EXAMPLES:
        shutil.copytree(os.path.join(ROOT, "mods_example", e), os.path.join(mods, e))
    ids = [BAD, GOOD] + [json.load(open(os.path.join(mods, e, "mod.json"), encoding="utf8"))["id"] for e in EXAMPLES]
    args = ["--mods-dir=" + mods.replace("\\", "/"), "--mods=" + ",".join(ids)]
    r = subprocess.run([godot(), "--headless", "--audio-driver", "Dummy", "--path", ROOT, "res://tools/mod_problems_test.tscn", "--"] + args,
                       capture_output=True, text=True, encoding="utf8", errors="replace", timeout=240)
    log = r.stdout + r.stderr
    got = {}
    for i, t in re.findall(r"^PROBLEM (\S+) (.*)$", log, re.M):
        got.setdefault(i, []).append(t.strip())
    fails = 0

    def check(ok, what):
        nonlocal fails
        fails += not ok
        print("%s  %s" % ("ok  " if ok else "FAIL", what))

    check("PROBLEMS DONE" in log, "the mods looked over")
    for i in ids:
        check("MODS: loaded %s " % i in log, "%s loaded" % i)
    for w in WANT:
        w = tuple({"PNG": pic, "OGG": snd}.get(x, x) for x in w)
        check(any(all(x in t for x in w) for t in got.get(BAD, [])), " / ".join(w))
    for i in ids[1:]:
        check(i not in got, "%s has none%s" % (i, "" if i not in got else ": " + "; ".join(got[i])))
    errs = sorted(set(re.findall(r"^SCRIPT ERROR.*$", log, re.M)))
    check(not errs, "no script errors" + ("".join("\n      " + e for e in errs)))
    print("\n".join("      " + t for t in got.get(BAD, [])))
    print("\n".join(re.findall(r"^MODS: looked over.*$", log, re.M)))
    if "--keep" in sys.argv:
        print("KEPT", " ".join(args))
    else:
        shutil.rmtree(tmp, ignore_errors=True)
    if fails and not got:
        print(log[-3000:])
    print("MOD PROBLEMS CHECK: %s" % ("PASS" if not fails else "FAIL (%d)" % fails))
    sys.exit(1 if fails else 0)


main()
