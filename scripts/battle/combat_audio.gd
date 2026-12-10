extends Node

# Opt-in diagnostic observer; no output or allocation in ordinary play.
signal diagnostic_cue(event_name: String, role: String, family: String, disposition: String, voice_index: int, displaced_priority: int)
# Opt-in recorder diagnostics; never allocated unless observed.
signal diagnostic_recording_clock(event_name: String, role: String, family: String, sample: Dictionary)

const VOICE_COUNT := 6
const PALETTE := "res://assets/audio/combat/v2/"
const HOTFIX_PALETTE := "res://assets/audio/combat/hotfix/"
const STEP_VARIANTS := ["footstep_run_01.ogg", "footstep_run_02.ogg", "footstep_run_03.ogg", "footstep_run_04.ogg"]
const ARCHERY_STREAMS := {
	"attack_ranged": "bow-release-a.wav",
	"bow_b": "bow-release-b.wav",
	"hit_arrow": "arrow-impact.wav",
}
const RANGED_ROLES := ["ranger", "bone_archer", "lantern_archer", "road_deserter_crossbow", "road_scout"]
const MAGIC_ROLES := ["mage", "grave_bellkeeper", "funeral_priest", "plague_alchemist",
	"ash_scrivener", "threadbare_puppeteer", "mute_magistrate"]

# Filename, minimum interval in ms, priority, gain relative to the scene mix.
const CUES := {
	"attack_melee": ["blade", 105, 2, -7.0],
	"attack_ranged": ["", 155, 2, -8.0],
	"attack_magic": ["spell", 145, 2, -8.0],
	# Clay pot burst reuses the existing compact impact; never a bow release.
	"attack_firepot": ["spell-hit", 190, 2, -10.0],
	"strong_magic": ["spell-heavy", 250, 4, -5.0],
	"enemy_attack": ["skeleton-swing", 155, 2, -12.0],
	"creature_attack": ["spell-hit", 195, 2, -11.0],
	# The candidate stream is supplied only by the explicit native QA recorder.
	"hound_attack": ["", 155, 2, -12.0],
	"enemy_step": ["", 135, 1, -21.0],
	"enemy_hit": ["bone-hit", 175, 3, -9.0],
	"hit": ["body-hit", 175, 3, -10.0],
	"hit_armor": ["armor-hit", 175, 3, -8.0],
	"hit_cloth": ["body-hit", 175, 3, -10.0],
	"hit_arrow": ["", 175, 3, -11.0],
	"hit_magic": ["spell-hit", 160, 3, -8.0],
	"enemy_death": ["bone-break", 245, 4, -6.0],
	"death": ["body-fall", 245, 4, -6.0],
	"death_armor": ["armor-fall", 245, 4, -6.0],
	"death_cloth": ["body-fall", 245, 4, -6.0],
	"heal": ["rite", 420, 5, -9.0],
	"last_rite": ["rite", 650, 5, -5.0],
	"whistle": ["whistle", 950, 5, -8.0],
	"boss_entrance": ["warden-entry", 850, 6, -4.0],
	"boss_attack": ["warden-strike", 235, 4, -5.0],
	"boss": ["warden-phase", 750, 6, -4.0],
	"boss_death": ["warden-fall", 850, 6, -4.0],
	# Gart is human, not a second skeletal Warden. Reuse known material
	# cues from the existing palette; no new recording or ambient loop.
	"gart_attack": ["blade", 235, 4, -6.0],
	"gart_phase": ["engage", 750, 6, -6.0],
	"gart_death": ["body-fall", 850, 6, -6.0],
	"order": ["command", 105, 1, -12.0],
	"start": ["engage", 850, 4, -9.0],
	"victory": ["victory", 850, 5, -8.0],
	"defeat": ["defeat", 850, 5, -8.0],
}

@export var output_volume_db: float = -10.0

var _streams: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _voice_priorities: Array[int] = []
var _voice_started_ms: Array[int] = []
var _voice_index := 0
var _ranged_accepted := 0
var _step_variant := 0
var _steps: Array[AudioStream] = []
var _last_played_ms: Dictionary = {}
var _pitch_rng := RandomNumberGenerator.new()
var _qa_recording_clock_fps := 0
var _qa_hound_vocal := false


func _ready() -> void:
	add_to_group("combat_audio")
	_pitch_rng.seed = 0x5A17C0DE
	for family: String in CUES:
		var filename := String(CUES[family][0])
		if not filename.is_empty():
			_streams[family] = load(PALETTE + filename + ".wav") as AudioStream
	for key: String in ARCHERY_STREAMS:
		_streams[key] = load(HOTFIX_PALETTE + String(ARCHERY_STREAMS[key])) as AudioStream
	for filename: String in STEP_VARIANTS:
		_steps.append(load(HOTFIX_PALETTE + filename) as AudioStream)
	for index in range(VOICE_COUNT):
		var voice := AudioStreamPlayer.new()
		voice.bus = "Combat"
		add_child(voice)
		_voices.append(voice)
		_voice_priorities.append(0)
		_voice_started_ms.append(0)


# Only an explicit 60 Hz native Movie Maker recorder may select frame time.
# Refuse a late clock-domain switch or regular F5/headless invocation.
func enable_qa_recording_clock(fps: int) -> bool:
	if fps != 60 or _qa_recording_clock_fps != 0 or not _last_played_ms.is_empty():
		return false
	if Engine.get_write_movie_path().is_empty() or DisplayServer.get_name() == "headless":
		return false
	if not is_inside_tree() or not is_equal_approx(get_process_delta_time(), 1.0 / float(fps)):
		return false
	_qa_recording_clock_fps = fps
	return true


func get_qa_recording_clock_fps() -> int:
	return _qa_recording_clock_fps


# No new sound in normal play, and no file/network lookup in the game.
# Only the explicit fixed-clock native QA recorder can supply a reviewed stream.
func enable_qa_hound_vocal(stream: AudioStream) -> bool:
	if _qa_recording_clock_fps != 60 or _qa_hound_vocal or not _last_played_ms.is_empty() or stream == null:
		return false
	if stream.get_length() <= 0.0 or stream.get_length() > 0.8:
		return false
	_streams["hound_attack"] = stream
	_qa_hound_vocal = true
	return true


static func _hound_vocal_family(family: String, profile: String, enabled: bool) -> String:
	if enabled and profile == "kennels_hound" and family == "enemy_attack":
		return "hound_attack"
	return family


func play_event(event_name: String, role: String = "", profile: String = "") -> void:
	var family := _get_attack_stream_key(role) if event_name == "attack" else event_name
	family = _hound_vocal_family(family, profile, _qa_hound_vocal)
	if not CUES.has(family):
		_trace_cue(event_name, role, family, "unknown")
		return
	var settings: Array = CUES[family]
	var wall_ms := Time.get_ticks_msec()
	var now := wall_ms
	if _qa_recording_clock_fps > 0:
		now = floori(float(Engine.get_process_frames()) * 1000.0 / float(_qa_recording_clock_fps))
	var previous := int(_last_played_ms.get(family, -100000))
	var minimum := int(settings[1])
	var throttled := now - previous < minimum
	if diagnostic_recording_clock.has_connections():
		diagnostic_recording_clock.emit(event_name, role, family, {
			"wall_ms":wall_ms,"clock_ms":now,"previous_ms":previous,
			"minimum_ms":minimum,"elapsed_ms":now-previous,
			"throttled":throttled,"fps":_qa_recording_clock_fps})
	if throttled:
		_trace_cue(event_name, role, family, "throttled")
		return
	var key := "bow_b" if family == "attack_ranged" and _ranged_accepted % 2 == 1 else family
	var stream := _steps[_step_variant] if family == "enemy_step" else _streams.get(key) as AudioStream
	if stream == null:
		_trace_cue(event_name, role, family, "missing_stream")
		return
	var priority := int(settings[2])
	var chosen := _choose_voice(priority)
	if chosen < 0:
		_trace_cue(event_name, role, family, "no_voice")
		return
	var voice := _voices[chosen]
	var displaced_priority := _voice_priorities[chosen] if voice.playing else 0
	voice.stop()
	voice.stream = stream
	voice.volume_db = output_volume_db + float(settings[3])
	voice.pitch_scale = _get_pitch_scale(family, role)
	voice.play()
	_voice_started_ms[chosen] = now
	_voice_priorities[chosen] = priority
	_voice_index = (chosen + 1) % _voices.size()
	_last_played_ms[family] = now
	if family == "attack_ranged":
		_ranged_accepted += 1
	elif family == "enemy_step":
		_step_variant = (_step_variant + 1) % _steps.size()
	_trace_cue(event_name, role, family, "played", chosen, displaced_priority)


func _trace_cue(event_name: String, role: String, family: String, disposition: String, chosen: int = -1, displaced_priority: int = 0) -> void:
	if diagnostic_cue.has_connections():
		diagnostic_cue.emit(event_name, role, family, disposition, chosen, displaced_priority)


func _choose_voice(incoming_priority: int) -> int:
	for offset in range(_voices.size()):
		var index := (_voice_index + offset) % _voices.size()
		if not _voices[index].playing:
			return index
	# When the six voices are full, always steal the LOWEST eligible
	# priority first. Age is only a tie-breaker within that priority.
	# An old boss/phase tail must not be stolen while a newer step plays.
	var oldest := 9223372036854775807
	var lowest_priority := incoming_priority + 1
	var candidate := -1
	for index in range(_voices.size()):
		var playing_priority := _voice_priorities[index]
		if playing_priority > incoming_priority:
			continue
		if playing_priority < lowest_priority or (playing_priority == lowest_priority and _voice_started_ms[index] < oldest):
			lowest_priority = playing_priority
			oldest = _voice_started_ms[index]
			candidate = index
	return candidate


func _get_attack_stream_key(role: String) -> String:
	if role == "road_firepot":
		return "attack_firepot"
	if role in RANGED_ROLES:
		return "attack_ranged"
	if role in MAGIC_ROLES:
		return "attack_magic"
	return "attack_melee"


func _get_pitch_scale(family: String, role: String) -> float:
	if family == "enemy_step":
		return 1.0
	if family in ["heal", "last_rite", "whistle", "boss_entrance", "boss", "boss_death", "gart_phase", "gart_death"]:
		return 1.0
	var base := 1.0
	if family == "death_cloth" and role == "mage":
		base = 0.90
	elif family in ["creature_attack", "gart_attack"]:
		base = 0.86
	return base * _pitch_rng.randf_range(0.96, 1.04)

