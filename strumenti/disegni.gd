extends SceneTree
## Crea tutte le immagini del gioco. Dalla cartella del progetto:
## godot --headless --script res://strumenti/disegni.gd

const COLORI := {
	"D": Color("4a2f2a"), "B": Color("8a5a3c"), "L": Color("f2d3a4"), "K": Color("23232f"),
	"R": Color("c8463c"), "O": Color("e08a3c"), "G": Color("a9b665"), "C": Color("b9773f"),
	"W": Color("fff6e0"), "Y": Color("f0c04a"),
}

const RICCIO := [
	"", "....D.D.D", "...DBDBDBD", "..DBBBBBBBD", ".DBBBBBBLLLD", "DBBBBBBLLLLLD",
	".DBBBBBLLKLLLD", "DBBBBBBLLKLLLLK", ".DBBBBBLLLLLLD", "DBBBBBBBLLLLD",
	".DBBBBRRRRRD", ".DBBBBLLLLLD", "..DBBBLLLLD", "..DDDDDDDDD",
]
const ZAMPE := [
	["...DD...DD", "...DDD..DDD"],  # fermo
	["..DD.....DD", "..DDD....DDD"],  # passo 1
	[".....DDDD", ".....DDDDD"],  # passo 2
	[".DD......DDD", ".DD.......D"],  # salto
]
const LUMACA := [
	"", "", "", "", "", "", ".....DDDD", "....DOOOOD...K.K", "...DOODDOOD..G.G",
	"...DODOODOD..G.G", "...DODODDOD.GGGG", "...DOODOOOD.GKGG", "...DOOOOOODGGGGG", "....DOOOODGGGGG",
]
const LUMACA_PIEDE := [
	["..GGGGGGGGGGGG", "GGGGGGGGGGGGGG"],
	["...GGGGGGGGGG", "..GGGGGGGGGGG"],
]
const LUMACA_SCHIACCIATA := [
	"", "", "", "", "", "", "", "", "", "", "", "", "", "...DDDDDDDD", "..DOODOODOOD", ".GGGGGGGGGGGGG",
]
const GHIANDA := [
	"", "", "", ".......DD", ".......D", ".....DDDDD", "....DBBBBBD", "...DBBBBBBBD",
	"...DDDDDDDDD", "....DCWCCCD", "....DCWCCCD", "....DCCCCCD", ".....DCCCD", "......DDD",
]
const CUORE := ["", ".RR.RR", "RWRRRRR", "RRRRRRR", ".RRRRR", "..RRR", "...R"]


func _initialize() -> void:
	var riccio: Array = []
	for zampe: Array in ZAMPE:
		riccio.append(RICCIO + zampe)
	_striscia(riccio, 16).save_png("res://disegni/riccio.png")
	_striscia([LUMACA + LUMACA_PIEDE[0], LUMACA + LUMACA_PIEDE[1], LUMACA_SCHIACCIATA], 16).save_png("res://disegni/lumaca.png")
	_striscia([GHIANDA], 16).save_png("res://disegni/ghianda.png")
	_striscia([CUORE], 8).save_png("res://disegni/cuore.png")
	var icona := _striscia([riccio[0]], 16)
	icona.resize(128, 128, Image.INTERPOLATE_NEAREST)
	icona.save_png("res://disegni/icona.png")
	_mattonelle().save_png("res://disegni/mattonelle.png")
	_blocco().save_png("res://disegni/blocco.png")
	_bandiera().save_png("res://disegni/bandiera.png")
	_colline(320, 108, Color("8fb5a5"), 58.0, 18.0, 1).save_png("res://disegni/colline-lontane.png")
	_colline(320, 88, Color("d09a5a"), 46.0, 12.0, 2).save_png("res://disegni/colline-vicine.png")
	_nuvole().save_png("res://disegni/nuvole.png")
	_tasto(Vector2.LEFT).save_png("res://disegni/tasto-sinistra.png")
	_tasto(Vector2.RIGHT).save_png("res://disegni/tasto-destra.png")
	_tasto(Vector2.UP).save_png("res://disegni/tasto-salta.png")
	print("Disegni creati")
	quit()


func _nuova(larghezza: int, altezza: int) -> Image:
	return Image.create_empty(larghezza, altezza, false, Image.FORMAT_RGBA8)


## Affianca i fotogrammi, scritti come righe di lettere (vedi COLORI).
func _striscia(fotogrammi: Array, lato: int) -> Image:
	var img := _nuova(lato * fotogrammi.size(), lato)
	for f in fotogrammi.size():
		for y: int in fotogrammi[f].size():
			var riga: String = fotogrammi[f][y]
			assert(riga.length() <= lato)
			for x in riga.length():
				if riga[x] != ".":
					img.set_pixel(f * lato + x, y, COLORI[riga[x]])
	return img


## 0 = prato, 1 = terra, 2 = mattoni.
func _mattonelle() -> Image:
	var img := _nuova(48, 16)
	seed(7)
	img.fill_rect(Rect2i(0, 0, 32, 16), Color("9c6240"))
	for i in 22:
		img.fill_rect(Rect2i(randi_range(0, 30), randi_range(0, 15), 2, 1), Color("835036"))
	for x in 16:
		img.fill_rect(Rect2i(x, 0, 1, 4 + [0, 1, 2, 1][x % 4]), Color("6f8f45"))
	img.fill_rect(Rect2i(0, 0, 16, 2), Color("a9b665"))
	img.fill_rect(Rect2i(32, 0, 16, 16), Color("6e3b33"))
	for riga in 4:
		for colonna in range(-1, 3):
			var x := colonna * 8 + (4 if riga % 2 else 0)
			var mattone := Rect2i(32 + x, riga * 4, 7, 3).intersection(Rect2i(32, 0, 16, 16))
			img.fill_rect(mattone, Color("c4704f"))
	return img


## 0 = pieno, 1 = usato.
func _blocco() -> Image:
	var img := _nuova(32, 16)
	for f in 2:
		img.fill_rect(Rect2i(f * 16, 0, 16, 16), COLORI["D"])
		img.fill_rect(Rect2i(f * 16 + 1, 1, 14, 14), COLORI["Y"] if f == 0 else COLORI["B"])
		for angolo: Vector2i in [Vector2i(2, 2), Vector2i(13, 2), Vector2i(2, 13), Vector2i(13, 13)]:
			img.set_pixel(f * 16 + angolo.x, angolo.y, COLORI["D"])
	var segno := ["..DDDD", ".DD..DD", ".....DD", "....DD", "...DD", "...DD", "", "...DD", "...DD"]
	for y in segno.size():
		for x in segno[y].length():
			if segno[y][x] == "D":
				img.set_pixel(4 + x, 4 + y, COLORI["D"])
	return img


func _bandiera() -> Image:
	var img := _nuova(32, 64)
	img.fill_rect(Rect2i(6, 4, 2, 60), COLORI["D"])
	img.fill_rect(Rect2i(5, 1, 4, 4), COLORI["Y"])
	for y in 16:
		img.fill_rect(Rect2i(8, 6 + y, 22 - absi(y - 8) * 2, 1), COLORI["R"])
	return img


## Le onde fanno un numero intero di giri, cosi' l'immagine si ripete senza stacchi.
func _colline(larghezza: int, altezza: int, colore: Color, base: float, onda: float, giri: int) -> Image:
	var img := _nuova(larghezza, altezza)
	for x in larghezza:
		var a := TAU * x / larghezza
		var alto := base + onda * sin(a * giri) + onda * 0.5 * sin(a * (giri * 2 + 1) + 1.0)
		img.fill_rect(Rect2i(x, altezza - int(alto), 1, int(alto)), colore)
	return img


func _nuvole() -> Image:
	var img := _nuova(320, 60)
	for n: Vector2i in [Vector2i(30, 14), Vector2i(140, 30), Vector2i(240, 8)]:
		img.fill_rect(Rect2i(n.x, n.y + 8, 44, 8), COLORI["W"])
		img.fill_rect(Rect2i(n.x + 6, n.y + 4, 30, 6), COLORI["W"])
		img.fill_rect(Rect2i(n.x + 13, n.y, 14, 6), COLORI["W"])
	return img


func _tasto(verso: Vector2) -> Image:
	var img := _nuova(40, 40)
	for y in 40:
		for x in 40:
			var p := Vector2(x - 19.5, y - 19.5)
			if p.length() < 19.5:
				img.set_pixel(x, y, Color(0.14, 0.14, 0.18, 0.45))
			var avanti := p.dot(verso)
			if avanti > -6.0 and avanti < 8.0 and absf(p.dot(verso.orthogonal())) < 8.0 - avanti:
				img.set_pixel(x, y, Color(1, 0.96, 0.88, 0.9))
	return img
