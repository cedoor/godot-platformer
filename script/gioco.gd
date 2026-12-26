extends Node2D
## Costruisce il livello da un file di testo e tiene il conto di ghiande e cuori.
##
## # terra   = mattoni   ? blocco con ghianda   o ghianda   s lumaca
## P partenza   C punto di ritorno dopo una caduta (invisibile)   F bandiera

const LATO := 16
const PRATO := Vector2i(0, 0)
const TERRA := Vector2i(1, 0)
const MATTONI := Vector2i(2, 0)
const GHIANDA := preload("res://scene/ghianda.tscn")
const LUMACA := preload("res://scene/lumaca.tscn")
const BLOCCO := preload("res://scene/blocco.tscn")
const BANDIERA := preload("res://scene/bandiera.tscn")

@export_file("*.txt") var livello := "res://livelli/livello1.txt"

var ghiande := 0
var ghiande_totali := 0
var finito := false
var larghezza := 0.0
var altezza := 0.0
var _ritorni: Array[Vector2] = []
var _tempo := 0.0
var _puo_ripartire := false

@onready var _mappa: TileMapLayer = $Mappa
@onready var _cose: Node2D = $Cose
@onready var _riccio: CharacterBody2D = $Riccio
@onready var _suoni: Node = $Suoni
@onready var _conto: Label = $Schermo/Conto
@onready var _messaggio: Label = $Schermo/Messaggio
@onready var _cuori: TextureRect = $Schermo/Cuori


func _ready() -> void:
	_costruisci(FileAccess.get_file_as_string(livello).strip_edges().split("\n"))
	_riccio.saltato.connect(_suoni.suona.bind("salto"))
	_riccio.ferito.connect(_su_ferito)
	_riccio.finiti_i_cuori.connect(_su_finiti_i_cuori)
	_aggiorna_conto()


func _physics_process(delta: float) -> void:
	if finito:
		if _puo_ripartire and Input.is_action_just_pressed("salta"):
			get_tree().reload_current_scene()
		return
	_tempo += delta
	_riccio.position.x = clampf(_riccio.position.x, 6.0, larghezza - 6.0)
	if _riccio.position.y > altezza + 40.0:
		_riccio.caduto(_ritorno())


func _costruisci(righe: PackedStringArray) -> void:
	larghezza = righe[0].length() * LATO
	altezza = righe.size() * LATO
	for y in righe.size():
		for x in righe[y].length():
			var cella := Vector2i(x, y)
			# Il punto in basso al centro della cella: li' stanno i piedi.
			var piedi := Vector2(x * LATO + LATO / 2.0, (y + 1) * LATO)
			match righe[y][x]:
				"#":
					var coperta := y > 0 and righe[y - 1][x] == "#"
					_mappa.set_cell(cella, 0, TERRA if coperta else PRATO)
				"=":
					_mappa.set_cell(cella, 0, MATTONI)
				"?":
					_aggiungi(BLOCCO, piedi).aperto.connect(_su_ghianda)
					ghiande_totali += 1
				"o":
					_aggiungi(GHIANDA, piedi).presa.connect(_su_ghianda)
					ghiande_totali += 1
				"s":
					_aggiungi(LUMACA, piedi).schiacciata.connect(_suoni.suona.bind("schiaccia"))
				"F":
					_aggiungi(BANDIERA, piedi).body_entered.connect(_su_bandiera)
				"P":
					_riccio.position = piedi
					_ritorni.append(piedi)
				"C":
					_ritorni.append(piedi)
	$Riccio/Camera.limit_right = int(larghezza)


func _aggiungi(scena: PackedScene, dove: Vector2) -> Node2D:
	var cosa: Node2D = scena.instantiate()
	cosa.position = dove
	_cose.add_child(cosa)
	return cosa


## L'ultimo punto di ritorno gia' superato.
func _ritorno() -> Vector2:
	var scelto := Vector2.INF
	for punto in _ritorni:
		if scelto == Vector2.INF or (punto.x <= _riccio.position.x and punto.x > scelto.x):
			scelto = punto
	return scelto


func _su_ghianda() -> void:
	ghiande += 1
	_suoni.suona("ghianda")
	_aggiorna_conto()


func _su_ferito(cuori: int) -> void:
	_suoni.suona("male")
	_cuori.visible = cuori > 0
	_cuori.size.x = 8.0 * cuori


func _su_finiti_i_cuori() -> void:
	_fine("Riproviamo?")


func _su_bandiera(_corpo: Node2D) -> void:
	if finito:
		return
	_suoni.suona("vittoria")
	_fine("Arrivato!\n%d ghiande su %d in %d secondi" % [ghiande, ghiande_totali, int(_tempo)])


func _fine(testo: String) -> void:
	finito = true
	_riccio.fermo = true
	_messaggio.text = testo + "\nSalta per ricominciare"
	_messaggio.show()
	# Una pausa breve, per non ripartire con un salto gia' in corso.
	await get_tree().create_timer(0.8).timeout
	_puo_ripartire = true


func _aggiorna_conto() -> void:
	_conto.text = "Ghiande %d/%d" % [ghiande, ghiande_totali]
