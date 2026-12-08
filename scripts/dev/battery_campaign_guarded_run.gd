extends "res://scripts/dev/battery_campaign_replay_run.gd"
## 6.9b: opt-in candidate; healthy Knight only, no artificial shield/HP changes.
## Frozen policy before independent cohort outcomes.
const HEALTHY_GUARD := 0.75
const FRONT_HOLD := 2
const REAR_HOLD := 4

func _preparation_modes() -> Array[String]:
	return ["default","spread","quick","screen","guarded","probe"]

func _guarded_mode() -> String:
	return "guarded"

func _front_hold_seconds() -> int:
	return FRONT_HOLD

func _rear_hold_seconds() -> int:
	return REAR_HOLD

func _guard_priority(_actor: BattleUnit) -> String:
	return "nearest"

func _guard_assault_priority(_actor: BattleUnit) -> String:
	return "nearest"

# A QA-only hook: the original placement solver remains authoritative.
func _adjust_guard_points(_humans: Array[BattleUnit], _points: Dictionary) -> bool:
	return true

func _prepare(b: Node) -> bool:
	if preparation!=_guarded_mode():
		return super._prepare(b)
	print("BATTERY_REPLAY_PRE "+JSON.stringify({"attempt":prepared_attempts+1,"receipt":_checkpoint_receipt()}))
	var c: Node=b.combat_plan_controller
	if not c.editable() or not b.original_art_ready or b.trial_factor!=135:
		_fail("guarded candidate not ready")
		return false
	var original := _actors(b)
	var humans: Array[BattleUnit]=[]
	var fixed: Array[Dictionary]=[]
	var knight: BattleUnit
	for actor: BattleUnit in b.units:
		if actor.team!=0:
			continue
		if actor.visual_role=="jack":
			fixed.append({"point":actor.position,"radius":actor.body_radius})
		else:
			humans.append(actor)
			if actor.visual_role=="knight" and actor.hp/actor.max_hp>=HEALTHY_GUARD:
				knight=actor
	var source: Vector2=b.diversity_hazard.source.position
	var branch := "solo"
	if humans.size()>1:
		if is_instance_valid(knight):
			branch="healthy_guard"
			# Keep the guard on the source side, release him after the warning
			# locks (1.8s). Rear actors hold through the initial impact (3.1s).
			# Use shorter horizontal offsets than 6.9, so ranged fire can engage.
			humans.erase(knight)
			humans.push_front(knight)
			var points: Dictionary={}
			for index in humans.size():
				var actor := humans[index]
				var area: Rect2=actor.placement_regions[0]
				var low_side := source.y<=area.get_center().y
				var near_y: float=area.position.y+actor.body_radius+1.0 if low_side else area.end.y-actor.body_radius-1.0
				var far_y: float=area.end.y-actor.body_radius-1.0 if low_side else area.position.y+actor.body_radius+1.0
				var desired := Vector2(area.end.x-actor.body_radius-1.0-65.0*index,near_y if index==0 else far_y)
				var choices: Array[Vector2]=[actor._clamp_to_placement_regions(desired)]
				for x in range(int(area.position.x),int(area.end.x)+1,12):
					for y in range(int(area.position.y),int(area.end.y)+1,12):
						choices.append(actor._clamp_to_placement_regions(Vector2(x,y)))
				choices.sort_custom(func(a:Vector2,z:Vector2)->bool:return a.distance_squared_to(desired)<z.distance_squared_to(desired))
				var chosen := Vector2.INF
				for point in choices:
					if index>0 and (absf(point.y-points["knight"].y)<=2.0*b.diversity_hazard.HALF_LANE or point.x>=points["knight"].x):
						continue
					var legal := true
					for other in fixed:
						if point.distance_to(other.point)<actor.body_radius+float(other.radius)+10.0:
							legal=false
							break
					if legal:
						chosen=point
						break
				if not chosen.is_finite():
					_fail("no legal guarded deployment")
					return false
				points[actor.visual_role]=chosen
				fixed.append({"point":chosen,"radius":actor.body_radius})
			if not _adjust_guard_points(humans,points):
				_fail("candidate guard geometry rejected")
				return false
			for actor in humans:
				actor.position=points[actor.visual_role]
				c.plans[actor.visual_role].orders.assign([PRESETS.step("defense",_guard_priority(actor),"time",_front_hold_seconds() if actor==knight else _rear_hold_seconds()),PRESETS.step("assault",_guard_assault_priority(actor))])
		else:
			branch="spacing"
			# Exactly the audited 6.8 spread, never promote a fragile actor
			# to deliberate front/guard duty. Four seconds avoids early charge.
			for i in humans.size():
				var actor := humans[i]
				var area: Rect2=actor.placement_regions[0]
				var y: float=area.position.y+actor.body_radius+1.0 if (i+b.enemy_formation_variant)%2==0 else area.end.y-actor.body_radius-1.0
				actor.position=actor._clamp_to_placement_regions(Vector2(area.end.x-actor.body_radius-1.0-65.0*i,y))
				c.plans[actor.visual_role].orders.assign([PRESETS.step("defense","nearest","time",REAR_HOLD),PRESETS.step("assault")])
			for actor in humans:
				var before:=actor.position
				if actor._overlaps_friendly_unit():
					for distance in range(16,193,16):
						actor.position=actor._clamp_to_placement_regions(before-Vector2(float(distance),0.0))
						if not actor._overlaps_friendly_unit():
							break
		for actor in humans:
			if not actor.placement_enabled or actor._overlaps_friendly_unit() or not actor.position.is_equal_approx(actor._clamp_to_placement_regions(actor.position)):
				_fail("native validator rejected guarded preparation")
				return false
	prepared_attempts+=1
	var plans: Dictionary={}
	for role_id in c.plans:
		plans[role_id]=c.plans[role_id].copy_orders()
	print("BATTERY_PREP "+JSON.stringify({"mode":preparation,"risk":risk_prefix,"attempt":prepared_attempts,
		"state":_snapshot(),"formation":b.enemy_formation_variant,"initial":original,"final":_actors(b),"plans":plans,
		"guarded":{"branch":branch,"front":"knight" if branch=="healthy_guard" else "","source":[source.x,source.y],"lane_half":b.diversity_hazard.HALF_LANE,"threshold":HEALTHY_GUARD}}))
	return true
