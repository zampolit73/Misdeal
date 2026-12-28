extends RefCounted
## All voices are owned by the event, including quick exits.
var played := {}
static var splash: AudioStreamWAV

static func _water() -> AudioStreamWAV:
	if splash!=null: return splash
	var rng := RandomNumberGenerator.new()
	rng.seed = 1305
	var samples := PackedByteArray()
	samples.resize(22050)
	var prev := 0.0
	for i in 11025:
		var t := float(i)/22050.0
		var noise := rng.randf_range(-1.0,1.0)
		var v := (noise-prev)*0.145*exp(-17.0*t)
		prev = noise
		v += 0.45*sin(TAU*(122.0*t+280.0*t*t))*exp(-26.0*t)
		for j in 4:
			var u := maxf(0.0,t-0.044-j*0.068)
			v += 0.22*sin(TAU*(u*(416+139*j)+1150.0*u*u))*exp(-36*u)
		samples.encode_s16(2*i,int(clampf(v,-1,1)*32000.0))
	splash = AudioStreamWAV.new()
	splash.format = AudioStreamWAV.FORMAT_16_BITS
	splash.mix_rate = 22050
	splash.data = samples
	return splash

func _cue(owner: Node, key: String, sample: String, gain: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = [sample,gain,pitch]
	var director := owner.get_node_or_null("/root/SoundDirector")
	if director==null: return
	if sample!="water":
		director.play_scene_cue(owner,sample,gain,pitch)
		return
	var voice := AudioStreamPlayer.new()
	voice.stream = _water()
	voice.bus = director.BUS_AMBIENCE
	voice.pitch_scale = pitch
	voice.volume_db = gain
	owner.add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()

func advance(owner: Node, age: float, after: float, choice: int, impact: float) -> void:
	if age>=0.08: _cue(owner,"ash","paper",-20.0,0.52)
	if age>=0.71: _cue(owner,"seat","stone-step",-15.0,0.71)
	if after>=0.03: _cue(owner,"axle","creak",-23.0,1.13)
	if choice==2 and after>=0.41: _cue(owner,"empty","warden-bell",-26.0,0.62)
	if impact>=0.0:
		if choice==0:
			_cue(owner,"pulse","cloth-hit",-14.0,0.58)
			if after-impact>0.24: _cue(owner,"echo","cloth-hit",-18.0,0.64)
		elif choice==1:
			_cue(owner,"drop","water",-11.0,1.0)
			_cue(owner,"ring","metal",-24.0,1.32)
	if after>=2.54: _cue(owner,"withdraw","paper",-21.0,0.68)
