extends SceneTree
## Creates every image in the game. From the project folder:
## godot --headless --script res://tools/make_art.gd

const COLORS := {
	"D": Color("4a2f2a"), "B": Color("8a5a3c"), "L": Color("f2d3a4"), "K": Color("23232f"),
	"R": Color("c8463c"), "O": Color("e08a3c"), "G": Color("a9b665"), "C": Color("b9773f"),
	"W": Color("fff6e0"), "Y": Color("f0c04a"),
}

const HEDGEHOG := [
	"", "....D.D.D", "...DBDBDBD", "..DBBBBBBBD", ".DBBBBBBLLLD", "DBBBBBBLLLLLD",
	".DBBBBBLLKLLLD", "DBBBBBBLLKLLLLK", ".DBBBBBLLLLLLD", "DBBBBBBBLLLLD",
	".DBBBBRRRRRD", ".DBBBBLLLLLD", "..DBBBLLLLD", "..DDDDDDDDD",
]
const LEGS := [
	["...DD...DD", "...DDD..DDD"],  # idle
	["..DD.....DD", "..DDD....DDD"],  # step 1
	[".....DDDD", ".....DDDDD"],  # step 2
	[".DD......DDD", ".DD.......D"],  # jump
]
const SNAIL := [
	"", "", "", "", "", "", ".....DDDD", "....DOOOOD...K.K", "...DOODDOOD..G.G",
	"...DODOODOD..G.G", "...DODODDOD.GGGG", "...DOODOOOD.GKGG", "...DOOOOOODGGGGG", "....DOOOODGGGGG",
]
const SNAIL_FOOT := [
	["..GGGGGGGGGGGG", "GGGGGGGGGGGGGG"],
	["...GGGGGGGGGG", "..GGGGGGGGGGG"],
]
const SNAIL_SQUASHED := [
	"", "", "", "", "", "", "", "", "", "", "", "", "", "...DDDDDDDD", "..DOODOODOOD", ".GGGGGGGGGGGGG",
]
const ACORN := [
	"", "", "", ".......DD", ".......D", ".....DDDDD", "....DBBBBBD", "...DBBBBBBBD",
	"...DDDDDDDDD", "....DCWCCCD", "....DCWCCCD", "....DCCCCCD", ".....DCCCD", "......DDD",
]
const HEART := ["", ".RR.RR", "RWRRRRR", "RRRRRRR", ".RRRRR", "..RRR", "...R"]


func _initialize() -> void:
	var hedgehog: Array = []
	for legs: Array in LEGS:
		hedgehog.append(HEDGEHOG + legs)
	_strip(hedgehog, 16).save_png("res://art/hedgehog.png")
	_strip([SNAIL + SNAIL_FOOT[0], SNAIL + SNAIL_FOOT[1], SNAIL_SQUASHED], 16).save_png("res://art/snail.png")
	_strip([ACORN], 16).save_png("res://art/acorn.png")
	_strip([HEART], 8).save_png("res://art/heart.png")
	var icon := _strip([hedgehog[0]], 16)
	icon.resize(128, 128, Image.INTERPOLATE_NEAREST)
	icon.save_png("res://art/icon.png")
	_tiles().save_png("res://art/tiles.png")
	_block().save_png("res://art/block.png")
	_flag().save_png("res://art/flag.png")
	_hills(320, 108, Color("8fb5a5"), 58.0, 18.0, 1).save_png("res://art/hills-far.png")
	_hills(320, 88, Color("d09a5a"), 46.0, 12.0, 2).save_png("res://art/hills-near.png")
	_clouds().save_png("res://art/clouds.png")
	_button(Vector2.LEFT).save_png("res://art/button-left.png")
	_button(Vector2.RIGHT).save_png("res://art/button-right.png")
	_button(Vector2.UP).save_png("res://art/button-jump.png")
	print("Art created")
	quit()


func _new_image(width: int, height: int) -> Image:
	return Image.create_empty(width, height, false, Image.FORMAT_RGBA8)


## Lays frames side by side. Each frame is rows of letters (see COLORS).
func _strip(frames: Array, cell: int) -> Image:
	var img := _new_image(cell * frames.size(), cell)
	for f in frames.size():
		for y: int in frames[f].size():
			var row: String = frames[f][y]
			assert(row.length() <= cell)
			for x in row.length():
				if row[x] != ".":
					img.set_pixel(f * cell + x, y, COLORS[row[x]])
	return img


## 0 = grass, 1 = dirt, 2 = bricks.
func _tiles() -> Image:
	var img := _new_image(48, 16)
	seed(7)
	img.fill_rect(Rect2i(0, 0, 32, 16), Color("9c6240"))
	for i in 22:
		img.fill_rect(Rect2i(randi_range(0, 30), randi_range(0, 15), 2, 1), Color("835036"))
	for x in 16:
		img.fill_rect(Rect2i(x, 0, 1, 4 + [0, 1, 2, 1][x % 4]), Color("6f8f45"))
	img.fill_rect(Rect2i(0, 0, 16, 2), Color("a9b665"))
	img.fill_rect(Rect2i(32, 0, 16, 16), Color("6e3b33"))
	for row in 4:
		for column in range(-1, 3):
			var x := column * 8 + (4 if row % 2 else 0)
			var brick := Rect2i(32 + x, row * 4, 7, 3).intersection(Rect2i(32, 0, 16, 16))
			img.fill_rect(brick, Color("c4704f"))
	return img


## 0 = full, 1 = used.
func _block() -> Image:
	var img := _new_image(32, 16)
	for f in 2:
		img.fill_rect(Rect2i(f * 16, 0, 16, 16), COLORS["D"])
		img.fill_rect(Rect2i(f * 16 + 1, 1, 14, 14), COLORS["Y"] if f == 0 else COLORS["B"])
		for corner: Vector2i in [Vector2i(2, 2), Vector2i(13, 2), Vector2i(2, 13), Vector2i(13, 13)]:
			img.set_pixel(f * 16 + corner.x, corner.y, COLORS["D"])
	var mark := ["..DDDD", ".DD..DD", ".....DD", "....DD", "...DD", "...DD", "", "...DD", "...DD"]
	for y in mark.size():
		for x in mark[y].length():
			if mark[y][x] == "D":
				img.set_pixel(4 + x, 4 + y, COLORS["D"])
	return img


func _flag() -> Image:
	var img := _new_image(32, 64)
	img.fill_rect(Rect2i(6, 4, 2, 60), COLORS["D"])
	img.fill_rect(Rect2i(5, 1, 4, 4), COLORS["Y"])
	for y in 16:
		img.fill_rect(Rect2i(8, 6 + y, 22 - absi(y - 8) * 2, 1), COLORS["R"])
	return img


## The waves complete a whole number of cycles, so the image repeats seamlessly.
func _hills(width: int, height: int, color: Color, base: float, wave: float, cycles: int) -> Image:
	var img := _new_image(width, height)
	for x in width:
		var a := TAU * x / width
		var top := base + wave * sin(a * cycles) + wave * 0.5 * sin(a * (cycles * 2 + 1) + 1.0)
		img.fill_rect(Rect2i(x, height - int(top), 1, int(top)), color)
	return img


func _clouds() -> Image:
	var img := _new_image(320, 60)
	for n: Vector2i in [Vector2i(30, 14), Vector2i(140, 30), Vector2i(240, 8)]:
		img.fill_rect(Rect2i(n.x, n.y + 8, 44, 8), COLORS["W"])
		img.fill_rect(Rect2i(n.x + 6, n.y + 4, 30, 6), COLORS["W"])
		img.fill_rect(Rect2i(n.x + 13, n.y, 14, 6), COLORS["W"])
	return img


func _button(direction: Vector2) -> Image:
	var img := _new_image(40, 40)
	for y in 40:
		for x in 40:
			var p := Vector2(x - 19.5, y - 19.5)
			if p.length() < 19.5:
				img.set_pixel(x, y, Color(0.14, 0.14, 0.18, 0.45))
			var along := p.dot(direction)
			if along > -6.0 and along < 8.0 and absf(p.dot(direction.orthogonal())) < 8.0 - along:
				img.set_pixel(x, y, Color(1, 0.96, 0.88, 0.9))
	return img
