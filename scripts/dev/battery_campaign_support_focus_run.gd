extends "res://scripts/dev/battery_campaign_late_finishing_run.gd"
## 6.9i: same legal depth40 deployment and 2s/4s DEFEND.
## Only the rear second ASSAULT priority changes from weakest to support.
## The extra attack telemetry is read-only and exists only in this QA runner.

var exposure_battle: Node
var exposure_battle_id := -1
var enemy_attack_events: Array[Dictionary] = []
var enemy_damage_events: Array[Dictionary] = []

func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_support_finish")
	return modes

func _guarded_mode() -> String:
	return "guarded_support_finish" if preparation == "guarded_support_finish" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation == "guarded_support_finish" or super._uses_rear_depth()

func _guard_assault_priority(actor: BattleUnit) -> String:
	if preparation == "guarded_support_finish" and actor.visual_role in ["mage", "ranger"]:
		return "support"
	return super._guard_assault_priority(actor)

func _tracks_outgoing() -> bool:
	return preparation == "guarded_support_finish" or super._tracks_outgoing()

func _prepare(b: Node) -> bool:
	if not super._prepare(b):
		return false
	exposure_battle = b
	exposure_battle_id = b.get_instance_id()
	enemy_attack_events.clear()
	enemy_damage_events.clear()
	for actor: BattleUnit in b.units:
		if actor.team == 1:
			actor.diagnostic_attack.connect(_observe_enemy_attack)
			actor.diagnostic_damage.connect(_observe_enemy_damage)
	return true

func _combat_time() -> float:
	if not is_instance_valid(exposure_battle):
		return -1.0
	return float(exposure_battle.get("combat_elapsed"))

func _plan_snapshot(victim: BattleUnit) -> Dictionary:
	var executor: Variant = victim.plan_executor
	if executor == null:
		return {}
	var raw_orders: Variant = executor.get("orders")
	var index := int(executor.get("index"))
	if not raw_orders is Array or index < 0 or index >= raw_orders.size():
		return {}
	var order: Dictionary = raw_orders[index]
	return {
		"stage": index + 1,
		"tactic": str(order.get("tactic", "")),
		"priority": str(order.get("priority", "")),
		"condition": str(order.get("condition", "")),
		"limit": int(order.get("limit", 0)),
		"clock": float(executor.get("clock")),
		"elapsed": float(executor.get("elapsed"))
	}

func _observe_enemy_attack(attacker: BattleUnit, victim: BattleUnit) -> void:
	if not is_instance_valid(attacker) or not is_instance_valid(victim):
		return
	if attacker.team != 1 or victim.team != 0:
		return
	if not is_instance_valid(exposure_battle) or exposure_battle.get_instance_id() != exposure_battle_id:
		return

	var court_state: Dictionary = {}
	var court: Variant = exposure_battle.get("court_verdict_controller")
	court_state["present"] = court != null and is_instance_valid(court)
	if bool(court_state["present"]):
		var marked: Variant = court.get("marked_hero")
		var marked_role := str(marked.visual_role) if is_instance_valid(marked) else ""
		court_state["phase"] = str(court.get("phase"))
		court_state["marked_role"] = marked_role
		court_state["marked_target"] = is_instance_valid(marked) and marked == victim

	var thread_state: Dictionary = {}
	var tether: Variant = exposure_battle.get("thread_tether_controller")
	thread_state["present"] = tether != null and is_instance_valid(tether)
	if bool(thread_state["present"]):
		var puppeteer: Variant = tether.get("puppeteer")
		thread_state["puppeteer_alive"] = is_instance_valid(puppeteer) and bool(puppeteer.alive)
		thread_state["attacker_linked"] = bool(tether.is_linked(attacker))

	var attacker_position := attacker.global_position
	var victim_position := victim.global_position
	var encounter: Variant = exposure_battle.get("encounter")
	var encounter_id := str(encounter.encounter_id) if encounter != null else ""
	enemy_attack_events.append({
		"encounter": encounter_id,
		"time": _combat_time(),
		"attacker": attacker.visual_role,
		"target": victim.visual_role,
		"attacker_position": [attacker_position.x, attacker_position.y],
		"target_position": [victim_position.x, victim_position.y],
		"distance": attacker_position.distance_to(victim_position),
		"attacker_damage": attacker.damage,
		"attack_interval": attacker.attack_interval,
		"attack_range": attacker.attack_range,
		"minimum_range": attacker.minimum_range,
		"cooldown_after_reset": attacker.attack_cooldown,
		"target_hp_before": victim.hp,
		"target_max_hp": victim.max_hp,
		"target_hp_ratio": victim.hp / maxf(1.0, victim.max_hp),
		"plan": _plan_snapshot(victim),
		"court": court_state,
		"thread": thread_state
	})

func _observe_enemy_damage(attacker: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if not is_instance_valid(attacker) or not is_instance_valid(victim):
		return
	if attacker.team != 1 or victim.team != 0 or victim.visual_role == "jack" or loss <= 0.0:
		return
	var attacker_position := attacker.global_position
	var victim_position := victim.global_position
	enemy_damage_events.append({
		"time": _combat_time(),
		"attacker": attacker.visual_role,
		"target": victim.visual_role,
		"loss": loss,
		"hp_after": victim.hp,
		"hp_ratio_after": victim.hp / maxf(1.0, victim.max_hp),
		"distance": attacker_position.distance_to(victim_position)
	})

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind, fields)
	if kind == "battle_result" and is_instance_valid(exposure_battle) and exposure_battle.get_instance_id() == exposure_battle_id:
		print("BATTERY_ENEMY_ATTACKS " + JSON.stringify({
			"attempt": prepared_attempts,
			"mode": preparation,
			"attacks": enemy_attack_events,
			"damage": enemy_damage_events
		}))
