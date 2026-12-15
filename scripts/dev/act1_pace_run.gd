extends "res://scripts/dev/act1_control_run.gd"

# Observe the actual campaign. Choose only from visible offers and built-in plans.
var route := ""
var last_wave := ""
var fight: Node
var opening := {}
var first_contact := -1.0
var first_fall := -1.0
var first_target := ""
var losses := 0.0
var attacks := 0
var enemy_attacks := 0
var end_logged := false
var observed := {}

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 5 or args[4] not in ["assault","wave","hunt"]:
		quit(2)
		return
	route = args[4]
	await super._run()

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	if true:
		for option in options:
			if option[1].resolution_type == "combat":
				return option
	return default_pick

func _on_attack(actor: BattleUnit, victim: BattleUnit) -> void:
	if actor.team == 0:
		attacks += 1
		if first_target.is_empty(): first_target = victim.visual_role
	else:
		enemy_attacks += 1

func _on_damage(_actor: BattleUnit, victim: BattleUnit, amount: float) -> void:
	if amount <= 0.0: return
	if first_contact < 0.0: first_contact = fight.combat_elapsed
	if victim.team == 0: losses += amount

func _observe_units(scene: Node) -> Array:
	var actors := []
	for u: BattleUnit in scene.units:
		if not is_instance_valid(u) or not u.alive: continue
		actors.append([u.team,u.visual_role,u.hp,u.damage,u.position.x,u.position.y])
		if not u.diagnostic_attack.is_connected(_on_attack):
			u.diagnostic_attack.connect(_on_attack)
			u.diagnostic_damage.connect(_on_damage)
	return actors

func _control_scene_action(scene: Node, path: String) -> bool:
	if path != "battle" or scene.warden_intro != null: return false
	var id: int = scene.get_instance_id()
	var key := str(id) + ("-2" if scene.wave_intermission else "-1")
	if scene.battle_finished:
		if fight == scene and not end_logged:
			end_logged = true
			_log("pace_result", {"opening":opening,"time":scene.combat_elapsed,"incoming":losses,
				"first_hit":first_contact,"first_fall":first_fall,"first_target":first_target,
				"party_attacks":attacks,"enemy_attacks":enemy_attacks,"won":state.last_battle_won})
		return false
	if scene.wave_intermission or not scene.combat_started:
		var driver: Node = scene.combat_plan_controller
		if driver == null or not driver.ui.start_button.is_visible_in_tree() or driver.ui.start_button.disabled or key == last_wave: return false
		last_wave = key
		var eid: String = scene.encounter.encounter_id
		if fight != scene:
			fight = scene
			end_logged = false
			first_contact = -1.0
			first_fall = -1.0
			first_target = ""
			losses = 0.0
			attacks = 0
			enemy_attacks = 0
			observed.clear()
			opening = {"slot":state.cards_resolved+1,"id":eid,"card":state.active_card_id,"actors":_observe_units(scene)}
		else:
			_observe_units(scene)
		if eid != "bone_warden":
			var tactic := "assault"
			if eid == "firing_square":
				if route == "hunt" or (route == "wave" and scene.wave_intermission):
					tactic = "hunt"
				_log("square", {"wave":scene.wave_intermission, "actors":_observe_units(scene), "elapsed":scene.combat_elapsed, "damage":losses, "plan":tactic, "state":_snapshot()})
			load("res://scripts/battle/planning/battle_plan_presets.gd").apply(driver.plans,tactic)
	elif scene.combat_live:
		for u: BattleUnit in scene.units:
			if not is_instance_valid(u): continue
			if not u.alive and first_fall < 0.0: first_fall = scene.combat_elapsed
			if not observed.has(u.get_instance_id()):
				observed[u.get_instance_id()] = true
				_observe_units(scene)
	return false
