class_name PilotEnlist
extends RefCounted
## THE ENLIST (the lounge port, phase 9: docs/lobby_iso_port_plan.md): a new pilot's papers, drawn out of lounge.gd so
## the old lounge and the iso base (ChibiLobby) share one: the creator (name, body, voice, head, model, hair, face,
## colours, the wardrobe kept or not, a live preview and the comm portrait), the CALLSIGN step (docs/player_callsigns.md:
## a sortie pilot the whole pool, the campaign's character the curated list, or typed), the identity locks, then the pilot
## made, in the slot in use. And the cards that lead to it: the prologue's "a new pilot reports for duty", KILLED IN ACTION,
## EXECUTED. With a pilot alive in another slot, each offers to fly them instead (fly_another).
##
## The world (the lobby) answers:
##   _panel(title, closable) / _label / _button / _close_panel / ui    the lobby's panels
##   _look                                                            the look being made (the world keeps it)
##   enlist_preview(look)                                             her own figure in the lobby, dressed as it
##   enlisted()                                                       the new pilot made: into the lobby with her
##   renamed()                                                        an existing pilot's callsign settled
##   _card_skip                                                       (a var) the new pilot's card: a key skips it

const VOICES := [["Bright and spirited (f)", "female"], ["Cool and composed (f)", "female"], ["Anime protagonist (m)", "male"], ["Deep and gravelly (m)", "male"], ["Young protagonist (m)", "male"], ["Older veteran (m)", "male"], ["Moody lone wolf (m)", "male"], ["Action hero (m)", "male"], ["Tomboy ace (f)", "female"], ["Ice-queen elite (f)", "female"], ["Tsundere rookie (f)", "female"]]
const VOICE_IDS := ["bright", "cool", "hero", "deep", "tsf_m1", "tsf_m2", "tsf_m4", "tsf_m6", "tsf_f1", "tsf_f2", "tsf_f8"]  # (tsf_*: the designed pilot voices, also pool voices: flying one keeps it out of newly generated pilots, the Developer 2026-11-20)
var hair_picked := ""
var _voice_for := {}  # (the voice last picked for each body, while the creator is up)
## VOICE PREVIEW (Ariesyris on Discord 2026-12-19; the Developer: "build it"): PREVIEW beside VOICE plays the next of three
## lines in the voice picked, each a take the radio already flies with: a check-in (the callsign clips, TAKA's 1 and 4, put
## together as the radio does), a lull banter line and a shout. Its words under the row, as the radio's subtitle. A new
## pick (or the body's switching it) stops it and starts again from the check-in. On VOICE VOLUME; heard even with VOICE
## ACTING off (asked for).
const PREVIEW_LINES := [["cs/me_%s_taka1_to_calm", "cs/me_%s_taka4_from_calm"], ["me_bt_promise_%s"], ["me_getoff_%s"]]
var _pv_i := 0
var _pv_queue := []
var _pv_player: AudioStreamPlayer
var _pv_text: Label
static var _pv_words := []  # [ja, en] for each of PREVIEW_LINES (data/radio_lines.json)
const HAIR_COLOURS := ["#2a2320", "#5a3a22", "#c9a25a", "#e8e0d0", "#b0b4c0", "#c0392b", "#2c5aa0", "#e88aa8", "#3a7a4a", "#7a4ab0"]
const EYE_COLOURS := ["#3a2a1a", "#2c6ac0", "#3a9a5a", "#c0392b", "#e0a020", "#8a4ac0", "#808890"]
const SUIT_COLOURS := ["#c0392b", "#2c6ac0", "#e08a20", "#3a9a5a", "#8a4ac0", "#e0e0e0", "#d4b020", "#20a0a0"]

var L: Object
var enlist_name := ""  # the creator's NAME, kept across its callsign step
var enlist_cs := ""  # the callsign step's pick, kept across BACK
var cs_picker: CallsignPicker
var cs_confirm: Button
var creator_keep := true  # "keep your current look": false = the new pilot starts with the WARDROBE cleared
var creator_preview: ChibiSprite
var creator_face: TextureRect
var refined_default := false  # (the iso base: MODEL starts on Refined, its style)


func _init(lobby: Object) -> void:
	L = lobby


func open_creator(keep := false) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if L.has_method("creator_stage"):
		L.creator_stage(true)
	if not keep:  # (back from the callsign step: the look as it was)
		L._look = Chibi.random_look(RandomNumberGenerator.new())
		L._look["officer"] = false
		if refined_default:
			L._look["refined"] = true
		enlist_name = ""
		enlist_cs = ""
		_voice_for = {}
	var p: Control = L._panel("ENLIST  /  新規登録", false)
	# A big live preview of your pilot beside the form.
	creator_preview = ChibiSprite.new(Vector2i(120, 154), L._look)
	creator_preview.scale = Vector2(2.2, 2.2)
	creator_preview.position = Vector2(1060, 470)
	creator_preview.facing = PI
	L.ui.add_child(creator_preview)
	# ... and your comm portrait (what the wing sees on the radio), big, beside it
	creator_face = TextureRect.new()
	creator_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	creator_face.position = Vector2(560, 60)
	creator_face.size = Vector2(340, 340)
	var fr := Panel.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0, 0, 0, 0)
	fsb.border_color = Color(0.45, 0.85, 1.0)
	fsb.set_border_width_all(2)
	fr.add_theme_stylebox_override("panel", fsb)
	fr.set_anchors_preset(Control.PRESET_FULL_RECT)
	creator_face.add_child(fr)
	var cap: Label = L._label("COMM PORTRAIT  /  通信画像", 13, Color(0.45, 0.85, 1.0))
	cap.position = Vector2(0, 344)
	creator_face.add_child(cap)
	L.ui.add_child(creator_face)
	# (the panel closing takes the preview and portrait with it)
	p.tree_exited.connect(func():
		if is_instance_valid(creator_preview):
			creator_preview.queue_free()
		if is_instance_valid(creator_face):
			creator_face.queue_free())
	preview()
	var box: VBoxContainer = p.get_meta("box")
	if Pilots.account.get("new_pilot_due", false):
		var fr_l: Label = L._label("REPORTING FOR DUTY  /  着任申告\nKitayama airfield. Captain Kurenai's wing has a slot open: 04. Fill in your papers, pilot.", 13, Color(1, 0.75, 0.35))
		fr_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fr_l.custom_minimum_size = Vector2(480, 0)
		box.add_child(fr_l)
	var name_e := _line(box, "NAME", enlist_name)
	var male := String(L._look.get("body", "female")) == "male"
	L._look["voice"] = String(L._look.get("voice", "tsf_m1" if male else "tsf_f1"))
	var voice_ob := [null]
	var hair_obs := [null]  # (the HAIR row, made below: its names follow the body)
	var human_rows: Array = []  # (HAIR, SKIN, EYES: hidden for Dog and Frog)
	# (Dog and Frog, the Developer 2026-11-02: Rex and Ace's heads (Chibi.HEADS doge / frog) and their existing portraits,
	# no hair, skin or eye choice; in the lobby they keep the old chibi with that head until they get a set 4 model)
	var body_ob := [null]
	var bodies := ["Woman", "Man", "Dog", "Frog"] if Set4Pilot.on() else ["Woman", "Man"]
	var head0 := Chibi.head_of(L._look)
	var cur_body := 2 if head0 == "doge" else (3 if head0 == "frog" else (1 if male else 0))
	_choice(box, "BODY", bodies, cur_body if cur_body < bodies.size() else 0, func(i):
		var pet: bool = i >= 2
		L._look["head"] = ["human", "human", "doge", "frog"][i]
		for r in human_rows:
			(r as Control).visible = not pet
		if pet:
			L._look["body"] = "male"
			_voice_fit(voice_ob[0])
			return
		L._look["body"] = ["female", "male"][i]
		if hair_obs[0] != null and Set4Pilot.on():  # (the set 4 styles: a list per body)
			var ob := hair_obs[0] as OptionButton
			ob.clear()
			for n in Set4Pilot.hair_names(i == 1):
				ob.add_item(String(n))
			ob.selected = 0
			Set4Pilot.set_hair(L._look, 0)
			_keep_hair_colour()
		elif hair_obs[0] != null:
			var hn := Chibi.hair_names(i == 1, bool(L._look.get("refined", false)))
			for k in hn.size():
				(hair_obs[0] as OptionButton).set_item_text(k, String(hn[k]))
		_voice_fit(voice_ob[0]))
	body_ob[0] = (box.get_child(box.get_child_count() - 1) as HBoxContainer).get_child(1)
	_choice(box, "VOICE", [], 0, func(i):
		L._look["voice"] = String((voice_ob[0] as OptionButton).get_item_metadata(i))
		var body := voice_body(L._look)
		if body != "":
			_voice_for[body] = L._look["voice"]
		_pv_stop())
	var vrow := box.get_child(box.get_child_count() - 1) as HBoxContainer
	voice_ob[0] = vrow.get_child(1)
	_voice_fit(voice_ob[0])
	_pv_row(box, vrow)
	if Set4Pilot.on():  # (the Developer 2026-11-02: the set 4 Meshy pilots; their colours are their own, so no MODEL,
		# HEAD or FACE rows: the hairstyle, its colour, the skin tone and the eyes)
		var hs: Array = Set4Pilot.hairs(male)
		if String(L._look.get("set4_hair", "")) not in hs:
			Set4Pilot.set_hair(L._look, 0)
		var before := box.get_child_count()
		_choice(box, "HAIR", Set4Pilot.hair_names(male), Set4Pilot.hair_index(L._look), func(i): Set4Pilot.set_hair(L._look, i); _keep_hair_colour())
		hair_obs[0] = (box.get_child(box.get_child_count() - 1) as HBoxContainer).get_child(1)
		_swatches(box, "HAIR COLOUR", HAIR_COLOURS, "hair")  # (the Developer 2026-11-06 #25: tinted on the model, Set4Pilot.hair_tint_of)
		_choice(box, "SKIN", ["Tone 1", "Tone 2", "Tone 3", "Tone 4"], int(L._look.get("skin", 1)), func(i): L._look["skin"] = i)
		_swatches(box, "EYES", EYE_COLOURS, "eyes")
		for k in range(before, box.get_child_count()):
			human_rows.append(box.get_child(k))
			(box.get_child(k) as Control).visible = cur_body < 2
	else:
		var heads := Chibi.HEADS.filter(func(h): return not h in Chibi.BENCHED_HEADS)  # (Apu, Peepo benched)
		var head_names := heads.map(func(h): return Chibi.HEAD_NAMES[Chibi.HEADS.find(h)])
		_choice(box, "HEAD", head_names, heads.find(Chibi.head_of(L._look)), func(i): L._look["head"] = heads[i])
		var relabel_hair := func():  # (the HAIR names follow the body and the MODEL)
			if hair_obs[0] != null:
				var hn := Chibi.hair_names(String(L._look.get("body", "female")) == "male", bool(L._look.get("refined", false)),
					bool(L._look.get("mature", false)))
				for k in hn.size():
					(hair_obs[0] as OptionButton).set_item_text(k, String(hn[k]))
		# (Mature, the Developer 2026-11-02: the PixelLab adult head on the refined body; women only so far)
		_choice(box, "MODEL", ["Classic", "Refined", "Mature"], 2 if bool(L._look.get("mature", false)) else (1 if bool(L._look.get("refined", false)) else 0), func(i):
			L._look["refined"] = i >= 1
			L._look["mature"] = i == 2
			relabel_hair.call())
		_choice(box, "HAIR", Chibi.hair_names(male, bool(L._look.get("refined", false)), bool(L._look.get("mature", false))), int(L._look.get("hair_style", 0)), func(i): L._look["hair_style"] = i)
		hair_obs[0] = (box.get_child(box.get_child_count() - 1) as HBoxContainer).get_child(1)
		_choice(box, "FACE", Chibi.AGE_NAMES, Chibi.AGES.find(String(L._look.get("age", "young"))), func(i): L._look["age"] = Chibi.AGES[i])  # (refined only)
		_swatches(box, "HAIR COLOUR", HAIR_COLOURS, "hair")
		_choice(box, "SKIN", ["Tone 1", "Tone 2", "Tone 3", "Tone 4"], int(L._look.get("skin", 0)), func(i): L._look["skin"] = i)
		_swatches(box, "EYES", EYE_COLOURS, "eyes")
	_swatches(box, "SUIT", SUIT_COLOURS, "suit")
	if not Cosmetics.loadout().is_empty():  # the WARDROBE: a new pilot inherits the account's look (or starts plain)
		Cosmetics.apply_to(L._look)
		var keep_cb := CheckBox.new()
		keep_cb.text = "Keep your current look (the WARDROBE's hat, hair, eyewear...)"
		keep_cb.button_pressed = true
		keep_cb.add_theme_font_override("font", Game.font)
		keep_cb.toggled.connect(func(on: bool):
			creator_keep = on
			if on:
				Cosmetics.apply_to(L._look)
			else:
				L._look.erase("cos")
			preview())
		box.add_child(keep_cb)
		creator_keep = true
	var row := HBoxContainer.new()
	box.add_child(row)
	row.add_child(L._button("RANDOM", func():
		var keep_head = L._look.get("head", "human")
		var was_refined := bool(L._look.get("refined", false))
		var was_mature := bool(L._look.get("mature", false))
		var voice := String(L._look.get("voice", ""))
		L._look = Chibi.random_look(RandomNumberGenerator.new())
		L._look["officer"] = false
		L._look["head"] = keep_head
		if was_refined:
			L._look["refined"] = true
		if was_mature:
			L._look["mature"] = true
		if Set4Pilot.on():
			Set4Pilot.set_hair(L._look, randi())
			if hair_obs[0] != null:
				var ob := hair_obs[0] as OptionButton
				ob.clear()
				for n in Set4Pilot.hair_names(String(L._look.get("body", "female")) == "male"):
					ob.add_item(String(n))
				ob.selected = Set4Pilot.hair_index(L._look)
		if creator_keep:
			Cosmetics.apply_to(L._look)
		if Set4Pilot.on() and keep_head in ["doge", "frog"]:
			L._look["body"] = "male"
		else:
			(body_ob[0] as OptionButton).selected = 1 if String(L._look["body"]) == "male" else 0
		L._look["voice"] = voice
		_voice_fit(voice_ob[0])
		preview()))
	row.add_child(L._button("NEXT: CALLSIGN  >", func():
		enlist_name = name_e.text.strip_edges()
		open_callsign_step()))
	_another(row, func():
		enlist_name = name_e.text.strip_edges()
		fly_another(func(): open_creator(true)))
	if Pilots.account["pilots_lost"] > 0:
		box.add_child(L._label("Pilots lost from your account: %d" % Pilots.account["pilots_lost"], 13, Color(1, 0.5, 0.4)))


## The body a look's voices go by: "female" / "male", or "" (any voice) for Dog and Frog.
static func voice_body(look: Dictionary) -> String:
	if Chibi.head_of(look) in ["doge", "frog"]:
		return ""
	return "male" if String(look.get("body", "female")) == "male" else "female"


## A voice with no stated gender (or one not in VOICES) fits every body.
static func voice_fits(id: String, body: String) -> bool:
	var k := VOICE_IDS.find(id)
	var g := String(VOICES[k][1]) if k >= 0 else ""
	return body == "" or g == "" or g == body


static func all_voices() -> Array:
	return range(VOICE_IDS.size()).map(func(k): return [VOICES[k][0], VOICE_IDS[k]])


## A VOICE list ([label, id] pairs) cut to a body, shared with the playtest menu; each item's id is its metadata.
## `current` is listed and selected whatever it is: a saved pilot keeps a voice that doesn't match.
static func fill_voices(ob: OptionButton, list: Array, body: String, current: String, prefix := "") -> void:
	var shown := list.filter(func(v): return v[1] == current or voice_fits(v[1], body))
	if current != "" and not shown.any(func(v): return v[1] == current):
		var k := VOICE_IDS.find(current)
		shown.append([VOICES[k][0] if k >= 0 else String(PilotGen.voice_def(current).get("name", current)), current])
	ob.clear()
	for v in shown:
		ob.add_item(prefix + String(v[0]))
		ob.set_item_metadata(ob.item_count - 1, v[1])
		if v[1] == current:
			ob.selected = ob.item_count - 1


## The creator's list for the body picked; a voice that doesn't fit gives way to that body's last pick, else its default.
func _voice_fit(ob: OptionButton) -> void:
	var body := voice_body(L._look)
	var id := String(L._look.get("voice", ""))
	if id == "" or not voice_fits(id, body):
		id = String(_voice_for.get(body, "tsf_m1" if String(L._look.get("body", "female")) == "male" else "tsf_f1"))
		_pv_stop()
	L._look["voice"] = id
	if body != "":
		_voice_for[body] = id
	fill_voices(ob, all_voices(), body, id)


## The callsign step: the whole pool (the campaign's own character: the curated list). Either can be typed
## instead (a custom callsign: text only, the radio calls that pilot by slot). rename = an existing pilot choosing (an
## older save's prompt): no BACK, saves on CONFIRM.
func open_callsign_step(rename := false) -> void:
	var whole := Pilots.whole_pool()
	var p: Control = L._panel("CALLSIGN  /  コールサイン", false)
	var box: VBoxContainer = p.get_meta("box")
	box.add_child(L._label(("Pick the name your wing will call you, from the whole list." if whole
		else "Pick the name your wing will call you.") + "  List callsigns are spoken on the radio; a typed one is text only.", 13, Color(0.75, 0.82, 0.9)))
	var cur := enlist_cs if not rename else (Pilots.session_callsign() if not Pilots.me.get("callsign_prompt", false) else "")
	cs_picker = CallsignPicker.new().setup(whole, cur, Pilots.taken_callsigns(), 330.0)
	box.add_child(cs_picker)
	var err: Label = L._label("", 14, Color(1, 0.45, 0.35))
	cs_picker.changed.connect(func(_c): err.text = "")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	box.add_child(err)
	if not rename:
		row.add_child(L._button("<  BACK", func():
			enlist_cs = cs_picker.value
			open_creator(true)))
	cs_confirm = L._button("CONFIRM" if rename else "ENLIST", func():
		if not cs_picker.is_valid():
			err.text = "Pick a callsign nobody living flies as."
			return
		var cs := cs_picker.value
		if rename:
			Pilots.set_callsign(cs)
			L._close_panel()
			Net.rename(String(Pilots.me["name"]), Pilots.session_callsign())
			L.renamed()
			return
		var n := enlist_name
		if n == "":
			n = "PILOT %d" % (randi() % 900 + 100)
		var why := Pilots.check_new_pilot(n, cs)  # the identity locks (who already served, who's alive)
		if why != "":
			err.text = why
			print("ENLIST refused %s '%s': %s" % [n, cs, why])
			return
		if not creator_keep:
			Cosmetics.set_loadout({})  # (the creator's "keep your current look" unticked: a plain new pilot)
		var new_game := bool(Pilots.account.get("new_pilot_due", false)) and Net.role == "solo"  # (after FIREFLIES: the intro next)
		Pilots.create(n, cs, L._look.duplicate())
		Pilots.me["voice"] = String(L._look.get("voice", "tsf_m1"))
		Pilots.save_pilot()
		print("ENLIST %s '%s' (%s, %s)" % [Pilots.me["name"], cs, "the campaign's" if Pilots.campaign else "slot %d" % (Pilots.slot + 1), "voiced" if Pilots.is_voiced(cs) else "custom"])
		L._close_panel()
		if new_game and not Game.automated() and not Pilots.campaign_ends():
			# A new game's pilot: the new intro, here in the base (scripts/iso_intro.gd; PASSING OUT is retired).
			IsoIntro.begin()
		L.enlisted()
		if new_game and Pilots.campaign_ends():
			story_so_far())
	row.add_child(cs_confirm)


## The campaign's end, for now: said once, to the pilot who comes to the base after it.
func story_so_far() -> void:
	Pilots.story_so_far = false
	L._say("BASE NETWORK", "That's the story so far. More of it comes in a later update. The MISSION BOARD in the ready room has the sorties, and Captain Kurenai's simulator is open.", 14.0)


## FLY ANOTHER PILOT, on a card or the creator, when another slot has one alive (Pilots.other_slots).
func _another(to: Container, cb: Callable) -> void:
	if not Pilots.other_slots().is_empty():
		to.add_child(L._button("FLY ANOTHER PILOT", cb))


## Who else there is: pick one and they're the one about the base (the empty slot stays empty till it's picked again).
func fly_another(back: Callable) -> void:
	var p: Control = L._panel("YOUR PILOTS  /  衛士", false)
	var box: VBoxContainer = p.get_meta("box")
	for i in Pilots.other_slots():
		var q: Dictionary = Pilots.pilot_in(i)
		box.add_child(L._button(Lang.t("\"%s\"   %s   %s, %d sorties") % [q.get("callsign", ""), q.get("name", "?"), PilotRanks.name(PilotRanks.of(q)), int(q.get("sorties", 0))], func():
			Pilots.select_slot(i)
			print("ENLIST: flying \"%s\" from slot %d instead" % [Pilots.me.get("callsign", ""), i + 1])
			L._close_panel()
			L.enlisted()))
	box.add_child(L._button("<  BACK", back))


func preview() -> void:
	if creator_preview:
		creator_preview.setup(L._look)
	if creator_face:
		creator_face.texture = PilotPortrait.texture(L._look)
	L.enlist_preview(L._look)


## A hair colour picked in the creator stays through a change of style (a style otherwise brings its own).
func _keep_hair_colour() -> void:
	if hair_picked != "":
		L._look["hair"] = hair_picked


func _line(box: Container, label: String, value: String) -> LineEdit:
	box.add_child(L._label(label, 13, Color(1, 0.7, 0.3)))
	var e := LineEdit.new()
	e.text = value
	e.max_length = 14
	e.custom_minimum_size = Vector2(320, 0)
	e.add_theme_font_override("font", Game.font)
	box.add_child(e)
	return e


func _choice(box: Container, label: String, names: Array, current: int, on_pick: Callable) -> void:
	var row := HBoxContainer.new()
	box.add_child(row)
	var l: Label = L._label(label, 13, Color(1, 0.7, 0.3))
	l.custom_minimum_size = Vector2(120, 0)
	row.add_child(l)
	var ob := OptionButton.new()
	for n in names:
		ob.add_item(String(n))
	ob.selected = maxi(current, 0)
	ob.item_selected.connect(func(i): on_pick.call(i); preview())
	row.add_child(ob)


## The PREVIEW button on the VOICE row, its player, and the words' line under the row.
func _pv_row(box: Container, vrow: HBoxContainer) -> void:
	var b: Button = L._button("\u25b6 PREVIEW", _pv_play)
	b.name = "VoicePreview"
	b.add_theme_font_size_override("font_size", 12)
	vrow.add_child(b)
	_pv_player = AudioStreamPlayer.new()
	_pv_player.finished.connect(_pv_next)
	vrow.add_child(_pv_player)
	_pv_text = L._label("", 12, Color(0.85, 0.88, 0.95))
	_pv_text.name = "VoicePreviewText"
	_pv_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pv_text.custom_minimum_size = Vector2(480, 0)
	_pv_text.visible = false
	box.add_child(_pv_text)
	_pv_i = 0


func _pv_play() -> void:
	if not is_instance_valid(_pv_player):
		return
	var v := String(L._look.get("voice", "tsf_m1"))
	var k := _pv_i % PREVIEW_LINES.size()
	_pv_i += 1
	_pv_queue = []
	for c in PREVIEW_LINES[k]:
		var path := "res://audio/radio/%s.wav" % (String(c) % v)
		if ResourceLoader.exists(path):
			_pv_queue.append(path)
	var w: Array = preview_words()[k]
	_pv_text.text = "%s\n%s" % w
	_pv_text.visible = not _pv_queue.is_empty()
	_pv_player.stop()
	_pv_player.bus = Game.voice_bus() if Game.voice_on else "Master"
	_pv_player.volume_db = 0.0 if Game.voice_on else linear_to_db(Game.voice_volume / 100.0)
	_pv_next()


func _pv_next() -> void:
	if _pv_queue.is_empty() or not is_instance_valid(_pv_player):
		return
	_pv_player.stream = load(String(_pv_queue.pop_front()))
	_pv_player.play()


func _pv_stop() -> void:
	_pv_queue = []
	_pv_i = 0
	if is_instance_valid(_pv_player):
		_pv_player.stop()
	if is_instance_valid(_pv_text):
		_pv_text.visible = false


## [ja, en] of each preview line: the check-in from the radio's callsign templates (TAKA, 1 to 4), the others their lines.
static func preview_words() -> Array:
	if not _pv_words.is_empty():
		return _pv_words
	var d = Mods.read_json("res://data/radio_lines.json")
	if not d is Dictionary:
		return [["", ""], ["", ""], ["", ""]]
	var cs: Dictionary = d.get("callsigns", {})
	var w: Dictionary = cs.get("wings", {}).get("TAKA", {"en": "Taka", "ja": "タカ"})
	var nums: Dictionary = cs.get("numbers", {"en": ["1", "2", "3", "4"], "ja": ["ワン", "ツー", "スリー", "フォー"]})
	var tpl: Dictionary = cs.get("templates", {}).get("to_from", {"en": "{to}, this is {from}. {body}", "ja": "{to}、こちら{from}。{body}"})
	var ja := String(tpl["ja"]).format({"to": String(w["ja"]) + String(nums["ja"][0]), "from": String(w["ja"]) + String(nums["ja"][3]), "body": ""})
	var en := String(tpl["en"]).format({"to": "%s-%s" % [w["en"], nums["en"][0]], "from": "%s-%s" % [w["en"], nums["en"][3]], "body": ""})
	_pv_words = [[ja.strip_edges(), en.strip_edges()]]
	for id in ["me_bt_promise", "me_getoff"]:
		var l: Dictionary = d.get("lines", {}).get(id, {})
		_pv_words.append([String(l.get("ja", "")), String(l.get("en", ""))])
	return _pv_words


func _swatches(box: Container, label: String, colours: Array, key: String) -> void:
	var row := HBoxContainer.new()
	box.add_child(row)
	var l: Label = L._label(label, 13, Color(1, 0.7, 0.3))
	l.custom_minimum_size = Vector2(120, 0)
	row.add_child(l)
	for c in colours:
		var b := Button.new()
		b.custom_minimum_size = Vector2(26, 22)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color.html(c)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.pressed.connect(func():
			L._look[key] = c
			if key == "hair":
				hair_picked = c
			preview())
		row.add_child(b)


# --- the cards that lead to the enlist ---

## After FIREFLIES (the prologue): a new pilot reports for duty; then the creator. (No time jump: the Developer 2026-11-06, the next mission is the same alarm from another squad.)
func new_pilot_card() -> void:
	if L.has_method("creator_stage"):
		L.creator_stage(true)  # (set before the card lifts off it)
	var layer := CanvasLayer.new()
	layer.layer = 90
	(L as Node).add_child(layer)
	var bgc := ColorRect.new()
	bgc.color = Color(0.0, 0.0, 0.0, 1.0)
	bgc.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bgc)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	layer.add_child(v)
	var rows := [["北山飛行場", 16, Color(0.6, 0.6, 0.62)], ["KITAYAMA AIRFIELD", 18, Color(0.75, 0.75, 0.78)],
		["", 10, Color.WHITE],
		["A NEW PILOT REPORTS FOR DUTY", 34, Color(1, 0.72, 0.3)], ["新任衛士、着任", 20, Color(1, 0.72, 0.3, 0.85)],
		["CAPT. KURENAI'S WING  /  SLOT 04", 15, Color(0.6, 0.85, 1.0)]]
	var labels := []
	for r in rows:
		var l: Label = L._label(String(r[0]), int(r[1]), r[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0
		v.add_child(l)
		labels.append(l)
	var tw := (L as Node).create_tween()
	for k in labels.size():
		tw.tween_property(labels[k], "modulate:a", 1.0, 0.5 if k < 3 else 0.9).set_delay(0.15 if k != 3 else 0.6)
	var done := [false]
	var finish := func():
		if done[0]:
			return
		done[0] = true
		L._card_skip = Callable()
		print("PROLOGUE card done: the enlist")
		var out := (L as Node).create_tween()
		out.tween_property(bgc, "modulate:a", 0.0, 0.8)
		out.parallel().tween_property(v, "modulate:a", 0.0, 0.6)
		out.tween_callback(layer.queue_free)
		out.tween_callback(open_creator)
	tw.tween_interval(4.5)
	tw.tween_callback(finish)
	L._card_skip = finish
	print("PROLOGUE card: a new pilot reports for duty")


## My pilot fell on the last sortie: who they were; the enlist.
func show_kia(entry: Dictionary, await_result := false) -> void:
	var p: Control = L._panel("KILLED IN ACTION  /  戦死", false)
	if await_result and Game.automated():  # (tests: the dead client enlists a new pilot while the flight fights on)
		(L as Node).get_tree().create_timer(2.0).timeout.connect(func():
			L._close_panel()
			open_creator()
			print("LOUNGE: the enlist (a new pilot's creator) after leaving the sortie dead; pilot alive %s, hall %d" % [Pilots.has_pilot(), (Pilots.server.get("hall", []) as Array).size()]))
	var box: VBoxContainer = p.get_meta("box")
	box.add_child(L._label("%s %s \"%s\"" % [entry.get("rank", ""), entry.get("name", "?"), entry.get("callsign", "")], 26, Color(1, 0.4, 0.35)))
	box.add_child(L._label("%s\n%d sorties. %d BETA killed.\n\nTheir quarters have been sealed. Their name is on the wall." % [entry.get("cause", ""), int(entry.get("sorties", 0)), int(entry.get("kills", 0))], 17, Color(0.9, 0.9, 0.9)))
	box.add_child(L._button("ENLIST A NEW PILOT", func(): L._close_panel(); open_creator()))
	_another(box, func(): fly_another(show_kia.bind(entry)))


## My pilot was executed: the court-martial's record; the enlist.
func show_executed(rec: Dictionary) -> void:
	var p: Control = L._panel("EXECUTED  /  銃殺刑", false)
	var box: VBoxContainer = p.get_meta("box")
	box.add_child(L._label("%s %s \"%s\"" % [rec.get("rank", ""), rec.get("name", "?"), rec.get("callsign", "")], 26, Color(1, 0.4, 0.35)))
	var entry: Dictionary = rec.get("entry", {})
	var ch: Array = entry.get("charges", [])
	box.add_child(L._label("Court-martialled after %s, %s.\nFound guilty of %s.\nShot by firing squad at dawn.\n\nStruck from the roll. Their quarters have been cleared. Their name is not on the wall." % [
		rec.get("mission", "the operation"), rec.get("date", ""), ", ".join(ch).to_lower() if not ch.is_empty() else "misconduct"], 17, Color(0.9, 0.9, 0.9)))
	box.add_child(L._button("ENLIST A NEW PILOT", func(): L._close_panel(); open_creator()))
	_another(box, func(): fly_another(show_executed.bind(rec)))
	print("LOUNGE: EXECUTED card for %s %s \"%s\" (pilot alive: %s; hall %d entries, this one %s; struck from the roll: %d; pilots lost %d)" % [
		rec.get("rank", ""), rec.get("name", ""), rec.get("callsign", ""), Pilots.has_pilot(), (Pilots.server.get("hall", []) as Array).size(),
		"IN THE HALL (wrong)" if (Pilots.server.get("hall", []) as Array).any(func(h): return h.get("id", "") == entry.get("id", "x")) else "not in the hall",
		(Pilots.server.get("struck", []) as Array).size(), int(Pilots.account.get("pilots_lost", 0))])
	if Game.automated():
		(L as Node).get_tree().create_timer(2.0).timeout.connect(func():
			L._close_panel()
			open_creator()
			print("LOUNGE: the enlist (a new pilot's creator) after the execution")
			(L as Node).get_tree().create_timer(2.0).timeout.connect(func(): (L as Node).get_tree().quit()))
