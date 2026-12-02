extends Node
## Autoload "Sound": the sound effects, on the "SFX" audio bus, off when Settings' "Sounds" is off.
## Every button clicks by itself (one with the meta "sound" plays that sound instead, e.g. "back");
## the games call Sound.play("name"). To change a sound, edit SOUNDS. Sources and licences:
## assets/audio/sfx/CREDITS.txt. The notes of Amphion's lyre (pluck) are not files: they are made here.

const SFX_DIR := "res://assets/audio/sfx/"
const VOICES := 8  ## sounds that can overlap

## name -> [file (without .ogg), volume in dB, random pitch variation]
const SOUNDS := {
	"click": ["click_003", -3.0, 0.0],  # a button
	"back": ["back_002", -3.0, 0.0],  # back, close
	"start": ["maximize_006", -2.0, 0.0],  # a game or a round starts
	"toggle": ["toggle_002", -4.0, 0.0],  # a setting switched
	"tick": ["tick_002", -6.0, 0.0],  # the last seconds of a timed round
	"zap": ["sniper", -6.0, 0.05],  # Zeus throws a thunderbolt
	"burst": ["special", -4.0, 0.06],  # the right cloud bursts into sparks
	"oops": ["pick", -9.0, 0.0],  # a wrong cloud wobbles: soft, never a "wrong" buzz
	"whoosh": ["feather", -10.0, 0.05],  # new clouds float in
	"fanfare": ["win", -5.0, 0.0],  # a round is over (a new best, the time is up)
	"drop": ["place", -7.0, 0.08],  # an olive lands in the basket
	"pop": ["pick", -8.0, 0.08],  # an olive taken out of the basket
	"coin": ["special", -6.0, 0.0],  # a coin earned
	"munch": ["crumble_1", -9.0, 0.1],  # the goat eats an olive
}

## The lyre's notes: a pentatonic scale from middle C (C D E G A, then on up), in hertz.
const SCALE := [261.63, 293.66, 329.63, 392.0, 440.0, 523.25, 587.33, 659.25, 783.99, 880.0]
const PLUCK_RATE := 22050
const PLUCK_SECONDS := 1.6

var _voices: Array[AudioStreamPlayer] = []
var _plucks := {}  ## step -> its note, made the first time it is played
var _next := 0
var _streams := {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_voices.append(p)
	get_tree().node_added.connect(_on_node_added)


func play(sound: String) -> void:
	if not App.sounds_on or not SOUNDS.has(sound) or DisplayServer.get_name() == "headless":
		return
	var spec: Array = SOUNDS[sound]
	var stream := _stream(spec[0])
	if stream == null:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = stream
	voice.volume_db = spec[1]
	voice.pitch_scale = 1.0 + _rng.randf_range(-spec[2], spec[2])
	voice.play()


## A note of Amphion's lyre: `step` of SCALE (0 is middle C).
func pluck(step: int) -> void:
	if not App.sounds_on or DisplayServer.get_name() == "headless":
		return
	step = clampi(step, 0, SCALE.size() - 1)
	if not _plucks.has(step):
		_plucks[step] = string_note(SCALE[step])
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = _plucks[step]
	voice.volume_db = -4.0
	voice.pitch_scale = 1.0
	voice.play()


## A plucked string at `freq` hertz (Karplus-Strong: a burst of soft noise, going round a delay as long
## as one wave, each time a little smoothed, rings like a string and fades), 16-bit mono.
static func string_note(freq: float) -> AudioStreamWAV:
	var period := maxi(2, int(round(PLUCK_RATE / freq)))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(freq * 100.0)
	var ring := PackedFloat32Array()
	ring.resize(period)
	var last := 0.0
	var mean := 0.0
	for k in period:  # (smoothed noise: a softer, rounder pluck, like gut strings)
		last = 0.5 * last + 0.5 * rng.randf_range(-1.0, 1.0)
		ring[k] = last
		mean += last / period
	for k in period:  # (no offset: the string swings round zero, with no thump)
		ring[k] -= mean
	var n := int(PLUCK_RATE * PLUCK_SECONDS)
	var data := PackedByteArray()
	data.resize(n * 2)
	var at := 0
	for k in n:
		var now := ring[at]
		var after := ring[(at + 1) % period]
		ring[at] = 0.497 * (now + after)
		at = (at + 1) % period
		var fade := minf(1.0, float(n - k) / (PLUCK_RATE * 0.3))  # (no click at the end)
		data.encode_s16(k * 2, int(clampf(now * fade, -1.0, 1.0) * 20000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = PLUCK_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _stream(file: String) -> AudioStream:
	if not _streams.has(file):
		var path := SFX_DIR + file + ".ogg"
		_streams[file] = load(path) if ResourceLoader.exists(path) else null
	return _streams[file]


## Every button (and switch) sounds when it is pressed.
func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.is_in_group("silent"):
		var b := node as BaseButton
		b.pressed.connect(func() -> void:
			play(b.get_meta("sound", "toggle" if b is CheckButton else "click")))
