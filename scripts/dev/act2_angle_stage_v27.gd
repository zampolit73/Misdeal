extends "res://scripts/dev/act2_clearance_stage_v26.gd"

# A single reversible offset on the shield. V26 continues to own the
# approach, all other opponents and the two heroes' projection.
var outside_step := Vector2.ZERO

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var active := is_instance_valid(guard) and guard.alive
	if active:
		offsets[guard] = Vector2(offsets.get(guard,Vector2.ZERO))-outside_step
	super._advance(living,dt)
	if not active: return
	var goal := Vector2.ZERO
	var caster := guard.target
	if is_instance_valid(caster) and caster.alive and caster in support:
		for knight in living:
			if knight.visual_role!="knight" or knight.target!=guard: continue
			var origin := display_point(knight)
			var axis := display_point(caster)-origin
			var middle := axis*0.5
			# Intersect two equal reach circles, keeping the outward point.
			var radius := sqrt(maxf(0.0,86.0*86.0-middle.length_squared()))
			var normal := Vector2(axis.y,-axis.x).normalized()
			if normal.x<0.0: normal = -normal
			# Leave room for a short step into the Knight's downswing.
			# Bound the opposite (caster-facing) reach by the same circle.
			var lateral := minf(32.0,radius)
			var slack := sqrt(maxf(0.0,86.0*86.0-lateral*lateral))-middle.length()
			var outside := origin+middle+normal*lateral-axis.normalized()*clampf(slack,0.0,8.0)
			var aligned := 1.0-smoothstep(24.0,72.0,absf(axis.x))
			var gap := maxf(guard.position.distance_to(knight.position),guard.position.distance_to(caster.position))
			var near := 1.0-smoothstep(86.0,168.0,gap)
			goal = (outside-display_point(guard))*aligned*near
			break
	outside_step = outside_step.move_toward(goal,164.0*dt)
	offsets[guard] = Vector2(offsets[guard])+outside_step
