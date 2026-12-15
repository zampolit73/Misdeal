extends "res://scripts/battle/cursed_armory/movement.gd"
## Time the role-specific poses against the existing attack and damage signals.
## BattleUnit owns all simulation positions, stats, targeting and clocks.

const LOAD := {"knight":0.40, "ranger":0.32, "mage":0.59}
# Texture-local offsets from the center of the approved D412 cels.
# The archive atlas has different hands and crystal positions.
const CRYSTAL := {1:Vector2(18.5,-29),2:Vector2(20.5,-31),4:Vector2(27.5,-35)}
const BOW_GRIP := Vector2(24,-5)
const FULL_DRAW := Vector2(23,-11)
const STEEL_TIP := Vector2(41.5,7.5)
var preparing := {}
var releases := {}
var companion: BattleUnit
var styled: Array[BattleUnit] = []

const CYCLE := {"crypt_guard":57.0, "bone_bailiff":48.0, "bone_thrall":38.0}
const PLATE_STEPS := [0,0,1,2,3,3,4,5]
const QUICK_STEPS := [0,1,2,2,3,4,5,5]
const SMITH_LOAD := 0.49
const FLANK_LOAD := 0.15
var last_floor := {}
var stride_cycle := {}
var enemy_modes := {}
var smith_load := 0.0
var smith_focus: BattleUnit

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	for actor: BattleUnit in units:
		if actor.visual_role == "jack":
			companion = actor
		elif actor.visual_role in HEROES and MisdealUnitAnimationLibrary.is_approved_hero_frames(actor.visual_role,actor.sprite_frames):
			styled.append(actor)

func _on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	super._on_hit(actor,victim,loss)
	if loss <= 0.0 or actor not in styled:
		return
	if targets.get(actor) != victim or strikes.get(actor) != combat_elapsed:
		return
	releases[actor] = {"at":combat_elapsed, "side":-1.0 if actor.art_sprite.flip_h else 1.0}

func _layout_unit_captions() -> void:
	# Share the step with the shadow, captions and hit readouts. Do not move
	# the shooter off the swept floor or slide a body during a reaction.
	if combat_live and not battle_finished and directional_ready:
		for actor: BattleUnit in releases:
			if actor.visual_role != "ranger":
				continue
			var h := armory_hazard
			var free := 1.0
			if h.source.alive:
				free = smoothstep(0.05,0.25,h.remaining) if h.phase == SWEEP.RECOVER else 0.0
			if h.impact_remaining > 0.0 or not actor.alive or impacts.has(actor):
				free = 0.0
			var age: float = combat_elapsed - releases[actor].at
			var push := smoothstep(0.01,0.13,age)*(1.0-smoothstep(0.16,0.40,age))
			var dx: float = -releases[actor].side * 21.0 * push * free
			var x := _approach_point(actor).x
			steps[actor] = Vector2(clampf(x+dx,80,1160)-x,0) if free > 0.0 else Vector2.ZERO
	super._layout_unit_captions()

func _paint(actor: BattleUnit, cel: int, weight: Vector2) -> void:
	var sprite := actor.art_sprite
	sprite.texture = actor.sprite_frames.get_frame_texture("attack",cel)
	actor._sync_rim_visual()
	sprite.offset = weight.round()/sprite.scale
	actor.rim_sprite.offset = weight.round()/actor.rim_sprite.scale

func _anchor(actor: BattleUnit, point: Vector2) -> Vector2:
	var sprite := actor.art_sprite
	if sprite.flip_h:
		point.x *= -1.0
	return (display_point(actor) + sprite.position + (sprite.offset+point)*sprite.scale).round()

func _heroes_pose(actor: BattleUnit) -> void:
	super._pose(actor)
	preparing.erase(actor)
	var role := actor.visual_role
	if not combat_live or battle_finished or not actor.alive or actor not in styled:
		return
	if actor.frame_state == "hit" or actor.sprite_frames == null:
		return
	_style_pose(actor,role)
	# Let a crossing companion show past a cloak or shield. Shift only
	# uncommitted silhouettes, never the floor or the contact cel.
	if is_instance_valid(companion) and companion.alive and not preparing.has(actor) \
			and combat_elapsed-strikes.get(actor,-10.0) >= 0.28:
		var gap := display_point(actor) - display_point(companion)
		var weight := smoothstep(0.0,18.0,absf(gap.x))*(1.0-smoothstep(35.0,65.0,absf(gap.x)))
		weight *= 1.0-smoothstep(52.0,85.0,absf(gap.y))
		var dx := roundf(8.0*signf(gap.x)*weight)
		actor.art_sprite.offset.x += dx/actor.art_sprite.scale.x
		actor.rim_sprite.offset.x += dx/actor.rim_sprite.scale.x

func _style_pose(actor: BattleUnit, role: String) -> void:
	var side := -1.0 if actor.art_sprite.flip_h else 1.0
	if releases.has(actor) and not impacts.has(actor) and releases[actor].at == strikes[actor]:
		var age: float = combat_elapsed - releases[actor].at
		if age < 0.46 and _follow_through(actor,age,side):
			return
	# Anticipation is sampled afresh. It cannot queue a release when a
	# target dies or moves away, or while a hit reaction owns the pose.
	if actor.frame_state not in ["idle","walk"] or actor.hit_stop_time > 0.0:
		return
	var lead := _lead(actor)
	if lead >= LOAD[role] or (actor.target.position.x-actor.position.x)*side < 0.0:
		return
	var t := clampf(1.0-lead/float(LOAD[role]),0.0,1.0)
	var cel := 1
	var lean := Vector2.ZERO
	match role:
		"knight":
			# Settle behind the shield, then carry the raised pose into the step.
			cel = 1 if t < 0.48 else 2
			var load_back := smoothstep(0.0,0.53,t)*(1.0-smoothstep(0.72,1.0,t))
			lean = Vector2(-side*12.0,3.0)*load_back
		"ranger":
			cel = 1 if t < 0.22 else (2 if t < 0.54 else 3)
			lean.x = side*6.0*smoothstep(0.04,0.74,t)
		"mage":
			cel = 1 if t < 0.36 else 2
			lean.x = -side*9.0*smoothstep(0.0,0.67,t)*(1.0-smoothstep(0.82,1.0,t))
	_paint(actor,cel,lean)
	preparing[actor] = {"progress":t, "cel":cel}

func _follow_through(actor: BattleUnit, age: float, side: float) -> bool:
	var release: Dictionary = releases[actor]
	match actor.visual_role:
		"knight":
			# Preserve the actual contact and reach. Catch the weight low,
			# then let the shield settle instead of snapping back to idle.
			if age < 0.055:
				if not release.has("origin"):
					release.origin = _anchor(actor,STEEL_TIP)
					release.boot = display_point(actor)+Vector2(side*15,BattleUnit.FLOOR_CONTACT_Y)
			elif age < 0.21:
				var weight := 1.0-smoothstep(0.10,0.21,age)
				_paint(actor,4,Vector2(8.0*side,3.0)*weight)
			elif age < 0.43:
				_paint(actor,5,Vector2(-side*4.0,1.0)*sin(PI*(age-0.21)/0.22))
			else:
				return false
		"ranger":
			if age >= 0.32:
				return false
			var recoil := 1.0-smoothstep(0.015,0.13,age)
			_paint(actor,4 if age < 0.08 else (5 if age < 0.19 else 0),Vector2(-side*7.0*recoil,0))
			if not release.has("origin"):
				release.origin = _anchor(actor,BOW_GRIP)
		"mage":
			var reach := 1.0-smoothstep(0.07,0.38,age)
			_paint(actor,4 if age < 0.15 else (3 if age < 0.28 else 5),Vector2(side*11.0,2.0)*reach)
			if not release.has("origin"):
				release.origin = _anchor(actor,CRYSTAL[4])
	return true

func _project_effects() -> void:
	super._project_effects()
	if not is_instance_valid(_readability_fx):
		return
	# Keep the existing primary flecks on the painted release, even when
	# the camera moves. Secondary marks have no second point of emission.
	for mark: Dictionary in _readability_fx.marks:
		if not mark.has("release") or mark.secondary:
			continue
		if not mark.has("hero_origin"):
			for actor: BattleUnit in releases:
				var r: Dictionary = releases[actor]
				if actor.visual_role == mark.role and r.at == combat_elapsed and r.has("origin"):
					mark.hero_origin = r.origin
		if mark.has("hero_origin"):
			mark.release = mark.hero_origin

func _heroes_draw_contact() -> void:
	super._draw_contact()
	if not combat_live or battle_finished:
		return
	for actor: BattleUnit in preparing:
		if not actor.alive or not is_instance_valid(actor.target) or not actor.target.alive:
			continue
		var p: Dictionary = preparing[actor]
		if actor.visual_role == "mage":
			_gather(_anchor(actor,CRYSTAL[p.cel]),p.progress)
		elif actor.visual_role == "ranger" and p.cel == 3:
			var nock := _anchor(actor,FULL_DRAW)
			var glow := smoothstep(0.54,0.91,p.progress)
			_ink.draw_rect(Rect2(nock-Vector2(2,2),Vector2(4,4)),Color(1.0,0.88,0.57,glow))
	for actor: BattleUnit in releases:
		var r: Dictionary = releases[actor]
		var t: float = combat_elapsed-r.at
		if t >= 0.23 or not r.has("origin") or not actor.alive or impacts.has(actor):
			continue
		match actor.visual_role:
			"knight": _plant(r,t/0.23)
			"ranger":
				if t < 0.11:
					var k := t/0.11
					for d in [-1,1]:
						var ray := Vector2(-r.side*0.58,d)
						_chip(r.origin+ray*(15.0+k*8),r.origin+ray*(2.0+19.0*k),2.2*(1.0-k),Color(1.0,0.84,0.53,1.0-k))
			"mage": _burst(r.origin,t/0.23)

func _plant(r: Dictionary, t: float) -> void:
	if t < 0.50:
		# A broken steel edge follows the painted cut, never a second hit.
		var edge := PackedVector2Array()
		for i in 7:
			var angle := lerpf(-1.14,0.0,t*2.0+(1.0-t*2.0)*i/6.0)
			edge.append((r.origin+Vector2(r.side*57*(cos(angle)-1.0),sin(angle)*57)).round())
		_ink.draw_polyline(edge,Color(0.99,0.84,0.62,0.76*(1.0-t*2.0)),3.0)
	for i in 5:
		var offset := Vector2(-r.side*(i+1)*(2.0+5.0*t),-4.0*t*(1.0-t)*(4+i%3*3))
		_ink.draw_rect(Rect2((r.boot+offset).round(),Vector2(5,2)),Color(0.82,0.66,0.47,0.95*(1.0-t)))

func _gather(center: Vector2, t: float) -> void:
	var fade := smoothstep(0.0,0.30,t)
	for i in 5:
		var angle := i*TAU/5.0+3.6*t
		var radius := lerpf(36.0,5.0,t)
		var at := center + Vector2.from_angle(angle)*radius
		var tail := center + Vector2.from_angle(angle-0.37)*(radius+6.0)
		_chip(at.round(),tail.round(),2.1,Color(0.66,0.40,0.98,0.85*fade))
		_ink.draw_rect(Rect2(at.round()-Vector2.ONE,Vector2(3,3)),Color(0.97,0.81,1.0,fade))

func _burst(center: Vector2, t: float) -> void:
	for i in 7:
		var ray := Vector2.from_angle(0.21+i*TAU/7.0)
		var size := 18.0 if i%2 else 27.0
		var tip := center+ray*size
		var base := center+ray*(3.0+(size-3.0)*t)
		_chip(base.round(),tip.round(),2.9*(1.0-t),Color(0.78,0.52,1.0,1.0-t))
		if t < 0.40:
			_chip(base.round(),tip.round(),1.2,Color(1.0,0.93,1.0,1.0-t*2.5))

func _dress(actor: BattleUnit, mode: String, texture: Texture2D, shift: Vector2) -> void:
	enemy_modes[actor] = mode
	var sprite := actor.art_sprite
	sprite.texture = texture
	actor._sync_rim_visual()
	sprite.offset = shift.round()/sprite.scale
	actor.rim_sprite.offset = shift.round()/actor.rim_sprite.scale

func _pose(actor: BattleUnit) -> void:
	_heroes_pose(actor)
	enemy_modes.erase(actor)
	if not combat_live or battle_finished or not directional_ready or actor.visual_role not in CYCLE:
		return
	if not actor.alive:
		return
	var old: Vector2 = last_floor.get(actor,actor.position)
	last_floor[actor] = actor.position
	var side := -1.0 if actor.art_sprite.flip_h else 1.0
	if actor == armory_hazard.source and armory_hazard.held and _plate_pose(actor,side):
		return
	if impacts.has(actor) and actor.frame_state == "hit":
		if actor == smith:
			smith_focus = null
		# Preserve the struck silhouette on the actual damage tick.
		if contacts[actor].at < combat_elapsed:
			_flinch(actor)
		return
	if actor == smith or actor == flank:
		var age: float = combat_elapsed-strikes.get(actor,-10.0)
		if age < 0.46 and swings.has(actor) and swings[actor].at == strikes[actor]:
			if _return_pose(actor,side,age):
				return
	if actor.frame_state not in ["walk","idle"]:
		return
	# Separation can move a unit backwards by a pixel. Keep it looking at
	# its opponent and let the frozen cooldown hold a load during hit stop.
	if is_instance_valid(actor.target) and actor.target.alive:
		actor._face_contact_target(actor.target)
		side = -1.0 if actor.art_sprite.flip_h else 1.0
	if (actor == smith or actor == flank) and _enemy_load(actor,side):
		return
	if actor.frame_state != "walk":
		return
	var distance := old.distance_to(actor.position) if actor.visual_moving else 0.0
	var phase := fposmod(stride_cycle.get(actor,0.0)+distance/float(CYCLE[actor.visual_role]),1.0)
	stride_cycle[actor] = phase
	var cel := int(phase*6.0)
	var step := sin(phase*TAU*2.0)
	var lean := Vector2(-side*step*3.0,0.0)
	if actor == armory_hazard.source:
		cel = PLATE_STEPS[int(phase*8.0)]
		lean = Vector2(side*step*2.0,2.0*maxf(0.0,step))
	elif actor == flank:
		cel = QUICK_STEPS[int(phase*8.0)]
		lean = Vector2(side*(4.0+step*3.0),minf(0.0,step*2.0))
	_dress(actor,"walk",actor.sprite_frames.get_frame_texture("walk",cel),lean)

func _plate_pose(actor: BattleUnit, side: float) -> bool:
	var h := armory_hazard
	if h.phase == SWEEP.WARN:
		var t: float = 1.0-h.remaining/SWEEP.WARNING_SECONDS
		var weight := smoothstep(0.0,0.76,t)*(1.0-smoothstep(0.90,1.0,t))
		# Keep the real warning cel through incoming damage.
		var cel := clampi(actor.qa_held_attack_cel,0,2)
		_dress(actor,"charge",actor._enemy_attack_texture(cel),Vector2(-side*13.0,-2.0)*weight)
		return true
	if h.phase != SWEEP.RECOVER:
		return false
	var age := combat_elapsed-_sweep_at
	if age >= 0.33:
		return false
	# In a vertical crossing keep the helmet clear of the Knight's shoulder.
	var space := 1.0
	if is_instance_valid(knight) and knight.alive:
		space = smoothstep(24.0,58.0,absf(display_point(knight).x-display_point(actor).x))
	var follow := (6.0+8.0*space)*(1.0-smoothstep(0.055,0.23,age))
	var cel := 3 if age < 0.12 else (4 if age < 0.22 else 5)
	_dress(actor,"sweep",actor._enemy_attack_texture(cel),Vector2(side*follow,0))
	return true

func _flinch(actor: BattleUnit) -> void:
	var hit: Dictionary = contacts[actor]
	var age: float = combat_elapsed-hit.at
	var push := Vector2(hit.direction)
	push.y *= 0.30
	var cel := 1
	if actor == flank:
		var snap := (0.5+0.5*smoothstep(0.0,0.035,age))*(1.0-smoothstep(0.05,0.19,age))
		push *= (18.0 if hit.strong else 13.0)*snap
		push.y -= 3.0*snap
		cel = 1 if age < 0.08 else 2
	elif actor == smith:
		push *= (12.0 if hit.strong else 8.0)*smoothstep(0.0,0.08,age)*(1.0-smoothstep(0.08,0.24,age))
		cel = 0 if age < 0.055 else (1 if age < 0.16 else 2)
	else:
		push *= (6.0 if hit.strong else 3.0)*(1.0-smoothstep(0.02,0.13,age))
		cel = 1 if age < 0.07 else 2
	_dress(actor,"hit",actor.sprite_frames.get_frame_texture("hit",cel),push)

func _enemy_load(actor: BattleUnit, side: float) -> bool:
	var lead := _lead(actor)
	if actor == smith:
		if lead >= SMITH_LOAD:
			smith_focus = null
			return false
		# Small changes of range during separation should not lower the hammer
		# and raise it again. Discard the load when the target or window is lost.
		var progress := 1.0-lead/SMITH_LOAD
		smith_load = maxf(smith_load,progress) if smith_focus == actor.target else progress
		smith_focus = actor.target
		var weight := smoothstep(0.0,0.49,smith_load)*(1.0-smoothstep(0.78,1.0,smith_load))
		var cel := 1 if smith_load < 0.42 else 2
		_dress(actor,"load",actor._enemy_attack_texture(cel),Vector2(-side*15.0,-2.0)*weight)
	elif lead < FLANK_LOAD:
		var weight := sin(PI*clampf(lead/FLANK_LOAD,0.0,1.0))
		_dress(actor,"load",actor._enemy_attack_texture(1 if lead > 0.074 else 2),Vector2(-side*9.0,3.0)*weight)
	elif lead < 0.26:
		# Replace the early load with the low ready stance.
		_dress(actor,"ready",actor._enemy_attack_texture(0),Vector2(side*2.0,2.0))
	else:
		return false
	return true

func _return_pose(actor: BattleUnit, side: float, age: float) -> bool:
	if actor == smith:
		smith_focus = null
	if age < 0.085:
		# Keep the exact contact, including the two downward variants.
		enemy_modes[actor] = "contact"
		return true
	actor._face_contact_target(targets.get(actor))
	side = -1.0 if actor.art_sprite.flip_h else 1.0
	if actor == smith:
		var settle := smoothstep(0.085,0.16,age)*(1.0-smoothstep(0.19,0.46,age))
		# Do not lean across the watchman as the two change depth.
		var weight := Vector2(side*8.0,3.0)
		if is_instance_valid(flank) and flank.alive:
			var gap := display_point(flank)-display_point(actor)
			var crossing := (1.0-smoothstep(36.0,64.0,absf(gap.x)))*(1.0-smoothstep(22.0,56.0,absf(gap.y)))
			weight = weight.lerp(Vector2(-clampf(gap.x*0.4,-8.0,8.0),0),crossing)
		_dress(actor,"recover",actor._enemy_attack_texture(4 if age < 0.26 else 5),weight*settle)
	elif age < 0.34:
		var retreat := smoothstep(0.085,0.19,age)*(1.0-smoothstep(0.20,0.34,age))
		_dress(actor,"recover",actor._enemy_attack_texture(4 if age < 0.14 else 5),Vector2(-side*13.0,-2.0)*retreat)
	else:
		return false
	return true

func _draw_contact() -> void:
	_heroes_draw_contact()
	if not combat_live or battle_finished or not directional_ready:
		return
	for actor: BattleUnit in enemy_modes:
		if not actor.alive:
			continue
		var side := -1.0 if actor.art_sprite.flip_h else 1.0
		match enemy_modes[actor]:
			"charge":
				if actor.art_sprite.texture == actor._enemy_attack_texture(2):
					var glow := 1.0-smoothstep(0.0,0.40,armory_hazard.remaining)
					var edge := _anchor(actor,Vector2(34,-30))
					_chip(edge-Vector2(side*6,11),edge+Vector2(-side*6,9),2.3,Color("ffd69b",glow))
					_ember(edge,glow)
			"sweep":
				var t := (combat_elapsed-_sweep_at)/0.12
				if t < 1.0:
					_trail(_anchor(actor,Vector2(69,0)),side,74.0,t,Color("ffd094"))
			"load":
				if actor == smith and smith_load >= 0.42:
					_ember(_anchor(actor,Vector2(30,-17)),smoothstep(0.42,0.84,smith_load))
			"contact":
				var t: float = (combat_elapsed-strikes[actor])/0.085
				var tip: Vector2 = TIP.get(actor.qa_attack_variant,TIP[actor.visual_role])
				_trail(_anchor(actor,tip),side,48.0 if actor == smith else 28.0,t,
					Color("ffbf75") if actor == smith else Color("ddd8ca"))

func _ember(at: Vector2, glow: float) -> void:
	for i in 3:
		var size := 15.0-i*6.0
		var color := Color("ff7021",glow*(0.16+0.17*i)) if i < 2 else Color("fff2bd",glow)
		_ink.draw_rect(Rect2(at-Vector2.ONE*floorf(size/2),Vector2.ONE*size),color)

func _trail(tip: Vector2, side: float, radius: float, t: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 9:
		var a := (1.0-t)*(1.0-i/8.0)*1.15
		points.append((tip+Vector2(side*(cos(a)-1.0),-sin(a))*radius).round())
	_ink.draw_polyline(points,Color(color,0.85*(1.0-t)),2.0)
	_chip(points[4],points[8],3.0*(1.0-t),Color("fff0d6",1.0-t))
