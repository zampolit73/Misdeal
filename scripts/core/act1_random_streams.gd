extends RefCounted
## An opt-in, versioned Act I replay candidate. Legacy live/QA paths retain
## their original global RNG until the replay and campaign gates are accepted.
const VERSION := 1
const STREAMS := ["campaign", "reward", "combat", "cosmetic"]
var streams: Dictionary = {}
var run_seed := 0
var trace := OS.get_environment("MISDEAL_TRACE_RNG") == "1"

func enabled() -> bool:
	return not streams.is_empty()

func configure(value: int) -> void:
	run_seed = value
	streams.clear()
	for i in range(STREAMS.size()):
		var rng := RandomNumberGenerator.new()
		rng.seed = value + i * 1000003
		streams[STREAMS[i]] = rng

func receipt() -> Dictionary:
	if not enabled():
		return {}
	var states := {}
	for key in STREAMS:
		states[key] = streams[key].state
	return {"version":VERSION, "seed":run_seed, "states":states}

func valid(data: Variant) -> bool:
	if not data is Dictionary or data.size()!=3 or data.get("version")!=VERSION or not data.get("seed") is int or not data.get("states") is Dictionary:
		return false
	if data.states.size()!=STREAMS.size():
		return false
	for key in STREAMS:
		if not data.states.get(key) is int:
			return false
	return true

func restore(data: Dictionary) -> void:
	configure(data.seed)
	for key in STREAMS:
		streams[key].state = data.states[key]

func _record(domain: String, site: String, result: Variant) -> void:
	if trace:
		# Integer RNG state must not round through a JSON double.
		print("ACT1_RNG ", JSON.stringify({"domain":domain,"site":site,"value":result,
			"state":str(streams[domain].state) if enabled() else "global"}))

func integer(domain: String, site: String, lo: int, hi: int) -> int:
	var value: int = streams[domain].randi_range(lo,hi) if enabled() else randi_range(lo,hi)
	_record(domain,site,value)
	return value

func unit_float(domain: String, site: String) -> float:
	var value: float = streams[domain].randf() if enabled() else randf()
	_record(domain,site,value)
	return value

func interval(domain: String, site: String, lo: float, hi: float) -> float:
	# Cosmetic animation can run for different numbers of frames on different
	# renderers. Its sequence must never feed any gameplay stream.
	var value: float = streams[domain].randf_range(lo,hi) if enabled() else randf_range(lo,hi)
	_record(domain,site,value)
	return value

func permute(domain: String, site: String, values: Array) -> void:
	if enabled():
		for i in range(values.size()-1,0,-1):
			var j: int = streams[domain].randi_range(0,i)
			var old: Variant = values[i]
			values[i] = values[j]
			values[j] = old
	else:
		values.shuffle()
	_record(domain,site,values)
