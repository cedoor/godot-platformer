extends Node
## Piccoli suoni fatti dal codice: ogni nota e' [da Hz, a Hz, secondi].

const CAMPIONI := 22050
const NOTE := {
	"salto": [[260.0, 520.0, 0.12]],
	"ghianda": [[880.0, 880.0, 0.05], [1175.0, 1175.0, 0.1]],
	"schiaccia": [[300.0, 90.0, 0.12]],
	"male": [[220.0, 110.0, 0.25]],
	"vittoria": [[523.0, 523.0, 0.12], [659.0, 659.0, 0.12], [784.0, 784.0, 0.12], [1047.0, 1047.0, 0.35]],
}

var _lettori := {}


func _ready() -> void:
	for nome: String in NOTE:
		var lettore := AudioStreamPlayer.new()
		lettore.stream = _crea(NOTE[nome])
		lettore.volume_db = -14.0
		add_child(lettore)
		_lettori[nome] = lettore


func suona(nome: String) -> void:
	_lettori[nome].play()


func _crea(note: Array) -> AudioStreamWAV:
	var dati := PackedByteArray()
	var fase := 0.0
	for nota: Array in note:
		var quanti := int(nota[2] * CAMPIONI)
		for i in quanti:
			var t := float(i) / quanti
			fase += lerpf(nota[0], nota[1], t) / CAMPIONI
			# Onda triangolare, con attacco morbido e coda che sfuma.
			var valore := (absf(fposmod(fase, 1.0) * 4.0 - 2.0) - 1.0) * minf(t * 20.0, 1.0) * (1.0 - t)
			var posto := dati.size()
			dati.resize(posto + 2)
			dati.encode_s16(posto, int(valore * 30000.0))
	var suono := AudioStreamWAV.new()
	suono.format = AudioStreamWAV.FORMAT_16_BITS
	suono.mix_rate = CAMPIONI
	suono.data = dati
	return suono
