extends "res://scripts/dev/armory_choreography.gd"
## QA Hub D. Only change the drawing of C. The existing simulation owns the
## contacts, cancel window, health, held poses, sound, hit stop and result.
const HEROES := ["knight", "ranger", "mage"]
const SLIDE := {"crypt_guard":20.0, "bone_bailiff":30.0, "bone_thrall":43.0}
var falls := {}
var contacts := {}
var targets := {}
var _ink: Node2D
var strong_count := 0
var positive_count := 0
var release_count := {}
var windup_seen := {}

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	deal_label.text = "D · ВЕС УДАРА"
	HUD.fit_battle_progress(deal_label)
	_ink = Node2D.new()
	_ink.name = "ArmoryContact"
	_ink.z_index = 2060
	units_layer.add_child(_ink)
	_ink.draw.connect(_draw_contact)

func _on_attack(actor: BattleUnit, victim: BattleUnit) -> void:
	super._on_attack(actor, victim)
	targets[actor] = victim
	if actor.visual_role in HEROES:
		release_count[actor.visual_role] = release_count.get(actor.visual_role, 0) + 1

func _on_hit(actor: BattleUnit, victim: BattleUnit, loss: float) -> void:
	if loss <= 0.0 or not is_instance_valid(actor):
		return
	super._on_hit(actor, victim, loss)
	positive_count += 1
	# On survivors HP loss equals applied damage. A killing blow can be
	# capped by remaining HP and has its own reaction, regardless of size.
	var strong := victim.alive and loss >= maxf(18.0, victim.max_hp * 0.18)
	var bearing := display_point(actor).direction_to(display_point(victim))
	if bearing.is_zero_approx():
		bearing = Vector2.RIGHT if actor.team == 0 else Vector2.LEFT
	contacts[victim] = {"at":combat_elapsed, "direction":bearing, "strong":strong,
		"role":actor.visual_role, "lethal":not victim.alive}
	if victim.alive:
		impacts[victim].heavy = strong
		if strong:
			strong_count += 1
	elif victim.team == 1 and SLIDE.has(victim.visual_role):
		# The art already includes a six-cel collapse. Slide the contact
		# shadow and body together along the floor, with more drag on armor.
		var planar := Vector2(bearing.x, bearing.y * 0.46)
		var delta := planar * float(SLIDE[victim.visual_role])
		var origin := display_point(victim)
		var end := (origin + delta).clamp(Vector2(72,185),Vector2(1208,478))
		falls[victim] = {"travel":end-origin,"at":combat_elapsed}

func display_point(actor: BattleUnit) -> Vector2:
	var point := super.display_point(actor)
	if not actor.alive and falls.has(actor):
		# The death animation clock also runs after the final result.
		var t := clampf(actor.frame_time / 0.38, 0.0, 1.0)
		point += (Vector2(falls[actor].travel) * (t * (2.0 - t))).round()
	return point

func _pose(actor: BattleUnit) -> void:
	super._pose(actor)
	if not actor.alive or actor.sprite_frames == null or not combat_live or battle_finished:
		return
	var role := actor.visual_role
	var sprite := actor.art_sprite
	var side := -1.0 if sprite.flip_h else 1.0
	var held: bool = actor == armory_hazard.source and armory_hazard.held
	var dx := 0.0
	var cel := -1
	if contacts.has(actor) and impacts.has(actor) and (actor.frame_state == "hit" or held):
		var contact: Dictionary = contacts[actor]
		var age: float = combat_elapsed - contact.at
		if age < 0.25:
			# Rise on contact, catch the weight, then settle. A held suit
			# keeps its real sweep animation even during the recoil.
			var reach := 12.0 if contact.strong else 6.0
			var ease := (0.52 + 0.48 * smoothstep(0.0,0.045,age)) * (1.0 - smoothstep(0.07,0.25,age))
			dx = contact.direction.x * reach * ease
			if held:
				dx += sprite.offset.x * sprite.scale.x
	elif held or role not in HEROES:
		return
	elif actor.frame_state == "attack" and strikes.has(actor):
		var age: float = combat_elapsed - strikes[actor]
		match role:
			"knight":
				# The tip of the blade is already extended in cels 3 and 4.
				dx = side * (7.0 + 4.0*smoothstep(0.0,0.045,age)) * (1.0-smoothstep(0.08,0.26,age))
				if age < 0.26:
					cel = 3 if age < 0.055 else (4 if age < 0.15 else 5)
			"ranger":
				cel = 4 if age < 0.11 else (5 if age < 0.23 else 0)
				dx = -side * 6.0 * (1.0-smoothstep(0.025,0.16,age))
			"mage":
				# Peak extension on release, then lower the painted staff.
				cel = 4 if age < 0.11 else (3 if age < 0.19 else (5 if age < 0.29 else 0))
				dx = side * 5.0 * (1.0-smoothstep(0.075,0.29,age))
	elif actor.combat_started and actor.frame_state in ["walk","idle"] and actor.hit_stop_time <= 0.0:
		var target := actor.target
		if not is_instance_valid(target) or not target.alive or (target.position.x-actor.position.x)*side < 0.0:
			return
		var gap := actor.position.distance_to(target.position) - actor.attack_range - target.body_radius
		var window := 0.23 if role == "knight" else 0.30
		# Cooldown only ticks in range. Approach poses remain revocable.
		var remaining := actor.attack_cooldown
		if gap > 0.0:
			if not actor.visual_moving or remaining > 0.0:
				return
			remaining = gap / maxf(actor.move_speed,1.0)
		if remaining >= window:
			return
		var progress := clampf(1.0-remaining/window,0.0,1.0)
		match role:
			"knight":
				cel = 1 if progress < 0.47 else 2
				dx = -side * 4.0 * progress
			"ranger":
				cel = 1 if progress < 0.25 else (2 if progress < 0.63 else 3)
				dx = -side * 3.0 * progress
			"mage":
				cel = 1 if progress < 0.48 else 2
				dx = -side * 3.0 * progress
		windup_seen[role] = true
	else:
		return
	if cel >= 0 and actor.sprite_frames.get_frame_count("attack") == 6:
		sprite.texture = actor.sprite_frames.get_frame_texture("attack",cel)
		actor._sync_rim_visual()
	sprite.offset.x = roundf(dx)/sprite.scale.x
	actor.rim_sprite.offset.x = sprite.offset.x

func _project_effects() -> void:
	super._project_effects()
	if is_instance_valid(_ink):
		_ink.queue_redraw()

func _draw_contact() -> void:
	if not combat_live or battle_finished:
		return
	for actor: BattleUnit in contacts:
		var mark: Dictionary = contacts[actor]
		var age: float = combat_elapsed - mark.at
		if age > 0.48:
			continue
		var point := display_point(actor)
		if age < 0.15 and (mark.strong or mark.lethal):
			_draw_hit_accent(point,mark,age)
		if falls.has(actor) and age > 0.23:
			# A few low stone chips follow the falling knees, below the body.
			var ground := point + Vector2(0,BattleUnit.FLOOR_CONTACT_Y)
			var t := clampf((age-0.23)/0.25,0.0,1.0)
			for i in 5:
				var offset := Vector2((i-2)*(6.0+13.0*t),-(7+i%3*4)*4.0*t*(1.0-t))
				var p := (ground+offset).round()
				_ink.draw_rect(Rect2(p,Vector2(4,2)),Color(0.80,0.66,0.48,0.95*(1.0-t)))
	# The existing Knight contact texture carries the blade. Its small
	# trailing edge follows the painted tip and disappears before recovery.
	for actor: BattleUnit in strikes:
		if actor.visual_role != "knight" or not actor.alive or actor.frame_state != "attack":
			continue
		var age: float = combat_elapsed - strikes[actor]
		if age >= 0.105 or not targets.has(actor):
			continue
		var victim: BattleUnit = targets[actor]
		if not contacts.has(victim) or contacts[victim].at != strikes[actor] or contacts[victim].role != "knight":
			continue
		var s := actor.art_sprite
		var side := -1.0 if s.flip_h else 1.0
		var tip := _knight_edge(actor,side,age)
		var f := age/0.105
		var tail := tip + Vector2(-side*13,-38)*(1.0-f)
		var middle := tip + Vector2(-side*2,-20)*(1.0-f)
		_chip(tail,middle,1.4,Color(0.78,0.72,0.61,0.48*(1.0-f)))
		_chip(middle,tip,2.3,Color(1.0,0.88,0.68,0.88*(1.0-f)))

func _draw_hit_accent(point: Vector2, mark: Dictionary, age: float) -> void:
	var bearing: Vector2 = mark.direction
	# A local broken glint complements the existing arrow or spell.
	var at := (point + Vector2(0,-18) - bearing*13.0).round()
	var tint := Color("f7bd70") if mark.role != "mage" else Color("cea4ff")
	var f := age/0.15
	for i in 4:
		var ray := Vector2.from_angle(0.35 + i*PI*0.5)
		var head := at + ray * ((1.0-f) * (16.0 if i%2 == 0 else 10.0) + 8.0)
		var base := at + ray * (3.0 + f*5.0)
		_chip(base,head,2.6*(1.0-f),Color(tint,1.0-f))
	if f < 0.38:
		_ink.draw_rect(Rect2(at-Vector2(2,2),Vector2(5,5)),Color("fff3cd"))

func _knight_edge(actor: BattleUnit, side: float, age: float) -> Vector2:
	var s := actor.art_sprite
	return display_point(actor)+s.position+s.offset*s.scale+Vector2(side*40.0,6.0 if age < 0.055 else 2.0)*s.scale

func _chip(start: Vector2, end: Vector2, width: float, color: Color) -> void:
	if width < 0.6 or start.distance_squared_to(end) < 4.0:
		return
	var normal := start.direction_to(end).orthogonal()*width
	_ink.draw_colored_polygon(PackedVector2Array([start+normal,start-normal,end]),color)
