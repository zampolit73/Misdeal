extends "res://scripts/battle/cursed_armory/actors.gd"
## Align the painted contact points and apply one reaction per confirmed hit.
## BattleUnit owns all simulation positions, stats, targeting and clocks.

const ANGLES := [-55,-39,-24,-12,12,24,38,51]
const HILT := Vector2(62,45)
const CENTER := Vector2(48,48)
var guard_cuts := {}
var silhouettes := {}
var masks := {}

# The D412 blade is rigid from the hand out. Leave the painted arm, body and
# boots in place. Split it once in memory and pose around the wrist at 1x.

# Horizontal travel, time to peak, hold until, finish. The suit checks the
# blow on the spot. The Watchman gives ground before catching his balance.
const CATCH := {
	"crypt_guard": Vector4(7,0.045,0.080,0.200),
	"bone_bailiff": Vector4(19,0.102,0.135,0.248),
	"bone_thrall": Vector4(27,0.056,0.074,0.185),
}
const SPREAD := [-1.20,-0.67,-0.25,0.29,0.75,1.40]

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	if is_instance_valid(knight) and knight in styled:
		var frame := knight.sprite_frames.get_frame_texture("attack",3).get_image()
		if frame.get_size() == Vector2i(96,96):
			_prepare_cuts(frame)

func _prepare_cuts(frame: Image) -> void:
	if frame.is_compressed() and frame.decompress() != OK:
		return
	var body := frame.duplicate() as Image
	var steel := Image.create_empty(96,96,false,Image.FORMAT_RGBA8)
	for x in range(62,90):
		for y in range(43,57):
			var p := Vector2i(x,y)
			if x < 71 and (y < 44+floori((x-62)/4.0) or y > 48+floori((x-62)/3.0)):
				continue
			steel.set_pixelv(p,frame.get_pixelv(p))
			# Expose the existing dark inner shield and its outside rim.
			if x < 71:
				body.set_pixelv(p,frame.get_pixel(x,52))
			else:
				body.set_pixelv(p,Color.TRANSPARENT)
	for x in range(63,71):
		for y in range(48,52):
			body.set_pixel(x,y,frame.get_pixel(x,52))
	for degrees: int in ANGLES:
		var rad := deg_to_rad(degrees)
		var cut := body.duplicate() as Image
		var end := HILT+(CENTER+STEEL_TIP-HILT).rotated(rad)
		for x in range(56,94):
			for y in range(15,79):
				var at := Vector2(x+0.5,y+0.5)
				var texel := Vector2i(HILT+(at-HILT).rotated(-rad))
				if texel.x >= 90 or texel.y < 43 or texel.y >= 57:
					continue
				var ink := steel.get_pixelv(texel)
				if ink.a > 0.0:
					cut.set_pixel(x,y,ink)
		cut.set_pixelv(Vector2i(end),frame.get_pixelv(Vector2i(CENTER+STEEL_TIP)))
		guard_cuts[degrees] = {"tip":end-CENTER,"pose":ImageTexture.create_from_image(cut)}

# A crossing opponent can be on the other side in the projected view. Give
# the watchman room to pass in front before closing up on the new side.
func _watchman_route(suit: BattleUnit, center: Vector2) -> Vector2:
	var original := super._watchman_route(suit,center)
	if not is_instance_valid(knight) or not knight.alive or flank.target != knight:
		return original
	var floor_point := view*flank.position
	var hero := view*knight.position
	var crossing := smoothstep(1.0,18.0,knight.position.x-flank.position.x)*smoothstep(22.0,55.0,floor_point.y-hero.y)
	var space := smoothstep(24.0,65.0,hero.x-_approach_point(flank).x)
	var goal := hero+Vector2(-76.0,lerpf(80.0,40.0,space))
	return original.lerp(goal-floor_point,crossing)

# Let the existing stride handle acceleration, planting and recovery.
# A hammer aimed down and a rush from the front row need more depth.
func _reach(actor: BattleUnit, victim: BattleUnit, clip: String) -> Vector2:
	var base := super._reach(actor,victim,clip)
	var gap := _approach_point(victim)-_approach_point(actor)
	if actor == knight and victim == armory_hazard.source and absf(gap.x)>121.0 and gap.y>42.0:
		base = Vector2(signf(gap.x)*(absf(gap.x)-83.0),gap.y-38.0).limit_length(53.0)
	elif actor == smith and gap.y > 130.0 and absf(gap.x)<66.0:
		if _steep(gap):
			base = Vector2(gap.x+37.0,minf(gap.y-67.0,114.0))
		elif _outside_suit(actor):
			base = Vector2(gap.x+90.0, minf(gap.y-90.0,65.0))
		else:
			base.y = minf(gap.y-66.0,79.0)
	elif actor == smith and clip == DIRECTIONAL.CLOSE and gap.y > 112.0:
		base.y = maxf(base.y,minf(gap.y-61.0,83.0))
	elif actor == flank and gap.y < -82.0 and absf(gap.x) > 40.0:
		base.y = minf(base.y,maxf(gap.y+52.0,-61.0))
		if is_instance_valid(companion) and companion.alive:
			var pet := _approach_point(companion)-_approach_point(flank)
			if absf(pet.x-base.x)<36.0:
				if pet.x < base.x:
					base.x = maxf(base.x,pet.x+42.0)
				else:
					base.y = maxf(base.y,minf(0.0,pet.y+2.0))
	return base

func _plant_speed(actor: BattleUnit) -> float:
	return 820.0 if actor == smith else super._plant_speed(actor)

func _plant_limit(free: float) -> float:
	if is_instance_valid(smith) and smith.alive and absf(_approach_point(smith).x-_approach_point(knight).x)<80.0:
		return super._plant_limit(free)
	return 53.0*smoothstep(0.0,0.57,free)

func _steep(gap: Vector2) -> bool:
	return gap.y > 164.0 and absf(gap.x)<30.0

func _outside_suit(actor: BattleUnit) -> bool:
	var suit: BattleUnit = armory_hazard.source
	return suit.alive and absf(_approach_point(actor).x-_approach_point(suit).x)<35.0

func _select_armorer_pose(attacker: BattleUnit, victim: BattleUnit) -> void:
	var gap := _approach_point(victim)-_approach_point(attacker)
	if gap.y > 130.0 and absf(gap.x)<66.0 and _outside_suit(attacker) and not _steep(gap):
		attacker.select_qa_attack_variant(DIRECTIONAL.FAR)
	else:
		super._select_armorer_pose(attacker,victim)

func _stride(actor: BattleUnit) -> Vector2:
	if actor == smith and swings.has(actor):
		var age: float = combat_elapsed-swings[actor].at
		var shift: Vector2 = swings[actor].reach
		if shift.y > 66.0 and age < 0.36:
			return shift*(1.0-smoothstep(0.075,0.29,age))
	if actor == smith and (not swings.has(actor) or combat_elapsed-swings[actor].at > 0.36):
		var lead := _lead(actor)
		if lead < 0.21:
			var gap := _approach_point(actor.target)-_approach_point(actor)
			if gap.y > 130.0 and absf(gap.x)<66.0:
				var load_time := 0.21 if _steep(gap) else 0.15
				return _reach(actor,actor.target,DIRECTIONAL.CLOSE)*(1.0-smoothstep(0.0,load_time,lead))*0.9
	return super._stride(actor)

# Depth projection can put the watchman on the old side for the first
# few frames of a crossing. Face the visible opponent and keep that side
# through the cut, including the first frozen frame and the recovery.
func _pose(actor: BattleUnit) -> void:
	super._pose(actor)
	if not actor.alive or not combat_live or battle_finished or not directional_ready:
		return
	if actor == armory_hazard.source and enemy_modes.get(actor) == "charge" and is_instance_valid(knight) and knight.alive:
		# Present the front shoulder before lifting the axe. Fade the brace
		# into the original load, leaving the locked sweep origin untouched.
		var span := display_point(knight)-display_point(actor)
		var t: float = SWEEP.WARNING_SECONDS-armory_hazard.remaining
		var brace := smoothstep(108.0,128.0,absf(span.x))*(1.0-smoothstep(0.04,0.22,t))
		var shift := Vector2(signf(span.x)*13.0,-6.0)*brace
		actor.art_sprite.offset += shift.round()/actor.art_sprite.scale
		actor.rim_sprite.offset += shift.round()/actor.rim_sprite.scale
	if actor != flank:
		return
	var sprite := actor.art_sprite
	var left := sprite.flip_h
	var mode: String = enemy_modes.get(actor,"")
	if mode in ["ready","load"] and is_instance_valid(actor.target):
		var dx := display_point(actor.target).x-display_point(actor).x
		if absf(dx)>24.0:
			left = dx<0.0
	elif mode in ["contact","recover"] and swings.has(actor):
		var swing: Dictionary = swings[actor]
		if swing.at == combat_elapsed:
			var dx := display_point(targets[actor]).x-display_point(actor).x
			if absf(dx)>24.0 and (dx<0.0) != left:
				swing.projected_left = dx<0.0
		left = swing.get("projected_left",left)
	if left != sprite.flip_h:
		actor._set_facing_left(left)
		sprite.offset.x *= -1.0
		actor.rim_sprite.offset.x *= -1.0

func _alignment_pose_actors() -> void:
	super._pose_actors()
	if not combat_live or battle_finished or not directional_ready:
		return
	for actor: BattleUnit in swings:
		if not actor.alive or actor.frame_state == "hit":
			continue
		var swing: Dictionary = swings[actor]
		var age: float = combat_elapsed-swing.at
		if age >= 0.21 or strikes.get(actor) != swing.at:
			continue
		var victim: BattleUnit = targets[actor]
		if age == 0.0 and victim.alive and not swing.has("adjust"):
			_fit_contact(actor,victim,swing)
		if not swing.has("adjust"):
			continue
		var contact := age < (0.055 if actor == knight else 0.085)
		var weight := 1.0 if contact else 1.0-smoothstep(0.055,0.15,age)
		var s := actor.art_sprite
		if contact and swing.has("pose"):
			s.texture = swing.pose
			actor._sync_rim_visual()
		var shift := (s.offset*s.scale+Vector2(swing.adjust)*weight).round()
		if swing.get("crowded",false):
			# Ease back from full extension as the Armorer crosses the shield.
			var room := roundf(12.0-2.0*smoothstep(0.0,0.024,age))
			shift.x = clampf(shift.x,-room,room)
		s.offset = shift/s.scale
		actor.rim_sprite.offset = shift/actor.rim_sprite.scale
		if actor == knight and age == 0.0 and releases.has(actor):
			_place_glint(swing)
			# The unit's strike tween settles after deferred label layout.
			create_tween().tween_callback(_place_glint.bind(swing))

func _alignment_place_glint(swing: Dictionary) -> void:
	if not is_instance_valid(knight) or not knight.alive or releases.get(knight,{}).get("at") != swing.at:
		return
	var origin := _anchor(knight,swing.get("tip",STEEL_TIP))
	releases[knight].origin = origin
	if is_instance_valid(_readability_fx):
		for mark: Dictionary in _readability_fx.marks:
			if mark.get("role") == "knight" and mark.has("hero_origin") and mark.age < 0.02:
				mark.hero_origin = origin
				mark.release = origin

# Cache painted silhouette samples in texture coordinates. Sprites are
# immutable within the trial, and the search runs once per confirmed swing.
func _outline(texture: Texture2D) -> PackedVector2Array:
	if silhouettes.has(texture):
		return silhouettes[texture]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var points := PackedVector2Array()
	var center := texture.get_size()*0.5
	var rect := image.get_used_rect()
	for y in range(rect.position.y,rect.end.y):
		var filled := false
		for x in range(rect.position.x,rect.end.x):
			var ink := image.get_pixel(x,y).a >= 0.75
			if ink != filled:
				points.append(Vector2(x+(0.5 if ink else -0.5),y+0.5)-center)
			filled = ink
		if filled:
			points.append(Vector2(rect.end.x-0.5,y+0.5)-center)
	masks[texture] = image
	silhouettes[texture] = points
	return points

func _nearest(actor: BattleUnit, point: Vector2) -> Vector2:
	var sprite := actor.art_sprite
	var scale := sprite.scale*Vector2(-1 if sprite.flip_h else 1,1)
	var relative := point-display_point(actor)-sprite.position-sprite.offset*sprite.scale
	var local := relative/scale+sprite.texture.get_size()*0.5
	var outline := _outline(sprite.texture)
	var image: Image = masks[sprite.texture]
	if Rect2(Vector2.ZERO,sprite.texture.get_size()).has_point(local) and image.get_pixelv(Vector2i(local)).a >= 0.75:
		return Vector2.ZERO
	var best := Vector2.INF
	for p in outline:
		var diff := p*scale-relative
		if diff.length_squared() < best.length_squared():
			best = diff
	return best

func _fit_contact(actor: BattleUnit, victim: BattleUnit, swing: Dictionary) -> void:
	var sprite := actor.art_sprite
	var tip: Vector2 = TIP.get(actor.qa_attack_variant,TIP[actor.visual_role])
	var delta := _nearest(victim,_anchor(actor,tip))
	if not delta.is_finite() or delta.length() < 6.0:
		return
	var angle := 0
	if actor == knight:
		var cost := _cost(delta)
		for degrees: int in guard_cuts:
			var shift := _nearest(victim,_anchor(actor,guard_cuts[degrees].tip))
			var score := _cost(shift)+absf(degrees)*0.08
			if score < cost:
				angle = degrees
				delta = shift
				cost = score
	if angle != 0:
		swing.angle = angle
		swing.tip = guard_cuts[angle].tip
		swing.pose = guard_cuts[angle].pose
	var current := sprite.offset*sprite.scale
	var limit := Vector2(28.0,8.0) if actor == knight else Vector2(22.0,7.0)
	if actor == knight and is_instance_valid(smith) and smith.alive and absf(display_point(actor).x-display_point(smith).x) < 48.0:
		limit.x = 12.0
		swing.crowded = true
	swing.adjust = (current+delta).clamp(-limit,limit)-current

func _cost(delta: Vector2) -> float:
	return delta.length()+1.1*absf(delta.y)+2.0*maxf(0.0,absf(delta.x)-18.0)

func _alignment_knight_edge(actor: BattleUnit, side: float, age: float) -> Vector2:
	if age < 0.055 and swings.has(actor) and swings[actor].has("tip"):
		return _anchor(actor,swings[actor].tip)
	return super._knight_edge(actor,side,age)

func _pose_actors() -> void:
	_alignment_pose_actors()
	if not combat_live or battle_finished or not directional_ready:
		return
	for actor: BattleUnit in contacts:
		var hit: Dictionary = contacts[actor]
		if not actor.alive or not impacts.has(actor):
			continue
		var t: float = combat_elapsed-hit.at
		if t == 0.0:
			_pin_contact(actor,hit)
		elif t < 0.25 and actor.frame_state == "hit":
			_catch_weight(actor,hit,t)
	if is_instance_valid(knight) and knight.alive and swings.has(knight) and not impacts.has(knight):
		_finish_cut(swings[knight])

func _pin_contact(actor: BattleUnit, hit: Dictionary) -> void:
	var source: BattleUnit = impacts[actor].source
	if source == armory_hazard.source and _sweep_at == combat_elapsed and actor == knight and braced_at != combat_elapsed:
		hit.swept = true
	if not hit.strong or source != knight or not swings.has(source) or targets.get(source) != actor:
		return
	var swing: Dictionary = swings[source]
	if swing.at != hit.at or not releases.has(source) or releases[source].at != hit.at:
		return
	# Pin the point only after the wrist angle and both offsets are known.
	hit.edge = _anchor(source,swing.get("tip",STEEL_TIP))
	hit.material = actor.visual_role
	swing.resistance = actor.visual_role
	swing.contact_offset = source.art_sprite.offset*source.art_sprite.scale

# Alignment finalizes the wrist origin after the strike tween. Keep the accent
# pinned to that same painted point, never to a later recovery pose.
func _place_glint(swing: Dictionary) -> void:
	_alignment_place_glint(swing)
	if not swing.has("resistance") or releases.get(knight,{}).get("at") != swing.at:
		return
	var hit: Dictionary = contacts.get(targets.get(knight),{})
	if hit.has("edge") and hit.at == swing.at:
		hit.edge = releases[knight].origin

func _shift(actor: BattleUnit, delta: Vector2) -> void:
	var art := actor.art_sprite
	var offset := (art.offset*art.scale+delta).round()
	art.offset = offset/art.scale
	actor.rim_sprite.offset = offset/actor.rim_sprite.scale

func _catch_weight(actor: BattleUnit, hit: Dictionary, t: float) -> void:
	var axis: float = hit.direction.x
	if hit.get("swept",false):
		var check := smoothstep(0.0,0.06,t)*(1.0-smoothstep(0.08,0.21,t))
		_shift(actor,Vector2(axis*9.0,2.0)*check)
		return
	if not hit.strong or not CATCH.has(actor.visual_role):
		return
	var timing: Vector4 = CATCH[actor.visual_role]
	if t >= timing.w:
		return
	var push := smoothstep(0.0,timing.y,t)*(1.0-smoothstep(timing.z,timing.w,t))
	if actor == armory_hazard.source and armory_hazard.held and enemy_modes.get(actor) != "hit":
		# The warning, cancellation and resolved sweep always own the axe.
		if enemy_modes.get(actor) == "charge":
			_shift(actor,Vector2(axis*timing.x,2)*push)
		return
	if enemy_modes.get(actor) != "hit":
		return
	var cel := 1 if t <= timing.z+0.025 else 2
	var distance := timing.x*axis
	var sink := 0.0
	if actor == smith:
		if t < 0.05:
			cel = 0
		sink = 3.0*push
	elif actor == flank:
		# Lift the leading foot briefly, then land on the crouched cel.
		sink = -4.0*push+5.0*smoothstep(0.065,0.110,t)*(1.0-smoothstep(0.11,0.18,t))
	else:
		sink = 2.0*push
	_dress(actor,"hit",actor.sprite_frames.get_frame_texture("hit",cel),Vector2(distance*push,sink))

# Keep the painted wrist in the cut. A hard surface throws the point up.
# The lighter target lets the arm carry through, then the shield comes back.
func _finish_cut(swing: Dictionary) -> void:
	var t: float = combat_elapsed-swing.at
	if not swing.has("resistance") or t < 0.055 or t >= 0.40 or strikes.get(knight) != swing.at:
		return
	var plate: bool = swing.resistance == "crypt_guard"
	var side := -1.0 if knight.art_sprite.flip_h else 1.0
	var turn := 0.085 if plate else 0.105
	var finish := 0.155 if plate else 0.185
	var release := smoothstep(turn,finish,t)
	if t < finish:
		var angle: int = swing.get("angle",0)
		var arc := lerpf(angle,(-24.0 if plate else 38.0),release)
		var nearest := 0
		for key: int in guard_cuts:
			if absf(key-arc)<absf(nearest-arc):
				nearest = key
		var cel: Dictionary = guard_cuts.get(nearest,{})
		var sprite := knight.art_sprite
		sprite.texture = cel.get("pose",knight.sprite_frames.get_frame_texture("attack",3))
		knight._sync_rim_visual()
		swing.follow_tip = cel.get("tip",STEEL_TIP)
		var end := Vector2(-side*9.0,0.0) if plate else Vector2(side*11.0,3.0)
		var target := Vector2(swing.contact_offset).lerp(end,release)
		_shift(knight,target-sprite.offset*sprite.scale)
	else:
		var weight := 1.0-smoothstep(finish,0.37,t)
		_paint(knight,5,Vector2(-side*(9.0 if plate else 3.0),1.0)*weight)

func _knight_edge(actor: BattleUnit, side: float, age: float) -> Vector2:
	if age >= 0.055 and swings.has(actor) and swings[actor].has("follow_tip"):
		return _anchor(actor,swings[actor].follow_tip)
	return _alignment_knight_edge(actor,side,age)

# Replace the generic cross, never draw a second flash. Short directional
# fragments cool as they fall. The light target gets only three dull flecks.
func _draw_hit_accent(point: Vector2, mark: Dictionary, age: float) -> void:
	if not mark.has("edge"):
		super._draw_hit_accent(point,mark,age)
		return
	var at: Vector2 = mark.edge
	var plate: bool = mark.material == "crypt_guard"
	var count := 6 if plate else (4 if mark.material == "bone_bailiff" else 3)
	var duration := 0.15 if plate else 0.12
	var t := age/duration
	if t >= 1.0:
		return
	var bearing: Vector2 = mark.direction
	var axis := Vector2(bearing.x*0.65,-0.82).normalized()
	var light := Color("fff2bf") if plate else Color("ffd690")
	var color := light.lerp(Color("a65a32"),t)
	var fall := Vector2.DOWN*16.0*t*t
	for i in count:
		var ray := axis.rotated(SPREAD[i] if plate else SPREAD[i+1])
		var reach := (34.0 if plate else 25.0)-float((i*7)%13)
		var head := at+ray*reach*(0.32+0.68*t)+fall
		var tail := at+ray*reach*t+fall*0.68
		_chip(tail.round(),head.round(),(2.3-1.4*t),Color(color,1.0-t*t))
		if t > 0.22:
			_ink.draw_rect(Rect2(head.round(),Vector2(2,2)),Color(light,1.0-t))
	if age < 0.04:
		_ink.draw_rect(Rect2(at-Vector2(2,2),Vector2(5,5)),light)
