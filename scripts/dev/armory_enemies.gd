extends "res://scripts/dev/armory_heroes.gd"
## H. The original Armory actors own targeting, floor anchors and every hit.
## Distance is measured before camera, lane separation and melee projection.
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
	deal_label.text = "H · ХАРАКТЕР ВРАГОВ"
	HUD.fit_battle_progress(deal_label)

func _dress(actor: BattleUnit, mode: String, texture: Texture2D, shift: Vector2) -> void:
	enemy_modes[actor] = mode
	var sprite := actor.art_sprite
	sprite.texture = texture
	actor._sync_rim_visual()
	sprite.offset = shift.round()/sprite.scale
	actor.rim_sprite.offset = shift.round()/actor.rim_sprite.scale

func _pose(actor: BattleUnit) -> void:
	super._pose(actor)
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
	if h.phase == LINK.WARN:
		var t: float = 1.0-h.remaining/LINK.WARNING_SECONDS
		var weight := smoothstep(0.0,0.76,t)*(1.0-smoothstep(0.90,1.0,t))
		# Keep the real warning cel through incoming damage.
		var cel := clampi(actor.qa_held_attack_cel,0,2)
		_dress(actor,"charge",actor._enemy_attack_texture(cel),Vector2(-side*13.0,-2.0)*weight)
		return true
	if h.phase != LINK.RECOVER:
		return false
	if h.warnings == 1 and h.interrupted:
		var age: float = LINK.STAGGER-h.remaining
		if age < 0.42 and not h.broken_early:
			# The link can break after the unit's animation tick. Never show cel 3.
			var slump := (0.44+0.56*smoothstep(0.0,0.08,age))*(1.0-smoothstep(0.12,0.42,age))
			_dress(actor,"stagger",actor._enemy_attack_texture(5),Vector2(side*10.0,5.0)*slump)
			return true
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
		# Replace F's early load with the low ready stance.
		_dress(actor,"ready",actor._enemy_attack_texture(0),Vector2(side*2.0,2.0))
	else:
		return false
	return true

func _return_pose(actor: BattleUnit, side: float, age: float) -> bool:
	if actor == smith:
		smith_focus = null
	if age < 0.085:
		# Keep F's exact contact, including the two downward variants.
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
	super._draw_contact()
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
			"stagger":
				var t: float = (LINK.STAGGER-armory_hazard.remaining)/0.42
				var chest := _anchor(actor,Vector2(5,4))
				for i in 5:
					var at := chest+Vector2((i-2)*(6+8*t),t*t*49-i%2*10*t)
					_ink.draw_rect(Rect2(at.round(),Vector2(3,4)),Color("afe5d9",1.0-t))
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
