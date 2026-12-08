extends SceneTree
## One fresh process per real overlay. No film preload here: the cache
## receipts must distinguish selection from inherited script dependencies.
const ROOT := "res://scripts/travel/cinematic_v5/"
const FAMILIES := ["forge","merchant","road","camp","relic","ritual","final","rescue"]
const CASES := {
	"forge": ["curse_forge","dead_mans_shield",true,["forge"]],
	"merchant": ["candle_seller","knight",true,["forge","merchant"]],
	"road": ["lost_purse","safe",true,["forge","road"]],
	"camp": ["ash_rest","recruit",true,["forge","rescue","camp"]],
	"relic": ["wizard_tithe","gold",true,["forge","rescue","relic"]],
	"ritual": ["echo_crypt","relic_kept",true,["forge","rescue","relic","ritual"]],
	"final": ["unsent_letters","release",true,["forge","rescue","relic","final"]],
	"rescue": ["black_altar","rescue_blood",true,["forge","rescue"]],
	"battle": ["last_battery","victory",true,[]],
	"legacy": ["curse_forge","dead_mans_shield",false,[]],
}
func _initialize() -> void:
	_run.call_deferred()

func _cached_families() -> Array:
	var out: Array = []
	for family in FAMILIES:
		if ResourceLoader.has_cached(ROOT+family+"_v5.gd"): out.append(family)
	return out

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or not CASES.has(args[0]) or args[1] not in ["reference","candidate"]:
		push_error("expected case and reference/candidate")
		quit(1)
		return
	var key: String = args[0]
	var case: Array = CASES[key]
	var before := _cached_families()
	var start := Time.get_ticks_usec()
	var packed := load("res://scenes/travel/travel_transition.tscn") as PackedScene
	if packed == null:
		quit(1)
		return
	var load_us := Time.get_ticks_usec()-start
	var after_packed := _cached_families()
	start = Time.get_ticks_usec()
	var view := packed.instantiate()
	view.context = {"resolved_card_id":case[0],"outcome_id":case[1],"visual_action":case[1],
		"party_roles":["knight","ranger","mage"],"jack_companion":true,
		"narration_text":"Test narration","wizard_line":"Test wizard","duration_sec":4.0}
	view.use_cinematic_v5 = case[2]
	root.add_child(view)
	var ready_us := Time.get_ticks_usec()-start
	var after_ready := _cached_families()
	var film: Node = view._active_cinematic()
	var actual_path: String = film.get_script().resource_path if is_instance_valid(film) else ""
	var expected_path := ROOT+key+"_v5.gd" if not case[3].is_empty() else ""
	var expected_duration := 6.6 if not case[3].is_empty() else 4.0
	var expected_families: Array = case[3].duplicate()
	expected_families.sort()
	var observed: Array = after_ready.duplicate()
	observed.sort()
	var failures: Array = []
	if not before.is_empty(): failures.append("not cold")
	if not view.available or actual_path!=expected_path or not is_equal_approx(view.duration(),expected_duration): failures.append("wrong presentation")
	if args[1]=="candidate" and (not after_packed.is_empty() or observed!=expected_families): failures.append("unrelated family loaded")
	if args[1]=="reference" and after_packed.size()!=FAMILIES.size(): failures.append("not eager reference")
	var snapshots: Array = []
	if view.available:
		view.set_process(false)
		for t in [0.0,1.8,3.22,5.2,6.6,0.0]:
			view.elapsed=minf(t,view.duration())
			view.update_frame()
			var state := {"time":view.elapsed,"caption":view.caption.text,"wizard":view.wizard.text}
			if is_instance_valid(film):
				var actors := {}
				for role in film.actors:
					var actor: Sprite2D = film.actors[role]
					actors[role] = [str(actor.position),str(actor.scale),actor.flip_h,actor.visible,actor.z_index,actor.texture.get_image().get_data().hex_encode().sha256_text()]
				state["actors"]=actors
				state["world"]=str(film.world.transform)
			snapshots.append(state)
		var finish_count := [0]
		view.finished.connect(func(): finish_count[0]+=1)
		view.finish()
		view.finish()
		if finish_count[0]!=1: failures.append("finish not idempotent")
	view.free()
	packed = null
	# Let queued voices drain after the measured work; never include this in
	# the cold preparation number.
	var drain := Time.get_ticks_msec()
	while Time.get_ticks_msec()-drain<250:
		await process_frame
		OS.delay_msec(1)
	print("TRAVEL_COLD622 ",JSON.stringify({"case":key,"arm":args[1],"renderer":DisplayServer.get_name(),"load_us":load_us,"ready_us":ready_us,"before":before,"after_packed":after_packed,"after_ready":after_ready,"path":actual_path,"states":snapshots,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
