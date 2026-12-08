extends "res://scripts/dev/battery_campaign_finishing_run.gd"
## QA-only, read-only ordinary hit telemetry. No runtime attack or HP writes.
var observed_instance := -1
var ordinary_hits: Array[Dictionary]=[]
var received_hits: Array[Dictionary]=[]
var outgoing_hits: Array[Dictionary]=[]

func _tracks_outgoing() -> bool:
	return preparation in ["guarded_depth40","guarded_finish"]

func _prepare(b: Node) -> bool:
	if not super._prepare(b):
		return false
	observed_instance=b.get_instance_id()
	ordinary_hits.clear()
	received_hits.clear()
	outgoing_hits.clear()
	for actor: BattleUnit in b.units:
		if actor.team==1:
			actor.diagnostic_damage.connect(_observe_ordinary)
		elif actor.visual_role!="jack":
			actor.damage_received.connect(_observe_received)
			if _tracks_outgoing():
				actor.diagnostic_damage.connect(_observe_outgoing)
	return true

func _observe_ordinary(attacker: BattleUnit,victim: BattleUnit,loss: float) -> void:
	if victim.team==0 and victim.visual_role!="jack" and loss>0.0:
		ordinary_hits.append({"attacker":attacker.visual_role,"role":victim.visual_role,"loss":loss})

func _observe_outgoing(attacker: BattleUnit,victim: BattleUnit,loss: float) -> void:
	if loss<=0.0 or victim.team!=1 or attacker.plan_executor==null:
		return
	var executor: RefCounted=attacker.plan_executor
	outgoing_hits.append({"role":attacker.visual_role,"target":executor.name_of(victim),"loss":loss,
		"hp_after":victim.hp,"killed":not victim.alive,"stage":executor.index+1,"time":executor.clock})

func _observe_received(victim: BattleUnit,loss: float) -> void:
	received_hits.append({"role":victim.visual_role,"loss":loss})

func _log(kind: String,fields: Dictionary={}) -> void:
	super._log(kind,fields)
	if kind=="battle_result" and is_instance_valid(current_scene) and current_scene.get_instance_id()==observed_instance:
		print("BATTERY_FRONT_PRESSURE "+JSON.stringify({"attempt":prepared_attempts,"mode":preparation,"ordinary":ordinary_hits,"received":received_hits}))
		if _tracks_outgoing():
			print("BATTERY_FINISH_ATTACKS "+JSON.stringify({"attempt":prepared_attempts,"mode":preparation,"outgoing":outgoing_hits}))
