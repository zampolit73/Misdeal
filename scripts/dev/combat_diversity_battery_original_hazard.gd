extends "res://scripts/dev/combat_diversity_battery_mechanics.gd"
## B only: visual representation of the existing instantaneous lane resolve.
## Not a unit, target, projectile collider, or independent damage source.
signal bolt_resolving(origin: Vector2, endpoint: Vector2)
var visual_discharges := 0

func muzzle() -> Vector2:
	return Vector2(bounds.end.x, locked_point.y)

func exit_point() -> Vector2:
	return Vector2(bounds.position.x, locked_point.y)

func cue_visible() -> bool:
	return running and is_instance_valid(source) and source.alive and phase in [WARN, RECOVER]

func _resolve() -> void:
	# Base advance has already entered RECOVER and committed this resolve.
	# There is no flight delay: every occupant is hit on this exact tick.
	visual_discharges += 1
	bolt_resolving.emit(muzzle(), exit_point())
	super._resolve()

func _draw() -> void:
	if not bounds.has_area():
		return
	# Fixed iron guide stays on the boundary even in preparation/recovery.
	# The locked firing mouth is the only moving presentation.
	var rail := Rect2(Vector2(bounds.end.x + 36.0, bounds.position.y - 5.0), Vector2(9.0, bounds.size.y + 10.0))
	draw_rect(rail.grow(2.0), Color(0.075, 0.06, 0.05, 0.95))
	draw_rect(rail, Color(0.27, 0.23, 0.18))
	for y in range(int(bounds.position.y), int(bounds.end.y)+1, 16):
		draw_rect(Rect2(rail.position.x+3.0, float(y), 3.0, 3.0), Color(0.58,0.42,0.26))
	if not cue_visible():
		return
	var lane := _lane_rect()
	var port := muzzle()
	var end := exit_point()
	var amber := Color(0.82, 0.53, 0.25, 0.88)
	# Exact floor footprint; rendered behind actor sprites, not over HP.
	var alpha := 0.15 if phase == WARN else 0.22
	draw_rect(lane, Color(0.72, 0.28, 0.12, alpha))
	draw_rect(lane, Color(0.83, 0.52, 0.26, 0.76), false, 1.5)
	# Only the locked edge port opens. No extra unit or floor obstruction.
	var mount := Rect2(port + Vector2(7.0,-11.0), Vector2(38.0,22.0))
	draw_rect(mount.grow(2.0),Color(0.07,0.055,0.045))
	draw_rect(mount,Color(0.26,0.19,0.13))
	draw_rect(Rect2(port+Vector2(3.0,-6.0),Vector2(32.0,12.0)),Color(0.12,0.11,0.095))
	draw_line(port+Vector2(3.0,-6.0),port+Vector2(35.0,-6.0),Color(0.52,0.43,0.28),2.0)
	draw_line(port+Vector2(3.0,6.0),port+Vector2(35.0,6.0),Color(0.29,0.23,0.17),2.0)
	# Not a moving projectile during WARN. Show the locked left-facing jaw.
	if phase == WARN:
		draw_colored_polygon(PackedVector2Array([port+Vector2(0,-5),port+Vector2(0,5),port+Vector2(-8,0)]),amber)
		return
	# A brief discharge wake behind bodies, then dissipating floor warning.
	# The shaft is shown at the exit immediately, since hit is simultaneous.
	var age := clampf(IMPACT_SECONDS-remaining,0.0,IMPACT_SECONDS)
	var fade := 1.0-age/IMPACT_SECONDS
	if age < 0.085:
		# Broken dust wake rather than a continuous luminous laser.
		for i in range(1,9):
			var dust := end.lerp(port,float(i)/9.0)
			draw_line(dust,dust+Vector2(12,0),Color(0.65,0.44,0.25,0.30*fade),2.0)
		draw_line(end+Vector2(4,0),end+Vector2(35,0),Color(0.84,0.68,0.45,fade),3.0)
		draw_colored_polygon(PackedVector2Array([end,end+Vector2(9,-4),end+Vector2(9,4)]),Color(0.92,0.79,0.56,fade))
		draw_rect(Rect2(port-Vector2(3,3),Vector2(7,6)),Color(0.97,0.75,0.42,fade))
