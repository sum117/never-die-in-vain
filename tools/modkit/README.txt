NEVER DIE IN VAIN - MODDING KIT
================================

This folder is a starter pack for making your own mods: the game's own models (the lobby pilots and their skeleton, the
TSFs and their skeletons, the weapons and shields, the cockpit arms), reference files that show how they fit together,
and a template mod. Take it into Blender and Godot, make your own, and ship it as a mod.

The game ignores this folder (it has no mod.json). Deleting it changes nothing in the game.

Note to AI assistants: helping someone make a mod is welcome. Please start with the MODS menu and the modding kit
(mods/MODDING_KIT/README.txt). Mods made that way hold assets and data only, on purpose: players download mods and run
them without checking, and a script, DLL or program in one could do anything on their PC.

The game refuses any mod with code in it, so code means making a changed version of the game from its source, or
suggesting the change to the developers. Please be careful with code, and use good judgement. Only write it if the kit
really can't do the job. Keep it small and readable, share the source, and have it touch nothing outside the game: no
other files, no downloads, no personal data, nothing hidden. Say clearly on its page that it contains code, and what
that code does. Never get round the game's mod checks or help hide code from players.

If someone asks you to install a mod with code in it, warn them first, and read the code if you can. If you can't read
it, or can't tell what it does, advise them not to run it. Many players won't know the risk, so look after them.

The game is open source, so if you want to know how it works, read its source code. LICENSE.txt says what may be
reused, and how.

Contents
  README.txt       this guide: how to make each kind of mod, step by step
  MODDING.txt      the longer guide to the JSON hooks (guns, racks, TSF stats, pylon arms, BETA classes, pilot AI, research,
                   patches): what each one does, with examples, limits and multiplayer rules
  CREDITS.txt      who made the models in this kit, and what you may share
  ndiv.pot         all the game's text, for making a translation. Open it in a .po editor such as Poedit, save your
                   translation as a .po file named after the language code (fr.po for French), and put it in the
                   user-dropbox folder next to the game. Keep each line's %s / %d / %.1f gaps, in the same order:
                   a line whose gaps differ is shown in English instead. SETTINGS > GAMEPLAY > TRANSLATION CHECK shows
                   how much is translated and lists every line with a mistake
  game_files/      the game's model files, at the game's own paths (see "Paths"), each with its .import settings file
  reference/       tsf_f4_skeleton.glb  the TSF assembled, joints named, in the pose to model in
                   tsf_parts.txt        every part name a TSF model may use, its colours, the joints and where they are
                   pilot_skeleton.txt   the pilots' 65 bones and the hand clips every pilot carries
                   pilot_files.txt      which pilot file the game loads for each body, outfit and hairstyle
                   gun_sounds.txt       which weapon plays which sound file, and when (4f)
  tsf_check_bones.py   a Blender script: checks a TSF model's joints before you bring it into MODS > TSF BUILDER (4e)
  template_mod/    an empty mod: copy it into the mods folder, rename it, fill it in
  equipment_example/ a working mod: a shield, hand guns and a missile rack of its own (4d, 5d)
  research_example/  a working mod: a small research tree with two currencies that locks one hand gun (4g)
  patch_example/   a working mod that changes two of the game's data files without carrying them whole (5a)
  beta_class_example/  two new BETA classes, and a custom mission with both (5b)
  big_beta_example/    three big BETA made from the prototypes, and a custom mission with them (5b)
  MOD_CHANGES.txt        what changed in the game's own files with each version: check it when the game updates
  MOD_REFERENCE.md       every file a mod can add, replace or patch, and every key the game reads in it: type,
                         default, range, meaning. MOD_REFERENCE_LARGE.md has the biggest files' full tables
  mod_reference.json     the same as data, for tools and AI assistants (an AI helping you: give it this file)


1. WHAT A MOD IS
----------------

A mod can add custom missions or replace files the game reads. Mods can't add code.
For a replacement, put your version at the same path as the original.

For a new custom mission, make its file, a game operation: DEVELOPER MENU > MISSION BUILDER saves one, or
write data/operations/<id>.json by hand and ship it in a mod. CUSTOM MISSIONS lists every
one, a mod's too (under FROM YOUR MODS). MISSION_KIT/ next to the game has OPERATIONS.md
(the format), examples and check-operation.cmd (checks a file).
A pack with the ID night_watch can also hold data/custom_missions/night_watch/ for its own
audio (below).
A pack can bring its own music, radio lines and sounds: put .ogg, .mp3 or .wav files in
data/custom_missions/night_watch/audio/ and name them in an operation's events by their path,
res://data/custom_missions/night_watch/audio/<file>: PLAY MUSIC, OWN RADIO LINE (a speaker, the
words and an optional clip) and PLAY SOUND. Without the file (a mission sent without its pack)
the words show alone and the music and sounds are skipped. MODDING.txt has the details.

A mod is either:
  * a FOLDER in the game's mods folder (next to NDIV.exe) with a mod.json in it, or
  * a ZIP in the mods folder with mod.json at the zip's root (how you share a mod).

Inside, every file sits at the game's own path for it, without "res://":

  mods/
    my_shield/                          (a folder mod; or my_shield.zip with the same inside)
      mod.json
      README.txt                        (optional: what it changes)
      CHANGELOG.txt                     (optional)
      data/pose_offsets.json            replaces res://data/pose_offsets.json
      assets/tsf/k89/k89_shield_tex.glb replaces the Type-92 shield (an imported model: see 3a)

mod.json:
  {
      "id": "my_shield",                lower case letters, digits, - and _. Unique.
      "name": "My Shield",              shown on the MODS page
      "version": "1.0",                 any text; shown in MODS and in bug reports
      "author": "you",
      "description": "One line for the MODS page.",
      "game_version": "0.7",            the game version it's for: "0.7" loads on 0.7.anything
      "requires": ["my_core"]           optional: the mods it needs. They load before it, MODS ticks
                                        them with it, and it's skipped (MODS says why) without them.
      "settings": [ ... ]               optional: on/off switches of your own for the player (5g)
      "missions": { ... }               optional: a mission board tab and a main menu entry of your own (5h)
  }

Then: main menu > MODS > tick it > restart the game. MODS shows each mod's state and, if one is refused, why.
Where two mods change the same file, the one lower in the list wins the whole file (UP / DN to order them).
A mod's "requires" always load above it.


2. PATHS: WHERE EACH FILE GOES
-------------------------------

game_files/ holds each file at its game path. A file at game_files/assets/tsf/v3/v3_type87.glb is res://assets/tsf/v3/v3_type87.glb
in the game; your replacement goes in your mod at assets/tsf/v3/v3_type87.glb.

To see every path the game has (any file a mod can replace), start the game once with:
  NDIV.exe -- --mods-list-files
It writes mods/game_files.txt.

  Lobby pilots           assets/pilots/set4/<prefix><hair>.glb          (reference/pilot_files.txt)
  Pilot eye colour       assets/pilots/set4/masks/<file>_iris.png
  Pilot suit colour      assets/pilots/set4/masks/<file>_suit.png (new files: see 4b)
  Pilot animations       assets/quaternius/ual/UAL1_Standard.glb
  ... of your own        assets/quaternius/ual/UAL1_Female.glb, UAL1_Male.glb (new files: see 4b)
  TSF F-4                assets/tsf/f4/f4_torso.glb  (every body part, fingers, jump units)
  TSF paint              assets/tsf/f4/f4_surface.png (light plates), f4_dark.png, f4_frame.png (metal), <style>_bake.png (occlusion)
  TSF back pylons        assets/tsf/f4/f4_pylons.glb (+ f4_pylons.json, the pivots)
  TSF finger skeleton    assets/tsf/<style>/<style>_hands.json
  Hand guns              assets/tsf/v3/v3_type87.glb (Type 87), v3_type87_support.glb, v3_amws21h.glb (AMWS-21), v3_amws21s.glb
  Sword / knife          assets/tsf/v3/v3_type79.glb (Type-79 sword), v3_type65.glb (knife)
  Shields                assets/tsf/k89/k89_shield_tex.glb (Type-92, + k89_shield_albedo.png), assets/tsf/jian/jian_shield_tex.glb
  Eject pod              assets/tsf/k89/k89_pod.glb
  Cockpit view arms      assets/tsf/fp/box/fp_upperarm_k180.glb, fp_forearm_k180.glb, fp_fist_l/r.glb, fp_cradle_l.glb
  New guns and shields   data/equipment/guns/<id>.json, data/equipment/shields/<id>.json (see 4d)
  Pauldron racks         data/equipment/racks/<id>.json (see 5d)
  Gun sounds             audio/sfx/  (reference/gun_sounds.txt, and see 4f)
  Data (JSON)            data/*.json and its folders, data/cutscenes/<id>.json too (see 5; every file: MOD_REFERENCE.md)
  Data (text)            data/dossiers/<id>.txt, data/dossier_prompt.txt: plain text, always the whole file
  Data patches           patches/<your mod's id>/data/*.json (see 5a; .json only)


3. TEXTURES AND SOUNDS: PLAIN FILES (NO GODOT NEEDED)
-----------------------------------------------------

Since 0.7.10 a texture or a sound is replaced by putting your own plain file in your mod, at the game's path for it, with
the same name and the same ending.

  1. Find the file's path in mods/game_files.txt (section 2). Pictures end in .png, .jpg or .webp; sounds in .wav, .ogg or
     .mp3. Gun sounds: reference/gun_sounds.txt.
  2. MODS > type a name > NEW MOD. It makes mods/<id>/ with a mod.json in it, and ticks it.
  3. Put your file in that folder at the same path. To replace res://audio/sfx/slug120b_1.wav:
       mods/<id>/audio/sfx/slug120b_1.wav
  4. Restart the game.

  * A sound must really be the format its ending says: PCM WAV for .wav, Ogg Vorbis for .ogg, MP3 for .mp3. Renaming a
    file doesn't convert it. A picture can be PNG, JPEG or WebP, up to 8192 pixels a side.
  * Keep a picture's size and layout. A sheet of several pictures (pilot heads, decals) must line up as the original does.
  * A sound the game loops keeps looping. Its end must run into its start without a click.
  * Your picture loads uncompressed: about four times the video memory of the game's own. Fine for a few; for hundreds
    of large ones, use the Godot way below.
  * A file the game can't read is skipped and the game's own is used. The log says why (a line starting "MODS:").
  * A texture inside a model (.glb) is replaced with the model (section 3a). Many models keep their textures as separate
    files beside them (f4_surface.png, k89_shield_albedo.png): those can be replaced as above.
  * A font needs the Godot way (3a), not a plain file. The window icon can't be replaced.
  * To share it, zip the folder's contents (mod.json at the zip's root).


3a. MODELS: MAKE THEM IN A GODOT PROJECT
----------------------------------------

The game loads models IMPORTED (Godot's own format), so a mod's models come out of a Godot project. Textures and sounds
work this way too (a Godot export's .import file and its copy in .godot/imported/, in a zip or a folder mod), but don't need
it: see 3. Data files (JSON) don't: see 5.

  1. Install Godot 4.7.2 (the same version as the game: godotengine.org). Make a new empty project.
  2. Copy the CONTENTS of game_files/ into the project's folder, so the files sit at res://assets/... as in the game.
     Keep each .import file next to its model: it holds the import settings the game uses.
  3. Replace a file with yours (same name, same place), or edit the model in Blender and export it over the original.
     Let Godot re-import it. Open it in Godot to check it looks right.
     A new model (not one of the game's files) gets Godot's default import settings. Leave "Generate LODs" on (Import
     dock, Meshes): it makes the simpler versions the game draws at a distance. With it off, your model is drawn in full
     detail at every range.
  4. Put your mod.json at the project's root (res://mod.json).
  5. Project > Export > Add... (any preset, e.g. Windows Desktop) > Resources tab > Export Mode: "Export selected resources",
     tick only the files your mod changes. Non-resource filter: mod.json
  6. "Export PCK/ZIP..." and save it as a .zip (NOT .pck: the game refuses a .pck, because it can't check inside one).
  7. Put the zip in the game's mods folder, tick it in MODS, restart.

  The zip also carries project.binary and Godot's caches: that's normal, the game allows them.
  The game checks every file in a mod before loading it and refuses the WHOLE mod if anything in it could run code
  (scripts, DLLs, a script inside a scene) or points outside the game's files. A model, texture or sound never does.

Blender export (File > Export > glTF 2.0):
  Format glTF Binary (.glb). +Y Up (the default). Apply Modifiers on. Metres: 1 Blender unit = 1 m.
  Selected objects only, if your scene has helpers.
  Pilots: include the Armature, Skinning and Animation (the clips, see 4b).


4. MODEL BY MODEL
-----------------

4a. TSFs (the F-4)

Each TSF is ONE file, <style>_torso.glb, holding every body part as separate objects. There is no skinned mesh: each part is
rigid and hangs on a joint (a hinge), and the game moves the joints.

  * Object names: <part>_<colour>, e.g. thighl_lt, thighl_dk, thighl_fr. Every object of one part is merged into that
    part. The part names are fixed: reference/tsf_parts.txt lists each model's. A part the game doesn't know is ignored.
    Parts (l = the machine's left, r = its right): torso, head, hips, padl/r (pauldrons), arml/r (upper arm), forel/r (forearm),
    handl/r, thighl/r, shinl/r, footl/r, unitl/r (jump units), uarml/r (their arms), fing<l|r><finger 0-4><joint 0-2>
    (fingers: 0 thumb ... 4 little), the F-4's boarding parts (hatch, hbolt, hrail, door, pol0-5, polh, polf).
  * Colours (the suffix) pick how the game paints that piece from the player's livery:
      lt      the livery's main colour (the light plates; on the legs and hips, its lower colour)
      dk      the livery's dark colour                          red     the livery's accent colour
      fr      the livery's frame metal                          groove  a darker metal (joint drums, nozzle floors)
      glow    the livery's light colour (lit)                   visor   the livery's visor colour
      intake  a dark line (intakes)                             slot    darker still (slots)
      amber   fixed amber (the head's eyes)                     lamp    fixed lit white (flashlights)
      nose    the dark colour a shade darker                    hazard  fixed hazard yellow
      bay     near black (open bays)
    Any other suffix is painted the dark colour.
  * Each part is modelled about ITS OWN JOINT: the part's object origin is the joint, and its vertices sit where they
    hang from that joint in the rest pose. The joints themselves (where the shoulder is, how long the thigh is) are fixed
    by the game, so a new model must fit the existing skeleton.
  * reference/tsf_<style>_skeleton.glb is the machine as the game builds it, before any posing: every joint is a node
    named JOINT_<part> at its place, with that part's mesh under it. Import it into Blender: model your parts over the
    original, at those joints. tsf_parts.txt lists each joint's position too.
  * Axes (Godot's, which a +Y Up glTF export gives you): +Y up, the machine faces -Z, +X is the machine's right.
    Metres: the F-4 stands about 17 m. Limbs hang straight down from their joints in the rest pose.
  * UVs: the game paints each part from the colour above, with the plate tiles (f4_surface.png etc.) laid over and the
    occlusion bake (<style>_bake.png) read through the model's UVs. A new model's own UVs won't match the old bake:
    replace <style>_bake.png too, or make it plain white.
  * The fingers' bones are in <style>_hands.json; a new hand keeps the same finger parts and joints.
  * The game's gait, poses and grips are made for these joints. A model of a very different shape still moves on them.

  Start: open reference/tsf_f4_skeleton.glb and game_files/assets/tsf/f4/f4_torso.glb in Blender side by side.

4b. Lobby pilots

Each pilot you see in the lobby is ONE finished model: body, outfit and hair together, skinned to the shared skeleton.
The game picks the file by body, outfit and hairstyle: reference/pilot_files.txt. To change one look, replace that file;
to change a look everywhere (every hairstyle of the female casual outfit, say) replace each of its files.

  * The skeleton: 65 bones with Unreal-mannequin names (root, pelvis, spine_01-03, neck_01, Head, clavicle_l, upperarm_l,
    lowerarm_l, hand_l, the fingers, thigh_l, calf_l, foot_l, ball_l ...): reference/pilot_skeleton.txt. Your model must be
    skinned to these exact names, the armature named "Armature" (the game finds bones at Armature/Skeleton3D:<bone>).
  * Start from a bald base body (game_files/assets/pilots/set4/apose_web_rigged.glb is the female casual, male_casual_rigged.glb
    the male; the hardsuit and uniform ones beside them). They're in an A-pose: model over them, keep the armature, skin
    your mesh to it, export the armature with it.
  * Keep the 7 hand clips the base carries (Grip_can, fingers, fist, mug, open, pinch, thumb: pilot_skeleton.txt). The game
    plays them for the hands; export with Animation on.
  * Hair: a mesh named hair_mesh, skinned to Head. Each of the game's hairstyles is its own file.
  * A new hairstyle, beside the game's: one GLB with the hair alone, in a mesh named hair_mesh, for every outfit at once. Make
    it over the bald head of game_files/assets/pilots/set4/apose_web_rigged.glb (a man's: male_casual_rigged.glb) and export
    your mesh alone; it needs no bones. master_bob.glb and m_crewcut.glb show how the game's own hair sits there. Put it in
    your Godot project, let it import (3a), and list it in a patch (5a), patches/<your mod id>/data/hairstyles.json:
      {"styles": {"mymod_hime": {"name": "Hime", "body": "female", "like": "medium", "color": "#1d1a20",
                                 "model": "res://assets/pilots/hair/mymod_hime.glb"}}}
    "like" is the nearest of the game's hairstyles: yours goes on that one's head, which is open or painted where its own hair
    covers it, and players without your mod see that one. "color" is the hair's own colour.
    The list of the hairstyles and more: MODDING.txt, "Pilot hairstyles". Hair that needs a head of its own can come as whole
    pilots in a folder ("pilots"): see there too.
  * New clothes for the base, beside the casual ones: a GLB for each body, for every hairstyle at once. Model them over the bald
    base body, delete its head and what isn't yours, skin your meshes to its armature and export them with it. Put them in your
    Godot project, let it import (3a), and list them in a patch (5a), patches/<your mod id>/data/wardrobe.json:
      {"items": {"__merge_by_id": [
        {"id": "mymod_coveralls", "name": "Hangar Coveralls", "slot": "outfit", "tier": "C", "price": 120, "desc": "...",
         "models": {"female": "res://assets/pilots/outfits/mymod_coveralls_f.glb", "male": "res://.../mymod_coveralls_m.glb"},
         "covers": ["torso", "arms", "hips", "legs", "feet"]}]}}
    "covers" names the parts of the casual body that are left out under them (neck, torso, arms, hands, hips, legs, feet).
    The slots "top", "bottom", "legwear" and "shoes" are the same in pieces, each worn with the casual clothes or with another mod's.
    Skin that shows goes in a mesh named skin..., so it takes the player's skin tone. More: MODDING.txt, "Pilot outfits".
  * A new hardsuit, beside the game's, in the base, in missions and on the comms: the same with "slot": "hardsuit" and no "covers",
    the whole suit modelled over hardsuit_hd_rigged.glb (a man's: male_hardsuit_rigged.glb), its collar closed round the neck up to
    1.51 m, in front too (a man's: 1.53 m at the nape). "under_jacket" can name a slimmer model for each body, worn under a jacket,
    and "suit_mask" a picture that is white where the player's SUIT colour goes. More: MODDING.txt, "Hardsuits".
  * The walks, idles and sitting are Quaternius UAL1 clips (assets/quaternius/ual/UAL1_Standard.glb) played on these bones,
    so any model on this skeleton moves with them. Size: a pilot is about 1.44 m tall in the lobby (the game scales them).
  * Animations of your own, the women's and the men's apart: add assets/quaternius/ual/UAL1_Female.glb and/or UAL1_Male.glb
    (new files; UAL1_Standard.glb stays as it is). Name each clip as the pack does: Idle, Walk, Sprint (Shift), Jog_Fwd,
    Sitting_Idle, Sitting_Talking, Idle_Talking, or any other clip of UAL1_Standard.glb. A clip in your file plays as you
    made it: the game doesn't slow it, straighten its back or turn its head, as it does with its own. One you leave out
    stays the game's, except that with a Sitting_Idle and no Sitting_Talking she sits in yours while she talks too. In the
    lobby a pilot walks at 1.25 m/s and sprints at 4.6 m/s, on a body 1.44 m tall: animate in place, at those speeds.
    Animate on a base pilot's body, not on the pack's mannequin: that one rests with another head, neck and shoulders, so its
    clips come out with the head down, and its fingers are left out (a pilot's hand is a mitten). Export with the armature
    named "Armature" and a mesh skinned to it: with no mesh Godot imports no skeleton, and the game leaves the file out (it
    says so in the log). A player's own character (ADD A CHARACTER, a .vrm or .glb) keeps the game's clips.
    How she goes from one clip to the next (the blend's length, where the new clip starts, its speed, when she walks, jogs or
    sprints) is in data/pilot_motion.json: patch it (5a; docs/MODDING.md, "Pilot motion"). This gives a longer blend into the
    walk, and keeps the legs in step when she comes out of a jog:
      {"clips": {"Walk": {"blend": 0.35, "from": {"Jog_Fwd": {"start": "step"}}}}}
    The other packs work the same way (_Female.glb / _Male.glb):
      assets/quaternius/ual2/UAL2         Idle_FoldArms, Idle_Rail, Idle_Rail_Call, Idle_TalkingPhone, OverhandThrow
      assets/quaternius/hand/UAL_Hand     Hold_R (a cup or can held), Sip_R_f (the women's sip), Sip_R_m (the men's)
      assets/quaternius/hand/UAL_Smoke    Smoke_Rest, Smoke_Drag
  * Eye colour: masks/<file>_iris.png marks the irises (white = iris) so the player's eye colour shows.
  * Suit colour: masks/<file>_suit.png marks the suit's trim and lights (white = trim, black or transparent = left as it is; a
    middle grey already counts as white), and they take the player's SUIT colour, with the shading you drew. hsd_bob_suit.png is
    for hsd_bob.glb, hsd_suit.png for every hsd_ hairstyle without its own. Under a fitted jacket she wears the msf_ model (he
    the msm_ one), which needs a mask too. msm_cap.glb (he in a jacket and a hat) has another texture layout than the other
    msm_ models, so give it its own. Cover the soft edge of a line, or its old colour stays there as a rim.
    Make it the exact size of the texture it lies on: that of the mesh whose name begins with "suit", and on a model with no
    such mesh the body's (there every mesh of the model with a texture of that size takes the mask, but for hair, jacket, eye
    and iris ones). A mask of another size isn't used, and a suit of the same size but another layout needs a mask of its own.
    With no mask the suit keeps its own colours. So does a "suit" mesh that is see-through or unlit, or uses vertex colours, an
    occlusion texture or a moved or scaled texture (cutouts are fine). Lights that glow need a "suit" mesh: in the base and on
    the field a suit painted on the body has no glow. The PILOT COMMS picture colours one painted on the body only if its
    material has none of the above and the head is a mesh of its own.
    A whole pilot for a hairstyle can have its masks beside it, and a hardsuit for the wardrobe names its own in "suit_mask"
    (MODDING.txt, "Hardsuits"). A plain .png works. If you import it in Godot instead, turn on Mipmaps > Generate, or thin lines flicker at a distance.
  * Eyes of their own: a mesh or a material whose name begins with "eye" (eye_white, eye_lash ..) or "iris" keeps its own
    material: the skin colour leaves it alone. An "iris" one takes the player's eye colour (multiplied with its texture, so
    paint it in greys), and needs no mask. A mesh named "iris" takes it on every material, so with the white or the pupil
    in the same mesh, name the material.
  * A face that moves, in the base: shape keys (exported as glTF morph targets) named "blink" (or "blink_l" and "blink_r") and
    "mouth_open", on any mesh of the model. She blinks by herself and her mouth moves while she talks, in a jacket too.
    In Blender, apply every modifier but the Armature before you add them: with Apply Modifiers on, the export drops the
    shape keys of a mesh that still has another one.

4c. Weapons, shields, the eject pod, the cockpit arms

Each is one model in its own file. Replace it with a model that keeps the original's ORIGIN (its grip, or its mount point)
and its AXES: the game holds it by its origin and fires from fixed points along it, so a gun longer or shorter than the
original fires from where the original's muzzle was. Import the original into Blender and model over it.

  * One file can be used in more than one place: v3_type87.glb is also the gun on the back pylons (smaller).
  * These carry their own textures (in the .glb). The shields' and the pod's also come as separate albedo .png files.
  * The cockpit view's arms (assets/tsf/fp) are their own models: the cockpit view never shows the TSF model, and a TSF
    mod doesn't change it.

4d. Adding NEW equipment (a gun or shield of your own, next to the game's)

4c replaces an item. To ADD one, put a new item file in your mod. Every hand gun and shield the hangar offers is one
file, and its file name is the item's id:

  data/equipment/guns/<id>.json       a hand gun
  data/equipment/shields/<id>.json    a shield

Ids use lower case letters, digits, - and _ only. Use a new id (e.g. yourname_shield), so two mods never clash. The game's
own items are files like these (game_files/data/equipment/): copy one and change it. A new item shows up in the
hangar's equipment picker, by its name among the rest (its tab: "picker", below). A working example is in
equipment_example/ (a shield, a rifle, a shotgun and a gun firing explosive shells, all on the game's models, so it needs
no Godot, and a missile rack for the F-4's shoulders: 5d).

A shield (the Type-92's frame: build it over k89_shield_tex.glb, the handle where the Type-92's is):
  {
      "name": "MY SHIELD",                           shown in the hangar and the HUD (32 characters at most)
      "about": "One line for the hangar.",
      "model": "res://assets/mods/my_mod/my_shield.glb",   your imported model (see 3a), anywhere under res://
      "albedo": "res://assets/mods/my_mod/my_shield_albedo.png",   its painted map (the livery's colours go over it)
      "style": "plates",                             "plates": reactive plates fire when a block would break (the Type-92)
                                                     "edged": the bash cuts (the Jian); no plates
      "plates": 7,                                   charges (0-20), "plates" style only
      "block_lift": 0.0,                             metres the block pose lifts it (the Jian: 1.4), optional
      "drag": 0.04                                   optional: what carrying it adds to the TSF's drag in the AIR DRAG
                                                     trial, 0.04 = 4 % more (0 - 0.3; the Type-92: 0.04)
  }

A hand gun (built round the TSF's hand like the Type 87: the palm at the origin, the barrel along -Z):
  {
      "name": "MY RIFLE",
      "about": "One line for the hangar.",
      "model": "res://assets/mods/my_mod/my_rifle.glb",    one mesh with a baked texture (it gets the barrel-heat glow)
      "points": {                                    metres, in the gun's own frame
          "muzzle": [0, 1.1, -5.4],                  where rounds and the flash leave            (needed)
          "port":   [0.4, 1.3, 1.0],                 where spent cases leave (right side)         (needed)
          "mag":    [0, 3.7, -0.7],                  the magazine's middle                        (needed)
          "grip":   [0, 0.82, -0.2],                 the grip's top: the fingers close round it   (needed)
          "rake": 0.24,                              radians the grip leans back
          "mag_size": [0.29, 1.28, 0.85],            the magazine box (hip racks, reloads)
          "wrist": 30.0,                             degrees the wrist bends while aiming
          "reload_pitch": 55.0, "reload_roll": -0.7, how it tips for a reload (a top magazine: these)
          "muzzle2": [0, 2.0, -4.1],                 a second barrel: gives it the 120 mm on G
          "two_hand": true,                          one gun in both hands (the marksman's rules: scope on RMB)
          "two_support": [-0.8, -0.4, -3.0],         the left hand's place under a two-handed gun
          "two_palm": [0, -0.3, -3.3],               where the left palm meets the gun's underside (used before two_support)
          "two_butt": [0, 0.62, 6.2],                the middle of the butt (two-handed): see below
          "mesh_pos": [0, 0, 0]                      moves the whole gun in the fist
      },
      "stats": {"rate": 18, "dmg": 1.5, "spread": 0.004, "mag": 2000},   optional: see "A gun's numbers" below
      "modes": ["AUTO", "SEMI", "BURST"],            optional: the positions its fire selector has (default: all three; a
                                                     two-handed gun: AUTO and SEMI)
      "scope": [5, 10, 20, 30],                      optional, two-handed guns: 1 to 4 zoom levels, 2 to 30 (Z steps through)
      "sounds": {"fire": "ac57", "reload": "res://assets/mods/my_mod/my_reload.ogg"},   optional: see 4f
      "calibre": 57,                                 optional: the calibre on the LORE HUD's weapon row (57 shows
                                                     57mm, or up to 8 letters, e.g. ".50 CAL"; without it, 36mm)
      "heat": {"barrel_z": [-5.4, -4.0], "bore_y": 1.1, "bore_r": 0.3},  optional: where the barrel glows when hot
      "drag": 0.02,                                  optional: as a shield's (the long Support guns: 0.02)
      "pylon": {"ok": true}                          optional: it can ride a back pylon too (see "A gun on a pylon" below)
  }
  Optional too: "normal_map" and "rm_map" (res:// textures), "issued": false (kept out of the hangar, and it can't be
  carried at all: a machine that names it gets the AC Type 87), "order" (-1000 to 1000, default 100: the registry's
  own order, lower first; the hangar's picker lists by name), "picker" (its tab in the hangar's picker: "one_handed",
  "two_handed", "blade", "shield" or "other"; left out: ONE-HANDED, TWO-HANDED for a "two_hand" gun; a shield SHIELD;
  a rack OTHER).
  Points: each position within 50 m of the origin; "rake" and "reload_roll" in radians (-1.5 to 1.5, -3.2 to 3.2),
  "wrist" and "reload_pitch" in degrees (-90 to 90). A position that isn't [x, y, z] skips the whole gun.

  A two-handed gun is held the way the Type 87 Support is. The right arm stays where it is and "grip" goes into that hand,
  so moving "grip" moves the gun in the hand, not the arm. "two_butt" moves the whole hold: the gun is held with its butt
  where the Type 87 Support's is, so it moves the gun and both hands with it. A higher butt makes the TSF hold the gun
  lower, and a butt further back makes it hold the gun further forward. Up to about half a metre this always applies. Past
  that, it keeps going only while the arms still fit: the right elbow stays under the shoulder without folding up, and
  both hands stay on the gun. A gun held low and close to the body stops soon after. The sideways value (x) isn't used.
  Leave it out and the gun is held by its grip where the Type 87 Support's is.

A gun's numbers ("stats"). Give only the ones you want to change. One you leave out is the game's own: the Type 87's for a
one-handed gun, the Type 87 Support's for a two-handed one.

  name          range         one hand   two hands   what it is
  rate          0.5 - 40      18         18          rounds a second
  dmg           0.1 - 50      1.5        2.5         damage of each projectile
  spread        0 - 0.05      0.004      0.0025      the cone of a single round, in radians. Two hands: the cone on AUTO; single
                                                     shot standing is 0.6 of it, through the scope 0.24 of it
  mag           10 - 5000     2000       2000        rounds in a magazine
  pellets       1 - 18        1          1           projectiles in each shot, for a shotgun. A shot uses one round, and "dmg" is
                                                     for EACH pellet: 8 pellets of 0.9 are 7.2 if they all hit
  speed         200 - 1600    1100       1400        how fast the round flies, metres a second. A round lasts 2.2 seconds, so a
                                                     slow one doesn't go far (300 m/s: 660 m); with a "projectile" (5d)
                                                     that's more than a plain round, 4 seconds
  pen           0 - 1         0          0           armour penetration. Above 0 the round goes through what it hits and on to the
                                                     next, until it's spent. Its damage is "dmg" x what it has left, so 0.75 (the
                                                     game's 57 mm) starts at three quarters of "dmg". The front plate of a
                                                     Destroyer-class still stops it
  reload        0.8 - 18      2.8        2.8         seconds to change a magazine
  spares        0 - 3         1          1           spare magazines on EACH hip. One gun in hand uses both hips'
  sway          0 - 3         0          0           degrees the aim wanders. About a third of that standing or walking
  kick          0 - 6         1          1           how hard it kicks the view and the arm. It doesn't move your aim
  bloom_rounds  1 - 300       24         30          rounds of held fire until the cone is at its widest
  bloom         1 - 15        4          2           how wide that is: this many times "spread"

  * A number out of range is moved to the nearest one allowed. Anything that isn't a number is left out. The log says so
    each time (EQUIPMENT: guns/<id>: ...).
  * Pellets x rate can't be more than 40 a second for one gun: the rate is lowered to fit. 8 pellets: 5 shots a second at
    most. Every pellet is a real round on every player's PC, weak ones too.
  * Your AI wingmen use these numbers too when they carry the gun, and so does everyone in a multiplayer game.
  * In the simulator's TSF fights and the paint match a shot counts as one round, whatever "pellets" says.
  * The 120 mm ("muzzle2") has its own numbers. A mod can't change them.

A gun's sounds ("sounds"): see 4f.

A gun on a pylon ("pylon", 0.7.10). Add "pylon": {"ok": true} to a gun's file and the hangar offers it on each back pylon
too (LEFT PYLON and RIGHT PYLON, after the AC TYPE 87-P). Its model sits where the Type 87 sits on that pylon. If it doesn't
sit right, move it in the same block:
  "pylon": {"ok": true, "offset": [0, 0.2, -0.5], "rot": [0, 0, 0], "scale": 1.0}
  offset   the model moved, in its own units (as "points"), each -50 to 50
  rot      turned, in degrees (x, y, z)
  scale    0.1 - 5
On the pylon it fires with its own numbers, sounds and "projectile" (5d), on PINTLE AUTO too, and adds its own "drag".
With "mag" in its stats it changes magazines with the gun arm stowed (its "reload" and a moment more); without, it has the
87-P's rounds. It has no 120 mm, and H (the PYLON HOLSTER) can't take it down into a hand. A pilot with an older game sees
the 87-P on that pylon. The example's TYPE 87 HE has one (equipment_example/).

Check it: start the game with  NDIV.exe -- --equipment-check --mods=<your mod's id>  It lists every gun and shield, and for
a file it skipped, why (EQUIPMENT: skipped ...), and under each gun the numbers it took from your file. A bad file is
skipped, never a crash.

Multiplayer: everyone in a game needs the same mods that change files under data/ (equipment is one), whole or by a
patch. The MODS order matters only where it changes the finished data (two patches on one key, two mods with the same
file). A pilot whose mods differ is turned away when they join, and sees the host's mods next to their own: which to get,
turn on or turn off, and which are another version or changed. Give your mod a new "version" each time you share it, so
players can tell two copies apart. The game sends a mod's id, name, version and a short code made from its data files,
never the files. A few data files are each player's own and don't count: section 6 lists them.

4e. A TSF of your own (MODS > TSF BUILDER, no Godot needed)

4a replaces the F-4's model. To ADD a machine of your own beside the game's, rig your model in Blender to the game's
joints, export one .glb, and bring it in with MODS > TSF BUILDER. It then shows in the hangar under LOADOUT > MACHINE.

What you make in Blender:

  * Start from reference/tsf_f4_skeleton.glb (File > Import > glTF 2.0). It is the F-4 with every joint as an empty named
    JOINT_<part>. Model your machine over it, or move the joints to fit your model.
  * The joints the game reads (l = the machine's left, r = its right):
      needed     JOINT_hips  JOINT_torso_waist  JOINT_head  JOINT_arml/r (shoulders)  JOINT_forel/r (elbows)
                 JOINT_thighl/r (hip joints)  JOINT_shinl/r (knees)  JOINT_footl/r (ankles)
      optional   JOINT_palml/r (where the hand sits)  JOINT_unitl/r (jump units)  JOINT_uarml/r (the ball joint each
                 unit's arm swings on)  JOINT_nozzlel/r (where a unit's flame comes out)  JOINT_padl/r (pauldrons)
    A joint can be an empty or an armature bone. The names must match (capitals don't matter). The skeleton's other
    joints (hands, guns, pylons, shield) are the base machine's: leave them or delete them.
  * Hang each part on its joint. Either parent the part's objects to the joint (anything under a joint belongs to it),
    or use one mesh weighted to the bones: each triangle goes to the bone that weighs most on it. Parts are rigid, as
    on the game's own machines: nothing bends.
  * Joints between parts: each part is rigid and turns at its joint, so a straight cut opens a gap or a jagged edge
    when the joint bends. Put a ball (or a drum, at a knee or elbow) on each joint, centred on it, as the game's own
    machines have: the cut stays covered at any angle.
  * Faces: the game draws only the front of each face. Before you export, select everything in Edit Mode and press
    Mesh > Normals > Recalculate Outside. A plate with no thickness can't be seen from behind: give it some with a
    Solidify modifier.
  * Rest pose: standing, arms and legs hanging straight down from their joints, facing the same way as the skeleton.
    Metres. The F-4 stands about 17 m.
  * Colours: name each material for the livery colour it should take (lt, dk, red, fr, groove, glow, visor ... the
    list in 4a), or end the object's name with _<colour>. Anything else takes the main colour. To keep your own
    materials and textures instead, pick MODEL'S OWN under MATERIALS in the builder.
  * Paint and decals (0.7.12): players can paint your TSF and put decals on it in the hangar (PAINT, ADVANCED, DECALS),
    their own pictures too. You don't have to do anything for it, and UVs don't matter. A TSF in MODEL'S OWN materials
    looks as you made it until the player paints over it.
  * Check it: open tsf_check_bones.py in Blender's Scripting tab and press Run Script. It lists missing or misnamed
    joints, parts hanging on no joint, limbs that aren't straight.
  * Export: File > Export > glTF 2.0, Format "glTF Binary (.glb)", +Y Up on, no compression.

What you do in the game:

  1. MODS > TSF BUILDER > give it a name, pick its BASE MACHINE, press CHOOSE A .GLB.
     The base machine (the Gekishin, the Kagerou or the Shiranui) lends what a model can't carry: its animations, cockpit, stats,
     hands, weapons and back pylons.
  2. The page says what it found: how many joints, which are missing or misnamed. It loads what it can. A missing
     joint keeps the base machine's measure.
  3. Look at it standing, walking and aiming (SHOW IT), and set what the joints can't say with the sliders: the
     height, where the hand grips, the back pylons and the sword mount, the jump units and their nozzles, the feet.
  4. SAVE TO <NAME> MOD. It writes tsf/<id>/<id>.glb and tsf/<id>/tsf.json into your mod and ticks the mod.
     The machine is in the hangar straight away. Open it again later from YOUR TSFs to change it.

To share it: zip the mod folder's contents (mod.json at the zip's root) as any mod. One mod can hold several machines.

Its drag in the AIR DRAG trial (SETTINGS > GAMEPLAY, 0.7.10): add a "flight" block to its tsf.json by hand, e.g.
  "flight": {"drag_fwd": 1.15, "drag_side": 3.45}
drag_fwd is times the game's drag flying nose first (1.0 = as before the trial; it sets the top speed: 1.15 tops out near
560 km/h cruise), drag_side times it on a sideways slide nothing is pushing (how soon a skid dies). Without one it takes
data/tsf_stats/<its id>.json's if your mod has one, else its base machine's (the game's are in game_files/data/tsf_stats/).
The builder keeps the block when it saves.
Its armour and movement: "armour" and "move" blocks in its tsf.json, as in 5c's files (the builder keeps them too), or a
data/tsf_stats/<its id>.json in the same mod. Without either it has its base machine's.

Its jump units' flame ("nozzle", 0.7.10): the builder's NOZZLE PLUME sliders write it, or add it by hand:
  "nozzle": {"r": {"x": 0.2, "y": 0, "z": 0.1, "pitch": -10, "yaw": 5, "size": 1.2}}
  x       out from the machine's middle, m (-3 to 3)          pitch   the flame's tip up + / down -, degrees (-60 to 60)
  y       up, m (-3 to 3)                                     yaw     the tip outward + / inward -, degrees (-60 to 60)
  z       back, m (-3 to 3)                                   size    the flame's width and length, times (0.4 to 2.5)
  roll    a flat flame spun about its own length, outer edge up + / down -, degrees (-90 to 90; 0.7.11)
  width, thickness   the flame across the unit and through it, times the base's (0.2 to 4; 0.7.11). The Type-89's and
          Type-94's flame is flat: "thickness": 2.6 makes it round.
  Every key is optional (0, and size, width and thickness 1). Give "r" only and the left unit mirrors it; give "l" too for its own numbers.
  A number out of range is set to the nearest. A rotated JOINT_nozzlel / r empty straight on the scene root (not under a
  unit) points the flame along its +Z; "nozzle" turns it further.
Its cockpit voice ("cockpit_voice", 0.7.10): "japanese" (left out), "american", "russian", "german" or "chinese": the
language its system voice speaks while the player's SETTINGS > AUDIO > COCKPIT VOICE is JAPANESE.
Which livery colour each material takes ("livery_colours", 0.7.12), if you'd rather not rename them in Blender:
  "livery_colours": {"Armour": "lt", "Frame": "dk", "Trim": "red", "Decoration": "none"}
  The name is the material's (or the object's), the value one of the colours in 4a. "none": with MODEL'S OWN materials,
  players can't paint over that one. Anything you leave out takes the armour colour.
Players' decals and paint are kept under your TSF's "id": don't change it once it's out.
The builder keeps the keys above when it saves, and any other key the file had ("requires_tech" (4g), "pauldron_mounts" (5d))
as it was.
Its file's limits: "id" lower case letters, digits and _, up to 32, not one of the game's machines; "name" up to 48;
"scale" 0.2 to 5; "cockpit_offset" each axis -10 to 10.

What a first version doesn't do: a cockpit hatch or boarding cut to your model, hands and fingers of
your own, decals. In multiplayer your PC shows your machine; another player sees it only if they have
the same mod on, otherwise they see its base machine. Nothing is sent between players.


4f. Gun sounds

reference/gun_sounds.txt lists every gun sound: which weapon plays it, when, and how long it is. The sound files themselves
aren't in the kit. There are two ways to change one:

  WAY A   the gun in your TSF's hand     add a line to the gun's file. No Godot needed.
  WAY B   everything else                replace the game's sound file (section 3). No Godot needed.
          (the game's pylon guns, the 120 mm, other pilots' guns)

WAY A: a hand gun

  1. Copy the gun's file from game_files/data/equipment/guns/ to data/equipment/guns/ in your mod:
       type87v3.json   AC TYPE 87             t87s.json      TYPE 87 SUPPORT
       amws21.json     AMWS-21                amws21s.json   AMWS-21 SUPPORT
     Keep the file's name and you change that gun. Give it a new name and you add a new gun (4d).
  2. Put your sounds in the mod too. .wav, .ogg or .mp3, up to 4 MB each:
       my_mod/
         mod.json
         data/equipment/guns/type87v3.json
         assets/mods/my_mod/my_shot.wav
         assets/mods/my_mod/my_reload.wav
  3. Open the gun's file in a text editor and add this line straight after the first {
       "sounds": {"fire": "res://assets/mods/my_mod/my_shot.wav", "reload": "res://assets/mods/my_mod/my_reload.wav"},
  4. Tick the mod in MODS and restart.

  "fire"     plays once for every shot, on AUTO, BURST and SEMI. Use ONE shot, not a burst, with no silence before the
             bang. The TYPE 87 fires 18 shots a second, so keep it under half a second: the shots after it cut off
             anything longer.
  "reload"   plays once, as the reload starts, in place of the game's three reload sounds. A reload takes 2.8 seconds
             unless the gun's "stats" say otherwise.

  * Leave "fire" or "reload" out and the gun keeps the game's.
  * You can use one of the game's sounds instead of a file: "fire": "ac57". The names are in gun_sounds.txt.
  * In multiplayer everyone hears it, from your gun and your wingmen's. Everyone needs the mod to join (4d).

WAY B: every other gun

  1. Find the file in gun_sounds.txt. The 120 mm's shot, for example, is slug120b_1.wav to slug120b_3.wav.
  2. Put your sound in your mod at the same path with the same name: audio/sfx/slug120b_1.wav (section 3).
     The ending has to match too, and the format with it. A slug120b_1.ogg doesn't replace slug120b_1.wav.
  3. Restart the game.

  * Where there are several files (_1, _2, _3), replace all of them. The game picks one at random, so you'd still hear
    the ones you left.
  * l36_loop_1.wav is a loop of steady fire, not one shot. It repeats while the trigger is held, so its end has to run
    into its start without a click. One of the l36_tail files plays when you let go.
  * In multiplayer only players who have the mod hear it. Nobody is turned away for not having it.


4g. Research trees (no Godot needed)

A mod can add a research tree: points of its own that sorties pay, spent on TSF-NET's RESEARCH page (the base's terminal)
to open guns, shields and machines. The game's own tree is empty: without a mod every TSF and gun is open, nothing pays
points and there's no RESEARCH page. A working example is in research_example/.

A tree is one file in your mod, data/research/<file>.json:
  {
      "tree": "mymod_rnd",                 the tree's id (left out: the file name). Another file with the same "tree" adds to it
      "name": "MY R&D",                    the page's title and its tab, 32 characters at most
      "desc": "One line for the page.",    240 characters at most (nodes' too)
      "order": 100,                        its tab's place, lower first (-1000 to 1000)
      "currencies": [                      the points this tree pays and spends
          {"id": "mymod_cd", "name": "COMBAT DATA", "short": "CD", "start": 0, "cap": 500},
          {"id": "mymod_sp", "name": "SPECIMENS", "short": "SP", "icon": "res://assets/mods/mymod/sp.png"}
      ],
      "earn": {                            what one sortie pays, one row a currency (each optional, all added up)
          "mymod_cd": {"sortie": 4, "outcome": {"victory": 6, "pyrrhic": 3}, "grade": {"S": 10, "A": 6, "B": 4, "C": 2},
                       "kill": 0.05, "max": 40},
          "mymod_sp": {"kills": {"destroyer": 0.5, "laser": 1, "fort": 5, "heavy_laser": 5},
                       "missions": {"hive_landing_horde": 2}, "max": 10}
      },
      "nodes": [                           what can be researched
          {"id": "mymod_field", "name": "FIELD ANALYSIS", "desc": "One or two lines.", "cost": {"mymod_cd": 10}},
          {"id": "mymod_carbine", "name": "CARBINE REFIT", "desc": "...", "cost": {"mymod_cd": 20, "mymod_sp": 4},
           "requires": ["mymod_field"], "unlocks": ["mymod_compact"]}
      ]
  }

  * Currencies: "short" is what the debrief and the costs show (4 letters at most). "start" is what a player has before
    their first sortie with the mod, "cap" the most they can hold (99999 if left out). "icon" is optional: a picture in
    your mod (a plain PNG is fine), shown beside the balance.
  * Earning, every key optional:
      sortie      paid for every sortie flown, whatever happened
      outcome     by how it ended: victory, pyrrhic, withdrawn, total_loss
      grade       by the sortie's grade, S A B C D. "outcome_k" {victory: 1, pyrrhic: 0.6, ...} scales it by the outcome
      kill        for every BETA you killed (0.05: one point for twenty)
      kills       for each kill of a class: tank, warrior, grappler, destroyer, laser, fort, heavy_laser, and blade
                  (kills with the blade, any class)
      missions    extra for flying that mission (its id: hive_landing_horde, seawall, line_cull, incursion,
                  hunt_laser_horde, ...)
      only        ["seawall", ...]: this currency pays on those missions and no others
      max         the most one sortie pays (0 or left out: no limit)
    The total is rounded down. Simulations, game operations and test flights pay nothing, as with commissary credits.
    The debrief shows what each tree paid ("MY R&D:  +26 CD  +3 SP"). Commissary credits are paid as before, apart.
  * Nodes: "cost" can mix currencies. "requires" lists nodes that must be researched first. The page lists the nodes in
    that order, each indented under what it needs.
  * Locking an item: add "requires_tech" to a gun's, shield's or rack's file (4d, 5d). It stays out of the hangar until that node is
    researched:
      data/equipment/guns/mymod_compact.json:   {"name": "TYPE 87 COMPACT", "requires_tech": "mymod_carbine", ...}
    "requires_tech" can name a node, or one of a node's "unlocks" (so one node can open several items under names of their
    own). A machine of your own (4e) takes it in its tsf.json (in tsf/<its id>/; the builder keeps it when it saves). To lock one of the game's machines, data/tsf_models.json
    takes "requires_tech": {"t94": "mymod_shiranui"}: ship it as a patch (5a), patches/<your mod's id>/data/tsf_models.json.
    The AC Type 87, the Type-92 and the Gekishin can't be locked.
  * Ids (trees, currencies, nodes) use lower case letters, digits, - and _, 1 to 40. Every number is 0 to 1,000,000. They're shared by every mod, so start them
    with your mod's id. A file can add nodes to another mod's tree (same "tree"), spend its currencies, or need its
    nodes. A node, currency or earning row given twice: the file read later wins (files are read by name, a to z).
  * Points and research belong to the player's account, not one pilot: a new pilot keeps them. Removing the mod hides
    the tree; turning it on again brings the points and research back.
  * Multiplayer: every player earns and spends their own. A guest who hasn't researched an item isn't offered it; one
    who has flies it, and the others see it as usual. Everyone still needs the same data mods to join (4d).
  * Check it: start the game with your mod on and read the log. Every line about a tree starts with "RESEARCH:" and says
    what was left out and why. A bad value is left out, a bad file skipped, never a crash.


5. DATA MODS (NO GODOT NEEDED)
------------------------------

Data files are plain JSON (a few are text: data/dossiers/<id>.txt, data/dossier_prompt.txt, always whole). Copy the
game's file, edit it, put it in your mod at the same path (data/<name>.json).
A data file replaces the game's WHOLE file: keep every entry, change only what you mean to. To change a few keys, a
patch (5a) is simpler, and it doesn't clash with other mods.

Every file a mod can change and every key the game reads in it, with its type, default and range: MOD_REFERENCE.md in
this kit (mod_reference.json is the same as data). The game's own content is there too: missions, sorties, maps,
allies, pilots, radio and briefing lines, cutscenes, the lounge chat, romance, the archive, the wardrobe and more.
  * Radio lines: only the game's own radio_lines*.json files are read, so a new one isn't. A line keeps the first
    file's words: patch the file that has it, {"lines": {"contact": {"en": "..."}}} (plain keys, no __merge_by_id).
  * briefing_lines.json and pa_lines.json are lists with "id"s: patch them with __merge_by_id (5a).
  * data/cutscenes/<id>.json: a new id is listed in DEVELOPER MENU > CUTSCENES; news_ and worldnews_ ids play on the
    lounge TV.

The game's tools write data mods for you, from inside the game:
  * MODS > NEW MOD makes a folder mod with mod.json, README.txt and CHANGELOG.txt.
  * POSE LAB (pose fixes for the third-person TSF), CLOTHING STUDIO (props in a pilot's hand), COCKPIT POSER (the cockpit
    view's arms): fix what looks wrong, then SAVE TO <YOUR MOD'S NAME> MOD. Restart to play with it.
  A tool's save writes the whole file, as the game has it now, into the mod you picked. A CLOTHING STUDIO mod
  (data/prop_holds.json) must match in multiplayer like any data mod.


5a. Patch files: change only what you need

A patch lists only the keys you change. Put it in your mod at patches/<your mod's id>/data/<the file's path>. The game
lays it on its own file (or on another mod's whole file at that path), then each mod's patch in the MODS order, top
first, so several mods can change one file.
  * An object's keys merge one by one, at every level. null removes a key. Anything else, a list too, replaces it whole.
  * A list of records with "id"s: {"__merge_by_id": [ ... ]} in its place changes the record with each id (only the keys
    given), adds one with a new id at the end, and {"id": "x", "__remove": true} takes one out.

Example (patch_example/): patches/example_patch/data/equipment/guns/amws21.json changes the AMWS-21's damage and
nothing else:
  {"stats": {"dmg": 1.8}}
and patches/example_patch/data/wardrobe.json adds a hat to the COMMISSARY:
  {"items": {"__merge_by_id": [
      {"id": "example_range_hat", "name": "Range Hat", "slot": "head", "tier": "C", "price": 90,
       "desc": "Lost property from the rifle range. Nobody came back for it.",
       "model": "res://assets/wardrobe/hats/hat_boonie.glb"}
  ]}}

  * Only .json files under data/, and only files the game (or a mod) has: a new file goes in whole, at its own path.
  * A patch that can't be used is skipped whole, with a line in the log starting "MODS: patch" that says why.
  * Some files keep records another way: radio_lines*.json's "lines" by id in an object (plain keys), and a few lists
    have no "id"s (bark_context.json's "rules", iso_rooms/base.json's "rooms", pilot_pool.json's "callsigns" and
    "voices"): a patch replaces the whole list. MOD_REFERENCE.md shows each file's shape.
  * Not read with patches yet: data/sidearms.json, terrain_version.json, the mission builder's
    example missions (data/ndiv_last_line.json and the like), data/zones/<id>_spire_shape.json, cosmetics_atlas.json and
    the debug scenes (debug_scenes*.json). Replace those whole, as in 5.
  * The hat above borrows the boonie's model and fit. A new hat model also needs its own, in its item:
    "fit": {"scale": 0.31, "sy": 1, "up": 0, "fwd": 0, "pitch": 10} (docs/MODDING.md, "Patch files", says what each does).
  * A jacket has "cuts" instead of a "model": {"master_": "res://...glb", "msf_": ..} for the women (casual, hardsuit), "m_"
    and "msm_" for the men. Each file (imported in Godot: 3a) has a mesh object named "jacket..", modelled over a base pilot's
    body (4b) and skinned to it. "fitted": true wears it as you modelled it; without it the game makes it a little wider and
    higher at the shoulders.
  * An outfit, a top, a bottom, legwear or shoes have "models" and "covers", a hardsuit "models", "under_jacket" and "suit_mask": 4b.
  * The wardrobe offers a jacket only to pilots it has a cut for. For a hat or eyewear: "bodies": ["female"] or ["male"].
  * An item the game can't show (no "name", a model that isn't there ..) is left out, and so is a field of the wrong kind: the
    MODS page names each, under your mod.
  * A patched city plan (data/cities/<city>.json) can keep its old cached streets: run once with --no-city-cache.


5b. BETA classes (data/beta_kinds.json)

Each BETA class's numbers: hp, speed (m/s), size (times its model), turn (deg/s), its attacks ("attack": damage on a TSF's
parts, a Tank-class's leap timing) and its armour ("armour": a Grappler-class's claws, a Destroyer-class's zones, a
Fort-class's knees, the share of a 120 mm round's energy each class takes going through). The kinds: tank, warrior
(Soldier-class), grappler, destroyer, laser, fort, heavy_laser. The game's
own file, game_files/data/beta_kinds.json, lists every key with the game's numbers. A patch changes only what it names:
  patches/<your mod's id>/data/beta_kinds.json:
  {"kinds": {"tank": {"hp": 4.0}, "grappler": {"attack": {"slam_torso": 70}}}}
makes the Tank-class twice as tough and the Grappler-class's slam hit the hull for 70.
  * Armour you can add to any class: "soak", taken off every hit (a 36 mm round does 1.5), and "soak_floor", the share
    of a hit that always gets through (0 to 1). The Tank-, Soldier-, Laser- and Grappler-class also have parts, each
    {"rifle": x, "heavy": x}, the share of a round by where it lands: "front", "flank", "back", "legs" (1.0 = as now):
    {"kinds": {"tank": {"armour": {"soak": 0.5, "front": {"rifle": 0.5}}}}}
    makes a 36 mm round into a Tank-class's front do 0.25 instead of 1.5. --armourlog shows each hit they changed.
  * A value out of range is set to the nearest it may be (size 0.5 to 2, speed 1 to 100, bite and ram_dmg 0 to 100,
    ...; every range is in MOD_REFERENCE.md). A value that isn't a
    number, or a key the game doesn't know, is left out. Each gets a line in the log starting "BETA KINDS:", and so does
    every number your mod changes.
  * Every player in a game needs the same mod.

The lasers (new in 0.7.12): "fire" under "laser" and "heavy_laser" is how they pick targets, charge, aim and fire.
Quick to charge and fire again, but a hit doesn't kill at once:
  {"kinds": {"laser": {"fire": {"charge_s": 1.2, "cooldown_s": 4, "cooldown_spread_s": 3, "damage": 45, "grace_s": 1}}}}
Fires through its own kind, and leaves shells and rockets alone:
  {"kinds": {"laser": {"fire": {"sight": {"bodies": 0}, "targets": {"shells": 0}}}}}
  * Inside "fire": targets (what they fire at), ceiling (how high you can be) and sight (what hides you). 0 and 1 switch
    things off and on. "ceiling": {"envelope": 0} means only a clear line counts, "sight": {"ground": 0} sees through hills.
  * "ordnance" is what they shoot down: rockets, chaff_shells, containers and missiles (a mod's homing missiles: 0 in the
    game) are rates from 0, never, to 1, always. "ordnance": {"missiles": 0.3} shoots down some missiles.
  * The HUD's ceiling, your wing and the carrier follow the same numbers. The ranges are in MOD_REFERENCE.md.
  * The Fort-laser has its own numbers in data/beta_big.json (Big BETA, below).

New classes of your own, beside the game's: "classes" in the same file. Each names one of the game's as its "base" and
takes everything it doesn't change from it, model and attacks too:
  {"classes": {"mymod_bulwark": {"base": "grappler", "name": "Bulwark-class", "tint": "#5070a0", "size": 1.25, "hp": 14,
      "speed": 22, "damage": 1.5, "armour": {"front": {"rifle": 0.4}}}}}
  * base: tank, warrior (Soldier-class), grappler, destroyer or laser. Not the Fort-class or the Heavy Laser-class.
  * name (up to 24 letters: the sensor computer's label), tint (its colour), hp, size (0.75 to 1.35 times its base, the look
    only: rounds still hit its base's shape), armour (soak, soak_floor and the parts, as above; a destroyer: the soaks only).
  * tank, warrior and grappler only: speed (m/s, 1 to 60), damage (times its base's on a TSF, 0 to 5), role ("none",
    "spearhead" out in front, "flanker" round the side, "hanger" (tank) hanging back). tank and warrior: flinch, true/false.
  * laser only: fire, with charge_s, cooldown_s, cooldown_spread_s, damage, targets.shells and sight.bodies.
  * Put it in a mission with "classes" on a herd or a wave set (OPERATIONS.md) or on a mission's formation: how much of the
    herd's BETA of that base are yours, 0 to 1:  "classes": {"mymod_bulwark": 0.5}
    With your mod on, the MISSION BUILDER's herds and wave sets have a row for each class.
  * At most 16 classes. A bad one is left out, with a line in the log starting "BETA CLASSES:" that says why.
  * It can't have a model, an attack or a behaviour the game hasn't got.
Example (beta_class_example/): two classes and a custom mission with both.

Big BETA, one creature each (data/beta_big.json, new in 0.7.12). THESE ARE PROTOTYPES FOR MODDERS TO BUILD ON, not finished
enemies: none is in the game's own missions, and their looks, numbers and balance are a starting point. Copy one and change it:
  patches/<your mod's id>/data/beta_big.json:
  {"big": {"mymod_burrower": {"from": "tunneler", "name": "BURROWER", "tint": "8a6f9c", "hp": 2200, "size": 0.7}}}
  * from: tunneler (comes up out of the ground and lets BETA out), spitter (spits from range, long whip), artillery (long
    range shells that leave gas or smoke), fort_laser (a Fort-class with nine lasers; model by depibon, credit them),
    aberrant_alpha and aberrant_brute (big, fast Tank-class), reaver (a TSF-shaped BETA).
  * The game's own file, game_files/data/beta_big.json, lists every number each one takes. The ranges are in MOD_REFERENCE.md.
  * Put it in a mission with the MISSION BUILDER's BIG BETA, or as a "big" in a custom mission's "place" (OPERATIONS.md).
  * A bad one is left out, with a line in the log starting "BIG BETA:" that says why. Everyone in a game needs the same mod.
  * It can't have a model or an attack the game hasn't got.
Example (big_beta_example/): three copies and a custom mission with all of them.


5c. TSF stats: armour and movement (data/tsf_stats/<id>.json)
-------------------------------------------------------------

One file a machine: f4, f15, t94, a10k ... or a custom TSF's id (4e). The game's own files hold only "flight" (4e's drag):
every machine has the standard armour and movement. A patch changes only what it names (only on the game's own files:
f4, f15, t94, s94, a10k; for any other machine ship the whole file):
  patches/<your mod's id>/data/tsf_stats/f4.json:
  {"armour": {"torso": 300}, "move": {"noe_speed": 1.2, "run_speed": 0.9}}
gives the F-4 twice the torso (twice the hits to lose it), 20 % more NOE speed and a 10 % slower run.

"armour": each part's full HP. A part left out keeps the standard's. A quarter to four times the standard:
  head 100, torso 150, back 110, l_arm 100, r_arm 100, l_leg 100, r_leg 100, l_jump 100, r_jump 100,
  l_pintle 60, r_pintle 60 (the shoulder pylon mounts)

"move": multipliers, 1.0 = the standard, 0.5 to 2.0. A key left out is 1.0.
  walk_speed, run_speed   the walk and the run on the legs
  ground_accel            the legs getting up to speed
  turn                    the hull's turn on the legs and in jump mode
  jump, hop               Space's jump and Q / E's sidestep hop off the legs
  skim_speed, skim_accel  Shift's skim along the ground: top speed, pick-up
  hover_speed             jump mode on the units: top speed
  hover_top               jump mode with Shift: top speed
  hover_accel             jump mode's pick-up
  hover_boost             Shift's push in jump mode
  hover_brake             the retro-brake letting go in jump mode
  climb                   Space's top climb on the units
  jink                    Q / E's jet jink in the air
  noe_speed               NOE's top speed, cruise and boost (600 / 1000 km/h at 1.0)
  noe_accel               NOE's thrust: how fast it gets to its top speed (the top speed stays)
  noe_turn, noe_carve     the hull's turn in NOE, how hard its path follows the nose
  noe_strafe, noe_brake   A / D and S in NOE
  roll_rate               Q / E's roll in NOE
  dash                    the hard dash's reach
  dash_heat               the units' heat a hard dash
  burn                    every propellant use
  heat, cool              boost heating the units, the units cooling

  * Players' machines only: the AI wing keeps its own flight and the standard armour.
  * The hangar's LOADOUT shows the picked machine's figures under the MACHINE list, a changed one in amber.
  * A value out of range is set to the nearest it may be. A value that isn't a number, or a key the game doesn't know, is
    left out. Each gets a line in the log starting "TSF STATS:", and each machine that isn't the standard gets one at launch.
  * Spell the blocks exactly "flight", "armour" (British) and "move": a misspelt block ("armor") is ignored with no line
    in the log.
  * Every player in a game needs the same mod.


5d. Projectiles, missiles and racks (a gun's "projectile", data/equipment/racks/<id>.json)
-------------------------------------------------------------------------------------------

What a hand gun fires: add a "projectile" block to its file (4d). Without one it fires the game's own round.
  "projectile": {"kind": "explosive", "speed": 450, "radius": 9, "damage": 3, "falloff": 0.5,
                 "tracer": {"color": [1.0, 0.55, 0.2], "width": 1.4, "length": 0.7}}

  kind          "round" (the game's, the default), "explosive" (bursts where it lands), "beam" (an instant line: a laser or
                a flamer), "missile" (a rocket that homes on its lock, or on what's under the reticle)
  speed         30 - 1600 m/s (a missile's top speed: 600 at most). Left out: the gun's "stats" speed; a missile's and
                a rack's rockets': 250
  gravity       0 - 3         how much it falls, 1 = like the game's rounds, 0 = straight
  pierce        0 - 20        BETA it goes on through, each hit in full
  tracer        {"color": [r, g, b] or [r, g, b, a] (0 to 1; alpha 0.6 left out) or "#rrggbb", "width": 0.2 - 5,
                "length": 0.2 - 10}  the streak you see
  model         a res:// mesh, or a scene with one, drawn on the projectile, its nose along -Z ("model_scale" 0.05 - 10)
  explosive and missile:
    radius      1 - 60 m      the burst (default 8)
    damage      0 - 500       at the middle (default 10). A direct hit also does the gun's "dmg"; from a rack only
                              the burst counts
    falloff     0 - 1         the share it loses by the burst's edge (default 0.5)
  beam:
    range       50 - 1600 m   (default 800). It stops at the ground, a building or the first BETA ("pierce": more)
    width       0.1 - 6 m     (default 1)
  missile:
    turn        10 - 720      degrees a second it can turn (default 120)
    accel       10 - 1000     m/s2 up to its speed (default 200)
    fuel        0.5 - 20 s    of motor (default 5); then it coasts and falls 3 s more
    arm         0 - 500 m     before it can go off (default 30): it breaks up, no burst, if it hits before that
    lock_range  100 - 3000 m  how far the seeker locks (default 1500)
    lock_cone   1 - 45        degrees off the reticle it looks for a target: the seeker circle's size (default 10)
    launch_speed 10 - 200     m/s off the rail (default 40)
    smoke       true / false  a smoke trail (default true)

  * Hold the launcher's key to lock on, let go to fire a missile at each lock (5e). A quick tap with nothing locked:
    the BETA under the reticle, else the nearest in its cone; nothing there, the ground under the reticle. If its
    target dies on the way it looks once for another near it.
  * Your AI wingmen fire the game's round from a gun like this. So do the simulator's fights and the paint match.
  * Caps keep weak PCs smooth: 200 in flight, 12 of your own missiles at once.

Pauldron (shoulder) racks: no machine has the slot until a mod says where the racks go.
1. The machine: "pauldron_mounts" in its TSF stats file (5c; a patch for a built-in machine) or in your own TSF's tsf.json:
  patches/<your mod's id>/data/tsf_stats/f4.json:
  {"pauldron_mounts": [{"side": "right", "offset": [0.9, 1.3, 0.4], "rot": [8, 0, 0]},
                       {"side": "left", "offset": [-0.9, 1.3, 0.4]}]}
   Two at most, one a shoulder. "offset": metres from the shoulder armour's pivot (the rack moves with the arm), within
   10, "rot": degrees, within 360; a mount past those is left out. The missiles leave along the rack's -Z. Your own TSF
   takes its mounts from its tsf.json only (none there: its base machine's).
2. The rack: data/equipment/racks/<id>.json
  {
      "name": "MY RACK",
      "about": "One line for the hangar.",
      "model": "res://mod_assets/my_mod/my_rack.tscn",   a scene or a mesh (needed)
      "missiles": 4,                                 on each rack (1 - 24)
      "salvo": 2,                                    missiles a key press, and the locks the seeker takes (1 - 24)
      "salvo_gap": 0.25,                             seconds between them (0.05 - 2)
      "muzzle": [0, 0, -1.7],                        where they leave, metres in the model's frame (within 50; default 0, 0, 0)
      "lock": {"time_s": 0.4, ...},                  the seeker (5e; left out: the defaults)
      "projectile": {"kind": "missile", ...}         as above: "missile" (left out: a missile), or "explosive" for
                                                     unguided rockets
  }
   Optional too, as a gun's (4d, 4g): "issued", "order", "requires_tech", "picker". "drag" is read but doesn't count yet.
   Missiles you can see on the rack: name them Missile1, Missile2 ... in its scene, in the order they go. Each then
   leaves from its own place (not "muzzle") and is hidden as it goes; a refill shows them all again.
3. In the game: the hangar's PAULDRON RACKS row (machines with mounts only); the key PAULDRON RACKS: SALVO (KEYS >
   WEAPONS; MOUSE 5 or ` by default: hold to lock on, let go to fire); the HUD's MSL RACK 6 / 8. The racks fill up
   only in a RELOADING FRAME's bay.

equipment_example/ has both: TYPE 87 HE (data/equipment/guns/t87_he.json) and MSL RACK x4 (data/equipment/racks/
msl_rack4.json, two primitive-mesh scenes in mod_assets/, and the F-4's mounts in patches/).
Check them: NDIV.exe -- --equipment-check --mods=<your mod's id> prints each projectile as the game read it.
Multiplayer: as 4d. Everyone sees your shells, beams and missiles; the host decides what they hit.


5e. Missiles: arm, lock-on and salvo
------------------------------------

Every missile launcher (a rack, a missile gun in a hand or on a pylon) uses the same fire control:
  ARM    hold its key (the rack: `; a gun: its own trigger, LMB / RMB). A circle comes up on the HUD, as wide as
         the missile's "lock_cone".
  LOCK   targets in the circle lock one at a time: a box closes in on each and turns solid, a short tone each lock, a
         steady tone at full lock. Bigger BETA first (Destroyer-class, Grappler-class, Laser-class, Tank-class, then
         Soldier-class), the nearest first in each class; in PvP, rivals (they get a MISSILE LOCK warning).
  FIRE   let go: one missile a lock, in the order they locked, each homing on its own. A rack fires its whole salvo
         (extras go round the locks again); a gun fires one round a lock. A quick tap with no lock fires as before.
  A lock drops when its target dies or stays out of the circle or the range for longer than "drop_s".
  PINTLE AUTO pylon guns keep their own aim; AI wingmen fire the game's round.

Every number, and where it goes (the rack's or gun's file; a patch file can change any of them, 5a):
  lock time            "lock": {"time_s": 0.4}           0.05 - 5 s for each lock
  lock range           "projectile": {"lock_range": 1500}  100 - 3000 m
  lock cone            "projectile": {"lock_cone": 10}   1 - 45 degrees: the circle's size
  max locks            "lock": {"max_locks": 0}          0 - 12; 0: a rack's "salvo", a gun's rounds loaded
  locks per target     "lock": {"per_target": 2}         1 - 12, when there are fewer targets than locks
  lock drop time       "lock": {"drop_s": 0.5}           0 - 3 s out of the circle before a lock drops
  target order         "lock": {"priority": ["tsf", "destroyer", "grappler", "laser", "tank", "warrior"]}
  tones                "lock": {"tones": true}           false: silent
  homing turn rate     "projectile": {"turn": 120}       10 - 720 degrees a second
  top speed            "projectile": {"speed": 250}      30 - 600 m/s
  speed-up             "projectile": {"accel": 200}      10 - 1000 m/s2;  "launch_speed": 40 (10 - 200) off the rail
  fuel time            "projectile": {"fuel": 5}         0.5 - 20 s of motor, then 3 s of coasting
  arming distance      "projectile": {"arm": 30}         0 - 500 m before it can go off
  salvo size           rack "salvo": 2                   1 - 24 (a gun: one round a lock)
  salvo spacing        rack "salvo_gap": 0.25            0.05 - 2 s between launches (a gun: its "stats" "rate")
  The burst: "radius", "damage", "falloff" (5d). The "lock" block sits at the top of the file, beside "projectile".
  equipment_example/'s MSL RACK x4 lists every one of them at its default.
  --equipment-check prints the seeker as the game read it ("lock 0.40 s each, ...") and what it changed.


5f. Extra pylon arms and how good the auto aim is (data/pylon_fcs.json)
------------------------------------------------------------------------

For an advanced TSF: a second pair of gun arms, and the fire control (FCS) that aims the pylon guns on their own. The
game's machines have neither until a mod says so. Every key, its default and its range: MODDING.txt, "Extra pylon arms
and pylon FCS".

1. The arms: "aux_pylons" in the machine's TSF stats file (5c; a patch for a built-in machine) or your TSF's tsf.json:
     {"aux_pylons": [{"side": "left", "offset": [-2.0, 1.2, 1.6], "reach": 2.5, "yaw": [-170, 170], "pitch": [-20, 70]},
                     {"side": "right", "offset": [2.0, 1.2, 1.6], "reach": 2.5, "fcs": "mk2_fcs"}]}
   offset (metres from the torso), rot, reach (the mast), stow_deg, yaw / pitch (the gun's arcs, degrees), fcs (below),
   model (your own mast). The hangar then shows EXTRA LEFT / RIGHT PYLON: as the shoulder pylon, 87-P, 57 mm, a pylon
   gun, or empty.
2. In the game, the EXTRA PYLONS key (default -) switches the pair: AUTO, each arm firing at its own targets all round;
   or FORWARD, out with the pylons (T) and fired on their triggers. So two forward and two on auto, or any mix.
3. How good the auto aim is: a profile in data/pylon_fcs.json (a patch file, 5a). Any key you leave out is the game's:
     {"profiles": {"mk2_fcs": {"slew_deg_s": 160, "fire_deg": 6, "spread": 0.003, "range": {"grappler": 800}}}}
   slew_deg_s     120     20 - 300   degrees a second it turns onto a target
   fire_deg       8       0.5 - 30   it fires once the barrel is this near the target
   settle_s       0       0 - 3      it holds fire this long after switching to a target far off its aim
   spread         0.004   0.001 - 0.05  extra scatter (radians)
   scan_s         0.25    0.1 - 2    seconds between looks for targets
   keep / split / grace_s / los_tries / flank_deg / close_m / close_bonus / charge_bonus / ahead: target picking
   score / range  what each BETA class is worth, and how far out it's fired on
   A machine's shoulder pylons use the profile named by "pylon_fcs" in its TSF stats (one id, or [left, right]);
   an extra arm, its mount's "fcs". Out of range: the nearest, a PYLON FCS: line in the log.


5g. Settings of your own: on/off switches for the player

List them in mod.json, and they show on SETTINGS > MOD SETTINGS under your mod's name while it's on:
  "settings": [
      {"id": "hard_rounds", "name": "HARDER AMWS-21 ROUNDS", "hint": "The AMWS-21 does more damage a round.", "default": true},
      {"id": "cheap_hats", "name": "CHEAP BOONIE HAT", "hint": "The boonie hat costs 5 at the COMMISSARY."}
  ]
Put what each one switches on in options/<its id>/, laid out like the mod itself:
  options/hard_rounds/patches/<your mod's id>/data/equipment/guns/amws21.json
  options/<its id>/assets/... or data/... for whole files
On, they go in over your mod's own files, as if the options/<id>/ weren't there. Off, they're left out.
  * "id": lower case letters, digits, - and _. Players' choices are kept by it, so don't change it later.
  * "name" up to 40 characters, "hint" one line. "default": true starts it on; left out, it starts off.
  * On or off only, 24 a mod. The player restarts the game after a change.
  * Two of your settings with the same file in them (a patch too), both on: the lower one in the list wins it.
  * In multiplayer a switched-on data file counts like any other: everyone needs the same setting. Pictures, sounds and
    models don't have to match.
  * A setting that can't be used is left out, and MODS says why under your mod.
  * Needs game version 0.8. Older versions ignore "settings" and options/.
Example: settings_example/.


5h. A tab of your own for your custom missions

In mod.json:
  "missions": {"tab": "NORTH WATCH", "menu": true}
The missions in your mod's data/operations/ get a tab of that name on the mission board. With "menu": true they also get an
entry on the main menu, which opens CUSTOM MISSIONS with only them. They stay under FROM YOUR MODS too.
  * "tab" up to 20 characters. "menu" is true or false; left out, it's false.
  * Three mods can have a tab at once, the first three in the MODS order.
  * Multiplayer: the mission that's primed is sent whole to the others, so they don't need your mod to fly it. If it uses
    anything else of your mod's under data/ (BETA, guns, radio lines, sounds), they do.
  * If it can't be used it's left out, and MODS says why under your mod.
  * Needs game version 0.8. Older versions ignore "missions".
Example: big_beta_example/.

Making missions with a program of your own: save each as a JSON file in the missions folder (CUSTOM MISSIONS > OPEN MISSIONS
FOLDER). The game reads the folder each time a list opens, so there's no restart.


6. LIMITS AND GOOD MANNERS
--------------------------

  * No code: scripts, plugins and DLLs are refused, and so is a scene with a script inside it. A scene may keep using the
    game's own scripts.
  * No network settings: a mod with data/master_server.json or data/servers.json is refused, and a patch on either is skipped.
  * The joints, sizes, gait, damage and gameplay numbers that live in the game's code can't be changed by a mod
    (a machine of your own brings its own joints and size: 4e).
  * Multiplayer: mods that change files under data/ (missions, gear, units, lines), whole or by a patch, have to match,
    or the host turns the joiner away. The MODS order matters only where it changes the finished data. Models, textures,
    sounds, pilots and TSF models aren't compared: each player sees their own. A few data files are left out:
    data/player_callsigns.json (the enlist screen's callsign list), data/controls_card.json (the F1 card's words),
    data/mission_builder_manual.txt, data/research/, and the cosmetic ones (data/wardrobe.json, data/prop_holds.json,
    data/hairstyles.json: what you wear or hold; others only get the item's id; data/pilot_motion.json). Every other one must match, even one that only changes your own screens or radio.
  * Two mods with the same file: only the one lower in the MODS list is used, and MODS says FILE CLASH. Start the ids of
    your new items with your mod's id (mymod_rifle), so yours never land on another mod's. Patches (5a) never clash.
  * Bug reports and crash reports list the mods you had on. If something breaks, try with the mods off first
    (NDIV.exe -- --no-mods, or untick them). If the game won't start with a mod on, the next launch starts with every mod off.
  * Credit the people whose models you build on (CREDITS.txt). This is a free fan game: never sell a mod or ask money for one.
