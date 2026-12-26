extends Node
## Small sounds made in code: each note is [from Hz, to Hz, seconds].

const SAMPLE_RATE := 22050
const NOTES := {
	"jump": [[260.0, 520.0, 0.12]],
	"acorn": [[880.0, 880.0, 0.05], [1175.0, 1175.0, 0.1]],
	"squash": [[300.0, 90.0, 0.12]],
	"hurt": [[220.0, 110.0, 0.25]],
	"win": [[523.0, 523.0, 0.12], [659.0, 659.0, 0.12], [784.0, 784.0, 0.12], [1047.0, 1047.0, 0.35]],
}

var _players := {}


func _ready() -> void:
	for sound: String in NOTES:
		var player := AudioStreamPlayer.new()
		player.stream = _build(NOTES[sound])
		player.volume_db = -14.0
		add_child(player)
		_players[sound] = player


func play(sound: String) -> void:
	_players[sound].play()


func _build(notes: Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	var phase := 0.0
	for note: Array in notes:
		var count := int(note[2] * SAMPLE_RATE)
		for i in count:
			var t := float(i) / count
			phase += lerpf(note[0], note[1], t) / SAMPLE_RATE
			# Triangle wave with a soft attack and a fading tail.
			var value := (absf(fposmod(phase, 1.0) * 4.0 - 2.0) - 1.0) * minf(t * 20.0, 1.0) * (1.0 - t)
			var offset := data.size()
			data.resize(offset + 2)
			data.encode_s16(offset, int(value * 30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = data
	return stream
