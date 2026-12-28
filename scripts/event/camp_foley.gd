extends RefCounted
## Cached, local ambience. Voices live under the event and respect the ambience bus.
static var loop: AudioStreamWAV
var voice: AudioStreamPlayer
var host: Node3D
var played := {}

static func _bed() -> AudioStreamWAV:
	if loop!=null: return loop
	var rng := RandomNumberGenerator.new()
	rng.seed = 1773
	var bytes := PackedByteArray()
	const N := 44100
	bytes.resize(2*N)
	var rumble := 0.0
	var bass := 0.0
	var snap := 0.0
	var decay := 0.0
	var last := 0.0
	for i in N:
		var grain := rng.randf_range(-1.0,1.0)
		rumble = lerpf(rumble,grain,0.114)
		bass = lerpf(bass,rumble,0.042)
		if rng.randf()<0.0025:
			snap = pow(rng.randf(),2.1)*0.65
			decay = rng.randf_range(0.962,0.994)
		snap *= decay
		var v := 0.49*rumble+0.78*bass+0.037*grain+(grain-last*0.46)*snap
		last = grain
		var ramp := minf(1.0,minf(i,N-i)/92.0)
		bytes.encode_s16(2*i,int(31400*ramp*clampf(v,-1,1)))
	loop = AudioStreamWAV.new()
	loop.format = AudioStreamWAV.FORMAT_16_BITS
	loop.mix_rate = 11025
	loop.data = bytes
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = N
	return loop

func _init(parent: Node3D) -> void:
	host = parent
	var director := host.get_node_or_null("/root/SoundDirector")
	if director==null: return
	voice = AudioStreamPlayer.new()
	voice.bus = director.BUS_AMBIENCE
	voice.stream = _bed()
	voice.volume_db = -80.0
	host.add_child(voice)

func cue(key: String, clip: String, db: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,clip,db,pitch)

func advance(age: float, t: float, strength: float) -> void:
	if age>=0.18: cue("stones","stone-step",-22.0,0.78)
	if t>=0.18: cue("grip","creak",-25.0,1.37)
	if t>=0.456: cue("stoke","wood-step",-15.0,0.64)
	if t>=0.934: cue("rest","metal",-22.0,0.93)
	if t>=2.5: cue("ash","paper",-23.0,0.62)
	if voice==null: return
	if strength>0.002 and not voice.playing:
		voice.play()
	voice.volume_db = linear_to_db(maxf(0.0001,0.194*strength))
	if t>=2.4 and strength<=0.002: voice.stop()
