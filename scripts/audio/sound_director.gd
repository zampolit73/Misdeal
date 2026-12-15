extends Node

# Audio 1: quiet independent UI/Combat/Ambience buses.
# D369: subtle environment roomtones, never background music.
# The old D374 loops remain in the explicit audition. Battle owns its V2 bed.
const DEBUG_AUDIO_PROBE := preload("res://scripts/dev/d377_live_audio_probe.gd")
const BUS_UI := "UI"
const CARD_TOUCH := preload("res://scripts/table/table_audio.gd")
const BUS_COMBAT := "Combat"
const BUS_AMBIENCE := "Ambience"
const SILENCE_DB := -60.0
const ACT1_AUDIO := "res://assets/audio/act1/"
const AMBIENCE_VOICE_DB := -2.0
const LOCATION_PATHS := {
	"castle": "res://assets/audio/ambience/d369_castle_roomtone.wav",
	"courtyard": "res://assets/audio/ambience/d369_courtyard_roomtone.wav",
	"ossuary": "res://assets/audio/ambience/d369_ossuary_roomtone.wav",
}
const OUTDOOR_ARENAS := [
	"graveyard", "gallows", "grave_crossfire", "firing_square",
	"black_lantern_road", "black_crossing", "act2_golden_harvest",
]
const OSSUARY_ARENAS := [
	"crypt", "ossuary", "warden", "bone_crush", "bone_swarm",
	"bone_ritual", "defiled_laboratory",
]

var _ambience_players: Array[AudioStreamPlayer] = []
var _ambience_slot := 0
var _transition: Tween
var _ambience_streams: Dictionary = {}
var _current_location := "silence"
var _location_ambience_enabled := false
var _act1_streams: Dictionary = {}
var _feedback: AudioStreamPlayer
var _card_touch: AudioStreamPlayer
var _card_touch_streams: Array[AudioStreamWAV] = []
var _exit_requested := false
var _last_touch_playback: WeakRef
var _last_card_touch_ms := -100000


func _ready() -> void:
	for slot in range(2):
		var player := AudioStreamPlayer.new()
		player.name = "Ambience%d" % slot
		player.bus = BUS_AMBIENCE
		player.volume_db = SILENCE_DB
		add_child(player)
		_ambience_players.append(player)
	# Developer-visible only on request; overlay remains hidden in normal F5.
	# Never ship a diagnostic UI in release builds or alter normal mixer levels.
	if OS.is_debug_build() and get_path() == NodePath("/root/SoundDirector"):
		var probe := DEBUG_AUDIO_PROBE.new()
		probe.name = "D377AudioProbe"
		add_child(probe)


func act1_sample(cue: String) -> AudioStream:
	if not _act1_streams.has(cue):
		_act1_streams[cue] = load(ACT1_AUDIO + cue + ".ogg") as AudioStream
	return _act1_streams[cue]


func play_feedback(cue: String, pitch: float = 1.0) -> void:
	if _feedback == null:
		_feedback = AudioStreamPlayer.new()
		_feedback.bus = BUS_UI
		add_child(_feedback)
	_feedback.stream = act1_sample(cue)
	_feedback.volume_db = -19.0
	_feedback.pitch_scale = pitch
	_feedback.play()


# One quiet shared tactile voice, separate from outcome feedback.
func play_card_touch(landing: bool) -> void:
	var now := Time.get_ticks_msec()
	if _exit_requested or now - _last_card_touch_ms < 150:
		return
	_last_card_touch_ms = now
	if _card_touch == null:
		_card_touch = AudioStreamPlayer.new()
		_card_touch.bus = BUS_UI
		_card_touch.volume_db = -22.0
		add_child(_card_touch)
		_card_touch_streams = [CARD_TOUCH.make_card_touch(false), CARD_TOUCH.make_card_touch(true)]
	_card_touch.stop()
	_card_touch.stream = _card_touch_streams[1 if landing else 0]
	_card_touch.play()
	# The player may detach a short cue before the mixer releases it.
	if _card_touch.has_stream_playback():
		_last_touch_playback = weakref(_card_touch.get_stream_playback())


func play_event_result(previous_gold: int, previous_hp: float, previous_relics: int) -> void:
	if RunState.artifact_ids.size() > previous_relics:
		play_feedback("metal", 1.23)
	elif RunState.gold < previous_gold:
		play_feedback("coins", 0.78)
	elif RunState.party_hp_bonus - RunState.get_total_rescue_scar_hp_penalty() < previous_hp:
		play_feedback("cloth-hit", 0.83)
	elif RunState.gold > previous_gold:
		play_feedback("coins", 1.13)
	else:
		play_feedback("paper", 0.88)


func play_scene_cue(owner: Node, cue: String, gain_db: float, pitch: float = 1.0,
		ambient_seconds: float = 0.0) -> void:
	var stream := act1_sample(cue)
	if stream == null:
		return
	var voice := AudioStreamPlayer.new()
	voice.bus = BUS_AMBIENCE
	voice.stream = stream
	voice.pitch_scale = pitch
	voice.volume_db = SILENCE_DB if ambient_seconds > 0.0 else gain_db
	voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	owner.add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()
	if ambient_seconds > 0.0:
		var fade := voice.create_tween()
		fade.tween_property(voice, "volume_db", gain_db, 1.0)
		fade.tween_interval(maxf(0.0, ambient_seconds - 2.6))
		fade.tween_property(voice, "volume_db", SILENCE_DB, 1.6)
		fade.tween_callback(voice.queue_free)


func start_arena_ambience(owner: Node, arena_id: String) -> AudioStreamPlayer:
	var location := location_for_arena(arena_id)
	var stream: AudioStream
	var level := -29.0
	if location == "ossuary":
		var cave_source := act1_sample("dungeon") as AudioStreamOggVorbis
		if cave_source == null:
			return null
		var cave := cave_source.duplicate() as AudioStreamOggVorbis
		cave.loop = true
		stream = cave
		level = -33.0
	else:
		var file := "courtyard" if location == "courtyard" else "hall"
		var room_source := load("res://assets/audio/combat/v2/arena-" + file + ".wav") as AudioStreamWAV
		if room_source == null:
			return null
		var room := room_source.duplicate() as AudioStreamWAV
		room.loop_end = roundi(room.get_length() * room.mix_rate)
		room.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream = room
	var voice := AudioStreamPlayer.new()
	voice.name = "ArenaAmbienceV2"
	voice.bus = BUS_AMBIENCE
	voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	voice.stream = stream
	voice.volume_db = SILENCE_DB
	owner.add_child(voice)
	voice.play()
	var fade := voice.create_tween()
	voice.set_meta("arena_fade_in", fade)
	fade.tween_property(voice, "volume_db", level, 1.7)
	return voice


func stop_arena_ambience(voice: AudioStreamPlayer) -> void:
	if not is_instance_valid(voice):
		return
	var fade_in := voice.get_meta("arena_fade_in") as Tween
	if fade_in.is_valid():
		fade_in.kill()
	voice.remove_meta("arena_fade_in")
	var fade_out := voice.create_tween()
	fade_out.tween_property(voice, "volume_db", SILENCE_DB, 0.75)
	fade_out.tween_callback(voice.queue_free)


func set_channel_volume(bus_name: String, linear: float) -> void:
	if bus_name not in [BUS_UI, BUS_COMBAT, BUS_AMBIENCE]:
		push_warning("SoundDirector: unknown audio bus " + bus_name)
		return
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		push_warning("SoundDirector: missing audio bus " + bus_name)
		return
	var amount := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, amount <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(amount, 0.001)))


func get_channel_volume(bus_name: String) -> float:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0 or AudioServer.is_bus_mute(idx):
		return 0.0
	return clampf(db_to_linear(AudioServer.get_bus_volume_db(idx)), 0.0, 1.0)


func is_location_ambience_enabled() -> bool:
	return _location_ambience_enabled


func set_location_ambience_enabled(enabled: bool) -> void:
	# An explicit opt-in is reserved for isolated QA audition scenes, not F5.
	# Disabling cuts both crossfade voices and prevents a cached location
	# from restarting when Table/Battle/SceneTransition request it again.
	if _location_ambience_enabled == enabled:
		return
	_location_ambience_enabled = enabled
	if not enabled:
		_current_location = "silence"
		transition_ambience(null, 0.12)


static func location_for_arena(arena_id: String) -> String:
	if arena_id in OUTDOOR_ARENAS:
		return "courtyard"
	if arena_id in OSSUARY_ARENAS:
		return "ossuary"
	return "castle"


func get_current_location() -> String:
	return _current_location


func set_location(location_id: String, fade_seconds: float = 1.6) -> void:
	if not _location_ambience_enabled and location_id != "silence":
		return # D374: never play ambient loops automatically during the game.
	# Reopen a location if the old source was stopped by a prior preview.
	if location_id == _current_location:
		if location_id == "silence":
			return
		if _ambience_players.size() == 2 and _ambience_players[_ambience_slot].playing:
			return
	if location_id == "silence":
		_current_location = "silence"
		transition_ambience(null, fade_seconds)
		return
	if not LOCATION_PATHS.has(location_id):
		push_warning("SoundDirector: unknown ambience " + location_id)
		return

	var stream := _get_ambience_stream(location_id)
	if stream == null:
		# Failed asset imports should not silence the entire audio bus.
		push_warning("SoundDirector: missing ambience for " + location_id)
		return
	_current_location = location_id
	transition_ambience(stream, fade_seconds)


func get_ambience_debug_info() -> Dictionary:
	# Dev-only diagnostic readout; never changes the mix or gameplay.
	var idx := AudioServer.get_bus_index(BUS_AMBIENCE)
	var players: Array[Dictionary] = []
	var loaded := false
	for player in _ambience_players:
		var has_stream := player.stream != null
		loaded = loaded or has_stream
		players.append({
			"playing": player.playing,
			"gain_db": player.volume_db,
			"position_s": player.get_playback_position() if player.playing else 0.0,
			"stream_loaded": has_stream,
			"bus": String(player.bus),
		})
	return {
		"location": _current_location,
		"enabled": _location_ambience_enabled,
		"bus_exists": idx >= 0,
		"bus_db": AudioServer.get_bus_volume_db(idx) if idx >= 0 else -80.0,
		"bus_muted": AudioServer.is_bus_mute(idx) if idx >= 0 else true,
		"stream_loaded": loaded,
		"players": players,
	}


func _get_ambience_stream(location_id: String) -> AudioStreamWAV:
	if _ambience_streams.has(location_id):
		return _ambience_streams[location_id] as AudioStreamWAV
	var path: String = LOCATION_PATHS.get(location_id, "")
	# The authored WAV is exactly eight seconds; use Godot's imported stream.
	# Its source RIFF length is verified by GUT before shipping.
	var stream := load(path) as AudioStreamWAV
	if stream == null:
		return null
	stream.loop_begin = 0
	stream.loop_end = maxi(1, int(round(stream.get_length() * float(stream.mix_rate))))
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_ambience_streams[location_id] = stream
	return stream


func transition_ambience(stream: AudioStream, fade_seconds: float = 1.6) -> void:
	if _ambience_players.size() != 2:
		return
	if _transition != null and _transition.is_valid():
		_transition.kill()

	var duration := maxf(0.05, fade_seconds)
	_transition = create_tween()
	_transition.set_parallel(true)
	if stream == null:
		# Fade any partially crossfaded voices too, not just the current slot.
		for player in _ambience_players:
			_transition.tween_property(player, "volume_db", SILENCE_DB, duration)
		_transition.chain().tween_callback(_stop_ambience_voices)
		return

	var outgoing := _ambience_players[_ambience_slot]
	var incoming_slot := 1 - _ambience_slot
	var incoming := _ambience_players[incoming_slot]
	incoming.stop()
	incoming.stream = stream
	incoming.volume_db = SILENCE_DB
	incoming.play()
	_transition.tween_property(outgoing, "volume_db", SILENCE_DB, duration)
	_transition.tween_property(incoming, "volume_db", AMBIENCE_VOICE_DB, duration)
	_transition.chain().tween_callback(outgoing.stop)
	_ambience_slot = incoming_slot


func _stop_ambience_voices() -> void:
	for player in _ambience_players:
		player.stop()


# A paused oak deal or the last menu card touch can outlive the quit
# signal. Wait only for active mixer references, with a bounded deadline.
func release_for_exit(extra: Array[AudioStreamPlayer] = []) -> void:
	# Button release and focus callbacks may still run during shutdown.
	_exit_requested = true
	var voices: Array[AudioStreamPlayer] = [_card_touch, _feedback]
	voices.append_array(extra)
	voices.append_array(_ambience_players)
	var pending: Array[WeakRef] = []
	if _last_touch_playback != null:
		pending.append(_last_touch_playback)
	for voice in voices:
		if not is_instance_valid(voice):
			continue
		if voice.has_stream_playback():
			pending.append(weakref(voice.get_stream_playback()))
		voice.stop()
		voice.stream = null
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 180 and pending.any(func(ref: WeakRef) -> bool: return ref.get_ref() != null):
		await get_tree().process_frame
