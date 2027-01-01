extends RefCounted
## Local movement Foley. A held lean, a new scene or a muted bus stays quiet.

const RATE := 16000
const BUS := &"Ambience"
const REARM := 0.36
const LOAD := 0.68

var clip: AudioStreamWAV
var gain_db := -14.0
var _road := false
var _armed := false
var _cooldown := 0.0

func advance(host: Node3D, travel: float, delta: float, road: bool) -> bool:
	_cooldown = maxf(0.0, _cooldown - maxf(delta, 0.0))
	if travel <= REARM:
		_armed = true
	if not _armed or travel < LOAD:
		return false
	_armed = false
	if _cooldown > 0.0 or not host.is_inside_tree() or not host.is_visible_in_tree() or host.get_tree().paused:
		return false
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0 or AudioServer.is_bus_mute(bus) or AudioServer.is_bus_mute(0):
		return false
	if clip == null or _road != road:
		clip = _render(road)
		_road = road
	var voice := AudioStreamPlayer.new()
	voice.name = "KeeperCreak"
	voice.bus = BUS
	voice.volume_db = gain_db
	voice.stream = clip
	voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	host.add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()
	_cooldown = 5.5
	return voice.playing


# Two uneven stick-slip bursts excite a heavy stile and a shorter crossbar.
# The travelling frame is drier and higher pitched. No use of the run RNG.
static func _render(road: bool) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71383 if road else 49267
	var scale := 1.17 if road else 1.0
	var a := 1.979 * cos(TAU * 214.0 * scale / RATE)
	var b := 1.956 * cos(TAU * 521.0 * scale / RATE)
	var c := 1.907 * cos(TAU * 1154.0 * scale / RATE)
	var a1 := 0.0
	var a2 := 0.0
	var b1 := 0.0
	var b2 := 0.0
	var c1 := 0.0
	var c2 := 0.0
	var phase := 0.0
	var slip := 0.0
	var jitter := 0.0
	var pcm := PackedByteArray()
	var sample_count := roundi(RATE * 0.35 / scale)
	pcm.resize(2 * sample_count)
	for i in sample_count:
		var t := i * scale / RATE
		var envelope := smoothstep(0.0, 0.014, t) * (1.0 - smoothstep(0.092, 0.201, t))
		envelope += 0.54 * smoothstep(0.166, 0.191, t) * (1.0 - smoothstep(0.198, 0.291, t))
		var noise := rng.randf_range(-1.0, 1.0)
		phase += (138.0 + 42.0 * sin(29.0 * t) - 232.0 * t + jitter) * scale / RATE
		if phase >= 1.0:
			phase -= 1.0
			jitter = noise * 22.0
			slip = rng.randf_range(0.37, 1.0)
		else:
			slip *= 0.38
		var force := (slip + 0.05 * noise) * envelope
		var stile := a * a1 - 0.97911 * a2 + force
		var rail := b * b1 - 0.95648 * b2 + force
		var edge := c * c1 - 0.90916 * c2 + force
		var sample := (stile - a1) * 0.39 + (rail - b1) * 0.32 + (edge - c1) * 0.15
		a2 = a1
		a1 = stile
		b2 = b1
		b1 = rail
		c2 = c1
		c1 = edge
		pcm.encode_s16(i * 2, roundi(clampf(sample * 0.62, -1.0, 1.0) * 32760.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = pcm
	return stream
