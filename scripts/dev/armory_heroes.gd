extends "res://scripts/dev/armory_melee.gd"
## G, Armory only. Use the existing six painted attack cels and battle clock.
## Only the primary HP-loss event can start the follow-through.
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

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	deal_label.text = "G · СТИЛИ ГЕРОЕВ"
	HUD.fit_battle_progress(deal_label)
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
	# Share F's step with the shadow, captions and hit readouts. Do not move
	# the shooter off the swept floor or slide a body after an interruption.
	if combat_live and not battle_finished and directional_ready:
		for actor: BattleUnit in releases:
			if actor.visual_role != "ranger":
				continue
			var h := armory_hazard
			var free := 1.0
			if h.source.alive:
				free = smoothstep(0.05,0.25,h.remaining) if h.phase == LINK.RECOVER else 0.0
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

func _pose(actor: BattleUnit) -> void:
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
			# Settle behind the shield, then carry the raised pose into F's step.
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
			# Preserve F's actual contact and reach. Catch the weight low,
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

func _draw_contact() -> void:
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
