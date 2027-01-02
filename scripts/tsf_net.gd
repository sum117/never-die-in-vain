class_name TsfNet
extends Control
## The lounge info terminal (the ARCHIVE, 2026-10-22; the Developer: "a simple Acorn Archimedes style early
## Windows OS, some nice lore entry pages, simple but pretty and detailed"): an Imperial Army base terminal of
## the period, running TSF-NET, a little window desktop in a beige monitor. Grey bevelled windows with a cream
## title bar (close box left, size box right), a filer of folder and file icons, document windows with a
## scroll bar, an icon bar along the bottom (the ARCHIVE drive, the TSF-NET info icon, the clock, LOG OFF),
## and its own pointer while it's up.
##
## The archive's contents are data: data/terminal_lore.json (folders, documents, figures); PERSONNEL adds the
## base's living pilots from the save (read only: nothing here writes); MANUALS pulls the pilot's manual
## pages from data/lore.json. Everything is laid out on a 640 x 480 virtual screen scaled to the monitor
## (crisp at any window size). Nothing of it exists while it's closed; open, it redraws on change only (and
## the clock once a second).
##
## Mouse: click a folder or a file to open it, drag a title bar, the scroll bar / wheel; Esc closes the front
## window, then logs off; Up / Down / PgUp / PgDn / Home / End scroll the front window.
## Tests: open_folder(id), open_entry(id), front(), close_front(), folder_items(id).
##
## THE COMMISSARY (2026-10-24, the pilot's bedroom: "use the very old windows / archimedes style you did on the lobby
## pc"): set `shop` to an object with shop_items() -> [{id, name, cat, price, owned, can, thumb}] (+ "equip": a label for an owned one's
## button, clicked = shop_buy again, and "equipped": the one in use; a sidearm's CARRY), shop_credits() and
## shop_buy(id) -> bool, and the icon bar gets a COMMISSARY icon opening the store window (open_shop()). An item's "tab" (none =
## QUARTERS) puts it under that tab of the window (2026-12-17: CLOTHING); one tab only = no tabs drawn.

signal closed

const DATA := "res://data/terminal_lore.json"
const LORE := "res://data/lore.json"
const VW := 640.0
const VH := 480.0
const BAR_Y := 452.0  # the icon bar's top (virtual)
const TB := 18.0  # a title bar
const BD := 3.0  # a window's border
const SBW := 15.0  # a scroll bar
const STATUS := 15.0  # a filer's status line

const C_DESK := Color(0.39, 0.5, 0.53)
const C_FACE := Color(0.8, 0.8, 0.8)
const C_LIGHT := Color(1, 1, 1)
const C_SHADE := Color(0.53, 0.53, 0.53)
const C_DARK := Color(0.12, 0.12, 0.13)
const C_TITLE := Color(0.97, 0.88, 0.55)  # the focused window's title bar (cream)
const C_TITLE_OFF := Color(0.87, 0.87, 0.87)
const C_SEL := Color(0.13, 0.22, 0.56)
const C_PAPER := Color(0.995, 0.985, 0.955)
const C_INK := Color(0.08, 0.08, 0.11)
const C_WELL := Color(0.62, 0.66, 0.72)
const CLASS_COL := {"PUBLIC": Color(0.15, 0.35, 0.7), "RESTRICTED": Color(0.72, 0.42, 0.05), "CONFIDENTIAL": Color(0.75, 0.1, 0.1),
	"MANUAL": Color(0.2, 0.5, 0.25), "PERSONNEL": Color(0.4, 0.25, 0.55)}

static var _data: Dictionary = {}

var lounge = null  # (unused by the terminal itself: the lounge closes it as its panel)
var shop = null  # the COMMISSARY's store (the bedroom), or null: no COMMISSARY icon
var k := 1.0  # virtual -> screen pixels
var screen := Rect2()
var desk: Control
var bar: Control  # the icon bar (under the windows: they never reach it); redrawn for the clock
var _items_cache: Dictionary = {}
var f_ui: SystemFont
var f_bold: SystemFont
var f_head: SystemFont
var f_doc: SystemFont
var f_cap: SystemFont
var f_mono: SystemFont
var _wins: Array = []  # TnWin, back to front
var _root: TnWin  # the ARCHIVE filer
var _folder: TnWin  # the open folder's filer
var _doc: TnWin  # the open document
var _about: TnWin
var _shop_win: TnWin
var _awards_win: TnWin
var _research_win: TnWin  # RESEARCH (list item 12, scripts/research_page.gd): only when a mod adds a research tree
var _award_tex: Dictionary = {}  # award id -> its ribbon / badge picture
var _shop_tab := "QUARTERS"
var _boot: Control
var _boot_t := 0.75
var _clock_t := 0.0
var _bar_hits: Array = []  # [Rect2, id]
var _tex: Dictionary = {}
var _drag: TnWin
var _drag_off := Vector2.ZERO
var _thumb: TnWin
var _thumb_off := 0.0


## A window on the desktop (its data; TsfNet draws it and takes its input).
class TnWin extends Control:
	var kind := ""  # filer / doc / about / shop
	var title := ""
	var vrect := Rect2()  # its place on the desktop (virtual)
	var folder := ""  # a filer's folder id ("" = the ARCHIVE root)
	var items: Array = []  # a filer's icons: {name, title, kind, id, class}
	var entry: Dictionary = {}  # a doc's entry
	var blocks: Array = []  # a doc's laid-out content
	var figs: Array = []  # a doc's LoreGraphic figures: [Control, y]
	var scroll := 0.0
	var content_h := 0.0
	var hover := -1
	var sel := -1
	var maxed := false
	var restore := Rect2()
	var client: Control
	var laid := Vector2.ZERO  # the client size the doc was laid out for


static func data() -> Dictionary:
	if _data.is_empty():
		var d = Mods.read_json(DATA)
		_data = d if d is Dictionary else {"folders": [], "entries": []}
	return _data


## The documents as they stand on this base. Hotaru Flight's end isn't given away: until FIREFLIES has been flown here
## (LoungeCast.flown: the flight is still about the base) an entry with "after": "fireflies" isn't in the archive, and one
## with "before": {...} has those keys in place of its own.
static func entries() -> Array:
	if LoungeCast.flown():
		return data()["entries"]
	var out := []
	for e: Dictionary in data()["entries"]:
		if String(e.get("after", "")) != "fireflies":
			out.append(e.merged(e["before"], true) if e.has("before") else e)
	return out


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vs := get_viewport().get_visible_rect().size
	var h := minf(vs.y * 0.86, vs.x * 0.86 * 0.75)
	screen = Rect2(Vector2((vs.x - h * 4.0 / 3.0) * 0.5, (vs.y - h) * 0.42).round(), Vector2(h * 4.0 / 3.0, h).round())
	k = screen.size.y / VH
	f_ui = _font(["Microsoft Sans Serif", "MS Sans Serif", "Tahoma", "Arial"], false)
	f_bold = _font(["Microsoft Sans Serif", "MS Sans Serif", "Tahoma", "Arial"], false, 700)
	f_head = _font(["Arial", "Helvetica", "Microsoft Sans Serif"], true, 700)
	f_doc = _font(["Times New Roman", "Georgia", "Liberation Serif", "serif"], true)
	f_cap = _font(["Times New Roman", "Georgia", "Liberation Serif", "serif"], true, 400, true)
	f_mono = _font(["Courier New", "Consolas", "Lucida Console", "monospace"], true)
	desk = Control.new()
	desk.position = screen.position
	desk.size = screen.size
	desk.clip_contents = true
	desk.mouse_filter = Control.MOUSE_FILTER_STOP
	desk.draw.connect(_draw_desk)
	add_child(desk)
	bar = Control.new()
	bar.position = Vector2(0, px(BAR_Y))
	bar.size = Vector2(screen.size.x, screen.size.y - px(BAR_Y))
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.draw.connect(_draw_bar)
	bar.gui_input.connect(_bar_input)
	desk.add_child(bar)
	_root = _open_filer("", Rect2(10, 10, 238, 168))
	_boot = Control.new()  # the power-on screen, a moment
	_boot.size = screen.size
	_boot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boot.draw.connect(_draw_boot)
	desk.add_child(_boot)
	_set_pointer(true)


func _exit_tree() -> void:
	_set_pointer(false)


func _font(names: Array, aa: bool, weight := 400, italic := false) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(names)
	f.font_weight = weight
	f.font_italic = italic
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY if aa else TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NORMAL
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return f


func fs(v: float) -> int:
	return maxi(8, int(round(v * k)))


func px(v: float) -> float:
	return round(v * k)


func _t1() -> float:  # a 1-virtual-pixel line, at least one screen pixel
	return maxf(1.0, floor(k))


func _process(dt: float) -> void:
	if _boot != null:
		_boot_t -= dt
		if _boot_t <= 0.0:
			_boot.queue_free()
			_boot = null
	_clock_t -= dt
	if _clock_t <= 0.0:
		_clock_t = 1.0
		bar.queue_redraw()  # (the clock)


# --- the pointer: a two-colour arrow of the period, while the terminal is up ---

func _set_pointer(on: bool) -> void:
	if not on or DisplayServer.get_name() == "headless":
		Input.set_custom_mouse_cursor(null)
		return
	var art := [
		"B...........",
		"BB..........",
		"BRB.........",
		"BRRB........",
		"BRRRB.......",
		"BRRRRB......",
		"BRRRRRB.....",
		"BRRRRRRB....",
		"BRRRRRRRB...",
		"BRRRRRRRRB..",
		"BRRRRRBBBBB.",
		"BRRBRRB.....",
		"BRB.BRRB....",
		"BB..BRRB....",
		"B....BRRB...",
		".....BRRB...",
		"......BB....",
	]
	var s := clampi(int(round(k * 0.9)), 1, 4)
	var img := Image.create(12 * s, 17 * s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in art.size():
		for x in 12:
			var ch: String = art[y][x]
			if ch == ".":
				continue
			img.fill_rect(Rect2i(x * s, y * s, s, s), Color(0.08, 0.1, 0.45) if ch == "B" else Color(0.9, 0.12, 0.12))
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2.ZERO)


# --- the monitor, the desktop, the icon bar ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0, 0, 0, 0.84))
	var bez := px(22)
	var case_ := Rect2(screen.position - Vector2(bez, bez), screen.size + Vector2(bez * 2, bez * 2 + px(20)))
	draw_rect(Rect2(case_.position + Vector2(px(8), px(10)), case_.size), Color(0, 0, 0, 0.5))
	draw_rect(case_, Color(0.8, 0.77, 0.68))
	draw_rect(Rect2(case_.position, Vector2(case_.size.x, px(3))), Color(0.9, 0.88, 0.8))
	draw_rect(Rect2(case_.position + Vector2(0, case_.size.y - px(4)), Vector2(case_.size.x, px(4))), Color(0.6, 0.57, 0.5))
	draw_rect(screen.grow(px(4)), Color(0.18, 0.18, 0.17))  # the glass's recess
	var by := case_.end.y - px(17)
	draw_string(f_bold, Vector2(screen.position.x, by + px(5)), Lang.t("IMPERIAL ARMY  TERMINAL  T-1"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8), Color(0.35, 0.33, 0.28))
	draw_string(f_ui, Vector2(screen.position.x + px(170), by + px(5)), Lang.t("KITAYAMA FORWARD BASE  //  SIGNALS"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7), Color(0.45, 0.43, 0.38))
	draw_rect(Rect2(Vector2(screen.end.x - px(30), by), Vector2(px(9), px(4))), Color(0.3, 0.95, 0.4))
	for i in 6:  # the vent slots
		draw_rect(Rect2(Vector2(screen.end.x - px(120) + i * px(12), by - px(1)), Vector2(px(7), px(6))), Color(0.62, 0.59, 0.52))


func _draw_desk() -> void:
	var c := desk
	var w := screen.size.x
	c.draw_rect(Rect2(0, 0, w, screen.size.y), C_DESK)
	# the wallpaper: a fine weave, and the service emblem faint in the middle
	var step := px(8)
	var y := 0.0
	var row := 0
	while y < px(BAR_Y):
		var x := (step * 0.5) if row % 2 == 1 else 0.0
		while x < w:
			c.draw_rect(Rect2(x, y, _t1(), _t1()), Color(1, 1, 1, 0.06))
			x += step
		y += step * 0.5
		row += 1
	var ctr := Vector2(w * 0.62, px(BAR_Y) * 0.55)
	_emblem(c, ctr, px(70), Color(1, 1, 1, 0.07), _t1() * 3.0)
	_text_c(c, f_head, Vector2(ctr.x, ctr.y + px(100)), "TSF-NET", fs(22), Color(1, 1, 1, 0.09))
	_text_c(c, f_ui, Vector2(ctr.x, ctr.y + px(116)), "IMPERIAL ARMY SIGNALS  -  RESTRICTED SYSTEM", fs(8), Color(1, 1, 1, 0.12))


func _draw_bar() -> void:
	var c := bar
	var w := c.size.x
	var br := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(br, C_FACE)
	c.draw_rect(Rect2(0, 0, w, _t1()), C_DARK)
	c.draw_rect(Rect2(0, _t1(), w, _t1()), C_LIGHT)
	_bar_hits.clear()
	var ic := Vector2(px(26), br.position.y + px(10))
	_icon_drive(c, ic, 1.0)
	_text_c(c, f_ui, Vector2(ic.x, br.end.y - px(3)), "ARCHIVE", fs(7), C_DARK)
	_bar_hits.append([Rect2(ic - Vector2(px(22), px(10)), Vector2(px(44), px(28))), "archive"])
	ic = Vector2(px(70), br.position.y + px(10))
	_icon_page(c, ic, 0.75, CLASS_COL["PERSONNEL"], "per")
	_text_c(c, f_ui, Vector2(ic.x, br.end.y - px(3)), "PERSONNEL", fs(7), C_DARK)
	_bar_hits.append([Rect2(ic - Vector2(px(22), px(10)), Vector2(px(44), px(28))), "personnel"])
	if shop != null:
		ic = Vector2(px(122), br.position.y + px(10))
		_icon_store(c, ic, 1.0)
		_text_c(c, f_ui, Vector2(ic.x, br.end.y - px(3)), "COMMISSARY", fs(7), C_DARK)
		_bar_hits.append([Rect2(ic - Vector2(px(26), px(10)), Vector2(px(52), px(28))), "shop"])
	ic = Vector2(px(186) if shop != null else px(122), br.position.y + px(10))
	_icon_award(c, ic, 1.0)
	_text_c(c, f_ui, Vector2(ic.x, br.end.y - px(3)), "AWARDS", fs(7), C_DARK)
	_bar_hits.append([Rect2(ic - Vector2(px(22), px(10)), Vector2(px(44), px(28))), "awards"])
	if Research.has_trees():
		ic += Vector2(px(54), 0)
		ResearchPage.icon(self, c, ic, 1.0)
		_text_c(c, f_ui, Vector2(ic.x, br.end.y - px(3)), "RESEARCH", fs(7), C_DARK)
		_bar_hits.append([Rect2(ic - Vector2(px(24), px(10)), Vector2(px(48), px(28))), "research"])
	var lx := w - px(118)
	_emblem(c, Vector2(lx, br.position.y + px(11)), px(9), C_SEL, _t1() * 1.5)
	_text_c(c, f_ui, Vector2(lx, br.end.y - px(3)), "TSF-NET", fs(7), C_DARK)
	_bar_hits.append([Rect2(Vector2(lx - px(20), br.position.y), Vector2(px(40), br.size.y)), "about"])
	var tm := Time.get_time_dict_from_system()
	var clk := Rect2(Vector2(w - px(92), br.position.y + px(6)), Vector2(px(46), px(16)))
	_bevel(c, clk, false)
	c.draw_rect(clk.grow(-_t1()), Color(0.9, 0.9, 0.88))
	_text_c(c, f_bold, Vector2(clk.get_center().x, clk.end.y - px(4)), "%02d:%02d" % [tm["hour"], tm["minute"]], fs(10), C_DARK)
	var pw := Vector2(w - px(24), br.position.y + px(11))
	c.draw_arc(pw, px(6), -PI * 0.32, PI * 1.32, 20, Color(0.7, 0.1, 0.1), _t1() * 2.0)
	c.draw_rect(Rect2(pw.x - _t1(), pw.y - px(8), _t1() * 2.0, px(7)), Color(0.7, 0.1, 0.1))
	_text_c(c, f_ui, Vector2(pw.x, br.end.y - px(3)), "LOG OFF", fs(7), C_DARK)
	_bar_hits.append([Rect2(Vector2(pw.x - px(20), br.position.y), Vector2(px(40), br.size.y)), "logoff"])


func _draw_boot() -> void:
	var c := _boot
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0, 0, 0))
	var lines := ["TSF-NET  2.1   (C) 1996  IMPERIAL ARMY SIGNALS COMMAND", "MEMORY TEST  4096K  OK", "NET  KITAYAMA FWD BASE  T-1  ...  CONNECTED", "", "STARTING DESKTOP"]
	for i in lines.size():
		c.draw_string(f_mono, Vector2(px(20), px(40) + i * px(14)), Lang.t(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(10), Color(0.85, 0.85, 0.85))
	c.draw_rect(Rect2(px(20), px(40) + 5 * px(14) - px(9), px(7), px(11)), Color(0.85, 0.85, 0.85))


func _bar_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		for hb in _bar_hits:
			if (hb[0] as Rect2).has_point(ev.position):
				match String(hb[1]):
					"archive":
						if _root == null:
							_root = _open_filer("", Rect2(10, 10, 238, 168))
						else:
							_raise(_root)
					"personnel":
						open_folder("personnel")
					"shop":
						open_shop()
					"awards":
						open_awards()
					"research":
						open_research()
					"about":
						_open_about()
					"logoff":
						log_off()
				bar.accept_event()
				return


func log_off() -> void:
	closed.emit()


# --- the windows ---

func _new_win(kind: String, title: String, vr: Rect2) -> TnWin:
	var w := TnWin.new()
	w.kind = kind
	w.title = title
	w.vrect = vr
	w.mouse_filter = Control.MOUSE_FILTER_STOP
	w.client = Control.new()
	w.client.clip_contents = true
	w.client.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.add_child(w.client)
	w.draw.connect(_draw_win.bind(w))
	w.client.draw.connect(_draw_client.bind(w))
	w.gui_input.connect(_win_input.bind(w))
	desk.add_child(w)
	if _boot != null:
		desk.move_child(_boot, -1)
	_wins.append(w)
	_place(w)
	_raise(w)
	return w


func _place(w: TnWin) -> void:
	var vr := w.vrect
	vr.position.x = clampf(vr.position.x, -vr.size.x + 60.0, VW - 60.0)
	vr.position.y = clampf(vr.position.y, 0.0, BAR_Y - TB)
	vr.size.y = minf(vr.size.y, BAR_Y - vr.position.y - 2.0)
	w.vrect = vr
	w.position = Vector2(px(vr.position.x), px(vr.position.y))
	w.size = Vector2(px(vr.size.x), px(vr.size.y))
	var cr := _client_rect(w)
	w.client.position = cr.position
	w.client.size = cr.size
	if w.kind == "doc" and w.laid != w.client.size:
		w.laid = w.client.size
		_layout_doc(w)
	elif w.kind == "filer":
		_layout_filer(w)
	elif w.kind == "shop":
		_layout_shop(w)
	elif w.kind == "awards":
		_layout_awards(w)
	elif w.kind == "research":
		ResearchPage.layout(self, w)
	_clamp_scroll(w)
	w.queue_redraw()
	w.client.queue_redraw()


func _client_rect(w: TnWin) -> Rect2:
	var b := px(BD)
	var top := px(TB)
	var bottom := px(STATUS) if w.kind == "filer" else 0.0
	return Rect2(Vector2(b, top), Vector2(w.size.x - b * 2.0 - px(SBW), w.size.y - top - b - bottom))


func _raise(w: TnWin) -> void:
	if w == null or not is_instance_valid(w):
		return
	_wins.erase(w)
	_wins.append(w)
	desk.move_child(w, -1)
	if _boot != null:
		desk.move_child(_boot, -1)
	for o in _wins:
		o.queue_redraw()


func front() -> TnWin:
	return _wins.back() if not _wins.is_empty() else null


func _close(w: TnWin) -> void:
	if w == null or not is_instance_valid(w):
		return
	_wins.erase(w)
	if w == _root:
		_root = null
	if w == _folder:
		_folder = null
	if w == _doc:
		_doc = null
	if w == _about:
		_about = null
	if w == _shop_win:
		_shop_win = null
	if w == _awards_win:
		_awards_win = null
	if w == _research_win:
		_research_win = null
	w.queue_free()
	for o in _wins:
		o.queue_redraw()


func close_front() -> bool:
	var w := front()
	if w == null:
		return false
	_close(w)
	return true


func _open_filer(fid: String, vr: Rect2) -> TnWin:
	var title: String = "ARCHIVE:$" if fid == "" else "ARCHIVE:$." + _folder_def(fid).get("name", fid).replace(" ", "_")
	var w := _new_win("filer", title, vr)
	w.folder = fid
	w.items = folder_items(fid)
	_place(w)
	return w


func _folder_def(fid: String) -> Dictionary:
	for f in data()["folders"]:
		if String(f["id"]) == fid:
			return f
	return {}


## A folder's icons ("" = the ARCHIVE root: the folders themselves).
func folder_items(fid: String) -> Array:
	if _items_cache.has(fid):
		return _items_cache[fid]
	var out := []
	if fid == "":
		for f in data()["folders"]:
			out.append({"name": String(f["name"]), "title": "%s   %s" % [f["name"], f.get("jp", "")], "kind": "folder", "id": String(f["id"])})
		_items_cache[fid] = out
		return out
	for e in entries():
		if String(e.get("folder", "")) == fid:
			out.append({"name": String(e["file"]), "title": String(e["title"]), "kind": "per" if fid == "personnel" else "doc", "id": String(e["id"]), "class": String(e.get("class", "PUBLIC")), "entry": e})
	var fd := _folder_def(fid)
	if bool(fd.get("roster", false)):
		for e in _roster_entries():
			out.append({"name": String(e["file"]), "title": String(e["title"]), "kind": "per", "id": String(e["id"]), "class": "PERSONNEL", "entry": e})
	for src in fd.get("from_lore", []):
		for e in _lore_entries(int(src.get("cat", 0)), src.get("titles", [])):
			out.append({"name": String(e["file"]), "title": String(e["title"]), "kind": "man", "id": String(e["id"]), "class": "MANUAL", "entry": e})
	var seen := {}
	for it in out:  # (8.3 names unique in a folder)
		var n: String = it["name"]
		var i := 1
		while seen.has(n):
			n = "%s%d.%s" % [String(it["name"]).get_basename().left(7), i, String(it["name"]).get_extension()]
			i += 1
		seen[n] = true
		it["name"] = n
	_items_cache[fid] = out
	return out


## An 8.3 name from a title: its first two words that say something (FAR CEILING: FARCEILI).
static func _dos_name(t: String, ext: String) -> String:
	var words := []
	for w in t.split(" ", false):
		var a := ""
		for ch in w:
			if (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9"):
				a += ch
		if a != "" and not a in ["THE", "A", "AN", "AND", "OF", "TO", "IS", "WHY", "WHO", "ON"]:
			words.append(a)
	if words.is_empty():
		return "FILE." + ext
	var s: String = words[0]
	if words.size() > 1 and s.length() < 8:
		s = s.left(4) + String(words[1])
	return s.left(8) + "." + ext


## MANUALS: data/lore.json's pages (the pilot's manual, the doctrine pages) as documents.
func _lore_entries(cat: int, titles: Array) -> Array:
	var d = Mods.read_json(LORE) if FileAccess.file_exists(LORE) else null
	if not (d is Dictionary) or cat >= (d["categories"] as Array).size():
		return []
	var out := []
	var c: Dictionary = d["categories"][cat]
	for p in c["pages"]:
		if not titles.is_empty() and not String(p["title"]) in titles:
			continue
		out.append({"id": "lore:%d:%s" % [cat, p["title"]], "file": _dos_name(String(p["title"]), "MAN"), "title": String(p["title"]), "jp": String(p.get("jp", "")),
			"class": "MANUAL", "illus": {"graphic": String(p["graphic"])} if String(p.get("graphic", "")) != "" else {},
			"caption": "FIG. 1  %s" % String(p["title"]).capitalize() if String(p.get("graphic", "")) != "" else "",
			"body": String(p["body"]), "source": "PILOT'S MANUAL" if cat == 1 else "FIELD DOCTRINE"})
	return out


## PERSONNEL: the base's living pilots from the save (yours, the wing's, the roster's), read only.
func _roster_entries() -> Array:
	var out := []
	var chars = Mods.read_json("res://data/characters.json")
	var sheets: Dictionary = (chars.get("characters", {}) if chars is Dictionary else {})
	if Pilots.has_pilot() and not Pilots.is_stand_in():
		var me: Dictionary = Pilots.me
		out.append(_per_entry("me", String(me.get("rank", "")), String(me.get("name", "")), String(me.get("callsign", "")), me.get("look", {}), "",
			int(me.get("sorties", 0)), int(me.get("kills", 0)), String(me.get("created", "")), String(me.get("class", "")),
			"Pilot, Capt. Kurenai's wing, fourth seat. This is your own file. You can read it here but not change it."))
	for m in PilotGen.living():
		var zid := String(m.get("zero", ""))
		var nm := ("%s %s" % [m.get("given", ""), m.get("surname", "")]).strip_edges()
		var bio := ""
		var portrait := ""
		if zid != "" and sheets.has(zid):
			var sh: Dictionary = sheets[zid].get("sheet", {})
			nm = String(sh.get("name", nm))
			bio = String(sh.get("bio", ""))
			portrait = String(sh.get("portrait", ""))
		if nm == "":
			nm = String(m.get("callsign", "?"))
		if bio == "":
			bio = "Posted to Kitayama Forward Base. Flies the Type-77 Gekishin and can be picked for a sortie at the mission board."
		out.append(_per_entry(String(m.get("id", nm)), String(m.get("rank", "")), nm, String(m.get("callsign", "")), m.get("look", {}), portrait,
			int(m.get("sorties", 0)), int(m.get("kills", 0)), String(m.get("born", "")), String(m.get("class", "")), bio))
	return out


func _per_entry(id: String, rank: String, nm: String, cs: String, look, portrait: String, sorties: int, kills: int, since: String, cls: String, bio: String) -> Dictionary:
	var sur := nm.split(" ", false)
	var base: String = (sur[sur.size() - 1] if sur.size() > 0 else cs).to_upper()
	var fname := ""
	for ch in base:
		if (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9"):
			fname += ch
	if fname == "":
		fname = "PILOT"
	var fields := [["RANK", rank], ["CALLSIGN", cs if cs != "" else "-"], ["CLASS", cls if cls != "" else "-"], ["SORTIES COMPLETED", str(sorties)],
		["BETA CONFIRMED", str(kills)], ["ON THE ROLL SINCE", since if since != "" else "-"], ["STATUS", "ACTIVE"]]
	return {"id": "per:" + id, "file": fname.left(8) + ".PER", "title": ("%s %s" % [rank, nm.to_upper()]).strip_edges(), "jp": "", "class": "PERSONNEL",
		"illus": {"portraits": [portrait]} if portrait != "" else ({"look": look} if look is Dictionary and not (look as Dictionary).is_empty() else {}),
		"caption": "Service photograph.", "fields": fields, "body": bio + "\n\nThis file is updated after every sortie.", "source": "PERSONNEL ROLL"}


## Open a folder's filer (the one folder window: another folder replaces it).
func open_folder(fid: String) -> TnWin:
	var vr := Rect2(10, 186, 238, 260)
	if _folder != null and is_instance_valid(_folder):
		vr = _folder.vrect
		_close(_folder)
	_folder = _open_filer(fid, vr)
	return _folder


func _find_entry(id: String) -> Dictionary:
	for e in entries():
		if String(e["id"]) == id:
			return e
	for f in data()["folders"]:
		for it in folder_items(String(f["id"])):
			if String(it["id"]) == id:
				return it["entry"]
	return {}


## Open a document (the one document window: another replaces it).
func open_entry(id: String, e: Dictionary = {}) -> TnWin:
	if e.is_empty():
		e = _find_entry(id)
	if e.is_empty():
		return null
	var vr := Rect2(254, 6, 380, 442)
	var was_max := false
	if _doc != null and is_instance_valid(_doc):
		vr = _doc.restore if _doc.maxed else _doc.vrect
		was_max = _doc.maxed
		_close(_doc)
	var w := _new_win("doc", "%s  -  TSF-Write" % String(e.get("file", "DOC")), vr)
	w.entry = e
	w.laid = Vector2.ZERO  # (laid out empty as it was made: again with its entry)
	_doc = w
	if was_max:
		_toggle_max(w)
	else:
		_place(w)
	return w


func _open_about() -> void:
	if _about != null:
		_raise(_about)
		return
	_about = _new_win("about", "About this machine", Rect2(150, 120, 330, 190))


func _toggle_max(w: TnWin) -> void:
	if w.maxed:
		w.vrect = w.restore
		w.maxed = false
	else:
		w.restore = w.vrect
		w.vrect = Rect2(0, 0, VW, BAR_Y - 1.0)
		w.maxed = true
	_place(w)


# --- drawing a window ---

func _bevel(c: CanvasItem, r: Rect2, raised: bool, t := -1.0) -> void:
	if t < 0.0:
		t = _t1()
	var hi := C_LIGHT if raised else C_SHADE
	var lo := C_SHADE if raised else C_LIGHT
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, t)), hi)
	c.draw_rect(Rect2(r.position, Vector2(t, r.size.y)), hi)
	c.draw_rect(Rect2(Vector2(r.position.x, r.end.y - t), Vector2(r.size.x, t)), lo)
	c.draw_rect(Rect2(Vector2(r.end.x - t, r.position.y), Vector2(t, r.size.y)), lo)


func _text_c(c: CanvasItem, f: Font, at: Vector2, s: String, size: int, col: Color) -> void:
	var tw := f.get_string_size(Lang.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	c.draw_string(f, Vector2(round(at.x - tw * 0.5), round(at.y)), Lang.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _draw_win(w: TnWin) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var t := _t1()
	var on := w == front()
	w.draw_rect(Rect2(r.position + Vector2(px(3), px(3)), r.size), Color(0, 0, 0, 0.28))  # a hard drop shadow
	w.draw_rect(r, C_FACE)
	w.draw_rect(r, C_DARK, false, t)
	_bevel(w, r.grow(-t), true)
	# the title bar: the close box, the title, the size box
	var tb := Rect2(Vector2(px(BD), px(BD) - t), Vector2(r.size.x - px(BD) * 2.0, px(TB) - px(BD)))
	var box := tb.size.y
	var close_r := Rect2(tb.position, Vector2(box, box))
	var size_r := Rect2(Vector2(tb.end.x - box, tb.position.y), Vector2(box, box))
	var tbar := Rect2(Vector2(close_r.end.x + t, tb.position.y), Vector2(size_r.position.x - close_r.end.x - t * 2.0, box))
	w.draw_rect(tbar, C_TITLE if on else C_TITLE_OFF)
	_bevel(w, tbar, true)
	if on:  # the focused window's title: fine rules either side of the name
		for i in 3:
			var ly := tbar.position.y + box * 0.3 + i * box * 0.18
			w.draw_rect(Rect2(Vector2(tbar.position.x + px(6), round(ly)), Vector2(tbar.size.x - px(12), t)), Color(0.75, 0.62, 0.3, 0.55))
	var ts := fs(10)
	var tw := f_bold.get_string_size(Lang.t(w.title), HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x
	var tbg := Rect2(Vector2(tbar.get_center().x - tw * 0.5 - px(6), tbar.position.y + t), Vector2(tw + px(12), box - t * 2.0))
	w.draw_rect(tbg, C_TITLE if on else C_TITLE_OFF)
	_text_c(w, f_bold, Vector2(tbar.get_center().x, tbar.position.y + box * 0.5 + ts * 0.36), w.title, ts, C_DARK)
	for b in [close_r, size_r]:
		w.draw_rect(b, C_FACE)
		_bevel(w, b, true)
	var cc := close_r.get_center()
	var d := box * 0.22
	w.draw_line(cc - Vector2(d, d), cc + Vector2(d, d), C_DARK, t * 1.5)
	w.draw_line(cc + Vector2(-d, d), cc + Vector2(d, -d), C_DARK, t * 1.5)
	var sc := size_r.get_center()
	w.draw_rect(Rect2(sc - Vector2(d * 1.1, d * 1.1), Vector2(d * 1.6, d * 1.6)), C_DARK, false, t)
	w.draw_rect(Rect2(sc - Vector2(d * 0.5, d * 0.5), Vector2(d * 1.6, d * 1.6)), C_FACE)
	w.draw_rect(Rect2(sc - Vector2(d * 0.5, d * 0.5), Vector2(d * 1.6, d * 1.6)), C_DARK, false, t)
	var cr := _client_rect(w)
	_bevel(w, cr.grow(t), false)
	# the scroll bar (always there, as on the period's machines)
	var sb := _sb_rect(w)
	w.draw_rect(sb, C_WELL)
	_bevel(w, sb, false)
	var ab := px(SBW)
	for up in [true, false]:
		var a := Rect2(Vector2(sb.position.x, sb.position.y if up else sb.end.y - ab), Vector2(sb.size.x, ab))
		w.draw_rect(a, C_FACE)
		_bevel(w, a, true)
		var ac := a.get_center()
		var s := ab * 0.22
		var tri := PackedVector2Array([ac + Vector2(-s, s * 0.5), ac + Vector2(s, s * 0.5), ac + Vector2(0, -s * 0.7)]) if up else \
			PackedVector2Array([ac + Vector2(-s, -s * 0.5), ac + Vector2(s, -s * 0.5), ac + Vector2(0, s * 0.7)])
		w.draw_colored_polygon(tri, C_DARK)
	var th := _thumb_rect(w)
	w.draw_rect(th, Color(0.9, 0.88, 0.8))
	_bevel(w, th, true)
	for i in 3:
		w.draw_rect(Rect2(Vector2(th.position.x + px(3), round(th.get_center().y - px(3) + i * px(3))), Vector2(th.size.x - px(6), t)), C_SHADE)
	if w.kind == "filer":  # the status line: what's under the pointer
		var st := Rect2(Vector2(px(BD), cr.end.y + t * 2.0), Vector2(r.size.x - px(BD) * 2.0, px(STATUS) - t * 2.0))
		_bevel(w, st, false)
		var i := w.hover if w.hover >= 0 else w.sel
		var info := "%d objects" % w.items.size()
		if i >= 0 and i < w.items.size():
			var it: Dictionary = w.items[i]
			info = ("%s    %s" % [it["name"], it["title"]]) if it["kind"] != "folder" else ("%s    directory    %d objects" % [it["name"], folder_items(String(it["id"])).size()])
			if it.has("class"):
				info += "    " + String(it["class"])
		w.draw_string(f_ui, Vector2(st.position.x + px(4), st.end.y - px(4)), Lang.t(info), HORIZONTAL_ALIGNMENT_LEFT, st.size.x - px(8), fs(8), C_DARK)


func _sb_rect(w: TnWin) -> Rect2:
	var cr := _client_rect(w)
	return Rect2(Vector2(cr.end.x + _t1(), cr.position.y - _t1()), Vector2(px(SBW), cr.size.y + _t1() * 2.0))


func _thumb_rect(w: TnWin) -> Rect2:
	var sb := _sb_rect(w)
	var ab := px(SBW)
	var well := Rect2(sb.position + Vector2(0, ab), Vector2(sb.size.x, sb.size.y - ab * 2.0))
	var ch := w.client.size.y
	var frac := clampf(ch / maxf(w.content_h, 1.0), 0.0, 1.0)
	var th := maxf(px(14), well.size.y * frac)
	var room := maxf(w.content_h - ch, 0.0)
	var y := well.position.y + ((well.size.y - th) * (w.scroll / room) if room > 0.0 else 0.0)
	return Rect2(Vector2(well.position.x + _t1(), y), Vector2(well.size.x - _t1() * 2.0, th))


func _clamp_scroll(w: TnWin) -> void:
	w.scroll = clampf(w.scroll, 0.0, maxf(0.0, w.content_h - w.client.size.y))
	for fg in w.figs:
		(fg[0] as Control).position.y = float(fg[1]) - w.scroll


func scroll_by(w: TnWin, d: float) -> void:
	if w == null:
		return
	w.scroll += d
	_clamp_scroll(w)
	w.queue_redraw()
	w.client.queue_redraw()


# --- input on a window ---

func _win_input(ev: InputEvent, w: TnWin) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			scroll_by(w, px(36) * (-1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0))
			w.accept_event()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if not mb.pressed:
			_drag = null
			_thumb = null
			return
		_raise(w)
		var p := mb.position
		var box := px(TB) - px(BD)
		var tb := Rect2(Vector2(px(BD), px(BD) - _t1()), Vector2(w.size.x - px(BD) * 2.0, box))
		if tb.has_point(p):
			if p.x < tb.position.x + box:
				_close(w)
			elif p.x > tb.end.x - box:
				_toggle_max(w)
			else:
				_drag = w
				_drag_off = p
			w.accept_event()
			return
		var sb := _sb_rect(w)
		if sb.has_point(p):
			var ab := px(SBW)
			var th := _thumb_rect(w)
			if p.y < sb.position.y + ab:
				scroll_by(w, -px(24))
			elif p.y > sb.end.y - ab:
				scroll_by(w, px(24))
			elif th.has_point(p):
				_thumb = w
				_thumb_off = p.y - th.position.y
			else:
				scroll_by(w, w.client.size.y * (-0.9 if p.y < th.position.y else 0.9))
			w.accept_event()
			return
		var cr := _client_rect(w)
		if w.kind == "shop" and cr.has_point(p):
			_shop_click(w, p - cr.position + Vector2(0, w.scroll))
		if w.kind == "research" and cr.has_point(p):
			ResearchPage.click(self, w, p - cr.position + Vector2(0, w.scroll))
		if w.kind == "filer" and cr.has_point(p):
			var i := _filer_hit(w, p - cr.position)
			w.sel = i
			if i >= 0:
				_open_item(w, i)
			w.queue_redraw()
			w.client.queue_redraw()
		w.accept_event()
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _drag == w:
			var np := (w.position + mm.position - _drag_off) / k
			w.vrect.position = np
			w.maxed = false
			_place(w)
		elif _thumb == w:
			var sb := _sb_rect(w)
			var ab := px(SBW)
			var th := _thumb_rect(w)
			var well_h := sb.size.y - ab * 2.0 - th.size.y
			if well_h > 0.0:
				w.scroll = (mm.position.y - _thumb_off - sb.position.y - ab) / well_h * maxf(0.0, w.content_h - w.client.size.y)
				_clamp_scroll(w)
				w.queue_redraw()
				w.client.queue_redraw()
		elif w.kind == "filer":
			var cr := _client_rect(w)
			var i := _filer_hit(w, mm.position - cr.position) if cr.has_point(mm.position) else -1
			if i != w.hover:
				w.hover = i
				w.queue_redraw()
				w.client.queue_redraw()
		w.accept_event()


func _open_item(w: TnWin, i: int) -> void:
	var it: Dictionary = w.items[i]
	if it["kind"] == "folder":
		open_folder(String(it["id"]))
	else:
		open_entry(String(it["id"]), it.get("entry", {}))


func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed):
		return
	var kc: int = ev.keycode
	var w := front()
	if kc == KEY_A and not ev.ctrl_pressed and not ev.alt_pressed:  # A: the AWARDS page
		open_awards()
		get_viewport().set_input_as_handled()
		return
	if kc == KEY_ESCAPE:
		if w != null:  # the front window closes; with none left, Esc reaches the lounge (log off)
			_close(w)
			get_viewport().set_input_as_handled()
		return
	if w == null:
		return
	var d := {KEY_UP: -px(24), KEY_DOWN: px(24), KEY_PAGEUP: -w.client.size.y * 0.9, KEY_PAGEDOWN: w.client.size.y * 0.9, KEY_HOME: -1e9, KEY_END: 1e9}
	if d.has(kc):
		scroll_by(w, d[kc])
		get_viewport().set_input_as_handled()


# --- the filer ---

func _cell() -> Vector2:
	return Vector2(px(72), px(62))


func _layout_filer(w: TnWin) -> void:
	var cols := maxi(1, int(w.client.size.x / _cell().x))
	var rows := ceili(float(w.items.size()) / cols)
	w.content_h = rows * _cell().y + px(6)


func _filer_hit(w: TnWin, p: Vector2) -> int:
	var cols := maxi(1, int(w.client.size.x / _cell().x))
	var ox := (w.client.size.x - cols * _cell().x) * 0.5
	var cx := int(floor((p.x - ox) / _cell().x))
	var cy := int(floor((p.y + w.scroll - px(4)) / _cell().y))
	if cx < 0 or cx >= cols or cy < 0:
		return -1
	var i := cy * cols + cx
	return i if i < w.items.size() else -1


func _draw_client(w: TnWin) -> void:
	var c := w.client
	match w.kind:
		"filer":
			_draw_filer(w, c)
		"doc":
			_draw_doc(w, c)
		"about":
			_draw_about(w, c)
		"shop":
			_draw_shop(w, c)
		"awards":
			_draw_awards(w, c)
		"research":
			ResearchPage.draw(self, w, c)


func _draw_filer(w: TnWin, c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.93, 0.93, 0.92))
	var cell := _cell()
	var cols := maxi(1, int(c.size.x / cell.x))
	var ox := (c.size.x - cols * cell.x) * 0.5
	for i in w.items.size():
		var it: Dictionary = w.items[i]
		var org := Vector2(ox + (i % cols) * cell.x, px(4) + floorf(i / float(cols)) * cell.y - w.scroll)
		if org.y > c.size.y or org.y + cell.y < 0.0:
			continue
		var ic := org + Vector2(cell.x * 0.5, px(20))
		var hot := i == w.sel or i == w.hover
		match String(it["kind"]):
			"folder":
				_icon_folder(c, ic, 1.0, hot)
			"per":
				_icon_page(c, ic, 1.0, CLASS_COL["PERSONNEL"], "per")
			"man":
				_icon_book(c, ic, 1.0)
			_:
				_icon_page(c, ic, 1.0, CLASS_COL.get(String(it.get("class", "PUBLIC")), C_SEL), "doc")
		var ns := fs(8)
		var lines := _icon_lines(Lang.t(String(it["name"])), ns, cell.x - px(4))
		for li in lines.size():
			var nm: String = lines[li]
			var tw := minf(f_ui.get_string_size(Lang.t(nm), HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x, cell.x - px(4))
			var lp := Vector2(round(org.x + cell.x * 0.5 - tw * 0.5), org.y + px(46) + li * ns * 1.15)
			if i == w.sel:
				c.draw_rect(Rect2(lp - Vector2(px(2), ns * 0.9), Vector2(tw + px(4), ns * 1.2)), C_SEL)
			c.draw_string(f_ui, lp, Lang.t(nm), HORIZONTAL_ALIGNMENT_LEFT, cell.x - px(4), ns, C_LIGHT if i == w.sel else C_DARK)


## An icon's name in one line, or two split where a line may end when it's wider than the cell.
func _icon_lines(nm: String, size: int, width: float) -> Array:
	if f_ui.get_string_size(Lang.t(nm), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= width:
		return [nm]
	var parts := Lang.pieces(nm)
	if parts.size() < 2:
		return [nm]
	var best := parts[0].length()
	var mid := nm.length() / 2.0
	var i := 0
	for p in parts.slice(0, -1):
		i += p.length()
		if absf(i - mid) < absf(best - mid):
			best = i
	return [nm.left(best), nm.substr(best).trim_prefix(" ")]


# --- the icons (drawn: a period look, no art) ---

func _icon_folder(c: CanvasItem, at: Vector2, s: float, hot := false) -> void:
	var u := px(1) * s
	var body := Rect2(at + Vector2(-15, -9) * u, Vector2(30, 20) * u)
	var col := Color(0.95, 0.8, 0.38) if not hot else Color(1.0, 0.88, 0.5)
	c.draw_rect(Rect2(at + Vector2(-15, -13) * u, Vector2(12, 5) * u), col.darkened(0.15))
	c.draw_rect(Rect2(at + Vector2(-15, -13) * u, Vector2(12, 5) * u), C_DARK, false, _t1())
	c.draw_rect(body, col)
	c.draw_rect(Rect2(body.position, Vector2(body.size.x, 3 * u)), col.lightened(0.35))
	c.draw_rect(body, C_DARK, false, _t1())
	c.draw_rect(Rect2(body.position + Vector2(3, 6) * u, Vector2(24, 1) * u), col.darkened(0.25))


func _icon_page(c: CanvasItem, at: Vector2, s: float, band: Color, kind: String) -> void:
	var u := px(1) * s
	var r := Rect2(at + Vector2(-11, -14) * u, Vector2(22, 28) * u)
	var fold := 6.0 * u
	var poly := PackedVector2Array([r.position, Vector2(r.end.x - fold, r.position.y), Vector2(r.end.x, r.position.y + fold), r.end, Vector2(r.position.x, r.end.y)])
	c.draw_colored_polygon(poly, C_LIGHT)
	var outline := poly.duplicate()
	outline.append(poly[0])
	c.draw_polyline(outline, C_DARK, _t1())
	c.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x - fold, r.position.y), Vector2(r.end.x - fold, r.position.y + fold), Vector2(r.end.x, r.position.y + fold)]), C_SHADE)
	c.draw_rect(Rect2(r.position + Vector2(2, 2) * u, Vector2(12, 3) * u), band)
	if kind == "per":
		c.draw_rect(Rect2(r.position + Vector2(3, 8) * u, Vector2(7, 8) * u), Color(0.6, 0.62, 0.68))
		c.draw_circle(r.position + Vector2(6.5, 10.5) * u, 2.0 * u, Color(0.85, 0.75, 0.65))
		for i in 3:
			c.draw_rect(Rect2(r.position + Vector2(12, 9 + i * 3) * u, Vector2(7, 1) * u), C_SHADE)
		for i in 3:
			c.draw_rect(Rect2(r.position + Vector2(3, 19 + i * 2.5) * u, Vector2(16, 1) * u), C_SHADE)
	else:
		for i in 6:
			c.draw_rect(Rect2(r.position + Vector2(3, 8 + i * 3) * u, Vector2(16 if i % 3 != 2 else 10, 1) * u), C_SHADE)


func _icon_book(c: CanvasItem, at: Vector2, s: float) -> void:
	var u := px(1) * s
	var r := Rect2(at + Vector2(-12, -14) * u, Vector2(24, 28) * u)
	c.draw_rect(Rect2(r.position + Vector2(3, 2) * u, r.size), C_DARK)
	c.draw_rect(r, Color(0.22, 0.45, 0.28))
	c.draw_rect(Rect2(r.position, Vector2(4 * u, r.size.y)), Color(0.15, 0.32, 0.2))
	c.draw_rect(Rect2(r.position + Vector2(7, 6) * u, Vector2(14, 8) * u), Color(0.95, 0.93, 0.85))
	c.draw_rect(Rect2(r.position + Vector2(9, 9) * u, Vector2(10, 1) * u), C_SHADE)
	c.draw_rect(r, C_DARK, false, _t1())


func _icon_drive(c: CanvasItem, at: Vector2, s: float) -> void:
	var u := px(1) * s
	var r := Rect2(at + Vector2(-15, -7) * u, Vector2(30, 14) * u)
	c.draw_rect(r, Color(0.7, 0.7, 0.68))
	_bevel(c, r, true)
	c.draw_rect(Rect2(r.position + Vector2(4, 6) * u, Vector2(16, 2) * u), C_DARK)
	c.draw_rect(Rect2(r.position + Vector2(24, 5) * u, Vector2(3, 3) * u), Color(0.2, 0.85, 0.3))


func _emblem(c: CanvasItem, at: Vector2, rad: float, col: Color, wd: float) -> void:
	c.draw_arc(at, rad, 0, TAU, 48, col, wd)
	var star := PackedVector2Array()
	for i in 10:
		star.append(at + Vector2.from_angle(-PI * 0.5 + PI * i / 5.0) * rad * (0.74 if i % 2 == 0 else 0.3))
	c.draw_colored_polygon(star, col)


# --- the document ---

func _para(text: String, f: Font, size: int, width: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> TextParagraph:
	var p := TextParagraph.new()
	p.width = width
	p.alignment = align
	p.justification_flags = TextServer.JUSTIFICATION_WORD_BOUND | TextServer.JUSTIFICATION_KASHIDA | TextServer.JUSTIFICATION_SKIP_LAST_LINE  # (a one-line paragraph isn't stretched)
	p.add_string(Lang.t(text), f, size)
	return p


func _layout_doc(w: TnWin) -> void:
	for fg in w.figs:
		(fg[0] as Control).queue_free()
	w.figs.clear()
	w.blocks.clear()
	var e := w.entry
	var W := w.client.size.x
	var m := px(22)
	var tw := W - m * 2.0
	var y := px(10)
	w.blocks.append({"t": "head", "y": y})
	y += px(30)
	w.blocks.append({"t": "rule2", "y": y})
	y += px(9)
	var tp := _para(String(e.get("title", "")), f_head, fs(16), tw)
	w.blocks.append({"t": "para", "p": tp, "x": m, "y": y, "col": C_INK})
	y += tp.get_size().y + px(1)
	if String(e.get("jp", "")) != "":
		var jp := _para(String(e["jp"]), f_doc, fs(10), tw)
		w.blocks.append({"t": "para", "p": jp, "x": m, "y": y, "col": Color(0.35, 0.35, 0.38)})
		y += jp.get_size().y + px(2)
	var folder := String(_folder_def(String(e.get("folder", ""))).get("name", e.get("source", "ARCHIVE")))
	var meta := "FILE  %s\\%s     REV 98.07     %s" % [folder.replace(" ", "_"), e.get("file", ""), String(e.get("class", "PUBLIC"))]
	var mp := _para(meta, f_mono, fs(7.5), tw)
	w.blocks.append({"t": "para", "p": mp, "x": m, "y": y, "col": Color(0.3, 0.3, 0.34)})
	y += mp.get_size().y + px(10)
	var il: Dictionary = e.get("illus", {})
	if not il.is_empty():
		var fh := px(118) if il.has("portraits") or il.has("look") else px(158)
		var fr := Rect2(Vector2(m, y), Vector2(tw, fh))
		w.blocks.append({"t": "fig", "y": y, "r": fr, "il": il})
		if il.has("graphic"):
			var lg := LoreGraphic.new()
			lg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lg.position = fr.position + Vector2(px(3), px(3))
			lg.size = fr.size - Vector2(px(6), px(6))
			w.client.add_child(lg)
			lg.show_kind(String(il["graphic"]))
			w.figs.append([lg, lg.position.y])
		y += fh + px(4)
		if String(e.get("caption", "")) != "":
			var cp := _para(String(e["caption"]), f_cap, fs(9.5), tw)
			w.blocks.append({"t": "para", "p": cp, "x": m, "y": y, "col": Color(0.25, 0.25, 0.3)})
			y += cp.get_size().y
		y += px(10)
	for row in e.get("fields", []):
		w.blocks.append({"t": "field", "y": y, "k": String(row[0]), "v": String(row[1]), "x": m, "w": tw})
		y += px(14)
	if not (e.get("fields", []) as Array).is_empty():
		y += px(8)
	var paras := String(e.get("body", "")).split("\n\n", false)
	for i in paras.size():
		for ln in Lang.t(String(paras[i]).strip_edges()).split("\n", false):  # (each its own: the line before a break isn't stretched)
			var p := _para(ln, f_doc, fs(11.5), tw, HORIZONTAL_ALIGNMENT_FILL)
			w.blocks.append({"t": "para", "p": p, "x": m, "y": y, "col": C_INK, "drop": i == 0})
			y += p.get_size().y
		y += px(7)
	var roll: Array = e.get("roll", [])
	if not roll.is_empty():
		y += px(4)
		var rh := px(26) + roll.size() * px(15) + px(8)
		w.blocks.append({"t": "roll", "y": y, "rows": roll, "x": m, "w": tw, "h": rh})
		y += rh + px(10)
	w.blocks.append({"t": "foot", "y": y, "x": m, "w": tw})
	y += px(44)
	w.content_h = y


func _draw_doc(w: TnWin, c: Control) -> void:
	var W := c.size.x
	c.draw_rect(Rect2(Vector2.ZERO, c.size), C_PAPER)
	var e := w.entry
	var sy := w.scroll
	var m := px(22)
	var t := _t1()
	c.draw_rect(Rect2(m - px(10), 0, t, c.size.y), Color(0.85, 0.55, 0.55, 0.5))  # the margin rule
	for b in w.blocks:
		var y: float = float(b["y"]) - sy
		if y > c.size.y + px(10):
			break
		match String(b["t"]):
			"head":
				if y < -px(40):
					continue
				_emblem(c, Vector2(m + px(10), y + px(12)), px(10), Color(0.35, 0.3, 0.15), t * 1.5)
				c.draw_string(f_head, Vector2(m + px(26), y + px(9)), Lang.t("IMPERIAL JAPANESE ARMY  /  KITAYAMA FORWARD BASE"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), Color(0.25, 0.25, 0.28))
				c.draw_string(f_ui, Vector2(m + px(26), y + px(20)), Lang.t("BASE ARCHIVE  -  %s" % String(e.get("source", _folder_def(String(e.get("folder", ""))).get("name", "")))), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), Color(0.4, 0.4, 0.44))
				var cls := String(e.get("class", "PUBLIC"))
				var col: Color = CLASS_COL.get(cls, C_SEL)
				var ss := fs(8.5)
				var sw := f_head.get_string_size(Lang.t(cls), HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x + px(12)
				var st := Rect2(Vector2(W - m - sw, y + px(3)), Vector2(sw, px(17)))
				c.draw_rect(st, col, false, t * 2.0)
				c.draw_rect(st.grow(-t * 3.0), Color(col, 0.6), false, t)
				c.draw_string(f_head, Vector2(st.position.x + px(6), st.end.y - px(5)), Lang.t(cls), HORIZONTAL_ALIGNMENT_LEFT, -1, ss, col)
			"rule2":
				c.draw_rect(Rect2(m, y, W - m * 2.0, t * 2.0), C_INK)
				c.draw_rect(Rect2(m, y + t * 3.0 + px(1), W - m * 2.0, t), C_INK)
			"para":
				var p: TextParagraph = b["p"]
				if y + p.get_size().y < 0.0:
					continue
				p.draw(c.get_canvas_item(), Vector2(float(b["x"]), y), b["col"])
			"field":
				var fx: float = b["x"]
				var fw: float = b["w"]
				var fs1 := fs(9)
				c.draw_string(f_head, Vector2(fx, y + px(10)), Lang.t(String(b["k"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs1, Color(0.3, 0.3, 0.34))
				var vw := f_doc.get_string_size(Lang.t(String(b["v"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(11)).x
				c.draw_string(f_doc, Vector2(fx + fw - vw, y + px(10)), Lang.t(String(b["v"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(11), C_INK)
				var lx0 := fx + f_head.get_string_size(Lang.t(String(b["k"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x + px(6)
				var lx := lx0
				while lx < fx + fw - vw - px(6):  # dot leaders
					c.draw_rect(Rect2(lx, y + px(9), t, t), Color(0.45, 0.45, 0.5))
					lx += px(4)
			"fig":
				var r: Rect2 = b["r"]
				r.position.y = y
				_draw_fig(c, r, b["il"])
			"roll":
				_draw_roll(c, Vector2(float(b["x"]), y), float(b["w"]), float(b["h"]), b["rows"])
			"foot":
				var fx: float = b["x"]
				var fw: float = b["w"]
				c.draw_rect(Rect2(fx, y, fw, t), C_INK)
				_text_c(c, f_head, Vector2(fx + fw * 0.5, y + px(14)), "-  END OF DOCUMENT  -", fs(8), C_INK)
				_text_c(c, f_ui, Vector2(fx + fw * 0.5, y + px(27)), "TSF-NET 2.1  /  ACCESS TO THIS FILE IS LOGGED  /  DO NOT REMOVE FROM THE BASE", fs(7), Color(0.4, 0.4, 0.44))


func _draw_roll(c: Control, at: Vector2, w: float, h: float, rows: Array) -> void:
	var t := _t1()
	var r := Rect2(at + Vector2(w * 0.08, 0), Vector2(w * 0.84, h))
	c.draw_rect(r, Color(0.97, 0.95, 0.9))
	c.draw_rect(r, C_INK, false, t * 2.0)
	c.draw_rect(r.grow(-px(3)), C_INK, false, t)
	_text_c(c, f_head, Vector2(r.get_center().x, r.position.y + px(16)), "ROLL OF HONOUR  /  英霊名簿", fs(9.5), C_INK)
	for i in rows.size():
		var row: Array = rows[i]
		var yy := r.position.y + px(32) + i * px(15)
		c.draw_string(f_ui, Vector2(r.position.x + px(12), yy), Lang.t(String(row[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8), Color(0.3, 0.3, 0.34))
		c.draw_string(f_doc, Vector2(r.position.x + px(62), yy), Lang.t(String(row[1])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(10.5), C_INK)
		var cs := String(row[2]) if row.size() > 2 else ""
		var cw := f_mono.get_string_size(Lang.t(cs), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8)).x
		c.draw_string(f_mono, Vector2(r.end.x - px(12) - cw, yy), Lang.t(cs), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8), Color(0.3, 0.3, 0.34))


func _tex_of(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]


## A figure slot: a sunken frame with the entry's picture, diagram or portraits in it.
func _draw_fig(c: Control, r: Rect2, il: Dictionary) -> void:
	var t := _t1()
	c.draw_rect(r, Color(0.86, 0.86, 0.85))
	var in_r := r.grow(-px(3))
	if il.has("image"):
		var tex := _tex_of(String(il["image"]))
		c.draw_rect(in_r, Color.html(String(il.get("bg", "#202020"))))
		if tex != null:
			var src := Rect2(Vector2.ZERO, tex.get_size())
			if il.has("region"):
				var rg: Array = il["region"]
				src = Rect2(float(rg[0]), float(rg[1]), float(rg[2]), float(rg[3]))
			if String(il.get("fit", "cover")) == "contain":
				var s := minf(in_r.size.x / src.size.x, in_r.size.y / src.size.y)
				var ds := src.size * s
				c.draw_texture_rect_region(tex, Rect2(in_r.get_center() - ds * 0.5, ds), src)
			else:  # cover: the source cropped to the slot's shape
				var want := in_r.size.x / in_r.size.y
				var have := src.size.x / src.size.y
				if have > want:
					var nw := src.size.y * want
					src = Rect2(src.position + Vector2((src.size.x - nw) * 0.5, 0), Vector2(nw, src.size.y))
				else:
					var nh := src.size.x / want
					src = Rect2(src.position + Vector2(0, (src.size.y - nh) * 0.4), Vector2(src.size.x, nh))
				c.draw_texture_rect_region(tex, in_r, src)
	elif il.has("portraits") or il.has("look"):
		c.draw_rect(in_r, Color(0.93, 0.92, 0.88))
		var texs := []
		for id in il.get("portraits", []):
			texs.append(_tex_of("res://assets/portraits/%s.png" % id))
		if il.has("look"):
			texs.append(PilotPortrait.texture(il["look"]))
		var n := texs.size()
		var sz := minf(in_r.size.y - px(10), (in_r.size.x - px(10) * (n + 1)) / maxf(n, 1))
		var x0 := in_r.get_center().x - (n * sz + (n - 1) * px(10)) * 0.5
		for i in n:
			var pr := Rect2(Vector2(x0 + i * (sz + px(10)), in_r.get_center().y - sz * 0.5), Vector2(sz, sz))
			c.draw_rect(Rect2(pr.position + Vector2(px(2), px(2)), pr.size), Color(0, 0, 0, 0.25))
			c.draw_rect(pr, C_LIGHT)
			if texs[i] != null:
				c.draw_texture_rect(texs[i], pr.grow(-px(3)), false)
			c.draw_rect(pr, C_DARK, false, t)
	elif il.has("spec"):
		_fig_spec(c, in_r, il["spec"])
	elif il.has("diagram"):
		match String(il["diagram"]):
			"valley":
				_fig_valley(c, in_r)
			_:
				_fig_emblem(c, in_r)
	# (a LoreGraphic figure is its own child control, laid over the slot)
	_bevel(c, r, false, t)
	c.draw_rect(r.grow(-t), C_DARK, false, t)


## A TSF spec plate: a blueprint, the machine's outline front-on (bulkier for the 1st generation, sharper
## for the 3rd), the drawing's title block and its figures.
func _fig_spec(c: Control, r: Rect2, sp: Dictionary) -> void:
	var t := _t1()
	var blue := Color(0.1, 0.22, 0.45)
	var ln := Color(0.85, 0.92, 1.0)
	c.draw_rect(r, blue)
	var g := px(10)
	var x := r.position.x
	while x < r.end.x:
		c.draw_rect(Rect2(x, r.position.y, t, r.size.y), Color(1, 1, 1, 0.07))
		x += g
	var y := r.position.y
	while y < r.end.y:
		c.draw_rect(Rect2(r.position.x, y, r.size.x, t), Color(1, 1, 1, 0.07))
		y += g
	var gen := int(sp.get("gen", 2))
	var h := r.size.y - px(26)
	var cx := r.position.x + r.size.x * 0.26
	var top := r.position.y + px(12)
	var u := h / 100.0
	var bulk: float = [1.25, 1.0, 0.9][clampi(gen - 1, 0, 2)]
	var P := func(px_: float, py: float) -> Vector2: return Vector2(cx + px_ * u * bulk, top + py * u)
	var outline := func(pts: Array) -> void:
		var pp := PackedVector2Array()
		for q in pts:
			pp.append(P.call(q[0], q[1]))
		pp.append(pp[0])
		c.draw_polyline(pp, ln, t * 1.5)
	outline.call([[-4, 2], [4, 2], [5, 9], [-5, 9]])  # head
	if gen >= 2:
		c.draw_line(P.call(0, 2), P.call(0, -4 if gen == 3 else -1), ln, t)  # the antenna
	outline.call([[-11, 10], [11, 10], [9, 34], [-9, 34]])  # chest
	outline.call([[-24, 9], [-11, 9], [-11, 22], [-25, 20]])  # shoulder blocks
	outline.call([[24, 9], [11, 9], [11, 22], [25, 20]])
	outline.call([[-23, 22], [-15, 22], [-16, 50], [-23, 50]])  # arms
	outline.call([[23, 22], [15, 22], [16, 50], [23, 50]])
	outline.call([[-8, 34], [8, 34], [9, 44], [-9, 44]])  # waist
	outline.call([[-21, 40], [-12, 38], [-14, 60], [-22, 58]])  # jump units
	outline.call([[21, 40], [12, 38], [14, 60], [22, 58]])
	outline.call([[-10, 45], [-2, 45], [-3, 72], [-10, 72]])  # thighs
	outline.call([[10, 45], [2, 45], [3, 72], [10, 72]])
	outline.call([[-11, 73], [-2, 73], [-2, 96], [-12, 96]])  # shins
	outline.call([[11, 73], [2, 73], [2, 96], [12, 96]])
	outline.call([[-14, 96], [-1, 96], [-1, 100], [-15, 100]])  # feet
	outline.call([[14, 96], [1, 96], [1, 100], [15, 100]])
	# the height dimension
	var dx := cx - 32.0 * u * 1.25
	c.draw_line(Vector2(dx, top + 2 * u), Vector2(dx, top + 100 * u), ln, t)
	c.draw_line(Vector2(dx - px(3), top + 2 * u), Vector2(dx + px(3), top + 2 * u), ln, t)
	c.draw_line(Vector2(dx - px(3), top + 100 * u), Vector2(dx + px(3), top + 100 * u), ln, t)
	c.draw_string(f_mono, Vector2(dx - px(14), top + 52 * u), "18m", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7), ln)
	# the title block and figures
	var bx := r.position.x + r.size.x * 0.52
	var bw := r.end.x - bx - px(10)
	c.draw_string(f_head, Vector2(bx, r.position.y + px(20)), Lang.t(String(sp.get("name", ""))), HORIZONTAL_ALIGNMENT_LEFT, bw, fs(10.5), Color(1, 1, 1))
	c.draw_rect(Rect2(bx, r.position.y + px(25), bw, t), ln)
	var rows: Array = sp.get("rows", [])
	for i in rows.size():
		var yy := r.position.y + px(40) + i * px(15)
		c.draw_string(f_mono, Vector2(bx, yy), Lang.t(String(rows[i][0])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), Color(ln, 0.7))
		c.draw_string(f_mono, Vector2(bx + bw * 0.42, yy), Lang.t(String(rows[i][1])), HORIZONTAL_ALIGNMENT_LEFT, bw * 0.58, fs(7.5), Color(1, 1, 1))
	var tbk := Rect2(Vector2(bx, r.end.y - px(20)), Vector2(bw, px(14)))
	c.draw_rect(tbk, ln, false, t)
	c.draw_string(f_mono, Vector2(tbk.position.x + px(4), tbk.end.y - px(4)), Lang.t("DRG. %d-0417   GEN %d   NOT TO SCALE" % [[77, 89, 94][clampi(gen - 1, 0, 2)], gen]), HORIZONTAL_ALIGNMENT_LEFT, bw - px(8), fs(6.5), ln)


## The valley sector: a schematic map on survey paper (contours, the river, the road, the villages, the base).
func _fig_valley(c: Control, r: Rect2) -> void:
	var t := _t1()
	c.draw_rect(r, Color(0.95, 0.92, 0.82))
	var brown := Color(0.62, 0.45, 0.28, 0.75)
	for side in [-1.0, 1.0]:  # the ridges: contour lines either side of the valley floor
		for i in 5:
			var pts := PackedVector2Array()
			for j in 25:
				var xx := r.position.x + r.size.x * j / 24.0
				var base: float = r.get_center().y + side * (r.size.y * 0.16 + i * r.size.y * 0.07)
				pts.append(Vector2(xx, base + sin(j * 0.7 + i * 0.9 + side) * r.size.y * 0.035))
			c.draw_polyline(pts, brown, t)
	var river := PackedVector2Array()  # the river, down the valley
	for j in 25:
		river.append(Vector2(r.position.x + r.size.x * j / 24.0, r.get_center().y + sin(j * 0.45) * r.size.y * 0.06))
	c.draw_polyline(river, Color(0.25, 0.45, 0.8), t * 2.5)
	var road := PackedVector2Array()
	for j in 25:
		road.append(Vector2(r.position.x + r.size.x * j / 24.0, r.get_center().y + r.size.y * 0.1 + sin(j * 0.45 + 0.6) * r.size.y * 0.05))
	c.draw_polyline(road, Color(0.75, 0.2, 0.15), t * 1.5)
	var sawa := PackedVector2Array([r.position + Vector2(r.size.x * 0.66, r.size.y * 0.04), r.position + Vector2(r.size.x * 0.64, r.size.y * 0.22),
		r.position + Vector2(r.size.x * 0.68, r.size.y * 0.36), Vector2(r.position.x + r.size.x * 0.66, r.get_center().y + sin(16 * 0.45) * r.size.y * 0.06)])
	c.draw_polyline(sawa, Color(0.25, 0.45, 0.8), t * 1.5)
	c.draw_string(f_cap, r.position + Vector2(r.size.x * 0.69, r.size.y * 0.16), Lang.t("Nishi-sawa"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8), Color(0.2, 0.35, 0.65))
	for v in [["MINAMIDA", 0.16, 0.6], ["KAMIYAMA", 0.5, 0.38], ["NAKAMURA", 0.82, 0.62]]:
		var p := r.position + Vector2(r.size.x * float(v[1]), r.size.y * float(v[2]))
		for q in [Vector2(-4, -3), Vector2(2, -4), Vector2(-1, 2), Vector2(4, 1)]:
			c.draw_rect(Rect2(p + q * px(1), Vector2(px(3), px(3))), C_INK)
		c.draw_string(f_head, p + Vector2(px(8), px(4)), Lang.t(String(v[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), C_INK)
	var bp := r.position + Vector2(r.size.x * 0.3, r.size.y * 0.25)  # the base
	c.draw_rect(Rect2(bp - Vector2(px(9), px(6)), Vector2(px(18), px(12))), Color(0.95, 0.92, 0.82))
	c.draw_rect(Rect2(bp - Vector2(px(9), px(6)), Vector2(px(18), px(12))), C_INK, false, t * 1.5)
	_emblem(c, bp, px(5), C_INK, t)
	c.draw_string(f_head, bp + Vector2(px(13), px(3)), Lang.t("KITAYAMA FWD BASE"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), C_INK)
	var dep := r.position + Vector2(r.size.x * 0.55, r.size.y * 0.5)
	c.draw_rect(Rect2(dep - Vector2(px(3), px(3)), Vector2(px(6), px(6))), Color(0.75, 0.2, 0.15))
	c.draw_string(f_cap, dep + Vector2(px(6), px(10)), Lang.t("depot"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7.5), Color(0.5, 0.15, 0.1))
	var na := r.position + Vector2(r.size.x * 0.94, r.size.y * 0.2)  # north
	c.draw_colored_polygon(PackedVector2Array([na + Vector2(0, -px(10)), na + Vector2(px(5), px(6)), na + Vector2(0, px(3)), na + Vector2(-px(5), px(6))]), C_INK)
	_text_c(c, f_head, na + Vector2(0, px(17)), "N", fs(8), C_INK)
	c.draw_rect(Rect2(r.position + Vector2(px(8), r.size.y - px(12)), Vector2(px(40), t * 2.0)), C_INK)
	c.draw_string(f_mono, r.position + Vector2(px(52), r.size.y - px(9)), Lang.t("approx. 2 km"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(6.5), C_INK)


func _fig_emblem(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color(0.94, 0.93, 0.88))
	var ec := Vector2(r.position.x + r.size.x * 0.3, r.get_center().y)
	var col := Color(0.42, 0.35, 0.15)
	_emblem(c, ec, r.size.y * 0.36, col, _t1() * 3.0)
	c.draw_arc(ec, r.size.y * 0.42, 0, TAU, 48, col, _t1())
	var x := r.position.x + r.size.x * 0.55
	c.draw_string(f_doc, Vector2(x, r.get_center().y - px(14)), "帝国陸軍", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(17), C_INK)
	c.draw_string(f_head, Vector2(x, r.get_center().y + px(8)), Lang.t("IMPERIAL JAPANESE ARMY"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(9), C_INK)
	c.draw_string(f_ui, Vector2(x, r.get_center().y + px(24)), Lang.t("Kitayama Forward Base"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8.5), Color(0.3, 0.3, 0.34))


func _draw_about(w: TnWin, c: Control) -> void:
	w.content_h = c.size.y
	c.draw_rect(Rect2(Vector2.ZERO, c.size), C_FACE)
	_emblem(c, Vector2(px(40), px(42)), px(24), C_SEL, _t1() * 2.0)
	var x := px(78)
	c.draw_string(f_head, Vector2(x, px(30)), Lang.t("TSF-NET  2.1"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(15), C_DARK)
	var lines := ["Imperial Army Signals Command, 1996", "Host:  KITAYAMA FWD BASE  T-1", "Memory:  4096K     Volume:  ARCHIVE", "", "Authorised users only. Access is logged."]
	for i in lines.size():
		c.draw_string(f_ui, Vector2(x, px(48) + i * px(13)), Lang.t(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8.5), C_DARK)
	var p := _para("NEVER DIE IN VAIN is an unofficial, free fan game. It is not affiliated with or endorsed by the Muv-Luv rights holders.", f_ui, fs(7.5), c.size.x - px(20))
	p.draw(c.get_canvas_item(), Vector2(px(10), c.size.y - px(30)), Color(0.3, 0.3, 0.34))


# --- the COMMISSARY (the bedroom's store; `shop` is its keeper) ---

const SHOP_HEAD := 40.0  # the balance block (virtual)
const SHOP_SEC := 17.0  # a section heading
const SHOP_TAB := 20.0  # the tabs' row
const SHOP_ROW := 28.0  # an item row
const SHOP_NOTE2 := 9.0  # its note's second line (a long note was cut off mid-word at the price)


func open_shop() -> TnWin:
	if shop == null:
		return null
	if _shop_win != null:
		_raise(_shop_win)
		return _shop_win
	_shop_win = _new_win("shop", "COMMISSARY:$.STORE", Rect2(150, 26, 420, 400))
	return _shop_win


## Show one of the store's tabs (QUARTERS, CLOTHING).
func shop_tab(t: String) -> void:
	_shop_tab = t
	if _shop_win != null:
		_shop_win.scroll = 0.0
	refresh_shop()


## Re-reads the store (after a purchase).
func refresh_shop() -> void:
	if _shop_win != null:
		_layout_shop(_shop_win)
		_clamp_scroll(_shop_win)
		_shop_win.queue_redraw()
		_shop_win.client.queue_redraw()
	bar.queue_redraw()


## Rows in content space: {tab} buttons, {sec} headings and {item, rect, btn}.
func _layout_shop(w: TnWin) -> void:
	w.items = []
	var y := px(SHOP_HEAD)
	var cat := ""
	var all: Array = shop.shop_items()
	var tabs := []
	for it in all:
		if not tabs.has(String(it.get("tab", "QUARTERS"))):
			tabs.append(String(it.get("tab", "QUARTERS")))
	if not tabs.has(_shop_tab) and not tabs.is_empty():
		_shop_tab = tabs[0]
	if tabs.size() > 1:
		for i in tabs.size():
			w.items.append({"tab": tabs[i], "rect": Rect2(Vector2(px(10) + i * px(84), y), Vector2(px(80), px(SHOP_TAB) - px(3)))})
		y += px(SHOP_TAB)
	for it in all:
		if String(it.get("tab", "QUARTERS")) != _shop_tab:
			continue
		if String(it["cat"]) != cat:
			cat = String(it["cat"])
			w.items.append({"sec": cat, "y": y})
			y += px(SHOP_SEC)
		var two := f_ui.get_string_size(Lang.t(String(it.get("note", ""))), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(7)).x > w.client.size.x - px(170)
		var r := Rect2(Vector2(0, y), Vector2(w.client.size.x, px(SHOP_ROW + (SHOP_NOTE2 if two else 0.0))))
		var bw := px(46)
		w.items.append({"item": it, "rect": r, "btn": Rect2(Vector2(r.end.x - bw - px(8), y + px(6)), Vector2(bw, px(16)))})
		y += r.size.y
	w.content_h = y + px(8)


func _shop_click(w: TnWin, p: Vector2) -> void:
	for row in w.items:
		if row.has("tab") and (row["rect"] as Rect2).has_point(p):
			shop_tab(String(row["tab"]))
			return
		if row.has("btn") and (row["btn"] as Rect2).has_point(p):
			var it: Dictionary = row["item"]
			if bool(it["can"]) and (not bool(it["owned"]) or it.has("equip")):  # ("equip": an owned one taken into use, a sidearm carried)
				shop.shop_buy(String(it["id"]))
				refresh_shop()  # (not bought: the list says why)
			return


func _draw_shop(w: TnWin, c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), C_PAPER)
	var o := Vector2(0, -w.scroll)
	# the balance block
	var hb := Rect2(o + Vector2(px(6), px(5)), Vector2(c.size.x - px(12), px(SHOP_HEAD) - px(10)))
	c.draw_rect(hb, C_FACE)
	_bevel(c, hb, true)
	_icon_store(c, hb.position + Vector2(px(18), px(13)), 0.9)
	c.draw_string(f_head, hb.position + Vector2(px(38), px(15)), Lang.t("BASE COMMISSARY"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(11), C_DARK)
	c.draw_string(f_ui, hb.position + Vector2(px(38), px(26)), Lang.t("Earn credits on sorties. Equipment stays with your account." + ((" Last: " + SortiePayout.last_text()) if SortiePayout.last_text() != "" else "")), HORIZONTAL_ALIGNMENT_LEFT, hb.size.x - px(140), fs(7), C_SHADE)
	var bal := Rect2(Vector2(hb.end.x - px(96), hb.position.y + px(6)), Vector2(px(88), px(18)))
	_bevel(c, bal, false)
	c.draw_rect(bal.grow(-_t1()), Color(0.9, 0.9, 0.88))
	_text_c(c, f_bold, Vector2(bal.get_center().x, bal.end.y - px(5)), "%d CREDITS" % int(shop.shop_credits()), fs(9), C_DARK)
	for row in w.items:
		if row.has("tab"):  # (the open one joined to the page under it)
			var tr: Rect2 = row["rect"]
			tr.position += o
			var on := String(row["tab"]) == _shop_tab
			if on:
				c.draw_rect(Rect2(Vector2(px(6), tr.end.y - _t1()), Vector2(c.size.x - px(12), _t1())), C_SHADE)
			else:
				tr = Rect2(tr.position + Vector2(0, px(2)), tr.size - Vector2(0, px(2) + _t1()))
			c.draw_rect(tr, C_PAPER if on else C_FACE)
			_bevel(c, tr, true)
			_text_c(c, f_bold if on else f_ui, Vector2(tr.get_center().x, tr.end.y - px(5)), String(row["tab"]), fs(8.5), C_SEL if on else C_DARK)
			continue
		if row.has("sec"):
			var sy: float = row["y"] + o.y
			c.draw_rect(Rect2(Vector2(px(6), sy + px(3)), Vector2(c.size.x - px(12), px(SHOP_SEC) - px(5))), Color(0.86, 0.87, 0.9))
			c.draw_string(f_bold, Vector2(px(12), sy + px(SHOP_SEC) - px(5)), Lang.t(String(row["sec"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8), C_SEL)
			continue
		var it: Dictionary = row["item"]
		var r: Rect2 = row["rect"]
		r.position += o
		if r.end.y < 0.0 or r.position.y > c.size.y:
			continue
		c.draw_rect(Rect2(Vector2(px(8), r.end.y - _t1()), Vector2(r.size.x - px(16), _t1())), Color(0.8, 0.8, 0.8))
		var th := Rect2(r.position + Vector2(px(10), px(3)), Vector2(px(22) if bool(it.get("square", false)) else px(15), px(22)))
		var tx := th.end.x + px(7)
		var tex := _tex_of(String(it.get("thumb", ""))) if String(it.get("thumb", "")) != "" else null
		if tex != null:
			c.draw_texture_rect(tex, th, false)
			c.draw_rect(th, C_DARK, false, _t1())
		elif it["id"] == preload("res://scripts/commissary_gear.gd").WEEV:
			_icon_weev(c, th)
		else:
			_icon_store(c, th.get_center(), 0.6)
		var dim := C_SHADE if bool(it["owned"]) else C_INK
		c.draw_string(f_bold, Vector2(tx, r.position.y + px(13)), Lang.t(String(it["name"])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8.5), dim)
		c.draw_multiline_string(f_ui, Vector2(tx, r.position.y + px(23)), Lang.t(String(it.get("note", ""))), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - px(170), fs(7), 2, C_SHADE)
		var pr := "issued" if int(it["price"]) == 0 else "%d" % int(it["price"])
		var tw := f_ui.get_string_size(Lang.t(pr), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8.5)).x
		var b: Rect2 = row["btn"]
		b.position += o
		c.draw_string(f_ui, Vector2(b.position.x - px(10) - tw, b.end.y - px(4)), Lang.t(pr), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(8.5), dim)
		if bool(it["owned"]) and (not it.has("equip") or bool(it.get("equipped", false))):
			_text_c(c, f_ui, Vector2(b.get_center().x, b.end.y - px(4)), "CARRIED" if bool(it.get("equipped", false)) else "OWNED", fs(7.5), C_SHADE)
		else:
			c.draw_rect(b, C_FACE)
			_bevel(c, b, true)
			_text_c(c, f_bold, Vector2(b.get_center().x, b.end.y - px(4)), String(it["equip"]) if bool(it["owned"]) else "BUY", fs(8), C_DARK if bool(it["can"]) else C_SHADE)


# --- the AWARDS page (the Developer's list item 3): every award in data/awards.json, this pilot's earned ones lit ---

const AW_HEAD := 30.0
const AW_ROW := 30.0


func open_awards() -> TnWin:
	if _awards_win != null:
		_raise(_awards_win)
		return _awards_win
	_awards_win = _new_win("awards", "AWARDS:$.RECORD", Rect2(130, 22, 400, 396))
	return _awards_win


## Rows: {id, def, held (the pilot's first record of it or {}), count}, in order of precedence (earned and not).
func awards_rows() -> Array:
	var held := {}
	if Pilots.has_pilot():
		for h in Awards.held_of(Pilots.me):
			held[String(h["id"])] = h
	var out: Array = []
	for id in Awards.order():
		var h: Dictionary = held.get(id, {})
		out.append({"id": id, "def": Awards.def(id), "held": h.get("first", {}), "count": int(h.get("count", 0))})
	return out


func _layout_awards(w: TnWin) -> void:
	w.items = awards_rows()
	w.content_h = px(AW_HEAD) + w.items.size() * px(AW_ROW) + px(8)


func _award_pic(row: Dictionary) -> Texture2D:
	var id := String(row["id"])
	if not _award_tex.has(id):
		var e: Dictionary = row["def"]
		var kind := String(e.get("kind", "ribbon"))
		var img: Image = Awards.ribbon_image(e, 34, 12) if kind == "ribbon" else Awards.badge_image(e if kind == "badge" else {"metal": e.get("metal", "bronze"), "emblem": "medal"}, 22)
		_award_tex[id] = ImageTexture.create_from_image(img)
	return _award_tex[id]


## `s` cut with ".." so it fits `width` at `size` (a long mission name or description).
func _fit(f: Font, s: String, size: int, width: float) -> String:
	if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= width:
		return s
	while s.length() > 1 and f.get_string_size(s + "..", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		s = s.substr(0, s.length() - 1)
	return s + ".."


func _draw_awards(w: TnWin, c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), C_PAPER)
	var o := Vector2(0, -w.scroll)
	var got := 0
	for row in w.items:
		if int(row["count"]) > 0:
			got += 1
	var hb := Rect2(o + Vector2(px(6), px(5)), Vector2(c.size.x - px(12), px(AW_HEAD) - px(10)))
	c.draw_rect(hb, C_FACE)
	_bevel(c, hb, true)
	_icon_award(c, hb.position + Vector2(px(18), px(10)), 0.8)
	c.draw_string(f_head, hb.position + Vector2(px(38), px(14)), Lang.t("SERVICE AWARDS"), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(11), C_DARK)
	var tot := "%d / %d" % [got, w.items.size()]
	_text_c(c, f_bold, Vector2(hb.end.x - px(36), hb.position.y + px(14)), tot, fs(9), C_SEL)
	var f8 := fs(8.5)
	var f7 := fs(7)
	for i in w.items.size():
		var row: Dictionary = w.items[i]
		var y := o.y + px(AW_HEAD) + i * px(AW_ROW)
		if y + px(AW_ROW) < 0.0 or y > c.size.y:
			continue
		var on := int(row["count"]) > 0
		var e: Dictionary = row["def"]
		c.draw_rect(Rect2(Vector2(px(8), y + px(AW_ROW) - _t1()), Vector2(c.size.x - px(16), _t1())), Color(0.8, 0.8, 0.8))
		var tex := _award_pic(row)
		var box := Rect2(Vector2(px(10), y + px(4)), Vector2(px(34), px(22)))
		var pr := Rect2(box.get_center() - Vector2(tex.get_width(), tex.get_height()) * k * 0.5, Vector2(tex.get_width(), tex.get_height()) * k)
		c.draw_texture_rect(tex, pr, false, Color.WHITE if on else Color(1, 1, 1, 0.28))
		var tx := px(52)
		var nm := String(e.get("name", row["id"]))
		var right := px(8)
		var line1 := Lang.t(nm)
		if on:
			var first: Dictionary = row["held"]
			var stamp := String(first.get("date", ""))
			if int(row["count"]) > 1:
				stamp += "  x%d" % int(row["count"])
			var sw := f_ui.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, f7).x
			c.draw_string(f_ui, Vector2(c.size.x - right - sw, y + px(12)), stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, f7, C_SEL)
			c.draw_string(f_bold, Vector2(tx, y + px(12)), _fit(f_bold, line1, f8, c.size.x - tx - sw - px(16)), HORIZONTAL_ALIGNMENT_LEFT, -1, f8, C_INK)
			var ms := String(first.get("mission", ""))
			c.draw_string(f_ui, Vector2(tx, y + px(23)), _fit(f_ui, ms, f7, c.size.x - tx - right), HORIZONTAL_ALIGNMENT_LEFT, -1, f7, C_SHADE)
		else:
			c.draw_string(f_bold, Vector2(tx, y + px(12)), _fit(f_bold, line1, f8, c.size.x - tx - right), HORIZONTAL_ALIGNMENT_LEFT, -1, f8, C_SHADE)
			var ds := Lang.t(String(e.get("desc", "")))
			c.draw_string(f_ui, Vector2(tx, y + px(23)), _fit(f_ui, ds, f7, c.size.x - tx - right), HORIZONTAL_ALIGNMENT_LEFT, -1, f7, Color(0.55, 0.55, 0.58))


# --- the RESEARCH page (list item 12): a mod's research trees, drawn by scripts/research_page.gd ---

func open_research() -> TnWin:
	if not Research.has_trees():
		return null
	if _research_win != null:
		_raise(_research_win)
		return _research_win
	_research_win = _new_win("research", "RESEARCH:$.PROGRAMMES", Rect2(110, 18, 430, 404))
	return _research_win


## The AWARDS' icon: a ribbon bar over a medal.
func _icon_award(c: CanvasItem, at: Vector2, s: float) -> void:
	var r := Rect2(at - Vector2(px(9), px(9)) * s, Vector2(px(18), px(7)) * s)
	c.draw_rect(Rect2(r.position, Vector2(r.size.x / 3.0, r.size.y)), Color(0.75, 0.15, 0.15))
	c.draw_rect(Rect2(r.position + Vector2(r.size.x / 3.0, 0), Vector2(r.size.x / 3.0, r.size.y)), C_PAPER)
	c.draw_rect(Rect2(r.position + Vector2(r.size.x * 2.0 / 3.0, 0), Vector2(r.size.x / 3.0, r.size.y)), Color(0.15, 0.25, 0.6))
	c.draw_rect(r, C_DARK, false, _t1())
	c.draw_circle(at + Vector2(0, px(10)) * s, px(5) * s, Color(0.93, 0.76, 0.30))
	c.draw_arc(at + Vector2(0, px(10)) * s, px(5) * s, 0, TAU, 16, C_DARK, _t1())


func _icon_weev(c: CanvasItem, r: Rect2) -> void:
	var k := r.size.x / 22.0
	var olive := Color("586134")
	var rear := r.position + Vector2(4, 17) * k
	var front := r.position + Vector2(18, 17) * k
	var bars := r.position + Vector2(15, 4) * k
	c.draw_rect(r, Color("dce0cf"))
	c.draw_line(rear, front, olive, 3.0 * k)
	c.draw_line(front, bars, olive, 2.2 * k)
	c.draw_line(bars - Vector2(4, 0) * k, bars + Vector2(2, 0) * k, C_DARK, 2.0 * k)
	for axle in [rear, front]:
		c.draw_circle(axle, 3.1 * k, C_DARK)
		c.draw_circle(axle, 1.3 * k, Color("abae8e"))
	c.draw_rect(Rect2(rear + Vector2(4, -1.5) * k, Vector2(2, 3) * k), Color("d3a537"))
	c.draw_rect(r, C_DARK, false, _t1())


## The COMMISSARY's icon: a supply crate with a green band.
func _icon_store(c: CanvasItem, at: Vector2, s: float) -> void:
	var r := Rect2(at - Vector2(px(11), px(8)) * s, Vector2(px(22), px(16)) * s)
	c.draw_rect(r, Color(0.72, 0.6, 0.38))
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.38), Vector2(r.size.x, r.size.y * 0.24)), Color(0.36, 0.62, 0.3))
	c.draw_rect(r, C_DARK, false, _t1())
	c.draw_line(r.position, Vector2(r.end.x, r.position.y + r.size.y * 0.38), Color(0.45, 0.36, 0.2), _t1())
