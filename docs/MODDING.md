# Modding NEVER DIE IN VAIN

<!-- project only -->
The modding kit carries this guide as MODDING.txt (`guide()` in `tools/make_modkit.py`), without what stands between marks
like the ones round this paragraph, the `Code:` lines and the `Tests:` lines. Put anything players shouldn't have between them.
<!-- /project only -->

Mods can add custom missions and replace the game's models, skeletons, animations, textures, sounds, scenes and data. They can't add code.
Code: `scripts/mods.gd` (the loader, the first autoload), `scripts/mods_page.gd` (MODS on the main menu).

**When something doesn't work:** open MODS in the main menu. Under each mod that's on, it lists what the game couldn't use:
a file that isn't valid JSON (with the line), a patch it skipped, a key it doesn't know, a value it brought into range. The
log has the same lines. MOD_CHANGES.txt in the kit lists what changed in the game's own files with each version.

**The full list:** [MOD_REFERENCE.md](MOD_REFERENCE.md) has every file a mod can add, replace or patch and every key the
game reads in it, with its type, default and range (the largest files' tables in
[MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md)). The same as data, for tools and AI assistants:
`tools/modkit/mod_reference.json`. The modding kit carries all three. This guide explains; the reference lists.<!-- project only -->
`python tools/check_mod_reference.py` checks the list against the code (any `data/` file or key it doesn't have).<!-- /project only -->

## Mission packs

A compatible folder or ZIP mod can add missions under `data/custom_missions/<mod_id>/`. Use the ID in the root manifest and a separate JSON or .ndiv file per mission. For example, `north_watch` can ship `data/custom_missions/north_watch/escort.json`. Enable the mod and restart. These plans (`ndiv.plan.1`) are listed only in the project's DEVELOPER MENU > OLD MISSION BUILDER (MY MISSIONS), never in a build: for players, ship a game operation instead (below). The mission reader checks each selection before launch.

**Game operations** (the files behind the game's custom missions) are what players get: CUSTOM MISSIONS lists every `data/operations/<id>.json`, a mod's new ones too
(under EXAMPLES), read with patches. Make one in DEVELOPER MENU > MISSION BUILDER or by hand; the format is the
Mission Kit's `OPERATIONS.md`, and its `check-operation.cmd` checks a file. The sortie types' operation hooks
(`data/sorties/<type>/variant.json`) and the operations' radio lines (`data/radio_lines_operations.json`) are ordinary
data files: a patch changes them.

### A mod's own mission tab

Since 0.8.0. `mod.json`: `"missions": {"tab": "NORTH WATCH", "menu": true}`. The missions in the mod's `data/operations/` get
a tab of that name on the mission board, under the game's tabs. With `"menu": true` they also get an entry of that name on the
main menu, which opens CUSTOM MISSIONS with only them. They stay under FROM YOUR MODS too.
Code: `Mods.mission_tabs`, `MissionBoard.shelf`, `play_mod` in `scripts/custom_missions/operations_page.gd`.

- `tab`: up to 20 characters. `menu`: `true` or `false` (left out: `false`).
- Three mods can have a tab at once, the first three in the MODS order. The missions of any others are in CUSTOM MISSIONS.
- One that can't be used is left out, and MODS says why. Older versions of the game ignore it.

The example: `mods_example/example_big_beta` (the kit's `big_beta_example/`).
<!-- project only -->- **Check:** `res://tools/mod_missions_check.tscn -- --mods-dir=<repo>/mods_example --mods=example_big_beta,example_beta_class`.
  `MODMISSIONS PASS`.<!-- /project only -->

### Keys of a mission's own

Since 0.8.0. Every player has four MISSION KEYs in SETTINGS > CONTROLS (the numpad's 1 to 4 unless they changed them). A custom
mission's event says what one does: `"when": {"key": 1}`, with `"show": "CALL THE TANKS"` to put it on the HUD next to each
pilot's own key. They work for guests too, who need nothing installed. See "Mission keys" in the mission kit's `OPERATIONS.md`.
A mod can't add keys of another name.
Code: `KeyBinds` (`mission_key_1` to `mission_key_4`), `StoryEvents.press_key`.
<!-- project only -->- **Check:** `python tools/mission_keys_check.py`. `MISSIONKEYS PASS`.<!-- /project only -->

### Missions made outside the game

A program of yours can write missions too. Save each as a JSON file in the missions folder (CUSTOM MISSIONS > OPEN MISSIONS
FOLDER). The game reads the folder each time a list opens and again when a file changes, so there's no restart.
In multiplayer the mission that's primed goes out whole to the others: nobody else needs the file.

### A pack's own music, radio lines and sounds

A pack can bring its own audio: put plain `.ogg`, `.mp3` or `.wav` files in `data/custom_missions/<mod_id>/audio/` (ZIP or folder). A mission's events (the `"events"` list of a game operation, `Place.check_events`) can name them by their full path, `res://data/custom_missions/<mod_id>/audio/<file>`:

- **Music**: `["music", path, from s, loop from s, loop to s, dB]` (PLAY MUSIC in the operation editor). It plays through the game's music player at the music volume and ducks under the radio like the game's own tracks. Loop to 0 loops the whole file.
- **Radio line** (a maker's own sounds, speakers and CP need no pack: the MISSION BUILDER's RADIO tab puts them in the mission's file): `["packsay", "SPEAKER", "Caption", "<clip path>"(, urgent)]` (OWN RADIO LINE). The speaker is `CP` or any name up to 12 letters (shown on the subtitle); the caption up to 200 letters; the clip is optional; `true` in fifth place says it at once, ahead of the queue. It goes out on the radio channel with the radio filter and subtitle, queued like the game's own lines, and RADIO SILENCE and the radio settings apply.
- **Sound cue**: `["sound", "<clip path>"]` (PLAY SOUND) plays in the cockpit; `["sound", "<clip path>", "<place>" or [x, z], dB]` plays at that point in the world (dB -40 to 12). At most six cues play at once; a seventh cuts the oldest.
- **The rest:** an event's `do` can also be any story cue without its time (`say`, `objective`, `wake`, `advance`,
  `supply_drop`, `barrage`, `bombers`, `ally_spawn` ...), and `win`, `lose`, `watch`, `release`, `mark`, `unmark`. The cue kinds are listed
  in [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#missions-mission).

Sub-folders of `audio/` work in a file, but the editor's pickers list only `audio/` itself.

A file that isn't there (a mission sent without its mod) or can't be read is not an error: the radio line shows its caption alone, the music and sounds are skipped, and the log gets one `PACKAUDIO` line. Everyone playing a mission together needs the same mod (see Multiplayer below), so the files are on every machine; each machine plays its own copy. The files are read as plain files (no import step): save an `.ogg` as Ogg Vorbis. Use your own sounds or ones you may share.

<!-- project only -->In the project, **Share → Save to Mod** in the OLD MISSION BUILDER adds a copy of a plan to a folder mod. The [Mission Kit](../tools/mission_kit/README.md) that ships beside the executable is the game operations kit: `OPERATIONS.md`, examples and `check-operation.cmd` (headless checking). [Custom missions](custom_missions.md) describes the editor and controls.<!-- /project only -->

## What a mod is

One `.zip` in the `mods` folder: next to `NDIV.exe` in a build, `%APPDATA%\Godot\app_userdata\NDIV\mods` in a dev run.
`mod.json` sits at the zip's root. Every other file sits at the game's own path for it, without `res://`:

```
example_callsigns.zip
  mod.json
  data/player_callsigns.json        replaces res://data/player_callsigns.json
```

`mod.json`:

```json
{
	"id": "example_callsigns",
	"name": "Example: Short Callsign List",
	"version": "1.0",
	"author": "NDIV",
	"description": "One line for the MODS page.",
	"game_version": "0.7",
	"requires": ["other_mod_id"],
	"settings": [{"id": "big_boom", "name": "BIGGER EXPLOSIONS", "hint": "One line.", "default": true}],
	"missions": {"tab": "NORTH WATCH", "menu": true}
}
```

- `id`: lower case letters, digits, `-` and `_`. Unique: a second mod with the same id is skipped. Start the ids of
  your new items (guns, shields, TSFs, missions) with it too (`mymod_rifle`), so no other mod ships a file at the same
  path. When two ticked mods do, MODS says FILE CLASH and the one lower in the list is used (`Mods.clashes`).
- `version`: any text. It's shown in the menu and in bug reports.
- `game_version`: the game version the mod was made for. Each part you give must match the game's: `"0.8"` loads on
  0.8.0-alpha, `"0.6"` doesn't. Mods made for 0.7 still load on 0.8. A mod made for another version is skipped, and MODS says why.
- `requires` (optional, since 0.7.10): the ids of the mods yours builds on, a list (one id as a word works too). Split a
  big mod into a core and add-ons this way. Code: `Mods.needs_missing`, `Mods.ordered`, `scripts/mods_page.gd`.
  - **Load order:** a mod's needs load before it, whatever the list says (they're moved up to just above it), so its
    files and patches go on over theirs. UP / DN never move a mod above one it needs.
  - **MODS:** ticking a mod ticks the mods it needs (checked first, like any tick); unticking one unticks the mods that
    need it. A ticked mod whose need is missing, not ticked, or skipped says `NEEDS ...`, and the page says it WON'T LOAD.
  - **At launch:** a mod whose need didn't load is skipped (`MODS: skipped <id>: needs ...` in the log). Two mods that
    need each other never load.
  - Not a version check: any version of the mod it names counts. In multiplayer the key still matches the data itself.

- `settings` (optional, since 0.8.0): on/off switches for the player. See [A mod's own settings](#a-mods-own-settings).
- `missions` (optional, since 0.8.0): a tab of its own for the mod's custom missions. See [A mod's own mission tab](#a-mods-own-mission-tab).

The example is `example_callsigns`<!-- project only --> (`mods_example/example_callsigns/`; build it with `python tools/make_mod_zip.py mods_example/example_callsigns`)<!-- /project only -->.
Every build ships it in `mods/`, switched off.

<!-- project only -->
## The modding kit

Every build ships `mods/MODDING_KIT/` (not a mod: no mod.json, the game ignores it), made by `tools/make_modkit.py`
(`builds/modkit/`; `tools/export_release.sh` step 5 copies it in). Its README.txt is the modders' guide (source:
`tools/modkit/README.txt`). It holds the game's model files at their paths with their `.import` settings (the bald pilot
bodies, two finished pilots, UAL1, the F-4 torso, tiles and bake (not the F-15: 2026-12-11, its maker is being asked), the pylons, guns, sword, knife, shields, pod,
cockpit arms), the TSF skeletons exported by the game itself (`pose_lab.gd --pl-export`, rest pose, joints named
`JOINT_<part>`), the TSF part and pilot bone lists, the pilot file table and a template mod. Only what may be shared:
never the bought packs or Giovanni Rossi's guns (`FILES` / `NEVER` in the script). About 154 MB.

<!-- /project only -->

## Making a mod in the game

For playtesters: see something wrong (a shield held upside down), fix it in a tool, save the fix as your own mod.

1. MODS > type a name > **NEW MOD**. It makes `mods/<id>/` with `mod.json`, `README.txt` and `CHANGELOG.txt`.
2. In a tool, pick your mod under SAVE AS A MOD (or + NEW MOD... and a name there) and press **SAVE TO <NAME> MOD**.
   The button always names the mod it writes into. Each save writes the tool's **whole** file into the mod at the
   game's path, adds a line to `CHANGELOG.txt`, and ticks the mod (last in the load order, so it wins).
3. Restart the game.

| Tool | What it saves | File |
|---|---|---|
| POSE LAB | pose fixes: every joint you moved off the game's pose, for that machine and what its hands hold (set them in the READY pose) | `data/pose_offsets.json` |
| CLOTHING STUDIO | the prop's hold in the hand (pick a PROP first): only RIGHT-hand holds are used about the base; a hold set on one body is used on every body that has none of its own | `data/prop_holds.json` |
| COCKPIT POSER | the first-person arms and guns tune | `data/fp_pose_tune.json` |

A folder mod is zipped at launch into `user://mods_built/<process id>/<id>.zip`, then checked and loaded like any zip. To share
one, zip the folder's contents (`mod.json` at the zip's root). Any folder in `mods/` with a good `mod.json` works the same.

**Pose fixes** (`scripts/pose_offsets.gd`): the game ships `data/pose_offsets.json` empty. Each fix is a part's own
change in place and turn, laid on top of the game's pose every time a machine is posed, keyed by the machine
(`f4`, `f15`...) and what each hand holds (`shield|gun`: left, right; `empty`, `gun`, `sword`, `shield`). A fix holds in
every action with that loadout, blocking and swinging too, so set it from the stance. Not covered: fingers, and the
pauldrons don't follow an arm fix. Only machines with a fix pay anything for it. Saving builds on the fixes already
loaded, so a second save keeps the first. A custom TSF has no fixes of its own: a fix saved on one is kept under its base
machine (`f4`, `f15`, `t94`) and changes every machine on that base.

Two mods with the same file: the lower one in the list wins **all** of that file. A tool's save writes the file as
the game has it now (your fix plus whatever the loaded mods had), so save into one mod per file. In the CLOTHING STUDIO
that includes the holds you saved earlier with SAVE HOLD.

These files are under `data/`, so a mod carrying one must match in multiplayer (When something goes wrong).

## How overriding works

- At startup, before any other game script or scene loads, each ticked mod is checked and loaded with
  `ProjectSettings.load_resource_pack(zip, true)`. From then on, its files replace the game's at the same paths.
- A file replaces the game's **whole** file. A data mod carries the complete JSON, including the keys it doesn't change,
  unless it ships a patch: [Patch files](#patch-files) change only the keys they name.
- Load order is MODS' list, top first, with each mod's `requires` above it. Where two mods change the same file, the
  lower one wins (UP / DN to move them).
- Ticks and order are saved in `user://settings.cfg` under `[mods]`. Changes apply on the next launch.

## Patch files

Since 0.7.10 (list item 1). A data mod can change only the keys it needs instead of carrying the whole file, and any
number of mods can patch the same file. Code: `scripts/mods.gd`, "--- patch files ---" (`Mods.read_json`, `_patch_setup`,
`_merge_patch`).

- **Where:** `patches/<your mod id>/data/<path>.json` patches the game's `data/<path>.json`. Only the folder under your
  own mod's id is read, so two mods never ship the same patch file and never FILE CLASH over one.
- **When:** on the file as the loaded mods have it (a mod's whole file at that path comes first), then each ticked mod's
  patch in the MODS load order, top first.
- **What:** a JSON Merge Patch (RFC 7386): an object merges key by key, at every level; `null` removes the key; anything
  else (a number, a word, a list) replaces the value whole.
- **Lists of records** (most `data/` files hold lists of objects with an `"id"`): where the file has such a list,
  `{"__merge_by_id": [records]}` in its place merges each record into the one with the same `"id"` (by the rules
  above), adds a record with a new id at the end, and removes one written `{"id": "x", "__remove": true}`. It works at
  the top of a file that is a list, or at any key that holds one. `"__merge_by_id"` must be the only key in its object.
- Not every file keeps its records that way. Some key them by id in an object: `data/radio_lines*.json`'s `"lines"`
  (patch with plain keys: `{"lines": {"contact": {"en": "..."}}}`). Some lists have no ids, so a patch replaces the whole
  list: `data/bark_context.json`'s `"rules"`, `data/iso_rooms/base.json`'s `"rooms"`, `data/pilot_pool.json`'s
  `"callsigns"` and `"voices"`. [MOD_REFERENCE.md](MOD_REFERENCE.md) shows each file's shape.

The example, `mods_example/example_patch` (the kit's `patch_example/`). `patches/example_patch/data/equipment/guns/amws21.json`
sets the AMWS-21's damage a round; its name, model and points stay the game's:

```json
{"stats": {"dmg": 1.8}}
```

`patches/example_patch/data/wardrobe.json` adds a hat to the COMMISSARY:

```json
{"items": {"__merge_by_id": [
	{"id": "example_range_hat", "name": "Range Hat", "slot": "head", "tier": "C", "price": 90,
	 "desc": "Lost property from the rifle range. Nobody came back for it.",
	 "model": "res://assets/wardrobe/hats/hat_boonie.glb"}
]}}
```

A second mod below it could make that hat cheaper and take the bucket hat out:

```json
{"items": {"__merge_by_id": [{"id": "example_range_hat", "price": 60}, {"id": "hat_bucket", "__remove": true}]}}
```

The Range Hat borrows the boonie's model and its fit. A hat with a new model needs a fit too: put it on the item, as a
`"fit"` object, and it travels with the item (the same keys as `assets/wardrobe/hats/hat_fits.json`; a key you leave out
is taken from that file's entry for the model, when it has one):

```json
{"id": "my_cap", "name": "My Cap", "slot": "head", "tier": "C", "price": 90, "desc": "...",
 "model": "res://assets/wardrobe/hats/my_cap.glb",
 "fit": {"scale": 0.31, "sy": 1.0, "up": 0.0, "fwd": 0.0, "pitch": 10.0}}
```

`scale` the hat's size, `sy` its height on top of that (1 = as modelled), `up` and `fwd` metres up and forward from the
hat layer's brow, `pitch` degrees tilted back. `scale`, `up`, `fwd` and `pitch` must all be numbers (from the item's `fit`
or the model's entry) or the hat is left out. Two hat mods each carry their own `fit`, so they
don't clash. Eyewear has no fit: its model's origin sits at the bridge of the nose.

A jacket has a `"cuts"` object instead of a `"model"`, one GLB for each body it's made for. Each has a mesh object (in
Blender: the object, not its mesh data) whose name begins with `jacket`, modelled over a base pilot's body and skinned to its
skeleton:

```json
{"id": "my_jacket", "name": "My Jacket", "slot": "jacket", "tier": "C", "price": 200, "desc": "...", "fitted": true,
 "cuts": {"master_": "res://assets/wardrobe/jackets/my_jacket.glb", "msf_": "res://assets/wardrobe/jackets/my_jacket.glb"}}
```

`master_` is a woman in casual clothes, `msf_` one in the hardsuit (its armour comes off under a jacket), `m_` and `msm_` the
men's. The WARDROBE offers a jacket only to pilots it has a cut for, so this one is for the women. For a hat or eyewear, say it with `"bodies": ["female"]` (or
`["male"]`; left out, both). The COMMISSARY sells everything and says who it's for. `"fitted": true` keeps the jacket as you
modelled it; without it the game makes it a little wider and higher at the shoulders. The dog and the frog wear the men's cut,
always reshaped to them.

An outfit, a top, a bottom, legwear or shoes take the place of the casual clothes, a hardsuit that of the game's hardsuit:
[Pilot outfits](#pilot-outfits).

A mistake never closes the WARDROBE: an item with no `name`, `slot` or `tier`, or whose model isn't there, is left out, and so is
a field of the wrong kind. The game opens a model when a pilot first wears it, so a big mod doesn't hold it up. One it can't use (a
jacket with no mesh named `jacket..`) is listed but never worn, and can't be bought. Each mistake is named under your mod on the
MODS page, which opens all your models, and in the log (`WARDROBE: ...`).

- **Only files that exist:** a patch for a file neither the game nor a loaded mod has is skipped; a new file goes in
  whole, at its own path. Only `.json` files under `data/`.
- **Never a crash:** a patch that isn't JSON, names no file, sits outside `patches/<id>/data/`, puts `__merge_by_id`
  where there's no list or has a record with no `"id"` is skipped whole, with one `MODS: patch <mod> <file>: <why>:
  skipped` line in the log; the other patches still apply. `MODS: n patch files on ...` lists the patched files.
- **Readers:** the game reads `data/` JSON through `Mods.read_json(path)`: the file parsed with the patches laid on,
  merged once and kept, each caller getting its own copy; a file no patch touches is read exactly as before. New code
  that reads a `data/` JSON file should use it. Not read with patches yet (a whole-file mod still works on them):
  `sidearms.json`, `terrain_version.json`, the mission builder's example missions (`ndiv_last_line.json`
  and the like: read as text and checked like a player's own mission file), the Hive spire's shape
  (`zones/<id>_spire_shape.json`), `cosmetics_atlas.json`, the debug scenes (`debug_scenes*.json`), and a mission file
  where a debug scene forces a sortie roll or `--sortie-validate` checks it (from the board it's read with its patches).
  Text files (`data/dossiers/<id>.txt`, `dossier_prompt.txt`) are always replaced whole. A custom pilot's `pilot.json`
  and a custom TSF's `tsf.json` aren't under `data/`, so no patch. Network settings never are (below).
- **City plans:** a city's streets are cached (`user://city_cache`) by the plan as the game reads it (a patch laid
  on), so a patch on `data/cities/<city>.json` rebuilds the streets.
- **Multiplayer:** a patch counts like a data file: `Mods.mp_key()` hashes each patched file as the game reads it, every
  patch laid on (`Mods.patch_lines()`; `LOCAL_ONLY`'s files and a mission's `board_art` left out), and the join refusal names the mods that patch.
  Since 0.7.10 that's the result, not the patches: the same mods ticked in another order join each other unless the
  order changes a file (two patches setting the same key).
<!-- project only -->- **Check:** `res://tools/patch_check.tscn -- --mods-dir=<repo>/mods_example --mods=example_equipment,example_patch`
  (headless, ~10 s): the example through the mod system (`read_json`, the equipment registry, the wardrobe), two test
  mods mounted on top (a second patch on the same files and one on a mod's own file; a mod of bad patches, each
  skipped), and the key. `PATCHTEST PASS`. With `-- --patch-nomod`: nothing patched, the key `""`.<!-- /project only -->

## A mod's own settings

Since 0.8.0. A mod can put on/off switches of its own on SETTINGS > MOD SETTINGS, under its name. Mods hold no code, so a
switch turns files on or off. Code: `scripts/mods.gd`, "--- a mod's own settings ---"; the page: `SettingsRows.ids`, `_mod_row`.

- **mod.json:** `"settings": [{"id", "name", "hint", "default"}]`. `id`: lower case letters, digits, `-` and `_` (the
  player's choice is saved by it, so keep it). `name`: up to 40 characters. `hint`: one line. `default`: `true` or `false`
  (left out: off). 24 a mod.
- **The files:** `options/<setting id>/`, laid out like the mod itself: `options/big_boom/assets/x.png` goes in as
  `assets/x.png`, `options/big_boom/patches/<mod id>/data/x.json` as that patch. On: over the mod's own files, in the
  list's order (the lower one wins a file two of them have). Off: left out.
- **When:** read at launch. After a change the row says RESTART.
- **Checks:** the switched-on files are checked like a mod, by the path they end up at. If they're refused, all the mod's
  settings are off and MODS says why. A setting with a bad `id` or `default` is left out, one with no files does nothing;
  MODS says so too.
- **Multiplayer:** a switched-on `data/` file or patch counts in the key like any other, so everyone needs the same setting.
- Older versions of the game ignore `settings` and `options/`: give `game_version` `"0.8"`.

The example: `mods_example/example_settings` (the kit's `settings_example/`).
<!-- project only -->- **Check:** `res://tools/mod_settings_check.tscn -- --mods-dir=<repo>/mods_example --mods=example_settings`, and again with
  `--mod-setting=example_settings/hard_rounds=off --mod-setting=example_settings/cheap_hats=on`. `MODSETTINGS PASS`.<!-- /project only -->

## Making a mod

**Data (JSON, text):** copy the game's file, edit it, and zip it at the same path next to a `mod.json`; or ship only
the keys you change as a [patch](#patch-files) (`.json` files only: a text file is replaced whole). No Godot needed.
Every file and key: [MOD_REFERENCE.md](MOD_REFERENCE.md).

**Textures and sounds:** your own plain file at the game's path. No Godot needed: see
[Replacing a texture or a sound](#replacing-a-texture-or-a-sound).

**Models, skeletons, animations:** the game only loads these imported, so they come from a Godot project (textures and sounds
can come this way too, keeping Godot's VRAM compression):

1. Make a new Godot **4.7.2** project.
2. Put your files at the game's paths, for example `res://assets/ui/title_bg.png`, plus `res://mod.json`.
3. Let the editor import them. Keep the import settings the game uses, such as a glb's skeleton and animation options.
   Leave a glb's `meshes/generate_lods` on (Godot's default, and on in every kit file): those are the distance versions the
   game draws (`WeaponMeshes.surface_lods` keeps them on a gun). Off, the model is drawn in full at any range, short of
   a TSF's far silhouette. A model can't bring hand-made LODs; only the first mesh of a gun's glb is used.
4. Export: Project > Export, add any preset, Resources tab: "Export selected resources", tick your files. Add
   `mod.json` to the non-resource filter. Then "Export PCK/ZIP..." and save as **`.zip`**. A `.pck` is refused,
   because the game can't look inside one before loading it.
5. Drop the zip into `mods/`, tick it in MODS, and restart.

A folder mod works the same: the export's files in `mods/<id>/`, its `.godot/imported/` (and `.godot/exported/`) included.
Until 0.7.10 a folder mod's zip left `.godot/` out, so its imported textures and sounds stayed the game's or went silent.<!-- project only -->
(NDIV-39); `Mods._list_files` now keeps those two folders and nothing else of `.godot`.<!-- /project only -->

To list every file a mod can replace, start the game with `-- --mods-list-files`. It writes `mods/game_files.txt`.

**Models and skeletons:** the game finds bones, nodes and animations by name: the TSF rigs (`mech_v3.gd`,
`f4_excalibur_rig.py`'s tables), the pilots, the BETA. Keep those names in a replacement. Different bone names or a
missing animation won't crash the game, but the model won't move right.

## Replacing a texture or a sound

Since 0.7.10 (NDIV-39). No Godot needed.

1. Find the file: start the game once with `NDIV.exe -- --mods-list-files`; it writes `mods/game_files.txt` with every
   path. Pictures end in `.png`, `.jpg` or `.webp`, sounds in `.wav`, `.ogg` or `.mp3` (gun sounds: the kit's
   `reference/gun_sounds.txt`; radio lines: `audio/radio/`).
2. MODS > type a name > **NEW MOD**. It makes `mods/<id>/` with a `mod.json`, and ticks it.
3. Put your file in that folder at the same path, with the same name and ending. To replace
   `res://audio/sfx/slug120b_1.wav`: `mods/<id>/audio/sfx/slug120b_1.wav`.
4. Restart the game.
5. To share it, zip the folder's contents (`mod.json` at the zip's root).

- A sound must be the format its ending says: PCM WAV for `.wav`, Ogg Vorbis for `.ogg`, MP3 for `.mp3`. Renaming doesn't
  convert it (the game's code expects each ending's own kind of stream). A picture can be PNG, JPEG or WebP whatever its
  ending, up to 8192 px a side.
- Radio call clips (`audio/radio/cs/`, `body/`, `glue/`) must be 16-bit mono 24000 Hz PCM WAV, or they're skipped and the
  call loses that part. A replaced line keeps its old subtitle: the words are in `data/radio_lines*.json`.
- Keep a picture's size and layout where the game cuts it up (the pilot head sheets, decal sheets).
- A sound the game loops keeps looping, whether its code or its import loops it. The end must run into the start.
- A picture loads uncompressed with mipmaps: about 4x the video memory of the game's own (VRAM compressed). Fine for a
  few; for hundreds of large ones, import them in Godot (above).
- A file the game can't read is skipped: `MODS: <path>: <why>: the game's own is used` in the log.
- Only paths the game imports as a 2D texture or as that kind of sound; the log names any other it skips (a texture
  array, say). A texture packed inside a model (`.glb`) comes with the model, but many models keep theirs as separate files
  (`f4_surface.png`, `k89_shield_albedo.png`). A font comes from a Godot export, not a plain file. The window icon loads
  before any mod and stays the game's.
- A mod that also carries the path's `.import` (a Godot export) goes Godot's way. Two mods with the same file: the lower
  one in MODS is used (FILE CLASH), a plain file and an imported one alike.
- Multiplayer: not compared. Only you see and hear yours.
- Not yet: a NEW plain picture or sound at a path the game hasn't got (a new gun's own sounds already take plain files:
  "Adding equipment"; so does a mission's picture, below).

### A mission's picture

Since 0.7.11. The picture over a mission's name on the MISSION BOARD is its `board_art`. To change it, patch that one key and
put your picture in the mod:

```
mods/my_pictures/
  mod.json
  mod_assets/my_pictures/seawall.png
  patches/my_pictures/data/missions/seawall.json
```

`seawall.json`:

```json
{"board_art": "res://mod_assets/my_pictures/seawall.png"}
```

- A plain PNG, JPEG or WebP, any path in your mod. The board shows it as a 560 x 200 band. The game's own are 1120 x 400,
  the same shape; a taller picture shows only its middle.
- Name the patch after the mission's file in `data/missions/`. A new mission of your own names its picture the same way.
- `"board_art": ""` shows no picture.
- To replace the game's picture without a patch, put yours at its path (`assets/board/seawall.png`).
- Multiplayer: a patch that only changes `board_art` isn't compared, so you can still join anyone.

How it works (`scripts/mods.gd`): the game loads `res://x.png` through `x.png.import` to `.godot/imported/x...ctex`, so a
plain `x.png` in a mod was never read. `Mods.RawLoader` sits first in Godot's ResourceLoader list and answers only the
paths where a loaded mod has a plain file (and no `.import` of its own) and the game's `.import` names a
`CompressedTexture2D` or that sound type, so every `load()`, `preload` and scene that asks for the path gets the mod's:
an `ImageTexture`, or an `AudioStreamWAV` / `AudioStreamOggVorbis` / `AudioStreamMP3` with the game's own sound's loop
(read off that sound once: an export keeps no import settings). Anything it can't read goes on to the game's own.

Mods are mounted in `Mods._init`, before any other game script compiles. `mods.gd` names no other game script by its
class name (`Mods._script` loads one by path when it's used): a class name there compiles that script with it, and
everything that script preloads loads before the mods. In 0.7.9 that was most of the game: 41 textures, 12 models,
40 shaders and the VAT meshes were loaded before any mod, and no mod could replace them.

<!-- project only -->
Check: `python tools/mod_media_check.py` (the project) or `--exe <NDIV.exe>` (a build; `tools/export_release.sh` step 4
runs it): four test mods, plain files and a Godot export's, in a folder and a zip, probed headless.
<!-- /project only -->

## Adding equipment

Code: `scripts/equipment.gd` (THE EQUIPMENT REGISTRY). Every hand gun and shield a TSF can carry is one JSON file:
`data/equipment/guns/<id>.json` or `data/equipment/shields/<id>.json`, the file name its id. The game's own (the Type 87
family, the Type-92, the Jian) are files like these too, so built-in and modded gear run through the same code.

- **A mod adds an item** by shipping a new file at a new path, plus its model. Two mods adding different ids never clash
  (one shared list would: the lower mod wins a whole file). Replacing a built-in's file changes that item.
- **The categories are the game's.** Mods can't carry code, so a mod can't invent a new kind of behaviour. Guns choose
  from the game's options (`two_hand`, a `muzzle2` for the 120 mm, `stats` over the 36 mm, the selector's `modes`, a long
  gun's `scope`, `sounds`, since 0.7.8 a `calibre` for the LORE HUD's weapon rows: `Equipment._calibre`); shields choose `"style"`
  `plates` (the Type-92's reactive plates, a `plates` count) or `edged` (the Jian's cutting bash). A new category (a
  grenade launcher, say) needs code first. (`two_hand` and `muzzle2` go inside `"points"`; at the top they're ignored.)
- **A gun's `stats`** (`Equipment.GUN_STATS`, ranges there): `rate`, `dmg`, `spread`, `mag`, and since 0.7.6 `pellets` (one round
  a shot, `dmg` each), `speed`, `pen`, `reload`, `spares` (a hip), `sway`, `kick`, `bloom_rounds`, `bloom`. A missing one is the
  game's: the Type 87's, or the Type 87 Support's `T87S_*` for a two-handed gun (until 0.7.6 those ignored a mod's `dmg` and
  `spread`). `pellets` x `rate` is held to `SHOTS_MAX` (40) a second a gun, the rate lowered. The player reads them from the
  gun's entry (`"gs"`, `Weapons._own`), the AI wing from `Wingman.rgun`. Not in them: the game's own pylon guns (a gun of the registry can ride a pylon: `pylon` below), the 120 mm, the blades.
- **`sounds`**: `fire`, `reload`: an `audio/sfx` name or the mod's own `.ogg` / `.wav` / `.mp3` (plain files work: no import).
  The kit README's 4f is the guide to gun sounds, this way and by replacing files; the kit's `reference/gun_sounds.txt` lists
  which weapon plays which file<!-- project only --> (`GUN_SOUNDS` in `tools/make_modkit.py`: keep it in step with `rifle_fx.gd`, `gun_audio.gd`, `weapons.gd`)<!-- /project only -->.
- **Checked at load, never a crash.** Each value is range-checked: one out of range goes to the nearest, one that isn't a
  number is left out, with a line in the log; a bad file is skipped with `EQUIPMENT: skipped <path>:
  <why>` in the log. Models must be `res://` paths that exist.
- **The hangar** (`LoadoutEditor.hand_items`, `pylon_items`) offers the registry's items in THE EQUIPMENT PICKER (0.7.10,
  `scripts/equipment_picker.gd`): a window of text tiles (no models loaded), in the order of the names as shown (not the load
  order), under tabs, with a search over the name, the `about` line and the id (the file name), and a star for FAVOURITES.
  `"order"` (lower first, 100 left out, -1000 to 1000, then the id; the game's items before mods') is now only the registry's
  own order (`--equipment-check`). A mod's file at a built-in's path counts as a mod's.
- **`picker`** (any item, 0.7.10, list item 87): the picker tab it goes under: `"one_handed"`, `"two_handed"`, `"blade"`,
  `"shield"` or `"other"`. Left out, the game decides: a gun ONE-HANDED, or TWO-HANDED with `"two_hand"`; a shield SHIELD; a
  rack OTHER. Any other word is left out, with a line in the log. A slot shows only the tabs it has items for, and the type
  tabs only when it has two kinds or more. `--equipment-check` prints each item's tab.
- `"pylon_rack"` is the AC Type 87's own key (the PYLON HOLSTER puts it up on an empty pylon as the 87-P). A mod's gun
  uses `"pylon"` (below).
- **On the wire** a livery code still carries a built-in's index (`Livery.SHIELD_KINDS`, `WeaponMeshes.TYPES`) and a
  modded item's id; a receiver without that item shows the default (never a path from a guest's string: NET_RULES 3).
- **Multiplayer:** `Version.wire()` carries `"eq"` (`Mods.mp_key()`: a hash of every `data/` file the loaded mods put in
  but `Mods.LOCAL_ONLY`'s, as the game reads it, and of `Equipment.wire()`, every modded item's id and text and its sound
  files; `""` with none).
  The host turns away a joiner whose key differs (`Net.equipment_mismatch_text`, naming the host's mods that change `data/`).
- **Which mods differ (0.7.12):** after that refusal the joiner sees MODS DON'T MATCH: the host's mods next to their own, and
  for each one what to do (get it, turn it on, turn it off, use the same version or copy, restart, the order). When all of
  the host's are installed, MATCH THEIR MODS ticks and unticks them and restarts the game, after asking. Nothing is
  downloaded. Only mods that count in the key are listed as a difference; looks and sounds never are. Two copies are the
  same when their data files are, whatever `"version"` says, so raise `"version"` each time you share a changed mod. What's
  sent, in the join handshake only: each such mod's id, name, version and a fingerprint of its data files (`ModsDiff`,
  `scripts/mods_diff.gd`), at most 64 mods.<!-- project only --> Checks: `tools/mods_diff_test.tscn`, `tools/mods_join_test.py`.<!-- /project only -->
- **Other machines' shots:** the wire carries one shot (`Net.send_shot`: where, its velocity, its calibre), nothing new for a mod.
  Every machine knows the shooter's gun and draws its pellets and plays its sound itself (`Weapons.remote_shot`). A gun
  with its own `"projectile"` (shells, beams, missiles) sends marked shots instead: see "Projectiles, missiles and racks".
- **Check:** `-- --equipment-check [--mods=<id>]` lists every item, built-in or modded, and a livery round-trip per item.
- **Example:** `mods_example/example_equipment` (a shield, a rifle, a shotgun and an explosive-shell gun on the game's models,
  and a missile rack for the F-4's shoulders; the kit ships it as `equipment_example/`). The kit README's 4d has the full
  field list, 5d the projectiles and racks. Every key with its range: [MOD_REFERENCE.md](MOD_REFERENCE.md#equipment-guns).

Not in the registry yet: the game's own pylon guns (87-P, 57 mm), the swords and the knife; they stay code. A registry gun can
ride a pylon in the 87-P's place from 0.7.10 (`pylon`, below). Pauldron racks
(`data/equipment/racks/`) are in it from 0.7.10: see "Projectiles, missiles and racks".

- **`drag`** (guns and shields, 0.7.10): what carrying it adds to the TSF's drag in the AIR DRAG trial, as a share: `0.04` is 4 %
  more. 0 to 0.3, left out 0. See "TSF stats".
- **`pylon`** (guns, 0.7.10, list item 6): `{"ok": true, "offset": [x, y, z], "rot": [x, y, z], "scale": s}` lets the gun ride a
  shoulder pylon in the AC Type 87-P's place: the hangar's LEFT / RIGHT PYLON offers it beside the 87-P (`LoadoutEditor.pylon_items`,
  items `"pg:<id>"`). Only `ok` is needed. The model sits where a Type 87 sits on that pylon (the gun's own frame, as a hand
  gun's: palm at the origin, barrel along -Z), then `offset` (the model's units, each within 50), `rot` (degrees, within 360)
  and `scale` (0.1 to 5) move it; its `muzzle` point is where its rounds and flash leave (`MechV3.dress_pylon_gun`, on the
  machine and the seat's copies). It fires in the 87-P's place (PINTLE AUTO and the triggers, the jams, the stow) with its own
  `stats` (`rate`, `dmg`, `spread`, `pen`, `pellets`; with `mag`: its own magazines, `spares` of them, changed with the arm
  stowed for its `reload` plus the stow's 1.44 s; without: the 87-P's drum, or the F-4's 2,000-round magazines), its `sounds`,
  its `projectile` (the shot wire's src 3 / 4: `ProjectilePass.SRC_PYLON`) and its `drag` (`Weapons._pylon_mod_entry`). No
  120 mm, and it stays on its pylon: the PYLON HOLSTER never takes it into a hand (`MechV3.pylon_can_give`). The livery keeps
  `"pylon_guns": [left, right]` (`""` the 87-P; only on a side whose load is the 87-P's), packed as the code's last field
  (`"<left>,<right>"`): an older game ignores it and shows the 87-P. A research tree that locks the gun locks it here too
  (`Research.refit`: back to the 87-P). `--equipment-check` prints the block and its livery round trip; tests: `--pylon-gun=<id>[,<id>]`,
  a debug scene's player `"pylon_guns"`, `--pylonlog`.

## Projectiles, missiles and racks

Code: `scripts/projectile_kind.gd` (ProjectileKind: the JSON read once), `scripts/projectile_pass.gd` (ProjectilePass: the
flight), `scripts/pauldron_rack.gd` (PauldronRack). For 0.7.10 (list item 32). With no mod nothing changes: the game's guns
carry no `"projectile"` and fly the game's own rounds.

### A gun's "projectile"

A hand gun's file may carry a `"projectile"` block saying what it fires:

```json
"projectile": {"kind": "explosive", "speed": 450, "radius": 9, "damage": 3, "falloff": 0.5,
               "tracer": {"color": [1.0, 0.55, 0.2], "width": 1.4, "length": 0.7}}
```

- **`kind`**: `round` (the default: the game's traced round), `explosive` (a burst where it lands), `beam` (hitscan: a
  line drawn a moment, for laser- or flamer-like guns) or `missile` (a slow rocket that homes on what's locked).
- **For all:** `speed` m/s (30 to 1600; a missile's top speed, at most 600; left out: the gun's, a missile's 250), `gravity` (x the round's
  fall, 0 to 3; 0 flies straight), `pierce` (BETA it goes on through, each struck in full, 0 to 20), `tracer` (`color`
  `[r, g, b]` or `[r, g, b, a]` 0 to 1 or `"#rrggbb"`, `width` and `length` x the game's, 0.2 to 5 / 10), `model` (a `res://`
  mesh, or a scene with one, drawn on the projectile, nose along -Z) and `model_scale` (0.05 to 10).
- **`explosive`** and **`missile`**: `radius` m (1 to 60, default 8), `damage` at the middle (0 to 500, default 10), `falloff`
  (the share it loses by the edge, 0 to 1, default 0.5). A direct hit also does the gun's `stats.dmg`. A rack's missiles
  and rockets have no direct hit: only the burst counts.
- **`beam`**: `range` m (50 to 1600, default 800), `width` m (0.1 to 6, default 1). It stops at the ground, a building or
  the first BETA, unless `pierce`. The gun's `dmg` is each beam's.
- **`missile`**: `turn` deg/s (10 to 720, default 120), `accel` m/s2 (10 to 1000, default 200), `fuel` s of motor (0.5 to
  20, default 5; it coasts and falls 3 s more), `arm` m before it can go off (0 to 500, default 30: closer, it breaks up
  without a burst), `lock_range` m (100 to 3000, default 1500), `lock_cone` deg off the reticle the seeker looks (1 to 45,
  default 10), `launch_speed` m/s off the rail (10 to 200, default 40), `smoke` (true: a smoke trail). Held, the trigger
  locks on and fires a round a lock as it's let go ("Missiles: arm, lock-on and salvo" below). A quick tap with nothing
  locked takes what's under the reticle (a BETA, a Fort- or Heavy Laser-class), else the nearest in the cone; nothing there:
  the reticle's point. If its target dies it looks once for another near there.
- **Caps (FPS first):** 200 of these in flight on a machine, 12 of its own missiles, 24 beams drawn, 48 models: past the
  first two a new one isn't fired, past the others it flies undrawn. The game's own rounds don't go through any of this.
- **Not for:** the simulator's bout, THE TSF FIGHT and the paint match (they fire the game's round), the AI wing (it fires
  its own guns), the game's own pylon guns (a mod's gun on a pylon fires its own: `pylon`).
- **Checked at load, never a crash:** out of range to the nearest, a wrong type or an unknown key left out, a line each
  (`EQUIPMENT: guns/<id>: projectile ...`). `--equipment-check` prints each gun's projectile as read.

### Pauldron racks

A slot a mod turns on: no machine has one until a mod says where they go.

1. **The machine** declares `"pauldron_mounts"` in its `data/tsf_stats/<id>.json` (a built-in machine: a patch file,
   `patches/<mod id>/data/tsf_stats/f4.json`) or in a custom TSF's `tsf.json`: up to two, one a shoulder:

   ```json
   {"pauldron_mounts": [{"side": "right", "offset": [0.9, 1.3, 0.4], "rot": [8, 0, 0]},
                        {"side": "left", "offset": [-0.9, 1.3, 0.4]}]}
   ```

   `offset` m from the pauldron's pivot (it swings with the arm), within 10; `rot` degrees, within 360. A mount outside
   those, or with a `side` that isn't `left` or `right`, is left out (not moved in range), a line in the log. The rack's
   missiles leave along its -Z. A custom TSF's mounts come from its `tsf.json` only; without them it takes its base
   machine's (`data/tsf_stats/<its id>.json` isn't read for mounts).
2. **The rack** is an equipment item, `data/equipment/racks/<id>.json`: `name`, `about`, `model` (a `res://` scene or mesh,
   required), `missiles` a rack (1 to 24, default 4), `salvo` (missiles a press, 1 to 24, default 2), `salvo_gap` s (0.05
   to 2, default 0.25), `muzzle` (where they leave, in the model's frame, metres) and `projectile` (a `missile`, or
   `explosive` for unguided rockets; default a missile), `lock` (its seeker: "Missiles: arm, lock-on and salvo" below),
   `issued`, `order`, `requires_tech` (Research trees), `drag` (read, but not counted in the AIR DRAG trial yet). Missiles you can see: name them in the scene
   `Missile1`, `Missile2` ... (up to `missiles`, the order they go). Each then leaves from its own place, not `muzzle`,
   and is hidden as it goes; a refill shows them all again. On other players' machines they stay loaded.
3. **The hangar** shows a PAULDRON RACKS row on a machine with mounts (NONE or a rack). The livery carries the pick (`rack`).
4. **Firing:** the RACK SALVO key (KEYS > WEAPONS, `PAULDRON RACKS: SALVO`, default MOUSE 5, the mouse's forward side button, and `` ` ``, the key left of 1): held, a
   missile rack's seeker locks on; let go, the salvo goes at the locks (below). A tap, or a rack of `explosive` rockets,
   looses a salvo at once as before. The HUD shows `MSL RACK n / m`. The racks refill only standing in a RELOADING FRAME's
   bay, never on their own.

### Multiplayer

- The host decides hits and bursts, as for the game's rounds: a guest's direct hits go as hit requests, its bursts as splash
  requests (`Net.request_hit` / `request_splash`), checked by the host.
- Each machine flies its own shells, beams and missiles; the others get marked shots on the shot wire (`Net.send_shot`'s
  calibre byte, 248 to 252: a shell, a beam, a launch, a missile's place 8 times a second, its end) and draw copies
  (`ProjectilePass.remote`, capped, cosmetic: they hurt nothing). A copy uses the receiver's own copy of the shooter's gun
  or rack (the join key makes them the same).
- `--pjlog` (tests): each launch, hit, burst and refill in the log.

## Extra pylon arms and pylon FCS

Code: `scripts/aux_pylons.gd` (AuxPylons) and `scripts/pylon_fcs.gd` (PylonFcs); data: `data/pylon_fcs.json`. For 0.7.10.
Two hooks for an advanced TSF: a second pair of gun arms, and how good each gun pylon's auto fire control (FCS) is. The
game's own machines have no extra arms, and their FCS is the game's own ("standard"). Without a mod using either hook,
nothing changes.

### Pylon FCS profiles: how good the auto aim is

PINTLE AUTO (key 3) on the shoulder pylons, and an extra arm on AUTO, pick their own targets, lay on them and fire. A
**profile** in `data/pylon_fcs.json` sets how well:

```json
{"profiles": {"mk2_fcs": {"slew_deg_s": 160, "fire_deg": 6, "spread": 0.003, "range": {"grappler": 800}}}}
```

Add one with a patch file, `patches/<mod id>/data/pylon_fcs.json` (as above). Any key a profile leaves out is
`standard`'s. `standard` is exactly PINTLE AUTO as it always was. Retuning it with a patch changes every machine.

| key | the game's | range | what it does |
|---|---|---|---|
| `scan_s` | 0.25 | 0.1 to 2 | seconds between looks for targets |
| `los_tries` | 6 | 1 to 12 | clear-line checks a look, the best targets first (more: finds one past cover sooner) |
| `slew_deg_s` | 120 | 20 to 300 | degrees a second the gun turns to follow its target |
| `fire_deg` | 8 | 0.5 to 30 | it fires once the barrel is this near the target (wider: fires sooner, more rounds thrown wide) |
| `settle_s` | 0 | 0 to 3 | seconds it holds fire after switching to a target far off its lay (less nearer; none for the next one along) |
| `spread` | 0.004 | 0.001 to 0.05 | radians the rounds open wider than the gun's own spread |
| `grace_s` | 0.6 | 0 to 5 | seconds a target can be out of sight or reach before it's given up |
| `keep` | 1.5 | 1 to 5 | a held target is kept unless another scores this many times more |
| `split` | 0.5 | 0 to 1 | the second gun takes another target if it scores at least this share of the best (never off a Laser-class) |
| `flank_deg` | 60 | 0 to 180 | a Destroyer-class is fired on only this far off its nose (0: never) |
| `close_m`, `close_bonus` | 200, 30 | 0 to 1000, 0 to 500 | a Grappler- or Tank-class closing inside `close_m` scores `close_bonus` more |
| `charge_bonus` | 100 | 0 to 500 | a Laser-class irradiating you scores this more |
| `ahead` | 0.5 | 0 to 1 | at speed, a target ahead scores up to this share more, one behind this much less ... |
| `ahead_from_kmh`, `ahead_full_kmh` | 72, 360 | 0 to 1000 | ... starting at the first speed, in full at the second |
| `score` | laser 100, grappler 60, tank 30, destroyer 20 | 0 to 1000 each | what each BETA class is worth; `null` (or left out of `standard`): never fired on |
| `range` | laser 1500, grappler 700, tank 600, destroyer 700 | 0 to 3000 m each | how far out each class is fired on |

How it picks: a target scores its class's `score` x (1 - 0.5 x distance / `range`), plus the bonuses; the best one it can
bear on with a clear line wins. The classes are `tank`, `warrior` (the Soldier-class), `grappler`, `destroyer`, `laser`.
A class with a score but no range isn't fired on.

**Which profile a machine runs:** `"pylon_fcs"` in its `data/tsf_stats/<id>.json` (a built-in machine: a patch file) or a
custom TSF's `tsf.json`, one id for both shoulder pylons or `["left id", "right id"]`. An extra arm's is its mount's `fcs`.
Left out, or an id no file has: `standard` (one log line).

**Checked at load, never a crash:** a number out of range goes to the nearest, an unknown key or a non-number is left out,
a line each (`PYLON FCS: profile "mk2_fcs": ...`). The limits stop any profile becoming an aimbot (the game is hard, never a
power fantasy). The A-10's rotaries keep the game's numbers. The file is in the multiplayer join key.

### Extra pylon arms

A second pair of gun arms, beside the shoulder pair. The shoulder pylons stay as they are.

1. **The machine** declares `"aux_pylons"` in its `data/tsf_stats/<id>.json` (a built-in machine: a patch file,
   `patches/<mod id>/data/tsf_stats/f15.json`) or in a custom TSF's `tsf.json`: up to two, one a side:

   ```json
   {"aux_pylons": [
     {"side": "left", "offset": [-2.0, 1.2, 1.6], "reach": 2.5, "yaw": [-170, 170], "pitch": [-20, 70], "fcs": "mk2_fcs"},
     {"side": "right", "offset": [2.0, 1.2, 1.6], "reach": 2.5, "yaw": [-170, 170], "pitch": [-20, 70]}]}
   ```

   | key | default | what it is |
   |---|---|---|
   | `side` | (required) | `left` or `right`; a second arm on the same side is left out |
   | `part` | `torso` | what it hangs on, `torso` or `hips` (it moves with that part) |
   | `offset` | [0, 0, 0] | the mount's place from the part's origin, metres, each within 10 |
   | `rot` | [0, 0, 0] | the mount's turn, degrees: its +Y is the mast's up when out, its -Z the gun's forward at yaw 0 |
   | `reach` | 2.5 | the mast's length, 0.5 to 8 m; the gun's turret sits at its tip |
   | `stow_deg` | 150 | how far the mast swings back to stow, 0 to 180 |
   | `yaw` | [-150, 150] | how far the turret turns either way of forward, degrees (+ is left), -180 to 180 |
   | `pitch` | [-20, 70] | how far it turns down / up, -90 to 90 |
   | `fcs` | `standard` | its FCS profile (above) |
   | `model` | the plain mast | a `res://` scene or mesh for the mast: it hangs on the hinge, the mast along +Y, the turret at `reach` |

   A bad arm (no side, an offset past 10) is left out; a bad number goes to the nearest; a line each (`TSF STATS: ...`).
   A custom TSF's arms come from its `tsf.json`; without them it takes its base machine's.
2. **The hangar** shows EXTRA LEFT PYLON and EXTRA RIGHT PYLON rows on a machine with arms: AS THE SHOULDER PYLON (the
   default: what that side's shoulder pylon carries; a sword or an empty one: the 87-P), AC TYPE 87-P, 57 MM AUTOCANNON,
   any gun that can ride a pylon (THE PYLON GUNS, its `pylon` block), or EMPTY. The livery carries the pick
   (`"aux_pylons": [left, right]`: `same`, `t87`, `ac57`, `empty` or a gun's id).
3. **Two modes**, switched with the EXTRA PYLONS key (KEYS > WEAPONS, `EXTRA PYLONS: AUTO / FORWARD`, default `-`; also
   on the quick menu). It does nothing on a machine without arms.
   - **AUTO** (the default): out whenever the machine is up, whatever T says. Each arm picks, lays on and fires at its own
     targets all round, inside its `yaw` / `pitch`, on its own FCS profile; two arms split over two targets as PINTLE AUTO
     does. Each round's line is checked for friendlies.
   - **FORWARD:** out with the shoulder pylons (T), laid on the reticle inside their arcs, fired on the pylons' triggers
     (the left arm on the left, the right on the right; a blade or the shield in one hand: both on the gun hand's).

   So a player can have the shoulder pair forward on the triggers and the extra pair on AUTO all round, or PINTLE AUTO on
   the shoulder pair and the extra pair forward, or all four either way. SAFE on the pylons and a pylon lock hold them in
   both modes.
4. **Rounds:** their own, the gun's numbers (the 87-P's 36 mm, the 57 mm AP, a mod gun's `rate`, `dmg`, `spread`, `pen`,
   `pellets`, sound); on AUTO the profile's `spread` on top. They refill where the pylons do (a supply's shells, a RELOADING
   FRAME). The HUD shows `EXTRA AUTO` or `EXTRA FWD` and the rounds each side.
5. **Other players** see your arms, built from your livery. They swing out while your pylons are out or a round comes off
   one, turned the way it went. No protocol change. The AI wing's machines carry them out with their pylons and don't fire
   them.

**Not yet:** a gun's `projectile` (missile, shell, beam) on an extra arm. It fires its plain round, because the shot wire
has no room for a fifth gun. The arms can't be shot off, and they aren't drawn from the seat.

Tests: `--auxlog` (each pick and a line a second: mode, arm out, yaw, pitch, target, rounds, why it held),
`--aux-mode=fwd`, `--aux-live` (an automated run's guns live).

## Missiles: arm, lock-on and salvo

Code: `scripts/missile_lock.gd` (MissileLock). For 0.7.10. One fire control every missile launcher uses: a pauldron rack
(`kind` `missile`), a mod's missile gun in a hand, or on a pylon fired by its trigger. The game has no missiles of its
own: with no mod launcher fitted none of this runs or costs anything.

### How it plays

- **Arm:** hold the launcher's key: a rack's RACK SALVO (MOUSE 5 or `` ` ``), a gun's own trigger (the one that fires it now). A dashed
  circle comes up round the reticle, as wide as the missile's `lock_cone`; it looks out to `lock_range`.
- **Lock:** targets in the circle lock one at a time, each over `time_s`: corners close in on the one being locked, then a
  solid box (`x2` and up when one target has several locks), a short tone each lock and a steady tone at full lock; the
  circle and `LOCK n / m` under it turn amber. Up to `max_locks`. The order: by class (`priority`; by default a PvP rival,
  then Destroyer-, Grappler-, Laser-, Tank-, Soldier-class), the nearest first within a class. With fewer targets than
  locks, up to `per_target` on one. A lock drops when its target dies, or stays out of the circle or the range for longer
  than `drop_s`. What locks: any BETA in range, hunting you or still in its herd (from 0.7.12; before, only the ones hunting,
  so nothing much past 340 m), Heavy Laser-class (they count as `laser` in the order), Fort-class (as `destroyer`; the
  missiles go for a knee) and PvP rivals. BETA in a herd, Heavy Laser- and Fort-class have to be in sight (the ground and
  THE SEAWALL hide them); the ones hunting you lock without a line of sight. A lock doesn't wake a herd. Range alone isn't
  reach: at 250 m/s with the default 5 s of `fuel` a missile flies about 1.9 km, so a 3000 m `lock_range` wants more.
- **Fire:** let go. A rack fires its salvo (`salvo`, or more if it has more locks, as far as its missiles go), one missile a
  lock in the order they locked, the extras going round the locks again, `salvo_gap` apart. A gun fires one round a lock
  at its `stats` `rate`, as far as its magazine goes. Each missile homes on its own lock. Let go with nothing locked (a
  tap): as before.
- Launchers held together share one seeker (the first one pressed sets its numbers); each fires at the locks as it's let
  go. PINTLE AUTO pylon guns keep their own aim. A missile gun in the
  simulator's bout, THE TSF FIGHT and the paint match fires the game's round, as before.
- **The AI wing (from 0.8.0):** an allied AI pilot whose machine carries your rack or has your missile gun in its hands uses it
  (`scripts/wing_missiles.gd`). It keeps to your numbers: the cone, the range, `time_s`, `per_target`, `max_locks`, the salvo.
  A better pilot locks faster, picks what missiles are good for (Laser-, Grappler- and Fort-class), doesn't send one into a
  Destroyer-class's crest and doesn't double up on another pilot's target; a ROOKIE fires at what's nearest. None fires with
  a friendly TSF near the burst or in the line, or under WEAPONS HOLD. A rack of `explosive` rockets is fired out to 420 m.
  It reloads racks in a RELOADING FRAME, as you do. A missile gun on a pylon still fires the game's round for the AI.
  Not in the Hive's tunnels yet. Tests: `tools/debug/wing_msl.sh`, `--wmslog`, `--wing-missiles=off`.

### Every number, and where it goes

Each lives in one place: the new ones in a `"lock"` block at the top of the rack's or gun's file (beside `"projectile"`,
not inside it), the missile's own in its `"projectile"`, the salvo's in the rack file.

| What | Key | Where | Range | Default |
|---|---|---|---|---|
| lock time (each lock) | `time_s` | `lock` | 0.05 to 5 s | 0.4 |
| lock range | `lock_range` | `projectile` | 100 to 3000 m | 1500 |
| lock cone (the circle) | `lock_cone` | `projectile` | 1 to 45 degrees | 10 |
| max locks | `max_locks` | `lock` | 0 to 12 (0: a rack's `salvo`, a gun's rounds loaded) | 0 |
| locks on one target | `per_target` | `lock` | 1 to 12 | 2 |
| lock drop time | `drop_s` | `lock` | 0 to 3 s | 0.5 |
| target order | `priority` | `lock` | a list of `tsf`, `destroyer`, `grappler`, `laser`, `tank`, `warrior` (left out: after, in the default order) | that order |
| tones on / off | `tones` | `lock` | true / false | true |
| homing turn rate | `turn` | `projectile` | 10 to 720 deg/s | 120 |
| top speed | `speed` | `projectile` | 30 to 600 m/s | 250 |
| acceleration | `accel` | `projectile` | 10 to 1000 m/s2 | 200 |
| speed off the rail | `launch_speed` | `projectile` | 10 to 200 m/s | 40 |
| fuel time | `fuel` | `projectile` | 0.5 to 20 s (then 3 s coasting) | 5 |
| arming distance | `arm` | `projectile` | 0 to 500 m | 30 |
| salvo size | `salvo` | the rack file | 1 to 24 (a gun: one round a lock) | 2 |
| salvo spacing | `salvo_gap` | the rack file | 0.05 to 2 s (a gun: 1 / its `stats` `rate`) | 0.25 |

The burst is the projectile's `radius`, `damage` and `falloff` (above). Twelve locks at most: a machine has 12 of its own
missiles in flight at most (the caps above). Out of range, a wrong type or an unknown key: the nearest, or left out, a line
each (`EQUIPMENT: racks/<id>: lock ...`), never a crash. `--equipment-check` prints the seeker as read ("lock 0.40 s each,
...").

**Patch files** can change any of them (they're read through `Mods.read_json`): a patch on the rack's or gun's path, e.g.
`patches/<your mod id>/data/equipment/racks/msl_rack4.json`:

```json
{"lock": {"time_s": 0.25, "per_target": 1}, "projectile": {"turn": 200, "lock_cone": 15}, "salvo_gap": 0.1}
```

Objects merge key by key, so only those change. The kit's `equipment_example/` rack (`mods_example/example_equipment/data/
equipment/racks/msl_rack4.json`) lists every key at its default.

### HUD and sound

- The circle, `LOCK n / m` and the boxes draw on every HUD style and in the cockpit, at the reticle (cyan, or the style's
  ink; amber at full lock). Zoomed in: the boxes only.
- The tones are made in code, quiet, on the SFX volume: a short pip at each lock (1.76 kHz), a steady tone at full lock
  (1.1 kHz). `"tones": false` silences both for that launcher.

### Multiplayer

- The locks are the shooter's own: nothing is sent for them. The missiles go as before (the shot wire; the host decides
  what they hit).
- PvP: rivals lock and the missiles home on them. A rival locked, or with missiles on their way at them, gets `MISSILE LOCK`
  on the HUD, an arc toward the shooter and a warble (880 / 660 Hz). It goes through the host, 10 a second at most from
  each player, and clears when the lock drops and nothing is on its way. An older game ignores it (no protocol change).
- `--mllog` (tests): each arm, lock, drop, release and PvP warning (`ML ...` lines).

## Custom pilots

Your own character in place of a pilot on your base. No Blender, no mod zip and no restart: MODS > CUSTOM PILOTS.

1. ADD A CHARACTER and choose a `.vrm` (VRoid Studio makes these) or a `.glb` rigged as a person.
2. Pick who they replace in the list beside each pilot.
3. Click a character's face to choose a picture for them (PNG, JPG, WEBP or BMP, cut square). Without one, the game takes
   their face off the model.
4. ADD BACKGROUND: type who they are and how they talk, e.g. "This character is a retired swordsman. He talks slowly and
   has a story for everything." The AI chat reads it before every reply, on any service (OpenRouter, Ollama...). It replaces
   the old pilot's personality, voice card, home town and dossier in the chat; their rank, sorties and memories stay. Without AI chat it does nothing. A character
   with a background can't be dated.

The recruits fly the sorties, so swap one of them to fly with your character. They take its name too. Kagari, Tsukikage and
Hayabusa can be swapped as well, but they keep their names and only walk the base. Story missions keep their own cast.

Characters live in `custom_pilots/` next to `NDIV.exe`, a folder each (or just the file):

```
custom_pilots/shiro/
  shiro.vrm            the character (.vrm or .glb)
  pilot.json           optional: {"name": "SHIRO", "height": 1.0, "unlit": false, "background": "..."}
  portrait.png         optional: their picture (the menu writes it here)
  portrait_talk.png    optional: the same with the mouth open, for the radio
```

- `name`: up to 24 characters, shown in capitals. `height`: 0.6 to 1.4 times a pilot's. `unlit`: true leaves an anime model's flat shading alone. `background`: up to 3000
  characters (the menu writes it here). A character that's just a file keeps these in `<name>.json` beside it.
- A mod can bring characters too: `custom_pilots/<folder>/` inside its zip. Give each a folder: a mod's lone model file
  reads no `.json`. What the menu changes on a mod's character is saved in the player's own `custom_pilots/<id>.json`, laid
  over the mod's `pilot.json`.
- `skill`, `melee`, `style`: how the character flies and fights in place of the pilot's class (since 0.7.10; see "One
  pilot's own AI" under Pilot skill and AI behaviour).
- **The rig:** a VRM says which bone is which. A GLB's bones are found by name (Mixamo, Unreal, Unity, Blender, 3ds Max biped,
  VRoid, MMD). It needs hips, a head, and both arms and legs down to the hands and feet. Any rest pose is fine, standing up.
- **Limits:** 200 MB and 200,000 triangles; pictures are cut to 1024 px. A pilot of ours is about 26,000 triangles, so much more
  than 50,000 costs frames on a weak PC.
- **What they don't have:** hair physics, facial expressions, hats or glasses, a second outfit, a voice of their own (they speak
  with the pilot's they replaced).
- **Multiplayer:** only you see them. The others see the pilot as they are. A host's Hall of Heroes does carry the name.
- A file that can't be used says why on the page.

**Your own pilot** (since 0.7.10) has the top row of the list, under your callsign: a picture and a body of your own.

- **The picture:** click your face, as for a character. It's kept as `pilot_pictures/<pilot id>.png` in the game's user
  folder, one per pilot. REMOVE PICTURE goes back to your pilot's own face. With no picture of your own, a body's picture
  stands in.
- **The body:** pick a character in your row's list. The page warns first that clothing and wardrobe items may not fit it.
- **Multiplayer:** your picture goes to the others when you join, cut square to 128 px, a PNG under 24 KB (the game makes it
  so). Each player's game checks it is a real picture before using it and keeps it only while you're there; nothing is saved.
  Your body is never sent: a player who has the same file (matched by its MD5) sees it, everyone else sees your pilot's usual
  look. SETTINGS > GAMEPLAY > OTHER PLAYERS' PICTURES: HIDDEN takes none and shows everyone's usual faces.

**Portrait ids** (`scripts/pilot_portrait.gd`): without a custom pilot, a pilot's face is its look's `"portrait"` value in
the save. That's one of the layered pictures in `assets/portraits/pilot/` by file name (`g31` for `g31.png`), tinted to the
pilot (`<id>_mask.png`), with a talking frame (`<id>_talk.png`). Since 0.7.10 it can also be `kagari`, `tsukikage` or
`hayabusa`: Zero wing's painted portraits, drawn as they are, with no tint and no talking frame (`PilotPortrait.cast_path`).
No generated pilot gets one of those three: only a look set by hand. A custom pilot's own picture wins over any of them.
Since 0.7.12 recruits wear finished pictures, `nd001` to `nd104` (256 x 256, no mask), each with `<id>_talk.png`,
`<id>_casual.png` and `<id>_casual_talk.png` beside it; the story cast's in `assets/portraits/` have the same three. Replace
only `<id>.png` and yours is used for all of them; give the others too and each is used in its place. The older faces (`g00`
to `g35`, `f0` to `f4`, `m0` to `m4`) are still in the game but no longer given to recruits, unless a mod replaces that face's
picture or patches its entry in `data/pilot_pool.json`'s `portraits`: then it's drawn from again, and pilots who have it keep
it. Otherwise a living pilot with one gets the closest new face, once.

## Pilot hairstyles

Code: `scripts/set4_hair.gd`. A mod can add hairstyles to the pilot creator's HAIR list, after the game's own. Each is one GLB
with the hair alone: the game puts it on the pilot in every outfit, in the base, in a mission, on the comms and in the still
portrait. Hair that needs a head of its own can come as whole pilots instead ([below](#a-hairstyle-with-a-head-of-its-own)). The
game's hairstyles stay as they are. The mod needs the model and a patch file ([Patch files](#patch-files)),
`patches/<mod id>/data/hairstyles.json`:

```json
{"styles": {"mymod_hime": {
	"name": "Hime",
	"body": "female",
	"model": "res://assets/pilots/hair/mymod_hime.glb",
	"like": "medium",
	"color": "#1d1a20"
}}}
```

| Key | What it is |
|---|---|
| `name` | the name in the HAIR list |
| `body` | `"female"` or `"male"` |
| `model` | the GLB. Its meshes named `hair...` are the hair, and nothing else in it is used |
| `pilots` | instead of `model`, or beside it: the folder with your whole pilots |
| `like` | the game's hairstyle whose head it goes on: `bob`, `ponytail`, `pigtails`, `medium`, `pixie`, `braid`, `twintails`, `topbun`, `spacebuns`; for a man `crewcut`, `spiky`, `medium`, `sidepart`, `slickback`, `messy` |
| `color` | the hair's own colour in its texture, `#rrggbb`. Left out: the colour of `like` |
| `ears` | only for hair made over another head than the game's: that head's left and right ear, `[[x, y, z], [x, y, z]]` in metres (`ear_l` and `ear_r` of its entry in `assets/wardrobe/eyes/face_points.json`) |

- **Model it over the bald head of the casual pilot**: `assets/pilots/set4/apose_web_rigged.glb`, a man's
  `male_casual_rigged.glb` (both in the modding kit; every hairstyle's head has that shape, less what its hair hides). Export your
  mesh alone. It needs no bones: the game hangs it on the head, where it stays stiff as the game's own hair does.
  `master_bob.glb` and `m_crewcut.glb`, beside them, show how the game's own hair sits on it.
- **Take a `like` with about the same hairline.** Each of the game's heads is open or painted in the hair's colour where its
  hair covers it, and that shows wherever yours doesn't cover it. The paint comes lowest on `bob` and `pixie`; `pigtails`,
  `braid`, `twintails`, `topbun` and `spacebuns` have none, so they suit hair that leaves the forehead free.
- **The other outfits' heads have other sizes**, so the game carries the hair from ear to ear and sizes it by the outfit's entry
  in `heads`, in the same file. Leave a few millimetres between the hair and the head, and look at yours in the hardsuit and
  the uniform too. A mod that replaces the pilots' bodies can patch `heads` for its own:
  `{"heads": {"hsd_": {"scale": 1.0, "move": [0, 0, 0]}}}`, by the start of the model's file name.
- **Colour:** the player can dye it like any other. In its own `color` it shows as you painted it. Hair cards, cut out by their
  texture's alpha, work too.
- **Make it dyeable:** give every hair surface an image texture, not only a base colour: a surface without one comes out darker
  than the picked colour, as the roots under the game's strands. Keep all UVs within 0 to 1: the dye doesn't repeat a texture, so
  hair that relies on tiling turns flat or patchy.
- **Under a hat** a pilot has the game's hat hair, as with every hairstyle, unless yours brings a whole pilot for it (below).
- **The portrait** in the creator, the wing list and the radio's box is a picture of the 3D pilot, as PILOT COMMS films them: the
  painted ones have only the game's hair. Its face is drawn on the hardsuit model's mesh named `Head...`. If a mod replaces those
  models with ones that have no such mesh, or one without an ordinary material (`BaseMaterial3D`), the painted portrait of `like`
  stays, on the comms too.
- **Multiplayer:** the mod still joins an unmodded host. A player without it sees the hairstyle `like`, in the same colour.
- A wrong value is named on the MODS page. An entry needs a usable `name`, `body` and `like`, and a `model` or `pilots` that is
  there; else it's left out. With a model that has no mesh named `hair..` the pilot wears the hairstyle `like`.
- **Tests:** `tools/pilot_hair_test.gd`, on every hairstyle and outfit of the game.

### A hairstyle with a head of its own

Your hair may need another head than the game's: one that is bare where the game's is painted, closed where it's open, or cut away
under your hair. Then bring whole pilots, one for each outfit, each under **the name of the game's file it stands in for**: the
outfit's prefix and the hairstyle in `like`. For `"like": "medium"`, `"pilots": "res://assets/pilots/mymod_hime"`:

| File | Worn |
|---|---|
| `master_medium.glb` (a man's `m_`) | about the base |
| `hsd_medium.glb` (`mhs_`) | the hardsuit, in the base, in missions, on the comms and in the portrait. Without it those have the hair of `model`, else of `like` |
| `msf_medium.glb` (`msm_`) | the slimmer hardsuit under a jacket |
| `fu_medium.glb` (`mu_`) | an officer's uniform |
| `master_cap.glb`, `hsd_cap.glb`, .. | under a hat, if you want other hat hair than the game's |
| `masks/master_medium_iris.png`, .. | if the face's texture is laid out anew: the irises in white, for the eye colour |
| `masks/hsd_medium_suit.png`, .. | if the suit's texture is laid out anew: its trim and lights in white, for the SUIT colour |

- Make them as you would to replace the game's file: the same skeleton, the hair in meshes named `hair...`, a hardsuit's head in a mesh
  named `Head...`, its suit in one named `suit...`.
- **An outfit that isn't there, or can't be used,** takes the hair of `model`, if the entry has one, and else the game's hairstyle `like`.
- **Colour:** in `color`, or very near it, the hair shows as you painted it. In any other colour the meshes named `hair...` are dyed. The game paints no roots on
  your pilot's scalp: if it shows under the hair, give it a mesh of its own, named `hair...`, in one plain colour, and it's dyed too.
- Clothes, hardsuits and jackets go on your pilots as on the game's. Hats and glasses go where the game's head of that file has its crown,
  ears and nose bridge: keep those in place.

## Pilot outfits

Code: `scripts/set4_outfit.gd`. A mod can add clothes that a pilot wears about the base in place of the casual ones. They are
items of the wardrobe with the slot `outfit`, in one piece, or `top`, `bottom`, `legwear` or `shoes`: bought at the COMMISSARY, put
on at the WARDROBE, for every hairstyle at once. The head, the hair, the hat and the glasses stay. The uniforms stay as they are, and
so does the hardsuit, which has a slot of its own: [Hardsuits](#hardsuits). The WARDROBE shows a slot only when a mod has an item for
it. The mod needs a model for each body and a patch file ([Patch files](#patch-files)), `patches/<mod id>/data/wardrobe.json`:

```json
{"items": {"__merge_by_id": [
	{"id": "mymod_coveralls", "name": "Hangar Coveralls", "slot": "outfit", "tier": "C", "price": 120,
	 "desc": "Orange, so the forklift sees you.",
	 "models": {"female": "res://assets/pilots/outfits/mymod_coveralls_f.glb",
	            "male": "res://assets/pilots/outfits/mymod_coveralls_m.glb"},
	 "covers": ["torso", "arms", "hips", "legs", "feet"], "jackets": true}
]}}
```

| Key | What it is |
|---|---|
| `models` | a GLB for each body, `female` and `male`. Give only one, and only those pilots are offered it |
| `covers` | the parts of the casual body that are left out under it: `neck`, `torso`, `arms`, `hands`, `hips`, `legs`, `feet`. Left out: by the slot, below |
| `jackets` | whether a jacket goes over it. Left out: not over an `outfit` or a `top`, as jackets are cut to the casual clothes and a wide one comes through them; over the others, yes |

| Slot | `covers`, if it doesn't say | |
|---|---|---|
| `outfit` | all but `hands` | no top, bottom, legwear or shoes that cover one of the same parts are worn with it |
| `top` | `neck`, `torso`, `arms` | let it hang a few centimetres over the waist, outside the trousers. With short sleeves `"covers": ["neck", "torso"]` is less work: the pilot's own bare arms stay |
| `bottom` | `hips`, `legs` | start a centimetre or two above the waist. A skirt or shorts bring the bare legs too, down into the boots (0.22 m), in a mesh of their own |
| `legwear` | `legs`, `feet` | worn only with a `bottom` that has a `skin` mesh, never under trousers. It takes the place of that skin and of the shoes', and of no other mesh: bring the skin above its edge |
| `shoes` | `feet` | everything up to 0.25 m, where the casual trousers end: low shoes bring the sock or the ankle |

In a `bottom` or `shoes`, keep cloth and leather out of the `skin` mesh: legwear takes the place of all of it that lies on the legs and feet.

- **Model it over the casual pilot**: `assets/pilots/set4/apose_web_rigged.glb`, a man's `male_casual_rigged.glb` (both in the
  modding kit). Delete what isn't yours, keep the armature, skin your meshes to it, and export them with it. All their meshes are
  worn, so leave no head or hair in the file.
- **What `covers` names is gone**, clothes and skin, so your model has to fill it. What it doesn't name stays as it is: an outfit
  that leaves the arms out shows the casual clothes' bare arms, one without `feet` their boots. The parts end where the casual
  clothes do: the boots at 0.25 m, the trousers at the waist, 1.09 m (men 1.05). The others end at their bones (`neck_01`,
  `upperarm`, `hand`), so let your mesh go on a centimetre or two past the joint.
- **An open collar** has to cover the `neck`, as the casual clothes have a high one. Make the neck up to the jaw in front and up to
  1.51 m at the nape, where the head begins.
- **Skin that shows** goes in a mesh whose name begins with `skin`, painted `#fac4a1`: it takes the player's skin tone, as the
  pilots' own bodies do. A mesh with skin and cloth in one picture can be named so too; cloth of about that colour changes with it.
  Keep its UVs within 0 to 1: the skin tone doesn't repeat a texture.
  Every other mesh keeps its materials as you made them, cut-out and two-sided ones too.
- **Bones of your own** (a knee's helper, a skirt's) don't move by themselves: what hangs on one goes with the nearest bone above it
  that the pilots have.
- **Draw calls:** each material is one more for each pilot who wears it. One or two are enough.
- A picture for the shop: `assets/wardrobe/thumbs/<id>.png`.
- **Multiplayer:** the mod still joins an unmodded host. A player without it sees the casual clothes.
- The dog, the frog, the named cast and a player's own character (Custom pilots) don't wear any of it.
- A wrong value is named on the MODS page. An item whose models aren't there is left out. With one the game can't use, the pilot keeps
  the game's own clothes.
- **Tests:** `tools/pilot_outfit_test.gd`, on every casual model of the game; `tools/set4_suit_test.gd` for the SUIT colour.

### Hardsuits

An item with the slot `hardsuit` takes the place of the game's hardsuit wherever a pilot wears it: in the base, in a mission and on
the comms. It works as the clothes above do, and replaces the whole suit, so it has no `covers`:

```json
{"id": "mymod_type99", "name": "Type 99", "slot": "hardsuit", "tier": "B", "price": 300, "desc": "Made to measure.",
 "models": {"female": "res://assets/pilots/suits/mymod_type99_f.glb", "male": "res://assets/pilots/suits/mymod_type99_m.glb"},
 "under_jacket": {"female": "res://assets/pilots/suits/mymod_type99_slim_f.glb"},
 "suit_mask": {"female": "res://assets/pilots/suits/mymod_type99_f_trim.png", "male": "res://assets/pilots/suits/mymod_type99_m_trim.png"}}
```

| Key | What it is |
|---|---|
| `models` | as above: a GLB for each body |
| `under_jacket` | a slimmer model for each body, worn under a jacket cut for `msf_` or `msm_`, where the game's own suit comes without its armour too. A body without `models` can't have one. One the game can't use counts as left out |
| `suit_mask` | a picture for each body, for the player's SUIT colour: below. A body without `models` can't have one. Left out: the suit keeps its own colours |
| `jackets` | whether a jacket goes over it. Left out: only on a body with an `under_jacket`, as armour comes through a jacket (in the example: over hers, not over his). `true`: on both, and a body without an `under_jacket` wears its `models` there. `false`: on neither |

- **Model it over the pilot in the hardsuit**: `assets/pilots/set4/hardsuit_hd_rigged.glb`, a man's `male_hardsuit_rigged.glb` (both in
  the modding kit). Each is one mesh, the pilot's head with the game's suit: delete what isn't yours, keep the armature, and bring the
  whole body: the gloves, the boots and all between.
- **Close the collar round the neck, in front too, up to 1.51 m, a man's up to 1.53 m at the nape.** There the heads end that the game
  wears on a hardsuit: the neck stops, its edge is ragged, and a dark ring of the game's own collar is still on it (a man's has an
  orange stripe). Nothing else of the game's suit stays.
- **The SUIT colour** that the player picks goes where the picture in `suit_mask` is white. Paint the trim and the lights white and the rest
  black, in exactly the size of the suit's texture. They keep their shading and glow (a `skin` mesh has no glow). The same picture is used under a jacket, so lay
  both models out over one texture. A surface keeps its own colours if its texture has another size, or, outside a `skin` mesh, if its material is
  see-through (cutouts are fine) or unlit, or has vertex colours, an occlusion texture or a moved or scaled texture.
- Materials, a `skin` mesh, bones, draw calls, the picture and multiplayer are as above. A player without the mod sees the game's suit.
- The pilot's own arms and body in the cockpit are another model and stay the game's, as do the suits of the mourners at a funeral.

## Pilot skill and AI behaviour

Code: `scripts/pilot_ranks.gd` (`PilotRanks.skill`, `melee`), `scripts/wingman_core.gd` (`Wingman.set_skill`),
`scripts/melee_ai.gd` (the blade). Data: `data/pilot_ranks.json`.

Every AI pilot on your side flies by its PILOT CLASS (ROOKIE, PILOT, VETERAN, ACE, and the hidden one): the wing's recruits,
the other flights, the orbital divers, Kurenai (an ACE). Each class in `"classes"` has two blocks:

- `"skill"`: guns, movement and evasion. A key left out takes its default from the table below (`Wingman.VETERAN`; until
  0.7.10 the VETERAN class flew exactly these).
- `"melee"`: the Type-79 (MeleeAI). Write every key: one left out counts as 0 (`tempo` as `[1.0, 2.1]`).

A mod replaces the whole file (see How overriding works) or patches only the keys it changes (Patch files). It's under
`data/`, so in multiplayer everyone needs the same.
`"ace_styles"` lays a blade style over an ACE's `melee` block, any of the same keys, picked once per pilot by its `"w"`
(weight) and shown by its `"name"`; `"ace_styles": {"cast": {...}}` fixes a story pilot's (`"kurenai": "duelist"`). The
top-level `"cast"` is something else: story characters' fixed classes (`"kurenai": "ACE"`). The hidden class
(`"hidden": true`) is the player's: an AI given it flies its `skill` block but fights with the blade as an ACE.
`"player_only"` does nothing.

The file's other keys (each class's `id`, `name`, badge `short` and `colour`, promotion `needs`, `recruits`, `zero_start`,
`officers`, `story_grades` ...) are in [MOD_REFERENCE.md](MOD_REFERENCE.md#pilot-ranks). The five class ids must stay: the
code names them.

**`skill` keys:**

| Key | Default | What it does | Better |
|---|---|---|---|
| `react` | 1 | Multiplies its reaction times: before firing on a new target, reading a Destroyer-class charge (and its chance of reading the wrong way out), noticing a Fort-class's or Laser-class's aim, a Grappler-class slam, raising the shield, its trigger finger on semi-auto. | lower |
| `aim_turn` | 1 | Multiplies how fast its aim swings onto a target (110 degrees a second at 1). | higher |
| `wobble` | 1 | Multiplies the aim's tremor (1.1 degrees at 1), and its scatter on a Heavy Laser-class's eye or a Fort-class's knee. | lower |
| `spread` | 0 | Extra spread on every shot, in radians, on top of the gun's own. | lower |
| `lead_err` | 0 | A per-target aim error, in radians: leading a target badly. | lower |
| `fire_cone` | 4 | Degrees its aim may be off the target before it fires. | lower (fewer rounds wasted) |
| `poor_pick` | 0 | Chance (0-1) a new target is just whatever is nearby, not the best one. | lower |
| `steer` | 1 | Multiplies the pull back to its place in formation. | higher |
| `damp` | 1 | Multiplies formation damping: under 1 it overshoots its place. | higher |
| `drift` | 1 | Multiplies its wander round its place, and how far off its fight spot it strays before walking back. Over 1 it also shuffles its feet when standing. | lower |
| `fight_accel` | 1 | Multiplies its acceleration moving about the fight. | higher |
| `order_lag` | 0 | Seconds before it follows the lead's change of movement mode. | lower |
| `hesitate` | 0 | Chance a second, while fighting, of a muddled 0.6-1.6 s stall, sometimes off the wrong way. | lower |
| `freeze` | 0 | The same, with a Grappler-class near its target. | lower |
| `fidget` | 1 | Multiplies the weave round its flank spot (only outside the HOLD / ENGAGE fight: a story's scripted pilots). Style, not skill: 0.3 holds its spot calmly. | - |
| `dash` | 1 | Chance (0-1) it dashes out of a Destroyer-class charge it has read. | higher |
| `qd_chain` | 1 | Quick dashes chained in one evasion. | higher |
| `qd_combat` | 0 | Combat quick-dashes sideways out from BETA within 110 m: 0 never, 1 about once a second. Each costs propellant. | higher |
| `jink` | 1 | Multiplies its chance of reading a Grappler-class slam and jinking clear. | higher |
| `chaff_at` | 0.6 | Seconds a Laser-class charges on it before it fires chaff. | lower |
| `flank` | 0 | 0-1: aggressive flanking, its spot wider and further forward to rake the target from the side (only outside the HOLD / ENGAGE fight, like `fidget`). | higher (bolder) |
| `shake` | 1 | Multiplies the time between the dodges that shake off clinging Tank-class. | lower |
| `guard` | 0 | Shots a second it spends shooting Tank-class off a flight mate they cling to. | higher |
| `hd` | 0.7 | 0-1: how well it uses the HARD DASH: at once at the right moments, fuel kept back; low, it goes late, wastes propellant and now and then dashes into trouble. | higher |
| `reverse` | 0.6 | Chance (0-1) a look that, on a strike pass with BETA behind it, it swings round and flies on backwards, firing. | higher |
| `blind` | 0 | Chance it swings round without checking what's ahead. | lower |

**`melee` keys** (VETERAN: its value in the game's file, as a reference):

| Key | VETERAN | What it does | Better |
|---|---|---|---|
| `read` | 0.26 | Seconds to act on a blow it has read; also how soon it sees an opening, takes up the blade and thinks of the knife. | lower |
| `read_p` | 0.72 | Chance it reads a blow coming at all (with `tactics`: that it sees an opening). | higher |
| `parry` | 0.45 | Chance it parries a blow it read (else it guards, or dodges a slam). | higher |
| `timing` | 0.09 | Seconds of error in the timing of its parries, dodges and cuts. | lower |
| `whiff` | 0.1 | Chance a second it misjudges the distance and swings from out of reach. | lower |
| `space` | 2.2 | Metres of error in the distance it keeps from its foe and in its landings. | lower |
| `tell` | 0.52 | Seconds of wind-up before a cut: what a foe reads. | lower |
| `vary` | 0.7 | Chance a cut comes from another angle than straight down; how much it circles. | higher |
| `tempo` | [1.0, 2.1] | Seconds between its attacks, [shortest, longest]. | lower (more pressure) |
| `recover` | 1.05 | Multiplies its recovery after a cut, a parry stun or a hit (held to 0.8-1.8 after a cut, 0.8-1.6 after a parry stun or a hit). | lower |
| `panic` | 0.015 | Chance a second under pressure (a foe close, clingers, the hull under 60%, a blow coming) that it panics: wild swings, or it bolts. | lower |
| `counter` | 0.55 | Chance it cuts straight back after a parry. | higher |
| `tactics` | 0.82 | 0-1, fight sense: its foe and mode, spinning into a ring of small ones, the drive-by's speed, dodging a slam; 0.75 or more waits out of a Fort-class's reach for its moment at the knees. | higher |
| `pass_err` | 3.2 | Metres of error in a drive-by's line and height. | lower |
| `lunge` | 0.55 | Chance it boosts in over the last metres. | higher (more aggressive) |
| `feint` | 0 | Chance a wind-up is a feint. | higher |
| `draw` | 1.0 | Multiplies the time to draw the blade. | lower |

How readily a pilot takes up the blade on its own (a sword fitted, something big within 70 m, no order) isn't in the file:
it's its class's or its ace style's chance an encounter (`MeleeAI.WANT`: ROOKIE never, VETERAN 0.3, BERSERKER 0.95). A
mod's new ace style gets 0.2; a pilot's own `style.blade` sets it.

### One pilot's own AI

Since 0.7.10 one pilot can fight its own way: its own `"skill"` and `"melee"` keys over its class's, key by key, and a
`"style"` (`PilotRanks.own`, `Wingman.set_own`):

```json
{"name": "SHIRO", "height": 1.0,
 "skill": {"react": 0.5, "aim_turn": 1.6},
 "melee": {"parry": 0.8, "tempo": [0.6, 1.2]},
 "style": {"range": "close", "blade": 0.9}}
```

- **Where:** a custom pilot's `pilot.json` (it fights that way for the recruit it replaces), or a roster member's record in
  the save. The custom pilot's keys win over the member's.
- `skill`, `melee`: any key from the tables above. Unknown keys and words where a number goes are dropped, with a
  `PILOTRANKS ... dropped` line in the log. Chances are held to 0-1, the rest to 0-20. They stay the pilot's through a
  promotion: only the keys named are its own, the rest come from its class.
- `style.range`: `"close"`, `"mid"` or `"long"`, how far from the BETA it fights in the jump-mode fight
  (`Wingman.RANGE_STANDOFF`): close pushes in to about 140 m, mid stands at the usual 330 m, long stays at about 420 m and
  backs off up to 120 m from what comes nearer. Dodges, dashes and the blade work on top as always. Under a kill
  doctrine's grind the flight still holds formation.
- `style.blade`: 0-1, the chance it takes up the blade when something big comes close, in place of its class's. A gun in
  its other hand still keeps it gunning, and the BLADES order still sends everyone in.
- The AI runs on the host, so in multiplayer the host's custom pilots and save decide. `PILOTRANKS slot n flies as <class>
  own {...}` in the log shows what was used.

### A squad's style

A mission or a game operation can set the range for a whole flight: `"squad_style": "close"` or `"ranged"` (`"mid"` is the
usual; `"long"` is the same as `"ranged"`; any other word counts as mid). In a mission's JSON it's a top-level key; in a
game operation it goes in `"changes"`, one word (the Mission Kit's `OPERATIONS.md`; the MISSION BUILDER's RULES page has no row for it: set
it in the file). In a mission's JSON a word sets the player's flight; `{"wing": "close", "other": "ranged"}` sets flights
by name (`wing`, `other`, `relief`, `orbital`, and `op` for a game operation's own placed flights; lower case only). A
pilot's own `range` wins over it. The OLD MISSION BUILDER's plans refuse it.

Tests: `--wing-style=2:close,3:long:0.9` (slot, range, blade) and `--wingstyle-log` (WINGSTYLE lines: range, the nearest
BETA, the ENGAGE spot).

## Research trees

Code: `scripts/research.gd` (Research: the reader, earning, the account, what's locked), `scripts/research_page.gd` (TSF-NET's
RESEARCH page). For 0.7.10 (list item 12). The game ships the system and an empty tree of its own (`data/research/base.json`):
without a mod every TSF and gun is open, nothing pays points and TSF-NET has no RESEARCH icon.

A mod adds `data/research/<file>.json`. Every file there is read in file-name order. A file names its tree with `"tree"`
(else its file name); another file naming the same tree adds to it, so a mod extends another mod's tree (or the game's,
`"tree": "base"`) with a file of its own, and two mods with different file names never clash. A currency, earning row or
node id given again replaces the earlier one (the log says so).

```json
{
	"tree": "ex_rnd",
	"name": "EXAMPLE R&D",
	"desc": "Field research for the forward base. Earn points on sorties, spend them here.",
	"currencies": [
		{"id": "ex_cd", "name": "COMBAT DATA", "short": "CD", "start": 0, "cap": 500},
		{"id": "ex_sp", "name": "SPECIMENS", "short": "SP", "start": 0, "cap": 100, "icon": "res://assets/mods/ex/sp.png"}
	],
	"earn": {
		"ex_cd": {"sortie": 4, "outcome": {"victory": 6, "pyrrhic": 3}, "grade": {"S": 10, "A": 6, "B": 4, "C": 2}, "kill": 0.05, "max": 40},
		"ex_sp": {"kills": {"destroyer": 0.5, "laser": 1, "fort": 5, "heavy_laser": 5}, "missions": {"hive_landing_horde": 2}, "max": 10}
	},
	"nodes": [
		{"id": "ex_field", "name": "FIELD ANALYSIS", "desc": "Study the gun-camera footage. Opens the refit programme.",
			"cost": {"ex_cd": 10}},
		{"id": "ex_carbine", "name": "CARBINE REFIT", "desc": "A shorter Type 87 for close work.",
			"cost": {"ex_cd": 20, "ex_sp": 4}, "requires": ["ex_field"], "unlocks": []}
	]
}
```

and the item it opens, `data/equipment/guns/ex_t87_compact.json` (an equipment file as in "Adding equipment", plus one key):

```json
{"name": "TYPE 87 COMPACT", "about": "Short-barrelled Type 87", "requires_tech": "ex_carbine",
 "model": "res://assets/tsf/v3/v3_type87.glb", "points": {"muzzle": [0, 1.11, -5.39], "port": [0.39, 1.31, 1.02],
 "mag": [0, 3.66, -0.73], "grip": [0, 0.82, -0.2]}, "stats": {"rate": 22.0, "dmg": 1.3, "mag": 1200}}
```

- **The tree's** `"order"`: its tab's place on the page, lower first (100 left out, -1000 to 1000), then by id.
- **Limits:** names (tree, currency, node) 32 characters, shown in capitals; `desc` 240; ids 1 to 40 of `a-z 0-9 - _`;
  every number 0 to 1,000,000.
- **Currencies** `{id, name, short, icon, start, cap}`: `short` (4 letters) is what costs and the debrief show; `start` is the
  balance before it's first paid into (at most `cap`); `cap` the most it holds (99999 left out, at least 1); `icon` optional, a `res://` picture (a plain
  PNG in the mod works), beside the balance. Ids are global: any tree's nodes may cost any declared currency.
- **Earning** (`"earn"`, a row per currency id), paid on each player's own debrief (`main_debrief.gd _award_rewards` ->
  `Research.debrief`, after the commissary payout, the same gate: no simulations, game operations, test flights or the
  prologue's stand-in). A row adds `sortie` + `outcome`[victory / pyrrhic / withdrawn / total_loss] + `grade`[S..D] x
  `outcome_k`[outcome] (1 left out) + `kill` x every BETA kill + `kills`[class] x that class's kills + `missions`[mission id],
  rounded down, at most `max` a sortie (0 or left out: no limit); `only` [mission ids] pays on those alone. Classes: tank, warrior, grappler,
  destroyer, laser (Game.stats `tanks` / `warriors` / `grapplers` / `destroyers` / `lasers`, `swarm_damage.gd _die`), fort,
  heavy_laser (`Awards.sortie`), blade (blade kills, any class). The grade is the sortie's final grade, else its DIFFICULTY
  tier, as the payout's. The debrief shows a line a tree that paid: `EXAMPLE R&D:  +26 CD  +10 SP`. Commissary credits stay apart.
- **Nodes** `{id, name, desc, cost {currency: n}, requires [node ids], unlocks [ids]}`: researching spends the cost and grants
  the account unlocks (`Pilots.grant_unlock`) `tech:<node id>` and `tech:<id>` for each of `unlocks`. A node costing a currency
  no tree declares, or needing a node no tree has, is shown but can never be researched (logged).
- **Locking content** (`"requires_tech"`: a node id or one of a node's `unlocks`): a gun's, shield's or rack's equipment file; a custom
  TSF's `tsf.json` (in `tsf/<its id>/`, as the builder saves it; the TSF BUILDER keeps it when it saves); a built-in machine through `data/tsf_models.json` `"requires_tech": {"t94": "<id>"}` (best as a patch,
  `patches/<mod id>/data/tsf_models.json`, so the file's other keys stay the game's: Patch files). Locked = left out of the hangar's hand picks and machines (`LoadoutEditor`) and
  SETTINGS > TSF MODEL (`SettingsRows.tsf_picks`); the player's own livery and machine fall back to the defaults
  (`Pilots.livery` -> `Research.refit`, `MechModel._style_for`). The AC Type 87, the Type-92 and the Gekishin can't be
  locked (`Research.NEVER_LOCKED`). A `requires_tech` naming a tech no tree gives keeps the item locked. Base content never
  carries it.
- **The account's**, like the wardrobe: balances in `account.json` `"research": {"bal": {currency: n}}`, research in
  `"unlocks"`. Kept across pilots. Turning the mod off hides the tree; on again, the points and research are back.
- **Multiplayer:** each player earns and spends their own on their own debrief; there's no host tree. Only the player's own
  offers and livery are checked, never another machine's: a guest's locked item isn't offered to them, a guest who has it
  flies it and everyone sees it. Since 0.7.10 `data/research/` is left out of `Mods.mp_key()` (`Mods.LOCAL_ONLY`), so a
  research-only mod joins an unmodded host. A gun, shield or machine the tree locks is keyed by its own file
  (`data/equipment/`, `data/tsf_models.json`), so a mod that adds one still needs to be on every machine.
- **The page:** TSF-NET's icon bar gets RESEARCH when a tree exists (`TsfNet.open_research`). A tab a tree, the balances, the
  nodes in the order they open (indented under what they need), each researched / open / locked with its cost, what it
  waits on or what's short, and a RESEARCH button.
- **Checked at load, never a crash:** a bad value is left out, a bad file skipped, each with a `RESEARCH: ...` line in the log.
- **Example:** `mods_example/example_research` (the kit ships it as `research_example/`; the kit README's 4g).
<!-- project only -->- **Check:** `res://tools/research_check.tscn -- --mods-dir=<repo>/mods_example --mods=example_research` (headless, test saves):
  loads the example, pays two fake sorties, researches both nodes, confirms the gun (and a machine locked through
  `tsf_models.json`) open, clicks the page's button, and the debrief's line. `RESEARCHTEST PASS`.<!-- /project only -->

## Custom TSFs (MODS > TSF BUILDER)

Code: `scripts/tsf_custom.gd` (the registry and the run-time model reader), `scripts/tsf_builder.gd` (the page),
`MechV3._custom_roots` (its parts in place of the base machine's). For 0.7.6.

A custom TSF is data: `tsf/<id>/tsf.json` and `tsf/<id>/<id>.glb` in a mod. Every enabled mod's machines are registered
at launch and follow the built-in ones in the hangar's MACHINE pick and SETTINGS > TSF MODEL.

```json
{"format": 1, "id": "my_tsf", "name": "MY TSF", "base": "f4", "model": "my_tsf.glb", "scale": 1.0,
 "rig": {"hip_height": 10.4, "torso": [0, 1.16, -0.58], "arm": [3.7, 3.7, 0.92], "thigh_l": 4.06, "...": 0}}
```

- `base`: `f4`, `f15` or `t94`. It lends the animations, cockpit, stats, hands, weapons and pylons. In the code a custom
  machine's `MechModel.style` is its base and `MechModel.custom` its id, so every id-keyed table answers as for the base.
- `rig`: the joint table in `MechModel.RIGS`' own keys (`TsfCustom.RIG_KEYS`), laid over the base's. The builder fills
  it from the model's `JOINT_<part>` nodes or bones and its sliders. A Vector3 is `[x, y, z]`. Its values aren't
  range-checked.
- `id`: lower case letters, digits and `_`, up to 32, not a built-in machine's (else the machine is skipped). `base`
  not one of the three: skipped; `f15` when the build has no F-15: the F-4. `name`: up to 48, shown in capitals.
  `scale`: 0.2 to 5 (the builder's slider 0.5 to 2). `cockpit_offset`: each axis within 10. `model`: a file name beside
  `tsf.json`.
- **The TSF BUILDER's save** writes `format`, `id`, `name`, `base`, `model`, `scale`, `rig`, `materials`, `cockpit`,
  `cockpit_offset`, `flight`, `armour`, `move`, `nozzle` and `cockpit_voice`, and keeps every other key the file had as it was (`requires_tech`, `pauldron_mounts`, `aux_pylons`, `pylon_fcs`, `livery_colours`).
- The `.glb` is read at run time (`GLTFDocument`, no Godot import): each part's meshes are whatever hangs on its joint,
  or the triangles of a skinned mesh by their heaviest bone. Material names pick the livery colour.
- `"materials": "own"` (the builder's MATERIALS: MODEL'S OWN, 0.7.9): the model keeps its own materials and textures
  (`TsfCustom.own_of`). Each part's own mesh hangs on a node of its own (`MechV3._own_part`); beside it the painted copy,
  its vertices in their material's colour, is merged as any part (far silhouette, mid range, wreck pieces, cockpit arms)
  but put on no layer, so it's never drawn. Textures over 2048 px are scaled down. No wear or scorch shows on own
  materials.
- **Paint and decals (0.7.12):** the hangar's PAINT, ADVANCED and DECALS tabs work on a custom TSF as on a built-in one, the
  player's own pictures included. Nothing is needed in the model: a decal is cut from the armour's triangles and a pattern is
  projected, so UVs don't matter. The livery keeps a custom TSF's decals and paint under its `id` (kept while its mod is off);
  change the `id` and players lose them. Decals follow the model's shape, one part each, up to 3 m across, none on the head. With
  nothing placed a custom TSF wears no decals (it has no fixed spots for STANDARD MARKINGS).
  A model in its own materials looks as you made it until the player paints it: what's painted takes the livery's colour over
  the texture (`TsfPaint.own_split`), and ADVANCED > PAINT IT ALL IN MY LIVERY does the whole machine.
- `"livery_colours"` (0.7.12, optional): which livery colour a material takes, by its name (or an object's), for a model whose
  materials aren't named for them: `{"Armour": "lt", "Frame": "dk", "Trim": "red", "Eyes": "glow", "Decoration": "none"}`. The values
  are the material names above (`lt` armour, `dk` frame / trim, `red` accent ...). `"none"`: with `"materials": "own"`, that
  material can't be painted over (decals still go on it). Anything not named takes the armour colour. A bad value is left out,
  with a line in the log.
- `"cockpit": "hide"` (the builder's HIDE BASE COCKPIT, 0.7.10): the base machine's cockpit block (floor, walls, roof), the
  dark bay and the hatch's inner face aren't drawn from outside, and the F-15's modelled cabin isn't put on. Boarding still
  puts the pilot in; the boarding lift or ladder is unchanged. The cockpit view is a separate interior and unaffected.
  `"cockpit_offset": [x, y, z]` (BASE COCKPIT BLOCK sliders): metres in the torso frame, moves the block, its bay and lift
  instead (x out, y up, z back); combine it with a model whose chest is shaped differently. Both are optional.
- `"nozzle"` (0.7.10, optional, the builder's NOZZLE PLUME sliders): where each jump unit's exhaust plume sits and which way
  it points, over what the model's `JOINT_nozzlel` / `r` says. `{"r": {...}, "l": {...}}`; every key optional, any other
  ignored, a number outside its limit clamped:

  | key | meaning | unit | limits | default |
  |---|---|---|---|---|
  | `x` | out from the machine's middle (mirrored per side) | m | -3 to 3 | 0 |
  | `y` | up | m | -3 to 3 | 0 |
  | `z` | back | m | -3 to 3 | 0 |
  | `pitch` | tip of the plume up (+) or down (-) | degrees | -60 to 60 | 0 |
  | `yaw` | tip of the plume outward (+) or inward (-) | degrees | -60 to 60 | 0 |
  | `size` | the plume's width and length, a multiple | x | 0.4 to 2.5 | 1 |
  | `roll` | the plume spun about its own length, its outer edge up (+) or down (-) (0.7.11) | degrees | -90 to 90 | 0 |
  | `width` | the plume across the unit, a multiple of the base's (0.7.11) | x | 0.2 to 4 | 1 |
  | `thickness` | the plume through the unit, a multiple of the base's (0.7.11) | x | 0.2 to 4 | 1 |

  The Type-89 and Type-94 bases have a flat plume (1.17 wide, 0.45 thick), the Type-77 a round one. `roll` lines a flat one up
  with your nozzle's slot; on the flat bases `"thickness": 2.6` makes it round.

  One side given (`"r"` only, as the builder saves): the other unit uses the same numbers, mirrored ("out" is out on each
  side). Both given: each its own. The offsets are in the jump unit's own frame, so the plume follows the unit as it
  swings. Built-in machines and files without the key are unchanged. A `JOINT_nozzlel` / `r` **empty** hung straight on the
  scene root (not under a unit or the hips) and rotated points the plume the way its +z axis points (unrotated: straight
  back); the builder saves that as `"rig": {"nozzle_dir": [x, y, z]}` (the right unit's, the left mirrored). The
  `"nozzle"` block turns it further.
- `"cockpit_voice"` (0.7.10, optional): the language the machine's system voice speaks (reload, flight modes, BETA
  classes...): `"japanese"`, `"american"`, `"russian"`, `"german"` or `"chinese"`. It's used while the player's
  SETTINGS > AUDIO > COCKPIT VOICE is on JAPANESE (the default); a player who picks another language there hears that one.
  Left out (or a word not in that list, named in the log), the voice is Japanese. The TSF BUILDER keeps it as the file has
  it. The clips are the game's own (`audio/sfx/sys_<ja|en|ru|de|zh>_*.wav`, `SysVoice`).
- Facing (0.7.9, a player's AI-built models): a mirrored object (negative scale) has its triangles put back after its
  place is baked in; a closed piece wound inwards is turned the right way out and named on the page; normals pointing
  against their faces are reversed. Open pieces are left as they are (intakes and recesses face inwards on purpose).
  The check script lists inside-out and mixed pieces.
- A model that can't be read shows its base machine. A missing or misnamed joint keeps the base's measure and is named
  on the builder's page. A mod switched off or removed: the saved pick falls back to the default machine.
- Co-op: the style goes out as `<id>~<base>` after the livery (`MechModel.wire_style`, `Net.style_of`). A peer with
  the same mod shows the machine, one without shows the base. No file is sent.
  Its decals and paint go with the livery: a peer without the mod shows the base in the livery's colours and standard markings.
- First version leaves out: a hatch cut to the model and own hands. Its stats: "TSF stats" below.

The modders' steps (Blender, the joint names, the export, the check script `tools/modkit/tsf_check_bones.py`) are in
the kit's README, section 4e. Tests: `tools/tsf_test_glb.gd` writes the F-4 as a modder's `.glb` (`--mirror`,
`--inside-out`, `--textured` for the cases above); `--tsfb-test=<glb>|<name>|<base>|<mod name>` drives the builder
(`tools/tsf_livery_test.sh`: paint and decals on them; `--tsfb-own`: MODEL'S OWN; `--mods-dir=<path>` keeps its test mods out of yours); `--tsf=<id> --mods=<mod id>` flies it.

## TSF stats

Code: `scripts/tsf_stats.gd` (TsfStats). For 0.7.10. One file a machine, `data/tsf_stats/<id>.json`, the id a built-in
machine's (`f4`, `f15`, `t94`, `a10k` ...) or a custom TSF's. Three blocks, each optional: `flight` (the AIR DRAG trial's
drag), `armour` (each part's HP) and `move` (multipliers on its movement). The game's own files carry only `flight`: every
machine takes damage and flies as the standard until a mod says otherwise.

```json
{"flight": {"drag_fwd": 1.15, "drag_side": 3.45}, "armour": {"torso": 200}, "move": {"run_speed": 1.1, "noe_speed": 0.95}}
```

A patch file changes one figure and keeps the rest of the game's file (`patches/<mod id>/data/tsf_stats/f4.json`):

```json
{"armour": {"torso": 300}, "move": {"noe_speed": 1.2}}
```

### flight

Only with the AIR DRAG trial on (SETTINGS > GAMEPLAY > AIR DRAG (TRIAL), `Game.aero_trial`, off by default;
`--aero=on|off` for a run). With the trial off it does nothing.

- `drag_fwd`: times the NOE drag flying nose first (and up and down). 1.0 is the drag before the trial. It sets the top
  speed: 600 km/h cruise and 1000 km/h boost at 1.0, the top going as 1 / sqrt(drag) (1.15: ~560 cruise). It also sets how
  soon a dash's overspeed bleeds off. 0.5 to 2.0.
- `drag_side`: times the NOE drag on a sideways slide nothing is pushing (no A / D, kick, blast, dash or Q+E spin): how soon
  a skid or a turn-round's slide dies. 0.5 to 8.0. While something pushes it sideways it drags at `drag_fwd`, so the strafe
  and the dodges keep their reach.
- The game's: F-4 1.15 / 3.45, F-15 1.0 / 3.0, Shiranui 0.9 / 2.7, A-10 1.3 / 3.9. A machine with no file: 1.0 / 3.0.
- **The loadout** goes on top: each hand's gun's (in the hand or on the hip; a two-handed gun once) and the shield's `drag`
  (their equipment files) and each pylon's load
  (`TsfStats.PYLON_DRAG`: an 87-P 0.02, a Type-79 0.01), added up and laid over both. An F-15 with a Type-92 and two 87-Ps:
  x1.08, ~575 km/h cruise. The log's `AIR DRAG` line at each launch gives the figures.
- **Check:** `-- --debug-scene=empty_field --auto=aero --aero=on --tsf=f4` flies five short runs (cruise, a forward dash, a
  strafe let go, a sideways kick, a 180-degree reversal) and logs an `AERO` line for each.

### armour

Each part's full HP. A part left out keeps the standard's. From a quarter to four times the standard part's.

| Key | Part | Standard | Range |
|---|---|---|---|
| `head` | head sensor | 100 | 25 to 400 |
| `torso` | torso (the cockpit: lost, the machine is lost) | 150 | 37.5 to 600 |
| `back` | back plate (soaks hits from behind first) | 110 | 27.5 to 440 |
| `l_arm`, `r_arm` | arms | 100 | 25 to 400 |
| `l_leg`, `r_leg` | legs | 100 | 25 to 400 |
| `l_jump`, `r_jump` | jump units | 100 | 25 to 400 |
| `l_pintle`, `r_pintle` | shoulder pylon mounts | 60 | 15 to 240 |

A hit takes the same HP off whatever the part's maximum, so `"torso": 300` takes twice the hits. Everything that reads how
much of a part is left goes by the machine's own figure: the HUD's damage display and ARMOUR, repairs and the simulator's
reset, the leg tanks' leak, the jammed pylons, the wear and story floors, the chest armour's last stand.

### move

Multipliers, 1.0 = the standard, 0.5 to 2.0. A key left out is 1.0.

| Key | What it multiplies |
|---|---|
| `walk_speed` | the walk on the legs |
| `run_speed` | the run on the legs |
| `ground_accel` | the legs getting up to speed |
| `turn` | the hull's turn on the legs and in jump mode |
| `jump` | Space's jump off the legs |
| `hop` | Q / E's sidestep hop off the legs |
| `skim_speed` | Shift's skim along the ground: top speed |
| `skim_accel` | the skim's pick-up |
| `hover_speed` | jump mode on the units, W / A / S / D: top speed |
| `hover_top` | jump mode with Shift: top speed |
| `hover_accel` | jump mode's pick-up |
| `hover_boost` | Shift's push in jump mode |
| `hover_brake` | the retro-brake letting go in jump mode |
| `climb` | Space's top climb on the units |
| `jink` | Q / E's jet jink in the air |
| `noe_speed` | NOE's top speed, cruise and boost (600 / 1000 km/h at 1.0) |
| `noe_accel` | NOE's thrust: how fast it gets to its top speed (the top speed stays) |
| `noe_turn` | the hull's turn in NOE |
| `noe_carve` | how hard NOE's flight path follows the nose |
| `noe_strafe` | A / D in NOE |
| `noe_brake` | S in NOE |
| `roll_rate` | Q / E's roll in NOE |
| `dash` | the hard dash's reach (a level dash's whole run; a vertical one's height) |
| `dash_heat` | the units' heat a hard dash |
| `burn` | every propellant use (on top of a mission's tank size) |
| `heat` | boost heating the units |
| `cool` | the units cooling |

### For all three

- **Whose machines:** the players' (each flies their own, so in co-op each player's own machine's). The AI wing flies its
  own model (`Wingman`, `TsfAir`) with the standard armour and doesn't read these.
- **A custom TSF** may carry its own `"flight"`, `"armour"` and `"move"` blocks in its `tsf.json` (the TSF BUILDER keeps
  them when it saves). A block it doesn't carry comes from `data/tsf_stats/<its id>.json`, else from its base machine's file.
- **Patch files** work (`Mods.read_json`): the patch lays its blocks on the game's file, key by key. Only on a file that
  exists: the game ships `f4`, `f15`, `t94`, `s94` and `a10k`. For any other id (`k89`, `f16`, a custom TSF) ship the whole
  `data/tsf_stats/<id>.json`.
- **Checked at load, never a crash:** a value out of range goes to the nearest, one that isn't a number or a key the game
  doesn't know is left out, a line in the log each (`TSF STATS: <file>: ...`); a bad file is skipped. The block names
  must be exactly `flight`, `armour`, `move` (and `pauldron_mounts`, `aux_pylons`, `pylon_fcs`): a misspelt block (`"armor"`) is ignored without a
  line. At each launch a
  machine that isn't the standard logs one line, e.g. `TSF STATS f4: armour torso 300.0 (standard 150.0); move noe_speed x1.2`.
- **The hangar:** LOADOUT's stats under the MACHINE list show the picked machine against the standard (`TsfStats.panel_rows`):
  ARMOUR (TORSO, LIMBS: the arms and legs), SPEED (RUN, JUMP: jump mode's top speed, NOE), HANDLING (TURN, DASH, BURN), each
  a %; a figure a mod has changed is amber.
- **Multiplayer:** every `data/` file is in the join key (`Mods.mp_key`), so two games join only with the same stats. A custom
  machine's own `armour` and `move` blocks in its `tsf.json` go in too (`TsfStats.wire()`; `tsf/` files aren't keyed; its
  `flight` block doesn't), and the join refusal names the machine.
- **Code:** `PilotMech.set_stats(id, livery)` at the launch takes them into plain fields (`part_hp`, `part_max()`,
  `full_parts()`, `mv_*`); no file or lookup by name in the step. With no mod each field equals its constant exactly.

## Servo strain

Code: `scripts/servo_strain.gd` (ServoStrain). For 0.7.10. Every special sword move loads the TSF's joints: a bar beside the
HEAT bar. The basic LMB / RMB cuts and chains, the parry, the block and its counter, the NOE braced blade, the knife, the fist
and the grab cost nothing; so do the plain moves the chords make without the sword's button (the pivot, the spin, the hop
spin, the Q Q hop). `data/servo_strain.json` holds the numbers. Change only what you need with a patch file
([Patch files](#patch-files)), or replace the file whole. This patch makes both vaults cost 40 and the bar drain twice as fast:

```json
{"drain_per_s": 20, "moves": {"vault": {"strain": 40}}}
```

**The moves** (`"moves"`; the game's numbers; `strain` is % of the bar, 0 to 100; `joints` is `arms` (the arms that swing
the blades: both with two swords or a two-handed grip, else the sword hand's), `legs`, `both` or `none`):

| Move | What it is | strain | joints |
|---|---|---|---|
| `lunge` | a double tap of a way + the sword's button: the boosted cut, the W W thrust, a hard dash's cut | 15 | arms |
| `noe_pivot_cut` | NOE's Q+D / A+E with the sword's button: the half turn's cut | 20 | arms |
| `slash_360` | Q+E with the button on the feet or in a slide: the 360 slash | 10 | arms |
| `vault_ground` | Q+D / A+E with the button walking, running or sliding: the vault and cut down | 20 | both |
| `vault` | the same started off the feet (jump mode, a jump, a fall) | 30 | both |
| `flurry` | Q Q / E E + the button: thrown aside, the blades turning | 30 | arms |
| `spin` | Q+E with the button off the feet, not in NOE: the spin of cuts in the air | 30 | arms |
| `plunge` | Alt + C down from jump mode with a cut: the stab into the ground | 35 | both |
| `noe_spin` | Q+E with the button in NOE: the quick turns of cuts at full speed | 40 | arms |
| `drill` | `--old-spin` only: the drill / buzzsaw after the twin-blade spin | 40 | arms |

`noe_spin` and `vault_ground` are new in 0.7.12, split off `spin` and `vault`. A mod that names only `spin` or `vault` sets
both of the pair, as it did before; name the new one too to give it its own number.

**The bar:**

| Key | The game's | Range | What it does |
|---|---|---|---|
| `rest_s` | 1.5 | 0 to 10 | s after a move (and while the hull still turns) before the bar drains |
| `drain_per_s` | 10 | 1 to 100 | % a second it drains |
| `unlock_at` | 75 | 0 to 99 | % it must drain to before the special moves come back (75: about 4 s after the top) |
| `two_swords_k` | 0.8 | 0 to 5 | a special move's strain times this with a sword in each hand (0.8.0) |
| `noe_k` | 1.3 | 0 to 5 | a special move's strain times this in NOE (0.8.0) |
| `chip_hp` | 4 | 0 to 50 | HP off each joint the move that tops the bar used (a part is 100 HP on a standard machine) |
| `chip_floor` | 0.2 | 0 to 1 | the share of a joint's full HP the chip never takes it below |

- **At the top:** the move that fills the bar still goes, and chips its joints once (as a hit: the wear lasts the sortie).
  Then ACTUATOR OVERLOAD - SAFETY LOCKOUT: every special move is refused, the chord making its plain move, till the bar
  drains to `unlock_at`.
- **Checked at load, never a crash:** a value out of range goes to the nearest, a key or move the game doesn't know is
  left out, a line in the log each (`SERVO STRAIN: ...`). A move that differs from the game's is logged at launch.
- **Whose:** each player's own machine. The AI wing's melee makes none of these moves.
- **Multiplayer:** the file is in the join key (`Mods.mp_key`), as every `data/` file.
- **Tests:** `--servolog` logs each move, refusal and the drain; `--servo-off` turns strain and the lock off;
  `--servo-test` logs the chords' gate as the lock comes on and goes off.

## Pilot motion

Code: `scripts/set4_motion.gd` (Set4Motion). `data/pilot_motion.json` says how a pilot in the base goes from one clip to the
next. Change only what you need with a patch file ([Patch files](#patch-files)). This one gives every change a longer blend,
and keeps the legs in step between walking, jogging and sprinting:

```json
{"clips": {
	"*": {"blend": 0.3, "from": {"Sprint": {"blend": 0.3}}},
	"Walk": {"start": "step"},
	"Jog_Fwd": {"start": "step"},
	"Sprint": {"start": "step", "blend": 0.25, "from": {"Idle": {"blend": 0.15}}}
}}
```

The rows go by the clip she goes **to**, by its name in the pack: `Idle`, `Idle_Talking`, `Walk`, `Jog_Fwd`, `Sprint` (Shift),
`Sitting_Idle`, `Sitting_Talking`, or one a routine plays (`Interact`, `ual2/Idle_FoldArms`). `"*"` is every clip. A row's
`"from"` holds the same values for one clip she comes from. The nearest row that has a value gives it: the clip's `"from"`, the
clip, `"*"`'s `"from"`, `"*"`. Write the names as they are here. A wrong name or value is left out, a number out of its range
goes to the nearest limit, and the MODS page names both.

| Key | What it is | The game's | Range |
|---|---|---|---|
| `blend` | seconds the old clip takes to go over into the new one | 0.2; into the sprint 0.12 (`Sprint`), out of it 0.25 (`"*"` from `Sprint`) | 0 to 3 |
| `start` | where the new clip starts, as a part of it (0 is its first frame), or `"step"`: at the point of the step she's in (only into `Walk`, `Jog_Fwd` and `Sprint`) | 0 | 0 to 1 |
| `speed` | how fast the clip plays; she crosses the room at the same speed | 1 | 0.1 to 4 |
| `above` | `Walk`, `Jog_Fwd` and `Sprint`: she does it above this speed, the fastest of the three if she's above more than one. Standing is 0, a walk 0.55, a run 1, Shift 1.3. Not in a `"from"` | 0.05, 0.62, 1.15 | 0 to 5 |

- `"step"` works out each clip's steps from the swing of its thighs, so it fits your own clips too (`UAL1_Female.glb`, the
  kit's README 4b), whichever foot they begin on. From standing there is no step: the clip starts at its first frame.
- Into and out of a chair is always at once: she is moved onto it or off it in that frame. Only the game's own sprint still
  eases out.
- It works for the game's own sprint and for a `Sprint` clip of yours. After the game's own, a jog with `"start": 0` goes on
  from where it was before the sprint. Out of the game's own she eases from the pose she was in, so a long blend there looks
  like a short pause.
- The G dances, the clips for a held drink or cigarette, and the pilots on foot in a mission have their own blends, which a mod
  can't change.

## BETA classes

Code: `scripts/beta_kinds.gd` (BetaKinds). For 0.7.10. `data/beta_kinds.json` holds the BETA classes' numbers: how tough,
fast and big each is, how quickly it turns, what its attacks do and where its armour is. The file the game ships holds the
game's own numbers. Change only what you need with a patch file ([Patch files](#patch-files)), or replace the file whole.
This patch, at `patches/<your mod id>/data/beta_kinds.json`, makes the Tank-class twice as tough and the Grappler-class's
slam hit the hull for 70:

```json
{"kinds": {"tank": {"hp": 4.0}, "grappler": {"attack": {"slam_torso": 70}}}}
```

The kinds: `tank` (Tank-class), `warrior` (Soldier-class), `grappler`, `destroyer`, `laser`, `fort` (Fort-class),
`heavy_laser` (Heavy Laser-class). Damage is on a TSF's parts (the torso 150, the head, arms and legs 100, a pintle 60).

- `hp`: hit points (the game's: Soldier-class 1, Tank-class 2, Laser-class 3, Grappler-class 6, Destroyer-class 60).
  Each BETA still varies a little around it (young, old, wounded).
- `speed` (Tank, Soldier, Grappler, Destroyer): its run, m/s.
- `size` (Tank, Soldier, Grappler, Destroyer): times its model. The model, its hit volumes, its reach and the spacing
  between them follow.
- `turn`: how fast it swings round, deg/s. The Destroyer-class's charge has its own: `turn` at speed, `turn_slow` at a
  crawl, `accel` off the mark easing to `accel_top` near its top speed and `brake` after it overshoots (m/s²).
- `attack`:
  - `tank`: `wind_min` / `wind_max`, the crouch before a leap (s: the tell); `leap_cd_min` / `leap_cd_max`, the wait
    after a missed leap (s); `ram_dmg` + `ram_dmg_v` x the speed: what a TSF's legs take ramming through one.
  - `warrior`: `bite`, on a pilot on foot or an allied unit.
  - `grappler`: the two-claw slam, `slam_torso` (`slam_down_torso` on a machine already down), `slam_leg` each leg,
    `slam_pintle` each pintle; the swipe, `swipe_arm`, `swipe_torso`, `swipe_head` (on some full blows),
    `swipe_pintle`; `pounce_pin`, the hull when a pounce drags a machine down; `ally_slam` / `ally_swipe`, one blow on
    an allied vehicle or a defence.
  - `destroyer`: `trample_v`, the speed (m/s) above which it tramples a machine in its path instead of shoving it.
  - `fort`: `slam`, the cord's slam on the hull.
- `armour`:
  - `tank`, `warrior`, `laser`, `grappler`, `destroyer`: `slug_cost`, the share of the hand gun's 120 mm slug's energy
    (1.0 at the muzzle) spent going through one, and `ap_cost`, the same for the pintle cannons' 120 mm and 57 mm AP
    rounds (both 0 to 20; a round with less than 0.12 left stops). The game's: a slug goes through five Soldier-class or
    four Tank-class; an AP round stops in a Destroyer-class (9).
  - `grappler`: `claw_hp`, each claw (part of a round through a claw reaches the body).
  - `destroyer`: its zones, each `{"rifle": x, "heavy": x}`, the share of a 36 mm round and of the 120 mm, shells and
    blasts: `crest` (the front leaves), `flank`, `back`, `legs`, `belly`; `crest_slug_square`, the 120 mm square onto
    the crest; `side_back_ttk`, the time to kill from the flank and the back against the zones alone (0.7: 30 % quicker).
  - `fort`: `knee_hp` each knee; `hide_k`, the share of a hit on its hide while it stands (down: all of it); `leg_k`,
    the share of a hit on a leg (not the knee) that reaches its knee.
  - `heavy_laser`: `hide_k`, the share of a lighter round on its hide; `heavy_dmg`, a round this hard or harder counts in
    full; `eye_k`, times a round in its eye.
  - Every kind: `soak`, a flat amount taken off each hit on its hit points, after its other armour's shares (0 to 100);
    `soak_floor`, the share of a hit that always gets through however big the soak (0 to 1). The game's: both 0. For
    scale: a 36 mm round does 1.5, the pintle cannons' AP rounds 20, the hand gun's 120 mm slug 5000, so no soak saves
    a BETA from a slug that would kill it (a Destroyer-class's crest still stops one; a Fort-class takes 300 from it,
    `hide_k` of that on its hide). The soak is on its hit points only: the Grappler-class's claws (`claw_hp`) and
    the Fort-class's knees (`knee_hp`) keep their own, and a cut through the Heavy Laser-class's eye or a 120 mm round
    into the Fort-class's throat still kills.
  - `tank`, `warrior`, `laser`, `grappler`: its parts, each `{"rifle": x, "heavy": x}` as the Destroyer-class's zones
    (`rifle`: the 36 mm and other light rounds; `heavy`: the 120 mm, the AP rounds, shells, blasts and blades), the
    share of a round by where it strikes: `front` (its line within 45° of head on), `back` (within 45° of straight
    behind), `flank` (between them), `legs` (a round passing through the lower part of it, from any side: under 30 % of
    its height, a Soldier-class's 40 %, a Laser-class's lower half; not a blast's, which goes by its line). The game's:
    all 1.0. A hit with no line (a ram, a scripted kill) takes no part's share. A part's share and then the soak:
    `{"kinds": {"tank": {"armour": {"soak": 0.5, "front": {"rifle": 0.5}}}}}` turns a 36 mm round into the Tank-class's
    front from 1.5 into 0.25, and one into its back into 1.0.
- **Ranges:** `hp` 0.1 to 2000 (Fort-class and Heavy Laser-class 10 to 20000); `speed` 1 to 100 (Destroyer-class 5 to
  100); `size` 0.5 to 2; `turn` 10 to 720 (the Destroyer-class's 0.5 to 60, `turn_slow` 1 to 180); damage 0 to 1000
  (`bite` and `ram_dmg` 0 to 100, `ram_dmg_v` 0 to 2, `ally_*` 0 to 5000); shares and multipliers 0 to 10 (`eye_k` 0 to
  50). The rest: `scripts/beta_kinds.gd` `SPEC`, and every key with its range in
  [MOD_REFERENCE.md](MOD_REFERENCE.md#beta-kinds).
- **Checked at load, never a crash:** a value out of range goes to the nearest, one that isn't a number or a key the game
  doesn't know is left out, a line in the log each (`BETA KINDS: ...`). Every number a mod changes is logged too:
  `BETA KINDS: tank.hp 4.0 (the game's 2.0)`. `--armourlog` logs every hit a part or the soak changed:
  `ARMOUR tank #3 front: 1.50 -> 0.75`, `ARMOUR tank #3 soak: 0.75 -> 0.25`. A file that isn't a JSON object with a `"kinds"` object is skipped: the
  game's numbers.
- **Everyone's:** the host runs the BETA, and every machine draws them with the same numbers. The file is under `data/`,
  so everyone in a game needs the same mod (the multiplayer key). A part is settled on the machine that fired (it saw
  where the round struck), the soak on the host. In the Hive's tunnels the soak counts, the parts don't.
- **Still code:** the Laser-class's size; leap reach; the Tank-class's bites once it clings on; how
  many BETA come (the missions); the Heavy Laser-class's and Fort-class's other numbers; what the 120 mm does to a Fort-class.
- Very big or fast BETA change how a fight plays, and very many of them what it costs to run.

### The lasers

Code: `scripts/laser_net.gd` (LaserNet) and `scripts/heavy_laser.gd` (HeavyLaser). For 0.7.12. `laser.fire` and
`heavy_laser.fire` in the same `data/beta_kinds.json` say how the Laser-class and the Heavy Laser-class pick targets, charge,
aim and fire. Every key with its range is in [MOD_REFERENCE.md](MOD_REFERENCE.md#beta-kinds). A switch is 0 or 1.

A relentless Laser-class, quick to charge and to fire again, that a TSF survives a hit or two from:

```json
{"kinds": {"laser": {"fire": {"charge_s": 1.2, "cooldown_s": 4, "cooldown_spread_s": 3, "damage": 45, "grace_s": 1}}}}
```

One that fires through its own kind, so a crowd of BETA is no cover, and leaves shells and rockets alone:

```json
{"kinds": {"laser": {"fire": {"sight": {"bodies": 0}, "targets": {"shells": 0}}}}}
```

- **Timing:** `charge_s`, `cooldown_s`, `cooldown_spread_s`, `group_gap_s` (one of a group at a time), `grace_s` and `lost_rate`
  (what happens to the charge once you break its sight), `masked_rate` (the same with BETA in the way).
- **`targets`:** shells, ships and installations on or off, how far off shells are shot down, and whether a TSF comes before a shell.
  The Heavy Laser-class: how much it wants players and wingmen, flyers first, ships first.
- **`ordnance`:** what they shoot down besides TSFs. `rockets`, `chaff_shells`, `containers` and `missiles` are each a rate from 0 (never)
  to 1 (always), times `targets.shells`, which is the rate for all of them. Missiles are pilots' homing missiles from a mod's launchers:
  the game's own Laser-class let them by (0). `tries`: how many Laser-class check their line to each one. `rest`: how long they rest after
  it, times the usual. `low`, `envelope` and `bodies`: how low one is safe, and whether the envelope and BETA in the way protect it. The
  Heavy Laser-class and the Fort-laser don't fire at ordnance. This patch makes missiles worth hiding:
  `{"kinds": {"laser": {"fire": {"ordnance": {"missiles": 0.3, "rest": 0.5}}}}}`
- **`ceiling`:** `envelope` is the height they can fire over, rising with distance; 0 takes it away and only a clear line counts.
  `floor` is the lowest they fire at (-1: a TSF standing on the ground too). The Heavy Laser-class: over `deck` its long
  range counts, over `height_cap` it can't reach you.
- **`sight`:** `ground` 0 sees through hills, buildings and trees; `buildings` 0 through buildings alone; `trees` for the woods alone;
  `bodies` 1 holds fire for BETA in the way, 0 never does, 0.5 half of them. `near_eye` and `near_target` say how strict a line is at its two ends.
- **The ceiling follows:** the HUD, the ceiling hologram, your wing, the carrier and the shots all use the same numbers.
- **Buildings** (on for the game too, from 0.7.12): the standing buildings, works, landmarks and a Hive's rocks that stop the Heavy
  Laser-class stop the Laser-class as well, for TSFs, ships, installations and ordnance. A TSF is hidden when most of its body is (the
  five points below), and a building that has come down hides nobody. THE SEAWALL's concrete goes with `ground`. The ceiling number
  on the HUD doesn't count buildings: over it and behind one, the HUD says LOS BLOCKED.
- **In the Hive's tunnels** there is no ceiling: only a clear line counts. Rock, pillars and shut gates stop the Laser-class, the Heavy
  Laser-class and the Fort-laser, and so do BETA in the way (`sight.bodies`). A TSF is seen when its chest and two more of five points on
  it are (chest, head, both shoulders, hips), and it stays seen until fewer than two are. `ceiling.floor` still counts, from the tunnel's
  own floor. `ceiling.envelope` and the ops ceiling don't. The game's own missions have no Laser-class down there. A tunnel map's `tunnel_swarm`
  block (a mission's `tunnels.swarm`) can ask for some: `"lasers": [{"at": "spire_basin", "n": 4, "spread": 60}]`. `at` is a named point or
  `[x, y, z]`, `n` 1 to 16 (64 in all the posts), `spread` metres round it, `yaw` degrees, `t` seconds in. They stand on the floor there.
  `laser` can also be one of the kinds in a wave or the pool: those walk.
- **A mission's own** charge and rest are multiplied by what you changed; its own ops ceiling and range stand.
- **A class of your own** based on `laser` can have its own `fire` with `charge_s`, `cooldown_s`, `cooldown_spread_s`, `damage`,
  `targets.shells` and `sight.bodies`. The rest is one for every Laser-class, because the ceiling is worked out for all of them at once.
- **The Fort-laser** has its own numbers in `data/beta_big.json` (Big BETA, below): `charge_s`, `cool_s`, `cool_spread_s`, `gap_s`,
  `at_once`, `volley`, `pick`, `drop_s`, `low_m`, `ground_block`, `building_block`, `bodies_block`.
- **Not possible:** choosing between a player and a wingman for the Laser-class. They don't choose: every TSF over the ceiling is charged at.
<!-- project only -->- **Check:** `tools/laser_fire_test.tscn` and `tools/laser_fire_cmp.py` (their headers have the commands).<!-- /project only -->

### New BETA classes

Code: `scripts/beta_classes.gd` (BetaClasses). For 0.7.12. A `"classes"` object in the same file adds classes of your own
beside the game's, which stay as they are. Each is **based on** one of the game's and takes everything it doesn't name from it:
model, attacks, behaviour, numbers. This patch, at `patches/<your mod id>/data/beta_kinds.json`, adds one:

```json
{"classes": {"mymod_bulwark": {"base": "grappler", "name": "Bulwark-class", "tint": "#5070a0", "size": 1.25,
  "hp": 14, "speed": 22, "damage": 1.5, "armour": {"front": {"rifle": 0.4}}}}}
```

Then put it in a mission: `"classes": {"mymod_bulwark": 0.5}` on a custom mission's herd or wave set
([OPERATIONS.md](../tools/mission_kit/OPERATIONS.md)) or on a mission file's formation makes half of its Grappler-class
Bulwark-class. With the mod on, the MISSION BUILDER's herds and wave sets have a row for each class.

- `base` (needed): `tank`, `warrior` (Soldier-class), `grappler`, `destroyer` or `laser`. Not `fort` or `heavy_laser`.
- `name`: the sensor computer's label and the builder's row, at most 24 letters. `tint`: `"#rrggbb"`.
- `hp`: 0.1 to 2000. `armour`: `soak`, `soak_floor` and the parts, as above (a `destroyer`: the soaks only).
- `size`: 0.75 to 1.35 times its base's model (not a `laser`). The look only: rounds still hit its base's shape.
- `tank`, `warrior`, `grappler`: `speed`, 1 to 60 m/s; `damage`, 0 to 5 times its base's bites and blows on a TSF (a
  Grappler-class's pounce, and what clinging Tank-class do to vehicles, defences and a guest's machine, stay its base's);
  `role`, one for all of
  them: `none`, `spearhead` (out in front, 12 % quicker), `flanker` (round the side), `hanger` (`tank`: hangs back).
- `tank`, `warrior`: `flinch`, whether a hit staggers it. `laser`: `fire` (The lasers, above).
- **Ids:** 1 to 32 of a-z, 0-9 and _; start them with your mod's. At most 16 classes.
- **Checked at load, never a crash:** a class with a bad id or base is left out, a number out of range goes to the nearest,
  anything else wrong is left out, a line in the log each (`BETA CLASSES: ...`). A custom mission naming a class no mod adds
  won't load, and says so. A mission file's formation naming one gets the game's own BETA, and a log line.
- **Everyone's:** the file is in the multiplayer key, so everyone in a game needs the same mod.
- **Counted as its base:** kills, awards, credits, and how far a slug or an AP round goes through it. Its base's look:
  the ones clinging to a machine or feeding, cutscenes and the Hive's tunnels (which have only the game's own).
- **Not possible yet:** a model of its own, a new attack or behaviour, hit volumes of its own.
- The example: `mods_example/example_beta_class` (the kit's `beta_class_example/`), two classes and a mission with both.
<!-- project only -->- **Check:** `tools/beta_class_test.tscn` (its header has the command).<!-- /project only -->

### Big BETA

Code: `scripts/beta_big.gd` (BetaBig). For 0.7.12. `data/beta_big.json` holds big BETA, one creature each. **They are
prototypes for modders to build on, not finished enemies:** none is in the game's own missions, and their looks, numbers
and balance are a starting point. Copy one, change it, and make it yours. This patch, at
`patches/<your mod id>/data/beta_big.json`, adds one:

```json
{"big": {"mymod_burrower": {"from": "tunneler", "name": "BURROWER", "tint": "8a6f9c", "hp": 2200, "size": 0.7}}}
```

`from` copies one of these whole, then your own numbers go over it:

| Id | What it does |
|---|---|
| `tunneler` | Moves under the ground, comes up, opens its mouth and lets BETA out. Hit it in the open mouth. It throws a TSF standing over it |
| `spitter` | Keeps its distance, spits globs you can dodge, and whips anyone close. Its throat sac is its weak spot. `"spit": 0` or `"whip": 0` takes one away |
| `artillery` | Shells from up to 3 km, with a ring on the ground where each will land. The shells leave gas (`"gas": 1`), or smoke that AI wingmen can't see into (`"smoke": 1`). It can't fire at anyone close |
| `fort_laser` | A Fort-class with nine laser eyes, three firing at once. Each eye can be shot out. Model by depibon: credit them if you share a mod built on it |
| `aberrant_alpha` | An aberrant: the Alpha Tank-class, bigger than the others, which leaps, dodges and hides |
| `aberrant_brute` | An example of a copy: the Alpha, bigger, tougher and slower, and it never hides |
| `reaver` | THE REAVER, a TSF-shaped BETA with blades, a whip arm and jump units. Each attack can be switched off |

- **Swords** go through the hide a round glances off: `cut_dmg` is what a heavy cut takes (the Fort-laser's knees and eyes are cut off
  instead, and the Reaver has its own).
- **Every number** each one takes is written out in the game's own `data/beta_big.json`, and its range is in
  [MOD_REFERENCE.md](MOD_REFERENCE.md#beta-big). `name` is at most 24 letters. `tint` is `rrggbb` and multiplies its own
  colours, so use a strong one on a dark creature.
- **In a mission:** the MISSION BUILDER's BIG BETA, or `{"kind": "big", "beta": "mymod_burrower", "at": [0, 0]}` in a custom
  mission's `place` ([OPERATIONS.md](../tools/mission_kit/OPERATIONS.md)), or `"big_beta": [{"class": "mymod_burrower",
  "at": [0, 0], "wake_r": 1200}]` in a mission file. At most 12 in one mission.
- **Ids:** 1 to 32 of a-z, 0-9 and _; start them with your mod's. At most 32 entries, the game's included.
- **Checked at load, never a crash:** a bad entry is left out, a number out of range goes to the nearest, anything else wrong
  is left out, a line in the log each (`BIG BETA: ...`). A custom mission naming one no mod adds won't load, and says so.
- **Everyone's:** the file is in the multiplayer key, so everyone in a game needs the same mod.
- **Not possible yet:** a model of its own, a new attack, or one that arrives later in a mission.
- The example: `mods_example/example_big_beta` (the kit's `big_beta_example/`), three copies and a mission with them.
<!-- project only -->- **Code notes:** [BETA_BIG.md](BETA_BIG.md). **Check:** `tools/big_beta_builder_test.gd` (its header has the command).<!-- /project only -->

## Other data files

The sections above cover the hooks made for mods. The rest of `data/` is the game's own content: a mod may replace a
file whole or patch it, and every one but a few (Patch files, "Readers") takes patches. Each file's keys, with types,
defaults and ranges, are in [MOD_REFERENCE.md](MOD_REFERENCE.md); the points to know first:

| Files | What they are | Know first |
|---|---|---|
| `data/missions/<id>.json` | the MISSION BOARD's missions, story scripts included | A new file goes on the board (not with `dev`, `obsolete`, `intro` or `operation_only`; `operation_only` with `open_map` goes on the CUSTOM MISSIONS tab under OPEN MAPS, to fly empty; `data/missions/open_<zone>.json` are the maps with nothing on them, their start in `data/sorties/zones/<zone>.json` "open"); its `"id"` must be the file name. A file with `"sortie"` is a template rolled from `data/sorties/`. |
| `data/sorties/<type>/...` | modular sorties: types, stage pieces, the other flight, relief, operation hooks, role tables, strains | A new piece flies only when its type's `stages[].variants` lists it. |
| `data/zones/<id>.json`, `_v<n>.json`, `_points.json`; `data/cities/`, `data/landmarks.json` | maps: places, colours, features, city plans | Heights and ground maps are baked files (`tools/gen_zone.gd`): whole files only. A patched city plan: see Patch files. |
| `data/allies.json`, `data/orbital_divers.json`, `data/loadouts.json`, `data/sidearms.json`, `data/tsf_models.json` | allied units, the UN divers, named loadouts, pilot sidearms, which machine each pilot, slot, flight or role flies | `sidearms.json` takes no patches. |
| `data/pilot_pool.json`, `pilot_roster.json`, `pilot_moods.json`, `two_flight_wing.json`, `awards.json`, `sortie_payout.json`, `after_action.json` | generated pilots, the roster, moods and traits, the second flight, awards, commissary pay, the wing without you | New callsigns, voices and lines need clips in every voice bank. |
| `data/radio_lines*.json`, `briefing_lines.json`, `pa_lines.json`, `data/intro/` | radio lines, briefings, the PA, the intro's talks | Only the files the game lists are read: a new `radio_lines_<x>.json` never is. A line id an earlier file has can't be replaced from a later one: patch the file that holds it. A new id is heard only where a mission or the code names it; with no recording it's a subtitle. |
| `data/cutscenes/<id>.json` | cutscenes<!-- project only --> ([cutscenes.md](cutscenes.md))<!-- /project only --> | A new id is listed in DEVELOPER MENU > CUTSCENES; `news_*` and `worldnews_*` ids join the lounge TV's channels. |
| `data/characters.json`, `chat_topics.json`, `chat_context.json`, `personas.json`, `data/dossiers/<id>.txt` | the lounge chat, the premade pilots stories are flown as, dossiers | A new persona works only when a mission's story names it. Dossiers are text: whole files. |
| `data/romance.json`, `romance_gen.json`, `kurenai_heart.json`, `lore.json`, `terminal_lore.json` | dating, the ARCHIVE and TSF-NET's documents | |
| `data/wardrobe.json`, `bedroom_catalog.json`, `beta_bash.json`, `data/iso_rooms/` | clothing, room furniture and posters, BETA-BASH cards, the base's rooms | A hat needs its fit (Patch files). Furniture is sold only when its model exists. A room is built only when `iso_rooms/base.json` lists it. |
| `data/tsf_hand_grips.json`, `tsf_hand_poses.json`, `fp_gun_grip.json`, `fp_body_tune.json` | finger poses, grips and the cockpit body | |

Some `data/` files are dev or tools only and do nothing in play: the reference marks them `dev`.

## What a mod can't do

- **Run code.** Every file in the zip is checked before it loads. The whole mod is refused if it holds:
  - code files: `.gd`, `.gdc`, `.cs`, `.gdextension`, `.dll`, `.so`, `.exe`, `.bat`, `.ps1`, `.py` and the like
  - a script built into a scene or resource, in text (`.tscn`, `.tres`) or binary (`.scn`, `.res`, compressed or not)
  - a reference to a script that isn't the game's own
  - a path outside the game (`user://`, `C:/...`, `\\server`, `..`)
  - engine settings (`project.godot`, `override.cfg`)

  A replaced scene can still use the game's own scripts: a new model's scene keeps the game's code.
- **Change game code or project settings.** Those are fixed in the build.
- **Change saves or settings.** Those live in `user://`, not in the game's files.
- **Change where the game connects.** `data/master_server.json` and `data/servers.json` (`Mods.NET_LOCKED`): a mod that
  carries one is refused, a patch on one is skipped (`MODS: ... network settings can't be modded`).

Why no scripts: testers run these files. A Godot script can do anything a program can (read files, go online), so a
script mod is the same as running an unknown .exe. With assets only, the worst a mod can do is look, sound or play wrong.

<!-- project only -->Checks are cached in `user://mods_checked.cfg` by the zip's SHA-256 (until 0.7.10 its size and date, which a swapped zip could
copy). A 120 MB model takes about 5 s to check, once.<!-- /project only -->

## When something goes wrong

- MODS shows every mod's state: OK, LOADED, or SKIPPED / REFUSED / FAILED with the reason.
- **Safe mode:** if a launch with mods on never reaches the main menu, the next launch starts with every mod off and
  says so.
- `NDIV.exe -- --no-mods` starts with every mod off.
- Bug reports (Delete), F8 reports and crash reports list the active mods and their versions: `Mods  id 1.0, ...`.
- In multiplayer, mods that change files under `data/` (sorties, gear, units, lines), whole or by a patch, must match,
  or the host turns the joiner away. It's the finished data that's compared: the MODS order matters only where it changes
  that data (two patches on one key, two mods with the same file). Models, textures, sounds, pilots and TSF models aren't compared: each machine draws
  its own. Of the `data/` files a few are left out (`Mods.LOCAL_ONLY`, NDIV-45: the example Short Callsign mod kept
  its player out of every unmodded host's game): `data/player_callsigns.json` (the enlist screen's callsign picks),
  `data/controls_card.json` (the F1 card's words), `data/mission_builder_manual.txt`, `data/research/`, `data/operations/` (since 0.8.0: the mission that's primed is sent whole), and the cosmetic-only
  files: `data/wardrobe.json` (the clothing catalogue and COMMISSARY prices), `data/prop_holds.json` (the CLOTHING STUDIO's
  hand props), `data/hairstyles.json` (the mods' hairstyles), `data/pilot_motion.json` (how the base's pilots blend from clip to clip), `data/clothing_clip/`, and the retired `data/cosmetics.json` / `data/cosmetics_atlas.json`. A mod that only
  changes what you wear or hold joins an unmodded host: others get your worn item's id only, and a machine without that
  item draws nothing for it (no error). Every other `data/` file must match,
  even one that only changes what your own machine shows or says: the radio, briefing and PA lines, the intro's talks,
  cutscenes, `voice_mute.json`, the lounge chat, romance and archive files. Kept in on purpose: the first-person tunes
  (`fp_pose_tune`, `fp_body_tune`, `fp_gun_grip`: a
  first-person shot leaves from the cockpit's own barrel) and `pose_offsets`. A few `data/` files do nothing in play
  (`lounge_bpm.json`, `perf_baseline.json`, `regress/`: tools or retired), but a mod
  carrying one still changes the key: leave them out. [MOD_REFERENCE.md](MOD_REFERENCE.md) marks each file's
  "Multiplayer key".

<!-- project only -->
## For tests and tools

- Test runs (any command-line args) load no mods unless `--mods=<id,id>` names them.
- `--mods-dir=<path>`: another mods folder.
- `--mods-probe=<res path>`: prints what that path holds now (size, md5, a texture's size, a sound's length and loop, and
  "(<id> has a plain file here)").
- `python tools/mod_media_check.py [--exe <NDIV.exe>]`: a mod's textures and sounds load in place of the game's (above).
- `res://tools/patch_check.tscn`: patch files (see Patch files).
- `--custom-pilots-dir=<path>` and `--custom-pilot=<who>:<character>[,...]`: another custom pilots folder, and who is replaced (who: a
  roster id, `zero:hayabusa`, or `any` for the first recruit). Test runs ignore the saved picks.
- `tools/export_release.sh` step 4 checks that the example mod replaces the game's data in the encrypted build, and
  `mod_media_check.py`'s test mods its textures and sounds.
<!-- /project only -->
