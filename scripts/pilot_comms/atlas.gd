extends RefCounted
## Authored vector cells, rasterized once by Godot. White inside an eye masks
## the iris. The small grey lid fold belongs to the lash, not the brow.
const EYES = [
	["M-56 9 Q-26 -48 56 -30 Q46 37 -11 32 Q-46 30 -56 9Z","M-61 14 Q-37 -44 52 -37 L69 -43 L57 -22 L48 5 L43 -17 Q-25 -40 -61 14Z"],
	["M-54 13 Q-18 -9 52 -10 Q35 37 -13 31 Q-43 30 -54 13Z","M-60 16 Q-37 -11 50 -16 L65 -22 L51 -2 Q-25 -1 -60 16Z"],
	["","M-60 8 Q-13 36 52 4 L66 1 L54 16 Q-15 46 -60 8Z"],
	["M-57 6 Q-33 -53 50 -38 Q53 42 -12 37 Q-46 33 -57 6Z","M-60 11 Q-43 -53 51 -45 L65 -48 L54 -30 L51 -5 L45 -31 Q-28 -48 -60 11Z"],
	["M-54 10 Q-26 -2 52 -23 Q42 18 -16 22 Q-45 21 -54 10Z","M-60 10 L51 -30 L65 -38 L54 -16 Q-27 5 -60 10Z"],
	["","M-57 19 Q-13 -30 55 3 L65 12 Q-2 -10 -57 19Z"]
]
const BROWS = [
	"M-61 6 Q-12 -10 49 -4 Q5 -4 -55 14Z",
	"M-59 18 Q-51 7 51 -13 Q22 -10 -49 25Z",
	"M-58 -11 Q-56 -23 -42 -16 Q-8 -1 50 7 Q-1 8 -58 -11Z",
	"M-58 -4 Q-11 -30 50 -10 Q-4 -20 -54 5Z",
	"M-56 4 Q-44 -11 46 -10 Q-11 -6 -51 12Z"
]
# Silhouette, teeth and lower lip / tongue, in local face pixels.
const MOUTHS = [
	["M-38 2 Q-6 -6 38 2 Q-6 -1 -38 2Z","",""],
	["M-35 -2 Q-3 -6 35 -2 Q6 12 -35 -2Z","",""],
	["M-39 -10 Q0 -16 39 -10 Q29 23 0 23 Q-30 23 -39 -10Z","M-35 -9 Q0 -13 35 -9 L30 -4 Q0 -7 -30 -4Z","M-23 12 Q-5 1 20 10 Q4 30 -23 12Z"],
	["M-48 -6 Q-1 -2 48 -6 Q27 15 0 14 Q-27 15 -48 -6Z","M-43 -4 Q0 0 43 -4 L34 1 Q0 5 -34 1Z","M-23 8 Q4 6 20 9 Q0 15 -23 8Z"],
	["M-48 -4 Q0 0 48 -4 Q0 20 -48 -4Z","M-38 -2 Q0 2 38 -2 Q0 9 -38 -2Z",""],
	["M-22 2 Q-23 -14 0 -14 Q25 -14 23 2 Q22 21 0 21 Q-22 21 -22 2Z","","M-15 12 Q-3 4 16 11 Q0 26 -15 12Z"],
	["M-15 3 Q-16 -7 0 -7 Q16 -7 15 3 Q13 14 0 14 Q-13 14 -15 3Z","",""],
	["M-42 0 Q0 -10 42 0 Q0 14 -42 0Z","M-35 0 Q0 -6 35 0 Q0 7 -35 0Z",""],
	["M-45 -5 Q0 12 45 -5 Q-1 21 -45 -5Z","",""],
	["M-37 8 Q0 -13 37 8 Q0 -4 -37 8Z","",""],
	["M-47 5 Q0 -19 47 5 L42 12 Q0 3 -42 12Z","M-42 5 Q0 -14 42 5 L40 9 Q0 1 -40 9Z",""],
	["M-38 4 Q-35 -21 0 -21 Q35 -21 38 4 L35 17 Q0 11 -35 17Z","M-32 -4 Q0 -32 32 -4 Q0 -13 -32 -4Z","M-25 12 Q-5 -1 25 12Z"]
]
static var sheet: Texture2D
static var _img: Image
static var _once := Mutex.new()  # (comms.gd and a filmed portrait may ask for it on two workers at once)

static func path(d: String, col: String) -> String:
	return '' if d.is_empty() else '<path fill="#%s" d="%s"/>' % [col,d]

static func cell(index: int, art: String) -> String:
	return '<g transform="translate(%d %d)">%s</g>' % [80 + 160*(index%4), 64 + 128*floori(index/4.0), art]

## The sheet's picture, drawn once (~a tenth of a second: comms.gd asks for it on a worker first).
static func draw() -> void:
	_once.lock()
	if _img == null and sheet == null:
		_img = _drawn()
	_once.unlock()


static func _drawn() -> Image:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="896">'
	for i in EYES.size():
		var e: Array = EYES[i]
		svg += cell(i, path(e[0], "ffffff") + path(e[1], "231628"))
	for i in BROWS.size():
		svg += cell(i + 8, path(BROWS[i], "37202a"))
	for i in MOUTHS.size():
		var m: Array = MOUTHS[i]
		svg += cell(i + 13, path(m[0], "481e30") + path(m[1], "fff1de") + path(m[2], "ee7575"))
	var img := Image.new()
	img.load_svg_from_string(svg + "</svg>", 2.0)
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return img


static func texture() -> Texture2D:
	if sheet == null:
		draw()
		sheet = ImageTexture.create_from_image(_img)
		_img = null
	return sheet
