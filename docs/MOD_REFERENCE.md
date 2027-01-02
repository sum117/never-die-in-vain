# NEVER DIE IN VAIN: mod reference

Every file a mod can add, replace or patch, and every key the game reads in it, read from the game's code (game version 0.7.10, 115 files, 10242 keys).
The guides are [MODDING.md](MODDING.md) and the modding kit's README.txt: start there. This is the full list.

Made from `tools/modkit/mod_reference.json` by `python tools/check_mod_reference.py --write-md`. Don't edit it by hand: change the JSON, then run that. The full key tables of the 12 largest files are in [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md).

## How to read this

- Every file a mod can add, replace or patch has a section: where it goes, whether a patch works on it, whether it's in
  the multiplayer join key, what the game does with it, then a table of every key the game reads in it.
- **Path**: the game's path, without `res://`. Put your file at the same path in your mod. `<id>` and the other
  `<words>` are names you choose (a new gun's id, a mission's id).
- **Status**: `mod` a hook made for mods. `tool` a file one of the game's tools saves (SAVE TO MOD). `content` the game's
  own content: you may replace or patch it. `locked` a mod carrying it is refused. `dev` tests only: changing it does
  nothing in the game.
- **Patchable**: `yes` ship only the keys you change, at `patches/<your mod id>/<path>` ([Patch files](#mod-patches)).
  `no` ship the whole file. `partly` some parts of the game read it without your patch (the notes say which).
- **Multiplayer key**: `yes` everyone in a game needs the same file; a player whose file differs is turned away when
  they join.
- **New files**: `yes` a mod may add more files at that path (a new gun, a new mission).
- **Key**: `a.b` is the key `b` inside the object `a`. `a[]` is every item of the list `a` (`[]` alone: the file is a
  list). `<word>` is a key you choose; where only some names work, Range lists them. Keys starting with `_` are
  comments: the game never reads them.
- **Type**: `string` text, `number`, `int` a whole number, `bool` true or false, `object` {...}, `array` [...], `vec3`
  [x, y, z], `color` [r, g, b] or [r, g, b, a] from 0 to 1, or "#rrggbb", `res_path` "res://...", `id` lower case
  letters, digits, - and _, `any` anything. `array<number>`: a list of numbers.
- **Default**: what the game uses when the key is left out. `required`: the file or the record is skipped without it.
  `-`: nothing.
- **Range**: the game holds the value inside it. A value outside is moved to the nearest one, unless the notes say
  it's left out.
- Units: m metres, s seconds, m/s, deg degrees, x times.
- **TODO** lines mark keys that are still being written. Don't rely on them yet.
- The same, as data for tools and AI assistants: `tools/modkit/mod_reference.json` (the modding kit's
  `mod_reference.json`). It also names the script and function that read each key. Long defaults are cut short here
  (`...`): the JSON has them whole.

## Files at a glance

| File | Status | Patchable | MP key | Keys | Section |
|---|---|---|---|---|---|
| `mod.json` | mod | no | no | 9 | [The mod's manifest](#mod-manifest) |
| `patches/<mod_id>/data/<path>.json` | mod | no | yes | 4 | [Patch files (change only some keys)](#mod-patches) |
| `data/equipment/guns/<id>.json` | mod | yes | yes | 87 | [Hand guns](#equipment-guns) |
| `data/equipment/racks/<id>.json` | mod | yes | yes | 43 | [Pauldron missile racks](#equipment-racks) |
| `data/equipment/shields/<id>.json` | mod | yes | yes | 12 | [Shields](#equipment-shields) |
| `data/loadouts.json` | content | yes | yes | 24 | [Named loadouts](#loadouts) |
| `data/sidearms.json` | content | no | yes | 28 | [Pilot sidearms](#sidearms) |
| `data/tsf_models.json` | mod | yes | yes | 11 | [Which machine each pilot flies; research locks on built-in machines](#machines-tsf-models) |
| `data/tsf_stats/<id>.json` | mod | yes | yes | 60 | [TSF stats: drag, armour, movement, rack mounts, extra pylon arms](#machines-tsf-stats) |
| `data/pylon_fcs.json` | mod | yes | yes | 23 | [Pylon FCS profiles: how good the auto fire control is](#machines-pylon-fcs) |
| `data/servo_strain.json` | mod | yes | yes | 13 | [Servo strain: the special sword moves' cost](#machines-servo-strain) |
| `tsf/<id>/tsf.json` | mod | no | no | 101 | [Custom TSF (tsf.json)](#machines-custom-tsf) |
| `data/beta_kinds.json` | mod | yes | yes | 250 | [BETA classes](#beta-kinds) |
| `custom_pilots/<folder>/pilot.json` | mod | no | no | 52 | [A custom pilot's settings](#custom-pilot) |
| `data/pilot_ranks.json` | mod | yes | yes | 109 | [Pilot classes and AI skill](#pilot-ranks) |
| `data/player_callsigns.json` | mod | yes | no | 4 | [The campaign character's callsign list](#player-callsigns) |
| `data/after_action.json` | content | yes | yes | 90 | [After-action: the wing without you](#after-action) |
| `data/allies.json` | content | yes | yes | 78 | [Allied ground units and TSAs](#allies) |
| `data/awards.json` | content | yes | yes | 48 | [Awards: ribbons, badges and commendations](#awards) |
| `data/custom_pilot_rig.json` | content | yes | yes | 3 | [Custom pilots' skeleton](#custom-pilot-rig) |
| `data/beta_big.json` | mod | yes | yes | 95 | [Big BETA](#beta-big) |
| `data/orbital_divers.json` | content | yes | yes | 22 | [Orbital divers (UN reinforcements)](#orbital-divers) |
| `data/pilot_moods.json` | content | yes | yes | 50 | [Pilot moods and earned traits](#pilot-moods) |
| `data/pilot_pool.json` | content | yes | yes | 158 | [Generated pilots: callsigns, voices, barks](#pilot-pool) |
| `data/pilot_roster.json` | content | yes | yes | 11 | [Roster rules](#pilot-roster) |
| `data/sortie_payout.json` | content | yes | yes | 14 | [Commissary credits a sortie pays](#sortie-payout) |
| `data/two_flight_wing.json` | content | yes | yes | 68 | [The two-flight wing and recruitment](#two-flight-wing) |
| `data/research/<file>.json` | mod | yes | no | 36 | [Research trees](#research-trees) |
| `data/cities/<city>.json` | content | yes | yes | 48 | [City street plans](#cities-city) |
| `data/depot_fort.json` | content | yes | yes | 54 | [Kamiyama depot fortifications](#depot-fort) |
| `data/drift_cavern_grid.bin` | content | no | yes | 0 | [Drift cavern floor and roof grid](#drift-cavern-grid) |
| `data/drift_cavern_kit.json` | content | yes | yes | 15 | [Drift cavern shape](#drift-cavern-kit) |
| `data/hive_drift_boxes.json` | content | yes | yes | 12 | [Hive drift gate collision boxes](#hive-drift-boxes) |
| `data/landmarks.json` | content | yes | yes | 17 | [Landmarks](#landmarks) |
| `data/missions/<id>.json` | content | partly | yes | 1875 | [The game's missions](#missions-mission) |
| `data/sorties/<type>/<stage>_<variant>.json` | content | yes | yes | 846 | [Sortie pieces (stage variants)](#sorties-piece) |
| `data/sorties/<type>/other_wing.json` | content | yes | yes | 107 | [The other flight](#sorties-other-wing) |
| `data/sorties/<type>/relief.json` | content | yes | yes | 81 | [The relief flight](#sorties-relief) |
| `data/sorties/<type>/sortie.json` | content | yes | yes | 1468 | [Sortie types](#sorties-type) |
| `data/sorties/<type>/variant.json` | content | yes | yes | 543 | [Operation hooks for a sortie type](#sorties-variant) |
| `data/sorties/strains.json` | content | yes | yes | 48 | [New BETA strains in sorties](#sorties-strains) |
| `data/sorties/zones/<zone>.json` | content | yes | yes | 322 | [Sortie role tables (per map)](#sorties-zone-roles) |
| `data/terrain.bin` | content | no | yes | 0 | [Corridor heights](#terrain-bin) |
| `data/terrain_version.json` | content | no | yes | 2 | [Terrain version](#terrain-version) |
| `data/zones/<id>.json` | content | yes | yes | 595 | [Maps (zones)](#zones-zone) |
| `data/zones/<id>_h.bin` | content | no | yes | 0 | [Map binaries (baked)](#zones-binary) |
| `data/zones/<id>_layout.json` | content | yes | yes | 264 | [Hive tunnel layouts](#zones-layout) |
| `data/zones/<id>_points.json` | content | yes | yes | 28 | [Map places (baked)](#zones-points) |
| `data/zones/<id>_spire_shape.json` | content | no | yes | 12 | [Hive spire collision shape](#zones-spire-shape) |
| `data/custom_missions/<mod_id>/<key>.json` | mod | no | yes | 69 | [OLD MISSION BUILDER plans and mission packs](#mission-builder-plan) |
| `data/custom_missions/<mod_id>/audio/<file>` | mod | no | yes | 0 | [A mission pack's own audio](#mission-pack-audio) |
| `data/operations/<id>.json` | mod | yes | no | 167 | [Game operations (CUSTOM MISSIONS)](#operations-game-operation) |
| `audio/mission_cp/<cue_id>.ogg` | content | no | no | 0 | [OLD MISSION BUILDER CP recordings](#mission-builder-cp-recordings) |
| `data/ndiv_plan_kitayama.json` | content | yes | yes | 20 | [OLD MISSION BUILDER catalogue](#mission-builder-catalogue) |
| `data/radio_lines_operations.json` | content | yes | yes | 30 | [CP's general lines for operations](#operations-radio-lines) |
| `data/mission_builder_manual.txt` | dev | no | no | 0 | [MISSION BUILDER ACADEMY manual](#mission-builder-manual) |
| `data/bark_context.json` | content | yes | yes | 25 | [Bark context rules](#bark-context) |
| `data/bed_lines.json` | content | yes | yes | 12 | [Bed scene lines](#bed-lines) |
| `data/briefing_lines.json` | content | partly | yes | 18 | [Briefing lines](#briefing-lines) |
| `data/controls_card.json` | content | yes | no | 14 | [Controls card (F1)](#controls-card) |
| `data/pa_lines.json` | content | partly | yes | 13 | [Base PA announcements](#pa-lines) |
| `data/radio_lines.json` | content | partly | yes | 103 | [Radio lines](#radio-lines) |
| `data/radio_lines_armynet.json` | content | yes | yes | 13 | [Army net takes](#radio-lines-armynet) |
| `data/radio_lines_wheel.json` | content | yes | yes | 38 | [Radio wheel](#radio-lines-wheel) |
| `data/town_voices.json` | content | yes | yes | 23 | [Town voices (evacuation)](#town-voices) |
| `data/voice_mute.json` | content | yes | yes | 2 | [v4 voice mute](#voice-mute) |
| `data/voice_sheets.json` | content | yes | yes | 31 | [Voice sheets](#voice-sheets) |
| `data/characters.json` | content | yes | yes | 32 | [Named characters (lounge chat)](#characters) |
| `data/chat_context.json` | content | yes | yes | 49 | [Chat context: voices, homes, news, topic hooks](#chat-context) |
| `data/chat_topics.json` | content | yes | yes | 10 | [Chat quick topics](#chat-topics) |
| `data/cutscenes/<id>.json` | content | yes | yes | 287 | [Cutscenes](#cutscenes) |
| `data/dossier_prompt.txt` | content | no | yes | 8 | [Dossier writing prompt](#dossier-prompt) |
| `data/dossiers/<id>.txt` | content | no | yes | 0 | [Character dossiers](#dossiers) |
| `data/intro/<scene>.json` | content | yes | yes | 34 | [Intro talks](#intro-scenes) |
| `data/intro/class_quiz.json` | content | yes | yes | 51 | [Intro class quiz](#intro-quiz) |
| `data/intro/speakers.json` | content | yes | yes | 6 | [Intro speakers](#intro-speakers) |
| `data/kurenai_heart.json` | content | yes | yes | 14 | [Kurenai's soft spot](#kurenai-heart) |
| `data/lore.json` | content | yes | yes | 10 | [Archive lore pages](#lore) |
| `data/personas.json` | content | yes | yes | 27 | [Story premade pilots](#personas) |
| `data/romance.json` | content | yes | yes | 66 | [Romance: Zero wing's lines and the rules](#romance) |
| `data/romance_gen.json` | content | yes | yes | 31 | [Romance: generated pilots](#romance-gen) |
| `data/terminal_lore.json` | content | yes | yes | 48 | [TSF-NET terminal documents](#terminal-lore) |
| `data/hairstyles.json` | mod | yes | no | 17 | [Pilot hairstyles](#lobby-hairstyles) |
| `data/pilot_motion.json` | mod | yes | no | 13 | [Pilot motion: from one clip to the next](#lobby-pilot-motion) |
| `data/prop_holds.json` | tool | yes | no | 15 | [Prop holds (a pilot's hand props)](#lobby-prop-holds) |
| `data/bedroom_catalog.json` | content | yes | yes | 64 | [Bedroom catalogue (COMMISSARY furniture and posters)](#lobby-bedroom-catalog) |
| `data/beta_bash.json` | content | yes | yes | 35 | [BETA-BASH cards](#lobby-beta-bash) |
| `data/iso_rooms/<room>.json` | content | yes | yes | 105 | [Base rooms (the iso lobby's layouts)](#lobby-iso-room) |
| `data/iso_rooms/base.json` | content | yes | yes | 11 | [Base floor plan](#lobby-iso-base) |
| `data/iso_rooms/prop_keep.json` | content | yes | yes | 7 | [Base props kept in their older look](#lobby-iso-prop-keep) |
| `data/wardrobe.json` | content | yes | no | 43 | [Wardrobe catalogue (clothing at the COMMISSARY)](#lobby-wardrobe) |
| `data/bodies/<name>.json` | dev | no | yes | 21 | [Measured pilot bodies (trial)](#lobby-bodies) |
| `data/clothing_clip/<build>.json` | dev | no | no | 9 | [Clothing clip scans (dev)](#lobby-clothing-clip) |
| `data/cosmetics.json` | dev | no | no | 29 | [Old pixel-head cosmetics (mothballed)](#lobby-cosmetics-old) |
| `data/cosmetics_atlas.json` | dev | no | no | 16 | [Old pixel-head cosmetics atlas index (mothballed)](#lobby-cosmetics-atlas) |
| `data/lounge_bpm.json` | dev | no | yes | 5 | [Lounge music tempos (unused)](#lobby-lounge-bpm) |
| `data/fp_pose_tune.json` | tool | yes | yes | 16 | [Cockpit arms tune (COCKPIT POSER)](#cockpit-fp-pose-tune) |
| `data/pose_offsets.json` | tool | yes | yes | 6 | [Pose fixes (POSE LAB)](#cockpit-pose-offsets) |
| `data/fp_gun_grip.json` | content | yes | yes | 3 | [Cockpit hands on the guns](#cockpit-fp-gun-grip) |
| `data/tsf_hand_grips.json` | content | yes | yes | 121 | [TSF finger grips on guns and shields](#cockpit-tsf-hand-grips) |
| `data/tsf_hand_poses.json` | content | yes | yes | 6 | [TSF finger poses](#cockpit-tsf-hand-poses) |
| `data/fp_body_tune.json` | dev | yes | yes | 6 | [Guns seen from the TSF's own head (trial)](#cockpit-fp-body-tune) |
| `data/master_server.json` | locked | no | yes | 4 | [Public server list address](#network-master-server) |
| `data/servers.json` | locked | no | yes | 5 | [JOIN panel default servers](#network-servers) |
| `data/cutscenes/<folder>/<name>.md` | dev | no | yes | 0 | [Cutscene script notes](#dev-cutscene-script-notes) |
| `data/cutscenes/news/script.json` | dev | no | yes | 11 | [News scripts (tool input)](#cutscene-news-script) |
| `data/cutscenes/news/subs.json` | dev | no | yes | 2 | [News subtitles (tool input)](#cutscene-news-subs) |
| `data/cutscenes/notes/<id>.json` | dev | no | yes | 12 | [Cutscene viewer notes](#cutscene-notes) |
| `data/cutscenes/trailer/script.json` | dev | no | yes | 15 | [Trailer voice script (tool input)](#cutscene-trailer-script) |
| `data/cutscenes/trailer/sfx_r5.json` | dev | no | yes | 12 | [Trailer sound list (tool output)](#cutscene-trailer-sfx) |
| `data/debug_scenes.json` | dev | partly | yes | 508 | [Debug scenes (SETTINGS > DEBUG SCENES)](#dev-debug-scenes) |
| `data/perf_baseline.json` | dev | no | yes | 10 | [FPS benchmark baseline](#dev-perf-baseline) |
| `data/regress/baseline.json` | dev | no | yes | 8 | [Regression last results](#dev-regress-baseline) |
| `data/regress/known.json` | dev | no | yes | 3 | [Regression known gaps](#dev-regress-known) |
| `data/regress/tier.json` | dev | no | yes | 13 | [Regression tier](#dev-regress-tier) |

## Mod files

<a id="mod-manifest"></a>

### The mod's manifest: `mod.json`

- **Path:** `mod.json`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** no
- **New files:** no
- **Read by:** `scripts/mods.gd:_manifest`, `scripts/mods.gd:read_manifest`, `scripts/mods.gd:create_mod`
- **Docs:** `docs/MODDING.md#what-a-mod-is`, `tools/modkit/README.txt 1`

At the root of every mod (a zip's root, or the mod's folder in mods/). It names the mod and the game version it is for. Every other file in the mod sits at the game's own path for it, without res://.

Notes:

- Every value is read as text and trimmed. A bad manifest skips the mod (SKIPPED on the MODS page, with the reason); it never stops the game.
- MODS > NEW MOD writes one for you, with README.txt and CHANGELOG.txt beside it (scripts/mods.gd:create_mod).
- A mod may not carry code (.gd, .cs, .dll, .exe, .py ... or a script inside a scene), project.godot, override.cfg, a path outside the game, or data/master_server.json / data/servers.json: the whole mod is refused (scripts/mods.gd:_scan_zip).

Example:

```json
{
  "id": "mymod",
  "name": "My Mod",
  "version": "1.0",
  "author": "you",
  "description": "One line for the MODS page.",
  "game_version": "0.7"
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `id` | `id` | required | - | The mod's id: lower case letters, digits, - and _, at most 64. A second mod with the same id is skipped. Start your new items' ids with it (mymod_rifle). |
| `name` | `string` | - | - | Shown on the MODS page. Left out: the id. Cut at 200 characters. |
| `version` | `string` | required | - | Any text ("1.0"). Shown on the MODS page and in bug and crash reports. |
| `author` | `string` | `""` | - | Who made it. Cut at 200 characters. |
| `description` | `string` | `""` | - | One line for the MODS page. Cut at 200 characters. |
| `game_version` | `string` | required | - | The game version it was made for. Each part given must match the game's ("0.7" loads on 0.7.anything, "0.6" doesn't). Another version: the mod is skipped and MODS says why. |
| `requires` | `array<id>` | `[]` | at most 32 | Since 0.7.10: the ids of the mods this one needs (one id as a word works too). They load before it whatever the MODS order; ticking it ticks them; without one of them loaded it's skipped and MODS says which. Any version of a named mod counts. Invalid ids and its own id are left out. |
| `settings` | `array<object>` | `[]` | at most 24 | Since 0.8.0: on/off switches of the mod's own on SETTINGS > MOD SETTINGS. Each {"id", "name" (40 characters), "hint" (300), "default": true or false}. What it switches on sits in `options/<id>/`, laid out like the mod itself, and goes in over the mod's own files at the next launch. One that can't be used is left out and MODS says why. |
| `missions` | `object` | `{}` | - | Since 0.8.0: {"tab": a name (20 characters), "menu": true or false}. The mod's data/operations/ missions get a tab of that name on the mission board, and with "menu" an entry on the main menu. 3 mods at once, the first in the MODS order. One that can't be used is left out and MODS says why. |

<a id="mod-patches"></a>

### Patch files (change only some keys): `patches/<mod_id>/data/<path>.json`

- **Path:** `patches/<mod_id>/data/<path>.json`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/mods.gd:_patch_setup`, `scripts/mods.gd:read_json`, `scripts/mods.gd:_merge_patch`, `scripts/mods.gd:_merge_by_id`
- **Docs:** `docs/MODDING.md#patch-files`, `tools/modkit/README.txt 5a`

A JSON Merge Patch (RFC 7386) laid on the game's `data/<path>.json` (or on a loaded mod's whole file at that path), then every other mod's patch for it in the MODS load order. Only the folder under your own mod's id is read, so patches never clash. It works on every file whose "Patchable" is yes in this reference.

Notes:

- Only .json files under data/, and only files the game (or a loaded mod) has: a new file goes in whole, at its own path.
- A patch that isn't JSON, names no file, sits outside `patches/<id>/data/`, puts __merge_by_id where there's no list or has a record with no id is skipped whole, with one "MODS: patch `<mod>` `<file>`: `<why>`: skipped" line in the log; never a crash.
- A file is patchable only where the game reads it with Mods.read_json: see each file's "Patchable" line here. "partly": some readers take the file without its patches.
- Some files key their records by id in an object (radio_lines*.json "lines"): patch those with plain keys. A list with no "id" (bark_context.json "rules", iso_rooms/base.json "rooms") can only be replaced whole.
- Multiplayer: each patch in use counts in the join key (its text, in the load order), except on Mods.LOCAL_ONLY's files.
- Never on data/master_server.json or data/servers.json (Mods.NET_LOCKED): skipped.

Example:

```json
{
  "items": {
    "__merge_by_id": [
      {
        "id": "example_range_hat",
        "price": 60
      },
      {
        "id": "hat_bucket",
        "__remove": true
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<key>` | `any` | - | - | Any key of the target file. An object merges key by key, at every level; null removes the key; anything else (a number, a word, a list) replaces the value whole. |
| `__merge_by_id` | `array<object>` | - | - | In place of a list of records that have an "id": merges each record into the one with the same id, adds a record with a new id at the end. Must be the only key in its object. Works at the top of a file that is a list, or at any key that holds one. |
| `__merge_by_id[].id` | `string` or `number` | required | - | Which record to change, add or remove (a word or a number, the same type as the file's). |
| `__merge_by_id[].__remove` | `bool` | `false` | - | true: take the record with this id out. |

## Equipment

<a id="equipment-guns"></a>

### Hand guns: `data/equipment/guns/<id>.json`

- **Path:** `data/equipment/guns/<id>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/equipment.gd:_calibre`, `scripts/equipment.gd:_common`, `scripts/equipment.gd:_drag`, `scripts/equipment.gd:_gun`, `scripts/equipment.gd:_gun_stats`, `scripts/equipment.gd:_load`, `scripts/equipment.gd:_lock`, `scripts/equipment.gd:_pylon`, `scripts/fp_arms.gd:_ready`, `scripts/livery.gd:normalize`, `scripts/loadout_editor.gd:hand_items`, `scripts/loadout_editor.gd:pylon_items`, `scripts/main_net.gd:_connect_net`, `scripts/mech_model.gd:_init`, `scripts/mech_model_arms.gd:_reload_pose`, `scripts/mech_v3.gd:dress_pylon_gun`, `scripts/missile_lock.gd:parse`, `scripts/projectile_kind.gd:parse`, `scripts/research.gd:item_locked`, `scripts/tsf_stats.gd:load_drag`, `scripts/weapon_meshes.gd:_pts`, `scripts/weapon_meshes.gd:equip_gun`, `scripts/weapon_meshes.gd:two_handed`, `scripts/weapons.gd:_pylon_mod_entry`, `scripts/weapons.gd:_shoot`, `scripts/weapons.gd:rack_ok`, `scripts/weapons.gd:set_loadout`, `scripts/wingman_core.gd:_fit_rifle`, `scripts/zoom_view.gd:scope_levels`
- **Docs:** `docs/MODDING.md#adding-equipment`, `docs/MODDING.md#a-guns-projectile`, `docs/MODDING.md#patch-files`, `tools/modkit/README.txt 4d`, `tools/modkit/README.txt 4f`, `tools/modkit/README.txt 5d`, `mods_example/example_equipment/README.txt`, `mods_example/example_patch/README.txt`, `docs/MODDING.md#missiles-arm-lock-on-and-salvo`

One hand gun the hangar offers; the file name is its id. The game's own guns (type87v3, amws21, t87s, amws21s) are files like this: a new file adds a gun, a file at a built-in's path replaces it, a patch file changes some of its keys.

Notes:

- The file name is the gun's id: 1-40 characters, a-z 0-9 - and _ only (lower-cased); the hangar and livery codes use it.
- Checked at load (scripts/equipment.gd): a number out of range goes to the nearest, a wrong type is left out, each with an EQUIPMENT: line in the log. The gun is skipped (EQUIPMENT: skipped `<path>`: `<why>`) with no name, a model that isn't an existing res:// path, points that aren't an object, a position point that isn't [x, y, z] within 50, or one of muzzle / port / mag / grip missing.
- Unknown top-level keys are ignored silently; an unknown stats or projectile key is logged and left out. A gun has no albedo key: its look is the texture baked in its model (a model without one keeps its own material and gets no barrel glow).
- Stats left out: the AC Type 87's (36 mm entry of the STRIKER loadout); a two-handed gun's: the Type 87 Support's (dmg 2.5, speed 1400, spread 0.0025, bloom 30 / 2, modes AUTO SEMI). On a pylon a stat left out is the AC Type 87-P's (rate 18, dmg 1.5, spread 0.006) and with no mag it uses the 87-P's drum (weapons.gd:_pylon_mod_entry).
- The AI wing uses the gun's stats (Wingman.rgun) but always fires the game's round. The simulator's bout, THE TSF FIGHT and the paint match fire one plain round a shot (no pellets, no projectile).
- A gun with a projectile block that is more than a plain round (any kind but round, pierce, a model, or gravity not 1) flies in ProjectilePass: rounds and shells live 4 s, caps 200 in flight, 12 own missiles, 24 beams drawn, 48 models.
- Patch files work: Equipment._load reads every file with Mods.read_json. A modded gun's text (and its res:// sound files) is in the multiplayer join key (Equipment.wire); a patch on a built-in counts through Mods.patch_lines.
- Missile launchers (projectile kind missile) share one fire control, MissileLock (scripts/missile_lock.gd): hold the trigger's key to arm (a dashed circle, projectile.lock_cone wide, out to projectile.lock_range), targets lock one at a time over lock.time_s, let go to fire one missile a lock. A tap with nothing locked fires as before. The "lock" block sits at the top of the file beside "projectile", not inside it; it is read only when projectile.kind is missile.
- Checked at load, never a crash: an unknown lock key or a wrong type is left out, a number out of range goes to the nearest (max_locks and per_target rounded), a line each (EQUIPMENT: ... lock ...). --equipment-check prints the seeker as read.

Example:

```json
{
  "stats": {
    "dmg": 1.8
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `name` | `string` | required | - | The gun's name in the hangar and on the HUD, shown in capitals, 32 characters at most. |
| `about` | `string` | `""` | - | One line about it in the hangar, 120 characters at most. |
| `order` | `number` | `100` | -1000 to 1000 | Its place in the registry's own order (--equipment-check), lower first; the game's own guns always come before a mod's. The hangar's picker lists by name (0.7.10). |
| `requires_tech` | `id` | `""` | - | A research node id (or one of a node's unlocks): the hangar hides the gun until it's researched; the AC Type 87 can't be locked. |
| `picker` | `string` | `""` | one of `one_handed`, `two_handed`, `blade`, `shield`, `other` | Its tab in the hangar's equipment picker (0.7.10). Left out: ONE-HANDED, or TWO-HANDED for a gun with "two_hand". Any other word is left out (a line in the log). |
| `issued` | `bool` | `true` | - | false: not offered in the hangar, and a machine that names it in a hand gets the AC Type 87 instead. |
| `model` | `res_path` | required | - | The gun's model, a res:// scene (.glb or .tscn) in the game or the mod; its first mesh is drawn, palm at the origin, barrel along -Z. |
| `normal_map` | `res_path` | `""` | - | A normal map laid on the model (only on a model with a baked texture). |
| `rm_map` | `res_path` | `""` | - | A roughness and metal map laid on the model (only on a model with a baked texture). |
| `heat` | `object` | `{}` | - | Where the barrel glows when it's hot (only on a model with a baked texture). |
| `heat.barrel_z` | `array<number>` | - | -50 to 50 | [from, to]: the stretch of the barrel along Z (m, the gun's frame) that glows. |
| `heat.bore_y` | `number` | `0` | -50 to 50 | Height of the bore line that glows, m. |
| `heat.bore_r` | `number` | `0.3` | 0 to 5 | Radius of the glow round the bore, m. |
| `points` | `object` | required | - | Where things are on the gun, metres in its own frame (palm at the origin, barrel along -Z); a bad point skips the whole gun. |
| `points.muzzle` | `vec3` | required | -50 to 50 | Where rounds, the flash and the smoke leave. |
| `points.port` | `vec3` | required | -50 to 50 | Where spent cases are thrown out (the gun's right side). |
| `points.mag` | `vec3` | required | -50 to 50 | The magazine's middle (reloads, the hip racks). |
| `points.grip` | `vec3` | required | -50 to 50 | The grip's top centre: the TSF's fingers close round it. |
| `points.mesh_pos` | `vec3` | `[0, 0, 0]` | -50 to 50 | Moves the whole gun in the fist, m. |
| `points.mag_size` | `vec3` | `[0.42, 0.95, 0.52]` | -50 to 50 | The magazine's size, m: the box on the hip racks and the one dropped on a reload. |
| `points.muzzle2` | `vec3` | - | -50 to 50 | A second barrel's mouth: gives the gun the 120 mm on G; left out, no 120 mm. |
| `points.two_hand` | `bool` | `false` | - | true: one gun carried in both hands like the Type 87 Support (long-gun stats, AUTO and SEMI, a scope on RMB). |
| `points.two_support` | `vec3` | `[0, 0.95, -2.5]` | -50 to 50 | Two-handed: where the left hand holds under the gun. |
| `points.two_palm` | `vec3` | `[0, 0.3, -2.0]` | -50 to 50 | Two-handed: where the left palm meets the gun's underside. |
| `points.two_butt` | `vec3` | `[0, 1.0, 5.6]` | -50 to 50 | Two-handed: the middle of the butt, put where the Type 87 Support's is, so it moves the whole hold (x not used). |
| `points.rake` | `number` | `0` | -1.5 to 1.5 | Radians the grip leans back (the fingers follow it). |
| `points.wrist` | `number` | `0` | -90 to 90 | Degrees the forearm tips up toward the hand while aiming, so a long stock rides over it. |
| `points.reload_pitch` | `number` | `-62` | -90 to 90 | Degrees the gun tips for a reload: -62 muzzle down; a magazine on top about 55. |
| `points.reload_roll` | `number` | `0` | -3.2 to 3.2 | Extra roll for a reload, radians. |
| `stats` | `object` | `{}` | - | The gun's numbers; give only those you change, the rest are the AC Type 87's (two-handed: the Type 87 Support's). |
| `stats.rate` | `number` | `18` | 0.5 to 40 | Rounds a second; lowered so pellets x rate is 40 at most. |
| `stats.dmg` | `number` | `1.5` | 0.1 to 50 | Damage of each projectile (two-handed gun: 2.5 when left out). |
| `stats.spread` | `number` | `0.004` | 0 to 0.05 | Cone of a single aimed round, radians (two-handed gun: 0.0025 on AUTO). |
| `stats.mag` | `int` | `2000` | 10 to 5000 | Rounds in a magazine. |
| `stats.pellets` | `int` | `1` | 1 to 18 | Projectiles in each shot (a shotgun); a shot uses one round and dmg is each pellet's. |
| `stats.speed` | `number` | `1100` | 200 to 1600 | How fast the round flies, m/s (two-handed gun: 1400). |
| `stats.pen` | `number` | `0` | 0 to 1 | Armour piercing: above 0 the round goes on through what it hits, its damage x the energy left. |
| `stats.reload` | `number` | `2.8` | 0.8 to 18 | Seconds to change a magazine. |
| `stats.spares` | `int` | `1` | 0 to 3 | Spare magazines on each hip (one gun in hand uses both hips'). |
| `stats.sway` | `number` | `0` | 0 to 3 | Degrees the aim wanders slowly (about a third of it standing or walking). |
| `stats.kick` | `number` | `1` | 0 to 6 | x how hard each shot kicks the view and the arm (never the aim). |
| `stats.bloom_rounds` | `number` | `24` | 1 to 300 | Rounds of held fire until the cone is at its widest (two-handed gun: 30). |
| `stats.bloom` | `number` | `4` | 1 to 15 | How wide the cone gets at full bloom, x spread (two-handed gun: 2). |
| `modes` | `array<string>` | `["AUTO", "SEMI", "BURST"]` | one of `AUTO`, `SEMI`, `BURST` | The fire selector's positions (a two-handed gun's default: AUTO and SEMI). |
| `scope` | `array<number>` | `[5, 10, 20, 30]` | 2 to 30 | Two-handed guns only: 1 to 4 zoom levels the scope steps through (x). |
| `sounds` | `object` | `{}` | - | The gun's own sounds; one left out keeps the game's. |
| `sounds.fire` | `string` | - | - | Each shot's sound: a game sound name from audio/sfx (no _1) or a res:// .ogg, .wav or .mp3 (4 MB at most). |
| `sounds.reload` | `string` | - | - | Plays once as a reload starts, in place of the game's reload sounds; same rules as fire. |
| `calibre` | `number` or `string` | - | - | The calibre on the LORE HUD's weapon row: millimetres over 0 and under 1000 (57 shows 57mm) or up to 8 letters; left out, read from the name, else 36mm. |
| `drag` | `number` | `0` | 0 to 0.3 | What carrying it adds to the machine's air drag, 0.04 = 4 % more (a two-handed gun counts once). |
| `pylon` | `object` | - | - | Lets the gun ride a back pylon in the AC Type 87-P's place (the hangar's LEFT / RIGHT PYLON), firing with its own stats, sounds and projectile. |
| `pylon.ok` | `bool` | `false` | - | Must be true, or the pylon block is ignored. |
| `pylon.offset` | `vec3` | `[0, 0, 0]` | -50 to 50 | Moves the model on the pylon, in its own units (as points). |
| `pylon.rot` | `vec3` | `[0, 0, 0]` | -360 to 360 | Turns the model on the pylon, degrees (x, y, z). |
| `pylon.scale` | `number` | `1` | 0.1 to 5 | x the model's size on the pylon. |
| `pylon_rack` | `bool` | `false` | - | The AC Type 87's own: the PYLON HOLSTER may put the gun up onto an empty pylon, where it shows and fires as the 87-P; leave it out on a mod's gun. |
| `projectile` | `object` | - | - | What the gun fires if not the game's own round: a shell, a beam, a missile, or a round with its own fall, pierce, tracer or model. |
| `projectile.kind` | `string` | `"round"` | one of `round`, `explosive`, `beam`, `missile` | round: a traced round; explosive: bursts where it lands; beam: an instant line; missile: a rocket that homes on a target. |
| `projectile.speed` | `number` | - | 30 to 1600 | Round and explosive: m/s, over stats.speed (left out: the gun's); missile: its top speed, at most 600 (default 250). |
| `projectile.gravity` | `number` | `1` | 0 to 3 | x the fall the game's rounds have; 0 flies straight. |
| `projectile.pierce` | `int` | `0` | 0 to 20 | BETA it goes on through, each struck in full, before it stops (or bursts). |
| `projectile.radius` | `number` | `8` | 1 to 60 | Kind explosive and missile: the burst's radius, m. |
| `projectile.damage` | `number` | `10` | 0 to 500 | Kind explosive and missile: the burst's damage at its middle; a direct hit also does stats.dmg. |
| `projectile.falloff` | `number` | `0.5` | 0 to 1 | Kind explosive and missile: the share of the burst's damage lost by its edge. |
| `projectile.range` | `number` | `800` | 50 to 1600 | Kind beam: its length, m; it stops at the ground, a building or the first BETA unless it pierces. |
| `projectile.width` | `number` | `1` | 0.1 to 6 | Kind beam: its width, m. |
| `projectile.turn` | `number` | `120` | 10 to 720 | Kind missile: degrees a second it can turn. |
| `projectile.accel` | `number` | `200` | 10 to 1000 | Kind missile: m/s2 it speeds up by, to its top speed. |
| `projectile.fuel` | `number` | `5` | 0.5 to 20 | Kind missile: seconds of motor; then it coasts and falls 3 s more. |
| `projectile.arm` | `number` | `30` | 0 to 500 | Kind missile: metres flown before it can burst; a hit before that breaks it up with no burst. |
| `projectile.lock_range` | `number` | `1500` | 100 to 3000 | Kind missile: how far the seeker looks for targets and holds its locks, m. |
| `projectile.lock_cone` | `number` | `10` | 1 to 45 | Kind missile: degrees off the reticle the seeker looks; the HUD's dashed seeker circle is this wide. |
| `projectile.launch_speed` | `number` | `40` | 10 to 200 | Kind missile: m/s off the rail. |
| `projectile.smoke` | `bool` | `true` | - | Kind missile: a smoke trail behind it. |
| `projectile.tracer` | `object` | - | - | The streak drawn behind it (a beam's colour and width too). |
| `projectile.tracer.color` | `array<number>` or `string` | - | 0 to 1 | [r, g, b] or [r, g, b, a] from 0 to 1, or "#rrggbb"; left out, the game's colour. |
| `projectile.tracer.width` | `number` | `1` | 0.2 to 5 | x the streak's width. |
| `projectile.tracer.length` | `number` | `1` | 0.2 to 10 | x the streak's length. |
| `projectile.model` | `res_path` | `""` | - | A res:// mesh, or a scene with one, drawn on the projectile, its nose along -Z. |
| `projectile.model_scale` | `number` | `1` | 0.05 to 10 | x the projectile model's size. |
| `lock` | `object` | `{}` | - | The gun's seeker (kind missile only): how it locks on. Left out: every default. |
| `lock.time_s` | `number` | `0.4` | 0.05 to 5 | Seconds for each lock. |
| `lock.max_locks` | `int` | `0` | 0 to 12 | Most locks at once; 0: the rounds loaded (12 at most). |
| `lock.per_target` | `int` | `2` | 1 to 12 | Most locks on one target, when there are fewer targets than locks. |
| `lock.drop_s` | `number` | `0.5` | 0 to 3 | Seconds a locked target may stay out of the circle or the range before its lock drops. |
| `lock.tones` | `bool` | `true` | - | false: no lock tones for this launcher. |
| `lock.priority` | `array<string>` | `["tsf", "destroyer", "grappler", "laser", "tank", "warrior"]` | one of `tsf`, `destroyer`, `grappler`, `laser`, `tank`, `warrior` | Which targets lock first, by class (tsf: a PvP rival; warrior: Soldier-class); the nearest first within a class. A class left out goes after those named, in the default order. |

<a id="equipment-racks"></a>

### Pauldron missile racks: `data/equipment/racks/<id>.json`

- **Path:** `data/equipment/racks/<id>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/equipment.gd:_common`, `scripts/equipment.gd:_load`, `scripts/equipment.gd:_lock`, `scripts/equipment.gd:_rack`, `scripts/livery.gd:normalize`, `scripts/loadout_editor.gd`, `scripts/missile_lock.gd:parse`, `scripts/pauldron_rack.gd:_fire_one`, `scripts/pauldron_rack.gd:fit_model`, `scripts/pauldron_rack.gd:make`, `scripts/projectile_kind.gd:parse`, `scripts/projectile_pass.gd:_pk_of`, `scripts/research.gd:refit`
- **Docs:** `docs/MODDING.md#pauldron-racks`, `tools/modkit/README.txt 5d`, `mods_example/example_equipment/README.txt`, `docs/MODDING.md#missiles-arm-lock-on-and-salvo`

A shoulder (pauldron) missile or rocket rack; the file name is its id. The game ships none: a mod adds them, and a machine shows the PAULDRON RACKS slot only once its data declares "pauldron_mounts" (`data/tsf_stats/<id>.json` or a custom TSF's tsf.json).

Notes:

- The file name is the rack's id: 1-40 characters, a-z 0-9 - and _ only. The game's own data/equipment/racks/ is empty.
- Skipped (EQUIPMENT: skipped `<path>`: `<why>`) with no name, a model that isn't an existing res:// path, or a projectile whose kind isn't missile or explosive. A bad muzzle falls back to the model's origin, logged.
- Fired with the RACK SALVO key (default `), at the BETA under the reticle, else the nearest in the seeker's cone; the racks refill only in a RELOADING FRAME's bay. Where the racks hang is the machine's "pauldron_mounts" (TSF stats), not this file.
- Visible missiles: name the model's nodes Missile1 .. `Missile<missiles>` in firing order; each leaves from its own place and hides as it goes (the player's machine; others' stay loaded).
- Patch files work (Mods.read_json), on a rack another mod adds. A modded rack's text is in the multiplayer join key (Equipment.wire).
- Missile launchers (projectile kind missile) share one fire control, MissileLock (scripts/missile_lock.gd): hold the RACK SALVO's key to arm (a dashed circle, projectile.lock_cone wide, out to projectile.lock_range), targets lock one at a time over lock.time_s, let go to fire one missile a lock. A tap with nothing locked fires as before. The "lock" block sits at the top of the file beside "projectile", not inside it; it is read only when projectile.kind is missile.
- Checked at load, never a crash: an unknown lock key or a wrong type is left out, a number out of range goes to the nearest (max_locks and per_target rounded), a line each (EQUIPMENT: ... lock ...). --equipment-check prints the seeker as read.

Example:

```json
{
  "name": "MSL RACK x4",
  "model": "res://mod_assets/my_mod/my_rack.tscn",
  "missiles": 4,
  "salvo": 2,
  "projectile": {
    "kind": "missile",
    "radius": 8,
    "damage": 10
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `name` | `string` | required | - | The rack's name in the hangar, shown in capitals, 32 characters at most. |
| `about` | `string` | `""` | - | One line about it in the hangar, 120 characters at most. |
| `order` | `number` | `100` | -1000 to 1000 | Its place in the registry's own order (--equipment-check), lower first. The hangar's picker lists by name (0.7.10). |
| `requires_tech` | `id` | `""` | - | A research node id (or one of a node's unlocks): hidden in the hangar until researched; a locked rack is taken off. |
| `picker` | `string` | `""` | one of `one_handed`, `two_handed`, `blade`, `shield`, `other` | Its tab in the hangar's equipment picker (0.7.10). Left out: OTHER. Any other word is left out (a line in the log). |
| `issued` | `bool` | `true` | - | false: not offered in the hangar. |
| `model` | `res_path` | required | - | The rack's model, a res:// scene or mesh; missiles leave along its -Z. Nodes named Missile1 .. `Missile<missiles>` are its visible missiles. |
| `missiles` | `int` | `4` | 1 to 24 | Missiles on each rack (two shoulders: twice that in all). |
| `salvo` | `int` | `2` | 1 to 24 | Missiles fired at one press of the RACK SALVO key; a missile rack fires max(salvo, its locks) at the locks when the key is let go, as far as its missiles go. |
| `salvo_gap` | `number` | `0.25` | 0.05 to 2 | Seconds between the missiles of a salvo (and between missiles fired at the locks). |
| `muzzle` | `vec3` | `[0, 0, 0]` | -50 to 50 | Where missiles leave, m in the model's frame (a visible MissileN leaves from its own place instead). |
| `drag` | `number` | `0` | 0 to 0.3 | What carrying the rack adds to the machine's drag in the AIR DRAG trial, a share (0.05 = 5 % more), counted once like a gun's. |
| `projectile` | `object` | `{"kind": "missile"}` | - | What the rack fires: a homing missile or unguided rockets; any other kind skips the rack. |
| `projectile.kind` | `string` | `"missile"` | one of `missile`, `explosive` | missile: homes on what the reticle finds; explosive: rockets that fly straight off the rack and burst. |
| `projectile.speed` | `number` | `250` | 30 to 1600 | Missile: its top speed, m/s, at most 600; rockets: their speed, m/s. |
| `projectile.gravity` | `number` | `1` | 0 to 3 | x the fall the game's rounds have; 0 flies straight. |
| `projectile.pierce` | `int` | `0` | 0 to 20 | BETA it goes on through before it bursts. |
| `projectile.radius` | `number` | `8` | 1 to 60 | The burst's radius, m. |
| `projectile.damage` | `number` | `10` | 0 to 500 | The burst's damage at its middle; a rack's missiles and rockets do no direct-hit damage, only the burst. |
| `projectile.falloff` | `number` | `0.5` | 0 to 1 | The share of the burst's damage lost by its edge. |
| `projectile.range` | `number` | `800` | 50 to 1600 | A beam's: read, but a rack never fires a beam (no effect). |
| `projectile.width` | `number` | `1` | 0.1 to 6 | A beam's: read, but a rack never fires a beam (no effect). |
| `projectile.turn` | `number` | `120` | 10 to 720 | Kind missile: degrees a second it can turn. |
| `projectile.accel` | `number` | `200` | 10 to 1000 | Kind missile: m/s2 it speeds up by, to its top speed. |
| `projectile.fuel` | `number` | `5` | 0.5 to 20 | Kind missile: seconds of motor; then it coasts and falls 3 s more. |
| `projectile.arm` | `number` | `30` | 0 to 500 | Kind missile: metres flown before it can burst; a hit before that breaks it up with no burst. |
| `projectile.lock_range` | `number` | `1500` | 100 to 3000 | Kind missile: how far the seeker looks for targets and holds its locks, m. |
| `projectile.lock_cone` | `number` | `10` | 1 to 45 | Kind missile: degrees off the reticle the seeker looks; the HUD's dashed seeker circle is this wide. |
| `projectile.launch_speed` | `number` | `40` | 10 to 200 | Kind missile: m/s off the rail. |
| `projectile.smoke` | `bool` | `true` | - | Kind missile: a smoke trail behind it. |
| `projectile.tracer` | `object` | - | - | The streak drawn behind it. |
| `projectile.tracer.color` | `array<number>` or `string` | - | 0 to 1 | [r, g, b] or [r, g, b, a] from 0 to 1, or "#rrggbb"; left out, the game's colour. |
| `projectile.tracer.width` | `number` | `1` | 0.2 to 5 | x the streak's width. |
| `projectile.tracer.length` | `number` | `1` | 0.2 to 10 | x the streak's length. |
| `projectile.model` | `res_path` | `""` | - | A res:// mesh, or a scene with one, drawn on each missile, its nose along -Z. |
| `projectile.model_scale` | `number` | `1` | 0.05 to 10 | x the missile model's size. |
| `lock` | `object` | `{}` | - | The rack's seeker (kind missile only): how it locks on. Left out: every default. |
| `lock.time_s` | `number` | `0.4` | 0.05 to 5 | Seconds for each lock. |
| `lock.max_locks` | `int` | `0` | 0 to 12 | Most locks at once; 0: the rack's salvo (12 at most). |
| `lock.per_target` | `int` | `2` | 1 to 12 | Most locks on one target, when there are fewer targets than locks. |
| `lock.drop_s` | `number` | `0.5` | 0 to 3 | Seconds a locked target may stay out of the circle or the range before its lock drops. |
| `lock.tones` | `bool` | `true` | - | false: no lock tones for this launcher. |
| `lock.priority` | `array<string>` | `["tsf", "destroyer", "grappler", "laser", "tank", "warrior"]` | one of `tsf`, `destroyer`, `grappler`, `laser`, `tank`, `warrior` | Which targets lock first, by class (tsf: a PvP rival; warrior: Soldier-class); the nearest first within a class. A class left out goes after those named, in the default order. |

<a id="equipment-shields"></a>

### Shields: `data/equipment/shields/<id>.json`

- **Path:** `data/equipment/shields/<id>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/equipment.gd:_load`, `scripts/equipment.gd:_common`, `scripts/equipment.gd:_shield`, `scripts/mech_v3.gd:_shield_mesh`, `scripts/mech_v3.gd:shield_name`, `scripts/shield_block.gd:edged`, `scripts/shield_block.gd:plates_of`, `scripts/mech_model_arms.gd:_shield_lift`, `scripts/tsf_stats.gd:load_drag`, `scripts/loadout_editor.gd:item_about`, `scripts/research.gd:item_locked`, `scripts/livery.gd:normalize`
- **Docs:** `docs/MODDING.md#adding-equipment`, `tools/modkit/README.txt 4d`, `mods_example/example_equipment/README.txt`

One shield the hangar offers; the file name is its id. The game's Type-92 (t92) and Jian (jian) are files like this. Built in the Type-92's frame: the handle where the Type-92's is.

Notes:

- The file name is the shield's id: 1-40 characters, a-z 0-9 - and _ only.
- Skipped (EQUIPMENT: skipped `<path>`: `<why>`) with no name, a model or albedo that isn't an existing res:// path, or a style other than plates / edged. Numbers out of range go to the nearest.
- A model with no mesh in it shows no shield (a line in the log), never a crash.
- Patch files work (Mods.read_json). A modded shield's text is in the multiplayer join key (Equipment.wire).

Example:

```json
{
  "name": "TYPE-92 KAI",
  "model": "res://assets/tsf/k89/k89_shield_tex.glb",
  "albedo": "res://assets/tsf/k89/k89_shield_albedo.png",
  "style": "plates",
  "plates": 9
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `name` | `string` | required | - | The shield's name in the hangar and on the HUD, shown in capitals, 32 characters at most. |
| `about` | `string` | `""` | - | One line about it in the hangar, 120 characters at most. |
| `order` | `number` | `100` | -1000 to 1000 | Its place in the registry's own order (--equipment-check), lower first; the game's own shields always come before a mod's. The hangar's picker lists by name (0.7.10). |
| `requires_tech` | `id` | `""` | - | A research node id (or one of a node's unlocks): hidden in the hangar until researched; the Type-92 can't be locked. |
| `picker` | `string` | `""` | one of `one_handed`, `two_handed`, `blade`, `shield`, `other` | Its tab in the hangar's equipment picker (0.7.10). Left out: SHIELD. Any other word is left out (a line in the log). |
| `issued` | `bool` | `true` | - | false: not offered in the hangar. |
| `model` | `res_path` | required | - | The shield's model, a res:// scene in the game or the mod; its first mesh is drawn. |
| `albedo` | `res_path` | required | - | Its painted map (a res:// texture); the machine's colours go over it. |
| `style` | `string` | `"plates"` | one of `plates`, `edged` | plates: reactive plates fire when a block would break (the Type-92); edged: the bash cuts, blade first (the Jian). Any other word skips the shield. |
| `plates` | `int` | `7` | 0 to 20 | Style plates only: reactive plate charges a fresh shield has. |
| `block_lift` | `number` | `0` | -3 to 3 | Metres the block pose raises the shield (the Jian: 1.4). |
| `drag` | `number` | `0` | 0 to 0.3 | What carrying it adds to the machine's air drag, 0.04 = 4 % more. |

<a id="loadouts"></a>

### Named loadouts: `data/loadouts.json`

- **Path:** `data/loadouts.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/livery.gd:loadouts`, `scripts/livery.gd:loadout`, `scripts/livery.gd:with_loadout`, `scripts/livery.gd:loadout_of`, `scripts/livery.gd:wing_loadout`, `scripts/livery.gd:apply_loadout`, `scripts/livery.gd:normalize`, `scripts/training.gd:fit_for`, `scripts/sim_bout.gd:fit_for`, `scripts/main_core.gd:_sim_fit`, `scripts/weapon_meshes.gd:player_type`

Named weapon fits (GUN SWEEPER, STORM VANGUARD, the cadets', the wing's...) that missions, stories, the simulator and the AI wing put on a machine by key. Changing one changes every machine that flies it; "wing_loadouts" picks the AI wingmates' fits by their place in the flight.

Notes:

- Read with Mods.read_json, so a patch file can change one loadout's keys; the file is an object, so __merge_by_id doesn't apply.
- Livery.with_loadout passes only pylons / pintle, shield, shield_side, hand_sword, hands and rifle / rifle_l / rifle_r: shield_kind, rack, pylon_guns or hand_empty in an entry do nothing.
- The simulator's fits (Training.fit_for, SimBout.fit_for: sim_shield, sim_sword, the programmes' fits) use only pylons, shield, shield_side (default left), hand_sword and rifle.
- Loadout keys are named by missions ("slot_loadouts"), stories ("loadout", "player_loadout"), the other flight ("loadouts") and PilotGen.MERC_LOADOUT (merc_ace): renaming a key breaks them. The hangar doesn't read this file.

Example:

```json
{
  "gun_sweeper": {
    "pylons": "ac57"
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `order` | `array<string>` | `[]` | - | Loadout keys a machine's fit is matched against to name it (log lines only). |
| `wing_loadouts` | `object` | - | - | An AI wingmate's fit by its place in the flight, when nothing else names one. |
| `wing_loadouts._<comment>` | `any` | - | - | A comment: not read. |
| `wing_loadouts.<pos>` | `id` | - | - | `<pos>` is 1 (the lead) to 4 (the other flight's slots 21-24 too): the loadout key that AI pilot flies. |
| `<loadout>` | `object` | - | - | One named fit; its key is what missions, stories and wing_loadouts name. |
| `<loadout>.name` | `string` | - | - | Not read by the game (a note). |
| `<loadout>.name_ja` | `string` | - | - | Not read by the game (a note). |
| `<loadout>.guns` | `string` | - | - | Not read by the game (a note). |
| `<loadout>.about` | `string` | - | - | Not read by the game (a note). |
| `<loadout>.pylons` | `string` | `"t87"` | one of `t87`, `t87sword`, `ac57`, `ac57sword`, `ac57one`, `empty`, `dualsword`, `t87_none`, `sword_t87`, `sword_none`, `none_t87`, `bare` | What rides the two shoulder pylons (t87: an AC Type 87-P each; ac57: 57 mm autocannons; t87sword: 87-P left, Type-79 right; bare: nothing); another word gives t87. |
| `<loadout>.pintle` | `string` | `"t87"` | - | Older name for pylons, used when pylons is left out. |
| `<loadout>.shield` | `bool` | `false` | - | true: a shield on one arm in place of that hand's gun. |
| `<loadout>.shield_side` | `string` | `"right"` | one of `left`, `right` | Which arm carries the shield (the simulator's fits: left when left out). |
| `<loadout>.hand_sword` | `string` | `"none"` | one of `none`, `right`, `left`, `both`, `two` | A Type-79 sword in the hand from the launch: right / left hand, both (one each), or two (right hand, held in both). |
| `<loadout>.hands` | `object` | - | - | Per hand instead of shield / hand_sword (wins over hand_sword). |
| `<loadout>.hands.left` | `string` | `"gun"` | one of `gun`, `shield`, `sword`, `empty`, `none` | What the left hand carries (empty / none: nothing). |
| `<loadout>.hands.right` | `string` | `"gun"` | one of `gun`, `shield`, `sword`, `empty`, `none` | What the right hand carries (empty / none: nothing). |
| `<loadout>.hands.l` | `string` | `"gun"` | one of `gun`, `shield`, `sword`, `empty`, `none` | Short for hands.left. |
| `<loadout>.hands.r` | `string` | `"gun"` | one of `gun`, `shield`, `sword`, `empty`, `none` | Short for hands.right. |
| `<loadout>.hands.grip` | `string` | `"one"` | one of `one`, `two` | two: a right-hand sword held in both hands (not with a shield). |
| `<loadout>.rifle` | `id` | `"type87v3"` | - | The hand gun (a gun id from data/equipment/guns) in both hands; one not issued gives the AC Type 87. |
| `<loadout>.rifle_l` | `id` | - | - | The left hand's own gun, when it differs from rifle (both one-handed). |
| `<loadout>.rifle_r` | `id` | - | - | The right hand's gun (the same as rifle). |

<a id="sidearms"></a>

### Pilot sidearms: `data/sidearms.json`

- **Path:** `data/sidearms.json`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/sidearm.gd:catalogue`, `scripts/sidearm.gd:item`, `scripts/sidearm.gd:default_id`, `scripts/sidearm.gd:owned`, `scripts/sidearm.gd:listings`, `scripts/sidearm.gd:take`, `scripts/sidearm.gd:_arm`, `scripts/sidearm.gd:_model`, `scripts/sidearm.gd:reload`, `scripts/sidearm.gd:fire`, `scripts/sidearm.gd:_strike`, `scripts/sidearm.gd:_on_hit_request`, `scripts/sidearm.gd:_view_tick`, `scripts/sidearm.gd:_build_view`, `scripts/sidearm.gd:_draw_hud`, `scripts/iso_quarters.gd`

The handguns a pilot can carry on foot (out of the machine): the issued one and those bought at the COMMISSARY's EQUIPMENT tab. Changing a gun's numbers changes how it fires and what it does to Soldier-class BETA.

Notes:

- Read raw (JSON.parse_string), not through Mods.read_json: patch files are ignored; a mod must replace the whole file.
- No checks or clamps: a missing id or name, or a muzzle without 3 numbers, can break the commissary or the sidearm.
- Multiplayer: the host gives a guest's hit its stun by matching the round's dmg against this list, so give each sidearm its own dmg. Other players hear a fixed ar_single shot, not "sound".
- Models are .res meshes under assets/sidearms/ (tools/sidearm_meshes.gd); a mod can add its own there.

Example:

```json
{
  "default": "p9",
  "items": [
    {
      "id": "p9",
      "name": "9 mm PISTOL",
      "price": 0,
      "model": "pistol2",
      "dmg": 0.015,
      "mag": 9,
      "spares": 2
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `default` | `id` | `""` | - | The id of every pilot's issued sidearm, carried when the account's pick isn't owned; left out, no sidearm. |
| `items` | `array<object>` | `[]` | - | Every sidearm, in the commissary's order. |
| `items[].id` | `id` | required | - | The sidearm's id: the account's pick and its commissary unlock (`arm:<id>`). |
| `items[].name` | `string` | required | - | Its name in the commissary and on the HUD. |
| `items[].price` | `int` | `0` | - | Commissary credits to buy it; 0 or less, every pilot owns it. |
| `items[].desc` | `string` | `""` | - | The commissary's line about it. |
| `items[].model` | `string` | `""` | - | Its mesh: `assets/sidearms/<model>.res`; a missing one draws no gun. |
| `items[].fit` | `object` | - | - | A head item's own fit, used with its model in place of (and over, key by key) the hat_fits.json entry. Needs scale, up, fwd and pitch from here or from that entry, or the hat is left out. |
| `items[].fit.scale` | `number` | - | - | The hat's size on the reference head (the built-in hats are about 0.3 to 0.4). |
| `items[].fit.sy` | `number` | `1.0` | - | Extra height multiplier on top of scale (1 = as modelled). |
| `items[].fit.up` | `number` | - | - | Metres up from the hat layer's brow; negative sits lower. |
| `items[].fit.fwd` | `number` | - | - | Metres forward (negative: back) from the hat layer's brow. |
| `items[].fit.pitch` | `number` | - | - | Degrees the hat is tilted back (about 10 to 25 for the built-in hats). |
| `items[].muzzle` | `vec3` | `[0.0, 0.1, 0.19]` | - | Where the muzzle flash shows, m in the model's frame (+Z out of the barrel). |
| `items[].dmg` | `number` | `0` | - | Damage of one round into a Soldier-class (health 0.55 to 1.4); Tank-class and bigger take nothing. |
| `items[].stun` | `number` | `1.0` | - | Seconds a Soldier-class's AI is held after a round that doesn't kill it. |
| `items[].mag` | `int` | `0` | - | Rounds in a magazine. |
| `items[].spares` | `int` | `0` | - | Spare magazines carried. |
| `items[].cool` | `number` | `0.3` | - | Seconds between shots. |
| `items[].reload` | `number` | `2.0` | - | Seconds to reload. |
| `items[].spread` | `number` | `1.0` | - | Degrees a round may stray from the aim. |
| `items[].climb` | `number` | `0.5` | - | Degrees the aim kicks up each shot. |
| `items[].kick` | `number` | `1.0` | - | x how far the gun jumps in view each shot. |
| `items[].range` | `number` | `60.0` | - | How far a round reaches, m. |
| `items[].sound` | `string` | `"ar_single"` | - | The shot's sound for the shooter: a game sound name from audio/sfx. |
| `items[].pitch` | `number` | `1.2` | - | x the shot sound's pitch. |
| `items[].db` | `number` | `-4.0` | - | The shot sound's volume, dB. |

## Machines

<a id="machines-tsf-models"></a>

### Which machine each pilot flies; research locks on built-in machines: `data/tsf_models.json`

- **Path:** `data/tsf_models.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/mech_model_style.gd:_style_for`, `scripts/research.gd:style_tech`
- **Docs:** `docs/MODDING.md#research-trees`, `tools/modkit/README.txt 4g`

THE TSF CHOICE: which machine a pilot, wing slot, flight or role flies instead of the default (the player: their SETTINGS pick; every AI: the F-4 Gekishin), and ("requires_tech") which built-in machines need research first.

Notes:

- Checked in order pilots > slots > flights > roles, then the default; a test's --tsf or a debug scene's machine wins over all. A value that isn't a known machine is skipped; f15 on a build without it flies as the F-4.
- Assignments skip research locks and override the player's own pick (flights "wing", roles "player").
- pilots / slots / flights / roles must be objects: anything else breaks the machine pick (script error).
- Co-op: the machine isn't sent; every PC works it out from this file (it's in the multiplayer key), so key co-op puppets by slot or flight.
- Read once (cached) through Mods.read_json: a patch (patches/&lt;mod id>/data/tsf_models.json) is the documented way to add requires_tech.

Example:

```json
{
  "requires_tech": {
    "t94": "mymod_shiranui"
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `pilots` | `object` | `{}` | - | Machine by pilot. |
| `pilots.<pilot>` | `id` | - | - | The machine (a built-in style or a custom TSF's id) this pilot (callsign or cast id) flies; an unknown id is skipped. |
| `slots` | `object` | `{}` | - | Machine by wing slot. |
| `slots.<slot>` | `id` | - | - | The machine the pilot in this wing slot (a number, written as text) flies. |
| `flights` | `object` | `{}` | - | Machine by flight. |
| `flights.<flight>` | `id` | - | one of `wing`, `other`, `relief`, `escort`, `front`, `orbital` | The machine this flight flies (the game: orbital -> f15). "wing" includes the player's own machine. |
| `roles` | `object` | `{}` | - | Machine by role. |
| `roles.<role>` | `id` | - | one of `player`, `wingman`, `cutscene`, `wreck` | The machine this role flies ("player": over the player's own SETTINGS pick). |
| `requires_tech` | `object` | `{}` | - | Locks built-in machines behind research: machine id -> tech id. |
| `requires_tech.<style>` | `id` | - | one of `v1`, `v2`, `v3`, `k89`, `s94`, `a10`, `a10k`, `t89`, `t89n`, `f4`, `j16`, `f16`, `f15`, `t94` | The research tech (a node id or one of a node's unlocks) this built-in machine needs; f4 (the Gekishin) can't be locked. |

<a id="machines-tsf-stats"></a>

### TSF stats: drag, armour, movement, rack mounts, extra pylon arms: `data/tsf_stats/<id>.json`

- **Path:** `data/tsf_stats/<id>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/tsf_stats.gd:_file`, `scripts/pauldron_rack.gd:mounts_of`, `scripts/aux_pylons.gd:mounts_of`, `scripts/pylon_fcs.gd:of_machine`
- **Docs:** `docs/MODDING.md#tsf-stats`, `docs/MODDING.md#pauldron-racks`, `tools/modkit/README.txt 5c`, `tools/modkit/README.txt 5d`, `docs/MODDING.md#extra-pylon-arms-and-pylon-fcs`

One file per machine, named by its id (a built-in machine: f4, f15, t94, s94, a10k ...; or a custom TSF's id). It sets the machine's drag in the AIR DRAG trial, each part's armour, multipliers on its movement, where pauldron racks hang, any extra pylon arms, and its pylons' auto fire control profile. The game's own files carry only "flight".

Notes:

- Read once per machine at launch through Mods.read_json. A patch file (patches/&lt;mod id>`/data/tsf_stats/<id>.json`) works only where the game ships the file (f4, f15, t94, s94, a10k); for any other id (k89, f16, a custom TSF's id) ship the whole file.
- Checked at load inside flight / armour / move: a value out of range goes to the nearest, a non-number or an unknown key is left out, one "TSF STATS: `<file>`: ..." log line each; a file that isn't a JSON object is skipped. Top-level names are NOT checked: a misspelt block ("armor", "movement") is ignored with no log line.
- Lookup for a custom TSF, block by block: its tsf.json's block, else this file for its own id, else its base machine's. pauldron_mounts is different: tsf.json's, else the BASE machine's file (`data/tsf_stats/<base>.json`); data/tsf_stats/&lt;custom id>.json's pauldron_mounts is never read.
- pauldron_mounts: a bad mount is dropped (side not left / right, offset or rot not three numbers or past their limits: not clamped), a third is ignored, one TSF STATS: line each. A machine with no mounts has no PAULDRON RACKS row in the hangar.
- Players' machines only: the AI wing keeps its own flight model and the standard armour.
- PYLON_DRAG (what the shoulder pylons' loads add to the drag: t87 0.02, ac57 0.03, sword 0.01, cannon 0.04) is code (scripts/tsf_stats.gd), not data; a gun's or shield's own "drag" is in its equipment file. Both go on top of the flight block.
- At launch a machine that isn't the standard logs one line, e.g. "TSF STATS f4: armour torso 300.0 (standard 150.0); move noe_speed x1.2"; with the trial on, an "AIR DRAG" line gives its top speeds.
- aux_pylons: a bad arm is dropped (side not left / right, offset or rot not three numbers or past their limits), a third is ignored, one TSF STATS: line each; reach, stow_deg, yaw and pitch out of range go to the nearest. A machine with arms gets EXTRA LEFT / RIGHT PYLON rows in the hangar and the EXTRA PYLONS key (AUTO / FORWARD) works on it.

Example:

```json
{
  "armour": {
    "torso": 300
  },
  "move": {
    "noe_speed": 1.2
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `flight` | `object` | - | - | THE AIR DRAG trial's drag for this machine (only with SETTINGS > GAMEPLAY > AIR DRAG (TRIAL) on). Left out: 1.0 / 3.0 (a custom TSF: its tsf.json's, else its base machine's). |
| `flight.drag_fwd` | `number` | `1.0` | 0.5 to 2 | x the NOE drag flying nose first (and up / down); sets the top speed: 600 km/h cruise at 1.0, the top goes as 1 / sqrt(drag). |
| `flight.drag_side` | `number` | `3.0` | 0.5 to 8 | x the NOE drag on a sideways slide nothing is pushing: how soon a skid dies. |
| `armour` | `object` | - | - | Each part's full HP; a part left out keeps the standard's. Left out whole: the standard (a custom TSF: its tsf.json's, else its base machine's). |
| `armour.head` | `number` | `100.0` | 25 to 400 | Head sensor's full HP. A quarter to four times the standard. |
| `armour.torso` | `number` | `150.0` | 37.5 to 600 | Torso's full HP (the cockpit: lost, the machine is lost). A quarter to four times the standard. |
| `armour.back` | `number` | `110.0` | 27.5 to 440 | Back plate's full HP (soaks hits from behind first). A quarter to four times the standard. |
| `armour.l_arm` | `number` | `100.0` | 25 to 400 | Left arm's full HP. A quarter to four times the standard. |
| `armour.r_arm` | `number` | `100.0` | 25 to 400 | Right arm's full HP. A quarter to four times the standard. |
| `armour.l_leg` | `number` | `100.0` | 25 to 400 | Left leg's full HP. A quarter to four times the standard. |
| `armour.r_leg` | `number` | `100.0` | 25 to 400 | Right leg's full HP. A quarter to four times the standard. |
| `armour.l_jump` | `number` | `100.0` | 25 to 400 | Left jump unit's full HP. A quarter to four times the standard. |
| `armour.r_jump` | `number` | `100.0` | 25 to 400 | Right jump unit's full HP. A quarter to four times the standard. |
| `armour.l_pintle` | `number` | `60.0` | 15 to 240 | Left shoulder pylon mount's full HP. A quarter to four times the standard. |
| `armour.r_pintle` | `number` | `60.0` | 15 to 240 | Right shoulder pylon mount's full HP. A quarter to four times the standard. |
| `move` | `object` | - | - | Multipliers on the machine's movement, 1.0 = the standard; a key left out is 1.0. Left out whole: all 1.0 (a custom TSF: its tsf.json's, else its base machine's). |
| `move.walk_speed` | `number` | `1.0` | 0.5 to 2 | x the walk on the legs. |
| `move.run_speed` | `number` | `1.0` | 0.5 to 2 | x the run on the legs. |
| `move.ground_accel` | `number` | `1.0` | 0.5 to 2 | x how fast the legs get up to speed. |
| `move.turn` | `number` | `1.0` | 0.5 to 2 | x the hull's turn on the legs and in jump mode. |
| `move.jump` | `number` | `1.0` | 0.5 to 2 | x Space's jump off the legs. |
| `move.hop` | `number` | `1.0` | 0.5 to 2 | x Q / E's sidestep hop off the legs. |
| `move.skim_speed` | `number` | `1.0` | 0.5 to 2 | x Shift's skim along the ground: top speed. |
| `move.skim_accel` | `number` | `1.0` | 0.5 to 2 | x the skim's pick-up. |
| `move.hover_speed` | `number` | `1.0` | 0.5 to 2 | x jump mode on the units (W / A / S / D): top speed. |
| `move.hover_top` | `number` | `1.0` | 0.5 to 2 | x jump mode with Shift: top speed. |
| `move.hover_accel` | `number` | `1.0` | 0.5 to 2 | x jump mode's pick-up. |
| `move.hover_boost` | `number` | `1.0` | 0.5 to 2 | x Shift's push in jump mode. |
| `move.hover_brake` | `number` | `1.0` | 0.5 to 2 | x the retro-brake letting go in jump mode. |
| `move.climb` | `number` | `1.0` | 0.5 to 2 | x Space's top climb on the units. |
| `move.jink` | `number` | `1.0` | 0.5 to 2 | x Q / E's jet jink in the air. |
| `move.noe_speed` | `number` | `1.0` | 0.5 to 2 | x NOE's top speed, cruise and boost (600 / 1000 km/h at 1.0). |
| `move.noe_accel` | `number` | `1.0` | 0.5 to 2 | x NOE's thrust: how fast it reaches its top speed (the top stays). |
| `move.noe_turn` | `number` | `1.0` | 0.5 to 2 | x the hull's turn in NOE. |
| `move.noe_carve` | `number` | `1.0` | 0.5 to 2 | x how hard NOE's flight path follows the nose. |
| `move.noe_strafe` | `number` | `1.0` | 0.5 to 2 | x A / D in NOE. |
| `move.noe_brake` | `number` | `1.0` | 0.5 to 2 | x S (the brake) in NOE. |
| `move.roll_rate` | `number` | `1.0` | 0.5 to 2 | x Q / E's roll in NOE. |
| `move.dash` | `number` | `1.0` | 0.5 to 2 | x the hard dash's reach (a level dash's whole run; a vertical one's height). |
| `move.dash_heat` | `number` | `1.0` | 0.5 to 2 | x the units' heat a hard dash adds. |
| `move.burn` | `number` | `1.0` | 0.5 to 2 | x every propellant use (on top of a mission's tank size). |
| `move.heat` | `number` | `1.0` | 0.5 to 2 | x how fast boost heats the units. |
| `move.cool` | `number` | `1.0` | 0.5 to 2 | x how fast the units cool. |
| `pauldron_mounts` | `array<object>` | - | - | Where a pauldron (shoulder) missile rack hangs, up to two, one a shoulder. Left out: no rack slot on this machine. |
| `pauldron_mounts[].side` | `string` | required | one of `left`, `right` | Which shoulder; a second mount on the same side is left out. |
| `pauldron_mounts[].offset` | `vec3` | `[0, 0, 0]` | -10 to 10 | The rack's place from the pauldron's pivot (it swings with the arm), m; any axis past 10 drops this mount. |
| `pauldron_mounts[].rot` | `vec3` | `[0, 0, 0]` | -360 to 360 | The rack's turn, degrees (Euler, Godot's YXZ order); its missiles leave along its -Z; any axis past 360 drops this mount. |
| `aux_pylons` | `array<object>` | - | - | THE EXTRA PYLON ARMS: a second pair of gun arms, up to two, one a side. Left out: this machine has none (the game's own machines have none). |
| `aux_pylons[].side` | `string` | required | one of `left`, `right` | Which side; a second arm on the same side is left out. |
| `aux_pylons[].part` | `string` | `"torso"` | one of `torso`, `hips` | What it hangs on (it moves with that part). |
| `aux_pylons[].offset` | `vec3` | `[0, 0, 0]` | -10 to 10 | The mount's place from the part's origin, m; any axis past 10 drops this arm. |
| `aux_pylons[].rot` | `vec3` | `[0, 0, 0]` | -360 to 360 | The mount's turn, degrees (Euler, Godot's YXZ order): its +Y is the mast's up when out, its -Z the turret's forward (yaw 0); any axis past 360 drops this arm. |
| `aux_pylons[].reach` | `number` | `2.5` | 0.5 to 8 | The mast's length, m: the turret sits at its tip. |
| `aux_pylons[].stow_deg` | `number` | `150` | 0 to 180 | How far the mast swings back (about the mount's X) to stow. |
| `aux_pylons[].yaw` | `array<number>` | `[-150, 150]` | -180 to 180 | [min, max] degrees the turret turns either way of the mount's forward (+ is left); min over max: the default. |
| `aux_pylons[].pitch` | `array<number>` | `[-20, 70]` | -90 to 90 | [min, max] degrees down / up. |
| `aux_pylons[].fcs` | `id` | `"standard"` | - | Its auto fire control profile (data/pylon_fcs.json); an id no file has: standard, a log line. |
| `aux_pylons[].model` | `res_path` | - | - | A scene or mesh for the mast in place of the plain one: it hangs on the hinge, the mast along +Y, the turret at reach. Missing: the plain mast, a log line. |
| `pylon_fcs` | `id` or `array<id>` | `"standard"` | - | The shoulder pylons' auto fire control profile (PINTLE AUTO; data/pylon_fcs.json): one id for both, or [left, right]. Left out: standard. |

<a id="machines-pylon-fcs"></a>

### Pylon FCS profiles: how good the auto fire control is: `data/pylon_fcs.json`

- **Path:** `data/pylon_fcs.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pylon_fcs.gd:_load`
- **Docs:** `docs/MODDING.md#extra-pylon-arms-and-pylon-fcs`

Named profiles for a gun pylon's auto fire control: PINTLE AUTO on the shoulder pylons and an extra pylon arm on AUTO. How quickly it looks, lays and settles, how wide it fires, how its rounds spread and what it picks. A machine names its profile with "pylon_fcs" (TSF stats or tsf.json), an extra arm with its mount's "fcs".

Notes:

- Add a profile with a patch file (patches/&lt;mod id>/data/pylon_fcs.json, {"profiles": {"my_fcs": {...}}}); every key it leaves out is standard's. Retuning "standard" itself changes PINTLE AUTO for every machine.
- Checked at load, never a crash: out of range to the nearest, a non-number or an unknown key left out, a line each (PYLON FCS: profile "`<id>`": ...). The limits keep any profile short of an aimbot (slew 300 deg/s at most, spread 0.001 at least).
- The A-10's rotaries keep the game's numbers. The file is in the multiplayer join key: everyone must have the same profiles.

Example:

```json
{
  "profiles": {
    "mk2_fcs": {
      "slew_deg_s": 160,
      "fire_deg": 6,
      "spread": 0.003,
      "range": {
        "grappler": 800
      }
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | A note for people; not read. |
| `profiles` | `object` | required | - | id -> a profile. "standard" is the game's own (PINTLE AUTO as it always was); a profile a mod adds takes standard's value for every key it leaves out. |
| `profiles.<id>` | `object` | - | - | One profile; its id 1 to 40 characters. Keys starting with _ and "about" are notes. |
| `profiles.<id>.scan_s` | `number` | `0.25` | 0.1 to 2 | Seconds between looks for targets. |
| `profiles.<id>.los_tries` | `int` | `6` | 1 to 12 | Clear-line checks a look at most, the best first (whole number). |
| `profiles.<id>.slew_deg_s` | `number` | `120` | 20 to 300 | Degrees a second the lay follows its target. |
| `profiles.<id>.fire_deg` | `number` | `8` | 0.5 to 30 | The barrel this near its target (degrees) fires: wide fires sooner, more rounds thrown wide. |
| `profiles.<id>.settle_s` | `number` | `0` | 0 to 3 | Seconds it holds fire after a new target far off the lay (less nearer it; none for the next one along). The game's: none. |
| `profiles.<id>.spread` | `number` | `0.004` | 0.001 to 0.05 | Radians the rounds open wider than the gun's own spread. |
| `profiles.<id>.grace_s` | `number` | `0.6` | 0 to 5 | Seconds a held target can be out of reach or sight before it's given up. |
| `profiles.<id>.keep` | `number` | `1.5` | 1 to 5 | A held target is kept unless another scores this many times more. |
| `profiles.<id>.split` | `number` | `0.5` | 0 to 1 | The second gun takes another target if it scores at least this share of the best (not off a Laser-class: both on it). |
| `profiles.<id>.flank_deg` | `number` | `60` | 0 to 180 | Degrees off a Destroyer-class's nose it must be to be fired on (0: never). |
| `profiles.<id>.close_m` | `number` | `200` | 0 to 1000 | A Grappler- or Tank-class this near and closing scores close_bonus more. |
| `profiles.<id>.close_bonus` | `number` | `30` | 0 to 500 | See close_m. |
| `profiles.<id>.charge_bonus` | `number` | `100` | 0 to 500 | A Laser-class irradiating you scores this more. |
| `profiles.<id>.ahead` | `number` | `0.5` | 0 to 1 | At speed, a target ahead scores up to this share more, one behind this much less. |
| `profiles.<id>.ahead_from_kmh` | `number` | `72` | 0 to 1000 | km/h from which the lean ahead starts ... |
| `profiles.<id>.ahead_full_kmh` | `number` | `360` | 1 to 1000 | ... to the full "ahead" (above ahead_from_kmh). |
| `profiles.<id>.score` | `object` | - | - | BETA class -> how much it's worth (nearer scores more: score x (1 - 0.5 x distance / range)). The game's: laser 100, grappler 60, tank 30, destroyer 20 (never the Soldier-class). |
| `profiles.<id>.score.<kind>` | `number` or `null` | - | 0 to 1000; one of `tank`, `warrior`, `grappler`, `destroyer`, `laser` | That class's worth; null: not fired on. |
| `profiles.<id>.range` | `object` | - | - | BETA class -> how far out it's fired on, m. The game's: laser 1500, grappler 700, tank 600, destroyer 700. A class with a score and no range isn't fired on (a log line). |
| `profiles.<id>.range.<kind>` | `number` or `null` | - | 0 to 3000; one of `tank`, `warrior`, `grappler`, `destroyer`, `laser` | That class's range, m; null: none. |

<a id="machines-servo-strain"></a>

### Servo strain: the special sword moves' cost: `data/servo_strain.json`

- **Path:** `data/servo_strain.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/servo_strain.gd:_load`
- **Docs:** `docs/MODDING.md#servo-strain`

SERVO STRAIN: each special sword move's strain (% of the bar beside HEAT) and the joints it wears; the bar's rest, drain and unlock; the chip when a move tops it. At the top the special moves lock till it drains. The basic LMB / RMB cuts, the parry and the block cost nothing.

Notes:

- Read once at launch (ServoStrain) through Mods.read_json: whole-file mods and patch files both work.
- Checked at load: a value out of range goes to the nearest, an unknown key or move is left out, one "SERVO STRAIN: ..." line each; a move that differs from the game's is logged at launch.
- Each player's own machine; the AI wing's melee makes none of these moves. In the multiplayer key, so every player needs the same mod.

Example:

```json
{
  "drain_per_s": 20,
  "moves": {
    "vault": {
      "strain": 40
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `_<comment>` | `any` | - | - | A comment: not read. |
| `rest_s` | `number` | `1.5` | 0 to 10 | s after a special move (and while the hull still turns) before the bar drains. |
| `drain_per_s` | `number` | `10` | 1 to 100 | % of the bar it drains a second. |
| `unlock_at` | `number` | `75` | 0 to 99 | % the bar must drain to before the special moves come back after ACTUATOR OVERLOAD - SAFETY LOCKOUT (75: about 4 s after the top). |
| `two_swords_k` | `number` | `0.8` | 0 to 5 | A special move's strain times this with a sword in each hand (1: the same as with one). |
| `noe_k` | `number` | `1.3` | 0 to 5 | A special move's strain times this in NOE (1: the same as on foot). |
| `chip_hp` | `number` | `4` | 0 to 50 | HP off each joint the move that tops the bar used (a standard machine's part is 100). |
| `chip_floor` | `number` | `0.2` | 0 to 1 | The share of a joint's full HP the chip never takes it below. |
| `moves` | `object` | - | - | The special moves, by name (lunge, noe_pivot_cut, slash_360, vault_ground, vault, flurry, spin, plunge, noe_spin, drill); one left out keeps the game's numbers. |
| `moves.<move>` | `object` | - | - | One move: lunge, noe_pivot_cut, slash_360, vault_ground, vault, flurry, spin, plunge, noe_spin or drill (another name is left out, a log line). noe_spin and vault_ground are split off spin and vault (0.7.12): a mod that names only the old one sets both. |
| `moves.<move>.strain` | `number` | - | 0 to 100 | % of the bar the move adds as it starts (the game's: lunge 15, noe_pivot_cut 20, slash_360 10, vault_ground 20, vault 30, flurry 30, spin 30, plunge 35, noe_spin 40, drill 40). |
| `moves.<move>.joints` | `string` | - | one of `arms`, `legs`, `both`, `none` | The joints the chip takes when this move tops the bar: arms (the blades' arms), legs, both, none. |

<a id="machines-custom-tsf"></a>

### Custom TSF (tsf.json): `tsf/<id>/tsf.json`

- **Path:** `tsf/<id>/tsf.json`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** no
- **New files:** yes
- **Read by:** `scripts/pauldron_rack.gd:mounts_of`, `scripts/research.gd:style_tech`, `scripts/tsf_builder.gd:open_saved`, `scripts/tsf_custom.gd:register`, `scripts/tsf_custom.gd:register_file`, `scripts/tsf_nozzle.gd:parse`, `scripts/tsf_stats.gd:_own`, `scripts/aux_pylons.gd:mounts_of`, `scripts/pylon_fcs.gd:of_machine`
- **Docs:** `docs/MODDING.md#custom-tsfs-mods--tsf-builder`, `docs/MODDING.md#tsf-stats`, `docs/MODDING.md#pauldron-racks`, `docs/MODDING.md#research-trees`, `tools/modkit/README.txt 4e`, `tools/modkit/README.txt 4g`, `docs/MODDING.md#extra-pylon-arms-and-pylon-fcs`

A player-made machine: `tsf/<id>/tsf.json` with its model `tsf/<id>/<id>.glb` in a mod, written by MODS > TSF BUILDER or by hand. Every enabled mod's machines are registered at launch and join the hangar's MACHINE pick and SETTINGS > TSF MODEL; it borrows what a model can't carry from its base machine.

Notes:

- Outside data/: read raw (no patch files), a whole file only, and not in the multiplayer key; only its "armour" and "move" blocks are keyed (TsfStats.wire), so its "flight" and "pauldron_mounts" can differ between players. Each PC draws its own machine; a peer without the mod sees the base machine.
- A file that isn't JSON, or has a bad id or base, is skipped with "TSF CUSTOM `<folder>`: skipped: ..." in the log; never a crash.
- The TSF BUILDER's save (also a re-save from YOUR TSFs) writes only format, id, name, base, model, scale, rig, materials, cockpit, cockpit_offset, flight, armour, move, nozzle and cockpit_voice: requires_tech, pauldron_mounts and any other hand-added key are dropped.
- Research reads requires_tech from `res://tsf/<id>/tsf.json`: a folder named other than the id never locks.
- flight / armour / move are checked as in data/tsf_stats (scripts/tsf_stats.gd): out of range to the nearest, unknown keys left out, a TSF STATS: line each; a block that isn't an object is ignored silently.
- glb and mod are set by the loader (any value in the file is overwritten).
- aux_pylons: a bad arm is dropped (side not left / right, offset or rot not three numbers or past their limits), a third is ignored, one TSF STATS: line each; reach, stow_deg, yaw and pitch out of range go to the nearest. A machine with arms gets EXTRA LEFT / RIGHT PYLON rows in the hangar and the EXTRA PYLONS key (AUTO / FORWARD) works on it.

Example:

```json
{
  "format": 1,
  "id": "my_tsf",
  "name": "MY TSF",
  "base": "f4",
  "model": "my_tsf.glb",
  "scale": 1.0,
  "rig": {
    "hip_height": 10.4,
    "torso": [
      0,
      1.16,
      -0.58
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `format` | `int` | - | - | Written as 1 by the TSF BUILDER; not read by the game. |
| `id` | `id` | required | - | The machine's id: lower-case letters, digits and _, at most 32, no _ at either end, not a built-in machine's; anything else skips the machine. Name the folder the same. |
| `name` | `string` | - | - | Its name in the hangar and SETTINGS (upper-cased, at most 48 characters). Left out: the id. |
| `base` | `string` | `"f4"` | one of `f4`, `f15`, `t94` | The built-in machine it stands on: lends animations, cockpit, stats, hands, weapons and pylons. Another value skips the machine; f15 on a build without it: the F-4. |
| `model` | `string` | - | - | The .glb's file name, beside this tsf.json (any folder part is dropped). Left out or unreadable: the base machine's model is shown. |
| `scale` | `number` | `1.0` | 0.2 to 5 | The whole model bigger or smaller, x (the builder's slider: 0.5 to 2). |
| `rig` | `object` | `{}` | - | The joint table laid over the base machine's (only the keys below; a value of the wrong type is left out; no range check). The builder fills it from the model's JOINT_ nodes and its sliders. |
| `rig.hip_height` | `number` | `10.402` | - | The hip joint's height over the ground, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.torso` | `vec3` | `[0, 1.162, -0.579]` | - | The torso's joint from the hips, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.head` | `vec3` | `[0, 4.001, 0.684]` | - | The head's joint from the torso, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.arm` | `vec3` | `[3.715, 3.703, 0.919]` | - | The right shoulder from the torso, m (the left is its mirror). Left out: the base machine's (default shown: the F-4's). |
| `rig.elbow` | `vec3` | `[0, -2.245, 0]` | - | The elbow from the shoulder (the upper arm), m. Left out: the base machine's (default shown: the F-4's). |
| `rig.grip` | `vec3` | `[0, -3.694, 0]` | - | The hand's grip (where the gun sits) from the elbow, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.leg` | `vec3` | `[1.709, 0, 0]` | - | The right hip joint from the hips' middle, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.thigh_l` | `number` | `4.062` | - | Hip joint to knee, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.shin_l` | `number` | `5.283` | - | Knee to ankle, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.ankle_h` | `number` | `1.308` | - | The ankle over the sole, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.toe` | `number` | `1.83` | - | How far the sole reaches BEHIND the ankle, m (the builder's SOLE BEHIND THE ANKLE). Left out: the base machine's (default shown: the F-4's). |
| `rig.heel` | `number` | `2.64` | - | How far the sole reaches AHEAD of the ankle, m (the builder's SOLE AHEAD OF THE ANKLE). Left out: the base machine's (default shown: the F-4's). |
| `rig.splay` | `number` | `8.0` | - | Degrees each leg always stands out at the hip. Left out: the base machine's (default shown: the F-4's). |
| `rig.unit` | `vec3` | `[3.876, 0.174, 1.496]` | - | The right jump unit's pivot from the hips, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.unit_nozzle` | `vec3` | `[0, 0.916, 4.046]` | - | Where the unit's flame comes out, from the unit's pivot, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.unit_arm` | `vec3` | `[2.564, 0.151, 1.5]` | - | The ball joint the unit's arm swings on, from the hips, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.pylon_at` | `vec3` | `[2.3, 4.6, 1.6]` | - | The back pylons' first hinge on the torso (right side; the left mirrored), m. Left out: the base machine's (default shown: the F-4's). |
| `rig.jian_shift` | `vec3` | `[0, 0, 0]` | - | Both back pylons moved by this, m. Left out: the base machine's (default shown: the F-4's). |
| `rig.sword_shift` | `vec3` | `[0, 0, 0]` | - | The sword's pylon moved on its own, on top of jian_shift, m. Left out: the base machine's (default shown: the F-4's). |
| `materials` | `string` | `"livery"` | one of `own`, `livery` | "own": the model wears its own materials and textures; "livery" (or left out): the livery paints it by its material names. |
| `cockpit` | `string` | - | one of `hide` | "hide": the base machine's cockpit block, bay and hatch face aren't drawn from outside (the cockpit view is unaffected). |
| `cockpit_offset` | `vec3` | `[0, 0, 0]` | -10 to 10 | Moves the base machine's cockpit block, its bay and lift (torso frame: x out, y up, z back), m; each axis clamped to 10. |
| `flight` | `object` | - | - | THE AIR DRAG trial's drag for this machine (only with SETTINGS > GAMEPLAY > AIR DRAG (TRIAL) on). Left out: `data/tsf_stats/<id>.json`'s, else the base machine's. |
| `flight.drag_fwd` | `number` | `1.0` | 0.5 to 2 | x the NOE drag flying nose first (and up / down); sets the top speed: 600 km/h cruise at 1.0, the top goes as 1 / sqrt(drag). |
| `flight.drag_side` | `number` | `3.0` | 0.5 to 8 | x the NOE drag on a sideways slide nothing is pushing: how soon a skid dies. |
| `armour` | `object` | - | - | Each part's full HP; a part left out keeps the standard's. Left out whole: `data/tsf_stats/<id>.json`'s, else the base machine's. |
| `armour.head` | `number` | `100.0` | 25 to 400 | Head sensor's full HP. A quarter to four times the standard. |
| `armour.torso` | `number` | `150.0` | 37.5 to 600 | Torso's full HP (the cockpit: lost, the machine is lost). A quarter to four times the standard. |
| `armour.back` | `number` | `110.0` | 27.5 to 440 | Back plate's full HP (soaks hits from behind first). A quarter to four times the standard. |
| `armour.l_arm` | `number` | `100.0` | 25 to 400 | Left arm's full HP. A quarter to four times the standard. |
| `armour.r_arm` | `number` | `100.0` | 25 to 400 | Right arm's full HP. A quarter to four times the standard. |
| `armour.l_leg` | `number` | `100.0` | 25 to 400 | Left leg's full HP. A quarter to four times the standard. |
| `armour.r_leg` | `number` | `100.0` | 25 to 400 | Right leg's full HP. A quarter to four times the standard. |
| `armour.l_jump` | `number` | `100.0` | 25 to 400 | Left jump unit's full HP. A quarter to four times the standard. |
| `armour.r_jump` | `number` | `100.0` | 25 to 400 | Right jump unit's full HP. A quarter to four times the standard. |
| `armour.l_pintle` | `number` | `60.0` | 15 to 240 | Left shoulder pylon mount's full HP. A quarter to four times the standard. |
| `armour.r_pintle` | `number` | `60.0` | 15 to 240 | Right shoulder pylon mount's full HP. A quarter to four times the standard. |
| `move` | `object` | - | - | Multipliers on the machine's movement, 1.0 = the standard; a key left out is 1.0. Left out whole: `data/tsf_stats/<id>.json`'s, else the base machine's. |
| `move.walk_speed` | `number` | `1.0` | 0.5 to 2 | x the walk on the legs. |
| `move.run_speed` | `number` | `1.0` | 0.5 to 2 | x the run on the legs. |
| `move.ground_accel` | `number` | `1.0` | 0.5 to 2 | x how fast the legs get up to speed. |
| `move.turn` | `number` | `1.0` | 0.5 to 2 | x the hull's turn on the legs and in jump mode. |
| `move.jump` | `number` | `1.0` | 0.5 to 2 | x Space's jump off the legs. |
| `move.hop` | `number` | `1.0` | 0.5 to 2 | x Q / E's sidestep hop off the legs. |
| `move.skim_speed` | `number` | `1.0` | 0.5 to 2 | x Shift's skim along the ground: top speed. |
| `move.skim_accel` | `number` | `1.0` | 0.5 to 2 | x the skim's pick-up. |
| `move.hover_speed` | `number` | `1.0` | 0.5 to 2 | x jump mode on the units (W / A / S / D): top speed. |
| `move.hover_top` | `number` | `1.0` | 0.5 to 2 | x jump mode with Shift: top speed. |
| `move.hover_accel` | `number` | `1.0` | 0.5 to 2 | x jump mode's pick-up. |
| `move.hover_boost` | `number` | `1.0` | 0.5 to 2 | x Shift's push in jump mode. |
| `move.hover_brake` | `number` | `1.0` | 0.5 to 2 | x the retro-brake letting go in jump mode. |
| `move.climb` | `number` | `1.0` | 0.5 to 2 | x Space's top climb on the units. |
| `move.jink` | `number` | `1.0` | 0.5 to 2 | x Q / E's jet jink in the air. |
| `move.noe_speed` | `number` | `1.0` | 0.5 to 2 | x NOE's top speed, cruise and boost (600 / 1000 km/h at 1.0). |
| `move.noe_accel` | `number` | `1.0` | 0.5 to 2 | x NOE's thrust: how fast it reaches its top speed (the top stays). |
| `move.noe_turn` | `number` | `1.0` | 0.5 to 2 | x the hull's turn in NOE. |
| `move.noe_carve` | `number` | `1.0` | 0.5 to 2 | x how hard NOE's flight path follows the nose. |
| `move.noe_strafe` | `number` | `1.0` | 0.5 to 2 | x A / D in NOE. |
| `move.noe_brake` | `number` | `1.0` | 0.5 to 2 | x S (the brake) in NOE. |
| `move.roll_rate` | `number` | `1.0` | 0.5 to 2 | x Q / E's roll in NOE. |
| `move.dash` | `number` | `1.0` | 0.5 to 2 | x the hard dash's reach (a level dash's whole run; a vertical one's height). |
| `move.dash_heat` | `number` | `1.0` | 0.5 to 2 | x the units' heat a hard dash adds. |
| `move.burn` | `number` | `1.0` | 0.5 to 2 | x every propellant use (on top of a mission's tank size). |
| `move.heat` | `number` | `1.0` | 0.5 to 2 | x how fast boost heats the units. |
| `move.cool` | `number` | `1.0` | 0.5 to 2 | x how fast the units cool. |
| `pauldron_mounts` | `array<object>` | - | - | Where a pauldron (shoulder) missile rack hangs, up to two, one a shoulder. Left out (or none valid): the base machine's (`data/tsf_stats/<base>.json`), and none there: no rack slot. |
| `pauldron_mounts[].side` | `string` | required | one of `left`, `right` | Which shoulder; a second mount on the same side is left out. |
| `pauldron_mounts[].offset` | `vec3` | `[0, 0, 0]` | -10 to 10 | The rack's place from the pauldron's pivot (it swings with the arm), m; any axis past 10 drops this mount. |
| `pauldron_mounts[].rot` | `vec3` | `[0, 0, 0]` | -360 to 360 | The rack's turn, degrees (Euler, Godot's YXZ order); its missiles leave along its -Z; any axis past 360 drops this mount. |
| `requires_tech` | `id` | - | - | A research tech (a node id or one of a node's unlocks) that must be researched before this machine is offered; a tech no tree gives keeps it locked. |
| `hidden` | `bool` | `false` | - | Kept out of every machine pick (the TSF BUILDER's preview uses it); not meant for mods. |
| `notes` | `array<string>` | `[]` | - | Extra lines added to the machine's notes (the builder's page); not meant for mods; must be a list if given. |
| `nozzle` | `object` | - | - | Where each jump unit's exhaust plume sits and which way it points, over what the model's JOINT_nozzlel / r says. Every key optional. One side given: the other is its mirror (the builder saves "r" only). |
| `nozzle.<side>` | `object` | - | one of `l`, `r` | One unit's adjust: "l" the left, "r" the right. Only numbers are read; any other key is left out. |
| `nozzle.<side>.x` | `number` | `0` | -3 to 3 | Out from the machine's middle, m, added to the nozzle joint's place (the same number is "out" on each side). |
| `nozzle.<side>.y` | `number` | `0` | -3 to 3 | Up, m. |
| `nozzle.<side>.z` | `number` | `0` | -3 to 3 | Back, m. |
| `nozzle.<side>.pitch` | `number` | `0` | -60 to 60 | Tips the plume up (+) or down (-), degrees. |
| `nozzle.<side>.yaw` | `number` | `0` | -60 to 60 | Tips the plume outward (+) or inward (-), degrees. |
| `nozzle.<side>.size` | `number` | `1` | 0.4 to 2.5 | The plume's width and length, a multiple. |
| `rig.nozzle_dir` | `vec3` | - | - | The way the right unit's plume points (the left mirrored), in the file's frame. The builder writes it from a turned JOINT_nozzlel / r empty hung straight on the scene root (its +z); "nozzle" turns it further. |
| `cockpit_voice` | `string` | - | one of `japanese`, `american`, `russian`, `german`, `chinese` | The language the machine's system voice speaks (reload, flight modes, BETA classes...). Used only while SETTINGS > AUDIO > COCKPIT VOICE is on JAPANESE (the default); another pick there wins. Left out, or a word not in the list (named in the log): Japanese. ja / en / ru / de / zh work too. |
| `aux_pylons` | `array<object>` | - | - | THE EXTRA PYLON ARMS: a second pair of gun arms, up to two, one a side. Left out (or none valid): the base machine's (`data/tsf_stats/<base>.json`), and none there: none. |
| `aux_pylons[].side` | `string` | required | one of `left`, `right` | Which side; a second arm on the same side is left out. |
| `aux_pylons[].part` | `string` | `"torso"` | one of `torso`, `hips` | What it hangs on (it moves with that part). |
| `aux_pylons[].offset` | `vec3` | `[0, 0, 0]` | -10 to 10 | The mount's place from the part's origin, m; any axis past 10 drops this arm. |
| `aux_pylons[].rot` | `vec3` | `[0, 0, 0]` | -360 to 360 | The mount's turn, degrees (Euler, Godot's YXZ order): its +Y is the mast's up when out, its -Z the turret's forward (yaw 0); any axis past 360 drops this arm. |
| `aux_pylons[].reach` | `number` | `2.5` | 0.5 to 8 | The mast's length, m: the turret sits at its tip. |
| `aux_pylons[].stow_deg` | `number` | `150` | 0 to 180 | How far the mast swings back (about the mount's X) to stow. |
| `aux_pylons[].yaw` | `array<number>` | `[-150, 150]` | -180 to 180 | [min, max] degrees the turret turns either way of the mount's forward (+ is left); min over max: the default. |
| `aux_pylons[].pitch` | `array<number>` | `[-20, 70]` | -90 to 90 | [min, max] degrees down / up. |
| `aux_pylons[].fcs` | `id` | `"standard"` | - | Its auto fire control profile (data/pylon_fcs.json); an id no file has: standard, a log line. |
| `aux_pylons[].model` | `res_path` | - | - | A scene or mesh for the mast in place of the plain one: it hangs on the hinge, the mast along +Y, the turret at reach. Missing: the plain mast, a log line. |
| `pylon_fcs` | `id` or `array<id>` | `"standard"` | - | The shoulder pylons' auto fire control profile (PINTLE AUTO; data/pylon_fcs.json): one id for both, or [left, right]. Left out: the base machine's, else standard. |

## BETA

<a id="beta-kinds"></a>

### BETA classes: `data/beta_kinds.json`

- **Path:** `data/beta_kinds.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/beta_kinds.gd:_load`, `scripts/swarm_state.gd:SIZE_K`, `scripts/swarm_state.gd:_kinds_scaled`, `scripts/swarm_state.gd:TURN_DEG`, `scripts/fort_class.gd:BODY_HP`, `scripts/heavy_laser.gd:BODY_HP`, `scripts/weapons.gd:SLUG_COST`, `scripts/weapons.gd:AP_COST`, `scripts/swarm_state.gd:SOAK`, `scripts/swarm_state.gd:PARTS_K`, `scripts/fort_class.gd:SOAK`, `scripts/heavy_laser.gd:SOAK`
- **Docs:** `docs/MODDING.md#beta-classes`, `tools/modkit/README.txt 5b`

The BETA classes' numbers: how tough, fast and big each is, how quickly it turns, what its attacks do and where its armour is. The game's file holds the game's own numbers; a patch changes only what it names.

Notes:

- Read once at launch (BetaKinds; scripts/beta_kinds.gd SPEC holds every key's range) through Mods.read_json: whole-file mods and patch files both work.
- Checked at load: a value out of range goes to the nearest, a non-number or an unknown key is left out (a "_note" inside "kinds" too: harmless, one log line), one "BETA KINDS: ..." line each. Every number that differs from the game's is logged: "BETA KINDS: tank.hp 4.0 (the game's 2.0)".
- Only the keys listed exist: the Laser-class's size, speed and turn on foot, leap reach and the Fort- and Heavy Laser-class's other numbers stay code. The lasers' firing (0.7.12) is kinds.laser.fire and kinds.heavy_laser.fire: switches are the numbers 0 and 1. The HUD's ceiling, the wing and the carrier follow the same numbers.
- The host runs the BETA; the file is in the multiplayer key, so every player needs the same mod.
- Armour a mod may add (0.7.10): every class's soak / soak_floor (a flat amount off each hit on its hit points), the Tank-, Soldier-, Laser- and Grappler-class's parts (front / flank / back / legs, rifle and heavy shares). Parts are settled on the machine that fired, the soak on the host; --armourlog logs each hit they changed.

Example:

```json
{
  "kinds": {
    "tank": {
      "hp": 4.0
    },
    "grappler": {
      "attack": {
        "slam_torso": 70
      }
    }
  }
}
```

Top-level keys only. The full table (250 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#beta-kinds).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `_<comment>` | `any` | - | - | A comment: not read. |
| `classes` | `object` | - | - | A mod's own BETA classes, beside the game's (at most 16). |
| `kinds` | `object` | required | - | The BETA classes' numbers; a file without it is skipped (the game's numbers). |

<a id="beta-big"></a>

### Big BETA: `data/beta_big.json`

- **Path:** `data/beta_big.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/beta_big.gd:_load`, `scripts/beta_big.gd:_read`

Big BETA, one creature each. They are prototypes for modders to build on, not finished enemies, and none is in the game's own missions. A mod adds its own by copying one with "from" and changing its numbers.

Notes:

- A mission brings them in: a "big" in a custom mission's place (the MISSION BUILDER's BIG BETA), or "big_beta" in a mission file. At most 12 in one mission.
- Which numbers an entry takes depends on its base: each key names the bases that have it, with their ranges.
- Checked at load: a bad entry is left out, a number out of range goes to the nearest, an unknown key is left out, one "BIG BETA: ..." line in the log each.
- Everyone in a multiplayer room needs the same mod.

Example:

```json
{
  "big": {
    "mymod_burrower": {
      "from": "tunneler",
      "name": "BURROWER",
      "hp": 2200,
      "size": 0.7
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | A comment: not read. |
| `big` | `object` | - | - | The big BETA, by id. At most 32 entries. |
| `big.<id>` | `object` | - | - | One big BETA, by its id (1 to 32 of a-z, 0-9, _). Needs base or from. |
| `big.<id>.base` | `string` | - | one of `tunneler`, `spitter`, `artillery`, `fort_laser`, `alpha`, `reaver` | Which creature it is: its model, attacks and behaviour. |
| `big.<id>.from` | `id` | - | - | Another entry's id: copied whole, then this entry's own fields go over it. |
| `big.<id>.name` | `string` | - | - | Its name on the HUD and in the MISSION BUILDER, at most 24 letters. Left out: its id. |
| `big.<id>.tint` | `color` | - | - | A colour its own is multiplied by, rrggbb. |
| `big.<id>.hp` | `number` | - | 50 to 100000 | Hit points. tunneler 100 to 60000, the game's 3600; spitter 50 to 50000, the game's 3000; artillery 50 to 50000, the game's 2200; fort_laser 50 to 100000, the game's 1500; alpha 50 to 20000, the game's 300; reaver 50 to 20000, the game's 900. |
| `big.<id>.size` | `number` | - | 0.4 to 4 | Times its model, its reach and its hit shapes. tunneler 0.4 to 3, the game's 1; spitter 0.4 to 3, the game's 1; artillery 0.4 to 3, the game's 1; alpha 0.5 to 4, the game's 1. |
| `big.<id>.warn_s` | `number` | `6` | 2 to 30 | Seconds the ground shakes before it comes up. tunneler 2 to 30, the game's 6. |
| `big.<id>.up_s` | `number` | `28` | 5 to 180 | Seconds it stays up with its mouth open. tunneler 5 to 180, the game's 28. |
| `big.<id>.down_s` | `number` | `14` | 3 to 180 | Seconds under the ground between places. tunneler 3 to 180, the game's 14. |
| `big.<id>.move_r` | `number` | `450` | 0 to 3000 | The furthest it moves from one place to the next, m. 0: always the same hole. tunneler 0 to 3000, the game's 450. |
| `big.<id>.batch` | `number` | `20` | 4 to 40 | BETA let out at a time. tunneler 4 to 40, the game's 20. |
| `big.<id>.batch_gap_s` | `number` | `5` | 2 to 60 | Seconds between batches. tunneler 2 to 60, the game's 5. |
| `big.<id>.total` | `number` | `160` | 0 to 480 | All the BETA it can let out. tunneler 0 to 480, the game's 160. |
| `big.<id>.alive_max` | `number` | `120` | 10 to 240 | It waits while this many of its own are alive. tunneler 10 to 240, the game's 120. |
| `big.<id>.tank` | `number` | `0.6` | 0 to 1 | Tank-class share of what it lets out. tunneler 0 to 1, the game's 0.6. |
| `big.<id>.warrior` | `number` | `0.35` | 0 to 1 | Soldier-class share of what it lets out. tunneler 0 to 1, the game's 0.35. |
| `big.<id>.grappler` | `number` | `0.05` | 0 to 1 | Grappler-class share of what it lets out. tunneler 0 to 1, the game's 0.05. |
| `big.<id>.cut_dmg` | `number` | - | 0 to 5000 | What a heavy sword cut takes off it, whatever its hide (a weak spot takes its share times that); a quick cut, a stab or a fist takes part of it. tunneler, spitter and artillery 0 to 5000, the game's 150; alpha 0 to 5000, the game's 60. |
| `big.<id>.hide_k` | `number` | - | 0 to 5 | The share of a round's damage its hide lets through. tunneler 0 to 3, the game's 0.3; spitter 0 to 5, the game's 0.5; artillery 0 to 5, the game's 0.4; fort_laser 0.02 to 2, the game's 0.5. |
| `big.<id>.mouth_k` | `number` | `2.0` | 0 to 10 | The share of a round's damage its open mouth takes. tunneler 0 to 10, the game's 2. |
| `big.<id>.flee_k` | `number` | `0.34` | 0.05 to 1 | It goes under once it has lost this share of its hp in one visit. tunneler 0.05 to 1, the game's 0.34. |
| `big.<id>.hit_dmg` | `number` | `30` | 0 to 100 | Damage to a TSF it comes up under or lands on. tunneler 0 to 100, the game's 30. |
| `big.<id>.speed` | `number` | - | 0 to 40 | Walking speed, m/s. spitter 0 to 40, the game's 7; artillery 0 to 20, the game's 3. |
| `big.<id>.turn` | `number` | - | 2 to 180 | Turning, degrees a second. spitter 5 to 180, the game's 35; artillery 2 to 90, the game's 14. |
| `big.<id>.sac_k` | `number` | `2.0` | 0 to 10 | The share of a round's damage its throat sac takes. spitter 0 to 10, the game's 2. |
| `big.<id>.range_min` | `number` | - | 0 to 2000 | The nearest it lets its target come before it backs off (spitter) or can't fire (artillery), m. spitter 0 to 1000, the game's 90; artillery 50 to 2000, the game's 300. |
| `big.<id>.range_max` | `number` | - | 20 to 6000 | How far off it keeps its target (spitter) or can fire (artillery), m. spitter 20 to 1500, the game's 240; artillery 200 to 6000, the game's 3000. |
| `big.<id>.spit` | `number` | `1` | 0 to 1 | 1: it spits. 0: it doesn't. spitter 0 to 1, the game's 1. |
| `big.<id>.spit_range` | `number` | `420` | 30 to 1500 | How far it spits, m. spitter 30 to 1500, the game's 420. |
| `big.<id>.spit_speed` | `number` | `75` | 20 to 300 | How fast the glob flies, m/s. spitter 20 to 300, the game's 75. |
| `big.<id>.spit_dmg` | `number` | `32` | 0 to 300 | Damage at the middle of the burst. spitter 0 to 300, the game's 32. |
| `big.<id>.spit_radius` | `number` | `14` | 3 to 60 | The burst's radius, m. spitter 3 to 60, the game's 14. |
| `big.<id>.spit_wind_s` | `number` | `1.6` | 0.3 to 10 | Seconds the sac swells first. spitter 0.3 to 10, the game's 1.6. |
| `big.<id>.spit_cd_s` | `number` | `6` | 0.5 to 60 | Seconds between spits. spitter 0.5 to 60, the game's 6. |
| `big.<id>.spit_count` | `number` | `1` | 1 to 6 | Globs at a time. spitter 1 to 6, the game's 1. |
| `big.<id>.whip` | `number` | - | 0 to 1 | spitter: 1, it has the whip. reaver: 1, it has the whip arm's grab. spitter 0 to 1, the game's 1; reaver 0 to 1, the game's 1. |
| `big.<id>.whip_range` | `number` | `80` | 15 to 200 | The whip's reach, m. spitter 15 to 200, the game's 80. |
| `big.<id>.whip_dmg` | `number` | `28` | 0 to 300 | The whip's damage. spitter 0 to 300, the game's 28. |
| `big.<id>.whip_wind_s` | `number` | `1.3` | 0.3 to 10 | Seconds the whip rears first. spitter 0.3 to 10, the game's 1.3. |
| `big.<id>.whip_cd_s` | `number` | `5` | 0.5 to 60 | Seconds between whip strikes. spitter 0.5 to 60, the game's 5. |
| `big.<id>.tube_k` | `number` | `2.0` | 0 to 10 | The share of a round's damage its tubes and sacs take. artillery 0 to 10, the game's 2. |
| `big.<id>.salvo` | `number` | `4` | 1 to 8 | Shells in a salvo. artillery 1 to 8, the game's 4. |
| `big.<id>.salvo_gap_s` | `number` | `0.8` | 0.2 to 5 | Seconds between a salvo's shells. artillery 0.2 to 5, the game's 0.8. |
| `big.<id>.cool_s` | `number` | - | 1 to 120 | artillery: seconds between salvos. fort_laser: seconds one eye rests after its shot. artillery 2 to 120, the game's 14; fort_laser 1 to 120, the game's 18. |
| `big.<id>.wind_s` | `number` | `3.5` | 1 to 15 | Seconds it swells and glows before a salvo. artillery 1 to 15, the game's 3.5. |
| `big.<id>.spread` | `number` | `55` | 0 to 300 | How far from its target a shell may land, m. artillery 0 to 300, the game's 55. |
| `big.<id>.shell_speed` | `number` | `220` | 80 to 800 | How fast a shell flies, m/s. artillery 80 to 800, the game's 220. |
| `big.<id>.shell_dmg` | `number` | `30` | 0 to 300 | Damage at the middle of a shell's burst. artillery 0 to 300, the game's 30. |
| `big.<id>.shell_radius` | `number` | `16` | 3 to 60 | A shell's burst radius, m. artillery 3 to 60, the game's 16. |
| `big.<id>.gas` | `number` | `1` | 0 to 1 | 1: its shells leave gas. artillery 0 to 1, the game's 1. |
| `big.<id>.gas_dps` | `number` | `7` | 0 to 100 | Damage a second to a TSF in the gas. artillery 0 to 100, the game's 7. |
| `big.<id>.gas_radius` | `number` | `26` | 8 to 60 | A gas cloud's radius, m. artillery 8 to 60, the game's 26. |
| `big.<id>.gas_s` | `number` | `14` | 2 to 60 | Seconds a gas cloud lasts. artillery 2 to 60, the game's 14. |
| `big.<id>.smoke` | `number` | `0` | 0 to 1 | 1: its shells leave smoke by the BETA, which AI wingmen can't see into. artillery 0 to 1, the game's 0. |
| `big.<id>.smoke_radius` | `number` | `48` | 10 to 90 | A smoke bank's radius, m. artillery 10 to 90, the game's 48. |
| `big.<id>.smoke_s` | `number` | `25` | 3 to 90 | Seconds a smoke bank lasts. artillery 3 to 90, the game's 25. |
| `big.<id>.knee_hp` | `number` | `120` | 10 to 5000 | Each knee's hit points. fort_laser 10 to 5000, the game's 120. |
| `big.<id>.slam` | `number` | `30` | 0 to 500 | Damage of the cord's blow. fort_laser 0 to 500, the game's 30. |
| `big.<id>.nodes` | `number` | `9` | 1 to 9 | Laser eyes that work. fort_laser 1 to 9, the game's 9. |
| `big.<id>.node_hp` | `number` | `60` | 5 to 5000 | Each eye's hit points. fort_laser 5 to 5000, the game's 60. |
| `big.<id>.laser_range` | `number` | `3000` | 100 to 12000 | The lasers' range, m. fort_laser 100 to 12000, the game's 3000. |
| `big.<id>.laser_dmg` | `number` | `45` | 0 to 1000 | A beam's damage. 150 or more kills at once. fort_laser 0 to 1000, the game's 45. |
| `big.<id>.charge_s` | `number` | `3.5` | 1.5 to 20 | Seconds an eye charges before it fires. fort_laser 1.5 to 20, the game's 3.5. |
| `big.<id>.at_once` | `number` | `3` | 1 to 9 | Eyes charging or firing at the same time. fort_laser 1 to 9, the game's 3. |
| `big.<id>.volley` | `number` | `0` | 0 to 1 | 1: they fire together at one pilot. 0: one after another. fort_laser 0 to 1, the game's 0. |
| `big.<id>.low_m` | `number` | `15` | 10 to 100 | A pilot below this height can't be fired at, m. fort_laser 10 to 100, the game's 15. |
| `big.<id>.cool_spread_s` | `number` | `0` | 0 to 60 | Up to this many more seconds of rest after an eye's shot, at random. fort_laser 0 to 60, the game's 0. |
| `big.<id>.gap_s` | `number` | `0.3` | 0.3 to 60 | Seconds between one eye (or volley) starting to charge and the next. fort_laser 0.3 to 60, the game's 0.3. |
| `big.<id>.pick` | `number` | `0` | 0 to 2 | Whom it fires at first with volley 0. 0: whoever the fewest eyes are on, then the nearest. 1: the highest. 2: the furthest. fort_laser 0 to 2, the game's 0. |
| `big.<id>.drop_s` | `number` | `0` | 0 to 60 | An eye gives its charge up once its target has been out of sight this long, s. 0: never. fort_laser 0 to 60, the game's 0. |
| `big.<id>.ground_block` | `number` | `1` | 0 to 1 | 1: hills hide you from it. fort_laser 0 to 1, the game's 1. |
| `big.<id>.building_block` | `number` | `1` | 0 to 1 | 1: buildings hide you from it. fort_laser 0 to 1, the game's 1. |
| `big.<id>.bodies_block` | `number` | `0` | 0 to 1 | 1: its eyes hold their fire for BETA in the way. fort_laser 0 to 1, the game's 0. |
| `big.<id>.strike_r` | `number` | `95` | 30 to 300 | It leaps at you from this close, m. alpha 30 to 300, the game's 95. |
| `big.<id>.strike_cd_min` | `number` | `4.5` | 0.5 to 60 | The shortest wait between leaps, s. alpha 0.5 to 60, the game's 4.5. |
| `big.<id>.strike_cd_max` | `number` | `8` | 0.5 to 60 | The longest wait between leaps, s. alpha 0.5 to 60, the game's 8. |
| `big.<id>.smash_dmg` | `number` | `22` | 0 to 200 | Its slam's damage to the torso. Its other blows go up and down with it. alpha 0 to 200, the game's 22. |
| `big.<id>.evade_cd` | `number` | - | 0.2 to 60 | The shortest wait between dodges, s. alpha 0.2 to 60, the game's 0.75; reaver 0.3 to 60, the game's 1.8. |
| `big.<id>.jump_v` | `number` | `100` | 30 to 250 | How fast it hops, m/s. Its dodge, leap and run go up and down with it. alpha 30 to 250, the game's 100. |
| `big.<id>.hunts` | `number` | `0` | 0 to 1 | 0: it hits and runs. 1: it keeps coming. alpha 0 to 1, the game's 0. |
| `big.<id>.cleave_dmg` | `number` | `38` | 0 to 200 | The cleave's damage. reaver 0 to 200, the game's 38. |
| `big.<id>.snare_dmg` | `number` | `26` | 0 to 200 | The close-range snare blow's damage. reaver 0 to 200, the game's 26. |
| `big.<id>.lunge_dmg` | `number` | `32` | 0 to 200 | The lunge's damage. reaver 0 to 200, the game's 32. |
| `big.<id>.chain_dmg` | `number` | `46.4` | 0 to 200 | Damage of the chain's last dash. reaver 0 to 200, the game's 46.4. |
| `big.<id>.slam_dmg` | `number` | `18` | 0 to 200 | Damage of the whip's slam. reaver 0 to 200, the game's 18. |
| `big.<id>.attack_cd` | `number` | `1.6` | 0.3 to 30 | The shortest wait between attacks, s. The longest is twice that. reaver 0.3 to 30, the game's 1.6. |
| `big.<id>.run_speed` | `number` | `34` | 15 to 47 | How fast it runs, m/s. reaver 15 to 47, the game's 34. |
| `big.<id>.dash_speed` | `number` | `430` | 100 to 430 | The most its lunge and its chain's last dash reach, m/s. reaver 100 to 430, the game's 430. |
| `big.<id>.cleave` | `number` | `1` | 0 to 1 | 1: it has the cleave. reaver 0 to 1, the game's 1. |
| `big.<id>.snare` | `number` | `1` | 0 to 1 | 1: it has the snare blow. reaver 0 to 1, the game's 1. |
| `big.<id>.lunge` | `number` | `1` | 0 to 1 | 1: it has the lunge. reaver 0 to 1, the game's 1. |
| `big.<id>.chain` | `number` | `1` | 0 to 1 | 1: it has the chain of dashes. reaver 0 to 1, the game's 1. |

## Pilots and AI

<a id="custom-pilot"></a>

### A custom pilot's settings: `custom_pilots/<folder>/pilot.json`

- **Path:** `custom_pilots/<folder>/pilot.json`
- **Also:** `custom_pilots/<name>.json`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** no
- **New files:** yes
- **Read by:** `scripts/custom_pilots.gd:_add`, `scripts/custom_pilots.gd:set_background`, `scripts/pilot_ranks.gd:own`
- **Docs:** `docs/MODDING.md#custom-pilots`, `docs/MODDING.md#one-pilots-own-ai`

Optional settings for a character of your own (MODS > CUSTOM PILOTS): its name, size, shading, the AI chat background, and how it flies and fights in place of the pilot it replaces. Beside the .vrm / .glb in custom_pilots/ next to NDIV.exe, or in a mod's `custom_pilots/<folder>/`.

Notes:

- Outside data/: never patched, never in the multiplayer key. Only this machine sees the character; the AI runs on the host, so the host's pilot.json decides how it flies.
- A character that's a lone file reads `<name>.json` beside it, in the player's custom_pilots folder only. A mod's character must be a folder (`custom_pilots/<folder>/` in the zip) to bring its own pilot.json.
- For a mod's character the menu's changes (the background) go to the player's `custom_pilots/<id>.json`, read over the mod's pilot.json.
- skill / melee / style are checked by PilotRanks.own: chances (skill poor_pick, hesitate, freeze, dash, flank, hd, reverse, blind; melee read_p, parry, whiff, vary, panic, counter, tactics, lunge, feint) 0-1, the rest 0-20. They win over the replaced roster member's own keys.
- Not a JSON object: read as {} (the defaults).

Example:

```json
{
  "name": "SHIRO",
  "height": 1.0,
  "skill": {
    "react": 0.5,
    "aim_turn": 1.6
  },
  "melee": {
    "parry": 0.8,
    "tempo": [
      0.6,
      1.2
    ]
  },
  "style": {
    "range": "close",
    "blade": 0.9
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `name` | `string` | `"<the folder or file name, _ as spaces>"` | - | The name it goes by (a base recruit takes it). Capitals, one line, no []{}&lt;>\"%, 24 characters at most; empty: PILOT. |
| `height` | `number` | `1.0` | 0.6 to 1.4 | Its size, times a pilot's (not a number: 1). |
| `unlit` | `bool` | `false` | - | true leaves an anime model's flat shading alone (only JSON true counts). |
| `background` | `string` | `""` | - | Who they are and how they talk: the AI chat reads it before every reply, in place of the pilot's personality. 3000 characters at most; a character with one can't be dated. |
| `skill` | `object` | `{}` | - | Its own gun / movement skill over the class's, key by key (unknown keys and non-numbers dropped, logged). |
| `skill.react` | `number` | - | 0 to 20 | Multiplies its reaction times (firing on a new target, reading a charge, raising the shield...): lower is quicker. Its own value over its class's. |
| `skill.aim_turn` | `number` | - | 0 to 20 | Multiplies how fast its aim swings onto a target (110 deg/s at 1). Its own value over its class's. |
| `skill.wobble` | `number` | - | 0 to 20 | Multiplies its aim's tremor (1.1 deg at 1). Its own value over its class's. |
| `skill.spread` | `number` | - | 0 to 20 | Extra spread on every shot, in radians, on top of the gun's own. Its own value over its class's. |
| `skill.lead_err` | `number` | - | 0 to 20 | A per-target aim error in radians: leading a target badly. Its own value over its class's. |
| `skill.fire_cone` | `number` | - | 0 to 20 | Degrees its aim may be off the target before it fires. Its own value over its class's. |
| `skill.poor_pick` | `number` | - | 0 to 1 | Chance (0-1) a new target is just whatever is near, not the best one. Its own value over its class's. |
| `skill.steer` | `number` | - | 0 to 20 | Multiplies the pull back to its place in formation. Its own value over its class's. |
| `skill.damp` | `number` | - | 0 to 20 | Multiplies formation damping: under 1 it overshoots its place. Its own value over its class's. |
| `skill.drift` | `number` | - | 0 to 20 | Multiplies its wander round its place and how far it strays from its fight spot. Its own value over its class's. |
| `skill.fight_accel` | `number` | - | 0 to 20 | Multiplies its acceleration moving about the fight. Its own value over its class's. |
| `skill.order_lag` | `number` | - | 0 to 20 | Seconds before it follows the lead's change of movement mode. Its own value over its class's. |
| `skill.hesitate` | `number` | - | 0 to 1 | Chance a second, while fighting, of a muddled 0.6-1.6 s stall. Its own value over its class's. |
| `skill.freeze` | `number` | - | 0 to 1 | The same stall chance with a Grappler-class near its target. Its own value over its class's. |
| `skill.fidget` | `number` | - | 0 to 20 | Multiplies the weave round its flank spot outside the HOLD / ENGAGE fight (style, not skill). Its own value over its class's. |
| `skill.dash` | `number` | - | 0 to 1 | Chance (0-1) it dashes out of a Destroyer-class charge it has read. Its own value over its class's. |
| `skill.qd_chain` | `number` | - | 0 to 20 | Quick dashes chained in one evasion. Its own value over its class's. |
| `skill.qd_combat` | `number` | - | 0 to 20 | Sideways combat quick-dashes a second with BETA within 110 m (each costs propellant). Its own value over its class's. |
| `skill.jink` | `number` | - | 0 to 20 | Multiplies its chance of reading a Grappler-class slam and jinking clear. Its own value over its class's. |
| `skill.chaff_at` | `number` | - | 0 to 20 | Seconds a Laser-class charges on it before it fires chaff. Its own value over its class's. |
| `skill.flank` | `number` | - | 0 to 1 | 0-1: how boldly it flanks, its spot wider and further forward (outside the HOLD / ENGAGE fight). Its own value over its class's. |
| `skill.shake` | `number` | - | 0 to 20 | Multiplies the time between the dodges that shake off clinging Tank-class. Its own value over its class's. |
| `skill.guard` | `number` | - | 0 to 20 | Shots a second it spends shooting Tank-class off a flight mate they cling to. Its own value over its class's. |
| `skill.hd` | `number` | - | 0 to 1 | 0-1: how well it uses the HARD DASH (at the right moments, fuel kept back). Its own value over its class's. |
| `skill.reverse` | `number` | - | 0 to 1 | Chance a look that, on a strike pass with BETA behind, it turns and flies on backwards, firing. Its own value over its class's. |
| `skill.blind` | `number` | - | 0 to 1 | Chance it turns round without checking what's ahead. Its own value over its class's. |
| `melee` | `object` | `{}` | - | Its own blade keys over the class's, key by key (unknown keys and non-numbers dropped, logged). |
| `melee.read` | `number` | - | 0 to 20 | Seconds to act on a blow it has read; also how soon it sees an opening and takes up the blade. Its own value over its class's. |
| `melee.read_p` | `number` | - | 0 to 1 | Chance it reads a blow coming at all (with tactics: that it sees an opening). Its own value over its class's. |
| `melee.parry` | `number` | - | 0 to 1 | Chance it parries a blow it read (else it guards, or dodges a slam). Its own value over its class's. |
| `melee.timing` | `number` | - | 0 to 20 | Seconds of error in the timing of its parries, dodges and cuts. Its own value over its class's. |
| `melee.whiff` | `number` | - | 0 to 1 | Chance a second it misjudges the distance and swings from out of reach. Its own value over its class's. |
| `melee.space` | `number` | - | 0 to 20 | Metres of error in the distance it keeps from its foe and in its landings. Its own value over its class's. |
| `melee.tell` | `number` | - | 0 to 20 | Seconds of wind-up before a cut: what a foe reads. Its own value over its class's. |
| `melee.vary` | `number` | - | 0 to 1 | Chance a cut comes from another angle than straight down; how much it circles. Its own value over its class's. |
| `melee.recover` | `number` | - | 0 to 20 | Multiplies its recovery after a cut, a parry stun or a hit (used held to 0.8-1.8 for a cut, 0.8-1.6 for a stun). Its own value over its class's. |
| `melee.panic` | `number` | - | 0 to 1 | Chance a second under pressure that it panics: wild swings, or it bolts. Its own value over its class's. |
| `melee.counter` | `number` | - | 0 to 1 | Chance it cuts straight back after a parry. Its own value over its class's. |
| `melee.tactics` | `number` | - | 0 to 1 | 0-1 fight sense: foe and mode, the drive-by's speed; 0.75+ waits out of a Fort-class's reach. Its own value over its class's. |
| `melee.pass_err` | `number` | - | 0 to 20 | Metres of error in a drive-by's line and height. Its own value over its class's. |
| `melee.lunge` | `number` | - | 0 to 1 | Chance it boosts in over the last metres. Its own value over its class's. |
| `melee.feint` | `number` | - | 0 to 1 | Chance a wind-up is a feint. Its own value over its class's. |
| `melee.draw` | `number` | - | 0 to 20 | Multiplies the time to draw the blade. Its own value over its class's. |
| `melee.tempo` | `array<number>` | - | 0.1 to 20 | [shortest, longest] seconds between its attacks. Its own [min, max]: min held to 0.1-20, max to min-20. |
| `style` | `object` | `{}` | - | How it fights. |
| `style.range` | `string` | - | one of `close`, `mid`, `long` | How far from the BETA it fights in the jump-mode fight: close ~140 m, mid ~330 m (the usual), long ~420 m. Wins over a mission's squad_style. |
| `style.blade` | `number` | - | 0 to 1 | Chance it takes up the blade when something big comes close, in place of its class's. |

<a id="pilot-ranks"></a>

### Pilot classes and AI skill: `data/pilot_ranks.json`

- **Path:** `data/pilot_ranks.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pilot_ranks.gd:data`, `scripts/wingman_core.gd:set_skill`, `scripts/melee_ai.gd:setup`, `scripts/pilot_gen.gd`, `scripts/pilots.gd`
- **Docs:** `docs/MODDING.md#pilot-skill-and-ai-behaviour`

The PILOT CLASSES (ROOKIE to the hidden KENSEI): what promotes a pilot, and how every AI pilot of each class shoots, moves, dodges and fights with the blade. Also ACE blade styles, recruits' class odds and story characters' fixed classes.

Notes:

- Best changed with a patch (patches/&lt;mod id>/data/pilot_ranks.json): classes have "id", so {"classes": {"__merge_by_id": [...]}} changes one class's keys.
- Class skill and melee values have no clamp; only a pilot's own keys (pilot.json, a roster record) are held to 0-1 / 0-20. Unknown skill keys in a class are ignored.
- How readily a pilot takes up the blade isn't in the file: MeleeAI.WANT by class or ace style (ROOKIE 0, PILOT 0.12, VETERAN 0.3, ACE 0.45; styles kenjutsu 0.9, berserker 0.95, duelist 0.6, gunner 0.15, steady 0.4); a new style or class: 0.2.
- Under data/: in multiplayer everyone needs the same; the AI runs on the host.

Example:

```json
{
  "classes": {
    "__merge_by_id": [
      {
        "id": "ROOKIE",
        "skill": {
          "react": 1.3,
          "wobble": 1.5
        }
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `default_grade` | `string` | `"C"` | one of `D`, `C`, `B`, `A`, `S` | The letter a mission counts as when it has no DIFFICULTY and no story letter. |
| `xp` | `object` | `{}` | - | The XP a completed mission gives, by its final roll (else its DIFFICULTY). |
| `xp._<comment>` | `any` | - | - | A comment: not read. |
| `xp.D` | `int` | `0` | - | XP for a completed mission at D. |
| `xp.C` | `int` | `0` | - | XP for a completed mission at C. |
| `xp.B` | `int` | `0` | - | XP for a completed mission at B. |
| `xp.A` | `int` | `0` | - | XP for a completed mission at A. |
| `xp.S` | `int` | `0` | - | XP for a completed mission at S. |
| `story_grades` | `object` | `{}` | - | A story mission's fixed letter for promotions, by mission id. |
| `story_grades._<comment>` | `any` | - | - | A comment: not read. |
| `story_grades.<mission_id>` | `string` | - | one of `D`, `C`, `B`, `A`, `S` | That mission's letter. |
| `classes` | `array<object>` | required | - | The PILOT CLASSES, lowest first; the last one is the hidden top class (never a recruit's). Missing file: one ROOKIE. |
| `classes[].id` | `string` | required | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | The class id. Keep the game's five (ROOKIE, PILOT, VETERAN, ACE, KENSEI): the code names them in many places. |
| `classes[].name` | `string` | `"<the id>"` | - | The class's name as shown ("[VETERAN]"). |
| `classes[].short` | `string` | `"<the id's first 3 letters>"` | - | The 3-letter badge on the HUD roster. |
| `classes[].colour` | `color` | `"#9aa4ad"` | - | The badge colour, "#rrggbb". |
| `classes[].hidden` | `bool` | `false` | - | The hidden class: shown as hidden_name until anyone on the base or account reaches it; an AI given it fights with the blade as an ACE. |
| `classes[].hidden_name` | `string` | `"???"` | - | Its name while hidden. |
| `classes[].closed` | `bool` | `false` | - | No promotions into this class; a pilot who already has it keeps it. An ACE's record then reads TOP CLASS. |
| `classes[].ja` | `string` | - | - | Not read by the game (a note / leftover). (a Japanese name) |
| `classes[].title` | `string` | - | - | Not read by the game (a note / leftover). (the localisation template lists it) |
| `classes[].needs` | `object` | `{}` | - | What promotes a pilot INTO this class (none: the starting class). |
| `classes[].needs.xp` | `int` | - | - | The total XP to reach this class. Without it, grade and count are the need; with it, count is only a further need if written. |
| `classes[].needs.grade` | `string` | `"C"` | one of `D`, `C`, `B`, `A`, `S` | Completed missions count at this letter or better. |
| `classes[].needs.count` | `int` | `1` | - | How many such completed missions. |
| `classes[].needs.flawless` | `int` | - | - | Also this many S completions with nobody lost. |
| `classes[].needs.kills` | `int` | - | - | Also this many lifetime kills. |
| `classes[].skill` | `object` | `{}` | - | The guns, movement and evasion an AI pilot of this class flies with; a key left out keeps its default. |
| `classes[].skill.react` | `number` | `1.0` | - | Multiplies its reaction times (firing on a new target, reading a charge, raising the shield...): lower is quicker. |
| `classes[].skill.aim_turn` | `number` | `1.0` | - | Multiplies how fast its aim swings onto a target (110 deg/s at 1). |
| `classes[].skill.wobble` | `number` | `1.0` | - | Multiplies its aim's tremor (1.1 deg at 1). |
| `classes[].skill.spread` | `number` | `0.0` | - | Extra spread on every shot, in radians, on top of the gun's own. |
| `classes[].skill.lead_err` | `number` | `0.0` | - | A per-target aim error in radians: leading a target badly. |
| `classes[].skill.fire_cone` | `number` | `4.0` | - | Degrees its aim may be off the target before it fires. |
| `classes[].skill.poor_pick` | `number` | `0.0` | - | Chance (0-1) a new target is just whatever is near, not the best one. |
| `classes[].skill.steer` | `number` | `1.0` | - | Multiplies the pull back to its place in formation. |
| `classes[].skill.damp` | `number` | `1.0` | - | Multiplies formation damping: under 1 it overshoots its place. |
| `classes[].skill.drift` | `number` | `1.0` | - | Multiplies its wander round its place and how far it strays from its fight spot. |
| `classes[].skill.fight_accel` | `number` | `1.0` | - | Multiplies its acceleration moving about the fight. |
| `classes[].skill.order_lag` | `number` | `0.0` | - | Seconds before it follows the lead's change of movement mode. |
| `classes[].skill.hesitate` | `number` | `0.0` | - | Chance a second, while fighting, of a muddled 0.6-1.6 s stall. |
| `classes[].skill.freeze` | `number` | `0.0` | - | The same stall chance with a Grappler-class near its target. |
| `classes[].skill.fidget` | `number` | `1.0` | - | Multiplies the weave round its flank spot outside the HOLD / ENGAGE fight (style, not skill). |
| `classes[].skill.dash` | `number` | `1.0` | - | Chance (0-1) it dashes out of a Destroyer-class charge it has read. |
| `classes[].skill.qd_chain` | `number` | `1.0` | - | Quick dashes chained in one evasion. |
| `classes[].skill.qd_combat` | `number` | `0.0` | - | Sideways combat quick-dashes a second with BETA within 110 m (each costs propellant). |
| `classes[].skill.jink` | `number` | `1.0` | - | Multiplies its chance of reading a Grappler-class slam and jinking clear. |
| `classes[].skill.chaff_at` | `number` | `0.6` | - | Seconds a Laser-class charges on it before it fires chaff. |
| `classes[].skill.flank` | `number` | `0.0` | - | 0-1: how boldly it flanks, its spot wider and further forward (outside the HOLD / ENGAGE fight). |
| `classes[].skill.shake` | `number` | `1.0` | - | Multiplies the time between the dodges that shake off clinging Tank-class. |
| `classes[].skill.guard` | `number` | `0.0` | - | Shots a second it spends shooting Tank-class off a flight mate they cling to. |
| `classes[].skill.hd` | `number` | `0.7` | - | 0-1: how well it uses the HARD DASH (at the right moments, fuel kept back). |
| `classes[].skill.reverse` | `number` | `0.6` | - | Chance a look that, on a strike pass with BETA behind, it turns and flies on backwards, firing. |
| `classes[].skill.blind` | `number` | `0.0` | - | Chance it turns round without checking what's ahead. |
| `classes[].melee` | `object` | `{}` | - | The blade AI (Type-79) of this class. Write every key: one left out counts as 0. |
| `classes[].melee.read` | `number` | `0` | - | Seconds to act on a blow it has read; also how soon it sees an opening and takes up the blade. Left out: 0. (VETERAN: 0.26.) |
| `classes[].melee.read_p` | `number` | `0` | - | Chance it reads a blow coming at all (with tactics: that it sees an opening). Left out: 0. (VETERAN: 0.72.) |
| `classes[].melee.parry` | `number` | `0` | - | Chance it parries a blow it read (else it guards, or dodges a slam). Left out: 0. (VETERAN: 0.45.) |
| `classes[].melee.timing` | `number` | `0` | - | Seconds of error in the timing of its parries, dodges and cuts. Left out: 0. (VETERAN: 0.09.) |
| `classes[].melee.whiff` | `number` | `0` | - | Chance a second it misjudges the distance and swings from out of reach. Left out: 0. (VETERAN: 0.1.) |
| `classes[].melee.space` | `number` | `0` | - | Metres of error in the distance it keeps from its foe and in its landings. Left out: 0. (VETERAN: 2.2.) |
| `classes[].melee.tell` | `number` | `0` | - | Seconds of wind-up before a cut: what a foe reads. Left out: 0. (VETERAN: 0.52.) |
| `classes[].melee.vary` | `number` | `0` | - | Chance a cut comes from another angle than straight down; how much it circles. Left out: 0. (VETERAN: 0.7.) |
| `classes[].melee.recover` | `number` | `0` | - | Multiplies its recovery after a cut, a parry stun or a hit (used held to 0.8-1.8 for a cut, 0.8-1.6 for a stun). Left out: 0. (VETERAN: 1.05.) |
| `classes[].melee.panic` | `number` | `0` | - | Chance a second under pressure that it panics: wild swings, or it bolts. Left out: 0. (VETERAN: 0.015.) |
| `classes[].melee.counter` | `number` | `0` | - | Chance it cuts straight back after a parry. Left out: 0. (VETERAN: 0.55.) |
| `classes[].melee.tactics` | `number` | `0` | - | 0-1 fight sense: foe and mode, the drive-by's speed; 0.75+ waits out of a Fort-class's reach. Left out: 0. (VETERAN: 0.82.) |
| `classes[].melee.pass_err` | `number` | `0` | - | Metres of error in a drive-by's line and height. Left out: 0. (VETERAN: 3.2.) |
| `classes[].melee.lunge` | `number` | `0` | - | Chance it boosts in over the last metres. Left out: 0. (VETERAN: 0.55.) |
| `classes[].melee.feint` | `number` | `0` | - | Chance a wind-up is a feint. Left out: 0. (VETERAN: 0.0.) |
| `classes[].melee.draw` | `number` | `0` | - | Multiplies the time to draw the blade. Left out: 0. (VETERAN: 1.0.) |
| `classes[].melee.tempo` | `array<number>` | `[1.0, 2.1]` | - | [shortest, longest] seconds between its attacks. Not a 2-number list: [1.0, 2.1]. |
| `classes[].melee.player_only` | `bool` | - | - | Does nothing: dropped before use. "hidden" is what keeps an AI from flying the class's blade block. |
| `ace_styles` | `object` | `{}` | - | Blade styles laid over an ACE's melee block, one picked per pilot by weight. |
| `ace_styles._<comment>` | `any` | - | - | A comment: not read. |
| `ace_styles.<style>` | `object` | - | - | One style: "w", "name" and any melee keys. |
| `ace_styles.<style>.w` | `number` | - | - | Its weight in the pick (left out: never picked, except by cast). |
| `ace_styles.<style>.name` | `string` | `"<the style id in capitals>"` | - | Its name in the log and test pages. |
| `ace_styles.<style>.read` | `number` | - | - | Seconds to act on a blow it has read; also how soon it sees an opening and takes up the blade. Laid over the ACE class's value. |
| `ace_styles.<style>.read_p` | `number` | - | - | Chance it reads a blow coming at all (with tactics: that it sees an opening). Laid over the ACE class's value. |
| `ace_styles.<style>.parry` | `number` | - | - | Chance it parries a blow it read (else it guards, or dodges a slam). Laid over the ACE class's value. |
| `ace_styles.<style>.timing` | `number` | - | - | Seconds of error in the timing of its parries, dodges and cuts. Laid over the ACE class's value. |
| `ace_styles.<style>.whiff` | `number` | - | - | Chance a second it misjudges the distance and swings from out of reach. Laid over the ACE class's value. |
| `ace_styles.<style>.space` | `number` | - | - | Metres of error in the distance it keeps from its foe and in its landings. Laid over the ACE class's value. |
| `ace_styles.<style>.tell` | `number` | - | - | Seconds of wind-up before a cut: what a foe reads. Laid over the ACE class's value. |
| `ace_styles.<style>.vary` | `number` | - | - | Chance a cut comes from another angle than straight down; how much it circles. Laid over the ACE class's value. |
| `ace_styles.<style>.recover` | `number` | - | - | Multiplies its recovery after a cut, a parry stun or a hit (used held to 0.8-1.8 for a cut, 0.8-1.6 for a stun). Laid over the ACE class's value. |
| `ace_styles.<style>.panic` | `number` | - | - | Chance a second under pressure that it panics: wild swings, or it bolts. Laid over the ACE class's value. |
| `ace_styles.<style>.counter` | `number` | - | - | Chance it cuts straight back after a parry. Laid over the ACE class's value. |
| `ace_styles.<style>.tactics` | `number` | - | - | 0-1 fight sense: foe and mode, the drive-by's speed; 0.75+ waits out of a Fort-class's reach. Laid over the ACE class's value. |
| `ace_styles.<style>.pass_err` | `number` | - | - | Metres of error in a drive-by's line and height. Laid over the ACE class's value. |
| `ace_styles.<style>.lunge` | `number` | - | - | Chance it boosts in over the last metres. Laid over the ACE class's value. |
| `ace_styles.<style>.feint` | `number` | - | - | Chance a wind-up is a feint. Laid over the ACE class's value. |
| `ace_styles.<style>.draw` | `number` | - | - | Multiplies the time to draw the blade. Laid over the ACE class's value. |
| `ace_styles.<style>.tempo` | `array<number>` | - | - | [shortest, longest] seconds between its attacks. Laid over the ACE class's. |
| `ace_styles.cast` | `object` | `{}` | - | A story pilot's fixed style, by chat id. |
| `ace_styles.cast.<cast_id>` | `string` | - | - | The style id for that pilot ("kurenai": "duelist"). |
| `recruits` | `object` | `{}` | - | A new recruit's class odds, by the player's (the host's) class. |
| `recruits._<comment>` | `any` | - | - | A comment: not read. |
| `recruits.<class>` | `object` | - | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | The odds when the player is this class. |
| `recruits.<class>.<class>` | `number` | `0` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | Chance (0-1) a recruit is that class; what's left over is the first class. Never the last (hidden) class. |
| `zero_start` | `string` | `"VETERAN"` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | Zero wing's class when they join the roster. |
| `cast` | `object` | `{}` | - | Fixed classes for story characters the roster doesn't hold, by chat id. |
| `cast.<chat_id>` | `string` | - | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | That character's class ("kurenai": "ACE"). |
| `officers` | `array<string>` | `[]` | - | Chat ids who keep a commanding officer's manner in AI chat whatever the classes. |
| `migrate` | `object` | `{}` | - | A generated pilot from a save before classes: its class by sorties flown. |
| `migrate._<comment>` | `any` | - | - | A comment: not read. |
| `migrate.<class>` | `int` | - | one of `VETERAN`, `PILOT` | Sorties for that class (only VETERAN and PILOT are checked). |

<a id="player-callsigns"></a>

### The campaign character's callsign list: `data/player_callsigns.json`

- **Path:** `data/player_callsigns.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/pilots.gd:curated_groups`, `scripts/callsign_picker.gd:_groups`
- **Docs:** `docs/MODDING.md#what-a-mod-is`, `docs/MODDING.md#when-something-goes-wrong`, `tools/modkit/README.txt 6`, `mods_example/example_callsigns`

The callsigns offered to the campaign character on the enlist screen, under headings. A sortie pilot picks from the whole pool (data/pilot_pool.json) instead.

Notes:

- In Mods.LOCAL_ONLY: left out of the multiplayer key, so a guest with this mod can join any host; the host settles a clash of callsigns.
- groups has no "id": a patch replaces the whole list.
- With no usable callsign at all the random pick is "PILOT".

Example:

```json
{
  "groups": [
    {
      "name": "CALLSIGNS",
      "callsigns": [
        "FROST",
        "KAGE",
        "RONIN"
      ]
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `groups` | `array<object>` | `[]` | - | The picker's groups, in order. |
| `groups[].name` | `string` | `""` | - | The group's heading. |
| `groups[].callsigns` | `array<string>` | `[]` | - | Callsigns, each one a data/pilot_pool.json callsign's "en" exactly (the voices only have name clips for those); any other is skipped, and a group left empty is dropped. |

<a id="after-action"></a>

### After-action: the wing without you: `data/after_action.json`

- **Path:** `data/after_action.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/after_action.gd:rules`, `scripts/after_action.gd:resolve`, `scripts/after_action.gd:_risk`, `scripts/after_action.gd:_cause`, `scripts/after_action.gd:_last_stand`, `scripts/after_action.gd:_build`, `scripts/flight_two.gd:resolve`

When the last human pilot dies in a sortie, the rest is resolved from the moment: each AI wingman's KIA chance and cause, whether the flight presses on, their last-stand kills, and the timing of the sequence. Flight 2's off-screen sorties use the same odds and causes.

Notes:

- Every number is a probability or an addition to one. Most keys are read without a fallback: write them all (a patch is safest).
- LASER STRIKE, OUT OF PROPELLANT and JUMP UNIT LOST are named in the code (deaths with no BETA near); OVERRUN is the fall-back.
- Deterministic from the sortie seed and the moment: every machine works out the same.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `stage_depth` | `object` | required | - | How deep in BETA country each sortie stage is (0 our side, 1 in the nest). |
| `stage_depth._<comment>` | `any` | - | - | A comment: not read. |
| `stage_depth.<stage>` | `number` | - | 0 to 1; one of `start`, `front`, `push`, `find`, `arty`, `kill`, `exit`, `extra`, `rtb` | That stage's depth. |
| `stage_depth._default` | `number` | required | - | Read, despite the underscore: the depth of any stage not listed. |
| `beyond_line` | `array<string>` | `[]` | - | Stages past the line (distance there adds risk). |
| `kia` | `object` | required | - | One wingman's chance of not making it back: the sum of these, held to min..max. |
| `kia._<comment>` | `any` | - | - | A comment: not read. |
| `kia.base` | `number` | required | - | Every wingman's base KIA chance. |
| `kia.depth` | `number` | required | - | x the stage's depth in BETA country. |
| `kia.depth_km` | `number` | required | - | x km past the line. |
| `kia.depth_km_cap` | `number` | required | - | The most depth_km adds. |
| `kia.hull` | `number` | required | - | x (1 - the machine's mean part health). |
| `kia.jump_lost` | `number` | required | - | A jump unit lost. |
| `kia.downed` | `number` | required | - | Downed. |
| `kia.pinned` | `number` | required | - | Pinned (in place of downed). |
| `kia.latched_each` | `number` | required | - | Per Tank-class on the hull. |
| `kia.latched_cap` | `number` | required | - | The most latched adds. |
| `kia.ejected` | `number` | required | - | Out of the machine. |
| `kia.ejected_depth` | `number` | required | - | Out of the machine, x depth. |
| `kia.self_destruct_armed` | `number` | required | - | Self-destruct armed (KIA certain). |
| `kia.fuel` | `number` | required | - | x the propellant shortfall to the line. |
| `kia.ammo` | `number` | required | - | x (1 - rounds left). |
| `kia.density` | `number` | required | - | x min(BETA near / density_full, 1). |
| `kia.density_full` | `number` | required | - | BETA near for the full density share. |
| `kia.inside_formation` | `number` | required | - | Inside the BETA formation. |
| `kia.destroyer_each` | `number` | required | - | Per Destroyer-class near. |
| `kia.destroyer_cap` | `number` | required | - | The most destroyers add. |
| `kia.lasers` | `number` | required | - | x the objective's Laser-class left x depth. |
| `kia.veteran` | `number` | required | - | x min(sorties / veteran_full, 1) (negative: experience helps). |
| `kia.veteran_full` | `number` | required | - | Sorties for the full veteran share. |
| `kia.zero_sorties` | `number` | required | - | Sorties Zero wing count as. |
| `kia.cascade` | `number` | required | - | Per wingman already lost. |
| `kia.alone` | `number` | required | - | The last one left. |
| `kia.leaderless` | `number` | required | - | Slot 01 is gone. |
| `kia.min` | `number` | required | - | Lowest KIA chance. |
| `kia.max` | `number` | required | - | Highest KIA chance. |
| `kia.density_r` | `number` | `350.0` | - | Metres round a wingman that count as near. |
| `kia.tier` | `object` | required | - | Added by the sortie's difficulty tier. |
| `kia.tier.<tier>` | `number` | `0` | one of `hard`, `harder`, `brutal` | That tier's addition. |
| `kia.withdrawn_short` | `number` | `0.04` | - | Added to each when the player went home alone (the gap left). |
| `fair` | `object` | `{}` | - | The player's flight's fairer roll (none: the plain kia odds and no last-stand kills). |
| `fair._<comment>` | `any` | - | - | A comment: not read. |
| `fair.scale` | `number` | `1.0` | - | x the summed risk. |
| `fair.cascade` | `number` | `"<kia.cascade>"` | - | In place of kia's cascade. |
| `fair.max` | `number` | `"<kia.max>"` | - | In place of kia's max (a self-destruct keeps kia's). |
| `fair.class` | `object` | `{}` | - | Added by the pilot's class. |
| `fair.class.<class>` | `number` | `0` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | That class's addition. |
| `fair.kills` | `object` | `{}` | - | Each wingman's last-stand kills (none: no kills). |
| `fair.kills.class` | `object` | required | - | [lo, hi] kills by class (ROOKIE needed: the fallback). |
| `fair.kills.class.<class>` | `array<number>` | - | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | [lo, hi] for that class. |
| `fair.kills.contact_min` | `number` | required | - | The contact share with no BETA near. |
| `fair.kills.press_contact` | `number` | required | - | The contact share at least when pressing on. |
| `fair.kills.downed_k` | `number` | required | - | x kills if downed or pinned. |
| `fair.kills.kia_k` | `array<number>` | required | - | [lo, hi] x kills if they die. |
| `fair.kills.rounds` | `array<number>` | required | - | [lo, hi] rounds fired a kill. |
| `fair.kills.accuracy` | `array<number>` | required | - | [lo, hi] share of rounds that hit. |
| `press` | `object` | required | - | Does the flight press on to finish the objective without you? |
| `press._<comment>` | `any` | - | - | A comment: not read. |
| `press.chance` | `object` | required | - | The chance by stage. |
| `press.chance.<stage>` | `number` | `0` | 0 to 1 | That stage's chance. |
| `press.lasers_pow` | `number` | required | - | x (1 - Laser-class left share) ^ this. |
| `press.risk` | `number` | required | - | Added to every wingman's KIA chance when pressing on. |
| `press.success_base` | `number` | required | - | Its success chance... |
| `press.success_per_survivor` | `number` | required | - | ...plus this per survivor... |
| `press.success_lasers_pow` | `number` | required | - | ...x (1 - Laser-class left share) ^ this... |
| `press.success_max` | `number` | required | - | ...at most this. |
| `causes` | `object` | required | - | A KIA's cause, weighted by what was round them; the name is shown as written (a new one too). |
| `causes._<comment>` | `any` | - | - | A comment: not read. |
| `causes.<cause>` | `object` | - | - | One cause ("OVERRUN", "LASER STRIKE"...). |
| `causes.<cause>.base` | `number` | `0` | - | Its flat weight. |
| `causes.<cause>.lasers` | `number` | `0` | - | x Laser-class left share x depth. |
| `causes.<cause>.density` | `number` | `0` | - | x the BETA round them. |
| `causes.<cause>.downed` | `number` | `0` | - | If downed or pinned. |
| `causes.<cause>.latched` | `number` | `0` | - | x Tank-class on the hull. |
| `causes.<cause>.destroyers` | `number` | `0` | - | x Destroyer-class near. |
| `causes.<cause>.fuel` | `number` | `0` | - | x the propellant shortfall. |
| `causes.<cause>.jump_lost` | `number` | `0` | - | If a jump unit is lost. |
| `causes.<cause>.needs` | `string` | `""` | one of ``, `lasers` | "lasers": never rolled once no Laser-class is alive on the map. |
| `causes.<cause>.scream` | `string` | `""` | one of ``, `lasered`, `panic`, `breached`, `sd`, `eaten` | The dying pilot's radio line kind ("": CP calls and gets nothing). |
| `ejected_cause` | `string` | `"EATEN ALIVE"` | - | The cause for a pilot already out of the machine. |
| `ejected_scream` | `string` | `"eaten"` | - | Their line kind. |
| `scream_share` | `number` | `0.6` | 0 to 1 | Chance a KIA gets its scream. |
| `present` | `object` | required | - | The after-action sequence's timing, seconds. |
| `present._<comment>` | `any` | - | - | A comment: not read. |
| `present.start` | `number` | required | - | After the death, before it starts. |
| `present.wait_max` | `number` | required | - | The longest a line waits for the radio. |
| `present.gap` | `number` | required | - | Between beats. |
| `present.kia_gap` | `number` | required | - | After a loss. |
| `present.tail` | `number` | required | - | Before the debrief after the last line. |

<a id="allies"></a>

### Allied ground units and TSAs: `data/allies.json`

- **Path:** `data/allies.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/allies.gd:_ready`, `scripts/allies_state.gd:DEFS_PATH`, `scripts/allies_units.gd:spawn_group`, `scripts/allies_units.gd:_add_vehicle`, `scripts/allies_units.gd:_think`, `scripts/allies_units.gd:_weapons`, `scripts/allies_units.gd:_round_kind`, `scripts/allies_units.gd:_hurt`, `scripts/allies_mech.gd:_target_for`, `scripts/allies_mech.gd:prewarm_mechs`, `scripts/allies_mech.gd:_walker_water`, `scripts/allies_ballistics.gd:_shot_sound`, `scripts/allies_ballistics.gd:fire_al`, `scripts/allies_audio.gd:_engine_audio`, `scripts/allies_net.gd:EV_FIRE`, `scripts/resupply.gd:_allies_tick`, `scripts/swarm_core.gd:_nx_d_hit`, `scripts/target_id.gd:_friend`

Every allied unit type: tanks, IFVs, jeeps, trucks, rocket launchers, howitzers, the resupply convoy, civilian cars, and the A-6 and A-10 TSAs. A mission's "allies" groups name a type by its id, so changing a type changes every mission that uses it.

Notes:

- Read once when a mission's army is made (Allies._ready). No load-time check: a missing "weapons", weapon "kind" or "range", or a short crew list stops that unit's code with an error.
- Three body kinds: a plain vehicle (a built-in "mesh"; a mod can't add new vehicle models this way), a WALKER ("scene": its own animated .glb, like the A-6), a MECH ("mech": a TSF machine on the A-10's AI). A mech is built for exactly two guns: weapons[0] left, [1] right.
- Ids used by name in code: truck, supply_frame, supply_rig, supply_ammo, supply_fuel (resupply convoy); evac_truck, bus (evacuation); civ_* (fleeing cars; with bus and evac_truck they count as civilians on the target display); howitzer, spg (gun crew animation). The MISSION BUILDER and game operations offer only mbt, ifv, spg, howitzer, mlrs, truck, jeep, a10. A new id works in a mission's "allies" list.
- A mech's or walker's shoulders always carry the AI markings (its number, the Hinomaru).
- Multiplayer: the host runs every unit's brain and settles all damage; clients replay its shots from their own copy of this file (the join key makes it the same).
- Group keys (type, at, count, orders, livery, pace, speed, ammo_k, leash, range_k, held_back ...) belong to the mission's "allies" list, not here.
- Patches: "weapons" is a list of records with "id", so a patch can use __merge_by_id on it (see the example).

Example:

```json
{
  "mbt": {
    "hp": 200,
    "weapons": {
      "__merge_by_id": [
        {
          "id": "main",
          "dmg": 20
        }
      ]
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `<type>` | `object` | - | - | One allied unit type; a mission's "allies" group names it in "type". Keys starting with "_" are skipped. |
| `<type>.name` | `string` | - | - | Not read by the game (a note / leftover). |
| `<type>.mesh` | `string` | `"<type>"` | - | A plain vehicle's model from the game's built-in set (mbt, ifv, jeep, truck, bus, mlrs, howitzer, spg, supply_*, civ_*); an unknown name draws the truck. Left out: the type id. |
| `<type>.tracked` | `bool` | `false` | - | Tracks: turns on the spot and swings to face the front when parked; wheels turn only while rolling. A tracked wreck goes up bigger. |
| `<type>.speed` | `number` | `0.0` | - | Top speed (m/s). 0 or less: it never drives a route (as a towed gun). |
| `<type>.accel` | `number` | `2.0` | - | Acceleration (m/s2); it brakes 1.5x as hard. |
| `<type>.turn` | `number` | `30.0` | - | Turn rate (deg/s). |
| `<type>.hp` | `number` | `50.0` | - | Hit points. |
| `<type>.armour` | `number` | `1.0` | at least 0.1 | Divides BETA bites, claws and gnawing (not a Destroyer's charge, a Fort-class's acid or stinger). |
| `<type>.radius` | `number` | `4.0` | - | Its size for BETA contact (m); a group's default spacing is 2x this + 18 m. |
| `<type>.turret_rate` | `number` | `40.0` | - | Turret (or a walker's torso) swing speed (deg/s). |
| `<type>.gun_rate` | `number` | `15.0` | - | Gun elevation speed (deg/s). |
| `<type>.gun_min` | `number` | `-8.0` | - | Lowest gun elevation (deg). |
| `<type>.gun_max` | `number` | `20.0` | - | Highest gun elevation (deg). |
| `<type>.traverse` | `number` | `360.0` | - | How far the turret swings either way off the nose (deg); 180 or more: all round. |
| `<type>.deploy` | `number` | `0.0` | - | Seconds it must stand still before its indirect and rocket weapons fire. |
| `<type>.towed` | `bool` | `false` | - | true: it never drives a route, it stays where it's put. |
| `<type>.weapons` | `array<object>` | required | - | Its weapons, in order (the first one the turret follows has priority). Write [] for none: left out, the unit's code stops with an error. |
| `<type>.crew` | `array<array>` | `[]` | - | The little crew figures, one list each. |
| `<type>.crew[]` | `array` | - | - | [0] x, [1] y, [2] z m (forward -z), [3] part: "turret" or "hull" (anything else), [4] pose: "stand", "hatch" or "sit" (unknown: stand), [5] yaw deg. All six needed. |
| `<type>.troops` | `int` | `0` | - | Dismounts carried; they get out when it holds with BETA within 1100 m and back in to move. |
| `<type>.always_out` | `any` | - | - | Present (any value, even false): its troops get out whenever it holds still (an engineer squad). |
| `<type>.engine` | `string` | `""` | one of `tank`, `truck`, `` | Engine loop heard nearby: "tank" or "truck" (`audio/sfx/ally_engine_<name>_1.wav`); "" none. |
| `<type>.livery` | `string` or `object` | `""` | - | Paint. A walker: an A-6 preset (charcoal, imperial, un_white, sea_grey, burnt; default charcoal). A mech: a TSF livery preset name (e.g. WARTHOG CAMO). A mission group's own "livery" wins. |
| `<type>.scene` | `res_path` | - | - | An animated .glb (walk, idle, lie_back, knock_back): makes it a WALKER like the A-6, drawn as its own model with torso aiming. |
| `<type>.scene_far` | `res_path` | - | - | Walker: its far model (no shadows). |
| `<type>.mech` | `string` | - | - | A TSF machine id (a10k, f4, f15, or a custom TSF's): makes it a MECH ally flown by the A-10's AI (two guns, hovers on long moves). Unknown id: the default TSF. |
| `<type>.turret_at` | `vec3` | `[0.0, 2.0, 0.0]` | - | Walkers and mechs: the torso's pivot (m, in the hull frame, -z forward). Plain vehicles take theirs from the model. |
| `<type>.height` | `number` | `3.0` | - | Its height (m): the target display's box (default 3); a swimming walker's water effects use it too (default 25 there). |
| `<type>.walk_speed` | `number` | `2.0` | - | Walkers: the speed (m/s) its walk animation is made for; playback scales 0.4x to 1.5x. |
| `<type>.swim_speed` | `number` | `0.0` | - | Walkers: top speed in deep water (m/s), pitched forward on its jets. 0: it doesn't swim. |
| `<type>.swim_accel` | `number` | `1.2` | - | Walkers: acceleration while swimming (m/s2). |
| `<type>.swim_depth` | `number` | `6.0` | - | Walkers: water deeper than this (m) and it swims. |
| `<type>.swim_pitch` | `number` | `35.0` | - | Walkers: how far it pitches forward swimming (deg). |
| `<type>.swim_hip` | `number` | `11.0` | - | Walkers: the height of the swim pitch's pivot (m). |
| `<type>.heat_cool` | `number` | `0.06` | - | Walkers: barrel heat lost a second (1 = red hot). |
| `<type>.trample` | `number` | - | - | Damage a Destroyer's charge does to it (a glancing one 0.4x, 2x while it lies down). Left out: a charge does its full damage. Needed with tank_proof. |
| `<type>.leg_hp` | `number` | - | - | Walkers and mechs: each leg's hit points; BETA hits wear the legs and a broken one throws it down. Left out: no leg damage. |
| `<type>.solid_r` | `number` | `0.0` | - | Walkers and mechs: BETA can't pass inside this radius (m); a Destroyer charging head on is stopped by it. |
| `<type>.tank_proof` | `bool` | `false` | - | Heavy: Tank-class can't topple it and only a few cling on, gnawing does less, only a full-speed Destroyer knocks it over. Needs "trample". |
| `<type>.one_each` | `bool` | `false` | - | Its guns don't take a small BETA another such unit already has (spreads the fire). |
| `<type>.focus` | `number` | - | - | Walkers: it picks the biggest fight across its traverse and faces it; its guns only take BETA within this many degrees of it. |
| `<type>.weapons[]` | `object` | - | - | One weapon. |
| `<type>.weapons[].id` | `string` | - | - | Not read in play; a patch's __merge_by_id finds the weapon by it. |
| `<type>.weapons[].kind` | `string` | required | one of `direct`, `shell`, `indirect`, `rocket` | direct: traced rounds at single BETA; shell: a fast flat HE shell (also into a formation's mass); indirect: an arcing artillery shell at formations (also fires the AL shells of a story cue); rocket: a ripple salvo. |
| `<type>.weapons[].range` | `number` | required | - | How far it engages (m). Direct and shell: also how far the unit looks for BETA (x the group's range_k). |
| `<type>.weapons[].min` | `number` | `0.0` | - | Indirect and rocket: nearest it fires (m). |
| `<type>.weapons[].rate` | `number` | `0.5` | at least 0.001 | Shots, bursts or salvos a second. howitzer and spg ids: the first weapon must have it (the crew's loading animation). |
| `<type>.weapons[].burst` | `int` | `1` | - | Rounds a burst. |
| `<type>.weapons[].burst_rate` | `number` | `8.0` | - | Rounds a second inside a burst. |
| `<type>.weapons[].salvo` | `int` | `1` | - | Rockets a salvo; if set it counts before "burst" on any kind. Left out: burst. |
| `<type>.weapons[].ripple` | `number` | `0.3` | - | Rocket: seconds between the rockets of a salvo. |
| `<type>.weapons[].dmg` | `number` | `1.0` | - | Damage a round. |
| `<type>.weapons[].splash` | `number` | `0.0` | - | Blast radius (m). Artillery won't fire within 4x this of a friendly unit (default 20 there). |
| `<type>.weapons[].spread` | `number` | - | - | Scatter. Direct: aim jitter (about radians, default 0.006, 1.6x on the move). Indirect: m round the aim (default 50). Rocket: m (default 100). Shell: not read. |
| `<type>.weapons[].speed` | `number` | - | - | Shell: its flight speed (m/s, default 1650). Direct: used only to lead and lay (default 1100; the rounds fly at 1100). |
| `<type>.weapons[].cal` | `number` | `1.0` | - | Direct: the round's tracer and flash size. |
| `<type>.weapons[].pen` | `number` | `0.0` | - | Direct: armour piercing, the round's power to go on through BETA (as a hand gun's). |
| `<type>.weapons[].mass` | `bool` | `false` | - | Direct and shell: with no single BETA to shoot, it fires into a formation's mass in range. |
| `<type>.weapons[].prefer` | `string` | `""` | one of ``, `big`, `heavy`, `swarm` | Targets. "": the nearest small ones; big: the biggest first and stays on it; heavy: only Grappler, Destroyer, Laser-class (waits for a Destroyer's flank); swarm: the thickest BETA, A-10 sweeps (first two weapons only). |
| `<type>.weapons[].aim_tol` | `number` | `2.0` | - | How close to its aim (deg) the gun must be laid before it fires. |
| `<type>.weapons[].mount` | `string` | `""` | one of `mg`, `` | mg: a pintle gun on the vehicle's MG mount that aims on its own, not with the turret. |
| `<type>.weapons[].arc` | `number` | - | - | A weapon the turret isn't following fires at its own target when that's within this cone (deg) of the gun's line. |
| `<type>.weapons[].at` | `array<vec3>` | - | - | Its muzzles (m, in the gun frame, -z forward), fired in turn. Left out: the model's muzzle. |
| `<type>.weapons[].sound` | `string` | `""` | - | Its report: `audio/sfx/<sound>_<1-8>.wav/.ogg/.mp3`, or `own:res://<path>` for a mod's file. "": silent. Indirect and rocket also play the game's artillery report. |
| `<type>.weapons[].db` | `number` | `0.0` | - | Report level at the muzzle (dB). |
| `<type>.weapons[].falloff` | `number` | `160.0` | - | Metres over which the report drops about 6 dB. |
| `<type>.weapons[].sound_every` | `int` | `3` | - | Direct: a report every N rounds of a burst. |
| `<type>.weapons[].recoil` | `number` | - | - | Shell and indirect: how hard the gun kicks back (look only; default 0.8 shell, 1.0 indirect). |
| `<type>.weapons[].ammo` | `int` | `-1` | - | Rounds carried; empty, it falls silent until rearmed. -1: no limit. A group's ammo_k multiplies it. |
| `<type>.weapons[].save_below` | `number` | `0.0` | - | Under this share of its ammo it only engages BETA within half its range. |
| `<type>.weapons[].burst_light` | `int` | - | - | At a lone Tank-class or Warrior it fires this many rounds instead of a full burst. |
| `<type>.weapons[].sustain_rate` | `number` | - | - | When it matters (BETA within sustain_r, clinging on, or a big one in its sights) it fires full bursts at this rate a second. Left out: never (a mech: 0.5). |
| `<type>.weapons[].sustain_r` | `number` | `450.0` | - | BETA this close (m) turn on sustained fire. |
| `<type>.weapons[].pod` | `bool` | `false` | - | Walkers: its muzzles ride the model's pods on their pylons. |
| `<type>.weapons[].arm` | `bool` | `false` | - | Walkers: its muzzles are on the model's forearms; the arms lay it. |
| `<type>.weapons[].heat` | `array<number>` | - | - | Walkers: [0] barrel set, 0 the pods or 1 the wrists; [1] heat added a round (1 = red hot, max 1.3). Hot barrels glow and smoke. |

<a id="awards"></a>

### Awards: ribbons, badges and commendations: `data/awards.json`

- **Path:** `data/awards.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/awards.gd:data`, `scripts/awards.gd:defs`, `scripts/awards.gd:judge`, `scripts/awards.gd:ribbon_image`, `scripts/awards.gd:badge_image`, `scripts/awards_ceremony.gd:_run`, `scripts/awards_display.gd`

Ribbons, badges and commendations judged on each player's own debrief, kept on the pilot and shown on the uniform display; one participation ribbon chain per operation; and Captain Kurenai's lines at the award ceremony. Recognition only: no power.

Notes:

- A commendation needs the pilot home, the objective done and a clean sortie; at most one a sortie. Ribbons and badges are given once each.
- kind, prec and name are read without a fallback: an award without them stops the judge with a script error.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `op_tiers` | `array<array>` | `[]` | - | The operation ribbons' tiers. |
| `op_tiers[]` | `array` | - | - | [0] sorties of the operation flown, [1] the device on the ribbon ("", bronze, silver, gold). |
| `operations` | `object` | `{}` | - | One participation ribbon chain each (`op_<id>_<n>`). |
| `operations.<op>` | `object` | - | - | One operation. |
| `operations.<op>.name` | `string` | required | - | Its name ("LASERJAGD"). |
| `operations.<op>.name_ja` | `string` | `""` | - | Its Japanese name. |
| `operations.<op>.title` | `string` | `"<OPERATION: name, or the name if it starts THE>"` | - | How the ribbon's line names it. |
| `operations.<op>.missions` | `array<string>` | `[]` | - | Mission ids that count as this operation. |
| `operations.<op>.stripes` | `array<array>` | `[]` | - | The ribbon's pattern, left to right. |
| `operations.<op>.stripes[]` | `array` | - | - | [0] colour "#rrggbb", [1] width (relative). |
| `awards` | `object` | `{}` | - | Every award, by id. |
| `awards.<award>` | `object` | - | - | One award. The commendations are judged by their ids (comm_first, comm_second, comm_steadfast, comm_third); a new commendation id is never awarded. |
| `awards.<award>.kind` | `string` | required | one of `ribbon`, `badge`, `commendation` | ribbon (the rack), badge (below it), commendation (a medal and the ceremony). |
| `awards.<award>.prec` | `int` | required | - | Order of precedence, low = senior. |
| `awards.<award>.name` | `string` | required | - | Its name. |
| `awards.<award>.name_ja` | `string` | `""` | - | Its Japanese name. |
| `awards.<award>.desc` | `string` | `""` | - | What it was for, on the display and the record. |
| `awards.<award>.metal` | `string` | `"bronze"` | one of `bronze`, `silver`, `gold` | A badge's or medal's metal. |
| `awards.<award>.emblem` | `string` | `"medal"` | one of `medal`, `shield`, `cross`, `eye`, `big_eye`, `sword`, `tower`, `ring8`, `cord` | A badge's emblem. |
| `awards.<award>.frame` | `color` | - | - | A ribbon's edge colour (none: a thin dark edge). |
| `awards.<award>.stripes` | `array<array>` | `[["#888888", 1]]` | - | A ribbon's pattern (a chain's later tiers take the first tier's). |
| `awards.<award>.stripes[]` | `array` | - | - | [0] colour "#rrggbb", [1] width (relative). |
| `awards.<award>.chain` | `string` | - | - | Awards sharing a chain are tiers of one: the rack shows the highest. |
| `awards.<award>.tier` | `int` | `0` | - | Its tier in the chain. |
| `awards.<award>.device` | `string` | `""` | one of `bronze`, `silver`, `gold` | The star on a ribbon tier. |
| `awards.<award>.ceremony` | `bool` | `false` | - | A ribbon or badge presented at the ceremony too. |
| `awards.<award>.rule` | `string` | - | one of `sortie`, `life`, `first_sortie`, `eight_minutes`, `wound`, `marksman`, `long_service`, `comm_third`, `comm_steadfast`, `unit_citation`, `comm_first`, `comm_second` | How it's earned (comm_first / comm_second are decided by id, not by rule). |
| `awards.<award>.stat` | `string` | - | one of `kills`, `lasers`, `destroyers`, `blade`, `fort`, `heavy_laser`, `shots`, `hits`, `survived` | rule sortie / life: the count (sortie: also shots, hits; life: also survived). |
| `awards.<award>.n` | `int` | - | - | rule sortie / life / long_service: the count needed. |
| `awards.<award>.secs` | `number` | `480` | - | rule eight_minutes: seconds survived. |
| `awards.<award>.shots` | `int` | - | - | rule marksman: rounds fired at least. |
| `awards.<award>.acc` | `number` | - | 0 to 1 | rule marksman: hit share at least. |
| `awards.<award>.kills` | `int` | - | - | marksman, comm_third, comm_steadfast, comm_first: kills at least. |
| `awards.<award>.x_avg` | `number` | - | - | comm_third: kills at least this times the flight's average. |
| `awards.<award>.lost` | `int` | - | - | comm_steadfast: flight mates lost at least. |
| `awards.<award>.min_grade` | `string` | - | one of `D`, `C`, `B`, `A`, `S` | comm_first: the grade at least. |
| `awards.<award>.grades` | `array<string>` | - | - | comm_second, unit_citation: the grades that count. |
| `awards.<award>.flight` | `int` | - | - | unit_citation: the flight's size at least. |
| `ceremony` | `object` | `{}` | - | Captain Kurenai's lines at the award ceremony: {rank} {name} {cs} {mission} {kills} {lasers} {lost} {x} {award} {fallen}. |
| `ceremony._<comment>` | `any` | - | - | A comment: not read. |
| `ceremony.open` | `array<string>` | `[]` | - | Her opening, one picked. |
| `ceremony.cite` | `object` | `{}` | - | The citation by award id, every line said. |
| `ceremony.cite.<award>` | `array<string>` | `[]` | - | Lines for that award. |
| `ceremony.present` | `array<string>` | `[]` | - | Presenting it, one picked. |
| `ceremony.close` | `array<string>` | `[]` | - | Her close, one picked. |
| `ceremony.barks` | `array<string>` | `[]` | - | The flight's words after (keep at least one). |
| `ceremony.barks_grief` | `array<string>` | `[]` | - | A flight mate's words when someone was lost. |

<a id="custom-pilot-rig"></a>

### Custom pilots' skeleton: `data/custom_pilot_rig.json`

- **Path:** `data/custom_pilot_rig.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/custom_pilots.gd:_rig`

The lobby pilots' 65-bone skeleton at rest, written by tools/custom_pilot_rig.gd. A custom pilot's model is fitted onto it so the game's clips play on it. It must match the game's pilot skeleton: leave it alone.

Notes:

- Not checked: a broken file stops every custom pilot from loading (a script error).
- The bone names are the ones in the modding kit's reference/pilot_skeleton.txt.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `bones` | `array<array>` | required | - | Every bone, in order (a parent before its children). |
| `bones[]` | `array` | required | - | One bone: [0] name, [1] parent's index (-1 the root), [2] rest origin [x, y, z] m, [3] rest rotation quaternion [x, y, z, w] (global). |

<a id="orbital-divers"></a>

### Orbital divers (UN reinforcements): `data/orbital_divers.json`

- **Path:** `data/orbital_divers.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/orbital_divers.gd:setup`, `scripts/orbital_divers.gd:_livery`, `scripts/orbital_divers.gd:tick`, `scripts/orbital_divers.gd:_ask`, `scripts/orbital_divers.gd:_note`, `scripts/orbital_divers.gd:_say`, `scripts/orbital_divers.gd:_unsay`, `scripts/orbital_divers.gd:_out_of_the_pod`, `scripts/orbital_divers.gd:_station`

The four UN Aces who drop in reentry shells when a mission's flight is in trouble: their callsign, skill class, paint, loadouts, timing, formation and radio lines. Shared by every mission that turns them on.

Notes:

- A mission turns them on in its sortie file's "mission" block: "reinforce": {"kind": "orbital", "own_lost": n, "stages": [...]}, not here. They come when the other flight is all down and own_lost or more of the player's flight are down; once a mission.
- Always four divers (slots 43-46); the fall, the shells' pieces and the landing timing are fixed in code.
- Their TSF model is data/tsf_models.json's flights.orbital.
- Multiplayer: the host decides when they're called and where they land; every machine reads this file for the timing, lines and paint (the join key makes it the same).

Example:

```json
{
  "eta": 45.0,
  "class": "VETERAN",
  "callsigns": [
    "LANCE"
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `callsigns` | `array<string>` | `["HALBERD"]` | - | Their flight callsign: the first one that isn't the mission's own flight is used (HALBERD-1 to -4). |
| `class` | `id` | `"ACE"` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | Their pilot class (data/pilot_ranks.json): skill and AI. Unknown: the wingman default. |
| `eta` | `number` | `30.0` | - | Seconds from CP's call to their landing; the drop is the last 14, so use 15 or more. The HUD countdown shows at most 0:59. |
| `clear_s` | `number` | `12.0` | - | Seconds they hold the ground they landed on before joining the flight. |
| `note` | `string` | `"ORBITAL DIVERS"` | - | The HUD's objective line during the countdown. |
| `station` | `vec3` | `[-300.0, 0.0, 60.0]` | - | Where they fly off the flight's lead: [0] m right (negative: left), [1] unused, [2] m back. |
| `slots` | `object` | `{}` | - | Each diver's place off their own lead while flying, by diver "0" to "3". |
| `slots.<i>` | `vec3` | `[0.0, 0.0, 0.0]` | one of `0`, `1`, `2`, `3` | [0] m right, [1] unused, [2] m back. |
| `flanks` | `object` | `{}` | - | Each diver's place off their own lead while fighting, by diver "0" to "3". |
| `flanks.<i>` | `vec3` | `[0.0, 0.0, 0.0]` | one of `0`, `1`, `2`, `3` | [0] m right, [1] unused, [2] m back. |
| `loadouts` | `array<string>` | `[]` | - | A data/loadouts.json key per diver, taken in turn. Empty: the livery's own kit. |
| `livery` | `object` | `{}` | - | Their TSF paint and kit, as a hangar livery. |
| `livery.main` | `color` | `"#d6d4c7"` | - | Main armour colour (#rrggbb). |
| `livery.trim` | `color` | `"#2b3347"` | - | Trim colour. |
| `livery.accent` | `color` | `"#b81f1a"` | - | Accent colour. |
| `livery.pattern` | `string` | `"solid"` | one of `solid`, `split`, `stripes`, `digital`, `splinter` | Paint pattern; unknown: solid. |
| `livery.decals` | `object` | `{"l_shoulder": "tri", "r_shoulder": "number"}` | - | Decal per slot. The shoulders are always overridden by the AI markings (number right, Hinomaru left). |
| `livery.decals.<slot>` | `string` | `"none"` | one of `none`, `number`, `tri`, `insignia`, `lead`, `wings`, `frog`, `skull`, `sakura`, `star`, `tally`, `hazard`, `ace`, `firefly`, `hinomaru` | The decal there. Slots: l_shoulder, r_shoulder, chest, back, l_leg, r_leg, jump. |
| `livery.<key>` | `any` | - | - | Any other TSF livery key (rifle, pintle, shield, hands, palette ...) as a hangar livery; "marks" and "paint" are dropped on AI machines. |
| `lines` | `object` | `{}` | - | Their radio lines by moment. |
| `lines.<key>` | `id` | - | one of `call`, `drop`, `split`, `down` | A radio line id (the game's: data/radio_lines_orbital.json; voice `audio/radio/<id>.wav`). call: CP's call, said before the countdown starts; drop: the lead as the shells fall; split: as they split (dropped if 2.5 s late); down: on the ground. Unknown id: skipped. |

<a id="pilot-moods"></a>

### Pilot moods and earned traits: `data/pilot_moods.json`

- **Path:** `data/pilot_moods.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pilot_mood.gd:data`, `scripts/sorties_flown.gd:_events`, `scripts/flight_two.gd:_events`, `scripts/char_chat.gd`, `scripts/romance_gen.gd:compat`

Roster pilots' moods (grief, a narrow escape, a win...) and the traits they earn for good, what each does to the AI chat's tone, the dating odds and the lounge lines without an AI key; and the words for a sortie roll's events.

Notes:

- Which push makes which label is fixed in the code (PilotMood.state): grief -0.8 or lower grieving, else subdued; loss -0.3 sad; survivor -0.5 haunted; heartbreak -0.3 hurt; shaken; win buoyant; dating happy. A push under 0.15 shows nothing.
- The host writes moods and traits on the roster; everyone reads them.
- Text is 1998 Japan, before Kyoto falls.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `events` | `object` | `{}` | - | What pushes a pilot's mood; an event left out never happens. |
| `events.<event>` | `object` | - | one of `grief`, `loss`, `survivor`, `shaken`, `win`, `heartbreak`, `brushed_off`, `cared_for`, `dating` | One event: grief (their partner died), loss (a squadmate or friend), survivor (the only one back), shaken (a narrow escape), win (VICTORY, everyone home), heartbreak (a break-up), brushed_off / cared_for (the player's approach), dating (while dating). |
| `events.<event>.v` | `number` | `0` | - | The push, -1 (grief) to +1. dating left out: 0.5. |
| `events.<event>.hold` | `int` | `0` | - | Base sorties it holds at full strength (dating: while it lasts). |
| `events.<event>.fade` | `int` | `1` | - | Sorties it then fades over to nothing. |
| `events.<event>.roll` | `object` | - | - | A trait roll once the hold is over (none: no roll). |
| `events.<event>.roll.chance` | `number` | `0` | 0 to 1 | Chance the roll grants a trait. |
| `events.<event>.roll.traits` | `array<string>` | `[]` | - | Trait ids it may grant (one not already theirs). |
| `no_ask` | `object` | `{}` | - | Moods in which a pilot can't be asked out, by label. |
| `no_ask._<comment>` | `any` | - | - | A comment: not read. |
| `no_ask.<label>` | `object` | - | one of `grieving`, `sad`, `subdued`, `hurt`, `shaken`, `haunted`, `buoyant`, `happy` | That mood blocks asking out. |
| `no_ask.<label>.button` | `string` | `"Not now"` | - | The greyed button's text; {theyre} and {who} filled in. |
| `no_ask.<label>.deflect` | `array<string>` | `["[sad] ...Not now."]` | - | In-character replies to a typed ask-out, "[face] text", {who} filled in. |
| `repeat_losses` | `object` | `{}` | - | Repeated losses may grant a trait. |
| `repeat_losses.window` | `int` | `6` | - | Within this many base sorties... |
| `repeat_losses.count` | `int` | `3` | - | ...this many loss or grief pushes roll for a trait. |
| `repeat_losses.chance` | `number` | `0.35` | 0 to 1 | Chance it grants one. |
| `repeat_losses.traits` | `array<string>` | `[]` | - | Trait ids it may grant. |
| `dating_trait` | `object` | `{}` | - | Dating the player may grant a trait. |
| `dating_trait.at` | `array<int>` | `[4, 8]` | - | At these counts of sorties flown together while dating. |
| `dating_trait.chance` | `number` | `0.5` | 0 to 1 | Chance each time. |
| `dating_trait.traits` | `array<string>` | `[]` | - | Trait ids it may grant. |
| `max_traits` | `int` | `3` | - | The most traits a pilot earns. |
| `friend_sorties` | `int` | - | - | Not read by the game (a note / leftover). (the code uses 3: PilotMood.FRIEND_SORTIES) |
| `labels` | `object` | `{}` | - | What the strongest push reads as, by label. |
| `labels.<label>` | `object` | - | one of `grieving`, `sad`, `subdued`, `hurt`, `shaken`, `haunted`, `buoyant`, `happy` | One mood label (which push makes which label is in the code). |
| `labels.<label>.word` | `string` | `"<the label in capitals>"` | - | The word on the pilot card. |
| `labels.<label>.face` | `string` | `"neutral"` | - | The portrait face for its canned lines. |
| `labels.<label>.colour` | `color` | `""` | - | The word's colour, "#rrggbb". |
| `labels.<label>.open` | `number` | `0` | - | Added to how open they are to dating (not for happy). |
| `labels.<label>.tone` | `string` | `""` | - | The AI chat's tone line for this mood; {why} filled in. |
| `traits` | `object` | `{}` | - | Traits a pilot can earn for good, by id. |
| `traits.<trait>` | `object` | - | - | One trait. |
| `traits.<trait>.label` | `string` | `"<the id in capitals>"` | - | Its name on the pilot card. |
| `traits.<trait>.kind` | `string` | - | one of `grief`, `love` | "love" shows it in pink on the chat card; anything else amber. |
| `traits.<trait>.open` | `number` | `0` | - | Added to how open they are to dating. |
| `traits.<trait>.values` | `string` | `""` | one of `aggression`, `reliability`, `talk`, `protection`, `survival` | What they now value in a partner (none: their temper's). |
| `traits.<trait>.say` | `string` | `""` | - | The AI chat's line for who they've become. |
| `pick_events` | `object` | `{}` | - | A sortie roll's picks in words, for memories, moods and flight 2's log. |
| `pick_events.<stage_pick>` | `string` | `""` | - | Key "`<stage>_<pick>`" (exit_delayed); "": not told. |
| `lines` | `object` | `{}` | - | Canned lounge lines without an AI key: "[face] text" with {you}, {dead}, {mission}, {cause}, {event}. |
| `lines.generic` | `object` | `{}` | - | Everyday talk by temper. |
| `lines.generic.<pers>` | `array<string>` | `[]` | one of `hothead`, `steady`, `joker`, `nervous`, `grim` | Lines for that temper (a data/pilot_pool.json personality). |
| `lines.mood` | `object` | `{}` | - | Lines by mood label; the first four without {} are also greetings. |
| `lines.mood.<label>` | `array<string>` | `[]` | one of `grieving`, `sad`, `subdued`, `hurt`, `shaken`, `haunted`, `buoyant`, `happy` | Lines for that mood. |
| `lines.trait` | `object` | `{}` | - | Lines by earned trait. |
| `lines.trait.<trait>` | `array<string>` | `[]` | - | Lines for that trait. |
| `lines.death` | `array<string>` | `[]` | - | About a recent death they knew. |
| `lines.event` | `array<string>` | `[]` | - | About something that happened last sortie. |

<a id="pilot-pool"></a>

### Generated pilots: callsigns, voices, barks: `data/pilot_pool.json`

- **Path:** `data/pilot_pool.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pilot_gen.gd:pool`, `scripts/pilot_gen.gd:generate`, `scripts/pilot_gen.gd:_revoice`, `scripts/pilot_gen.gd:voice_def`, `scripts/pilot_gen.gd:_playtest_wing`, `scripts/pilot_gen.gd:welcome_steps`, `scripts/pilot_gen.gd:_def_of`, `scripts/pilot_radio.gd:warm`, `scripts/pilot_radio.gd:pick`, `scripts/pilot_radio.gd:_freshest`, `scripts/pilot_radio.gd:_lookup`, `scripts/pilot_radio.gd:line_for`, `scripts/pilot_radio.gd:build`, `scripts/pilot_radio.gd:_intensity`, `scripts/pilot_radio.gd:_banter`, `scripts/pilot_radio.gd:_banter_player`, `scripts/pilot_radio.gd:_when_ok`, `scripts/other_wing.gd:_build`, `scripts/pilots.gd:pool_callsigns`, `scripts/callsign_picker.gd:_groups`, `scripts/romance_gen.gd:profile`, `scripts/board_wing_tabs.gd:_pers`, `scripts/board_wing_tabs.gd:_recruit`, `scripts/char_chat.gd:system_prompt`, `scripts/char_chat.gd:board_talk_steps`, `scripts/dev_flags.gd:gen_take`, `scripts/dev_flags.gd:_describe`, `scripts/dev_flags.gd:_voice_of`, `scripts/bark_repeat_test.gd:run`, `scripts/radio_gating_test.gd:run`
- **Docs:** `docs/pilot_gen.md (Data: data/pilot_pool.json, Audio, Radio, Banter)`, `docs/player_callsigns.md`, `docs/radio_callsigns.md`, `docs/voices.md`

Everything the generated wingmates are made from: callsigns, the voice pool, personalities, faces, colours, names and ranks for new recruits, plus the bark set they say on the radio, which game radio lines they speak, and their lull banter. Changing it changes who gets recruited and what they say; existing pilots keep their callsign, face and name.

Notes:

- Patches work (every reader goes through Mods.read_json, read once and kept). callsigns[] and voices[] have no "id", so __merge_by_id can't target them: a patch that changes either gives the whole list. banter[] exchanges have an id and merge by it; lines, map, personalities, portraits and names are objects keyed by id: a patch adds or changes single entries.
- Everything a pilot says is a clip in its voice's bank: `audio/pilots/<key>.wav` (mono 8/16-bit PCM or QOA) + `<key>.json` ({"clips": {clip: [first sample, samples]}}): `line_<line_id>`, `name_/namec_/names_<CALLSIGN>`, `to_<wing><n>_<calm|urgent|scream>`, from_..., to_cp_*. Text without recorded clips is silent: a new line id or category says nothing until every voice records it; a new callsign is called by slot ("Taka-2") on the radio and only shown in Kurenai's welcome subtitle (her clips: `audio/briefing/names/<callsign>.ogg`); a voice with no bank is never drawn while a banked one exists. The clips come from the voice tools (tools/voice/pilotgen.mjs, ElevenLabs), not in the kit.
- A NEW sound or picture at a path the game hasn't got isn't loaded from a plain file yet (MODDING.md, Replacing a texture or a sound), so a new voice bank or a new portrait needs a Godot export with its .import. Replacing an existing bank's .wav and .json works like any sound.
- Script errors (recruiting breaks) if callsigns, a palette list, an origin's names lists, ranks or a voice's fits is empty, or a line has no en, a map entry no cat, a portrait no body.
- Personality ids: hothead, steady, joker, nervous, grim are also hard-coded in the wing AI (scripts/wingman_state.gd, scripts/wingman_damage.gd, scripts/kill_doctrine.gd).
- data/player_callsigns.json (the campaign's picks) keeps only callsigns on this list. The player's callsign picker cleans a pick to 12 characters of A-Z 0-9 - and spaces (Pilots.clean_callsign): a pool callsign outside that no longer matches and counts as custom.
- Generation is seeded per save: a changed pool changes the recruits a save makes from then on. The roster is the host's; the file is in the multiplayer join key, so everyone needs the same.
- Keys marked not read are for the voice-recording and portrait tools (tools/voice/, tools/portraits/).
- A line id holds a dot: `<category>.<take>` ("kill.a"), so `lines.<line_id>` is one key, not two levels.

Example:

```json
{
  "personalities": {
    "joker": {
      "bio": "Never serious. Not even now."
    }
  },
  "palette": {
    "suit": [
      "#3a6fe0",
      "#c8322e"
    ]
  },
  "banter": {
    "__merge_by_id": [
      {
        "id": "awake",
        "__remove": true
      }
    ]
  }
}
```

Top-level keys only. The full table (158 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#pilot-pool).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `version` | `int` | - | - | Not read by the game (a note / leftover). |
| `callsigns` | `array<object>` | required | - | The personal callsigns generated pilots are named from, and the list a sortie pilot picks theirs from. Must not be empty. |
| `playtest_pin` | `object` | `{}` | - | PLAYTESTING starts (debug scenes): voices a fresh random wing may use besides the active casting. |
| `reserved_voices` | `object` | - | - | Not read by the game (a note / leftover). Voices taken out of the pool (story characters' own), for the voice tools; the game re-voices any living pilot whose voice isn't in voices[]. |
| `voices` | `array<object>` | required | - | The voices recruits are drawn from, one recorded bank each (`audio/pilots/<key>.wav` + `<key>.json`). The voice decides the pilot's gender and personality. |
| `personalities` | `object` | required | - | The personalities a pilot can have. |
| `lines` | `object` | required | - | The bark set: everything a generated pilot can say, recorded in each voice's bank. |
| `map` | `object` | `{}` | - | The game's own radio lines a generated pilot says in their own voice. |
| `banter` | `array<object>` | `[]` | - | Lull chatter in quiet moments. |
| `palette` | `object` | required | - | Colours a recruit's look is drawn from. |
| `portraits` | `object` | required | - | The faces recruits draw from (one nobody living has, if any). |
| `ranks` | `array<string>` | `["2ND LT."]` | one of `2ND LT.`, `1ST LT.`, `CAPT.` | A recruit's rank, drawn from the list (repeats weight it). A 1ST LT. who is steady or grim may wear an officer's look. |
| `wings` | `array<string>` | - | - | Not read by the game (a note / leftover). The voice tool (tools/voice/pilotgen.mjs) reads it: the wing callsigns each voice records its to_/from_ clips for. |
| `names` | `object` | required | - | Full names: Given "Callsign" Family. |
| `reserved_voice_entries` | `object` | - | - | Not read by the game (a note / leftover). Old voices[] entries kept for the record. |

<a id="pilot-roster"></a>

### Roster rules: `data/pilot_roster.json`

- **Path:** `data/pilot_roster.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pilot_gen.gd:rules`, `scripts/pilot_gen.gd:target_size`, `scripts/pilot_gen.gd:generate`, `scripts/pilot_gen.gd:player_leads`, `scripts/pilot_gen.gd:make_lead`, `scripts/recruitment.gd:_make`
- **Docs:** `docs/pilot_gen.md (The roster, The flight lead)`, `docs/two_flight_wing.md`

The base's generated-pilot roster rules: how many recruits Command keeps, how many are women, whether the player may lead, and where a transfer-in flight lead came from.

Notes:

- Read once and kept (PilotGen.rules); a key left out takes its default. Patches work.
- The roster is saved in the base's record by the host: a bigger size recruits; a smaller one never kills anyone, and only pilots beyond the wing's strength (or size, if larger) are transferred out (PilotGen._trim).
- Script error if lead_transfer.units or lead_transfer.lines is an empty list.
- In the multiplayer join key; the host's rules decide.

Example:

```json
{
  "size": 5,
  "female_share": 0.5
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `size` | `int` | `3` | - | How many living generated pilots Command keeps on the roster (Zero wing not counted): below it, recruits are brought in. The wing may hold more (RECRUITMENT fills it to data/two_flight_wing.json's strength). size + per_fallen_zero x fallen Zero pilots is held to at least 1. |
| `female_share` | `number` | `0.75` | - | The chance a new recruit is a woman (0-1); existing pilots never change. |
| `per_fallen_zero` | `int` | `0` | - | Extra generated pilots kept per fallen Zero wing pilot. |
| `player_leads` | `bool` | `false` | - | true: the player may lead from slot 01. false: 01 is always the most senior AI pilot, and a transfer-in veteran is recruited to lead when nobody qualifies. A base's own setting or --player-leads wins. |
| `lead_transfer` | `object` | `{}` | - | The units transfer-ins come from. |
| `lead_transfer._<comment>` | `any` | - | - | A comment: not read. |
| `lead_transfer.units` | `array<object>` | `[{"en": "Western Army TSF battalion", "ja": "西部方面軍の戦術機大隊"}]` | - | The shattered units a transfer-in lead (and a RECRUITMENT transfer) came from, one at random. Must not be empty. |
| `lead_transfer.units[].en` | `string` | `""` | - | The unit's name: in the welcome, PERSONNEL news, the WING board, the AI chat persona and the service record. |
| `lead_transfer.units[].ja` | `string` | `""` | - | Its Japanese name (kept on the pilot's record). |
| `lead_transfer.lines` | `array<string>` | `["Transferred in from the {unit} after it was shattered i...` | - | A transfer-in lead's service record line; {unit} is the unit's name. Must not be empty. (A RECRUITMENT transfer's line comes from data/two_flight_wing.json.) |

<a id="sortie-payout"></a>

### Commissary credits a sortie pays: `data/sortie_payout.json`

- **Path:** `data/sortie_payout.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/sortie_payout.gd:data`, `scripts/sortie_payout.gd:row`, `scripts/sortie_payout.gd:compute`, `scripts/main_debrief.gd:_payout`

The commissary credits each player gets on their own debrief: a base by the outcome plus a bonus by the sortie's grade times the outcome's share, on the missions listed.

Notes:

- Pay = base[outcome] + round(grade_bonus[grade] x outcome_k[outcome]); hired merc aces cut it. Credits are the account's (the commissary's save), kept across pilots.

Example:

```json
{
  "missions": {
    "mymod_mission": {
      "bonus": true
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `base` | `object` | `{}` | - | Credits every listed sortie pays, by outcome. |
| `base.<outcome>` | `int` | `0` | one of `victory`, `pyrrhic`, `withdrawn`, `total_loss` | Credits for that outcome. |
| `grade_bonus` | `object` | `{}` | - | The bonus by the sortie's final grade (else its DIFFICULTY). |
| `grade_bonus.<grade>` | `number` | `0` | one of `S`, `A`, `B`, `C`, `D` | That grade's bonus. |
| `outcome_k` | `object` | `{}` | - | The share of the bonus paid by outcome. |
| `outcome_k.<outcome>` | `number` | `0` | one of `victory`, `pyrrhic`, `withdrawn`, `total_loss` | That outcome's share (left out: no bonus). |
| `missions` | `object` | `{}` | - | The missions that pay, by id; any other pays nothing. |
| `missions.<mission_id>` | `object` | - | - | That mission's row; give it a key (an empty {} pays nothing). |
| `missions.<mission_id>.bonus` | `bool` | `true` | - | false: the base only. |
| `custom` | `object` | `{}` | - | What a MISSION BUILDER mission pays: your own kills, nothing else. |
| `custom.per_kill` | `number` | `0.1` | - | Credits a BETA kill of yours. |
| `custom.per_tsf` | `number` | `2.0` | - | Credits a hostile TSF you shot down. |
| `custom.win_x` | `number` | `2.0` | - | Times this for a victory or a pyrrhic victory. |

<a id="two-flight-wing"></a>

### The two-flight wing and recruitment: `data/two_flight_wing.json`

- **Path:** `data/two_flight_wing.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/recruitment.gd:cfg`, `scripts/flight_two.gd:cfg`, `scripts/flight_two.gd:resolve`, `scripts/flight_two.gd:build_log`, `scripts/board_wing_tabs.gd`, `scripts/lounge_roster.gd`, `scripts/iso_muster.gd`

The wing's size (the player's flight and flight 2), the RECRUITMENT tab's candidates and their service records, and flight 2's off-screen sorties: how often, where, how they turn out, its radio log and the lounge's talk about it.

Notes:

- resolve's success, wear, jump_lost, downed, density, destroyers, kills, class_kills, tier, class_each, veteran and veteran_full are read without a fallback: leave one out and flight 2's sortie stops with a script error.
- The host's game runs recruitment and flight 2.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `wing` | `object` | `{}` | - | The wing's size. |
| `wing.flight1_ai` | `int` | `3` | - | AI pilots in the player's flight. |
| `wing.flight2` | `int` | `4` | - | Pilots in flight 2. |
| `wing.max_ai` | `int` | `7` | - | Living AI pilots the base keeps (Zero wing counted while they fly). |
| `recruitment` | `object` | `{}` | - | The RECRUITMENT tab. |
| `recruitment._<comment>` | `any` | - | - | A comment: not read. |
| `recruitment.candidates` | `int` | `3` | - | Candidates listed at once (refreshed after each base sortie). |
| `recruitment.veteran_chance` | `number` | `0.2` | 0 to 1 | Chance one candidate in a fresh list is a VETERAN transfer. |
| `recruitment.schools` | `array<string>` | `["training school"]` | - | Training schools for {school}. |
| `recruitment.origins` | `object` | `{}` | - | Where a candidate is from, by origin code, for {origin} and the card. |
| `recruitment.origins.<origin>` | `string` | `"abroad"` | - | The place's name (codes: jp kr sa sea ee we af pl, as data/pilot_pool.json's portraits). |
| `recruitment.records` | `object` | `{}` | - | A candidate's service-record line. |
| `recruitment.records._<comment>` | `any` | - | - | A comment: not read. |
| `recruitment.records.<group>` | `object` | - | one of `jp`, `kr`, `abroad` | By where they're from: jp, kr, else abroad. |
| `recruitment.records.<group>.<class>` | `array<string>` | `[]` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | Lines for that class ({school}, {origin}); a class without lines uses PILOT's (PILOT and up) or ROOKIE's. |
| `recruitment.records.transfer` | `array<string>` | `["Transferred in from the {unit}."]` | - | A veteran transfer's line ({unit}). |
| `flight2` | `object` | `{}` | - | Flight 2's own off-screen sorties. |
| `flight2._<comment>` | `any` | - | - | A comment: not read. |
| `flight2.callsigns` | `array<string>` | `["SHIDEN"]` | - | Flight 2's callsign, picked once per base (never the player's flight's). |
| `flight2.freq` | `object` | `{}` | - | The schedules the host's setting picks from. |
| `flight2.freq.<freq>` | `object` | - | one of `rarely`, `normal`, `often` | One schedule. |
| `flight2.freq.<freq>.every` | `int` | `1` | - | The player's flight's sorties per flight 2 sortie. |
| `flight2.freq.<freq>.delay_min` | `number` | `6` | - | Minutes after the player's flight came home. |
| `flight2.freq.<freq>.gap_min` | `number` | `15` | - | Minutes after flight 2's last landing. |
| `flight2.freq.<freq>.fly_min` | `array<number>` | `[8, 12]` | - | [min, max] real minutes it's airborne. |
| `flight2.default_freq` | `string` | `"normal"` | one of `off`, `rarely`, `normal`, `often` | The setting's default. |
| `flight2.min_crew` | `int` | `3` | - | Fewer at home and it's stood down. |
| `flight2.missions` | `object` | `{"hunt_laser_horde": 1}` | - | Its sortie pool: mission id -> weight. |
| `flight2.missions.<mission_id>` | `number` | - | - | That mission's weight. |
| `flight2.grades` | `object` | `{"B": 1}` | - | Its DIFFICULTY: grade -> weight. |
| `flight2.grades.<grade>` | `number` | - | one of `S`, `A`, `B`, `C`, `D` | That grade's weight. |
| `flight2.history` | `int` | `8` | - | Sorties kept on the FLIGHT 2 tab. |
| `resolve` | `object` | required | - | How a flight 2 sortie turns out (data/after_action.json's KIA odds and causes underneath). |
| `resolve._<comment>` | `any` | - | - | A comment: not read. |
| `resolve.success` | `object` | required | - | Chance it succeeds by grade, before the crew. |
| `resolve.success.<grade>` | `number` | `0.6` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 0.6). |
| `resolve.wear` | `object` | required | - | Most hull lost by grade. |
| `resolve.wear.<grade>` | `number` | `0.45` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 0.45). |
| `resolve.jump_lost` | `object` | required | - | Chance a pilot loses a jump unit, by grade. |
| `resolve.jump_lost.<grade>` | `number` | `0.05` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 0.05). |
| `resolve.downed` | `object` | required | - | Chance a pilot is downed, by grade. |
| `resolve.downed.<grade>` | `number` | `0.06` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 0.06). |
| `resolve.density` | `object` | required | - | BETA around them by grade, x after_action's density_full. |
| `resolve.density.<grade>` | `number` | `0.35` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 0.35). |
| `resolve.destroyers` | `object` | required | - | Most Destroyer-class near, by grade. |
| `resolve.destroyers.<grade>` | `number` | `2` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 2). |
| `resolve.kills` | `object` | required | - | Kills per pilot by grade (x class_kills x 0.5-1.5). |
| `resolve.kills.<grade>` | `number` | `90` | one of `S`, `A`, `B`, `C`, `D` | Its value for that grade (a grade left out: 90). |
| `resolve.tier` | `object` | required | - | The difficulty tier the risk is rolled at, by grade. |
| `resolve.tier.<grade>` | `string` | `"harder"` | one of `hard`, `harder`, `brutal` | Tier for that grade. |
| `resolve.class_each` | `number` | required | - | Added to success per class step above PILOT (mean of the crew). |
| `resolve.veteran` | `number` | required | - | Added to success x min(mean sorties / veteran_full, 1). |
| `resolve.veteran_full` | `number` | required | - | Sorties for the full veteran bonus. |
| `resolve.fail_stages` | `object` | `{"kill": 1}` | - | On a failure, the stage it went wrong at: stage -> weight. |
| `resolve.fail_stages.<stage>` | `number` | - | - | That stage's weight (a data/after_action.json stage_depth stage). |
| `resolve.scale` | `number` | `0.42` | - | Multiplies each pilot's KIA risk. |
| `resolve.min` | `number` | `0.02` | - | Lowest KIA risk. |
| `resolve.max` | `number` | `0.9` | - | Highest KIA risk. |
| `resolve.class_kills` | `object` | required | - | Kills multiplier by class. |
| `resolve.class_kills.<class>` | `number` | `1.0` | one of `ROOKIE`, `PILOT`, `VETERAN`, `ACE`, `KENSEI` | That class's multiplier. |
| `log` | `object` | `{}` | - | Flight 2's radio log on the FLIGHT 2 tab: lists of lines, one picked each beat. {fl} {lead} {cs} {n} {zone} {mission} {event} {event_cap} {cause} {alive} {crew} {acting} {other} {an}. |
| `log._<comment>` | `any` | - | - | A comment: not read. |
| `log.<beat>` | `array<string>` | `[""]` | one of `launch`, `transit`, `cross`, `contact`, `event`, `loss`, `loss_cause`, `acting`, `objective`, `fail`, `rtb`, `nobody` | Lines for that beat (loss_cause: its first line only). |
| `talk` | `object` | `{}` | - | The lounge's chatter while flight 2 is out. |
| `talk._<comment>` | `any` | - | - | A comment: not read. |
| `talk.out` | `array<array>` | `[]` | - | Exchanges between two pilots at home. |
| `talk.out[]` | `array` | - | - | [0] the first pilot's line, [1] the reply; {a} {b} their names, {fl} the flight. |

## Research

<a id="research-trees"></a>

### Research trees: `data/research/<file>.json`

- **Path:** `data/research/<file>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** yes
- **Read by:** `scripts/research.gd:load_file`, `scripts/research.gd:_currency`, `scripts/research.gd:_row`, `scripts/research.gd:_table`, `scripts/research.gd:_node`, `scripts/research.gd:_finish`
- **Docs:** `docs/MODDING.md#research-trees`, `tools/modkit/README.txt 4g`, `mods_example/example_research/README.txt`

A research tree: currencies that sorties pay into, what each sortie earns, and the nodes a player spends them on (TSF-NET's RESEARCH page). The game's own tree (base.json) is empty; a mod adds a file of its own, or adds nodes to another tree by naming it.

Notes:

- Every data/research/*.json is read, in file-name order. A currency, earn row or node id given again replaces the one read before (the log says so).
- Checked at load: a bad value is left out, a bad file skipped, each with a RESEARCH: line in the log; never a crash.
- Balances and research are the player's account's (account.json "research" / "unlocks"), kept across pilots; each player earns on their own debrief (no simulations, game operations, test flights or stand-in pilots).
- A patch file can only change data/research/base.json (a patch needs the game's own file); a mod's own tree is a new file.
- What a node opens is set on the content: "requires_tech" in an equipment file, a custom TSF's tsf.json, or data/tsf_models.json "requires_tech" {style: id}. The AC Type 87, the Type-92 and the Gekishin can't be locked.

Example:

```json
{
  "tree": "mymod_rnd",
  "name": "MY R&D",
  "currencies": [
    {
      "id": "mymod_cd",
      "short": "CD",
      "cap": 500
    }
  ],
  "earn": {
    "mymod_cd": {
      "sortie": 4,
      "kill": 0.05,
      "max": 40
    }
  },
  "nodes": [
    {
      "id": "mymod_refit",
      "name": "REFIT",
      "cost": {
        "mymod_cd": 20
      },
      "unlocks": [
        "mymod_compact"
      ]
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `tree` | `id` | `"<the file name>"` | - | The tree this file adds to. Another file naming the same tree adds to it (the game's own: "base"). |
| `name` | `string` | `"<the tree id in capitals>"` | - | The tree's title on the page, its tab and the debrief line; shown in capitals, 32 characters at most. |
| `desc` | `string` | `""` | - | A line or two under the title on the page, 240 characters at most. |
| `order` | `number` | `100` | -1000 to 1000 | The tree's tab position, lower first (ties by tree id). |
| `currencies` | `array<object>` | `[]` | - | The points this tree declares. Ids are shared by every tree: any tree's nodes may cost any declared currency. |
| `currencies[].id` | `id` | required | - | The currency's id: 1-40 of a-z, 0-9, - and _. |
| `currencies[].name` | `string` | `"<the id in capitals>"` | - | Its name on the page's balance line, capitals, 32 characters at most. |
| `currencies[].short` | `string` | `"<the id's first 4 letters>"` | - | What costs and the debrief show ("CD"), capitals, 4 characters at most. |
| `currencies[].icon` | `res_path` | `""` | - | A picture beside the balance: a res:// path in the game or the mod (a plain PNG / JPEG / WebP works), no "..". |
| `currencies[].start` | `int` | `0` | 0 to 1000000 | The balance before it's first paid into or spent (at most the cap). |
| `currencies[].cap` | `int` | `99999` | 1 to 1000000 | The most the balance holds. |
| `earn` | `object` | `{}` | - | What one sortie pays, a row per currency id; every part of a row is added up, rounded down. |
| `earn.<currency>` | `object` | - | - | One currency's row. A currency no tree declares is left out. |
| `earn.<currency>.sortie` | `number` | `0` | 0 to 1000000 | Paid for every sortie flown, whatever happened. |
| `earn.<currency>.outcome` | `object` | `{}` | - | Added by how the sortie ended. |
| `earn.<currency>.outcome.<outcome>` | `number` | `0` | 0 to 1000000; one of `victory`, `pyrrhic`, `withdrawn`, `total_loss` | Paid for that outcome. |
| `earn.<currency>.outcome_k` | `object` | `{}` | - | Scales the grade's pay by the outcome. |
| `earn.<currency>.outcome_k.<outcome>` | `number` | `1` | 0 to 1000000; one of `victory`, `pyrrhic`, `withdrawn`, `total_loss` | The grade pay's multiplier for that outcome (an outcome left out: 1). |
| `earn.<currency>.grade` | `object` | `{}` | - | Added by the sortie's final grade (else its DIFFICULTY), times outcome_k. |
| `earn.<currency>.grade.<grade>` | `number` | `0` | 0 to 1000000; one of `S`, `A`, `B`, `C`, `D` | Paid for that grade (case doesn't matter). |
| `earn.<currency>.kill` | `number` | `0` | 0 to 1000000 | Paid for every BETA the player killed (0.05: one point for twenty). |
| `earn.<currency>.kills` | `object` | `{}` | - | Paid per kill of a class. |
| `earn.<currency>.kills.<class>` | `number` | `0` | 0 to 1000000; one of `tank`, `warrior`, `grappler`, `destroyer`, `laser`, `fort`, `heavy_laser`, `blade` | Paid for each kill of that class; blade: blade kills of any class. |
| `earn.<currency>.missions` | `object` | `{}` | - | Extra for flying a mission, by mission id. |
| `earn.<currency>.missions.<mission_id>` | `number` | `0` | 0 to 1000000 | Paid on that mission. |
| `earn.<currency>.only` | `array<string>` | `[]` | - | Mission ids: the row pays on these alone (empty: every mission). |
| `earn.<currency>.max` | `int` | `0` | 0 to 1000000 | The most one sortie pays (0: no limit). |
| `nodes` | `array<object>` | `[]` | - | What can be researched; a tree with no nodes isn't shown. |
| `nodes[].id` | `id` | required | - | The node's id (1-40 of a-z, 0-9, - and _); researching it grants the unlock `tech:<id>`. |
| `nodes[].name` | `string` | `"<the id in capitals>"` | - | Its name on the page, capitals, 32 characters at most. |
| `nodes[].desc` | `string` | `""` | - | Its line on the page, 240 characters at most. |
| `nodes[].cost` | `object` | `{}` | - | What researching it spends, by currency id (none: free). |
| `nodes[].cost.<currency>` | `int` | `0` | 0 to 1000000 | The amount of that currency (0 is left out). A currency no tree declares: the node can never be researched. |
| `nodes[].requires` | `array<string>` or `string` | `[]` | - | Node ids that must be researched first (one id may be a plain string). An unknown one: never researchable. |
| `nodes[].unlocks` | `array<string>` or `string` | `[]` | - | More unlock ids it grants (`tech:<id>` each), for a gun's, shield's or TSF's "requires_tech". |

## Missions

<a id="cities-city"></a>

### City street plans: `data/cities/<city>.json`

- **Path:** `data/cities/<city>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/city_plan.gd:for_feature`, `scripts/city_plan.gd:load_file`, `scripts/custom_missions/sado_overlay.gd`

A city's street plan: junctions, streets and their kinds, districts and their block zones, building looks. A zone "city" feature names it in "plan"; the city's buildings, lots, pavements and traffic are built from it.

Notes:

- A new city: a new file here and a zone feature {"type": "city", "plan": "`res://data/cities/<city>.json`", "c", "r", "id"}. The map's paved arterial / expressway roads ending within reach of a junction become its gates.
- The finished streets are cached in user://city_cache, keyed on the plan as the game reads it, a mod's patches laid on (city_build.gd:_cache_dir_for), so a patch or a whole-file replacement rebuilds the streets.
- Most of these files are generated by tools/gen_*.py (their _doc says which); outline, gates and landmarks are the tools' notes.

Example:

```json
{
  "kinds": {
    "avenue": {
      "trees": false
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `id` | `string` | `"city"` | - | The city's id (groups, cache folder; the zone feature's id wins for its name). |
| `seed` | `int` | `1` | - | The city's random seed (buildings, yards, traffic). |
| `offset` | `array<number>` | `[0, 0]` | - | Shifts the whole plan by [x, z] m; the zone feature's offset wins. |
| `offset[]` | `number` | - | - | A shift, in m. |
| `centre` | `array<number>` | `[0, 0]` | - | The city centre [x, z] m (the core and mid rings are measured from it). |
| `centre[]` | `number` | - | - | A coordinate, in m. |
| `core_r` | `number` | `0.0` | - | The core's radius, in m (towers). |
| `mid_r` | `number` | `0.0` | - | The middle ring's radius, in m. |
| `rows` | `object` | `{}` | - | How many rows of buildings deep each block zone is. |
| `rows.<zone>` | `int` | - | one of `core`, `mid`, `outer`, `suburb`, `industrial`, `park`, `wide` | Rows for that zone (defaults: core 2, mid 2, outer 2, suburb 1, industrial 1). |
| `looks` | `object` | `{}` | - | Building looks by pattern: weights for each facade look. |
| `looks.<pattern>` | `object` | - | one of `tower`, `step`, `wing`, `slabs` | A building pattern. |
| `looks.<pattern>.<look>` | `number` | - | one of `flats`, `ribbon`, `brick`, `grid`, `glass` | The weight of that facade look for the pattern. |
| `districts` | `array<object>` | `[]` | - | Districts: polygons with their block zone (and yard kinds). |
| `districts[]` | `object` | - | - | One district. |
| `districts[].zone` | `string` | `"outer"` | one of `core`, `mid`, `outer`, `suburb`, `industrial`, `park`, `wide` | Its block zone. |
| `districts[].poly` | `array<array>` | required | - | Its outline [[x, z], ...] m. |
| `districts[].poly[]` | `array<number>` | - | - | One point. |
| `districts[].poly[][]` | `number` | - | - | A coordinate, in m. |
| `districts[].yards` | `array<string>` | - | - | The yard kinds its blocks use. |
| `districts[].yards[]` | `string` | - | - | A yard kind. |
| `kinds` | `object` | `{}` | - | Street kinds by name: width, pavement, corner radius, trees. |
| `kinds.<kind>` | `object` | - | - | One street kind (an edge names it). |
| `kinds.<kind>.w` | `number` | `8.0` | - | Carriageway width, in m. |
| `kinds.<kind>.walk` | `number` | `3.0` | - | Pavement width each side, in m. |
| `kinds.<kind>.r` | `number` | `5.0` | - | Kerb corner radius at junctions, in m. |
| `kinds.<kind>.trees` | `bool` | `false` | - | Street trees. |
| `kinds.<kind>.bare` | `bool` | `false` | - | No kerb or pavement (a bare road). |
| `nodes` | `object` | required | - | Junctions by id: [x, z] m. |
| `nodes.<node>` | `array<number>` | - | - | A junction's [x, z] in m. |
| `nodes.<node>[]` | `number` | - | - | A coordinate, in m. |
| `edges` | `array<array>` | required | - | Streets: each [a node id, b node id, kind name, optional [[x, z], ...] bend points]. |
| `edges[]` | `array<any>` | - | - | One street: [0] from node id, [1] to node id, [2] street kind (`kinds.<kind>`), [3] optional bend points [[x, z], ...] m. |
| `edges[][]` | `string` or `array<array>` | - | - | One field of the street record (see edges[]). |
| `edges[][][]` | `array<number>` | - | - | A bend point [x, z]. |
| `edges[][][][]` | `number` | - | - | A coordinate, in m. |
| `outline` | `array<array>` | - | - | Not read by the game (a note / leftover). |
| `outline[]` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `outline[][]` | `number` | - | - | Not read by the game (a note / leftover). |
| `gates` | `object` | - | - | Not read by the game (a note / leftover). |
| `gates.<name>` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `gates.<name>[]` | `number` | - | - | Not read by the game (a note / leftover). |
| `landmarks` | `array<object>` | - | - | Not read by the game (a note / leftover). |
| `landmarks[]` | `object` | - | - | Not read by the game (a note / leftover). |
| `landmarks[].at` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `landmarks[].at[]` | `number` | - | - | Not read by the game (a note / leftover). |
| `landmarks[].kind` | `string` | - | - | Not read by the game (a note / leftover). |

<a id="depot-fort"></a>

### Kamiyama depot fortifications: `data/depot_fort.json`

- **Path:** `data/depot_fort.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/depot.gd:_fort_build`

The Kamiyama depot's field fortifications (walls, bunkers, trenches, wire, obstacles, soldiers), in the depot's own frame: x right (east), z back, metres from the depot's "at". A story depot block's "fort" names the file ("" none).

Notes:

- A story depot block may point "fort" at another file with the same keys, so a mod can add its own.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `walls` | `array<array>` | `[]` | - | T-wall lines: each a list of points [[x, z], ...]. |
| `walls[]` | `array<array>` | - | - | One wall line. |
| `walls[][]` | `array<number>` | - | - | One point [x, z] m. |
| `walls[][][]` | `number` | - | - | A coordinate, in m. |
| `breaches` | `array<array>` | `[]` | - | Gaps left in the walls: [x0, z0, x1, z1] m. |
| `breaches[]` | `array<number>` | - | - | One gap. |
| `breaches[][]` | `number` | - | - | A coordinate, in m. |
| `bunkers` | `array<array>` | `[]` | - | Bunkers: [x, z, face deg, kind "bunker" \| "pillbox"]. |
| `bunkers[]` | `array<any>` | - | - | [0] x m, [1] z m, [2] facing deg, [3] kind. |
| `bunkers[][]` | `number` or `string` | - | - | One value (see bunkers[]). |
| `trenches` | `array<object>` | `[]` | - | Trenches: {pts, front, style}. |
| `trenches[]` | `object` | - | - | One trench. |
| `trenches[].pts` | `array<array>` | required | - | Its line [[x, z], ...] m. |
| `trenches[].pts[]` | `array<number>` | - | - | One point. |
| `trenches[].pts[][]` | `number` | - | - | A coordinate, in m. |
| `trenches[].front` | `array<number>` | - | - | The way it faces [dx, dz]. |
| `trenches[].front[]` | `number` | - | - | One axis. |
| `trenches[].style` | `int` | `0` | one of `0`, `1` | 0 fire trench, 1 support trench. |
| `wire` | `array<array>` | `[]` | - | Wire runs: [x0, z0, x1, z1] m. |
| `wire[]` | `array<number>` | - | - | One run. |
| `wire[][]` | `number` | - | - | A coordinate, in m. |
| `hedgehogs` | `array<object>` | `[]` | - | Rows of hedgehogs: {from, to, depth, n}. |
| `hedgehogs[]` | `object` | - | - | One row. |
| `hedgehogs[].from` | `array<number>` | required | - | Start [x, z] m. |
| `hedgehogs[].from[]` | `number` | - | - | A coordinate. |
| `hedgehogs[].to` | `array<number>` | required | - | End [x, z] m. |
| `hedgehogs[].to[]` | `number` | - | - | A coordinate. |
| `hedgehogs[].depth` | `number` | `20.0` | - | The band's depth, in m. |
| `hedgehogs[].n` | `int` | `10` | - | How many. |
| `teeth` | `array<object>` | `[]` | - | Dragon's teeth: {from, to, rows}. |
| `teeth[]` | `object` | - | - | One run. |
| `teeth[].from` | `array<number>` | required | - | Start [x, z] m. |
| `teeth[].from[]` | `number` | - | - | A coordinate. |
| `teeth[].to` | `array<number>` | required | - | End [x, z] m. |
| `teeth[].to[]` | `number` | - | - | A coordinate. |
| `teeth[].rows` | `int` | - | - | Rows of teeth. |
| `jersey` | `array<array>` | `[]` | - | Jersey barriers: [x0, z0, x1, z1] m. |
| `jersey[]` | `array<number>` | - | - | One run. |
| `jersey[][]` | `number` | - | - | A coordinate. |
| `booms` | `array<array>` | `[]` | - | Boom gates: [x, z, face deg, length m]. |
| `booms[]` | `array<number>` | - | - | One boom. |
| `booms[][]` | `number` | - | - | A value. |
| `posts` | `array<array>` | `[]` | - | Guard posts: [x, z, face deg]. |
| `posts[]` | `array<number>` | - | - | One post. |
| `posts[][]` | `number` | - | - | A value. |
| `soldiers` | `array<object>` | `[]` | - | Soldier groups: {at, n, r, pose, face}. |
| `soldiers[]` | `object` | - | - | One group. |
| `soldiers[].at` | `array<number>` | required | - | [x, z] m. |
| `soldiers[].at[]` | `number` | - | - | A coordinate. |
| `soldiers[].n` | `int` | `4` | - | How many. |
| `soldiers[].r` | `number` | `5.0` | - | Spread radius, in m. |
| `soldiers[].pose` | `string` | - | one of `idle`, `aim`, `load`, `point`, `walk`, `kneel`, `mix` | What they're doing. |
| `soldiers[].face` | `number` | - | - | Facing, in degrees. |

<a id="drift-cavern-grid"></a>

### Drift cavern floor and roof grid: `data/drift_cavern_grid.bin`

- **Path:** `data/drift_cavern_grid.bin`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/drift_cavern.gd:setup_at`

The drift cavern's floor and roof heights: uncompressed 32-bit float pairs (floor, roof, in m over the gate's floor) for nbk rows x nlat columns (data/drift_cavern_kit.json); -1e8 or less means no floor there.

Notes:

- Made by tools/blender/drift_cavern_kit.py from the cavern model.

Not JSON: no keys (binary).

<a id="drift-cavern-kit"></a>

### Drift cavern shape: `data/drift_cavern_kit.json`

- **Path:** `data/drift_cavern_kit.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/drift_cavern.gd:setup_at`

The frame of the Hive drift gate's cavern: its floor-and-roof grid (data/drift_cavern_grid.bin) size, where it opens and ends, its pillars.

Notes:

- Missing file or grid: the cavern is off (a warning in the log).
- Made with data/drift_cavern_grid.bin by tools/blender/drift_cavern_kit.py; nbk and nlat must match the grid file.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `grid` | `number` | required | - | The grid's cell size, in m. |
| `lat0` | `number` | required | - | The grid's first column, in m across the cavern. |
| `nbk` | `int` | required | - | Rows along the cavern (the grid file has nbk x nlat cells). |
| `nlat` | `int` | required | - | Columns across the cavern. |
| `t1` | `number` | `0.0` | - | Where along the cavern it opens out, in m. |
| `end` | `number` | `0.0` | - | Where the cavern ends, in m. |
| `back` | `number` | `0.0` | - | The cavern's back wall, in m. |
| `pillars` | `array<array>` | `[]` | - | Pillars: [along m, across m, radius m, top m]. |
| `pillars[]` | `array<number>` | - | - | One pillar: [0] along m, [1] across m, [2] radius m, [3] top m. |
| `pillars[][]` | `number` | - | - | A value. |
| `scale` | `number` | - | - | Not read by the game (a note / leftover). |
| `track` | `array<array>` | - | - | Not read by the game (a note / leftover). |
| `track[]` | `array<any>` | - | - | Not read by the game (a note / leftover). |
| `track[][]` | `any` | - | - | Not read by the game (a note / leftover). |

<a id="hive-drift-boxes"></a>

### Hive drift gate collision boxes: `data/hive_drift_boxes.json`

- **Path:** `data/hive_drift_boxes.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/hive_site.gd:PIECE_BOXES`

The hard boxes (what TSFs stand on and bump into) for the Hive's drift gate, burrow and cavern models. Used only on a zone with hive.drift_model.

Notes:

- Fitted to the models by tools/blender scripts; change the model and the boxes together.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `drift` | `array<array>` | required | - | The drift gate model's hard boxes. Each [cx, cy, cz, hx, hy, hz, yaw]: centre and half-size in m in the model's frame, yaw in degrees. |
| `drift[]` | `array<number>` | - | - | One box: [0..2] centre m, [3..5] half-size m, [6] yaw deg. |
| `drift[][]` | `number` | - | - | A value (see the box). |
| `burrow` | `array<array>` | required | - | A burrow's hard boxes. Each [cx, cy, cz, hx, hy, hz, yaw]: centre and half-size in m in the model's frame, yaw in degrees. |
| `burrow[]` | `array<number>` | - | - | One box: [0..2] centre m, [3..5] half-size m, [6] yaw deg. |
| `burrow[][]` | `number` | - | - | A value (see the box). |
| `cavern` | `array<array>` | required | - | The drift cavern's hard boxes. Each [cx, cy, cz, hx, hy, hz, yaw]: centre and half-size in m in the model's frame, yaw in degrees. |
| `cavern[]` | `array<number>` | - | - | One box: [0..2] centre m, [3..5] half-size m, [6] yaw deg. |
| `cavern[][]` | `number` | - | - | A value (see the box). |
| `cavern_pillars` | `array<array>` | - | - | Not read by the game (a note / leftover). |
| `cavern_pillars[]` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `cavern_pillars[][]` | `number` | - | - | Not read by the game (a note / leftover). |

<a id="landmarks"></a>

### Landmarks: `data/landmarks.json`

- **Path:** `data/landmarks.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/landmarks.gd:config`

Which zones get the generated landmarks (railways, bridges, viaducts, power lines, a dam, shrines, ruins, rocks) and their limits.

Notes:

- Placed from the zone's seed, the same on every machine; the join check refuses a guest whose landmark setting differs from the host's.

Example:

```json
{
  "features": {
    "dam": false
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `enabled` | `bool` | `false` | - | Landmarks on (rail lines, bridges, viaducts, power lines, a dam, shrines, ruins, rocks); --landmarks=on\|off wins. Players with a different setting can't join each other. |
| `zones` | `array<string>` | `[]` | - | The zones that get landmarks. |
| `zones[]` | `string` | - | - | A zone id. |
| `features` | `object` | `{}` | - | Each landmark kind on or off. |
| `power_lines` | `int` | `2` | - | How many power lines. |
| `shrines_max` | `int` | `6` | - | The most shrines. |
| `dam_height` | `number` | `36.0` | - | The dam's height, in m. |
| `dam_max_width` | `number` | `1500.0` | - | The widest valley a dam may close, in m. |
| `features.rail` | `bool` | `true` | - | The rail on or off (a zone's landmarks_off can turn it off there). |
| `features.bridges` | `bool` | `true` | - | The bridges on or off (a zone's landmarks_off can turn it off there). |
| `features.viaduct` | `bool` | `true` | - | The viaduct on or off (a zone's landmarks_off can turn it off there). |
| `features.power` | `bool` | `true` | - | The power on or off (a zone's landmarks_off can turn it off there). |
| `features.dam` | `bool` | `true` | - | The dam on or off (a zone's landmarks_off can turn it off there). |
| `features.shrines` | `bool` | `true` | - | The shrines on or off (a zone's landmarks_off can turn it off there). |
| `features.ruins` | `bool` | `true` | - | The ruins on or off (a zone's landmarks_off can turn it off there). |
| `features.rocks` | `bool` | `true` | - | The rocks on or off (a zone's landmarks_off can turn it off there). |

<a id="missions-mission"></a>

### The game's missions: `data/missions/<id>.json`

- **Path:** `data/missions/<id>.json`
- **Also:** `data/missions/dev/<id>.json`
- **Status:** content
- **Patchable:** partly
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/sortie_gen.gd:load_mission`, `scripts/mission_board.gd:load_mission`, `scripts/main.gd:_ready`, `scripts/main_core.gd`, `scripts/briefing.gd:_ready`, `scripts/brief_slide.gd`, `scripts/radio.gd:_load`, `scripts/radio.gd:flight_pickable`, `scripts/radio.gd:flight_of`, `scripts/radio.gd:_preload_takes (raw text)`, `scripts/pilot_gen.gd:for_mission`, `scripts/pilot_gen.gd:zero_story`, `scripts/loading_screen.gd:mission_title`, `scripts/tac_map.gd:_build_places`, `scripts/cosmetics.gd`, `scripts/flight_two.gd:plan`, `scripts/landmarks.gd`, `scripts/swarm_core.gd:formations_for`, `scripts/swarm.gd:_ready`, `scripts/allies_units.gd:spawn_mission`, `scripts/defences.gd:setup`, `scripts/front_band.gd:ensure`, `scripts/zone_fleet.gd:block_of`, `scripts/landing_craft.gd`, `scripts/weapons_order.gd:begin`, `scripts/embark.gd`, `scripts/pad_service.gd:setup`, `scripts/ground_ride.gd:reset`, `scripts/orbital_divers.gd`, `scripts/lounge_cast.gd`, `scripts/iso_cast.gd`, `scripts/lounge_guest.gd`, `scripts/chibi_lobby.gd`, `scripts/operation.gd:setup`, `scripts/allies_showcase.gd`, `scripts/seawall_site.gd:launch_of`, `scripts/strain_watch.gd`, `scripts/story_sortie.gd`, `scripts/pvp_match.gd`, `scripts/op_respawn.gd`, `scripts/op_flights.gd`, `scripts/op_herds.gd`, `scripts/main_debrief.gd`, `scripts/after_action.gd`, `scripts/misconduct.gd`, `scripts/awards.gd`, `scripts/sorties_flown.gd`, `scripts/pilot_radio.gd`, `scripts/custom_missions/variant.gd`, `scripts/main.gd:42 (--sortie-validate, raw)`, `scripts/debug_scenes.gd:441 (a debug preset's forced roll, raw)`, `scripts/beach_feed.gd`, `scripts/carrier_start.gd`, `scripts/death_cam.gd`, `scripts/depot.gd`, `scripts/drift_ambush.gd`, `scripts/drill_mimic.gd`, `scripts/evac.gd`, `scripts/evac.gd:cue`, `scripts/formation.gd`, `scripts/front_life.gd`, `scripts/front_life.gd:setup`, `scripts/hangar_base.gd`, `scripts/last_resort.gd`, `scripts/livery.gd`, `scripts/objective_holo.gd:setup`, `scripts/other_wing.gd`, `scripts/prologue.gd`, `scripts/prologue.gd:cue`, `scripts/radio.gd`, `scripts/radio.gd:preload_leader`, `scripts/resupply.gd`, `scripts/resupply.gd:cue`, `scripts/sim_bout.gd`, `scripts/sim_bout.gd:cue`, `scripts/sortie_gen.gd:compile`, `scripts/sortie_hunt.gd`, `scripts/sortie_hunt.gd:cue`, `scripts/story.gd`, `scripts/story.gd:_cue`, `scripts/story.gd:_drill`, `scripts/story.gd:_enter`, `scripts/story.gd:_follow`, `scripts/story.gd:_march_setup`, `scripts/story.gd:_next`, `scripts/story.gd:_pt_static`, `scripts/story.gd:_skip_to`, `scripts/story.gd:_slave_on`, `scripts/story.gd:setup`, `scripts/story_core.gd`, `scripts/story_core.gd:_marker`, `scripts/story_core.gd:_optics_who`, `scripts/story_core.gd:_waypoint`, `scripts/story_core.gd:persona_of`, `scripts/story_core.gd:success`, `scripts/story_deaths.gd`, `scripts/story_debug.gd:_drift_bark`, `scripts/story_debug.gd:_nag`, `scripts/story_debug.gd:_set_lead`, `scripts/story_debug.gd:autopilot`, `scripts/story_endings.gd`, `scripts/story_endings.gd:_disabled`, `scripts/story_events.gd`, `scripts/story_events.gd:_do`, `scripts/story_follow.gd`, `scripts/story_follow.gd:_drill_done`, `scripts/story_follow.gd:_follow_easy`, `scripts/story_front.gd`, `scripts/story_front.gd:cue`, `scripts/story_front.gd:setup`, `scripts/story_groups.gd`, `scripts/story_lead.gd:_pace_order`, `scripts/story_lulls.gd`, `scripts/story_route.gd`, `scripts/story_sortie.gd:_ceiling_fall_tick`, `scripts/story_sortie.gd:cue`, `scripts/story_sortie.gd:on_enter`, `scripts/story_state.gd`, `scripts/strain_watch.gd:_marks`, `scripts/tac_map.gd`, `scripts/tsf_fight.gd`, `scripts/tsf_fight.gd:cue`, `scripts/tutorial.gd`, `scripts/tutorial.gd:cue`, `scripts/tutorial.gd:keys`, `scripts/wave_director.gd`, `scripts/wave_director.gd:_sea_setup`, `scripts/wingman_state.gd`, `scripts/zone_fleet.gd`, `scripts/zone_props.gd`
- **Docs:** `docs/MODDING.md#a-squads-style`

One mission on the MISSION BOARD: its board text, map, start, sky, flight, briefing, BETA, allies, defences and (in a story mission) the story script. A file with "sortie" is a template that the game rolls and compiles from data/sorties. A new file adds a mission to the board.

Notes:

- Read in play through Mods.read_json (SortieGen.load_mission, MissionBoard.load_mission, Radio, PilotGen, LoadingScreen, TacMap, Cosmetics, FlightTwo, Landmarks), so patches work on every key. Read raw: main.gd:42 (--sortie-validate, a test flag), debug_scenes.gd:441 (a DEBUG SCENES preset with a forced sortie roll rolls the unpatched template) and radio.gd:_preload_takes (looks for the text "story" in the file to pick which voice takes to preload). Hence patchable "partly".
- A new file here goes on the board (unless dev, obsolete, intro or operation_only) and into the multiplayer key; its "id" must be the file name.
- A file with "sortie" is a template: the type's data/sorties files are rolled and compiled into an ordinary story mission at prime (the type's "mission" block fills keys the file doesn't have; its formations, allies, defences and params always win). The compiled mission also gets the keys marked "Written by the sortie compiler".
- Points (briefing "at", "pts", "to", "from", "cam"): [x, z] in m; a zone place (waypoint, village id, "base"); "`story:<point>`" (the story's points); "`formation:<n>`"; "`nest:<n>`"; "`road:<z>`"; "start"; "`op:<key>`"; "`wing:<name>`"; "ally:&lt;group name>"; {"p": point, "dx": m, "dz": m}. In a sortie's pieces also "`role:<path>`" (resolved at compile).
- Coordinates: x east, z south (north is -z), metres. Degrees: 0 = north.
- The story block (story.*) is the story sequencer's script: beats, cues, the lead's orders, end conditions. Its cue kinds and their positions are listed in the notes starting "Cue kind".
- Every story.* key is read through Mods.read_json on the mission file (patchable); the story block is part of the mission file, so mission packs and patches can change any of it.
- Cue format: [time, kind, args...]. The kind is at position [1]; [0] is the time. Time forms: a number (s into the beat); "+s" (s after the beat's queued lines are said); "`dead:<cs>`+s"; "landed+s" (the whole flight down); "landed&`<cond>`+s"; "mopped+s"; "after:&lt;line id>+s" (after that line went out); "`when:<cond>`+s" (Prologue conditions: noe, jump, legs, air, he, `near:<place>``:<m>`, `low:<cs>`, `dry:<cs>`, `contact:<m>`, `beta:<place>``:<m>`, `seen:<place>``:<m>`, landed, `behind:<group>``:<m>`, `<cs>.<event>`, `ever:<cs>.<event>`; join with &).
- Cue dispatch order: Story._cue (scripts/story.gd), then Resupply, StorySortie (its own, then TsfFight, SortieHunt, Evac), StoryFront, Tutorial, Prologue (and SimBout). A kind name handled earlier wins: "flank" is story.gd's flank-arrows cue, never Tutorial's [t, "flank", cs, [x, y, z]]; "mop_up" is story.gd's [t, "mop_up", groups, max s] (StoryFront's [t, "mop_up", group, s] is never reached).
- A cue kind no dispatcher knows is ignored silently.
- until: any one condition met moves to "next" (or to the beat the condition names). Checked in order: the sortie's objective gone, downed, gone, t, min_t (holds), requires_dead (holds), all_cues (holds), then the rest; then Resupply, StorySortie (and its parts), StoryFront, Tutorial, Prologue.
- Places (lead.to, via, waypoint, start, cue places): [x, z] m; a story point name; a zone place name ("base", pads, villages; optional "zone:" prefix); "farm:x,z"; "farm_open:x,z,d"; "@waypoint" (the HUD marker); "@front"; "drift_cavern". Waypoints also take "lead", "`group:<g>`", "`mass:<g>`", "`near:<spec>`" (with beat near_c / near_r), "`alive:<g>`", "`lasers:<g>`", "`tracked:<g>`", "fort:marching".
- Sortie pieces (`data/sorties/<type>/<stage>_<variant>.json`) carry "beats" in this same language; SortieGen.compile joins them with sortie.json's "story" block into one story (sortie: true). Pieces may also use the compile placeholders "`role:<path>`", "@next", "@`stage:<id>`", "@prev_exit", resolved before the story runs.
- Line ids anywhere in a story are radio line ids (data/radio_lines and the voice folders); "{flight}" in an alias id is filled with the flight name.
- Keys marked "Sortie" are written by SortieGen.compile or sortie.json and are meant for modular sorties; hand-written stories rarely need them. Their deep sub-keys (director, other_wing, fleet, fire_plan, tsf_fight, march, sea) belong with the sortie files' own reference.
- beats[].pilot, beats[].ground, beats[].start / start_heading / dead / awake / leader / leak / skill / skip_lead only matter to tests and to starting a story part-way (--beat, debug scenes): they do nothing in a normal run.
- Test flags that read story keys: --beat=`<id>`, --auto=story, --pace-off, --pacelog, --story-shots, --ceilmap, --deathcam-all.

Cue kinds: 196, in a table in [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#missions-mission).

Example:

```json
{
  "squad_style": {
    "wing": "close",
    "other": "ranged"
  },
  "weather": "rain,fog=0.4"
}
```

Top-level keys only. The full table (1875 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#missions-mission).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `id` | `id` | required | - | The mission's id; must be the file's own name (the board loads `data/missions/<id>.json` by it). |
| `name` | `string` | required | - | The mission's title on the board, the loading screen, the debrief and the base's log. |
| `name_ja` | `string` | `""` | - | The title in Japanese, under the name on the board and the briefing wall. |
| `description` | `string` | `""` | - | The board's description. In a sortie whose flight callsign is picked, the word Taka / TAKA becomes the flight's name. |
| `category` | `string` | - | one of `story`, `training`, `sortie` | The board tab it goes on. Left out: story if story_mission, tutorial or simulation is true, else sortie. |
| `order` | `int` | `99` | - | Its place in the board's list (lower first). |
| `difficulty` | `string` | `"?"` | one of `E`, `D`, `C`, `B`, `A`, `S`, `-` | The grade letter shown on the board when the mission has no grades table (a sortie type's grades win). |
| `difficulty_name` | `string` | `""` | - | Words shown after the grade letter ("SIMULATOR - OPTIONAL"). |
| `board_art` | `res_path` | `""` | - | A picture shown over the name on the board (res://...png), the game's or a plain file of the mod's own; none if the file isn't there. A patch on this key alone isn't compared in multiplayer. |
| `simulation` | `bool` | `false` | - | A simulator mission: the SIM tag, no after-action report, off the pilot's record. |
| `tutorial` | `bool` | `false` | - | A tutorial: no after-action report, off the record; goes on the story tab when it has no category. |
| `story_mission` | `bool` | `false` | - | Goes on the story tab when it has no category. |
| `intro` | `bool` | `false` | - | The intro's own exercise: kept off the board (the intro flies it). |
| `dev` | `bool` | `false` | - | A test mission: kept off the board (--mission=`<id>` still flies it). |
| `obsolete` | `bool` | `false` | - | Retired: kept off the board; if it was the selected mission the board picks another. |
| `operation_only` | `bool` | `false` | - | No standard mission of its own: kept off the board (unless open_map), offered as a base for a custom mission. |
| `open_map` | `bool` | `false` | - | With operation_only: on the board's CUSTOM MISSIONS tab all the same, under OPEN MAPS, to fly with nothing on it (off the record). |
| `about` | `string` | - | - | Not read by the game (a note / leftover). |
| `seed` | `int` | `0` | - | A seed for the briefing's satellite-photo grain and the flown-sorties record (a sortie's roll has its own). |
| `sortie` | `id` | - | - | Makes this file a sortie TEMPLATE: the sortie type (`data/sorties/<type>/sortie.json`) is rolled and compiled into the mission when it's primed. |
| `zones` | `object` | - | - | A template's maps and their weights: the map is rolled from these (and the board's MAP picks among them). |
| `zone_sortie` | `object` | - | - | A template's maps flown as another sortie type: {zone: type}. |
| `zone` | `id` | `"corridor"` | - | The map: `data/zones/<zone>.json`. A template's map when it has no "zones". |
| `weather` | `string` or `object` | `"clear"` | one of `clear`, `overcast`, `rain`, `storm`, `dusk`, `dusk_rain`, `fog` | The sky: a preset name, with optional number overrides ("rain,fog=0.4"), or an object of the keys below. |
| `time_of_day` | `string` | - | one of `dawn`, `day`, `dusk`, `night` | The time the mission is set at, with any weather; left out: the weather's own light. Looks only. |
| `start` | `string` or `object` | `""` | - | Where the flight starts: a zone place name (data/zones waypoints / villages), or {x, z, yaw, ground}. None: the corridor road, or the story's start. |
| `launch` | `string` | - | one of `hangar`, `tube` | THE SEAWALL's launch site: the box hangar or the launch tubes. None: by the sortie's start (farp: the tubes), else the hangar. |
| `clearings` | `array` | - | - | Bare ground cleared before the props are placed (no trees): each a rectangle [x0, z0, x1, z1, edge m] or an object {c, r, edge, seed, stretch}. |
| `front_band` | `object` | - | - | The war-torn ground band at this mission's own front line (else the zone's / the defences' trench line). |
| `front_lines` | `array<object>` | - | - | The tactical map's front lines for this mission (only on its own zone); none: the zone's front; an empty list: no front line at all. |
| `player_wing` | `id` | `"ZERO"` | - | The flight's radio callsign (a wings key: ZERO, TAKA ...). In a sortie whose callsign the board picks, the pick wins. |
| `flight_pick` | `bool` | `false` | - | The board lets the player pick the flight's callsign (a story whose wing is unnamed). |
| `radio_alias` | `object` | - | - | Stand-ins for generic radio lines: {line id: [line ids to say instead]}; "{flight}" becomes this flight's own name. A story's alias wins. |
| `idle_banter` | `bool` | `true` | - | The wing's idle chatter in quiet moments (false: none). |
| `solo` | `bool` | `false` | - | No AI wingmen and no generated pilots: the player flies alone. |
| `generated_wing` | `bool` | `true` | - | The base's generated pilots fly the AI slots (false: the canon wing). |
| `zero_wing` | `bool` | `false` | - | Zero wing flies this story: they're out with the player, not in the lounge. |
| `formation` | `object` | - | - | The flight's own slot spots and flank spots. |
| `squad_style` | `string` or `object` | `"mid"` | one of `close`, `mid`, `ranged`, `long` | The AI flight's fighting range: a word for the player's flight, or {flight: word} by flight name (wing, other, relief, orbital, op). A pilot's own range wins. |
| `slot_loadouts` | `object` | - | - | {slot: loadout key}: an AI slot's weapons over its paint (data/loadouts.json); none: its place's own fit. |
| `haf` | `bool` | `false` | - | HAF (the high-altitude flight) is allowed from the start (a story cue can allow it later). |
| `hide_laser_charge` | `bool` | `false` | - | No Laser-class charge bar or whine: the pilot guesses when it fires. Default: true for ids starting "story". |
| `propellant_capacity` | `number` | `100` | at least 1 | The tank's size: 100 is normal; bigger burns slower (fuel use x 100 / this). |
| `weapons` | `string` | `"free"` | one of `hold`, `free` | The flight's weapons order at the start. |
| `weapons_auto` | `bool` | `true` | - | An AI lead calls weapons free on its own (false: only a story cue does). |
| `weapons_free_r` | `number` | `2500` | - | An AI lead calls weapons free this close to the objective (m). |
| `embark` | `bool` or `string` | `false` | one of `true`, `false`, `board`, `boot` | The start's intro when standing on the ground: true / "board" the lift ride, boarding and start-up; "boot" the start-up only; false none. |
| `embark_at` | `number` | - | at least 0 | A hangar start: seconds into the lift's timeline the boarding begins (the lift already down). |
| `pad_service` | `object` | - | - | The ground crew fuelling and arming the flight where it starts (only when it starts on the ground). |
| `lift_rearm` | `bool` | `false` | - | Bingo or dry: the flight is lifted out to rearm instead of being recalled. |
| `fob_rearm` | `bool` | `false` | - | Bingo while the supply convoy's frame is coming or up: the flight goes back to the frames, no recall. |
| `ride_home` | `object` | - | - | A tank that picks up a pilot on foot and drives them home (THE TANK RESCUE). |
| `reinforce` | `object` | - | - | UN orbital divers come down when the other flight is wiped out and the player's flight has lost enough. |
| `briefer` | `object` | - | - | Who gives the briefing (portrait, name plate, mouth). |
| `briefing` | `array<object>` | - | - | The briefing room's steps, in order: each drives the wall screen and plays a line. |
| `params` | `array<array<string>>` | - | - | MISSION PARAMETERS rows: [KEY, text]; on the board and the briefing (revealed by step). |
| `steps` | `array<string>` | - | - | The SORTIE PHASES chips on the briefing screen; a step's "chip" lights one. |
| `slides` | `array<object>` | - | - | The old wall projector's slides; only their "lines" are still used (the lounge's lines when there's no "briefing"). |
| `lounge_cast` | `object` | - | - | Hotaru Flight in the lounge while this mission is selected or primed; Tachibana briefs. |
| `formations` | `array<object>` | - | - | The BETA formations (herds). None: the corridor demo's three waves and main herd. |
| `big_beta` | `array<object>` | - | - | Big BETA on the map (data/beta_big.json), at most 12, in order (every machine the same). |
| `heavy_lasers` | `array<object>` | - | - | Heavy Laser-class on the map, in order (every machine the same). |
| `heavy_ship` | `object` | - | - | Heavy Laser-class fire on ships. |
| `forts` | `array<object>` | - | - | Fort-class on the map (each its place in the list as its id). |
| `hl_spot_charge` | `bool` | `false` | - | The strain watch's Heavy Laser-class charge calls stay quiet. |
| `hl_calls_scripted` | `bool` | `false` | - | The story says the Heavy Laser-class alarm and "it's down" itself: the strain watch doesn't. |
| `allies` | `array<object>` | - | - | Allied ground groups spawned at the start (in this order on every machine). |
| `allies_later` | `object` | - | - | Groups that come later by wave: {wave: [groups]} (landing craft bring them ashore on "craft_run"). |
| `ally_aim` | `object` | - | - | The army's aim: less accurate at range. |
| `allies_spectator` | `bool` | `false` | - | The player isn't BETA prey (the allies test scene). |
| `landing_craft` | `object` | - | - | Landing craft that bring "allies_later" waves ashore. |
| `fleet` | `object` | - | - | A fleet standing off the coast (the story's "fleet" wins; else this; else the zone's). |
| `zone_defences` | `bool` | `true` | - | Build the zone's standing defence line when the mission has no "defences" (false: none). |
| `defences` | `object` | - | - | Front-line defences: trenches, guns, bunkers and their soldiers. A single line may sit at the top level (line, depth, guns...). |
| `resupply` | `object` | - | - | The supply convoy, the supply drop and the flight's own drop request (keys as a sortie piece's "resupply": see sorties-piece). |
| `supply_pods` | `array<object>` | - | at most 8 | Supply containers on the ground from the start: {id, at: [x, z], face, load: rifles \| melee \| fuel, refill_s: 30 to 1800, or none to be used once}. |
| `operation` | `object` | - | - | An old multi-nest operation (no mission in the game uses it now): nests taken one by one, then a carpet bombing from a rally point. |
| `active_cap` | `int` | - | 320 to 2000 | Most BETA fighting one by one at once, all mission long, over the paces' own active_cap; left out: the mission's own (320, or its paces'). Raise with caution: it costs CPU, and in multiplayer the host's PC does all of that work, so the host needs a good rig. |
| `respawns` | `int` | `0` | -1 to 99 | ARCADE RESPAWNS: each human pilot's machine lost n more times (-1 unlimited, 0 off). Set by a GAME OPERATION. |
| `pvp` | `string` | - | one of `teams`, `ffa` | PvP between the human pilots (a GAME OPERATION's change; works only on a game operation). |
| `kill_goal` | `int` | `0` | 0 to 99 | With pvp: first to this many kills wins (0: the mission's own end). |
| `game_operation` | `object` | - | - | The GAME OPERATION's changes as applied (set by the game; the logs and PvP read it). |
| `op_flights` | `array<object>` | - | - | A GAME OPERATION's placed flights (see the operations reference). |
| `op_herds` | `array<object>` | - | - | A GAME OPERATION's placed herds (see the operations reference). |
| `pod_points` | `array<object>` | - | - | Pod drop points: where AI pilots take an ejected pilot's pod, and where a pod set down is saved: {at: [x, z]}. The nearest with no BETA within 300 m; none: the flight's home. |
| `fcp` | `array<object>` | - | - | A GAME OPERATION's Forward Command Posts and FARPs: {id, at: [x, z], face, farp: true for a FARP (no respawns), service: false for one out of use}. A frame that refits a TSF and, with respawns, sends out fresh ones, until the defences position named `op_<id>` is destroyed. |
| `sortie_type` | `id` | - | - | Written by the sortie compiler, not for a hand-written file: the sortie type compiled. |
| `sortie_roll` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the roll flown (seed, zone, picks, grade...): travels in the prime. |
| `sortie_facts` | `array<object>` | - | - | Written by the sortie compiler, not for a hand-written file: the facts the briefing and the flight reveal. |
| `sortie_stages` | `array<object>` | - | - | Written by the sortie compiler, not for a hand-written file: the stages and the variants picked. |
| `sortie_objective` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the type's objective. |
| `sortie_abort_stages` | `array` | - | - | Written by the sortie compiler, not for a hand-written file: the type's abort stages. |
| `sortie_knobs` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the grade's BETA knobs. |
| `sortie_tier` | `string` | - | - | Written by the sortie compiler, not for a hand-written file: the grade letter flown. |
| `sortie_tier_desc` | `string` | - | - | Written by the sortie compiler, not for a hand-written file: the grade's description. |
| `sortie_prop_start` | `number` | - | - | Written by the sortie compiler, not for a hand-written file: a start already flying a while: its tank. |
| `grade_rolled` | `bool` | - | - | Written by the sortie compiler, not for a hand-written file: the grade was rolled, not picked. |
| `hardship` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the debrief's FINAL grade spec (a rolled grade). |
| `hunt` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: sEARCH AND DESTROY / THE CULL's block (from the type's "hunt"). |
| `evac` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the evacuation (from the type's and the town piece's "evac"). |
| `captain` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: tHE CAPTAIN'S WING's block (from the type's "captain"). |
| `wave_line` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the broad front's layout (from the type's "wave_line"). |
| `front_life` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the front's life far off (from the type's "front_life"). |
| `d_budget` | `object` | - | - | Written by the sortie compiler, not for a hand-written file: the Destroyer-class budget a wave. |
| `story` | `object` | - | - | A mission's story: the beat-by-beat script (lines, cues, the lead's orders, what ends each beat). Present = the mission runs on the story sequencer. |
| `allies_showcase` | `object` | - | - | The allies test scene's script (dev missions only). |

<a id="sorties-piece"></a>

### Sortie pieces (stage variants): `data/sorties/<type>/<stage>_<variant>.json`

- **Path:** `data/sorties/<type>/<stage>_<variant>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/sortie_gen.gd:pack`, `scripts/sortie_gen.gd:roll`, `scripts/sortie_gen.gd:compile`, `scripts/sortie_gen.gd:with_picks`, `scripts/sortie_gen.gd:check`, `scripts/other_wing.gd:compile_into`, `scripts/custom_missions/variant.gd:capabilities`

One variant of one stage of a sortie type: the beats, places, BETA, allies, briefing and facts it adds when the roll picks it. A type rolls one piece per stage; a piece missing from a type falls back to its base type's.

Notes:

- beats[] items use the story beat language (see missions-story); only the sortie-only beat keys are listed here.
- Placeholders the compile resolves in a piece (beats, points, places): "@next" (the next stage's entry beat), "@`stage:<id>`" (that stage's entry beat), "@prev_exit" (where the previous stage's piece ended: its exit.at), "@next_to|`<fallback>`" (where the next stage's entry beat first sends the lead), "`role:<path>`" (the zone's role table: start.this, rtb.this.out/back/first, front.*, `push.<route>.<n>`, nest.c / reserve / g0-3 / c0-7 / h0-7 / search / sector / straggler / deep / approach / aim / sweep, `rel.<name>`, `town.<path>`, `battery.<name>`, resupply.*, exit.*, city.*; a role naming a list is spliced into the list it sits in), {name} labels in text (the role table's names, the nest's, the town's), and a plain string that is a role table or nest alias. "@waypoint" and "@front" are the story's own (resolved in flight).
- A new piece only flies if the type's stages[].variants lists its variant id (patch the sortie.json with it).
- Beat ids must be unique across the whole sortie; the first beat of a piece is its stage's entry.
- briefing / formations / allies use the mission languages (briefing step, formation, allies group): only the keys the game's files use are listed under them.

Example:

```json
{
  "threat": 2,
  "weight": {
    "all": 1,
    "brutal": 2
  },
  "facts": [
    {
      "en": "LASER-CLASS CONFIRMED AT THE NEST",
      "when": "brief"
    }
  ]
}
```

Top-level keys only. The full table (846 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#sorties-piece).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `about` | `string` | - | - | Not read by the game (a note / leftover). |
| `aim` | `string` | `"exact"` | one of `exact`, `search`, `sector` | How well the nest's place is known (role nest.aim; the fire plan's aim). |
| `allies` | `array<object>` | - | - | Allied groups this piece adds. |
| `beats` | `array<object>` | - | - | The stage's story beats, in order (the first is the stage's entry). |
| `briefing` | `array<object>` | - | - | This piece's briefing steps (a type's pack_briefing can replace them). |
| `briefing_mute` | `array<string>` | - | - | Line ids of the type's briefing left unspoken with this piece. |
| `carpet_sweep` | `array<string>` | - | - | Its groups the bombers' carpet also sweeps. |
| `defences` | `object` | - | - | Trench lines and gun positions (merged onto the type's). |
| `else` | `id` | - | - | The variant flown instead when "needs" isn't met. |
| `entry` | `object` | - | - | How the stage is entered (the validator's check only). |
| `evac` | `object` | - | - | Over the type's evacuation (lists add up). |
| `excludes` | `array<string>` | - | - | Picks this one rules out for later stages. |
| `exit` | `object` | - | - | Where and how the stage ends. |
| `facts` | `array<object>` | - | - | Facts this piece adds (the briefing's FACTS list). |
| `fire` | `object` | - | - | The arty pick's fire mission, timed to the flight's run in (the story's fire_plan). |
| `formations` | `array<object>` | - | - | BETA formations this piece adds. |
| `guns` | `bool` | - | - | The arty pick fires guns (the validator and the other flight read it). |
| `hunt` | `object` | - | - | SEARCH AND DESTROY knobs this piece sets (over the type's). |
| `id` | `id` | required | - | The variant id (the file is `<stage>_<id>.json`). |
| `intro` | `string` | - | one of `board`, `boot` | The start's intro: board = the lift ride up and boot at base; boot = start-up only. |
| `merge` | `object` | - | - | Cues for beats in other stages: {tag: [cue, ...]}; every beat whose "merge" names the tag gets them. |
| `name` | `string` | - | - | Its name (kept in the compiled mission's sortie_stages; not shown today). |
| `needs` | `string` | - | - | What the zone must have: chaff_allowed, evac_road, evac:&lt;town kind>, `town:<path>` (joined by &). Not met: "else" flies. |
| `params` | `array` | - | - | Briefing params rows: [KEY, text, ...]; a row replaces the same KEY. |
| `points` | `object` | - | - | Story points this piece adds (beats name them). |
| `prelude` | `array` | - | - | Cues put before the first beat's own (story cue language). |
| `prop_start` | `number` | - | at least 0 | A start already flying a while: seconds of propellant used. |
| `resupply` | `object` | - | - | The supply convoy, the supply drop and the flight's own request (merged into the mission's "resupply"). |
| `service` | `object` | - | - | Ground crew fuelling the flight at the start (scripts/pad_service.gd). |
| `stage` | `id` | required | - | The stage it belongs to. |
| `strip_cues` | `array<string>` | - | - | Cue names taken out of this piece's beats. |
| `threat` | `int` | `0` | at least 0 | Threat points: the picks' sum must sit in the grade's min_threat..max_threat. |
| `town` | `string` | - | - | The town kind this piece is about: role:town.* are that town's (the zone table's `evac.<kind>`). |
| `tsf_fight` | `object` | - | - | A fight with rogue TSFs (scripts/tsf_fight.gd); a piece's goes over the story's. |
| `weight` | `number` or `object` | `1.0` | at least 0 | Its roll weight, or per tier word {hard, harder, brutal, all} (a grade's "weights" for the stage win). |
| `with` | `object` | - | - | Keys used only with another pick: {"`<stage>``:<variant>`": {keys}} replace this piece's. |

<a id="sorties-other-wing"></a>

### The other flight: `data/sorties/<type>/other_wing.json`

- **Path:** `data/sorties/<type>/other_wing.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/other_wing.gd:cfg_of`, `scripts/other_wing.gd:roll_sub`, `scripts/other_wing.gd:compile_into`, `scripts/sortie_gen.gd:_validate_space`

The second AI TSF flight that may fly the sortie beside the player's: the odds per grade, who flies, its route behaviour, its BETA waves and its radio.

Notes:

- No base fallback for the odds: a type without the file never rolls the other flight.
- `waves.<grade>`[].at indexes the zone role table's push_waves route; the piece's exit.at (`role:push.<route>`...) picks the route.

Example:

```json
{
  "chance": {
    "B": 0.5,
    "A": 0.7
  },
  "speed": {
    "push": 160
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `agl` | `number` | `28.0` | at least 0 | Cruise height (m). |
| `bingo` | `number` | `18.0` | at least 0 | Fuel % it goes home at. |
| `broken` | `int` | `2` | at least 0 | Machines left when it counts as broken. |
| `callsigns` | `array<string>` | `["SHIDEN", "OBORO"]` | - | Callsigns it may fly under. |
| `callsigns[]` | `string` | - | - | A callsign. |
| `chance` | `object` | - | - | Chance the other flight flies, per grade. |
| `chance.<grade>` | `number` | `0.0` | 0 to 1; one of `D`, `C`, `B`, `A`, `S` | The chance at that grade. |
| `classes` | `object` | - | - | Pilot classes per grade (default VETERAN, PILOT, ROOKIE, ROOKIE). |
| `classes.<grade>` | `array<string>` | - | - | Classes, one per machine. |
| `classes.<grade>[]` | `string` | - | one of `ACE`, `VETERAN`, `PILOT`, `ROOKIE` | A pilot class. |
| `cover` | `object` | - | - | Covering the player's flight. |
| `cover.latched` | `int` | `2` | at least 0 | Tank-class on a pilot before it helps. |
| `cover.max` | `number` | `40.0` | at least 0 | Most seconds of cover. |
| `cover.r` | `number` | `600.0` | at least 0 | Cover radius (m). |
| `dry` | `number` | `0.12` | 0 to 1 | Ammo share it calls dry at. |
| `find_r` | `number` | `1300.0` | at least 0 | Range it finds the nest at (m). |
| `flanks` | `object` | - | - | Flank offsets by slot. |
| `flanks.<n>` | `array<number>` | - | - | [x, y, z] for slot n (m). |
| `flanks.<n>[]` | `number` | - | - | Offset (m). |
| `formation` | `object` | - | - | Flying as one formation with the player's flight (in place of its own route). |
| `formation._<comment>` | `any` | - | - | A comment: not read. |
| `formation.callsign` | `string` | - | - | Its callsign; "flight": the player's, numbered on. |
| `formation.number_from` | `int` | `1` | at least 1 | Its first number. |
| `formation.split` | `object` | - | - | How it splits off to take packs. |
| `formation.split._<comment>` | `any` | - | - | A comment: not read. |
| `formation.split.grind` | `bool` | `false` | - | It grinds instead of striking. |
| `formation.split.hold_r` | `number` | `1700.0` | at least 0 | Hold radius (m). |
| `formation.split.orbit_r` | `number` | `500.0` | at least 0 | Orbit radius (m). |
| `formation.split.packs` | `int` | `0` | at least 0 | Packs it takes. |
| `formation.split.pick` | `string` | `""` | - | The group it picks. |
| `formation.split.post` | `number` | `450.0` | at least 0 | Post distance (m). |
| `formation.split.strike_max` | `int` | `6` | at least 0 | Largest group it strikes. |
| `formation.station` | `array<number>` | `[0, 0, 240]` | - | Its place off the lead [x, y, z] (m). |
| `formation.station[]` | `number` | - | - | Offset (m). |
| `formation.station_kill` | `array<number>` | - | - | Its place during the kill [x, y, z] (m). |
| `formation.station_kill[]` | `number` | - | - | Offset (m). |
| `formation.toward` | `array<number>` | - | - | The way it faces. |
| `formation.toward[]` | `number` | - | - | Direction part. |
| `hold` | `object` | - | - | Holding a place. |
| `hold.fire_after` | `number` | `20.0` | at least 0 | Seconds before it fires on what comes. |
| `hold.max` | `number` | `100.0` | at least 0 | Most seconds held. |
| `hold.r` | `number` | - | at least 0 | Hold radius (m). |
| `launch_after` | `number` | `6.0` | at least 0 | Seconds after the player's flight it launches. |
| `livery` | `object` | - | - | The flight's paint (as a hangar livery). |
| `livery.accent` | `string` | - | - | Accent colour (#rrggbb). |
| `livery.decals` | `object` | - | - | Decals by place. |
| `livery.decals.l_shoulder` | `string` | - | - | Left shoulder decal id. |
| `livery.decals.r_shoulder` | `string` | - | - | Right shoulder decal id. |
| `livery.main` | `string` | - | - | Main colour (#rrggbb). |
| `livery.pattern` | `string` | - | - | Paint pattern id. |
| `livery.trim` | `string` | - | - | Trim colour (#rrggbb). |
| `loadouts` | `array<string>` | - | - | A named loadout per slot. |
| `loadouts[]` | `string` | - | - | A loadout id. |
| `park` | `array` | `[[-90, 170], [-30, 170], [30, 170], [90, 170]]` | - | Where its machines park at the start ([x, z] off the start). |
| `park[]` | `array<number>` | - | - | A parking place. |
| `park[][]` | `number` | - | - | Offset (m). |
| `park_hangar` | `array` | - | - | Parking places in THE SEAWALL's hangar. |
| `park_hangar[]` | `array<number>` | - | - | A parking place. |
| `park_hangar[][]` | `number` | - | - | A coordinate (m). |
| `radio` | `object` | - | - | Its radio. |
| `radio.gap` | `number` | `28.0` | at least 0 | Least seconds between its calls. |
| `radio.grief_max` | `int` | `2` | at least 0 | Most grief calls. |
| `radio.kill_gap` | `number` | - | - | Not read by the game (a note / leftover). |
| `radio.loss_calls` | `int` | `1` | at least 0 | Loss calls it makes. |
| `retire` | `object` | - | - | Going home. |
| `retire.back` | `number` | `1500.0` | at least 0 | How far back it retires (m). |
| `retire.far` | `number` | `2500.0` | at least 0 | It's gone past this (m). |
| `ring` | `object` | - | - | Ringing the nest. |
| `ring.after` | `number` | `12.0` | at least 0 | Seconds before it rings. |
| `ring.min` | `number` | `120.0` | at least 0 | Closest (m). |
| `ring.noe_r` | `number` | `750.0` | at least 0 | It flies nap-of-the-earth within this (m). |
| `ring.press` | `number` | `6.0` | at least 0 | How hard it presses. |
| `ring.standoff` | `number` | `340.0` | at least 0 | Standoff (m). |
| `slot0` | `int` | - | - | Not read by the game (a note / leftover). |
| `slots` | `object` | - | - | Formation offsets by slot. |
| `slots.<n>` | `array<number>` | - | - | [x, y, z] for slot n (m). |
| `slots.<n>[]` | `number` | - | - | Offset (m). |
| `speed` | `object` | - | - | Its speeds (km/h). |
| `speed.approach` | `number` | `110` | at least 0 | Speed while approaching. |
| `speed.push` | `number` | `140` | at least 0 | Speed while pushing. |
| `speed.ring` | `number` | `32` | at least 0 | Speed while ringing. |
| `speed.search` | `number` | `60` | at least 0 | Speed while searching. |
| `speed.transit` | `number` | `140` | at least 0 | Speed while in transit. |
| `speed.withdraw` | `number` | `140` | at least 0 | Speed while withdrawing. |
| `stall` | `object` | - | - | When it counts as stalled. |
| `stall.max` | `number` | `150.0` | at least 0 | Most seconds stalled. |
| `stall.n` | `int` | `14` | at least 0 | BETA near. |
| `stall.r` | `number` | - | at least 0 | Radius (m). |
| `surge` | `object` | - | - | Surging at the nest. |
| `surge.r` | `number` | `1300.0` | at least 0 | Range (m). |
| `surge.speed` | `number` | `7.0` | at least 0 | Speed (m/s). |
| `surge.stop` | `number` | `600.0` | at least 0 | It stops this near (m). |
| `wake_r` | `number` | `2300.0` | at least 0 | Its waves wake this near (m). |
| `wave_mix` | `object` | `{"tank": 0.6, "warrior": 0.3, "grappler": 0.1}` | - | The waves' kind shares. |
| `wave_mix.destroyer` | `number` | - | 0 to 1 | Share of that kind. |
| `wave_mix.grappler` | `number` | - | 0 to 1 | Share of that kind. |
| `wave_mix.tank` | `number` | - | 0 to 1 | Share of that kind. |
| `wave_mix.warrior` | `number` | - | 0 to 1 | Share of that kind. |
| `wave_rx` | `number` | `330.0` | at least 0 | Half width of a wave (m). |
| `wave_rz` | `number` | `150.0` | at least 0 | Half depth of a wave (m). |
| `wave_speed` | `number` | `16.0` | at least 0 | Waves' speed (m/s). |
| `waves` | `object` | - | - | BETA waves sent at it per grade (a grade missing: B's). |
| `waves.<grade>` | `array<object>` | - | - | The waves at that grade. |
| `waves.<grade>[]` | `object` | - | - | One wave. |
| `waves.<grade>[].at` | `int` | `0` | at least 0 | Index into the zone's push_waves route. |
| `waves.<grade>[].count` | `int` | `250` | at least 1 | BETA in it. |

<a id="sorties-relief"></a>

### The relief flight: `data/sorties/<type>/relief.json`

- **Path:** `data/sorties/<type>/relief.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/relief_flight.gd:cfg_of`, `scripts/relief_flight.gd:setup`, `scripts/story_sortie.gd:_prewarm_relief`

The TSF flight that comes to relieve the player's on a story "relief" cue: whether and when it comes per grade, where from, who flies and what it says.

Notes:

- The cue is [t, "relief", post, from(, profile)]: a profile's keys go over the file's.
- No base fallback: the file is read for the mission's own sortie type.

Example:

```json
{
  "eta": {
    "B": [
      180,
      210
    ]
  },
  "none": {
    "S": 0.3
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `agl` | `number` | `28.0` | at least 0 | Cruise height (m). |
| `callsigns` | `array<string>` | `["OBORO", "SHIDEN"]` | - | Callsigns it may fly under. |
| `callsigns[]` | `string` | - | - | A callsign. |
| `classes` | `object` | - | - | Pilot classes per grade. |
| `classes.<grade>` | `array<string>` | - | - | Classes, one per machine. |
| `classes.<grade>[]` | `string` | - | one of `ACE`, `VETERAN`, `PILOT`, `ROOKIE` | A pilot class. |
| `delay` | `object` | - | - | A delay per grade. |
| `delay.<grade>` | `array<number>` | `[0, 0, 0]` | - | [chance, lo s, hi s]. |
| `delay.<grade>[]` | `number` | - | at least 0 | Chance or seconds. |
| `eta` | `object` | - | - | Seconds until it arrives, per grade. |
| `eta.<grade>` | `array<number>` | `[200, 230]` | - | [lo, hi] seconds. |
| `eta.<grade>[]` | `number` | - | at least 0 | Seconds. |
| `flanks` | `object` | - | - | Flank offsets by slot. |
| `flanks.<n>` | `array<number>` | - | - | [x, y, z] (m). |
| `flanks.<n>[]` | `number` | - | - | Offset (m). |
| `hold_none` | `number` | `240.0` | at least 0 | With no relief: seconds the flight holds before it's told. |
| `livery` | `object` | - | - | The flight's paint (as a hangar livery). |
| `livery.accent` | `string` | - | - | Accent colour (#rrggbb). |
| `livery.decals` | `object` | - | - | Decals by place. |
| `livery.decals.l_shoulder` | `string` | - | - | Left shoulder decal id. |
| `livery.decals.r_shoulder` | `string` | - | - | Right shoulder decal id. |
| `livery.main` | `string` | - | - | Main colour (#rrggbb). |
| `livery.pattern` | `string` | - | - | Paint pattern id. |
| `livery.trim` | `string` | - | - | Trim colour (#rrggbb). |
| `none` | `object` | - | - | Chance no relief comes, per grade. |
| `none.<grade>` | `number` | `0.0` | 0 to 1; one of `D`, `C`, `B`, `A`, `S` | The chance. |
| `on_line` | `string` | `"st_sj_cp_relief_on"` | - | Radio line as it arrives ("": the flight stays). |
| `post_side` | `number` | `320.0` | - | Its post's offset to the side (m). |
| `profiles` | `object` | - | - | Named profiles: keys over the file's (a relief cue names one). |
| `profiles.<profile>` | `object` | - | - | One profile (any of the file's keys). |
| `profiles.<profile>._<comment>` | `any` | - | - | A comment: not read. |
| `profiles.<profile>.<key>` | `any` | - | - | A key over the file's. |
| `send_at_alive` | `int` | `-1` | - | It's sent when this many of the flight are left (-1: on time). |
| `short` | `object` | - | - | Chance it comes one machine short, per grade. |
| `short.<grade>` | `number` | `0.0` | 0 to 1 | The chance. |
| `slot0` | `int` | - | - | Not read by the game (a note / leftover). |
| `slots` | `object` | - | - | Formation offsets by slot. |
| `slots.<n>` | `array<number>` | - | - | [x, y, z] (m). |
| `slots.<n>[]` | `number` | - | - | Offset (m). |
| `spawn_back` | `number` | `3800.0` | at least 0 | How far back it appears (m). |
| `speed` | `number` | `140.0` | at least 0 | Its speed (km/h). |
| `station_r` | `number` | `220.0` | at least 0 | Its station radius (m). |
| `profiles.<profile>.agl` | `number` | `28.0` | at least 0 | Cruise height (m). |
| `profiles.<profile>.callsigns` | `array<string>` | `["OBORO", "SHIDEN"]` | - | Callsigns it may fly under. |
| `profiles.<profile>.callsigns[]` | `string` | - | - | A callsign. |
| `profiles.<profile>.classes` | `object` | - | - | Pilot classes per grade. |
| `profiles.<profile>.classes.<grade>` | `array<string>` | - | - | Classes, one per machine. |
| `profiles.<profile>.classes.<grade>[]` | `string` | - | one of `ACE`, `VETERAN`, `PILOT`, `ROOKIE` | A pilot class. |
| `profiles.<profile>.delay` | `object` | - | - | A delay per grade. |
| `profiles.<profile>.delay.<grade>` | `array<number>` | `[0, 0, 0]` | - | [chance, lo s, hi s]. |
| `profiles.<profile>.delay.<grade>[]` | `number` | - | at least 0 | Chance or seconds. |
| `profiles.<profile>.eta` | `object` | - | - | Seconds until it arrives, per grade. |
| `profiles.<profile>.eta.<grade>` | `array<number>` | `[200, 230]` | - | [lo, hi] seconds. |
| `profiles.<profile>.eta.<grade>[]` | `number` | - | at least 0 | Seconds. |
| `profiles.<profile>.flanks` | `object` | - | - | Flank offsets by slot. |
| `profiles.<profile>.flanks.<n>` | `array<number>` | - | - | [x, y, z] (m). |
| `profiles.<profile>.flanks.<n>[]` | `number` | - | - | Offset (m). |
| `profiles.<profile>.hold_none` | `number` | `240.0` | at least 0 | With no relief: seconds the flight holds before it's told. |
| `profiles.<profile>.livery` | `object` | - | - | The flight's paint (as a hangar livery). |
| `profiles.<profile>.livery.accent` | `string` | - | - | Accent colour (#rrggbb). |
| `profiles.<profile>.livery.decals` | `object` | - | - | Decals by place. |
| `profiles.<profile>.livery.decals.l_shoulder` | `string` | - | - | Left shoulder decal id. |
| `profiles.<profile>.livery.decals.r_shoulder` | `string` | - | - | Right shoulder decal id. |
| `profiles.<profile>.livery.main` | `string` | - | - | Main colour (#rrggbb). |
| `profiles.<profile>.livery.pattern` | `string` | - | - | Paint pattern id. |
| `profiles.<profile>.livery.trim` | `string` | - | - | Trim colour (#rrggbb). |
| `profiles.<profile>.none` | `object` | - | - | Chance no relief comes, per grade. |
| `profiles.<profile>.none.<grade>` | `number` | `0.0` | 0 to 1; one of `D`, `C`, `B`, `A`, `S` | The chance. |
| `profiles.<profile>.on_line` | `string` | `"st_sj_cp_relief_on"` | - | Radio line as it arrives ("": the flight stays). |
| `profiles.<profile>.post_side` | `number` | `320.0` | - | Its post's offset to the side (m). |
| `profiles.<profile>.send_at_alive` | `int` | `-1` | - | It's sent when this many of the flight are left (-1: on time). |
| `profiles.<profile>.short` | `object` | - | - | Chance it comes one machine short, per grade. |
| `profiles.<profile>.short.<grade>` | `number` | `0.0` | 0 to 1 | The chance. |
| `profiles.<profile>.slot0` | `int` | - | - | Not read by the game (a note / leftover). |
| `profiles.<profile>.slots` | `object` | - | - | Formation offsets by slot. |
| `profiles.<profile>.slots.<n>` | `array<number>` | - | - | [x, y, z] (m). |
| `profiles.<profile>.slots.<n>[]` | `number` | - | - | Offset (m). |
| `profiles.<profile>.spawn_back` | `number` | `3800.0` | at least 0 | How far back it appears (m). |
| `profiles.<profile>.speed` | `number` | `140.0` | at least 0 | Its speed (km/h). |
| `profiles.<profile>.station_r` | `number` | `220.0` | at least 0 | Its station radius (m). |

<a id="sorties-type"></a>

### Sortie types: `data/sorties/<type>/sortie.json`

- **Path:** `data/sorties/<type>/sortie.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/sortie_gen.gd:definition`, `scripts/sortie_gen.gd:roll`, `scripts/sortie_gen.gd:compile`, `scripts/sortie_gen.gd:grade_table`, `scripts/sortie_grade.gd:roll_for`, `scripts/sortie_grade.gd:final`, `scripts/custom_missions/variant.gd:capabilities`, `scripts/mission_board.gd:board_grade`, `scripts/flight_two.gd:plan`
- **Docs:** `tools/mission_kit/OPERATIONS.md#missions-and-what-each-can-change`

A modular sortie: its stages (each rolls one piece), its difficulty grades, its fixed mission and story keys and the rules that shape the rolled mission (director waves, march, sea, wave line, evacuation, strains...). A mission file with "sortie": "`<type>`" flies it; every machine rolls and compiles the same mission from the seed.

Notes:

- A type with "base" takes every key it lacks from the base type (story and mission merged key by key) and the base's pieces for stages it has no file for.
- The compiled mission is built at prime time: the type's "mission" keys, then each stage's rolled piece, then the grade's knobs, then the shared rules (convoy ambush, Destroyer-class budget).
- mission.* and story.* keys are the mission file's and the story's own languages (see those entries); only their top keys are listed here.
- briefing_open / briefing_close / pack_briefing steps use the mission briefing step language, nest_formations the mission formation language, allies_extra the allies language: only the keys the game's files use are listed under them.
- Grade-letter keys (`<grade>`) are D, C, B, A, S; the board shows grades.order and hides allowed: false ones.
- Validator: --mission=`<id>` --sortie-validate (SortieGen.check) walks every combination and lists what breaks.

Example:

```json
{
  "grades": {
    "B": {
      "beta": {
        "count": 1.3
      },
      "director": {
        "pace": {
          "hold": {
            "every": 35
          }
        }
      }
    }
  }
}
```

Top-level keys only. The full table (1468 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#sorties-type).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `abort_stages` | `array<string>` | - | - | Stages during which a bingo / no-ammo abort can happen. |
| `allies_extra` | `array<object>` | - | - | Allied groups added on top of the mission's. |
| `base` | `id` | - | - | Another type this one is built on: every key it lacks comes from the base (story and mission merged key by key); its pieces fall back to the base's. |
| `beta_trials` | `object` | - | - | Test-only BETA trials, flown when a roll forces `beta:<id>`. |
| `briefing_close` | `array<object>` | - | - | Briefing steps after the pieces' own. |
| `briefing_open` | `array<object>` | - | - | Briefing steps before the pieces' own. |
| `captain` | `object` | - | - | THE CAPTAIN'S WING: the captain flies with the flight (scripts/sortie_captain.gd); no game type has it. |
| `clearings` | `object` | - | - | Bare ground per zone where the flight stands and holds. |
| `d_budget` | `object` | - | - | The type's Destroyer-class budget rules. |
| `director` | `object` | - | - | THE WAVE DIRECTOR: waves of BETA sent at the line while a beat names a pace (compiled into the story's "director"; a grade's director goes over it key by key). |
| `evac` | `object` | - | - | The evacuation block (see the piece's evac keys). |
| `evac_names` | `object` | - | - | The evacuation's {label} words (a town's names go over them). |
| `facts_doc` | `string` | - | - | Not read by the game (a note / leftover). |
| `front_life` | `object` | - | - | The front alive in the background: batteries, rockets, other flights (scripts/front_life.gd). |
| `generic_alias` | `object` | - | - | Line aliases on a zone with no hand role table (derived). |
| `grade_roll` | `object` | - | - | THE ROLLED GRADE: the grade is rolled from the flight's record, not picked (scripts/sortie_grade.gd). |
| `grades` | `object` | - | - | THE DIFFICULTY grades the board offers (D, C, B, A, S). |
| `hardship` | `object` | - | - | The debrief's FINAL grade: hardships that lift it. |
| `horde_n` | `int` | `6` | at least 1 | THE HORDE: slices across the front (role nest.h0..). |
| `horde_stagger` | `number` | `260.0` | at least 0 | Every other slice this far back (m). |
| `horde_w` | `number` | `760.0` | at least 0 | Width of each slice (m). |
| `hunt` | `object` | - | - | SEARCH AND DESTROY / THE CULL (scripts/sortie_hunt.gd); no game type has it. |
| `id` | `id` | required | - | The type's id: its folder name under data/sorties/ (a mission file's "sortie" names it). |
| `intel` | `object` | - | - | How well the nest is known, by grade (scripts/sortie_grade.gd). |
| `kd_packs` | `object` | - | - | THE PACKS kill doctrine (to the story). |
| `laser_cluster` | `array<number>` | - | - | [lo, hi] Laser-class in the objective group's first Laser-class formation. |
| `laser_cluster_herd` | `number` | `0.0` | at least 0 | Its escort herd grows by this factor per Laser-class. |
| `laser_near` | `object` | - | - | THE NEAR FIELD: Laser-class can't hit what skims low and close (to the story). |
| `march` | `object` | - | - | The wave on the move: where it marches and how fast (to the story). |
| `min_threat` | `object` | - | - | Least threat (sum of the picks' "threat") per tier word, when the grade sets none. |
| `mission` | `object` | - | - | Mission-file keys for the compiled mission: a mission file's own keys win, except formations / allies / defences / params, which these replace. |
| `nest_formations` | `array<object>` | - | - | The nest's own formations (in place of the base mission's formations). |
| `nest_groups` | `object` | - | - | Per nest size (the rolled groups of four Laser-class): names, aliases and facts. |
| `objective` | `object` | - | - | The sortie's objective. |
| `pack_briefing` | `object` | - | - | A type's own briefing for a piece: {"`<stage>_<variant>`": steps} in place of the piece's "briefing". |
| `params_over` | `object` | - | - | A piece's params row worded for this type: {KEY: text}. |
| `rel_places` | `object` | - | - | Places relative to the zone's line: name -> [ahead m, right m] (`role:rel.<name>`). |
| `retired` | `object` | - | - | Retired variants: {"`<stage>``:<old>`": new variant} (a roll naming the old flies the new). |
| `sat_fix` | `object` | - | - | THE SATELLITE FIX (to the story). |
| `sea` | `object` | - | - | THE SEA: bands of BETA out of the sea (to the director). |
| `stages` | `array<object>` | required | - | The sortie's stages in order; each rolls one variant (piece). |
| `story` | `object` | - | - | The story block's fixed keys (beats, points and groups come from the pieces). |
| `subrolls` | `object` | - | - | Extra rolls: "nest_site" (which nest site), "side" (which end of the line). |
| `tier_knobs` | `object` | - | - | Old tier knobs per tier word (types without grades). |
| `tier_name` | `string` | `" - %s TIER"` | - | Added to the mission name with the grade (%s = the grade letter). |
| `tiers` | `object` | `{"hard": 1}` | - | A type without grades: tier word -> weight. |
| `wave_line` | `object` | - | - | The BETA wave as a broad front: dormant flanks either side of the crossing waves. |
| `weather_facts` | `object` | - | - | A briefed fact per rolled sky. |
| `weathers` | `object` | - | - | The sky, rolled per sortie: preset -> weight. |

<a id="sorties-variant"></a>

### Operation hooks for a sortie type: `data/sorties/<type>/variant.json`

- **Path:** `data/sorties/<type>/variant.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/custom_missions/variant.gd:_hold`, `scripts/custom_missions/variant.gd:_no_breach`, `scripts/custom_missions/variant.gd:apply`, `scripts/custom_missions/variant.gd:capabilities`, `scripts/custom_missions/variant.gd:hooks`, `scripts/custom_missions/variant.gd:landing`
- **Docs:** `tools/mission_kit/OPERATIONS.md#changes`

How a game operation (the MISSION BUILDER's changes to one of the game's missions) takes the scripted breach out and runs a timed or open-ended hold on this type, and where its ORBITAL DROP lands. A type without one uses its base type's, else the built-in defaults.

Notes:

- THE SEAWALL's is the only one in the game with a breach and a hold (the others hold only their landing zones); hold.end is a story beat (see missions-story).
- The hold's beats get one countdown carried from beat to beat; win_beat / lose_beat are where a custom mission's own win and loss go.
- Looked up for the type, then up its `data/sorties/<type>/sortie.json` base chain (5 levels); the first variant.json found is used whole.
- capabilities() also reads the type's definition and stage packs: breach is offered if a pack has a breach_force cue or this file has breach; endless and wave_* if it has a director; lasers / heavy_lasers / forts if they appear; a type whose job is killing Laser-class (lasers_dead / heavy_dead) can't drop them or take a clock.

Example:

```json
{
  "hold": {
    "min_s": 600,
    "max_s": 3600,
    "default_s": 900
  }
}
```

Top-level keys only. The full table (543 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#sorties-variant).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `breach` | `object` | - | - | How MISSION BUILDER's "no breach" change takes the wall's breach out. |
| `hold` | `object` or `bool` | - | - | The timed hold the builder can set (false: none). |
| `lose_beat` | `string` | `"rtb_abort"` | - | The beat a lost custom mission goes to. |
| `orbital` | `object` | - | - | The ORBITAL DROP start ("insertion": "orbital"): where the flight lands. Without it the type offers the drop only with a "start" unit placed. |
| `win_beat` | `string` | `"@stage:rtb"` | - | The beat a won custom mission goes to. |

<a id="sorties-strains"></a>

### New BETA strains in sorties: `data/sorties/strains.json`

- **Path:** `data/sorties/strains.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/sortie_gen.gd:strain_roll`, `scripts/sortie_gen.gd:fort_count`, `scripts/sortie_gen.gd:_strain_compile`, `scripts/sortie_gen.gd:_strain_place`

The odds and places of the Heavy Laser-class and the Fort-class in each sortie type's roll, by grade, with the briefed fact and briefing step for each.

Notes:

- The strain roll is drawn after every other pick, so adding odds never changes the rest of a seed's roll.
- A type or grade not listed never rolls a strain.

Example:

```json
{
  "types": {
    "seawall": {
      "grades": {
        "A": {
          "heavy": 0.3
        }
      }
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `briefing` | `object` | - | - | A briefing step per strain kind (a red area round where it's reported). |
| `briefing.<kind>` | `object` | - | one of `heavy`, `fort` | The step. |
| `briefing.<kind>.label` | `string` | `""` | - | The area's label. |
| `briefing.<kind>.line` | `string` | `""` | - | The briefing line id. |
| `briefing.<kind>.r` | `number` | `1500.0` | at least 0 | The area's radius (m). |
| `briefing.<kind>.title` | `string` | `""` | - | The step's caption. |
| `facts` | `object` | - | - | The briefed fact per strain kind. |
| `facts.<kind>` | `object` | - | one of `heavy`, `fort` | The fact. |
| `facts.<kind>.en` | `string` | - | - | In English. |
| `facts.<kind>.ja` | `string` | - | - | In Japanese. |
| `types` | `object` | - | - | The new strains per sortie type. |
| `types.<type>` | `object` | - | - | One type's strains. |
| `types.<type>._<comment>` | `any` | - | - | A comment: not read. |
| `types.<type>.fort` | `object` | - | - | Where the Fort-class stands. |
| `types.<type>.fort.ahead` | `number` | `0.0` | - | Pushed this far toward the enemy (m). |
| `types.<type>.fort.at` | `string` or `array` | `"role:front.c"` | - | Its place, or a list (several: the k-th at the k-th). |
| `types.<type>.fort.at[]` | `string` or `array<number>` or `number` | - | - | A place: [x, z] in metres, or "`role:<path>`" (the zone's role table), a story point name, or a placeholder (@prev_exit ...). |
| `types.<type>.fort.at[][]` | `number` | - | - | A coordinate (m). |
| `types.<type>.fort.count` | `object` | - | - | How many Fort-class per grade (none: 1). |
| `types.<type>.fort.count.<grade>` | `array<number>` | - | - | [min, max]. |
| `types.<type>.fort.count.<grade>[]` | `int` | - | at least 0 | A count. |
| `types.<type>.fort.goal` | `string` or `array<number>` | - | - | It marches here once the story says go: A place: [x, z] in metres, or "`role:<path>`" (the zone's role table), a story point name, or a placeholder (@prev_exit ...). |
| `types.<type>.fort.guard` | `number` | - | - | With both rolled: stands guard this far beside the Heavy Laser-class (m). |
| `types.<type>.fort.hunt_r` | `number` | `450.0` | at least 0 | Hunt radius at the goal (m). |
| `types.<type>.fort.jitter` | `number` | `0.0` | at least 0 | Seeded wander (m). |
| `types.<type>.fort.march_both` | `bool` | `false` | - | It marches even with a Heavy Laser-class rolled too. |
| `types.<type>.fort.side` | `number` | `0.0` | - | Pushed this far to the rolled side (m). |
| `types.<type>.fort.spacing` | `number` | `400.0` | at least 0 | Several are kept this far apart (m). |
| `types.<type>.fort.surf` | `number` | - | at least 0 | Waits under the sea this far out (m). |
| `types.<type>.fort.wake_r` | `number` | `2500.0` | at least 0 | It wakes this near (m). |
| `types.<type>.grades` | `object` | - | - | Odds per grade (a grade missing: never). |
| `types.<type>.grades.<grade>` | `object` | - | one of `D`, `C`, `B`, `A`, `S` | The odds at that grade. |
| `types.<type>.grades.<grade>.both` | `number` | `0.0` | 0 to 1 | Chance of both. |
| `types.<type>.grades.<grade>.fort` | `number` | `0.0` | 0 to 1 | Chance of a Fort-class. |
| `types.<type>.grades.<grade>.heavy` | `number` | `0.0` | 0 to 1 | Chance of a Heavy Laser-class. |
| `types.<type>.heavy` | `object` | - | - | Where the Heavy Laser-class stands. |
| `types.<type>.heavy._<comment>` | `any` | - | - | A comment: not read. |
| `types.<type>.heavy.ahead` | `number` | `0.0` | - | Pushed this far toward the enemy (m). |
| `types.<type>.heavy.at` | `string` or `array` | `"role:front.c"` | - | Its place, or a list (several: the k-th at the k-th). |
| `types.<type>.heavy.at[]` | `string` or `array<number>` or `number` | - | - | A place: [x, z] in metres, or "`role:<path>`" (the zone's role table), a story point name, or a placeholder (@prev_exit ...). |
| `types.<type>.heavy.at[][]` | `number` | - | - | A coordinate (m). |
| `types.<type>.heavy.brief` | `string` | - | - | The type's own briefing line for it. |
| `types.<type>.heavy.brief_sea` | `string` | - | - | That line when the evacuation goes by sea. |
| `types.<type>.heavy.first` | `number` | `60.0` | at least 0 | Its first charge not before (s). |
| `types.<type>.heavy.jitter` | `number` | `0.0` | at least 0 | Seeded wander (m). |
| `types.<type>.heavy.side` | `number` | `0.0` | - | Pushed this far to the rolled side (m). |
| `types.<type>.heavy.spacing` | `number` | `400.0` | at least 0 | Several are kept this far apart (m). |

<a id="sorties-zone-roles"></a>

### Sortie role tables (per map): `data/sorties/zones/<zone>.json`

- **Path:** `data/sorties/zones/<zone>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/sortie_gen.gd:roles`, `scripts/sortie_gen.gd:_role`, `scripts/sortie_gen.gd:_nest_role`, `scripts/sortie_gen.gd:compile`, `scripts/sortie_gen.gd:needs_ok`, `scripts/sortie_gen.gd:_hunt_layout`, `scripts/other_wing.gd:compile_into`, `scripts/other_wing.gd:_dump_map`, `scripts/front_band.gd:ensure`, `scripts/landmarks.gd:_gather`, `scripts/mission_style.gd:_front`, `scripts/tac_map.gd:_read_zone`, `scripts/weather.gd:_zone_roles`

The places a sortie uses on one map, named by role: starts, the front line, push routes, nest sites, the way out, towns to evacuate, guns. Pieces point at them with "`role:<path>`"; a map without a table gets one derived from its role points.

Notes:

- Any place in the table can be named by a `role:<path>` placeholder (dots into objects, numbers into lists), so places no game piece uses are still readable.
- A zone's own `data/zones/<zone>.json` "roles" {"front.c": [x, z]} win over this table.
- extends_derived: true keeps the derived table (from the zone's start_*, front_*, `push_<route>_<n>`, laser_*, safe_*, extract_*, resupply_*, overwatch_* role points) and lays this one over it.
- snd / cull / strike are read only by a type with "hunt" (SEARCH AND DESTROY / THE CULL); no game type has one today.

Example:

```json
{
  "front": {
    "hold": [
      1200,
      -8400
    ]
  },
  "names": {
    "front_name": "THE RIVER LINE"
  }
}
```

Top-level keys only. The full table (322 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#sorties-zone-roles).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `alias` | `object` | - | - | Radio line aliases on this zone: line id -> line id. |
| `battery` | `object` | - | - | The guns: name -> place (`role:battery.<name>`). |
| `chaff_allowed` | `bool` | `false` | - | AL (chaff) rounds allowed here (the zone file's own key wins). |
| `city` | `object` | - | - | A city's places (role:city.*: INCURSION). |
| `cull` | `object` | - | - | THE CULL's places (only a type with "hunt": {"mode": "cull"}; none today). |
| `derived` | `bool` | - | - | Set on a derived table: generic_alias lines apply. |
| `evac` | `object` | - | - | The towns to evacuate: kind -> town (a piece's "town" picks one; role:town.*). |
| `evac_by` | `string` | `"road"` | one of `road`, `sea` | How this zone's evacuations go ("needs": "evac_road"). |
| `exit` | `object` | - | - | The way out. |
| `extends_derived` | `bool` | `false` | - | true: the table only adds to the one derived from the zone's role points; false: it is the whole table. |
| `front` | `object` | - | - | The front: its line and the places round it. |
| `horde` | `array<object>` | - | - | THE HORDE's slices on this zone: their spread and the valley each fills. |
| `horde_clusters` | `array` | - | - | THE HORDE's Laser-class clusters (role:nest.c0..c7). |
| `names` | `object` | - | - | {label} names for this zone (front_name, post_name, route_valley ...). |
| `nest` | `object` | - | - | Not read by the game (a note / leftover). |
| `nest_sites` | `array<object>` | - | - | Where the nest can be (the nest_site sub-roll picks one; role:nest.*). |
| `push` | `object` | - | - | The push routes: route -> points (`role:push.<route>.<n>`). |
| `push_waves` | `object` | - | - | Where the push's crossing waves stand, per route (`role:push_waves.<route>.<n>`). |
| `rtb` | `object` | - | - | The way home from the front per start (home itself not in it). |
| `search_sector` | `object` | - | - | The area the nest is searched in. |
| `snd` | `object` | - | - | SEARCH AND DESTROY's places (only a type with "hunt" reads it; none does today). |
| `start` | `object` | - | - | Where the flight starts: start pick (pad, farp, post ...) -> place. |
| `strike` | `object` | - | - | THE STRIKE's places (knobs "strike"; no game type today). |
| `zone` | `id` | - | - | The zone id (`data/zones/<zone>.json`). |
| `open` | `object` | - | - | Where the flight starts on the empty map of this zone (`data/missions/open_<zone>.json`). |

<a id="terrain-bin"></a>

### Corridor heights: `data/terrain.bin`

- **Path:** `data/terrain.bin`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/terrain.gd:set_zone`, `scripts/briefing.gd`

The heights of the default corridor map (a mission with no zone): 1025 x 1025 32-bit floats, uncompressed, row by row from the north-west corner.

Notes:

- Made by tools/gen_terrain.gd; missing: an error in the log and flat ground.

Not JSON: no keys (binary).

<a id="terrain-version"></a>

### Terrain version: `data/terrain_version.json`

- **Path:** `data/terrain_version.json`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/terrain.gd:version_wanted`
- **Docs:** `docs/MODDING.md#patch-files`, `tools/modkit/README.txt 5`, `docs/terrain_versions.md`

Which terrain version every zone loads (1 to 3): a zone's newest `_v<n>` overlay up to it is used. --terrain=v1|v2|v3 wins; a multiplayer guest flies the host's.

Notes:

- Read raw (JSON.parse_string), not through Mods.read_json: patch files don't apply; replace the whole file.

Example:

```json
{
  "version": 2
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `version` | `int` | `3` | 1 to 3 | The terrain version (out of range goes to the nearest). |

<a id="zones-zone"></a>

### Maps (zones): `data/zones/<id>.json`

- **Path:** `data/zones/<id>.json`
- **Also:** `data/zones/<id>_v<n>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/terrain.gd:set_zone`, `scripts/briefing.gd:_read_zone`, `scripts/sortie_gen.gd:_json`, `scripts/resupply.gd:_zone`, `scripts/flight_two.gd:launch`, `scripts/custom_missions/operations.gd`, `scripts/custom_missions/variant.gd`, `scripts/zone_props.gd:build_a`, `scripts/landmarks.gd:_on`, `scripts/tac_map.gd:_read_zone`, `scripts/hive_site.gd:attach`, `scripts/hive_tunnels.gd:attach`, `scripts/seawall_site.gd:attach`
- **Docs:** `docs/zone_builder.md`, `docs/terrain_versions.md`

One map (a 32 km square zone): its baked height and ground maps, sea, sky and colours, named places (waypoints), and the features the game builds on it: towns, cities, roads, the sea wall, the Hive. A mission picks it with "zone": "`<id>`". A `_v<n>` file is an overlay for terrain version n: its keys replace the zone's (waypoints merge by name).

Notes:

- Overlay: the newest `data/zones/<id>_v<n>.json` with n from the terrain version down to 2 is laid over the zone; its keys replace the zone's whole, except "waypoints" (merged by name) and "_doc", "relief", "version" (skipped). A mod may add a _v file.
- Waypoints come from three places, the later winning on the same name: `<id>_points.json`, the zone's own "waypoints", the overlay's. Each village adds `town_<id>` unless that name exists.
- A new zone needs: this file with "heights" and "map" (both baked 1025 x 1025 Godot zstd files: tools/gen_zone.gd -- --zone=`<id>` makes them from a zone-builder file), a start waypoint, and front / laser role points (or "no_front": true) for sorties. A mission then uses "zone": "`<id>`". The sortie map list itself is fixed (kitayama, coast, asagiri and the template zones).
- A missing zone falls back to the empty corridor with an error in the log; heights or map missing or the wrong size: the error "zone isn't baked" and flat ground.
- Keys read only by the map tools (tools/zone_builder.gd, tools/gen_zone.gd, tools/gen_hive.gd, tools/gen_dustbowl.gd, tools/relief_v2.py) are listed as not read: the game uses the baked .bin files, so a mod changing them changes nothing until the zone is baked again.
- Multiplayer: every machine reads the same file (the join key covers it); the map is built locally from it.

Example:

```json
{
  "waypoints": {
    "start_west": {
      "x": -6000,
      "z": 2400,
      "role": "start",
      "yaw": 90,
      "ground": true
    }
  }
}
```

Top-level keys only. The full table (595 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#zones-zone).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `id` | `string` | - | - | The zone's id, shown only in the log; the game knows a zone by its file name. |
| `name` | `string` | - | - | The map's name on the tactical map, the briefing map, the sortie map list and the flight plan (default: the file name in capitals). |
| `name_ja` | `string` | - | - | Not read by the game (a note / leftover). |
| `about` | `string` | - | - | Not read by the game (a note / leftover). |
| `seed` | `int` | `1` | - | The zone's random seed for its scatter: ground detail, farm items, trees, landmarks, rocks (the same on every machine). |
| `version` | `int` | - | - | In a `_v<n>` overlay: the terrain version it is (default: the version asked for); the base zone file doesn't need it. |
| `heights` | `res_path` | required | - | The height map: a Godot zstd-compressed file (FileAccess COMPRESSION_ZSTD, starts 'GCPF') of 1025 x 1025 32-bit floats, row by row from the north-west corner, 31.25 m apart (the map is 32 km square). Without it the zone isn't baked and loads flat. |
| `map` | `res_path` | required | - | The ground map: a Godot zstd-compressed file of 1025 x 1025 RGBA8 pixels: R flat ground (towns, fields, sites: 1 = levelled), G farmland, B water, A forest. |
| `patch` | `object` | - | - | An overlay's patch: a window of heights (and ground map) written over the zone's own bins after they load. |
| `micro` | `object` | - | - | Micro-relief (the small terraces on terrain version 2 and up). |
| `relief` | `object` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `road` | `array<number>` | `[900, 5200, 400, 2100, 1.3, 0]` | - | The old main road's curve, x = A1 sin(z/P1) + A2 sin(z/P2 + PH) + X0: [A1 m, P1 m, A2 m, P2 m, PH rad, X0 m]; X0 of 100000 or more means no main road. |
| `road_z` | `array<number>` | `[-1000000000.0, 1000000000.0]` | - | [z0, z1] m: where the main road runs from and to (north to south); also bounds the micro-relief and the clutter's road mask. |
| `road_style` | `string` | - | one of `city` | "city": the main road is drawn as a city street (kerbs, paint) instead of a country road. |
| `sea` | `object` | - | - | The sea: present = the zone has a sea at sea.level (else no sea at all). |
| `beach_paint` | `res_path` | - | - | The beach paint: a Godot zstd-compressed file of 1025 x 1025 RGBA8 (R sand, G rock, B wet sand) drawn on the ground; a file of the wrong size paints nothing. |
| `beach_obstacles` | `bool` | `false` | - | true: the beach gets anti-landing obstacles along the zone's "wall" feature's sea side. |
| `mountain` | `object` | - | - | The mountain paint: from alt0 up to alt1 the grass dries to upland grass, scree and bare rock. Absent: off. |
| `ranges` | `object` | - | - | The painted backdrop's colours on this zone (SKY STYLE PAINTERLY): each key is a colour of the backdrop shader. |
| `horizon` | `object` | - | - | The CLASSIC sky style's ridgeline colours on this zone. |
| `horizon_sea` | `array<array>` | `[]` | - | Bearings with open sea on the horizon (no ridges drawn there): [[from, to], ...] in degrees, 0 north, 90 east, -180 to 180. |
| `backdrop_spire` | `object` | - | - | A Hive spire's silhouette on the painted backdrop (scenery only, not in the map). |
| `sky` | `string` | - | one of `clear`, `overcast`, `storm`, `dusk`, `dust`, `dustbowl` | The zone's own fair-weather sky, used when the mission's weather says "clear". |
| `ambient_ash` | `number` | `0.0` | 0 to 1 | Ash drifting in the air on this zone, 0 to 1 (less in rain); the mission's own "ash" wins. |
| `crisp` | `bool` | `false` | - | true: buildings' faces are lit flat (a wide city reads better). |
| `fell` | `bool` | `false` | - | true: big buildings can come apart when Destroyer-class charges hit them. |
| `far_roads` | `bool` | `false` | - | true: country roads are drawn so they read from far off (city street shader lines). |
| `arterial_streets` | `bool` | `false` | - | true: paved "road" features are built as city streets (kerbs, pavements) and linked to the towns' ring roads. |
| `traffic_spacing_m` | `number` | `90.0` | at least 90 | City traffic: metres of lane per car (never under 90). |
| `traffic_draw_margin` | `number` | `0.0` | - | City traffic: cars are only drawn within the city's radius plus this many m (0: no limit). |
| `city_ground` | `string` | - | one of `grass` | "grass": the ground between a city's buildings is grass, not packed earth. |
| `chaff_allowed` | `bool` | `false` | - | Whether sorties on this map may carry AL (anti-laser chaff) rounds; wins over the sortie role table's own (neither: no). |
| `no_front` | `bool` | `false` | - | true: the zone has no front line, so sorties don't derive one from its waypoints. |
| `front_band` | `bool` or `object` | - | - | The war-torn band at the front: false = none on this zone; an object tunes it. |
| `landmarks_off` | `array<string>` | `[]` | - | Landmark kinds this zone doesn't get (see data/landmarks.json features). |
| `roles` | `object` | `{}` | - | Sortie role points this zone exports itself, by role path ("front.c": [x, z], ...); each wins over the one derived from the waypoints. |
| `fleet` | `object` | - | - | A fleet standing off the coast for any mission on this zone (the story's or the mission's "fleet" block wins); same keys as the mission's "fleet". |
| `defences` | `object` | - | - | The zone's standing defence line, built when the mission has no "defences" of its own (and doesn't set "zone_defences": false). Same keys as a mission's "defences" block. |
| `base` | `object` | - | - | The zone's airbase: the runway, the apron, the tower; the tactical map marks it. |
| `villages` | `array<object>` | `[]` | - | Simple villages: houses round a point. Each also becomes a waypoint `town_<id>` (role town). |
| `waypoints` | `object` | `{}` | - | The zone's named places, by name: sortie roles (start, front, push...), mission targets, story places. Merged over the `<id>_points.json` ones (the zone's own win on the same name). |
| `features` | `array<object>` | `[]` | - | The zone builder's features: towns, cities, sites, roads, rivers, the sea wall... The game builds the ones it knows; shaping-only ones are already in the baked heights. |
| `tunnels` | `object` | - | - | A tunnel map: the Hive's tunnels are built from a layout file instead of the open ground. |
| `hive` | `object` | - | - | THE HIVE: bare rock ground, the monument (spire), gates, burrows, wrecks, rocks and the army's positions. Needs c and crater.rim_r. |
| `dustbowl` | `object` | - | - | Present: the dust-bowl ground and sky (no forests, dust shader, thinner fog). Its keys are only for the map tools. |
| `cover` | `object` | - | - | Vegetation and clutter density on this zone. |
| `terrain` | `object` | - | - | The bake's ground settings. |
| `valley` | `object` | - | - | The main valley (Kitayama): its floor heights. |
| `river` | `object` | - | - | The main river along the old road (Kitayama): x = road + offset + swing sin(z/period + 1). |
| `rivers` | `array<object>` | `[]` | - | Rivers as lines (terrain version 2 maps): the landmarks bridge them and keep off them. |
| `valleys` | `array<object>` | `[]` | - | Valleys as lines (terrain version 2): where the landmarks' dam may go. |
| `tributaries` | `array<object>` | `[]` | - | Side valleys with streams (Kitayama). |
| `expressways` | `array<object>` | `[]` | - | Elevated expressways on piers over a city, each into a hillside at both ends. |
| `roads` | `array<object>` | `[]` | - | Extra roads as lines (terrain version 2): {pts, hw}; landmarks keep off them, the tactical map draws them. |
| `farms` | `int` | `0` | - | How many farmsteads to scatter. |
| `basin` | `any` | - | - | Not read by the game (a note / leftover). |
| `barren` | `any` | - | - | Not read by the game (a note / leftover). |
| `search_and_destroy` | `any` | - | - | Not read by the game (a note / leftover). |
| `army_dressing` | `any` | - | - | Not read by the game (a note / leftover). |

<a id="zones-binary"></a>

### Map binaries (baked): `data/zones/<id>_h.bin`

- **Path:** `data/zones/<id>_h.bin`
- **Also:** `data/zones/<id>_map.bin`, `data/zones/<id>_v<n>_h.bin`, `data/zones/<id>_v<n>_map.bin`, `data/zones/<id>_paint.bin`, `data/zones/<id>_beach.bin`, `data/zones/<id>_blocks.bin`, `data/zones/<id>_v<n>_patch_h.bin`, `data/zones/<id>_v<n>_patch_map.bin`, `data/zones/<id>_sdf.bin`, `data/zones/<id>_floors.bin`, `data/zones/<id>_mesh.bin`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/terrain.gd:_load_bytes`, `scripts/terrain.gd:_load_floats`, `scripts/terrain.gd:_apply_patch`, `scripts/terrain.gd:_build_hive_paint`, `scripts/terrain.gd:_build_beach_paint`, `scripts/briefing.gd:_zstd`, `scripts/ashfall.gd:build`, `scripts/voxel_tunnels.gd:_unpack`
- **Docs:** `docs/zone_builder.md`, `docs/terrain_versions.md`

The baked maps the zone JSON points at. _h.bin: heights, 1025 x 1025 32-bit floats; _map.bin: 1025 x 1025 RGBA8 (R flat, G farmland, B water, A forest); _paint.bin (a Hive zone): 1025 x 1025 RGBA8 hive paint; _beach.bin (beach_paint): 1025 x 1025 RGBA8 (R sand, G rock, B wet); _patch_h / _patch_map.bin: an overlay's window (patch.rect). All of these are Godot compressed files (FileAccess COMPRESSION_ZSTD, magic GCPF).

Notes:

- ashfall_blocks.bin (THE ASHFALL city's blocks, Godot zstd): 9 floats per block: [0] x m, [1] z m, [2] kind, [3..5] size w, h, d m, [6] yaw rad, [7] angle, [8] seed; written by the ashfall plan tool.
- hive_voxel_sdf.bin (magic HVS2), hive_voxel_floors.bin (HVF2), hive_voxel_mesh.bin (HVM2): 4-byte magic, a 32-bit size, then deflate-compressed data from tools/gen_hive_voxel.py; named by the voxel layout's voxel block.
- Height and map files must be exactly 1025 x 1025: a wrong size logs "zone isn't baked" and the ground loads flat; a wrong-size paint or beach file just paints nothing.
- Not JSON: patches don't apply. A mod replaces the whole file at the same path (or points the zone's heights / map / beach_paint at its own). Bake them with tools/gen_zone.gd -- --zone=`<id>` (headless Godot).

Not JSON: no keys (binary).

<a id="zones-layout"></a>

### Hive tunnel layouts: `data/zones/<id>_layout.json`

- **Path:** `data/zones/<id>_layout.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/hive_tunnels.gd:_build`, `scripts/voxel_tunnels.gd:_build`, `scripts/tunnel_nav.gd:from_layout`, `scripts/tunnel_navmesh.gd`, `scripts/tunnel_swarm.gd`, `scripts/hive_defences.gd:setup`

A tunnel map's layout: the kit pieces placed, the open volumes, lights, gates and seals, the BETA route graph, the walkable floors, the sections drawn by sight, the Hive's defences and the Superior. A zone's tunnels.layout names it (hive_tunnels, hive_trunk, hive_voxel).

Notes:

- Generated by tools/gen_hive_tunnels.gd / tools/gen_hive_trunk.py / tools/gen_hive_voxel.py; the piece transforms, graph and floors must agree with each other, so hand edits beyond look, lights and gate hit points are risky.
- The voxel layout's binary files (voxel.sdf / floors / mesh) are read raw; see the zones-binary entry.

Example:

```json
{
  "look": {
    "fog": 0.0008,
    "ambient": 0.05
  }
}
```

Top-level keys only. The full table (264 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#zones-layout).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `kit` | `res_path` | `"res://assets/hive/hive_tunnel_kit.glb"` | - | The tunnel pieces' model kit (.glb): every piece's mesh by name. |
| `pieces` | `array<object>` | required | - | Every tunnel piece placed: its mesh and frame. |
| `look` | `object` | - | - | The tunnels' light and draw distances. |
| `vols` | `array<object>` | - | - | The open volumes (what counts as inside the tunnel: floors and walls for walking, rounds and the camera). |
| `solids` | `array<object>` | `[]` | - | Solid columns inside the tunnels (rounds and TSFs stop on them): {c [x, z], r, y0, y1}. |
| `solid_rounds` | `bool` | `false` | - | Rounds stop on the solids too. |
| `lights` | `array<object>` | `[]` | - | Lights placed in the tunnels. |
| `caps` | `array<object>` | `[]` | - | Caps (seals) over openings: {p, n, r, machines, gate}; a cap with "gate" is that gate's breakable seal. |
| `gates` | `array<object>` | `[]` | - | Gates (sealers) that open when shot: their closed and open meshes, hit points and the graph edge they shut. |
| `graph` | `object` | - | - | The BETA's route graph through the tunnels (scripts/tunnel_nav.gd). |
| `nav` | `object` | - | - | Walkable floors per section for the TSF navmesh (scripts/tunnel_navmesh.gd). |
| `sections` | `array<object>` | - | - | The tunnel's sections (drawn only when in sight): {name, from, into, pieces}. |
| `pvs` | `array<array>` | `[]` | - | Per section: the sections seen from it (only those are drawn). |
| `sec_next` | `array<array>` | `[]` | - | Per section: its neighbours. |
| `ports` | `object` | - | - | Named openings of the sections ("outer.in", "core.out", ...): {p, th, v}. The lead path aims at core.out (or deep.out) when there's no lead_to. |
| `lead_to` | `vec3` | - | - | Where the lead path guides the player, [x, y, z] m (default: ports core.out). |
| `core_room` | `object` | - | - | The core room: {c [x, y, z], r}. |
| `defences` | `array<object>` | `[]` | - | The Hive's own defences in the tunnels: pustules and turrets (tentacles). |
| `superior` | `object` | - | - | The Superior (the Hive's core) with its tentacles: {p, r, h, sec}. |
| `props` | `array<object>` | `[]` | - | Props placed in the tunnels: {m, o, x, y, z, k, sec, big}. |
| `props_kits` | `array<string>` | `[]` | - | The props' model kits (.glb). |
| `holes` | `array<object>` | `[]` | - | Holes in the walls BETA can come out of: {p, n, floor, side}. |
| `prof` | `array<number>` | `[]` | - | The trunk's cross-section profile (wall distance per angle). |
| `prof_r` | `number` | `1.0` | - | The profile's scale, in m. |
| `voxel` | `object` | - | - | Voxel caves: the baked binary files and the tile grid. |
| `R` | `number` | - | - | Not read by the game (a note / leftover). (written by the layout tool for reference) |
| `gate` | `string` | - | - | Not read by the game (a note / leftover). (written by the layout tool for reference) |
| `seed` | `int` | - | - | Not read by the game (a note / leftover). (written by the layout tool for reference) |
| `mouths` | `array<object>` | - | - | Not read by the game (a note / leftover). (written by the layout tool for reference) |
| `stats` | `object` | - | - | Not read by the game (a note / leftover). (written by the layout tool for reference) |

<a id="zones-points"></a>

### Map places (baked): `data/zones/<id>_points.json`

- **Path:** `data/zones/<id>_points.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/terrain.gd:set_zone`, `scripts/sortie_gen.gd:role_points`
- **Docs:** `docs/zone_builder.md`

The named places the map tools baked from a zone's features. Loaded under the zone's own waypoints: a waypoint of the same name in the zone file wins.

Notes:

- Re-baking the zone (tools/gen_zone.gd) rewrites this file; a patch on it keeps working as long as the names stay.

Example:

```json
{
  "waypoints": {
    "town_aoba": {
      "x": 7400,
      "z": -4872.5,
      "role": "town",
      "r": 110
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `waypoints` | `object` | required | - | Named places baked by the map tools from the zone's features (towns, sites, gates, burrows, artillery...). |
| `waypoints.<name>` | `object` | - | - | One named place (same keys as the zone's waypoints). |
| `_<comment>` | `any` | - | - | A comment: not read. |
| `waypoints.<name>.x` | `number` | required | - | x, in m. |
| `waypoints.<name>.z` | `number` | required | - | z, in m. |
| `waypoints.<name>.y` | `number` | - | - | Height, in m (tunnel maps). |
| `waypoints.<name>.role` | `string` | - | - | What the place is (see the zone's waypoints). |
| `waypoints.<name>.yaw` | `number` | `0.0` | - | Facing, in degrees. |
| `waypoints.<name>.ground` | `bool` | - | - | A start: begin on the ground. |
| `waypoints.<name>.name` | `string` | - | - | Display name. |
| `waypoints.<name>.kind` | `string` | `"post"` | - | A resupply point: post, farp or airfield; an industry point: its yard kind. |
| `waypoints.<name>.r` | `number` | `40.0` | - | Radius, in m. |
| `waypoints.<name>.style` | `string` | - | - | A town point's style (village, city, works). |
| `waypoints.<name>.mouth_y` | `number` | - | - | A Hive gate or burrow: the ground height at its mouth, in m. |
| `waypoints.<name>.out` | `array<number>` | - | - | A burrow: the way its mouth faces [x, y, z]. |
| `waypoints.<name>.out[]` | `number` | - | - | One axis. |
| `waypoints.<name>.note` | `string` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.auto` | `bool` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.dist` | `number` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.edge` | `string` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.gate` | `string` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.guns` | `int` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.level` | `number` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.links` | `int` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.spawn` | `array<number>` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.spawn[]` | `number` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.top` | `number` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |
| `waypoints.<name>.w` | `number` | - | - | Not read by the game (a note / leftover). (written by the map tools for reference) |

<a id="zones-spire-shape"></a>

### Hive spire collision shape: `data/zones/<id>_spire_shape.json`

- **Path:** `data/zones/<id>_spire_shape.json`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/hive_spire_shape.gd:load_at`

The Hive spire's solid shape (what TSFs and rounds hit), as stacked rings of radii. The zone's hive.monument.shape names the file.

Notes:

- Read raw (FileAccess + JSON.parse_string), not through Mods.read_json: patch files don't apply; replace the whole file or point hive.monument.shape at your own.
- Baked by tools/blender/hive_spire_naval.py (and the ashfall spire's tool) from the spire model; change the model and the shape together.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `bands` | `array<array>` | required | - | The spire's cross-sections from the foot up, dy m apart: each [cx, cz, r0, r1, ... r(n-1)]: the band's centre offset in m and its radius in m at n even angles round it. |
| `bands[]` | `array<number>` | - | - | One band: [0] centre x offset m, [1] centre z offset m, [2..] radius m at each of the n angles. |
| `bands[][]` | `number` | - | - | A value of the band (see bands[]). |
| `dy` | `number` | required | - | Height between bands, in m. |
| `n` | `int` | required | - | Radii per band (angles round the spire). |
| `core` | `object` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `core.h` | `array<number>` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `core.h[]` | `number` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `core.n` | `int` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `core.o` | `number` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |
| `core.step` | `number` | - | - | Not read by the game (a note / leftover): only the map tools read it when they bake the zone, so changing it in a mod does nothing. |

## Operations and mission builder

<a id="mission-builder-plan"></a>

### OLD MISSION BUILDER plans and mission packs: `data/custom_missions/<mod_id>/<key>.json`

- **Path:** `data/custom_missions/<mod_id>/<key>.json`
- **Also:** `data/custom_missions/<mod_id>/<key>.ndiv`, `data/ndiv_last_line.json`, `data/ndiv_quick_contact.json`, `data/ndiv_five_lanterns.json`, `data/ndiv_ashfall_last_watch.json`, `data/ndiv_ashfall_iron_crossing.json`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/custom_missions/plan.gd:read`, `scripts/custom_missions/plan.gd:read_text`, `scripts/custom_missions/plan.gd:validate`, `scripts/custom_missions/operations.gd:check_group`, `scripts/custom_missions/operations.gd:check_events`, `scripts/custom_missions/operations.gd:matches`, `scripts/custom_missions/operations.gd:step`, `scripts/custom_missions/waves.gd:validate`, `scripts/custom_missions/director.gd:prepare`, `scripts/custom_missions/director.gd:_arrivals`, `scripts/custom_missions/sortie.gd:_fit`, `scripts/custom_missions/supply.gd:configure`, `scripts/custom_missions/document.gd:reset`, `scripts/custom_missions/menu_page.gd:select`, `scripts/custom_missions/mission_packs.gd:entries`, `scripts/custom_missions/mission_job.gd:run`
- **Docs:** `docs/MODDING.md#mission-packs`, `docs/custom_missions.md#plan-format`, `docs/custom_missions.md#extended-plan-fields`, `tools/mission_kit/FAQ.md`, `tools/mission_kit/plan.schema.json`, `tools/modkit/README.txt 1`

A plan (ndiv.plan.1): a custom battle on a surface map from scratch: groups of tanks, A-10s, F-4 / F-15 flights and BETA herds with order queues, protect objectives and one-shot events. A mod's pack holds one plan per .json / .ndiv file under data/custom_missions/&lt;its id>/; the data/ndiv_*.json files are the builder's bundled examples. Only the OLD MISSION BUILDER (DEVELOPER MENU, project only) and the headless --mission-kit jobs read plans.

Notes:

- In an exported build nothing lists these files: CUSTOM MISSIONS lists the game operations, and the plan page (MY MISSIONS, OPEN MISSION JSON, the bundled examples) is DEVELOPER MENU > OLD MISSION BUILDER, shown only when the game runs from the project (menu_page.builder_shown). Headless NDIV.exe -- --mission-kit jobs still read a plan by path.
- Read as text (FileAccess), not through Mods.read_json: a patch on any plan file does nothing (but still changes the join key). Replace or add whole files.
- Strict: an unknown key anywhere is an error (no _ comments), a repeated key in one object is an error, and the file must be under 1 MiB (an .ndiv package's plan too).
- Pack files: `data/custom_missions/<mod_id>/` (the folder named for the mod's own id), *.json or *.ndiv at the top level of that folder; SAVE TO MOD / install name them `<key>.json` with key a-z 0-9 _ - up to 64. Mod id: up to 40, no leading or trailing _.
- The examples' list is fixed in menu_page.gd EXAMPLES (+ ndiv_ashfall_last_watch.json when the ashfall map is in the build); a new data/ndiv_*.json isn't listed.
- Herd pool: every herd's ramp.max_alive (or count) plus its ramp.lasers together at most 10000.
- Single player only: custom battles don't run in multiplayer.

> **TODO** (`start.insertion`): uncommitted (git diff scripts/custom_missions/plan.gd, plan.schema.json, FAQ.md, data/mission_builder_manual.txt): orbital allowed on any surface map, not only ashfall.

> **TODO** (`also: data/ndiv_ashfall_iron_crossing.json`): untracked new example; uncommitted menu_page.gd swaps ASHFALL / LAST WATCH for IRON CROSSING in EXAMPLES' list.

Example:

```json
{
  "format": "ndiv.plan.1",
  "title": "Hold the ford",
  "map": "kitayama",
  "seed": 7,
  "start": {
    "view": "spectator",
    "takeover": [
      "taka"
    ]
  },
  "groups": {
    "taka": {
      "unit": "f4",
      "count": 4,
      "at": "front.c",
      "heading_deg": 0,
      "formation": "line",
      "spacing_m": 40,
      "orders": []
    },
    "herd": {
      "unit": "beta_mixed",
      "count": 120,
      "at": [
        0,
        -3000
      ],
      "heading_deg": 180,
      "formation": "cluster",
      "width_m": 300,
      "orders": [
        {
          "do": "advance",
          "to": "front.c"
        }
      ]
    }
  },
  "objectives": []
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `format` | `string` | required | one of `ndiv.plan.1`, `ndiv.package.1` | ndiv.plan.1 for a plan; ndiv.package.1 for an .ndiv package that holds a plan in plan. |
| `plan` | `object` | - | - | Package only: the whole plan (the package has exactly format and plan). |
| `title` | `string` | required | - | Mission name, 1-100 characters. |
| `map` | `id` | required | one of `kitayama`, `asagiri`, `coast`, `kunihara`, `sakaigawa`, `seawall`, `sado`, `takane`, `dustbowl`, `dustbowl_flat`, `hive`, `hive_naval`, `ashfall`, `city_lab`, `corridor` | Surface map (one whose `data/zones/<map>.json` is in this build; corridor always). |
| `seed` | `int` | required | 0 to 2147483647 | Random seed of the battle. |
| `briefing` | `string` | `""` | - | Orders on the loading screen, at most 500 characters. |
| `beta_cap` | `int` | `10000` | 1 to 10000 | Most live BETA on the field at once; at least the herds' counts together. |
| `supply` | `object` | - | - | Recurring supply rockets: two each interval until the end. |
| `supply.at` | `array<number>` | required | -15920 to 15920 | [east, south] m of the drop zone (not a mark), 80 m inside the map edge. |
| `supply.interval_s` | `int` | required | 60 to 86400 | s between salvos; the first comes one interval in. |
| `start` | `object` | required | - | How the battle opens. |
| `start.view` | `string` | required | one of `spectator` | Always spectator in the file (FLY MISSION seats the player itself). |
| `start.takeover` | `array<string>` | required | - | Distinct TSF group ids the player may fly; FLY MISSION takes the first one there at 0 s outside reserve; empty: watch only. |
| `start.insertion` | `string` | `"ground"` | one of `ground`, `orbital` | orbital: FLY MISSION drops an opening flight of exactly 8 TSFs from orbit (map ashfall only in this version). |
| `groups` | `object` | required | - | The forces by id (at least one). |
| `groups.<group>` | `object` | - | - | One group; its id is a-z first, then a-z 0-9 _, at most 40. |
| `groups.<group>.unit` | `id` | required | one of `mbt`, `a10`, `f4`, `f15`, `beta_mixed` | Unit type from the catalogue (Type 9X tank, A-10 TSA, F-4, F-15, BETA herd). |
| `groups.<group>.count` | `int` | required | 1 to 10000 | How many; all groups together at most 16 TSFs, 128 tanks and A-10s, 10000 BETA. |
| `groups.<group>.at` | `string` or `array<number>` | required | -16000 to 16000 | Start: a catalogue mark id or [east, south] m. |
| `groups.<group>.heading_deg` | `number` | required | 0 to 359.999 | Facing, deg clockwise from north (under 360). |
| `groups.<group>.formation` | `string` | required | one of `line`, `column`, `wedge`, `diamond`, `echelon`, `cluster`, `front` | Allies: line, column, wedge, diamond, echelon; BETA: cluster, front, column. |
| `groups.<group>.spacing_m` | `number` | - | 0 to 8000 | Allies (required there): m between members; the whole formation within 8 km. |
| `groups.<group>.width_m` | `number` | - | 0 to 8000 | BETA (required there): width of the herd in m. |
| `groups.<group>.orders` | `array<object>` | required | - | Order queue run in turn from its arrival; finished: allies hold, BETA hunt. |
| `groups.<group>.orders[].do` | `string` | required | one of `move`, `wait`, `withdraw`, `hold`, `advance` | Allies: move, wait, withdraw, hold (last only, alone); BETA: advance, wait. |
| `groups.<group>.orders[].seconds` | `int` | - | 1 to 86400 | wait only (required there, the only other key): s to wait. |
| `groups.<group>.orders[].to` | `string` or `array<number>` | - | -16000 to 16000 | move / withdraw / advance (required there): destination mark or [east, south]. |
| `groups.<group>.orders[].via` | `array<any>` | `[]` | - | move / withdraw / advance: waypoints (marks or [east, south]) driven in order before to. |
| `groups.<group>.arrival_s` | `int` | `0` | 0 to 86400 | s after the start it arrives; not with reserve. |
| `groups.<group>.reserve` | `bool` | `false` | - | Waits off the field until a spawn event (one is required). |
| `groups.<group>.lasers` | `int` | `0` | 0 to 10000 | BETA only: Laser-class within the count (at most the count). |
| `groups.<group>.repeat_s` | `int` | - | 5 to 86400 | BETA without Laser-class: every s its dead are replaced at its start and it replays its orders. |
| `groups.<group>.ramp` | `object` | - | - | BETA with repeat_s: waves that grow; wave N aims at min(max_alive, count + floor((N-1)/every)*add) alive. |
| `groups.<group>.ramp.max_alive` | `int` | required | 1 to 10000 | Most alive (at least count, at least lasers + forts). |
| `groups.<group>.ramp.add` | `int` | required | 0 to 10000 | BETA added to the target each step. |
| `groups.<group>.ramp.every` | `int` | required | 1 to 86400 | Waves per step. |
| `groups.<group>.ramp.mix` | `string` | `"mixed"` | one of `mixed`, `light`, `armoured`, `tank` | Class mix of the waves. |
| `groups.<group>.ramp.lasers` | `int` | `0` | 0 to 16 | Laser-class it may bring. |
| `groups.<group>.ramp.laser_from` | `int` | `4` | 2 to 86400 | First wave that may bring Laser-class. |
| `groups.<group>.ramp.forts` | `int` | `0` | 0 to 4 | Fort-class it may bring. |
| `groups.<group>.ramp.fort_from` | `int` | `8` | 2 to 86400 | First wave that may bring Fort-class. |
| `groups.<group>.slots` | `object` | `{}` | - | Allies only: per-member settings by zero-based index ("0", "1" ... under count). |
| `groups.<group>.slots.<index>` | `object` | - | - | One member's settings; tanks and A-10s take offset only. |
| `groups.<group>.slots.<index>.offset` | `array<number>` | - | -8000 to 8000 | [right, back] m from the anchor before turning, in place of the formation's. |
| `groups.<group>.slots.<index>.pilot` | `string` | `""` | - | Call sign shown, up to 24 characters, one line. |
| `groups.<group>.slots.<index>.loadout` | `string` | - | one of `STRIKER`, `VANGUARD`, `GUNNER` | F-4 / F-15: two rifles, rifle and sword, or rifles plus 57 mm pylons; none: the hangar fit (player) or the wing's defaults. |
| `groups.<group>.slots.<index>.pylons` | `string` | - | one of `cannon`, `bare`, `t87`, `t87sword`, `dualsword` | Shoulder pylons, over the loadout's (cannon: the 57 mm pair). |
| `groups.<group>.slots.<index>.policy` | `string` | `"engage"` | one of `engage`, `silent`, `guard` | AI fire: engage, silent (holds fire) or guard (only within 450 m). |
| `groups.<group>.slots.<index>.skill` | `string` | `"regular"` | one of `rookie`, `regular`, `veteran` | AI aim: scatter x2.2, x1, x0.6. |
| `objectives` | `array<object>` | required | - | Protect objectives; all must pass (empty: none). |
| `objectives[].id` | `id` | required | - | Unique objective id. |
| `objectives[].type` | `string` | required | one of `protect` | Only protect. |
| `objectives[].group` | `id` | required | - | An allied group there at the start (no reserve, arrival 0). |
| `objectives[].min_alive` | `int` | required | at least 1 | Survivors needed the whole time (at most its count); below it fails at once. |
| `objectives[].seconds` | `int` | required | 1 to 86400 | How long to hold, s. |
| `events` | `array<object>` | `[]` | at most 128 | One-shot events, checked in list order. |
| `events[].id` | `id` | required | - | Unique event id. |
| `events[].when` | `string` | required | one of `time`, `enter`, `player`, `loss`, `destroyed`, `lasers`, `route`, `seat`, `protected` | Trigger: time, a group or the pilot in an area, losses %, destroyed, its Laser-class dead, route done, a human flying it, its protection passed. |
| `events[].action` | `string` | required | one of `signal`, `stage`, `spawn`, `move`, `withdraw`, `advance`, `hold`, `win`, `lose` | Radio call, new objective, deploy a reserve, redirect allies (move / withdraw) or BETA (advance), halt, win, fail. |
| `events[].after` | `id` | - | - | One earlier event that must fire first; time then counts from it. |
| `events[].source` | `id` | - | - | Trigger group (enter, loss, destroyed, lasers, route, seat, protected). |
| `events[].target` | `id` | - | - | Group the action works on (spawn, move, withdraw, advance, hold). |
| `events[].point` | `string` or `array<number>` | - | -16000 to 16000 | enter / player (required there): the area's centre. |
| `events[].radius` | `number` | `250` | 1 to 32000 | Area radius m. |
| `events[].value` | `int` | - | 0 to 86400 | time: s (0-86400); loss: percent (1-100); required for both. |
| `events[].to` | `string` or `array<number>` | - | -16000 to 16000 | move / withdraw / advance (required): destination; stage: the place it marks. |
| `events[].text` | `string` | `""` | - | stage (required there): the objective text, at most 100 characters. |
| `events[].cue` | `id` | - | one of `standby`, `control`, `begin`, `deploy`, `defend`, `hunt`, `retreat`, `assault`, `escort`, `rescue`, `survive`, `intercept`, `recon`, `free`, `mark`, `waypoint`, `reached`, `rally`, `arrived`, `route`, `alternate`, `cross`, `passage`, `zone_in`, `zone_out`, `off_course`, `return`, `extract`, `exit_open`, `new`, `update`, `priority`, `secondary`, `cancel`, `resume`, `phase`, `wait`, `go`, `complete`, `secondary_ok`, `secondary_lost`, `partial`, `remaining`, `all_clear`, `failed`, `fallback_plan`, `contact`, `wave`, `mass`, `north`, `south`, `east`, `west`, `flank`, `rear`, `breach`, `inside`, `laser`, `laser_left`, `laser_down`, `sky_clear`, `heavy`, `fort`, `destroyers`, `close`, `thinning`, `sector_clear`, `advance`, `push`, `hold`, `withdraw`, `cover`, `last_line`, `reserve`, `reinforce`, `support`, `supply`, `relief`, `join`, `convoy_move`, `convoy_stop`, `convoy_hit`, `convoy_safe`, `beacon`, `found`, `evacuate`, `safe`, `lost_signal`, `timer`, `halfway`, `five_min`, `two_min`, `one_min`, `thirty`, `ten`, `five`, `time_up`, `window`, `delay`, `damage`, `loss`, `half`, `last`, `lost`, `flight_lost`, `abort`, `success`, `success_cost`, `success_hold`, `relieved`, `success_hunt`, `success_evac`, `failure`, `failure_line`, `failure_time`, `end` | CP's stock call on any action (subtitle and recording); signal needs cue or radio. |
| `events[].radio` | `string` | - | - | Your own CP caption, 1-150 characters on one line, no voice; replaces the cue's. |

<a id="mission-pack-audio"></a>

### A mission pack's own audio: `data/custom_missions/<mod_id>/audio/<file>`

- **Path:** `data/custom_missions/<mod_id>/audio/<file>`
- **Status:** mod
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/custom_missions/pack_audio.gd:valid_path`, `scripts/custom_missions/pack_audio.gd:files`, `scripts/custom_missions/pack_audio.gd:stream`, `scripts/custom_missions/pack_audio.gd:say`, `scripts/custom_missions/pack_audio.gd:sound`, `scripts/story_events.gd:setup`, `scripts/custom_missions/placements.gd:check_events`, `scripts/custom_missions/placements.gd:music`
- **Docs:** `docs/MODDING.md#a-packs-own-music-radio-lines-and-sounds`, `tools/modkit/README.txt 1`

Plain .ogg (Ogg Vorbis), .mp3 or .wav files a game operation's events name by full path, `res://data/custom_missions/<mod_id>/audio/<file>`: PLAY MUSIC (["music", ...]), OWN RADIO LINE (["packsay", ...]) and PLAY SOUND (["sound", ...]). Read raw at run time, no import step.

Notes:

- A valid path: starts res://data/custom_missions/, its second folder is audio, ends .ogg / .mp3 / .wav, at most 200 characters, no .. or backslash. Sub-folders under audio/ pass the check, but the MAP page's pickers list only audio/'s own files of the active mods.
- Missing or unreadable file: the caption alone, no music or sound, one PACKAUDIO log line, never an error. The check doesn't look for the file (so check-operation.cmd, which runs with --no-mods, still passes).
- Files under data/ count in the multiplayer join key, so everyone playing together needs the same mod.
- At most 6 sound cues play at once (the 7th stops the oldest); dB -40 to 12; captions up to 200 letters; speaker names up to 12 letters.

Not JSON: no keys (audio).

<a id="operations-game-operation"></a>

### Game operations (CUSTOM MISSIONS): `data/operations/<id>.json`

- **Path:** `data/operations/<id>.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** yes
- **Read by:** `scripts/custom_missions/variant.gd:load_doc`, `scripts/custom_missions/variant.gd:validate`, `scripts/custom_missions/variant.gd:check`, `scripts/custom_missions/variant.gd:roll_for`, `scripts/custom_missions/variant.gd:apply`, `scripts/custom_missions/variant.gd:files`, `scripts/custom_missions/placements.gd:check_shape`, `scripts/custom_missions/placements.gd:check_targets`, `scripts/custom_missions/placements.gd:check_events`, `scripts/custom_missions/placements.gd:apply`, `scripts/story_events.gd:setup`, `scripts/story_events.gd:tick`, `scripts/story_events.gd:_holds`, `scripts/story_events.gd:_do`, `scripts/op_respawn.gd:setup`, `scripts/pvp_match.gd:setup`, `scripts/op_herds.gd:setup`, `scripts/main_core.gd:_formation_flanks`, `scripts/custom_missions/operations_page.gd:_files`, `scripts/custom_missions/mission_job.gd:check_operation`
- **Docs:** `tools/mission_kit/OPERATIONS.md`, `tools/mission_kit/kit_README.md`, `tools/mission_kit/kit_AGENTS.md`, `docs/MODDING.md#a-squads-style`

A game operation: one of the game's own sortie missions (THE SEAWALL, LINE CULL, LASERJAGD - HORDE ...) on one of its maps, with a short list of changes, placed units and events. CUSTOM MISSIONS on the main menu lists the player's own files (`user://operations/<title>.json`, written by DEVELOPER MENU > MISSION BUILDER or by hand) and then every data/operations/*.json: a mod's under FROM YOUR MODS, the game's under EXAMPLES. The MISSION BOARD's CUSTOM MISSIONS tab lists the same ones for a wing. It flies on the mission's own systems, off the record.

Notes:

- Where they're read: CUSTOM MISSIONS lists user://operations/*.json (the player's, %APPDATA%\Godot\app_userdata\NDIV\operations) first, then data/operations/*.json (a loaded mod's under FROM YOUR MODS, the game's under EXAMPLES); SAVE writes an example's copy to user://operations. A mod adds an operation by shipping data/operations/&lt;new id>.json; `data/custom_missions/<mod_id>/` is NOT read for operations.
- Checked as the file opens and before each flight (Variant.check): the shape, then every unit id, group, beat and radio line against the compiled mission; the first problem is shown in one line and the operation can't fly. Nothing is clamped silently except hold_s (300-3600) and kill_goal (0-99) at apply.
- A key the game doesn't know is refused, not ignored: at the top level only _ comments are allowed; place and events next to changes (not inside) are refused too.
- Which changes a mission offers comes from Variant.capabilities (its sortie packs and `data/sorties/<type>/variant.json`): a change the mission doesn't offer is refused whatever its value. wave_* need a wave director (same as endless).
- Multiplayer: the host sends the rolled operation in the prime (SortieGen roll variant), so guests don't need the file, and since 0.8.0 a mod's data/operations files aren't part of the join key. What the mission uses from the mod (BETA, guns, radio lines, a pack's sounds) still is.
- With respawns 0 and no pvp no FCP is built at all (OpRespawn, the only thing that builds FCPs, only exists with respawns on).
- Off the record: no campaign progress, awards, XP or pilot deaths. It pays commissary credits by your own kills (`data/sortie_payout.json` "custom") and the drops of its grade for a win; WATCH pays nothing.
- The mission's own ids (`ally:<name>`, `herd:<n>`, `defence:<n>`), beats, groups, paces, places and voiced lines are listed per mission in `tools/mission_kit/operations/<base>.json` (seed 1).
- The events format is the story's own 'events' (scripts/story_events.gd); the operation's win / lose go to the mission's win_beat / lose_beat (`data/sorties/<type>/variant.json`, defaults @stage:rtb / rtb_abort).
- chance and one_of go by a number rolled at each launch (whatever seed says) and sent with the sortie's roll, so every machine picks the same.
- Event action say: [0] "say", [1] line id (a cp_op_ line or one of the mission's own voiced lines), [2] delay s (optional), [3] expires after s (optional): queued on the radio. (scripts/story.gd:_cue)
- Event action urgent: [0] "urgent", [1] line id: the line cuts in at once. (scripts/story.gd:_cue)
- Event action objective: [0] "objective", [1] the HUD objective (capitals), [2] key line (optional), [3] note (optional). (scripts/story.gd:_cue)
- Event action wake: [0] "wake", [1] BETA group (the sheet's groups, or `op_<id>` of your herd or laser group): wakes it now. (scripts/story.gd:_cue)
- Event action advance: [0] "advance", [1] BETA group, [2] to: a place name, [x, z] or "flight", [3] speed m/s (18), [4] start this far out m, [5] stop this far short m; without [2] it does nothing. (scripts/story.gd:_cue)
- Event action release: [0] "release", [1] `op_<id>` of a placed reserve herd: it forms up at its point and comes in (or keeps its orders). (scripts/story_events.gd:_do)
- Event action raise: [0] "raise", [1] `op_<id>` of a placed Heavy Laser-class or Fort-class of yours with reserve true: it comes up at its spot (a Fort-class group all of it), on every machine on the host's word (scripts/op_strains.gd).
- Event action ally_spawn: [0] "ally_spawn", [1] `op_<id>` of a placed reserve unit, or one of the mission's own reserves (THE SEAWALL's a10), which brings its radio calls with it. (scripts/story_sortie.gd:cue)
- Event action tsf_spawn: [0] "tsf_spawn", [1] `op_<id>` of a placed enemy_tsf group with reserve true: it flies in at its point. (scripts/tsf_fight.gd:cue)
- Event action teleport: [0] "teleport", [1] `op_<id>` of a placed herd or laser group, [2] [x, z] in m within 13000, [3] optional height 20 to 2000 m: everyone alive in it is there at once, falling from that height if given. A reserve not released yet isn't moved. (scripts/beta_drop.gd:teleport)
- Event action mark: [0] "mark", [1] [x, z] or "`ally:op_<id>`" (the mark goes along with it), [2] its name (optional), [3] ring in m (optional); unmark takes it away. (scripts/story_events.gd:_do)
- Event action ally_order: [0] "ally_order", [1] allied unit name without ally: (`op_<id>` or the mission's own), [2] hold, advance, retreat or patrol (a convoy of yours: drive or stop), [3] place (optional). (scripts/story_sortie.gd:cue)
- Event action supply_drop: [0] "supply_drop", [1] place or "flight" (default), [2] rockets (optional), [3] {"delay": s} (optional); missions with a supply system only. (scripts/resupply.gd:cue)
- Event action barrage: [0] "barrage", [1] artillery unit name, [2] place or [x, z], [3] radius m, [4] seconds; the bare ["barrage"] (as the MAP page writes it) does nothing. (scripts/story_sortie.gd:cue)
- Event action bombers: [0] "bombers", [1] BETA group to bomb, [2] ETA s; once a mission; the bare ["bombers"] (as the MAP page writes it) does nothing. (scripts/story_sortie.gd:cue)
- Event action alarm: [0] "alarm", [1] a sound path the mission's own beats already use, [2] dB, [3] full s, [4] dB after, [5] length s; bare it does nothing. (scripts/story_music.gd:_alarm_start)
- Event action music: [0] "music", [1] an imported track under res://audio/ or a pack file `res://data/custom_missions/<mod_id>/audio/<file>`, [2] from s, [3] loop from s, [4] loop to s (0: the whole track), [5] dB; missing numbers are 0. (scripts/story_events.gd:setup)
- Event action music_out: [0] "music_out", [1] fade s (default 4): the track fades and the mission's own music comes back. (scripts/story_events.gd:_do)
- Event action win/lose: [0] "win" (the mission's own way home) or "lose" (its withdrawal); the first ending fired counts. (scripts/story_events.gd:_do)
- Event action packsay: [0] "packsay", [1] speaker (CP, @`<id>` for one of changes.radio.speakers or a ready-made one, or a name, 12 letters shown), [2] caption 1-200 letters, [3] `own:<id>` of one of the mission's sounds or a pack clip path (optional), [4] urgent true/false (optional). (scripts/custom_missions/pack_audio.gd:say)
- Event action pilotsay: [0] "pilotsay", [1] one of the pilots' general lines (data/pilot_pool.json lines "`pl_<x>.a`", named without the .a): one of the flight's AI pilots says it. (scripts/pilot_says.gd:say)
- Event action sound: [0] "sound", [1] pack clip path, [2] place name or [x, z] (none: plays in the cockpit), [3] dB -40 to 12 (default 0); at most 6 at once. (scripts/custom_missions/pack_audio.gd:sound)
- Event action waves: [0] "waves", [1] one of changes.director.sets, `op_<id>` of a placed generator or "mission" (the mission's own waves), [2] "on" (a set starts afresh: its first wave after its first s, its waves counted again; already running, it runs on) or "off" (nothing new comes from it): from now on, the waves already out go on. The MAP page's SWITCH WAVES. (scripts/wave_director.gd:set_waves)

Example:

```json
{
  "format": "ndiv.variant.1",
  "title": "THE SEAWALL: RELIEF",
  "base": "seawall",
  "zone": "seawall",
  "seed": "fresh",
  "changes": {
    "breach": false,
    "hold_s": 900,
    "place": {
      "add": {
        "relief": {
          "kind": "ally",
          "type": "mbt",
          "at": [
            0,
            -8300
          ],
          "count": 6,
          "from": [
            300,
            -6800
          ],
          "reserve": true
        }
      }
    },
    "events": [
      {
        "id": "relief_in",
        "when": {
          "reached": "town_hold",
          "t": 180
        },
        "do": [
          [
            "say",
            "cp_op_armour_coming"
          ],
          [
            "ally_spawn",
            "op_relief"
          ]
        ]
      }
    ]
  }
}
```

Top-level keys only. The full table (167 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#operations-game-operation).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. Allowed at the file's top level only (inside changes, place and events any unknown key is refused). |
| `format` | `string` | required | one of `ndiv.variant.1` | Marks the file as a game operation. |
| `title` | `string` | required | - | The name in the list and on the loading screen, 1 to 60 characters; also the saved file's name. |
| `author` | `string` | `""` | - | The maker's name, up to 32 characters: shown with the mission (CUSTOM MISSIONS, the mission board). |
| `briefing` | `string` | `""` | - | The maker's own briefing, up to 600 characters and 8 lines (\n between them): CUSTOM MISSIONS and the mission board show it, and the briefing room says it a line at a time, before the mission's own. |
| `base` | `id` | required | one of `seawall`, `line_cull`, `incursion`, `hunt_laser_horde`, `hive_landing_horde`, `sado_island`, `ashfall_city`, `open_asagiri`, `open_coast`, `open_dustbowl`, `open_hive_naval`, `open_kitayama`, `open_kunihara`, `open_sakaigawa`, `open_seawall`, `open_takane` | The mission it is made from: any `data/missions/<id>.json` with a sortie type that isn't dev or obsolete (a mod's new sortie mission becomes a base too). |
| `zone` | `id` | required | one of `seawall`, `sakaigawa`, `kunihara`, `kitayama`, `coast`, `hive_naval`, `sado`, `ashfall` | The map it flies on: one of that mission's own maps. |
| `grade` | `string` | `""` | one of `C`, `B`, `A`, `S` | Difficulty, one of that mission's grades (C easiest, S hardest); left out or empty: the mission's default grade. |
| `seed` | `string` or `int` | `"fresh"` | - | Any text ("fresh") rolls the mission anew each flight; a whole number flies the same roll every time (needed to move or remove the mission's own units). |
| `changes` | `object` | `{}` | - | The changes; empty or left out flies the mission as the game does. Only keys listed here are accepted. |
| `sounds` | `object` | - | at most 40 | The maker's own sounds by id (the first 16 bytes of the bytes' SHA-256 in hex): {name, s, data}. The MISSION BUILDER writes them from a WAV or MP3; 30 s each, 3 MB in all. |

<a id="mission-builder-cp-recordings"></a>

### OLD MISSION BUILDER CP recordings: `audio/mission_cp/<cue_id>.ogg`

- **Path:** `audio/mission_cp/<cue_id>.ogg`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** no
- **New files:** yes
- **Read by:** `scripts/custom_missions/command_post.gd:recording`
- **Docs:** `docs/custom_missions.md#command-post-narration`

The voice for a plan event's cue: res://audio/mission_cp/&lt;cue id>.ogg (an imported resource), with user://mission_cp/&lt;cue id>.ogg (a plain mono Ogg Vorbis file) taking priority. Only the ids in command_post.gd LINES are played.

Notes:

- Custom battles only (OLD MISSION BUILDER, project only).

Not JSON: no keys (audio).

<a id="mission-builder-catalogue"></a>

### OLD MISSION BUILDER catalogue: `data/ndiv_plan_kitayama.json`

- **Path:** `data/ndiv_plan_kitayama.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/custom_missions/plan.gd:read`, `scripts/custom_missions/plan.gd:validate`, `scripts/custom_missions/operations.gd:catalogue`, `scripts/custom_missions/document.gd:reset`, `scripts/custom_missions/mission_job.gd:run`, `scripts/custom_missions/director.gd:prepare`, `scripts/custom_missions/builder.gd:_left`, `scripts/custom_missions/briefing.gd:_init`, `scripts/custom_missions/plot.gd:_draw`
- **Docs:** `docs/custom_missions.md#plan-format`

The plan reader's catalogue: unit types with their side and class, the formations and orders each side may use, and Kitayama's named marks. For other maps the marks come from `data/zones/<map>.json` waypoints instead.

Notes:

- Only the OLD MISSION BUILDER (project only) and the headless --mission-kit jobs use it.
- A new unit id only works if the game can spawn it: an allied unit type (Allies) for vehicle / walker, a TSF model in the build for tsf; slots' pilot settings are only for f4 / f15, and herd rules only for beta_mixed (operations.gd check_group).
- Mark ids contain dots (front.c, route.road_gap, push.valley.0): `<mark>` is the whole id, so locations.front.c.m is mark front.c's m.

Example:

```json
{
  "locations": {
    "front.ridge": {
      "name": "Ridge 7",
      "m": [
        1200,
        800
      ]
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `format` | `string` | - | - | Not read by the game (a note / leftover). |
| `scope` | `string` | - | - | Not read by the game (a note / leftover). |
| `terrain_brief` | `string` | - | - | Not read by the game (a note / leftover). |
| `coordinates` | `string` | - | - | Not read by the game (a note / leftover). |
| `map` | `id` | - | - | Overwritten with the plan's map when the catalogue is fitted to it. |
| `terrain_version` | `int` | - | - | Overwritten: worked out from the map's `data/zones/<map>_v3` / _v2 files. |
| `locations` | `object` | required | - | Kitayama's named marks a plan may use for at / to / via / point (other maps: their zone waypoints). |
| `locations.<mark>` | `object` | - | - | One mark, e.g. front.c. |
| `locations.<mark>.m` | `array<number>` | required | -16000 to 16000 | [east, south] m of the mark. |
| `locations.<mark>.name` | `string` | - | - | Name drawn on the builder's map and briefing. |
| `locations.<mark>.source` | `string` | - | - | Not read by the game (a note / leftover). |
| `units` | `object` | required | - | Unit types a plan may use. |
| `units.<unit>` | `object` | - | one of `mbt`, `a10`, `f4`, `f15`, `beta_mixed` | One type; its id is spawned as an allied unit type or a TSF model, and herd rules are tied to beta_mixed. |
| `units.<unit>.name` | `string` | required | - | Name in the builder's tooltips. |
| `units.<unit>.side` | `string` | required | one of `allied`, `beta` | Which rules apply (and protect objectives need allied). |
| `units.<unit>.class` | `string` | required | one of `tsf`, `vehicle`, `walker`, `herd` | tsf (flyable, 16 max), herd (10000 max), anything else counts as army (128 max). |
| `rules` | `object` | required | - | Formations and orders per side. |
| `rules.<side>` | `object` | required | one of `allied`, `beta` | One side's rules. |
| `rules.<side>.formations` | `array<string>` | required | - | Formations allowed; allied is always replaced by line, column, wedge, diamond, echelon. |
| `rules.<side>.orders` | `array<string>` | required | - | Order verbs allowed (allied: move, wait, withdraw, hold; beta: advance, wait). |

<a id="operations-radio-lines"></a>

### CP's general lines for operations: `data/radio_lines_operations.json`

- **Path:** `data/radio_lines_operations.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/radio.gd:_load_lines`, `scripts/radio.gd:_op_lines_used`, `scripts/custom_missions/placements.gd:_op_lines`, `scripts/custom_missions/operation_events.gd:cp_lines`, `scripts/custom_missions/variant.gd:_line_en`
- **Docs:** `tools/mission_kit/OPERATIONS.md#cps-general-lines`

The 43 generic CP lines (cp_op_*) any game operation's events may say on any map with ["say", id] or ["urgent", id]. The radio puts the flight's name and 'this is CP' in front. Only the lines an operation's events name are loaded.

Notes:

- An addressed call is joined from clips: `res://audio/radio/cs/cp_<addressee>_to_<intensity>.wav`, the 'this is CP' clip, and the body `res://audio/radio/body/<id>.wav` (16-bit mono PCM). A new line without those clips has no voice.
- A patch that changes en keeps the old recording: the words and the voice no longer match.

Example:

```json
{
  "lines": {
    "cp_op_quiet": {
      "en": "Sensors are quiet. Reload now."
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `lines` | `object` | required | - | The lines by id; merged into the radio's table with every other radio_lines file. |
| `lines.<line_id>` | `object` | - | - | One line; events can use it only if it is here and not _unrecorded (only cp_op_ ids are loaded on demand). |
| `lines.<line_id>.speaker` | `string` | required | one of `CP` | Who says it (and whose voice files). |
| `lines.<line_id>.en` | `string` | required | - | English subtitle; also what the EVENTS tab shows and what lasers false / forts false search for words. |
| `lines.<line_id>.ja` | `string` | required | - | Japanese subtitle. |
| `lines.<line_id>.to` | `string` | - | one of `flight`, `all`, `player`, `leader`, `self`, `pair` | Makes it an addressed call: the addressee's callsign clip is put in front (flight: the flight's name, all: all units). |
| `lines.<line_id>.self_id` | `bool` | `false` | - | Adds 'this is CP' after the addressee. |
| `lines.<line_id>.intensity` | `string` | `"calm"` | one of `calm`, `urgent`, `scream` | Which callsign takes go with it; urgent also makes the EVENTS tab use the urgent cue. |
| `lines.<line_id>.tags` | `string` | `""` | - | Voice delivery tags; read for the intensity only when intensity is left out. |
| `lines.<line_id>._unrecorded` | `bool` | `false` | - | true: not offered to events yet (waiting for its recording). |
| `lines.<line_id>.body` | `string` | - | - | Not read by the game (voice tools: which call-body batch records it). |
| `lines.<line_id>.v4_tag` | `string` | - | - | Not read by the game (voice tools). |
| `lines.<line_id>.v4_loud` | `bool` | - | - | Not read by the game (voice tools). |
| `lines.<line_id>.salt` | `string` | - | - | Not read by the game (voice tools: the recording's take seed). |
| `lines.<line_id>.loud` | `number` | `0` | - | dB louder than other lines (the shared radio line format). |
| `lines.<line_id>.clear` | `bool` | `false` | - | Silences every other voice and gets the big subtitle (shared radio format). |
| `lines.<line_id>.cut` | `number` | - | - | s into the take where the next line takes over (shared radio format). |
| `lines.<line_id>.seat_cut` | `number` | - | - | cut for the seat take (shared radio format). |
| `lines.<line_id>.t` | `number` | - | - | Plays on its own at this radio time s (scripted lines; shared radio format). |
| `lines.<line_id>.variant_of` | `string` or `array<string>` | - | - | This line is another take of that line (shared radio format). |
| `lines.<line_id>.follow` | `string` | - | - | With variant_of: the line that follows this take (shared radio format). |
| `grid` | `object` | - | - | CP's waypoint calls, "Head to waypoint Bravo-3.": an event says one with ["say", "cp_op_wp_bravo_3"]. The words here are the subtitle's. |
| `grid.waypoint_numbers` | `array<string>` | required | - | The numbers a waypoint can have. One without its recording, `audio/radio/body/cp_op_wp_<letter>_<number>.wav`, has no voice. |
| `grid.speaker` | `string` | required | - | Who says it. |
| `grid.v4_tag` | `string` | - | - | Not read by the game (voice tools). |
| `grid.intensity` | `string` | - | - | Which callsign takes go with it. |
| `grid.head` | `object` | required | - | The words before the waypoint's name: en and ja. |
| `grid.letters` | `object` | required | - | The NATO alphabet: alpha to zulu, each with en and ja. |
| `grid.numbers` | `object` | required | - | The numbers as words, each with en and ja. |

<a id="mission-builder-manual"></a>

### MISSION BUILDER ACADEMY manual: `data/mission_builder_manual.txt`

- **Path:** `data/mission_builder_manual.txt`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/custom_missions/academy.gd:help_page`
- **Docs:** `docs/MODDING.md (Multiplayer, LOCAL_ONLY)`, `tools/modkit/README.txt 6`, `docs/custom_missions.md#build-your-first-mission`

The OLD MISSION BUILDER's HELP (F1) player manual: everything before the first line starting '## ' is skipped, then each '## ' heading starts a chapter (its first line is the chapter title in the picker, the rest its text).

Notes:

- Shown only in the OLD MISSION BUILDER (DEVELOPER MENU, project only); an exported build never shows it.
- In Mods.LOCAL_ONLY: not part of the multiplayer join key. A .txt file: patches (JSON only) can't touch it; replace it whole.

Not JSON: no keys (text).

## Radio and text

<a id="bark-context"></a>

### Bark context rules: `data/bark_context.json`

- **Path:** `data/bark_context.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/bark_context.gd:_load`, `scripts/bark_context.gd:check`, `scripts/bark_context.gd:_subject`, `scripts/bark_context.gd:alt_for`

When a situational radio line may be said: each rule names lines and what must be true (BETA near, a Laser-class alive, armour just lost...). A line whose rule fails is dropped, or its alt said. Lines with no rule always go out.

Notes:

- rules is a list without ids: a patch replaces the whole list (copy every rule).
- kind's names: tank, warrior (Soldier-class), grappler, destroyer, laser (Swarm.KIND_OF).
- The player's own RADIO WHEEL picks are never gated, except the command calls to CP.

Example:

```json
{
  "rules": [
    {
      "ids": [
        "contact"
      ],
      "subject": "flight",
      "need": {
        "near": [
          6000,
          1
        ]
      }
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `rules` | `array<object>` | required | - | The rules; for a line the first exact id match wins, then the first prefix match. |
| `rules[]._<comment>` | `any` | - | - | A comment: not read. |
| `rules[].ids` | `array<string>` | `[]` | - | Radio line ids this rule covers exactly. |
| `rules[].prefix` | `array<string>` | `[]` | - | Line id beginnings this rule covers (per-callsign barks). |
| `rules[].subject` | `string` | `"flight"` | one of `speaker`, `player`, `flight` | Whose situation: the speaker's machine (else the player's), the player's, or the flight's (anyone in it). |
| `rules[].own` | `bool` | `false` | - | subject speaker: a voice with no machine of its own never fits (no falling back on the player). |
| `rules[].alt` | `id` | `""` | - | Line said instead when this one doesn't fit (if that one fits). |
| `rules[].need` | `object` | `{}` | - | The preconditions; all must hold. |
| `rules[].need.near` | `array<number>` | - | - | [r m, n]: n or more living BETA (not Laser-class) within r of a subject. |
| `rules[].need.clear` | `array<number>` | - | - | [r m, n]: fewer than n BETA within r of the speaker (else the player). |
| `rules[].need.kind` | `array<any>` | - | - | [kind, r m]: a living BETA of that kind within r of a subject. |
| `rules[].need.by` | `number` | - | at least 0 | The speaking wingmate within this many m of the player. |
| `rules[].need.lasers` | `bool` | - | - | true: a Laser-class alive. |
| `rules[].need.launched` | `bool` | - | - | true: the flight has left the start stage (not at the pad / FARP). |
| `rules[].need.laser_fired` | `number` | - | at least 0 | A Laser-class beam within this many s. |
| `rules[].need.laser_killed` | `number` | - | at least 0 | A Laser-class died within this many s. |
| `rules[].need.hit` | `number` | - | at least 0 | A subject really lost armour within this many s. |
| `rules[].need.ammo` | `number` | - | 0 to 1 | A subject's rounds at or under this share (0 to 1). |
| `rules[].need.latched` | `bool` | - | - | true: BETA on a subject's hull (or off it within 3 s); false: none on any. |
| `rules[].need.bombers` | `bool` | - | - | true: the bombers are called and coming. |
| `rules[].need.cmd` | `string` | - | one of `winchester`, `bingo`, `lost`, `support`, `stay`, `done`, `damage` | A RADIO WHEEL command call's own condition, for the speaker. |
| `rules[].need.eating` | `number` | - | at least 0 | BETA really at the subject: on its hull, at its pod, or within this many m. |
| `rules[].need.named_alive` | `string` | - | - | A prefix: the callsign after it in the line id is still alive (down, not dead). |
| `rules[].why` | `string` | - | - | Not read by the game (a note / leftover): the example line and the reason. |

<a id="bed-lines"></a>

### Bed scene lines: `data/bed_lines.json`

- **Path:** `data/bed_lines.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/bed_scene.gd:_texts`, `scripts/bed_scene.gd:_ready`

The one voiced line heard in the dark in the lounge's bed scene: its subtitles, by partner. Line n is the subtitle for the take `audio/lounge/bed/<voice>_<n>.wav`.

Notes:

- A subtitle shows only with a take that exists (at most 12 a voice); lines past the recorded takes are never shown.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `zero` | `object` | required | - | The Zero wing's own lines, by character id. |
| `zero.<character>` | `array<object>` | - | one of `kagari`, `tsukikage`, `hayabusa` | Kagari, Tsukikage or Hayabusa's lines, in the order of their takes; missing: the pool's. |
| `zero.<character>[].say` | `string` | `""` | - | The voiced Japanese; the subtitle when there's no ja ([tags] taken out). |
| `zero.<character>[].ja` | `string` | `"say"` | - | The Japanese subtitle where the voiced text is spelt differently. |
| `zero.<character>[].en` | `string` | `""` | - | English subtitle. |
| `pool` | `array<object>` | required | - | Every generated pilot's lines (same keys), in take order. |
| `pool[].say` | `string` | `""` | - | The voiced Japanese; the subtitle when there's no ja. |
| `pool[].ja` | `string` | `"say"` | - | The Japanese subtitle. |
| `pool[].en` | `string` | `""` | - | English subtitle. |
| `cast` | `object` | - | - | Not read by the game (a note / leftover): the voices the tools recorded with. |
| `cast.<character>` | `string` | - | - | Not read by the game (a note / leftover). |

<a id="briefing-lines"></a>

### Briefing lines: `data/briefing_lines.json`

- **Path:** `data/briefing_lines.json`
- **Status:** content
- **Patchable:** partly
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/briefing.gd:open`, `scripts/briefing.gd:_go`, `scripts/chibi_lobby.gd:_begin_briefing`, `scripts/pilot_gen.gd:welcome_steps`, `scripts/other_wing.gd:compile_into`, `scripts/sortie_gen.gd:flightify`, `scripts/sortie_gen.gd:_brief_variants`, `scripts/sortie_gen.gd:check`, `scripts/dev_flags.gd:_load_data`

The spoken mission briefings' lines (Capt. Kurenai, Col. Kuze...): a mission's briefing step names a line id and gets its subtitles and `audio/briefing/<id>.wav`.

Notes:

- Generated sorties pick takes by id: `<line>_v2` / _v3 / _v4 when present (SortieGen._brief_variants), `<line>_<flight>` for the board's FLIGHT CALLSIGN (SortieGen.flightify); the other flight's line is `sj_b_ow_<callsign>`.
- welcome_1a/1b/2a/2b, welcome_lead, welcome_close_1/2: the new-pilot welcome (PilotGen.welcome_steps).
- A line id no mission names is never heard; one with no `audio/briefing/<id>.wav` is shown for its reading time.
- patchable 'partly': only the bug note's voice-line flag (scripts/dev_flags.gd) reads the raw file.

Example:

```json
{
  "lines": {
    "__merge_by_id": [
      {
        "id": "b1",
        "en": "Eyes on me, people."
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `lines` | `array<object>` | required | - | Every briefing line. |
| `lines[]._<comment>` | `any` | - | - | A comment: not read. |
| `lines[].id` | `id` | required | - | The id a mission's briefing step names ("line"); also the audio file `audio/briefing/<id>.wav`. |
| `lines[].ja` | `string` | `""` | - | Japanese subtitle (a step's own "ja" overrides it). |
| `lines[].en` | `string` | `""` | - | English subtitle; its length also sets how long the step stays up. |
| `lines[].speaker` | `id` | - | - | Not read by the game (a note / leftover): the voice tools' voice (who is on screen comes from the mission's "briefer"). |
| `lines[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].ja_tpl` | `string` | - | - | Not read by the game (a note / leftover): the welcome's names are added by scripts/pilot_gen.gd itself. |
| `lines[].en_tpl` | `string` | - | - | Not read by the game (a note / leftover): the welcome's names are added by scripts/pilot_gen.gd itself. |
| `lines[].unvoiced` | `bool` | - | - | Not read by the game (a note / leftover). |
| `speaker` | `object` | - | - | Not read by the game (a note / leftover): the briefer's description for the voice tools. |
| `speaker.name` | `string` | - | - | Not read by the game (a note / leftover). |
| `speaker.voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `speaker.about` | `string` | - | - | Not read by the game (a note / leftover). |

<a id="controls-card"></a>

### Controls card (F1): `data/controls_card.json`

- **Path:** `data/controls_card.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/controls_card.gd:data`, `scripts/controls_card.gd:_draw`, `scripts/controls_card.gd:_cap`, `scripts/controls_card.gd:_draw_key`, `scripts/controls_card.gd:_draw_combos`
- **Docs:** `docs/MODDING.md#when-something-goes-wrong`

The words on the F1 controls card: what each key cap says, the keyboard's layout, and the combination lists. Which key does what comes from the player's own key binds, never from here.

Notes:

- Mods.LOCAL_ONLY: left out of the multiplayer key; only this player sees it.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `caps` | `object` | required | - | Words on an action's key cap, by action id. |
| `caps.<action>` | `array<string>` | `[]` | - | One line each; [] or left out: the action's own name. |
| `fixed` | `object` | required | - | Keys no action can have, with their words (Esc, F12, Delete). |
| `fixed.<key>` | `array<string>` | - | - | Words on that key (a Godot key name: ESCAPE, F12...). |
| `rows` | `array<array>` | required | - | The keyboard (UK): each row [how far down in key heights, [[KEY name, printed label, width in keys] or a gap's width, ...]]. |
| `rows_us` | `object` | required | - | Rows a US board has instead, by row index ("2": a row as in rows). |
| `rows_us.<row>` | `array<any>` | - | - | The replacement row. |
| `combos` | `array<array>` | required | - | Columns (up to 5 drawn) of sections listing key combinations. |
| `combos[]` | `array<object>` | - | - | One column's sections, top to bottom. |
| `combos[][].group` | `string` | required | one of `movement`, `weapons`, `view`, `comms`, `other`, `fixed`, `none` | Colour group of the section title. |
| `combos[][].title` | `string` | required | - | Section title. |
| `combos[][].rows` | `array<array>` or `null` | required | - | Lines [keys, what it does]: {action} draws that action's key, =x a plain key cap; null: the radio wheel list from 'what'. |
| `what` | `array<array>` | required | - | The radio wheel list: [key, words] pairs. |

<a id="pa-lines"></a>

### Base PA announcements: `data/pa_lines.json`

- **Path:** `data/pa_lines.json`
- **Status:** content
- **Patchable:** partly
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/lobby_pa.gd:_load`, `scripts/lobby_pa.gd:call_out`, `scripts/lobby_pa.gd:ambient`, `scripts/dev_flags.gd:_load_data`

The base PA in the lobby: a mission primed (pa_&lt;mission id>, else pa_primed), a sortie scrubbed (pa_scrub_hq), the intro's calls, and routine announcements now and then. Audio `audio/lounge/pa/<id>.wav`.

Notes:

- A line with no `audio/lounge/pa/<id>.wav` shows its subtitle for 6 s.
- An id ending _v2 with no line of its own falls back to the id without it.
- patchable 'partly': only the bug note's voice-line flag reads the raw file.

Example:

```json
{
  "lines": {
    "__merge_by_id": [
      {
        "id": "pa_amb_99",
        "speaker": "BD",
        "ja": "...",
        "en": "Mess hall closes at twenty-one hundred.",
        "ambient": true
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `lines` | `array<object>` | required | - | Every PA line. |
| `lines[]._<comment>` | `any` | - | - | A comment: not read. |
| `lines[].id` | `id` | required | - | pa_&lt;mission id> (that mission's call), pa_primed, pa_scrub_hq, pa_i2_*, pa_amb_*...; also the audio file name. |
| `lines[].ja` | `string` | required | - | Japanese subtitle. |
| `lines[].en` | `string` | required | - | English subtitle (pa_primed's is replaced by one naming the mission). |
| `lines[].speaker` | `id` | `""` | - | A radio_lines.json speakers id whose name and portrait show; left out: CAPT. KURENAI, no face. |
| `lines[].ambient` | `bool` | `false` | - | One of the routine announcements picked at random in the lobby (never twice running). |
| `lines[].mission` | `id` | - | - | Not read by the game (a note / leftover): the id's pa_&lt;mission id> is what's matched. |
| `lines[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].settings` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines[].settings.<setting>` | `any` | - | - | Not read by the game (a note / leftover). |

<a id="radio-lines"></a>

### Radio lines: `data/radio_lines.json`

- **Path:** `data/radio_lines.json`
- **Also:** `data/radio_flight_calls.json`, `data/radio_lines_intro2.json`, `data/radio_lines_tutorial.json`, `data/radio_lines_story02.json`, `data/radio_lines_breach.json`, `data/radio_lines_prologue.json`, `data/radio_lines_weapons.json`, `data/radio_lines_sortie.json`, `data/radio_lines_flights.json`, `data/radio_lines_refugee.json`, `data/radio_lines_seawall.json`, `data/radio_lines_resupply.json`, `data/radio_lines_captain.json`, `data/radio_lines_snd.json`, `data/radio_lines_cull.json`, `data/radio_lines_strike.json`, `data/radio_lines_line.json`, `data/radio_lines_intercept.json`, `data/radio_lines_conduct.json`, `data/radio_lines_otherwing.json`, `data/radio_lines_variants.json`, `data/radio_lines_intro.json`, `data/radio_lines_landing.json`, `data/radio_lines_horde.json`, `data/radio_lines_sim.json`, `data/radio_lines_incursion.json`, `data/radio_lines_orbital.json`
- **Status:** content
- **Patchable:** partly
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/radio.gd:_load_lines`, `scripts/radio.gd:callsigns`, `scripts/radio.gd:_intensity`, `scripts/radio.gd:_assemble`, `scripts/pilot_radio.gd:_intensity`, `scripts/pilot_enlist.gd:preview_words`, `scripts/lobby_pa.gd:call_out`, `scripts/firing_squad.gd:_lines`, `scripts/voice_mute.gd:net_filter`, `scripts/mission_board.gd:flight_text`, `scripts/mission_board.gd:board_flight`, `scripts/breach_scene.gd:_label`, `scripts/other_wing.gd:_build`, `scripts/sortie_gen.gd:check`, `scripts/sortie_gen.gd:flightify`, `scripts/radio_wheel.gd:_wing_size`, `scripts/custom_missions/operation_events.gd:cp_lines`, `scripts/custom_missions/variant.gd:_line_en`, `scripts/dev_flags.gd:_load_data`

Every radio line: who says it, its Japanese and English subtitles, and how a call is addressed. radio_lines.json also holds the speakers (name, face, colour) and the callsign tables; the other files add more lines in the same format. Changing ja / en changes the subtitle; the voice stays `audio/radio/<id>.wav` (a call: its audio/radio/cs/ and body/ clips).

Notes:

- data/radio_flight_calls.json is laid over them last, only when the flight isn't TAKA: CP's lines recorded with Taka in them, as calls to the picked flight (to, self_id, intensity, ja / en = the line without the name, `audio/radio/body/<id>.wav`). To change one of those lines for every flight, patch both files.
- Read: data/radio_lines.json, then each file in Radio.EXTRA_LINES in its order (these 26 and data/radio_lines_operations.json, documented on its own). A new `data/radio_lines_<x>.json` is never read: put new lines in one of these files (a patch).
- Same id in two files: the first wins (Dictionary.merge keeps what's there), so a later file can't replace a line radio_lines.json already has: patch the file that holds it.
- lines is an object keyed by line id, not a list: patch a line with {"lines": {"`<id>`": {...}}}; __merge_by_id doesn't apply.
- A new line id is heard only where code or a mission names it (a story cue, a radio_alias, a wheel category...). With no recording at `audio/radio/<id>.wav` / .ogg / .mp3 it goes out as a subtitle only; a plain sound at a NEW path isn't loaded by the mod system, so a voiced new line needs a Godot-imported file.
- speakers and callsigns are read from radio_lines.json only.
- Call clips (audio/radio/cs/, body/, glue/) must be 16-bit mono 24000 Hz PCM WAV, else the clip is skipped and the call goes out without it (radio.gd _clip).
- patchable 'partly': every game reader uses Mods.read_json; only the bug note's voice-line flag (scripts/dev_flags.gd) and the tests read the raw file.
- radio_lines.json an_* lines also feed the army net filter (radio-lines-armynet); radio_lines_wheel.json has its own schema (radio-lines-wheel).
- In the multiplayer key like every data/ file: a mod that only rewords subtitles still has to match.

Example:

```json
{
  "lines": {
    "contact": {
      "en": "Contact! BETA, twelve o'clock!"
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `speakers` | `object` | - | - | The radio's speakers by id (radio_lines.json only; the other files' 'speakers' are ignored). |
| `speakers.<speaker>` | `object` | - | - | One speaker: a new id with a 'portrait' becomes a cast member the radio can show. |
| `speakers.<speaker>._<comment>` | `any` | - | - | A comment: not read. |
| `speakers.<speaker>.name` | `string` | `"the speaker id"` | - | Name on the radio pane and the PA subtitle. |
| `speakers.<speaker>.portrait` | `string` | - | - | Face picture `assets/portraits/<portrait>.png`; a speaker without one isn't added to the radio's cast (CP, 01, 02, 03, ME, KU are built in). |
| `speakers.<speaker>.col` | `color` | `"#b8e04a"` | - | Name colour on the radio pane, "#rrggbb". |
| `speakers.<speaker>.mic` | `number` | - | - | A horn-speaker colouring on this speaker's radio, 0 none to 1 full. |
| `speakers.<speaker>.voice` | `string` or `object` | - | - | Not read by the game (a note / leftover): the ElevenLabs voice (ME: one per player voice); only the bug note's FLAG THIS VOICE LINE record copies it. |
| `speakers.<speaker>.voice.<player_voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `speakers.<speaker>.about` | `string` | - | - | Not read by the game (a note / leftover). |
| `speakers.<speaker>.radio_low` | `number` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `speakers.<speaker>.pace` | `number` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `speakers.<speaker>.max_gap` | `number` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `callsigns` | `object` | - | - | How calls are addressed: flight names, numbers, name keys, templates (radio_lines.json only). |
| `callsigns._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.player_wing` | `id` | `"ZERO"` | - | The player's flight name (a wings key) where the mission sets none. |
| `callsigns.wings` | `object` | - | - | Flight names by id (TAKA, ZERO, HAYATE...). |
| `callsigns.wings.<wing>` | `object` | - | - | One flight name; calls need its recorded callsign clips (audio/radio/cs/), else the name is left out. |
| `callsigns.wings.<wing>._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.wings.<wing>.en` | `string` | `"the id, capitalised"` | - | English name in subtitles and the HUD ("Taka" -> "Taka-2"). |
| `callsigns.wings.<wing>.ja` | `string` | `"the id"` | - | Japanese name in subtitles and on the MISSION BOARD. |
| `callsigns.wings.<wing>.means` | `string` | `""` | - | Tooltip on the MISSION BOARD's FLIGHT CALLSIGN choice. |
| `callsigns.wings.<wing>.size` | `int` | `4` | 1 to 9 | Machines in the flight: the RADIO WHEEL's WHO ring offers this many slots. |
| `callsigns.wings.<wing>.say` | `string` | - | - | Not read by the game (a note / leftover): the kana the voice tools read. |
| `callsigns.wings.<wing>.leaders` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `callsigns.flights` | `object` | - | - | The FLIGHT CALLSIGN a sortie can pick on the MISSION BOARD. |
| `callsigns.flights._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.flights.choices` | `array<string>` | `["TAKA"]` | - | Wings ids offered, in board order. |
| `callsigns.flights.default` | `id` | `"TAKA"` | - | The pick when the player has picked none. |
| `callsigns.numbers` | `object` | required | - | How slot numbers are said. |
| `callsigns.numbers.en` | `array<string>` | required | - | English numbers, slot 1 first ("Taka-2"); a slot past the list is written as its digit. |
| `callsigns.numbers.ja` | `array<string>` | required | - | Japanese numbers, slot 1 first. |
| `callsigns.names` | `object` | required | - | Name keys a call can address (cp, ku, all, hq...) and self-ID with. |
| `callsigns.names._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.names.<key>` | `object` | - | - | One name key; its clips are `audio/radio/cs/<voice>_<key>_<to\|from>_<intensity>.wav`. |
| `callsigns.names.<key>._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.names.<key>.en` | `string` | `"the key"` | - | English name in the subtitle. |
| `callsigns.names.<key>.ja` | `string` | `"the key"` | - | Japanese name in the subtitle. |
| `callsigns.names.<key>.say` | `string` | - | - | Not read by the game (a note / leftover): the kana the voice tools read. |
| `callsigns.self` | `object` | required | - | Each speaker's own name key for 'this is ...'; a slot here also marks who leads. |
| `callsigns.self.<speaker>` | `string` | - | - | The speaker's name key: `slot:<n>`, player, or a names key. |
| `callsigns.templates` | `object` | required | - | How a call's subtitle is built around its body. |
| `callsigns.templates.<template>` | `object` | - | one of `to_from`, `to`, `from` | One template. |
| `callsigns.templates.<template>.en` | `string` | required | - | English pattern with {to}, {from}, {body}. |
| `callsigns.templates.<template>.ja` | `string` | required | - | Japanese pattern with {to}, {from}, {body}. |
| `callsigns.intensity_tags` | `object` | - | - | Words in a line's tags that make it urgent or screamed when it sets no intensity. |
| `callsigns.intensity_tags.<level>` | `array<string>` | - | one of `scream`, `urgent` | Tag words for that level; scream is checked first. |
| `callsigns.persona_voices` | `object` | - | - | Not read by the game (a note / leftover): a story pilot's voice per key; only the bug note's voice-line flag reads it. |
| `callsigns.persona_voices._<comment>` | `any` | - | - | A comment: not read. |
| `callsigns.persona_voices.<key>` | `string` | - | - | Not read by the game (a note / leftover). |
| `callsigns.voices` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `callsigns.voices.<speaker>` | `string` | - | - | Not read by the game (a note / leftover). |
| `callsigns.kana_voices` | `array<string>` | - | - | Not read by the game (a note / leftover). |
| `callsigns.carrier_tags` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `callsigns.carrier_tags.<intensity>` | `string` | - | - | Not read by the game (a note / leftover). |
| `callsigns.speaker_tags` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `callsigns.speaker_tags.<speaker>` | `string` | - | - | Not read by the game (a note / leftover). |
| `callsigns.voice_settings` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `callsigns.voice_settings.<voice>` | `object` | - | - | Not read by the game (a note / leftover). |
| `callsigns.voice_settings.<voice>.<setting>` | `any` | - | - | Not read by the game (a note / leftover). |
| `lines` | `object` | required | - | Every line by its id (the id the game, missions and `audio/radio/<id>.wav` use). |
| `lines.<line_id>` | `object` | - | - | One line. An id already in radio_lines.json or an earlier file wins over the same id in a later file. |
| `lines.<line_id>._<comment>` | `any` | - | - | A comment: not read. |
| `lines.<line_id>.speaker` | `id` | required | - | Who says it: a speakers id (CP, KU, 01-03, ME the player, S1..., a cast id). |
| `lines.<line_id>.ja` | `string` | required | - | The Japanese subtitle (a call: its body only, names added from the templates). |
| `lines.<line_id>.en` | `string` | required | - | The English subtitle (a call: its body only). |
| `lines.<line_id>.t` | `number` | - | at least 0 | Seconds after the radio starts: the line plays by itself then (if its speaker may talk in this mission). |
| `lines.<line_id>.to` | `string` | - | - | Makes it a CALL addressed to: player, leader, pair, self, flight, `slot:<n>` or a callsigns.names key (cp, all, ku, hq...); null or left out = free-form. |
| `lines.<line_id>.self_id` | `bool` | `false` | - | A call that adds 'this is `<me>`' after the addressee. |
| `lines.<line_id>.intensity` | `string` | - | one of `calm`, `urgent`, `scream`, `shout` | Which callsign takes a call uses; left out, it comes from the tags (intensity_tags), else calm. shout has no callsign takes: the body goes out alone. |
| `lines.<line_id>.tags` | `string` | `""` | - | The delivery tags ("[urgent] [shouting]"): pick the intensity when none is set. |
| `lines.<line_id>.loud` | `number` | `0.0` | - | dB louder than other lines; with it or 'clear' the line cuts through. |
| `lines.<line_id>.clear` | `bool` | `false` | - | Silences every other voice and gets the big subtitle (a new leader's order over the panic). |
| `lines.<line_id>.cut` | `number` | - | at least 0 | Seconds into the take where the next line takes over (a plea cut off by a scream). |
| `lines.<line_id>.seat_cut` | `number` | `"same as cut"` | - | The same for its clean in-cockpit take. |
| `lines.<line_id>.variant_of` | `string` or `array<string>` | - | - | Makes this line another take of that line id (or of each id listed): the radio picks among them. |
| `lines.<line_id>.follow` | `id` | - | - | With variant_of: the base line whose pick this take answers (keeps a reply matched to its joke). |
| `lines.<line_id>.body` | `string` | - | - | Not read by the game (a note / leftover): how the voice tools made the call's body clip (gen / recut). |
| `lines.<line_id>.body_from` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.say` | `string` | - | - | Not read by the game (a note / leftover): the text the voice actually read (kana spellings). |
| `lines.<line_id>.v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_says` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_says.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_tags` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_tags.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.v4_loud` | `bool` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_louds` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_louds.<voice>` | `bool` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.salt` | `int` or `string` | - | - | Not read by the game (a note / leftover): the take the voice tools kept. |
| `lines.<line_id>.salts` | `object` | - | - | Not read by the game (a note / leftover): the take kept per voice. |
| `lines.<line_id>.salts.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.settings` | `object` | - | - | Not read by the game (a note / leftover): ElevenLabs settings for the take. |
| `lines.<line_id>.settings.<setting>` | `any` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.pace` | `number` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.max_gap` | `number` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.gap_ok` | `bool` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.bed` | `string` | - | - | Not read by the game (a note / leftover): the radio bed the tools mixed under the take. |
| `lines.<line_id>.dry` | `bool` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.persona` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.net_cut` | `number` | - | - | Not read by the game (a note / leftover): the army net tool's cut. |
| `lines.<line_id>.unvoiced` | `bool` | - | - | Not read by the game (a note / leftover): a line with no recording (it plays as a subtitle only either way). |

<a id="radio-lines-armynet"></a>

### Army net takes: `data/radio_lines_armynet.json`

- **Path:** `data/radio_lines_armynet.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/voice_mute.gd:net_filter`

The soldiers' transmissions heard faint under the radio (the army net). The game plays them by file name from audio/army_net/; this file only tells the v4 mute (voice_mute.json) who speaks each an_* take.

Notes:

- Which takes play is decided by the files in audio/army_net/ (ArmyNet.pool_for): a line here adds nothing without its audio.
- Read only when data/voice_mute.json is enabled, in a sortie.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `lines` | `object` | - | - | Takes by id (an_*, an_beach_*, an_hive_*...). |
| `lines.<line_id>` | `object` | - | - | One take. |
| `lines.<line_id>.speaker` | `id` | `""` | - | Its voice: with the mute on, an an_* take plays only if this speaker's sheet is eleven_v4. |
| `lines.<line_id>.ja` | `string` | - | - | Not read by the game (a note / leftover): never subtitled. |
| `lines.<line_id>.en` | `string` | - | - | Not read by the game (a note / leftover): never subtitled. |
| `lines.<line_id>.tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.settings` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.settings.<setting>` | `any` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.take` | `string` | - | - | Not read by the game (a note / leftover): tools/voice/armynet.py's source take. |
| `lines.<line_id>.net_cut` | `number` | - | - | Not read by the game (a note / leftover): tools/voice/armynet.py's cut. |

<a id="radio-lines-wheel"></a>

### Radio wheel: `data/radio_lines_wheel.json`

- **Path:** `data/radio_lines_wheel.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/radio_wheel.gd:data`, `scripts/radio_wheel.gd:setup`, `scripts/radio_wheel.gd:_build_items`, `scripts/radio_wheel.gd:_bark`, `scripts/radio_wheel.gd:_plan`, `scripts/radio_wheel.gd:_play`, `scripts/radio_wheel.gd:_fits`, `scripts/radio_wheel.gd:_cp_answer`

The player's RADIO WHEEL (key 6): the categories on its WHAT ring (catchphrase, battle cry, CP's command calls, the KILL ORDER...) and the lines each says, in the player's own voice.

Notes:

- categories is a list of records with an 'id': a patch can use __merge_by_id; the ring keeps the list's order.
- Audio: a call's body `audio/radio/body/<id>_<voice>.wav`, a free-form line `audio/radio/<id>_<voice>.wav`, for each player voice (bright, cool, hero, deep, h4, tsf_m1/m2/m4/m6, tsf_f1/f2/f8). A line without them is a subtitle only.
- The KILL ORDER items (with 'order') and the COMMAND items (cp_only) are kept off the ordinary ring.
- Co-op sends the category and line index over the net: everyone needs the same file (it's in the multiplayer key).

Example:

```json
{
  "categories": {
    "__merge_by_id": [
      {
        "id": "catch",
        "lines": [
          "me_rw_catch_a",
          "me_rw_catch_b"
        ]
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `categories` | `array<object>` | required | - | The RADIO WHEEL's WHAT ring items (key 6), in ring order. |
| `categories[]._<comment>` | `any` | - | - | A comment: not read. |
| `categories[].id` | `id` | required | - | The category's id (the replies, the net, the log). |
| `categories[].key` | `int` | required | 0 to 9 | Number key that picks it on the ring. |
| `categories[].label` | `string` | required | - | Its name on the ring. |
| `categories[].sub` | `string` | `""` | - | Small line under the label (CP calls, KILL ORDER). |
| `categories[].lines` | `array<string>` | required | - | Line ids (in this file's lines) it picks from: never the same twice running. |
| `categories[].reply` | `array<string>` | `["ack"]` | - | Bark categories an AI wingmate may answer with (data/pilot_pool.json); the first is the usual one. |
| `categories[].echo` | `number` | `0.0` | 0 to 1 | Chance a second wingmate answers a call to the whole flight. |
| `categories[].cp_only` | `bool` | `false` | - | Offered only when talking to CP (9): the COMMAND set. |
| `categories[].cmd` | `string` | - | one of `winchester`, `bingo`, `lost`, `support`, `stay`, `done`, `damage` | A COMMAND call's condition and CP's answer; left out on a cp_only item = REQUEST SUPPLY. |
| `categories[].order` | `string` | - | one of `strike`, `grind` | On the flight lead's KILL ORDER ring: the kill doctrine it orders. |
| `lines` | `object` | required | - | The wheel's lines by id; ones with 'to' are assembled as calls like the radio's. |
| `lines.<line_id>` | `object` | - | - | One line, in the radio line format. |
| `lines.<line_id>._<comment>` | `any` | - | - | A comment: not read. |
| `lines.<line_id>.speaker` | `id` | required | - | Who says it (the player's own pilot: ME). |
| `lines.<line_id>.ja` | `string` | required | - | Japanese subtitle (a call: its body). |
| `lines.<line_id>.en` | `string` | required | - | English subtitle (a call: its body). |
| `lines.<line_id>.to` | `string` | - | - | Makes it a call; the wheel's pick sets who it goes to. |
| `lines.<line_id>.self_id` | `bool` | `false` | - | A call that adds 'this is `<me>`'. |
| `lines.<line_id>.intensity` | `string` | - | one of `calm`, `urgent`, `scream` | Which callsign takes the call uses. |
| `lines.<line_id>.tags` | `string` | `""` | - | Delivery tags: pick the intensity when none is set. |
| `lines.<line_id>.skip` | `array<string>` | `[]` | - | Player voices this line is left out for (no good take). |
| `lines.<line_id>.need` | `string` | `""` | one of `legs`, `legless`, `legless_dry` | Said only when it fits my machine: legs (on its legs), legless, legless_dry (no legs, at joker fuel). |
| `lines.<line_id>.cp` | `id` | `"st_sj_cp_rw_dmg"` | - | REPORT HEAVY DAMAGE: the radio line id CP answers this one with. |
| `lines.<line_id>.say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.body` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.salts` | `object` | - | - | Not read by the game (a note / leftover): the take kept per voice. |
| `lines.<line_id>.salts.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.v4_tags` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_tags.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.v4_louds` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_louds.<voice>` | `bool` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.v4_says` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.v4_says.<voice>` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines.<line_id>.settings` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction (tools/voice/lines.mjs). |
| `lines.<line_id>.settings.<setting>` | `any` | - | - | Not read by the game (a note / leftover). |

<a id="town-voices"></a>

### Town voices (evacuation): `data/town_voices.json`

- **Path:** `data/town_voices.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/town_voices.gd:setup`, `scripts/evac.gd:setup`

The megaphone and crowd voices of a refugee evacuation (REFUGEE EXTRACTION's quay). Only the audio files are used: the words are never subtitled.

Notes:

- Used by any evacuation whose config names a file in "voices" (Evac): a mod can point a mission's evacuation at its own file with this schema.
- A clip at a new path must be a Godot-imported resource (ResourceLoader.exists).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `mp` | `array<object>` | `[]` | - | The military police megaphone's clips: one every 8-14 s from the quay, heard far. |
| `mp[].file` | `res_path` | required | - | The clip (res://...); a missing file is skipped. |
| `mp[].id` | `id` | - | - | Not read by the game (a note / leftover). |
| `mp[].voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `mp[].tags` | `string` | - | - | Not read by the game (a note / leftover). |
| `mp[].ja` | `string` | - | - | Not read by the game (a note / leftover). |
| `mp[].say` | `string` | - | - | Not read by the game (a note / leftover). |
| `mp[].en` | `string` | - | - | Not read by the game (a note / leftover). |
| `cv` | `array<object>` | `[]` | - | The crowd's clips: three voices hopping between crowds, one every 3-7 s each, heard close. |
| `cv[].file` | `res_path` | required | - | The clip; a missing file is skipped. |
| `cv[].id` | `id` | - | - | Not read by the game (a note / leftover). |
| `cv[].voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `cv[].tags` | `string` | - | - | Not read by the game (a note / leftover). |
| `cv[].ja` | `string` | - | - | Not read by the game (a note / leftover). |
| `cv[].say` | `string` | - | - | Not read by the game (a note / leftover). |
| `cv[].en` | `string` | - | - | Not read by the game (a note / leftover). |
| `kuze` | `object` | - | - | Not read by the game (a note / leftover): a note on Col. Kuze's briefing take. |
| `kuze.id` | `id` | - | - | Not read by the game (a note / leftover). |
| `kuze.speaker` | `id` | - | - | Not read by the game (a note / leftover). |
| `kuze.voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `kuze.file` | `res_path` | - | - | Not read by the game (a note / leftover). |
| `kuze.note` | `string` | - | - | Not read by the game (a note / leftover). |

<a id="voice-mute"></a>

### v4 voice mute: `data/voice_mute.json`

- **Path:** `data/voice_mute.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/voice_mute.gd:_load`

A switch: on, every voice not recorded on ElevenLabs v4 (data/voice_sheets.json) is silent in sorties and multiplayer missions; its subtitles still show. Story missions, training, tutorials and the intro keep every voice.

Notes:

- Read once a run. The game ships it true.

Example:

```json
{
  "enabled": false
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `enabled` | `bool` | `false` | - | true: mute the non-v4 voices in sorties. |

<a id="voice-sheets"></a>

### Voice sheets: `data/voice_sheets.json`

- **Path:** `data/voice_sheets.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/voice_mute.gd:_load`

The voice tools' record of each character's ElevenLabs voice. The game reads only which speakers are on eleven_v4, and only while data/voice_mute.json is enabled.

Notes:

- The tests (scripts/radio_gating_test.gd) read the raw file too.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `sheets` | `object` | - | - | One sheet per character or pool voice. |
| `sheets.<sheet>` | `object` | - | - | A sheet: a radio speaker's id, or pool:&lt;voice key> for generated pilots with that voice. |
| `sheets.<sheet>.settings` | `object` | - | - | Recording settings. |
| `sheets.<sheet>.settings.model` | `string` | `""` | - | eleven_v4 keeps these speakers heard under the mute. |
| `sheets.<sheet>.speakers` | `array<string>` | `[]` | - | The radio speaker ids this sheet voices. |
| `sheets.<sheet>.settings.similarity_boost` | `number` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.settings.stability_default` | `number` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.settings.stability` | `object` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.settings.stability.<tier>` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.character` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.kind` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.exclusive` | `bool` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.descriptor` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.descriptor_test` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.about` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.refs` | `array<any>` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.recast` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.performance` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.gender` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.tag_ban` | `object` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.tag_ban.<tag>` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.tag_ban_doc` | `string` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.fingerprint` | `object` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.fingerprint.<domain>` | `any` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.leeway` | `object` | - | - | Not read by the game (a note / leftover). |
| `sheets.<sheet>.leeway.<key>` | `any` | - | - | Not read by the game (a note / leftover). |
| `tiers` | `object` | - | - | Not read by the game (a note / leftover): the voice tools' intensity tiers. |
| `tiers._<comment>` | `any` | - | - | A comment: not read. |
| `tiers.<key>` | `any` | - | - | Not read by the game (a note / leftover). |

## Story and characters

<a id="characters"></a>

### Named characters (lounge chat): `data/characters.json`

- **Path:** `data/characters.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/char_chat.gd:data`, `scripts/char_chat.gd:open`, `scripts/char_chat.gd:_build`, `scripts/char_chat.gd:system_prompt`, `scripts/char_chat.gd:_canned`, `scripts/pilots.gd:served_identities`, `scripts/tsf_net.gd:_roster_entries`, `scripts/char_dossier.gd:gen_prompt`, `scripts/char_memory.gd:_name_of`, `scripts/iso_intro.gd:_say_line`, `scripts/iso_roster.gd:talk`, `scripts/lounge_roster.gd:_talk`, `scripts/lounge_romance.gd:_approach_lines`, `scripts/keepsake_photo.gd:grant`, `scripts/custom_pilots.gd:who_block`

The named cast you talk to with E: their PROFILE card, portrait, greetings, lines without AI chat and their part of the AI chat prompt, plus the prompt texts every character shares.

Notes:

- Who stands where is code, so a new id is never talked to; its name and callsign are still barred for new pilots (Pilots.served_identities).
- The lounge's Hotaru Flight and intro cast say their own coded line on E and open this window only when their id is in the file (CharChat.has_character); a character opened by id but missing here gets a stub (the id in capitals, a generic persona, '...').
- A greeting or canned line naming a fallen Zero wing pilot is dropped; lines about the sortie (briefing, today, patrol...) are rationed while no sortie is primed (CharChat.IMMINENT).
- Zero wing's greetings give way to their romance greetings (data/romance.json) and to mood lines while they grieve. A custom pilot with a background replaces persona, knows_flown, voice card and dossier.
- The chat prompt is kept under 40,000 characters (memory notes give way first) and a host's relay refuses one over 48,000 (AiShare.MAX_SYSTEM): keep the shared texts short.
- Patch: characters is a map by id, so {"characters": {"`<id>`": {...}}} merges key by key; greet, canned and other lists are replaced whole.
- In the multiplayer key (not LOCAL_ONLY), although it only changes this machine's chat.
- Dev tools read it raw: tools/gen_dossiers.py, tools/localisation/make_template.py.

Example:

```json
{
  "characters": {
    "kagari": {
      "greet": [
        "{you}. Sit down a minute, you look tired."
      ]
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `world` | `string` | `""` | - | The setting, first in every character's AI chat prompt (and the dossier prompt's {{WORLD}}). |
| `primer` | `string` | `""` | - | What everyone in 1998 knows, in every chat prompt (and {{PRIMER}}). |
| `lounge_talk` | `string` | `""` | - | What people talk about between sorties, in every chat prompt. |
| `conversation` | `string` | `""` | - | How to answer (the reply policy), in every chat prompt. |
| `rules` | `string` | `""` | - | The rules every character keeps, last in every chat prompt. |
| `characters` | `object` | `{}` | - | The named characters, by id. |
| `characters.<id>` | `object` | - | one of `kurenai`, `yashiro`, `kagari`, `tsukikage`, `hayabusa`, `s1`, `s2`, `s3`, `s4`, `s5`, `s6`, `s7`, `s8`, `shirasagi`, `kogarashi`, `ibuki`, `shigure` | One character; only these ids are placed in the game to talk to. |
| `characters.<id>.greet` | `array<string>` | - | - | Opening lines, one at random, '[mood] ' first allowed, {you} = your callsign (none: the canned lines). |
| `characters.<id>.canned` | `array<string>` | `["..."]` | - | Lines said without AI chat or when a call fails, one at random; keep at least one. |
| `characters.<id>.persona` | `string` | `""` | - | Who they are: their own part of the chat prompt; '(You are N years old.)' first gives their age. |
| `characters.<id>.knows_flown` | `string` | - | - | Added to their prompt once FIREFLIES has been flown on this base. |
| `characters.<id>.sheet` | `object` | `{}` | - | Their PROFILE card, name plate and portrait. |
| `characters.<id>.sheet.name` | `string` | - | - | Name on the plate and PROFILE (default: the id in capitals); barred for new pilots. |
| `characters.<id>.sheet.rank` | `string` | `""` | - | Rank on PROFILE. |
| `characters.<id>.sheet.callsign` | `string` | `""` | - | Callsign on PROFILE (ZERO-n shows as 0n); barred for new pilots. |
| `characters.<id>.sheet.portrait` | `string` | `""` | - | Portrait id: `assets/portraits/<id>.png` and `<id>_talk.png` (empty: their look, else their chibi). |
| `characters.<id>.sheet.accent` | `color` | - | - | Colour of their name, frame and lines (none: look.suit lightened, else amber). |
| `characters.<id>.sheet.unit` | `string` | `""` | - | Unit line on PROFILE. |
| `characters.<id>.sheet.bio` | `string` | `""` | - | Short bio on PROFILE and in their TSF-NET personnel file. |
| `characters.<id>.sheet.stats` | `object` | `{}` | - | Label and value pairs on PROFILE, in order. |
| `characters.<id>.sheet.stats.<label>` | `string` | - | - | One stat (AGE, ROLE...); AGE, SORTIES and KILLS also feed a custom pilot's chat block. |
| `characters.<id>.sheet.look` | `object` | - | - | A pilot look drawn as their portrait when there's no portrait id. |
| `characters.<id>.sheet.look.body` | `string` | `"female"` | one of `male`, `female` | Body. |
| `characters.<id>.sheet.look.head` | `string` | `"human"` | - | Head kind. |
| `characters.<id>.sheet.look.portrait` | `string` | `""` | - | Their own layered bust: `assets/portraits/pilot/<id>.png`. |
| `characters.<id>.sheet.look.hair_style` | `int` | `0` | 0 to 4 | Hair style. |
| `characters.<id>.sheet.look.hair` | `color` | - | - | Hair colour. |
| `characters.<id>.sheet.look.eyes` | `color` | - | - | Eye colour. |
| `characters.<id>.sheet.look.skin` | `int` | `1` | 0 to 3 | Skin tone. |
| `characters.<id>.sheet.look.suit` | `color` | - | - | Suit trim colour; lightened, their accent when none is set. |
| `characters.<id>.sheet.progress` | `string` | - | - | Text after their pilot class on PROFILE. |

<a id="chat-context"></a>

### Chat context: voices, homes, news, topic hooks: `data/chat_context.json`

- **Path:** `data/chat_context.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/chat_hooks.gd:data`, `scripts/chat_hooks.gd:voice_block`, `scripts/chat_hooks.gd:home_of`, `scripts/chat_hooks.gd:home_block`, `scripts/chat_hooks.gd:time_line`, `scripts/chat_hooks.gd:candidates`, `scripts/char_chat.gd:_news_line`, `scripts/char_chat.gd:ask_abouts`, `scripts/char_dossier.gd:gen_prompt`

What the AI chat prompt is given on each reply: voice cards per character or temper, generated pilots' home towns, the war news, topic hooks about the lounge, the base, their machine and their mood, and a time-of-day line. Homes and news also give the ASK ABOUT answers without AI chat.

Notes:

- Each reply offers up to 4 hooks, at most one per category (room, base, machine, mood, romance, home, news, sortie, loss), weighted (ChatHooks.WEIGHT) and away from recent ones. Voices, homes and hooks need AI chat; without it, homes and news only give ASK ABOUT answers.
- The hook id peepmaster_coin is weighted half, and a reply may name the PEEPMASTER / COFEFE vending machine only when that hook was offered (ChatHooks.check).
- The named cast other than Kurenai and Zero wing have no voice card or home: their persona carries it. A custom pilot with a background has neither.
- Keep at least one home whose region doesn't contain 'household', or a generated pilot from Japan breaks the chat (a division by zero in ChatHooks.home_of).
- room, base, machine, mood and romance are lists of records with an id: __merge_by_id works. homes and news have no id, so a patch replaces the whole list.
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "room": {
    "__merge_by_id": [
      {
        "id": "radio_static",
        "text": "{ally} is fiddling with the lounge radio again.",
        "why": "it's annoying, or funny"
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `voices` | `object` | `{}` | - | Voice cards (HOW YOU TALK) for the chat prompt. |
| `voices.<who>` | `object` | - | one of `kurenai`, `kagari`, `tsukikage`, `hayabusa`, `hothead`, `steady`, `joker`, `nervous`, `grim` | Kurenai and Zero wing by id, generated pilots by temper; nobody else gets one. |
| `voices.<who>.speech` | `array<string>` | `[]` | - | Speech habits, one bullet each. |
| `voices.<who>.notices` | `array<string>` | `[]` | - | What they notice first (joined, lower case). |
| `homes` | `array<object>` | `[]` | - | Home towns in Japan; a generated pilot from Japan gets one, seeded from their id. |
| `homes[].town` | `string` | required | - | Town (the part before a comma is its short name). |
| `homes[].region` | `string` | required | - | Region; one containing 'household' is never picked. |
| `homes[].status` | `string` | required | - | What has become of it (evacuated...). |
| `homes[].family` | `array<string>` | `[]` | - | Family facts; ASK ABOUT family uses the first not starting 'you'. |
| `homes[].memory` | `string` | `""` | - | A memory of home. |
| `homes_abroad` | `object` | `{}` | - | One home per foreign origin. |
| `homes_abroad.<origin>` | `object` | - | one of `kr`, `sa`, `sea`, `ee`, `we`, `af`, `pl` | The home of every generated pilot of that origin (data/pilot_pool.json). |
| `homes_abroad.<origin>.town` | `string` | required | - | Town (before a comma: its short name). |
| `homes_abroad.<origin>.region` | `string` | required | - | Region. |
| `homes_abroad.<origin>.status` | `string` | required | - | What has become of it. |
| `homes_abroad.<origin>.family` | `array<string>` | `[]` | - | Family facts. |
| `homes_abroad.<origin>.memory` | `string` | `""` | - | A memory of home. |
| `news` | `array<object>` | `[]` | - | War news: topic hooks and the ASK ABOUT news answer. |
| `news[].text` | `string` | required | - | The news. |
| `news[].source` | `string` | `"radio"` | one of `radio`, `newspaper`, `rumour`, `official notice`, `letter` | Where it's from (another word reads as the radio in the answer). |
| `news[].trust` | `string` | `"official"` | - | How far to believe it, shown with the hook. |
| `room` | `array<object>` | `[]` | - | Hooks about the lounge around them. |
| `room[].id` | `string` | `""` | - | Hook id (recent ones are avoided; peepmaster_coin see notes). |
| `room[].text` | `string` | `""` | - | The hook; {ally} = a living roster pilot (skipped when there's none). |
| `room[].why` | `string` | `""` | - | Why they might bring it up. |
| `base` | `array<object>` | `[]` | - | Hooks about base life. |
| `base[].id` | `string` | `""` | - | Hook id. |
| `base[].text` | `string` | `""` | - | The hook ({ally}). |
| `base[].why` | `string` | `""` | - | Why they might bring it up. |
| `machine` | `array<object>` | `[]` | - | Hooks about their TSF and the machines about the base. |
| `machine[].id` | `string` | `""` | - | Hook id. |
| `machine[].text` | `string` | `""` | - | The hook ({ally}). |
| `machine[].why` | `string` | `""` | - | Why they might bring it up. |
| `mood` | `array<object>` | `[]` | - | Small personal hooks (sleep, a letter...). |
| `mood[].id` | `string` | `""` | - | Hook id. |
| `mood[].text` | `string` | `""` | - | The hook ({ally}). |
| `mood[].why` | `string` | `""` | - | Why they might bring it up. |
| `romance` | `array<object>` | `[]` | - | Hooks offered only while you're dating them. |
| `romance[].id` | `string` | required | - | Hook id. |
| `romance[].text` | `string` | required | - | The hook (no {ally}). |
| `romance[].why` | `string` | `""` | - | Why they might bring it up. |
| `time` | `object` | `{}` | - | A line for the hour on this PC's clock. |
| `time.late` | `string` | `""` | - | 00:00 to 03:59. |
| `time.dawn` | `string` | `""` | - | 04:00 to 06:59. |
| `time.morning` | `string` | `""` | - | 07:00 to 10:59. |
| `time.afternoon` | `string` | `""` | - | 11:00 to 16:59. |
| `time.evening` | `string` | `""` | - | 17:00 to 20:59. |
| `time.night` | `string` | `""` | - | 21:00 to 23:59. |

<a id="chat-topics"></a>

### Chat quick topics: `data/chat_topics.json`

- **Path:** `data/chat_topics.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/char_chat.gd:topics`, `scripts/char_chat.gd:topic_says`, `scripts/char_chat.gd:_topic_of`, `scripts/char_chat.gd:_topic_answer`

The TALK buttons in a datable pilot's chat (Zero wing's three and the generated pilots), picked by where you stand with them, and their answers without AI chat. With AI chat a topic is just what you say.

Notes:

- Only datable pilots get these; everyone else gets three fixed quick lines (CharChat.QUICK, code).
- No answer for where you stand: their usual canned line.
- topics is a list of records with an id: a patch's __merge_by_id changes, adds or removes one topic.
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "topics": {
    "__merge_by_id": [
      {
        "id": "home",
        "say": "Where's home for you?"
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `topics` | `array<object>` | `[]` | - | The topics. |
| `topics[].id` | `string` | required | - | Unique id; a topic said this visit is dimmed and listed last. |
| `topics[].say` | `string` | required | - | The button, and what you say. |
| `topics[].groups` | `array<string>` | `[]` | one of `friend`, `together`, `ex` | Where you must stand for it to show (together = dating); a topic of one group is listed first. |
| `topics[].mood_first` | `bool` | `false` | - | Without AI chat, a pilot in a mood answers with a mood line instead. |
| `topics[].answers` | `object` | `{}` | - | Answers without AI chat, by where you stand. |
| `topics[].answers.<group>` | `object` | - | one of `friend`, `together`, `ex`, `all` | Answers for that standing; 'all' is tried after it. |
| `topics[].answers.<group>.<who>` | `array<array>` | - | one of `kagari`, `tsukikage`, `hayabusa`, `hothead`, `steady`, `joker`, `nervous`, `grim`, `any` | Variants for a Zero wing pilot by id, a generated pilot by temper, else 'any'; one at random. |
| `topics[].answers.<group>.<who>[]` | `array` | - | - | [0] mood (neutral happy shy sad annoyed surprised serious), [1] text ({you} {name} {they}... filled). |

<a id="cutscenes"></a>

### Cutscenes: `data/cutscenes/<id>.json`

- **Path:** `data/cutscenes/<id>.json`
- **Also:** `data/cutscenes/trailer_stills/<id>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/cutscene.gd:load_id`, `scripts/cutscene.gd:list`, `scripts/cutscene.gd:_from`, `scripts/cutscene.gd:pose_at`, `scripts/cutscene.gd:point`, `scripts/cutscene.gd:camera_at`, `scripts/cutscene_stage.gd:open`, `scripts/cutscene_stage.gd:_add_actor`, `scripts/cutscene_stage.gd:_events`, `scripts/cutscene_stage.gd:overlay_at`, `scripts/cutscene_panels.gd:_draw`, `scripts/stage_fireworks.gd:setup`, `scripts/cutscene_viewer.gd:_draw_over`, `scripts/lounge_amenities.gd:TvView._build_cutscene`, `scripts/lounge_amenities.gd:TvView._expand`
- **Docs:** `docs/cutscenes.md`

A cutscene as data: actors on keyframed paths, timed events and a camera track, played in the game's own world with its models, BETA, effects and sounds, plus a 2D layer of stills, dialogue and news graphics. The lounge TV plays the news (news_*), BWS World News (worldnews_*) and Frog Squad from these files; every top-level file is listed in DEVELOPER MENU > CUTSCENES.

Notes:

- Every reader goes through Mods.read_json, so patches work. The example is patches/&lt;mod id>/data/cutscenes/frog_squad_ep1_alt.json: actors have an id and merge by it; events and camera have none, so a patch replaces those lists whole.
- A new top-level `data/cutscenes/<id>.json` is listed in DEVELOPER MENU > CUTSCENES (the viewer's L list). An id starting news_ joins the lounge TV's TEITO NEWS channel, worldnews_ its BWS channel; FROG SQUAD plays only frog_squad_ep1_alt and frog_squad_ep1. No mission or story beat plays a cutscene.
- Subfolders aren't listed: `trailer_stills/<id>.json` load only with --cutscene=`trailer_stills/<id>` (tools/cutscene/render_trailer_stills.sh, the trailer's stills), so that family is dev only.
- Positions are scene-local [x, h, z] metres round origin, h above the ground (over the sea, above its surface); yaw in degrees, 0 facing -Z (north), + turning left.
- A point (camera at and look; an event's target, at, from, to) is an actor id (its middle, mid m up), a local [x, h, z], or {actor, offset, hull}; an unknown actor id is the scene's origin.
- Every record in keys, events, camera, flares, fireworks, fountains, confetti and dance needs its t. An a6 whose scene doesn't load, a fireworks kind other than peony, ring or willow, or a herd area given as a bare number breaks the scene.
- On-screen words (sub, card, say, face, fx text, lower, ticker, box label) go through Lang.t, so a language file can translate them.
- The lounge TV builds no props, shows the picture through its VHS or broadcast filter (tv_filter) and plays its channel's programmes in turn.
- Several files are written by tools: news_* (tools/news_segments.py), worldnews_* (tools/worldnews_segments.py), trailer_beachhead (tools/cutscene/gen_trailer.py), hive_footage (tools/cutscene/gen_hive_footage.py), trailer_stills/* (tools/cutscene/gen_trailer_stills.py); running the tool again overwrites hand edits.
- Not read by the game: news (a marker the news tools write), cockpit_spans and cut_t (hive_footage, for tools/cutscene/mix_hive_audio.py and record_hive_footage.sh), events' line (gen_hive_footage.py) and note.
- These files only change what this machine shows (the lounge TV, the viewer), yet as data/ files they count in the multiplayer key: a cutscene-only mod keeps its player out of unmodded games (a candidate for Mods.LOCAL_ONLY).
- The .md files in news/ and worldnews/ (script_v1.md, script_v2.md) are script drafts; nothing reads them.

> **TODO** (`actors[].look (outfit, hat and eyewear keys)`): In progress: Set4Figure.setup calls a new Set4Pilot.wear(look) (scripts/wardrobe_fit.gd dress, Set4Hat.wear / wear_eyes, look cos...), so pilot actors may take wardrobe keys; uncommitted (git diff scripts/set4_figure.gd scripts/set4_pilot.gd scripts/set4_hat.gd; scripts/wardrobe_fit.gd untracked).

Example:

```json
{
  "actors": {
    "__merge_by_id": [
      {
        "id": "ace",
        "livery": "RED ACE"
      }
    ]
  }
}
```

Top-level keys only. The full table (287 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#cutscenes).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `title` | `string` | - | - | Name shown in the viewer's list and title bar (default the file's id). |
| `about` | `string` | `""` | - | One line under the title in the viewer's list. |
| `zone` | `id` | `"asagiri"` | - | The map it's filmed on (`data/zones/<zone>.json`). |
| `heights` | `string` | `""` | one of `world` | world: every height in the file is a world height, not above the ground (a tunnel set). |
| `origin` | `array<number>` | `[0, 0]` | - | World [x, z] (m) that the scene's local [0, 0] sits on. |
| `length` | `number` | `10` | - | Its length (s). |
| `fps` | `int` | `30` | - | Frames a second for the viewer's timeline, frame steps and frame grabs. |
| `filter` | `string` | `"clean"` | one of `clean`, `vhs`, `gun_cam`, `broadcast` | The viewer's starting picture filter (V switches it); another value is clean. |
| `tv_filter` | `string` | `"vhs"` | one of `vhs`, `broadcast` | The lounge TV's look: vhs a played tape, broadcast an on-air show. |
| `tod` | `string` | `"day"` | one of `day`, `dusk`, `overcast`, `night` | Time of day: sky, sun and ambient light; another value is day. |
| `stamp` | `string` | `""` | - | VHS filter: the date stamp burnt into the picture. |
| `tape_clock` | `int` | `0` | - | VHS filter: seconds added to the tape counter. |
| `gun_cam_label` | `string` | `"GUN CAM"` | - | Gun camera filter: the label after REC. |
| `props` | `bool` | `true` | - | Build the zone's trees and buildings (slow to load; the lounge TV never does). |
| `studio` | `bool` | `false` | - | All 2D: no ground, no BETA meshes, no props, so it loads at once (the news). |
| `tracer_width` | `number` | `0.5` | - | Width of the tracer streaks (m). |
| `glow` | `number` | - | - | Bloom strength (bright things bleed light); no bloom when left out. |
| `cam_lamp_from` | `number` | - | - | From this time (s) a lamp shines from the camera (a shot from inside a machine). |
| `actors` | `array<object>` | `[]` | - | The machines, BETA, models and people in it. |
| `events` | `array<object>` | `[]` | - | Timed events, sorted by t (the file's order breaks ties). |
| `camera` | `array<object>` | `[]` | - | Camera keys, sorted by t; with none, a fixed view from [0, 30, 60] at the origin. |
| `set` | `array<object>` | `[]` | - | Game buildings placed by hand; built only when the zone's props aren't (props false, studio, the lounge TV). |
| `slabs` | `array<object>` | `[]` | - | Stage platforms: concrete blocks reaching 8 m into the ground. |
| `lights` | `array<object>` | `[]` | - | Point lights of the scene's own (a room's lamp, a TV's glow). |
| `flares` | `array<object>` | `[]` | - | Flares lobbed from a machine: they fall, then burn 18 s on the floor. |
| `fireworks` | `array<object>` | `[]` | - | Firework shells bursting in the sky. |
| `fountains` | `array<object>` | `[]` | - | Spark fountains (a stage's edge). |
| `confetti` | `array<object>` | `[]` | - | Confetti falling over an area. |
| `news` | `bool` | - | - | Not read by the game (a note / leftover). |
| `cockpit_spans` | `array<array>` | - | - | Not read by the game (a note / leftover). |
| `cut_t` | `number` | - | - | Not read by the game (a note / leftover). |

<a id="dossier-prompt"></a>

### Dossier writing prompt: `data/dossier_prompt.txt`

- **Path:** `data/dossier_prompt.txt`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/char_dossier.gd:gen_prompt`

The prompt the game sends to the AI to write a generated pilot's dossier, the first time you talk to them with AI chat on. Its {{KEY}} placeholders are filled from their card.

Notes:

- Each pilot's dossier is written once and kept in user://dossiers, so a changed prompt only reaches pilots without one yet. An empty file turns writing off.
- The filled prompt is cut to 12,000 characters (AiShare.MAX_DOSSIER); an answer under 400 characters is thrown away; up to 5,000 are used.
- Every {{KEY}} above is replaced wherever it appears; any other {{...}} is left as it is.
- Read raw with FileAccess: text, so replaced whole (patches are .json only). In the multiplayer key.
- tools/gen_dossiers.py fills the same template for the named cast (dev tool).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `{{AGE}}` | `string` | `""` | - | ', 22 years old in 1998 (born 1976; ...Kashgar...)', from the persona's '(You are N years old' or AGE; '' if unknown. |
| `{{WORLD}}` | `string` | `""` | - | data/characters.json world. |
| `{{PRIMER}}` | `string` | `""` | - | data/characters.json primer. |
| `{{NAME}}` | `string` | - | - | Their name (else callsign). |
| `{{SHEET}}` | `string` | - | - | Their card: rank, name, callsign, bio and stats. |
| `{{PERSONA}}` | `string` | `""` | - | Their persona. |
| `{{VOICE}}` | `string` | `""` | - | Their voice card (chat_context.json voices). |
| `{{HOME}}` | `string` | `""` | - | Their home (chat_context.json homes). |

<a id="dossiers"></a>

### Character dossiers: `data/dossiers/<id>.txt`

- **Path:** `data/dossiers/<id>.txt`
- **Status:** content
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/char_dossier.gd:text`, `scripts/char_dossier.gd:prompt_block`

A named character's private dossier (background, family, how they think, habits...), put into their AI chat prompt after the persona. `<id>` is the data/characters.json id (kurenai, kagari, s1...).

Notes:

- Plain text, trimmed and cut to its first 5,000 characters (CharDossier.MAX_CHARS). Used only with AI chat on.
- A new file for any characters.json id is used (the intro's cadets shirasagi, kogarashi, ibuki and shigure have none); a missing one is simply left out, and the game never writes one for the named cast.
- Left out for a character played by a custom pilot with a background.
- Generated pilots' dossiers are written by the game to `user://dossiers/gen_<id>.txt` from data/dossier_prompt.txt, never read from data/dossiers.
- Read raw with FileAccess: text, so replaced whole (patches are .json only). In the multiplayer key.
- Written by tools/gen_dossiers.py (dev tool) from data/dossier_prompt.txt.

Not JSON: no keys (text).

<a id="intro-scenes"></a>

### Intro talks: `data/intro/<scene>.json`

- **Path:** `data/intro/<scene>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/story_dialogue.gd:load_scene`, `scripts/story_dialogue.gd:start`, `scripts/story_dialogue.gd:_next`, `scripts/intro.gd:_talk`, `scripts/room3d.gd:_start_scene`, `scripts/iso_intro.gd:_lines`, `scripts/iso_intro.gd:_conv`, `scripts/iso_intro.gd:_tell`, `scripts/iso_intro.gd:_podium`, `scripts/iso_intro.gd:_say_line`, `scripts/iso_intro.gd:_walk_talk`, `scripts/char_chat.gd:story`

The intro's scripted talks: who says what, the player's choices and what follows each. The old intro (scripts/intro.gd) shows them in a visual-novel box; the new one (scripts/iso_intro.gd, the i2_* files) in the chat window, as spoken briefings or walk-and-talk lines.

Notes:

- Not speakers.json, class_quiz.json or i2_quiz.json: they have their own entries (intro-speakers, intro-quiz).
- Scenes are loaded by name from the intro scripts: a new file is never played; a patch changes a scene's lines.
- i2_* talks: 'who' must be a data/characters.json character (name, portrait, accent from there); the place picture `assets/intro/scenes/<place>_<who>.png` is added by code.
- Choices nest one level (an answer's 'then' holds plain lines).
- Single-player, but in the multiplayer key like every data/ file.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `speakers` | `object` | `{}` | - | This scene's own speakers, added to data/intro/speakers.json's (the old intro only). |
| `speakers.<who>` | `object` | - | - | One speaker. |
| `speakers.<who>.name` | `string` | required | - | Name plate. |
| `speakers.<who>.portrait` | `string` | required | - | Portrait `assets/portraits/<portrait>.png`. |
| `speakers.<who>.accent` | `color` | `"#ffffff"` | - | Name plate colour. |
| `lines` | `array<object>` | required | - | The talk, in order. |
| `lines[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `lines[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `lines[].ja` | `string` | `""` | - | Japanese line under it. |
| `lines[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `lines[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `lines[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].slide` | `string` | - | one of `teams`, `range`, `fits` | The briefing room wall's slide while this line is said (i2_brief). |
| `lines[].choice` | `array<object>` | - | - | The player's answers (buttons); the picked one's 'then' lines play next. |
| `lines[].choice[].en` | `string` | required | - | The answer's text. |
| `lines[].choice[].ja` | `string` | - | - | Not read by the game (a note / leftover): the answer's Japanese. |
| `lines[].choice[].vo` | `string` | `""` | - | New intro: the answer said aloud, `audio/intro/<vo>_`&lt;player voice>.ogg. |
| `lines[].choice[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].choice[].then` | `array<object>` | `[]` | - | Lines played after picking it (same keys as lines[]). |
| `lines[].choice[].then[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `lines[].choice[].then[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `lines[].choice[].then[].ja` | `string` | `""` | - | Japanese line under it. |
| `lines[].choice[].then[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `lines[].choice[].then[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `lines[].choice[].then[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].choice[].then[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].choice[].then[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `lines[].choice[].then[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions` | `any` | - | - | Only in class_quiz.json / i2_quiz.json: see their own entry (intro-quiz). |
| `close` | `any` | - | - | Only in class_quiz.json: see its own entry (intro-quiz). |

<a id="intro-quiz"></a>

### Intro class quiz: `data/intro/class_quiz.json`

- **Path:** `data/intro/class_quiz.json`
- **Also:** `data/intro/i2_quiz.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/intro.gd:_quiz`, `scripts/iso_intro.gd:_quiz`

Lt. Yashiro's class quiz in the intro: each question's lines, the answers (one right), and her reply to a right or wrong answer. The score only picks the closing talk.

Notes:

- class_quiz.json: the old intro (intro.gd); i2_quiz.json: the new intro (iso_intro.gd), whose 'who' are data/characters.json ids.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `speakers` | `object` | required | - | class_quiz.json: the talk's own speakers (as a scene's); i2_quiz.json: not read. |
| `speakers.<who>` | `object` | - | - | One speaker (name, portrait, accent as in a scene). |
| `speakers.<who>.name` | `string` | - | - | Name plate. |
| `speakers.<who>.portrait` | `string` | - | - | Portrait name. |
| `speakers.<who>.accent` | `color` | `"#ffffff"` | - | Name plate colour. |
| `questions` | `array<object>` | required | - | The questions, in order. |
| `questions[].ask` | `array<object>` | required | - | Lines asking it (scene line keys). |
| `questions[].ask[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `questions[].ask[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `questions[].ask[].ja` | `string` | `""` | - | Japanese line under it. |
| `questions[].ask[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `questions[].ask[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `questions[].ask[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].ask[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].ask[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].ask[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].options` | `array<object>` | required | - | The answers offered. |
| `questions[].options[].en` | `string` | required | - | Answer text. |
| `questions[].options[].ja` | `string` | `""` | - | Answer's Japanese (old intro). |
| `questions[].options[].ok` | `bool` | `false` | - | The right answer (one per question): counts toward the score. |
| `questions[].right` | `array<object>` | required | - | Lines after a right answer. |
| `questions[].right[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `questions[].right[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `questions[].right[].ja` | `string` | `""` | - | Japanese line under it. |
| `questions[].right[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `questions[].right[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `questions[].right[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].right[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].right[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].right[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].wrong` | `array<object>` | required | - | Lines after a wrong one (never a game over). |
| `questions[].wrong[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `questions[].wrong[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `questions[].wrong[].ja` | `string` | `""` | - | Japanese line under it. |
| `questions[].wrong[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `questions[].wrong[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `questions[].wrong[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].wrong[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].wrong[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `questions[].wrong[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `close` | `array<object>` | - | - | class_quiz.json: closing lines after the last question (needed there); i2_quiz.json: not read. |
| `close[].who` | `id` | - | - | Who speaks: a speakers id (the old intro) or a data/characters.json id (the new intro's i2_* talks). |
| `close[].en` | `string` | - | - | English text ({callsign}, {surname}, {sib}, {sibname}, {onee}, {room} filled in). |
| `close[].ja` | `string` | `""` | - | Japanese line under it. |
| `close[].vo` | `string` | `""` | - | Voice clip `audio/intro/<vo>.ogg` (a ja with {onee_ja}: `<vo>_onee` / _onii). |
| `close[].stage` | `string` | - | - | A stage direction / narration instead of a spoken line. |
| `close[].say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `close[].v4_say` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `close[].v4_tag` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |
| `close[].tags` | `string` | - | - | Not read by the game (a note / leftover): the voice tools' recording direction. |

<a id="intro-speakers"></a>

### Intro speakers: `data/intro/speakers.json`

- **Path:** `data/intro/speakers.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/story_dialogue.gd:common`

The old intro's shared cast: name plate, portrait and accent colour for each speaker id a scene's lines use.

Notes:

- A 'who' with no speaker anywhere shows its id in capitals and no portrait.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `speakers` | `object` | required | - | Speakers by id. |
| `speakers.<who>` | `object` | - | - | One speaker (a scene's own speaker of the same id wins). |
| `speakers.<who>.name` | `string` | required | - | Name plate ({sibname} filled in). |
| `speakers.<who>.portrait` | `string` | required | - | Portrait `assets/portraits/<portrait>.png` ({sib} filled in). |
| `speakers.<who>.accent` | `color` | `"#ffffff"` | - | Name plate colour. |

<a id="kurenai-heart"></a>

### Kurenai's soft spot: `data/kurenai_heart.json`

- **Path:** `data/kurenai_heart.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/kurenai_heart.gd:data`, `scripts/kurenai_heart.gd:swoon`, `scripts/kurenai_heart.gd:prompt_block`

Captain Kurenai's scripted, flustered answers when you type Ace's line ('you can always count on me') to her, the heart points it earns, her memory notes, and what her chat prompt says about it.

Notes:

- The trigger phrase is code (KurenaiHeart.CATCH: 'always count on me', or いつでも頼って / 頼れ).
- An empty swoon list breaks her answer: keep at least one line in each.
- List tiers from low to high. The heart count is kept in your pilot's save (kurenai_heart).
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "heart_again": 2
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `heart_first` | `int` | `3` | - | Heart points the first time. |
| `heart_again` | `int` | `1` | - | Heart points each time after. |
| `swoon` | `object` | `{}` | - | Her answers, '[mood] text', one at random. |
| `swoon.first` | `array<string>` | `["[shy] ...That's Ace's line, pilot."]` | - | The first time. |
| `swoon.again` | `array<string>` | `["[shy] ...That's Ace's line, pilot."]` | - | The 2nd to 4th time. |
| `swoon.often` | `array<string>` | `["[shy] ...That's Ace's line, pilot."]` | - | From the 5th time on. |
| `note_first` | `string` | `"The pilot said Ace's line to you."` | - | Her memory note the first time (her chat remembers it). |
| `note_again` | `string` | `"The pilot said Ace's line to you."` | - | Her memory note each time after. |
| `prompt` | `string` | `""` | - | Her secret soft spot, in her chat prompt. |
| `prompt_said` | `string` | `""` | - | How often you've said it; must hold exactly one %d (the count). |
| `tiers` | `array<object>` | `[]` | - | Prompt lines by heart points; the last one in the list whose from is reached wins. |
| `tiers[].from` | `int` | required | - | Heart points from which it applies. |
| `tiers[].prompt` | `string` | required | - | The line for her prompt. |

<a id="lore"></a>

### Archive lore pages: `data/lore.json`

- **Path:** `data/lore.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/lobby_panels.gd:open_archive`, `scripts/lobby_panels.gd:archive_show`, `scripts/lecture_projector.gd:_lore_pages`, `scripts/lecture_projector.gd:show_lore`, `scripts/tsf_net.gd:_lore_entries`

The lore pages: the green-screen ARCHIVE, the lecture hall's screen and the MANUALS of the TSF-NET terminal. Category 0 is GENERAL LORE (the setting), 1 GAME LORE (how the game plays).

Notes:

- The ARCHIVE shows every category as a tab; the lecture hall's buttons show categories 0 and 1 only; TSF-NET's MANUALS pull pages by category index and title (terminal_lore.json from_lore), so a renamed page drops out there.
- A category with no pages breaks the ARCHIVE (a division by zero in LobbyPanels.archive_show); a file without 'categories' breaks it too.
- categories have an id, so a patch's __merge_by_id changes one category; its pages list is replaced whole.
- The lecture screen's page goes to the other players by index, which is why the file is in the multiplayer key.
- The file's own _doc names scripts/lore_terminal.gd, which no longer exists (now lobby_panels.gd, lecture_projector.gd, tsf_net.gd).

Example:

```json
{
  "categories": {
    "__merge_by_id": [
      {
        "id": "general",
        "title": "WORLD LORE"
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `categories` | `array<object>` | required | - | The categories, in order (0 general, 1 game). |
| `categories[].id` | `string` | - | - | Not read by the game (a note / leftover); a patch's __merge_by_id uses it. |
| `categories[].title` | `string` | required | - | Tab name in the ARCHIVE, and the lecture screen's caption. |
| `categories[].jp` | `string` | `""` | - | Japanese title beside it in the ARCHIVE. |
| `categories[].pages` | `array<object>` | required | - | The pages; at least one. |
| `categories[].pages[].title` | `string` | required | - | Page title; TSF-NET's MANUALS find pages by it and name the file from it. |
| `categories[].pages[].jp` | `string` | `""` | - | Japanese title. |
| `categories[].pages[].body` | `string` | required | - | The page text. |
| `categories[].pages[].graphic` | `string` | `""` | one of ``, `beta_sizes`, `timeline`, `hive`, `generations`, `laser_ceiling`, `laserjagd`, `laserjagd_doctrine`, `suit`, `factions`, `stance`, `hover`, `dashes`, `heat`, `weapons`, `chaff`, `last_resort`, `wing`, `flow`, `keyboard` | An infographic drawn by the game ('' none; an unknown one shows an empty panel). |

<a id="personas"></a>

### Story premade pilots: `data/personas.json`

- **Path:** `data/personas.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/story_core.gd:persona_of`, `scripts/pilots.gd:sync_stand_in`, `scripts/pilots.gd:flying_look`, `scripts/pilots.gd:flying_voice`, `scripts/pilots.gd:flying_callsign`, `scripts/hud.gd:_pilot_name`, `scripts/hud.gd:_roster_name`, `scripts/main_core.gd:my_livery`, `scripts/weapon_meshes.gd:player_type`, `scripts/main_debrief.gd:_face_desc`, `scripts/chibi_lobby.gd:kirishima_is_player`

Premade pilots a story mission is flown as (2nd Lt. Kirishima, Hotaru-4, in the prologue, Tutorial 2 and FIREFLIES): their name, callsign, look, radio voice and TSF while the mission runs. Your own pilot's record is untouched.

Notes:

- A mission's story block names one ('persona': 'kirishima' in prologue_01, tutorial_02 and story_01) or holds the record inline. A new id works only when a mission names it.
- The prologue's stand-in (a new campaign before FIREFLIES) is story_01's persona in the lounge: name, callsign, rank, look and TSF.
- Keep the look in step with Hotaru Flight's Kirishima in the lounge (scripts/lounge_cast.gd CAST s4, code).
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "kirishima": {
    "look": {
      "hair": "#1a1a1a"
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `<persona>` | `object` | - | - | One premade pilot, named by a mission's story 'persona'. |
| `<persona>.name` | `string` | `"PILOT"` | - | Name on the HUD and debrief; KIRISHIMA also hides the lounge's own Kirishima. |
| `<persona>.callsign` | `string` | `""` | - | Callsign while flying (radio, roster, the fallen list). |
| `<persona>.rank` | `string` | `"CADET"` | - | The prologue stand-in's rank in the lounge. |
| `<persona>.look` | `object` | `{}` | - | Their look while flying (figure, HUD portrait), as a created pilot's. |
| `<persona>.look.body` | `string` | `"female"` | one of `male`, `female` | Body. |
| `<persona>.look.head` | `string` | `"human"` | - | Head kind. |
| `<persona>.look.head_row` | `string` | `""` | - | A named character's own chibi head (s1-s8...). |
| `<persona>.look.portrait` | `string` | `""` | - | Their own layered bust: `assets/portraits/pilot/<id>.png`. |
| `<persona>.look.hair_style` | `int` | `0` | 0 to 4 | Hair style. |
| `<persona>.look.hair` | `color` | - | - | Hair colour. |
| `<persona>.look.eyes` | `color` | - | - | Eye colour. |
| `<persona>.look.skin` | `int` | `1` | 0 to 3 | Skin tone. |
| `<persona>.look.voice` | `string` | - | - | Radio voice id: `audio/radio/<line>_<voice>.wav` (none: a random player voice; the stand-in's h4). |
| `<persona>.look.suit` | `color` | - | - | Suit trim colour. |
| `<persona>.look.suit_base` | `color` | - | - | Their unit's suit colour. |
| `<persona>.look.plate` | `color` | - | - | Suit armour colour. |
| `<persona>.look.glow` | `color` | - | - | Suit glow colour. |
| `<persona>.look.officer` | `bool` | `false` | - | The officer's suit. |
| `<persona>.tsf` | `string` or `object` | - | - | Their TSF's paint and kit: a livery, or the name of one in the mission's story 'liveries' (unknown: your own). |
| `<persona>.portrait` | `string` | - | - | Their face in the debrief (none: drawn from their look). |
| `<persona>.voice` | `string` | - | - | Radio voice when look.voice is missing. |
| `<persona>.reserve` | `bool` | `false` | - | Internal (the arcade reserve pilot): leave it out. |
| `<persona>.full` | `string` | - | - | Not read by the game (a note / leftover). |
| `<persona>.about` | `string` | - | - | Not read by the game (a note / leftover). |
| `<persona>.rank_posthumous` | `string` | - | - | Not read by the game (a note / leftover). |

<a id="romance"></a>

### Romance: Zero wing's lines and the rules: `data/romance.json`

- **Path:** `data/romance.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/romance.gd:data`, `scripts/romance.gd:pairing_ok`, `scripts/romance.gd:lines`, `scripts/romance.gd:greet`, `scripts/romance.gd:choice_ask`, `scripts/romance.gd:gate`, `scripts/romance.gd:promise_block`, `scripts/romance.gd:breakup_wait`, `scripts/romance.gd:breakup_reaction`, `scripts/char_chat.gd:_build_choices`, `scripts/char_chat.gd:play_scene`, `scripts/char_chat.gd:ask_out`, `scripts/char_chat.gd:_on_ask`, `scripts/char_chat.gd:promise_out`, `scripts/char_chat.gd:confirm_breakup`, `scripts/char_chat.gd:_break_up`, `scripts/char_chat.gd:_reaction_lines`, `scripts/lounge_romance.gd:_open_answer`, `scripts/lounge_romance.gd:_open_close`, `scripts/lounge_romance.gd:_open_gift`

Dating: Kagari's, Tsukikage's and Hayabusa's own lines for every step, your lines and buttons, who may ask out whom, the sorties and dates each level needs, and how long a break-up keeps you from asking again. The buttons, narration, pairings and waits apply to generated pilots too.

Notes:

- Moods: neutral, happy, shy, sad, annoyed, surprised, serious. {you} = your callsign in her lines; {her} = a pilot's name in the narration.
- Zero wing always say they'll think about it, then yes; generated pilots' lines are data/romance_gen.json, but the buttons, narration, pairings, levels and break-up waits here apply to them too.
- The game's breakup_confirm and you_cooldown texts spell the waits out ('a sortie', 'three'): change them with breakup.you_wait / ask_again.
- The bed scene only has M-F and F-F versions (BedScene.pair_of): another allowed pair plays the M-F one.
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "levels": {
    "close": {
      "together": 2
    }
  },
  "breakup": {
    "ask_again": 5
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `ask` | `string` | `"Would you go out with me?"` | - | What you say with the ask-out button (typed words go as typed). |
| `choice_ask` | `string` | `"Ask her out"` | - | The ask-out button for Zero wing. |
| `choice_answer` | `string` | `"...And?"` | - | Your button at a scene's ['choice', ''] beat. |
| `you_pending` | `string` | `""` | - | Narration: you're waiting on another pilot's answer ({her} = that pilot). |
| `you_dating` | `string` | `""` | - | Narration: you're with someone else ({her} = them). |
| `you_cooldown` | `string` | `""` | - | Narration: you've only just ended one ({her}). |
| `ex_cooldown` | `string` | `""` | - | Narration: too soon to ask your ex again ({her}). |
| `choice_close` | `string` | `"I'm listening."` | - | Your button in the CLOSE scene. |
| `choice_keepsake` | `string` | `"Thank you."` | - | Your button in the keepsake photo scene. |
| `choice_promise` | `string` | `"Ask her to promise"` | - | The PROMISED ask button. |
| `promise_ask` | `string` | `"Will you promise yourself to me?"` | - | What you say with the promise button. |
| `promise_blocked` | `object` | `{}` | - | The greyed promise button's text, by reason. |
| `promise_blocked.grieving` | `string` | `""` | - | They're grieving. |
| `promise_blocked.wait` | `string` | `""` | - | They said not yet (ask after the next sortie together). |
| `choice_breakup` | `string` | `"We need to talk"` | - | The break-up button. |
| `breakup_confirm` | `string` | `"End it with {her}?"` | - | The are-you-sure narration ({her}). |
| `breakup_yes` | `string` | `"End it"` | - | Confirm button. |
| `breakup_no` | `string` | `"Never mind"` | - | Cancel button. |
| `breakup_say` | `string` | `"I think we should stop."` | - | What you say when you end it (typed words go as typed). |
| `pairings` | `object` | `{}` | - | Who may ask out whom. |
| `pairings._<comment>` | `any` | - | - | A comment: not read. |
| `pairings.allowed` | `array<array>` | `[["male", "female"], ["female", "male"], ["female", "fema...` | - | The allowed pairs; any other pair gets no ask-out button. |
| `pairings.allowed[]` | `array` | - | one of `male`, `female` | [0] your pilot's body, [1] theirs (Zero wing are female; an unknown body is always allowed). |
| `levels` | `object` | `{}` | - | What each step after the yes needs. |
| `levels._<comment>` | `any` | - | - | A comment: not read. |
| `levels.close` | `object` | `{}` | - | CLOSE: when they may bring it up themselves. |
| `levels.close.together` | `int` | `3` | - | Sorties flown together since the yes, both home. |
| `levels.close.dates` | `int` | `2` | - | Dates since the yes. |
| `levels.promised` | `object` | `{}` | - | PROMISED: when you may ask. |
| `levels.promised.together` | `int` | `6` | - | Sorties flown together since the yes, both home. |
| `levels.promised.dates` | `int` | `4` | - | Dates since the yes. |
| `levels.promised.crisis` | `bool` | `true` | - | Also needs a crisis come through together at CLOSE (you covered them, or a wingmate died). |
| `breakup` | `object` | `{}` | - | Waits after you end one. |
| `breakup._<comment>` | `any` | - | - | A comment: not read. |
| `breakup.you_wait` | `int` | `1` | - | Your sorties before you may ask anyone out. |
| `breakup.ask_again` | `int` | `3` | - | Your sorties before you may ask the same pilot again. |
| `characters` | `object` | `{}` | - | Zero wing's own lines. |
| `characters.<id>` | `object` | - | one of `kagari`, `tsukikage`, `hayabusa` | One of the three; other ids are never read. |
| `characters.<id>.consider` | `array<array>` | `[]` | - | Her reply when you ask: she'll think about it. |
| `characters.<id>.consider[]` | `array` | - | - | [0] mood, [1] text ({you} = your callsign). |
| `characters.<id>.busy_pending` | `array<array>` | `[]` | - | Her reply when someone else asked her first. |
| `characters.<id>.busy_pending[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.busy_dating` | `array<array>` | `[]` | - | Her reply when she's seeing someone else. |
| `characters.<id>.busy_dating[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.answer` | `array<array>` | `[]` | - | The scene when she comes over with her answer (always yes). |
| `characters.<id>.answer[]` | `array` | - | - | [0] mood, 'choice' (your choice_answer button) or 'you' (you say it), [1] text. |
| `characters.<id>.pending_greet` | `array<array>` | `[]` | - | Greetings while she thinks it over, one at random. |
| `characters.<id>.pending_greet[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.dating_greet` | `array<array>` | `[]` | - | Greetings while dating (and at a level without its own). |
| `characters.<id>.dating_greet[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.close_greet` | `array<array>` | `[]` | - | Greetings at CLOSE. |
| `characters.<id>.close_greet[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.promised_greet` | `array<array>` | `[]` | - | Greetings at PROMISED. |
| `characters.<id>.promised_greet[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.close` | `array<array>` | `[]` | - | Her scene bringing up CLOSE ('choice' = your choice_close button). |
| `characters.<id>.close[]` | `array` | - | - | [0] mood or 'choice', [1] text. |
| `characters.<id>.keepsake` | `array<array>` | - | - | Her scene giving you her photo at PROMISED ('choice' = choice_keepsake; none: a stock scene). |
| `characters.<id>.keepsake[]` | `array` | - | - | [0] mood or 'choice', [1] text. |
| `characters.<id>.promise_yes` | `array<array>` | `[]` | - | Her yes to your promise. |
| `characters.<id>.promise_yes[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.promise_not_yet` | `array<array>` | `[]` | - | Her not-yet (she's grieving). |
| `characters.<id>.promise_not_yet[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.breakup` | `array<array>` | `[]` | - | Her words when you end it, whatever her breakup_as. |
| `characters.<id>.breakup[]` | `array` | - | - | [0] mood, [1] text. |
| `characters.<id>.breakup_as` | `string` | `"hurt"` | one of `hurt`, `angry`, `quiet`, `saw_it_coming` | How she takes a break-up (kept in her memory for the chat). |

<a id="romance-gen"></a>

### Romance: generated pilots: `data/romance_gen.json`

- **Path:** `data/romance_gen.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/romance_gen.gd:data`, `scripts/romance_gen.gd:profile`, `scripts/romance_gen.gd:canned`, `scripts/romance_gen.gd:narr`, `scripts/romance_gen.gd:style_block`, `scripts/romance.gd:choice_ask`, `scripts/romance.gd:breakup_reaction`, `scripts/romance.gd:status`, `scripts/char_chat.gd:_on_ask`, `scripts/lounge_romance.gd:_open_answer`, `scripts/lounge_romance.gd:_open_close`, `scripts/lounge_romance.gd:_check_gen_partner`, `scripts/lounge_romance.gd:on_return`

Dating the generated recruits: how open each temper is and what it values, seeded heart traits, how each temper takes a break-up, status and narration lines, and the canned beats used without AI chat (with it, the AI writes the words for the outcome the game decided).

Notes:

- Occasions: consider, yes_now, decline, not_yet, busy_pending, busy_dating = their reply when asked; answer_lead, then your '...And?', then answer_yes or answer_no = the answer scene; pending_greet, dating_greet, close_greet, promised_greet = greetings (first beat only; close_ and promised_greet, not in the game's file, fall back to dating_greet); close, keepsake, promise_yes, promise_not_yet, `breakup_<reaction>` = stage 2+.
- Placeholders: {you} your callsign; {name} {NAME} {cs} the pilot's callsign; {they} {them} {their} {has} from their body (also Capitalised and UPPER forms).
- The game decides every outcome from these numbers, sorties together, your record and a seeded roll; the words never change it.
- Every reaction listed in breakup_as needs `outcomes.breakup_<reaction>` lines for that temper, else steady's are used.
- In the multiplayer key (not LOCAL_ONLY).

Example:

```json
{
  "temper": {
    "grim": {
      "open": 0.3
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `choice_ask` | `string` | `"Ask {them} out"` | - | The ask-out button for a generated pilot. |
| `narr` | `object` | `{}` | - | Narration and heart labels. |
| `narr.cooldown` | `string` | `""` | - | Why you can't ask them again yet ({n} sorties, {s} = plural s). |
| `narr.kia` | `string` | `""` | - | PERSONNEL notice when the pilot you were with dies. |
| `narr.status_word` | `string` | `""` | - | The lounge heart label's tag when your partner wants a word (CLOSE due; Zero wing too). |
| `narr.status_pending` | `string` | `""` | - | Lounge heart label while they think it over. |
| `narr.status_pending_short` | `string` | `""` | - | The same in their chat window. |
| `narr.status_answer` | `string` | `""` | - | Lounge heart label when they have an answer. |
| `narr.status_answer_short` | `string` | `""` | - | The same in their chat window. |
| `narr.gone` | `string` | - | - | Not read by the game (a note / leftover). |
| `narr.you_dating` | `string` | - | - | Not read by the game (a note / leftover): romance.json's you_dating is used. |
| `narr.you_pending` | `string` | - | - | Not read by the game (a note / leftover): romance.json's you_pending is used. |
| `temper` | `object` | `{}` | - | Each temper's take on romance. |
| `temper.<temper>` | `object` | - | one of `hothead`, `steady`, `joker`, `nervous`, `grim` | One temper (data/pilot_pool.json personalities); missing: open 0.4, values reliability. |
| `temper.<temper>.open` | `number` | `0.4` | - | Base openness: higher, more yeses. |
| `temper.<temper>.values` | `string` | `"reliability"` | one of `aggression`, `reliability`, `talk`, `protection`, `survival` | What wins them: your kill rate, coming home together, talking, covering them, or experience. |
| `temper.<temper>.flirt` | `string` | `""` | - | How they take flirting, in their chat prompt. |
| `traits` | `object` | `{}` | - | Heart traits; each pilot gets one, seeded by weight. |
| `traits.<trait>` | `object` | - | - | Any id; 'guarded' always saw a break-up coming and says no bluntly. |
| `traits.<trait>.w` | `number` | `1` | - | Weight in the pick. |
| `traits.<trait>.open` | `number` | `0` | - | Added to their openness. |
| `traits.<trait>.say` | `string` | `""` | - | How they are about romance, in their chat prompt. |
| `breakup_as` | `object` | `{}` | - | How each temper takes a break-up. |
| `breakup_as._<comment>` | `any` | - | - | A comment: not read. |
| `breakup_as.<temper>` | `array<string>` | `["hurt"]` | one of `hurt`, `angry`, `quiet`, `saw_it_coming` | The reactions for that temper; one, seeded per pilot. |
| `outcomes` | `object` | `{}` | - | Canned beats, used without AI chat or when its reply contradicts the outcome. |
| `outcomes.<outcome>` | `object` | - | one of `consider`, `yes_now`, `decline`, `not_yet`, `busy_pending`, `busy_dating`, `answer_lead`, `answer_yes`, `answer_no`, `pending_greet`, `dating_greet`, `close_greet`, `promised_greet`, `close`, `keepsake`, `promise_yes`, `promise_not_yet`, `breakup_hurt`, `breakup_angry`, `breakup_quiet`, `breakup_saw_it_coming` | One occasion (see notes). |
| `outcomes.<outcome>.<temper>` | `array<array>` | - | one of `hothead`, `steady`, `joker`, `nervous`, `grim` | Variants for that temper, one at random (missing: steady's). |
| `outcomes.<outcome>.<temper>[]` | `array<array>` | - | - | One variant: its beats in order. |
| `outcomes.<outcome>.<temper>[][]` | `array` | - | - | One beat: [0] mood or 'choice' (your button), [1] text. |

<a id="terminal-lore"></a>

### TSF-NET terminal documents: `data/terminal_lore.json`

- **Path:** `data/terminal_lore.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/tsf_net.gd:data`, `scripts/tsf_net.gd:entries`, `scripts/tsf_net.gd:folder_items`, `scripts/tsf_net.gd:_folder_def`, `scripts/tsf_net.gd:_find_entry`, `scripts/tsf_net.gd:_layout_doc`, `scripts/tsf_net.gd:_draw_doc`, `scripts/tsf_net.gd:_draw_fig`, `scripts/tsf_net.gd:_fig_spec`, `scripts/tsf_net.gd:_draw_roll`, `scripts/chibi_lobby.gd:_hall_test`

The base terminal's archive (TSF-NET): its folders and documents, with pictures, figures, field rows and rolls of honour. A mod can add folders and documents or change their words and pictures.

Notes:

- folders and entries are lists of records with an id: a patch's __merge_by_id adds, changes or removes one.
- Documents in the folder with id 'personnel' show as personnel files; a folder with roster true adds the living pilots (yours, those in data/characters.json, the roster's).
- Ids starting 'lore:' and 'per:' are made by the game (manual pages, pilots): don't use them.
- The --hall-test test (chibi_lobby.gd) reads the roll through Mods.read_json too.
- In the multiplayer key (not LOCAL_ONLY), although it only changes this machine's terminal.

Example:

```json
{
  "entries": {
    "__merge_by_id": [
      {
        "id": "mymod_memo",
        "folder": "base",
        "file": "MEMO.DOC",
        "title": "A NOTE ON THE MESS HALL",
        "class": "PUBLIC",
        "body": "First paragraph.\n\nSecond paragraph."
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `os` | `object` | - | - | Not read by the game (a note / leftover). |
| `os.name` | `string` | - | - | Not read by the game (a note / leftover). |
| `os.version` | `string` | - | - | Not read by the game (a note / leftover). |
| `os.host` | `string` | - | - | Not read by the game (a note / leftover). |
| `os.volume` | `string` | - | - | Not read by the game (a note / leftover). |
| `folders` | `array<object>` | `[]` | - | The archive's folders, in order. |
| `folders[].id` | `string` | required | - | Folder id the documents name; 'personnel' is also the icon bar's PERSONNEL button. |
| `folders[].name` | `string` | required | - | Folder name. |
| `folders[].jp` | `string` | `""` | - | Japanese name beside it. |
| `folders[].roster` | `bool` | `false` | - | Also lists the base's living pilots as personnel files. |
| `folders[].from_lore` | `array<object>` | `[]` | - | Pages pulled in from data/lore.json as MANUAL files. |
| `folders[].from_lore[].cat` | `int` | `0` | at least 0 | lore.json category index (0 general, 1 game). |
| `folders[].from_lore[].titles` | `array<string>` | `[]` | - | Only these page titles (empty: every page). |
| `entries` | `array<object>` | `[]` | - | The documents. |
| `entries[].id` | `string` | required | - | Unique id. |
| `entries[].folder` | `string` | `""` | - | The folder id it sits in (none or unknown: never listed). |
| `entries[].file` | `string` | required | - | Its 8.3 file name in the folder (a repeat gets a number). |
| `entries[].title` | `string` | required | - | Document title. |
| `entries[].jp` | `string` | `""` | - | Japanese title under it. |
| `entries[].class` | `string` | `"PUBLIC"` | one of `PUBLIC`, `RESTRICTED`, `CONFIDENTIAL`, `MANUAL`, `PERSONNEL` | Classification stamp and icon colour. |
| `entries[].source` | `string` | - | - | The header's source line (default: the folder's name). |
| `entries[].illus` | `object` | `{}` | - | The figure: a picture, else portraits or a look, else a spec plate, else a diagram; a graphic is drawn over it. |
| `entries[].illus.image` | `res_path` | - | - | A picture (res:// path). |
| `entries[].illus.region` | `array<number>` | - | - | [x, y, w, h] of the picture to use, in its pixels. |
| `entries[].illus.fit` | `string` | `"cover"` | one of `cover`, `contain` | Crop the picture to fill, or show it whole. |
| `entries[].illus.bg` | `color` | `"#202020"` | - | Backing colour behind a picture. |
| `entries[].illus.graphic` | `string` | - | one of `beta_sizes`, `timeline`, `hive`, `generations`, `laser_ceiling`, `laserjagd`, `laserjagd_doctrine`, `suit`, `factions`, `stance`, `hover`, `dashes`, `heat`, `weapons`, `chaff`, `last_resort`, `wing`, `flow`, `keyboard` | An infographic drawn by the game (as lore.json's). |
| `entries[].illus.portraits` | `array<string>` | - | - | Portraits side by side: `assets/portraits/<id>.png`. |
| `entries[].illus.look` | `object` | - | - | A pilot look drawn as a portrait. |
| `entries[].illus.spec` | `object` | - | - | A TSF spec plate (a blueprint outline and rows). |
| `entries[].illus.spec.gen` | `int` | `2` | 1 to 3 | Generation: 1 a bulkier outline, 3 a slimmer one. |
| `entries[].illus.spec.name` | `string` | `""` | - | The plate's title. |
| `entries[].illus.spec.rows` | `array<array>` | `[]` | - | Rows, each [0] label, [1] value. |
| `entries[].illus.diagram` | `string` | - | one of `valley`, `emblem` | A drawn diagram: valley, anything else the emblem. |
| `entries[].caption` | `string` | `""` | - | Caption under the figure. |
| `entries[].fields` | `array<array>` | `[]` | - | Data rows with dot leaders. |
| `entries[].fields[]` | `array` | - | - | [0] label, [1] value. |
| `entries[].body` | `string` | `""` | - | The text; a blank line starts a new paragraph. |
| `entries[].roll` | `array<array>` | `[]` | - | A roll of honour under the text. |
| `entries[].roll[]` | `array` | - | - | [0] rank, [1] name, [2] callsign (optional). |
| `entries[].after` | `string` | - | one of `fireflies` | Hidden until FIREFLIES has been flown on this base. |
| `entries[].before` | `object` | - | - | Any of the entry's keys, used in place of its own until FIREFLIES has been flown. |
| `entries[].before.body` | `string` | - | - | The text before FIREFLIES. |
| `entries[].before.caption` | `string` | - | - | The caption before FIREFLIES. |
| `entries[].before.illus` | `object` | - | - | The figure before FIREFLIES (replaces the whole illus). |
| `entries[].before.illus.image` | `res_path` | - | - | As illus.image. |
| `entries[].before.illus.fit` | `string` | `"cover"` | one of `cover`, `contain` | As illus.fit. |

## Lobby and wardrobe

<a id="lobby-hairstyles"></a>

### Pilot hairstyles: `data/hairstyles.json`

- **Path:** `data/hairstyles.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/set4_hair.gd:_load`
- **Docs:** `docs/MODDING.md#pilot-hairstyles`, `tools/modkit/README.txt 4b`

Hairstyles a mod adds to the pilot creator: each one GLB with the hair alone, which the game puts on the pilot in every outfit, or a folder with whole pilots.

Notes:

- Read once, through Mods.read_json: patch files and whole-file mods both work. A patch is the way: hairstyles of two mods add up.
- An entry with no usable name, body or like, or with neither model nor pilots, is left out; another wrong value is replaced by the game's. Each is named on the MODS page.
- Only changes how this machine draws the pilots, and is in Mods.LOCAL_ONLY: the mod still joins an unmodded host.
- Worn in every outfit, in the base, in a mission, on the comms and in the still portrait; under a hat the game's hat hair shows, as with every hairstyle, unless its "pilots" have one for it (`<prefix>cap.glb`).

Example:

```json
{
  "styles": {
    "mymod_hime": {
      "name": "Hime",
      "body": "female",
      "model": "res://assets/pilots/hair/mymod_hime.glb",
      "like": "medium",
      "color": "#1d1a20"
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `styles` | `object` | - | - | The mods' hairstyles by id. Start yours with your mod's id. Empty in the game. |
| `styles.<id>` | `object` | - | - | One hairstyle, listed after the game's own in the pilot creator's HAIR list. |
| `styles.<id>.name` | `string` | required | - | Its name in the HAIR list. |
| `styles.<id>.body` | `string` | required | one of `female`, `male` | Whose list it is in. |
| `styles.<id>.model` | `string` | - | - | res:// path of a GLB with the hair alone, in meshes named "hair.." (nothing else in it is used, and it needs no bones), made over the bald head of the casual pilot: assets/pilots/set4/apose_web_rigged.glb, a man's male_casual_rigged.glb. Needed unless there is "pilots". |
| `styles.<id>.pilots` | `string` | - | - | For hair that needs a head of its own: res:// path of a folder with whole pilots, each under the name of the game's file it stands in for (master_medium.glb, hsd_medium.glb, msf_medium.glb, fu_medium.glb for the "like" medium; a man's m_, mhs_, msm_, mu_). An outfit that isn't there takes "model", else the game's hairstyle "like". |
| `styles.<id>.like` | `string` | required | - | The game's hairstyle whose head it goes on, and the one that a player without the mod sees. Female: bob, ponytail, pigtails, medium, pixie, braid, twintails, topbun, spacebuns. Male: crewcut, spiky, medium, sidepart, slickback, messy. |
| `styles.<id>.color` | `color` | - | - | The hair's own colour in its texture. In this colour it shows as painted, in any other it is tinted. Left out: the colour of "like". |
| `styles.<id>.ears` | `array` | - | - | Only for hair made over another head than the game's: that head's left ear and right ear, as ear_l and ear_r in assets/wardrobe/eyes/face_points.json. |
| `styles.<id>.ears[]` | `array<number>` | - | - | [x, y, z], in metres. |
| `styles.<id>._<comment>` | `any` | - | - | A comment: not read. |
| `heads` | `object` | - | - | How the hair goes on each kind of body. It is laid from ear to ear, then sized and moved by this. For a mod with bodies of its own. |
| `heads.<prefix>` | `object` | - | - | By the start of the pilot's file name: hsd_, msf_, flightf_, fu_; mhs_, msm_, flightm_, mu_. One that isn't here (the casual master_ and m_) keeps the size and the place. |
| `heads.<prefix>.scale` | `number` | required | 0.1 to 10 | The size, 1 as it is from ear to ear. |
| `heads.<prefix>.move` | `array<number>` | required | - | [right-left, up, forward], in metres. |
| `heads.<prefix>.move[]` | `number` | - | - | One of the three. |

<a id="lobby-pilot-motion"></a>

### Pilot motion: from one clip to the next: `data/pilot_motion.json`

- **Path:** `data/pilot_motion.json`
- **Status:** mod
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/set4_motion.gd:_load`
- **Docs:** `docs/MODDING.md#pilot-motion`, `tools/modkit/README.txt 4b`

How a pilot in the base goes from one clip to the next: how long the blend is, where the new clip starts, how fast it plays, and the speeds she walks, jogs and sprints above.

Notes:

- Read once, through Mods.read_json: whole-file mods and patch files both work, and what a file leaves out is the game's.
- A value out of range goes to the nearest; one of the wrong kind, an unknown key or a clip no pack has is left out. Each is named on the MODS page.
- Only changes how this machine draws the pilots, and is in Mods.LOCAL_ONLY: the mod still joins an unmodded host.
- The base only: the pilots on foot in a mission have their own.

Example:

```json
{
  "clips": {
    "Walk": {
      "blend": 0.35,
      "from": {
        "Jog_Fwd": {
          "start": "step"
        }
      }
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `_<comment>` | `any` | - | - | A comment: not read. |
| `clips` | `object` | - | - | By the clip she goes to. |
| `clips.<clip>` | `object` | - | - | A clip by its name in the pack, written as here: Idle, Idle_Talking, Walk, Jog_Fwd, Sprint (Shift), Sitting_Idle, Sitting_Talking, or one a routine plays (Interact, ual2/Idle_FoldArms). "*": every clip. The nearest row that has a value gives it: the clip's "from", the clip, "*"'s "from", "*". |
| `clips.<clip>.blend` | `number` | `0.2` | 0 to 3 | s the old clip takes to go over into the new one. Into and out of a chair is always at once. |
| `clips.<clip>.start` | `number` or `string` | `0` | 0 to 1 | Where the new clip starts, as a part of it (0: its first frame); or "step", for Walk, Jog_Fwd and Sprint: at the point of the step she's in, so the legs go on from where they were (from any other clip: the first frame). |
| `clips.<clip>.speed` | `number` | `1` | 0.1 to 4 | How fast the clip plays (1: as made). The pilot crosses the room at the same speed. |
| `clips.<clip>.above` | `number` | - | 0 to 5 | Walk, Jog_Fwd and Sprint only: she does it above this speed (the game's: 0.05, 0.62, 1.15). Standing is 0, a walk 0.55, a run 1, Shift 1.3. |
| `clips.<clip>.from` | `object` | - | - | The same values for one clip she comes from, by its name. |
| `clips.<clip>.from.<clip>` | `object` | - | - | One pair: blend, start and speed. |
| `clips.<clip>.from.<clip>.blend` | `number` | - | 0 to 3 | As `clips.<clip>.blend`, for this pair. |
| `clips.<clip>.from.<clip>.start` | `number` or `string` | - | 0 to 1 | As `clips.<clip>.start`, for this pair. |
| `clips.<clip>.from.<clip>.speed` | `number` | - | 0.1 to 4 | As `clips.<clip>.speed`, for this pair. |

<a id="lobby-prop-holds"></a>

### Prop holds (a pilot's hand props): `data/prop_holds.json`

- **Path:** `data/prop_holds.json`
- **Status:** tool
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/set4_hold.gd:_saved_hold`, `scripts/clothing_studio.gd:_holds`
- **Docs:** `docs/MODDING.md#making-a-mod-in-the-game`, `tools/modkit/README.txt 5`

How a pilot holds a cigarette, cigar, can or coffee mug about the base: the prop's place and turn on the hand bone. Written by the CLOTHING STUDIO's SAVE HOLD and SAVE TO `<NAME>` MOD.

Notes:

- Only changes how this machine draws hand props, and is in Mods.LOCAL_ONLY: a CLOTHING STUDIO mod still joins an unmodded host.
- In an exported build SAVE HOLD writes user://clothing_studio/prop_holds.json (only the studio reads it back); SAVE TO `<NAME>` MOD writes the merged file, those own holds included.
- The 'packet' hand item has no model, so no hold.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<prop> @ <rig>` | `object` | - | - | One hold. The key is '&lt;prop model> @ &lt;rig file>' (e.g. 'cigar @ apose_web_rigged.glb'). A body with no hold of its own uses the same prop's hold from any rig. |
| `<prop> @ <rig>.prop` | `string` | required | one of `cigarette`, `cigar`, `croaka_can`, `coffee_mug` | The prop model. |
| `<prop> @ <rig>.model` | `string` | - | one of `apose_web_rigged.glb`, `hardsuit_hd_rigged.glb`, `female_uniform_rigged.glb`, `male_casual_rigged.glb`, `male_hardsuit_rigged.glb`, `male_uniform_rigged.glb` | The rig file it was set on (the studio's MODEL). |
| `<prop> @ <rig>.hand` | `string` | required | one of `hand_r`, `hand_l` | The hand bone. The lobby only uses 'hand_r' holds; a left-hand hold shows only in the studio. |
| `<prop> @ <rig>.pos_cm` | `array<number>` | required | - | [x, y, z] cm off the hand bone, in its own axes. |
| `<prop> @ <rig>.pos_cm[]` | `number` | - | - | cm. |
| `<prop> @ <rig>.rot_deg` | `array<number>` | required | - | [x, y, z] turn off the hand bone, degrees. |
| `<prop> @ <rig>.rot_deg[]` | `number` | - | - | Degrees. |
| `<prop> @ <rig>.anim` | `string` | - | - | Not read by the game (a note): the studio clip it was set in. |
| `<prop> @ <rig>.pose` | `object` | - | - | Not read by the game (a note): the studio POSE's bone turns when it was set. |
| `<prop> @ <rig>.pose.<bone>` | `array<number>` | - | - | Not read by the game (a note): [x, y, z] degrees. |
| `<prop> @ <rig>.pose.<bone>[]` | `number` | - | - | Not read by the game (a note). |
| `<prop> @ <rig>.saved` | `string` | - | - | Not read by the game (a note): when it was saved. |
| `<prop> @ <rig>.idle_rot_deg` | `array<number>` | - | - | Not read by the game (a note / leftover). |
| `<prop> @ <rig>.idle_rot_deg[]` | `number` | - | - | Not read by the game (a note / leftover). |

<a id="lobby-bedroom-catalog"></a>

### Bedroom catalogue (COMMISSARY furniture and posters): `data/bedroom_catalog.json`

- **Path:** `data/bedroom_catalog.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/iso_quarters.gd:_ready`, `scripts/commissary_gear.gd:listing`, `scripts/sortie_payout.gd:pay`, `scripts/lounge_bedroom.gd:_init`, `scripts/room3d.gd`, `scripts/rooms_world.gd:_bedroom_furniture`, `scripts/bedroom.gd:_ready`

Everything for a pilot's room: the furniture, rugs and posters the COMMISSARY sells, their prices, what a new room owns, the W.E.E.V. scooter and the starting commissary credits. A price or a name changes the shop at once; start_credits and 'default' only reach a bedroom save made after the change.

Notes:

- Every game reader uses Mods.read_json; tools/sortie/grade_roll_test.gd (a test) reads it raw.
- The iso quarters (the current base) use: furniture (name, price, default, note, use), posters (name, price, default, note), equipment.weev, start_credits. The rest is for the old lounge bedroom (lounge_bedroom.gd), the obsolete 3D bedroom (bedroom.gd) and the intro's bedroom (room3d.gd / rooms_world.gd).
- A new furniture id is only sold if its model `res://assets/lounge/bedroom/items/<id>.glb` exists; a new poster needs `assets/lounge/hub_bedroom/posters/<id>.png`.
- The save (user://bedroom.json: credits, owned ids, layout) is made once from this file.

Example:

```json
{
  "posters": {
    "mymod_poster": {
      "name": "My poster",
      "price": 80,
      "note": "One line."
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `furniture` | `object` | required | - | Furniture id -> the piece. The iso quarters sell an id only if `res://assets/lounge/bedroom/items/<id>.glb` exists (its shop picture: `<id>.png`). |
| `furniture.<id>` | `object` | - | - | One piece of furniture. |
| `furniture.<id>.name` | `string` | required | - | Its name in the COMMISSARY and in storage. |
| `furniture.<id>.price` | `int` | `0` | at least 0 | Commissary credits. |
| `furniture.<id>.default` | `bool` | `false` | - | Owned from the start (a new bedroom save). |
| `furniture.<id>.note` | `string` | `""` | - | The COMMISSARY's line about it. |
| `furniture.<id>.use` | `string` | `""` | one of `computer`, `wardrobe`, `cards`, `radio` | What E does at it. The iso quarters: 'radio' switches the bedroom radio (bought pieces only; the issue pieces' uses come from the room file). The old 3D bedroom: computer, wardrobe, cards. |
| `furniture.<id>.size` | `array<number>` | `[0.6, 0.6]` | - | Footprint [x, z] m at yaw 0 (old 3D bedroom's edit mode, the intro bedroom's blocks). |
| `furniture.<id>.size[]` | `number` | - | - | A footprint side, m. |
| `furniture.<id>.seats` | `array<object>` | `[]` | - | Places to sit, in the item's own space (old 3D bedroom, the intro bedroom). |
| `furniture.<id>.seats[].x` | `number` | - | - | Across, m, in the item's own space (yaw 0). |
| `furniture.<id>.seats[].z` | `number` | - | - | Along, m, in the item's own space. |
| `furniture.<id>.seats[].h` | `number` | - | - | The surface's height, m. |
| `furniture.<id>.seats[].face` | `number` | - | - | The figure's yaw there, radians. |
| `furniture.<id>.seats[].name` | `string` | - | - | The prompt's words ('on the bed'). |
| `furniture.<id>.seats[].desk` | `bool` | - | - | A desk chair: E there uses the computer (old 3D bedroom). |
| `furniture.<id>.seats[].legs_out` | `bool` | - | - | Sit with the legs out straight (old 3D bedroom). |
| `furniture.<id>.lie` | `object` | - | - | Where to lie on it (the bed). |
| `furniture.<id>.lie.x` | `number` | - | - | Across, m, in the item's own space (yaw 0). |
| `furniture.<id>.lie.z` | `number` | - | - | Along, m, in the item's own space. |
| `furniture.<id>.lie.h` | `number` | - | - | The surface's height, m. |
| `furniture.<id>.lie.face` | `number` | - | - | The figure's yaw there, radians. |
| `furniture.<id>.model` | `string` | - | - | Not read by the game (build tool only: tools/blender/bedroom.py's source model). |
| `furniture.<id>.fit` | `array<any>` | - | - | Not read by the game (build tool only: [axis, size m] the model is scaled to). |
| `furniture.<id>.fit[]` | `any` | - | - | Not read by the game (build tool only). |
| `furniture.<id>.h` | `number` | - | - | Not read by the game (build tool only: the item's height, m). |
| `rugs` | `object` | required | - | Rug id -> the rug (the old lounge's bedroom and the old 3D bedroom; the iso COMMISSARY doesn't sell rugs). |
| `rugs.<id>` | `object` | - | - | One rug. |
| `rugs.<id>.name` | `string` | required | - | Its name. |
| `rugs.<id>.image` | `string` | - | - | Its picture: `assets/lounge/bedroom/tex/<image>.png` (old 3D bedroom). |
| `rugs.<id>.size` | `array<number>` | - | - | [x, z] m. |
| `rugs.<id>.size[]` | `number` | - | - | A side, m. |
| `rugs.<id>.price` | `int` | `0` | at least 0 | Commissary credits. |
| `rugs.<id>.default` | `bool` | `false` | - | Owned from the start. |
| `posters` | `object` | required | - | Poster id -> a poster for THE WALL. Its picture: `assets/lounge/hub_bedroom/posters/<id>.png`. An id '`pinup_<cover>`' (kurenai, tachibana, yashiro, yashiro_seaside) also unlocks that cover in the cockpit. |
| `posters.<id>` | `object` | - | - | One poster. |
| `posters.<id>.name` | `string` | required | - | Its name in the COMMISSARY and on THE WALL. |
| `posters.<id>.price` | `int` | `0` | at least 0 | Commissary credits. |
| `posters.<id>.default` | `bool` | `false` | - | Owned from the start. |
| `posters.<id>.note` | `string` | `""` | - | The COMMISSARY's line about it. |
| `posters.<id>.image` | `string` | - | - | The old 3D bedroom's picture: `assets/lounge/bedroom/tex/<image>.png`. |
| `posters.<id>.cockpit` | `string` | - | - | Not read by the game (a note / leftover): the cockpit cover goes by the id '`pinup_<cover>`'. |
| `poster_slots` | `array<any>` | - | - | The old 3D bedroom's frames on the north wall: each [x, y, scale]. |
| `poster_slots[]` | `array<number>` | - | - | [0] x m, [1] height m, [2] size (1 = 0.6 x 0.9 m). |
| `poster_slots[][]` | `number` | - | - | See poster_slots[]. |
| `equipment` | `object` | required | - | Field equipment sold on the COMMISSARY's EQUIPMENT tab. Only 'weev' is read. |
| `equipment.<id>` | `object` | - | one of `weev` | One piece of field equipment (the W.E.E.V. scooter). |
| `equipment.<id>.name` | `string` | required | - | Its name in the COMMISSARY. |
| `equipment.<id>.price` | `int` | required | at least 0 | Commissary credits. |
| `equipment.<id>.note` | `string` | `""` | - | The COMMISSARY's line about it. |
| `start_credits` | `int` | required | at least 0 | Commissary credits a new bedroom save starts with. |
| `default_layout` | `object` | required | - | Where a new room's issue pieces stand (old lounge save, old 3D bedroom, the intro's bedroom). |
| `default_layout.furniture` | `array<object>` | required | - | The furniture's places. |
| `default_layout.furniture[].item` | `id` | required | - | A furniture id. |
| `default_layout.furniture[].x` | `number` | required | - | x, m (the room's floor is -3..3). |
| `default_layout.furniture[].z` | `number` | required | - | z, m. |
| `default_layout.furniture[].yaw` | `number` | `0` | - | Turn, degrees. |
| `default_layout.rugs` | `array<object>` | - | - | The rugs' places (old 3D bedroom). |
| `default_layout.rugs[].item` | `id` | - | - | A rug id. |
| `default_layout.rugs[].x` | `number` | - | - | x, m. |
| `default_layout.rugs[].z` | `number` | - | - | z, m. |
| `default_layout.posters` | `array<string>` | - | - | The poster ids in the frames, '' empty (old 3D bedroom). |
| `default_layout.posters[]` | `string` | - | - | A poster id or ''. |

<a id="lobby-beta-bash"></a>

### BETA-BASH cards: `data/beta_bash.json`

- **Path:** `data/beta_bash.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/beta_bash.gd:data`, `scripts/cosmetics.gd:reward_cards`, `scripts/beta_bash_card.gd`

The parody trading cards of the mess table's BETA-BASH game: each card's element, health, attacks and art. Starter cards are everyone's; the rest are the rewards a won sortie rolls.

Notes:

- Both readers use Mods.read_json.
- Multiplayer: the host runs the match and sends its state; both players need the same cards (it is in the join key).
- Cosmetics.reward_cards treats a missing 'unlock' as starter (never rolled), BetaBash.owns as not owned: give every card an unlock.

Example:

```json
{
  "cards": {
    "__merge_by_id": [
      {
        "id": "tankling",
        "hp": 70
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `elements` | `object` | `{}` | - | Element name -> its card colour. |
| `elements.<element>` | `color` | `"#888888"` | one of `BETA`, `LASER`, `BREW`, `POND`, `STEEL`, `SKY`, `COMMAND` | The frame colour (#rrggbb) of that element's cards. |
| `cards` | `array<object>` | `[]` | - | Every card. |
| `cards[].id` | `id` | required | - | The card's id; owning it is the account unlock '`card:<id>`'. |
| `cards[].name` | `string` | required | - | Its name. |
| `cards[].unlock` | `string` | `""` | one of `starter`, `D`, `C`, `B`, `A`, `S` | 'starter': everyone's; D..S: a won sortie of that DIFFICULTY can roll it. |
| `cards[].element` | `string` | required | one of `BETA`, `LASER`, `BREW`, `POND`, `STEEL`, `SKY`, `COMMAND` | Its element (an 'elements' key). |
| `cards[].weakness` | `string` | `""` | one of `BETA`, `LASER`, `BREW`, `POND`, `STEEL`, `SKY`, `COMMAND` | The element that does double damage to it. |
| `cards[].hp` | `int` | required | at least 1 | Its health. |
| `cards[].rarity` | `int` | `1` | 1 to 4 | 1-3 stars; 4 = holo foil. |
| `cards[].art` | `int` | `0` | 0 to 41 | Its picture's cell in assets/lounge/beta_bash.png (6 across, 7 down; 0 top left). |
| `cards[].flavour` | `string` | `""` | - | The flavour text at the bottom. |
| `cards[].attacks` | `array<any>` | required | - | Its two attacks: each [name, damage, text, effects]. |
| `cards[].attacks[]` | `array<any>` | - | - | [0] name, [1] damage (int), [2] text, [3] effects object (optional). |
| `cards[].attacks[][]` | `any` | - | - | See cards[].attacks[]. |
| `cards[].attacks[][].heal` | `int` | - | - | Heals the attacker N. |
| `cards[].attacks[][].charge` | `bool` | - | - | Arms the attack that 'needs' it. |
| `cards[].attacks[][].needs` | `string` | - | - | 'charge': only usable once charged. |
| `cards[].attacks[][].latch` | `bool` | - | - | The target can't swap next turn. |
| `cards[].attacks[][].lock_self` | `bool` | - | - | The attacker can't swap next turn. |
| `cards[].attacks[][].dodge` | `bool` | - | - | No damage from the next hit (every other turn at most). |
| `cards[].attacks[][].guard` | `int` | - | - | Takes N off the next hit. |
| `cards[].attacks[][].stun` | `number` | - | - | Chance (0 to 1) the target loses its next turn. |
| `cards[].attacks[][].boost` | `int` | - | - | Your side's next attack +N. |
| `cards[].attacks[][].burn` | `int` | - | - | N damage a turn for 2 turns. |
| `cards[].attacks[][].weaken` | `int` | - | - | Their next attack -N. |
| `cards[].attacks[][].blind` | `bool` | - | - | Their next LASER attack misses, any other 50 %. |
| `cards[].attacks[][].swarm` | `bool` | - | - | Damage times your BETA-element cards on the table. |
| `cards[].attacks[][].self_ko` | `bool` | - | - | The attacker is knocked out. |
| `cards[].attacks[][].recoil` | `int` | - | - | The attacker takes N. |
| `cards[].attacks[][].splash` | `int` | - | - | N to each enemy on the bench. |
| `cards[].attacks[][].steal` | `bool` | - | - | Takes their boost. |
| `cards[].attacks[][].shove` | `bool` | - | - | Their active swaps out. |
| `cards[].attacks[][].wild` | `bool` | - | - | Damage times 0 to 2, at random. |

<a id="lobby-iso-room"></a>

### Base rooms (the iso lobby's layouts): `data/iso_rooms/<room>.json`

- **Path:** `data/iso_rooms/<room>.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/iso_room.gd:open`, `scripts/chibi_lobby.gd`, `scripts/iso_quarters.gd`, `scripts/iso_hall_wall.gd`, `scripts/iso_test.gd`, `scripts/kagari_walk.gd`

One room of the base pilots walk about between sorties: its wall and floor pieces, furniture, decor, doors, lights and use points. Made by tools/iso/rooms.py; a room is only built if data/iso_rooms/base.json lists it.

Notes:

- A new room file does nothing unless base.json lists it.
- Rooms are found by 'name' all over the lobby's code: renaming a game room breaks its features (the briefing, the classroom's teacher, the quarters).
- The 'reclaim' use is made by the quarters themselves, never from a file: a spot with it errors (no 'bedroom').
- Multiplayer: every machine builds the base from these files; they are in the join key.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_note` | `any` | - | - | A comment: not read. |
| `name` | `string` | required | - | The room's name: must be the file's name (the lobby finds rooms by it: briefing_v2, classroom, rec, ready, hangar_way ...). |
| `size` | `array<int>` | required | - | [w, d] m: the floor is x 0..w, z 0..d; the north wall along z 0, the west wall along x 0. |
| `size[]` | `int` | - | - | A side, m. |
| `kit` | `string` | `"_cool"` | one of ``, `_cool` | The wall / door set: '' warm, '_cool' steel. |
| `vary` | `number` | `0` | at least 0 | How much each wall and floor piece's shade varies (0 none, 0.07 a touch). |
| `skin_trial` | `bool` | `false` | - | Dev: lets --skin-* command-line flags swap the room's skins. |
| `floor_tex` | `string` | `""` | - | A floor skin over the kit's slabs: a name in assets/iso/skin/ or a res:// path. |
| `floor_m` | `number` | `4.0` | - | Metres one repeat of floor_tex covers. |
| `floor_rough` | `number` | `1.0` | 0 to 1 | Floor roughness (under 1: a polished sheen). |
| `floor_turned` | `bool` | - | - | Not read by the game (a note / leftover from tools/iso/rooms.py). |
| `wall_tex` | `string` | `""` | - | A wall skin over the plain walls: a name in assets/iso/skin/ or a res:// path. |
| `wall_m` | `array<number>` | `[2.0, 2.8]` | - | [wide, tall] m one repeat of wall_tex covers. |
| `wall_m[]` | `number` | - | - | A repeat size, m. |
| `pieces` | `array<object>` | `[]` | - | The room's shell: walls, floor slabs, door frames, columns (`assets/iso/kit/<p>.glb`). |
| `pieces[].p` | `string` | required | - | The kit piece's name (wall_1, corner, floor_2x2, door_2 ...; '_cool' for the steel set). |
| `pieces[].at` | `array<number>` | required | - | [x, z] m in the room (x east from the west wall, z south from the north wall). |
| `pieces[].at[]` | `number` | - | - | A coordinate, m. |
| `pieces[].yaw` | `number` | `0` | - | Turn about its own origin, degrees. |
| `pieces[].y` | `number` | `0` | - | Height off the floor, m. |
| `pieces[].scale` | `number` | `1` | - | Size (1 = as modelled). |
| `pieces[].seated` | `bool` | `false` | - | Only seen in the seated view (the east wall), hidden in the iso view. |
| `props` | `array<object>` | `[]` | - | The furniture. |
| `props[].p` | `string` | - | - | The prop's name: its model by the PROPS style (assets/iso/props/[hq_\|ap_\|toon_]`<p>.glb`). Needed unless 'src' is given. |
| `props[].src` | `res_path` | - | - | A model of its own instead of p's (the bedrooms' furniture). |
| `props[].at` | `array<number>` | required | - | [x, z] m in the room (x east from the west wall, z south from the north wall). |
| `props[].at[]` | `number` | - | - | A coordinate, m. |
| `props[].yaw` | `number` | `0` | - | Turn about its own origin, degrees. |
| `props[].y` | `number` | `0` | - | Height off the floor, m. |
| `props[].scale` | `number` | `1` | - | Size (1 = as modelled). |
| `props[].seated` | `bool` | `false` | - | Only seen in the seated view (the east wall), hidden in the iso view. |
| `props[].seat` | `bool` | `false` | - | A chair: one place to sit, at the prop's seat height. |
| `props[].seats` | `array<any>` | - | - | Several places to sit: each [x, z, yaw deg, seat height m (optional)] in the prop's own frame. |
| `props[].seats[]` | `array<number>` | - | - | [0] x m, [1] z m, [2] yaw deg, [3] seat height m (optional: the prop's own). |
| `props[].seats[][]` | `number` | - | - | See props[].seats[]. |
| `props[].use` | `string` | - | one of `arcade`, `archive`, `board`, `cardbox`, `cards`, `crt`, `darts`, `desk`, `hall`, `jukebox`, `lockers`, `lore`, `peep`, `pingpong`, `pool`, `radio`, `recruit`, `shower`, `sim`, `stall`, `tsf`, `tv`, `uniform`, `vend`, `wardrobe`, `wash`, `watch` | What E does at it. |
| `props[].block` | `array<any>` | - | - | Its own footprint instead of its model's box: [x0, z0, x1, z1] rects in its own metres. |
| `props[].block[]` | `array<number>` | - | - | [x0, z0, x1, z1] m. |
| `props[].block[][]` | `number` | - | - | See props[].block[]. |
| `props[].steam` | `bool` | `false` | - | Steams while someone uses it (a tub). |
| `props[].item` | `id` | - | - | Bedrooms: the bedroom_catalog furniture id it is (edit mode moves and stores it). |
| `decals` | `array<object>` | `[]` | - | Flat pixel-art decor on a wall or the floor (`assets/iso/decor/<tex>.png` at 64 texels a metre). |
| `decals[].tex` | `string` | required | - | The picture's name. |
| `decals[].on` | `string` | `"floor"` | one of `north`, `west`, `east`, `floor` | Which surface. |
| `decals[].at` | `array<number>` | required | - | Its centre: [along the wall, height] m on a wall, [x, z] on the floor. |
| `decals[].at[]` | `number` | - | - | A coordinate, m. |
| `decals[].yaw` | `number` | `0` | - | Turn on the floor, degrees. |
| `decals[].glow` | `bool` | `false` | - | A lamp: unshaded, with a light of its own. |
| `decals[].range` | `number` | `2.8` | - | A glow decal's light reach, m. |
| `decals[].seated` | `bool` | `false` | - | Only seen in the seated view. |
| `doors` | `array<object>` | `[]` | - | Sliding doors. |
| `doors[].at` | `array<number>` | required | - | The door piece's [x, z]. |
| `doors[].at[]` | `number` | - | - | A coordinate, m. |
| `doors[].yaw` | `number` | `0` | one of `0`, `90` | 0 on a north wall, 90 on a west wall. |
| `doors[].centre` | `array<number>` | - | - | The doorway's middle [x, z] (where she walks through); default: 'at'. |
| `doors[].centre[]` | `number` | - | - | A coordinate, m. |
| `doors[].locked` | `bool` | `false` | - | Never opens. |
| `doors[].side` | `string` | `""` | one of ``, `s` | 's': the room beyond is south of it (a bedroom's door on its wing corridor). |
| `door` | `object` | - | - | The old single door (same keys as doors[]); read when there is no 'doors'. |
| `spawn` | `array<number>` | `[2.0, 2.0]` | - | [x, z] where she starts (the room alone, or the editor's room jump). |
| `spawn[]` | `number` | - | - | A coordinate, m. |
| `ambient` | `number` | `0.42` | at least 0 | Ambient light strength in this room. |
| `sun` | `object` | `{}` | - | This room's sun. |
| `sun.color` | `array<number>` | `[1.0, 0.88, 0.7]` | - | [r, g, b] 0..1. |
| `sun.color[]` | `number` | - | - | A colour channel, 0..1. |
| `sun.energy` | `number` | `0.6` | at least 0 | Its strength. |
| `zoom` | `number` | `8.3` | - | The view's height in this room, m (bigger zooms out; under 8.3 does nothing). |
| `ceiling_lights` | `array<any>` | `[]` | - | Ceiling lamps: each [x, z]. |
| `ceiling_lights[]` | `array<number>` | - | - | [x, z] m. |
| `ceiling_lights[][]` | `number` | - | - | A coordinate, m. |
| `ceiling_cool` | `bool` | `false` | - | Cool fluorescent ceiling light instead of warm. |
| `ceiling_range` | `number` | `6.5` | - | The ceiling lamps' reach, m. |
| `spot_lights` | `array<any>` | `[]` | - | Warm spots straight down: each [x, z]. |
| `spot_lights[]` | `array<number>` | - | - | [x, z] m. |
| `spot_lights[][]` | `number` | - | - | A coordinate, m. |
| `spots` | `array<object>` | `[]` | - | Use points with no prop of their own (the dartboard's line). |
| `spots[].use` | `string` | required | one of `arcade`, `archive`, `board`, `cardbox`, `cards`, `crt`, `darts`, `desk`, `hall`, `jukebox`, `lockers`, `lore`, `peep`, `pingpong`, `pool`, `radio`, `recruit`, `shower`, `sim`, `stall`, `tsf`, `tv`, `uniform`, `vend`, `wardrobe`, `wash`, `watch` | What E does there. |
| `spots[].at` | `array<number>` | required | - | [x, z] m. |
| `spots[].at[]` | `number` | - | - | A coordinate, m. |
| `spots[].aim` | `array<number>` | `[0, 1.55, 0]` | - | darts: the board's [x, y, z] m in the room. |
| `spots[].aim[]` | `number` | - | - | A coordinate, m. |
| `screen` | `array<number>` | `[4.0, 0.0]` | - | The wall screen's [x, z]: the seated view looks at it; the briefing screen's light. |
| `screen[]` | `number` | - | - | A coordinate, m. |
| `seated_view` | `bool` | `false` | - | Seated, the camera turns to face the screen (default: true only for briefing_v2). |
| `video` | `res_path` | - | - | A video looped on the room's screen (its 'mission_screen' surface). |
| `video_db` | `number` | `-80.0` | - | The video's volume, dB. |
| `video_parked` | `res_path` | - | - | Not read by the game (a note / leftover: a video kept off). |
| `names_wall` | `object` | - | - | The Hall of Heroes' wall of names. |
| `names_wall.x` | `number` | required | - | Its middle along the wall, m. |
| `names_wall.z` | `number` | `0.04` | - | Out from the wall, m. |
| `names_wall.w` | `number` | required | - | Width, m. |
| `names_wall.y0` | `number` | required | - | Bottom edge's height, m. |
| `names_wall.y1` | `number` | required | - | Top edge's height, m. |
| `names_wall.style` | `string` | `""` | one of ``, `granite` | 'granite': a 5 x 5 stone page. |
| `names_wall.yaw` | `number` | `0` | - | Its turn, degrees. |
| `names_wall.back` | `object` | - | - | A back panel. |
| `names_wall.back.leg` | `number` | - | - | The back panel's leg, m. |
| `tsf` | `object` | - | - | A TSF standing in the room (the hangar), the game's own model. |
| `tsf.at` | `array<number>` | required | - | [x, z] m. |
| `tsf.at[]` | `number` | - | - | A coordinate, m. |
| `tsf.yaw` | `number` | `0` | - | Turn, degrees. |
| `tsf.scale` | `number` | `0.42` | - | Its size at the room's scale. |
| `bedroom` | `int` | `0` | 1 to 8 | This is quarters number k (1-8). |
| `briefer` | `array<number>` | `[0.8, 3.0]` | - | Dev tools only (iso_test.gd, kagari_walk.gd): the briefer's [x, z]. |
| `briefer[]` | `number` | - | - | A coordinate, m. |

<a id="lobby-iso-base"></a>

### Base floor plan: `data/iso_rooms/base.json`

- **Path:** `data/iso_rooms/base.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/chibi_lobby.gd:_ready`

Which rooms make up the base, where each sits on the one floor plan, and where a pilot first stands.

Notes:

- The quarters are the rooms with a 'bedroom' key (iso_quarters.gd).
- rooms[] has no 'id' (its key is 'room'): __merge_by_id can't be used on it; a patch replaces the whole list.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `rooms` | `array<object>` | required | - | Every room, in build order. |
| `rooms[].room` | `id` | required | - | `data/iso_rooms/<room>.json`. |
| `rooms[].at` | `array<number>` | required | - | The room's north-west corner on the plan, [x, z] m. |
| `rooms[].at[]` | `number` | - | - | A coordinate, m. |
| `rooms[].rim_skip` | `object` | `{"s": [], "e": []}` | - | Metres of the room's south / east low rim left out (another room's wall stands there). |
| `rooms[].rim_skip.s` | `array<number>` | `[]` | - | Metres along the south edge to skip. |
| `rooms[].rim_skip.s[]` | `number` | - | - | A metre. |
| `rooms[].rim_skip.e` | `array<number>` | `[]` | - | Metres along the east edge to skip. |
| `rooms[].rim_skip.e[]` | `number` | - | - | A metre. |
| `spawn` | `array<number>` | required | - | [x, z] on the plan where she starts. |
| `spawn[]` | `number` | - | - | A coordinate, m. |

<a id="lobby-iso-prop-keep"></a>

### Base props kept in their older look: `data/iso_rooms/prop_keep.json`

- **Path:** `data/iso_rooms/prop_keep.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/iso_room.gd:keep_old`

Which base props keep their older (toon / classic) model under the default AUTHORED prop style, and which use the code-built model over the Meshy one.

Notes:

- Read once, the first time a prop is placed.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_note` | `any` | - | - | A comment: not read. |
| `_why` | `any` | - | - | A comment: not read. |
| `_built` | `any` | - | - | A comment: not read. |
| `old` | `array<string>` | `[]` | - | Prop names that take `toon_<p>` / `<p>.glb` under the AUTHORED style. |
| `old[]` | `string` | - | - | A prop name (props[].p). |
| `built` | `array<string>` | `[]` | - | Prop names that take `ap_<p>.glb` over `hq_<p>.glb`. |
| `built[]` | `string` | - | - | A prop name. |

<a id="lobby-wardrobe"></a>

### Wardrobe catalogue (clothing at the COMMISSARY): `data/wardrobe.json`

- **Path:** `data/wardrobe.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/cosmetics.gd:_load`, `scripts/wardrobe.gd`, `scripts/iso_quarters.gd:shop_items`, `scripts/set4_hat.gd:of`, `scripts/set4_hat.gd:wear_eyes`, `scripts/set4_outfit.gd:wear`, `scripts/main_debrief.gd (Cosmetics.debrief_rewards)`
- **Docs:** `docs/MODDING.md#patch-files`, `docs/MODDING.md#pilot-outfits`, `docs/MODDING.md#hardsuits`, `tools/modkit/README.txt 4b, 5a`, `mods_example/example_patch/README.txt`

The clothing a pilot can wear about the base: hats, eyewear, jackets, outfits, tops, bottoms, legwear, shoes, hardsuits, accessories. Items are bought at the COMMISSARY (the CLOTHING tab on your room's computer) and worn from the WARDROBE; they belong to the account and outlive pilots. Also holds how many Beta-Bash cards a won sortie rolls and the story missions' signature items.

Notes:

- Every game reader goes through Mods.read_json (tools/patch_check.gd reads it raw only to compare).
- The COMMISSARY lists every item of every slot with its price; an item with no price shows but can't be bought.
- An item with no name, slot or tier, or with no model the game can show, is left out, and so is a field of the wrong kind; the MODS page names each.
- Acc items can be bought and put on in the WARDROBE, but nothing draws them on the pilot yet.
- A new hat model carries its fit on the item: an items[].fit object (same keys as assets/wardrobe/hats/hat_fits.json, which holds the built-in hats' fits), so a hat mod is a plain patch and two hat mods don't clash. A hat with no usable fit is left out.
- Other players see your worn ids (look 'cos'); a machine without the item (no such id) draws nothing for it, with no error. The file is in Mods.LOCAL_ONLY: a wardrobe mod still joins an unmodded host.

> **TODO** (`items[].slot`): in progress (git diff scripts/set4_hat.gd): a hat drawn only for slot 'head', eyewear only for 'eyes'; HEAD draws any head-loadout item that has a model

Example:

```json
{
  "items": {
    "__merge_by_id": [
      {
        "id": "mymod_cap",
        "name": "Range Cap",
        "slot": "head",
        "tier": "C",
        "price": 90,
        "desc": "One line.",
        "model": "res://assets/wardrobe/hats/hat_boonie.glb"
      }
    ]
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `slots` | `array<string>` | - | - | Not read by the game (a note / leftover): the slots are fixed in code (jacket, outfit, top, bottom, legwear, shoes, hardsuit, head, eyes, acc). |
| `slots[]` | `string` | - | - | Not read by the game (a note / leftover). |
| `tiers` | `array<string>` | - | - | Not read by the game (a note / leftover): the tiers are fixed in code. |
| `tiers[]` | `string` | - | - | Not read by the game (a note / leftover). |
| `slot_names` | `object` | `{}` | - | The name each slot shows in the WARDROBE and as the COMMISSARY's category. |
| `slot_names.<slot>` | `string` | - | one of `jacket`, `outfit`, `top`, `bottom`, `legwear`, `shoes`, `hardsuit`, `head`, `eyes`, `acc` | A slot's shown name; a slot left out shows its id in capitals. |
| `rolls` | `object` | `{"victory": 2, "pyrrhic": 1, "bump_chance": 0.0}` | - | The debrief's reward rolls (Beta-Bash cards only: clothing is bought, not rolled). |
| `rolls.victory` | `int` | `2` | - | Cards rolled after a VICTORY. |
| `rolls.pyrrhic` | `int` | `1` | - | Cards rolled after a PYRRHIC VICTORY. |
| `rolls.bump_chance` | `number` | `0.0` | 0 to 1 | Chance (0 to 1) a roll comes from the tier above the sortie's DIFFICULTY. |
| `rolls._bump_doc` | `any` | - | - | A comment: not read. |
| `rolls.card_chance` | `number` | - | - | Not read by the game (a note / leftover from the old catalogue). |
| `story_rewards` | `object` | `{}` | - | Story mission id -> the item its first successful completion gives. |
| `story_rewards.<mission_id>` | `id` | - | - | The item id given the first time that story mission ends in success (an id not in items gives nothing). |
| `items` | `array<object>` | `[]` | - | Every wearable item. |
| `items[].id` | `id` | required | - | The item's id; owning it is the account unlock '`cos:<id>`'. Its thumbnail: `assets/wardrobe/thumbs/<id>.png`. |
| `items[].name` | `string` | required | - | The name shown in the WARDROBE and the COMMISSARY. |
| `items[].slot` | `string` | required | one of `jacket`, `outfit`, `top`, `bottom`, `legwear`, `shoes`, `hardsuit`, `head`, `eyes`, `acc` | Where it's worn. An item with any other slot is left out. An acc item is not drawn on the pilot today. |
| `items[].tier` | `string` | required | one of `starter`, `D`, `C`, `B`, `A`, `S`, `story` | Grade: 'starter' is everyone's for free; 'story' comes from story_rewards; D..S are colour grades (clothing is bought, not rolled). |
| `items[].price` | `int` | `0` | at least 0 | Commissary credits it costs. 0 or left out: not for sale (shown, but BUY does nothing). |
| `items[].desc` | `string` | `""` | - | The line under its name in the WARDROBE and the COMMISSARY. |
| `items[].model` | `res_path` | - | - | The item's GLB (res://...). A head item also needs a fit: its own 'fit' object, or the entry in assets/wardrobe/hats/hat_fits.json under the file's name without 'hat_' and '.glb' (the built-in hats'), or it is left out. Eyewear is placed by its origin at the bridge of the nose. |
| `items[].bodies` | `array<string>` | - | - | Who it's made for: ["female"] or ["male"]; left out, both. The WARDROBE offers it to those pilots only, and it isn't drawn on the others. A jacket goes by its cuts instead, an outfit by its models. |
| `items[].cuts` | `object` | - | - | A jacket's models, one per body it's made for. The WARDROBE offers it to a pilot when their body has a cut here (master_ or msf_: women, m_ or msm_: men). |
| `items[].cuts.<prefix>` | `res_path` | - | - | A GLB (res://...) with a mesh object named jacket..., skinned to the pilots' skeleton. The prefix is the pilot model's: master_ a woman in casual clothes, msf_ a woman in the hardsuit (its armour comes off under a jacket), m_ and msm_ the men's. An outfit without a cut shows no jacket. Dog and Frog wear msm_, or m_ if there is none. |
| `items[].fitted` | `bool` | `false` | - | A jacket worn exactly as modelled (not by Dog and Frog: always reshaped to them). Left out, the game reshapes it to the body: a little wider, higher at the shoulders. The body under it is drawn in either way. |
| `items[].models` | `object` | - | - | The models of an outfit, a top, a bottom, legwear, shoes or a hardsuit, one for each body it's made for. The WARDROBE offers it to those pilots only. |
| `items[].models.<body>` | `res_path` | - | one of `female`, `male` | A GLB (res://...) with the clothes alone, skinned to the casual pilots' skeleton (assets/pilots/set4/apose_web_rigged.glb, a man's male_casual_rigged.glb; a hardsuit: hardsuit_hd_rigged.glb, male_hardsuit_rigged.glb). All its meshes are worn; one named skin... takes the player's skin tone. What hangs on a bone the pilots haven't got goes with the nearest one above it that they have. |
| `items[].covers` | `array<string>` | - | - | The parts of the casual body that are left out under it, clothes and skin (under legwear: the bottom's and the shoes' skin). Left out: outfit all but hands; top neck, torso, arms; bottom hips, legs; legwear legs, feet; shoes feet. A hardsuit takes the place of the whole suit and has none. |
| `items[].covers[]` | `string` | - | one of `neck`, `torso`, `arms`, `hands`, `hips`, `legs`, `feet` | A part of the body, by the bones that carry it; the feet, the legs, the hips and the torso end where the casual clothes do (the top of the boots at 0.25 m, the waist at 1.09 m, men 1.05). |
| `items[].under_jacket` | `object` | - | - | A hardsuit's slimmer models, by body, worn under a jacket. A body without models can't have one. |
| `items[].under_jacket.<body>` | `res_path` | - | one of `female`, `male` | A GLB (res://...), made as the one in models. |
| `items[].suit_mask` | `object` | - | - | A hardsuit's pictures for the player's SUIT colour, by body. Left out: the suit keeps its own colours. |
| `items[].suit_mask.<body>` | `res_path` | - | one of `female`, `male` | A picture (res://...), imported or a plain .png, of the size of the suit's texture: white where the SUIT colour goes, black elsewhere. Used on the model in models and on the one in under_jacket. |
| `items[].jackets` | `bool` | - | - | Whether a jacket goes over it. Left out: not over an outfit or a top, over a hardsuit only on a body with an under_jacket, over the others yes. true on a hardsuit: on a body without an under_jacket over its models. |
| `items[].story` | `id` | `""` | - | Tier 'story' items: the mission whose name the WARDROBE shows in 'Complete `<name>` for the first time'. |
| `items[].render` | `string` | `""` | one of `overlay`, `hair`, `mesh` | The old pixel-head art (mothballed): how the old chibi drew it. The Set 4 pilots ignore it. |
| `items[].a` | `color` | `"#8a8e96"` | - | Old pixel art's first colour (#rrggbb); also the WARDROBE tile's swatch colour when there is no thumbnail. |
| `items[].b` | `color` | `"#3a3e4a"` | - | Old pixel art's second colour (mothballed). |
| `items[].glow` | `color` | `"#5ad8ff"` | - | Old pixel art's glow colour; the WARDROBE swatch uses it before 'a' when there is no thumbnail. |
| `items[].fx` | `string` | `""` | one of `glow`, `sparkle`, `charge`, `rainbow`, `flame`, `starlight` | Old pixel art's effect (mothballed). |
| `items[].clip` | `bool` | `false` | - | Old pixel art: clip the overlay to the head (mothballed). |

<a id="lobby-bodies"></a>

### Measured pilot bodies (trial): `data/bodies/<name>.json`

- **Path:** `data/bodies/<name>.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** yes
- **Read by:** `scripts/chibi.gd:_build`

THE GPT BODY TRIAL: a lobby pilot body's measurements read off a drawn turnaround (tools/pixel_heads/gpt_body_measure.py), used in place of the built-in body only by a pilot look with "body_file" set. Nothing in the game sets that, so changing it does nothing for players.

Notes:

- Not read by the game any more (2026-12-23): a look can come from another player, so it may not name a file.
- The game's one file is adult_f4.json: the measurements above plus a "_measured" note.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `hip_y` | `number` | required | - | Hip height, m. |
| `leg_x` | `number` | required | - | Each hip's distance from the middle, m. |
| `thigh` | `number` | required | - | Thigh length, m. |
| `shin` | `number` | required | - | Shin length, m. |
| `head_s` | `number` | required | - | Head size, x. |
| `sh_x` | `number` | required | - | Each shoulder's distance from the middle, m. |
| `sh_y` | `number` | required | - | Shoulder height over the hips, m. |
| `head_y` | `number` | required | - | Head height over the hips, m. |
| `arm_w` | `number` | required | - | Arm thickness, x. |
| `upper` | `number` | required | - | Upper arm length, m. |
| `fore` | `number` | required | - | Forearm length, m. |
| `leg_w` | `number` | required | - | Leg thickness, x. |
| `k` | `number` | required | - | Overall body width, x. |
| `pelvis` | `array<any>` | required | - | The pelvis's rings, each [height, half-width, half-depth, forward shift], m. |
| `torso` | `array<any>` | required | - | The torso's rings, as pelvis. |
| `plate` | `array<any>` | required | - | The chest plate's rings, each [height, size]. |
| `thigh_secs` | `array<any>` | required | - | The thigh's cross-sections down the limb, 4 numbers each. |
| `shin_secs` | `array<any>` | required | - | The shin's cross-sections. |
| `upper_secs` | `array<any>` | required | - | The upper arm's cross-sections. |
| `fore_secs` | `array<any>` | required | - | The forearm's cross-sections. |

<a id="lobby-clothing-clip"></a>

### Clothing clip scans (dev): `data/clothing_clip/<build>.json`

- **Path:** `data/clothing_clip/<build>.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** yes
- **Read by:** 

The CLOTHING STUDIO's SCAN CLIPS output: each jacket point the body pokes through in the lounge's clips. Read only by tools/blender/pilot_jacket_from_figure.py (--push=); the game never reads it.

Notes:

- Written to res://data/clothing_clip/ in the editor, to user://clothing_studio/clothing_clip/ in a build.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `build` | `string` | - | - | Not read by the game: the jacket build's file name. |
| `space` | `string` | - | - | Not read by the game: the points' space. |
| `near` | `number` | - | - | Not read by the game: how near counts, m. |
| `poses` | `int` | - | - | Not read by the game: poses sampled. |
| `worst_per_clip` | `object` | - | - | Not read by the game: clip -> most points through in one pose. |
| `worst_per_clip.<clip>` | `int` | - | - | Not read by the game. |
| `points` | `array<any>` | - | - | Not read by the game: each [x, y, z, depth m]. |
| `points[]` | `array<number>` | - | - | Not read by the game: [0] x, [1] y, [2] z, [3] worst depth (m, over 0 = through). |
| `points[][]` | `number` | - | - | Not read by the game. |

<a id="lobby-cosmetics-old"></a>

### Old pixel-head cosmetics (mothballed): `data/cosmetics.json`

- **Path:** `data/cosmetics.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** 

The old WARDROBE catalogue for the pixel-head chibis, mothballed on 2026-11-03. No game script reads it; only the pixel-art tools (tools/pixel_heads/make_cosmetics.py, cosmetics_sheets.py) do. Changing it does nothing in game.

Notes:

- Mothballed (scripts/cosmetics.gd header): the catalogue is data/wardrobe.json now. It is in Mods.LOCAL_ONLY: a mod carrying it still joins an unmodded host.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `slots` | `array<string>` | - | - | Not read by the game (a note / leftover). |
| `slots[]` | `string` | - | - | Not read by the game (a note / leftover). |
| `slot_names` | `object` | - | - | Not read by the game (a note / leftover). |
| `slot_names.<slot>` | `string` | - | - | Not read by the game (a note / leftover). |
| `tiers` | `array<string>` | - | - | Not read by the game (a note / leftover). |
| `tiers[]` | `string` | - | - | Not read by the game (a note / leftover). |
| `rolls` | `object` | - | - | Not read by the game (a note / leftover). |
| `rolls.victory` | `int` | - | - | Not read by the game (a note / leftover). |
| `rolls.pyrrhic` | `int` | - | - | Not read by the game (a note / leftover). |
| `rolls.bump_chance` | `number` | - | - | Not read by the game (a note / leftover). |
| `rolls.card_chance` | `number` | - | - | Not read by the game (a note / leftover). |
| `story_rewards` | `object` | - | - | Not read by the game (a note / leftover). |
| `story_rewards.<mission_id>` | `id` | - | - | Not read by the game (a note / leftover). |
| `items` | `array<object>` | - | - | Not read by the game (a note / leftover). |
| `items[].id` | `id` | - | - | Not read by the game (a note / leftover). |
| `items[].name` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].slot` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].tier` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].render` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].shape` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].desc` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].clip` | `bool` | - | - | Not read by the game (a note / leftover). |
| `items[].a` | `color` | - | - | Not read by the game (a note / leftover). |
| `items[].b` | `color` | - | - | Not read by the game (a note / leftover). |
| `items[].fx` | `string` | - | - | Not read by the game (a note / leftover). |
| `items[].glow` | `color` | - | - | Not read by the game (a note / leftover). |
| `items[].story` | `id` | - | - | Not read by the game (a note / leftover). |
| `rolls._bump_doc` | `any` | - | - | A comment: not read. |

<a id="lobby-cosmetics-atlas"></a>

### Old pixel-head cosmetics atlas index (mothballed): `data/cosmetics_atlas.json`

- **Path:** `data/cosmetics_atlas.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** no (Mods.LOCAL_ONLY)
- **New files:** no
- **Read by:** `scripts/cosmetics.gd:_load`

Where each old pixel-head cosmetic sits in assets/sprites/pilot_cosmetics.png and pilot_hair_cos.png. Still read (raw, not through Mods.read_json), but only for wardrobe items with 'render' overlay or hair, which no item has: changing it does nothing in game now.

Notes:

- Read raw with FileAccess, not Mods.read_json: a patch does nothing; a whole-file mod replaces it.
- Mothballed with data/cosmetics.json.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `overlay` | `object` | `{}` | - | The overlay sheet's layout (old pixel art). |
| `overlay.cell` | `array<number>` | `[48, 56]` | - | [w, h] texels of one cell. |
| `overlay.cell[]` | `number` | - | - | A cell side, texels. |
| `overlay.anchor` | `array<number>` | - | - | Not read by the game (a note / leftover: the art tool's anchor). |
| `overlay.anchor[]` | `number` | - | - | Not read by the game (a note / leftover). |
| `overlay.cols` | `int` | `20` | - | Cells across the sheet. |
| `overlay.classes` | `array<string>` | - | - | Not read by the game (a note / leftover: the head classes the art tool drew). |
| `overlay.classes[]` | `string` | - | - | Not read by the game (a note / leftover). |
| `overlay.entries` | `object` | `{}` | - | Item id -> its entry per head class. |
| `overlay.entries.<item_id>` | `object` | - | - | One item's entries by head class. |
| `overlay.entries.<item_id>.<class>` | `int` | - | at least 0; one of `human`, `frog`, `apu`, `peepo`, `wojak`, `doge`, `chad` | The entry number for that head class (5 cells each, one per direction). |
| `hair` | `object` | `{}` | - | The hair sheet's layout (old pixel art). |
| `hair.cell` | `array<number>` | - | - | Not read by the game (a note / leftover: the code uses 48 x 64). |
| `hair.cell[]` | `number` | - | - | Not read by the game (a note / leftover). |
| `hair.rows` | `object` | `{}` | - | '&lt;item id>_f' / '_m' -> its row in pilot_hair_cos.png. |
| `hair.rows.<item_body>` | `int` | - | at least 0 | The row for that hairstyle on a female (_f) or male (_m) head. |

<a id="lobby-lounge-bpm"></a>

### Lounge music tempos (unused): `data/lounge_bpm.json`

- **Path:** `data/lounge_bpm.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** 

Each lounge track's tempo and first beat, written by tools/music/lounge_bpm.py for the old dance floor. Its only reader (dance_floor.gd) is mothballed: changing it does nothing in game.

Notes:

- No script under scripts/ reads it.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `tracks` | `object` | - | - | Not read by the game (a note / leftover). |
| `tracks.<file>` | `object` | - | - | Not read by the game (a note / leftover). |
| `tracks.<file>.bpm` | `number` | - | - | Not read by the game (a note / leftover): beats a minute. |
| `tracks.<file>.offset` | `number` | - | - | Not read by the game (a note / leftover): the first beat, s. |

## Cockpit and poses

<a id="cockpit-fp-pose-tune"></a>

### Cockpit arms tune (COCKPIT POSER): `data/fp_pose_tune.json`

- **Path:** `data/fp_pose_tune.json`
- **Status:** tool
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/fp_arms.gd:tune_load`
- **Docs:** `docs/MODDING.md#making-a-mod-in-the-game`, `tools/modkit/README.txt 5`

First-person only offsets for the cockpit view's arms, hands, guns and pylon guns, per hand state and weapon, on top of the game's placement. Written whole by the COCKPIT POSER's SAVE TO `<NAME>` MOD; never moves the third-person machine.

Notes:

- One tune for every machine (no machine key). A value that isn't three numbers counts as zero; a state that isn't an object breaks the lookup (script error).
- In the multiplayer key on purpose: a first-person shot leaves from the cockpit's own barrel (FpArms.muzzle).
- --fp-tune-off (tests) ignores the file.

Example:

```json
{
  "gun_2h": {
    "r": {
      "hand": [
        0.05,
        -0.1,
        0
      ]
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<state>` | `object` | - | one of `gun`, `gun_2h`, `gun_support`, `fist`, `punch`, `knife`, `sword1h`, `sword2h`, `sword_noe`, `dual_sword`, `grab`, `pylon_reach`, `shield`, `shield_block`, `pylons` | One hand state's tune (pylons: the pylon guns; the weapon states also take "weapon"). |
| `<state>.l` | `object` | - | - | The left arm's tune in this state. |
| `<state>.l.hand` | `vec3` | `[0, 0, 0]` | - | The left hand moved, m in the cockpit view's frame (pylons: the pylon gun moved). |
| `<state>.l.rot` | `vec3` | `[0, 0, 0]` | - | The hand (its fist or gun) turned about its grip, degrees x / y / z (pylons: the gun turned about its mount). |
| `<state>.l.elbow` | `vec3` | `[0, 0, 0]` | - | The elbow's bend moved, m (not pylons). |
| `<state>.l.shoulder` | `vec3` | `[0, 0, 0]` | - | The shoulder moved, m (not pylons). |
| `<state>.l.wrist` | `vec3` | `[0, 0, 0]` | - | The forearm's end moved on the hand (the hand stays), in the hand's own frame, m (not pylons). |
| `<state>.r` | `object` | - | - | The right arm's tune in this state. |
| `<state>.r.hand` | `vec3` | `[0, 0, 0]` | - | The right hand moved, m in the cockpit view's frame (pylons: the pylon gun moved). |
| `<state>.r.rot` | `vec3` | `[0, 0, 0]` | - | The hand (its fist or gun) turned about its grip, degrees x / y / z (pylons: the gun turned about its mount). |
| `<state>.r.elbow` | `vec3` | `[0, 0, 0]` | - | The elbow's bend moved, m (not pylons). |
| `<state>.r.shoulder` | `vec3` | `[0, 0, 0]` | - | The shoulder moved, m (not pylons). |
| `<state>.r.wrist` | `vec3` | `[0, 0, 0]` | - | The forearm's end moved on the hand (the hand stays), in the hand's own frame, m (not pylons). |
| `<state>.weapon` | `object` | - | - | The held weapon's own tune; states sword1h, sword2h, sword_noe, dual_sword, shield, shield_block only. |
| `<state>.weapon.pos` | `vec3` | `[0, 0, 0]` | - | The weapon (and the hands on it) moved, m. |
| `<state>.weapon.rot` | `vec3` | `[0, 0, 0]` | - | The weapon turned about its own origin, degrees x / y / z. |

<a id="cockpit-pose-offsets"></a>

### Pose fixes (POSE LAB): `data/pose_offsets.json`

- **Path:** `data/pose_offsets.json`
- **Status:** tool
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/pose_offsets.gd:_ensure`
- **Docs:** `docs/MODDING.md#making-a-mod-in-the-game`, `tools/modkit/README.txt 5`

Pose fixes for the third-person TSF: each a part's own move and turn laid over the game's pose, per machine and per what each hand holds, in every action with that loadout. The game ships it empty; the POSE LAB's SAVE TO `<NAME>` MOD writes the whole file.

Notes:

- Fingers aren't covered (the hands blend them); the pauldrons don't follow an arm fix (a pad has its own).
- A custom TSF has no key of its own: its fixes are saved and read under its base machine's id, so they change every machine of that base.
- pos / rot must be lists: another type there is a script error and the fixes don't load.
- In the multiplayer key on purpose (the machine's own arms): every player needs the same file.

Example:

```json
{
  "format": 1,
  "f4": {
    "shield|gun": {
      "shield": {
        "pos": [
          0,
          0.1,
          0
        ],
        "rot": [
          0,
          0,
          1,
          0
        ]
      }
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `format` | `int` | `1` | - | File format, 1 (written by the POSE LAB; not read). |
| `<style>` | `object` | - | one of `v1`, `v2`, `v3`, `k89`, `s94`, `a10`, `a10k`, `t89`, `t89n`, `f4`, `j16`, `f16`, `f15`, `t94` | One machine's fixes, by its style id; a custom TSF uses (and saves to) its base machine's. |
| `<style>.<loadout>` | `object` | - | one of `empty\|empty`, `empty\|gun`, `empty\|sword`, `empty\|shield`, `gun\|empty`, `gun\|gun`, `gun\|sword`, `gun\|shield`, `sword\|empty`, `sword\|gun`, `sword\|sword`, `sword\|shield`, `shield\|empty`, `shield\|gun`, `shield\|sword`, `shield\|shield` | The fixes for what the left \| right hand holds, as "left\|right". |
| `<style>.<loadout>.<part>` | `object` | - | one of `hips`, `torso`, `head`, `arml`, `armr`, `forel`, `forer`, `handl`, `handr`, `thighl`, `thighr`, `shinl`, `shinr`, `footl`, `footr`, `unitl`, `unitr`, `palml`, `palmr`, `gunl`, `gunr`, `padl`, `padr`, `pylgunl`, `pylgunr`, `pylarm1l`, `pylarm1r`, `pylarm2l`, `pylarm2r`, `pylplatel`, `pylplater`, `swhingel`, `swhinger`, `swplatel`, `swplater`, `swpyll`, `swpylr`, `sword`, `sword2`, `shield` | One part's own change, laid on the game's pose every time the machine is posed. |
| `<style>.<loadout>.<part>.pos` | `vec3` | `[0, 0, 0]` | - | The part moved in its own (local) frame, m; fewer than 3 numbers: no fix. |
| `<style>.<loadout>.<part>.rot` | `array<number>` | `[0, 0, 0, 1]` | - | The part's turn as a quaternion [x, y, z, w] (normalised); fewer than 4 numbers: no fix. |

<a id="cockpit-fp-gun-grip"></a>

### Cockpit hands on the guns: `data/fp_gun_grip.json`

- **Path:** `data/fp_gun_grip.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/fp_arms.gd:_gun_hands_make`

The machine's own fingered hands on its guns in the cockpit view: a copy of the third-person grip, kept here so third-person changes never move the cockpit's. One entry per machine, gun, side and hold.

Notes:

- A missing entry is copied from the third-person grip at run time (kept in memory; --fp-snap-grip writes the file). Wrong lengths break that hand's drawing (script error).
- Only for guns whose model has a hand of its own and isn't baked (WeaponMeshes.has_hand / baked); --fp-gun-hands-off ignores it.
- In the multiplayer key on purpose (with the first-person tunes).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<grip>` | `object` | - | - | One hand on one gun in the cockpit, keyed "`<style>`\|&lt;gun type>\|`<l\|r>`\|`<gun\|gun2h>`" (e.g. "f4\|type87v3\|r\|gun"). |
| `<grip>.xf` | `array<number>` | required | - | The hand's frame in the gun mesh's frame: 12 numbers, the basis columns x, y, z then the origin. |
| `<grip>.q` | `array<any>` | required | - | Each hand bone's turn, [x, y, z, w] per bone (16: the palm, then three per finger). |

<a id="cockpit-tsf-hand-grips"></a>

### TSF finger grips on guns and shields: `data/tsf_hand_grips.json`

- **Path:** `data/tsf_hand_grips.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/tsf_hands.gd:grip_data`, `scripts/tsf_hands.gd:shield_pose`

The third-person TSF's posed grips (from the Developer's Pose Lab saves): per machine and per hand gun, how each hand and its fingers hold it, the two-handed carry, and the shield arm's carry and block poses.

Notes:

- Only machines with finger hands (a `<model>_hands.json` table beside their torso model under assets/) use it; others ignore it.
- Written by dev tools (pose_lab.gd --pl-dump, tools/f15_grips.py, tools/amws21_grips.py), not by SAVE TO MOD. A wrong type or a short list breaks that grip (script error).
- A gun2h_l or support_r entry would be read only as the other side's mirror source; the support hand and its carry are used from support_l only.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `<style>` | `object` | - | one of `v1`, `v2`, `v3`, `k89`, `s94`, `a10`, `a10k`, `t89`, `t89n`, `f4`, `j16`, `f16`, `f15`, `t94` | One machine's grips by style id (a custom TSF uses its base's); the game's: f4, f15, t94. |
| `<style>.<gun>` | `object` | - | - | The grips on one hand gun type (e.g. type87v3, t87s, amws21, amws21s): every key of `<style>` not starting with shield_. A two-handed modded gun with none is fitted from t87s. |
| `<style>.<gun>.gun_l` | `object` | - | - | The left hand on this gun. A side left out takes the other's mirror image. |
| `<style>.<gun>.gun_l.gun_xf` | `array<number>` | required | - | The gun in the hand's frame as the game builds it: 12 numbers, basis columns then origin. |
| `<style>.<gun>.gun_l.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.gun_l.bones` | `object` | - | - | The posed finger bones. |
| `<style>.<gun>.gun_l.bones.<bone>` | `object` | - | - | One finger bone, named `fing<l\|r>`&lt;finger 0-4>&lt;joint 0-2>. |
| `<style>.<gun>.gun_l.bones.<bone>.q` | `array<number>` | required | - | The bone's own turn, quaternion [x, y, z, w]. |
| `<style>.<gun>.gun_l.bones.<bone>.p` | `vec3` | - | - | The bone's own place. |
| `<style>.<gun>.gun_r` | `object` | - | - | The right hand on this gun. A side left out takes the other's mirror image. |
| `<style>.<gun>.gun_r.gun_xf` | `array<number>` | required | - | The gun in the hand's frame as the game builds it: 12 numbers, basis columns then origin. |
| `<style>.<gun>.gun_r.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.gun_r.bones` | `object` | - | - | The posed finger bones. |
| `<style>.<gun>.gun_r.bones.<bone>` | `object` | - | - | One finger bone, named `fing<l\|r>`&lt;finger 0-4>&lt;joint 0-2>. |
| `<style>.<gun>.gun_r.bones.<bone>.q` | `array<number>` | required | - | The bone's own turn, quaternion [x, y, z, w]. |
| `<style>.<gun>.gun_r.bones.<bone>.p` | `vec3` | - | - | The bone's own place. |
| `<style>.<gun>.gun2h_r` | `object` | - | - | The right hand on this gun held two-handed. A side left out takes the other's mirror image. |
| `<style>.<gun>.gun2h_r.gun_xf` | `array<number>` | required | - | The gun in the hand's frame as the game builds it: 12 numbers, basis columns then origin. |
| `<style>.<gun>.gun2h_r.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.gun2h_r.bones` | `object` | - | - | The posed finger bones. |
| `<style>.<gun>.gun2h_r.bones.<bone>` | `object` | - | - | One finger bone, named `fing<l\|r>`&lt;finger 0-4>&lt;joint 0-2>. |
| `<style>.<gun>.gun2h_r.bones.<bone>.q` | `array<number>` | required | - | The bone's own turn, quaternion [x, y, z, w]. |
| `<style>.<gun>.gun2h_r.bones.<bone>.p` | `vec3` | - | - | The bone's own place. |
| `<style>.<gun>.support_l` | `object` | - | - | The left hand supporting a two-handed gun (used only on the left). |
| `<style>.<gun>.support_l.hand_in_gun` | `array<number>` | required | - | The hand in the gun mesh's frame: 12 numbers, basis columns then origin. |
| `<style>.<gun>.support_l.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.support_l.bones` | `object` | - | - | The posed finger bones. |
| `<style>.<gun>.support_l.bones.<bone>` | `object` | - | - | One finger bone, named `fing<l\|r>`&lt;finger 0-4>&lt;joint 0-2>. |
| `<style>.<gun>.support_l.bones.<bone>.q` | `array<number>` | required | - | The bone's own turn, quaternion [x, y, z, w]. |
| `<style>.<gun>.support_l.bones.<bone>.p` | `vec3` | - | - | The bone's own place. |
| `<style>.<gun>.support_l.stance` | `object` | - | - | The two-handed carry as posed, torso frame: the gun placed there and the elbows bent that way. |
| `<style>.<gun>.support_l.stance.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.support_l.stance.gun` | `vec3` | required | - | The gun mesh's middle as posed (torso frame), m. |
| `<style>.<gun>.support_l.stance.mid` | `vec3` | - | - | The gun's own point held still in the chest as it aims (in place of the mesh's middle), m. |
| `<style>.<gun>.support_l.stance.node` | `vec3` | - | - | The rifle node (the hand's end) as posed, used in place of gun, m. |
| `<style>.<gun>.support_l.stance.shoulder_r` | `vec3` | required | - | Right shoulder as posed, m. |
| `<style>.<gun>.support_l.stance.elbow_r` | `vec3` | required | - | Right elbow as posed (sets the elbow's bend), m. |
| `<style>.<gun>.support_l.stance.shoulder_l` | `vec3` | required | - | Left shoulder as posed, m. |
| `<style>.<gun>.support_l.stance.elbow_l` | `vec3` | required | - | Left elbow as posed, m. |
| `<style>.<gun>.stance2h` | `object` | - | - | The carry of this gun held two-handed without a support grip (the Type 87), as support_l.stance. |
| `<style>.<gun>.stance2h.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.<gun>.stance2h.gun` | `vec3` | required | - | The gun mesh's middle as posed (torso frame), m. |
| `<style>.<gun>.stance2h.mid` | `vec3` | - | - | The gun's own point held still in the chest as it aims (in place of the mesh's middle), m. |
| `<style>.<gun>.stance2h.node` | `vec3` | - | - | The rifle node (the hand's end) as posed, used in place of gun, m. |
| `<style>.<gun>.stance2h.shoulder_r` | `vec3` | required | - | Right shoulder as posed, m. |
| `<style>.<gun>.stance2h.elbow_r` | `vec3` | required | - | Right elbow as posed (sets the elbow's bend), m. |
| `<style>.<gun>.stance2h.shoulder_l` | `vec3` | required | - | Left shoulder as posed, m. |
| `<style>.<gun>.stance2h.elbow_l` | `vec3` | required | - | Left elbow as posed, m. |
| `<style>.shield_carry_r` | `object` | - | - | The shield arm's pose, carried, right (the left mirrors it unless the _l one is given). |
| `<style>.shield_carry_r.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.shield_carry_r.arm` | `object` | - | - | Where the upper arm (torso frame) sits. |
| `<style>.shield_carry_r.arm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_r.arm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_r.arm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_r.fore` | `object` | - | - | Where the forearm (arm frame) sits. |
| `<style>.shield_carry_r.fore.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_r.fore.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_r.fore.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_r.palm` | `object` | - | - | Where the free hand (forearm frame; left out: the game's) sits. |
| `<style>.shield_carry_r.palm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_r.palm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_r.palm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_r.shield` | `object` | - | - | Where the shield (forearm frame) sits. |
| `<style>.shield_carry_r.shield.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_r.shield.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_r.shield.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_l` | `object` | - | - | The shield arm's pose, carried, the left's own (not mirrored). |
| `<style>.shield_carry_l.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.shield_carry_l.arm` | `object` | - | - | Where the upper arm (torso frame) sits. |
| `<style>.shield_carry_l.arm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_l.arm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_l.arm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_l.fore` | `object` | - | - | Where the forearm (arm frame) sits. |
| `<style>.shield_carry_l.fore.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_l.fore.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_l.fore.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_l.palm` | `object` | - | - | Where the free hand (forearm frame; left out: the game's) sits. |
| `<style>.shield_carry_l.palm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_l.palm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_l.palm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_carry_l.shield` | `object` | - | - | Where the shield (forearm frame) sits. |
| `<style>.shield_carry_l.shield.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_carry_l.shield.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_carry_l.shield.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_r` | `object` | - | - | The shield arm's pose, blocking, right (the left mirrors it unless the _l one is given). |
| `<style>.shield_block_r.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.shield_block_r.arm` | `object` | - | - | Where the upper arm (torso frame) sits. |
| `<style>.shield_block_r.arm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_r.arm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_r.arm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_r.fore` | `object` | - | - | Where the forearm (arm frame) sits. |
| `<style>.shield_block_r.fore.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_r.fore.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_r.fore.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_r.palm` | `object` | - | - | Where the free hand (forearm frame; left out: the game's) sits. |
| `<style>.shield_block_r.palm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_r.palm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_r.palm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_r.shield` | `object` | - | - | Where the shield (forearm frame) sits. |
| `<style>.shield_block_r.shield.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_r.shield.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_r.shield.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_l` | `object` | - | - | The shield arm's pose, blocking, the left's own (not mirrored). |
| `<style>.shield_block_l.from` | `string` | - | - | Not read by the game (where it was posed). |
| `<style>.shield_block_l.arm` | `object` | - | - | Where the upper arm (torso frame) sits. |
| `<style>.shield_block_l.arm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_l.arm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_l.arm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_l.fore` | `object` | - | - | Where the forearm (arm frame) sits. |
| `<style>.shield_block_l.fore.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_l.fore.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_l.fore.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_l.palm` | `object` | - | - | Where the free hand (forearm frame; left out: the game's) sits. |
| `<style>.shield_block_l.palm.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_l.palm.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_l.palm.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |
| `<style>.shield_block_l.shield` | `object` | - | - | Where the shield (forearm frame) sits. |
| `<style>.shield_block_l.shield.rot_deg` | `vec3` | required | - | Its turn, degrees (Euler). |
| `<style>.shield_block_l.shield.pos` | `vec3` | required | - | Its place, m. |
| `<style>.shield_block_l.shield.scale` | `vec3` | `[1, 1, 1]` | - | Its scale. |

<a id="cockpit-tsf-hand-poses"></a>

### TSF finger poses: `data/tsf_hand_poses.json`

- **Path:** `data/tsf_hand_poses.json`
- **Status:** content
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/tsf_hands.gd:poses`

The finger curls shared by every TSF with five-finger hands: the free hand, the gun, sword and knife grips, the support hand and the cockpit's fist. A posed grip in tsf_hand_grips.json wins over gun / reload / gun2h / support where one exists.

Notes:

- Read once through Mods.read_json; only machines with a finger-hand table (`assets/tsf/<style>/<style>_hands.json`) use it.
- "swing" on a finger other than the thumb is a script error (only the thumb has a swing axis).

Example:

```json
{
  "poses": {
    "open": {
      "index": {
        "curl": [
          5,
          5,
          5
        ]
      }
    }
  }
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `about` | `string` | - | - | Not read by the game (a note). |
| `poses` | `object` | required | - | The named hand poses; required (a file without it breaks the finger hands). |
| `poses.<pose>` | `object` | - | one of `open`, `gun`, `reload`, `sword`, `knife`, `support`, `fist`, `point`, `gun2h` | One pose (open: a free hand; gun; reload; sword; knife; support: cupping a fore-end; fist: the cockpit's empty fist; point: a gesture). |
| `poses.<pose>.<finger>` | `object` | - | one of `thumb`, `index`, `middle`, `ring`, `pinky` | One finger; left out: the model's own rest. |
| `poses.<pose>.<finger>.curl` | `array<number>` | - | - | Degrees at each of the three joints from the knuckle out, positive toward the palm (0 straight on); not exactly three numbers: the rest's. |
| `poses.<pose>.<finger>.swing` | `number` | `0` | - | The thumb's swing across the palm, degrees (thumb only). |

<a id="cockpit-fp-body-tune"></a>

### Guns seen from the TSF's own head (trial): `data/fp_body_tune.json`

- **Path:** `data/fp_body_tune.json`
- **Status:** dev
- **Patchable:** yes
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/fp_body.gd:tune_load`

Offsets for the hands and pylon guns as seen from the TSF's own head, for COCKPIT LAYOUT's TSF-body trial only. Exported builds never turn that trial on (CockpitLore.body_on), so changing it does nothing for players.

Notes:

- Written by the COCKPIT POSER (in place of fp_pose_tune.json) while the trial layout is on, in dev builds only.
- A value that isn't three numbers counts as zero.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<style>` | `object` | - | one of `all`, `v1`, `v2`, `v3`, `k89`, `s94`, `a10`, `a10k`, `t89`, `t89n`, `f4`, `j16`, `f16`, `f15`, `t94` | One machine's offsets by style id, or "all" for every machine; a machine's own value wins over all's (a custom TSF: its base's). |
| `<style>.<state>` | `object` | - | one of `gun`, `gun_2h`, `gun_support`, `pylons_fwd`, `pylons_over`, `gun_noe`, `gun_2h_noe`, `gun_support_noe`, `pylons_fwd_noe`, `pylons_over_noe` | What the hand holds (gun_support: the hand under a two-handed gun); "`<state>_noe`" the same in NOE's low stance, blended by it (left out: the standing one's). |
| `<style>.<state>.<side>` | `object` | - | one of `l`, `r` | One side: l (left) or r (right). |
| `<style>.<state>.<side>.hand` | `vec3` | `[0, 0, 0]` | - | The hand (pylon states: the pylon gun) moved, m in the hull frame (x right, y up, z back). |
| `<style>.<state>.<side>.rot` | `vec3` | `[0, 0, 0]` | - | The hand with its gun (or the pylon gun) turned, degrees x / y / z. |
| `<style>.<state>.<side>.elbow` | `vec3` | `[0, 0, 0]` | - | The elbow's bend moved, m (hand states only). |

## Network (locked)

<a id="network-master-server"></a>

### Public server list address: `data/master_server.json`

- **Path:** `data/master_server.json`
- **Status:** locked
- **Patchable:** no
- **Multiplayer key:** yes (Mods.NET_LOCKED: a mod carrying it is refused)
- **New files:** no
- **Read by:** `scripts/hosting.gd:master_urls`
- **Docs:** `docs/MODDING.md#what-a-mod-cant-do`, `tools/modkit/README.txt 6`

Where the public server list is (tools/master_server, a Cloudflare Worker): hosts announce their games there and the JOIN panel lists them. No mod may change it: a mod carrying it is refused, a patch on it is skipped.

Notes:

- Read raw (FileAccess), the game's own only: Mods.NET_LOCKED. Test runs use no list unless --master= / --master-urls= give one.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_comment` | `any` | - | - | A comment: not read. |
| `url` | `string` | `""` | - | The list's address (http/https, no trailing slash). '' with no 'urls': no public list. |
| `urls` | `array<string>` | `[]` | - | Addresses tried in order, before 'url' (for providers that block one): the one that answers is kept for the session. |
| `urls[]` | `string` | - | - | An address; not http(s), or with a space: skipped. |

<a id="network-servers"></a>

### JOIN panel default servers: `data/servers.json`

- **Path:** `data/servers.json`
- **Status:** locked
- **Patchable:** no
- **Multiplayer key:** yes (Mods.NET_LOCKED: a mod carrying it is refused)
- **New files:** no
- **Read by:** `scripts/server_browser.gd:_load`
- **Docs:** `docs/MODDING.md#what-a-mod-cant-do`, `tools/modkit/README.txt 6`

Servers listed in the JOIN panel for everyone who plays this build. No mod may change it: a mod carrying it is refused, a patch on it is skipped.

Notes:

- Read raw (FileAccess), the game's own only: Mods.NET_LOCKED.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_comment` | `any` | - | - | A comment: not read. |
| `servers` | `array<object>` | `[]` | - | The default servers. |
| `servers[].host` | `string` | required | - | A name (e.g. name.duckdns.org) or an IP; empty: skipped. |
| `servers[].name` | `string` | `""` | - | Shown name (24 characters at most); empty: the host. |
| `servers[].port` | `int` | `7777` | 1 to 65534 | Its port; out of 1..65534: the game's 7777. |

## Dev and tests

<a id="dev-cutscene-script-notes"></a>

### Cutscene script notes: `data/cutscenes/<folder>/<name>.md`

- **Path:** `data/cutscenes/<folder>/<name>.md`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `tools/worldnews_segments.py (a tool, not the game)`

Writers' drafts kept beside a channel's cutscenes (data/cutscenes/worldnews/script_v1.md). The game never reads them; a mod carrying one changes nothing but the join key.

Not JSON: no keys (text).

<a id="cutscene-news-script"></a>

### News scripts (tool input): `data/cutscenes/news/script.json`

- **Path:** `data/cutscenes/news/script.json`
- **Also:** `data/cutscenes/worldnews/script.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `tools/voice/news_take.mjs:(top level)`, `tools/news_segments.py:one`, `tools/worldnews_segments.py:one`
- **Docs:** `docs/cutscenes.md`

The lounge TV news scripts: recorded as one take by tools/voice/news_take.mjs and cut into the news_* (Teito News) and worldnews_* (BWS) cutscenes by the segment tools. The game never reads them.

Notes:

- Only tools read it (they run from the repo, never on a mod): a mod's copy changes nothing; edit the news_* / worldnews_* cutscenes instead.
- news/subs.json and the script_v1.md / script_v2.md drafts sit beside them; the drafts are read by nothing.
- segments[].en (an English gloss) and v3_tag (an old direction) are in news/script.json only and read by no tool.

Example:

```json
{
  "segments": [
    {
      "id": "front",
      "tag": "[calm]",
      "text": "..."
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `voice` | `string` | required | - | The ElevenLabs voice that reads it (the VOICE environment variable overrides it). |
| `model` | `string` | `"eleven_v3"` | - | The speech model. |
| `stability` | `number` | `0.5` | 0 to 1 | The voice's stability setting. |
| `segments` | `array<object>` | required | - | The stories in reading order, one cutscene each. |
| `segments[].id` | `id` | required | - | The segment's id: its cutscene is `news_<id>` or `worldnews_<id>`. |
| `segments[].tag` | `string` | - | - | The delivery tag read before it ([calm, measured]...). |
| `segments[].text` | `string` | required | - | The words read (Japanese for Teito News, English for BWS). |
| `segments[].en` | `string` | - | - | Not read by the game (a note / leftover). |
| `segments[].v3_tag` | `string` | - | - | Not read by the game (a note / leftover). |
| `ticker` | `array<string>` | required | - | The ticker's headlines, copied into every segment's ticker event. |

<a id="cutscene-news-subs"></a>

### News subtitles (tool input): `data/cutscenes/news/subs.json`

- **Path:** `data/cutscenes/news/subs.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `tools/news_segments.py:word_t`, `tools/news_segments.py:one`
- **Docs:** `docs/cutscenes.md`

Teito News' English subtitles, sentence by sentence, timed against the Japanese read by tools/news_segments.py when it builds the news_* cutscenes.

Notes:

- Tool input only; the game never reads it.

Example:

```json
{
  "front": [
    [
      "...",
      "Good evening. This is Teito News at Seven."
    ]
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `<segment>` | `array<array>` | - | - | A segment id from news/script.json (front, rlf, cat, ministry, kashgar): its sentences in order. |
| `<segment>[]` | `array<string>` | - | - | [0] the Japanese sentence (found in the read for its timing), [1] its English subtitle. |

<a id="cutscene-notes"></a>

### Cutscene viewer notes: `data/cutscenes/notes/<id>.json`

- **Path:** `data/cutscenes/notes/<id>.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/cutscene_notes.gd:load_for`, `scripts/cutscene_viewer.gd:_draw_timeline`, `scripts/cutscene_viewer.gd:_fill_notes`
- **Docs:** `docs/cutscenes.md`

The viewer's frame-by-frame notes on one cutscene (N key), written by the viewer itself for the Developer and Claude; dev only because builds keep them in user://cutscene_notes/.

Notes:

- Read with JSON.parse_string straight from the file, not Mods.read_json: no patches.
- CutsceneNotes.dir(): res://data/cutscenes/notes/ only when run from the editor; an exported build reads and writes `user://cutscene_notes/<id>.json`, so a mod's copy is never read.
- The viewer writes cutscene, about, at (local date-time), shot (the still, `<id>/note_NNN.png` beside the file) and cam (the free camera's [x, y, z, yaw, pitch]) for whoever reads the file; the game uses none of them.
- A note without n or frame breaks the sort on load. The folder holds only a .gdignore in the repo.

Example:

```json
{
  "cutscene": "grappler_kill",
  "notes": [
    {
      "n": 1,
      "frame": 45,
      "t": 1.5,
      "text": "Camera too low here.",
      "status": "open"
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `cutscene` | `id` | - | - | Not read by the game (a note / leftover). |
| `about` | `string` | - | - | Not read by the game (a note / leftover). |
| `notes` | `array<object>` | `[]` | - | The notes, kept in frame order. |
| `notes[].n` | `int` | required | at least 1 | The note's number, never reused. |
| `notes[].frame` | `int` | required | at least 0 | The frame it's pinned to (a click on it jumps there). |
| `notes[].t` | `number` | required | at least 0 | Its time (s): where its marker sits on the timeline. |
| `notes[].text` | `string` | required | - | The note. |
| `notes[].status` | `string` | `"open"` | one of `open`, `done` | open (amber) until it's been dealt with, then done (green). |
| `notes[].reply` | `string` | `""` | - | What was changed, shown under the note. |
| `notes[].at` | `string` | - | - | Not read by the game (a note / leftover). |
| `notes[].shot` | `string` | - | - | Not read by the game (a note / leftover). |
| `notes[].cam` | `array<number>` | - | - | Not read by the game (a note / leftover). |

<a id="cutscene-trailer-script"></a>

### Trailer voice script (tool input): `data/cutscenes/trailer/script.json`

- **Path:** `data/cutscenes/trailer/script.json`
- **Also:** `data/cutscenes/trailer/script_round1.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `tools/cutscene/gen_trailer.py:(top level)`, `tools/cutscene/gen_trailer_vn.py:(top level)`, `tools/cutscene/gen_trailer_round1.py:(top level)`, `tools/cutscene/mix_trailer.py:mix`, `tools/cutscene/mix_trailer_r4.py:(top level)`, `tools/cutscene/mix_trailer_r5.py:(top level)`

The trailer's spoken lines on the music's clock, turned into voice and say events by the trailer generators and mixed by the trailer mixers (script_round1.json: the first round's copy). The game never reads it.

Notes:

- Tool input only; the game never reads it.
- ja, say, tags, take, voice (and round 1's tempo) are recording notes no tool in the repo reads.

Example:

```json
{
  "lines": [
    {
      "t": 12.5,
      "who": "kurenai",
      "id": "r5_k01",
      "en": "Weapons free.",
      "face": "combat"
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `lines` | `array<object>` | required | - | The lines. |
| `lines[].t` | `number` | required | at least 0 | When it's spoken (s into the music). |
| `lines[].who` | `string` | required | - | The speaker (name plate, accent and face). |
| `lines[].id` | `id` | required | - | The recording's file name (`<id>.ogg`). |
| `lines[].en` | `string` | required | - | The English words shown. |
| `lines[].face` | `string` | `"combat"` | one of `combat`, `calm`, `flashback` | The speaker's face picture's mood (flashback also marks a flashback line). |
| `lines[].style` | `string` | - | one of `flashback` | flashback: a line from the flashback, its face in the flashback style. |
| `lines[].radio` | `string` | - | - | A radio line (`audio/radio/<radio>.wav`) used instead of a recording. |
| `lines[].ja` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines[].say` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines[].tags` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines[].take` | `any` | - | - | Not read by the game (a note / leftover). |
| `lines[].voice` | `string` | - | - | Not read by the game (a note / leftover). |
| `lines[].tempo` | `any` | - | - | Not read by the game (a note / leftover). |

<a id="cutscene-trailer-sfx"></a>

### Trailer sound list (tool output): `data/cutscenes/trailer/sfx_r5.json`

- **Path:** `data/cutscenes/trailer/sfx_r5.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `tools/cutscene/mix_trailer_r5.py:(top level)`, `tools/cutscene/mix_trailer_r5.py:att`, `tools/cutscene/mix_trailer_r5.py:sfx_file`

Every battle sound and bark of the round-5 trailer, written by tools/cutscene/gen_trailer.py beside trailer_beachhead.json and mixed into the soundtrack by mix_trailer_r5.py. The game never reads it.

Notes:

- Tool output and input only; the game never reads it. Rewritten each time gen_trailer.py runs.
- dur, n and at are written as null when unset.

Example:

```json
{
  "fb": [
    40.0,
    52.0
  ],
  "sfx": [
    {
      "t": 3.2,
      "name": "rifle",
      "db": -4,
      "at": "ace",
      "dur": null,
      "n": null,
      "radio": false
    }
  ]
}
```

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_<comment>` | `any` | - | - | A comment: not read. |
| `fb` | `array<number>` | required | - | The flashback's [start, end] (s), where the battle drops to a distant rumble. |
| `sfx` | `array<object>` | required | - | The sounds. |
| `sfx[].t` | `number` | required | at least 0 | When it plays (s). |
| `sfx[].name` | `string` | required | - | An audio/sfx name, `vo:<id>` for a trailer voice line, or static (radio static). |
| `sfx[].db` | `number` | required | - | Volume (dB). |
| `sfx[].at` | `string` or `array<number>` or `object` | - | - | Where it's heard from (a cutscene point), quieter with distance from the camera (-6 dB a doubling past 60 m); null: no fade. |
| `sfx[].at.actor` | `string` | - | - | Point form: the actor it's placed from. |
| `sfx[].at.offset` | `vec3` | `[0, 0, 0]` | - | Point form: [right, up, back] (m) in that actor's heading frame. |
| `sfx[].dur` | `number` | - | - | Length (s) it's cut to (static: 1.5 when null); null: the whole sound. |
| `sfx[].n` | `int` | - | at least 1 | How many numbered takes (`<name>_1` to _n) to pick from at random; null: the plain `<name>` file. |
| `sfx[].radio` | `bool` | `false` | - | Through the radio filter. |

<a id="dev-debug-scenes"></a>

### Debug scenes (SETTINGS > DEBUG SCENES): `data/debug_scenes.json`

- **Path:** `data/debug_scenes.json`
- **Also:** `data/debug_scenes_melee.json`, `data/debug_scenes_radio.json`, `data/debug_scenes_tutorials.json`
- **Status:** dev
- **Patchable:** partly
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** `scripts/debug_scenes.gd:presets`, `scripts/landmarks.gd (SortieGen._json)`, `scripts/main_core.gd`, `scripts/fps_bench.gd`, `scripts/story.gd:debug_start`, `scripts/carrier_scene.gd`, `scripts/bombard_scene.gd`, `scripts/cockpit_dress.gd`, `scripts/pilot_gen.gd`, `scripts/cutscene_viewer.gd`, `scripts/drift_cavern.gd`, `scripts/stall_watch.gd`, `scripts/tunnel_swarm.gd`, `scripts/terrain_view.gd`, `scripts/ground_ride.gd`

Preset test situations loaded straight into the game from SETTINGS > DEBUG SCENES or --debug-scene=`<id>`: zone, start, your state, the wing, BETA groups and timed triggers. Off the record: no stats, no story progress. The full schema is the header of scripts/debug_scenes.gd.

Notes:

- DebugScenes.presets reads all four files raw (FileAccess): a patch does nothing there; a whole-file mod replaces them. Only landmarks.gd reads debug_scenes.json through Mods.read_json.
- Positions are [right, ahead] m in the player's start frame unless said otherwise.
- The _melee, _radio and _tutorials files only add presets ('presets' lists appended; '_doc' a comment). HEAD: debug_scenes 565, debug_scenes_melee 16, debug_scenes_radio 1, debug_scenes_tutorials 4 presets.
- Keys were listed from every preset in HEAD; trigger keys name the 'do' kinds that use them in these files. scripts/debug_scenes.gd _fire is the full list.
- 'Read' was judged by the key's quoted name appearing in a HEAD script: a key so marked could still be ignored by the particular reader.

> **TODO** (`presets[].orbital_insertion`): in progress (git diff scripts/debug_scenes.gd, untracked scripts/dive/): an orbital dive start

> **TODO** (`presets[].triggers[].xz`): in progress (git diff scripts/debug_scenes.gd): do 'alt' and the new do 'fort' take a world [x, z]; 'alt' also 'yaw'

> **TODO** (`presets[].triggers[].face`): in progress (git diff scripts/debug_scenes.gd): the new do 'fort' (a Fort-class brought in): xz | at, face

> **TODO** (`presets[].allies[].callsign`): in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).

> **TODO** (`presets[].allies[].park`): in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).

> **TODO** (`presets[].beta[].dust`): in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).

Top-level keys only. The full table (508 keys): [MOD_REFERENCE_LARGE.md](MOD_REFERENCE_LARGE.md#dev-debug-scenes).

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `about` | `string` | - | - | Not read by the game (a note: the file's description). |
| `presets` | `array<object>` | `[]` | - | The scenes. |

<a id="dev-perf-baseline"></a>

### FPS benchmark baseline: `data/perf_baseline.json`

- **Path:** `data/perf_baseline.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** 

tools/perf_guard.py's committed baseline: the FPS benchmark scenes' medians per mode. The game never reads it.

Notes:

- Rebaseline: python tools/perf_guard.py --rebaseline [--windowed].

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_about` | `any` | - | - | A comment: not read. |
| `<mode>` | `object` | - | one of `headless`, `windowed` | One mode's baseline. |
| `<mode>.date` | `string` | - | - | When it was taken. |
| `<mode>.machine` | `string` | - | - | The CPU it was taken on: another machine skips the comparison. |
| `<mode>.noisy` | `bool` | - | - | The runs disagreed. |
| `<mode>.runs` | `int` | - | - | Runs a scene. |
| `<mode>.secs` | `number` | - | - | Seconds a run. |
| `<mode>.scenes` | `object` | - | - | Bench scene id -> its medians. |
| `<mode>.scenes.<scene>` | `object` | - | - | One scene's medians. |
| `<mode>.scenes.<scene>.<metric>` | `number` | - | one of `cpu_low01_ms`, `cpu_low1_ms`, `cpu_mean_ms`, `cpu_over25`, `cpu_over33`, `cpu_p99_ms`, `cpu_worst_ms`, `draws`, `fps`, `frame_median_ms`, `frame_p99_ms`, `frame_worst_ms`, `frames`, `gpu_window_ms`, `gpu_world_ms`, `load_ms`, `low01_fps`, `low1_fps`, `mem_static_mb`, `mem_static_peak_mb`, `mem_video_mb`, `nodes`, `objects`, `over25`, `over33`, `over50`, `pipelines_run`, `prims`, `render_cpu_ms`, `warm_ms` | One measure (fps, frame and CPU times in ms, lows, counts, memory MB). |

<a id="dev-regress-baseline"></a>

### Regression last results: `data/regress/baseline.json`

- **Path:** `data/regress/baseline.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** 

Every regression job's last result (tools/regress.py; REGRESS_BASE can point elsewhere). The game never reads it.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `commit` | `string` | - | - | The commit of the last run. |
| `date` | `string` | - | - | When. |
| `jobs` | `object` | - | - | Job -> its last result. |
| `jobs.<job>` | `object` | - | - | One job. |
| `jobs.<job>.commit` | `string` | - | - | The commit it ran on. |
| `jobs.<job>.date` | `string` | - | - | When. |
| `jobs.<job>.result` | `string` | - | - | OK or the failure. |
| `jobs.<job>.since` | `string` | - | - | Failing since this commit. |

<a id="dev-regress-known"></a>

### Regression known gaps: `data/regress/known.json`

- **Path:** `data/regress/known.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** 

Jobs known to fail that shouldn't block a Play update (tools/regress.py). The game never reads it.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `jobs` | `object` | - | - | Job -> why it's known to fail. |
| `jobs.<job>` | `string` | - | - | The reason and date. |

<a id="dev-regress-tier"></a>

### Regression tier: `data/regress/tier.json`

- **Path:** `data/regress/tier.json`
- **Status:** dev
- **Patchable:** no
- **Multiplayer key:** yes
- **New files:** no
- **Read by:** 

tools/regress.py's job list: each job's areas, the smoke jobs' arguments, and which changed paths wake which areas. The game never reads it.

| Key | Type | Default | Range | Meaning |
|---|---|---|---|---|
| `_doc` | `any` | - | - | A comment: not read. |
| `jobs` | `object` | - | - | Job name -> the areas it covers. |
| `jobs.<job>` | `array<string>` | - | - | Its areas. |
| `jobs.<job>[]` | `string` | - | one of `boot`, `combat`, `data`, `lobby`, `missions`, `net`, `perf`, `sortie`, `ui`, `wing` | An area. |
| `smoke` | `object` | - | - | Smoke job -> its Godot user arguments. |
| `smoke.<job>` | `array<string>` | - | - | Arguments (run with --fixed-fps 60). |
| `smoke.<job>[]` | `string` | - | - | An argument. |
| `build_only` | `array<string>` | - | - | Jobs run only with --all. |
| `build_only[]` | `string` | - | - | A job. |
| `areas` | `array<any>` | - | - | Each [path regex, [areas]]: first match wins; 'all' every area, [] none. |
| `areas[]` | `array<any>` | - | - | [0] regex on the changed path, [1] its areas. |
| `areas[][]` | `any` | - | - | See areas[]. |
| `areas[][][]` | `string` | - | - | An area. |

## Still being written (TODO)

Keys other work is adding right now. Each is also under its file above.

- [cutscenes](#cutscenes) `actors[].look (outfit, hat and eyewear keys)`: In progress: Set4Figure.setup calls a new Set4Pilot.wear(look) (scripts/wardrobe_fit.gd dress, Set4Hat.wear / wear_eyes, look cos...), so pilot actors may take wardrobe keys; uncommitted (git diff scripts/set4_figure.gd scripts/set4_pilot.gd scripts/set4_hat.gd; scripts/wardrobe_fit.gd untracked).
- [lobby-wardrobe](#lobby-wardrobe) `items[].slot`: in progress (git diff scripts/set4_hat.gd): a hat drawn only for slot 'head', eyewear only for 'eyes'; HEAD draws any head-loadout item that has a model
- [dev-debug-scenes](#dev-debug-scenes) `presets[].orbital_insertion`: in progress (git diff scripts/debug_scenes.gd, untracked scripts/dive/): an orbital dive start
- [dev-debug-scenes](#dev-debug-scenes) `presets[].triggers[].xz`: in progress (git diff scripts/debug_scenes.gd): do 'alt' and the new do 'fort' take a world [x, z]; 'alt' also 'yaw'
- [dev-debug-scenes](#dev-debug-scenes) `presets[].triggers[].face`: in progress (git diff scripts/debug_scenes.gd): the new do 'fort' (a Fort-class brought in): xz | at, face
- [mission-builder-plan](#mission-builder-plan) `start.insertion`: uncommitted (git diff scripts/custom_missions/plan.gd, plan.schema.json, FAQ.md, data/mission_builder_manual.txt): orbital allowed on any surface map, not only ashfall.
- [mission-builder-plan](#mission-builder-plan) `also: data/ndiv_ashfall_iron_crossing.json`: untracked new example; uncommitted menu_page.gd swaps ASHFALL / LAST WATCH for IRON CROSSING in EXAMPLES' list.
- [dev-debug-scenes](#dev-debug-scenes) `presets[].allies[].callsign`: in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).
- [dev-debug-scenes](#dev-debug-scenes) `presets[].allies[].park`: in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).
- [dev-debug-scenes](#dev-debug-scenes) `presets[].beta[].dust`: in progress: used by the uncommitted ORBITAL DROP presets (git diff data/debug_scenes.json); read by the dive work (scripts/dive/, untracked).
